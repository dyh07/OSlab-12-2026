# 实验报告

## 实验基本信息

| 项目 | 内容 |
|------|------|
| 实验名称 | Lab5：用户进程、系统调用与双 GDB 调试 |
| 小组成员 | 2512607董语晗、2513328何妍希、2510720董隽仪 |
| 完成日期 | 2026-12-05 |

### 小组分工

| 成员 | 负责的练习/模块 |
|------|----------------|
| 2512607董语晗 | 模块一：用户态系统调用 |
| 2513328何妍希 | 模块二：第一个用户进程的创建和加载 |
| 2510720董隽仪 | 模块三：用户进程复制；模块四：退出、让出和终止 |
| 全体成员 | 双 GDB 分支任务、联调及报告校对 |

## 一、实验目的

1. 理解用户态通过 ecall 请求内核服务以及通过 sret 返回用户态的机制。
2. 建立系统调用编号、参数寄存器、分发表和返回值之间的完整对应关系。
3. 理解 ELF 装载、用户地址空间、用户栈与 trapframe 如何共同决定首个用户进程的启动。
4. 实现 fork、wait、exit、yield、kill，形成进程创建、运行、等待和回收的生命周期。
5. 使用双 GDB 分别观察客体操作系统和宿主 QEMU，区分指令翻译与指令运行时的状态变化。

## 二、实验环境

| 项目 | 环境及说明 |
|------|------------|
| 主机 | Windows，项目位于 D:\2026\os\lab5 |
| 客体架构 | RISC-V RV64，Sv39 页表，U/S 特权模式                        |
| 工具链   | Makefile 默认使用 riscv64-unknown-elf-gcc、ld、objcopy、gdb |
| 模拟器   | qemu-system-riscv64，virt 机器，OpenSBI                     |
| 调试方式 | QEMU GDB Stub + RISC-V GDB；宿主 Linux GDB 附加 QEMU        |

| 成员    | AI 编程工具 | 底层模型 |
| ------- | ----------- | -------- |
| 2512607 | Codex       | GPT6.1   |
| 2513328 | Codex       | GPT6.1   |
| 2510720 | Codex       | GPT6.1   |

## 三、实验整体逻辑分析

### 3.1 本章节的逻辑主线

本章把只有内核线程的系统扩展为能够运行用户程序的系统。用户程序没有直接操作内核资源的权限，必须通过系统调用进入内核；内核通过进程管理与地址空间管理完成请求，再恢复被保存的执行环境。进程复制和退出改变的不仅是返回值，还包括页表、内核栈、父子关系、状态和调度机会。

正常系统调用路径为：

```text
用户库 -> a0=调用号，a1~a5=参数 -> ecall
 -> QEMU/硬件更新异常状态 -> __alltraps -> SAVE_ALL
 -> trap -> exception_handler -> syscall -> sys_* -> do_*
 -> 返回值写入 trapframe.a0 -> __trapret -> RESTORE_ALL -> sret
 -> 用户程序从 ecall 后一条指令继续
```

exit 是特殊路径：成功退出后当前进程进入僵尸态并被调度离开，不返回原用户调用点。

### 3.2 功能的逐步实现

首先迁移物理页管理、异常入口和内核线程调度，为地址空间及执行上下文提供基础。其次完善双向异常返回和系统调用入口。随后创建第一个用户进程，验证程序能够从内核准备好的 trapframe 进入 U 态。接着实现用户地址空间复制及父子关系管理，最后通过退出、等待和回收闭合生命周期。

## 四、实验内容与实现

### 4.1 功能模块一：用户态系统调用

**负责人：2512607董语晗**

#### 模块功能描述

涉及 `exception_handler(struct trapframe *tf)`、`syscall(void)` 及九个 `static int sys_*(uint64_t arg[])`。实现位置为 `kern/trap/trap.c`、`kern/syscall/syscall.c`，用户封装在 `user/libs/syscall.c`。

| 调用 | 编号 | 参数及处理 |
|------|------|------------|
| exit | 1 | 退出码，转交 do_exit |
| fork | 2 | do_fork(0, 当前用户 sp, 当前 tf) |
| wait | 3 | pid、退出码输出指针，检查写权限后调用 do_wait |
| exec | 4 | name、len、binary、size，检查范围后调用 do_execve |
| yield | 10 | 调用 do_yield |
| kill | 12 | 检查 PID 范围后调用 do_kill |
| getpid | 18 | 返回 current->pid |
| putc | 30 | 将参数转换为字节后调用 cputchar |
| pgdir | 31 | 当前返回 -E_UNIMP，页表查看尚未完成 |

异常处理识别 CAUSE_USER_ECALL，确认来自用户态，将 tf->epc 增加 4 后调用 syscall。ecall 固定为 32 位，不能套用断点和非法指令的变长推进逻辑。分发器通过 current->tf 访问本次保存的寄存器；a0 提供调用号，a1～a5 提供参数。检查 num 小于数组长度且表项非空后调用处理函数，当前版本非法调用返回 -E_INVAL；最终把 int 结果按有符号扩展写回保存帧 a0。

wait 检查 code_store 可写；exec 检查范围加法溢出及读取权限，后端还进行实际页映射检查。检查 VMA 不等于已经保证所有地址均有可用物理映射，保护页尤其需要关注。

用户库当前使用固定参数和绑定 a0～a5 的寄存器变量，内联汇编以 `+r` 描述 a0 的输入输出关系，返回时转换为 int。该实现避免了旧版读取不存在的变参，以及用 sd 写入 4 字节 int 的问题。

#### 最终提示词

```text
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

我目前还没有完成本次实验的其他功能模块。你必须把尚未实现的 do_fork、do_wait、do_execve、do_exit 等接口识别为外部依赖，不要擅自把它们当作已经实现。
整个过程以当前项目源代码为唯一实现依据。遇到无法确认的函数签名、宏定义、系统调用编号或参数含义时，先询问我或要求我提供对应文件，不要猜测。
```

#### 实现迭代过程

有记录的早期阶段已完成模块一编译，但链接失败于其他模块尚缺失的 do_exit、do_wait、do_execve 等后端。这说明接口引用已建立，不能据此宣称功能可运行。另一个实际发现是 sys_pgdir 依赖的页表打印函数未实现，当前源码明确返回未实现错误。

### 4.2 功能模块二：创建加载第一个用户进程功能

**负责人** 2513328 何妍希

#### 模块功能描述

**需要实现或修改的函数**

以下函数均位于 `kern/process/proc.c`。

```
static int init_main(void *arg);
static struct proc_struct *alloc_proc(void);
int kernel_thread(int (*fn)(void *), void *arg, uint32_t clone_flags);
int do_wait(int pid, int *code_store);
static int user_main(void *arg);
static int kernel_execve(const char *name, unsigned char *binary, size_t size);
int do_execve(const char *name, size_t len, unsigned char *binary, size_t size);
static int load_icode(unsigned char *binary, size_t size);
```

**功能说明**

本模块完成了从内核启动到第一个用户程序运行并退出的过程。关键有两步：先创建一个能够被调度的内核线程，再让这个线程换上用户程序的地址空间和寄存器上下文。`exec` 在这里不会创建新进程，而是替换当前进程的执行映像。

1. **创建启动线程。** `proc_init` 初始化 `idleproc`，再调用 `kernel_thread` 创建执行 `init_main` 的内核线程。`alloc_proc` 初始化进程控制块中的状态、地址空间和父子关系等字段。`kernel_thread` 把入口函数及参数分别放入 trapframe 的 `s0` 和 `s1`，将入口设为 `kernel_thread_entry`，再调用 `do_fork` 创建线程。这里设置 `SSTATUS_SPP`，使线程首次运行时仍处于 S 态。
2. **选择并装载用户程序。** `init_main` 创建执行 `user_main` 的子线程。`user_main` 默认通过 `KERNEL_EXECVE(hello)` 取得嵌入内核镜像的 `hello` 二进制，测试时则用 `KERNEL_EXECVE2` 选择指定程序。`do_execve` 检查并保存后续仍需使用的程序名和数据，再处理旧地址空间，最后调用 `load_icode`。`load_icode` 解析 ELF，只装载 `PT_LOAD` 段，按段权限映射页面。装载时先清零页面，再复制 ELF 中实际存在的字节，因此没有对应文件内容的 BSS 区域也能保持为零。
3. **进入用户态。** `load_icode` 建立用户栈，将 trapframe 中的 `sp` 设为 `USTACKTOP`，将 `epc` 设为 ELF 入口，并清除 `SSTATUS_SPP`。`kernel_execve` 在装载成功后调用 `forkrets(current->tf)`，沿 `__trapret` 恢复寄存器并执行 `sret`。因此，ELF 装载只是准备工作，真正让 CPU 开始执行用户程序的是最后的 trap 返回。
4. **等待并回收子进程。** `init_main` 循环调用 `do_wait(0, NULL)`。如果还有子进程但没有可回收的僵尸进程，`do_wait` 将父进程设为 `WT_CHILD` 等待状态并调用 `schedule`。子进程退出后唤醒等待中的父进程。父进程重新检查并摘除僵尸进程，释放其内核栈和进程控制块。最后，`init_main` 检查子进程链表、进程数和空闲页数，再保留为内核线程。

#### 最终提示词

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

#### 实现迭代过程

##### 第一阶段：明确内核线程如何进入用户态

- **遇到的问题** `do_execve` 返回成功只说明程序装载和上下文准备完成。如果 `kernel_execve` 随后普通返回，CPU 仍然沿着内核线程的调用路径执行，不会自动跳到 ELF 入口。
- **解决策略** 在提示词中明确区分两次返回。创建内核线程时设置 `SPP = 1`，让它先在 S 态进入 `kernel_thread_entry`。装载用户程序后设置 `SPP = 0`，再由 `kernel_execve` 调用 `forkrets`，使 `sret` 按新 trapframe 返回 U 态。

##### 第二阶段：补齐边界处理并解决汇编兼容问题

- **遇到的问题** ELF 装载不能只考虑正常输入。段范围越界、内存分配失败、旧地址空间释放过早，都可能导致装载出错。另外，实际编译时遇到了汇编器要求 `fence.i` 显式启用 `Zifencei` 扩展的问题。
- **解决策略** 补充 ELF 边界检查和装载失败时的回收路径。对来自旧地址空间的数据，先保存再释放旧映射。利用 `.option arch, +zifencei` 在对应汇编片段内启用该扩展。等待回收部分则把子进程状态检查和父进程进入睡眠的操作放在同一个关中断区间，避免在两者之间漏掉子进程退出时的唤醒。

#### 本模块测试与验证

在 WSL 和 QEMU 4.1.1 环境下，运行记录显示 `hello` 执行了 `getpid()` 并得到 PID `2`。终端随后输出 `hello pass.` 和 `init check memory pass.`。前者表明首个用户程序已运行并完成自身检查，后者表明父进程完成回收后，`init_main` 的进程状态和空闲页数检查均已通过。本记录验证的是 `hello` 启动与回收链路，不作为 `make grade` 全部通过的依据。

### 4.3 功能模块三：复制用户进程功能

**负责人** 2510720 董隽仪

#### 模块功能描述

**需要实现或修改的函数**

```c
// kern/process/proc.c
int do_fork(uint32_t clone_flags, uintptr_t stack, struct trapframe *tf);
static int copy_mm(uint32_t clone_flags, struct proc_struct *proc);

// kern/mm/vmm.c
int dup_mmap(struct mm_struct *to, struct mm_struct *from);

// kern/mm/pmm.c
int copy_range(pde_t *to, pde_t *from, uintptr_t start, uintptr_t end, bool share);
```

用户程序调用 `fork()` 后，系统调用分发进入 `sys_fork()`，由 `do_fork()` 组织子进程创建。它分配进程控制块和独立内核栈，通过 `copy_mm()` 准备地址空间，再由 `copy_thread()` 在子进程的内核栈上建立 trapframe 和首次调度所需的上下文。PID、哈希表和父子关系在关中断区间内登记，子进程随后进入可运行状态。中途失败时，已分配的资源由对应的清理路径释放。

基础版的普通 `fork()` 建立独立的用户地址空间。其复制路径为 `copy_mm() → dup_mmap() → copy_range()`。`dup_mmap()` 按 VMA 复制虚拟地址区间及其权限，`copy_range()` 按页复制已映射页面的内容，并为子进程建立具有相应权限的页表映射。因此，同一个用户虚拟地址在父子进程中可映射到不同物理页。没有用户地址空间的内核线程沿用内核页表。父进程已有用户地址空间且设置 `CLONE_VM` 时，子进程共享其 `mm`，并增加地址空间引用计数。

`do_fork()` 返回子进程 PID，系统调用分发将该值写回父进程的`a0`。`copy_thread()` 将子进程 trapframe 中的 `a0` 设为 `0`。父子进程恢复到各自的用户态上下文后，按不同的返回值继续执行。

#### 最终提示词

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

#### 首次评分后的联调记录

首次运行 `make grade` 时，`forktest` 缺少 `init check memory pass.`。单独运行该用例后，日志显示 32 个子进程均已完成创建、退出和等待回收，随后在 `nr_free_pages() == free_pages_before` 处触发断言。原 SLOB 分配器释放小对象后，会把空闲块保留在自身链表中。批量创建进程使 SLOB 占用了额外物理页，即使这些页后来完全空闲，也未归还给物理页分配器。

联调中在 `kern/mm/kmalloc.c` 补充整页回收逻辑。释放小块时合并同一页内相邻的空闲块。结果覆盖完整一页时，从 SLOB 空闲链表中摘除并归还该页。原有断言继续用于验收。复测后，`forktest pass.` 和 `init check memory pass.` 均出现。

### 4.4 功能模块四：其余系统调用功能

**负责人** 2510720 董隽仪

#### 模块功能描述

**需要实现或修改的函数**

```c
// kern/process/proc.c
int do_exit(int error_code);
int do_yield(void);
int do_kill(int pid);
```

`do_exit()` 保护 `idleproc` 和 `initproc`，防止它们退出。普通进程退出时，先解除对用户地址空间的引用，最后一个引用解除后回收该地址空间。随后在关中断区间更新退出码、`PROC_ZOMBIE` 状态和父子关系，唤醒正在等待的父进程，并由 `initproc` 接管退出进程的子进程。退出进程交出 CPU 后，父进程可通过 `do_wait()` 读取退出码、解除进程登记并释放控制块和内核栈。两阶段回收避免了进程在执行退出代码时释放仍在使用的内核栈。

`do_yield()` 设置当前进程的 `need_resched` 并返回 `0`。由用户态进入内核后，在 trap 返回用户态前检查该标记，必要时调用 `schedule()`。时钟中断也能设置同一个标记，使持续占用 CPU 的用户进程在返回用户态前接受调度。

`do_kill()` 在临界区内查找目标并设置 `PF_EXITING`，目标处于可中断睡眠时将其唤醒。目标进程在适用的等待路径或返回用户态之前检测到退出标记，再进入退出流程。调用方收到成功返回值时，退出请求已经登记。父进程可通过 `waitpid()` 等待并回收目标子进程。

#### 最终提示词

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

#### 首次评分后的联调记录

在上述同一轮 `make grade` 中，`spin` 已打印子进程进入忙循环的提示，随后未出现父进程准备终止子进程和 `kill returns 0` 的输出。对照 `user/spin.c` 可知，父进程主动让出 CPU 后，子进程进入 `while (1)`。原来的时钟中断分支未为被打断的用户进程设置 `need_resched`，父进程未能重新获得 CPU 并执行到 `kill()`。

联调中在 `kern/trap/trap.c` 的 `IRQ_S_TIMER` 分支增加用户态重调度请求。当 `current` 非空且中断来自用户态时，设置 `current->need_resched = 1`，由原有的 `trap()` 在返回用户态前检查该标记并调用 `schedule()`。该调整属于时钟调度配套修复，指导书列出的模块四核心接口为 `do_exit()`、`do_yield()` 和 `do_kill()`。复测时，`spin`、`exit` 和 `yield` 均通过。基础版最终一次 `make grade` 总分为 `130/130`。

### 4.5 Challenge：实现写时复制（Copy on Write）

**负责人** 2510720 董隽仪

#### 扩展功能与设计

COW 版沿用普通 `fork()` 创建独立进程控制块和页表的流程，但把用户数据页的复制推迟到实际写入。用 Sv39 页表项的软件保留位记录 `PTE_COW`，使内核能够区分“原来允许写入、为了共享暂时清除写位”的页与真正只读的页。父进程的 VMA 写权限保留，表示该虚拟地址在逻辑上仍允许写入。

1. **建立共享与撤销写权限。** `dup_mmap()` 先为子进程创建 VMA 和共享映射。原本可写的页在子页表中清除 `PTE_W`、设置 `PTE_COW`，并增加物理页引用。等所有子映射成功后，`cow_protect_range()` 才给父进程对应页表项降权，最后刷新 TLB。子映射构建失败时，可以直接回收子地址空间，父页表无需回滚。
2. **首次写入后继续执行。** 用户态写只读 COW 页会触发写缺页。内核查验 VMA 写权限和 PTE 标记后，如果旧页仍被多个映射引用，就复制一页并只更新写入方的映射。只剩一个引用时，直接恢复原页写权限。处理成功保留 `epc`，返回用户态后重试原写指令。
3. **处理内核写回与退出。** `waitpid()` 的退出码也可能写到 COW 页，因此 `do_wait()` 通过 `copy_to_user()` 检查并准备整个缓冲区，再写回退出码。进程退出或替换地址空间时，移除映射并减少引用。最后一个映射解除时回收物理页。

| 当前映射状态           | 触发条件                         | 结果                                                  |
| ---------------------- | -------------------------------- | ----------------------------------------------------- |
| 私有可写               | 普通 fork 成功                   | 父子映射同一物理页，双方变为只读 COW，引用增加。      |
| 共享 COW 或独占 COW    | 再次 fork                        | 新映射加入共享，引用增加，父子映射均为共享 COW。      |
| 共享 COW，引用数大于 1 | 首次写入                         | 写入方获得独立可写页，旧页引用减一。                  |
| 共享 COW               | 其他映射被解除，旧页只剩一份引用 | 剩余映射处于独占 COW，保留标记直到下一次写入。        |
| 独占 COW，引用数为 1   | 首次写入                         | 恢复原页写权限并清除 COW 标记。                       |
| 真正只读               | fork 成功                        | 父子共享物理页，两个映射均保持只读且未设置 COW 标记。 |
| 真正只读               | 用户态尝试写入                   | 权限检查拒绝写入，故障进程以 `-E_FAULT` 退出。        |
| 已映射                 | 退出或地址空间替换               | 移除映射，引用归零时回收物理页。                      |
| 共享 COW               | 写入时分配新页失败               | 保留旧映射及引用，向调用路径返回内存不足。            |

从操作系统原理看，基础版和 COW 版都提供进程地址空间隔离。实现差异在于物理页复制的时机。在 COW 模式下，对清除了写权限的页面执行写指令时会触发同步缺页异常，物理复制只发生在仍被多个映射引用的页面上。本实验沿用单 hart 的执行模型和本地 TLB 刷新，多核地址空间同步属于进一步扩展。

#### 最终提示词

````markdown
[PROMPT]

**任务**：在通过基础测试的 uCore Lab5 上实现 COW。普通 fork 先共享物理页，之后对原本可写的私有页按需复制，并补充用户态测试。

**操作要求**：直接修改 COW 扩展版的项目文件。修改范围为 kern/mm 下相关页表与虚拟内存代码、kern/process/proc.c 的 fork 及等待写回路径，以及 kern/trap/trap.c 的写缺页分支。提供 user/cowtest.c、user/cowreadonly.c，沿用现有构建和评分入口。

**输出要求**：提供完整实现、页面状态转换表和测试结果。用只读权限回归验证真正只读的页在 fork 后仍无法写入，并解释这一不变量与 Dirty COW 权限问题的关系。

[RELY]
- PTE_W、PTE_V、PTE_U、PTE_R、PTE_SOFT 和 PGSIZE，以及 mm_struct、vma_struct、struct Page。
- get_pte()、page_insert()、page_ref()、alloc_page()、free_page()、page2kva()、tlb_invalidate()、flush_tlb()。
- dup_mmap()、exit_mmap()、copy_mm()、user_mem_check()、copy_to_user() 和 do_wait()。
- CAUSE_STORE_PAGE_FAULT、trapframe 的 tval 和 epc，以及现有用户态异常退出路径。

[GUARANTEE]

```c
int copy_range(pde_t *to, pde_t *from, uintptr_t start, uintptr_t end, bool cow);
void cow_protect_range(pde_t *pgdir, uintptr_t start, uintptr_t end);
int dup_mmap(struct mm_struct *to, struct mm_struct *from);
static int copy_mm(uint32_t clone_flags, struct proc_struct *proc);
int cow_resolve(struct mm_struct *mm, uintptr_t addr);
bool copy_to_user(struct mm_struct *mm, void *dst, const void *src, size_t len);
int do_wait(int pid, int *code_store);
void exception_handler(struct trapframe *tf);
```

[SPECIFICATION]

**copy_mm()、copy_range()、cow_protect_range() 与 dup_mmap()**
- **Pre-Condition** 普通用户 fork 中，父进程具有合法 VMA 和用户页表。建立子映射时，目标页表已分配，子进程尚未进入可运行状态。
- **Post-Condition** 普通 fork 成功后，父子共享已映射的物理页。原可写页在两份页表中都被临时设为只读 COW，真正只读的页保持原权限。
- **Case 1** 父页已有 COW 标记时，再次 fork 的子映射应继续携带该标记。
- **Case 2** 创建子映射失败时，子映射及其引用可由调用方回收，父页表仍保留原有状态。
- **Requirements** 普通 fork 使用 COW，带 CLONE_VM 的路径仍共享同一个 mm。子进程可运行前，父进程的旧可写地址翻译必须失效。

**cow_resolve()**
- **Pre-Condition** 输入为待写地址。只有地址所在 VMA 允许写入且对应 PTE 是有效的用户 COW 页表项时，才允许执行 COW 处理。
- **Post-Condition** 成功后当前映射可写，其他进程映射的数据不变，引用计数与实际映射一致。
- **Case 1** 物理页有多个引用，仅为当前写入方建立一份副本。只有一个引用时恢复原页写权限。
- **Case 2** 真正只读或未映射的地址返回 -E_FAULT。无法分配新页时返回 -E_NO_MEM，原映射仍有效。

**copy_to_user() 与 do_wait()**
- **Pre-Condition** 父进程给出用户退出码缓冲区时，该区间应通过地址和写权限检查。
- **Post-Condition** 在写入退出码前准备好整个目标区间的写权限。写回成功后，父进程才能回收对应的僵尸子进程。
- **Case 1** 缓冲区跨页时，对每一页检查并按需要处理 COW；任一页准备失败时不写入本次退出码。

**exception_handler()**
- **Pre-Condition** 内核收到 trapframe，能够判断异常来源和类型。
- **Post-Condition** 用户态写缺页由 COW 处理成功时，epc 保持原值，返回用户态后重试原写指令。
- **Case 1** 非法用户态写缺页以 -E_FAULT 退出，写缺页处理因分配失败时以对应的错误码退出。内核态异常及其他系统调用沿用原路径。
````

#### 实现与验证

扩展实现涉及 `kern/mm/mmu.h`、`kern/mm/pmm.[ch]`、`kern/mm/vmm.[ch]`、`kern/process/proc.c` 和 `kern/trap/trap.c`。设计复核时发现，`do_wait()` 写回退出码的目标也可能是只读 COW 页。因此，在用户态写缺页处理之外，提示词还要求内核写回路径先检查并处理目标页。实现中由 `copy_to_user()` 准备目标区间，成功后写回退出码，再回收僵尸子进程。

Dirty COW（CVE-2016-5195）涉及 Linux 内核处理私有只读映射时的竞争条件。对应到本实验，页表项的写位为 0 可能表示两种状态：页面本身只读，或者原本可写的页面因 COW 暂时禁止写入。若仅凭写位为 0 就按 COW 处理，原本只读的页也可能被错误地赋予写权限。因而，`cow_resolve()` 同时检查 VMA 是否允许写入、PTE 是否有效且属于用户页，以及 PTE 是否携带 `PTE_COW` 标记。

`cowreadonly` 用例验证写权限故障是否会被错误地当作 COW 缺页处理。子进程执行对自身只读数据页的写指令，内核拒绝该次写入。父进程通过 `waitpid()` 确认子进程以 `-E_FAULT` 退出，并检查该只读数据的值仍为 `0x5A`。该结果验证了 uCore 扩展中的只读权限检查。

| 用例                                  | 验证内容                                                     | 实测结果                                              |
| ------------------------------------- | ------------------------------------------------------------ | ----------------------------------------------------- |
| `make build-cowtest && make qemu`     | 父子写入隔离、再次 fork、`waitpid()` 对 COW 页的写回，以及剩余单个映射继续写入。 | 出现 `cowtest pass.` 和 `init check memory pass.`     |
| `make build-cowreadonly && make qemu` | 真正只读的页面在 fork 后仍拒绝写入，父进程检查退出码和原值。 | 出现 `cowreadonly pass.` 和 `init check memory pass.` |
| 扩展版运行 `make grade`               | 验证加入 COW 后，原有 Lab5 测试仍然通过。                    | 13 个用例全部通过，`Total Score: 130/130`。           |

#### 测试截图
![测试截图1](./images/cow%20test1.png)
![测试截图2](./images/cow%20test2.png)
![测试截图3](./images/cow%20test3.png)

#### 用户程序何时预先加载到内存

构建时，Makefile 先将测试用户程序链接成 ELF，再将 ELF 的原始字节作为二进制数据嵌入内核镜像。启动时，QEMU 的 loader 把 `bin/ucore.img` 装入客户机物理内存，嵌入的用户程序字节随镜像预先进入内存。

嵌入的 ELF 成为可执行的用户进程映像是在内核启动之后。`user_main()` 通过链接符号找到选定的 ELF，`kernel_execve()` 经 `do_execve()` 进入 `load_icode()`。`load_icode()` 根据 ELF 程序头建立用户映射、装载可加载段、清零 BSS，并准备用户栈及包含入口地址和特权级信息的 trapframe。随后经异常返回路径执行 `sret`，进入用户态开始执行。

常用操作系统通常由 `exec` 路径从文件系统打开独立可执行文件，建立映射后还可以通过缺页按需加载程序页。Lab5 将测试程序嵌入镜像，可以在尚未接入文件系统加载和通用按需分页时验证 ELF 装载、首次进入用户态与后续的进程管理。

### 4.6 分支任务：双 GDB 调试系统调用及返回

#### 实验环境与观测方法

本次使用 WSL、QEMU 4.1.1 和 RISC-V GDB，以 hello 程序的 getpid() 为观察对象。终端 A 运行 QEMU 和记录串口输出，终端 B 通过 GDB Stub 调试 ucore，终端 C 用宿主 GDB 附加 QEMU，观察模拟 CPU 的内部状态。

#### 1. ecall 的 TCG 翻译

在客体停在目标 ecall 前，宿主按 Ctrl+C 暂停 QEMU，设置条件临时断点：

```gdb
tbreak trans_ecall if ctx->base.pc_next == 0x800094
tbreak riscv_cpu_do_interrupt if cs->exception_index == 8
continue
```

图 1 成功命中 trans_ecall；图 2 的 `ctx->base.pc_next=0x800094` 确认正在翻译目标用户指令，而非启动固件中的其他 ecall。

![图1：目标 ecall 的条件翻译断点](./images/image1.png)

![图2：trans_ecall 源码与翻译调用栈](./images/image2.png)

QEMU 4.1.1 的 `target/riscv/insn_trans/trans_privileged.inc.c` 中，trans_ecall 调用 generate_exception，生成运行时引发环境调用异常的操作，然后 exit_tb 并设置 DISAS_NORETURN，终止当前翻译块的正常顺序执行。源码注释说明这里先生成 U 级 ECALL，最终类别由异常处理阶段结合当前模式修正；不能据函数中的常量推断所有 ecall 都来自 U 态。

调用栈依次包含 decode_insn32、decode_opc、riscv_tr_translate_insn、translator_loop、gen_intermediate_code 和 tb_gen_code，表明此时处于指令解码和翻译块生成阶段。翻译函数不是直接执行用户系统调用服务，而是生成后续运行需要的操作。

#### 2. ecall 运行时异常：U 态进入 S 态

继续宿主后，临时断点命中 `target/riscv/cpu_helper.c` 中的 riscv_cpu_do_interrupt。使用以下命令检查模拟 CPU：

```gdb
set $qenv = (CPURISCVState *)cs->env_ptr
p/d cs->exception_index
p/d $qenv->priv
p/x $qenv->pc
p/x $qenv->stvec
finish
p/d $qenv->priv
p/x $qenv->scause
p/x $qenv->sepc
p/x $qenv->pc
```

![图3：异常处理前的 CPU 状态](./images/image3.png)

![图4：异常处理后的 CPU 状态](./images/image4.png)

| 观测项      | 异常处理前         | 异常处理后         |
| ----------- | ------------------ | ------------------ |
| 异常编号    | exception_index=8  | scause=0x8         |
| 特权级 priv | 0，即 U 态         | 1，即 S 态         |
| PC          | 0x800094           | 0xffffffffc0200e44 |
| sepc        | 本图未记录旧值     | 0x800094           |
| stvec       | 0xffffffffc0200e44 | 作为本次入口地址   |

这组数据直接证明 QEMU 保存原异常 PC 到 sepc，并把模拟 CPU 切换到 S 态、将 PC 指向内核异常入口。此时保存的仍是 ecall 自身的地址；后续由 ucore 的 exception_handler 将保存帧 epc 增加 4，避免重复执行。

进入内核后，源码中的 SAVE_ALL 保存寄存器，trap 设置 current->tf，exception_handler 调用 syscall。调用号由 a0 传入，参数由 a1～a5 传入；getpid 返回 current->pid，结果写回保存帧 a0。本次返回前观测到 a0=2，与最终用户输出的 PID 一致。

#### 3. 在客体侧准确停住 sret

第一轮逐指令调试可能跨过目标返回指令，因此第二轮在执行用户 ecall 前提前设置临时硬件断点。图 5 使用当前构建的布局计算返回位置：

```gdb
thbreak *0x800094
continue
set $sret_pc = (unsigned long)&forkrets - 4
thbreak *$sret_pc
continue
x/i $pc
info registers pc sp a0
```

![图5：客体停在 sret，用户栈和返回值已恢复](./images/image5.png)

实际命中 `trapentry.S:144` 的 sret：PC 为 `0xffffffffc0200f0e`，sp 为 `0x7fffffe0`，a0 为 2。此时 RESTORE_ALL 已恢复用户栈和系统调用结果，但 CPU 尚未执行 sret，仍处于 S 态。

#### 4. sret 的翻译和运行：S 态返回 U 态

在宿主中设置：

```gdb
tbreak trans_sret if ctx->base.pc_next == 0xffffffffc0200f0e
tbreak helper_sret if env->sepc == 0x800098 && env->priv == 1
continue
```

然后在客体中执行目标指令，宿主先命中 trans_sret，再命中 helper_sret。

![图6：设置返回路径断点并命中 trans_sret](./images/image6.png)

![图7：trans_sret 源码及翻译调用栈](./images/image7.png)

截图中的 trans_sret 先生成当前 PC 的赋值操作，再检查 S 扩展，调用 `gen_helper_sret(cpu_pc, cpu_env, cpu_pc)`，最后结束翻译块。这里的 gen_helper_sret 生成运行时 helper 调用，返回地址会用于更新模拟 PC；它与直接执行 helper_sret 是不同阶段。

![图8：helper_sret 前后特权级变化](./images/image8.png)

helper_sret 位于 `target/riscv/op_helper.c`。图 8 中，运行前 priv=1、sepc=0x800098，`mstatus & 0x100=0`，说明 SPP=0、目标为 U 态。执行 finish 后，priv 变为 0；helper 返回十进制 8388760，即十六进制 0x800098：

```text
0x800098 = 0x800094 + 4
```

因此本次返回目标正是原 ecall 后的下一条指令。helper 的返回值这里是目标 PC，不是 getpid 的 PID；系统调用返回值 2 位于客体 a0 中。按 sret 语义，返回过程还恢复中断使能相关状态。

#### 5. 用户程序继续执行与资源回收

![图9：hello 程序及最终回收检查输出](./images/image9.png)

终端 A 的实际输出包括：

```text
kernel_execve: pid = 2, name = "hello".
Hello world!!.
I am process 2.
hello pass.
all user-mode processes have quit.
init check memory pass.
```

这与返回前 a0=2、helper_sret 返回到 ecall+4 的观测相互印证：用户程序完成系统调用后继续运行，最终退出并由 init 完成等待和资源检查。

#### 6. TCG 与此前地址翻译实验的联系

本次同时观察到翻译入口与运行入口，说明 QEMU 并非逐条直接调用 C 函数解释所有指令，而是将客体指令转为 TCG 操作并生成宿主代码，形成可缓存的翻译块。trans_ecall/trans_sret 负责生成操作；riscv_cpu_do_interrupt/helper_sret 负责运行阶段的异常和返回状态变化。图 8 中 helper 返回到 code_gen_buffer，也体现了 C helper 与生成代码之间的协作。

此前页表实验同样处于这一执行框架中，但“指令翻译”与“地址翻译”不能混为一谈。前者转换指令语义，后者把客体虚拟地址映射为物理地址。生成的访存操作可以使用软件 TLB，未命中时才进入 MMU 慢路径，因此不是每次访存都遍历页表，也不是每次执行都重新翻译指令。

#### 7. 调试细节及 AI 协作记录

| 调试情景                        | 分析与处理                                                   | 收获                                   |
| ------------------------------- | ------------------------------------------------------------ | -------------------------------------- |
| GDB 找不到用户 syscall 源文件   | 内核符号不会自动提供嵌入用户 ELF 的符号，补充 add-symbol-file | 区分镜像字节和调试符号                 |
| 两个 GDB 角色容易混淆           | 终端 B 连接客体 Stub，终端 C attach 宿主进程                 | 明确每个断点属于哪一层                 |
| 原先观察 exit，无法返回原调用点 | 改用 hello 中的 getpid                                       | 成功 exit 不返回，不能用它验证正常往返 |
| 首轮单步跨过 sret               | 第二轮提前设置硬件断点，不修改实验代码                       | 用精确地址控制暂停点                   |
| 其他启动指令可能触发同名断点    | 使用客体 PC、异常码以及 sepc/priv 条件筛选，采用临时断点     | 减少无关暂停并避免残留断点干扰         |
| 宿主暂停时客体等待              | 先 continue 宿主，再操作客体                                 | 等待不一定是操作系统死锁               |
| 翻译断点可能不再命中            | 考虑翻译块已缓存，提前设断点或重启观测                       | 分清翻译时与运行时                     |

## 五、测试与验证

### 5.1 运行的验证命令

```bash
cd /mnt/d/2026/os/lab5/lab5_new_2
make
make qemu
# 退出 QEMU 后再分别选择测试
make build-forktest
make qemu
make build-forktree
make qemu
make build-waitkill
make qemu
make build-yield
make qemu
make build-testbss
make qemu
make grade
```

每次选择不同用户程序都应确认已按 TEST 宏重新编译。还应覆盖 badarg、faultreadkernel 等非法访问测试，核对异常进程退出而非破坏内核。测试的预期用途与实际结果必须分开记录。

重点关注启动自检、用户输出、父子 fork 返回值、wait 返回退出码，以及最终 `all user-mode processes have quit.`、`init check memory pass.`。

### 5.2 测试截图

![测试截图1](./images/test1.png)
![测试截图2](./images/test2.png)
![测试截图3](./images/test3.png)

## 六、实验总结与收获

### 对操作系统的理解

| 实验知识点 | 对应原理与理解 |
|------------|----------------|
| ecall/sret 与 trapframe | 特权级隔离和上下文保存；系统调用是同步异常，不是普通函数调用，也不是外部异步中断 |
| ELF、VMA、PTE | 程序映像、逻辑区间和物理映射分别承担不同职责，必须共同建立才能执行 |
| fork 的页复制 | 父子虚拟地址可以相同，物理页独立；复制执行上下文才能实现两次不同返回 |
| wait/exit | 资源分阶段回收，僵尸态保存退出结果；检查和睡眠需要避免丢失唤醒 |
| yield/kill | 系统调用发出调度或退出意图，实际行为由后续返回路径和调度器落实 |
| sscratch 协议 | 用户陷入需要可信内核栈；嵌套内核异常又必须保持当前栈，两类返回不能混用 |

本实验未充分覆盖多核并发、通用文件系统装载、动态链接、完整信号机制、复杂调度策略和按需分页等常见 OS 内容。

### AI 协作开发的经验

约束 AI 时应给出实际目录、接口、寄存器约定和修改边界，而不是只给功能名称。编译错误、链接错误和运行错误代表不同阶段，必须按证据判断：函数能编译不代表依赖已经链接，内核能启动不代表所有用户进程都可回收。

调试时先明确被观察对象和所处阶段，再设置断点：宿主函数与客体函数、指令翻译与运行时异常、exit 与普通返回，都需要区分。AI 可以解释错误、组织排查并生成方案，但报告中的成功结论最终必须由实际命令输出和寄存器变化支持。
