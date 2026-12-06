# 功能模块一提示词
## [PROMPT]：RISC-V ucore 操作系统功能模块一——用户态系统调用功能实现

- 任务：我正在完成 ucore 操作系统实验。本次实验基于此前的 Lab2、Lab3、Lab4，要求在原有内核基础上实现用户态系统调用功能。

- 操作要求：请严格基于我提供的项目源代码进行分析和修改，不要直接套用其他版本 ucore 的代码，也不要擅自修改已有的数据结构和接口，只在标有lab5 function1的注释处完成要求的代码。完成后，给我修改清单，并检查是否与已存在的代码相互兼容。

- 输出要求：直接进行文件操作，使用下面[RELY]、[GUARANTEE]、[SPECIFICATION]部分的信息。

## [RELY]：可依赖的已有代码和接口

在开始编写代码之前，请先检查项目中以下文件：

### 1. 异常处理与上下文管理

- kern/trap/trap.c
- kern/trap/trap.h
- kern/trap/trapentry.S
- kern/riscv.h

重点检查：

- exception_handler()
- trap()
- trap_dispatch()
- interrupt_handler()
- SAVE_ALL
- RESTORE_ALL
- struct trapframe
- struct pushregs
- CAUSE_USER_ECALL
- SSTATUS_SPP
- sepc、sstatus、scause 等寄存器定义。

特别检查 Lab3 迁移过来的异常处理代码，以及本次实验要求的用户态/内核态双向异常返回机制。不要随意重写原有异常处理和中断处理逻辑。

### 2. 系统调用相关文件

- kern/syscall/syscall.c
- kern/syscall/syscall.h（如果项目中存在）
- libs/unistd.h
- user/libs/syscall.c
- user/libs/ulib.c（如果存在）

重点检查：

- 系统调用编号；
- 用户态系统调用封装；
- 系统调用参数传递方式；
- 用户态返回值获取方式；
- 内核态 syscall() 的声明与调用关系。

必须以项目实际定义为准，保证用户态与内核态使用相同的系统调用编号和参数顺序。

### 3. 进程管理相关接口

- kern/process/proc.h
- kern/process/proc.c
- kern/schedule/sched.h
- kern/schedule/sched.c

重点检查以下函数是否已经实现，以及实际函数签名：

- do_exit()
- do_fork()
- do_wait()
- do_execve()
- do_yield()
- do_kill()

如果某个函数尚未实现，不要自行编写一个假的替代函数，也不要擅自改变接口。请明确标记其为依赖模块，并保留正确的接口调用。

### 4. 虚拟内存与用户指针检查

- kern/mm/vmm.h
- kern/mm/vmm.c
- kern/mm/pmm.h
- kern/mm/pmm.c

重点检查：

- user_mem_check()
- current->mm
- mm_struct
- vma_struct
- 用户地址空间范围；
- 用户指针合法性检查方法。

凡是涉及用户指针的系统调用，都必须结合项目已有的内存检查机制进行验证。如果缺少必要的检查接口，先指出缺失，不要虚构函数。

## [GUARANTEE]：
需要更新和完善的函数有：

void exception_handler(struct trapframe *tf) (kern/trap/trap.c)
void syscall(void) (kern/syscall/syscall.c)
static int sys_exit(uint64_t arg[]) (kern/syscall/syscall.c)
static int sys_fork(uint64_t arg[]) (kern/syscall/syscall.c)
static int sys_wait(uint64_t arg[]) (kern/syscall/syscall.c)  
static int sys_exec(uint64_t arg[]) (kern/syscall/syscall.c)  
static int sys_yield(uint64_t arg[]) (kern/syscall/syscall.c)  
static int sys_kill(uint64_t arg[]) (kern/syscall/syscall.c)  
static int sys_getpid(uint64_t arg[]) (kern/syscall/syscall.c)  
static int sys_putc(uint64_t arg[]) (kern/syscall/syscall.c) 
static int sys_pgdir(uint64_t arg[]) (kern/syscall/syscall.c)

请严格遵守以下要求：

1. 必须使用当前项目已有的函数、结构体、宏定义和系统调用编号。
2. 不允许随意更改 struct trapframe、struct proc_struct、struct mm_struct 等已有结构体。
3. 不允许覆盖或删除 Lab2、Lab3、Lab4 已经实现的功能。
4. 不允许为了通过编译而添加空函数、虚假返回值或无意义的占位实现。
5. 不允许直接信任用户态传入的指针。
6. 所有系统调用参数和返回值必须符合当前项目用户态封装的寄存器约定。
7. 系统调用编号必须与 libs/unistd.h 和 user/libs/syscall.c 保持一致。
8. 系统调用分发表必须检查编号边界，不能访问数组之外的元素。
9. 未实现或非法的系统调用必须进行安全处理。
10. 进程退出、进程复制、程序替换和进程等待必须调用对应的内核进程管理接口。
11. 对于不会正常返回的系统调用，例如 exit，必须遵循项目已有的进程退出和调度机制。
12. 不得擅自假设 fork、exec、wait 等底层函数已经实现。
13. 不得破坏 trapframe 和当前进程上下文之间的关系。
14. 必须保证系统调用结束后，返回值能够正确写回用户态返回寄存器。
15. 必须考虑 RISC-V 64 位环境下 uintptr_t、uint64_t 和用户指针类型的正确转换。
16. 所有修改必须能够与现有项目的编译环境兼容。

特别注意：

RISC-V 的 ecall 指令是固定长度的 32 位指令。处理 CAUSE_USER_ECALL 时，应正确更新 sepc，避免 sret 返回后重复执行同一条 ecall。
对于用户态系统调用，必须区分系统调用异常与普通异常、外部中断和定时器中断。
对于会发生进程切换的系统调用，必须结合 current->tf、进程状态、调度器和上下文恢复路径分析，不能只考虑普通函数返回。

## [SPECIFICATION]：

## 第一部分：exception_handler()

文件：kern/trap/trap.c

完善：void exception_handler(struct trapframe *tf);

要求：
1. 识别 CAUSE_USER_ECALL。
2. 确认异常来自用户态。
3. 将 sepc 前移 4 字节。
4. 调用 syscall()，将系统调用请求交给系统调用模块。
5. 保留原有非法指令、断点异常及其他异常的处理逻辑。
6. 不要破坏已有的 trap_dispatch() 和 trap()。
7. 说明 exception_handler() 与 syscall() 之间的调用关系。

## 第二部分：syscall()

文件：kern/syscall/syscall.c

完善：void syscall(void);

要求：
1. 通过 current 和 current->tf 获取当前进程的 trapframe。
2. 按照项目实际的用户态寄存器约定读取系统调用号和参数。
3. 建立系统调用分发表。
4. 根据系统调用编号找到对应的 sys_* 函数。
5. 检查系统调用编号是否合法。
6. 对未实现的系统调用进行安全处理。
7. 将系统调用结果写入正确的返回寄存器。
8. 保证异常返回后用户程序能够继续执行。

请重点解释：

- 系统调用号如何传入；
- 参数如何传入；
- 返回值如何写回；
- 为什么要通过 current->tf 访问寄存器。

## 第三部分：实现九个 sys_* 函数

以下函数均位于 kern/syscall/syscall.c。

### 1. sys_exit

static int sys_exit(uint64_t arg[]);

功能：调用 do_exit()，结束当前进程。

要求：
- 正确解析退出码；
- 调用进程管理层的退出接口；
- 正确处理不再返回的情况。

### 2. sys_fork

static int sys_fork(uint64_t arg[]);

功能：调用 do_fork() 创建子进程。

要求：
- 正确传递 clone_flags、用户栈和当前 trapframe；
- 返回子进程 PID；
- 子进程返回值为 0 的处理应由进程上下文复制机制保证；
- 不要在 syscall 层重复实现进程复制。

### 3. sys_wait

static int sys_wait(uint64_t arg[]);

功能：调用 do_wait() 等待子进程退出。

要求：
- 根据用户态封装确认 pid 和 code_store 参数；
- 检查用户输出指针是否合法；
- 正确处理等待结果；
- 避免直接访问非法用户地址。

### 4. sys_exec

static int sys_exec(uint64_t arg[]);

功能：调用 do_execve() 替换当前进程的程序映像。

要求：
- 根据用户态封装确认程序名称、长度和二进制文件参数；
- 检查用户指针；
- 确保参数与 do_execve() 的实际接口一致；
- 不要擅自改变 ELF 加载机制。

### 5. sys_yield

static int sys_yield(uint64_t arg[]);

功能：调用 do_yield()，主动让出 CPU。

要求：
- 正确返回内核处理结果；
- 不要在 syscall 层重复实现调度逻辑。

### 6. sys_kill

static int sys_kill(uint64_t arg[]);

功能：调用 do_kill()，终止指定进程。

要求：
- 正确解析 PID；
- 检查参数有效性；
- 由进程管理层完成进程状态更新。

### 7. sys_getpid

static int sys_getpid(uint64_t arg[]);

功能：获取当前进程 PID。

要求：
- 从 current 中获取 PID；
- 正确返回给用户态。

### 8. sys_putc

static int sys_putc(uint64_t arg[]);

功能：向控制台输出一个字符。

要求：
- 正确解析字符参数；
- 使用项目已有的 cputchar()；
- 检查参数转换是否合理；
- 返回值符合用户态封装约定。

### 9. sys_pgdir

static int sys_pgdir(uint64_t arg[]);

功能：实现项目要求的页表查看相关系统调用。

要求：
- 先检查用户态封装和原始实验代码，确定该接口的真实语义；
- 检查是否需要用户指针；
- 不能擅自假设该函数的参数和输出格式；
- 使用项目已有的页表查看功能。

## 第四部分：安全性与接口一致性检查

完成代码后，重点检查：

1. 系统调用编号是否与用户态完全一致。
2. 系统调用参数顺序是否正确。
3. 返回值是否写入正确的寄存器。
4. 是否检查了所有涉及的用户指针。
5. 是否存在系统调用编号越界问题。
6. 是否存在无效用户地址访问。
7. 是否正确处理系统调用引发的进程切换。
8. 是否正确处理进程退出后的上下文。
9. 是否影响 Lab3 原有中断处理。
10. 是否影响 RESTORE_ALL 和 sret 的正常返回。

请特别注意：我目前还没有完成本次实验的其他功能模块。你必须把尚未实现的 do_fork、do_wait、do_execve、do_exit 等接口识别为外部依赖，不要擅自把它们当作已经实现。

整个过程以当前项目源代码为唯一实现依据。遇到无法确认的函数签名、宏定义、系统调用编号或参数含义时，先询问我或要求我提供对应文件，不要猜测。

# 功能模块2提示词

````
[PROMPT]

**任务**：修改 `kern/process/proc.c`，完成 Lab5 功能模块二「创建加载第一个用户进程」。从已有的 `proc_init` 启动路径出发，创建 `init_main` 和 `user_main` 内核线程，使 `user_main` 装载镜像中的第一个用户程序并进入 U 态执行。用户程序退出后，由 `init_main` 等待并回收子进程。

**操作要求**：必须在项目中修改实际文件，不要只展示代码。先阅读工程中已有的进程创建、trap 返回和进程退出代码，再在对应位置补全或修改。保留现有公开接口和学号 `2513328` 的模块标记。不修改其他功能模块，不在本模块中实现用户地址空间复制。

**输出要求**：按 `[RELY]`、`[GUARANTEE]` 和 `[SPECIFICATION]` 完成修改。使用工程已有的接口、宏和数据结构。完成后简要说明修改内容、实际执行的验证和观察到的结果，不把未运行的用例写成通过。

[RELY]

- **进程状态与关系**：`proc_struct` 的 `state`、`pid`、`parent`、`cptr`、`optr`、`yptr`、`kstack`、`exit_code`、`wait_state`、`mm`、`pgdir` 和 `tf`。已有进程对象包括 `current`、`idleproc` 和 `initproc`。等待相关状态包括 `PROC_SLEEPING`、`PROC_ZOMBIE` 和 `WT_CHILD`。
- **线程入口与返回上下文**：`trapframe` 的 `gpr.s0`、`gpr.s1`、`gpr.sp`、`epc` 和 `status`。复用 `do_fork`、`kernel_thread_entry` 和 `forkrets`，其中 `forkrets` 接入 `__trapret`。特权级和中断状态使用 `SSTATUS_SPP`、`SSTATUS_SPIE` 和 `SSTATUS_SIE` 表达。
- **用户程序与内存映射**：`KERNEL_EXECVE` 和 `KERNEL_EXECVE2` 提供嵌入镜像的程序名、起始地址及长度。使用 `elfhdr`、`proghdr`、`ELF_PT_LOAD`、`PGSIZE`、`USERBASE`、`USTACKTOP` 和 `USTACKSIZE`。复用 `mm_create`、`setup_pgdir`、`mm_map`、`pgdir_alloc_page`、`exit_mmap`、`put_pgdir`、`mm_destroy`、`lsatp` 和 `flush_tlb`。内核启动页表使用 `boot_pgdir_pa`。
- **等待与回收**：使用已有的 `find_proc`、`user_mem_check`、`schedule`、`wakeup_proc`、`unhash_proc`、`remove_links`、`put_kstack` 和 `kfree`。与现有 `do_exit` 的僵尸态设置和父进程唤醒逻辑配合。

[GUARANTEE]

必须实现或修改以下接口，保持函数签名和可见性与工程一致：

```c
static int init_main(void *arg);
static struct proc_struct *alloc_proc(void);
int kernel_thread(int (*fn)(void *), void *arg, uint32_t clone_flags);
int do_wait(int pid, int *code_store);
static int user_main(void *arg);
static int kernel_execve(const char *name, unsigned char *binary, size_t size);
int do_execve(const char *name, size_t len, unsigned char *binary, size_t size);
static int load_icode(unsigned char *binary, size_t size);
```

允许按需增加仅供 `proc.c` 内部使用的 `static` 辅助函数，但不得改变公开接口。

[SPECIFICATION]

## init_main

**Pre-Condition**
- 启动阶段已建立 `idleproc`，当前线程是由 `proc_init` 创建的 `initproc`。

**Post-Condition**
- 创建以 `user_main` 为入口的子线程，并负责等待和回收其子进程。

**Case 1**
- 子线程创建成功时，持续等待可回收的子进程。全部回收后，检查子进程链表、进程数和空闲页数，确认启动阶段占用的资源已经归还。

**Case 2**
- 子线程创建失败时，报告启动失败，不进入正常等待流程。

**Requirements**
- 收尾完成后保持 `initproc` 存活，不从线程入口普通返回并退出。

## alloc_proc

**Pre-Condition**
- 内核内存分配器和启动页表已就绪。

**Post-Condition**
- 分配成功时返回初始化后的进程控制块。新进程处于未初始化状态，尚未分配有效 PID，也没有父子关系、独立用户地址空间或内核栈。上下文、链表节点和进程名等字段处于可供后续创建流程使用的初始状态。
- 分配失败时返回 `NULL`，不把未初始化对象加入进程管理结构。

## kernel_thread

**Pre-Condition**
- `fn` 是有效的内核线程入口，当前进程满足现有线程创建流程的要求。

**Post-Condition**
- 成功时返回新线程的 PID。新线程首次被调度时先在 S 态进入线程入口，再执行 `fn(arg)`。创建失败时返回错误。

**Requirements**
- 初始上下文必须与 `kernel_thread_entry` 的参数约定一致。这个阶段创建的是内核线程，不为它装载用户程序。

## do_wait

**Pre-Condition**
- `pid == 0` 表示等待任一子进程，非零时表示等待指定子进程。若 `code_store` 非空，写回前必须检查其可写性。

**Post-Condition**
- 成功时只回收当前进程的一个僵尸子进程，按需写回退出码，并释放其内核栈和进程控制块。

**Case 1**
- 有符合条件的僵尸子进程时，将其从进程管理结构中移除并完成回收，返回 `0`。

**Case 2**
- 有符合条件的子进程但尚未退出时，将当前进程置为等待子进程的睡眠状态，让出 CPU。被唤醒后重新检查，不假定唤醒就代表一定已有可回收对象。

**Case 3**
- 没有符合条件的子进程时返回 `-E_BAD_PROC`。退出码写回地址无效时返回 `-E_INVAL`，不得执行回收。

**Requirements**
- 子进程状态检查与父进程进入等待之间不能漏掉退出唤醒。不得回收不属于当前进程的对象。

## user_main

**Pre-Condition**
- 当前线程由 `init_main` 创建，待执行的用户程序已嵌入内核镜像。

**Post-Condition**
- 默认选择 `hello`。定义 `TEST` 时，使用测试构建指定的程序。将程序名、二进制地址和长度交给 `kernel_execve`。
- 装载成功后，当前进程直接进入用户程序，而不是再创建一个新进程。失败时沿已有错误路径处理。

## kernel_execve

**Pre-Condition**
- 当前线程正在 S 态执行，已有可用于返回用户态的 trapframe。

**Post-Condition**
- 装载成功时，从新程序入口开始在 U 态执行，不沿原来的 C 调用路径返回。若装载操作返回错误，则向调用者传播错误。

**Requirements**
- `do_execve` 成功只表示新映像和上下文准备完成。必须接入已有的 trap 返回路径，由 `sret` 完成特权级切换。

## do_execve

**Pre-Condition**
- 当前进程存在。程序名和二进制的地址、长度需要在读取前校验。

**Post-Condition**
- 成功时用新程序映像替换当前进程的旧映像，更新进程名，不创建新 PID。

**Case 1**
- 参数无效，或替换前保存输入所需的内存不足时，返回相应错误，保留原映像。

**Case 2**
- 当前进程持有旧用户地址空间时，先保存替换后仍需读取的数据，再停止使用旧页表，并按引用计数处理回收。当前进程是无独立用户地址空间的内核线程时，直接进入新映像装载流程。

**Case 3**
- 旧映像已替换且新程序装载失败时，释放临时资源并结束当前进程，不尝试返回已失效的旧用户入口。

## load_icode

**Pre-Condition**
- 输入包含待装载的 ELF 字节及其长度。当前进程没有待保留的用户地址空间，并且拥有有效 trapframe。

**Post-Condition**
- 成功时建立新的用户地址空间。可加载段按权限映射，文件数据正确复制，BSS 清零。用户栈可用并保留保护页。trapframe 中的入口地址、用户栈指针和特权级状态能够支持 `sret` 进入 U 态。

**Case 1**
- ELF 头、程序头、段范围和入口合法且资源足够时，完成映射、初始化和上下文设置，使新映像可执行。

**Case 2**
- ELF 格式非法、入口不可执行或段范围越界时，返回格式错误，不安装不完整的用户映像。

**Case 3**
- 分配或映射失败时，回收本次已建立的映射、页表和地址空间结构，返回相应错误。

**Requirements**
- 校验文件范围和虚拟地址范围时须避免整数溢出。用户段不得侵占栈区，栈保护页不得映射成普通用户页。新复制的代码在首次取指前应对 CPU 可见。
````

# 功能模块三提示词
````markdown
[PROMPT]

**任务**：在 uCore Lab5 中完成用户进程复制。更新 kern/process/proc.c 的进程创建与地址空间处理、kern/mm/vmm.c 的 VMA 复制，以及 kern/mm/pmm.c 的用户页复制。

**操作要求**：在项目文件中直接修改，在对应位置补全实现，保留 lab5 功能标记，并将本模块的 YOUR CODE 换为学号 2510720。同一个函数只保留一个定义。复用现有的 PID 分配、内核栈、进程登记和调度接口。若测试表明问题来自依赖模块，先用日志定位，再做最小修复。

**输出要求**：给出可编译的实现、改动位置、失败时的资源回收说明和验证方法。用 forktest 检查批量创建与回收，检查结束后的空闲页数。

[RELY]
- proc_struct 的 parent、mm、pgdir、kstack、tf 字段，以及 mm_struct 的 mmap_list 和地址空间引用计数。
- CLONE_VM、MAX_PROCESS、PGSIZE、PTE_V 和 PTE_USER。
- alloc_proc()、setup_kstack()、put_kstack()、copy_thread()、get_pid()、hash_proc()、set_links()、wakeup_proc()。
- mm_create()、setup_pgdir()、lock_mm()、unlock_mm()、exit_mmap()、put_pgdir()、mm_destroy()。
- vma_create()、insert_vma_struct()、get_pte()、page_insert()、alloc_page()、free_page()、pte2page()、page2kva()。

[GUARANTEE]

```c
int do_fork(uint32_t clone_flags, uintptr_t stack, struct trapframe *tf);
static int copy_mm(uint32_t clone_flags, struct proc_struct *proc);
int dup_mmap(struct mm_struct *to, struct mm_struct *from);
int copy_range(pde_t *to, pde_t *from, uintptr_t start, uintptr_t end, bool share);
```

[SPECIFICATION]

**do_fork()**
- **Pre-Condition** 具有当前进程和有效的初始化 trapframe，调用方按用户进程或内核线程的约定传入栈指针。
- **Post-Condition** 创建成功后，子进程有自己的控制块、内核栈和运行现场，并已正确登记 PID 和父子关系。普通用户 fork 中，父进程得到子进程 PID，子进程首次从 fork 返回时得到 0。
- **Case 1** 达到进程数量上限时返回 -E_NO_FREE_PROC，现有进程关系保持一致。
- **Case 2** 分配或复制失败时返回错误，释放已取得的临时资源，失败的子进程不会被调度。
- **Requirements** 登记 PID、更新哈希表和进程关系、使子进程可运行这组操作处于同一临界区。

**copy_mm()**
- **Pre-Condition** 子进程控制块已分配。父进程的 mm 非空时表示当前用户地址空间。
- **Post-Condition** 成功后，子进程使用正确的页表。使用用户地址空间时，mm、pgdir 和引用计数保持一致。
- **Case 1** 父进程没有用户地址空间时，沿用初始化的内核页表。
- **Case 2** 设置 CLONE_VM 时，子进程共享父进程的 mm 并增加引用。
- **Case 3** 普通 fork 建立独立的用户地址空间。部分复制失败时回收已建立的 VMA、页映射和页表。
- **Requirements** 读取和复制父地址空间时遵守现有 mm 锁约定。

**dup_mmap()**
- **Pre-Condition** 源和目标 mm 有有效页表，目标用户地址空间尚未建立。
- **Post-Condition** 成功时目标的 VMA 边界、顺序和权限与源一致，对应的用户映射已复制。
- **Case 1** VMA 或页复制失败时返回错误，已登记的目标区域可以由调用方统一清理。

**copy_range()**
- **Pre-Condition** start 和 end 按页对齐，区间合法，源和目标页表有效。
- **Post-Condition** 普通复制为已映射页建立独立物理页，保留页内容和访问权限。未映射的地址仍保持未映射。
- **Case 1** share 为真时共享已有物理页，并维护映射引用计数。
- **Case 2** 分配或映射失败时返回错误，并释放此次分配但未建立映射的页。
````

# 功能模块四提示词

````markdown
[PROMPT]

**任务**：在 kern/process/proc.c 中完成 exit、yield 和 kill 的内核处理，实现进程退出、主动让出 CPU、目标进程终止以及与已有 do_wait() 的配合。

**操作要求**：直接修改项目文件，保留 lab5 模块四标记并将本模块的 YOUR CODE 换为学号 2510720。复用已有 do_wait()、调度器和地址空间清理函数。若验证发现原时钟中断没有提供所需的抢占行为，只补充用户态定时重调度请求，沿用已有的 trap 返回路径。

**输出要求**：说明进程状态变化和资源归属，给出 exit、yield、spin 的验证方法。以真实的退出、调度与回收行为为验收条件。

[RELY]
- current、idleproc、initproc 和 proc_struct 的 state、exit_code、need_resched、wait_state、flags 及父子和兄弟指针。
- PROC_ZOMBIE、PROC_SLEEPING、WT_CHILD、WT_INTERRUPTED、PF_EXITING。
- release_current_mm()、find_proc()、wakeup_proc()、schedule()、do_wait()、intr_disable()、local_intr_save() 和 local_intr_restore()。
- kern/trap/trap.c 的 IRQ_S_TIMER、trap_in_kernel()，以及 trap 返回路径已有的 PF_EXITING 和 need_resched 检查。

[GUARANTEE]

```c
int do_exit(int error_code);
int do_yield(void);
int do_kill(int pid);
```

[SPECIFICATION]

**do_exit()**
- **Pre-Condition** 当前是允许退出的进程，error_code 是交给等待方的退出状态。
- **Post-Condition** 普通进程解除用户地址空间引用后进入僵尸态并交出 CPU，保留可供父进程读取的退出码。
- **Case 1** 父进程正在等待子进程时，应唤醒它，使其可以回收当前僵尸进程。
- **Case 2** 当前进程有子进程时，由 initproc 接管。若已接管僵尸进程且 initproc 正在等待，应唤醒 initproc。
- **Requirements** idleproc 和 initproc 受保护。更新退出码、状态和进程树时防止中断导致半更新。当前内核栈和控制块留到 wait 阶段回收。

**do_yield()**
- **Pre-Condition** 当前进程正在运行。
- **Post-Condition** need_resched 已设定，返回 0。后续调度由统一的 trap 返回路径处理。

**do_kill()**
- **Pre-Condition** pid 是调用方提供的目标进程号，需要核实目标是否存在并可终止。
- **Post-Condition** 成功时目标进程已被标记为待退出，并返回 0。
- **Case 1** 若目标正在可中断的睡眠中，将其唤醒，使其能及时处理退出请求。
- **Case 2** 目标不存在、受保护、已经退出或已经收到退出请求时返回 -E_INVAL。
- **Requirements** 检查和更新退出标记、唤醒目标时保持进程状态一致。spin 用例中，忙循环的子进程必须能被时钟抢占，父进程随后能够继续执行 kill 和 waitpid。
````