# 功能模块一提示词
[PROMPT]
请完成 ucore Lab 6 功能模块一的任务一：更新进程控制块初始化。

先阅读 kern/process/proc.c 中已有的 alloc_proc()，以及kern/process/proc.h 中 struct proc_struct 的实际定义，在标有以下注释的位置完成调度字段初始化：
    //lab6 function1-1 YOUR CODE update alloc_proc

本次只完成 alloc_proc() 的 Lab 6 更新，不实现或修改 RR、Stride调度算法，也不修改其他函数。

[RELY]
请根据工程中的实际定义使用以下结构和接口：
1. struct proc_struct：
   rq、run_link、time_slice、lab6_run_pool、
   lab6_stride、lab6_priority。
2. list_init()：初始化进程的运行队列链表节点。
3. skew_heap_init()：初始化进程的斜堆节点。
4. 当前 alloc_proc() 已有的内存分配、失败处理和前序字段初始化。

请先确认 lab6_run_pool 的类型、skew_heap_init() 的参数形式,以及调度器对这些字段的使用方式，不要根据其他版本代码猜测接口。

[SPECIFICATION]
1. 保留前序实验对 PCB 所有已有字段的初始化，不删除或改写这些逻辑。
2. 仅在 PCB 分配成功的分支中初始化 Lab 6 新增字段：
   - rq = NULL，表示进程尚未归属任何运行队列；
   - 使用 list_init() 初始化 run_link；
   - time_slice = 0，由调度器在入队时分配有效时间片；
   - 使用 skew_heap_init() 初始化 lab6_run_pool；
   - lab6_stride = 0；
   - lab6_priority = 1，作为默认的非零优先级。
3. 初始化时不得把进程插入任何运行队列，不得改变队列进程数量，不得提前将新进程设为 PROC_RUNNABLE。
4. 保持 alloc_proc() 的原有返回语义：
   分配失败返回 NULL，成功返回初始化完成的 PCB。
5. 不额外分配运行队列或斜堆节点；使用 PCB 中已有的嵌入字段。
6. 如果实际结构定义或接口与上述描述不一致，请先指出差异，再依据本工程的实际接口给出最小修改，不自行修改头文件。
[VERIFY]
1. 检查新增字段均已初始化，且不存在空指针解引用。
2. 检查 run_link 和 lab6_run_pool 均通过对应接口初始化。
3. 检查前序字段初始化与分配失败路径保持完整。
4. 使用工程 Makefile 中对应的目标单独编译 proc.c；
   若环境无法编译，明确说明，不声称编译通过。
5. 输出修改后的 alloc_proc()，简要说明六个字段初始值的意义，并报告实际执行的验证命令和结果。

[PROMPT]
请完成 ucore Lab 6 功能模块一的任务二：更新时钟中断处理，将时钟节拍接入统一调度器框架。

先阅读 kern/trap/trap.c 中已有的 interrupt_handler()，在标有以下注释的位置完成 Lab 6 更新：
    //lab6 function1-2 YOUR CODE update interrupt_handler

本次只修改 IRQ_S_TIMER 分支中与 Lab 6 更新有关的代码，保留实验三已有的其他中断处理逻辑，不实现具体调度算法，不修改其他部分代码。

[RELY]
请先阅读并确认本工程中的以下接口和调用关系：
1. interrupt_handler() 和 IRQ_S_TIMER 分支；
2. clock_set_next_event() 及 ticks 的实际定义；
3. current 的声明和进程结构；
4. sched_class_proc_tick(struct proc_struct *proc) 的声明与实现；
5. trap() 或相应异常返回路径中对 need_resched 的检查及 schedule() 调用。

使用工程现有头文件和调度接口；如需补充头文件，只添加必要的 include，不要修改其他文件或更改接口定义。

[SPECIFICATION]
1. 每次收到 IRQ_S_TIMER 时，调用现有时钟接口设置下一次时钟事件，确保定时中断能够持续触发。
2. 将全局时钟计数 ticks 增加一次，不得重复计数。
3. 当 current != NULL 时，调用：
       sched_class_proc_tick(current);
   将时钟节拍交给统一调度框架。
4. 当 current == NULL 时跳过调度节拍调用，避免内核初始化阶段访问无效进程；下一次时钟事件设置和 ticks 更新仍应正常执行。
5. 不在 interrupt_handler() 中直接递减 time_slice，不直接调用 RR_proc_tick 或 stride_proc_tick，不操作运行队列，也不直接写入某种算法的调度规则。
6. 如果旧时钟分支中存在用于前序实验的直接设置 need_resched、直接调度或测试性终止逻辑，请结合实际代码判断：
   将本次时间片调度职责统一交给 sched_class_proc_tick，避免重复处理；保留与本次更新无冲突的其他必要逻辑。
7. 不在此次更新中新增直接调用 schedule() 的逻辑。
   保留工程已有的异常返回路径对 need_resched 的处理方式。
8. 保留其他中断原因的 case、默认异常处理以及正确的 break，不造成分支贯穿。
9. 调度框架应自行处理 idleproc 的特殊情况；不在中断分支中自行绕过 current == idleproc 的节拍调用。

[VERIFY]
1. 检查定时器重设、ticks 递增及调度框架节拍调用每次各执行一次。
2. 检查 current 为 NULL 时不会调用 sched_class_proc_tick。
3. 检查其他中断分支未被修改，且没有写死 RR 或 Stride。
4. 检查并说明：
   IRQ_S_TIMER → sched_class_proc_tick(current)
   → 当前调度类 proc_tick → need_resched
   → 既有异常返回路径调用 schedule()的衔接关系，以实际代码为准。
5. 使用工程 Makefile 中对应的目标单独编译 trap.c；
   若完整工程因其他模块尚未实现而链接失败，应区分编译错误与链接依赖。
6. 输出修改后的 IRQ_S_TIMER 分支、必要的头文件变更，并报告实际执行的验证命令和结果，不声称未执行的测试通过。

# 功能模块二提示词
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

# 功能模块三提示词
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

# challenge提示词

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