# 实验报告

## 实验基本信息

| 项目 | 内容 |
|------|------|
| **实验名称** | Lab 6：处理器调度 |
| **小组成员** | 2512607-董语晗、2510720-董隽仪、2513328-何妍希 |
| **完成日期** | 2026-12-26 |

### 小组分工

| 成员 | 负责的练习/模块 |
|------|----------------|
| 2512607-董语晗 | 功能模块一：调度器框架准备、代码更新与理解 |
| 2510720-董隽仪 | 功能模块二：Round Robin 调度算法 |
| 2513328-何妍希 | 功能模块三：Stride Scheduling 调度算法；Challenge 1：其他基本调度算法的实现与性能对比 |

---

## 一、实验目的

本实验的主要目的是：

1. 理解 ucore 调度框架的组成以及运行队列、进程控制块和调度类之间的关系，掌握通用调度机制与具体调度策略相分离的设计思想。
2. 理解时间片轮转调度和 Stride 调度的工作原理，掌握调度器初始化、进程入队与出队、选择下一运行进程以及处理时钟节拍等核心操作。
3. 实现基于斜堆的 Stride 调度器，处理优先级、时间片及无符号整数溢出等问题，观察不同优先级进程获得 CPU 时间的情况。
4. 在原有调度框架基础上实现 FIFO、SJF、静态优先级和 HRRN 调度算法，通过实际运行测试比较不同算法的响应时间、周转时间和吞吐率等指标。

---

## 二、实验环境

| 成员 | AI 编程工具 | 底层模型 |
|------|------------|---------|
| 2512607-董语晗 | ChatGPT（项目工作区） | GPT-6.2 |
| 2510720-董隽仪 | ChatGPT（项目工作区） | GPT-6.2 |
| 2513328-何妍希 | ChatGPT（项目工作区） | GPT-6.2 |

使用的实验环境如下：

| 项目 | 内容 |
|------|------|
| 宿主操作系统 | Windows |
| Linux 环境 | WSL |
| 目标体系结构 | RISC-V 64 位 |
| 交叉编译工具 | riscv64-unknown-elf-gcc |
| 仿真工具 | QEMU（qemu-system-riscv64） |
| 调试工具 | gdb-multiarch |
| 构建及测试工具 | GNU Make、Python 3 |
| 项目框架 | ucore Lab6 |

---

## 三、实验整体逻辑分析

### 2.1 本章节的逻辑主线

本章以处理器调度为核心。在前序实验中，ucore 已经具备物理内存管理、虚拟内存管理和进程管理等基本功能，并能够切换不同进程。但原有的简单调度方式没有充分区分不同进程对处理器时间的需求，不便于进一步扩展调度算法。

Lab6 对调度部分进行了抽象，将调度机制与调度策略分离。通用的 sched.c 负责管理运行队列以及执行进程切换，而具体调度类只需要按照统一接口实现进程的组织与选择。通过这一设计，操作系统可以在不重新编写整个调度流程的情况下切换不同的调度算法。

本实验首先完善调度器使用的公共数据和时钟中断处理机制，然后实现 RR 调度算法，在此基础上进一步实现基于优先级的 Stride 调度算法。扩展练习则利用相同的接口实现其他调度策略，并通过统一的测试用例比较其性能，使整个实验形成从调度框架到具体算法再到性能验证的完整过程。

### 2.2 功能的逐步实现

1. **完善调度框架。** 首先初始化进程控制块中的运行队列指针、链表节点、斜堆节点、时间片和优先级等字段，同时将时钟中断的节拍交给当前调度类处理。该部分为后续算法提供公共基础。
2. **实现 RR 调度。** 使用双向链表组织可运行进程，在时间片耗尽后重新选择队首进程，使多个进程能够轮流使用 CPU。
3. **实现 Stride 调度。** 在已有调度框架上引入 stride 和优先级，使用斜堆快速取得最小 stride 的进程，实现按权重分配 CPU 时间的调度策略。
4. **扩展其他调度策略并测试。** 在不重新实现进程切换的前提下，增加 FIFO、SJF、静态优先级和 HRRN 调度算法，同时实现统一测试接口，对不同策略的实际运行性能进行定量比较。

整个实验按上述顺序进行，是因为任何具体调度算法都依赖公共的进程状态、调度接口与时钟中断机制。只有在这些基础功能正确运行之后，才能对不同策略的性能进行有效比较。

---

## 四、实验内容与实现

### 功能模块一：调度器框架准备、代码更新与理解

**负责人：** 2512607-董语晗

#### 模块功能描述

需要修改的函数为：

```c
static struct proc_struct *alloc_proc(void);
void interrupt_handler(struct trapframe *tf);
```

`alloc_proc()` 为新建进程建立确定的调度初始状态；`interrupt_handler()` 在定时中断中重设时钟、累计节拍，并调用统一调度接口。

#### 任务一：更新进程控制块初始化

实际 `proc_struct` 中的 `lab6_run_pool` 是嵌入式 `skew_heap_entry_t`，不是指针。`skew_heap_init(skew_heap_entry_t *a)` 将节点的父、左、右指针置空，因此传入字段地址即可，无需额外分配内存。

在原有 `if (proc != NULL)` 分支末尾增加：

```c
proc->rq = NULL;
list_init(&(proc->run_link));
proc->time_slice = 0;
skew_heap_init(&(proc->lab6_run_pool));
proc->lab6_stride = 0;
proc->lab6_priority = 1;
```

| 字段          | 初始状态及原因                           |
| ------------- | ---------------------------------------- |
| rq            | NULL，尚未归属运行队列                   |
| run_link      | 自环链表节点，可供后续入队使用           |
| time_slice    | 0，由调度器入队逻辑分配有效时间片        |
| lab6_run_pool | 初始化嵌入式斜堆节点，避免使用未定义指针 |
| lab6_stride   | 0，建立初始调度进度                      |
| lab6_priority | 1，提供默认非零优先级                    |

原有 `PROC_UNINIT`、PID、内核栈、地址空间、上下文、父子关系及链表字段的初始化保持不变。分配失败时直接返回 NULL，成功时返回完整初始化的 PCB。初始化过程没有入队、增加队列进程数或提前设置 `PROC_RUNNABLE`。

#### 任务二：更新时钟中断处理

`clock.c` 将 `ticks` 定义为 `volatile size_t`。`clock_set_next_event()` 使用 SBI 设置下一次时钟事件。已有 `clock.h`、`proc.h` 和 `sched.h` 已提供本次更新需要的声明，无需增加头文件。

最终时钟分支为：

```c
case IRQ_S_TIMER:
    clock_set_next_event();
    ticks++;
    if (current != NULL) {
        sched_class_proc_tick(current);
    }
    break;
```

重设定时器和计数不依赖 `current`，保证初始化期间也能正常维护时钟；仅调度节拍调用受空指针检查保护。即使当前进程为 idleproc，也会进入统一接口，由框架处理空闲进程。

旧时钟分支的直接设置 `need_resched` 和测试输出、测试关机逻辑被移除，避免绕过时间片策略或提前终止后续调度实验。

#### 最终提示词

##### 任务一提示词

```text
[PROMPT]
请完成 ucore Lab 6 功能模块一的任务一：更新进程控制块初始化。

先阅读 kern/process/proc.c 中已有的 alloc_proc()，以及kern/process/proc.h 中 struct proc_struct 的实际定义，在标有以下注释的位置完成调度字段初始化：
//lab6 function1-1 YOUR CODE update alloc_proc

本次只完成 alloc_proc() 的 Lab 6 更新，不实现或修改 RR、Stride调度算法，也不修改其他函数。

[RELY]
请根据工程中的实际定义使用以下结构和接口：

struct proc_struct：
rq、run_link、time_slice、lab6_run_pool、
lab6_stride、lab6_priority。
list_init()：初始化进程的运行队列链表节点。
skew_heap_init()：初始化进程的斜堆节点。
当前 alloc_proc() 已有的内存分配、失败处理和前序字段初始化。
请先确认 lab6_run_pool 的类型、skew_heap_init() 的参数形式,以及调度器对这些字段的使用方式，不要根据其他版本代码猜测接口。

[SPECIFICATION]

保留前序实验对 PCB 所有已有字段的初始化，不删除或改写这些逻辑。
仅在 PCB 分配成功的分支中初始化 Lab 6 新增字段：
rq = NULL，表示进程尚未归属任何运行队列；
使用 list_init() 初始化 run_link；
time_slice = 0，由调度器在入队时分配有效时间片；
使用 skew_heap_init() 初始化 lab6_run_pool；
lab6_stride = 0；
lab6_priority = 1，作为默认的非零优先级。
初始化时不得把进程插入任何运行队列，不得改变队列进程数量，不得提前将新进程设为 PROC_RUNNABLE。
保持 alloc_proc() 的原有返回语义：
分配失败返回 NULL，成功返回初始化完成的 PCB。
不额外分配运行队列或斜堆节点；使用 PCB 中已有的嵌入字段。
如果实际结构定义或接口与上述描述不一致，请先指出差异，再依据本工程的实际接口给出最小修改，不自行修改头文件。
[VERIFY]

检查新增字段均已初始化，且不存在空指针解引用。
检查 run_link 和 lab6_run_pool 均通过对应接口初始化。
检查前序字段初始化与分配失败路径保持完整。
输出修改后的 alloc_proc()，简要说明六个字段初始值的意义，并报告实际执行的验证命令和结果。
```

##### 任务二提示词

```text
[PROMPT]
请完成 ucore Lab 6 功能模块一的任务二：更新时钟中断处理，将时钟节拍接入统一调度器框架。

先阅读 kern/trap/trap.c 中已有的 interrupt_handler()，在标有以下注释的位置完成 Lab 6 更新：
//lab6 function1-2 YOUR CODE update interrupt_handler

本次只修改 IRQ_S_TIMER 分支中与 Lab 6 更新有关的代码，保留实验三已有的其他中断处理逻辑，不实现具体调度算法，不修改其他部分代码。

[RELY]
请先阅读并确认本工程中的以下接口和调用关系：

interrupt_handler() 和 IRQ_S_TIMER 分支；
clock_set_next_event() 及 ticks 的实际定义；
current 的声明和进程结构；
sched_class_proc_tick(struct proc_struct *proc) 的声明与实现；
trap() 或相应异常返回路径中对 need_resched 的检查及 schedule() 调用。
使用工程现有头文件和调度接口；如需补充头文件，只添加必要的 include，不要修改其他文件或更改接口定义。

[SPECIFICATION]

每次收到 IRQ_S_TIMER 时，调用现有时钟接口设置下一次时钟事件，确保定时中断能够持续触发。
将全局时钟计数 ticks 增加一次，不得重复计数。
当 current != NULL 时，调用：sched_class_proc_tick(current);将时钟节拍交给统一调度框架。
当 current == NULL 时跳过调度节拍调用，避免内核初始化阶段访问无效进程；下一次时钟事件设置和 ticks 更新仍应正常执行。
不在 interrupt_handler() 中直接递减 time_slice，不直接调用 RR_proc_tick 或 stride_proc_tick，不操作运行队列，也不直接写入某种算法的调度规则。
如果旧时钟分支中存在用于前序实验的直接设置 need_resched、直接调度或测试性终止逻辑，请结合实际代码判断；
将本次时间片调度职责统一交给 sched_class_proc_tick，避免重复处理；保留与本次更新无冲突的其他必要逻辑。
不在此次更新中新增直接调用 schedule() 的逻辑。
保留工程已有的异常返回路径对 need_resched 的处理方式。
保留其他中断原因的 case、默认异常处理以及正确的 break，不造成分支贯穿。
调度框架应自行处理 idleproc 的特殊情况；不在中断分支中自行绕过 current == idleproc 的节拍调用。
[VERIFY]

检查定时器重设、ticks 递增及调度框架节拍调用每次各执行一次。
检查 current 为 NULL 时不会调用 sched_class_proc_tick。
检查其他中断分支未被修改，且没有写死 RR 或 Stride。
检查并说明：
IRQ_S_TIMER → sched_class_proc_tick(current)
→ 当前调度类 proc_tick → need_resched
→ 既有异常返回路径调用 schedule()的衔接关系，以实际代码为准。
输出修改后的 IRQ_S_TIMER 分支、必要的头文件变更，并报告实际执行的验证命令和结果，不声称未执行的测试通过。
```

#### 实现迭代过程

准备阶段发现前序代码遗漏，先补齐进程管理、系统调用入口和异常处理辅助函数。任务一随后只增加六个字段初始化。任务二发现当前文件缺少中断函数，采用旧实验实现恢复其他分支后更新时钟逻辑。最终静态检查符合两项任务要求。

#### 任务三：理解调度器框架的实现

##### 1. 调度类结构体分析

| 成员      | 作用与调用时机                                  |
| --------- | ----------------------------------------------- |
| name      | 标识算法，初始化时输出                          |
| init      | sched_init() 中初始化当前算法使用的运行队列     |
| enqueue   | 进程唤醒或可运行进程重新排队时维护队列          |
| dequeue   | 选中进程准备运行时将其移出队列                  |
| pick_next | 按算法策略选择下一个进程，空队列返回 NULL       |
| proc_tick | 接收时钟节拍，处理时间片并按需设置 need_resched |

函数指针使公共流程只依赖统一接口。切换策略时可以替换调度类对象，公共代码无需了解链表轮转或斜堆比较规则。

##### 2. 运行队列结构体分析

lab5 的前序简单调度主要遍历全局 `proc_list`，run_queue 主要记录进程集合。Lab 6 的 `run_queue` 则专门表达可运行进程的调度状态：`run_list` 支持 RR 链表，`lab6_run_pool` 支持 Stride 斜堆，`proc_num` 记录队列数量，`max_time_slice` 指定时间片上限。

链表便于队尾入队与队首选取；斜堆便于选择 stride 最小的进程。两种结构用于支持不同算法，并不意味着同一进程必须同时加入两种容器。全局进程链表与运行队列也不能混为一谈，睡眠、僵尸进程不应参与可运行队列选择。

##### 3. 框架函数及当前工程的实现状态

与Lab 5直接遍历全局进程链表选择可运行进程的方式相比，Lab 6 通过 `struct sched_class` 提供的函数指针，将公共调度流程与具体调度策略分离。

**（1）`sched_init()`：通过调度类接口初始化具体算法。**

`sched_init()` 首先初始化定时器链表，再根据编译宏选择调度类。当前版本默认选择 `stride_sched_class`；定义`LAB6_SCHED_RR` 时选择 RR 对应的 `default_sched_class`，还可以通过其他宏选择 FIFO、SJF、Priority 或 HRRN。

随后，函数将 `rq` 指向静态运行队列 `__rq`，设置 `max_time_slice = MAX_TIME_SLICE`，并调用：

```c
sched_class->init(rq);
```

因此，框架只负责选择算法、关联运行队列和设置公共参数，具体队列结构的初始化交给调度类。例如，RR 初始化链表，Stride 初始化斜堆，`sched_init()` 无需了解这些内部细节。

**（2）`wakeup_proc()`：将状态转换与具体入队操作分离。**

Lab 5中，将进程设置为 `PROC_RUNNABLE` 后，调度器便可以通过扫描全局进程链表发现它。Lab 6 使用独立的运行队列，因此唤醒进程时还需要将其加入调度队列。

`wakeup_proc()` 在关闭本地中断的临界区内检查进程状态，将非可运行进程设置为 `PROC_RUNNABLE`，清除 `wait_state`，并在该进程不是当前进程时调用：

```c
sched_class_enqueue(proc);
```

该封装最终调用 `sched_class->enqueue(rq, proc)`，同时排除空闲进程 `idleproc`。当前进程不在唤醒路径中入队，而是在后续 `schedule()` 中按状态处理；已经可运行的进程只输出警告，避免重复执行入队操作。

这样，`wakeup_proc()` 只负责唤醒的公共语义，具体采用链表还是斜堆、如何维护队列数量和时间片，由对应调度算法负责。

**（3）`schedule()`：通过统一接口完成重新排队、选择和出队。**

前序版本的 `schedule()` 从当前进程之后开始遍历 `proc_list`，直接选择遇到的可运行进程，选择规则与公共流程耦合。Lab 6 将其改为以下过程：

1. 关闭本地中断，清除当前进程的 `need_resched`。
2. 如果当前进程仍为 `PROC_RUNNABLE`，调用 `sched_class_enqueue(current)` 重新排队；封装函数会排除 `idleproc`。
3. 调用 `sched_class_pick_next()`，由当前调度类决定下一运行进程。
4. 若选到进程，则调用 `sched_class_dequeue(next)` 将其出队；队列为空时选择 `idleproc`。
5. 增加所选进程的运行次数；若它与当前进程不同，则通过 `proc_run(next)` 切换执行。
6. 恢复原有中断状态。

这种实现使 `schedule()` 不再直接规定“选择哪个进程”，RR 可以选择链表队首，Stride 可以选择 stride 最小的进程，两者共享相同的公共调度流程。

三个函数共同实现了机制与策略的分离：`sched_init()` 负责建立调度类关联，`wakeup_proc()` 负责状态转换和统一入队，`schedule()` 负责组织一次调度及进程切换；队列维护和进程选择规则则封装在具体调度类中。因此，切换算法主要需要更换调度类对象，而不必改写唤醒和调度的公共流程。

##### 4. 调度类初始化流程

内核启动后，`kern_init()` 依次完成物理内存、中断向量和虚拟内存初始化，然后调用 `sched_init()`，再执行 `proc_init()`、`clock_init()` 和中断使能，最后进入 `cpu_idle()`。调度器先于进程创建和时钟中断启用完成初始化，保证后续入队和节拍处理能够使用有效的调度接口。

`sched_init()` 首先初始化定时器链表，再根据编译宏选择调度类。最新版本默认使用 `stride_sched_class`；定义 `LAB6_SCHED_RR` 时，执行：

```c
sched_class = &default_sched_class;
```

`default_sched_class` 是 RR 算法提供的调度类对象，其中保存 RR 各接口的函数指针。框架随后关联静态运行队列 `__rq`，设置最大时间片，并调用 `sched_class->init(rq)`。因此，RR 通过调度类对象与框架建立关联，而非由框架直接调用固定的 RR 函数。

##### 5. 进程调度流程

```mermaid
flowchart TD
    A[时钟中断 IRQ_S_TIMER] --> B[重设定时器，ticks 加一]
    B --> C{current 是否有效}
    C -->|否| Z[返回]
    C -->|是| D[sched_class_proc_tick]
    D --> E{是否为 idleproc}
    E -->|是| F[设置 need_resched]
    E -->|否| G[当前调度类 proc_tick]
    G --> H[更新时间片，耗尽时设置 need_resched]
    F --> I[返回 trap]
    H --> I
    I --> J{返回用户态且 need_resched}
    J -->|是| K[schedule]
    J -->|否| Z
    W[cpu_idle 检查到 need_resched] --> K
    K --> L[清除 need_resched]
    L --> M[当前进程仍可运行时调用 enqueue，排除 idleproc]
    M --> N[调用 pick_next]
    N --> O{是否选到进程}
    O -->|是| P[调用 dequeue]
    O -->|否| Q[选择 idleproc]
    P --> R[增加 runs，必要时调用 proc_run 切换]
    Q --> R
```

`need_resched` 表示当前进程需要重新调度，但设置该标志不会立即切换进程。普通进程由调度类的 `proc_tick()` 根据时间片状态设置标志；空闲进程由框架直接设置。`trap()` 在返回用户态前检查该标志，空闲循环也会检查它。`schedule()` 开始时清除标志，再通过统一接口完成重新排队、选择和出队。

##### 6. 调度算法切换机制

添加新算法时，主要需要：

- 实现 `init`、`enqueue`、`dequeue`、`pick_next` 和 `proc_tick`，并定义对应的 `struct sched_class` 对象。
- 在头文件中声明该对象，确保实现文件参与 Makefile 编译。
- 在 `sched_init()` 中增加选择分支；若算法需要新增进程字段，还需在 PCB 中定义并初始化。

最新版本已经支持通过编译宏切换算法：定义 `LAB6_SCHED_RR` 时使用 RR，未指定其他选择宏时默认使用 Stride。

框架通过函数指针调用算法接口，`wakeup_proc()` 和 `schedule()` 无需了解链表、斜堆或具体选择规则。因此，只要新算法遵守相同接口和队列状态约定，就能复用已有的时钟处理、进程唤醒和上下文切换流程。

### 功能模块二：Round Robin 调度算法

**负责人：** 2510720-董隽仪

#### 模块功能描述

**需要实现或修改的函数**

```c
// kern/schedule/default_sched.c
static void RR_init(struct run_queue *rq);
static void RR_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void RR_dequeue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *RR_pick_next(struct run_queue *rq);
static void RR_proc_tick(struct run_queue *rq, struct proc_struct *proc);

// kern/schedule/sched.c
void schedule(void);
```

在 `kern/schedule/default_sched.c` 中定义 `struct sched_class default_sched_class`，将五个 RR 接口注册到调度框架。此次运行由 `sched_init()` 选择 `default_sched_class`。

**功能说明**

本模块实现单核 ucore 的时间片轮转调度。可运行进程进入队尾，调度器从队首选择下一进程。时钟中断通过功能模块一接入的 `sched_class_proc_tick(current)` 消耗当前进程的剩余时间片。时间片耗尽后，当前进程被标记为需要重新调度。它在调度时如果仍然可运行，就回到队尾，等待下一次获得 CPU。

本模块同时把前序实验的 `schedule()` 接入 Lab 6 的调度框架。这样，进程被唤醒时的入队、时钟节拍处理和下一进程的选择使用同一个调度类和同一套运行队列状态。

#### 最终提示词

````markdown
[PROMPT]
**任务**：在给定的 RISC-V ucore Lab 6 项目中完成 Round Robin（RR）时间片轮转调度。补全 kern/schedule/default_sched.c 中 lab6 function2 标记处的 RR 实现，并在 kern/schedule/sched.c 中更新仍沿用前序实验进程表扫描方式的 schedule()，使内核实际按 RR 运行队列调度进程。

**操作要求**：必须在项目中修改实际文件，并按照工程中的声明和字段完成实现。RR 实现放在 default_sched.c 的任务标记处，通用调度流程的改动放在 sched.c 的 schedule() 中。保留 sched_init() 对 RR 的绑定、wakeup_proc() 的唤醒逻辑、模块一的进程初始化和时钟中断处理。改动范围限于这两个调度文件中与 RR 实现和接入有关的内容。

**输出要求**：按下列上下文、接口清单和行为规格完成代码，说明修改位置及各接口的职责。验证空队列、队尾入队与队首选择、出队后的状态、时间片耗尽后的重新调度和空闲进程处理。按当前环境报告编译、QEMU 和课程测试的实际结果。

[RELY]
使用工程中已有的定义，下面的声明和字段用于说明上下文。

- kern/schedule/sched.h 中定义了 MAX_TIME_SLICE，值为 5，每个单位对应一个时钟节拍。
- struct run_queue 的现有字段如下。

```c
struct run_queue
{
    list_entry_t run_list;
    unsigned int proc_num;
    int max_time_slice;
    skew_heap_entry_t *lab6_run_pool;
};
```

- struct sched_class 提供 name 及 init、enqueue、dequeue、pick_next、proc_tick 五个函数指针。kern/schedule/default_sched.h 已声明 extern struct sched_class default_sched_class。
- kern/process/proc.h 中与本模块有关的进程字段为 state、runs、need_resched、rq、run_link 和 time_slice。PROC_RUNNABLE 表示进程可运行。alloc_proc() 已将新进程的 rq 置空、初始化 run_link，并将 time_slice 置为 0。
- libs/list.h 提供 list_init()、list_add_before()、list_del_init()、list_next() 和 list_empty()。le2proc(le, run_link) 可以通过链表节点取得对应的进程控制块。使用工程提供的 assert() 检查队列状态。
- sched.c 已维护全局运行队列，并提供 sched_class_enqueue()、sched_class_pick_next() 和 sched_class_dequeue()。入队包装函数会跳过 idleproc。可使用 current、idleproc、proc_run() 及 local_intr_save()、local_intr_restore()。
- 模块一已在 IRQ_S_TIMER 分支递增时钟计数，并在 current 有效时调用 sched_class_proc_tick(current)。trap() 会在返回用户态前检查当前进程的 need_resched。

[GUARANTEE]
必须实现或修改以下接口及调度类对象。

```c
// 在 kern/schedule/default_sched.c 中实现并定义 RR 调度类对象。
static void RR_init(struct run_queue *rq);
static void RR_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void RR_dequeue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *RR_pick_next(struct run_queue *rq);
static void RR_proc_tick(struct run_queue *rq, struct proc_struct *proc);
// 定义 default_sched_class，类型为 struct sched_class，名称字段为 "RR_scheduler"。

// 在 kern/schedule/sched.c 中更新。
void schedule(void);
```

函数签名须与现有调度接口一致。模块内如需辅助函数，将其声明为 static。

[SPECIFICATION]
## RR_init

**Pre-Condition**：rq 指向待初始化的运行队列，框架可以预先设定时间片上限。

**Post-Condition**：运行链表为空，proc_num 为 0，Stride 使用的斜堆根指针为空，队列具备有效的时间片上限。已有正值时保留该上限，未设定有效值时使用 MAX_TIME_SLICE。

## RR_enqueue

**Pre-Condition**：rq 已初始化，框架传入可运行且尚未入队的进程，进程的 run_link 已初始化。

**Post-Condition**：进程位于队尾，proc->rq 指向该队列，proc_num 加一，其他进程的相对顺序保持不变。

**Case 1**：剩余时间片小于等于 0 或超过队列上限时，以队列的最大时间片重新分配。

**Case 2**：剩余时间片在有效范围内时保留已有值，使提前让出 CPU 的进程可以继续使用剩余时间片。

**Requirements**：通过队列归属和链表节点状态识别重复入队，在改动队列前触发断言。

## RR_dequeue

**Pre-Condition**：指定进程属于 rq，且其链表节点已在队列中。

**Post-Condition**：指定进程已出队，run_link 恢复为独立节点，proc->rq 置空，proc_num 减一。其余进程的相对顺序保持不变。

**Requirements**：修改前检查队列归属、节点状态和进程数，避免错误出队与计数下溢。

## RR_pick_next

**Pre-Condition**：rq 已初始化。

**Post-Condition**：只返回候选进程，出队工作由调度框架负责。

**Case 1**：队列非空时返回队首进程。

**Case 2**：队列为空时返回 NULL，由调度框架选择空闲进程。

## RR_proc_tick

**Pre-Condition**：proc 是调度框架传入的当前普通进程。

**Post-Condition**：剩余时间片为正时消耗一个节拍。一旦时间片耗尽，设置 need_resched，请求在适当的调度点重新选择进程。

**Requirements**：时间片到 0 后停止递减。节拍接口只维护时间片和标记，进程切换由通用调度流程完成。

## default_sched_class

**Post-Condition**：调度类的名称为 RR_scheduler，五个函数指针分别绑定本模块实现的初始化、入队、出队、选择和节拍处理函数。

## schedule

**Pre-Condition**：调度器已完成初始化，current 与 idleproc 有效。

**Post-Condition**：清除当前进程的本次重调度请求，通过当前调度类选出下一进程。更新被选中进程的 runs，仅在选中进程与当前进程不同时切换上下文。

**Case 1**：当前普通进程仍可运行时，将它重新纳入调度队列。睡眠或已退出的进程跳过入队，空闲进程由既有的入队包装函数跳过。

**Case 2**：选到候选进程时，交给调度类将其移出等待队列。没有候选进程时，选择 idleproc。

**Requirements**：沿用本地中断状态保存与恢复机制保护调度过程。通过已有的调度类包装接口维护队列，使 RR 和后续 Stride 共用同一个 schedule()。
````

#### Lab 5 与 Lab 6 的 `schedule()` 对比

Lab 5 的 `schedule()` 沿全局进程表 `proc_list` 查找第一个 `PROC_RUNNABLE` 进程。当前进程为 `idleproc` 时从表头开始查找，否则从当前进程的下一项开始。Lab 6 的同名函数改为调用调度类接口，按当前策略将仍可运行的普通进程重新入队、选择下一进程，并在它运行前将其出队。队列为空时运行 `idleproc`。

这一改动是因为 Lab 6 的 `wakeup_proc()` 已通过调度类把被唤醒的进程加入运行队列。继续沿用旧的扫描方式会按全局进程表的顺序选人，RR 的队尾入队和队首选择规则无法落实。此外，被选中的进程可能仍留在等待队列里，使 `run_link`、`rq` 和 `proc_num` 与实际的运行状态不一致。改用统一接口之后，通用调度流程可以同时支持 RR 和后续的 Stride。

#### RR 接口实现及边界处理

| 接口             | 实现与边界处理                                               |
| ---------------- | ------------------------------------------------------------ |
| `RR_init()`      | 使用 `list_init()` 把头节点的前后指针都指向自身，建立空的循环双向链表，`proc_num` 置零，斜堆根指针置空。队列尚无有效的时间片上限时使用 `MAX_TIME_SLICE`。 |
| `RR_enqueue()`   | 检查进程的 `rq` 为空且 `run_link` 是独立节点，用断言防止重复入队。循环链表头节点的前一个位置就是队尾，所以 `list_add_before(&rq->run_list, &proc->run_link)` 会把进程追加到队尾。随后同步更新 `proc->rq` 和 `proc_num`。时间片耗尽或越界时补发，仍有效时保留。 |
| `RR_dequeue()`   | 检查队列归属、链表节点和计数后，用 `list_del_init()` 摘下节点并恢复其独立状态，同时清空 `proc->rq`、减少队列计数。这样该进程以后还可以安全地再次入队。 |
| `RR_pick_next()` | 空队列返回 `NULL`。队列非空时用 `list_next()` 读取头节点之后的第一个节点，再用 `le2proc()` 取得对应的进程控制块。选中进程的出队由 `schedule()` 负责。 |
| `RR_proc_tick()` | 剩余时间片大于 0 时减一。时间片耗尽便设置 `need_resched`，避免时间片持续减成负数。内核在准备返回用户态时检查这个标志，随后进入 `schedule()`。 |

`sched_init()` 通过 `default_sched_class` 绑定这些接口。入队包装函数会跳过 `idleproc`，`schedule()` 在队列为空时才选择它。空闲进程遇到时钟节拍时，`sched_class_proc_tick()` 直接设置它的 `need_resched`。当前普通进程若处于睡眠或退出状态，也会跳过重新入队。

#### 实现结果

##### `make grade` 评分结果

完成 RR 和 Stride 后，使用以下命令运行课程评分。

```bash
make grade GDB=/tmp/lab6-gdb
```

评分输出中的关键结果如下

```text
RR Scheduler: OK
Stride Scheduler: OK
check output: OK
Total Score: 60/60
```

`RR Scheduler: OK` 表明本模块的 RR 测试通过，取得该项的 10 分。

##### QEMU 观察到的调度现象

在QEMU中启动RR调度器并运行`priority`测试程序。五个子进程优先级分别设置为 1 至 5，执行相同的循环任务。它们的循环计数 `acc` 在 1000000 到 1008000 之间，最大值比最小值高 0.8%。程序以第一个子进程的循环计数为基准计算整数比值，输出 `sched result: 1 1 1 1 1`。本次用循环次数间接比较各进程获得的 CPU 执行机会。五个子进程虽然优先级不同，执行进度却很接近，符合 RR 的轮转特点。RR 按就绪队列的顺序选择进程，仍可运行的进程用完时间片后回到队尾。

#### Round Robin 的优缺点与时间片大小的影响

RR 的队列操作简单。在本实验中，入队、指定节点出队和取队首都只需要常数时间。每个持续可运行的普通进程按队列顺序轮流获得 CPU，可以避免单个计算密集型进程长期独占 CPU，适合希望多个任务都有机会及时运行的场景。

标准 RR 对可运行进程采用相同的时间片，无法体现不同优先级或任务紧迫程度。就绪进程较多时，一个进程需要等待前面的进程依次获得 CPU。时间片越大，这种等待越明显，交互任务的响应可能变慢。时间片过小会增加进程切换的频率，使保存和恢复上下文等操作占用更大比例的 CPU 时间。本实验将时间片上限设为 5 个时钟节拍。

#### 拓展思考

**支持优先级的 RR**

在提示词的 `[PROMPT]` 中明确“优先级用于选择队列，同一优先级内仍执行 RR”，在 `[RELY]` 中给出已有的 `lab6_priority` 字段和预期的优先级规则。在 `[SPECIFICATION]` 中要求按优先级维护就绪队列。调度时从优先级最高的非空队列选择队首进程，同一优先级内继续按时间片轮转。提示词还应规定低优先级进程等待过久时如何获得运行机会。

**多核调度**

本次实现只支持单核，使用全局的 `current`、`idleproc` 和一个运行队列，通过关闭本地中断保护调度操作，这种保护只对当前核心生效。

如果扩展到多核，提示词中应明确每个核心保存自己的当前进程与空闲进程，明确运行队列的归属，并用锁保护并发入队和出队，保证同一进程同一时刻只能由一个核心执行。还要规定各核心怎样更新本核的剩余时间片、怎样通知目标核心处理跨核唤醒，以及何时进行进程迁移和负载均衡。

### 功能模块三：Stride Scheduling 调度算法

**负责人：** 2513328-何妍希

#### 模块功能描述

**需要实现/修改的函数：**

```c
static int proc_stride_comp_f(void *a, void *b);
static void stride_init(struct run_queue *rq);
static void stride_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void stride_dequeue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *stride_pick_next(struct run_queue *rq);
static void stride_proc_tick(struct run_queue *rq, struct proc_struct *proc);
```

此外，需要定义 stride_sched_class，并在 sched_init() 中将其设置为当前调度类。

**功能说明：**

Stride Scheduling 是一种比例份额调度算法，通过进程优先级决定进程每次被调度后 stride 的增长量。优先级较高的进程增长较慢，更容易再次成为 stride 最小的进程，从而在长期运行中获得较多的 CPU 时间。

本模块使用 ucore 已有的斜堆实现优先队列，避免每次调度都遍历整个运行队列。调度框架通过统一的 sched_class 接口调用 Stride 的相应函数，再根据返回结果完成实际进程切换。空闲进程的处理仍由通用调度框架负责，不在 Stride 模块中重复实现。

#### Spec 的设计

在设计提示词之前，首先阅读 sched.h、proc.h、sched.c、default_sched_stride.c 以及 libs/skew_heap.h，明确已有数据结构、函数签名以及各函数之间的调用顺序。随后将实现要求划分为以下几个部分：

| Spec 项目 | 具体约束 |
|-----------|----------|
| 输入与接口 | 使用框架给出的六个静态函数及 stride_sched_class，不改变其签名 |
| 运行队列 | 使用 lab6_run_pool 斜堆组织进程，正确维护 rq 与 proc_num |
| 调度规则 | 选取 stride 最小的进程，按优先级计算步长并更新 stride |
| 时间片管理 | 入队时检查时间片有效性；时间片耗尽时设置 need_resched |
| 边界处理 | 处理空队列、零优先级、异常大优先级、无符号整数回绕及重复入队 |
| 模块交互 | 遵循 schedule() 先 pick_next、后 dequeue 的调用顺序，不修改既有 RR 算法 |
| 验证要求 | 编译通过，运行 priority.c，观察 CPU 时间分配，并通过自动评分 |

#### 最终提示词

````markdown
[PROMPT]
**任务**：修改 kern/schedule/default_sched_stride.c，实现 Stride Scheduling 调度模块；修改 kern/schedule/sched.c 中的 sched_init()，选择 Stride 调度器。

**操作要求**：必须在项目中修改实际文件。保留原有代码，只在 //lab6 function3 YOUR CODE 标记处补全 Stride 调度模块，并将 YOUR CODE 替换为学号 2513328。保留 RR 调度器和其他组员已实现的功能。

**输出要求**：直接进行文件操作，以 [RELY]、[GUARANTEE]、[SPECIFICATION] 所列工程真实接口和行为规格为准。提供编译、priority.c 运行和自动评分验证方法，不引入无关功能。

[RELY]
以下为工程中与本模块相关的真实定义和接口；proc_struct 只摘录相关字段，不重新定义结构体。

```c
/* kern/schedule/sched.h */
#define MAX_TIME_SLICE 5

struct run_queue {
    list_entry_t run_list;
    unsigned int proc_num;
    int max_time_slice;
    skew_heap_entry_t *lab6_run_pool;
};

struct sched_class {
    const char *name;
    void (*init)(struct run_queue *rq);
    void (*enqueue)(struct run_queue *rq, struct proc_struct *proc);
    void (*dequeue)(struct run_queue *rq, struct proc_struct *proc);
    struct proc_struct *(*pick_next)(struct run_queue *rq);
    void (*proc_tick)(struct run_queue *rq, struct proc_struct *proc);
};

/* kern/process/proc.h：struct proc_struct 相关字段 */
volatile bool need_resched;
struct run_queue *rq;
list_entry_t run_link;
int time_slice;
skew_heap_entry_t lab6_run_pool;
uint32_t lab6_stride;
uint32_t lab6_priority;

#define le2proc(le, member)     to_struct((le), struct proc_struct, member)

/* libs/skew_heap.h */
struct skew_heap_entry {
    struct skew_heap_entry *parent, *left, *right;
};
typedef struct skew_heap_entry skew_heap_entry_t;
typedef int (*compare_f)(void *a, void *b);

static inline void skew_heap_init(skew_heap_entry_t *a);
static inline skew_heap_entry_t *skew_heap_insert(
    skew_heap_entry_t *a, skew_heap_entry_t *b, compare_f comp);
static inline skew_heap_entry_t *skew_heap_remove(
    skew_heap_entry_t *a, skew_heap_entry_t *b, compare_f comp);

/* libs/list.h */
static inline void list_init(list_entry_t *elm);

/* kern/schedule/default_sched.h */
extern struct sched_class default_sched_class;
extern struct sched_class stride_sched_class;

/* kern/schedule/sched.h */
void sched_init(void);
void wakeup_proc(struct proc_struct *proc);
void schedule(void);
void sched_class_proc_tick(struct proc_struct *proc);
```

- alloc_proc() 已初始化 rq、run_link、斜堆节点、时间片及调度参数，初始 stride 为 0，优先级为 1。
- skew_heap_merge() 通过 comp(a, b) == -1 判断先后，比较器必须返回 -1、0 或 1。
- schedule() 在 pick_next() 返回非空进程后立即调用 dequeue()，再执行进程切换；空闲进程不进入普通运行队列。
- 已有 assert() 可用于检查状态。运行队列操作由通用框架在关闭本地中断的条件下执行。

[GUARANTEE]
必须实现或修改的主要接口：

```c
static int proc_stride_comp_f(void *a, void *b);
static void stride_init(struct run_queue *rq);
static void stride_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void stride_dequeue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *stride_pick_next(struct run_queue *rq);
static void stride_proc_tick(struct run_queue *rq, struct proc_struct *proc);
void sched_init(void);
```

必须定义 struct sched_class stride_sched_class，名称为 stride_scheduler，注册五项调度操作。sched_init() 仅切换调度类，保留其他初始化行为。允许增加必要的内部宏定义 BIG_STRIDE 和 static 辅助函数，不改变已有公开接口。

[SPECIFICATION]

## proc_stride_comp_f

**Pre-Condition**:
- a、b 均指向有效的进程斜堆节点，stride 为 32 位无符号整数。
- 参与比较的理论 stride 差值处于有符号 32 位整数的有效范围内。

**Post-Condition**:
- 返回两个进程 stride 的相对顺序，不修改进程或队列状态。

  **Case 1**:
  - a 对应进程的 stride 较小，返回 -1。

  **Case 2**:
  - 两者 stride 相等，返回 0。

  **Case 3**:
  - a 对应进程的 stride 较大，返回 1；发生整数回绕时，根据有效的相对差值确定顺序。

**Requirements**:
- 比较结果严格为 -1、0 或 1。
- 最大步长取 0x7FFFFFFF，以满足有界 stride 差值的比较要求。

## stride_init

**Pre-Condition**:
- rq 指向待初始化的有效运行队列。

**Post-Condition**:
- 链表头有效，斜堆根指针为空，进程数为 0，最大时间片为合法正值。

  **Case 1**:
  - 框架已设置有效最大时间片时保留该值。

  **Case 2**:
  - 最大时间片未设置或无效时，采用框架规定的默认最大时间片。

## stride_enqueue

**Pre-Condition**:
- rq 已初始化，proc 是可运行进程，当前不属于任何运行队列，其斜堆节点有效。

**Post-Condition**:
- proc 恰好入队一次，斜堆按 stride 排序，队列指针及进程数量与实际状态一致；已有 stride 保持不变。

  **Case 1**:
  - 剩余时间片有效时保留其值。

  **Case 2**:
  - 时间片耗尽或者超过最大时间片时，恢复为最大时间片后入队。

  **Case 3**:
  - 进程已经入队时，利用断言阻止非法重复入队。

**Requirements**:
- 不在重新入队时清零累计 stride，不在本函数执行进程切换。

## stride_dequeue

**Pre-Condition**:
- rq 非空，proc 确实属于该队列，进程计数大于 0。

**Post-Condition**:
- 指定进程从斜堆移除一次，节点恢复可复用状态，所属队列指针为空，队列进程数减一。

  **Case 1**:
  - 移除后队列仍非空时，剩余斜堆有效。

  **Case 2**:
  - 移除最后一个进程时，根指针为空且进程数为 0。

**Requirements**:
- 使用断言检查不合法的队列状态，不修改被移除进程的 stride 或优先级。

## stride_pick_next

**Pre-Condition**:
- rq 已初始化，队列结构有效，堆顶对应最小 stride。

**Post-Condition**:
- 返回应当运行的进程或 NULL；如果选中了进程，其累计 stride 已按优先级对应的步长增加，队列进程数不变。

  **Case 1**:
  - 队列为空时返回 NULL，不访问无效节点。

  **Case 2**:
  - 队列非空时选择 stride 最小的进程，按 BIG_STRIDE / priority 更新累计值。

  **Case 3**:
  - 优先级为 0 时，按有效优先级 1 计算步长，避免除零。

  **Case 4**:
  - 优先级过大造成整数除法后的步长为 0 时，保证累计 stride 至少增加 1。

**Requirements**:
- 通过斜堆直接取得最小 stride 进程，不完整扫描运行队列。
- 该接口不直接出队；schedule() 必须在选中进程后立即调用 dequeue()，避免堆顶值更新与移除之间发生其他队列操作。

## stride_proc_tick

**Pre-Condition**:
- proc 为调度框架传入的当前运行进程，rq 已初始化。

**Post-Condition**:
- 根据其时间片状态更新时间片和重新调度标志，不直接改变运行队列。

  **Case 1**:
  - 剩余时间片大于 0 时消耗一个节拍；若仍有剩余，不因本次节拍强行设置重新调度标志。

  **Case 2**:
  - 时间片已耗尽或本次消耗后耗尽时，设置 need_resched，由框架在合适时机重新调度。

**Requirements**:
- 不因重复扣减使时间片持续变为负数，不直接执行上下文切换。

## sched_init 与 stride_sched_class

**Pre-Condition**:
- Stride 的五项调度操作已正确实现，通用调度框架有效。

**Post-Condition**:
- stride_sched_class 的名称及五个函数指针正确注册。
- Stride 成为当前调度策略，运行队列通过该调度类初始化。
- 原 RR 调度器及通用调度流程保留。

**Requirements**:
- 能够编译并运行 priority.c，通过既有自动评分测试，不改变老师的测试代码与评分标准。
````

#### 核心函数实现分析

**1. stride 比较及整数回绕处理**

在斜堆中，需要比较两个进程的 stride 值。通过 le2proc 宏可以由斜堆节点获取对应的进程结构体。

```c
int32_t diff = (int32_t)(p->lab6_stride - q->lab6_stride);
return diff < 0 ? -1 : (diff > 0 ? 1 : 0);
```

如果直接比较两个无符号整数，stride 溢出回绕后可能将理论上较大的值判断成较小的值。这里先按无符号整数的规则计算差值，再转换为有符号 32 位整数，利用差值的正负判断顺序。在参与比较的理论 stride 差值不超过有符号整数可表示范围的条件下，该方法能够维持正确的相对顺序。

例如，一个进程的 stride 为 0xFFFFFFFF，另一个进程在其后回绕到 98，直接比较会认为 98 较小，但采用差值比较可得到正确的相对大小。实现中将 BIG_STRIDE 设为 0x7FFFFFFF，即有符号 32 位整数的最大正值。

此外，斜堆的比较接口是通过 comp(a, b) == -1 判断先后，因此比较器不能直接返回任意负差值，而必须将结果归一化为 -1、0 或 1。这是提示词中明确约束接口行为的一个关键之处。

**2. 运行队列初始化、入队与出队**

stride_init() 负责初始化运行队列的链表、斜堆根指针及进程数。若最大时间片没有正确设置，则使用框架规定的 MAX_TIME_SLICE。

stride_enqueue() 首先检查进程是否已经属于运行队列，再将其时间片调整到合法范围，调用 skew_heap_insert() 将进程的 lab6_run_pool 节点插入斜堆，最后更新所属队列与进程数量。

进程每次重新入队时不清零 stride，因为 stride 表示该进程已经累计使用的调度份额。如果每次入队都清零，进程原有的调度历史会丢失，进而破坏优先级与 CPU 时间之间的比例关系。

stride_dequeue() 调用 skew_heap_remove() 移除指定节点，再重新初始化该斜堆节点、清空 proc->rq 并将 proc_num 减一。这样既保证了运行队列计数与实际元素一致，也避免进程再次入队时保留上一次的节点连接关系。

**3. 选择下一进程**

斜堆根节点对应当前最小 stride 的进程，因此 stride_pick_next() 无须扫描所有进程即可取得下一运行进程。如果队列为空则返回 NULL，由通用调度框架选择 idleproc。

选出进程后，按照以下规则更新 stride：

```c
uint32_t pass = BIG_STRIDE / priority;
if (pass == 0)
{
    pass = 1;
}
proc->lab6_stride += pass;
```

优先级越高，计算得到的步长越小。该函数只负责选择并更新 stride，不擅自执行进程切换；通用 schedule() 随后立即将选中的进程从队列中移除。这符合斜堆实现及框架的调用约定。

**4. 时钟节拍与调度框架**

stride_proc_tick() 在每次时钟节拍到来时递减当前进程的时间片。当时间片耗尽时，将 need_resched 设置为 1，由通用调度流程在合适时机执行 schedule()。

stride_sched_class 通过五个函数指针将初始化、入队、出队、选择下一进程和节拍处理接入现有框架。框架不需要了解斜堆或者 stride 的内部细节，从而实现调度机制与调度策略之间的解耦。

#### Stride 调度比例的原理分析

设常量 BIG_STRIDE 为 B，进程 i 的优先级为 p_i，其每次被调度后增加的步长为：

$$
d_i = \frac{B}{p_i}
$$

假设各进程初始 stride 相同，均持续处于可运行状态，每次取得 CPU 后使用相同长度的时间片。经过足够长时间的运行，设进程 i 共获得 n_i 次时间片，则其累计 stride 增量近似为：

$$
s_i = n_i \cdot \frac{B}{p_i}
$$

由于 Stride 调度器每次选择当前 stride 最小的进程，较小的 stride 会不断增加，而较大的 stride 则需要等待其他进程追赶。在上述假设下，进程之间的理论 stride 差值受到最大步长约束，长期来看各进程的累计 stride 大致处于同一水平。对于任意两个进程 i 和 j，有：

$$
n_i \cdot \frac{B}{p_i} \approx n_j \cdot \frac{B}{p_j}
$$

因此：

$$
\frac{n_i}{n_j} \approx \frac{p_i}{p_j}
$$

可见，在长期持续竞争、时间片长度相同且不存在频繁阻塞等情况时，进程获得的时间片数目近似与优先级成正比。实际实现还存在整数除法取整、进程启动时刻不同、主动让出 CPU 等因素，因此短时间的测量结果不必严格等于理论比例。

#### 实现迭代过程

本模块经历了三个主要阶段。实际出现的问题集中在编译兼容性和自动评分环境，而不是重新编写 Stride 核心逻辑。

##### 第一次迭代：完成核心实现并修复编译错误

**遇到的问题：**

完成 Stride 调度器后执行 make grade，评分脚本在编译 priority 测试程序时失败。开启详细输出后发现错误出现在原有内存管理代码 kern/mm/kmalloc.c 第92行：

```text
error: passing argument 1 of 'kva2page' makes pointer from integer without a cast
```

kva2page() 的形参类型为 void *，而 __slob_free_pages() 传入的 kva 为 unsigned long 类型。当前编译器将两者之间的隐式转换视为错误。

**问题解决策略：**

要求 AI 根据具体错误检查相应函数的声明，而不是直接关闭编译器警告。最终将调用改为：

```c
free_pages(kva2page((void *)kva), 1 << order);
```

此次修复只增加显式类型转换，没有改变原来的内存管理逻辑。重新编译后通过了编译阶段。

##### 第二次迭代：直接运行 QEMU 并定位自动评分故障

**遇到的问题：**

重新执行 make grade 后，评分脚本提示：

```text
no $qemu_out
Total Score: 0/5
```

此时内核已经能够编译，但评分脚本未获得有效 QEMU 输出。直接运行 make qemu 验证后，RR 与 Stride 的测试均显示 PASS，priority 程序也正常运行，说明核心调度功能并未因此失败。

进一步将评分脚本中被隐藏的 GDB 错误输出显示出来，得到：

```text
Architecture rejected target-supplied description
Truncated register 37 in remote 'g' packet
```

**问题解决策略：**

首先明确加载 bin/kernel 并指定 riscv:rv64 架构，以解决当前环境中 GDB 与 QEMU 的远程调试兼容问题。随后发现现有内核在 init_main() 完成内存检查之后进入 wfi 等待循环，而原评分脚本仍等待 readline() 断点，导致测试无法及时结束。

因此将调试断点设置到实际结束后的等待指令处，并为调试过程增加超时限制。没有改变评分脚本中的测试项、输出匹配条件和分数计算规则。

##### 第三次迭代：完成自动评分与扩展后的回归测试

执行调整 GDB 停止位置后的评分命令：

```bash
make grade GDB=/tmp/lab6-gdb
```

实际获得 Total Score: 60/60。开发 Challenge 1 后，由于新增代码使原先固定断点的行号发生变化，又编写 tools/grade_end_gdb.sh 自动识别结束等待指令，重新执行：

```bash
make grade GDB='sh tools/grade_end_gdb.sh'
```

最终再次获得 Total Score: 60/60。原有 RR 和 Stride 调度模块以及内存检查均通过测试。

**最终结果：**

- 编译通过；
- RR 和 Stride 调度器测试通过；
- priority.c 在 QEMU 中正常执行；
- 原自动评分全部通过，实测分数为 60/60。

**关键改进点总结：**

1. 在 Spec 中明确了实际数据结构及斜堆比较器的返回值约束。
2. 完善零优先级、整数回绕、空队列和时间片等边界条件处理。
3. 根据真实错误信息区分编译问题、调度算法问题和调试环境问题，避免在没有定位原因时盲目修改调度代码。
4. 在扩展其他调度策略后重新进行回归测试，保证新增功能没有破坏原有实验。

---

### Challenge 1：实现其他基本调度算法

**负责人：** 2513328-何妍希

#### 1. 扩展功能与实现方案

在 Stride 调度器通过测试后，继续利用 sched_class 提供的统一调度接口，实现 FIFO、SJF、静态优先级和 HRRN 四种非抢占式调度算法。原有 RR 与 Stride 实现未被改写，系统默认调度策略仍然为 Stride。

新算法集中实现在 kern/schedule/challenge_sched.c 中，共用基本的队列初始化、入队、出队和时钟节拍处理函数。四种策略主要区别在于 pick_next 所采用的进程选择规则：

| 算法 | 实现函数 | 选择规则 |
|------|----------|----------|
| FIFO | fifo_pick_next() | 选择最早进入运行队列的进程 |
| SJF | sjf_pick_next() | 选择预计 CPU 服务时间最短的进程 |
| Priority | priority_pick_next() | 选择静态优先级数值最大的进程 |
| HRRN | hrrn_pick_next() | 选择响应比最大的进程 |

FIFO 直接取得链表队首，选择操作的时间复杂度为 O(1)；SJF、Priority 和 HRRN 需要扫描就绪队列，选择操作的时间复杂度为 O(n)。在选择条件相同时，保留较早入队的进程作为候选。

对于非抢占式算法，basic_proc_tick() 不因时间片耗尽强制切换当前进程。运行中的进程在主动让出、阻塞或退出时，仍通过原有调度框架选择下一进程。

SJF 和 HRRN 需要预计服务时间。为此新增 fork_sched(burst, priority) 系统调用，通过扩展进程控制块，在子进程进入运行队列之前设置预计服务时间与优先级。测试程序先执行固定工作量进行粗略计时校准，再根据任务工作量估算所需时钟节拍。该估计值是测试条件，并不是操作系统能够准确预知任意进程的实际执行时长。

HRRN 的响应比为：

$$
R = \frac{W+S}{S} = 1+\frac{W}{S}
$$

其中 W 为进程当前在就绪队列中的等待时间，S 为预计服务时间。实现时通过交叉相乘比较两个响应比，避免在操作系统内核中使用浮点数计算。

通过 Makefile 的 SCHED 参数，可在 FIFO、SJF、PRIORITY、HRRN、RR 和 STRIDE 六种策略之间进行编译时切换。

#### 2. 扩展练习 Spec 与提示词

**提示词一：扩展调度策略及任务参数接口**

````markdown
[PROMPT]
**任务**：在 kern/schedule/challenge_sched.c 中实现 FIFO、非抢占式 SJF、非抢占式静态优先级及 HRRN 调度器。扩展调度类选择、进程控制块、进程创建和系统调用接口，使预计服务时间和优先级能在子进程入队之前正确设置；通过 Makefile 支持六种调度算法切换。

**操作要求**：必须在项目中修改实际文件。新增算法独立组织，保留已有 RR、Stride 和其他组员完成的代码。

**输出要求**：按照 [RELY]、[GUARANTEE]、[SPECIFICATION] 完成实现。默认调度策略保持为 Stride，不能通过修改原有测试或评分规则获得通过结果。

[RELY]
以下为扩展前工程中与本任务相关的真实定义和接口；相关字段仅为原结构体摘录。

```c
/* kern/schedule/sched.h */
#define MAX_TIME_SLICE 5
struct run_queue {
    list_entry_t run_list;
    unsigned int proc_num;
    int max_time_slice;
    skew_heap_entry_t *lab6_run_pool;
};

/* struct sched_class */
const char *name;
void (*init)(struct run_queue *rq);
void (*enqueue)(struct run_queue *rq, struct proc_struct *proc);
void (*dequeue)(struct run_queue *rq, struct proc_struct *proc);
struct proc_struct *(*pick_next)(struct run_queue *rq);
void (*proc_tick)(struct run_queue *rq, struct proc_struct *proc);

/* kern/process/proc.h：struct proc_struct 相关字段 */
struct run_queue *rq;
list_entry_t run_link;
int time_slice;
volatile bool need_resched;
uint32_t lab6_stride;
uint32_t lab6_priority;
struct trapframe *tf;

#define le2proc(le, member)     to_struct((le), struct proc_struct, member)
extern struct proc_struct *idleproc, *initproc, *current;

/* libs/list.h */
static inline void list_init(list_entry_t *elm);
static inline void list_add_before(list_entry_t *listelm, list_entry_t *elm);
static inline void list_del_init(list_entry_t *elm);
static inline bool list_empty(list_entry_t *list);
static inline list_entry_t *list_next(list_entry_t *listelm);

/* kern/driver/clock.h */
extern volatile size_t ticks;

/* kern/process/proc.c、proc.h、sched.h */
static struct proc_struct *alloc_proc(void);
int do_fork(uint32_t clone_flags, uintptr_t stack, struct trapframe *tf);
void wakeup_proc(struct proc_struct *proc);
void sched_init(void);

/* libs/unistd.h */
#define SYS_fork 2
#define SYS_lab6_set_priority 255

/* kern/syscall/syscall.c */
static int sys_fork(uint64_t arg[]);
void syscall(void);

/* user/libs/syscall.c */
static inline int syscall(int64_t num, ...);

/* user/libs/ulib.h */
int fork(void);
unsigned int gettime_msec(void);
void lab6_setpriority(uint32_t priority);
```

原 do_fork() 完成子进程资源分配及登记后，再通过 wakeup_proc() 使其可运行。已有 syscalls[] 通过调用号分发处理函数。RR 调度类为 default_sched_class，Stride 调度类为 stride_sched_class；通用 schedule() 负责选择、出队及实际进程切换。

[GUARANTEE]
必须实现或修改的主要接口：

```c
/* kern/schedule/challenge_sched.c */
static void basic_init(struct run_queue *rq);
static void basic_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void basic_dequeue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *fifo_pick_next(struct run_queue *rq);
static struct proc_struct *sjf_pick_next(struct run_queue *rq);
static struct proc_struct *priority_pick_next(struct run_queue *rq);
static struct proc_struct *hrrn_pick_next(struct run_queue *rq);
static void basic_proc_tick(struct run_queue *rq, struct proc_struct *proc);

/* kern/process/proc.c */
static struct proc_struct *alloc_proc(void);
int do_fork(uint32_t clone_flags, uintptr_t stack, struct trapframe *tf);

/* kern/syscall/syscall.c */
static int sys_lab6_fork_sched(uint64_t arg[]);

/* user/libs/syscall.c */
int sys_lab6_fork_sched(uint64_t burst, uint64_t priority);

/* user/libs/ulib.c */
int fork_sched(uint32_t burst, uint32_t priority);

/* kern/schedule/sched.c */
void sched_init(void);
```

定义 fifo_sched_class、sjf_sched_class、priority_sched_class 和 hrrn_sched_class。为 proc_struct 增加四个 uint32_t 字段 lab6_burst_hint、lab6_ready_since、lab6_child_burst、lab6_child_priority，新增不与已有调用号冲突的 SYS_lab6_fork_sched（取 256），注册到系统调用分发表和用户库。提供 Makefile 的 SCHED 选择参数，可选 FIFO、SJF、PRIORITY、HRRN、RR、STRIDE。允许新增必要的 static 辅助函数和内部宏，不改变已有公开接口的语义。

[SPECIFICATION]

## basic_init
**Pre-Condition**:
- rq 指向待初始化的有效运行队列。

**Post-Condition**:
- 链表头有效，队列进程数为 0，未使用的斜堆根指针为空，最大时间片参数有效。

## basic_enqueue
**Pre-Condition**:
- rq 已初始化；proc 为有效可运行进程，未加入其他队列且链表节点未挂接。

**Post-Condition**:
- 将进程按入队顺序加入队列末尾，记录此次入队时刻，更新所属队列和进程数。

**Requirements**:
- 防止重复入队，不改变已有优先级、预计服务时间和累计 stride。

## basic_dequeue
**Pre-Condition**:
- proc 属于 rq，链表节点已经挂接，队列进程数大于 0。

**Post-Condition**:
- 进程移除一次，节点恢复为空闲状态，所属队列清空，计数减一；其余进程相对顺序不变。

## fifo_pick_next
**Pre-Condition**:
- rq 已初始化，队列按入队顺序排列。

**Post-Condition**:
- 队列为空时返回 NULL，否则选择最早入队的进程。

**Requirements**:
- 选择操作为 O(1)，不直接出队或切换上下文。

## sjf_pick_next
**Pre-Condition**:
- rq 已初始化，进程具有有效预计服务时间。

**Post-Condition**:
- 队列为空时返回 NULL；否则选择预计服务时间最短的进程。预计时间相同时按入队先后选择。

**Requirements**:
- 不将优先级冒充为预计服务时间，不声称能够准确预知任意进程的实际执行时长。

## priority_pick_next
**Pre-Condition**:
- rq 已初始化，各进程具有静态优先级。

**Post-Condition**:
- 队列为空时返回 NULL；否则选择优先级数值最大的进程。优先级相同时按入队顺序选择。

## hrrn_pick_next
**Pre-Condition**:
- rq 已初始化，各进程具有预计服务时间及本次入队时刻。

**Post-Condition**:
- 队列为空时返回 NULL；否则选择响应比 (W + S) / S 最大的进程，W 为等待时间，S 为预计服务时间。响应比相同时按入队顺序选择。

  **Case 1**:
  - 正常情况下基于时钟计数计算等待时长并比较响应比。

  **Case 2**:
  - 若预计服务时间为 0，使用有效的最小正值避免除零。

**Requirements**:
- 使用整数比较，避免内核浮点运算；考虑计数回绕，不直接将选中的进程出队。

## basic_proc_tick
**Pre-Condition**:
- 当前进程采用上述四种非抢占式调度策略之一运行。

**Post-Condition**:
- 不因普通时钟节拍强制结束当前进程的 CPU 使用机会。

**Requirements**:
- 进程阻塞、主动让出及退出时仍由通用框架调度，空闲进程处理方式不变。

## alloc_proc
**Pre-Condition**:
- 系统正在创建新进程控制块。

**Post-Condition**:
- 保留原有初始化逻辑，新增字段具有确定初始值；默认预计服务时间为正值，待传递子进程参数及入队时刻为初始状态。

## do_fork
**Pre-Condition**:
- 当前进程有效，原有进程创建流程能够执行。

**Post-Condition**:
- 普通 fork 行为不变；显式提供调度参数时，在子进程首次入队之前设置其预计服务时间与优先级。

  **Case 1**:
  - 正常创建时，完成原有资源分配、上下文构造及进程登记。

  **Case 2**:
  - 创建失败时按原有路径释放所分配的资源并返回错误。

**Requirements**:
- 不修改原有进程复制、内核栈、trapframe 和 PID 管理的核心逻辑。

## sys_lab6_fork_sched（内核）
**Pre-Condition**:
- 由有效用户进程发起调用，参数为预计服务时间（tick）与静态优先级。

**Post-Condition**:
- 合法调用创建带指定调度参数的子进程，并返回 PID 或相应错误码。

  **Case 1**:
  - 两个参数均处于 1 至 1000000 时，调用原有进程创建机制。

  **Case 2**:
  - 参数为零或超过约定范围时，返回 -E_INVAL，不创建进程。

  **Case 3**:
  - 创建成功或失败后均清理本次临时调度参数，避免影响后续普通 fork。

## sys_lab6_fork_sched（用户态）与 fork_sched
**Pre-Condition**:
- 用户程序提供预计服务时间和优先级。

**Post-Condition**:
- 调用新注册的内核接口，并以与 fork 一致的语义返回结果。

**Requirements**:
- 使用实际定义的系统调用号，保留其他系统调用的接口和语义。

## sched_init 与构建选择
**Pre-Condition**:
- 六个调度类均具有有效定义，使用合法的构建选项或默认选项。

**Post-Condition**:
- 调度框架绑定选定调度类；未指定时仍以 Stride 为默认调度器，无效构建选项明确报错。

**Requirements**:
- 不改写原有 RR 和 Stride 算法；原 Lab6 自动评分应继续通过。
````

**提示词二：统一性能测试与结果汇总**

````markdown
[PROMPT]
**任务**：在 user/schedbench.c 中实现六种调度算法共用的测试程序；新增 tools/run_sched_bench.sh 和 tools/summarize_sched_bench.py，分别负责自动构建运行、实际日志收集与 CSV 数据统计；新增 tools/grade_end_gdb.sh 辅助原有评分流程正常停止。

**操作要求**：必须在工程中创建实际文件，使用 QEMU 实测数据进行分析，保留原有算法、老师提供的测试及评分规则。

**输出要求**：按照以下行为规格设计两组对照用例，生成可复现的运行命令、原始日志和性能指标汇总表。

[RELY]
扩展调度策略已实现，可使用以下真实的用户态接口和构建机制：

```c
/* user/libs/ulib.h */
int fork_sched(uint32_t burst, uint32_t priority);
unsigned int gettime_msec(void);
int waitpid(int pid, int *store);
void __noreturn exit(int error_code);

/* libs/stdio.h */
int cprintf(const char *fmt, ...);
```

- gettime_msec() 根据时钟节拍计算时间，计时分辨率为 10 ms。
- Makefile 支持 make build-<测试名> 与 SCHED 参数，构建测试需使用 build-schedbench。
- 六个调度类的名称分别为 FIFO_scheduler、SJF_scheduler、Priority_scheduler、HRRN_scheduler、RR_scheduler 和 stride_scheduler。
- 内核完成用户进程及内存检查后输出 init check memory pass.，然后在 init_main() 中进入 asm volatile("wfi") 等待循环。
- make grade 包含独立的测试注入和检查流程，不能改变其测试内容或分数计算。

[GUARANTEE]
必须实现的测试接口：

```c
/* user/schedbench.c */
static void cpu_work(uint32_t units);
static void calibrate(void);
static void run_case(int case_id, const uint32_t lengths[],
                     const uint32_t priorities[]);
int main(void);
```

- tools/run_sched_bench.sh：批量构建、运行、日志保存及 cleanup() 清理接口。
- tools/summarize_sched_bench.py：实现 main(directory)，读取运行日志并生成 jobs.csv、summary.csv。
- tools/grade_end_gdb.sh：配置正确的 GDB 架构与实验结束断点。
- 允许新增必要的内部静态变量、常量和日志处理辅助函数。

[SPECIFICATION]

## cpu_work
**Pre-Condition**:
- units 为有效工作量单位，循环次数在可表示范围内。

**Post-Condition**:
- 执行与工作量单位数成正比的固定 CPU 运算。

**Requirements**:
- 各调度算法使用相同的单位工作量，防止运算循环被编译器完全优化掉。

## calibrate
**Pre-Condition**:
- 计时接口可用，尚未创建本组并发竞争任务。

**Post-Condition**:
- 获得工作量单位与系统节拍的近似对应关系，为 SJF 和 HRRN 提供有效的正数服务时间估计。

**Requirements**:
- 校准过程须有工作量上限，估计值不能冒充真实 CPU 执行时间。

## run_case
**Pre-Condition**:
- 已完成校准，lengths、priorities 均包含五个合法的任务参数。

**Post-Condition**:
- 创建并执行五个给定任务，记录提交、首次运行和任务完成时刻。
- 父进程回收全部子进程，输出包含用例号、任务号、工作量、预计服务时间、优先级、响应时间、周转时间等字段的日志。

  **Case 1**:
  - 子进程正常创建时执行固定工作量，记录实际时间并将测量值通过退出状态返回父进程。

  **Case 2**:
  - 创建、回收或测量异常时明确报告测试失败，不输出伪造的正常数据。

**Requirements**:
- 提交时刻取创建调用之前，完成时刻取任务自身结束时刻，不把父进程回收时刻冒充任务完成时刻。

## main
**Pre-Condition**:
- 测试程序在选定调度算法下启动。

**Post-Condition**:
- 完成两组对照用例并正常退出，全部任务完成后输出 BENCH DONE。
- 用例一：五个任务工作量 12、2、8、4、6，优先级均为 1。
- 用例二：五个任务工作量均为 6，优先级依次为 1、5、2、4、3。

**Requirements**:
- 所有被测调度算法采用相同的测试任务和工作量设置。

## run_sched_bench.sh
**Pre-Condition**:
- Linux/WSL 环境具备 Make、RISC-V 交叉编译器、QEMU 和 Python 3。

**Post-Condition**:
- 分别清理旧构建、编译指定调度器、启动测试程序并独立保存日志。
- 确认 BENCH DONE 和内存检查成功标志后关闭相应 QEMU。
- 全部测试正常结束后调用统计脚本生成两份 CSV。

  **Case 1**:
  - 未指定算法时依次测试六种策略；指定合法算法时仅测试所选策略。

  **Case 2**:
  - 出现编译失败、未知算法、测试超时或进程异常退出时明确告知失败并停止。

**Requirements**:
- 使用独立的本次结果目录，不把旧数据混入新测试。
- cleanup() 仅终止本脚本启动的 QEMU。
- 正常结束后清理构建文件，避免后续误用扩展算法的旧镜像。

## summarize_sched_bench.py 的 main(directory)
**Pre-Condition**:
- directory 指向本次实际运行的日志目录。

**Post-Condition**:
- 核对调度器名称及完成标志，确认两个用例各包含五个无重复任务。
- jobs.csv 保存各任务实测明细；summary.csv 记录每个算法及用例的平均响应时间、平均周转时间、最大响应时间、总耗时与吞吐率。

  **Case 1**:
  - 日志数据真实、完整且逻辑一致时进行统计。

  **Case 2**:
  - 存在缺失、重复或者错误调度器名称时报告失败，不产生虚假数据。

**Requirements**:
- 时间单位为 ms，吞吐率单位为任务/秒，按最后完成时刻减最早提交时刻计算总耗时。
- 不以估计值替代实测结果；分析时保留时钟粒度、任务提交时间差和单次运行波动等限制。

## grade_end_gdb.sh
**Pre-Condition**:
- 老师的评分脚本和标准不变，实验正常结束后存在等待指令。

**Post-Condition**:
- 加载实际内核文件，指定 RISC-V 64 位架构，自动查找结束等待指令并设置断点，连接评分脚本启动的 QEMU。

**Requirements**:
- 设置超时，避免无限等待；不依赖可能随代码变化的固定行号，不绕过原有测试及分数计算。
````

#### 3. 测试用例与评价指标

为减少不同工作负载造成的干扰，本实验对每种算法使用相同的两组测试用例，每组包含五个 CPU 密集型进程。每一单位工作量对应相同次数的循环运算。

| 测试用例 | 进程 | 工作量单位 | 优先级 |
|----------|------|------------|--------|
| 用例一：长短作业混合 | P1、P2、P3、P4、P5 | 12、2、8、4、6 | 1、1、1、1、1 |
| 用例二：不同优先级 | P1、P2、P3、P4、P5 | 6、6、6、6、6 | 1、5、2、4、3 |

测试程序 user/schedbench.c 在 fork_sched() 前记录提交时刻，在子进程首次实际运行及完成时记录系统时钟，并将测量结果编码到退出状态中返回父进程，由父进程统一输出。系统时钟粒度为 10 ms。

设任务 i 的提交时刻为 A_i，首次运行时刻为 B_i，任务完成时刻为 C_i，则：

- 响应时间：B_i - A_i，用于衡量任务获得首次处理机会的速度。
- 周转时间：C_i - A_i，反映任务从提交到完成所经历的总时间。
- 平均响应时间和平均周转时间：各任务对应指标的算术平均值。
- 最大响应时间：所有任务中最大的响应时间。
- 总耗时：最后完成时刻减去最早提交时刻。
- 吞吐率：完成的任务数除以总耗时（单位为任务/秒）。

本实验统计的提交时刻包含进程创建开销，且预计服务时间并非实际 CPU 用时，因此没有将“周转时间减去估计服务时间”当作精确等待时间。

执行命令：

```bash
sh tools/run_sched_bench.sh
```

脚本依次编译六种算法并启动 QEMU，观察 BENCH DONE 和 init check memory pass. 等完成标志，将各任务数据及算法汇总结果分别保存到 jobs.csv 和 summary.csv。

#### 4. 实验结果与定量分析

以下数据来自本次实际 QEMU 运行产生的 challenge_results/20261226_163438_1172/summary.csv，时间指标单位均为 ms，吞吐率单位为任务/秒。

**表1 长短作业混合场景的性能对比**

| 算法 | 平均响应时间 | 平均周转时间 | 最大响应时间 | 总耗时 | 吞吐率 |
|------|-------------:|-------------:|-------------:|-------:|-------:|
| FIFO | 124 | 176 | 210 | 270 | 18.52 |
| SJF | 68 | 120 | 170 | 270 | 18.52 |
| Priority | 126 | 178 | 210 | 270 | 18.52 |
| HRRN | 72 | 124 | 170 | 270 | 18.52 |
| RR | 74 | 174 | 140 | 270 | 18.52 |
| Stride | 90 | 194 | 150 | 270 | 18.52 |

用例一中，FIFO 首先执行工作量最大的 P1，后续短任务需要等待其完成，产生了较明显的护航效应。SJF 优先选择短任务，使工作量最小的 P2 更早完成。与 FIFO 相比，SJF 的平均周转时间由 176 ms 降至 120 ms，减少约 31.8%；平均响应时间由 124 ms 降至 68 ms，减少约 45.2%。

HRRN 同时考虑等待时间与预计服务时间，本组测试中平均周转时间为 124 ms，接近 SJF。RR 虽然平均周转时间高于 SJF，但其最大响应时间只有 140 ms，为本组实测最小值，说明轮转策略能够限制长任务连续占用处理器对其他任务首次响应的影响。

静态优先级算法在所有任务优先级相同的情况下按入队顺序选择进程，因此行为与 FIFO 接近，两者之间小幅数值差异可由计时粒度与运行环境波动造成。

六种算法的总耗时均为 270 ms，吞吐率均为 18.52 个任务/秒。由于测试任务均为有限且固定的 CPU 密集工作量，在本组运行中调度策略主要改变任务完成顺序与响应速度，而没有产生明显的总耗时差异。

**表2 不同优先级场景的性能对比**

| 算法 | 平均响应时间 | 平均周转时间 | 最大响应时间 | 总耗时 | 吞吐率 |
|------|-------------:|-------------:|-------------:|-------:|-------:|
| FIFO | 102 | 148 | 200 | 240 | 20.83 |
| SJF | 102 | 150 | 190 | 250 | 20.00 |
| Priority | 108 | 156 | 210 | 250 | 20.00 |
| HRRN | 106 | 156 | 200 | 260 | 19.23 |
| RR | 60 | 142 | 140 | 250 | 20.00 |
| Stride | 98 | 186 | 190 | 260 | 19.23 |

用例二中，五个任务的工作量相同，但优先级各不相同。静态优先级调度器优先运行高优先级任务，实际选择顺序为 P2、P4、P5、P3、P1，对应优先级从 5 到 1。优先级最高的 P2 响应时间为 10 ms，而优先级最低的 P1 响应时间为 210 ms，体现了该算法的选择规则，同时也说明低优先级任务可能承受较长等待时间。

RR 不依据进程优先级决定选取顺序。本组测试中其平均响应时间为 60 ms，比 FIFO 的 102 ms 减少约 41.2%，平均周转时间为 142 ms，也为本组最小值。

Stride 的设计目标是长期的比例份额分配，而非保证每个有限作业最早响应或最短周转。本组采用短时、固定工作量任务，初始 stride 和开始竞争的时机也会影响执行顺序。

#### 5. 各调度算法的适用范围

| 调度算法 | 主要优点 | 主要局限 | 适用场景 |
|----------|----------|----------|----------|
| FIFO | 实现简单、队列选择开销低、按入队顺序运行 | 长任务可能阻塞后续短任务，交互响应较差 | 简单批处理、执行顺序较重要的任务 |
| SJF | 在服务时间估计可靠且任务集中到达时，有利于缩短平均周转时间 | 需要估计服务时长，长任务可能饥饿 | 可预估工作量的批处理系统 |
| Priority | 能够优先保障重要任务获得处理机会 | 低优先级进程可能长期等待 | 任务具有明确重要性或优先级的系统 |
| HRRN | 兼顾等待时长与预计服务时长，缓解短作业优先带来的长任务饥饿问题 | 需要估计服务时长并扫描队列，非抢占式交互响应有限 | 长短作业混合的批处理系统 |
| RR | 进程轮流获得 CPU 时间，适合追求响应及时性的任务 | 时间片过小会增加切换开销，过大则接近 FIFO | 分时系统、交互式系统 |
| Stride | 按优先级权重提供比例份额分配 | 依赖权重配置，需要保证 stride 比较正确，短时结果可能存在波动 | 多任务竞争下的比例公平资源分配 |

---

## 五、测试与验证

### 5.1 Stride 调度器运行测试

首先单独构建并运行 priority.c，观察不同优先级子进程的执行情况。

在 QEMU 中实际出现以下输出：

```text
sched class: stride_scheduler
[Test RR Scheduler] PASS
[Test Stride Scheduler] PASS
...
main: wait pids over
sched result: 1 2 2 2 3
all user-mode processes have quit.
init check memory pass.
```

本次 QEMU 中五个子进程的累计执行次数为：

| PID | 优先级 | 累计执行次数 |
|----:|------:|-------------:|
| 3 | 1 | 480000 |
| 4 | 2 | 720000 |
| 5 | 3 | 960000 |
| 6 | 4 | 1192000 |
| 7 | 5 | 1408000 |

随着优先级增加，进程的累计执行次数总体呈递增趋势，说明实验中的 Stride 调度器已经体现出优先级加权分配 CPU 的特征。

![测试截图1：make qemu 输出，包含 stride_scheduler、两项 PASS、priority 运行结果及内存检查。](./image/make_qemu.png)

### 5.2 自动评分结果

在扩展功能完成后，重新运行完整自动评分：

```bash
make grade GDB='sh tools/grade_end_gdb.sh'
```

实际输出：

```text
lab6 injection complete
priority:                (3.3s)
  -check result:                               -RR Scheduler:                             OK
  -Stride Scheduler:                         OK
OK
  -check output:                             OK
Total Score: 60/60
```

该结果表明原有 Lab6 的 RR、Stride 调度测试以及相关系统初始化和程序运行检查均通过。GDB 启动辅助脚本只调整架构配置及测试停止位置。

![测试截图2](./image/make_grade.png)

### 5.3 Challenge 1 扩展调度验证

执行 tools/run_sched_bench.sh 后，六种调度器分别成功完成两组测试用例。各原始日志均包含相应调度器名称、BENCH DONE 和 init check memory pass.，统计脚本生成每个任务的明细以及算法汇总表。

可通过以下命令集中展示运行完成标志：

```bash
grep -H -E 'sched class:|BENCH DONE|init check memory pass' challenge_results/20261226_163438_1172/*.log
```

![测试截图3：六种算法的运行完成标志](./image/completed.png)

使用以下命令查看实测汇总数据：

```bash
column -s, -t challenge_results/20261226_163438_1172/summary.csv
```

![测试截图4：六种调度算法的 summary.csv 对比结果](./image/summary.png)

---

## 六、实验总结与收获

### 对操作系统的理解

#### 1. 实验知识点与操作系统原理的对应关系

| 实验中的知识点 | 对应的 OS 原理 | 含义、关系与差异 |
|----------------|----------------|------------------|
| struct proc_struct 中的调度字段 | 进程控制块（PCB） | PCB 保存进程状态、优先级与上下文等管理信息。实验通过追加时间片、stride 等字段体现不同调度策略对 PCB 信息的需求。 |
| 运行队列与斜堆 | 就绪队列与进程调度 | 就绪队列保存具备运行条件的进程。实验分别通过链表和斜堆管理进程，数据结构取决于调度策略的选择效率与维护需求。 |
| struct sched_class | 调度机制与调度策略分离 | 框架负责调度发生时的通用流程，调度类负责选择具体运行进程。函数指针为 C 语言中的模块抽象提供了一种实现方式。 |
| 时间片、时钟中断与 need_resched | 抢占式调度 | 时钟中断为操作系统提供重新获得 CPU 控制权的机会。RR 和 Stride 通过时间片及重新调度标志触发调度，而非抢占算法不因时间片耗尽强制切换。 |
| proc_run() 与上下文保存 | 进程上下文切换 | 调度策略决定选择哪个进程，而上下文切换负责真正停止当前进程并恢复目标进程的执行状态，两者职责不同。 |
| FIFO、SJF、Priority、HRRN、RR、Stride | 处理器调度算法 | 不同算法分别关注公平性、响应速度、作业长度、优先级或比例份额，并不存在适用于所有场景的单一最优方案。 |
| 实测响应时间、周转时间和吞吐率 | 调度性能评价 | 操作系统原理中的评价指标能够用于衡量调度策略的实际效果；实验实现需考虑计时精度、负载变化及进程创建开销等现实因素。 |

#### 2. OS 原理中重要但本实验未充分体现的知识点

- **多处理器调度与负载均衡。** 本实验未实现多 CPU 就绪队列、任务迁移和不同处理器之间的负载均衡机制。
- **实时调度。** 未对硬实时截止时间、优先级反转以及优先级继承等问题进行专门实现。
- **动态行为预测与反馈调度。** SJF 与 HRRN 使用测试程序给出的服务时间估计，未实现根据历史 CPU burst 动态预测或多级反馈队列。
- **现代操作系统的复杂公平调度。** 本实验重点在基本调度算法及 Stride 的比例公平机制，没有完整实现 Linux CFS 或其他现代内核的调度特性。

### AI 协作开发的经验

在实验排错过程中，也不能将所有测试错误都归结为新编写的算法。最初的编译失败实际上来自前序内存管理代码中的参数类型不匹配，后续自动评分无法获取 QEMU 输出则与 GDB 架构配置和结束断点有关。通过开启详细输出、分别运行 QEMU 和自动评分，才逐步定位问题，而不是直接反复修改 Stride 核心代码。

扩展练习进一步说明了统一接口的重要性。由于 ucore 将调度机制与调度策略分离，新增算法可以复用进程切换、时钟中断与运行队列管理框架，并在统一测试条件下进行比较。

---