#include <proc.h>
#include <kmalloc.h>
#include <string.h>
#include <sync.h>
#include <pmm.h>
#include <error.h>
#include <sched.h>
#include <elf.h>
#include <vmm.h>
#include <trap.h>
#include <stdio.h>
#include <stdlib.h>
#include <assert.h>
#include <unistd.h>

/* ------------- process/thread mechanism design&implementation -------------
(an simplified Linux process/thread mechanism )
introduction:
  ucore implements a simple process/thread mechanism. process contains the independent memory sapce, at least one threads
for execution, the kernel data(for management), processor state (for context switch), files(in lab6), etc. ucore needs to
manage all these details efficiently. In ucore, a thread is just a special kind of process(share process's memory).
------------------------------
process state       :     meaning               -- reason
    PROC_UNINIT     :   uninitialized           -- alloc_proc
    PROC_SLEEPING   :   sleeping                -- try_free_pages, do_wait, do_sleep
    PROC_RUNNABLE   :   runnable(maybe running) -- proc_init, wakeup_proc,
    PROC_ZOMBIE     :   almost dead             -- do_exit

-----------------------------
process state changing:

  alloc_proc                                 RUNNING
      +                                   +--<----<--+
      +                                   + proc_run +
      V                                   +-->---->--+
PROC_UNINIT -- proc_init/wakeup_proc --> PROC_RUNNABLE -- try_free_pages/do_wait/do_sleep --> PROC_SLEEPING --
                                           A      +                                                           +
                                           |      +--- do_exit --> PROC_ZOMBIE                                +
                                           +                                                                  +
                                           -----------------------wakeup_proc----------------------------------
-----------------------------
process relations
parent:           proc->parent  (proc is children)
children:         proc->cptr    (proc is parent)
older sibling:    proc->optr    (proc is younger sibling)
younger sibling:  proc->yptr    (proc is older sibling)
-----------------------------
related syscall for process:
SYS_exit        : process exit,                           -->do_exit
SYS_fork        : create child process, dup mm            -->do_fork-->wakeup_proc
SYS_wait        : wait process                            -->do_wait
SYS_exec        : after fork, process execute a program   -->load a program and refresh the mm
SYS_clone       : create child thread                     -->do_fork-->wakeup_proc
SYS_yield       : process flag itself need resecheduling, -- proc->need_sched=1, then scheduler will rescheule this process
SYS_sleep       : process sleep                           -->do_sleep
SYS_kill        : kill process                            -->do_kill-->proc->flags |= PF_EXITING
                                                                 -->wakeup_proc-->do_wait-->do_exit
SYS_getpid      : get the process's pid

*/
// 进程管理内部函数前置声明

static int get_pid(void);

static void hash_proc(struct proc_struct *proc);
static void set_links(struct proc_struct *proc);

static int setup_kstack(struct proc_struct *proc);

static void put_kstack(struct proc_struct *proc);

static int init_main(void *arg);

static void forkret(void);

// the process set's list
list_entry_t proc_list;

#define HASH_SHIFT 10
#define HASH_LIST_SIZE (1 << HASH_SHIFT)
#define pid_hashfn(x) (hash32(x, HASH_SHIFT))

// has list for process set based on pid
static list_entry_t hash_list[HASH_LIST_SIZE];

// idle proc
struct proc_struct *idleproc = NULL;
// init proc
struct proc_struct *initproc = NULL;
// current proc
struct proc_struct *current = NULL;

static int nr_process = 0;

void kernel_thread_entry(void);
void forkrets(struct trapframe *tf);
void switch_to(struct context *from, struct context *to);

//lab6 function1-1 2512607 update alloc_proc 
static struct proc_struct*
alloc_proc(void)
{
    struct proc_struct* proc = kmalloc(sizeof(struct proc_struct));
    if (proc != NULL)
    {
        proc->state = PROC_UNINIT;
        proc->pid = -1;
        proc->runs = 0;
        proc->kstack = 0;
        proc->need_resched = 0;
        proc->parent = NULL;
        proc->mm = NULL;
        memset(&(proc->context), 0, sizeof(struct context));
        proc->tf = NULL;
        proc->pgdir = boot_pgdir_pa;
        proc->flags = 0;
        proc->exit_code = 0;
        proc->wait_state = 0;
        proc->cptr = proc->yptr = proc->optr = NULL;
        memset(proc->name, 0, sizeof(proc->name));
        list_init(&(proc->list_link));
        list_init(&(proc->hash_link));
        proc->rq = NULL;
        list_init(&(proc->run_link));
        proc->time_slice = 0;
        skew_heap_init(&(proc->lab6_run_pool));
        proc->lab6_stride = 0;
        proc->lab6_priority = 1;
        proc->lab6_burst_hint = 1;
        proc->lab6_ready_since = 0;
        proc->lab6_child_burst = 0;
        proc->lab6_child_priority = 0;
    }
    return proc;
}
//lab5 function2 2513328 update kernel_thread
// kernel_thread - wrap a function and its argument as a new kernel thread
int
kernel_thread(int (*fn)(void*), void* arg, uint32_t clone_flags)
{
    struct trapframe tf;
    memset(&tf, 0, sizeof(struct trapframe));
    // sret 先回到 S 态的 kernel_thread_entry，由它调用 fn(arg)。
    tf.gpr.s0 = (uintptr_t)fn;
    tf.gpr.s1 = (uintptr_t)arg;
    tf.status = (read_csr(sstatus) | SSTATUS_SPP | SSTATUS_SPIE) & ~SSTATUS_SIE;
    tf.epc = (uintptr_t)kernel_thread_entry;
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
}

// copy_mm - kernel threads share the kernel address space in this lab
static int copy_mm(uint32_t clone_flags, struct proc_struct* proc);

// copy_thread - build the initial trapframe and context on the new kernel stack
static void
copy_thread(struct proc_struct* proc, uintptr_t stack, struct trapframe* tf)
{
    proc->tf = (struct trapframe*)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
    *(proc->tf) = *tf;
    proc->tf->gpr.a0 = 0;
    proc->tf->gpr.sp = (stack == 0) ? (uintptr_t)proc->tf : stack;
    proc->context.ra = (uintptr_t)forkret;
    proc->context.sp = (uintptr_t)proc->tf;
}

// do_fork - allocate resources, register the process, and make it runnable
//lab5 function3 2510720
int
do_fork(uint32_t clone_flags, uintptr_t stack, struct trapframe* tf)
{
    if (nr_process >= MAX_PROCESS)
    {
        return -E_NO_FREE_PROC;
    }

    struct proc_struct* proc = alloc_proc();
    if (proc == NULL)
    {
        return -E_NO_MEM;
    }
    proc->parent = current;
    // lab6 Challenge 1 2513328: apply the explicit hint before the child is runnable.
    if (current->lab6_child_burst != 0)
    {
        proc->lab6_burst_hint = current->lab6_child_burst;
        proc->lab6_priority = current->lab6_child_priority;
    }

    int ret = setup_kstack(proc);
    if (ret != 0)
    {
        goto bad_fork_cleanup_proc;
    }

    ret = copy_mm(clone_flags, proc);
    if (ret != 0)
    {
        goto bad_fork_cleanup_kstack;
    }

    // 在子进程的内核栈上建立 trapframe，并设置子进程的返回值为 0。
    copy_thread(proc, stack, tf);

    bool intr_flag;
    local_intr_save(intr_flag);

    int pid = get_pid();
    proc->pid = pid;
    hash_proc(proc);
    set_links(proc);
    wakeup_proc(proc);

    local_intr_restore(intr_flag);

    // 父进程获得子进程的 PID。
    return pid;

bad_fork_cleanup_kstack:
    put_kstack(proc);
bad_fork_cleanup_proc:
    kfree(proc);
    return ret;
}

// proc_init - create idleproc and the first ordinary kernel thread, initproc
void
proc_init(void)
{
    int i;

    list_init(&proc_list);
    for (i = 0; i < HASH_LIST_SIZE; i++)
    {
        list_init(hash_list + i);
    }

    if ((idleproc = alloc_proc()) == NULL)
    {
        panic("cannot alloc idleproc.\n");
    }

    idleproc->pid = 0;
    idleproc->state = PROC_RUNNABLE;
    idleproc->kstack = (uintptr_t)bootstack;
    idleproc->need_resched = 1;
    set_proc_name(idleproc, "idle");
    nr_process++;
    current = idleproc;

    int pid = kernel_thread(init_main, NULL, 0);
    if (pid <= 0)
    {
        panic("create init_main failed.\n");
    }

    initproc = find_proc(pid);
    set_proc_name(initproc, "init");

    assert(idleproc != NULL && idleproc->pid == 0);
    assert(initproc != NULL && initproc->pid == 1);
}



//LAB4 function3 YOUR CODE
//2510720 

void
cpu_idle(void)
{
    while (1)
    {
        if (current->need_resched)
        {
            schedule();
        }
    }
}

void
proc_run(struct proc_struct *proc)
{
    if (proc == current)
    {
        return;
    }

    bool intr_flag;
    local_intr_save(intr_flag);
    struct proc_struct *prev = current;
    current = proc;

    // satp 保存 Sv39 模式和根页表的物理页号。
    uintptr_t satp = ((uintptr_t)SATP_MODE_SV39 << 60)
                     | (proc->pgdir >> RISCV_PGSHIFT);
    write_csr(satp, satp);
    flush_tlb();
    switch_to(&prev->context, &proc->context);

    // 旧线程被重新调度后，在原来的栈上恢复中断状态。
    local_intr_restore(intr_flag);
}

// set_proc_name - set the name of proc
char *
set_proc_name(struct proc_struct *proc, const char *name)
{
    memset(proc->name, 0, sizeof(proc->name));
    return memcpy(proc->name, name, PROC_NAME_LEN);
}

// get_proc_name - get the name of proc
char *
get_proc_name(struct proc_struct *proc)
{
    static char name[PROC_NAME_LEN + 1];
    memset(name, 0, sizeof(name));
    return memcpy(name, proc->name, PROC_NAME_LEN);
}

// set_links - set the relation links of process
static void
set_links(struct proc_struct *proc)
{
    list_add(&proc_list, &(proc->list_link));
    proc->yptr = NULL;
    if ((proc->optr = proc->parent->cptr) != NULL)
    {
        proc->optr->yptr = proc;
    }
    proc->parent->cptr = proc;
    nr_process++;
}

// remove_links - clean the relation links of process
static void
remove_links(struct proc_struct *proc)
{
    list_del(&(proc->list_link));
    if (proc->optr != NULL)
    {
        proc->optr->yptr = proc->yptr;
    }
    if (proc->yptr != NULL)
    {
        proc->yptr->optr = proc->optr;
    }
    else
    {
        proc->parent->cptr = proc->optr;
    }
    nr_process--;
}

// get_pid - alloc a unique pid for process
static int
get_pid(void)
{
    static_assert(MAX_PID > MAX_PROCESS);
    struct proc_struct *proc;
    list_entry_t *list = &proc_list, *le;
    static int next_safe = MAX_PID, last_pid = MAX_PID;
    if (++last_pid >= MAX_PID)
    {
        last_pid = 1;
        goto inside;
    }
    if (last_pid >= next_safe)
    {
    inside:
        next_safe = MAX_PID;
    repeat:
        le = list;
        while ((le = list_next(le)) != list)
        {
            proc = le2proc(le, list_link);
            if (proc->pid == last_pid)
            {
                if (++last_pid >= next_safe)
                {
                    if (last_pid >= MAX_PID)
                    {
                        last_pid = 1;
                    }
                    next_safe = MAX_PID;
                    goto repeat;
                }
            }
            else if (proc->pid > last_pid && next_safe > proc->pid)
            {
                next_safe = proc->pid;
            }
        }
    }
    return last_pid;
}



// forkret -- the first kernel entry point of a new thread/process
// NOTE: the addr of forkret is setted in copy_thread function
//       after switch_to, the current proc will execute here.
static void
forkret(void)
{
    forkrets(current->tf);
}

// hash_proc - add proc into proc hash_list
static void
hash_proc(struct proc_struct *proc)
{
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
}

// unhash_proc - delete proc from proc hash_list
static void
unhash_proc(struct proc_struct *proc)
{
    list_del(&(proc->hash_link));
}

// find_proc - find proc frome proc hash_list according to pid
struct proc_struct *
find_proc(int pid)
{
    if (0 < pid && pid < MAX_PID)
    {
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
        while ((le = list_next(le)) != list)
        {
            struct proc_struct *proc = le2proc(le, hash_link);
            if (proc->pid == pid)
            {
                return proc;
            }
        }
    }
    return NULL;
}


// setup_kstack - alloc pages with size KSTACKPAGE as process kernel stack
static int
setup_kstack(struct proc_struct *proc)
{
    struct Page *page = alloc_pages(KSTACKPAGE);
    if (page != NULL)
    {
        proc->kstack = (uintptr_t)page2kva(page);
        return 0;
    }
    return -E_NO_MEM;
}

// put_kstack - free the memory space of process kernel stack
static void
put_kstack(struct proc_struct *proc)
{
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
}

// setup_pgdir - alloc one page as PDT
static int
setup_pgdir(struct mm_struct *mm)
{
    struct Page *page;
    if ((page = alloc_page()) == NULL)
    {
        return -E_NO_MEM;
    }
    pde_t *pgdir = page2kva(page);
    memcpy(pgdir, boot_pgdir_va, PGSIZE);

    mm->pgdir = pgdir;
    return 0;
}

// put_pgdir - free the memory space of PDT
static void
put_pgdir(struct mm_struct *mm)
{
    free_page(kva2page(mm->pgdir));
}

//lab5 function3 2510720 update copy_mm
//共享或复制父进程的用户地址空间
static int
copy_mm(uint32_t clone_flags, struct proc_struct* proc)
{
    struct mm_struct* old_mm = current->mm;

    // 内核线程没有用户地址空间，沿用 alloc_proc 设置的内核页表。
    if (old_mm == NULL)
    {
        return 0;
    }

    struct mm_struct* mm = old_mm;

    // 普通 fork 不带 CLONE_VM，需要给子进程建立独立的地址空间。
    if (!(clone_flags & CLONE_VM))
    {
        mm = mm_create();
        if (mm == NULL)
        {
            return -E_NO_MEM;
        }

        int ret = setup_pgdir(mm);
        if (ret != 0)
        {
            mm_destroy(mm);
            return ret;
        }

        lock_mm(old_mm);
        ret = dup_mmap(mm, old_mm);
        unlock_mm(old_mm);

        if (ret != 0)
        {
            // 回收复制过程中已建立的用户页映射、页表和 VMA。
            exit_mmap(mm);
            put_pgdir(mm);
            mm_destroy(mm);
            return ret;
        }

        // 让子进程取指时看到刚复制到新物理页中的代码。
        asm volatile(
            ".option push\n\t"
            ".option arch, +zifencei\n\t"
            "fence.i\n\t"
            ".option pop"
            ::: "memory");
    }

    // 带 CLONE_VM 时，mm 仍指向父进程的地址空间。
    mm_count_inc(mm);
    proc->mm = mm;
    proc->pgdir = PADDR(mm->pgdir);
    return 0;
}


//lab5 function2 2513328

// 先切回内核页表，再回收旧页表，避免释放 CPU 仍在使用的页表。
static void
release_current_mm(void)
{
    struct mm_struct *mm = current->mm;
    if (mm != NULL)
    {
        current->mm = NULL;
        current->pgdir = boot_pgdir_pa;
        lsatp(boot_pgdir_pa);
        flush_tlb();
        if (mm_count_dec(mm) == 0)
        {
            exit_mmap(mm);
            put_pgdir(mm);
            mm_destroy(mm);
        }
    }
}

static int
load_icode(unsigned char *binary, size_t size)
{
    const uintptr_t stack_bottom = USTACKTOP - USTACKSIZE;
    struct elfhdr elf;

    assert(current->mm == NULL && current->tf != NULL);
    if (size < sizeof(elf))
    {
        return -E_INVAL_ELF;
    }
    // ELF 字节缓冲区不一定满足结构体的对齐要求。
    memcpy(&elf, binary, sizeof(elf));
    if (elf.e_magic != ELF_MAGIC ||
        elf.e_elf[0] != ELF_CLASS_64 || elf.e_elf[1] != ELF_DATA_LSB ||
        elf.e_type != ELF_TYPE_EXEC || elf.e_machine != ELF_MACHINE_RISCV ||
        elf.e_phentsize != sizeof(struct proghdr) ||
        elf.e_phoff > size ||
        elf.e_phnum > (size - elf.e_phoff) / sizeof(struct proghdr))
    {
        return -E_INVAL_ELF;
    }

    struct mm_struct *mm = mm_create();
    if (mm == NULL)
    {
        return -E_NO_MEM;
    }
    int ret = setup_pgdir(mm);
    if (ret != 0)
    {
        goto bad_mm;
    }

    bool entry_is_executable = 0;
    for (size_t i = 0; i < elf.e_phnum; i++)
    {
        struct proghdr ph;
        memcpy(&ph, binary + elf.e_phoff + i * sizeof(ph), sizeof(ph));
        if (ph.p_type != ELF_PT_LOAD)
        {
            continue;
        }
        ret = -E_INVAL_ELF;
        if (ph.p_filesz > ph.p_memsz)
        {
            goto bad_mapping;
        }
        if (ph.p_memsz == 0)
        {
            continue;
        }
        if (ph.p_offset > size || ph.p_filesz > size - ph.p_offset ||
            ph.p_va < USERBASE || ph.p_va >= stack_bottom ||
            ph.p_memsz > stack_bottom - ph.p_va)
        {
            goto bad_mapping;
        }

        uintptr_t seg_end = ph.p_va + ph.p_memsz;
        uintptr_t page_start = ROUNDDOWN(ph.p_va, PGSIZE);
        uintptr_t page_end = ROUNDUP(seg_end, PGSIZE);
        // mm_map 要求页对齐后的区域也不重叠。
        list_entry_t *list = &mm->mmap_list, *le = list;
        while ((le = list_next(le)) != list)
        {
            struct vma_struct *vma = le2vma(le, list_link);
            if (page_start < vma->vm_end && page_end > vma->vm_start)
            {
                goto bad_mapping;
            }
        }

        uint32_t vm_flags = 0, perm = PTE_U | PTE_A;
        if (ph.p_flags & (ELF_PF_R | ELF_PF_W))
        {
            // Sv39 不允许 W=1 且 R=0 的叶子页表项。
            vm_flags |= VM_READ;
            perm |= PTE_R;
        }
        if (ph.p_flags & ELF_PF_W)
        {
            vm_flags |= VM_WRITE;
            perm |= PTE_W | PTE_D;
        }
        if (ph.p_flags & ELF_PF_X)
        {
            vm_flags |= VM_EXEC;
            perm |= PTE_X;
            if (ph.p_va <= elf.e_entry && elf.e_entry < ph.p_va + ph.p_filesz)
            {
                entry_is_executable = 1;
            }
        }
        if (vm_flags == 0)
        {
            goto bad_mapping;
        }
        if ((ret = mm_map(mm, ph.p_va, ph.p_memsz, vm_flags, NULL)) != 0)
        {
            goto bad_mapping;
        }

        uintptr_t file_end = ph.p_va + ph.p_filesz;
        for (uintptr_t va = page_start; va < page_end; va += PGSIZE)
        {
            struct Page *page = pgdir_alloc_page(mm->pgdir, va, perm);
            if (page == NULL)
            {
                ret = -E_NO_MEM;
                goto bad_mapping;
            }
            // 先清零整页，再只复制 ELF 中实际存在的字节。余下就是 BSS。
            char *dst = page2kva(page);
            memset(dst, 0, PGSIZE);
            uintptr_t from = va < ph.p_va ? ph.p_va : va;
            uintptr_t to = va + PGSIZE < file_end ? va + PGSIZE : file_end;
            if (from < to)
            {
                memcpy(dst + (from - va), binary + ph.p_offset + (from - ph.p_va),
                       to - from);
            }
        }
    }
    if (!entry_is_executable || (elf.e_entry & 1) != 0)
    {
        ret = -E_INVAL_ELF;
        goto bad_mapping;
    }

    ret = mm_map(mm, stack_bottom, USTACKSIZE, VM_READ | VM_WRITE | VM_STACK, NULL);
    if (ret != 0)
    {
        goto bad_mapping;
    }
    // Lab5 尚无按需分配，预先映射整个可用栈，最低一页留作保护页。
    for (uintptr_t va = stack_bottom + PGSIZE; va < USTACKTOP; va += PGSIZE)
    {
        struct Page *page = pgdir_alloc_page(mm->pgdir, va,
                                             PTE_U | PTE_R | PTE_W | PTE_A | PTE_D);
        if (page == NULL)
        {
            ret = -E_NO_MEM;
            goto bad_mapping;
        }
        memset(page2kva(page), 0, PGSIZE);
    }

    set_mm_count(mm, 1);
    current->mm = mm;
    current->pgdir = PADDR(mm->pgdir);
    lsatp(current->pgdir);
    flush_tlb();
    // 让随后取指能看到刚复制的代码，仅在这里启用 Zifencei。
    asm volatile(
        ".option push\n\t"
        ".option arch, +zifencei\n\t"
        "fence.i\n\t"
        ".option pop"
        ::: "memory");

    struct trapframe *tf = current->tf;
    memset(tf, 0, sizeof(*tf));
    tf->gpr.sp = USTACKTOP;
    tf->epc = elf.e_entry;
    // SPP=0 选择 U 态。SIE 保持关闭，直到 sret 用 SPIE 恢复中断。
    tf->status = (read_csr(sstatus) | SSTATUS_SPIE) & ~(SSTATUS_SPP | SSTATUS_SIE);
    return 0;

bad_mapping:
    exit_mmap(mm);
    put_pgdir(mm);
bad_mm:
    mm_destroy(mm);
    return ret;
}

// 除 VMA 权限外，还检查每个页确实可读，避开未映射的栈保护页。
static bool
exec_source_readable(struct mm_struct *mm, const void *src, size_t len)
{
    uintptr_t start = (uintptr_t)src;
    if (len == 0 || len > (uintptr_t)-1 - start || !user_mem_check(mm, start, len, 0))
    {
        return 0;
    }
    if (mm != NULL)
    {
        for (uintptr_t va = ROUNDDOWN(start, PGSIZE); va < start + len; va += PGSIZE)
        {
            pte_t *pte = get_pte(mm->pgdir, va, 0);
            const pte_t required = PTE_V | PTE_U | PTE_R;
            if (pte == NULL || (*pte & required) != required)
            {
                return 0;
            }
        }
    }
    return 1;
}

int
do_execve(const char *name, size_t len, unsigned char *binary, size_t size)
{
    struct mm_struct *old_mm = current->mm;
    char local_name[PROC_NAME_LEN + 1];
    if (len > PROC_NAME_LEN)
    {
        len = PROC_NAME_LEN;
    }
    if (!exec_source_readable(old_mm, name, len) ||
        !exec_source_readable(old_mm, binary, size))
    {
        return -E_INVAL;
    }
    memcpy(local_name, name, len);
    local_name[len] = '\0';

    // 用户传入的 ELF 位于旧页表中，销毁旧地址空间前先暂存。
    struct Page *image = NULL;
    size_t image_pages = 0;
    if (old_mm != NULL)
    {
        image_pages = ROUNDUP(size, PGSIZE) / PGSIZE;
        image = alloc_pages(image_pages);
        if (image == NULL)
        {
            return -E_NO_MEM;
        }
        memcpy(page2kva(image), binary, size);
        binary = page2kva(image);
    }

    release_current_mm();
    int ret = load_icode(binary, size);
    if (image != NULL)
    {
        free_pages(image, image_pages);
    }
    if (ret != 0)
    {
        // 旧映像已被替换，不能带着旧的用户 PC 返回。
        return do_exit(ret);
    }
    set_proc_name(current, local_name);
    return 0;
}

static int
kernel_execve(const char *name, unsigned char *binary, size_t size)
{
    int ret = do_execve(name, strlen(name), binary, size);
    if (ret != 0)
    {
        return ret;
    }
    // S 态的 ecall 会进入 SBI。这里复用已有的异常返回路径进入 U 态。
    intr_disable();
    forkrets(current->tf);
}

int
do_wait(int pid, int *code_store)
{
    if (code_store != NULL &&
        !user_mem_check(current->mm, (uintptr_t)code_store, sizeof(*code_store), 1))
    {
        return -E_INVAL;
    }

    bool intr_flag;
    local_intr_save(intr_flag);
    for (;;)
    {
        struct proc_struct *child = current->cptr;
        if (pid != 0)
        {
            child = find_proc(pid);
            if (child != NULL && child->parent != current)
            {
                child = NULL;
            }
        }
        if (child == NULL)
        {
            local_intr_restore(intr_flag);
            return -E_BAD_PROC;
        }
        if (pid == 0)
        {
            while (child != NULL && child->state != PROC_ZOMBIE)
            {
                child = child->optr;
            }
        }
        if (child != NULL && child->state == PROC_ZOMBIE)
        {
            if (code_store != NULL)
            {
                *code_store = child->exit_code;
            }
            unhash_proc(child);
            remove_links(child);
            local_intr_restore(intr_flag);
            put_kstack(child);
            kfree(child);
            return 0;
        }
        if (current->flags & PF_EXITING)
        {
            local_intr_restore(intr_flag);
            return do_exit(-E_KILLED);
        }
        // 检查子进程和进入睡眠必须连续，否则可能错过退出时的唤醒。
        current->wait_state = WT_CHILD;
        current->state = PROC_SLEEPING;
        schedule();
    }
}

//lab5 function4 2510720
// 模块二需要子进程退出和唤醒父进程，复用这些已声明的系统调用后端。
// lab5 function4: 退出当前进程
int
do_exit(int error_code)
{
    if (current == idleproc || current == initproc)
    {
        panic("cannot exit idle or init process");
    }

    // 切回内核页表，解除当前进程对用户地址空间的引用。
    release_current_mm();

    intr_disable();
    current->exit_code = error_code;
    current->state = PROC_ZOMBIE;

    struct proc_struct *parent = current->parent;
    if (parent->wait_state == WT_CHILD)
    {
        wakeup_proc(parent);
    }

    // 将退出进程的子进程转交给 initproc。
    while (current->cptr != NULL)
    {
        struct proc_struct *child = current->cptr;
        current->cptr = child->optr;

        child->parent = initproc;
        child->yptr = NULL;
        child->optr = initproc->cptr;

        if (child->optr != NULL)
        {
            child->optr->yptr = child;
        }
        initproc->cptr = child;

        if (child->state == PROC_ZOMBIE && initproc->wait_state == WT_CHILD)
        {
            wakeup_proc(initproc);
        }
    }

    // 内核栈和进程控制块由父进程在 do_wait() 中释放。
    schedule();
    panic("zombie process resumed");
}

// lab5 function4: 请求调度器切换进程
int
do_yield(void)
{
    current->need_resched = 1;
    return 0;
}

// lab5 function4: 向目标进程发出退出请求
int
do_kill(int pid)
{
    bool intr_flag;
    local_intr_save(intr_flag);

    struct proc_struct *proc = find_proc(pid);
    int ret = -E_INVAL;

    if (proc != NULL && proc != initproc &&
        proc->state != PROC_ZOMBIE && !(proc->flags & PF_EXITING))
    {
        proc->flags |= PF_EXITING;

        if (proc->state == PROC_SLEEPING &&
            (proc->wait_state & WT_INTERRUPTED))
        {
            wakeup_proc(proc);
        }

        ret = 0;
    }

    local_intr_restore(intr_flag);
    return ret;
}

#define __KERNEL_EXECVE(name, binary, size) ({           \
    cprintf("kernel_execve: pid = %d, name = \"%s\".\n", \
            current->pid, name);                         \
    kernel_execve(name, binary, (size_t)(size));         \
})

#define KERNEL_EXECVE(x) ({                                    \
    extern unsigned char _binary_obj___user_##x##_out_start[], \
        _binary_obj___user_##x##_out_size[];                   \
    __KERNEL_EXECVE(#x, _binary_obj___user_##x##_out_start,    \
                    _binary_obj___user_##x##_out_size);        \
})

#define __KERNEL_EXECVE2(x, xstart, xsize) ({   \
    extern unsigned char xstart[], xsize[];     \
    __KERNEL_EXECVE(#x, xstart, (size_t)xsize); \
})

#define KERNEL_EXECVE2(x, xstart, xsize) __KERNEL_EXECVE2(x, xstart, xsize)

//lab5 function2 2513328
static int
user_main(void *arg)
{
#ifdef TEST
    return KERNEL_EXECVE2(TEST, TESTSTART, TESTSIZE);
#else
    return KERNEL_EXECVE(hello);
#endif
}

static int
init_main(void *arg)
{
    size_t free_pages_before = nr_free_pages();
    int pid = kernel_thread(user_main, NULL, 0);
    if (pid <= 0)
    {
        panic("create user_main failed: %e", pid);
    }
    set_proc_name(find_proc(pid), "user_main");

    while (do_wait(0, NULL) == 0)
    {
    }
    cprintf("all user-mode processes have quit.\n");
    assert(initproc->cptr == NULL && nr_process == 2);
    assert(list_next(&proc_list) == &initproc->list_link &&
           list_prev(&proc_list) == &initproc->list_link);
    assert(nr_free_pages() == free_pages_before);
    cprintf("init check memory pass.\n");

    // init 是最后保留的内核线程，不能从 kernel_thread_entry 返回并退出。
    for (;;)
    {
        asm volatile("wfi");
    }
}

// For lab6, set the process's priority (bigger value will get more CPU time)
void lab6_set_priority(uint32_t priority)
{
    cprintf("set priority to %d\n", priority);
    if (priority == 0)
        current->lab6_priority = 1;
    else
        current->lab6_priority = priority;
}
