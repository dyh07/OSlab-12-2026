
bin/kernel:     file format elf64-littleriscv


Disassembly of section .text:

ffffffffc0200000 <kern_entry>:
    .globl kern_entry
kern_entry:
    # a0: hartid
    # a1: dtb physical address
    # save hartid and dtb address
    la t0, boot_hartid
ffffffffc0200000:	0000b297          	auipc	t0,0xb
ffffffffc0200004:	00028293          	mv	t0,t0
    sd a0, 0(t0)
ffffffffc0200008:	00a2b023          	sd	a0,0(t0) # ffffffffc020b000 <boot_hartid>
    la t0, boot_dtb
ffffffffc020000c:	0000b297          	auipc	t0,0xb
ffffffffc0200010:	ffc28293          	addi	t0,t0,-4 # ffffffffc020b008 <boot_dtb>
    sd a1, 0(t0)
ffffffffc0200014:	00b2b023          	sd	a1,0(t0)
    # t0 := 三级页表的虚拟地址
    lui     t0, %hi(boot_page_table_sv39)
ffffffffc0200018:	c020a2b7          	lui	t0,0xc020a
    # t1 := 0xffffffff40000000 即虚实映射偏移量
    li      t1, 0xffffffffc0000000 - 0x80000000
ffffffffc020001c:	ffd0031b          	addiw	t1,zero,-3
ffffffffc0200020:	037a                	slli	t1,t1,0x1e
    # t0 减去虚实映射偏移量 0xffffffff40000000，变为三级页表的物理地址
    sub     t0, t0, t1
ffffffffc0200022:	406282b3          	sub	t0,t0,t1
    # t0 >>= 12，变为三级页表的物理页号
    srli    t0, t0, 12
ffffffffc0200026:	00c2d293          	srli	t0,t0,0xc

    # t1 := 8 << 60，设置 satp 的 MODE 字段为 Sv39
    li      t1, 8 << 60
ffffffffc020002a:	fff0031b          	addiw	t1,zero,-1
ffffffffc020002e:	137e                	slli	t1,t1,0x3f
    # 将刚才计算出的预设三级页表物理页号附加到 satp 中
    or      t0, t0, t1
ffffffffc0200030:	0062e2b3          	or	t0,t0,t1
    # 将算出的 t0(即新的MODE|页表基址物理页号) 覆盖到 satp 中
    csrw    satp, t0
ffffffffc0200034:	18029073          	csrw	satp,t0
    # 使用 sfence.vma 指令刷新 TLB
    sfence.vma
ffffffffc0200038:	12000073          	sfence.vma
    # 从此，我们给内核搭建出了一个完美的虚拟内存空间！
    #nop # 可能映射的位置有些bug。。插入一个nop
    
    # 我们在虚拟内存空间中：随意将 sp 设置为虚拟地址！
    lui sp, %hi(bootstacktop)
ffffffffc020003c:	c020a137          	lui	sp,0xc020a

    # 我们在虚拟内存空间中：随意跳转到虚拟地址！
    # 跳转到 kern_init
    lui t0, %hi(kern_init)
ffffffffc0200040:	c02002b7          	lui	t0,0xc0200
    addi t0, t0, %lo(kern_init)
ffffffffc0200044:	04a28293          	addi	t0,t0,74 # ffffffffc020004a <kern_init>
    jr t0
ffffffffc0200048:	8282                	jr	t0

ffffffffc020004a <kern_init>:
void grade_backtrace(void);

int kern_init(void)
{
    extern char edata[], end[];
    memset(edata, 0, end - edata);
ffffffffc020004a:	000ad517          	auipc	a0,0xad
ffffffffc020004e:	13e50513          	addi	a0,a0,318 # ffffffffc02ad188 <buf>
ffffffffc0200052:	000b1617          	auipc	a2,0xb1
ffffffffc0200056:	5e260613          	addi	a2,a2,1506 # ffffffffc02b1634 <end>
{
ffffffffc020005a:	1141                	addi	sp,sp,-16
    memset(edata, 0, end - edata);
ffffffffc020005c:	8e09                	sub	a2,a2,a0
ffffffffc020005e:	4581                	li	a1,0
{
ffffffffc0200060:	e406                	sd	ra,8(sp)
    memset(edata, 0, end - edata);
ffffffffc0200062:	065050ef          	jal	ra,ffffffffc02058c6 <memset>
    dtb_init();
ffffffffc0200066:	558000ef          	jal	ra,ffffffffc02005be <dtb_init>
    cons_init(); // init the console
ffffffffc020006a:	4e2000ef          	jal	ra,ffffffffc020054c <cons_init>

    const char *message = "(THU.CST) os is loading ...";
    cprintf("%s\n\n", message);
ffffffffc020006e:	00006597          	auipc	a1,0x6
ffffffffc0200072:	88258593          	addi	a1,a1,-1918 # ffffffffc02058f0 <etext>
ffffffffc0200076:	00006517          	auipc	a0,0x6
ffffffffc020007a:	89a50513          	addi	a0,a0,-1894 # ffffffffc0205910 <etext+0x20>
ffffffffc020007e:	116000ef          	jal	ra,ffffffffc0200194 <cprintf>

    print_kerninfo();
ffffffffc0200082:	15a000ef          	jal	ra,ffffffffc02001dc <print_kerninfo>

    // grade_backtrace();

    pmm_init(); // init physical memory management
ffffffffc0200086:	0f7020ef          	jal	ra,ffffffffc020297c <pmm_init>

    pic_init(); // init interrupt controller
ffffffffc020008a:	0f1000ef          	jal	ra,ffffffffc020097a <pic_init>
    idt_init(); // init interrupt descriptor table
ffffffffc020008e:	0ef000ef          	jal	ra,ffffffffc020097c <idt_init>

    vmm_init();  // init virtual memory management
ffffffffc0200092:	1a5030ef          	jal	ra,ffffffffc0203a36 <vmm_init>
    proc_init(); // init process table
ffffffffc0200096:	36e040ef          	jal	ra,ffffffffc0204404 <proc_init>

    clock_init();  // init clock interrupt
ffffffffc020009a:	460000ef          	jal	ra,ffffffffc02004fa <clock_init>
    intr_enable(); // enable irq interrupt
ffffffffc020009e:	0d1000ef          	jal	ra,ffffffffc020096e <intr_enable>

    cpu_idle(); // run idle process
ffffffffc02000a2:	516040ef          	jal	ra,ffffffffc02045b8 <cpu_idle>

ffffffffc02000a6 <readline>:
 * The readline() function returns the text of the line read. If some errors
 * are happened, NULL is returned. The return value is a global variable,
 * thus it should be copied before it is used.
 * */
char *
readline(const char *prompt) {
ffffffffc02000a6:	715d                	addi	sp,sp,-80
ffffffffc02000a8:	e486                	sd	ra,72(sp)
ffffffffc02000aa:	e0a6                	sd	s1,64(sp)
ffffffffc02000ac:	fc4a                	sd	s2,56(sp)
ffffffffc02000ae:	f84e                	sd	s3,48(sp)
ffffffffc02000b0:	f452                	sd	s4,40(sp)
ffffffffc02000b2:	f056                	sd	s5,32(sp)
ffffffffc02000b4:	ec5a                	sd	s6,24(sp)
ffffffffc02000b6:	e85e                	sd	s7,16(sp)
    if (prompt != NULL) {
ffffffffc02000b8:	c901                	beqz	a0,ffffffffc02000c8 <readline+0x22>
ffffffffc02000ba:	85aa                	mv	a1,a0
        cprintf("%s", prompt);
ffffffffc02000bc:	00006517          	auipc	a0,0x6
ffffffffc02000c0:	85c50513          	addi	a0,a0,-1956 # ffffffffc0205918 <etext+0x28>
ffffffffc02000c4:	0d0000ef          	jal	ra,ffffffffc0200194 <cprintf>
readline(const char *prompt) {
ffffffffc02000c8:	4481                	li	s1,0
    while (1) {
        c = getchar();
        if (c < 0) {
            return NULL;
        }
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000ca:	497d                	li	s2,31
            cputchar(c);
            buf[i ++] = c;
        }
        else if (c == '\b' && i > 0) {
ffffffffc02000cc:	49a1                	li	s3,8
            cputchar(c);
            i --;
        }
        else if (c == '\n' || c == '\r') {
ffffffffc02000ce:	4aa9                	li	s5,10
ffffffffc02000d0:	4b35                	li	s6,13
            buf[i ++] = c;
ffffffffc02000d2:	000adb97          	auipc	s7,0xad
ffffffffc02000d6:	0b6b8b93          	addi	s7,s7,182 # ffffffffc02ad188 <buf>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000da:	3fe00a13          	li	s4,1022
        c = getchar();
ffffffffc02000de:	0ee000ef          	jal	ra,ffffffffc02001cc <getchar>
        if (c < 0) {
ffffffffc02000e2:	00054a63          	bltz	a0,ffffffffc02000f6 <readline+0x50>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000e6:	00a95a63          	bge	s2,a0,ffffffffc02000fa <readline+0x54>
ffffffffc02000ea:	029a5263          	bge	s4,s1,ffffffffc020010e <readline+0x68>
        c = getchar();
ffffffffc02000ee:	0de000ef          	jal	ra,ffffffffc02001cc <getchar>
        if (c < 0) {
ffffffffc02000f2:	fe055ae3          	bgez	a0,ffffffffc02000e6 <readline+0x40>
            return NULL;
ffffffffc02000f6:	4501                	li	a0,0
ffffffffc02000f8:	a091                	j	ffffffffc020013c <readline+0x96>
        else if (c == '\b' && i > 0) {
ffffffffc02000fa:	03351463          	bne	a0,s3,ffffffffc0200122 <readline+0x7c>
ffffffffc02000fe:	e8a9                	bnez	s1,ffffffffc0200150 <readline+0xaa>
        c = getchar();
ffffffffc0200100:	0cc000ef          	jal	ra,ffffffffc02001cc <getchar>
        if (c < 0) {
ffffffffc0200104:	fe0549e3          	bltz	a0,ffffffffc02000f6 <readline+0x50>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc0200108:	fea959e3          	bge	s2,a0,ffffffffc02000fa <readline+0x54>
ffffffffc020010c:	4481                	li	s1,0
            cputchar(c);
ffffffffc020010e:	e42a                	sd	a0,8(sp)
ffffffffc0200110:	0ba000ef          	jal	ra,ffffffffc02001ca <cputchar>
            buf[i ++] = c;
ffffffffc0200114:	6522                	ld	a0,8(sp)
ffffffffc0200116:	009b87b3          	add	a5,s7,s1
ffffffffc020011a:	2485                	addiw	s1,s1,1
ffffffffc020011c:	00a78023          	sb	a0,0(a5)
ffffffffc0200120:	bf7d                	j	ffffffffc02000de <readline+0x38>
        else if (c == '\n' || c == '\r') {
ffffffffc0200122:	01550463          	beq	a0,s5,ffffffffc020012a <readline+0x84>
ffffffffc0200126:	fb651ce3          	bne	a0,s6,ffffffffc02000de <readline+0x38>
            cputchar(c);
ffffffffc020012a:	0a0000ef          	jal	ra,ffffffffc02001ca <cputchar>
            buf[i] = '\0';
ffffffffc020012e:	000ad517          	auipc	a0,0xad
ffffffffc0200132:	05a50513          	addi	a0,a0,90 # ffffffffc02ad188 <buf>
ffffffffc0200136:	94aa                	add	s1,s1,a0
ffffffffc0200138:	00048023          	sb	zero,0(s1)
            return buf;
        }
    }
}
ffffffffc020013c:	60a6                	ld	ra,72(sp)
ffffffffc020013e:	6486                	ld	s1,64(sp)
ffffffffc0200140:	7962                	ld	s2,56(sp)
ffffffffc0200142:	79c2                	ld	s3,48(sp)
ffffffffc0200144:	7a22                	ld	s4,40(sp)
ffffffffc0200146:	7a82                	ld	s5,32(sp)
ffffffffc0200148:	6b62                	ld	s6,24(sp)
ffffffffc020014a:	6bc2                	ld	s7,16(sp)
ffffffffc020014c:	6161                	addi	sp,sp,80
ffffffffc020014e:	8082                	ret
            cputchar(c);
ffffffffc0200150:	4521                	li	a0,8
ffffffffc0200152:	078000ef          	jal	ra,ffffffffc02001ca <cputchar>
            i --;
ffffffffc0200156:	34fd                	addiw	s1,s1,-1
ffffffffc0200158:	b759                	j	ffffffffc02000de <readline+0x38>

ffffffffc020015a <cputch>:
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt)
{
ffffffffc020015a:	1141                	addi	sp,sp,-16
ffffffffc020015c:	e022                	sd	s0,0(sp)
ffffffffc020015e:	e406                	sd	ra,8(sp)
ffffffffc0200160:	842e                	mv	s0,a1
    cons_putc(c);
ffffffffc0200162:	3ec000ef          	jal	ra,ffffffffc020054e <cons_putc>
    (*cnt)++;
ffffffffc0200166:	401c                	lw	a5,0(s0)
}
ffffffffc0200168:	60a2                	ld	ra,8(sp)
    (*cnt)++;
ffffffffc020016a:	2785                	addiw	a5,a5,1
ffffffffc020016c:	c01c                	sw	a5,0(s0)
}
ffffffffc020016e:	6402                	ld	s0,0(sp)
ffffffffc0200170:	0141                	addi	sp,sp,16
ffffffffc0200172:	8082                	ret

ffffffffc0200174 <vcprintf>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want cprintf() instead.
 * */
int vcprintf(const char *fmt, va_list ap)
{
ffffffffc0200174:	1101                	addi	sp,sp,-32
ffffffffc0200176:	862a                	mv	a2,a0
ffffffffc0200178:	86ae                	mv	a3,a1
    int cnt = 0;
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc020017a:	00000517          	auipc	a0,0x0
ffffffffc020017e:	fe050513          	addi	a0,a0,-32 # ffffffffc020015a <cputch>
ffffffffc0200182:	006c                	addi	a1,sp,12
{
ffffffffc0200184:	ec06                	sd	ra,24(sp)
    int cnt = 0;
ffffffffc0200186:	c602                	sw	zero,12(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc0200188:	31a050ef          	jal	ra,ffffffffc02054a2 <vprintfmt>
    return cnt;
}
ffffffffc020018c:	60e2                	ld	ra,24(sp)
ffffffffc020018e:	4532                	lw	a0,12(sp)
ffffffffc0200190:	6105                	addi	sp,sp,32
ffffffffc0200192:	8082                	ret

ffffffffc0200194 <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int cprintf(const char *fmt, ...)
{
ffffffffc0200194:	711d                	addi	sp,sp,-96
    va_list ap;
    int cnt;
    va_start(ap, fmt);
ffffffffc0200196:	02810313          	addi	t1,sp,40 # ffffffffc020a028 <boot_page_table_sv39+0x28>
{
ffffffffc020019a:	8e2a                	mv	t3,a0
ffffffffc020019c:	f42e                	sd	a1,40(sp)
ffffffffc020019e:	f832                	sd	a2,48(sp)
ffffffffc02001a0:	fc36                	sd	a3,56(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc02001a2:	00000517          	auipc	a0,0x0
ffffffffc02001a6:	fb850513          	addi	a0,a0,-72 # ffffffffc020015a <cputch>
ffffffffc02001aa:	004c                	addi	a1,sp,4
ffffffffc02001ac:	869a                	mv	a3,t1
ffffffffc02001ae:	8672                	mv	a2,t3
{
ffffffffc02001b0:	ec06                	sd	ra,24(sp)
ffffffffc02001b2:	e0ba                	sd	a4,64(sp)
ffffffffc02001b4:	e4be                	sd	a5,72(sp)
ffffffffc02001b6:	e8c2                	sd	a6,80(sp)
ffffffffc02001b8:	ecc6                	sd	a7,88(sp)
    va_start(ap, fmt);
ffffffffc02001ba:	e41a                	sd	t1,8(sp)
    int cnt = 0;
ffffffffc02001bc:	c202                	sw	zero,4(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc02001be:	2e4050ef          	jal	ra,ffffffffc02054a2 <vprintfmt>
    cnt = vcprintf(fmt, ap);
    va_end(ap);
    return cnt;
}
ffffffffc02001c2:	60e2                	ld	ra,24(sp)
ffffffffc02001c4:	4512                	lw	a0,4(sp)
ffffffffc02001c6:	6125                	addi	sp,sp,96
ffffffffc02001c8:	8082                	ret

ffffffffc02001ca <cputchar>:

/* cputchar - writes a single character to stdout */
void cputchar(int c)
{
    cons_putc(c);
ffffffffc02001ca:	a651                	j	ffffffffc020054e <cons_putc>

ffffffffc02001cc <getchar>:
    return cnt;
}

/* getchar - reads a single non-zero character from stdin */
int getchar(void)
{
ffffffffc02001cc:	1141                	addi	sp,sp,-16
ffffffffc02001ce:	e406                	sd	ra,8(sp)
    int c;
    while ((c = cons_getc()) == 0)
ffffffffc02001d0:	3b2000ef          	jal	ra,ffffffffc0200582 <cons_getc>
ffffffffc02001d4:	dd75                	beqz	a0,ffffffffc02001d0 <getchar+0x4>
        /* do nothing */;
    return c;
}
ffffffffc02001d6:	60a2                	ld	ra,8(sp)
ffffffffc02001d8:	0141                	addi	sp,sp,16
ffffffffc02001da:	8082                	ret

ffffffffc02001dc <print_kerninfo>:
 * print_kerninfo - print the information about kernel, including the location
 * of kernel entry, the start addresses of data and text segements, the start
 * address of free memory and how many memory that kernel has used.
 * */
void print_kerninfo(void)
{
ffffffffc02001dc:	1141                	addi	sp,sp,-16
    extern char etext[], edata[], end[], kern_init[];
    cprintf("Special kernel symbols:\n");
ffffffffc02001de:	00005517          	auipc	a0,0x5
ffffffffc02001e2:	74250513          	addi	a0,a0,1858 # ffffffffc0205920 <etext+0x30>
{
ffffffffc02001e6:	e406                	sd	ra,8(sp)
    cprintf("Special kernel symbols:\n");
ffffffffc02001e8:	fadff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  entry  0x%08x (virtual)\n", kern_init);
ffffffffc02001ec:	00000597          	auipc	a1,0x0
ffffffffc02001f0:	e5e58593          	addi	a1,a1,-418 # ffffffffc020004a <kern_init>
ffffffffc02001f4:	00005517          	auipc	a0,0x5
ffffffffc02001f8:	74c50513          	addi	a0,a0,1868 # ffffffffc0205940 <etext+0x50>
ffffffffc02001fc:	f99ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  etext  0x%08x (virtual)\n", etext);
ffffffffc0200200:	00005597          	auipc	a1,0x5
ffffffffc0200204:	6f058593          	addi	a1,a1,1776 # ffffffffc02058f0 <etext>
ffffffffc0200208:	00005517          	auipc	a0,0x5
ffffffffc020020c:	75850513          	addi	a0,a0,1880 # ffffffffc0205960 <etext+0x70>
ffffffffc0200210:	f85ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  edata  0x%08x (virtual)\n", edata);
ffffffffc0200214:	000ad597          	auipc	a1,0xad
ffffffffc0200218:	f7458593          	addi	a1,a1,-140 # ffffffffc02ad188 <buf>
ffffffffc020021c:	00005517          	auipc	a0,0x5
ffffffffc0200220:	76450513          	addi	a0,a0,1892 # ffffffffc0205980 <etext+0x90>
ffffffffc0200224:	f71ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  end    0x%08x (virtual)\n", end);
ffffffffc0200228:	000b1597          	auipc	a1,0xb1
ffffffffc020022c:	40c58593          	addi	a1,a1,1036 # ffffffffc02b1634 <end>
ffffffffc0200230:	00005517          	auipc	a0,0x5
ffffffffc0200234:	77050513          	addi	a0,a0,1904 # ffffffffc02059a0 <etext+0xb0>
ffffffffc0200238:	f5dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("Kernel executable memory footprint: %dKB\n",
            (end - kern_init + 1023) / 1024);
ffffffffc020023c:	000b1597          	auipc	a1,0xb1
ffffffffc0200240:	7f758593          	addi	a1,a1,2039 # ffffffffc02b1a33 <end+0x3ff>
ffffffffc0200244:	00000797          	auipc	a5,0x0
ffffffffc0200248:	e0678793          	addi	a5,a5,-506 # ffffffffc020004a <kern_init>
ffffffffc020024c:	40f587b3          	sub	a5,a1,a5
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200250:	43f7d593          	srai	a1,a5,0x3f
}
ffffffffc0200254:	60a2                	ld	ra,8(sp)
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200256:	3ff5f593          	andi	a1,a1,1023
ffffffffc020025a:	95be                	add	a1,a1,a5
ffffffffc020025c:	85a9                	srai	a1,a1,0xa
ffffffffc020025e:	00005517          	auipc	a0,0x5
ffffffffc0200262:	76250513          	addi	a0,a0,1890 # ffffffffc02059c0 <etext+0xd0>
}
ffffffffc0200266:	0141                	addi	sp,sp,16
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200268:	b735                	j	ffffffffc0200194 <cprintf>

ffffffffc020026a <print_stackframe>:
 * jumping
 * to the kernel entry, the value of ebp has been set to zero, that's the
 * boundary.
 * */
void print_stackframe(void)
{
ffffffffc020026a:	1141                	addi	sp,sp,-16
    panic("Not Implemented!");
ffffffffc020026c:	00005617          	auipc	a2,0x5
ffffffffc0200270:	78460613          	addi	a2,a2,1924 # ffffffffc02059f0 <etext+0x100>
ffffffffc0200274:	04f00593          	li	a1,79
ffffffffc0200278:	00005517          	auipc	a0,0x5
ffffffffc020027c:	79050513          	addi	a0,a0,1936 # ffffffffc0205a08 <etext+0x118>
{
ffffffffc0200280:	e406                	sd	ra,8(sp)
    panic("Not Implemented!");
ffffffffc0200282:	1cc000ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0200286 <mon_help>:
    }
}

/* mon_help - print the information about mon_* functions */
int mon_help(int argc, char **argv, struct trapframe *tf)
{
ffffffffc0200286:	1141                	addi	sp,sp,-16
    int i;
    for (i = 0; i < NCOMMANDS; i++)
    {
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc0200288:	00005617          	auipc	a2,0x5
ffffffffc020028c:	79860613          	addi	a2,a2,1944 # ffffffffc0205a20 <etext+0x130>
ffffffffc0200290:	00005597          	auipc	a1,0x5
ffffffffc0200294:	7b058593          	addi	a1,a1,1968 # ffffffffc0205a40 <etext+0x150>
ffffffffc0200298:	00005517          	auipc	a0,0x5
ffffffffc020029c:	7b050513          	addi	a0,a0,1968 # ffffffffc0205a48 <etext+0x158>
{
ffffffffc02002a0:	e406                	sd	ra,8(sp)
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc02002a2:	ef3ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc02002a6:	00005617          	auipc	a2,0x5
ffffffffc02002aa:	7b260613          	addi	a2,a2,1970 # ffffffffc0205a58 <etext+0x168>
ffffffffc02002ae:	00005597          	auipc	a1,0x5
ffffffffc02002b2:	7d258593          	addi	a1,a1,2002 # ffffffffc0205a80 <etext+0x190>
ffffffffc02002b6:	00005517          	auipc	a0,0x5
ffffffffc02002ba:	79250513          	addi	a0,a0,1938 # ffffffffc0205a48 <etext+0x158>
ffffffffc02002be:	ed7ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc02002c2:	00005617          	auipc	a2,0x5
ffffffffc02002c6:	7ce60613          	addi	a2,a2,1998 # ffffffffc0205a90 <etext+0x1a0>
ffffffffc02002ca:	00005597          	auipc	a1,0x5
ffffffffc02002ce:	7e658593          	addi	a1,a1,2022 # ffffffffc0205ab0 <etext+0x1c0>
ffffffffc02002d2:	00005517          	auipc	a0,0x5
ffffffffc02002d6:	77650513          	addi	a0,a0,1910 # ffffffffc0205a48 <etext+0x158>
ffffffffc02002da:	ebbff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    }
    return 0;
}
ffffffffc02002de:	60a2                	ld	ra,8(sp)
ffffffffc02002e0:	4501                	li	a0,0
ffffffffc02002e2:	0141                	addi	sp,sp,16
ffffffffc02002e4:	8082                	ret

ffffffffc02002e6 <mon_kerninfo>:
/* *
 * mon_kerninfo - call print_kerninfo in kern/debug/kdebug.c to
 * print the memory occupancy in kernel.
 * */
int mon_kerninfo(int argc, char **argv, struct trapframe *tf)
{
ffffffffc02002e6:	1141                	addi	sp,sp,-16
ffffffffc02002e8:	e406                	sd	ra,8(sp)
    print_kerninfo();
ffffffffc02002ea:	ef3ff0ef          	jal	ra,ffffffffc02001dc <print_kerninfo>
    return 0;
}
ffffffffc02002ee:	60a2                	ld	ra,8(sp)
ffffffffc02002f0:	4501                	li	a0,0
ffffffffc02002f2:	0141                	addi	sp,sp,16
ffffffffc02002f4:	8082                	ret

ffffffffc02002f6 <mon_backtrace>:
/* *
 * mon_backtrace - call print_stackframe in kern/debug/kdebug.c to
 * print a backtrace of the stack.
 * */
int mon_backtrace(int argc, char **argv, struct trapframe *tf)
{
ffffffffc02002f6:	1141                	addi	sp,sp,-16
ffffffffc02002f8:	e406                	sd	ra,8(sp)
    print_stackframe();
ffffffffc02002fa:	f71ff0ef          	jal	ra,ffffffffc020026a <print_stackframe>
    return 0;
}
ffffffffc02002fe:	60a2                	ld	ra,8(sp)
ffffffffc0200300:	4501                	li	a0,0
ffffffffc0200302:	0141                	addi	sp,sp,16
ffffffffc0200304:	8082                	ret

ffffffffc0200306 <kmonitor>:
{
ffffffffc0200306:	7115                	addi	sp,sp,-224
ffffffffc0200308:	ed5e                	sd	s7,152(sp)
ffffffffc020030a:	8baa                	mv	s7,a0
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc020030c:	00005517          	auipc	a0,0x5
ffffffffc0200310:	7b450513          	addi	a0,a0,1972 # ffffffffc0205ac0 <etext+0x1d0>
{
ffffffffc0200314:	ed86                	sd	ra,216(sp)
ffffffffc0200316:	e9a2                	sd	s0,208(sp)
ffffffffc0200318:	e5a6                	sd	s1,200(sp)
ffffffffc020031a:	e1ca                	sd	s2,192(sp)
ffffffffc020031c:	fd4e                	sd	s3,184(sp)
ffffffffc020031e:	f952                	sd	s4,176(sp)
ffffffffc0200320:	f556                	sd	s5,168(sp)
ffffffffc0200322:	f15a                	sd	s6,160(sp)
ffffffffc0200324:	e962                	sd	s8,144(sp)
ffffffffc0200326:	e566                	sd	s9,136(sp)
ffffffffc0200328:	e16a                	sd	s10,128(sp)
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc020032a:	e6bff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("Type 'help' for a list of commands.\n");
ffffffffc020032e:	00005517          	auipc	a0,0x5
ffffffffc0200332:	7ba50513          	addi	a0,a0,1978 # ffffffffc0205ae8 <etext+0x1f8>
ffffffffc0200336:	e5fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    if (tf != NULL)
ffffffffc020033a:	000b8563          	beqz	s7,ffffffffc0200344 <kmonitor+0x3e>
        print_trapframe(tf);
ffffffffc020033e:	855e                	mv	a0,s7
ffffffffc0200340:	025000ef          	jal	ra,ffffffffc0200b64 <print_trapframe>
ffffffffc0200344:	00006c17          	auipc	s8,0x6
ffffffffc0200348:	814c0c13          	addi	s8,s8,-2028 # ffffffffc0205b58 <commands>
        if ((buf = readline("K> ")) != NULL)
ffffffffc020034c:	00005917          	auipc	s2,0x5
ffffffffc0200350:	7c490913          	addi	s2,s2,1988 # ffffffffc0205b10 <etext+0x220>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc0200354:	00005497          	auipc	s1,0x5
ffffffffc0200358:	7c448493          	addi	s1,s1,1988 # ffffffffc0205b18 <etext+0x228>
        if (argc == MAXARGS - 1)
ffffffffc020035c:	49bd                	li	s3,15
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc020035e:	00005b17          	auipc	s6,0x5
ffffffffc0200362:	7c2b0b13          	addi	s6,s6,1986 # ffffffffc0205b20 <etext+0x230>
        argv[argc++] = buf;
ffffffffc0200366:	00005a17          	auipc	s4,0x5
ffffffffc020036a:	6daa0a13          	addi	s4,s4,1754 # ffffffffc0205a40 <etext+0x150>
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc020036e:	4a8d                	li	s5,3
        if ((buf = readline("K> ")) != NULL)
ffffffffc0200370:	854a                	mv	a0,s2
ffffffffc0200372:	d35ff0ef          	jal	ra,ffffffffc02000a6 <readline>
ffffffffc0200376:	842a                	mv	s0,a0
ffffffffc0200378:	dd65                	beqz	a0,ffffffffc0200370 <kmonitor+0x6a>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc020037a:	00054583          	lbu	a1,0(a0)
    int argc = 0;
ffffffffc020037e:	4c81                	li	s9,0
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc0200380:	e1bd                	bnez	a1,ffffffffc02003e6 <kmonitor+0xe0>
    if (argc == 0)
ffffffffc0200382:	fe0c87e3          	beqz	s9,ffffffffc0200370 <kmonitor+0x6a>
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc0200386:	6582                	ld	a1,0(sp)
ffffffffc0200388:	00005d17          	auipc	s10,0x5
ffffffffc020038c:	7d0d0d13          	addi	s10,s10,2000 # ffffffffc0205b58 <commands>
        argv[argc++] = buf;
ffffffffc0200390:	8552                	mv	a0,s4
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc0200392:	4401                	li	s0,0
ffffffffc0200394:	0d61                	addi	s10,s10,24
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc0200396:	4d6050ef          	jal	ra,ffffffffc020586c <strcmp>
ffffffffc020039a:	c919                	beqz	a0,ffffffffc02003b0 <kmonitor+0xaa>
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc020039c:	2405                	addiw	s0,s0,1
ffffffffc020039e:	0b540063          	beq	s0,s5,ffffffffc020043e <kmonitor+0x138>
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc02003a2:	000d3503          	ld	a0,0(s10)
ffffffffc02003a6:	6582                	ld	a1,0(sp)
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc02003a8:	0d61                	addi	s10,s10,24
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc02003aa:	4c2050ef          	jal	ra,ffffffffc020586c <strcmp>
ffffffffc02003ae:	f57d                	bnez	a0,ffffffffc020039c <kmonitor+0x96>
            return commands[i].func(argc - 1, argv + 1, tf);
ffffffffc02003b0:	00141793          	slli	a5,s0,0x1
ffffffffc02003b4:	97a2                	add	a5,a5,s0
ffffffffc02003b6:	078e                	slli	a5,a5,0x3
ffffffffc02003b8:	97e2                	add	a5,a5,s8
ffffffffc02003ba:	6b9c                	ld	a5,16(a5)
ffffffffc02003bc:	865e                	mv	a2,s7
ffffffffc02003be:	002c                	addi	a1,sp,8
ffffffffc02003c0:	fffc851b          	addiw	a0,s9,-1
ffffffffc02003c4:	9782                	jalr	a5
            if (runcmd(buf, tf) < 0)
ffffffffc02003c6:	fa0555e3          	bgez	a0,ffffffffc0200370 <kmonitor+0x6a>
}
ffffffffc02003ca:	60ee                	ld	ra,216(sp)
ffffffffc02003cc:	644e                	ld	s0,208(sp)
ffffffffc02003ce:	64ae                	ld	s1,200(sp)
ffffffffc02003d0:	690e                	ld	s2,192(sp)
ffffffffc02003d2:	79ea                	ld	s3,184(sp)
ffffffffc02003d4:	7a4a                	ld	s4,176(sp)
ffffffffc02003d6:	7aaa                	ld	s5,168(sp)
ffffffffc02003d8:	7b0a                	ld	s6,160(sp)
ffffffffc02003da:	6bea                	ld	s7,152(sp)
ffffffffc02003dc:	6c4a                	ld	s8,144(sp)
ffffffffc02003de:	6caa                	ld	s9,136(sp)
ffffffffc02003e0:	6d0a                	ld	s10,128(sp)
ffffffffc02003e2:	612d                	addi	sp,sp,224
ffffffffc02003e4:	8082                	ret
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc02003e6:	8526                	mv	a0,s1
ffffffffc02003e8:	4c8050ef          	jal	ra,ffffffffc02058b0 <strchr>
ffffffffc02003ec:	c901                	beqz	a0,ffffffffc02003fc <kmonitor+0xf6>
ffffffffc02003ee:	00144583          	lbu	a1,1(s0)
            *buf++ = '\0';
ffffffffc02003f2:	00040023          	sb	zero,0(s0)
ffffffffc02003f6:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc02003f8:	d5c9                	beqz	a1,ffffffffc0200382 <kmonitor+0x7c>
ffffffffc02003fa:	b7f5                	j	ffffffffc02003e6 <kmonitor+0xe0>
        if (*buf == '\0')
ffffffffc02003fc:	00044783          	lbu	a5,0(s0)
ffffffffc0200400:	d3c9                	beqz	a5,ffffffffc0200382 <kmonitor+0x7c>
        if (argc == MAXARGS - 1)
ffffffffc0200402:	033c8963          	beq	s9,s3,ffffffffc0200434 <kmonitor+0x12e>
        argv[argc++] = buf;
ffffffffc0200406:	003c9793          	slli	a5,s9,0x3
ffffffffc020040a:	0118                	addi	a4,sp,128
ffffffffc020040c:	97ba                	add	a5,a5,a4
ffffffffc020040e:	f887b023          	sd	s0,-128(a5)
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL)
ffffffffc0200412:	00044583          	lbu	a1,0(s0)
        argv[argc++] = buf;
ffffffffc0200416:	2c85                	addiw	s9,s9,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL)
ffffffffc0200418:	e591                	bnez	a1,ffffffffc0200424 <kmonitor+0x11e>
ffffffffc020041a:	b7b5                	j	ffffffffc0200386 <kmonitor+0x80>
ffffffffc020041c:	00144583          	lbu	a1,1(s0)
            buf++;
ffffffffc0200420:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL)
ffffffffc0200422:	d1a5                	beqz	a1,ffffffffc0200382 <kmonitor+0x7c>
ffffffffc0200424:	8526                	mv	a0,s1
ffffffffc0200426:	48a050ef          	jal	ra,ffffffffc02058b0 <strchr>
ffffffffc020042a:	d96d                	beqz	a0,ffffffffc020041c <kmonitor+0x116>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc020042c:	00044583          	lbu	a1,0(s0)
ffffffffc0200430:	d9a9                	beqz	a1,ffffffffc0200382 <kmonitor+0x7c>
ffffffffc0200432:	bf55                	j	ffffffffc02003e6 <kmonitor+0xe0>
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc0200434:	45c1                	li	a1,16
ffffffffc0200436:	855a                	mv	a0,s6
ffffffffc0200438:	d5dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc020043c:	b7e9                	j	ffffffffc0200406 <kmonitor+0x100>
    cprintf("Unknown command '%s'\n", argv[0]);
ffffffffc020043e:	6582                	ld	a1,0(sp)
ffffffffc0200440:	00005517          	auipc	a0,0x5
ffffffffc0200444:	70050513          	addi	a0,a0,1792 # ffffffffc0205b40 <etext+0x250>
ffffffffc0200448:	d4dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    return 0;
ffffffffc020044c:	b715                	j	ffffffffc0200370 <kmonitor+0x6a>

ffffffffc020044e <__panic>:
 * __panic - __panic is called on unresolvable fatal errors. it prints
 * "panic: 'message'", and then enters the kernel monitor.
 * */
void __panic(const char *file, int line, const char *fmt, ...)
{
    if (is_panic)
ffffffffc020044e:	000b1317          	auipc	t1,0xb1
ffffffffc0200452:	16230313          	addi	t1,t1,354 # ffffffffc02b15b0 <is_panic>
ffffffffc0200456:	00033e03          	ld	t3,0(t1)
{
ffffffffc020045a:	715d                	addi	sp,sp,-80
ffffffffc020045c:	ec06                	sd	ra,24(sp)
ffffffffc020045e:	e822                	sd	s0,16(sp)
ffffffffc0200460:	f436                	sd	a3,40(sp)
ffffffffc0200462:	f83a                	sd	a4,48(sp)
ffffffffc0200464:	fc3e                	sd	a5,56(sp)
ffffffffc0200466:	e0c2                	sd	a6,64(sp)
ffffffffc0200468:	e4c6                	sd	a7,72(sp)
    if (is_panic)
ffffffffc020046a:	020e1a63          	bnez	t3,ffffffffc020049e <__panic+0x50>
    {
        goto panic_dead;
    }
    is_panic = 1;
ffffffffc020046e:	4785                	li	a5,1
ffffffffc0200470:	00f33023          	sd	a5,0(t1)

    // print the 'message'
    va_list ap;
    va_start(ap, fmt);
ffffffffc0200474:	8432                	mv	s0,a2
ffffffffc0200476:	103c                	addi	a5,sp,40
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc0200478:	862e                	mv	a2,a1
ffffffffc020047a:	85aa                	mv	a1,a0
ffffffffc020047c:	00005517          	auipc	a0,0x5
ffffffffc0200480:	72450513          	addi	a0,a0,1828 # ffffffffc0205ba0 <commands+0x48>
    va_start(ap, fmt);
ffffffffc0200484:	e43e                	sd	a5,8(sp)
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc0200486:	d0fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    vcprintf(fmt, ap);
ffffffffc020048a:	65a2                	ld	a1,8(sp)
ffffffffc020048c:	8522                	mv	a0,s0
ffffffffc020048e:	ce7ff0ef          	jal	ra,ffffffffc0200174 <vcprintf>
    cprintf("\n");
ffffffffc0200492:	00007517          	auipc	a0,0x7
ffffffffc0200496:	85650513          	addi	a0,a0,-1962 # ffffffffc0206ce8 <default_pmm_manager+0x5f0>
ffffffffc020049a:	cfbff0ef          	jal	ra,ffffffffc0200194 <cprintf>
#endif
}

static inline void sbi_shutdown(void)
{
	SBI_CALL_0(SBI_SHUTDOWN);
ffffffffc020049e:	4501                	li	a0,0
ffffffffc02004a0:	4581                	li	a1,0
ffffffffc02004a2:	4601                	li	a2,0
ffffffffc02004a4:	48a1                	li	a7,8
ffffffffc02004a6:	00000073          	ecall
    va_end(ap);

panic_dead:
    // No debug monitor here
    sbi_shutdown();
    intr_disable();
ffffffffc02004aa:	4ca000ef          	jal	ra,ffffffffc0200974 <intr_disable>
    while (1)
    {
        kmonitor(NULL);
ffffffffc02004ae:	4501                	li	a0,0
ffffffffc02004b0:	e57ff0ef          	jal	ra,ffffffffc0200306 <kmonitor>
    while (1)
ffffffffc02004b4:	bfed                	j	ffffffffc02004ae <__panic+0x60>

ffffffffc02004b6 <__warn>:
    }
}

/* __warn - like panic, but don't */
void __warn(const char *file, int line, const char *fmt, ...)
{
ffffffffc02004b6:	715d                	addi	sp,sp,-80
ffffffffc02004b8:	832e                	mv	t1,a1
ffffffffc02004ba:	e822                	sd	s0,16(sp)
    va_list ap;
    va_start(ap, fmt);
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004bc:	85aa                	mv	a1,a0
{
ffffffffc02004be:	8432                	mv	s0,a2
ffffffffc02004c0:	fc3e                	sd	a5,56(sp)
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004c2:	861a                	mv	a2,t1
    va_start(ap, fmt);
ffffffffc02004c4:	103c                	addi	a5,sp,40
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004c6:	00005517          	auipc	a0,0x5
ffffffffc02004ca:	6fa50513          	addi	a0,a0,1786 # ffffffffc0205bc0 <commands+0x68>
{
ffffffffc02004ce:	ec06                	sd	ra,24(sp)
ffffffffc02004d0:	f436                	sd	a3,40(sp)
ffffffffc02004d2:	f83a                	sd	a4,48(sp)
ffffffffc02004d4:	e0c2                	sd	a6,64(sp)
ffffffffc02004d6:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc02004d8:	e43e                	sd	a5,8(sp)
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004da:	cbbff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    vcprintf(fmt, ap);
ffffffffc02004de:	65a2                	ld	a1,8(sp)
ffffffffc02004e0:	8522                	mv	a0,s0
ffffffffc02004e2:	c93ff0ef          	jal	ra,ffffffffc0200174 <vcprintf>
    cprintf("\n");
ffffffffc02004e6:	00007517          	auipc	a0,0x7
ffffffffc02004ea:	80250513          	addi	a0,a0,-2046 # ffffffffc0206ce8 <default_pmm_manager+0x5f0>
ffffffffc02004ee:	ca7ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    va_end(ap);
}
ffffffffc02004f2:	60e2                	ld	ra,24(sp)
ffffffffc02004f4:	6442                	ld	s0,16(sp)
ffffffffc02004f6:	6161                	addi	sp,sp,80
ffffffffc02004f8:	8082                	ret

ffffffffc02004fa <clock_init>:
 * and then enable IRQ_TIMER.
 * */
void clock_init(void) {
    // divided by 500 when using Spike(2MHz)
    // divided by 100 when using QEMU(10MHz)
    timebase = 1e7 / 100;
ffffffffc02004fa:	67e1                	lui	a5,0x18
ffffffffc02004fc:	6a078793          	addi	a5,a5,1696 # 186a0 <_binary_obj___user_exit_out_size+0xce10>
ffffffffc0200500:	000b1717          	auipc	a4,0xb1
ffffffffc0200504:	0cf73023          	sd	a5,192(a4) # ffffffffc02b15c0 <timebase>
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc0200508:	c0102573          	rdtime	a0
	SBI_CALL_1(SBI_SET_TIMER, stime_value);
ffffffffc020050c:	4581                	li	a1,0
    ticks = 0;

    cprintf("++ setup timer interrupts\n");
}

void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc020050e:	953e                	add	a0,a0,a5
ffffffffc0200510:	4601                	li	a2,0
ffffffffc0200512:	4881                	li	a7,0
ffffffffc0200514:	00000073          	ecall
    set_csr(sie, MIP_STIP);
ffffffffc0200518:	02000793          	li	a5,32
ffffffffc020051c:	1047a7f3          	csrrs	a5,sie,a5
    cprintf("++ setup timer interrupts\n");
ffffffffc0200520:	00005517          	auipc	a0,0x5
ffffffffc0200524:	6c050513          	addi	a0,a0,1728 # ffffffffc0205be0 <commands+0x88>
    ticks = 0;
ffffffffc0200528:	000b1797          	auipc	a5,0xb1
ffffffffc020052c:	0807b823          	sd	zero,144(a5) # ffffffffc02b15b8 <ticks>
    cprintf("++ setup timer interrupts\n");
ffffffffc0200530:	b195                	j	ffffffffc0200194 <cprintf>

ffffffffc0200532 <clock_set_next_event>:
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc0200532:	c0102573          	rdtime	a0
void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc0200536:	000b1797          	auipc	a5,0xb1
ffffffffc020053a:	08a7b783          	ld	a5,138(a5) # ffffffffc02b15c0 <timebase>
ffffffffc020053e:	953e                	add	a0,a0,a5
ffffffffc0200540:	4581                	li	a1,0
ffffffffc0200542:	4601                	li	a2,0
ffffffffc0200544:	4881                	li	a7,0
ffffffffc0200546:	00000073          	ecall
ffffffffc020054a:	8082                	ret

ffffffffc020054c <cons_init>:

/* serial_intr - try to feed input characters from serial port */
void serial_intr(void) {}

/* cons_init - initializes the console devices */
void cons_init(void) {}
ffffffffc020054c:	8082                	ret

ffffffffc020054e <cons_putc>:
#include <riscv.h>
#include <assert.h>

static inline bool __intr_save(void)
{
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020054e:	100027f3          	csrr	a5,sstatus
ffffffffc0200552:	8b89                	andi	a5,a5,2
	SBI_CALL_1(SBI_CONSOLE_PUTCHAR, ch);
ffffffffc0200554:	0ff57513          	zext.b	a0,a0
ffffffffc0200558:	e799                	bnez	a5,ffffffffc0200566 <cons_putc+0x18>
ffffffffc020055a:	4581                	li	a1,0
ffffffffc020055c:	4601                	li	a2,0
ffffffffc020055e:	4885                	li	a7,1
ffffffffc0200560:	00000073          	ecall
    return 0;
}

static inline void __intr_restore(bool flag)
{
    if (flag)
ffffffffc0200564:	8082                	ret

/* cons_putc - print a single character @c to console devices */
void cons_putc(int c) {
ffffffffc0200566:	1101                	addi	sp,sp,-32
ffffffffc0200568:	ec06                	sd	ra,24(sp)
ffffffffc020056a:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc020056c:	408000ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0200570:	6522                	ld	a0,8(sp)
ffffffffc0200572:	4581                	li	a1,0
ffffffffc0200574:	4601                	li	a2,0
ffffffffc0200576:	4885                	li	a7,1
ffffffffc0200578:	00000073          	ecall
    local_intr_save(intr_flag);
    {
        sbi_console_putchar((unsigned char)c);
    }
    local_intr_restore(intr_flag);
}
ffffffffc020057c:	60e2                	ld	ra,24(sp)
ffffffffc020057e:	6105                	addi	sp,sp,32
    {
        intr_enable();
ffffffffc0200580:	a6fd                	j	ffffffffc020096e <intr_enable>

ffffffffc0200582 <cons_getc>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0200582:	100027f3          	csrr	a5,sstatus
ffffffffc0200586:	8b89                	andi	a5,a5,2
ffffffffc0200588:	eb89                	bnez	a5,ffffffffc020059a <cons_getc+0x18>
	return SBI_CALL_0(SBI_CONSOLE_GETCHAR);
ffffffffc020058a:	4501                	li	a0,0
ffffffffc020058c:	4581                	li	a1,0
ffffffffc020058e:	4601                	li	a2,0
ffffffffc0200590:	4889                	li	a7,2
ffffffffc0200592:	00000073          	ecall
ffffffffc0200596:	2501                	sext.w	a0,a0
    {
        c = sbi_console_getchar();
    }
    local_intr_restore(intr_flag);
    return c;
}
ffffffffc0200598:	8082                	ret
int cons_getc(void) {
ffffffffc020059a:	1101                	addi	sp,sp,-32
ffffffffc020059c:	ec06                	sd	ra,24(sp)
        intr_disable();
ffffffffc020059e:	3d6000ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc02005a2:	4501                	li	a0,0
ffffffffc02005a4:	4581                	li	a1,0
ffffffffc02005a6:	4601                	li	a2,0
ffffffffc02005a8:	4889                	li	a7,2
ffffffffc02005aa:	00000073          	ecall
ffffffffc02005ae:	2501                	sext.w	a0,a0
ffffffffc02005b0:	e42a                	sd	a0,8(sp)
        intr_enable();
ffffffffc02005b2:	3bc000ef          	jal	ra,ffffffffc020096e <intr_enable>
}
ffffffffc02005b6:	60e2                	ld	ra,24(sp)
ffffffffc02005b8:	6522                	ld	a0,8(sp)
ffffffffc02005ba:	6105                	addi	sp,sp,32
ffffffffc02005bc:	8082                	ret

ffffffffc02005be <dtb_init>:

// 保存解析出的系统物理内存信息
static uint64_t memory_base = 0;
static uint64_t memory_size = 0;

void dtb_init(void) {
ffffffffc02005be:	7119                	addi	sp,sp,-128
    cprintf("DTB Init\n");
ffffffffc02005c0:	00005517          	auipc	a0,0x5
ffffffffc02005c4:	64050513          	addi	a0,a0,1600 # ffffffffc0205c00 <commands+0xa8>
void dtb_init(void) {
ffffffffc02005c8:	fc86                	sd	ra,120(sp)
ffffffffc02005ca:	f8a2                	sd	s0,112(sp)
ffffffffc02005cc:	e8d2                	sd	s4,80(sp)
ffffffffc02005ce:	f4a6                	sd	s1,104(sp)
ffffffffc02005d0:	f0ca                	sd	s2,96(sp)
ffffffffc02005d2:	ecce                	sd	s3,88(sp)
ffffffffc02005d4:	e4d6                	sd	s5,72(sp)
ffffffffc02005d6:	e0da                	sd	s6,64(sp)
ffffffffc02005d8:	fc5e                	sd	s7,56(sp)
ffffffffc02005da:	f862                	sd	s8,48(sp)
ffffffffc02005dc:	f466                	sd	s9,40(sp)
ffffffffc02005de:	f06a                	sd	s10,32(sp)
ffffffffc02005e0:	ec6e                	sd	s11,24(sp)
    cprintf("DTB Init\n");
ffffffffc02005e2:	bb3ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("HartID: %ld\n", boot_hartid);
ffffffffc02005e6:	0000b597          	auipc	a1,0xb
ffffffffc02005ea:	a1a5b583          	ld	a1,-1510(a1) # ffffffffc020b000 <boot_hartid>
ffffffffc02005ee:	00005517          	auipc	a0,0x5
ffffffffc02005f2:	62250513          	addi	a0,a0,1570 # ffffffffc0205c10 <commands+0xb8>
ffffffffc02005f6:	b9fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("DTB Address: 0x%lx\n", boot_dtb);
ffffffffc02005fa:	0000b417          	auipc	s0,0xb
ffffffffc02005fe:	a0e40413          	addi	s0,s0,-1522 # ffffffffc020b008 <boot_dtb>
ffffffffc0200602:	600c                	ld	a1,0(s0)
ffffffffc0200604:	00005517          	auipc	a0,0x5
ffffffffc0200608:	61c50513          	addi	a0,a0,1564 # ffffffffc0205c20 <commands+0xc8>
ffffffffc020060c:	b89ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    
    if (boot_dtb == 0) {
ffffffffc0200610:	00043a03          	ld	s4,0(s0)
        cprintf("Error: DTB address is null\n");
ffffffffc0200614:	00005517          	auipc	a0,0x5
ffffffffc0200618:	62450513          	addi	a0,a0,1572 # ffffffffc0205c38 <commands+0xe0>
    if (boot_dtb == 0) {
ffffffffc020061c:	120a0463          	beqz	s4,ffffffffc0200744 <dtb_init+0x186>
        return;
    }
    
    // 转换为虚拟地址
    uintptr_t dtb_vaddr = boot_dtb + PHYSICAL_MEMORY_OFFSET;
ffffffffc0200620:	57f5                	li	a5,-3
ffffffffc0200622:	07fa                	slli	a5,a5,0x1e
ffffffffc0200624:	00fa0733          	add	a4,s4,a5
    const struct fdt_header *header = (const struct fdt_header *)dtb_vaddr;
    
    // 验证DTB
    uint32_t magic = fdt32_to_cpu(header->magic);
ffffffffc0200628:	431c                	lw	a5,0(a4)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020062a:	00ff0637          	lui	a2,0xff0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020062e:	6b41                	lui	s6,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200630:	0087d59b          	srliw	a1,a5,0x8
ffffffffc0200634:	0187969b          	slliw	a3,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200638:	0187d51b          	srliw	a0,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020063c:	0105959b          	slliw	a1,a1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200640:	0107d79b          	srliw	a5,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200644:	8df1                	and	a1,a1,a2
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200646:	8ec9                	or	a3,a3,a0
ffffffffc0200648:	0087979b          	slliw	a5,a5,0x8
ffffffffc020064c:	1b7d                	addi	s6,s6,-1
ffffffffc020064e:	0167f7b3          	and	a5,a5,s6
ffffffffc0200652:	8dd5                	or	a1,a1,a3
ffffffffc0200654:	8ddd                	or	a1,a1,a5
    if (magic != 0xd00dfeed) {
ffffffffc0200656:	d00e07b7          	lui	a5,0xd00e0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020065a:	2581                	sext.w	a1,a1
    if (magic != 0xd00dfeed) {
ffffffffc020065c:	eed78793          	addi	a5,a5,-275 # ffffffffd00dfeed <end+0xfe2e8b9>
ffffffffc0200660:	10f59163          	bne	a1,a5,ffffffffc0200762 <dtb_init+0x1a4>
        return;
    }
    
    // 提取内存信息
    uint64_t mem_base, mem_size;
    if (extract_memory_info(dtb_vaddr, header, &mem_base, &mem_size) == 0) {
ffffffffc0200664:	471c                	lw	a5,8(a4)
ffffffffc0200666:	4754                	lw	a3,12(a4)
    int in_memory_node = 0;
ffffffffc0200668:	4c81                	li	s9,0
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020066a:	0087d59b          	srliw	a1,a5,0x8
ffffffffc020066e:	0086d51b          	srliw	a0,a3,0x8
ffffffffc0200672:	0186941b          	slliw	s0,a3,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200676:	0186d89b          	srliw	a7,a3,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020067a:	01879a1b          	slliw	s4,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020067e:	0187d81b          	srliw	a6,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200682:	0105151b          	slliw	a0,a0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200686:	0106d69b          	srliw	a3,a3,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020068a:	0105959b          	slliw	a1,a1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020068e:	0107d79b          	srliw	a5,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200692:	8d71                	and	a0,a0,a2
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200694:	01146433          	or	s0,s0,a7
ffffffffc0200698:	0086969b          	slliw	a3,a3,0x8
ffffffffc020069c:	010a6a33          	or	s4,s4,a6
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006a0:	8e6d                	and	a2,a2,a1
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006a2:	0087979b          	slliw	a5,a5,0x8
ffffffffc02006a6:	8c49                	or	s0,s0,a0
ffffffffc02006a8:	0166f6b3          	and	a3,a3,s6
ffffffffc02006ac:	00ca6a33          	or	s4,s4,a2
ffffffffc02006b0:	0167f7b3          	and	a5,a5,s6
ffffffffc02006b4:	8c55                	or	s0,s0,a3
ffffffffc02006b6:	00fa6a33          	or	s4,s4,a5
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006ba:	1402                	slli	s0,s0,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc02006bc:	1a02                	slli	s4,s4,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006be:	9001                	srli	s0,s0,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc02006c0:	020a5a13          	srli	s4,s4,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006c4:	943a                	add	s0,s0,a4
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc02006c6:	9a3a                	add	s4,s4,a4
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006c8:	00ff0c37          	lui	s8,0xff0
        switch (token) {
ffffffffc02006cc:	4b8d                	li	s7,3
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02006ce:	00005917          	auipc	s2,0x5
ffffffffc02006d2:	5ba90913          	addi	s2,s2,1466 # ffffffffc0205c88 <commands+0x130>
ffffffffc02006d6:	49bd                	li	s3,15
        switch (token) {
ffffffffc02006d8:	4d91                	li	s11,4
ffffffffc02006da:	4d05                	li	s10,1
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc02006dc:	00005497          	auipc	s1,0x5
ffffffffc02006e0:	5a448493          	addi	s1,s1,1444 # ffffffffc0205c80 <commands+0x128>
        uint32_t token = fdt32_to_cpu(*struct_ptr++);
ffffffffc02006e4:	000a2703          	lw	a4,0(s4)
ffffffffc02006e8:	004a0a93          	addi	s5,s4,4
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006ec:	0087569b          	srliw	a3,a4,0x8
ffffffffc02006f0:	0187179b          	slliw	a5,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006f4:	0187561b          	srliw	a2,a4,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006f8:	0106969b          	slliw	a3,a3,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006fc:	0107571b          	srliw	a4,a4,0x10
ffffffffc0200700:	8fd1                	or	a5,a5,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200702:	0186f6b3          	and	a3,a3,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200706:	0087171b          	slliw	a4,a4,0x8
ffffffffc020070a:	8fd5                	or	a5,a5,a3
ffffffffc020070c:	00eb7733          	and	a4,s6,a4
ffffffffc0200710:	8fd9                	or	a5,a5,a4
ffffffffc0200712:	2781                	sext.w	a5,a5
        switch (token) {
ffffffffc0200714:	09778c63          	beq	a5,s7,ffffffffc02007ac <dtb_init+0x1ee>
ffffffffc0200718:	00fbea63          	bltu	s7,a5,ffffffffc020072c <dtb_init+0x16e>
ffffffffc020071c:	07a78663          	beq	a5,s10,ffffffffc0200788 <dtb_init+0x1ca>
ffffffffc0200720:	4709                	li	a4,2
ffffffffc0200722:	00e79763          	bne	a5,a4,ffffffffc0200730 <dtb_init+0x172>
ffffffffc0200726:	4c81                	li	s9,0
ffffffffc0200728:	8a56                	mv	s4,s5
ffffffffc020072a:	bf6d                	j	ffffffffc02006e4 <dtb_init+0x126>
ffffffffc020072c:	ffb78ee3          	beq	a5,s11,ffffffffc0200728 <dtb_init+0x16a>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
        // 保存到全局变量，供 PMM 查询
        memory_base = mem_base;
        memory_size = mem_size;
    } else {
        cprintf("Warning: Could not extract memory info from DTB\n");
ffffffffc0200730:	00005517          	auipc	a0,0x5
ffffffffc0200734:	5d050513          	addi	a0,a0,1488 # ffffffffc0205d00 <commands+0x1a8>
ffffffffc0200738:	a5dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    }
    cprintf("DTB init completed\n");
ffffffffc020073c:	00005517          	auipc	a0,0x5
ffffffffc0200740:	5fc50513          	addi	a0,a0,1532 # ffffffffc0205d38 <commands+0x1e0>
}
ffffffffc0200744:	7446                	ld	s0,112(sp)
ffffffffc0200746:	70e6                	ld	ra,120(sp)
ffffffffc0200748:	74a6                	ld	s1,104(sp)
ffffffffc020074a:	7906                	ld	s2,96(sp)
ffffffffc020074c:	69e6                	ld	s3,88(sp)
ffffffffc020074e:	6a46                	ld	s4,80(sp)
ffffffffc0200750:	6aa6                	ld	s5,72(sp)
ffffffffc0200752:	6b06                	ld	s6,64(sp)
ffffffffc0200754:	7be2                	ld	s7,56(sp)
ffffffffc0200756:	7c42                	ld	s8,48(sp)
ffffffffc0200758:	7ca2                	ld	s9,40(sp)
ffffffffc020075a:	7d02                	ld	s10,32(sp)
ffffffffc020075c:	6de2                	ld	s11,24(sp)
ffffffffc020075e:	6109                	addi	sp,sp,128
    cprintf("DTB init completed\n");
ffffffffc0200760:	bc15                	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200762:	7446                	ld	s0,112(sp)
ffffffffc0200764:	70e6                	ld	ra,120(sp)
ffffffffc0200766:	74a6                	ld	s1,104(sp)
ffffffffc0200768:	7906                	ld	s2,96(sp)
ffffffffc020076a:	69e6                	ld	s3,88(sp)
ffffffffc020076c:	6a46                	ld	s4,80(sp)
ffffffffc020076e:	6aa6                	ld	s5,72(sp)
ffffffffc0200770:	6b06                	ld	s6,64(sp)
ffffffffc0200772:	7be2                	ld	s7,56(sp)
ffffffffc0200774:	7c42                	ld	s8,48(sp)
ffffffffc0200776:	7ca2                	ld	s9,40(sp)
ffffffffc0200778:	7d02                	ld	s10,32(sp)
ffffffffc020077a:	6de2                	ld	s11,24(sp)
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc020077c:	00005517          	auipc	a0,0x5
ffffffffc0200780:	4dc50513          	addi	a0,a0,1244 # ffffffffc0205c58 <commands+0x100>
}
ffffffffc0200784:	6109                	addi	sp,sp,128
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc0200786:	b439                	j	ffffffffc0200194 <cprintf>
                int name_len = strlen(name);
ffffffffc0200788:	8556                	mv	a0,s5
ffffffffc020078a:	09a050ef          	jal	ra,ffffffffc0205824 <strlen>
ffffffffc020078e:	8a2a                	mv	s4,a0
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200790:	4619                	li	a2,6
ffffffffc0200792:	85a6                	mv	a1,s1
ffffffffc0200794:	8556                	mv	a0,s5
                int name_len = strlen(name);
ffffffffc0200796:	2a01                	sext.w	s4,s4
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200798:	0f2050ef          	jal	ra,ffffffffc020588a <strncmp>
ffffffffc020079c:	e111                	bnez	a0,ffffffffc02007a0 <dtb_init+0x1e2>
                    in_memory_node = 1;
ffffffffc020079e:	4c85                	li	s9,1
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + name_len + 4) & ~3);
ffffffffc02007a0:	0a91                	addi	s5,s5,4
ffffffffc02007a2:	9ad2                	add	s5,s5,s4
ffffffffc02007a4:	ffcafa93          	andi	s5,s5,-4
        switch (token) {
ffffffffc02007a8:	8a56                	mv	s4,s5
ffffffffc02007aa:	bf2d                	j	ffffffffc02006e4 <dtb_init+0x126>
                uint32_t prop_len = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007ac:	004a2783          	lw	a5,4(s4)
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007b0:	00ca0693          	addi	a3,s4,12
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007b4:	0087d71b          	srliw	a4,a5,0x8
ffffffffc02007b8:	01879a9b          	slliw	s5,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007bc:	0187d61b          	srliw	a2,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007c0:	0107171b          	slliw	a4,a4,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007c4:	0107d79b          	srliw	a5,a5,0x10
ffffffffc02007c8:	00caeab3          	or	s5,s5,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007cc:	01877733          	and	a4,a4,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007d0:	0087979b          	slliw	a5,a5,0x8
ffffffffc02007d4:	00eaeab3          	or	s5,s5,a4
ffffffffc02007d8:	00fb77b3          	and	a5,s6,a5
ffffffffc02007dc:	00faeab3          	or	s5,s5,a5
ffffffffc02007e0:	2a81                	sext.w	s5,s5
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02007e2:	000c9c63          	bnez	s9,ffffffffc02007fa <dtb_init+0x23c>
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + prop_len + 3) & ~3);
ffffffffc02007e6:	1a82                	slli	s5,s5,0x20
ffffffffc02007e8:	00368793          	addi	a5,a3,3
ffffffffc02007ec:	020ada93          	srli	s5,s5,0x20
ffffffffc02007f0:	9abe                	add	s5,s5,a5
ffffffffc02007f2:	ffcafa93          	andi	s5,s5,-4
        switch (token) {
ffffffffc02007f6:	8a56                	mv	s4,s5
ffffffffc02007f8:	b5f5                	j	ffffffffc02006e4 <dtb_init+0x126>
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007fa:	008a2783          	lw	a5,8(s4)
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02007fe:	85ca                	mv	a1,s2
ffffffffc0200800:	e436                	sd	a3,8(sp)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200802:	0087d51b          	srliw	a0,a5,0x8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200806:	0187d61b          	srliw	a2,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020080a:	0187971b          	slliw	a4,a5,0x18
ffffffffc020080e:	0105151b          	slliw	a0,a0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200812:	0107d79b          	srliw	a5,a5,0x10
ffffffffc0200816:	8f51                	or	a4,a4,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200818:	01857533          	and	a0,a0,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020081c:	0087979b          	slliw	a5,a5,0x8
ffffffffc0200820:	8d59                	or	a0,a0,a4
ffffffffc0200822:	00fb77b3          	and	a5,s6,a5
ffffffffc0200826:	8d5d                	or	a0,a0,a5
                const char *prop_name = strings_base + prop_nameoff;
ffffffffc0200828:	1502                	slli	a0,a0,0x20
ffffffffc020082a:	9101                	srli	a0,a0,0x20
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc020082c:	9522                	add	a0,a0,s0
ffffffffc020082e:	03e050ef          	jal	ra,ffffffffc020586c <strcmp>
ffffffffc0200832:	66a2                	ld	a3,8(sp)
ffffffffc0200834:	f94d                	bnez	a0,ffffffffc02007e6 <dtb_init+0x228>
ffffffffc0200836:	fb59f8e3          	bgeu	s3,s5,ffffffffc02007e6 <dtb_init+0x228>
                    *mem_base = fdt64_to_cpu(reg_data[0]);
ffffffffc020083a:	00ca3783          	ld	a5,12(s4)
                    *mem_size = fdt64_to_cpu(reg_data[1]);
ffffffffc020083e:	014a3703          	ld	a4,20(s4)
        cprintf("Physical Memory from DTB:\n");
ffffffffc0200842:	00005517          	auipc	a0,0x5
ffffffffc0200846:	44e50513          	addi	a0,a0,1102 # ffffffffc0205c90 <commands+0x138>
           fdt32_to_cpu(x >> 32);
ffffffffc020084a:	4207d613          	srai	a2,a5,0x20
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020084e:	0087d31b          	srliw	t1,a5,0x8
           fdt32_to_cpu(x >> 32);
ffffffffc0200852:	42075593          	srai	a1,a4,0x20
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200856:	0187de1b          	srliw	t3,a5,0x18
ffffffffc020085a:	0186581b          	srliw	a6,a2,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020085e:	0187941b          	slliw	s0,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200862:	0107d89b          	srliw	a7,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200866:	0187d693          	srli	a3,a5,0x18
ffffffffc020086a:	01861f1b          	slliw	t5,a2,0x18
ffffffffc020086e:	0087579b          	srliw	a5,a4,0x8
ffffffffc0200872:	0103131b          	slliw	t1,t1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200876:	0106561b          	srliw	a2,a2,0x10
ffffffffc020087a:	010f6f33          	or	t5,t5,a6
ffffffffc020087e:	0187529b          	srliw	t0,a4,0x18
ffffffffc0200882:	0185df9b          	srliw	t6,a1,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200886:	01837333          	and	t1,t1,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020088a:	01c46433          	or	s0,s0,t3
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020088e:	0186f6b3          	and	a3,a3,s8
ffffffffc0200892:	01859e1b          	slliw	t3,a1,0x18
ffffffffc0200896:	01871e9b          	slliw	t4,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020089a:	0107581b          	srliw	a6,a4,0x10
ffffffffc020089e:	0086161b          	slliw	a2,a2,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008a2:	8361                	srli	a4,a4,0x18
ffffffffc02008a4:	0107979b          	slliw	a5,a5,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008a8:	0105d59b          	srliw	a1,a1,0x10
ffffffffc02008ac:	01e6e6b3          	or	a3,a3,t5
ffffffffc02008b0:	00cb7633          	and	a2,s6,a2
ffffffffc02008b4:	0088181b          	slliw	a6,a6,0x8
ffffffffc02008b8:	0085959b          	slliw	a1,a1,0x8
ffffffffc02008bc:	00646433          	or	s0,s0,t1
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008c0:	0187f7b3          	and	a5,a5,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008c4:	01fe6333          	or	t1,t3,t6
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008c8:	01877c33          	and	s8,a4,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008cc:	0088989b          	slliw	a7,a7,0x8
ffffffffc02008d0:	011b78b3          	and	a7,s6,a7
ffffffffc02008d4:	005eeeb3          	or	t4,t4,t0
ffffffffc02008d8:	00c6e733          	or	a4,a3,a2
ffffffffc02008dc:	006c6c33          	or	s8,s8,t1
ffffffffc02008e0:	010b76b3          	and	a3,s6,a6
ffffffffc02008e4:	00bb7b33          	and	s6,s6,a1
ffffffffc02008e8:	01d7e7b3          	or	a5,a5,t4
ffffffffc02008ec:	016c6b33          	or	s6,s8,s6
ffffffffc02008f0:	01146433          	or	s0,s0,a7
ffffffffc02008f4:	8fd5                	or	a5,a5,a3
           fdt32_to_cpu(x >> 32);
ffffffffc02008f6:	1702                	slli	a4,a4,0x20
ffffffffc02008f8:	1b02                	slli	s6,s6,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc02008fa:	1782                	slli	a5,a5,0x20
           fdt32_to_cpu(x >> 32);
ffffffffc02008fc:	9301                	srli	a4,a4,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc02008fe:	1402                	slli	s0,s0,0x20
           fdt32_to_cpu(x >> 32);
ffffffffc0200900:	020b5b13          	srli	s6,s6,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc0200904:	0167eb33          	or	s6,a5,s6
ffffffffc0200908:	8c59                	or	s0,s0,a4
        cprintf("Physical Memory from DTB:\n");
ffffffffc020090a:	88bff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  Base: 0x%016lx\n", mem_base);
ffffffffc020090e:	85a2                	mv	a1,s0
ffffffffc0200910:	00005517          	auipc	a0,0x5
ffffffffc0200914:	3a050513          	addi	a0,a0,928 # ffffffffc0205cb0 <commands+0x158>
ffffffffc0200918:	87dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  Size: 0x%016lx (%ld MB)\n", mem_size, mem_size / (1024 * 1024));
ffffffffc020091c:	014b5613          	srli	a2,s6,0x14
ffffffffc0200920:	85da                	mv	a1,s6
ffffffffc0200922:	00005517          	auipc	a0,0x5
ffffffffc0200926:	3a650513          	addi	a0,a0,934 # ffffffffc0205cc8 <commands+0x170>
ffffffffc020092a:	86bff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
ffffffffc020092e:	008b05b3          	add	a1,s6,s0
ffffffffc0200932:	15fd                	addi	a1,a1,-1
ffffffffc0200934:	00005517          	auipc	a0,0x5
ffffffffc0200938:	3b450513          	addi	a0,a0,948 # ffffffffc0205ce8 <commands+0x190>
ffffffffc020093c:	859ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("DTB init completed\n");
ffffffffc0200940:	00005517          	auipc	a0,0x5
ffffffffc0200944:	3f850513          	addi	a0,a0,1016 # ffffffffc0205d38 <commands+0x1e0>
        memory_base = mem_base;
ffffffffc0200948:	000b1797          	auipc	a5,0xb1
ffffffffc020094c:	c887b023          	sd	s0,-896(a5) # ffffffffc02b15c8 <memory_base>
        memory_size = mem_size;
ffffffffc0200950:	000b1797          	auipc	a5,0xb1
ffffffffc0200954:	c967b023          	sd	s6,-896(a5) # ffffffffc02b15d0 <memory_size>
    cprintf("DTB init completed\n");
ffffffffc0200958:	b3f5                	j	ffffffffc0200744 <dtb_init+0x186>

ffffffffc020095a <get_memory_base>:

uint64_t get_memory_base(void) {
    return memory_base;
}
ffffffffc020095a:	000b1517          	auipc	a0,0xb1
ffffffffc020095e:	c6e53503          	ld	a0,-914(a0) # ffffffffc02b15c8 <memory_base>
ffffffffc0200962:	8082                	ret

ffffffffc0200964 <get_memory_size>:

uint64_t get_memory_size(void) {
    return memory_size;
}
ffffffffc0200964:	000b1517          	auipc	a0,0xb1
ffffffffc0200968:	c6c53503          	ld	a0,-916(a0) # ffffffffc02b15d0 <memory_size>
ffffffffc020096c:	8082                	ret

ffffffffc020096e <intr_enable>:
#include <intr.h>
#include <riscv.h>

/* intr_enable - enable irq interrupt */
void intr_enable(void) { set_csr(sstatus, SSTATUS_SIE); }
ffffffffc020096e:	100167f3          	csrrsi	a5,sstatus,2
ffffffffc0200972:	8082                	ret

ffffffffc0200974 <intr_disable>:

/* intr_disable - disable irq interrupt */
void intr_disable(void) { clear_csr(sstatus, SSTATUS_SIE); }
ffffffffc0200974:	100177f3          	csrrci	a5,sstatus,2
ffffffffc0200978:	8082                	ret

ffffffffc020097a <pic_init>:
#include <picirq.h>

void pic_enable(unsigned int irq) {}

/* pic_init - initialize the 8259A interrupt controllers */
void pic_init(void) {}
ffffffffc020097a:	8082                	ret

ffffffffc020097c <idt_init>:
void idt_init(void)
{
    extern void __alltraps(void);
    /* Set sscratch register to 0, indicating to exception vector that we are
     * presently executing in the kernel */
    write_csr(sscratch, 0);
ffffffffc020097c:	14005073          	csrwi	sscratch,0
    /* Set the exception vector address */
    write_csr(stvec, &__alltraps);
ffffffffc0200980:	00000797          	auipc	a5,0x0
ffffffffc0200984:	4f078793          	addi	a5,a5,1264 # ffffffffc0200e70 <__alltraps>
ffffffffc0200988:	10579073          	csrw	stvec,a5
    /* Allow kernel to access user memory */
    set_csr(sstatus, SSTATUS_SUM);
ffffffffc020098c:	000407b7          	lui	a5,0x40
ffffffffc0200990:	1007a7f3          	csrrs	a5,sstatus,a5
}
ffffffffc0200994:	8082                	ret

ffffffffc0200996 <print_regs>:
    cprintf("  cause    0x%08x\n", tf->cause);
}

void print_regs(struct pushregs *gpr)
{
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc0200996:	610c                	ld	a1,0(a0)
{
ffffffffc0200998:	1141                	addi	sp,sp,-16
ffffffffc020099a:	e022                	sd	s0,0(sp)
ffffffffc020099c:	842a                	mv	s0,a0
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc020099e:	00005517          	auipc	a0,0x5
ffffffffc02009a2:	3b250513          	addi	a0,a0,946 # ffffffffc0205d50 <commands+0x1f8>
{
ffffffffc02009a6:	e406                	sd	ra,8(sp)
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc02009a8:	fecff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  ra       0x%08x\n", gpr->ra);
ffffffffc02009ac:	640c                	ld	a1,8(s0)
ffffffffc02009ae:	00005517          	auipc	a0,0x5
ffffffffc02009b2:	3ba50513          	addi	a0,a0,954 # ffffffffc0205d68 <commands+0x210>
ffffffffc02009b6:	fdeff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  sp       0x%08x\n", gpr->sp);
ffffffffc02009ba:	680c                	ld	a1,16(s0)
ffffffffc02009bc:	00005517          	auipc	a0,0x5
ffffffffc02009c0:	3c450513          	addi	a0,a0,964 # ffffffffc0205d80 <commands+0x228>
ffffffffc02009c4:	fd0ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  gp       0x%08x\n", gpr->gp);
ffffffffc02009c8:	6c0c                	ld	a1,24(s0)
ffffffffc02009ca:	00005517          	auipc	a0,0x5
ffffffffc02009ce:	3ce50513          	addi	a0,a0,974 # ffffffffc0205d98 <commands+0x240>
ffffffffc02009d2:	fc2ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  tp       0x%08x\n", gpr->tp);
ffffffffc02009d6:	700c                	ld	a1,32(s0)
ffffffffc02009d8:	00005517          	auipc	a0,0x5
ffffffffc02009dc:	3d850513          	addi	a0,a0,984 # ffffffffc0205db0 <commands+0x258>
ffffffffc02009e0:	fb4ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t0       0x%08x\n", gpr->t0);
ffffffffc02009e4:	740c                	ld	a1,40(s0)
ffffffffc02009e6:	00005517          	auipc	a0,0x5
ffffffffc02009ea:	3e250513          	addi	a0,a0,994 # ffffffffc0205dc8 <commands+0x270>
ffffffffc02009ee:	fa6ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t1       0x%08x\n", gpr->t1);
ffffffffc02009f2:	780c                	ld	a1,48(s0)
ffffffffc02009f4:	00005517          	auipc	a0,0x5
ffffffffc02009f8:	3ec50513          	addi	a0,a0,1004 # ffffffffc0205de0 <commands+0x288>
ffffffffc02009fc:	f98ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t2       0x%08x\n", gpr->t2);
ffffffffc0200a00:	7c0c                	ld	a1,56(s0)
ffffffffc0200a02:	00005517          	auipc	a0,0x5
ffffffffc0200a06:	3f650513          	addi	a0,a0,1014 # ffffffffc0205df8 <commands+0x2a0>
ffffffffc0200a0a:	f8aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s0       0x%08x\n", gpr->s0);
ffffffffc0200a0e:	602c                	ld	a1,64(s0)
ffffffffc0200a10:	00005517          	auipc	a0,0x5
ffffffffc0200a14:	40050513          	addi	a0,a0,1024 # ffffffffc0205e10 <commands+0x2b8>
ffffffffc0200a18:	f7cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s1       0x%08x\n", gpr->s1);
ffffffffc0200a1c:	642c                	ld	a1,72(s0)
ffffffffc0200a1e:	00005517          	auipc	a0,0x5
ffffffffc0200a22:	40a50513          	addi	a0,a0,1034 # ffffffffc0205e28 <commands+0x2d0>
ffffffffc0200a26:	f6eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a0       0x%08x\n", gpr->a0);
ffffffffc0200a2a:	682c                	ld	a1,80(s0)
ffffffffc0200a2c:	00005517          	auipc	a0,0x5
ffffffffc0200a30:	41450513          	addi	a0,a0,1044 # ffffffffc0205e40 <commands+0x2e8>
ffffffffc0200a34:	f60ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a1       0x%08x\n", gpr->a1);
ffffffffc0200a38:	6c2c                	ld	a1,88(s0)
ffffffffc0200a3a:	00005517          	auipc	a0,0x5
ffffffffc0200a3e:	41e50513          	addi	a0,a0,1054 # ffffffffc0205e58 <commands+0x300>
ffffffffc0200a42:	f52ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a2       0x%08x\n", gpr->a2);
ffffffffc0200a46:	702c                	ld	a1,96(s0)
ffffffffc0200a48:	00005517          	auipc	a0,0x5
ffffffffc0200a4c:	42850513          	addi	a0,a0,1064 # ffffffffc0205e70 <commands+0x318>
ffffffffc0200a50:	f44ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a3       0x%08x\n", gpr->a3);
ffffffffc0200a54:	742c                	ld	a1,104(s0)
ffffffffc0200a56:	00005517          	auipc	a0,0x5
ffffffffc0200a5a:	43250513          	addi	a0,a0,1074 # ffffffffc0205e88 <commands+0x330>
ffffffffc0200a5e:	f36ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a4       0x%08x\n", gpr->a4);
ffffffffc0200a62:	782c                	ld	a1,112(s0)
ffffffffc0200a64:	00005517          	auipc	a0,0x5
ffffffffc0200a68:	43c50513          	addi	a0,a0,1084 # ffffffffc0205ea0 <commands+0x348>
ffffffffc0200a6c:	f28ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a5       0x%08x\n", gpr->a5);
ffffffffc0200a70:	7c2c                	ld	a1,120(s0)
ffffffffc0200a72:	00005517          	auipc	a0,0x5
ffffffffc0200a76:	44650513          	addi	a0,a0,1094 # ffffffffc0205eb8 <commands+0x360>
ffffffffc0200a7a:	f1aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a6       0x%08x\n", gpr->a6);
ffffffffc0200a7e:	604c                	ld	a1,128(s0)
ffffffffc0200a80:	00005517          	auipc	a0,0x5
ffffffffc0200a84:	45050513          	addi	a0,a0,1104 # ffffffffc0205ed0 <commands+0x378>
ffffffffc0200a88:	f0cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a7       0x%08x\n", gpr->a7);
ffffffffc0200a8c:	644c                	ld	a1,136(s0)
ffffffffc0200a8e:	00005517          	auipc	a0,0x5
ffffffffc0200a92:	45a50513          	addi	a0,a0,1114 # ffffffffc0205ee8 <commands+0x390>
ffffffffc0200a96:	efeff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s2       0x%08x\n", gpr->s2);
ffffffffc0200a9a:	684c                	ld	a1,144(s0)
ffffffffc0200a9c:	00005517          	auipc	a0,0x5
ffffffffc0200aa0:	46450513          	addi	a0,a0,1124 # ffffffffc0205f00 <commands+0x3a8>
ffffffffc0200aa4:	ef0ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s3       0x%08x\n", gpr->s3);
ffffffffc0200aa8:	6c4c                	ld	a1,152(s0)
ffffffffc0200aaa:	00005517          	auipc	a0,0x5
ffffffffc0200aae:	46e50513          	addi	a0,a0,1134 # ffffffffc0205f18 <commands+0x3c0>
ffffffffc0200ab2:	ee2ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s4       0x%08x\n", gpr->s4);
ffffffffc0200ab6:	704c                	ld	a1,160(s0)
ffffffffc0200ab8:	00005517          	auipc	a0,0x5
ffffffffc0200abc:	47850513          	addi	a0,a0,1144 # ffffffffc0205f30 <commands+0x3d8>
ffffffffc0200ac0:	ed4ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s5       0x%08x\n", gpr->s5);
ffffffffc0200ac4:	744c                	ld	a1,168(s0)
ffffffffc0200ac6:	00005517          	auipc	a0,0x5
ffffffffc0200aca:	48250513          	addi	a0,a0,1154 # ffffffffc0205f48 <commands+0x3f0>
ffffffffc0200ace:	ec6ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s6       0x%08x\n", gpr->s6);
ffffffffc0200ad2:	784c                	ld	a1,176(s0)
ffffffffc0200ad4:	00005517          	auipc	a0,0x5
ffffffffc0200ad8:	48c50513          	addi	a0,a0,1164 # ffffffffc0205f60 <commands+0x408>
ffffffffc0200adc:	eb8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s7       0x%08x\n", gpr->s7);
ffffffffc0200ae0:	7c4c                	ld	a1,184(s0)
ffffffffc0200ae2:	00005517          	auipc	a0,0x5
ffffffffc0200ae6:	49650513          	addi	a0,a0,1174 # ffffffffc0205f78 <commands+0x420>
ffffffffc0200aea:	eaaff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s8       0x%08x\n", gpr->s8);
ffffffffc0200aee:	606c                	ld	a1,192(s0)
ffffffffc0200af0:	00005517          	auipc	a0,0x5
ffffffffc0200af4:	4a050513          	addi	a0,a0,1184 # ffffffffc0205f90 <commands+0x438>
ffffffffc0200af8:	e9cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s9       0x%08x\n", gpr->s9);
ffffffffc0200afc:	646c                	ld	a1,200(s0)
ffffffffc0200afe:	00005517          	auipc	a0,0x5
ffffffffc0200b02:	4aa50513          	addi	a0,a0,1194 # ffffffffc0205fa8 <commands+0x450>
ffffffffc0200b06:	e8eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s10      0x%08x\n", gpr->s10);
ffffffffc0200b0a:	686c                	ld	a1,208(s0)
ffffffffc0200b0c:	00005517          	auipc	a0,0x5
ffffffffc0200b10:	4b450513          	addi	a0,a0,1204 # ffffffffc0205fc0 <commands+0x468>
ffffffffc0200b14:	e80ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s11      0x%08x\n", gpr->s11);
ffffffffc0200b18:	6c6c                	ld	a1,216(s0)
ffffffffc0200b1a:	00005517          	auipc	a0,0x5
ffffffffc0200b1e:	4be50513          	addi	a0,a0,1214 # ffffffffc0205fd8 <commands+0x480>
ffffffffc0200b22:	e72ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t3       0x%08x\n", gpr->t3);
ffffffffc0200b26:	706c                	ld	a1,224(s0)
ffffffffc0200b28:	00005517          	auipc	a0,0x5
ffffffffc0200b2c:	4c850513          	addi	a0,a0,1224 # ffffffffc0205ff0 <commands+0x498>
ffffffffc0200b30:	e64ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t4       0x%08x\n", gpr->t4);
ffffffffc0200b34:	746c                	ld	a1,232(s0)
ffffffffc0200b36:	00005517          	auipc	a0,0x5
ffffffffc0200b3a:	4d250513          	addi	a0,a0,1234 # ffffffffc0206008 <commands+0x4b0>
ffffffffc0200b3e:	e56ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t5       0x%08x\n", gpr->t5);
ffffffffc0200b42:	786c                	ld	a1,240(s0)
ffffffffc0200b44:	00005517          	auipc	a0,0x5
ffffffffc0200b48:	4dc50513          	addi	a0,a0,1244 # ffffffffc0206020 <commands+0x4c8>
ffffffffc0200b4c:	e48ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b50:	7c6c                	ld	a1,248(s0)
}
ffffffffc0200b52:	6402                	ld	s0,0(sp)
ffffffffc0200b54:	60a2                	ld	ra,8(sp)
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b56:	00005517          	auipc	a0,0x5
ffffffffc0200b5a:	4e250513          	addi	a0,a0,1250 # ffffffffc0206038 <commands+0x4e0>
}
ffffffffc0200b5e:	0141                	addi	sp,sp,16
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b60:	e34ff06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0200b64 <print_trapframe>:
{
ffffffffc0200b64:	1141                	addi	sp,sp,-16
ffffffffc0200b66:	e022                	sd	s0,0(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b68:	85aa                	mv	a1,a0
{
ffffffffc0200b6a:	842a                	mv	s0,a0
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b6c:	00005517          	auipc	a0,0x5
ffffffffc0200b70:	4e450513          	addi	a0,a0,1252 # ffffffffc0206050 <commands+0x4f8>
{
ffffffffc0200b74:	e406                	sd	ra,8(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b76:	e1eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    print_regs(&tf->gpr);
ffffffffc0200b7a:	8522                	mv	a0,s0
ffffffffc0200b7c:	e1bff0ef          	jal	ra,ffffffffc0200996 <print_regs>
    cprintf("  status   0x%08x\n", tf->status);
ffffffffc0200b80:	10043583          	ld	a1,256(s0)
ffffffffc0200b84:	00005517          	auipc	a0,0x5
ffffffffc0200b88:	4e450513          	addi	a0,a0,1252 # ffffffffc0206068 <commands+0x510>
ffffffffc0200b8c:	e08ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  epc      0x%08x\n", tf->epc);
ffffffffc0200b90:	10843583          	ld	a1,264(s0)
ffffffffc0200b94:	00005517          	auipc	a0,0x5
ffffffffc0200b98:	4ec50513          	addi	a0,a0,1260 # ffffffffc0206080 <commands+0x528>
ffffffffc0200b9c:	df8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  tval 0x%08x\n", tf->tval);
ffffffffc0200ba0:	11043583          	ld	a1,272(s0)
ffffffffc0200ba4:	00005517          	auipc	a0,0x5
ffffffffc0200ba8:	4f450513          	addi	a0,a0,1268 # ffffffffc0206098 <commands+0x540>
ffffffffc0200bac:	de8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bb0:	11843583          	ld	a1,280(s0)
}
ffffffffc0200bb4:	6402                	ld	s0,0(sp)
ffffffffc0200bb6:	60a2                	ld	ra,8(sp)
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bb8:	00005517          	auipc	a0,0x5
ffffffffc0200bbc:	4f050513          	addi	a0,a0,1264 # ffffffffc02060a8 <commands+0x550>
}
ffffffffc0200bc0:	0141                	addi	sp,sp,16
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bc2:	dd2ff06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0200bc6 <interrupt_handler>:
extern struct mm_struct *check_mm_struct;

//lab3 请补充你在lab3中的代码
//lab3 function2 2513328
void interrupt_handler(struct trapframe *tf) {
    uintptr_t cause = tf->cause & ~((uintptr_t)1 << (sizeof(uintptr_t) * 8 - 1));
ffffffffc0200bc6:	11853583          	ld	a1,280(a0)
void interrupt_handler(struct trapframe *tf) {
ffffffffc0200bca:	1141                	addi	sp,sp,-16
ffffffffc0200bcc:	e022                	sd	s0,0(sp)
    uintptr_t cause = tf->cause & ~((uintptr_t)1 << (sizeof(uintptr_t) * 8 - 1));
ffffffffc0200bce:	0586                	slli	a1,a1,0x1
void interrupt_handler(struct trapframe *tf) {
ffffffffc0200bd0:	e406                	sd	ra,8(sp)
ffffffffc0200bd2:	47ad                	li	a5,11
    uintptr_t cause = tf->cause & ~((uintptr_t)1 << (sizeof(uintptr_t) * 8 - 1));
ffffffffc0200bd4:	8185                	srli	a1,a1,0x1
void interrupt_handler(struct trapframe *tf) {
ffffffffc0200bd6:	842a                	mv	s0,a0
ffffffffc0200bd8:	0cb7e363          	bltu	a5,a1,ffffffffc0200c9e <interrupt_handler+0xd8>
ffffffffc0200bdc:	00005717          	auipc	a4,0x5
ffffffffc0200be0:	66c70713          	addi	a4,a4,1644 # ffffffffc0206248 <commands+0x6f0>
ffffffffc0200be4:	058a                	slli	a1,a1,0x2
ffffffffc0200be6:	95ba                	add	a1,a1,a4
ffffffffc0200be8:	419c                	lw	a5,0(a1)
ffffffffc0200bea:	97ba                	add	a5,a5,a4
ffffffffc0200bec:	8782                	jr	a5
        break;
    case IRQ_S_EXT:
        cprintf("Supervisor external interrupt\n");
        break;
    case IRQ_H_EXT:
        cprintf("Hypervisor external interrupt\n");
ffffffffc0200bee:	00005517          	auipc	a0,0x5
ffffffffc0200bf2:	5fa50513          	addi	a0,a0,1530 # ffffffffc02061e8 <commands+0x690>
    default:
        cprintf("Unknown interrupt: cause %d\n", (int)cause);
        print_trapframe(tf);
        break;
    }
}
ffffffffc0200bf6:	6402                	ld	s0,0(sp)
ffffffffc0200bf8:	60a2                	ld	ra,8(sp)
ffffffffc0200bfa:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200bfc:	d98ff06f          	j	ffffffffc0200194 <cprintf>
        cprintf("Machine external interrupt\n");
ffffffffc0200c00:	00005517          	auipc	a0,0x5
ffffffffc0200c04:	60850513          	addi	a0,a0,1544 # ffffffffc0206208 <commands+0x6b0>
ffffffffc0200c08:	b7fd                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("User software interrupt\n");
ffffffffc0200c0a:	00005517          	auipc	a0,0x5
ffffffffc0200c0e:	4b650513          	addi	a0,a0,1206 # ffffffffc02060c0 <commands+0x568>
ffffffffc0200c12:	b7d5                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("Supervisor software interrupt\n");
ffffffffc0200c14:	00005517          	auipc	a0,0x5
ffffffffc0200c18:	4cc50513          	addi	a0,a0,1228 # ffffffffc02060e0 <commands+0x588>
ffffffffc0200c1c:	bfe9                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("Hypervisor software interrupt\n");
ffffffffc0200c1e:	00005517          	auipc	a0,0x5
ffffffffc0200c22:	4e250513          	addi	a0,a0,1250 # ffffffffc0206100 <commands+0x5a8>
ffffffffc0200c26:	bfc1                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("Machine software interrupt\n");
ffffffffc0200c28:	00005517          	auipc	a0,0x5
ffffffffc0200c2c:	4f850513          	addi	a0,a0,1272 # ffffffffc0206120 <commands+0x5c8>
ffffffffc0200c30:	b7d9                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("User timer interrupt\n");
ffffffffc0200c32:	00005517          	auipc	a0,0x5
ffffffffc0200c36:	50e50513          	addi	a0,a0,1294 # ffffffffc0206140 <commands+0x5e8>
ffffffffc0200c3a:	bf75                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        clock_set_next_event();
ffffffffc0200c3c:	8f7ff0ef          	jal	ra,ffffffffc0200532 <clock_set_next_event>
        ticks++;
ffffffffc0200c40:	000b1797          	auipc	a5,0xb1
ffffffffc0200c44:	97878793          	addi	a5,a5,-1672 # ffffffffc02b15b8 <ticks>
ffffffffc0200c48:	6398                	ld	a4,0(a5)
        if (current != NULL && !trap_in_kernel(tf)) {
ffffffffc0200c4a:	000b1697          	auipc	a3,0xb1
ffffffffc0200c4e:	9ce6b683          	ld	a3,-1586(a3) # ffffffffc02b1618 <current>
        ticks++;
ffffffffc0200c52:	0705                	addi	a4,a4,1
ffffffffc0200c54:	e398                	sd	a4,0(a5)
        if (current != NULL && !trap_in_kernel(tf)) {
ffffffffc0200c56:	c691                	beqz	a3,ffffffffc0200c62 <interrupt_handler+0x9c>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200c58:	10043703          	ld	a4,256(s0)
ffffffffc0200c5c:	10077713          	andi	a4,a4,256
        if (current != NULL && !trap_in_kernel(tf)) {
ffffffffc0200c60:	cb39                	beqz	a4,ffffffffc0200cb6 <interrupt_handler+0xf0>
        if (ticks % TICK_NUM == 0) {
ffffffffc0200c62:	639c                	ld	a5,0(a5)
ffffffffc0200c64:	06400713          	li	a4,100
ffffffffc0200c68:	02e7f7b3          	remu	a5,a5,a4
ffffffffc0200c6c:	cba1                	beqz	a5,ffffffffc0200cbc <interrupt_handler+0xf6>
}
ffffffffc0200c6e:	60a2                	ld	ra,8(sp)
ffffffffc0200c70:	6402                	ld	s0,0(sp)
ffffffffc0200c72:	0141                	addi	sp,sp,16
ffffffffc0200c74:	8082                	ret
        cprintf("Hypervisor timer interrupt\n");
ffffffffc0200c76:	00005517          	auipc	a0,0x5
ffffffffc0200c7a:	4f250513          	addi	a0,a0,1266 # ffffffffc0206168 <commands+0x610>
ffffffffc0200c7e:	bfa5                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("User external interrupt\n");
ffffffffc0200c80:	00005517          	auipc	a0,0x5
ffffffffc0200c84:	52850513          	addi	a0,a0,1320 # ffffffffc02061a8 <commands+0x650>
ffffffffc0200c88:	b7bd                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("Supervisor external interrupt\n");
ffffffffc0200c8a:	00005517          	auipc	a0,0x5
ffffffffc0200c8e:	53e50513          	addi	a0,a0,1342 # ffffffffc02061c8 <commands+0x670>
ffffffffc0200c92:	b795                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("Machine timer interrupt\n");
ffffffffc0200c94:	00005517          	auipc	a0,0x5
ffffffffc0200c98:	4f450513          	addi	a0,a0,1268 # ffffffffc0206188 <commands+0x630>
ffffffffc0200c9c:	bfa9                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("Unknown interrupt: cause %d\n", (int)cause);
ffffffffc0200c9e:	2581                	sext.w	a1,a1
ffffffffc0200ca0:	00005517          	auipc	a0,0x5
ffffffffc0200ca4:	58850513          	addi	a0,a0,1416 # ffffffffc0206228 <commands+0x6d0>
ffffffffc0200ca8:	cecff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        print_trapframe(tf);
ffffffffc0200cac:	8522                	mv	a0,s0
}
ffffffffc0200cae:	6402                	ld	s0,0(sp)
ffffffffc0200cb0:	60a2                	ld	ra,8(sp)
ffffffffc0200cb2:	0141                	addi	sp,sp,16
        print_trapframe(tf);
ffffffffc0200cb4:	bd45                	j	ffffffffc0200b64 <print_trapframe>
            current->need_resched = 1;
ffffffffc0200cb6:	4705                	li	a4,1
ffffffffc0200cb8:	ee98                	sd	a4,24(a3)
ffffffffc0200cba:	b765                	j	ffffffffc0200c62 <interrupt_handler+0x9c>
    cprintf("%d ticks\n", TICK_NUM);
ffffffffc0200cbc:	06400593          	li	a1,100
ffffffffc0200cc0:	00005517          	auipc	a0,0x5
ffffffffc0200cc4:	49850513          	addi	a0,a0,1176 # ffffffffc0206158 <commands+0x600>
ffffffffc0200cc8:	cccff0ef          	jal	ra,ffffffffc0200194 <cprintf>
            if (++tick_messages == SHUTDOWN_AFTER) {
ffffffffc0200ccc:	000b1717          	auipc	a4,0xb1
ffffffffc0200cd0:	90c70713          	addi	a4,a4,-1780 # ffffffffc02b15d8 <tick_messages.0>
ffffffffc0200cd4:	631c                	ld	a5,0(a4)
ffffffffc0200cd6:	46a9                	li	a3,10
ffffffffc0200cd8:	0785                	addi	a5,a5,1
ffffffffc0200cda:	e31c                	sd	a5,0(a4)
ffffffffc0200cdc:	f8d799e3          	bne	a5,a3,ffffffffc0200c6e <interrupt_handler+0xa8>
	SBI_CALL_0(SBI_SHUTDOWN);
ffffffffc0200ce0:	4501                	li	a0,0
ffffffffc0200ce2:	4581                	li	a1,0
ffffffffc0200ce4:	4601                	li	a2,0
ffffffffc0200ce6:	48a1                	li	a7,8
ffffffffc0200ce8:	00000073          	ecall
}
ffffffffc0200cec:	b749                	j	ffffffffc0200c6e <interrupt_handler+0xa8>

ffffffffc0200cee <exception_handler>:
    return (*(const uint16_t *)epc & 0x3) == 0x3 ? 4 : 2;
}

//lab5 function1 2512607 update exception_handler

void exception_handler(struct trapframe *tf) {
ffffffffc0200cee:	1101                	addi	sp,sp,-32
ffffffffc0200cf0:	e426                	sd	s1,8(sp)
    switch (tf->cause) {
ffffffffc0200cf2:	11853483          	ld	s1,280(a0)
void exception_handler(struct trapframe *tf) {
ffffffffc0200cf6:	e822                	sd	s0,16(sp)
ffffffffc0200cf8:	ec06                	sd	ra,24(sp)
ffffffffc0200cfa:	47bd                	li	a5,15
ffffffffc0200cfc:	842a                	mv	s0,a0
ffffffffc0200cfe:	0297e163          	bltu	a5,s1,ffffffffc0200d20 <exception_handler+0x32>
ffffffffc0200d02:	00005697          	auipc	a3,0x5
ffffffffc0200d06:	5f668693          	addi	a3,a3,1526 # ffffffffc02062f8 <commands+0x7a0>
ffffffffc0200d0a:	00249713          	slli	a4,s1,0x2
ffffffffc0200d0e:	9736                	add	a4,a4,a3
ffffffffc0200d10:	431c                	lw	a5,0(a4)
ffffffffc0200d12:	97b6                	add	a5,a5,a3
ffffffffc0200d14:	8782                	jr	a5
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200d16:	10053783          	ld	a5,256(a0)
ffffffffc0200d1a:	1007f793          	andi	a5,a5,256
    case CAUSE_USER_ECALL:
        if (trap_in_kernel(tf)) {
ffffffffc0200d1e:	cbad                	beqz	a5,ffffffffc0200d90 <exception_handler+0xa2>
    case CAUSE_BREAKPOINT:
        cprintf("Breakpoint at 0x%016lx\n", tf->epc);
        tf->epc += trapped_instruction_length(tf->epc);
        break;
    default:
        print_trapframe(tf);
ffffffffc0200d20:	8522                	mv	a0,s0
        break;
    }
}
ffffffffc0200d22:	6442                	ld	s0,16(sp)
ffffffffc0200d24:	60e2                	ld	ra,24(sp)
ffffffffc0200d26:	64a2                	ld	s1,8(sp)
ffffffffc0200d28:	6105                	addi	sp,sp,32
        print_trapframe(tf);
ffffffffc0200d2a:	bd2d                	j	ffffffffc0200b64 <print_trapframe>
        cprintf("Breakpoint at 0x%016lx\n", tf->epc);
ffffffffc0200d2c:	10853583          	ld	a1,264(a0)
ffffffffc0200d30:	00005517          	auipc	a0,0x5
ffffffffc0200d34:	5b050513          	addi	a0,a0,1456 # ffffffffc02062e0 <commands+0x788>
ffffffffc0200d38:	c5cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        tf->epc += trapped_instruction_length(tf->epc);
ffffffffc0200d3c:	10843783          	ld	a5,264(s0)
    return (*(const uint16_t *)epc & 0x3) == 0x3 ? 4 : 2;
ffffffffc0200d40:	460d                	li	a2,3
ffffffffc0200d42:	4691                	li	a3,4
ffffffffc0200d44:	0007d703          	lhu	a4,0(a5)
ffffffffc0200d48:	8b0d                	andi	a4,a4,3
ffffffffc0200d4a:	00c70363          	beq	a4,a2,ffffffffc0200d50 <exception_handler+0x62>
ffffffffc0200d4e:	4689                	li	a3,2
        tf->epc += trapped_instruction_length(tf->epc);
ffffffffc0200d50:	97b6                	add	a5,a5,a3
}
ffffffffc0200d52:	60e2                	ld	ra,24(sp)
        tf->epc += trapped_instruction_length(tf->epc);
ffffffffc0200d54:	10f43423          	sd	a5,264(s0)
}
ffffffffc0200d58:	6442                	ld	s0,16(sp)
ffffffffc0200d5a:	64a2                	ld	s1,8(sp)
ffffffffc0200d5c:	6105                	addi	sp,sp,32
ffffffffc0200d5e:	8082                	ret
        cprintf("Illegal instruction at 0x%016lx\n", tf->epc);
ffffffffc0200d60:	10853583          	ld	a1,264(a0)
ffffffffc0200d64:	00005517          	auipc	a0,0x5
ffffffffc0200d68:	55450513          	addi	a0,a0,1364 # ffffffffc02062b8 <commands+0x760>
ffffffffc0200d6c:	c28ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        tf->epc += trapped_instruction_length(tf->epc);
ffffffffc0200d70:	10843783          	ld	a5,264(s0)
    return (*(const uint16_t *)epc & 0x3) == 0x3 ? 4 : 2;
ffffffffc0200d74:	468d                	li	a3,3
ffffffffc0200d76:	0007d703          	lhu	a4,0(a5)
ffffffffc0200d7a:	8b0d                	andi	a4,a4,3
ffffffffc0200d7c:	02d70563          	beq	a4,a3,ffffffffc0200da6 <exception_handler+0xb8>
        tf->epc += trapped_instruction_length(tf->epc);
ffffffffc0200d80:	97a6                	add	a5,a5,s1
}
ffffffffc0200d82:	60e2                	ld	ra,24(sp)
        tf->epc += trapped_instruction_length(tf->epc);
ffffffffc0200d84:	10f43423          	sd	a5,264(s0)
}
ffffffffc0200d88:	6442                	ld	s0,16(sp)
ffffffffc0200d8a:	64a2                	ld	s1,8(sp)
ffffffffc0200d8c:	6105                	addi	sp,sp,32
ffffffffc0200d8e:	8082                	ret
        tf->epc += 4;
ffffffffc0200d90:	10853783          	ld	a5,264(a0)
}
ffffffffc0200d94:	6442                	ld	s0,16(sp)
ffffffffc0200d96:	60e2                	ld	ra,24(sp)
ffffffffc0200d98:	64a2                	ld	s1,8(sp)
        tf->epc += 4;
ffffffffc0200d9a:	0791                	addi	a5,a5,4
ffffffffc0200d9c:	10f53423          	sd	a5,264(a0)
}
ffffffffc0200da0:	6105                	addi	sp,sp,32
        syscall();
ffffffffc0200da2:	60e0406f          	j	ffffffffc02053b0 <syscall>
    return (*(const uint16_t *)epc & 0x3) == 0x3 ? 4 : 2;
ffffffffc0200da6:	4491                	li	s1,4
ffffffffc0200da8:	bfe1                	j	ffffffffc0200d80 <exception_handler+0x92>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200daa:	10053783          	ld	a5,256(a0)
ffffffffc0200dae:	1007f793          	andi	a5,a5,256
        if (!trap_in_kernel(tf) && current != NULL && current->mm != NULL) {
ffffffffc0200db2:	eb99                	bnez	a5,ffffffffc0200dc8 <exception_handler+0xda>
ffffffffc0200db4:	000b1797          	auipc	a5,0xb1
ffffffffc0200db8:	8647b783          	ld	a5,-1948(a5) # ffffffffc02b1618 <current>
ffffffffc0200dbc:	c791                	beqz	a5,ffffffffc0200dc8 <exception_handler+0xda>
ffffffffc0200dbe:	779c                	ld	a5,40(a5)
ffffffffc0200dc0:	c781                	beqz	a5,ffffffffc0200dc8 <exception_handler+0xda>
            do_exit(-E_FAULT);
ffffffffc0200dc2:	5569                	li	a0,-6
ffffffffc0200dc4:	103030ef          	jal	ra,ffffffffc02046c6 <do_exit>
        panic("unexpected kernel page fault at %p", (void *)tf->tval);
ffffffffc0200dc8:	11043683          	ld	a3,272(s0)
ffffffffc0200dcc:	00005617          	auipc	a2,0x5
ffffffffc0200dd0:	4ac60613          	addi	a2,a2,1196 # ffffffffc0206278 <commands+0x720>
ffffffffc0200dd4:	0bd00593          	li	a1,189
ffffffffc0200dd8:	00005517          	auipc	a0,0x5
ffffffffc0200ddc:	4c850513          	addi	a0,a0,1224 # ffffffffc02062a0 <commands+0x748>
ffffffffc0200de0:	e6eff0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0200de4 <trap>:
 * trap - handles or dispatches an exception/interrupt. if and when trap() returns,
 * the code in kern/trap/trapentry.S restores the old CPU state saved in the
 * trapframe and then uses the iret instruction to return from the exception.
 * */
void trap(struct trapframe *tf)
{
ffffffffc0200de4:	1101                	addi	sp,sp,-32
ffffffffc0200de6:	e822                	sd	s0,16(sp)
    // dispatch based on what type of trap occurred
    //    cputs("some trap");
    if (current == NULL)
ffffffffc0200de8:	000b1417          	auipc	s0,0xb1
ffffffffc0200dec:	83040413          	addi	s0,s0,-2000 # ffffffffc02b1618 <current>
ffffffffc0200df0:	6018                	ld	a4,0(s0)
{
ffffffffc0200df2:	ec06                	sd	ra,24(sp)
ffffffffc0200df4:	e426                	sd	s1,8(sp)
ffffffffc0200df6:	e04a                	sd	s2,0(sp)
    if ((intptr_t)tf->cause < 0)
ffffffffc0200df8:	11853683          	ld	a3,280(a0)
    if (current == NULL)
ffffffffc0200dfc:	cf1d                	beqz	a4,ffffffffc0200e3a <trap+0x56>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200dfe:	10053483          	ld	s1,256(a0)
    {
        trap_dispatch(tf);
    }
    else
    {
        struct trapframe *otf = current->tf;
ffffffffc0200e02:	0a073903          	ld	s2,160(a4)
        current->tf = tf;
ffffffffc0200e06:	f348                	sd	a0,160(a4)
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200e08:	1004f493          	andi	s1,s1,256
    if ((intptr_t)tf->cause < 0)
ffffffffc0200e0c:	0206c463          	bltz	a3,ffffffffc0200e34 <trap+0x50>
        exception_handler(tf);
ffffffffc0200e10:	edfff0ef          	jal	ra,ffffffffc0200cee <exception_handler>

        bool in_kernel = trap_in_kernel(tf);

        trap_dispatch(tf);

        current->tf = otf;
ffffffffc0200e14:	601c                	ld	a5,0(s0)
ffffffffc0200e16:	0b27b023          	sd	s2,160(a5)
        if (!in_kernel)
ffffffffc0200e1a:	e499                	bnez	s1,ffffffffc0200e28 <trap+0x44>
        {
            if (current->flags & PF_EXITING)
ffffffffc0200e1c:	0b07a703          	lw	a4,176(a5)
ffffffffc0200e20:	8b05                	andi	a4,a4,1
ffffffffc0200e22:	e329                	bnez	a4,ffffffffc0200e64 <trap+0x80>
            {
                do_exit(-E_KILLED);
            }
            if (current->need_resched)
ffffffffc0200e24:	6f9c                	ld	a5,24(a5)
ffffffffc0200e26:	eb85                	bnez	a5,ffffffffc0200e56 <trap+0x72>
            {
                schedule();
            }
        }
    }
}
ffffffffc0200e28:	60e2                	ld	ra,24(sp)
ffffffffc0200e2a:	6442                	ld	s0,16(sp)
ffffffffc0200e2c:	64a2                	ld	s1,8(sp)
ffffffffc0200e2e:	6902                	ld	s2,0(sp)
ffffffffc0200e30:	6105                	addi	sp,sp,32
ffffffffc0200e32:	8082                	ret
        interrupt_handler(tf);
ffffffffc0200e34:	d93ff0ef          	jal	ra,ffffffffc0200bc6 <interrupt_handler>
ffffffffc0200e38:	bff1                	j	ffffffffc0200e14 <trap+0x30>
    if ((intptr_t)tf->cause < 0)
ffffffffc0200e3a:	0006c863          	bltz	a3,ffffffffc0200e4a <trap+0x66>
}
ffffffffc0200e3e:	6442                	ld	s0,16(sp)
ffffffffc0200e40:	60e2                	ld	ra,24(sp)
ffffffffc0200e42:	64a2                	ld	s1,8(sp)
ffffffffc0200e44:	6902                	ld	s2,0(sp)
ffffffffc0200e46:	6105                	addi	sp,sp,32
        exception_handler(tf);
ffffffffc0200e48:	b55d                	j	ffffffffc0200cee <exception_handler>
}
ffffffffc0200e4a:	6442                	ld	s0,16(sp)
ffffffffc0200e4c:	60e2                	ld	ra,24(sp)
ffffffffc0200e4e:	64a2                	ld	s1,8(sp)
ffffffffc0200e50:	6902                	ld	s2,0(sp)
ffffffffc0200e52:	6105                	addi	sp,sp,32
        interrupt_handler(tf);
ffffffffc0200e54:	bb8d                	j	ffffffffc0200bc6 <interrupt_handler>
}
ffffffffc0200e56:	6442                	ld	s0,16(sp)
ffffffffc0200e58:	60e2                	ld	ra,24(sp)
ffffffffc0200e5a:	64a2                	ld	s1,8(sp)
ffffffffc0200e5c:	6902                	ld	s2,0(sp)
ffffffffc0200e5e:	6105                	addi	sp,sp,32
                schedule();
ffffffffc0200e60:	3b00406f          	j	ffffffffc0205210 <schedule>
                do_exit(-E_KILLED);
ffffffffc0200e64:	555d                	li	a0,-9
ffffffffc0200e66:	061030ef          	jal	ra,ffffffffc02046c6 <do_exit>
            if (current->need_resched)
ffffffffc0200e6a:	601c                	ld	a5,0(s0)
ffffffffc0200e6c:	bf65                	j	ffffffffc0200e24 <trap+0x40>
	...

ffffffffc0200e70 <__alltraps>:
        LOAD x2, 2*REGBYTES(sp)
    .endm

    .globl __alltraps
__alltraps:
    SAVE_ALL
ffffffffc0200e70:	14011173          	csrrw	sp,sscratch,sp
ffffffffc0200e74:	00011463          	bnez	sp,ffffffffc0200e7c <__alltraps+0xc>
ffffffffc0200e78:	14002173          	csrr	sp,sscratch
ffffffffc0200e7c:	712d                	addi	sp,sp,-288
ffffffffc0200e7e:	e002                	sd	zero,0(sp)
ffffffffc0200e80:	e406                	sd	ra,8(sp)
ffffffffc0200e82:	ec0e                	sd	gp,24(sp)
ffffffffc0200e84:	f012                	sd	tp,32(sp)
ffffffffc0200e86:	f416                	sd	t0,40(sp)
ffffffffc0200e88:	f81a                	sd	t1,48(sp)
ffffffffc0200e8a:	fc1e                	sd	t2,56(sp)
ffffffffc0200e8c:	e0a2                	sd	s0,64(sp)
ffffffffc0200e8e:	e4a6                	sd	s1,72(sp)
ffffffffc0200e90:	e8aa                	sd	a0,80(sp)
ffffffffc0200e92:	ecae                	sd	a1,88(sp)
ffffffffc0200e94:	f0b2                	sd	a2,96(sp)
ffffffffc0200e96:	f4b6                	sd	a3,104(sp)
ffffffffc0200e98:	f8ba                	sd	a4,112(sp)
ffffffffc0200e9a:	fcbe                	sd	a5,120(sp)
ffffffffc0200e9c:	e142                	sd	a6,128(sp)
ffffffffc0200e9e:	e546                	sd	a7,136(sp)
ffffffffc0200ea0:	e94a                	sd	s2,144(sp)
ffffffffc0200ea2:	ed4e                	sd	s3,152(sp)
ffffffffc0200ea4:	f152                	sd	s4,160(sp)
ffffffffc0200ea6:	f556                	sd	s5,168(sp)
ffffffffc0200ea8:	f95a                	sd	s6,176(sp)
ffffffffc0200eaa:	fd5e                	sd	s7,184(sp)
ffffffffc0200eac:	e1e2                	sd	s8,192(sp)
ffffffffc0200eae:	e5e6                	sd	s9,200(sp)
ffffffffc0200eb0:	e9ea                	sd	s10,208(sp)
ffffffffc0200eb2:	edee                	sd	s11,216(sp)
ffffffffc0200eb4:	f1f2                	sd	t3,224(sp)
ffffffffc0200eb6:	f5f6                	sd	t4,232(sp)
ffffffffc0200eb8:	f9fa                	sd	t5,240(sp)
ffffffffc0200eba:	fdfe                	sd	t6,248(sp)
ffffffffc0200ebc:	14001473          	csrrw	s0,sscratch,zero
ffffffffc0200ec0:	100024f3          	csrr	s1,sstatus
ffffffffc0200ec4:	14102973          	csrr	s2,sepc
ffffffffc0200ec8:	143029f3          	csrr	s3,stval
ffffffffc0200ecc:	14202a73          	csrr	s4,scause
ffffffffc0200ed0:	e822                	sd	s0,16(sp)
ffffffffc0200ed2:	e226                	sd	s1,256(sp)
ffffffffc0200ed4:	e64a                	sd	s2,264(sp)
ffffffffc0200ed6:	ea4e                	sd	s3,272(sp)
ffffffffc0200ed8:	ee52                	sd	s4,280(sp)

    #lab3:填写你在lab3中实现的代码
    # sp should be the same as before "jal trap"
    
    #将当前Trap frame地址作为参数传递给trap()
    mv a0,sp
ffffffffc0200eda:	850a                	mv	a0,sp

    #调用C语言Trap处理函数
    jal trap
ffffffffc0200edc:	f09ff0ef          	jal	ra,ffffffffc0200de4 <trap>

ffffffffc0200ee0 <__trapret>:
    # trap() 返回后，进入 __trapret
    # 此时 sp 应当仍然指向当前 Trap frame

    .globl __trapret
__trapret:
    RESTORE_ALL
ffffffffc0200ee0:	6492                	ld	s1,256(sp)
ffffffffc0200ee2:	6932                	ld	s2,264(sp)
ffffffffc0200ee4:	10049073          	csrw	sstatus,s1
ffffffffc0200ee8:	14191073          	csrw	sepc,s2
ffffffffc0200eec:	14001073          	csrw	sscratch,zero
ffffffffc0200ef0:	1004f413          	andi	s0,s1,256
ffffffffc0200ef4:	e401                	bnez	s0,ffffffffc0200efc <__trapret+0x1c>
ffffffffc0200ef6:	1200                	addi	s0,sp,288
ffffffffc0200ef8:	14041073          	csrw	sscratch,s0
ffffffffc0200efc:	60a2                	ld	ra,8(sp)
ffffffffc0200efe:	61e2                	ld	gp,24(sp)
ffffffffc0200f00:	7202                	ld	tp,32(sp)
ffffffffc0200f02:	72a2                	ld	t0,40(sp)
ffffffffc0200f04:	7342                	ld	t1,48(sp)
ffffffffc0200f06:	73e2                	ld	t2,56(sp)
ffffffffc0200f08:	6406                	ld	s0,64(sp)
ffffffffc0200f0a:	64a6                	ld	s1,72(sp)
ffffffffc0200f0c:	6546                	ld	a0,80(sp)
ffffffffc0200f0e:	65e6                	ld	a1,88(sp)
ffffffffc0200f10:	7606                	ld	a2,96(sp)
ffffffffc0200f12:	76a6                	ld	a3,104(sp)
ffffffffc0200f14:	7746                	ld	a4,112(sp)
ffffffffc0200f16:	77e6                	ld	a5,120(sp)
ffffffffc0200f18:	680a                	ld	a6,128(sp)
ffffffffc0200f1a:	68aa                	ld	a7,136(sp)
ffffffffc0200f1c:	694a                	ld	s2,144(sp)
ffffffffc0200f1e:	69ea                	ld	s3,152(sp)
ffffffffc0200f20:	7a0a                	ld	s4,160(sp)
ffffffffc0200f22:	7aaa                	ld	s5,168(sp)
ffffffffc0200f24:	7b4a                	ld	s6,176(sp)
ffffffffc0200f26:	7bea                	ld	s7,184(sp)
ffffffffc0200f28:	6c0e                	ld	s8,192(sp)
ffffffffc0200f2a:	6cae                	ld	s9,200(sp)
ffffffffc0200f2c:	6d4e                	ld	s10,208(sp)
ffffffffc0200f2e:	6dee                	ld	s11,216(sp)
ffffffffc0200f30:	7e0e                	ld	t3,224(sp)
ffffffffc0200f32:	7eae                	ld	t4,232(sp)
ffffffffc0200f34:	7f4e                	ld	t5,240(sp)
ffffffffc0200f36:	7fee                	ld	t6,248(sp)
ffffffffc0200f38:	6142                	ld	sp,16(sp)
    # return from supervisor call
    sret
ffffffffc0200f3a:	10200073          	sret

ffffffffc0200f3e <forkrets>:
 
    .globl forkrets
forkrets:
    # set stack to this new process's trapframe
    move sp, a0
ffffffffc0200f3e:	812a                	mv	sp,a0
    j __trapret
ffffffffc0200f40:	b745                	j	ffffffffc0200ee0 <__trapret>

ffffffffc0200f42 <default_init>:
 * list_init - initialize a new entry
 * @elm:        new entry to be initialized
 * */
static inline void
list_init(list_entry_t *elm) {
    elm->prev = elm->next = elm;
ffffffffc0200f42:	000ac797          	auipc	a5,0xac
ffffffffc0200f46:	64678793          	addi	a5,a5,1606 # ffffffffc02ad588 <free_area>
ffffffffc0200f4a:	e79c                	sd	a5,8(a5)
ffffffffc0200f4c:	e39c                	sd	a5,0(a5)
#define nr_free (free_area.nr_free)

static void
default_init(void) {
    list_init(&free_list);
    nr_free = 0;
ffffffffc0200f4e:	0007a823          	sw	zero,16(a5)
}
ffffffffc0200f52:	8082                	ret

ffffffffc0200f54 <default_nr_free_pages>:
}

static size_t
default_nr_free_pages(void) {
    return nr_free;
}
ffffffffc0200f54:	000ac517          	auipc	a0,0xac
ffffffffc0200f58:	64456503          	lwu	a0,1604(a0) # ffffffffc02ad598 <free_area+0x10>
ffffffffc0200f5c:	8082                	ret

ffffffffc0200f5e <default_check>:

// below code is used to check the first fit allocation algorithm (your EXERCISE 1)
// NOTICE: You SHOULD NOT CHANGE basic_check, default_check functions!
static void
default_check(void)
{
ffffffffc0200f5e:	715d                	addi	sp,sp,-80
ffffffffc0200f60:	e0a2                	sd	s0,64(sp)
 * list_next - get the next entry
 * @listelm:    the list head
 **/
static inline list_entry_t *
list_next(list_entry_t *listelm) {
    return listelm->next;
ffffffffc0200f62:	000ac417          	auipc	s0,0xac
ffffffffc0200f66:	62640413          	addi	s0,s0,1574 # ffffffffc02ad588 <free_area>
ffffffffc0200f6a:	641c                	ld	a5,8(s0)
ffffffffc0200f6c:	e486                	sd	ra,72(sp)
ffffffffc0200f6e:	fc26                	sd	s1,56(sp)
ffffffffc0200f70:	f84a                	sd	s2,48(sp)
ffffffffc0200f72:	f44e                	sd	s3,40(sp)
ffffffffc0200f74:	f052                	sd	s4,32(sp)
ffffffffc0200f76:	ec56                	sd	s5,24(sp)
ffffffffc0200f78:	e85a                	sd	s6,16(sp)
ffffffffc0200f7a:	e45e                	sd	s7,8(sp)
ffffffffc0200f7c:	e062                	sd	s8,0(sp)
    int count = 0, total = 0;
    list_entry_t *le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc0200f7e:	2a878d63          	beq	a5,s0,ffffffffc0201238 <default_check+0x2da>
    int count = 0, total = 0;
ffffffffc0200f82:	4481                	li	s1,0
ffffffffc0200f84:	4901                	li	s2,0
 * test_bit - Determine whether a bit is set
 * @nr:     the bit to test
 * @addr:   the address to count from
 * */
static inline bool test_bit(int nr, volatile void *addr) {
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0200f86:	ff07b703          	ld	a4,-16(a5)
    {
        struct Page *p = le2page(le, page_link);
        assert(PageProperty(p));
ffffffffc0200f8a:	8b09                	andi	a4,a4,2
ffffffffc0200f8c:	2a070a63          	beqz	a4,ffffffffc0201240 <default_check+0x2e2>
        count++, total += p->property;
ffffffffc0200f90:	ff87a703          	lw	a4,-8(a5)
ffffffffc0200f94:	679c                	ld	a5,8(a5)
ffffffffc0200f96:	2905                	addiw	s2,s2,1
ffffffffc0200f98:	9cb9                	addw	s1,s1,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc0200f9a:	fe8796e3          	bne	a5,s0,ffffffffc0200f86 <default_check+0x28>
    }
    assert(total == nr_free_pages());
ffffffffc0200f9e:	89a6                	mv	s3,s1
ffffffffc0200fa0:	791000ef          	jal	ra,ffffffffc0201f30 <nr_free_pages>
ffffffffc0200fa4:	6f351e63          	bne	a0,s3,ffffffffc02016a0 <default_check+0x742>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0200fa8:	4505                	li	a0,1
ffffffffc0200faa:	709000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc0200fae:	8aaa                	mv	s5,a0
ffffffffc0200fb0:	42050863          	beqz	a0,ffffffffc02013e0 <default_check+0x482>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0200fb4:	4505                	li	a0,1
ffffffffc0200fb6:	6fd000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc0200fba:	89aa                	mv	s3,a0
ffffffffc0200fbc:	70050263          	beqz	a0,ffffffffc02016c0 <default_check+0x762>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0200fc0:	4505                	li	a0,1
ffffffffc0200fc2:	6f1000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc0200fc6:	8a2a                	mv	s4,a0
ffffffffc0200fc8:	48050c63          	beqz	a0,ffffffffc0201460 <default_check+0x502>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc0200fcc:	293a8a63          	beq	s5,s3,ffffffffc0201260 <default_check+0x302>
ffffffffc0200fd0:	28aa8863          	beq	s5,a0,ffffffffc0201260 <default_check+0x302>
ffffffffc0200fd4:	28a98663          	beq	s3,a0,ffffffffc0201260 <default_check+0x302>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc0200fd8:	000aa783          	lw	a5,0(s5)
ffffffffc0200fdc:	2a079263          	bnez	a5,ffffffffc0201280 <default_check+0x322>
ffffffffc0200fe0:	0009a783          	lw	a5,0(s3)
ffffffffc0200fe4:	28079e63          	bnez	a5,ffffffffc0201280 <default_check+0x322>
ffffffffc0200fe8:	411c                	lw	a5,0(a0)
ffffffffc0200fea:	28079b63          	bnez	a5,ffffffffc0201280 <default_check+0x322>
extern uint_t va_pa_offset;

static inline ppn_t
page2ppn(struct Page *page)
{
    return page - pages + nbase;
ffffffffc0200fee:	000b0797          	auipc	a5,0xb0
ffffffffc0200ff2:	6127b783          	ld	a5,1554(a5) # ffffffffc02b1600 <pages>
ffffffffc0200ff6:	40fa8733          	sub	a4,s5,a5
ffffffffc0200ffa:	00007617          	auipc	a2,0x7
ffffffffc0200ffe:	87e63603          	ld	a2,-1922(a2) # ffffffffc0207878 <nbase>
ffffffffc0201002:	8719                	srai	a4,a4,0x6
ffffffffc0201004:	9732                	add	a4,a4,a2
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc0201006:	000b0697          	auipc	a3,0xb0
ffffffffc020100a:	5f26b683          	ld	a3,1522(a3) # ffffffffc02b15f8 <npage>
ffffffffc020100e:	06b2                	slli	a3,a3,0xc
}

static inline uintptr_t
page2pa(struct Page *page)
{
    return page2ppn(page) << PGSHIFT;
ffffffffc0201010:	0732                	slli	a4,a4,0xc
ffffffffc0201012:	28d77763          	bgeu	a4,a3,ffffffffc02012a0 <default_check+0x342>
    return page - pages + nbase;
ffffffffc0201016:	40f98733          	sub	a4,s3,a5
ffffffffc020101a:	8719                	srai	a4,a4,0x6
ffffffffc020101c:	9732                	add	a4,a4,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc020101e:	0732                	slli	a4,a4,0xc
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc0201020:	4cd77063          	bgeu	a4,a3,ffffffffc02014e0 <default_check+0x582>
    return page - pages + nbase;
ffffffffc0201024:	40f507b3          	sub	a5,a0,a5
ffffffffc0201028:	8799                	srai	a5,a5,0x6
ffffffffc020102a:	97b2                	add	a5,a5,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc020102c:	07b2                	slli	a5,a5,0xc
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc020102e:	30d7f963          	bgeu	a5,a3,ffffffffc0201340 <default_check+0x3e2>
    assert(alloc_page() == NULL);
ffffffffc0201032:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc0201034:	00043c03          	ld	s8,0(s0)
ffffffffc0201038:	00843b83          	ld	s7,8(s0)
    unsigned int nr_free_store = nr_free;
ffffffffc020103c:	01042b03          	lw	s6,16(s0)
    elm->prev = elm->next = elm;
ffffffffc0201040:	e400                	sd	s0,8(s0)
ffffffffc0201042:	e000                	sd	s0,0(s0)
    nr_free = 0;
ffffffffc0201044:	000ac797          	auipc	a5,0xac
ffffffffc0201048:	5407aa23          	sw	zero,1364(a5) # ffffffffc02ad598 <free_area+0x10>
    assert(alloc_page() == NULL);
ffffffffc020104c:	667000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc0201050:	2c051863          	bnez	a0,ffffffffc0201320 <default_check+0x3c2>
    free_page(p0);
ffffffffc0201054:	4585                	li	a1,1
ffffffffc0201056:	8556                	mv	a0,s5
ffffffffc0201058:	699000ef          	jal	ra,ffffffffc0201ef0 <free_pages>
    free_page(p1);
ffffffffc020105c:	4585                	li	a1,1
ffffffffc020105e:	854e                	mv	a0,s3
ffffffffc0201060:	691000ef          	jal	ra,ffffffffc0201ef0 <free_pages>
    free_page(p2);
ffffffffc0201064:	4585                	li	a1,1
ffffffffc0201066:	8552                	mv	a0,s4
ffffffffc0201068:	689000ef          	jal	ra,ffffffffc0201ef0 <free_pages>
    assert(nr_free == 3);
ffffffffc020106c:	4818                	lw	a4,16(s0)
ffffffffc020106e:	478d                	li	a5,3
ffffffffc0201070:	28f71863          	bne	a4,a5,ffffffffc0201300 <default_check+0x3a2>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0201074:	4505                	li	a0,1
ffffffffc0201076:	63d000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc020107a:	89aa                	mv	s3,a0
ffffffffc020107c:	26050263          	beqz	a0,ffffffffc02012e0 <default_check+0x382>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201080:	4505                	li	a0,1
ffffffffc0201082:	631000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc0201086:	8aaa                	mv	s5,a0
ffffffffc0201088:	3a050c63          	beqz	a0,ffffffffc0201440 <default_check+0x4e2>
    assert((p2 = alloc_page()) != NULL);
ffffffffc020108c:	4505                	li	a0,1
ffffffffc020108e:	625000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc0201092:	8a2a                	mv	s4,a0
ffffffffc0201094:	38050663          	beqz	a0,ffffffffc0201420 <default_check+0x4c2>
    assert(alloc_page() == NULL);
ffffffffc0201098:	4505                	li	a0,1
ffffffffc020109a:	619000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc020109e:	36051163          	bnez	a0,ffffffffc0201400 <default_check+0x4a2>
    free_page(p0);
ffffffffc02010a2:	4585                	li	a1,1
ffffffffc02010a4:	854e                	mv	a0,s3
ffffffffc02010a6:	64b000ef          	jal	ra,ffffffffc0201ef0 <free_pages>
    assert(!list_empty(&free_list));
ffffffffc02010aa:	641c                	ld	a5,8(s0)
ffffffffc02010ac:	20878a63          	beq	a5,s0,ffffffffc02012c0 <default_check+0x362>
    assert((p = alloc_page()) == p0);
ffffffffc02010b0:	4505                	li	a0,1
ffffffffc02010b2:	601000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc02010b6:	30a99563          	bne	s3,a0,ffffffffc02013c0 <default_check+0x462>
    assert(alloc_page() == NULL);
ffffffffc02010ba:	4505                	li	a0,1
ffffffffc02010bc:	5f7000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc02010c0:	2e051063          	bnez	a0,ffffffffc02013a0 <default_check+0x442>
    assert(nr_free == 0);
ffffffffc02010c4:	481c                	lw	a5,16(s0)
ffffffffc02010c6:	2a079d63          	bnez	a5,ffffffffc0201380 <default_check+0x422>
    free_page(p);
ffffffffc02010ca:	854e                	mv	a0,s3
ffffffffc02010cc:	4585                	li	a1,1
    free_list = free_list_store;
ffffffffc02010ce:	01843023          	sd	s8,0(s0)
ffffffffc02010d2:	01743423          	sd	s7,8(s0)
    nr_free = nr_free_store;
ffffffffc02010d6:	01642823          	sw	s6,16(s0)
    free_page(p);
ffffffffc02010da:	617000ef          	jal	ra,ffffffffc0201ef0 <free_pages>
    free_page(p1);
ffffffffc02010de:	4585                	li	a1,1
ffffffffc02010e0:	8556                	mv	a0,s5
ffffffffc02010e2:	60f000ef          	jal	ra,ffffffffc0201ef0 <free_pages>
    free_page(p2);
ffffffffc02010e6:	4585                	li	a1,1
ffffffffc02010e8:	8552                	mv	a0,s4
ffffffffc02010ea:	607000ef          	jal	ra,ffffffffc0201ef0 <free_pages>

    basic_check();

    struct Page *p0 = alloc_pages(5), *p1, *p2;
ffffffffc02010ee:	4515                	li	a0,5
ffffffffc02010f0:	5c3000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc02010f4:	89aa                	mv	s3,a0
    assert(p0 != NULL);
ffffffffc02010f6:	26050563          	beqz	a0,ffffffffc0201360 <default_check+0x402>
ffffffffc02010fa:	651c                	ld	a5,8(a0)
ffffffffc02010fc:	8385                	srli	a5,a5,0x1
ffffffffc02010fe:	8b85                	andi	a5,a5,1
    assert(!PageProperty(p0));
ffffffffc0201100:	54079063          	bnez	a5,ffffffffc0201640 <default_check+0x6e2>

    list_entry_t free_list_store = free_list;
    list_init(&free_list);
    assert(list_empty(&free_list));
    assert(alloc_page() == NULL);
ffffffffc0201104:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc0201106:	00043b03          	ld	s6,0(s0)
ffffffffc020110a:	00843a83          	ld	s5,8(s0)
ffffffffc020110e:	e000                	sd	s0,0(s0)
ffffffffc0201110:	e400                	sd	s0,8(s0)
    assert(alloc_page() == NULL);
ffffffffc0201112:	5a1000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc0201116:	50051563          	bnez	a0,ffffffffc0201620 <default_check+0x6c2>

    unsigned int nr_free_store = nr_free;
    nr_free = 0;

    free_pages(p0 + 2, 3);
ffffffffc020111a:	08098a13          	addi	s4,s3,128
ffffffffc020111e:	8552                	mv	a0,s4
ffffffffc0201120:	458d                	li	a1,3
    unsigned int nr_free_store = nr_free;
ffffffffc0201122:	01042b83          	lw	s7,16(s0)
    nr_free = 0;
ffffffffc0201126:	000ac797          	auipc	a5,0xac
ffffffffc020112a:	4607a923          	sw	zero,1138(a5) # ffffffffc02ad598 <free_area+0x10>
    free_pages(p0 + 2, 3);
ffffffffc020112e:	5c3000ef          	jal	ra,ffffffffc0201ef0 <free_pages>
    assert(alloc_pages(4) == NULL);
ffffffffc0201132:	4511                	li	a0,4
ffffffffc0201134:	57f000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc0201138:	4c051463          	bnez	a0,ffffffffc0201600 <default_check+0x6a2>
ffffffffc020113c:	0889b783          	ld	a5,136(s3)
ffffffffc0201140:	8385                	srli	a5,a5,0x1
ffffffffc0201142:	8b85                	andi	a5,a5,1
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc0201144:	48078e63          	beqz	a5,ffffffffc02015e0 <default_check+0x682>
ffffffffc0201148:	0909a703          	lw	a4,144(s3)
ffffffffc020114c:	478d                	li	a5,3
ffffffffc020114e:	48f71963          	bne	a4,a5,ffffffffc02015e0 <default_check+0x682>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc0201152:	450d                	li	a0,3
ffffffffc0201154:	55f000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc0201158:	8c2a                	mv	s8,a0
ffffffffc020115a:	46050363          	beqz	a0,ffffffffc02015c0 <default_check+0x662>
    assert(alloc_page() == NULL);
ffffffffc020115e:	4505                	li	a0,1
ffffffffc0201160:	553000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc0201164:	42051e63          	bnez	a0,ffffffffc02015a0 <default_check+0x642>
    assert(p0 + 2 == p1);
ffffffffc0201168:	418a1c63          	bne	s4,s8,ffffffffc0201580 <default_check+0x622>

    p2 = p0 + 1;
    free_page(p0);
ffffffffc020116c:	4585                	li	a1,1
ffffffffc020116e:	854e                	mv	a0,s3
ffffffffc0201170:	581000ef          	jal	ra,ffffffffc0201ef0 <free_pages>
    free_pages(p1, 3);
ffffffffc0201174:	458d                	li	a1,3
ffffffffc0201176:	8552                	mv	a0,s4
ffffffffc0201178:	579000ef          	jal	ra,ffffffffc0201ef0 <free_pages>
ffffffffc020117c:	0089b783          	ld	a5,8(s3)
    p2 = p0 + 1;
ffffffffc0201180:	04098c13          	addi	s8,s3,64
ffffffffc0201184:	8385                	srli	a5,a5,0x1
ffffffffc0201186:	8b85                	andi	a5,a5,1
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc0201188:	3c078c63          	beqz	a5,ffffffffc0201560 <default_check+0x602>
ffffffffc020118c:	0109a703          	lw	a4,16(s3)
ffffffffc0201190:	4785                	li	a5,1
ffffffffc0201192:	3cf71763          	bne	a4,a5,ffffffffc0201560 <default_check+0x602>
ffffffffc0201196:	008a3783          	ld	a5,8(s4)
ffffffffc020119a:	8385                	srli	a5,a5,0x1
ffffffffc020119c:	8b85                	andi	a5,a5,1
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc020119e:	3a078163          	beqz	a5,ffffffffc0201540 <default_check+0x5e2>
ffffffffc02011a2:	010a2703          	lw	a4,16(s4)
ffffffffc02011a6:	478d                	li	a5,3
ffffffffc02011a8:	38f71c63          	bne	a4,a5,ffffffffc0201540 <default_check+0x5e2>

    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc02011ac:	4505                	li	a0,1
ffffffffc02011ae:	505000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc02011b2:	36a99763          	bne	s3,a0,ffffffffc0201520 <default_check+0x5c2>
    free_page(p0);
ffffffffc02011b6:	4585                	li	a1,1
ffffffffc02011b8:	539000ef          	jal	ra,ffffffffc0201ef0 <free_pages>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc02011bc:	4509                	li	a0,2
ffffffffc02011be:	4f5000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc02011c2:	32aa1f63          	bne	s4,a0,ffffffffc0201500 <default_check+0x5a2>

    free_pages(p0, 2);
ffffffffc02011c6:	4589                	li	a1,2
ffffffffc02011c8:	529000ef          	jal	ra,ffffffffc0201ef0 <free_pages>
    free_page(p2);
ffffffffc02011cc:	4585                	li	a1,1
ffffffffc02011ce:	8562                	mv	a0,s8
ffffffffc02011d0:	521000ef          	jal	ra,ffffffffc0201ef0 <free_pages>

    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc02011d4:	4515                	li	a0,5
ffffffffc02011d6:	4dd000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc02011da:	89aa                	mv	s3,a0
ffffffffc02011dc:	48050263          	beqz	a0,ffffffffc0201660 <default_check+0x702>
    assert(alloc_page() == NULL);
ffffffffc02011e0:	4505                	li	a0,1
ffffffffc02011e2:	4d1000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc02011e6:	2c051d63          	bnez	a0,ffffffffc02014c0 <default_check+0x562>

    assert(nr_free == 0);
ffffffffc02011ea:	481c                	lw	a5,16(s0)
ffffffffc02011ec:	2a079a63          	bnez	a5,ffffffffc02014a0 <default_check+0x542>
    nr_free = nr_free_store;

    free_list = free_list_store;
    free_pages(p0, 5);
ffffffffc02011f0:	4595                	li	a1,5
ffffffffc02011f2:	854e                	mv	a0,s3
    nr_free = nr_free_store;
ffffffffc02011f4:	01742823          	sw	s7,16(s0)
    free_list = free_list_store;
ffffffffc02011f8:	01643023          	sd	s6,0(s0)
ffffffffc02011fc:	01543423          	sd	s5,8(s0)
    free_pages(p0, 5);
ffffffffc0201200:	4f1000ef          	jal	ra,ffffffffc0201ef0 <free_pages>
    return listelm->next;
ffffffffc0201204:	641c                	ld	a5,8(s0)

    le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc0201206:	00878963          	beq	a5,s0,ffffffffc0201218 <default_check+0x2ba>
    {
        struct Page *p = le2page(le, page_link);
        count--, total -= p->property;
ffffffffc020120a:	ff87a703          	lw	a4,-8(a5)
ffffffffc020120e:	679c                	ld	a5,8(a5)
ffffffffc0201210:	397d                	addiw	s2,s2,-1
ffffffffc0201212:	9c99                	subw	s1,s1,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc0201214:	fe879be3          	bne	a5,s0,ffffffffc020120a <default_check+0x2ac>
    }
    assert(count == 0);
ffffffffc0201218:	26091463          	bnez	s2,ffffffffc0201480 <default_check+0x522>
    assert(total == 0);
ffffffffc020121c:	46049263          	bnez	s1,ffffffffc0201680 <default_check+0x722>
}
ffffffffc0201220:	60a6                	ld	ra,72(sp)
ffffffffc0201222:	6406                	ld	s0,64(sp)
ffffffffc0201224:	74e2                	ld	s1,56(sp)
ffffffffc0201226:	7942                	ld	s2,48(sp)
ffffffffc0201228:	79a2                	ld	s3,40(sp)
ffffffffc020122a:	7a02                	ld	s4,32(sp)
ffffffffc020122c:	6ae2                	ld	s5,24(sp)
ffffffffc020122e:	6b42                	ld	s6,16(sp)
ffffffffc0201230:	6ba2                	ld	s7,8(sp)
ffffffffc0201232:	6c02                	ld	s8,0(sp)
ffffffffc0201234:	6161                	addi	sp,sp,80
ffffffffc0201236:	8082                	ret
    while ((le = list_next(le)) != &free_list)
ffffffffc0201238:	4981                	li	s3,0
    int count = 0, total = 0;
ffffffffc020123a:	4481                	li	s1,0
ffffffffc020123c:	4901                	li	s2,0
ffffffffc020123e:	b38d                	j	ffffffffc0200fa0 <default_check+0x42>
        assert(PageProperty(p));
ffffffffc0201240:	00005697          	auipc	a3,0x5
ffffffffc0201244:	0f868693          	addi	a3,a3,248 # ffffffffc0206338 <commands+0x7e0>
ffffffffc0201248:	00005617          	auipc	a2,0x5
ffffffffc020124c:	10060613          	addi	a2,a2,256 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201250:	0c100593          	li	a1,193
ffffffffc0201254:	00005517          	auipc	a0,0x5
ffffffffc0201258:	10c50513          	addi	a0,a0,268 # ffffffffc0206360 <commands+0x808>
ffffffffc020125c:	9f2ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc0201260:	00005697          	auipc	a3,0x5
ffffffffc0201264:	19868693          	addi	a3,a3,408 # ffffffffc02063f8 <commands+0x8a0>
ffffffffc0201268:	00005617          	auipc	a2,0x5
ffffffffc020126c:	0e060613          	addi	a2,a2,224 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201270:	08c00593          	li	a1,140
ffffffffc0201274:	00005517          	auipc	a0,0x5
ffffffffc0201278:	0ec50513          	addi	a0,a0,236 # ffffffffc0206360 <commands+0x808>
ffffffffc020127c:	9d2ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc0201280:	00005697          	auipc	a3,0x5
ffffffffc0201284:	1a068693          	addi	a3,a3,416 # ffffffffc0206420 <commands+0x8c8>
ffffffffc0201288:	00005617          	auipc	a2,0x5
ffffffffc020128c:	0c060613          	addi	a2,a2,192 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201290:	08d00593          	li	a1,141
ffffffffc0201294:	00005517          	auipc	a0,0x5
ffffffffc0201298:	0cc50513          	addi	a0,a0,204 # ffffffffc0206360 <commands+0x808>
ffffffffc020129c:	9b2ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc02012a0:	00005697          	auipc	a3,0x5
ffffffffc02012a4:	1c068693          	addi	a3,a3,448 # ffffffffc0206460 <commands+0x908>
ffffffffc02012a8:	00005617          	auipc	a2,0x5
ffffffffc02012ac:	0a060613          	addi	a2,a2,160 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02012b0:	08f00593          	li	a1,143
ffffffffc02012b4:	00005517          	auipc	a0,0x5
ffffffffc02012b8:	0ac50513          	addi	a0,a0,172 # ffffffffc0206360 <commands+0x808>
ffffffffc02012bc:	992ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(!list_empty(&free_list));
ffffffffc02012c0:	00005697          	auipc	a3,0x5
ffffffffc02012c4:	22868693          	addi	a3,a3,552 # ffffffffc02064e8 <commands+0x990>
ffffffffc02012c8:	00005617          	auipc	a2,0x5
ffffffffc02012cc:	08060613          	addi	a2,a2,128 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02012d0:	0a800593          	li	a1,168
ffffffffc02012d4:	00005517          	auipc	a0,0x5
ffffffffc02012d8:	08c50513          	addi	a0,a0,140 # ffffffffc0206360 <commands+0x808>
ffffffffc02012dc:	972ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc02012e0:	00005697          	auipc	a3,0x5
ffffffffc02012e4:	0b868693          	addi	a3,a3,184 # ffffffffc0206398 <commands+0x840>
ffffffffc02012e8:	00005617          	auipc	a2,0x5
ffffffffc02012ec:	06060613          	addi	a2,a2,96 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02012f0:	0a100593          	li	a1,161
ffffffffc02012f4:	00005517          	auipc	a0,0x5
ffffffffc02012f8:	06c50513          	addi	a0,a0,108 # ffffffffc0206360 <commands+0x808>
ffffffffc02012fc:	952ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 3);
ffffffffc0201300:	00005697          	auipc	a3,0x5
ffffffffc0201304:	1d868693          	addi	a3,a3,472 # ffffffffc02064d8 <commands+0x980>
ffffffffc0201308:	00005617          	auipc	a2,0x5
ffffffffc020130c:	04060613          	addi	a2,a2,64 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201310:	09f00593          	li	a1,159
ffffffffc0201314:	00005517          	auipc	a0,0x5
ffffffffc0201318:	04c50513          	addi	a0,a0,76 # ffffffffc0206360 <commands+0x808>
ffffffffc020131c:	932ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201320:	00005697          	auipc	a3,0x5
ffffffffc0201324:	1a068693          	addi	a3,a3,416 # ffffffffc02064c0 <commands+0x968>
ffffffffc0201328:	00005617          	auipc	a2,0x5
ffffffffc020132c:	02060613          	addi	a2,a2,32 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201330:	09a00593          	li	a1,154
ffffffffc0201334:	00005517          	auipc	a0,0x5
ffffffffc0201338:	02c50513          	addi	a0,a0,44 # ffffffffc0206360 <commands+0x808>
ffffffffc020133c:	912ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc0201340:	00005697          	auipc	a3,0x5
ffffffffc0201344:	16068693          	addi	a3,a3,352 # ffffffffc02064a0 <commands+0x948>
ffffffffc0201348:	00005617          	auipc	a2,0x5
ffffffffc020134c:	00060613          	mv	a2,a2
ffffffffc0201350:	09100593          	li	a1,145
ffffffffc0201354:	00005517          	auipc	a0,0x5
ffffffffc0201358:	00c50513          	addi	a0,a0,12 # ffffffffc0206360 <commands+0x808>
ffffffffc020135c:	8f2ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 != NULL);
ffffffffc0201360:	00005697          	auipc	a3,0x5
ffffffffc0201364:	1d068693          	addi	a3,a3,464 # ffffffffc0206530 <commands+0x9d8>
ffffffffc0201368:	00005617          	auipc	a2,0x5
ffffffffc020136c:	fe060613          	addi	a2,a2,-32 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201370:	0c900593          	li	a1,201
ffffffffc0201374:	00005517          	auipc	a0,0x5
ffffffffc0201378:	fec50513          	addi	a0,a0,-20 # ffffffffc0206360 <commands+0x808>
ffffffffc020137c:	8d2ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 0);
ffffffffc0201380:	00005697          	auipc	a3,0x5
ffffffffc0201384:	1a068693          	addi	a3,a3,416 # ffffffffc0206520 <commands+0x9c8>
ffffffffc0201388:	00005617          	auipc	a2,0x5
ffffffffc020138c:	fc060613          	addi	a2,a2,-64 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201390:	0ae00593          	li	a1,174
ffffffffc0201394:	00005517          	auipc	a0,0x5
ffffffffc0201398:	fcc50513          	addi	a0,a0,-52 # ffffffffc0206360 <commands+0x808>
ffffffffc020139c:	8b2ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc02013a0:	00005697          	auipc	a3,0x5
ffffffffc02013a4:	12068693          	addi	a3,a3,288 # ffffffffc02064c0 <commands+0x968>
ffffffffc02013a8:	00005617          	auipc	a2,0x5
ffffffffc02013ac:	fa060613          	addi	a2,a2,-96 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02013b0:	0ac00593          	li	a1,172
ffffffffc02013b4:	00005517          	auipc	a0,0x5
ffffffffc02013b8:	fac50513          	addi	a0,a0,-84 # ffffffffc0206360 <commands+0x808>
ffffffffc02013bc:	892ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p = alloc_page()) == p0);
ffffffffc02013c0:	00005697          	auipc	a3,0x5
ffffffffc02013c4:	14068693          	addi	a3,a3,320 # ffffffffc0206500 <commands+0x9a8>
ffffffffc02013c8:	00005617          	auipc	a2,0x5
ffffffffc02013cc:	f8060613          	addi	a2,a2,-128 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02013d0:	0ab00593          	li	a1,171
ffffffffc02013d4:	00005517          	auipc	a0,0x5
ffffffffc02013d8:	f8c50513          	addi	a0,a0,-116 # ffffffffc0206360 <commands+0x808>
ffffffffc02013dc:	872ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc02013e0:	00005697          	auipc	a3,0x5
ffffffffc02013e4:	fb868693          	addi	a3,a3,-72 # ffffffffc0206398 <commands+0x840>
ffffffffc02013e8:	00005617          	auipc	a2,0x5
ffffffffc02013ec:	f6060613          	addi	a2,a2,-160 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02013f0:	08800593          	li	a1,136
ffffffffc02013f4:	00005517          	auipc	a0,0x5
ffffffffc02013f8:	f6c50513          	addi	a0,a0,-148 # ffffffffc0206360 <commands+0x808>
ffffffffc02013fc:	852ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201400:	00005697          	auipc	a3,0x5
ffffffffc0201404:	0c068693          	addi	a3,a3,192 # ffffffffc02064c0 <commands+0x968>
ffffffffc0201408:	00005617          	auipc	a2,0x5
ffffffffc020140c:	f4060613          	addi	a2,a2,-192 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201410:	0a500593          	li	a1,165
ffffffffc0201414:	00005517          	auipc	a0,0x5
ffffffffc0201418:	f4c50513          	addi	a0,a0,-180 # ffffffffc0206360 <commands+0x808>
ffffffffc020141c:	832ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201420:	00005697          	auipc	a3,0x5
ffffffffc0201424:	fb868693          	addi	a3,a3,-72 # ffffffffc02063d8 <commands+0x880>
ffffffffc0201428:	00005617          	auipc	a2,0x5
ffffffffc020142c:	f2060613          	addi	a2,a2,-224 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201430:	0a300593          	li	a1,163
ffffffffc0201434:	00005517          	auipc	a0,0x5
ffffffffc0201438:	f2c50513          	addi	a0,a0,-212 # ffffffffc0206360 <commands+0x808>
ffffffffc020143c:	812ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201440:	00005697          	auipc	a3,0x5
ffffffffc0201444:	f7868693          	addi	a3,a3,-136 # ffffffffc02063b8 <commands+0x860>
ffffffffc0201448:	00005617          	auipc	a2,0x5
ffffffffc020144c:	f0060613          	addi	a2,a2,-256 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201450:	0a200593          	li	a1,162
ffffffffc0201454:	00005517          	auipc	a0,0x5
ffffffffc0201458:	f0c50513          	addi	a0,a0,-244 # ffffffffc0206360 <commands+0x808>
ffffffffc020145c:	ff3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201460:	00005697          	auipc	a3,0x5
ffffffffc0201464:	f7868693          	addi	a3,a3,-136 # ffffffffc02063d8 <commands+0x880>
ffffffffc0201468:	00005617          	auipc	a2,0x5
ffffffffc020146c:	ee060613          	addi	a2,a2,-288 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201470:	08a00593          	li	a1,138
ffffffffc0201474:	00005517          	auipc	a0,0x5
ffffffffc0201478:	eec50513          	addi	a0,a0,-276 # ffffffffc0206360 <commands+0x808>
ffffffffc020147c:	fd3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(count == 0);
ffffffffc0201480:	00005697          	auipc	a3,0x5
ffffffffc0201484:	20068693          	addi	a3,a3,512 # ffffffffc0206680 <commands+0xb28>
ffffffffc0201488:	00005617          	auipc	a2,0x5
ffffffffc020148c:	ec060613          	addi	a2,a2,-320 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201490:	0f700593          	li	a1,247
ffffffffc0201494:	00005517          	auipc	a0,0x5
ffffffffc0201498:	ecc50513          	addi	a0,a0,-308 # ffffffffc0206360 <commands+0x808>
ffffffffc020149c:	fb3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 0);
ffffffffc02014a0:	00005697          	auipc	a3,0x5
ffffffffc02014a4:	08068693          	addi	a3,a3,128 # ffffffffc0206520 <commands+0x9c8>
ffffffffc02014a8:	00005617          	auipc	a2,0x5
ffffffffc02014ac:	ea060613          	addi	a2,a2,-352 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02014b0:	0eb00593          	li	a1,235
ffffffffc02014b4:	00005517          	auipc	a0,0x5
ffffffffc02014b8:	eac50513          	addi	a0,a0,-340 # ffffffffc0206360 <commands+0x808>
ffffffffc02014bc:	f93fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc02014c0:	00005697          	auipc	a3,0x5
ffffffffc02014c4:	00068693          	mv	a3,a3
ffffffffc02014c8:	00005617          	auipc	a2,0x5
ffffffffc02014cc:	e8060613          	addi	a2,a2,-384 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02014d0:	0e900593          	li	a1,233
ffffffffc02014d4:	00005517          	auipc	a0,0x5
ffffffffc02014d8:	e8c50513          	addi	a0,a0,-372 # ffffffffc0206360 <commands+0x808>
ffffffffc02014dc:	f73fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc02014e0:	00005697          	auipc	a3,0x5
ffffffffc02014e4:	fa068693          	addi	a3,a3,-96 # ffffffffc0206480 <commands+0x928>
ffffffffc02014e8:	00005617          	auipc	a2,0x5
ffffffffc02014ec:	e6060613          	addi	a2,a2,-416 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02014f0:	09000593          	li	a1,144
ffffffffc02014f4:	00005517          	auipc	a0,0x5
ffffffffc02014f8:	e6c50513          	addi	a0,a0,-404 # ffffffffc0206360 <commands+0x808>
ffffffffc02014fc:	f53fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc0201500:	00005697          	auipc	a3,0x5
ffffffffc0201504:	14068693          	addi	a3,a3,320 # ffffffffc0206640 <commands+0xae8>
ffffffffc0201508:	00005617          	auipc	a2,0x5
ffffffffc020150c:	e4060613          	addi	a2,a2,-448 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201510:	0e300593          	li	a1,227
ffffffffc0201514:	00005517          	auipc	a0,0x5
ffffffffc0201518:	e4c50513          	addi	a0,a0,-436 # ffffffffc0206360 <commands+0x808>
ffffffffc020151c:	f33fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc0201520:	00005697          	auipc	a3,0x5
ffffffffc0201524:	10068693          	addi	a3,a3,256 # ffffffffc0206620 <commands+0xac8>
ffffffffc0201528:	00005617          	auipc	a2,0x5
ffffffffc020152c:	e2060613          	addi	a2,a2,-480 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201530:	0e100593          	li	a1,225
ffffffffc0201534:	00005517          	auipc	a0,0x5
ffffffffc0201538:	e2c50513          	addi	a0,a0,-468 # ffffffffc0206360 <commands+0x808>
ffffffffc020153c:	f13fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc0201540:	00005697          	auipc	a3,0x5
ffffffffc0201544:	0b868693          	addi	a3,a3,184 # ffffffffc02065f8 <commands+0xaa0>
ffffffffc0201548:	00005617          	auipc	a2,0x5
ffffffffc020154c:	e0060613          	addi	a2,a2,-512 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201550:	0df00593          	li	a1,223
ffffffffc0201554:	00005517          	auipc	a0,0x5
ffffffffc0201558:	e0c50513          	addi	a0,a0,-500 # ffffffffc0206360 <commands+0x808>
ffffffffc020155c:	ef3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc0201560:	00005697          	auipc	a3,0x5
ffffffffc0201564:	07068693          	addi	a3,a3,112 # ffffffffc02065d0 <commands+0xa78>
ffffffffc0201568:	00005617          	auipc	a2,0x5
ffffffffc020156c:	de060613          	addi	a2,a2,-544 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201570:	0de00593          	li	a1,222
ffffffffc0201574:	00005517          	auipc	a0,0x5
ffffffffc0201578:	dec50513          	addi	a0,a0,-532 # ffffffffc0206360 <commands+0x808>
ffffffffc020157c:	ed3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 + 2 == p1);
ffffffffc0201580:	00005697          	auipc	a3,0x5
ffffffffc0201584:	04068693          	addi	a3,a3,64 # ffffffffc02065c0 <commands+0xa68>
ffffffffc0201588:	00005617          	auipc	a2,0x5
ffffffffc020158c:	dc060613          	addi	a2,a2,-576 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201590:	0d900593          	li	a1,217
ffffffffc0201594:	00005517          	auipc	a0,0x5
ffffffffc0201598:	dcc50513          	addi	a0,a0,-564 # ffffffffc0206360 <commands+0x808>
ffffffffc020159c:	eb3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc02015a0:	00005697          	auipc	a3,0x5
ffffffffc02015a4:	f2068693          	addi	a3,a3,-224 # ffffffffc02064c0 <commands+0x968>
ffffffffc02015a8:	00005617          	auipc	a2,0x5
ffffffffc02015ac:	da060613          	addi	a2,a2,-608 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02015b0:	0d800593          	li	a1,216
ffffffffc02015b4:	00005517          	auipc	a0,0x5
ffffffffc02015b8:	dac50513          	addi	a0,a0,-596 # ffffffffc0206360 <commands+0x808>
ffffffffc02015bc:	e93fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc02015c0:	00005697          	auipc	a3,0x5
ffffffffc02015c4:	fe068693          	addi	a3,a3,-32 # ffffffffc02065a0 <commands+0xa48>
ffffffffc02015c8:	00005617          	auipc	a2,0x5
ffffffffc02015cc:	d8060613          	addi	a2,a2,-640 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02015d0:	0d700593          	li	a1,215
ffffffffc02015d4:	00005517          	auipc	a0,0x5
ffffffffc02015d8:	d8c50513          	addi	a0,a0,-628 # ffffffffc0206360 <commands+0x808>
ffffffffc02015dc:	e73fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc02015e0:	00005697          	auipc	a3,0x5
ffffffffc02015e4:	f9068693          	addi	a3,a3,-112 # ffffffffc0206570 <commands+0xa18>
ffffffffc02015e8:	00005617          	auipc	a2,0x5
ffffffffc02015ec:	d6060613          	addi	a2,a2,-672 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02015f0:	0d600593          	li	a1,214
ffffffffc02015f4:	00005517          	auipc	a0,0x5
ffffffffc02015f8:	d6c50513          	addi	a0,a0,-660 # ffffffffc0206360 <commands+0x808>
ffffffffc02015fc:	e53fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_pages(4) == NULL);
ffffffffc0201600:	00005697          	auipc	a3,0x5
ffffffffc0201604:	f5868693          	addi	a3,a3,-168 # ffffffffc0206558 <commands+0xa00>
ffffffffc0201608:	00005617          	auipc	a2,0x5
ffffffffc020160c:	d4060613          	addi	a2,a2,-704 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201610:	0d500593          	li	a1,213
ffffffffc0201614:	00005517          	auipc	a0,0x5
ffffffffc0201618:	d4c50513          	addi	a0,a0,-692 # ffffffffc0206360 <commands+0x808>
ffffffffc020161c:	e33fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201620:	00005697          	auipc	a3,0x5
ffffffffc0201624:	ea068693          	addi	a3,a3,-352 # ffffffffc02064c0 <commands+0x968>
ffffffffc0201628:	00005617          	auipc	a2,0x5
ffffffffc020162c:	d2060613          	addi	a2,a2,-736 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201630:	0cf00593          	li	a1,207
ffffffffc0201634:	00005517          	auipc	a0,0x5
ffffffffc0201638:	d2c50513          	addi	a0,a0,-724 # ffffffffc0206360 <commands+0x808>
ffffffffc020163c:	e13fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(!PageProperty(p0));
ffffffffc0201640:	00005697          	auipc	a3,0x5
ffffffffc0201644:	f0068693          	addi	a3,a3,-256 # ffffffffc0206540 <commands+0x9e8>
ffffffffc0201648:	00005617          	auipc	a2,0x5
ffffffffc020164c:	d0060613          	addi	a2,a2,-768 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201650:	0ca00593          	li	a1,202
ffffffffc0201654:	00005517          	auipc	a0,0x5
ffffffffc0201658:	d0c50513          	addi	a0,a0,-756 # ffffffffc0206360 <commands+0x808>
ffffffffc020165c:	df3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc0201660:	00005697          	auipc	a3,0x5
ffffffffc0201664:	00068693          	mv	a3,a3
ffffffffc0201668:	00005617          	auipc	a2,0x5
ffffffffc020166c:	ce060613          	addi	a2,a2,-800 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201670:	0e800593          	li	a1,232
ffffffffc0201674:	00005517          	auipc	a0,0x5
ffffffffc0201678:	cec50513          	addi	a0,a0,-788 # ffffffffc0206360 <commands+0x808>
ffffffffc020167c:	dd3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(total == 0);
ffffffffc0201680:	00005697          	auipc	a3,0x5
ffffffffc0201684:	01068693          	addi	a3,a3,16 # ffffffffc0206690 <commands+0xb38>
ffffffffc0201688:	00005617          	auipc	a2,0x5
ffffffffc020168c:	cc060613          	addi	a2,a2,-832 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201690:	0f800593          	li	a1,248
ffffffffc0201694:	00005517          	auipc	a0,0x5
ffffffffc0201698:	ccc50513          	addi	a0,a0,-820 # ffffffffc0206360 <commands+0x808>
ffffffffc020169c:	db3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(total == nr_free_pages());
ffffffffc02016a0:	00005697          	auipc	a3,0x5
ffffffffc02016a4:	cd868693          	addi	a3,a3,-808 # ffffffffc0206378 <commands+0x820>
ffffffffc02016a8:	00005617          	auipc	a2,0x5
ffffffffc02016ac:	ca060613          	addi	a2,a2,-864 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02016b0:	0c400593          	li	a1,196
ffffffffc02016b4:	00005517          	auipc	a0,0x5
ffffffffc02016b8:	cac50513          	addi	a0,a0,-852 # ffffffffc0206360 <commands+0x808>
ffffffffc02016bc:	d93fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc02016c0:	00005697          	auipc	a3,0x5
ffffffffc02016c4:	cf868693          	addi	a3,a3,-776 # ffffffffc02063b8 <commands+0x860>
ffffffffc02016c8:	00005617          	auipc	a2,0x5
ffffffffc02016cc:	c8060613          	addi	a2,a2,-896 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02016d0:	08900593          	li	a1,137
ffffffffc02016d4:	00005517          	auipc	a0,0x5
ffffffffc02016d8:	c8c50513          	addi	a0,a0,-884 # ffffffffc0206360 <commands+0x808>
ffffffffc02016dc:	d73fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02016e0 <default_free_pages>:
default_free_pages(struct Page *base, size_t n) {
ffffffffc02016e0:	1141                	addi	sp,sp,-16
ffffffffc02016e2:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc02016e4:	14058463          	beqz	a1,ffffffffc020182c <default_free_pages+0x14c>
    for (; p != base + n; p ++) {
ffffffffc02016e8:	00659693          	slli	a3,a1,0x6
ffffffffc02016ec:	96aa                	add	a3,a3,a0
ffffffffc02016ee:	87aa                	mv	a5,a0
ffffffffc02016f0:	02d50263          	beq	a0,a3,ffffffffc0201714 <default_free_pages+0x34>
ffffffffc02016f4:	6798                	ld	a4,8(a5)
ffffffffc02016f6:	8b05                	andi	a4,a4,1
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc02016f8:	10071a63          	bnez	a4,ffffffffc020180c <default_free_pages+0x12c>
ffffffffc02016fc:	6798                	ld	a4,8(a5)
ffffffffc02016fe:	8b09                	andi	a4,a4,2
ffffffffc0201700:	10071663          	bnez	a4,ffffffffc020180c <default_free_pages+0x12c>
        p->flags = 0;
ffffffffc0201704:	0007b423          	sd	zero,8(a5)
}

static inline void
set_page_ref(struct Page *page, int val)
{
    page->ref = val;
ffffffffc0201708:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p ++) {
ffffffffc020170c:	04078793          	addi	a5,a5,64
ffffffffc0201710:	fed792e3          	bne	a5,a3,ffffffffc02016f4 <default_free_pages+0x14>
    base->property = n;
ffffffffc0201714:	2581                	sext.w	a1,a1
ffffffffc0201716:	c90c                	sw	a1,16(a0)
    SetPageProperty(base);
ffffffffc0201718:	00850893          	addi	a7,a0,8
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc020171c:	4789                	li	a5,2
ffffffffc020171e:	40f8b02f          	amoor.d	zero,a5,(a7)
    nr_free += n;
ffffffffc0201722:	000ac697          	auipc	a3,0xac
ffffffffc0201726:	e6668693          	addi	a3,a3,-410 # ffffffffc02ad588 <free_area>
ffffffffc020172a:	4a98                	lw	a4,16(a3)
    return list->next == list;
ffffffffc020172c:	669c                	ld	a5,8(a3)
        list_add(&free_list, &(base->page_link));
ffffffffc020172e:	01850613          	addi	a2,a0,24
    nr_free += n;
ffffffffc0201732:	9db9                	addw	a1,a1,a4
ffffffffc0201734:	ca8c                	sw	a1,16(a3)
    if (list_empty(&free_list)) {
ffffffffc0201736:	0ad78463          	beq	a5,a3,ffffffffc02017de <default_free_pages+0xfe>
            struct Page* page = le2page(le, page_link);
ffffffffc020173a:	fe878713          	addi	a4,a5,-24
ffffffffc020173e:	0006b803          	ld	a6,0(a3)
    if (list_empty(&free_list)) {
ffffffffc0201742:	4581                	li	a1,0
            if (base < page) {
ffffffffc0201744:	00e56a63          	bltu	a0,a4,ffffffffc0201758 <default_free_pages+0x78>
    return listelm->next;
ffffffffc0201748:	6798                	ld	a4,8(a5)
            } else if (list_next(le) == &free_list) {
ffffffffc020174a:	04d70c63          	beq	a4,a3,ffffffffc02017a2 <default_free_pages+0xc2>
    for (; p != base + n; p ++) {
ffffffffc020174e:	87ba                	mv	a5,a4
            struct Page* page = le2page(le, page_link);
ffffffffc0201750:	fe878713          	addi	a4,a5,-24
            if (base < page) {
ffffffffc0201754:	fee57ae3          	bgeu	a0,a4,ffffffffc0201748 <default_free_pages+0x68>
ffffffffc0201758:	c199                	beqz	a1,ffffffffc020175e <default_free_pages+0x7e>
ffffffffc020175a:	0106b023          	sd	a6,0(a3)
    __list_add(elm, listelm->prev, listelm);
ffffffffc020175e:	6398                	ld	a4,0(a5)
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_add(list_entry_t *elm, list_entry_t *prev, list_entry_t *next) {
    prev->next = next->prev = elm;
ffffffffc0201760:	e390                	sd	a2,0(a5)
ffffffffc0201762:	e710                	sd	a2,8(a4)
    elm->next = next;
ffffffffc0201764:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc0201766:	ed18                	sd	a4,24(a0)
    if (le != &free_list) {
ffffffffc0201768:	00d70d63          	beq	a4,a3,ffffffffc0201782 <default_free_pages+0xa2>
        if (p + p->property == base) {
ffffffffc020176c:	ff872583          	lw	a1,-8(a4)
        p = le2page(le, page_link);
ffffffffc0201770:	fe870613          	addi	a2,a4,-24
        if (p + p->property == base) {
ffffffffc0201774:	02059813          	slli	a6,a1,0x20
ffffffffc0201778:	01a85793          	srli	a5,a6,0x1a
ffffffffc020177c:	97b2                	add	a5,a5,a2
ffffffffc020177e:	02f50c63          	beq	a0,a5,ffffffffc02017b6 <default_free_pages+0xd6>
    return listelm->next;
ffffffffc0201782:	711c                	ld	a5,32(a0)
    if (le != &free_list) {
ffffffffc0201784:	00d78c63          	beq	a5,a3,ffffffffc020179c <default_free_pages+0xbc>
        if (base + base->property == p) {
ffffffffc0201788:	4910                	lw	a2,16(a0)
        p = le2page(le, page_link);
ffffffffc020178a:	fe878693          	addi	a3,a5,-24
        if (base + base->property == p) {
ffffffffc020178e:	02061593          	slli	a1,a2,0x20
ffffffffc0201792:	01a5d713          	srli	a4,a1,0x1a
ffffffffc0201796:	972a                	add	a4,a4,a0
ffffffffc0201798:	04e68a63          	beq	a3,a4,ffffffffc02017ec <default_free_pages+0x10c>
}
ffffffffc020179c:	60a2                	ld	ra,8(sp)
ffffffffc020179e:	0141                	addi	sp,sp,16
ffffffffc02017a0:	8082                	ret
    prev->next = next->prev = elm;
ffffffffc02017a2:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc02017a4:	f114                	sd	a3,32(a0)
    return listelm->next;
ffffffffc02017a6:	6798                	ld	a4,8(a5)
    elm->prev = prev;
ffffffffc02017a8:	ed1c                	sd	a5,24(a0)
        while ((le = list_next(le)) != &free_list) {
ffffffffc02017aa:	02d70763          	beq	a4,a3,ffffffffc02017d8 <default_free_pages+0xf8>
    prev->next = next->prev = elm;
ffffffffc02017ae:	8832                	mv	a6,a2
ffffffffc02017b0:	4585                	li	a1,1
    for (; p != base + n; p ++) {
ffffffffc02017b2:	87ba                	mv	a5,a4
ffffffffc02017b4:	bf71                	j	ffffffffc0201750 <default_free_pages+0x70>
            p->property += base->property;
ffffffffc02017b6:	491c                	lw	a5,16(a0)
ffffffffc02017b8:	9dbd                	addw	a1,a1,a5
ffffffffc02017ba:	feb72c23          	sw	a1,-8(a4)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc02017be:	57f5                	li	a5,-3
ffffffffc02017c0:	60f8b02f          	amoand.d	zero,a5,(a7)
    __list_del(listelm->prev, listelm->next);
ffffffffc02017c4:	01853803          	ld	a6,24(a0)
ffffffffc02017c8:	710c                	ld	a1,32(a0)
            base = p;
ffffffffc02017ca:	8532                	mv	a0,a2
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_del(list_entry_t *prev, list_entry_t *next) {
    prev->next = next;
ffffffffc02017cc:	00b83423          	sd	a1,8(a6)
    return listelm->next;
ffffffffc02017d0:	671c                	ld	a5,8(a4)
    next->prev = prev;
ffffffffc02017d2:	0105b023          	sd	a6,0(a1)
ffffffffc02017d6:	b77d                	j	ffffffffc0201784 <default_free_pages+0xa4>
ffffffffc02017d8:	e290                	sd	a2,0(a3)
        while ((le = list_next(le)) != &free_list) {
ffffffffc02017da:	873e                	mv	a4,a5
ffffffffc02017dc:	bf41                	j	ffffffffc020176c <default_free_pages+0x8c>
}
ffffffffc02017de:	60a2                	ld	ra,8(sp)
    prev->next = next->prev = elm;
ffffffffc02017e0:	e390                	sd	a2,0(a5)
ffffffffc02017e2:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc02017e4:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc02017e6:	ed1c                	sd	a5,24(a0)
ffffffffc02017e8:	0141                	addi	sp,sp,16
ffffffffc02017ea:	8082                	ret
            base->property += p->property;
ffffffffc02017ec:	ff87a703          	lw	a4,-8(a5)
ffffffffc02017f0:	ff078693          	addi	a3,a5,-16
ffffffffc02017f4:	9e39                	addw	a2,a2,a4
ffffffffc02017f6:	c910                	sw	a2,16(a0)
ffffffffc02017f8:	5775                	li	a4,-3
ffffffffc02017fa:	60e6b02f          	amoand.d	zero,a4,(a3)
    __list_del(listelm->prev, listelm->next);
ffffffffc02017fe:	6398                	ld	a4,0(a5)
ffffffffc0201800:	679c                	ld	a5,8(a5)
}
ffffffffc0201802:	60a2                	ld	ra,8(sp)
    prev->next = next;
ffffffffc0201804:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc0201806:	e398                	sd	a4,0(a5)
ffffffffc0201808:	0141                	addi	sp,sp,16
ffffffffc020180a:	8082                	ret
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc020180c:	00005697          	auipc	a3,0x5
ffffffffc0201810:	e9c68693          	addi	a3,a3,-356 # ffffffffc02066a8 <commands+0xb50>
ffffffffc0201814:	00005617          	auipc	a2,0x5
ffffffffc0201818:	b3460613          	addi	a2,a2,-1228 # ffffffffc0206348 <commands+0x7f0>
ffffffffc020181c:	05100593          	li	a1,81
ffffffffc0201820:	00005517          	auipc	a0,0x5
ffffffffc0201824:	b4050513          	addi	a0,a0,-1216 # ffffffffc0206360 <commands+0x808>
ffffffffc0201828:	c27fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(n > 0);
ffffffffc020182c:	00005697          	auipc	a3,0x5
ffffffffc0201830:	e7468693          	addi	a3,a3,-396 # ffffffffc02066a0 <commands+0xb48>
ffffffffc0201834:	00005617          	auipc	a2,0x5
ffffffffc0201838:	b1460613          	addi	a2,a2,-1260 # ffffffffc0206348 <commands+0x7f0>
ffffffffc020183c:	04e00593          	li	a1,78
ffffffffc0201840:	00005517          	auipc	a0,0x5
ffffffffc0201844:	b2050513          	addi	a0,a0,-1248 # ffffffffc0206360 <commands+0x808>
ffffffffc0201848:	c07fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020184c <default_alloc_pages>:
    assert(n > 0);
ffffffffc020184c:	c941                	beqz	a0,ffffffffc02018dc <default_alloc_pages+0x90>
    if (n > nr_free) {
ffffffffc020184e:	000ac597          	auipc	a1,0xac
ffffffffc0201852:	d3a58593          	addi	a1,a1,-710 # ffffffffc02ad588 <free_area>
ffffffffc0201856:	0105a803          	lw	a6,16(a1)
ffffffffc020185a:	872a                	mv	a4,a0
ffffffffc020185c:	02081793          	slli	a5,a6,0x20
ffffffffc0201860:	9381                	srli	a5,a5,0x20
ffffffffc0201862:	00a7ee63          	bltu	a5,a0,ffffffffc020187e <default_alloc_pages+0x32>
    list_entry_t *le = &free_list;
ffffffffc0201866:	87ae                	mv	a5,a1
ffffffffc0201868:	a801                	j	ffffffffc0201878 <default_alloc_pages+0x2c>
        if (p->property >= n) {
ffffffffc020186a:	ff87a683          	lw	a3,-8(a5)
ffffffffc020186e:	02069613          	slli	a2,a3,0x20
ffffffffc0201872:	9201                	srli	a2,a2,0x20
ffffffffc0201874:	00e67763          	bgeu	a2,a4,ffffffffc0201882 <default_alloc_pages+0x36>
    return listelm->next;
ffffffffc0201878:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != &free_list) {
ffffffffc020187a:	feb798e3          	bne	a5,a1,ffffffffc020186a <default_alloc_pages+0x1e>
        return NULL;
ffffffffc020187e:	4501                	li	a0,0
}
ffffffffc0201880:	8082                	ret
    return listelm->prev;
ffffffffc0201882:	0007b883          	ld	a7,0(a5)
    __list_del(listelm->prev, listelm->next);
ffffffffc0201886:	0087b303          	ld	t1,8(a5)
        struct Page *p = le2page(le, page_link);
ffffffffc020188a:	fe878513          	addi	a0,a5,-24
            p->property = page->property - n;
ffffffffc020188e:	00070e1b          	sext.w	t3,a4
    prev->next = next;
ffffffffc0201892:	0068b423          	sd	t1,8(a7)
    next->prev = prev;
ffffffffc0201896:	01133023          	sd	a7,0(t1)
        if (page->property > n) {
ffffffffc020189a:	02c77863          	bgeu	a4,a2,ffffffffc02018ca <default_alloc_pages+0x7e>
            struct Page *p = page + n;
ffffffffc020189e:	071a                	slli	a4,a4,0x6
ffffffffc02018a0:	972a                	add	a4,a4,a0
            p->property = page->property - n;
ffffffffc02018a2:	41c686bb          	subw	a3,a3,t3
ffffffffc02018a6:	cb14                	sw	a3,16(a4)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc02018a8:	00870613          	addi	a2,a4,8
ffffffffc02018ac:	4689                	li	a3,2
ffffffffc02018ae:	40d6302f          	amoor.d	zero,a3,(a2)
    __list_add(elm, listelm, listelm->next);
ffffffffc02018b2:	0088b683          	ld	a3,8(a7)
            list_add(prev, &(p->page_link));
ffffffffc02018b6:	01870613          	addi	a2,a4,24
        nr_free -= n;
ffffffffc02018ba:	0105a803          	lw	a6,16(a1)
    prev->next = next->prev = elm;
ffffffffc02018be:	e290                	sd	a2,0(a3)
ffffffffc02018c0:	00c8b423          	sd	a2,8(a7)
    elm->next = next;
ffffffffc02018c4:	f314                	sd	a3,32(a4)
    elm->prev = prev;
ffffffffc02018c6:	01173c23          	sd	a7,24(a4)
ffffffffc02018ca:	41c8083b          	subw	a6,a6,t3
ffffffffc02018ce:	0105a823          	sw	a6,16(a1)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc02018d2:	5775                	li	a4,-3
ffffffffc02018d4:	17c1                	addi	a5,a5,-16
ffffffffc02018d6:	60e7b02f          	amoand.d	zero,a4,(a5)
}
ffffffffc02018da:	8082                	ret
default_alloc_pages(size_t n) {
ffffffffc02018dc:	1141                	addi	sp,sp,-16
    assert(n > 0);
ffffffffc02018de:	00005697          	auipc	a3,0x5
ffffffffc02018e2:	dc268693          	addi	a3,a3,-574 # ffffffffc02066a0 <commands+0xb48>
ffffffffc02018e6:	00005617          	auipc	a2,0x5
ffffffffc02018ea:	a6260613          	addi	a2,a2,-1438 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02018ee:	03000593          	li	a1,48
ffffffffc02018f2:	00005517          	auipc	a0,0x5
ffffffffc02018f6:	a6e50513          	addi	a0,a0,-1426 # ffffffffc0206360 <commands+0x808>
default_alloc_pages(size_t n) {
ffffffffc02018fa:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc02018fc:	b53fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201900 <default_init_memmap>:
default_init_memmap(struct Page *base, size_t n) {
ffffffffc0201900:	1141                	addi	sp,sp,-16
ffffffffc0201902:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0201904:	c5e9                	beqz	a1,ffffffffc02019ce <default_init_memmap+0xce>
    for (; p != base + n; p ++) {
ffffffffc0201906:	00659693          	slli	a3,a1,0x6
ffffffffc020190a:	96aa                	add	a3,a3,a0
ffffffffc020190c:	87aa                	mv	a5,a0
ffffffffc020190e:	00d50f63          	beq	a0,a3,ffffffffc020192c <default_init_memmap+0x2c>
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0201912:	6798                	ld	a4,8(a5)
ffffffffc0201914:	8b05                	andi	a4,a4,1
        assert(PageReserved(p));
ffffffffc0201916:	cf49                	beqz	a4,ffffffffc02019b0 <default_init_memmap+0xb0>
        p->flags = p->property = 0;
ffffffffc0201918:	0007a823          	sw	zero,16(a5)
ffffffffc020191c:	0007b423          	sd	zero,8(a5)
ffffffffc0201920:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p ++) {
ffffffffc0201924:	04078793          	addi	a5,a5,64
ffffffffc0201928:	fed795e3          	bne	a5,a3,ffffffffc0201912 <default_init_memmap+0x12>
    base->property = n;
ffffffffc020192c:	2581                	sext.w	a1,a1
ffffffffc020192e:	c90c                	sw	a1,16(a0)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201930:	4789                	li	a5,2
ffffffffc0201932:	00850713          	addi	a4,a0,8
ffffffffc0201936:	40f7302f          	amoor.d	zero,a5,(a4)
    nr_free += n;
ffffffffc020193a:	000ac697          	auipc	a3,0xac
ffffffffc020193e:	c4e68693          	addi	a3,a3,-946 # ffffffffc02ad588 <free_area>
ffffffffc0201942:	4a98                	lw	a4,16(a3)
    return list->next == list;
ffffffffc0201944:	669c                	ld	a5,8(a3)
        list_add(&free_list, &(base->page_link));
ffffffffc0201946:	01850613          	addi	a2,a0,24
    nr_free += n;
ffffffffc020194a:	9db9                	addw	a1,a1,a4
ffffffffc020194c:	ca8c                	sw	a1,16(a3)
    if (list_empty(&free_list)) {
ffffffffc020194e:	04d78a63          	beq	a5,a3,ffffffffc02019a2 <default_init_memmap+0xa2>
            struct Page* page = le2page(le, page_link);
ffffffffc0201952:	fe878713          	addi	a4,a5,-24
ffffffffc0201956:	0006b803          	ld	a6,0(a3)
    if (list_empty(&free_list)) {
ffffffffc020195a:	4581                	li	a1,0
            if (base < page) {
ffffffffc020195c:	00e56a63          	bltu	a0,a4,ffffffffc0201970 <default_init_memmap+0x70>
    return listelm->next;
ffffffffc0201960:	6798                	ld	a4,8(a5)
            } else if (list_next(le) == &free_list) {
ffffffffc0201962:	02d70263          	beq	a4,a3,ffffffffc0201986 <default_init_memmap+0x86>
    for (; p != base + n; p ++) {
ffffffffc0201966:	87ba                	mv	a5,a4
            struct Page* page = le2page(le, page_link);
ffffffffc0201968:	fe878713          	addi	a4,a5,-24
            if (base < page) {
ffffffffc020196c:	fee57ae3          	bgeu	a0,a4,ffffffffc0201960 <default_init_memmap+0x60>
ffffffffc0201970:	c199                	beqz	a1,ffffffffc0201976 <default_init_memmap+0x76>
ffffffffc0201972:	0106b023          	sd	a6,0(a3)
    __list_add(elm, listelm->prev, listelm);
ffffffffc0201976:	6398                	ld	a4,0(a5)
}
ffffffffc0201978:	60a2                	ld	ra,8(sp)
    prev->next = next->prev = elm;
ffffffffc020197a:	e390                	sd	a2,0(a5)
ffffffffc020197c:	e710                	sd	a2,8(a4)
    elm->next = next;
ffffffffc020197e:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc0201980:	ed18                	sd	a4,24(a0)
ffffffffc0201982:	0141                	addi	sp,sp,16
ffffffffc0201984:	8082                	ret
    prev->next = next->prev = elm;
ffffffffc0201986:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc0201988:	f114                	sd	a3,32(a0)
    return listelm->next;
ffffffffc020198a:	6798                	ld	a4,8(a5)
    elm->prev = prev;
ffffffffc020198c:	ed1c                	sd	a5,24(a0)
        while ((le = list_next(le)) != &free_list) {
ffffffffc020198e:	00d70663          	beq	a4,a3,ffffffffc020199a <default_init_memmap+0x9a>
    prev->next = next->prev = elm;
ffffffffc0201992:	8832                	mv	a6,a2
ffffffffc0201994:	4585                	li	a1,1
    for (; p != base + n; p ++) {
ffffffffc0201996:	87ba                	mv	a5,a4
ffffffffc0201998:	bfc1                	j	ffffffffc0201968 <default_init_memmap+0x68>
}
ffffffffc020199a:	60a2                	ld	ra,8(sp)
ffffffffc020199c:	e290                	sd	a2,0(a3)
ffffffffc020199e:	0141                	addi	sp,sp,16
ffffffffc02019a0:	8082                	ret
ffffffffc02019a2:	60a2                	ld	ra,8(sp)
ffffffffc02019a4:	e390                	sd	a2,0(a5)
ffffffffc02019a6:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc02019a8:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc02019aa:	ed1c                	sd	a5,24(a0)
ffffffffc02019ac:	0141                	addi	sp,sp,16
ffffffffc02019ae:	8082                	ret
        assert(PageReserved(p));
ffffffffc02019b0:	00005697          	auipc	a3,0x5
ffffffffc02019b4:	d2068693          	addi	a3,a3,-736 # ffffffffc02066d0 <commands+0xb78>
ffffffffc02019b8:	00005617          	auipc	a2,0x5
ffffffffc02019bc:	99060613          	addi	a2,a2,-1648 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02019c0:	45dd                	li	a1,23
ffffffffc02019c2:	00005517          	auipc	a0,0x5
ffffffffc02019c6:	99e50513          	addi	a0,a0,-1634 # ffffffffc0206360 <commands+0x808>
ffffffffc02019ca:	a85fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(n > 0);
ffffffffc02019ce:	00005697          	auipc	a3,0x5
ffffffffc02019d2:	cd268693          	addi	a3,a3,-814 # ffffffffc02066a0 <commands+0xb48>
ffffffffc02019d6:	00005617          	auipc	a2,0x5
ffffffffc02019da:	97260613          	addi	a2,a2,-1678 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02019de:	45d1                	li	a1,20
ffffffffc02019e0:	00005517          	auipc	a0,0x5
ffffffffc02019e4:	98050513          	addi	a0,a0,-1664 # ffffffffc0206360 <commands+0x808>
ffffffffc02019e8:	a67fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02019ec <slob_free>:
static void slob_free(void* block, int size)
{
	slob_t* cur, * b = (slob_t*)block;
	unsigned long flags;

	if (!block)
ffffffffc02019ec:	12050e63          	beqz	a0,ffffffffc0201b28 <slob_free+0x13c>
{
ffffffffc02019f0:	1101                	addi	sp,sp,-32
ffffffffc02019f2:	e822                	sd	s0,16(sp)
ffffffffc02019f4:	e426                	sd	s1,8(sp)
ffffffffc02019f6:	ec06                	sd	ra,24(sp)
ffffffffc02019f8:	e04a                	sd	s2,0(sp)
ffffffffc02019fa:	842a                	mv	s0,a0
ffffffffc02019fc:	84ae                	mv	s1,a1
		return;

	if (size)
ffffffffc02019fe:	edad                	bnez	a1,ffffffffc0201a78 <slob_free+0x8c>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201a00:	100027f3          	csrr	a5,sstatus
ffffffffc0201a04:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0201a06:	4901                	li	s2,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201a08:	e3c9                	bnez	a5,ffffffffc0201a8a <slob_free+0x9e>
		b->units = SLOB_UNITS(size);

	spin_lock_irqsave(&slob_lock, flags);

	// 找到空闲块在循环链表中的插入位置。
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc0201a0a:	000ab617          	auipc	a2,0xab
ffffffffc0201a0e:	76e60613          	addi	a2,a2,1902 # ffffffffc02ad178 <slobfree>
ffffffffc0201a12:	621c                	ld	a5,0(a2)
ffffffffc0201a14:	873e                	mv	a4,a5
ffffffffc0201a16:	679c                	ld	a5,8(a5)
ffffffffc0201a18:	04877563          	bgeu	a4,s0,ffffffffc0201a62 <slob_free+0x76>
ffffffffc0201a1c:	00f46463          	bltu	s0,a5,ffffffffc0201a24 <slob_free+0x38>
	{
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0201a20:	fef76ae3          	bltu	a4,a5,ffffffffc0201a14 <slob_free+0x28>
			break;
	}

	// 只合并位于同一个物理页中的相邻空闲块。
	if (b + b->units == cur->next &&
ffffffffc0201a24:	400c                	lw	a1,0(s0)
ffffffffc0201a26:	00459693          	slli	a3,a1,0x4
ffffffffc0201a2a:	96a2                	add	a3,a3,s0
ffffffffc0201a2c:	08d78063          	beq	a5,a3,ffffffffc0201aac <slob_free+0xc0>
		b->units += cur->next->units;
		b->next = cur->next->next;
	}
	else
	{
		b->next = cur->next;
ffffffffc0201a30:	e41c                	sd	a5,8(s0)
	}

	if (cur + cur->units == b &&
ffffffffc0201a32:	4314                	lw	a3,0(a4)
ffffffffc0201a34:	00469793          	slli	a5,a3,0x4
ffffffffc0201a38:	97ba                	add	a5,a5,a4
ffffffffc0201a3a:	04f40c63          	beq	s0,a5,ffffffffc0201a92 <slob_free+0xa6>
		cur->next = b->next;
		b = cur;
	}
	else
	{
		cur->next = b;
ffffffffc0201a3e:	e700                	sd	s0,8(a4)
	}

	// size == PAGE_SIZE 表示分配器刚拿到新页，要留给接下来的分配。
	// 释放小块后，如果整页已经空闲，就交还给物理页分配器。
	if (size != PAGE_SIZE && b->units == PAGE_SIZE / SLOB_UNIT &&
ffffffffc0201a40:	6785                	lui	a5,0x1
ffffffffc0201a42:	00f48763          	beq	s1,a5,ffffffffc0201a50 <slob_free+0x64>
ffffffffc0201a46:	400c                	lw	a1,0(s0)
ffffffffc0201a48:	10000693          	li	a3,256
ffffffffc0201a4c:	08d58363          	beq	a1,a3,ffffffffc0201ad2 <slob_free+0xe6>
		slobfree = prev;
		__slob_free_pages(b, 0);
	}
	else
	{
		slobfree = cur;
ffffffffc0201a50:	e218                	sd	a4,0(a2)
    if (flag)
ffffffffc0201a52:	06091963          	bnez	s2,ffffffffc0201ac4 <slob_free+0xd8>
	}

	spin_unlock_irqrestore(&slob_lock, flags);
}
ffffffffc0201a56:	60e2                	ld	ra,24(sp)
ffffffffc0201a58:	6442                	ld	s0,16(sp)
ffffffffc0201a5a:	64a2                	ld	s1,8(sp)
ffffffffc0201a5c:	6902                	ld	s2,0(sp)
ffffffffc0201a5e:	6105                	addi	sp,sp,32
ffffffffc0201a60:	8082                	ret
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0201a62:	faf769e3          	bltu	a4,a5,ffffffffc0201a14 <slob_free+0x28>
ffffffffc0201a66:	faf477e3          	bgeu	s0,a5,ffffffffc0201a14 <slob_free+0x28>
	if (b + b->units == cur->next &&
ffffffffc0201a6a:	400c                	lw	a1,0(s0)
ffffffffc0201a6c:	00459693          	slli	a3,a1,0x4
ffffffffc0201a70:	96a2                	add	a3,a3,s0
ffffffffc0201a72:	fad79fe3          	bne	a5,a3,ffffffffc0201a30 <slob_free+0x44>
ffffffffc0201a76:	a81d                	j	ffffffffc0201aac <slob_free+0xc0>
		b->units = SLOB_UNITS(size);
ffffffffc0201a78:	00f5879b          	addiw	a5,a1,15
ffffffffc0201a7c:	8391                	srli	a5,a5,0x4
ffffffffc0201a7e:	c11c                	sw	a5,0(a0)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201a80:	100027f3          	csrr	a5,sstatus
ffffffffc0201a84:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0201a86:	4901                	li	s2,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201a88:	d3c9                	beqz	a5,ffffffffc0201a0a <slob_free+0x1e>
        intr_disable();
ffffffffc0201a8a:	eebfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc0201a8e:	4905                	li	s2,1
ffffffffc0201a90:	bfad                	j	ffffffffc0201a0a <slob_free+0x1e>
		ROUNDDOWN((uintptr_t)cur, PAGE_SIZE) ==
ffffffffc0201a92:	77fd                	lui	a5,0xfffff
ffffffffc0201a94:	00f775b3          	and	a1,a4,a5
		ROUNDDOWN((uintptr_t)b, PAGE_SIZE))
ffffffffc0201a98:	8fe1                	and	a5,a5,s0
	if (cur + cur->units == b &&
ffffffffc0201a9a:	faf592e3          	bne	a1,a5,ffffffffc0201a3e <slob_free+0x52>
		cur->units += b->units;
ffffffffc0201a9e:	401c                	lw	a5,0(s0)
		cur->next = b->next;
ffffffffc0201aa0:	640c                	ld	a1,8(s0)
		b = cur;
ffffffffc0201aa2:	843a                	mv	s0,a4
		cur->units += b->units;
ffffffffc0201aa4:	9ebd                	addw	a3,a3,a5
ffffffffc0201aa6:	c314                	sw	a3,0(a4)
		cur->next = b->next;
ffffffffc0201aa8:	e70c                	sd	a1,8(a4)
		b = cur;
ffffffffc0201aaa:	bf59                	j	ffffffffc0201a40 <slob_free+0x54>
		ROUNDDOWN((uintptr_t)b, PAGE_SIZE) ==
ffffffffc0201aac:	76fd                	lui	a3,0xfffff
ffffffffc0201aae:	00d47533          	and	a0,s0,a3
		ROUNDDOWN((uintptr_t)cur->next, PAGE_SIZE))
ffffffffc0201ab2:	8efd                	and	a3,a3,a5
	if (b + b->units == cur->next &&
ffffffffc0201ab4:	f6d51ee3          	bne	a0,a3,ffffffffc0201a30 <slob_free+0x44>
		b->units += cur->next->units;
ffffffffc0201ab8:	4394                	lw	a3,0(a5)
		b->next = cur->next->next;
ffffffffc0201aba:	679c                	ld	a5,8(a5)
		b->units += cur->next->units;
ffffffffc0201abc:	9db5                	addw	a1,a1,a3
ffffffffc0201abe:	c00c                	sw	a1,0(s0)
		b->next = cur->next->next;
ffffffffc0201ac0:	e41c                	sd	a5,8(s0)
ffffffffc0201ac2:	bf85                	j	ffffffffc0201a32 <slob_free+0x46>
}
ffffffffc0201ac4:	6442                	ld	s0,16(sp)
ffffffffc0201ac6:	60e2                	ld	ra,24(sp)
ffffffffc0201ac8:	64a2                	ld	s1,8(sp)
ffffffffc0201aca:	6902                	ld	s2,0(sp)
ffffffffc0201acc:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0201ace:	ea1fe06f          	j	ffffffffc020096e <intr_enable>
		(uintptr_t)b % PAGE_SIZE == 0)
ffffffffc0201ad2:	17fd                	addi	a5,a5,-1
ffffffffc0201ad4:	8fe1                	and	a5,a5,s0
	if (size != PAGE_SIZE && b->units == PAGE_SIZE / SLOB_UNIT &&
ffffffffc0201ad6:	ffad                	bnez	a5,ffffffffc0201a50 <slob_free+0x64>
ffffffffc0201ad8:	86a2                	mv	a3,s0
		while (prev->next != b)
ffffffffc0201ada:	87b6                	mv	a5,a3
ffffffffc0201adc:	6694                	ld	a3,8(a3)
ffffffffc0201ade:	fe869ee3          	bne	a3,s0,ffffffffc0201ada <slob_free+0xee>
		prev->next = b->next;
ffffffffc0201ae2:	668c                	ld	a1,8(a3)
		slobfree = prev;
ffffffffc0201ae4:	e21c                	sd	a5,0(a2)
    return pa2page(PADDR(kva));
ffffffffc0201ae6:	c0200737          	lui	a4,0xc0200
		prev->next = b->next;
ffffffffc0201aea:	e78c                	sd	a1,8(a5)
ffffffffc0201aec:	02e6ef63          	bltu	a3,a4,ffffffffc0201b2a <slob_free+0x13e>
ffffffffc0201af0:	000b0797          	auipc	a5,0xb0
ffffffffc0201af4:	b207b783          	ld	a5,-1248(a5) # ffffffffc02b1610 <va_pa_offset>
ffffffffc0201af8:	40f687b3          	sub	a5,a3,a5
    if (PPN(pa) >= npage)
ffffffffc0201afc:	83b1                	srli	a5,a5,0xc
ffffffffc0201afe:	000b0717          	auipc	a4,0xb0
ffffffffc0201b02:	afa73703          	ld	a4,-1286(a4) # ffffffffc02b15f8 <npage>
ffffffffc0201b06:	02e7fe63          	bgeu	a5,a4,ffffffffc0201b42 <slob_free+0x156>
    return &pages[PPN(pa) - nbase];
ffffffffc0201b0a:	00006717          	auipc	a4,0x6
ffffffffc0201b0e:	d6e73703          	ld	a4,-658(a4) # ffffffffc0207878 <nbase>
ffffffffc0201b12:	8f99                	sub	a5,a5,a4
ffffffffc0201b14:	079a                	slli	a5,a5,0x6
	free_pages(kva2page(kva), 1 << order);
ffffffffc0201b16:	000b0517          	auipc	a0,0xb0
ffffffffc0201b1a:	aea53503          	ld	a0,-1302(a0) # ffffffffc02b1600 <pages>
ffffffffc0201b1e:	4585                	li	a1,1
ffffffffc0201b20:	953e                	add	a0,a0,a5
ffffffffc0201b22:	3ce000ef          	jal	ra,ffffffffc0201ef0 <free_pages>
}
ffffffffc0201b26:	b735                	j	ffffffffc0201a52 <slob_free+0x66>
ffffffffc0201b28:	8082                	ret
    return pa2page(PADDR(kva));
ffffffffc0201b2a:	00005617          	auipc	a2,0x5
ffffffffc0201b2e:	c0660613          	addi	a2,a2,-1018 # ffffffffc0206730 <default_pmm_manager+0x38>
ffffffffc0201b32:	07700593          	li	a1,119
ffffffffc0201b36:	00005517          	auipc	a0,0x5
ffffffffc0201b3a:	c2250513          	addi	a0,a0,-990 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc0201b3e:	911fe0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc0201b42:	00005617          	auipc	a2,0x5
ffffffffc0201b46:	c2660613          	addi	a2,a2,-986 # ffffffffc0206768 <default_pmm_manager+0x70>
ffffffffc0201b4a:	06900593          	li	a1,105
ffffffffc0201b4e:	00005517          	auipc	a0,0x5
ffffffffc0201b52:	c0a50513          	addi	a0,a0,-1014 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc0201b56:	8f9fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201b5a <__slob_get_free_pages.constprop.0>:
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201b5a:	4785                	li	a5,1
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc0201b5c:	1141                	addi	sp,sp,-16
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201b5e:	00a7953b          	sllw	a0,a5,a0
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc0201b62:	e406                	sd	ra,8(sp)
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201b64:	34e000ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
	if (!page)
ffffffffc0201b68:	c91d                	beqz	a0,ffffffffc0201b9e <__slob_get_free_pages.constprop.0+0x44>
    return page - pages + nbase;
ffffffffc0201b6a:	000b0697          	auipc	a3,0xb0
ffffffffc0201b6e:	a966b683          	ld	a3,-1386(a3) # ffffffffc02b1600 <pages>
ffffffffc0201b72:	8d15                	sub	a0,a0,a3
ffffffffc0201b74:	8519                	srai	a0,a0,0x6
ffffffffc0201b76:	00006697          	auipc	a3,0x6
ffffffffc0201b7a:	d026b683          	ld	a3,-766(a3) # ffffffffc0207878 <nbase>
ffffffffc0201b7e:	9536                	add	a0,a0,a3
    return KADDR(page2pa(page));
ffffffffc0201b80:	00c51793          	slli	a5,a0,0xc
ffffffffc0201b84:	83b1                	srli	a5,a5,0xc
ffffffffc0201b86:	000b0717          	auipc	a4,0xb0
ffffffffc0201b8a:	a7273703          	ld	a4,-1422(a4) # ffffffffc02b15f8 <npage>
    return page2ppn(page) << PGSHIFT;
ffffffffc0201b8e:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0201b90:	00e7fa63          	bgeu	a5,a4,ffffffffc0201ba4 <__slob_get_free_pages.constprop.0+0x4a>
ffffffffc0201b94:	000b0697          	auipc	a3,0xb0
ffffffffc0201b98:	a7c6b683          	ld	a3,-1412(a3) # ffffffffc02b1610 <va_pa_offset>
ffffffffc0201b9c:	9536                	add	a0,a0,a3
}
ffffffffc0201b9e:	60a2                	ld	ra,8(sp)
ffffffffc0201ba0:	0141                	addi	sp,sp,16
ffffffffc0201ba2:	8082                	ret
ffffffffc0201ba4:	86aa                	mv	a3,a0
ffffffffc0201ba6:	00005617          	auipc	a2,0x5
ffffffffc0201baa:	be260613          	addi	a2,a2,-1054 # ffffffffc0206788 <default_pmm_manager+0x90>
ffffffffc0201bae:	07100593          	li	a1,113
ffffffffc0201bb2:	00005517          	auipc	a0,0x5
ffffffffc0201bb6:	ba650513          	addi	a0,a0,-1114 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc0201bba:	895fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201bbe <slob_alloc.constprop.0>:
static void *slob_alloc(size_t size, gfp_t gfp, int align)
ffffffffc0201bbe:	1101                	addi	sp,sp,-32
ffffffffc0201bc0:	ec06                	sd	ra,24(sp)
ffffffffc0201bc2:	e822                	sd	s0,16(sp)
ffffffffc0201bc4:	e426                	sd	s1,8(sp)
ffffffffc0201bc6:	e04a                	sd	s2,0(sp)
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201bc8:	01050713          	addi	a4,a0,16
ffffffffc0201bcc:	6785                	lui	a5,0x1
ffffffffc0201bce:	0cf77363          	bgeu	a4,a5,ffffffffc0201c94 <slob_alloc.constprop.0+0xd6>
	int delta = 0, units = SLOB_UNITS(size);
ffffffffc0201bd2:	00f50493          	addi	s1,a0,15
ffffffffc0201bd6:	8091                	srli	s1,s1,0x4
ffffffffc0201bd8:	2481                	sext.w	s1,s1
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201bda:	10002673          	csrr	a2,sstatus
ffffffffc0201bde:	8a09                	andi	a2,a2,2
ffffffffc0201be0:	e25d                	bnez	a2,ffffffffc0201c86 <slob_alloc.constprop.0+0xc8>
	prev = slobfree;
ffffffffc0201be2:	000ab917          	auipc	s2,0xab
ffffffffc0201be6:	59690913          	addi	s2,s2,1430 # ffffffffc02ad178 <slobfree>
ffffffffc0201bea:	00093683          	ld	a3,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201bee:	669c                	ld	a5,8(a3)
		if (cur->units >= units + delta)
ffffffffc0201bf0:	4398                	lw	a4,0(a5)
ffffffffc0201bf2:	08975e63          	bge	a4,s1,ffffffffc0201c8e <slob_alloc.constprop.0+0xd0>
		if (cur == slobfree)
ffffffffc0201bf6:	00f68b63          	beq	a3,a5,ffffffffc0201c0c <slob_alloc.constprop.0+0x4e>
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201bfa:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc0201bfc:	4018                	lw	a4,0(s0)
ffffffffc0201bfe:	02975a63          	bge	a4,s1,ffffffffc0201c32 <slob_alloc.constprop.0+0x74>
		if (cur == slobfree)
ffffffffc0201c02:	00093683          	ld	a3,0(s2)
ffffffffc0201c06:	87a2                	mv	a5,s0
ffffffffc0201c08:	fef699e3          	bne	a3,a5,ffffffffc0201bfa <slob_alloc.constprop.0+0x3c>
    if (flag)
ffffffffc0201c0c:	ee31                	bnez	a2,ffffffffc0201c68 <slob_alloc.constprop.0+0xaa>
			cur = (slob_t *)__slob_get_free_page(gfp);
ffffffffc0201c0e:	4501                	li	a0,0
ffffffffc0201c10:	f4bff0ef          	jal	ra,ffffffffc0201b5a <__slob_get_free_pages.constprop.0>
ffffffffc0201c14:	842a                	mv	s0,a0
			if (!cur)
ffffffffc0201c16:	cd05                	beqz	a0,ffffffffc0201c4e <slob_alloc.constprop.0+0x90>
			slob_free(cur, PAGE_SIZE);
ffffffffc0201c18:	6585                	lui	a1,0x1
ffffffffc0201c1a:	dd3ff0ef          	jal	ra,ffffffffc02019ec <slob_free>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201c1e:	10002673          	csrr	a2,sstatus
ffffffffc0201c22:	8a09                	andi	a2,a2,2
ffffffffc0201c24:	ee05                	bnez	a2,ffffffffc0201c5c <slob_alloc.constprop.0+0x9e>
			cur = slobfree;
ffffffffc0201c26:	00093783          	ld	a5,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201c2a:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc0201c2c:	4018                	lw	a4,0(s0)
ffffffffc0201c2e:	fc974ae3          	blt	a4,s1,ffffffffc0201c02 <slob_alloc.constprop.0+0x44>
			if (cur->units == units)	/* exact fit? */
ffffffffc0201c32:	04e48763          	beq	s1,a4,ffffffffc0201c80 <slob_alloc.constprop.0+0xc2>
				prev->next = cur + units;
ffffffffc0201c36:	00449693          	slli	a3,s1,0x4
ffffffffc0201c3a:	96a2                	add	a3,a3,s0
ffffffffc0201c3c:	e794                	sd	a3,8(a5)
				prev->next->next = cur->next;
ffffffffc0201c3e:	640c                	ld	a1,8(s0)
				prev->next->units = cur->units - units;
ffffffffc0201c40:	9f05                	subw	a4,a4,s1
ffffffffc0201c42:	c298                	sw	a4,0(a3)
				prev->next->next = cur->next;
ffffffffc0201c44:	e68c                	sd	a1,8(a3)
				cur->units = units;
ffffffffc0201c46:	c004                	sw	s1,0(s0)
			slobfree = prev;
ffffffffc0201c48:	00f93023          	sd	a5,0(s2)
    if (flag)
ffffffffc0201c4c:	e20d                	bnez	a2,ffffffffc0201c6e <slob_alloc.constprop.0+0xb0>
}
ffffffffc0201c4e:	60e2                	ld	ra,24(sp)
ffffffffc0201c50:	8522                	mv	a0,s0
ffffffffc0201c52:	6442                	ld	s0,16(sp)
ffffffffc0201c54:	64a2                	ld	s1,8(sp)
ffffffffc0201c56:	6902                	ld	s2,0(sp)
ffffffffc0201c58:	6105                	addi	sp,sp,32
ffffffffc0201c5a:	8082                	ret
        intr_disable();
ffffffffc0201c5c:	d19fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
			cur = slobfree;
ffffffffc0201c60:	00093783          	ld	a5,0(s2)
        return 1;
ffffffffc0201c64:	4605                	li	a2,1
ffffffffc0201c66:	b7d1                	j	ffffffffc0201c2a <slob_alloc.constprop.0+0x6c>
        intr_enable();
ffffffffc0201c68:	d07fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0201c6c:	b74d                	j	ffffffffc0201c0e <slob_alloc.constprop.0+0x50>
ffffffffc0201c6e:	d01fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
}
ffffffffc0201c72:	60e2                	ld	ra,24(sp)
ffffffffc0201c74:	8522                	mv	a0,s0
ffffffffc0201c76:	6442                	ld	s0,16(sp)
ffffffffc0201c78:	64a2                	ld	s1,8(sp)
ffffffffc0201c7a:	6902                	ld	s2,0(sp)
ffffffffc0201c7c:	6105                	addi	sp,sp,32
ffffffffc0201c7e:	8082                	ret
				prev->next = cur->next; /* unlink */
ffffffffc0201c80:	6418                	ld	a4,8(s0)
ffffffffc0201c82:	e798                	sd	a4,8(a5)
ffffffffc0201c84:	b7d1                	j	ffffffffc0201c48 <slob_alloc.constprop.0+0x8a>
        intr_disable();
ffffffffc0201c86:	ceffe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc0201c8a:	4605                	li	a2,1
ffffffffc0201c8c:	bf99                	j	ffffffffc0201be2 <slob_alloc.constprop.0+0x24>
		if (cur->units >= units + delta)
ffffffffc0201c8e:	843e                	mv	s0,a5
ffffffffc0201c90:	87b6                	mv	a5,a3
ffffffffc0201c92:	b745                	j	ffffffffc0201c32 <slob_alloc.constprop.0+0x74>
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201c94:	00005697          	auipc	a3,0x5
ffffffffc0201c98:	b1c68693          	addi	a3,a3,-1252 # ffffffffc02067b0 <default_pmm_manager+0xb8>
ffffffffc0201c9c:	00004617          	auipc	a2,0x4
ffffffffc0201ca0:	6ac60613          	addi	a2,a2,1708 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0201ca4:	06300593          	li	a1,99
ffffffffc0201ca8:	00005517          	auipc	a0,0x5
ffffffffc0201cac:	b2850513          	addi	a0,a0,-1240 # ffffffffc02067d0 <default_pmm_manager+0xd8>
ffffffffc0201cb0:	f9efe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201cb4 <kmalloc_init>:
	cprintf("use SLOB allocator\n");
}

inline void
kmalloc_init(void)
{
ffffffffc0201cb4:	1141                	addi	sp,sp,-16
	cprintf("use SLOB allocator\n");
ffffffffc0201cb6:	00005517          	auipc	a0,0x5
ffffffffc0201cba:	b3250513          	addi	a0,a0,-1230 # ffffffffc02067e8 <default_pmm_manager+0xf0>
{
ffffffffc0201cbe:	e406                	sd	ra,8(sp)
	cprintf("use SLOB allocator\n");
ffffffffc0201cc0:	cd4fe0ef          	jal	ra,ffffffffc0200194 <cprintf>
	slob_init();
	cprintf("kmalloc_init() succeeded!\n");
}
ffffffffc0201cc4:	60a2                	ld	ra,8(sp)
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201cc6:	00005517          	auipc	a0,0x5
ffffffffc0201cca:	b3a50513          	addi	a0,a0,-1222 # ffffffffc0206800 <default_pmm_manager+0x108>
}
ffffffffc0201cce:	0141                	addi	sp,sp,16
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201cd0:	cc4fe06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0201cd4 <kmalloc>:
	return 0;
}

void *
kmalloc(size_t size)
{
ffffffffc0201cd4:	1101                	addi	sp,sp,-32
ffffffffc0201cd6:	e04a                	sd	s2,0(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201cd8:	6905                	lui	s2,0x1
{
ffffffffc0201cda:	e822                	sd	s0,16(sp)
ffffffffc0201cdc:	ec06                	sd	ra,24(sp)
ffffffffc0201cde:	e426                	sd	s1,8(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201ce0:	fef90793          	addi	a5,s2,-17 # fef <_binary_obj___user_faultread_out_size-0x9311>
{
ffffffffc0201ce4:	842a                	mv	s0,a0
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201ce6:	04a7f963          	bgeu	a5,a0,ffffffffc0201d38 <kmalloc+0x64>
	bb = slob_alloc(sizeof(bigblock_t), gfp, 0);
ffffffffc0201cea:	4561                	li	a0,24
ffffffffc0201cec:	ed3ff0ef          	jal	ra,ffffffffc0201bbe <slob_alloc.constprop.0>
ffffffffc0201cf0:	84aa                	mv	s1,a0
	if (!bb)
ffffffffc0201cf2:	c929                	beqz	a0,ffffffffc0201d44 <kmalloc+0x70>
	bb->order = find_order(size);
ffffffffc0201cf4:	0004079b          	sext.w	a5,s0
	int order = 0;
ffffffffc0201cf8:	4501                	li	a0,0
	for (; size > 4096; size >>= 1)
ffffffffc0201cfa:	00f95763          	bge	s2,a5,ffffffffc0201d08 <kmalloc+0x34>
ffffffffc0201cfe:	6705                	lui	a4,0x1
ffffffffc0201d00:	8785                	srai	a5,a5,0x1
		order++;
ffffffffc0201d02:	2505                	addiw	a0,a0,1
	for (; size > 4096; size >>= 1)
ffffffffc0201d04:	fef74ee3          	blt	a4,a5,ffffffffc0201d00 <kmalloc+0x2c>
	bb->order = find_order(size);
ffffffffc0201d08:	c088                	sw	a0,0(s1)
	bb->pages = (void *)__slob_get_free_pages(gfp, bb->order);
ffffffffc0201d0a:	e51ff0ef          	jal	ra,ffffffffc0201b5a <__slob_get_free_pages.constprop.0>
ffffffffc0201d0e:	e488                	sd	a0,8(s1)
ffffffffc0201d10:	842a                	mv	s0,a0
	if (bb->pages)
ffffffffc0201d12:	c525                	beqz	a0,ffffffffc0201d7a <kmalloc+0xa6>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201d14:	100027f3          	csrr	a5,sstatus
ffffffffc0201d18:	8b89                	andi	a5,a5,2
ffffffffc0201d1a:	ef8d                	bnez	a5,ffffffffc0201d54 <kmalloc+0x80>
		bb->next = bigblocks;
ffffffffc0201d1c:	000b0797          	auipc	a5,0xb0
ffffffffc0201d20:	8c478793          	addi	a5,a5,-1852 # ffffffffc02b15e0 <bigblocks>
ffffffffc0201d24:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc0201d26:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc0201d28:	e898                	sd	a4,16(s1)
	return __kmalloc(size, 0);
}
ffffffffc0201d2a:	60e2                	ld	ra,24(sp)
ffffffffc0201d2c:	8522                	mv	a0,s0
ffffffffc0201d2e:	6442                	ld	s0,16(sp)
ffffffffc0201d30:	64a2                	ld	s1,8(sp)
ffffffffc0201d32:	6902                	ld	s2,0(sp)
ffffffffc0201d34:	6105                	addi	sp,sp,32
ffffffffc0201d36:	8082                	ret
		m = slob_alloc(size + SLOB_UNIT, gfp, 0);
ffffffffc0201d38:	0541                	addi	a0,a0,16
ffffffffc0201d3a:	e85ff0ef          	jal	ra,ffffffffc0201bbe <slob_alloc.constprop.0>
		return m ? (void *)(m + 1) : 0;
ffffffffc0201d3e:	01050413          	addi	s0,a0,16
ffffffffc0201d42:	f565                	bnez	a0,ffffffffc0201d2a <kmalloc+0x56>
ffffffffc0201d44:	4401                	li	s0,0
}
ffffffffc0201d46:	60e2                	ld	ra,24(sp)
ffffffffc0201d48:	8522                	mv	a0,s0
ffffffffc0201d4a:	6442                	ld	s0,16(sp)
ffffffffc0201d4c:	64a2                	ld	s1,8(sp)
ffffffffc0201d4e:	6902                	ld	s2,0(sp)
ffffffffc0201d50:	6105                	addi	sp,sp,32
ffffffffc0201d52:	8082                	ret
        intr_disable();
ffffffffc0201d54:	c21fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
		bb->next = bigblocks;
ffffffffc0201d58:	000b0797          	auipc	a5,0xb0
ffffffffc0201d5c:	88878793          	addi	a5,a5,-1912 # ffffffffc02b15e0 <bigblocks>
ffffffffc0201d60:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc0201d62:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc0201d64:	e898                	sd	a4,16(s1)
        intr_enable();
ffffffffc0201d66:	c09fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
		return bb->pages;
ffffffffc0201d6a:	6480                	ld	s0,8(s1)
}
ffffffffc0201d6c:	60e2                	ld	ra,24(sp)
ffffffffc0201d6e:	64a2                	ld	s1,8(sp)
ffffffffc0201d70:	8522                	mv	a0,s0
ffffffffc0201d72:	6442                	ld	s0,16(sp)
ffffffffc0201d74:	6902                	ld	s2,0(sp)
ffffffffc0201d76:	6105                	addi	sp,sp,32
ffffffffc0201d78:	8082                	ret
	slob_free(bb, sizeof(bigblock_t));
ffffffffc0201d7a:	45e1                	li	a1,24
ffffffffc0201d7c:	8526                	mv	a0,s1
ffffffffc0201d7e:	c6fff0ef          	jal	ra,ffffffffc02019ec <slob_free>
	return __kmalloc(size, 0);
ffffffffc0201d82:	b765                	j	ffffffffc0201d2a <kmalloc+0x56>

ffffffffc0201d84 <kfree>:
void kfree(void *block)
{
	bigblock_t *bb, **last = &bigblocks;
	unsigned long flags;

	if (!block)
ffffffffc0201d84:	c169                	beqz	a0,ffffffffc0201e46 <kfree+0xc2>
{
ffffffffc0201d86:	1101                	addi	sp,sp,-32
ffffffffc0201d88:	e822                	sd	s0,16(sp)
ffffffffc0201d8a:	ec06                	sd	ra,24(sp)
ffffffffc0201d8c:	e426                	sd	s1,8(sp)
		return;

	if (!((unsigned long)block & (PAGE_SIZE - 1)))
ffffffffc0201d8e:	03451793          	slli	a5,a0,0x34
ffffffffc0201d92:	842a                	mv	s0,a0
ffffffffc0201d94:	e3d9                	bnez	a5,ffffffffc0201e1a <kfree+0x96>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201d96:	100027f3          	csrr	a5,sstatus
ffffffffc0201d9a:	8b89                	andi	a5,a5,2
ffffffffc0201d9c:	e7d9                	bnez	a5,ffffffffc0201e2a <kfree+0xa6>
	{
		/* might be on the big block list */
		spin_lock_irqsave(&block_lock, flags);
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201d9e:	000b0797          	auipc	a5,0xb0
ffffffffc0201da2:	8427b783          	ld	a5,-1982(a5) # ffffffffc02b15e0 <bigblocks>
    return 0;
ffffffffc0201da6:	4601                	li	a2,0
ffffffffc0201da8:	cbad                	beqz	a5,ffffffffc0201e1a <kfree+0x96>
	bigblock_t *bb, **last = &bigblocks;
ffffffffc0201daa:	000b0697          	auipc	a3,0xb0
ffffffffc0201dae:	83668693          	addi	a3,a3,-1994 # ffffffffc02b15e0 <bigblocks>
ffffffffc0201db2:	a021                	j	ffffffffc0201dba <kfree+0x36>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201db4:	01048693          	addi	a3,s1,16
ffffffffc0201db8:	c3a5                	beqz	a5,ffffffffc0201e18 <kfree+0x94>
		{
			if (bb->pages == block)
ffffffffc0201dba:	6798                	ld	a4,8(a5)
ffffffffc0201dbc:	84be                	mv	s1,a5
			{
				*last = bb->next;
ffffffffc0201dbe:	6b9c                	ld	a5,16(a5)
			if (bb->pages == block)
ffffffffc0201dc0:	fe871ae3          	bne	a4,s0,ffffffffc0201db4 <kfree+0x30>
				*last = bb->next;
ffffffffc0201dc4:	e29c                	sd	a5,0(a3)
    if (flag)
ffffffffc0201dc6:	ee2d                	bnez	a2,ffffffffc0201e40 <kfree+0xbc>
    return pa2page(PADDR(kva));
ffffffffc0201dc8:	c02007b7          	lui	a5,0xc0200
				spin_unlock_irqrestore(&block_lock, flags);
				__slob_free_pages(block, bb->order);
ffffffffc0201dcc:	4098                	lw	a4,0(s1)
ffffffffc0201dce:	08f46963          	bltu	s0,a5,ffffffffc0201e60 <kfree+0xdc>
ffffffffc0201dd2:	000b0697          	auipc	a3,0xb0
ffffffffc0201dd6:	83e6b683          	ld	a3,-1986(a3) # ffffffffc02b1610 <va_pa_offset>
ffffffffc0201dda:	8c15                	sub	s0,s0,a3
    if (PPN(pa) >= npage)
ffffffffc0201ddc:	8031                	srli	s0,s0,0xc
ffffffffc0201dde:	000b0797          	auipc	a5,0xb0
ffffffffc0201de2:	81a7b783          	ld	a5,-2022(a5) # ffffffffc02b15f8 <npage>
ffffffffc0201de6:	06f47163          	bgeu	s0,a5,ffffffffc0201e48 <kfree+0xc4>
    return &pages[PPN(pa) - nbase];
ffffffffc0201dea:	00006517          	auipc	a0,0x6
ffffffffc0201dee:	a8e53503          	ld	a0,-1394(a0) # ffffffffc0207878 <nbase>
ffffffffc0201df2:	8c09                	sub	s0,s0,a0
ffffffffc0201df4:	041a                	slli	s0,s0,0x6
	free_pages(kva2page(kva), 1 << order);
ffffffffc0201df6:	000b0517          	auipc	a0,0xb0
ffffffffc0201dfa:	80a53503          	ld	a0,-2038(a0) # ffffffffc02b1600 <pages>
ffffffffc0201dfe:	4585                	li	a1,1
ffffffffc0201e00:	9522                	add	a0,a0,s0
ffffffffc0201e02:	00e595bb          	sllw	a1,a1,a4
ffffffffc0201e06:	0ea000ef          	jal	ra,ffffffffc0201ef0 <free_pages>
		spin_unlock_irqrestore(&block_lock, flags);
	}

	slob_free((slob_t *)block - 1, 0);
	return;
}
ffffffffc0201e0a:	6442                	ld	s0,16(sp)
ffffffffc0201e0c:	60e2                	ld	ra,24(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc0201e0e:	8526                	mv	a0,s1
}
ffffffffc0201e10:	64a2                	ld	s1,8(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc0201e12:	45e1                	li	a1,24
}
ffffffffc0201e14:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201e16:	bed9                	j	ffffffffc02019ec <slob_free>
ffffffffc0201e18:	e20d                	bnez	a2,ffffffffc0201e3a <kfree+0xb6>
ffffffffc0201e1a:	ff040513          	addi	a0,s0,-16
}
ffffffffc0201e1e:	6442                	ld	s0,16(sp)
ffffffffc0201e20:	60e2                	ld	ra,24(sp)
ffffffffc0201e22:	64a2                	ld	s1,8(sp)
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201e24:	4581                	li	a1,0
}
ffffffffc0201e26:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201e28:	b6d1                	j	ffffffffc02019ec <slob_free>
        intr_disable();
ffffffffc0201e2a:	b4bfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201e2e:	000af797          	auipc	a5,0xaf
ffffffffc0201e32:	7b27b783          	ld	a5,1970(a5) # ffffffffc02b15e0 <bigblocks>
        return 1;
ffffffffc0201e36:	4605                	li	a2,1
ffffffffc0201e38:	fbad                	bnez	a5,ffffffffc0201daa <kfree+0x26>
        intr_enable();
ffffffffc0201e3a:	b35fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0201e3e:	bff1                	j	ffffffffc0201e1a <kfree+0x96>
ffffffffc0201e40:	b2ffe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0201e44:	b751                	j	ffffffffc0201dc8 <kfree+0x44>
ffffffffc0201e46:	8082                	ret
        panic("pa2page called with invalid pa");
ffffffffc0201e48:	00005617          	auipc	a2,0x5
ffffffffc0201e4c:	92060613          	addi	a2,a2,-1760 # ffffffffc0206768 <default_pmm_manager+0x70>
ffffffffc0201e50:	06900593          	li	a1,105
ffffffffc0201e54:	00005517          	auipc	a0,0x5
ffffffffc0201e58:	90450513          	addi	a0,a0,-1788 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc0201e5c:	df2fe0ef          	jal	ra,ffffffffc020044e <__panic>
    return pa2page(PADDR(kva));
ffffffffc0201e60:	86a2                	mv	a3,s0
ffffffffc0201e62:	00005617          	auipc	a2,0x5
ffffffffc0201e66:	8ce60613          	addi	a2,a2,-1842 # ffffffffc0206730 <default_pmm_manager+0x38>
ffffffffc0201e6a:	07700593          	li	a1,119
ffffffffc0201e6e:	00005517          	auipc	a0,0x5
ffffffffc0201e72:	8ea50513          	addi	a0,a0,-1814 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc0201e76:	dd8fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201e7a <pa2page.part.0>:
pa2page(uintptr_t pa)
ffffffffc0201e7a:	1141                	addi	sp,sp,-16
        panic("pa2page called with invalid pa");
ffffffffc0201e7c:	00005617          	auipc	a2,0x5
ffffffffc0201e80:	8ec60613          	addi	a2,a2,-1812 # ffffffffc0206768 <default_pmm_manager+0x70>
ffffffffc0201e84:	06900593          	li	a1,105
ffffffffc0201e88:	00005517          	auipc	a0,0x5
ffffffffc0201e8c:	8d050513          	addi	a0,a0,-1840 # ffffffffc0206758 <default_pmm_manager+0x60>
pa2page(uintptr_t pa)
ffffffffc0201e90:	e406                	sd	ra,8(sp)
        panic("pa2page called with invalid pa");
ffffffffc0201e92:	dbcfe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201e96 <pte2page.part.0>:
pte2page(pte_t pte)
ffffffffc0201e96:	1141                	addi	sp,sp,-16
        panic("pte2page called with invalid pte");
ffffffffc0201e98:	00005617          	auipc	a2,0x5
ffffffffc0201e9c:	98860613          	addi	a2,a2,-1656 # ffffffffc0206820 <default_pmm_manager+0x128>
ffffffffc0201ea0:	07f00593          	li	a1,127
ffffffffc0201ea4:	00005517          	auipc	a0,0x5
ffffffffc0201ea8:	8b450513          	addi	a0,a0,-1868 # ffffffffc0206758 <default_pmm_manager+0x60>
pte2page(pte_t pte)
ffffffffc0201eac:	e406                	sd	ra,8(sp)
        panic("pte2page called with invalid pte");
ffffffffc0201eae:	da0fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201eb2 <alloc_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201eb2:	100027f3          	csrr	a5,sstatus
ffffffffc0201eb6:	8b89                	andi	a5,a5,2
ffffffffc0201eb8:	e799                	bnez	a5,ffffffffc0201ec6 <alloc_pages+0x14>
{
    struct Page *page = NULL;
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        page = pmm_manager->alloc_pages(n);
ffffffffc0201eba:	000af797          	auipc	a5,0xaf
ffffffffc0201ebe:	74e7b783          	ld	a5,1870(a5) # ffffffffc02b1608 <pmm_manager>
ffffffffc0201ec2:	6f9c                	ld	a5,24(a5)
ffffffffc0201ec4:	8782                	jr	a5
{
ffffffffc0201ec6:	1141                	addi	sp,sp,-16
ffffffffc0201ec8:	e406                	sd	ra,8(sp)
ffffffffc0201eca:	e022                	sd	s0,0(sp)
ffffffffc0201ecc:	842a                	mv	s0,a0
        intr_disable();
ffffffffc0201ece:	aa7fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201ed2:	000af797          	auipc	a5,0xaf
ffffffffc0201ed6:	7367b783          	ld	a5,1846(a5) # ffffffffc02b1608 <pmm_manager>
ffffffffc0201eda:	6f9c                	ld	a5,24(a5)
ffffffffc0201edc:	8522                	mv	a0,s0
ffffffffc0201ede:	9782                	jalr	a5
ffffffffc0201ee0:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201ee2:	a8dfe0ef          	jal	ra,ffffffffc020096e <intr_enable>
    }
    local_intr_restore(intr_flag);
    return page;
}
ffffffffc0201ee6:	60a2                	ld	ra,8(sp)
ffffffffc0201ee8:	8522                	mv	a0,s0
ffffffffc0201eea:	6402                	ld	s0,0(sp)
ffffffffc0201eec:	0141                	addi	sp,sp,16
ffffffffc0201eee:	8082                	ret

ffffffffc0201ef0 <free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201ef0:	100027f3          	csrr	a5,sstatus
ffffffffc0201ef4:	8b89                	andi	a5,a5,2
ffffffffc0201ef6:	e799                	bnez	a5,ffffffffc0201f04 <free_pages+0x14>
void free_pages(struct Page *base, size_t n)
{
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        pmm_manager->free_pages(base, n);
ffffffffc0201ef8:	000af797          	auipc	a5,0xaf
ffffffffc0201efc:	7107b783          	ld	a5,1808(a5) # ffffffffc02b1608 <pmm_manager>
ffffffffc0201f00:	739c                	ld	a5,32(a5)
ffffffffc0201f02:	8782                	jr	a5
{
ffffffffc0201f04:	1101                	addi	sp,sp,-32
ffffffffc0201f06:	ec06                	sd	ra,24(sp)
ffffffffc0201f08:	e822                	sd	s0,16(sp)
ffffffffc0201f0a:	e426                	sd	s1,8(sp)
ffffffffc0201f0c:	842a                	mv	s0,a0
ffffffffc0201f0e:	84ae                	mv	s1,a1
        intr_disable();
ffffffffc0201f10:	a65fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0201f14:	000af797          	auipc	a5,0xaf
ffffffffc0201f18:	6f47b783          	ld	a5,1780(a5) # ffffffffc02b1608 <pmm_manager>
ffffffffc0201f1c:	739c                	ld	a5,32(a5)
ffffffffc0201f1e:	85a6                	mv	a1,s1
ffffffffc0201f20:	8522                	mv	a0,s0
ffffffffc0201f22:	9782                	jalr	a5
    }
    local_intr_restore(intr_flag);
}
ffffffffc0201f24:	6442                	ld	s0,16(sp)
ffffffffc0201f26:	60e2                	ld	ra,24(sp)
ffffffffc0201f28:	64a2                	ld	s1,8(sp)
ffffffffc0201f2a:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0201f2c:	a43fe06f          	j	ffffffffc020096e <intr_enable>

ffffffffc0201f30 <nr_free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201f30:	100027f3          	csrr	a5,sstatus
ffffffffc0201f34:	8b89                	andi	a5,a5,2
ffffffffc0201f36:	e799                	bnez	a5,ffffffffc0201f44 <nr_free_pages+0x14>
{
    size_t ret;
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        ret = pmm_manager->nr_free_pages();
ffffffffc0201f38:	000af797          	auipc	a5,0xaf
ffffffffc0201f3c:	6d07b783          	ld	a5,1744(a5) # ffffffffc02b1608 <pmm_manager>
ffffffffc0201f40:	779c                	ld	a5,40(a5)
ffffffffc0201f42:	8782                	jr	a5
{
ffffffffc0201f44:	1141                	addi	sp,sp,-16
ffffffffc0201f46:	e406                	sd	ra,8(sp)
ffffffffc0201f48:	e022                	sd	s0,0(sp)
        intr_disable();
ffffffffc0201f4a:	a2bfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0201f4e:	000af797          	auipc	a5,0xaf
ffffffffc0201f52:	6ba7b783          	ld	a5,1722(a5) # ffffffffc02b1608 <pmm_manager>
ffffffffc0201f56:	779c                	ld	a5,40(a5)
ffffffffc0201f58:	9782                	jalr	a5
ffffffffc0201f5a:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201f5c:	a13fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
    }
    local_intr_restore(intr_flag);
    return ret;
}
ffffffffc0201f60:	60a2                	ld	ra,8(sp)
ffffffffc0201f62:	8522                	mv	a0,s0
ffffffffc0201f64:	6402                	ld	s0,0(sp)
ffffffffc0201f66:	0141                	addi	sp,sp,16
ffffffffc0201f68:	8082                	ret

ffffffffc0201f6a <get_pte>:
//  la:     the linear address need to map
//  create: a logical value to decide if alloc a page for PT
// return vaule: the kernel virtual address of this pte
pte_t *get_pte(pde_t *pgdir, uintptr_t la, bool create)
{
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201f6a:	01e5d793          	srli	a5,a1,0x1e
ffffffffc0201f6e:	1ff7f793          	andi	a5,a5,511
{
ffffffffc0201f72:	7139                	addi	sp,sp,-64
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201f74:	078e                	slli	a5,a5,0x3
{
ffffffffc0201f76:	f426                	sd	s1,40(sp)
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201f78:	00f504b3          	add	s1,a0,a5
    if (!(*pdep1 & PTE_V))
ffffffffc0201f7c:	6094                	ld	a3,0(s1)
{
ffffffffc0201f7e:	f04a                	sd	s2,32(sp)
ffffffffc0201f80:	ec4e                	sd	s3,24(sp)
ffffffffc0201f82:	e852                	sd	s4,16(sp)
ffffffffc0201f84:	fc06                	sd	ra,56(sp)
ffffffffc0201f86:	f822                	sd	s0,48(sp)
ffffffffc0201f88:	e456                	sd	s5,8(sp)
ffffffffc0201f8a:	e05a                	sd	s6,0(sp)
    if (!(*pdep1 & PTE_V))
ffffffffc0201f8c:	0016f793          	andi	a5,a3,1
{
ffffffffc0201f90:	892e                	mv	s2,a1
ffffffffc0201f92:	8a32                	mv	s4,a2
ffffffffc0201f94:	000af997          	auipc	s3,0xaf
ffffffffc0201f98:	66498993          	addi	s3,s3,1636 # ffffffffc02b15f8 <npage>
    if (!(*pdep1 & PTE_V))
ffffffffc0201f9c:	efbd                	bnez	a5,ffffffffc020201a <get_pte+0xb0>
    {
        struct Page *page;
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201f9e:	14060c63          	beqz	a2,ffffffffc02020f6 <get_pte+0x18c>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201fa2:	100027f3          	csrr	a5,sstatus
ffffffffc0201fa6:	8b89                	andi	a5,a5,2
ffffffffc0201fa8:	14079963          	bnez	a5,ffffffffc02020fa <get_pte+0x190>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201fac:	000af797          	auipc	a5,0xaf
ffffffffc0201fb0:	65c7b783          	ld	a5,1628(a5) # ffffffffc02b1608 <pmm_manager>
ffffffffc0201fb4:	6f9c                	ld	a5,24(a5)
ffffffffc0201fb6:	4505                	li	a0,1
ffffffffc0201fb8:	9782                	jalr	a5
ffffffffc0201fba:	842a                	mv	s0,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201fbc:	12040d63          	beqz	s0,ffffffffc02020f6 <get_pte+0x18c>
    return page - pages + nbase;
ffffffffc0201fc0:	000afb17          	auipc	s6,0xaf
ffffffffc0201fc4:	640b0b13          	addi	s6,s6,1600 # ffffffffc02b1600 <pages>
ffffffffc0201fc8:	000b3503          	ld	a0,0(s6)
ffffffffc0201fcc:	00080ab7          	lui	s5,0x80
        {
            return NULL;
        }
        set_page_ref(page, 1);
        uintptr_t pa = page2pa(page);
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0201fd0:	000af997          	auipc	s3,0xaf
ffffffffc0201fd4:	62898993          	addi	s3,s3,1576 # ffffffffc02b15f8 <npage>
ffffffffc0201fd8:	40a40533          	sub	a0,s0,a0
ffffffffc0201fdc:	8519                	srai	a0,a0,0x6
ffffffffc0201fde:	9556                	add	a0,a0,s5
ffffffffc0201fe0:	0009b703          	ld	a4,0(s3)
ffffffffc0201fe4:	00c51793          	slli	a5,a0,0xc
    page->ref = val;
ffffffffc0201fe8:	4685                	li	a3,1
ffffffffc0201fea:	c014                	sw	a3,0(s0)
ffffffffc0201fec:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0201fee:	0532                	slli	a0,a0,0xc
ffffffffc0201ff0:	16e7f763          	bgeu	a5,a4,ffffffffc020215e <get_pte+0x1f4>
ffffffffc0201ff4:	000af797          	auipc	a5,0xaf
ffffffffc0201ff8:	61c7b783          	ld	a5,1564(a5) # ffffffffc02b1610 <va_pa_offset>
ffffffffc0201ffc:	6605                	lui	a2,0x1
ffffffffc0201ffe:	4581                	li	a1,0
ffffffffc0202000:	953e                	add	a0,a0,a5
ffffffffc0202002:	0c5030ef          	jal	ra,ffffffffc02058c6 <memset>
    return page - pages + nbase;
ffffffffc0202006:	000b3683          	ld	a3,0(s6)
ffffffffc020200a:	40d406b3          	sub	a3,s0,a3
ffffffffc020200e:	8699                	srai	a3,a3,0x6
ffffffffc0202010:	96d6                	add	a3,a3,s5
}

// construct PTE from a page and permission bits
static inline pte_t pte_create(uintptr_t ppn, int type)
{
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0202012:	06aa                	slli	a3,a3,0xa
ffffffffc0202014:	0116e693          	ori	a3,a3,17
        *pdep1 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc0202018:	e094                	sd	a3,0(s1)
    }

    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc020201a:	77fd                	lui	a5,0xfffff
ffffffffc020201c:	068a                	slli	a3,a3,0x2
ffffffffc020201e:	0009b703          	ld	a4,0(s3)
ffffffffc0202022:	8efd                	and	a3,a3,a5
ffffffffc0202024:	00c6d793          	srli	a5,a3,0xc
ffffffffc0202028:	10e7ff63          	bgeu	a5,a4,ffffffffc0202146 <get_pte+0x1dc>
ffffffffc020202c:	000afa97          	auipc	s5,0xaf
ffffffffc0202030:	5e4a8a93          	addi	s5,s5,1508 # ffffffffc02b1610 <va_pa_offset>
ffffffffc0202034:	000ab403          	ld	s0,0(s5)
ffffffffc0202038:	01595793          	srli	a5,s2,0x15
ffffffffc020203c:	1ff7f793          	andi	a5,a5,511
ffffffffc0202040:	96a2                	add	a3,a3,s0
ffffffffc0202042:	00379413          	slli	s0,a5,0x3
ffffffffc0202046:	9436                	add	s0,s0,a3
    if (!(*pdep0 & PTE_V))
ffffffffc0202048:	6014                	ld	a3,0(s0)
ffffffffc020204a:	0016f793          	andi	a5,a3,1
ffffffffc020204e:	ebad                	bnez	a5,ffffffffc02020c0 <get_pte+0x156>
    {
        struct Page *page;
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0202050:	0a0a0363          	beqz	s4,ffffffffc02020f6 <get_pte+0x18c>
ffffffffc0202054:	100027f3          	csrr	a5,sstatus
ffffffffc0202058:	8b89                	andi	a5,a5,2
ffffffffc020205a:	efcd                	bnez	a5,ffffffffc0202114 <get_pte+0x1aa>
        page = pmm_manager->alloc_pages(n);
ffffffffc020205c:	000af797          	auipc	a5,0xaf
ffffffffc0202060:	5ac7b783          	ld	a5,1452(a5) # ffffffffc02b1608 <pmm_manager>
ffffffffc0202064:	6f9c                	ld	a5,24(a5)
ffffffffc0202066:	4505                	li	a0,1
ffffffffc0202068:	9782                	jalr	a5
ffffffffc020206a:	84aa                	mv	s1,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc020206c:	c4c9                	beqz	s1,ffffffffc02020f6 <get_pte+0x18c>
    return page - pages + nbase;
ffffffffc020206e:	000afb17          	auipc	s6,0xaf
ffffffffc0202072:	592b0b13          	addi	s6,s6,1426 # ffffffffc02b1600 <pages>
ffffffffc0202076:	000b3503          	ld	a0,0(s6)
ffffffffc020207a:	00080a37          	lui	s4,0x80
        {
            return NULL;
        }
        set_page_ref(page, 1);
        uintptr_t pa = page2pa(page);
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc020207e:	0009b703          	ld	a4,0(s3)
ffffffffc0202082:	40a48533          	sub	a0,s1,a0
ffffffffc0202086:	8519                	srai	a0,a0,0x6
ffffffffc0202088:	9552                	add	a0,a0,s4
ffffffffc020208a:	00c51793          	slli	a5,a0,0xc
    page->ref = val;
ffffffffc020208e:	4685                	li	a3,1
ffffffffc0202090:	c094                	sw	a3,0(s1)
ffffffffc0202092:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0202094:	0532                	slli	a0,a0,0xc
ffffffffc0202096:	0ee7f163          	bgeu	a5,a4,ffffffffc0202178 <get_pte+0x20e>
ffffffffc020209a:	000ab783          	ld	a5,0(s5)
ffffffffc020209e:	6605                	lui	a2,0x1
ffffffffc02020a0:	4581                	li	a1,0
ffffffffc02020a2:	953e                	add	a0,a0,a5
ffffffffc02020a4:	023030ef          	jal	ra,ffffffffc02058c6 <memset>
    return page - pages + nbase;
ffffffffc02020a8:	000b3683          	ld	a3,0(s6)
ffffffffc02020ac:	40d486b3          	sub	a3,s1,a3
ffffffffc02020b0:	8699                	srai	a3,a3,0x6
ffffffffc02020b2:	96d2                	add	a3,a3,s4
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc02020b4:	06aa                	slli	a3,a3,0xa
ffffffffc02020b6:	0116e693          	ori	a3,a3,17
        *pdep0 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc02020ba:	e014                	sd	a3,0(s0)
    }
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc02020bc:	0009b703          	ld	a4,0(s3)
ffffffffc02020c0:	068a                	slli	a3,a3,0x2
ffffffffc02020c2:	757d                	lui	a0,0xfffff
ffffffffc02020c4:	8ee9                	and	a3,a3,a0
ffffffffc02020c6:	00c6d793          	srli	a5,a3,0xc
ffffffffc02020ca:	06e7f263          	bgeu	a5,a4,ffffffffc020212e <get_pte+0x1c4>
ffffffffc02020ce:	000ab503          	ld	a0,0(s5)
ffffffffc02020d2:	00c95913          	srli	s2,s2,0xc
ffffffffc02020d6:	1ff97913          	andi	s2,s2,511
ffffffffc02020da:	96aa                	add	a3,a3,a0
ffffffffc02020dc:	00391513          	slli	a0,s2,0x3
ffffffffc02020e0:	9536                	add	a0,a0,a3
}
ffffffffc02020e2:	70e2                	ld	ra,56(sp)
ffffffffc02020e4:	7442                	ld	s0,48(sp)
ffffffffc02020e6:	74a2                	ld	s1,40(sp)
ffffffffc02020e8:	7902                	ld	s2,32(sp)
ffffffffc02020ea:	69e2                	ld	s3,24(sp)
ffffffffc02020ec:	6a42                	ld	s4,16(sp)
ffffffffc02020ee:	6aa2                	ld	s5,8(sp)
ffffffffc02020f0:	6b02                	ld	s6,0(sp)
ffffffffc02020f2:	6121                	addi	sp,sp,64
ffffffffc02020f4:	8082                	ret
            return NULL;
ffffffffc02020f6:	4501                	li	a0,0
ffffffffc02020f8:	b7ed                	j	ffffffffc02020e2 <get_pte+0x178>
        intr_disable();
ffffffffc02020fa:	87bfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc02020fe:	000af797          	auipc	a5,0xaf
ffffffffc0202102:	50a7b783          	ld	a5,1290(a5) # ffffffffc02b1608 <pmm_manager>
ffffffffc0202106:	6f9c                	ld	a5,24(a5)
ffffffffc0202108:	4505                	li	a0,1
ffffffffc020210a:	9782                	jalr	a5
ffffffffc020210c:	842a                	mv	s0,a0
        intr_enable();
ffffffffc020210e:	861fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202112:	b56d                	j	ffffffffc0201fbc <get_pte+0x52>
        intr_disable();
ffffffffc0202114:	861fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202118:	000af797          	auipc	a5,0xaf
ffffffffc020211c:	4f07b783          	ld	a5,1264(a5) # ffffffffc02b1608 <pmm_manager>
ffffffffc0202120:	6f9c                	ld	a5,24(a5)
ffffffffc0202122:	4505                	li	a0,1
ffffffffc0202124:	9782                	jalr	a5
ffffffffc0202126:	84aa                	mv	s1,a0
        intr_enable();
ffffffffc0202128:	847fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020212c:	b781                	j	ffffffffc020206c <get_pte+0x102>
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc020212e:	00004617          	auipc	a2,0x4
ffffffffc0202132:	65a60613          	addi	a2,a2,1626 # ffffffffc0206788 <default_pmm_manager+0x90>
ffffffffc0202136:	16300593          	li	a1,355
ffffffffc020213a:	00004517          	auipc	a0,0x4
ffffffffc020213e:	70e50513          	addi	a0,a0,1806 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0202142:	b0cfe0ef          	jal	ra,ffffffffc020044e <__panic>
    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc0202146:	00004617          	auipc	a2,0x4
ffffffffc020214a:	64260613          	addi	a2,a2,1602 # ffffffffc0206788 <default_pmm_manager+0x90>
ffffffffc020214e:	15600593          	li	a1,342
ffffffffc0202152:	00004517          	auipc	a0,0x4
ffffffffc0202156:	6f650513          	addi	a0,a0,1782 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc020215a:	af4fe0ef          	jal	ra,ffffffffc020044e <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc020215e:	86aa                	mv	a3,a0
ffffffffc0202160:	00004617          	auipc	a2,0x4
ffffffffc0202164:	62860613          	addi	a2,a2,1576 # ffffffffc0206788 <default_pmm_manager+0x90>
ffffffffc0202168:	15200593          	li	a1,338
ffffffffc020216c:	00004517          	auipc	a0,0x4
ffffffffc0202170:	6dc50513          	addi	a0,a0,1756 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0202174:	adafe0ef          	jal	ra,ffffffffc020044e <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0202178:	86aa                	mv	a3,a0
ffffffffc020217a:	00004617          	auipc	a2,0x4
ffffffffc020217e:	60e60613          	addi	a2,a2,1550 # ffffffffc0206788 <default_pmm_manager+0x90>
ffffffffc0202182:	16000593          	li	a1,352
ffffffffc0202186:	00004517          	auipc	a0,0x4
ffffffffc020218a:	6c250513          	addi	a0,a0,1730 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc020218e:	ac0fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0202192 <get_page>:

// get_page - get related Page struct for linear address la using PDT pgdir
struct Page *get_page(pde_t *pgdir, uintptr_t la, pte_t **ptep_store)
{
ffffffffc0202192:	1141                	addi	sp,sp,-16
ffffffffc0202194:	e022                	sd	s0,0(sp)
ffffffffc0202196:	8432                	mv	s0,a2
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0202198:	4601                	li	a2,0
{
ffffffffc020219a:	e406                	sd	ra,8(sp)
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc020219c:	dcfff0ef          	jal	ra,ffffffffc0201f6a <get_pte>
    if (ptep_store != NULL)
ffffffffc02021a0:	c011                	beqz	s0,ffffffffc02021a4 <get_page+0x12>
    {
        *ptep_store = ptep;
ffffffffc02021a2:	e008                	sd	a0,0(s0)
    }
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc02021a4:	c511                	beqz	a0,ffffffffc02021b0 <get_page+0x1e>
ffffffffc02021a6:	611c                	ld	a5,0(a0)
    {
        return pte2page(*ptep);
    }
    return NULL;
ffffffffc02021a8:	4501                	li	a0,0
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc02021aa:	0017f713          	andi	a4,a5,1
ffffffffc02021ae:	e709                	bnez	a4,ffffffffc02021b8 <get_page+0x26>
}
ffffffffc02021b0:	60a2                	ld	ra,8(sp)
ffffffffc02021b2:	6402                	ld	s0,0(sp)
ffffffffc02021b4:	0141                	addi	sp,sp,16
ffffffffc02021b6:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc02021b8:	078a                	slli	a5,a5,0x2
ffffffffc02021ba:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02021bc:	000af717          	auipc	a4,0xaf
ffffffffc02021c0:	43c73703          	ld	a4,1084(a4) # ffffffffc02b15f8 <npage>
ffffffffc02021c4:	00e7ff63          	bgeu	a5,a4,ffffffffc02021e2 <get_page+0x50>
ffffffffc02021c8:	60a2                	ld	ra,8(sp)
ffffffffc02021ca:	6402                	ld	s0,0(sp)
    return &pages[PPN(pa) - nbase];
ffffffffc02021cc:	fff80537          	lui	a0,0xfff80
ffffffffc02021d0:	97aa                	add	a5,a5,a0
ffffffffc02021d2:	079a                	slli	a5,a5,0x6
ffffffffc02021d4:	000af517          	auipc	a0,0xaf
ffffffffc02021d8:	42c53503          	ld	a0,1068(a0) # ffffffffc02b1600 <pages>
ffffffffc02021dc:	953e                	add	a0,a0,a5
ffffffffc02021de:	0141                	addi	sp,sp,16
ffffffffc02021e0:	8082                	ret
ffffffffc02021e2:	c99ff0ef          	jal	ra,ffffffffc0201e7a <pa2page.part.0>

ffffffffc02021e6 <unmap_range>:
        tlb_invalidate(pgdir, la);
    }
}

void unmap_range(pde_t *pgdir, uintptr_t start, uintptr_t end)
{
ffffffffc02021e6:	7159                	addi	sp,sp,-112
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02021e8:	00c5e7b3          	or	a5,a1,a2
{
ffffffffc02021ec:	f486                	sd	ra,104(sp)
ffffffffc02021ee:	f0a2                	sd	s0,96(sp)
ffffffffc02021f0:	eca6                	sd	s1,88(sp)
ffffffffc02021f2:	e8ca                	sd	s2,80(sp)
ffffffffc02021f4:	e4ce                	sd	s3,72(sp)
ffffffffc02021f6:	e0d2                	sd	s4,64(sp)
ffffffffc02021f8:	fc56                	sd	s5,56(sp)
ffffffffc02021fa:	f85a                	sd	s6,48(sp)
ffffffffc02021fc:	f45e                	sd	s7,40(sp)
ffffffffc02021fe:	f062                	sd	s8,32(sp)
ffffffffc0202200:	ec66                	sd	s9,24(sp)
ffffffffc0202202:	e86a                	sd	s10,16(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202204:	17d2                	slli	a5,a5,0x34
ffffffffc0202206:	e3ed                	bnez	a5,ffffffffc02022e8 <unmap_range+0x102>
    assert(USER_ACCESS(start, end));
ffffffffc0202208:	002007b7          	lui	a5,0x200
ffffffffc020220c:	842e                	mv	s0,a1
ffffffffc020220e:	0ef5ed63          	bltu	a1,a5,ffffffffc0202308 <unmap_range+0x122>
ffffffffc0202212:	8932                	mv	s2,a2
ffffffffc0202214:	0ec5fa63          	bgeu	a1,a2,ffffffffc0202308 <unmap_range+0x122>
ffffffffc0202218:	4785                	li	a5,1
ffffffffc020221a:	07fe                	slli	a5,a5,0x1f
ffffffffc020221c:	0ec7e663          	bltu	a5,a2,ffffffffc0202308 <unmap_range+0x122>
ffffffffc0202220:	89aa                	mv	s3,a0
        }
        if (*ptep != 0)
        {
            page_remove_pte(pgdir, start, ptep);
        }
        start += PGSIZE;
ffffffffc0202222:	6a05                	lui	s4,0x1
    if (PPN(pa) >= npage)
ffffffffc0202224:	000afc97          	auipc	s9,0xaf
ffffffffc0202228:	3d4c8c93          	addi	s9,s9,980 # ffffffffc02b15f8 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc020222c:	000afc17          	auipc	s8,0xaf
ffffffffc0202230:	3d4c0c13          	addi	s8,s8,980 # ffffffffc02b1600 <pages>
ffffffffc0202234:	fff80bb7          	lui	s7,0xfff80
        pmm_manager->free_pages(base, n);
ffffffffc0202238:	000afd17          	auipc	s10,0xaf
ffffffffc020223c:	3d0d0d13          	addi	s10,s10,976 # ffffffffc02b1608 <pmm_manager>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc0202240:	00200b37          	lui	s6,0x200
ffffffffc0202244:	ffe00ab7          	lui	s5,0xffe00
        pte_t *ptep = get_pte(pgdir, start, 0);
ffffffffc0202248:	4601                	li	a2,0
ffffffffc020224a:	85a2                	mv	a1,s0
ffffffffc020224c:	854e                	mv	a0,s3
ffffffffc020224e:	d1dff0ef          	jal	ra,ffffffffc0201f6a <get_pte>
ffffffffc0202252:	84aa                	mv	s1,a0
        if (ptep == NULL)
ffffffffc0202254:	cd29                	beqz	a0,ffffffffc02022ae <unmap_range+0xc8>
        if (*ptep != 0)
ffffffffc0202256:	611c                	ld	a5,0(a0)
ffffffffc0202258:	e395                	bnez	a5,ffffffffc020227c <unmap_range+0x96>
        start += PGSIZE;
ffffffffc020225a:	9452                	add	s0,s0,s4
    } while (start != 0 && start < end);
ffffffffc020225c:	ff2466e3          	bltu	s0,s2,ffffffffc0202248 <unmap_range+0x62>
}
ffffffffc0202260:	70a6                	ld	ra,104(sp)
ffffffffc0202262:	7406                	ld	s0,96(sp)
ffffffffc0202264:	64e6                	ld	s1,88(sp)
ffffffffc0202266:	6946                	ld	s2,80(sp)
ffffffffc0202268:	69a6                	ld	s3,72(sp)
ffffffffc020226a:	6a06                	ld	s4,64(sp)
ffffffffc020226c:	7ae2                	ld	s5,56(sp)
ffffffffc020226e:	7b42                	ld	s6,48(sp)
ffffffffc0202270:	7ba2                	ld	s7,40(sp)
ffffffffc0202272:	7c02                	ld	s8,32(sp)
ffffffffc0202274:	6ce2                	ld	s9,24(sp)
ffffffffc0202276:	6d42                	ld	s10,16(sp)
ffffffffc0202278:	6165                	addi	sp,sp,112
ffffffffc020227a:	8082                	ret
    if (*ptep & PTE_V)
ffffffffc020227c:	0017f713          	andi	a4,a5,1
ffffffffc0202280:	df69                	beqz	a4,ffffffffc020225a <unmap_range+0x74>
    if (PPN(pa) >= npage)
ffffffffc0202282:	000cb703          	ld	a4,0(s9)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202286:	078a                	slli	a5,a5,0x2
ffffffffc0202288:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020228a:	08e7ff63          	bgeu	a5,a4,ffffffffc0202328 <unmap_range+0x142>
    return &pages[PPN(pa) - nbase];
ffffffffc020228e:	000c3503          	ld	a0,0(s8)
ffffffffc0202292:	97de                	add	a5,a5,s7
ffffffffc0202294:	079a                	slli	a5,a5,0x6
ffffffffc0202296:	953e                	add	a0,a0,a5
    page->ref -= 1;
ffffffffc0202298:	411c                	lw	a5,0(a0)
ffffffffc020229a:	fff7871b          	addiw	a4,a5,-1
ffffffffc020229e:	c118                	sw	a4,0(a0)
        if (page_ref(page) == 0)
ffffffffc02022a0:	cf11                	beqz	a4,ffffffffc02022bc <unmap_range+0xd6>
        *ptep = 0;
ffffffffc02022a2:	0004b023          	sd	zero,0(s1)

// invalidate a TLB entry, but only if the page tables being
// edited are the ones currently in use by the processor.
void tlb_invalidate(pde_t *pgdir, uintptr_t la)
{
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc02022a6:	12040073          	sfence.vma	s0
        start += PGSIZE;
ffffffffc02022aa:	9452                	add	s0,s0,s4
    } while (start != 0 && start < end);
ffffffffc02022ac:	bf45                	j	ffffffffc020225c <unmap_range+0x76>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc02022ae:	945a                	add	s0,s0,s6
ffffffffc02022b0:	01547433          	and	s0,s0,s5
    } while (start != 0 && start < end);
ffffffffc02022b4:	d455                	beqz	s0,ffffffffc0202260 <unmap_range+0x7a>
ffffffffc02022b6:	f92469e3          	bltu	s0,s2,ffffffffc0202248 <unmap_range+0x62>
ffffffffc02022ba:	b75d                	j	ffffffffc0202260 <unmap_range+0x7a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02022bc:	100027f3          	csrr	a5,sstatus
ffffffffc02022c0:	8b89                	andi	a5,a5,2
ffffffffc02022c2:	e799                	bnez	a5,ffffffffc02022d0 <unmap_range+0xea>
        pmm_manager->free_pages(base, n);
ffffffffc02022c4:	000d3783          	ld	a5,0(s10)
ffffffffc02022c8:	4585                	li	a1,1
ffffffffc02022ca:	739c                	ld	a5,32(a5)
ffffffffc02022cc:	9782                	jalr	a5
    if (flag)
ffffffffc02022ce:	bfd1                	j	ffffffffc02022a2 <unmap_range+0xbc>
ffffffffc02022d0:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc02022d2:	ea2fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc02022d6:	000d3783          	ld	a5,0(s10)
ffffffffc02022da:	6522                	ld	a0,8(sp)
ffffffffc02022dc:	4585                	li	a1,1
ffffffffc02022de:	739c                	ld	a5,32(a5)
ffffffffc02022e0:	9782                	jalr	a5
        intr_enable();
ffffffffc02022e2:	e8cfe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02022e6:	bf75                	j	ffffffffc02022a2 <unmap_range+0xbc>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02022e8:	00004697          	auipc	a3,0x4
ffffffffc02022ec:	57068693          	addi	a3,a3,1392 # ffffffffc0206858 <default_pmm_manager+0x160>
ffffffffc02022f0:	00004617          	auipc	a2,0x4
ffffffffc02022f4:	05860613          	addi	a2,a2,88 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02022f8:	18900593          	li	a1,393
ffffffffc02022fc:	00004517          	auipc	a0,0x4
ffffffffc0202300:	54c50513          	addi	a0,a0,1356 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0202304:	94afe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(USER_ACCESS(start, end));
ffffffffc0202308:	00004697          	auipc	a3,0x4
ffffffffc020230c:	58068693          	addi	a3,a3,1408 # ffffffffc0206888 <default_pmm_manager+0x190>
ffffffffc0202310:	00004617          	auipc	a2,0x4
ffffffffc0202314:	03860613          	addi	a2,a2,56 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0202318:	18a00593          	li	a1,394
ffffffffc020231c:	00004517          	auipc	a0,0x4
ffffffffc0202320:	52c50513          	addi	a0,a0,1324 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0202324:	92afe0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0202328:	b53ff0ef          	jal	ra,ffffffffc0201e7a <pa2page.part.0>

ffffffffc020232c <exit_range>:
{
ffffffffc020232c:	7175                	addi	sp,sp,-144
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc020232e:	00c5e7b3          	or	a5,a1,a2
{
ffffffffc0202332:	e506                	sd	ra,136(sp)
ffffffffc0202334:	e122                	sd	s0,128(sp)
ffffffffc0202336:	fca6                	sd	s1,120(sp)
ffffffffc0202338:	f8ca                	sd	s2,112(sp)
ffffffffc020233a:	f4ce                	sd	s3,104(sp)
ffffffffc020233c:	f0d2                	sd	s4,96(sp)
ffffffffc020233e:	ecd6                	sd	s5,88(sp)
ffffffffc0202340:	e8da                	sd	s6,80(sp)
ffffffffc0202342:	e4de                	sd	s7,72(sp)
ffffffffc0202344:	e0e2                	sd	s8,64(sp)
ffffffffc0202346:	fc66                	sd	s9,56(sp)
ffffffffc0202348:	f86a                	sd	s10,48(sp)
ffffffffc020234a:	f46e                	sd	s11,40(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc020234c:	17d2                	slli	a5,a5,0x34
ffffffffc020234e:	1e079d63          	bnez	a5,ffffffffc0202548 <exit_range+0x21c>
    assert(USER_ACCESS(start, end));
ffffffffc0202352:	002007b7          	lui	a5,0x200
ffffffffc0202356:	22f5e763          	bltu	a1,a5,ffffffffc0202584 <exit_range+0x258>
ffffffffc020235a:	8ab2                	mv	s5,a2
ffffffffc020235c:	22c5f463          	bgeu	a1,a2,ffffffffc0202584 <exit_range+0x258>
ffffffffc0202360:	4785                	li	a5,1
ffffffffc0202362:	07fe                	slli	a5,a5,0x1f
ffffffffc0202364:	22c7e063          	bltu	a5,a2,ffffffffc0202584 <exit_range+0x258>
    d1start = ROUNDDOWN(start, PDSIZE);
ffffffffc0202368:	c0000a37          	lui	s4,0xc0000
    d0start = ROUNDDOWN(start, PTSIZE);
ffffffffc020236c:	ffe00437          	lui	s0,0xffe00
    return KADDR(page2pa(page));
ffffffffc0202370:	5bfd                	li	s7,-1
ffffffffc0202372:	8b2a                	mv	s6,a0
    d1start = ROUNDDOWN(start, PDSIZE);
ffffffffc0202374:	0145fa33          	and	s4,a1,s4
    d0start = ROUNDDOWN(start, PTSIZE);
ffffffffc0202378:	8c6d                	and	s0,s0,a1
    if (PPN(pa) >= npage)
ffffffffc020237a:	000afc17          	auipc	s8,0xaf
ffffffffc020237e:	27ec0c13          	addi	s8,s8,638 # ffffffffc02b15f8 <npage>
    return KADDR(page2pa(page));
ffffffffc0202382:	00cbdb93          	srli	s7,s7,0xc
    return &pages[PPN(pa) - nbase];
ffffffffc0202386:	000afd17          	auipc	s10,0xaf
ffffffffc020238a:	27ad0d13          	addi	s10,s10,634 # ffffffffc02b1600 <pages>
        pmm_manager->free_pages(base, n);
ffffffffc020238e:	000afc97          	auipc	s9,0xaf
ffffffffc0202392:	27ac8c93          	addi	s9,s9,634 # ffffffffc02b1608 <pmm_manager>
ffffffffc0202396:	a809                	j	ffffffffc02023a8 <exit_range+0x7c>
        d1start += PDSIZE;
ffffffffc0202398:	40000437          	lui	s0,0x40000
ffffffffc020239c:	9452                	add	s0,s0,s4
    } while (d1start != 0 && d1start < end);
ffffffffc020239e:	12040e63          	beqz	s0,ffffffffc02024da <exit_range+0x1ae>
ffffffffc02023a2:	13547c63          	bgeu	s0,s5,ffffffffc02024da <exit_range+0x1ae>
ffffffffc02023a6:	8a22                	mv	s4,s0
        pde1 = pgdir[PDX1(d1start)];
ffffffffc02023a8:	01ea5993          	srli	s3,s4,0x1e
ffffffffc02023ac:	1ff9f993          	andi	s3,s3,511
ffffffffc02023b0:	098e                	slli	s3,s3,0x3
ffffffffc02023b2:	99da                	add	s3,s3,s6
ffffffffc02023b4:	0009bd83          	ld	s11,0(s3)
        if (pde1 & PTE_V)
ffffffffc02023b8:	001df793          	andi	a5,s11,1
ffffffffc02023bc:	dff1                	beqz	a5,ffffffffc0202398 <exit_range+0x6c>
    if (PPN(pa) >= npage)
ffffffffc02023be:	000c3783          	ld	a5,0(s8)
    return pa2page(PDE_ADDR(pde));
ffffffffc02023c2:	0d8a                	slli	s11,s11,0x2
ffffffffc02023c4:	00cddd93          	srli	s11,s11,0xc
    if (PPN(pa) >= npage)
ffffffffc02023c8:	1afdfc63          	bgeu	s11,a5,ffffffffc0202580 <exit_range+0x254>
    return &pages[PPN(pa) - nbase];
ffffffffc02023cc:	fff80737          	lui	a4,0xfff80
ffffffffc02023d0:	976e                	add	a4,a4,s11
    return page - pages + nbase;
ffffffffc02023d2:	000806b7          	lui	a3,0x80
ffffffffc02023d6:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc02023d8:	0176f633          	and	a2,a3,s7
    return &pages[PPN(pa) - nbase];
ffffffffc02023dc:	071a                	slli	a4,a4,0x6
    return page2ppn(page) << PGSHIFT;
ffffffffc02023de:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02023e0:	18f67463          	bgeu	a2,a5,ffffffffc0202568 <exit_range+0x23c>
ffffffffc02023e4:	000af817          	auipc	a6,0xaf
ffffffffc02023e8:	22c80813          	addi	a6,a6,556 # ffffffffc02b1610 <va_pa_offset>
ffffffffc02023ec:	00083483          	ld	s1,0(a6)
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc02023f0:	40000637          	lui	a2,0x40000
    return &pages[PPN(pa) - nbase];
ffffffffc02023f4:	fff808b7          	lui	a7,0xfff80
    return KADDR(page2pa(page));
ffffffffc02023f8:	94b6                	add	s1,s1,a3
    return page - pages + nbase;
ffffffffc02023fa:	00080337          	lui	t1,0x80
ffffffffc02023fe:	9652                	add	a2,a2,s4
ffffffffc0202400:	a809                	j	ffffffffc0202412 <exit_range+0xe6>
                d0start += PTSIZE;
ffffffffc0202402:	002007b7          	lui	a5,0x200
ffffffffc0202406:	943e                	add	s0,s0,a5
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc0202408:	c849                	beqz	s0,ffffffffc020249a <exit_range+0x16e>
ffffffffc020240a:	08c47863          	bgeu	s0,a2,ffffffffc020249a <exit_range+0x16e>
ffffffffc020240e:	09547663          	bgeu	s0,s5,ffffffffc020249a <exit_range+0x16e>
                pde0 = pd0[PDX0(d0start)];
ffffffffc0202412:	01545913          	srli	s2,s0,0x15
ffffffffc0202416:	1ff97913          	andi	s2,s2,511
ffffffffc020241a:	090e                	slli	s2,s2,0x3
ffffffffc020241c:	9926                	add	s2,s2,s1
ffffffffc020241e:	00093783          	ld	a5,0(s2)
                if (pde0 & PTE_V)
ffffffffc0202422:	0017f693          	andi	a3,a5,1
ffffffffc0202426:	def1                	beqz	a3,ffffffffc0202402 <exit_range+0xd6>
    if (PPN(pa) >= npage)
ffffffffc0202428:	000c3583          	ld	a1,0(s8)
    return pa2page(PDE_ADDR(pde));
ffffffffc020242c:	078a                	slli	a5,a5,0x2
ffffffffc020242e:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202430:	14b7f863          	bgeu	a5,a1,ffffffffc0202580 <exit_range+0x254>
    return &pages[PPN(pa) - nbase];
ffffffffc0202434:	97c6                	add	a5,a5,a7
    return page - pages + nbase;
ffffffffc0202436:	006786b3          	add	a3,a5,t1
    return KADDR(page2pa(page));
ffffffffc020243a:	0176fe33          	and	t3,a3,s7
    return &pages[PPN(pa) - nbase];
ffffffffc020243e:	00679513          	slli	a0,a5,0x6
    return page2ppn(page) << PGSHIFT;
ffffffffc0202442:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202444:	12be7263          	bgeu	t3,a1,ffffffffc0202568 <exit_range+0x23c>
ffffffffc0202448:	00083783          	ld	a5,0(a6)
ffffffffc020244c:	6585                	lui	a1,0x1
ffffffffc020244e:	96be                	add	a3,a3,a5
                    for (int i = 0; i < NPTEENTRY; i++)
ffffffffc0202450:	95b6                	add	a1,a1,a3
                        if (pt[i] & PTE_V)
ffffffffc0202452:	629c                	ld	a5,0(a3)
ffffffffc0202454:	8b85                	andi	a5,a5,1
ffffffffc0202456:	f7d5                	bnez	a5,ffffffffc0202402 <exit_range+0xd6>
                    for (int i = 0; i < NPTEENTRY; i++)
ffffffffc0202458:	06a1                	addi	a3,a3,8
ffffffffc020245a:	fed59ce3          	bne	a1,a3,ffffffffc0202452 <exit_range+0x126>
    return &pages[PPN(pa) - nbase];
ffffffffc020245e:	000d3783          	ld	a5,0(s10)
ffffffffc0202462:	953e                	add	a0,a0,a5
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202464:	100027f3          	csrr	a5,sstatus
ffffffffc0202468:	8b89                	andi	a5,a5,2
ffffffffc020246a:	e7d9                	bnez	a5,ffffffffc02024f8 <exit_range+0x1cc>
        pmm_manager->free_pages(base, n);
ffffffffc020246c:	000cb783          	ld	a5,0(s9)
ffffffffc0202470:	4585                	li	a1,1
ffffffffc0202472:	e832                	sd	a2,16(sp)
ffffffffc0202474:	739c                	ld	a5,32(a5)
ffffffffc0202476:	e43a                	sd	a4,8(sp)
ffffffffc0202478:	9782                	jalr	a5
    if (flag)
ffffffffc020247a:	6722                	ld	a4,8(sp)
ffffffffc020247c:	6642                	ld	a2,16(sp)
                        pd0[PDX0(d0start)] = 0;
ffffffffc020247e:	000af817          	auipc	a6,0xaf
ffffffffc0202482:	19280813          	addi	a6,a6,402 # ffffffffc02b1610 <va_pa_offset>
ffffffffc0202486:	fff808b7          	lui	a7,0xfff80
ffffffffc020248a:	00080337          	lui	t1,0x80
ffffffffc020248e:	00093023          	sd	zero,0(s2)
                d0start += PTSIZE;
ffffffffc0202492:	002007b7          	lui	a5,0x200
ffffffffc0202496:	943e                	add	s0,s0,a5
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc0202498:	f82d                	bnez	s0,ffffffffc020240a <exit_range+0xde>
ffffffffc020249a:	6685                	lui	a3,0x1
ffffffffc020249c:	96a6                	add	a3,a3,s1
                if (pd0[i] & PTE_V)
ffffffffc020249e:	609c                	ld	a5,0(s1)
ffffffffc02024a0:	8b85                	andi	a5,a5,1
ffffffffc02024a2:	ee079be3          	bnez	a5,ffffffffc0202398 <exit_range+0x6c>
            for (int i = 0; i < NPDEENTRY; i++)
ffffffffc02024a6:	04a1                	addi	s1,s1,8
ffffffffc02024a8:	fe969be3          	bne	a3,s1,ffffffffc020249e <exit_range+0x172>
    if (PPN(pa) >= npage)
ffffffffc02024ac:	000c3783          	ld	a5,0(s8)
ffffffffc02024b0:	0cfdf863          	bgeu	s11,a5,ffffffffc0202580 <exit_range+0x254>
    return &pages[PPN(pa) - nbase];
ffffffffc02024b4:	000d3503          	ld	a0,0(s10)
ffffffffc02024b8:	953a                	add	a0,a0,a4
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02024ba:	100027f3          	csrr	a5,sstatus
ffffffffc02024be:	8b89                	andi	a5,a5,2
ffffffffc02024c0:	e7b5                	bnez	a5,ffffffffc020252c <exit_range+0x200>
        pmm_manager->free_pages(base, n);
ffffffffc02024c2:	000cb783          	ld	a5,0(s9)
ffffffffc02024c6:	4585                	li	a1,1
ffffffffc02024c8:	739c                	ld	a5,32(a5)
ffffffffc02024ca:	9782                	jalr	a5
                pgdir[PDX1(d1start)] = 0;
ffffffffc02024cc:	0009b023          	sd	zero,0(s3)
        d1start += PDSIZE;
ffffffffc02024d0:	40000437          	lui	s0,0x40000
ffffffffc02024d4:	9452                	add	s0,s0,s4
    } while (d1start != 0 && d1start < end);
ffffffffc02024d6:	ec0416e3          	bnez	s0,ffffffffc02023a2 <exit_range+0x76>
}
ffffffffc02024da:	60aa                	ld	ra,136(sp)
ffffffffc02024dc:	640a                	ld	s0,128(sp)
ffffffffc02024de:	74e6                	ld	s1,120(sp)
ffffffffc02024e0:	7946                	ld	s2,112(sp)
ffffffffc02024e2:	79a6                	ld	s3,104(sp)
ffffffffc02024e4:	7a06                	ld	s4,96(sp)
ffffffffc02024e6:	6ae6                	ld	s5,88(sp)
ffffffffc02024e8:	6b46                	ld	s6,80(sp)
ffffffffc02024ea:	6ba6                	ld	s7,72(sp)
ffffffffc02024ec:	6c06                	ld	s8,64(sp)
ffffffffc02024ee:	7ce2                	ld	s9,56(sp)
ffffffffc02024f0:	7d42                	ld	s10,48(sp)
ffffffffc02024f2:	7da2                	ld	s11,40(sp)
ffffffffc02024f4:	6149                	addi	sp,sp,144
ffffffffc02024f6:	8082                	ret
ffffffffc02024f8:	ec32                	sd	a2,24(sp)
ffffffffc02024fa:	e43a                	sd	a4,8(sp)
        intr_disable();
ffffffffc02024fc:	e82a                	sd	a0,16(sp)
ffffffffc02024fe:	c76fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202502:	000cb783          	ld	a5,0(s9)
ffffffffc0202506:	6542                	ld	a0,16(sp)
ffffffffc0202508:	4585                	li	a1,1
ffffffffc020250a:	739c                	ld	a5,32(a5)
ffffffffc020250c:	9782                	jalr	a5
        intr_enable();
ffffffffc020250e:	c60fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202512:	6662                	ld	a2,24(sp)
ffffffffc0202514:	6722                	ld	a4,8(sp)
ffffffffc0202516:	00080337          	lui	t1,0x80
ffffffffc020251a:	fff808b7          	lui	a7,0xfff80
ffffffffc020251e:	000af817          	auipc	a6,0xaf
ffffffffc0202522:	0f280813          	addi	a6,a6,242 # ffffffffc02b1610 <va_pa_offset>
                        pd0[PDX0(d0start)] = 0;
ffffffffc0202526:	00093023          	sd	zero,0(s2)
ffffffffc020252a:	b7a5                	j	ffffffffc0202492 <exit_range+0x166>
ffffffffc020252c:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc020252e:	c46fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202532:	000cb783          	ld	a5,0(s9)
ffffffffc0202536:	6522                	ld	a0,8(sp)
ffffffffc0202538:	4585                	li	a1,1
ffffffffc020253a:	739c                	ld	a5,32(a5)
ffffffffc020253c:	9782                	jalr	a5
        intr_enable();
ffffffffc020253e:	c30fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
                pgdir[PDX1(d1start)] = 0;
ffffffffc0202542:	0009b023          	sd	zero,0(s3)
ffffffffc0202546:	b769                	j	ffffffffc02024d0 <exit_range+0x1a4>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202548:	00004697          	auipc	a3,0x4
ffffffffc020254c:	31068693          	addi	a3,a3,784 # ffffffffc0206858 <default_pmm_manager+0x160>
ffffffffc0202550:	00004617          	auipc	a2,0x4
ffffffffc0202554:	df860613          	addi	a2,a2,-520 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0202558:	19e00593          	li	a1,414
ffffffffc020255c:	00004517          	auipc	a0,0x4
ffffffffc0202560:	2ec50513          	addi	a0,a0,748 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0202564:	eebfd0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc0202568:	00004617          	auipc	a2,0x4
ffffffffc020256c:	22060613          	addi	a2,a2,544 # ffffffffc0206788 <default_pmm_manager+0x90>
ffffffffc0202570:	07100593          	li	a1,113
ffffffffc0202574:	00004517          	auipc	a0,0x4
ffffffffc0202578:	1e450513          	addi	a0,a0,484 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc020257c:	ed3fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0202580:	8fbff0ef          	jal	ra,ffffffffc0201e7a <pa2page.part.0>
    assert(USER_ACCESS(start, end));
ffffffffc0202584:	00004697          	auipc	a3,0x4
ffffffffc0202588:	30468693          	addi	a3,a3,772 # ffffffffc0206888 <default_pmm_manager+0x190>
ffffffffc020258c:	00004617          	auipc	a2,0x4
ffffffffc0202590:	dbc60613          	addi	a2,a2,-580 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0202594:	19f00593          	li	a1,415
ffffffffc0202598:	00004517          	auipc	a0,0x4
ffffffffc020259c:	2b050513          	addi	a0,a0,688 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02025a0:	eaffd0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02025a4 <page_remove>:
{
ffffffffc02025a4:	1101                	addi	sp,sp,-32
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02025a6:	4601                	li	a2,0
{
ffffffffc02025a8:	e822                	sd	s0,16(sp)
ffffffffc02025aa:	ec06                	sd	ra,24(sp)
ffffffffc02025ac:	e426                	sd	s1,8(sp)
ffffffffc02025ae:	842e                	mv	s0,a1
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02025b0:	9bbff0ef          	jal	ra,ffffffffc0201f6a <get_pte>
    if (ptep != NULL && (*ptep & PTE_V))
ffffffffc02025b4:	c509                	beqz	a0,ffffffffc02025be <page_remove+0x1a>
ffffffffc02025b6:	611c                	ld	a5,0(a0)
ffffffffc02025b8:	0017f713          	andi	a4,a5,1
ffffffffc02025bc:	e711                	bnez	a4,ffffffffc02025c8 <page_remove+0x24>
}
ffffffffc02025be:	60e2                	ld	ra,24(sp)
ffffffffc02025c0:	6442                	ld	s0,16(sp)
ffffffffc02025c2:	64a2                	ld	s1,8(sp)
ffffffffc02025c4:	6105                	addi	sp,sp,32
ffffffffc02025c6:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc02025c8:	078a                	slli	a5,a5,0x2
ffffffffc02025ca:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02025cc:	000af717          	auipc	a4,0xaf
ffffffffc02025d0:	02c73703          	ld	a4,44(a4) # ffffffffc02b15f8 <npage>
ffffffffc02025d4:	06e7f463          	bgeu	a5,a4,ffffffffc020263c <page_remove+0x98>
    return &pages[PPN(pa) - nbase];
ffffffffc02025d8:	fff80737          	lui	a4,0xfff80
ffffffffc02025dc:	97ba                	add	a5,a5,a4
ffffffffc02025de:	000af497          	auipc	s1,0xaf
ffffffffc02025e2:	0224b483          	ld	s1,34(s1) # ffffffffc02b1600 <pages>
ffffffffc02025e6:	079a                	slli	a5,a5,0x6
ffffffffc02025e8:	94be                	add	s1,s1,a5
        *ptep = 0;
ffffffffc02025ea:	00053023          	sd	zero,0(a0)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc02025ee:	12040073          	sfence.vma	s0
    page->ref -= 1;
ffffffffc02025f2:	409c                	lw	a5,0(s1)
ffffffffc02025f4:	fff7871b          	addiw	a4,a5,-1
ffffffffc02025f8:	c098                	sw	a4,0(s1)
        if (page_ref_dec(page) == 0)
ffffffffc02025fa:	f371                	bnez	a4,ffffffffc02025be <page_remove+0x1a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02025fc:	100027f3          	csrr	a5,sstatus
ffffffffc0202600:	8b89                	andi	a5,a5,2
ffffffffc0202602:	ef89                	bnez	a5,ffffffffc020261c <page_remove+0x78>
}
ffffffffc0202604:	6442                	ld	s0,16(sp)
        pmm_manager->free_pages(base, n);
ffffffffc0202606:	000af797          	auipc	a5,0xaf
ffffffffc020260a:	0027b783          	ld	a5,2(a5) # ffffffffc02b1608 <pmm_manager>
}
ffffffffc020260e:	60e2                	ld	ra,24(sp)
        pmm_manager->free_pages(base, n);
ffffffffc0202610:	739c                	ld	a5,32(a5)
ffffffffc0202612:	8526                	mv	a0,s1
}
ffffffffc0202614:	64a2                	ld	s1,8(sp)
        pmm_manager->free_pages(base, n);
ffffffffc0202616:	4585                	li	a1,1
}
ffffffffc0202618:	6105                	addi	sp,sp,32
        pmm_manager->free_pages(base, n);
ffffffffc020261a:	8782                	jr	a5
        intr_disable();
ffffffffc020261c:	b58fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202620:	000af797          	auipc	a5,0xaf
ffffffffc0202624:	fe87b783          	ld	a5,-24(a5) # ffffffffc02b1608 <pmm_manager>
ffffffffc0202628:	739c                	ld	a5,32(a5)
ffffffffc020262a:	8526                	mv	a0,s1
ffffffffc020262c:	4585                	li	a1,1
ffffffffc020262e:	9782                	jalr	a5
}
ffffffffc0202630:	6442                	ld	s0,16(sp)
ffffffffc0202632:	60e2                	ld	ra,24(sp)
ffffffffc0202634:	64a2                	ld	s1,8(sp)
ffffffffc0202636:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0202638:	b36fe06f          	j	ffffffffc020096e <intr_enable>
ffffffffc020263c:	83fff0ef          	jal	ra,ffffffffc0201e7a <pa2page.part.0>

ffffffffc0202640 <page_insert>:
{
ffffffffc0202640:	7139                	addi	sp,sp,-64
ffffffffc0202642:	f426                	sd	s1,40(sp)
    bool had_pgdir_entry = (pgdir[PDX1(la)] & PTE_V) != 0;
ffffffffc0202644:	01e65493          	srli	s1,a2,0x1e
ffffffffc0202648:	1ff4f493          	andi	s1,s1,511
{
ffffffffc020264c:	ec4e                	sd	s3,24(sp)
    bool had_pgdir_entry = (pgdir[PDX1(la)] & PTE_V) != 0;
ffffffffc020264e:	048e                	slli	s1,s1,0x3
{
ffffffffc0202650:	89b2                	mv	s3,a2
ffffffffc0202652:	f822                	sd	s0,48(sp)
    bool had_pgdir_entry = (pgdir[PDX1(la)] & PTE_V) != 0;
ffffffffc0202654:	94aa                	add	s1,s1,a0
{
ffffffffc0202656:	842e                	mv	s0,a1
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc0202658:	4605                	li	a2,1
ffffffffc020265a:	85ce                	mv	a1,s3
{
ffffffffc020265c:	f04a                	sd	s2,32(sp)
ffffffffc020265e:	e456                	sd	s5,8(sp)
ffffffffc0202660:	e05a                	sd	s6,0(sp)
ffffffffc0202662:	fc06                	sd	ra,56(sp)
ffffffffc0202664:	e852                	sd	s4,16(sp)
    bool had_pgdir_entry = (pgdir[PDX1(la)] & PTE_V) != 0;
ffffffffc0202666:	0004bb03          	ld	s6,0(s1)
{
ffffffffc020266a:	8aaa                	mv	s5,a0
ffffffffc020266c:	8936                	mv	s2,a3
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc020266e:	8fdff0ef          	jal	ra,ffffffffc0201f6a <get_pte>
    if (ptep == NULL)
ffffffffc0202672:	c159                	beqz	a0,ffffffffc02026f8 <page_insert+0xb8>
    page->ref += 1;
ffffffffc0202674:	4014                	lw	a3,0(s0)
    if (*ptep & PTE_V)
ffffffffc0202676:	611c                	ld	a5,0(a0)
ffffffffc0202678:	8a2a                	mv	s4,a0
ffffffffc020267a:	0016871b          	addiw	a4,a3,1
ffffffffc020267e:	c018                	sw	a4,0(s0)
ffffffffc0202680:	0017f713          	andi	a4,a5,1
ffffffffc0202684:	ef15                	bnez	a4,ffffffffc02026c0 <page_insert+0x80>
    return page - pages + nbase;
ffffffffc0202686:	000af717          	auipc	a4,0xaf
ffffffffc020268a:	f7a73703          	ld	a4,-134(a4) # ffffffffc02b1600 <pages>
ffffffffc020268e:	8c19                	sub	s0,s0,a4
ffffffffc0202690:	000807b7          	lui	a5,0x80
ffffffffc0202694:	8419                	srai	s0,s0,0x6
ffffffffc0202696:	943e                	add	s0,s0,a5
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0202698:	042a                	slli	s0,s0,0xa
ffffffffc020269a:	00896933          	or	s2,s2,s0
ffffffffc020269e:	00196913          	ori	s2,s2,1
    *ptep = pte_create(page2ppn(page), perm | PTE_V);
ffffffffc02026a2:	012a3023          	sd	s2,0(s4) # ffffffffc0000000 <_binary_obj___user_exit_out_size+0xffffffffbfff4770>
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc02026a6:	12098073          	sfence.vma	s3
    return 0;
ffffffffc02026aa:	4501                	li	a0,0
}
ffffffffc02026ac:	70e2                	ld	ra,56(sp)
ffffffffc02026ae:	7442                	ld	s0,48(sp)
ffffffffc02026b0:	74a2                	ld	s1,40(sp)
ffffffffc02026b2:	7902                	ld	s2,32(sp)
ffffffffc02026b4:	69e2                	ld	s3,24(sp)
ffffffffc02026b6:	6a42                	ld	s4,16(sp)
ffffffffc02026b8:	6aa2                	ld	s5,8(sp)
ffffffffc02026ba:	6b02                	ld	s6,0(sp)
ffffffffc02026bc:	6121                	addi	sp,sp,64
ffffffffc02026be:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc02026c0:	078a                	slli	a5,a5,0x2
ffffffffc02026c2:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02026c4:	000af717          	auipc	a4,0xaf
ffffffffc02026c8:	f3473703          	ld	a4,-204(a4) # ffffffffc02b15f8 <npage>
ffffffffc02026cc:	06e7ff63          	bgeu	a5,a4,ffffffffc020274a <page_insert+0x10a>
    return &pages[PPN(pa) - nbase];
ffffffffc02026d0:	000af497          	auipc	s1,0xaf
ffffffffc02026d4:	f3048493          	addi	s1,s1,-208 # ffffffffc02b1600 <pages>
ffffffffc02026d8:	6098                	ld	a4,0(s1)
ffffffffc02026da:	fff80637          	lui	a2,0xfff80
ffffffffc02026de:	97b2                	add	a5,a5,a2
ffffffffc02026e0:	079a                	slli	a5,a5,0x6
ffffffffc02026e2:	97ba                	add	a5,a5,a4
        if (old_page == page)
ffffffffc02026e4:	00f40863          	beq	s0,a5,ffffffffc02026f4 <page_insert+0xb4>
            page_remove(pgdir, la);
ffffffffc02026e8:	85ce                	mv	a1,s3
ffffffffc02026ea:	8556                	mv	a0,s5
ffffffffc02026ec:	eb9ff0ef          	jal	ra,ffffffffc02025a4 <page_remove>
    return page - pages + nbase;
ffffffffc02026f0:	6098                	ld	a4,0(s1)
ffffffffc02026f2:	bf71                	j	ffffffffc020268e <page_insert+0x4e>
    page->ref -= 1;
ffffffffc02026f4:	c014                	sw	a3,0(s0)
    return page->ref;
ffffffffc02026f6:	bf61                	j	ffffffffc020268e <page_insert+0x4e>
    bool had_pgdir_entry = (pgdir[PDX1(la)] & PTE_V) != 0;
ffffffffc02026f8:	001b7b13          	andi	s6,s6,1
        if (!had_pgdir_entry && (pgdir[PDX1(la)] & PTE_V))
ffffffffc02026fc:	000b1663          	bnez	s6,ffffffffc0202708 <page_insert+0xc8>
ffffffffc0202700:	609c                	ld	a5,0(s1)
ffffffffc0202702:	0017f713          	andi	a4,a5,1
ffffffffc0202706:	e319                	bnez	a4,ffffffffc020270c <page_insert+0xcc>
        return -E_NO_MEM;
ffffffffc0202708:	5571                	li	a0,-4
ffffffffc020270a:	b74d                	j	ffffffffc02026ac <page_insert+0x6c>
    return pa2page(PDE_ADDR(pde));
ffffffffc020270c:	078a                	slli	a5,a5,0x2
ffffffffc020270e:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202710:	000af717          	auipc	a4,0xaf
ffffffffc0202714:	ee873703          	ld	a4,-280(a4) # ffffffffc02b15f8 <npage>
ffffffffc0202718:	02e7f963          	bgeu	a5,a4,ffffffffc020274a <page_insert+0x10a>
    return &pages[PPN(pa) - nbase];
ffffffffc020271c:	fff80737          	lui	a4,0xfff80
ffffffffc0202720:	97ba                	add	a5,a5,a4
ffffffffc0202722:	000af517          	auipc	a0,0xaf
ffffffffc0202726:	ede53503          	ld	a0,-290(a0) # ffffffffc02b1600 <pages>
ffffffffc020272a:	079a                	slli	a5,a5,0x6
ffffffffc020272c:	953e                	add	a0,a0,a5
            pgdir[PDX1(la)] = 0;
ffffffffc020272e:	0004b023          	sd	zero,0(s1)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0202732:	12098073          	sfence.vma	s3
    page->ref -= 1;
ffffffffc0202736:	411c                	lw	a5,0(a0)
ffffffffc0202738:	fff7871b          	addiw	a4,a5,-1
ffffffffc020273c:	c118                	sw	a4,0(a0)
            if (page_ref_dec(table) == 0)
ffffffffc020273e:	f769                	bnez	a4,ffffffffc0202708 <page_insert+0xc8>
                free_page(table);
ffffffffc0202740:	4585                	li	a1,1
ffffffffc0202742:	faeff0ef          	jal	ra,ffffffffc0201ef0 <free_pages>
        return -E_NO_MEM;
ffffffffc0202746:	5571                	li	a0,-4
ffffffffc0202748:	b795                	j	ffffffffc02026ac <page_insert+0x6c>
ffffffffc020274a:	f30ff0ef          	jal	ra,ffffffffc0201e7a <pa2page.part.0>

ffffffffc020274e <copy_range>:
{
ffffffffc020274e:	7119                	addi	sp,sp,-128
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202750:	00d667b3          	or	a5,a2,a3
{
ffffffffc0202754:	fc86                	sd	ra,120(sp)
ffffffffc0202756:	f8a2                	sd	s0,112(sp)
ffffffffc0202758:	f4a6                	sd	s1,104(sp)
ffffffffc020275a:	f0ca                	sd	s2,96(sp)
ffffffffc020275c:	ecce                	sd	s3,88(sp)
ffffffffc020275e:	e8d2                	sd	s4,80(sp)
ffffffffc0202760:	e4d6                	sd	s5,72(sp)
ffffffffc0202762:	e0da                	sd	s6,64(sp)
ffffffffc0202764:	fc5e                	sd	s7,56(sp)
ffffffffc0202766:	f862                	sd	s8,48(sp)
ffffffffc0202768:	f466                	sd	s9,40(sp)
ffffffffc020276a:	f06a                	sd	s10,32(sp)
ffffffffc020276c:	ec6e                	sd	s11,24(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc020276e:	17d2                	slli	a5,a5,0x34
ffffffffc0202770:	1e079663          	bnez	a5,ffffffffc020295c <copy_range+0x20e>
    assert(USER_ACCESS(start, end));
ffffffffc0202774:	002007b7          	lui	a5,0x200
ffffffffc0202778:	8cb2                	mv	s9,a2
ffffffffc020277a:	1af66563          	bltu	a2,a5,ffffffffc0202924 <copy_range+0x1d6>
ffffffffc020277e:	84b6                	mv	s1,a3
ffffffffc0202780:	1ad67263          	bgeu	a2,a3,ffffffffc0202924 <copy_range+0x1d6>
ffffffffc0202784:	4785                	li	a5,1
ffffffffc0202786:	07fe                	slli	a5,a5,0x1f
ffffffffc0202788:	18d7ee63          	bltu	a5,a3,ffffffffc0202924 <copy_range+0x1d6>
    return KADDR(page2pa(page));
ffffffffc020278c:	5c7d                	li	s8,-1
ffffffffc020278e:	00cc5793          	srli	a5,s8,0xc
ffffffffc0202792:	8baa                	mv	s7,a0
ffffffffc0202794:	892e                	mv	s2,a1
ffffffffc0202796:	8b3a                	mv	s6,a4
        start += PGSIZE;
ffffffffc0202798:	6985                	lui	s3,0x1
    if (PPN(pa) >= npage)
ffffffffc020279a:	000afa97          	auipc	s5,0xaf
ffffffffc020279e:	e5ea8a93          	addi	s5,s5,-418 # ffffffffc02b15f8 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc02027a2:	000afa17          	auipc	s4,0xaf
ffffffffc02027a6:	e5ea0a13          	addi	s4,s4,-418 # ffffffffc02b1600 <pages>
    return KADDR(page2pa(page));
ffffffffc02027aa:	e43e                	sd	a5,8(sp)
        page = pmm_manager->alloc_pages(n);
ffffffffc02027ac:	000afd17          	auipc	s10,0xaf
ffffffffc02027b0:	e5cd0d13          	addi	s10,s10,-420 # ffffffffc02b1608 <pmm_manager>
        pte_t* pte = get_pte(from, start, 0);
ffffffffc02027b4:	4601                	li	a2,0
ffffffffc02027b6:	85e6                	mv	a1,s9
ffffffffc02027b8:	854a                	mv	a0,s2
ffffffffc02027ba:	fb0ff0ef          	jal	ra,ffffffffc0201f6a <get_pte>
ffffffffc02027be:	842a                	mv	s0,a0
        if (pte == NULL)
ffffffffc02027c0:	c565                	beqz	a0,ffffffffc02028a8 <copy_range+0x15a>
        if (*pte & PTE_V)
ffffffffc02027c2:	6114                	ld	a3,0(a0)
ffffffffc02027c4:	0016f793          	andi	a5,a3,1
ffffffffc02027c8:	e78d                	bnez	a5,ffffffffc02027f2 <copy_range+0xa4>
        start += PGSIZE;
ffffffffc02027ca:	9cce                	add	s9,s9,s3
    while (start < end)
ffffffffc02027cc:	fe9ce4e3          	bltu	s9,s1,ffffffffc02027b4 <copy_range+0x66>
    return 0;
ffffffffc02027d0:	4401                	li	s0,0
}
ffffffffc02027d2:	70e6                	ld	ra,120(sp)
ffffffffc02027d4:	8522                	mv	a0,s0
ffffffffc02027d6:	7446                	ld	s0,112(sp)
ffffffffc02027d8:	74a6                	ld	s1,104(sp)
ffffffffc02027da:	7906                	ld	s2,96(sp)
ffffffffc02027dc:	69e6                	ld	s3,88(sp)
ffffffffc02027de:	6a46                	ld	s4,80(sp)
ffffffffc02027e0:	6aa6                	ld	s5,72(sp)
ffffffffc02027e2:	6b06                	ld	s6,64(sp)
ffffffffc02027e4:	7be2                	ld	s7,56(sp)
ffffffffc02027e6:	7c42                	ld	s8,48(sp)
ffffffffc02027e8:	7ca2                	ld	s9,40(sp)
ffffffffc02027ea:	7d02                	ld	s10,32(sp)
ffffffffc02027ec:	6de2                	ld	s11,24(sp)
ffffffffc02027ee:	6109                	addi	sp,sp,128
ffffffffc02027f0:	8082                	ret
    if (PPN(pa) >= npage)
ffffffffc02027f2:	000ab703          	ld	a4,0(s5)
    return pa2page(PTE_ADDR(pte));
ffffffffc02027f6:	00269793          	slli	a5,a3,0x2
ffffffffc02027fa:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02027fc:	14e7f463          	bgeu	a5,a4,ffffffffc0202944 <copy_range+0x1f6>
    return &pages[PPN(pa) - nbase];
ffffffffc0202800:	000a3703          	ld	a4,0(s4)
ffffffffc0202804:	fff80637          	lui	a2,0xfff80
ffffffffc0202808:	97b2                	add	a5,a5,a2
ffffffffc020280a:	079a                	slli	a5,a5,0x6
ffffffffc020280c:	00f70db3          	add	s11,a4,a5
            if (!share)
ffffffffc0202810:	060b1463          	bnez	s6,ffffffffc0202878 <copy_range+0x12a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202814:	10002773          	csrr	a4,sstatus
ffffffffc0202818:	8b09                	andi	a4,a4,2
ffffffffc020281a:	e355                	bnez	a4,ffffffffc02028be <copy_range+0x170>
        page = pmm_manager->alloc_pages(n);
ffffffffc020281c:	000d3703          	ld	a4,0(s10)
ffffffffc0202820:	4505                	li	a0,1
ffffffffc0202822:	6f18                	ld	a4,24(a4)
ffffffffc0202824:	9702                	jalr	a4
ffffffffc0202826:	8c2a                	mv	s8,a0
                if (dst == NULL)
ffffffffc0202828:	0a0c0663          	beqz	s8,ffffffffc02028d4 <copy_range+0x186>
    return page - pages + nbase;
ffffffffc020282c:	000a3703          	ld	a4,0(s4)
    return KADDR(page2pa(page));
ffffffffc0202830:	67a2                	ld	a5,8(sp)
    return page - pages + nbase;
ffffffffc0202832:	00080537          	lui	a0,0x80
ffffffffc0202836:	40ec0633          	sub	a2,s8,a4
ffffffffc020283a:	8619                	srai	a2,a2,0x6
    return KADDR(page2pa(page));
ffffffffc020283c:	000ab303          	ld	t1,0(s5)
    return page - pages + nbase;
ffffffffc0202840:	962a                	add	a2,a2,a0
    return KADDR(page2pa(page));
ffffffffc0202842:	00f676b3          	and	a3,a2,a5
    return page2ppn(page) << PGSHIFT;
ffffffffc0202846:	0632                	slli	a2,a2,0xc
    return KADDR(page2pa(page));
ffffffffc0202848:	0c66f163          	bgeu	a3,t1,ffffffffc020290a <copy_range+0x1bc>
ffffffffc020284c:	000af797          	auipc	a5,0xaf
ffffffffc0202850:	dc478793          	addi	a5,a5,-572 # ffffffffc02b1610 <va_pa_offset>
ffffffffc0202854:	638c                	ld	a1,0(a5)
    return page - pages + nbase;
ffffffffc0202856:	40ed86b3          	sub	a3,s11,a4
    return KADDR(page2pa(page));
ffffffffc020285a:	67a2                	ld	a5,8(sp)
    return page - pages + nbase;
ffffffffc020285c:	8699                	srai	a3,a3,0x6
ffffffffc020285e:	96aa                	add	a3,a3,a0
    return KADDR(page2pa(page));
ffffffffc0202860:	8ff5                	and	a5,a5,a3
ffffffffc0202862:	00b60533          	add	a0,a2,a1
    return page2ppn(page) << PGSHIFT;
ffffffffc0202866:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202868:	0867f563          	bgeu	a5,t1,ffffffffc02028f2 <copy_range+0x1a4>
                memcpy(page2kva(dst), page2kva(src), PGSIZE);
ffffffffc020286c:	95b6                	add	a1,a1,a3
ffffffffc020286e:	6605                	lui	a2,0x1
ffffffffc0202870:	068030ef          	jal	ra,ffffffffc02058d8 <memcpy>
            uint32_t perm = *pte & (PTE_USER | PTE_A | PTE_D);
ffffffffc0202874:	6014                	ld	a3,0(s0)
ffffffffc0202876:	8de2                	mv	s11,s8
            int ret = page_insert(to, dst, start, perm);
ffffffffc0202878:	0df6f693          	andi	a3,a3,223
ffffffffc020287c:	8666                	mv	a2,s9
ffffffffc020287e:	85ee                	mv	a1,s11
ffffffffc0202880:	855e                	mv	a0,s7
ffffffffc0202882:	dbfff0ef          	jal	ra,ffffffffc0202640 <page_insert>
ffffffffc0202886:	842a                	mv	s0,a0
            if (ret != 0)
ffffffffc0202888:	d129                	beqz	a0,ffffffffc02027ca <copy_range+0x7c>
                if (!share)
ffffffffc020288a:	f40b14e3          	bnez	s6,ffffffffc02027d2 <copy_range+0x84>
ffffffffc020288e:	10002773          	csrr	a4,sstatus
ffffffffc0202892:	8b09                	andi	a4,a4,2
ffffffffc0202894:	e331                	bnez	a4,ffffffffc02028d8 <copy_range+0x18a>
        pmm_manager->free_pages(base, n);
ffffffffc0202896:	000af717          	auipc	a4,0xaf
ffffffffc020289a:	d7273703          	ld	a4,-654(a4) # ffffffffc02b1608 <pmm_manager>
ffffffffc020289e:	7318                	ld	a4,32(a4)
ffffffffc02028a0:	4585                	li	a1,1
ffffffffc02028a2:	856e                	mv	a0,s11
ffffffffc02028a4:	9702                	jalr	a4
    if (flag)
ffffffffc02028a6:	b735                	j	ffffffffc02027d2 <copy_range+0x84>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc02028a8:	00200637          	lui	a2,0x200
ffffffffc02028ac:	00cc8833          	add	a6,s9,a2
ffffffffc02028b0:	ffe00637          	lui	a2,0xffe00
ffffffffc02028b4:	00c87cb3          	and	s9,a6,a2
    while (start < end)
ffffffffc02028b8:	ee9ceee3          	bltu	s9,s1,ffffffffc02027b4 <copy_range+0x66>
ffffffffc02028bc:	bf11                	j	ffffffffc02027d0 <copy_range+0x82>
        intr_disable();
ffffffffc02028be:	8b6fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc02028c2:	000d3703          	ld	a4,0(s10)
ffffffffc02028c6:	4505                	li	a0,1
ffffffffc02028c8:	6f18                	ld	a4,24(a4)
ffffffffc02028ca:	9702                	jalr	a4
ffffffffc02028cc:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc02028ce:	8a0fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02028d2:	bf99                	j	ffffffffc0202828 <copy_range+0xda>
                    return -E_NO_MEM;
ffffffffc02028d4:	5471                	li	s0,-4
ffffffffc02028d6:	bdf5                	j	ffffffffc02027d2 <copy_range+0x84>
        intr_disable();
ffffffffc02028d8:	89cfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02028dc:	000af717          	auipc	a4,0xaf
ffffffffc02028e0:	d2c73703          	ld	a4,-724(a4) # ffffffffc02b1608 <pmm_manager>
ffffffffc02028e4:	7318                	ld	a4,32(a4)
ffffffffc02028e6:	4585                	li	a1,1
ffffffffc02028e8:	856e                	mv	a0,s11
ffffffffc02028ea:	9702                	jalr	a4
        intr_enable();
ffffffffc02028ec:	882fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02028f0:	b5cd                	j	ffffffffc02027d2 <copy_range+0x84>
ffffffffc02028f2:	00004617          	auipc	a2,0x4
ffffffffc02028f6:	e9660613          	addi	a2,a2,-362 # ffffffffc0206788 <default_pmm_manager+0x90>
ffffffffc02028fa:	07100593          	li	a1,113
ffffffffc02028fe:	00004517          	auipc	a0,0x4
ffffffffc0202902:	e5a50513          	addi	a0,a0,-422 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc0202906:	b49fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc020290a:	86b2                	mv	a3,a2
ffffffffc020290c:	07100593          	li	a1,113
ffffffffc0202910:	00004617          	auipc	a2,0x4
ffffffffc0202914:	e7860613          	addi	a2,a2,-392 # ffffffffc0206788 <default_pmm_manager+0x90>
ffffffffc0202918:	00004517          	auipc	a0,0x4
ffffffffc020291c:	e4050513          	addi	a0,a0,-448 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc0202920:	b2ffd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(USER_ACCESS(start, end));
ffffffffc0202924:	00004697          	auipc	a3,0x4
ffffffffc0202928:	f6468693          	addi	a3,a3,-156 # ffffffffc0206888 <default_pmm_manager+0x190>
ffffffffc020292c:	00004617          	auipc	a2,0x4
ffffffffc0202930:	a1c60613          	addi	a2,a2,-1508 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0202934:	1e600593          	li	a1,486
ffffffffc0202938:	00004517          	auipc	a0,0x4
ffffffffc020293c:	f1050513          	addi	a0,a0,-240 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0202940:	b0ffd0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc0202944:	00004617          	auipc	a2,0x4
ffffffffc0202948:	e2460613          	addi	a2,a2,-476 # ffffffffc0206768 <default_pmm_manager+0x70>
ffffffffc020294c:	06900593          	li	a1,105
ffffffffc0202950:	00004517          	auipc	a0,0x4
ffffffffc0202954:	e0850513          	addi	a0,a0,-504 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc0202958:	af7fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc020295c:	00004697          	auipc	a3,0x4
ffffffffc0202960:	efc68693          	addi	a3,a3,-260 # ffffffffc0206858 <default_pmm_manager+0x160>
ffffffffc0202964:	00004617          	auipc	a2,0x4
ffffffffc0202968:	9e460613          	addi	a2,a2,-1564 # ffffffffc0206348 <commands+0x7f0>
ffffffffc020296c:	1e500593          	li	a1,485
ffffffffc0202970:	00004517          	auipc	a0,0x4
ffffffffc0202974:	ed850513          	addi	a0,a0,-296 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0202978:	ad7fd0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020297c <pmm_init>:
    pmm_manager = &default_pmm_manager;
ffffffffc020297c:	00004797          	auipc	a5,0x4
ffffffffc0202980:	d7c78793          	addi	a5,a5,-644 # ffffffffc02066f8 <default_pmm_manager>
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202984:	638c                	ld	a1,0(a5)
{
ffffffffc0202986:	7159                	addi	sp,sp,-112
ffffffffc0202988:	f85a                	sd	s6,48(sp)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc020298a:	00004517          	auipc	a0,0x4
ffffffffc020298e:	f1650513          	addi	a0,a0,-234 # ffffffffc02068a0 <default_pmm_manager+0x1a8>
    pmm_manager = &default_pmm_manager;
ffffffffc0202992:	000afb17          	auipc	s6,0xaf
ffffffffc0202996:	c76b0b13          	addi	s6,s6,-906 # ffffffffc02b1608 <pmm_manager>
{
ffffffffc020299a:	f486                	sd	ra,104(sp)
ffffffffc020299c:	f0a2                	sd	s0,96(sp)
ffffffffc020299e:	e4ce                	sd	s3,72(sp)
ffffffffc02029a0:	eca6                	sd	s1,88(sp)
ffffffffc02029a2:	e8ca                	sd	s2,80(sp)
ffffffffc02029a4:	e0d2                	sd	s4,64(sp)
ffffffffc02029a6:	fc56                	sd	s5,56(sp)
ffffffffc02029a8:	f45e                	sd	s7,40(sp)
ffffffffc02029aa:	f062                	sd	s8,32(sp)
ffffffffc02029ac:	ec66                	sd	s9,24(sp)
    pmm_manager = &default_pmm_manager;
ffffffffc02029ae:	00fb3023          	sd	a5,0(s6)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc02029b2:	fe2fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    pmm_manager->init();
ffffffffc02029b6:	000b3783          	ld	a5,0(s6)
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc02029ba:	000af997          	auipc	s3,0xaf
ffffffffc02029be:	c5698993          	addi	s3,s3,-938 # ffffffffc02b1610 <va_pa_offset>
    pmm_manager->init();
ffffffffc02029c2:	679c                	ld	a5,8(a5)
ffffffffc02029c4:	9782                	jalr	a5
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc02029c6:	57f5                	li	a5,-3
ffffffffc02029c8:	07fa                	slli	a5,a5,0x1e
ffffffffc02029ca:	00f9b023          	sd	a5,0(s3)
    uint64_t mem_base = get_memory_base();
ffffffffc02029ce:	f8dfd0ef          	jal	ra,ffffffffc020095a <get_memory_base>
ffffffffc02029d2:	842a                	mv	s0,a0
    uint64_t mem_size = get_memory_size();
ffffffffc02029d4:	f91fd0ef          	jal	ra,ffffffffc0200964 <get_memory_size>
    if (mem_base == 0 || mem_size == 0) {
ffffffffc02029d8:	060400e3          	beqz	s0,ffffffffc0203238 <pmm_init+0x8bc>
ffffffffc02029dc:	8a2a                	mv	s4,a0
ffffffffc02029de:	04050de3          	beqz	a0,ffffffffc0203238 <pmm_init+0x8bc>
    uint64_t detected_mem_end = mem_base + mem_size;
ffffffffc02029e2:	00a40ab3          	add	s5,s0,a0
    if (detected_mem_end < mem_base) {
ffffffffc02029e6:	028aede3          	bltu	s5,s0,ffffffffc0203220 <pmm_init+0x8a4>
    maxpa = ROUNDDOWN(maxpa, PGSIZE);
ffffffffc02029ea:	47c5                	li	a5,17
ffffffffc02029ec:	07ee                	slli	a5,a5,0x1b
ffffffffc02029ee:	84d6                	mv	s1,s5
ffffffffc02029f0:	5b57e263          	bltu	a5,s5,ffffffffc0202f94 <pmm_init+0x618>
    if (mem_base > KERNEL_BEGIN_PADDR || maxpa <= KERNEL_BEGIN_PADDR) {
ffffffffc02029f4:	40100713          	li	a4,1025
    maxpa = ROUNDDOWN(maxpa, PGSIZE);
ffffffffc02029f8:	7bfd                	lui	s7,0xfffff
    if (mem_base > KERNEL_BEGIN_PADDR || maxpa <= KERNEL_BEGIN_PADDR) {
ffffffffc02029fa:	0756                	slli	a4,a4,0x15
    maxpa = ROUNDDOWN(maxpa, PGSIZE);
ffffffffc02029fc:	0174f4b3          	and	s1,s1,s7
    if (mem_base > KERNEL_BEGIN_PADDR || maxpa <= KERNEL_BEGIN_PADDR) {
ffffffffc0202a00:	22876ae3          	bltu	a4,s0,ffffffffc0203434 <pmm_init+0xab8>
ffffffffc0202a04:	229778e3          	bgeu	a4,s1,ffffffffc0203434 <pmm_init+0xab8>
    npage = PPN(maxpa);
ffffffffc0202a08:	00c4d793          	srli	a5,s1,0xc
ffffffffc0202a0c:	000af917          	auipc	s2,0xaf
ffffffffc0202a10:	bec90913          	addi	s2,s2,-1044 # ffffffffc02b15f8 <npage>
    cprintf("physical memory map:\n");
ffffffffc0202a14:	00004517          	auipc	a0,0x4
ffffffffc0202a18:	f2450513          	addi	a0,a0,-220 # ffffffffc0206938 <default_pmm_manager+0x240>
    npage = PPN(maxpa);
ffffffffc0202a1c:	00f93023          	sd	a5,0(s2)
    cprintf("physical memory map:\n");
ffffffffc0202a20:	f74fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  memory: 0x%016lx, [0x%016lx, 0x%016lx].\n",
ffffffffc0202a24:	fffa8693          	addi	a3,s5,-1
ffffffffc0202a28:	8622                	mv	a2,s0
ffffffffc0202a2a:	85d2                	mv	a1,s4
ffffffffc0202a2c:	00004517          	auipc	a0,0x4
ffffffffc0202a30:	f2450513          	addi	a0,a0,-220 # ffffffffc0206950 <default_pmm_manager+0x258>
ffffffffc0202a34:	f60fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    size_t page_count = npage - nbase;
ffffffffc0202a38:	00093783          	ld	a5,0(s2)
ffffffffc0202a3c:	fff80637          	lui	a2,0xfff80
    uintptr_t pages_end_pa = PADDR(pages_end_va);
ffffffffc0202a40:	c0200737          	lui	a4,0xc0200
    size_t page_count = npage - nbase;
ffffffffc0202a44:	963e                	add	a2,a2,a5
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc0202a46:	000b0797          	auipc	a5,0xb0
ffffffffc0202a4a:	bed78793          	addi	a5,a5,-1043 # ffffffffc02b2633 <end+0xfff>
ffffffffc0202a4e:	0177f7b3          	and	a5,a5,s7
    uintptr_t pages_end_va = (uintptr_t)(pages + page_count);
ffffffffc0202a52:	00661693          	slli	a3,a2,0x6
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc0202a56:	000afb97          	auipc	s7,0xaf
ffffffffc0202a5a:	baab8b93          	addi	s7,s7,-1110 # ffffffffc02b1600 <pages>
ffffffffc0202a5e:	00fbb023          	sd	a5,0(s7)
    uintptr_t pages_end_va = (uintptr_t)(pages + page_count);
ffffffffc0202a62:	96be                	add	a3,a3,a5
    uintptr_t pages_end_pa = PADDR(pages_end_va);
ffffffffc0202a64:	7ae6e263          	bltu	a3,a4,ffffffffc0203208 <pmm_init+0x88c>
ffffffffc0202a68:	0009b703          	ld	a4,0(s3)
ffffffffc0202a6c:	8e99                	sub	a3,a3,a4
    if (pages_end_pa > maxpa) {
ffffffffc0202a6e:	78d4e163          	bltu	s1,a3,ffffffffc02031f0 <pmm_init+0x874>
    for (size_t i = 0; i < page_count; i++) {
ffffffffc0202a72:	4701                	li	a4,0
ffffffffc0202a74:	4505                	li	a0,1
ffffffffc0202a76:	e601                	bnez	a2,ffffffffc0202a7e <pmm_init+0x102>
ffffffffc0202a78:	a015                	j	ffffffffc0202a9c <pmm_init+0x120>
        pages[i].flags = 0;
ffffffffc0202a7a:	000bb783          	ld	a5,0(s7)
ffffffffc0202a7e:	00671593          	slli	a1,a4,0x6
ffffffffc0202a82:	97ae                	add	a5,a5,a1
ffffffffc0202a84:	0007b423          	sd	zero,8(a5)
        pages[i].property = 0;
ffffffffc0202a88:	0007a823          	sw	zero,16(a5)
    page->ref = val;
ffffffffc0202a8c:	0007a023          	sw	zero,0(a5)
ffffffffc0202a90:	07a1                	addi	a5,a5,8
ffffffffc0202a92:	40a7b02f          	amoor.d	zero,a0,(a5)
    for (size_t i = 0; i < page_count; i++) {
ffffffffc0202a96:	0705                	addi	a4,a4,1
ffffffffc0202a98:	fee611e3          	bne	a2,a4,ffffffffc0202a7a <pmm_init+0xfe>
    uintptr_t free_begin = ROUNDUP(pages_end_pa, PGSIZE);
ffffffffc0202a9c:	6605                	lui	a2,0x1
ffffffffc0202a9e:	167d                	addi	a2,a2,-1
ffffffffc0202aa0:	77fd                	lui	a5,0xfffff
ffffffffc0202aa2:	96b2                	add	a3,a3,a2
    uintptr_t aligned_mem_base = ROUNDUP(mem_base, PGSIZE);
ffffffffc0202aa4:	9432                	add	s0,s0,a2
ffffffffc0202aa6:	8c7d                	and	s0,s0,a5
ffffffffc0202aa8:	8ff5                	and	a5,a5,a3
ffffffffc0202aaa:	4a87ee63          	bltu	a5,s0,ffffffffc0202f66 <pmm_init+0x5ea>
    if (free_begin < free_end) {
ffffffffc0202aae:	4a97ef63          	bltu	a5,s1,ffffffffc0202f6c <pmm_init+0x5f0>
    return page;
}

static void check_alloc_page(void)
{
    pmm_manager->check();
ffffffffc0202ab2:	000b3783          	ld	a5,0(s6)
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc0202ab6:	000af497          	auipc	s1,0xaf
ffffffffc0202aba:	b3a48493          	addi	s1,s1,-1222 # ffffffffc02b15f0 <boot_pgdir_va>
    pmm_manager->check();
ffffffffc0202abe:	7b9c                	ld	a5,48(a5)
ffffffffc0202ac0:	9782                	jalr	a5
    cprintf("check_alloc_page() succeeded!\n");
ffffffffc0202ac2:	00004517          	auipc	a0,0x4
ffffffffc0202ac6:	ee650513          	addi	a0,a0,-282 # ffffffffc02069a8 <default_pmm_manager+0x2b0>
ffffffffc0202aca:	ecafd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc0202ace:	00007697          	auipc	a3,0x7
ffffffffc0202ad2:	53268693          	addi	a3,a3,1330 # ffffffffc020a000 <boot_page_table_sv39>
ffffffffc0202ad6:	e094                	sd	a3,0(s1)
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc0202ad8:	c02007b7          	lui	a5,0xc0200
ffffffffc0202adc:	1cf6e8e3          	bltu	a3,a5,ffffffffc02034ac <pmm_init+0xb30>
ffffffffc0202ae0:	0009b783          	ld	a5,0(s3)
ffffffffc0202ae4:	8e9d                	sub	a3,a3,a5
ffffffffc0202ae6:	000af797          	auipc	a5,0xaf
ffffffffc0202aea:	b0d7b123          	sd	a3,-1278(a5) # ffffffffc02b15e8 <boot_pgdir_pa>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202aee:	100027f3          	csrr	a5,sstatus
ffffffffc0202af2:	8b89                	andi	a5,a5,2
ffffffffc0202af4:	4c079863          	bnez	a5,ffffffffc0202fc4 <pmm_init+0x648>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202af8:	000b3783          	ld	a5,0(s6)
ffffffffc0202afc:	779c                	ld	a5,40(a5)
ffffffffc0202afe:	9782                	jalr	a5
ffffffffc0202b00:	842a                	mv	s0,a0
    // so npage is always larger than KMEMSIZE / PGSIZE
    size_t nr_free_store;

    nr_free_store = nr_free_pages();

    assert(npage <= KERNTOP / PGSIZE);
ffffffffc0202b02:	00093703          	ld	a4,0(s2)
ffffffffc0202b06:	c80007b7          	lui	a5,0xc8000
ffffffffc0202b0a:	83b1                	srli	a5,a5,0xc
ffffffffc0202b0c:	6ce7e263          	bltu	a5,a4,ffffffffc02031d0 <pmm_init+0x854>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc0202b10:	6088                	ld	a0,0(s1)
ffffffffc0202b12:	66050f63          	beqz	a0,ffffffffc0203190 <pmm_init+0x814>
ffffffffc0202b16:	03451793          	slli	a5,a0,0x34
ffffffffc0202b1a:	66079b63          	bnez	a5,ffffffffc0203190 <pmm_init+0x814>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc0202b1e:	4601                	li	a2,0
ffffffffc0202b20:	4581                	li	a1,0
ffffffffc0202b22:	e70ff0ef          	jal	ra,ffffffffc0202192 <get_page>
ffffffffc0202b26:	64051563          	bnez	a0,ffffffffc0203170 <pmm_init+0x7f4>
ffffffffc0202b2a:	100027f3          	csrr	a5,sstatus
ffffffffc0202b2e:	8b89                	andi	a5,a5,2
ffffffffc0202b30:	46079f63          	bnez	a5,ffffffffc0202fae <pmm_init+0x632>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202b34:	000b3783          	ld	a5,0(s6)
ffffffffc0202b38:	4505                	li	a0,1
ffffffffc0202b3a:	6f9c                	ld	a5,24(a5)
ffffffffc0202b3c:	9782                	jalr	a5
ffffffffc0202b3e:	8a2a                	mv	s4,a0

    struct Page *p1, *p2;
    p1 = alloc_page();
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc0202b40:	6088                	ld	a0,0(s1)
ffffffffc0202b42:	4681                	li	a3,0
ffffffffc0202b44:	4601                	li	a2,0
ffffffffc0202b46:	85d2                	mv	a1,s4
ffffffffc0202b48:	af9ff0ef          	jal	ra,ffffffffc0202640 <page_insert>
ffffffffc0202b4c:	66051263          	bnez	a0,ffffffffc02031b0 <pmm_init+0x834>

    pte_t *ptep;
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc0202b50:	6088                	ld	a0,0(s1)
ffffffffc0202b52:	4601                	li	a2,0
ffffffffc0202b54:	4581                	li	a1,0
ffffffffc0202b56:	c14ff0ef          	jal	ra,ffffffffc0201f6a <get_pte>
ffffffffc0202b5a:	72050d63          	beqz	a0,ffffffffc0203294 <pmm_init+0x918>
    assert(pte2page(*ptep) == p1);
ffffffffc0202b5e:	611c                	ld	a5,0(a0)
    if (!(pte & PTE_V))
ffffffffc0202b60:	0017f713          	andi	a4,a5,1
ffffffffc0202b64:	72070663          	beqz	a4,ffffffffc0203290 <pmm_init+0x914>
    if (PPN(pa) >= npage)
ffffffffc0202b68:	00093703          	ld	a4,0(s2)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202b6c:	078a                	slli	a5,a5,0x2
ffffffffc0202b6e:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202b70:	58e7f563          	bgeu	a5,a4,ffffffffc02030fa <pmm_init+0x77e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202b74:	000bb683          	ld	a3,0(s7)
ffffffffc0202b78:	fff80637          	lui	a2,0xfff80
ffffffffc0202b7c:	97b2                	add	a5,a5,a2
ffffffffc0202b7e:	079a                	slli	a5,a5,0x6
ffffffffc0202b80:	97b6                	add	a5,a5,a3
ffffffffc0202b82:	6cfa1763          	bne	s4,a5,ffffffffc0203250 <pmm_init+0x8d4>
    assert(page_ref(p1) == 1);
ffffffffc0202b86:	000a2683          	lw	a3,0(s4)
ffffffffc0202b8a:	4785                	li	a5,1
ffffffffc0202b8c:	5cf69263          	bne	a3,a5,ffffffffc0203150 <pmm_init+0x7d4>

    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc0202b90:	6088                	ld	a0,0(s1)
ffffffffc0202b92:	77fd                	lui	a5,0xfffff
ffffffffc0202b94:	6114                	ld	a3,0(a0)
ffffffffc0202b96:	068a                	slli	a3,a3,0x2
ffffffffc0202b98:	8efd                	and	a3,a3,a5
ffffffffc0202b9a:	00c6d613          	srli	a2,a3,0xc
ffffffffc0202b9e:	58e67d63          	bgeu	a2,a4,ffffffffc0203138 <pmm_init+0x7bc>
ffffffffc0202ba2:	0009bc03          	ld	s8,0(s3)
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202ba6:	96e2                	add	a3,a3,s8
ffffffffc0202ba8:	0006ba83          	ld	s5,0(a3)
ffffffffc0202bac:	0a8a                	slli	s5,s5,0x2
ffffffffc0202bae:	00fafab3          	and	s5,s5,a5
ffffffffc0202bb2:	00cad793          	srli	a5,s5,0xc
ffffffffc0202bb6:	56e7f463          	bgeu	a5,a4,ffffffffc020311e <pmm_init+0x7a2>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202bba:	4601                	li	a2,0
ffffffffc0202bbc:	6585                	lui	a1,0x1
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202bbe:	9ae2                	add	s5,s5,s8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202bc0:	baaff0ef          	jal	ra,ffffffffc0201f6a <get_pte>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202bc4:	0aa1                	addi	s5,s5,8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202bc6:	53551c63          	bne	a0,s5,ffffffffc02030fe <pmm_init+0x782>
ffffffffc0202bca:	100027f3          	csrr	a5,sstatus
ffffffffc0202bce:	8b89                	andi	a5,a5,2
ffffffffc0202bd0:	3c079463          	bnez	a5,ffffffffc0202f98 <pmm_init+0x61c>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202bd4:	000b3783          	ld	a5,0(s6)
ffffffffc0202bd8:	4505                	li	a0,1
ffffffffc0202bda:	6f9c                	ld	a5,24(a5)
ffffffffc0202bdc:	9782                	jalr	a5
ffffffffc0202bde:	8c2a                	mv	s8,a0

    p2 = alloc_page();
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc0202be0:	6088                	ld	a0,0(s1)
ffffffffc0202be2:	46d1                	li	a3,20
ffffffffc0202be4:	6605                	lui	a2,0x1
ffffffffc0202be6:	85e2                	mv	a1,s8
ffffffffc0202be8:	a59ff0ef          	jal	ra,ffffffffc0202640 <page_insert>
ffffffffc0202bec:	76051463          	bnez	a0,ffffffffc0203354 <pmm_init+0x9d8>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202bf0:	6088                	ld	a0,0(s1)
ffffffffc0202bf2:	4601                	li	a2,0
ffffffffc0202bf4:	6585                	lui	a1,0x1
ffffffffc0202bf6:	b74ff0ef          	jal	ra,ffffffffc0201f6a <get_pte>
ffffffffc0202bfa:	78050d63          	beqz	a0,ffffffffc0203394 <pmm_init+0xa18>
    assert(*ptep & PTE_U);
ffffffffc0202bfe:	611c                	ld	a5,0(a0)
ffffffffc0202c00:	0107f713          	andi	a4,a5,16
ffffffffc0202c04:	76070863          	beqz	a4,ffffffffc0203374 <pmm_init+0x9f8>
    assert(*ptep & PTE_W);
ffffffffc0202c08:	8b91                	andi	a5,a5,4
ffffffffc0202c0a:	000785e3          	beqz	a5,ffffffffc0203414 <pmm_init+0xa98>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc0202c0e:	6088                	ld	a0,0(s1)
ffffffffc0202c10:	611c                	ld	a5,0(a0)
ffffffffc0202c12:	8bc1                	andi	a5,a5,16
ffffffffc0202c14:	7e078063          	beqz	a5,ffffffffc02033f4 <pmm_init+0xa78>
    assert(page_ref(p2) == 1);
ffffffffc0202c18:	000c2703          	lw	a4,0(s8)
ffffffffc0202c1c:	4785                	li	a5,1
ffffffffc0202c1e:	7af71b63          	bne	a4,a5,ffffffffc02033d4 <pmm_init+0xa58>

    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc0202c22:	4681                	li	a3,0
ffffffffc0202c24:	6605                	lui	a2,0x1
ffffffffc0202c26:	85d2                	mv	a1,s4
ffffffffc0202c28:	a19ff0ef          	jal	ra,ffffffffc0202640 <page_insert>
ffffffffc0202c2c:	78051463          	bnez	a0,ffffffffc02033b4 <pmm_init+0xa38>
    assert(page_ref(p1) == 2);
ffffffffc0202c30:	000a2703          	lw	a4,0(s4)
ffffffffc0202c34:	4789                	li	a5,2
ffffffffc0202c36:	6ef71f63          	bne	a4,a5,ffffffffc0203334 <pmm_init+0x9b8>
    assert(page_ref(p2) == 0);
ffffffffc0202c3a:	000c2783          	lw	a5,0(s8)
ffffffffc0202c3e:	1a0793e3          	bnez	a5,ffffffffc02035e4 <pmm_init+0xc68>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202c42:	6088                	ld	a0,0(s1)
ffffffffc0202c44:	4601                	li	a2,0
ffffffffc0202c46:	6585                	lui	a1,0x1
ffffffffc0202c48:	b22ff0ef          	jal	ra,ffffffffc0201f6a <get_pte>
ffffffffc0202c4c:	16050ce3          	beqz	a0,ffffffffc02035c4 <pmm_init+0xc48>
    assert(pte2page(*ptep) == p1);
ffffffffc0202c50:	6118                	ld	a4,0(a0)
    if (!(pte & PTE_V))
ffffffffc0202c52:	00177793          	andi	a5,a4,1
ffffffffc0202c56:	62078d63          	beqz	a5,ffffffffc0203290 <pmm_init+0x914>
    if (PPN(pa) >= npage)
ffffffffc0202c5a:	00093683          	ld	a3,0(s2)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202c5e:	00271793          	slli	a5,a4,0x2
ffffffffc0202c62:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202c64:	48d7fb63          	bgeu	a5,a3,ffffffffc02030fa <pmm_init+0x77e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202c68:	000bb683          	ld	a3,0(s7)
ffffffffc0202c6c:	fff80ab7          	lui	s5,0xfff80
ffffffffc0202c70:	97d6                	add	a5,a5,s5
ffffffffc0202c72:	079a                	slli	a5,a5,0x6
ffffffffc0202c74:	97b6                	add	a5,a5,a3
ffffffffc0202c76:	5efa1d63          	bne	s4,a5,ffffffffc0203270 <pmm_init+0x8f4>
    assert((*ptep & PTE_U) == 0);
ffffffffc0202c7a:	8b41                	andi	a4,a4,16
ffffffffc0202c7c:	68071c63          	bnez	a4,ffffffffc0203314 <pmm_init+0x998>

    page_remove(boot_pgdir_va, 0x0);
ffffffffc0202c80:	6088                	ld	a0,0(s1)
ffffffffc0202c82:	4581                	li	a1,0
ffffffffc0202c84:	921ff0ef          	jal	ra,ffffffffc02025a4 <page_remove>
    assert(page_ref(p1) == 1);
ffffffffc0202c88:	000a2c83          	lw	s9,0(s4)
ffffffffc0202c8c:	4785                	li	a5,1
ffffffffc0202c8e:	66fc9363          	bne	s9,a5,ffffffffc02032f4 <pmm_init+0x978>
    assert(page_ref(p2) == 0);
ffffffffc0202c92:	000c2783          	lw	a5,0(s8)
ffffffffc0202c96:	62079f63          	bnez	a5,ffffffffc02032d4 <pmm_init+0x958>

    page_remove(boot_pgdir_va, PGSIZE);
ffffffffc0202c9a:	6088                	ld	a0,0(s1)
ffffffffc0202c9c:	6585                	lui	a1,0x1
ffffffffc0202c9e:	907ff0ef          	jal	ra,ffffffffc02025a4 <page_remove>
    assert(page_ref(p1) == 0);
ffffffffc0202ca2:	000a2783          	lw	a5,0(s4)
ffffffffc0202ca6:	60079763          	bnez	a5,ffffffffc02032b4 <pmm_init+0x938>
    assert(page_ref(p2) == 0);
ffffffffc0202caa:	000c2783          	lw	a5,0(s8)
ffffffffc0202cae:	04079be3          	bnez	a5,ffffffffc0203504 <pmm_init+0xb88>

    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc0202cb2:	0004ba03          	ld	s4,0(s1)
    if (PPN(pa) >= npage)
ffffffffc0202cb6:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202cba:	000a3683          	ld	a3,0(s4)
ffffffffc0202cbe:	068a                	slli	a3,a3,0x2
ffffffffc0202cc0:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc0202cc2:	42e6fc63          	bgeu	a3,a4,ffffffffc02030fa <pmm_init+0x77e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202cc6:	000bb503          	ld	a0,0(s7)
ffffffffc0202cca:	96d6                	add	a3,a3,s5
ffffffffc0202ccc:	069a                	slli	a3,a3,0x6
    return page->ref;
ffffffffc0202cce:	00d507b3          	add	a5,a0,a3
ffffffffc0202cd2:	439c                	lw	a5,0(a5)
ffffffffc0202cd4:	019798e3          	bne	a5,s9,ffffffffc02034e4 <pmm_init+0xb68>
    return page - pages + nbase;
ffffffffc0202cd8:	8699                	srai	a3,a3,0x6
ffffffffc0202cda:	000805b7          	lui	a1,0x80
ffffffffc0202cde:	96ae                	add	a3,a3,a1
    return KADDR(page2pa(page));
ffffffffc0202ce0:	00c69613          	slli	a2,a3,0xc
ffffffffc0202ce4:	8231                	srli	a2,a2,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0202ce6:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202ce8:	10e67ee3          	bgeu	a2,a4,ffffffffc0203604 <pmm_init+0xc88>

    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
    free_page(pde2page(pd0[0]));
ffffffffc0202cec:	0009b603          	ld	a2,0(s3)
ffffffffc0202cf0:	96b2                	add	a3,a3,a2
    return pa2page(PDE_ADDR(pde));
ffffffffc0202cf2:	629c                	ld	a5,0(a3)
ffffffffc0202cf4:	078a                	slli	a5,a5,0x2
ffffffffc0202cf6:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202cf8:	40e7f163          	bgeu	a5,a4,ffffffffc02030fa <pmm_init+0x77e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202cfc:	8f8d                	sub	a5,a5,a1
ffffffffc0202cfe:	079a                	slli	a5,a5,0x6
ffffffffc0202d00:	953e                	add	a0,a0,a5
ffffffffc0202d02:	100027f3          	csrr	a5,sstatus
ffffffffc0202d06:	8b89                	andi	a5,a5,2
ffffffffc0202d08:	30079863          	bnez	a5,ffffffffc0203018 <pmm_init+0x69c>
        pmm_manager->free_pages(base, n);
ffffffffc0202d0c:	000b3783          	ld	a5,0(s6)
ffffffffc0202d10:	4585                	li	a1,1
ffffffffc0202d12:	739c                	ld	a5,32(a5)
ffffffffc0202d14:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202d16:	000a3783          	ld	a5,0(s4)
    if (PPN(pa) >= npage)
ffffffffc0202d1a:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202d1e:	078a                	slli	a5,a5,0x2
ffffffffc0202d20:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202d22:	3ce7fc63          	bgeu	a5,a4,ffffffffc02030fa <pmm_init+0x77e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202d26:	000bb503          	ld	a0,0(s7)
ffffffffc0202d2a:	fff80737          	lui	a4,0xfff80
ffffffffc0202d2e:	97ba                	add	a5,a5,a4
ffffffffc0202d30:	079a                	slli	a5,a5,0x6
ffffffffc0202d32:	953e                	add	a0,a0,a5
ffffffffc0202d34:	100027f3          	csrr	a5,sstatus
ffffffffc0202d38:	8b89                	andi	a5,a5,2
ffffffffc0202d3a:	2c079363          	bnez	a5,ffffffffc0203000 <pmm_init+0x684>
ffffffffc0202d3e:	000b3783          	ld	a5,0(s6)
ffffffffc0202d42:	4585                	li	a1,1
ffffffffc0202d44:	739c                	ld	a5,32(a5)
ffffffffc0202d46:	9782                	jalr	a5
    free_page(pde2page(pd1[0]));
    boot_pgdir_va[0] = 0;
ffffffffc0202d48:	609c                	ld	a5,0(s1)
ffffffffc0202d4a:	0007b023          	sd	zero,0(a5) # fffffffffffff000 <end+0x3fd4d9cc>
    asm volatile("sfence.vma");
ffffffffc0202d4e:	12000073          	sfence.vma
ffffffffc0202d52:	100027f3          	csrr	a5,sstatus
ffffffffc0202d56:	8b89                	andi	a5,a5,2
ffffffffc0202d58:	28079a63          	bnez	a5,ffffffffc0202fec <pmm_init+0x670>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202d5c:	000b3783          	ld	a5,0(s6)
ffffffffc0202d60:	779c                	ld	a5,40(a5)
ffffffffc0202d62:	9782                	jalr	a5
ffffffffc0202d64:	8a2a                	mv	s4,a0
    flush_tlb();

    assert(nr_free_store == nr_free_pages());
ffffffffc0202d66:	75441f63          	bne	s0,s4,ffffffffc02034c4 <pmm_init+0xb48>

    cprintf("check_pgdir() succeeded!\n");
ffffffffc0202d6a:	00004517          	auipc	a0,0x4
ffffffffc0202d6e:	f6650513          	addi	a0,a0,-154 # ffffffffc0206cd0 <default_pmm_manager+0x5d8>
ffffffffc0202d72:	c22fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc0202d76:	100027f3          	csrr	a5,sstatus
ffffffffc0202d7a:	8b89                	andi	a5,a5,2
ffffffffc0202d7c:	24079e63          	bnez	a5,ffffffffc0202fd8 <pmm_init+0x65c>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202d80:	000b3783          	ld	a5,0(s6)
ffffffffc0202d84:	779c                	ld	a5,40(a5)
ffffffffc0202d86:	9782                	jalr	a5
ffffffffc0202d88:	8c2a                	mv	s8,a0
    pte_t *ptep;
    int i;

    nr_free_store = nr_free_pages();

    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202d8a:	00093703          	ld	a4,0(s2)
ffffffffc0202d8e:	c0200437          	lui	s0,0xc0200
    {
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202d92:	7afd                	lui	s5,0xfffff
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202d94:	00c71793          	slli	a5,a4,0xc
ffffffffc0202d98:	6a05                	lui	s4,0x1
ffffffffc0202d9a:	02f47c63          	bgeu	s0,a5,ffffffffc0202dd2 <pmm_init+0x456>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0202d9e:	00c45793          	srli	a5,s0,0xc
ffffffffc0202da2:	6088                	ld	a0,0(s1)
ffffffffc0202da4:	32e7fe63          	bgeu	a5,a4,ffffffffc02030e0 <pmm_init+0x764>
ffffffffc0202da8:	0009b583          	ld	a1,0(s3)
ffffffffc0202dac:	4601                	li	a2,0
ffffffffc0202dae:	95a2                	add	a1,a1,s0
ffffffffc0202db0:	9baff0ef          	jal	ra,ffffffffc0201f6a <get_pte>
ffffffffc0202db4:	30050663          	beqz	a0,ffffffffc02030c0 <pmm_init+0x744>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202db8:	611c                	ld	a5,0(a0)
ffffffffc0202dba:	078a                	slli	a5,a5,0x2
ffffffffc0202dbc:	0157f7b3          	and	a5,a5,s5
ffffffffc0202dc0:	2e879063          	bne	a5,s0,ffffffffc02030a0 <pmm_init+0x724>
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202dc4:	00093703          	ld	a4,0(s2)
ffffffffc0202dc8:	9452                	add	s0,s0,s4
ffffffffc0202dca:	00c71793          	slli	a5,a4,0xc
ffffffffc0202dce:	fcf468e3          	bltu	s0,a5,ffffffffc0202d9e <pmm_init+0x422>
    }

    assert(boot_pgdir_va[0] == 0);
ffffffffc0202dd2:	609c                	ld	a5,0(s1)
ffffffffc0202dd4:	639c                	ld	a5,0(a5)
ffffffffc0202dd6:	74079763          	bnez	a5,ffffffffc0203524 <pmm_init+0xba8>
ffffffffc0202dda:	100027f3          	csrr	a5,sstatus
ffffffffc0202dde:	8b89                	andi	a5,a5,2
ffffffffc0202de0:	24079863          	bnez	a5,ffffffffc0203030 <pmm_init+0x6b4>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202de4:	000b3783          	ld	a5,0(s6)
ffffffffc0202de8:	4505                	li	a0,1
ffffffffc0202dea:	6f9c                	ld	a5,24(a5)
ffffffffc0202dec:	9782                	jalr	a5
ffffffffc0202dee:	8a2a                	mv	s4,a0

    struct Page *p;
    p = alloc_page();
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc0202df0:	6088                	ld	a0,0(s1)
ffffffffc0202df2:	4699                	li	a3,6
ffffffffc0202df4:	10000613          	li	a2,256
ffffffffc0202df8:	85d2                	mv	a1,s4
ffffffffc0202dfa:	847ff0ef          	jal	ra,ffffffffc0202640 <page_insert>
ffffffffc0202dfe:	74051363          	bnez	a0,ffffffffc0203544 <pmm_init+0xbc8>
    assert(page_ref(p) == 1);
ffffffffc0202e02:	000a2703          	lw	a4,0(s4) # 1000 <_binary_obj___user_faultread_out_size-0x9300>
ffffffffc0202e06:	4785                	li	a5,1
ffffffffc0202e08:	76f71e63          	bne	a4,a5,ffffffffc0203584 <pmm_init+0xc08>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc0202e0c:	6088                	ld	a0,0(s1)
ffffffffc0202e0e:	6405                	lui	s0,0x1
ffffffffc0202e10:	4699                	li	a3,6
ffffffffc0202e12:	10040613          	addi	a2,s0,256 # 1100 <_binary_obj___user_faultread_out_size-0x9200>
ffffffffc0202e16:	85d2                	mv	a1,s4
ffffffffc0202e18:	829ff0ef          	jal	ra,ffffffffc0202640 <page_insert>
ffffffffc0202e1c:	74051463          	bnez	a0,ffffffffc0203564 <pmm_init+0xbe8>
    assert(page_ref(p) == 2);
ffffffffc0202e20:	000a2703          	lw	a4,0(s4)
ffffffffc0202e24:	4789                	li	a5,2
ffffffffc0202e26:	66f71363          	bne	a4,a5,ffffffffc020348c <pmm_init+0xb10>

    const char *str = "ucore: Hello world!!";
    strcpy((void *)0x100, str);
ffffffffc0202e2a:	00004597          	auipc	a1,0x4
ffffffffc0202e2e:	fee58593          	addi	a1,a1,-18 # ffffffffc0206e18 <default_pmm_manager+0x720>
ffffffffc0202e32:	10000513          	li	a0,256
ffffffffc0202e36:	225020ef          	jal	ra,ffffffffc020585a <strcpy>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc0202e3a:	10040593          	addi	a1,s0,256
ffffffffc0202e3e:	10000513          	li	a0,256
ffffffffc0202e42:	22b020ef          	jal	ra,ffffffffc020586c <strcmp>
ffffffffc0202e46:	62051363          	bnez	a0,ffffffffc020346c <pmm_init+0xaf0>
    return page - pages + nbase;
ffffffffc0202e4a:	000bb683          	ld	a3,0(s7)
ffffffffc0202e4e:	00080737          	lui	a4,0x80
    return KADDR(page2pa(page));
ffffffffc0202e52:	547d                	li	s0,-1
    return page - pages + nbase;
ffffffffc0202e54:	40da06b3          	sub	a3,s4,a3
ffffffffc0202e58:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc0202e5a:	00093783          	ld	a5,0(s2)
    return page - pages + nbase;
ffffffffc0202e5e:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc0202e60:	8031                	srli	s0,s0,0xc
ffffffffc0202e62:	0086f733          	and	a4,a3,s0
    return page2ppn(page) << PGSHIFT;
ffffffffc0202e66:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202e68:	78f77e63          	bgeu	a4,a5,ffffffffc0203604 <pmm_init+0xc88>

    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc0202e6c:	0009b783          	ld	a5,0(s3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202e70:	10000513          	li	a0,256
    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc0202e74:	96be                	add	a3,a3,a5
ffffffffc0202e76:	10068023          	sb	zero,256(a3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202e7a:	1ab020ef          	jal	ra,ffffffffc0205824 <strlen>
ffffffffc0202e7e:	5c051763          	bnez	a0,ffffffffc020344c <pmm_init+0xad0>

    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
ffffffffc0202e82:	0004ba83          	ld	s5,0(s1)
    if (PPN(pa) >= npage)
ffffffffc0202e86:	00093783          	ld	a5,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202e8a:	000ab683          	ld	a3,0(s5) # fffffffffffff000 <end+0x3fd4d9cc>
ffffffffc0202e8e:	068a                	slli	a3,a3,0x2
ffffffffc0202e90:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc0202e92:	26f6f463          	bgeu	a3,a5,ffffffffc02030fa <pmm_init+0x77e>
    return KADDR(page2pa(page));
ffffffffc0202e96:	8c75                	and	s0,s0,a3
    return page2ppn(page) << PGSHIFT;
ffffffffc0202e98:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202e9a:	76f47563          	bgeu	s0,a5,ffffffffc0203604 <pmm_init+0xc88>
ffffffffc0202e9e:	0009b403          	ld	s0,0(s3)
ffffffffc0202ea2:	9436                	add	s0,s0,a3
ffffffffc0202ea4:	100027f3          	csrr	a5,sstatus
ffffffffc0202ea8:	8b89                	andi	a5,a5,2
ffffffffc0202eaa:	1e079063          	bnez	a5,ffffffffc020308a <pmm_init+0x70e>
        pmm_manager->free_pages(base, n);
ffffffffc0202eae:	000b3783          	ld	a5,0(s6)
ffffffffc0202eb2:	4585                	li	a1,1
ffffffffc0202eb4:	8552                	mv	a0,s4
ffffffffc0202eb6:	739c                	ld	a5,32(a5)
ffffffffc0202eb8:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202eba:	601c                	ld	a5,0(s0)
    if (PPN(pa) >= npage)
ffffffffc0202ebc:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202ec0:	078a                	slli	a5,a5,0x2
ffffffffc0202ec2:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202ec4:	22e7fb63          	bgeu	a5,a4,ffffffffc02030fa <pmm_init+0x77e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202ec8:	000bb503          	ld	a0,0(s7)
ffffffffc0202ecc:	fff80737          	lui	a4,0xfff80
ffffffffc0202ed0:	97ba                	add	a5,a5,a4
ffffffffc0202ed2:	079a                	slli	a5,a5,0x6
ffffffffc0202ed4:	953e                	add	a0,a0,a5
ffffffffc0202ed6:	100027f3          	csrr	a5,sstatus
ffffffffc0202eda:	8b89                	andi	a5,a5,2
ffffffffc0202edc:	18079b63          	bnez	a5,ffffffffc0203072 <pmm_init+0x6f6>
ffffffffc0202ee0:	000b3783          	ld	a5,0(s6)
ffffffffc0202ee4:	4585                	li	a1,1
ffffffffc0202ee6:	739c                	ld	a5,32(a5)
ffffffffc0202ee8:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202eea:	000ab783          	ld	a5,0(s5)
    if (PPN(pa) >= npage)
ffffffffc0202eee:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202ef2:	078a                	slli	a5,a5,0x2
ffffffffc0202ef4:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202ef6:	20e7f263          	bgeu	a5,a4,ffffffffc02030fa <pmm_init+0x77e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202efa:	000bb503          	ld	a0,0(s7)
ffffffffc0202efe:	fff80737          	lui	a4,0xfff80
ffffffffc0202f02:	97ba                	add	a5,a5,a4
ffffffffc0202f04:	079a                	slli	a5,a5,0x6
ffffffffc0202f06:	953e                	add	a0,a0,a5
ffffffffc0202f08:	100027f3          	csrr	a5,sstatus
ffffffffc0202f0c:	8b89                	andi	a5,a5,2
ffffffffc0202f0e:	14079663          	bnez	a5,ffffffffc020305a <pmm_init+0x6de>
ffffffffc0202f12:	000b3783          	ld	a5,0(s6)
ffffffffc0202f16:	4585                	li	a1,1
ffffffffc0202f18:	739c                	ld	a5,32(a5)
ffffffffc0202f1a:	9782                	jalr	a5
    free_page(p);
    free_page(pde2page(pd0[0]));
    free_page(pde2page(pd1[0]));
    boot_pgdir_va[0] = 0;
ffffffffc0202f1c:	609c                	ld	a5,0(s1)
ffffffffc0202f1e:	0007b023          	sd	zero,0(a5)
    asm volatile("sfence.vma");
ffffffffc0202f22:	12000073          	sfence.vma
ffffffffc0202f26:	100027f3          	csrr	a5,sstatus
ffffffffc0202f2a:	8b89                	andi	a5,a5,2
ffffffffc0202f2c:	10079d63          	bnez	a5,ffffffffc0203046 <pmm_init+0x6ca>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202f30:	000b3783          	ld	a5,0(s6)
ffffffffc0202f34:	779c                	ld	a5,40(a5)
ffffffffc0202f36:	9782                	jalr	a5
ffffffffc0202f38:	842a                	mv	s0,a0
    flush_tlb();

    assert(nr_free_store == nr_free_pages());
ffffffffc0202f3a:	668c1563          	bne	s8,s0,ffffffffc02035a4 <pmm_init+0xc28>

    cprintf("check_boot_pgdir() succeeded!\n");
ffffffffc0202f3e:	00004517          	auipc	a0,0x4
ffffffffc0202f42:	f5250513          	addi	a0,a0,-174 # ffffffffc0206e90 <default_pmm_manager+0x798>
ffffffffc0202f46:	a4efd0ef          	jal	ra,ffffffffc0200194 <cprintf>
}
ffffffffc0202f4a:	7406                	ld	s0,96(sp)
ffffffffc0202f4c:	70a6                	ld	ra,104(sp)
ffffffffc0202f4e:	64e6                	ld	s1,88(sp)
ffffffffc0202f50:	6946                	ld	s2,80(sp)
ffffffffc0202f52:	69a6                	ld	s3,72(sp)
ffffffffc0202f54:	6a06                	ld	s4,64(sp)
ffffffffc0202f56:	7ae2                	ld	s5,56(sp)
ffffffffc0202f58:	7b42                	ld	s6,48(sp)
ffffffffc0202f5a:	7ba2                	ld	s7,40(sp)
ffffffffc0202f5c:	7c02                	ld	s8,32(sp)
ffffffffc0202f5e:	6ce2                	ld	s9,24(sp)
ffffffffc0202f60:	6165                	addi	sp,sp,112
    kmalloc_init();
ffffffffc0202f62:	d53fe06f          	j	ffffffffc0201cb4 <kmalloc_init>
ffffffffc0202f66:	87a2                	mv	a5,s0
    if (free_begin < free_end) {
ffffffffc0202f68:	b497f5e3          	bgeu	a5,s1,ffffffffc0202ab2 <pmm_init+0x136>
    if (PPN(pa) >= npage)
ffffffffc0202f6c:	00093703          	ld	a4,0(s2)
        size_t free_page_count = (free_end - free_begin) / PGSIZE;
ffffffffc0202f70:	40f485b3          	sub	a1,s1,a5
ffffffffc0202f74:	83b1                	srli	a5,a5,0xc
ffffffffc0202f76:	81b1                	srli	a1,a1,0xc
ffffffffc0202f78:	18e7f163          	bgeu	a5,a4,ffffffffc02030fa <pmm_init+0x77e>
    pmm_manager->init_memmap(base, n);
ffffffffc0202f7c:	000b3703          	ld	a4,0(s6)
    return &pages[PPN(pa) - nbase];
ffffffffc0202f80:	000bb503          	ld	a0,0(s7)
ffffffffc0202f84:	fff806b7          	lui	a3,0xfff80
ffffffffc0202f88:	97b6                	add	a5,a5,a3
ffffffffc0202f8a:	6b18                	ld	a4,16(a4)
ffffffffc0202f8c:	079a                	slli	a5,a5,0x6
ffffffffc0202f8e:	953e                	add	a0,a0,a5
ffffffffc0202f90:	9702                	jalr	a4
}
ffffffffc0202f92:	b605                	j	ffffffffc0202ab2 <pmm_init+0x136>
    maxpa = ROUNDDOWN(maxpa, PGSIZE);
ffffffffc0202f94:	84be                	mv	s1,a5
ffffffffc0202f96:	bcb9                	j	ffffffffc02029f4 <pmm_init+0x78>
        intr_disable();
ffffffffc0202f98:	9ddfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202f9c:	000b3783          	ld	a5,0(s6)
ffffffffc0202fa0:	4505                	li	a0,1
ffffffffc0202fa2:	6f9c                	ld	a5,24(a5)
ffffffffc0202fa4:	9782                	jalr	a5
ffffffffc0202fa6:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc0202fa8:	9c7fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202fac:	b915                	j	ffffffffc0202be0 <pmm_init+0x264>
        intr_disable();
ffffffffc0202fae:	9c7fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202fb2:	000b3783          	ld	a5,0(s6)
ffffffffc0202fb6:	4505                	li	a0,1
ffffffffc0202fb8:	6f9c                	ld	a5,24(a5)
ffffffffc0202fba:	9782                	jalr	a5
ffffffffc0202fbc:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0202fbe:	9b1fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202fc2:	bebd                	j	ffffffffc0202b40 <pmm_init+0x1c4>
        intr_disable();
ffffffffc0202fc4:	9b1fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202fc8:	000b3783          	ld	a5,0(s6)
ffffffffc0202fcc:	779c                	ld	a5,40(a5)
ffffffffc0202fce:	9782                	jalr	a5
ffffffffc0202fd0:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0202fd2:	99dfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202fd6:	b635                	j	ffffffffc0202b02 <pmm_init+0x186>
        intr_disable();
ffffffffc0202fd8:	99dfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202fdc:	000b3783          	ld	a5,0(s6)
ffffffffc0202fe0:	779c                	ld	a5,40(a5)
ffffffffc0202fe2:	9782                	jalr	a5
ffffffffc0202fe4:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc0202fe6:	989fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202fea:	b345                	j	ffffffffc0202d8a <pmm_init+0x40e>
        intr_disable();
ffffffffc0202fec:	989fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202ff0:	000b3783          	ld	a5,0(s6)
ffffffffc0202ff4:	779c                	ld	a5,40(a5)
ffffffffc0202ff6:	9782                	jalr	a5
ffffffffc0202ff8:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0202ffa:	975fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202ffe:	b3a5                	j	ffffffffc0202d66 <pmm_init+0x3ea>
ffffffffc0203000:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0203002:	973fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0203006:	000b3783          	ld	a5,0(s6)
ffffffffc020300a:	6522                	ld	a0,8(sp)
ffffffffc020300c:	4585                	li	a1,1
ffffffffc020300e:	739c                	ld	a5,32(a5)
ffffffffc0203010:	9782                	jalr	a5
        intr_enable();
ffffffffc0203012:	95dfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203016:	bb0d                	j	ffffffffc0202d48 <pmm_init+0x3cc>
ffffffffc0203018:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc020301a:	95bfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc020301e:	000b3783          	ld	a5,0(s6)
ffffffffc0203022:	6522                	ld	a0,8(sp)
ffffffffc0203024:	4585                	li	a1,1
ffffffffc0203026:	739c                	ld	a5,32(a5)
ffffffffc0203028:	9782                	jalr	a5
        intr_enable();
ffffffffc020302a:	945fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020302e:	b1e5                	j	ffffffffc0202d16 <pmm_init+0x39a>
        intr_disable();
ffffffffc0203030:	945fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0203034:	000b3783          	ld	a5,0(s6)
ffffffffc0203038:	4505                	li	a0,1
ffffffffc020303a:	6f9c                	ld	a5,24(a5)
ffffffffc020303c:	9782                	jalr	a5
ffffffffc020303e:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0203040:	92ffd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203044:	b375                	j	ffffffffc0202df0 <pmm_init+0x474>
        intr_disable();
ffffffffc0203046:	92ffd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc020304a:	000b3783          	ld	a5,0(s6)
ffffffffc020304e:	779c                	ld	a5,40(a5)
ffffffffc0203050:	9782                	jalr	a5
ffffffffc0203052:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0203054:	91bfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203058:	b5cd                	j	ffffffffc0202f3a <pmm_init+0x5be>
ffffffffc020305a:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc020305c:	919fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0203060:	000b3783          	ld	a5,0(s6)
ffffffffc0203064:	6522                	ld	a0,8(sp)
ffffffffc0203066:	4585                	li	a1,1
ffffffffc0203068:	739c                	ld	a5,32(a5)
ffffffffc020306a:	9782                	jalr	a5
        intr_enable();
ffffffffc020306c:	903fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203070:	b575                	j	ffffffffc0202f1c <pmm_init+0x5a0>
ffffffffc0203072:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0203074:	901fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0203078:	000b3783          	ld	a5,0(s6)
ffffffffc020307c:	6522                	ld	a0,8(sp)
ffffffffc020307e:	4585                	li	a1,1
ffffffffc0203080:	739c                	ld	a5,32(a5)
ffffffffc0203082:	9782                	jalr	a5
        intr_enable();
ffffffffc0203084:	8ebfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203088:	b58d                	j	ffffffffc0202eea <pmm_init+0x56e>
        intr_disable();
ffffffffc020308a:	8ebfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc020308e:	000b3783          	ld	a5,0(s6)
ffffffffc0203092:	4585                	li	a1,1
ffffffffc0203094:	8552                	mv	a0,s4
ffffffffc0203096:	739c                	ld	a5,32(a5)
ffffffffc0203098:	9782                	jalr	a5
        intr_enable();
ffffffffc020309a:	8d5fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020309e:	bd31                	j	ffffffffc0202eba <pmm_init+0x53e>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc02030a0:	00004697          	auipc	a3,0x4
ffffffffc02030a4:	c9068693          	addi	a3,a3,-880 # ffffffffc0206d30 <default_pmm_manager+0x638>
ffffffffc02030a8:	00003617          	auipc	a2,0x3
ffffffffc02030ac:	2a060613          	addi	a2,a2,672 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02030b0:	2bf00593          	li	a1,703
ffffffffc02030b4:	00003517          	auipc	a0,0x3
ffffffffc02030b8:	79450513          	addi	a0,a0,1940 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02030bc:	b92fd0ef          	jal	ra,ffffffffc020044e <__panic>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc02030c0:	00004697          	auipc	a3,0x4
ffffffffc02030c4:	c3068693          	addi	a3,a3,-976 # ffffffffc0206cf0 <default_pmm_manager+0x5f8>
ffffffffc02030c8:	00003617          	auipc	a2,0x3
ffffffffc02030cc:	28060613          	addi	a2,a2,640 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02030d0:	2be00593          	li	a1,702
ffffffffc02030d4:	00003517          	auipc	a0,0x3
ffffffffc02030d8:	77450513          	addi	a0,a0,1908 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02030dc:	b72fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc02030e0:	86a2                	mv	a3,s0
ffffffffc02030e2:	00003617          	auipc	a2,0x3
ffffffffc02030e6:	6a660613          	addi	a2,a2,1702 # ffffffffc0206788 <default_pmm_manager+0x90>
ffffffffc02030ea:	2be00593          	li	a1,702
ffffffffc02030ee:	00003517          	auipc	a0,0x3
ffffffffc02030f2:	75a50513          	addi	a0,a0,1882 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02030f6:	b58fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc02030fa:	d81fe0ef          	jal	ra,ffffffffc0201e7a <pa2page.part.0>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc02030fe:	00004697          	auipc	a3,0x4
ffffffffc0203102:	9ea68693          	addi	a3,a3,-1558 # ffffffffc0206ae8 <default_pmm_manager+0x3f0>
ffffffffc0203106:	00003617          	auipc	a2,0x3
ffffffffc020310a:	24260613          	addi	a2,a2,578 # ffffffffc0206348 <commands+0x7f0>
ffffffffc020310e:	28e00593          	li	a1,654
ffffffffc0203112:	00003517          	auipc	a0,0x3
ffffffffc0203116:	73650513          	addi	a0,a0,1846 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc020311a:	b34fd0ef          	jal	ra,ffffffffc020044e <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc020311e:	86d6                	mv	a3,s5
ffffffffc0203120:	00003617          	auipc	a2,0x3
ffffffffc0203124:	66860613          	addi	a2,a2,1640 # ffffffffc0206788 <default_pmm_manager+0x90>
ffffffffc0203128:	28d00593          	li	a1,653
ffffffffc020312c:	00003517          	auipc	a0,0x3
ffffffffc0203130:	71c50513          	addi	a0,a0,1820 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203134:	b1afd0ef          	jal	ra,ffffffffc020044e <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc0203138:	00003617          	auipc	a2,0x3
ffffffffc020313c:	65060613          	addi	a2,a2,1616 # ffffffffc0206788 <default_pmm_manager+0x90>
ffffffffc0203140:	28c00593          	li	a1,652
ffffffffc0203144:	00003517          	auipc	a0,0x3
ffffffffc0203148:	70450513          	addi	a0,a0,1796 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc020314c:	b02fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 1);
ffffffffc0203150:	00004697          	auipc	a3,0x4
ffffffffc0203154:	98068693          	addi	a3,a3,-1664 # ffffffffc0206ad0 <default_pmm_manager+0x3d8>
ffffffffc0203158:	00003617          	auipc	a2,0x3
ffffffffc020315c:	1f060613          	addi	a2,a2,496 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203160:	28a00593          	li	a1,650
ffffffffc0203164:	00003517          	auipc	a0,0x3
ffffffffc0203168:	6e450513          	addi	a0,a0,1764 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc020316c:	ae2fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc0203170:	00004697          	auipc	a3,0x4
ffffffffc0203174:	8b868693          	addi	a3,a3,-1864 # ffffffffc0206a28 <default_pmm_manager+0x330>
ffffffffc0203178:	00003617          	auipc	a2,0x3
ffffffffc020317c:	1d060613          	addi	a2,a2,464 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203180:	28100593          	li	a1,641
ffffffffc0203184:	00003517          	auipc	a0,0x3
ffffffffc0203188:	6c450513          	addi	a0,a0,1732 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc020318c:	ac2fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc0203190:	00004697          	auipc	a3,0x4
ffffffffc0203194:	85868693          	addi	a3,a3,-1960 # ffffffffc02069e8 <default_pmm_manager+0x2f0>
ffffffffc0203198:	00003617          	auipc	a2,0x3
ffffffffc020319c:	1b060613          	addi	a2,a2,432 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02031a0:	28000593          	li	a1,640
ffffffffc02031a4:	00003517          	auipc	a0,0x3
ffffffffc02031a8:	6a450513          	addi	a0,a0,1700 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02031ac:	aa2fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc02031b0:	00004697          	auipc	a3,0x4
ffffffffc02031b4:	8a868693          	addi	a3,a3,-1880 # ffffffffc0206a58 <default_pmm_manager+0x360>
ffffffffc02031b8:	00003617          	auipc	a2,0x3
ffffffffc02031bc:	19060613          	addi	a2,a2,400 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02031c0:	28500593          	li	a1,645
ffffffffc02031c4:	00003517          	auipc	a0,0x3
ffffffffc02031c8:	68450513          	addi	a0,a0,1668 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02031cc:	a82fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(npage <= KERNTOP / PGSIZE);
ffffffffc02031d0:	00003697          	auipc	a3,0x3
ffffffffc02031d4:	7f868693          	addi	a3,a3,2040 # ffffffffc02069c8 <default_pmm_manager+0x2d0>
ffffffffc02031d8:	00003617          	auipc	a2,0x3
ffffffffc02031dc:	17060613          	addi	a2,a2,368 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02031e0:	27f00593          	li	a1,639
ffffffffc02031e4:	00003517          	auipc	a0,0x3
ffffffffc02031e8:	66450513          	addi	a0,a0,1636 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02031ec:	a62fd0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("not enough memory for Page descriptors");
ffffffffc02031f0:	00003617          	auipc	a2,0x3
ffffffffc02031f4:	79060613          	addi	a2,a2,1936 # ffffffffc0206980 <default_pmm_manager+0x288>
ffffffffc02031f8:	0c700593          	li	a1,199
ffffffffc02031fc:	00003517          	auipc	a0,0x3
ffffffffc0203200:	64c50513          	addi	a0,a0,1612 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203204:	a4afd0ef          	jal	ra,ffffffffc020044e <__panic>
    uintptr_t pages_end_pa = PADDR(pages_end_va);
ffffffffc0203208:	00003617          	auipc	a2,0x3
ffffffffc020320c:	52860613          	addi	a2,a2,1320 # ffffffffc0206730 <default_pmm_manager+0x38>
ffffffffc0203210:	0c100593          	li	a1,193
ffffffffc0203214:	00003517          	auipc	a0,0x3
ffffffffc0203218:	63450513          	addi	a0,a0,1588 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc020321c:	a32fd0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("physical memory range overflow");
ffffffffc0203220:	00003617          	auipc	a2,0x3
ffffffffc0203224:	6c860613          	addi	a2,a2,1736 # ffffffffc02068e8 <default_pmm_manager+0x1f0>
ffffffffc0203228:	07b00593          	li	a1,123
ffffffffc020322c:	00003517          	auipc	a0,0x3
ffffffffc0203230:	61c50513          	addi	a0,a0,1564 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203234:	a1afd0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("invalid physical memory information from DTB");
ffffffffc0203238:	00003617          	auipc	a2,0x3
ffffffffc020323c:	68060613          	addi	a2,a2,1664 # ffffffffc02068b8 <default_pmm_manager+0x1c0>
ffffffffc0203240:	07200593          	li	a1,114
ffffffffc0203244:	00003517          	auipc	a0,0x3
ffffffffc0203248:	60450513          	addi	a0,a0,1540 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc020324c:	a02fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc0203250:	00004697          	auipc	a3,0x4
ffffffffc0203254:	86868693          	addi	a3,a3,-1944 # ffffffffc0206ab8 <default_pmm_manager+0x3c0>
ffffffffc0203258:	00003617          	auipc	a2,0x3
ffffffffc020325c:	0f060613          	addi	a2,a2,240 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203260:	28900593          	li	a1,649
ffffffffc0203264:	00003517          	auipc	a0,0x3
ffffffffc0203268:	5e450513          	addi	a0,a0,1508 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc020326c:	9e2fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc0203270:	00004697          	auipc	a3,0x4
ffffffffc0203274:	84868693          	addi	a3,a3,-1976 # ffffffffc0206ab8 <default_pmm_manager+0x3c0>
ffffffffc0203278:	00003617          	auipc	a2,0x3
ffffffffc020327c:	0d060613          	addi	a2,a2,208 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203280:	29c00593          	li	a1,668
ffffffffc0203284:	00003517          	auipc	a0,0x3
ffffffffc0203288:	5c450513          	addi	a0,a0,1476 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc020328c:	9c2fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0203290:	c07fe0ef          	jal	ra,ffffffffc0201e96 <pte2page.part.0>
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc0203294:	00003697          	auipc	a3,0x3
ffffffffc0203298:	7f468693          	addi	a3,a3,2036 # ffffffffc0206a88 <default_pmm_manager+0x390>
ffffffffc020329c:	00003617          	auipc	a2,0x3
ffffffffc02032a0:	0ac60613          	addi	a2,a2,172 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02032a4:	28800593          	li	a1,648
ffffffffc02032a8:	00003517          	auipc	a0,0x3
ffffffffc02032ac:	5a050513          	addi	a0,a0,1440 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02032b0:	99efd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 0);
ffffffffc02032b4:	00004697          	auipc	a3,0x4
ffffffffc02032b8:	9ac68693          	addi	a3,a3,-1620 # ffffffffc0206c60 <default_pmm_manager+0x568>
ffffffffc02032bc:	00003617          	auipc	a2,0x3
ffffffffc02032c0:	08c60613          	addi	a2,a2,140 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02032c4:	2a400593          	li	a1,676
ffffffffc02032c8:	00003517          	auipc	a0,0x3
ffffffffc02032cc:	58050513          	addi	a0,a0,1408 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02032d0:	97efd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc02032d4:	00004697          	auipc	a3,0x4
ffffffffc02032d8:	95c68693          	addi	a3,a3,-1700 # ffffffffc0206c30 <default_pmm_manager+0x538>
ffffffffc02032dc:	00003617          	auipc	a2,0x3
ffffffffc02032e0:	06c60613          	addi	a2,a2,108 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02032e4:	2a100593          	li	a1,673
ffffffffc02032e8:	00003517          	auipc	a0,0x3
ffffffffc02032ec:	56050513          	addi	a0,a0,1376 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02032f0:	95efd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 1);
ffffffffc02032f4:	00003697          	auipc	a3,0x3
ffffffffc02032f8:	7dc68693          	addi	a3,a3,2012 # ffffffffc0206ad0 <default_pmm_manager+0x3d8>
ffffffffc02032fc:	00003617          	auipc	a2,0x3
ffffffffc0203300:	04c60613          	addi	a2,a2,76 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203304:	2a000593          	li	a1,672
ffffffffc0203308:	00003517          	auipc	a0,0x3
ffffffffc020330c:	54050513          	addi	a0,a0,1344 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203310:	93efd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((*ptep & PTE_U) == 0);
ffffffffc0203314:	00004697          	auipc	a3,0x4
ffffffffc0203318:	93468693          	addi	a3,a3,-1740 # ffffffffc0206c48 <default_pmm_manager+0x550>
ffffffffc020331c:	00003617          	auipc	a2,0x3
ffffffffc0203320:	02c60613          	addi	a2,a2,44 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203324:	29d00593          	li	a1,669
ffffffffc0203328:	00003517          	auipc	a0,0x3
ffffffffc020332c:	52050513          	addi	a0,a0,1312 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203330:	91efd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 2);
ffffffffc0203334:	00004697          	auipc	a3,0x4
ffffffffc0203338:	8e468693          	addi	a3,a3,-1820 # ffffffffc0206c18 <default_pmm_manager+0x520>
ffffffffc020333c:	00003617          	auipc	a2,0x3
ffffffffc0203340:	00c60613          	addi	a2,a2,12 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203344:	29900593          	li	a1,665
ffffffffc0203348:	00003517          	auipc	a0,0x3
ffffffffc020334c:	50050513          	addi	a0,a0,1280 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203350:	8fefd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc0203354:	00003697          	auipc	a3,0x3
ffffffffc0203358:	7c468693          	addi	a3,a3,1988 # ffffffffc0206b18 <default_pmm_manager+0x420>
ffffffffc020335c:	00003617          	auipc	a2,0x3
ffffffffc0203360:	fec60613          	addi	a2,a2,-20 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203364:	29100593          	li	a1,657
ffffffffc0203368:	00003517          	auipc	a0,0x3
ffffffffc020336c:	4e050513          	addi	a0,a0,1248 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203370:	8defd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(*ptep & PTE_U);
ffffffffc0203374:	00004697          	auipc	a3,0x4
ffffffffc0203378:	81c68693          	addi	a3,a3,-2020 # ffffffffc0206b90 <default_pmm_manager+0x498>
ffffffffc020337c:	00003617          	auipc	a2,0x3
ffffffffc0203380:	fcc60613          	addi	a2,a2,-52 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203384:	29300593          	li	a1,659
ffffffffc0203388:	00003517          	auipc	a0,0x3
ffffffffc020338c:	4c050513          	addi	a0,a0,1216 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203390:	8befd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0203394:	00003697          	auipc	a3,0x3
ffffffffc0203398:	7c468693          	addi	a3,a3,1988 # ffffffffc0206b58 <default_pmm_manager+0x460>
ffffffffc020339c:	00003617          	auipc	a2,0x3
ffffffffc02033a0:	fac60613          	addi	a2,a2,-84 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02033a4:	29200593          	li	a1,658
ffffffffc02033a8:	00003517          	auipc	a0,0x3
ffffffffc02033ac:	4a050513          	addi	a0,a0,1184 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02033b0:	89efd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc02033b4:	00004697          	auipc	a3,0x4
ffffffffc02033b8:	83468693          	addi	a3,a3,-1996 # ffffffffc0206be8 <default_pmm_manager+0x4f0>
ffffffffc02033bc:	00003617          	auipc	a2,0x3
ffffffffc02033c0:	f8c60613          	addi	a2,a2,-116 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02033c4:	29800593          	li	a1,664
ffffffffc02033c8:	00003517          	auipc	a0,0x3
ffffffffc02033cc:	48050513          	addi	a0,a0,1152 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02033d0:	87efd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 1);
ffffffffc02033d4:	00003697          	auipc	a3,0x3
ffffffffc02033d8:	7fc68693          	addi	a3,a3,2044 # ffffffffc0206bd0 <default_pmm_manager+0x4d8>
ffffffffc02033dc:	00003617          	auipc	a2,0x3
ffffffffc02033e0:	f6c60613          	addi	a2,a2,-148 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02033e4:	29600593          	li	a1,662
ffffffffc02033e8:	00003517          	auipc	a0,0x3
ffffffffc02033ec:	46050513          	addi	a0,a0,1120 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02033f0:	85efd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc02033f4:	00003697          	auipc	a3,0x3
ffffffffc02033f8:	7bc68693          	addi	a3,a3,1980 # ffffffffc0206bb0 <default_pmm_manager+0x4b8>
ffffffffc02033fc:	00003617          	auipc	a2,0x3
ffffffffc0203400:	f4c60613          	addi	a2,a2,-180 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203404:	29500593          	li	a1,661
ffffffffc0203408:	00003517          	auipc	a0,0x3
ffffffffc020340c:	44050513          	addi	a0,a0,1088 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203410:	83efd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(*ptep & PTE_W);
ffffffffc0203414:	00003697          	auipc	a3,0x3
ffffffffc0203418:	78c68693          	addi	a3,a3,1932 # ffffffffc0206ba0 <default_pmm_manager+0x4a8>
ffffffffc020341c:	00003617          	auipc	a2,0x3
ffffffffc0203420:	f2c60613          	addi	a2,a2,-212 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203424:	29400593          	li	a1,660
ffffffffc0203428:	00003517          	auipc	a0,0x3
ffffffffc020342c:	42050513          	addi	a0,a0,1056 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203430:	81efd0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("physical memory does not contain the kernel");
ffffffffc0203434:	00003617          	auipc	a2,0x3
ffffffffc0203438:	4d460613          	addi	a2,a2,1236 # ffffffffc0206908 <default_pmm_manager+0x210>
ffffffffc020343c:	09200593          	li	a1,146
ffffffffc0203440:	00003517          	auipc	a0,0x3
ffffffffc0203444:	40850513          	addi	a0,a0,1032 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203448:	806fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(strlen((const char *)0x100) == 0);
ffffffffc020344c:	00004697          	auipc	a3,0x4
ffffffffc0203450:	a1c68693          	addi	a3,a3,-1508 # ffffffffc0206e68 <default_pmm_manager+0x770>
ffffffffc0203454:	00003617          	auipc	a2,0x3
ffffffffc0203458:	ef460613          	addi	a2,a2,-268 # ffffffffc0206348 <commands+0x7f0>
ffffffffc020345c:	2d000593          	li	a1,720
ffffffffc0203460:	00003517          	auipc	a0,0x3
ffffffffc0203464:	3e850513          	addi	a0,a0,1000 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203468:	fe7fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc020346c:	00004697          	auipc	a3,0x4
ffffffffc0203470:	9c468693          	addi	a3,a3,-1596 # ffffffffc0206e30 <default_pmm_manager+0x738>
ffffffffc0203474:	00003617          	auipc	a2,0x3
ffffffffc0203478:	ed460613          	addi	a2,a2,-300 # ffffffffc0206348 <commands+0x7f0>
ffffffffc020347c:	2cd00593          	li	a1,717
ffffffffc0203480:	00003517          	auipc	a0,0x3
ffffffffc0203484:	3c850513          	addi	a0,a0,968 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203488:	fc7fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p) == 2);
ffffffffc020348c:	00004697          	auipc	a3,0x4
ffffffffc0203490:	97468693          	addi	a3,a3,-1676 # ffffffffc0206e00 <default_pmm_manager+0x708>
ffffffffc0203494:	00003617          	auipc	a2,0x3
ffffffffc0203498:	eb460613          	addi	a2,a2,-332 # ffffffffc0206348 <commands+0x7f0>
ffffffffc020349c:	2c900593          	li	a1,713
ffffffffc02034a0:	00003517          	auipc	a0,0x3
ffffffffc02034a4:	3a850513          	addi	a0,a0,936 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02034a8:	fa7fc0ef          	jal	ra,ffffffffc020044e <__panic>
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc02034ac:	00003617          	auipc	a2,0x3
ffffffffc02034b0:	28460613          	addi	a2,a2,644 # ffffffffc0206730 <default_pmm_manager+0x38>
ffffffffc02034b4:	13200593          	li	a1,306
ffffffffc02034b8:	00003517          	auipc	a0,0x3
ffffffffc02034bc:	39050513          	addi	a0,a0,912 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02034c0:	f8ffc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc02034c4:	00003697          	auipc	a3,0x3
ffffffffc02034c8:	7e468693          	addi	a3,a3,2020 # ffffffffc0206ca8 <default_pmm_manager+0x5b0>
ffffffffc02034cc:	00003617          	auipc	a2,0x3
ffffffffc02034d0:	e7c60613          	addi	a2,a2,-388 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02034d4:	2af00593          	li	a1,687
ffffffffc02034d8:	00003517          	auipc	a0,0x3
ffffffffc02034dc:	37050513          	addi	a0,a0,880 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02034e0:	f6ffc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc02034e4:	00003697          	auipc	a3,0x3
ffffffffc02034e8:	79468693          	addi	a3,a3,1940 # ffffffffc0206c78 <default_pmm_manager+0x580>
ffffffffc02034ec:	00003617          	auipc	a2,0x3
ffffffffc02034f0:	e5c60613          	addi	a2,a2,-420 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02034f4:	2a700593          	li	a1,679
ffffffffc02034f8:	00003517          	auipc	a0,0x3
ffffffffc02034fc:	35050513          	addi	a0,a0,848 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203500:	f4ffc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc0203504:	00003697          	auipc	a3,0x3
ffffffffc0203508:	72c68693          	addi	a3,a3,1836 # ffffffffc0206c30 <default_pmm_manager+0x538>
ffffffffc020350c:	00003617          	auipc	a2,0x3
ffffffffc0203510:	e3c60613          	addi	a2,a2,-452 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203514:	2a500593          	li	a1,677
ffffffffc0203518:	00003517          	auipc	a0,0x3
ffffffffc020351c:	33050513          	addi	a0,a0,816 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203520:	f2ffc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va[0] == 0);
ffffffffc0203524:	00004697          	auipc	a3,0x4
ffffffffc0203528:	82468693          	addi	a3,a3,-2012 # ffffffffc0206d48 <default_pmm_manager+0x650>
ffffffffc020352c:	00003617          	auipc	a2,0x3
ffffffffc0203530:	e1c60613          	addi	a2,a2,-484 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203534:	2c200593          	li	a1,706
ffffffffc0203538:	00003517          	auipc	a0,0x3
ffffffffc020353c:	31050513          	addi	a0,a0,784 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203540:	f0ffc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc0203544:	00004697          	auipc	a3,0x4
ffffffffc0203548:	81c68693          	addi	a3,a3,-2020 # ffffffffc0206d60 <default_pmm_manager+0x668>
ffffffffc020354c:	00003617          	auipc	a2,0x3
ffffffffc0203550:	dfc60613          	addi	a2,a2,-516 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203554:	2c600593          	li	a1,710
ffffffffc0203558:	00003517          	auipc	a0,0x3
ffffffffc020355c:	2f050513          	addi	a0,a0,752 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203560:	eeffc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc0203564:	00004697          	auipc	a3,0x4
ffffffffc0203568:	85468693          	addi	a3,a3,-1964 # ffffffffc0206db8 <default_pmm_manager+0x6c0>
ffffffffc020356c:	00003617          	auipc	a2,0x3
ffffffffc0203570:	ddc60613          	addi	a2,a2,-548 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203574:	2c800593          	li	a1,712
ffffffffc0203578:	00003517          	auipc	a0,0x3
ffffffffc020357c:	2d050513          	addi	a0,a0,720 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203580:	ecffc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p) == 1);
ffffffffc0203584:	00004697          	auipc	a3,0x4
ffffffffc0203588:	81c68693          	addi	a3,a3,-2020 # ffffffffc0206da0 <default_pmm_manager+0x6a8>
ffffffffc020358c:	00003617          	auipc	a2,0x3
ffffffffc0203590:	dbc60613          	addi	a2,a2,-580 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203594:	2c700593          	li	a1,711
ffffffffc0203598:	00003517          	auipc	a0,0x3
ffffffffc020359c:	2b050513          	addi	a0,a0,688 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02035a0:	eaffc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc02035a4:	00003697          	auipc	a3,0x3
ffffffffc02035a8:	70468693          	addi	a3,a3,1796 # ffffffffc0206ca8 <default_pmm_manager+0x5b0>
ffffffffc02035ac:	00003617          	auipc	a2,0x3
ffffffffc02035b0:	d9c60613          	addi	a2,a2,-612 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02035b4:	2d900593          	li	a1,729
ffffffffc02035b8:	00003517          	auipc	a0,0x3
ffffffffc02035bc:	29050513          	addi	a0,a0,656 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02035c0:	e8ffc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc02035c4:	00003697          	auipc	a3,0x3
ffffffffc02035c8:	59468693          	addi	a3,a3,1428 # ffffffffc0206b58 <default_pmm_manager+0x460>
ffffffffc02035cc:	00003617          	auipc	a2,0x3
ffffffffc02035d0:	d7c60613          	addi	a2,a2,-644 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02035d4:	29b00593          	li	a1,667
ffffffffc02035d8:	00003517          	auipc	a0,0x3
ffffffffc02035dc:	27050513          	addi	a0,a0,624 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02035e0:	e6ffc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc02035e4:	00003697          	auipc	a3,0x3
ffffffffc02035e8:	64c68693          	addi	a3,a3,1612 # ffffffffc0206c30 <default_pmm_manager+0x538>
ffffffffc02035ec:	00003617          	auipc	a2,0x3
ffffffffc02035f0:	d5c60613          	addi	a2,a2,-676 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02035f4:	29a00593          	li	a1,666
ffffffffc02035f8:	00003517          	auipc	a0,0x3
ffffffffc02035fc:	25050513          	addi	a0,a0,592 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc0203600:	e4ffc0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc0203604:	00003617          	auipc	a2,0x3
ffffffffc0203608:	18460613          	addi	a2,a2,388 # ffffffffc0206788 <default_pmm_manager+0x90>
ffffffffc020360c:	07100593          	li	a1,113
ffffffffc0203610:	00003517          	auipc	a0,0x3
ffffffffc0203614:	14850513          	addi	a0,a0,328 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc0203618:	e37fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020361c <pgdir_alloc_page>:
{
ffffffffc020361c:	7179                	addi	sp,sp,-48
ffffffffc020361e:	ec26                	sd	s1,24(sp)
ffffffffc0203620:	e84a                	sd	s2,16(sp)
ffffffffc0203622:	e052                	sd	s4,0(sp)
ffffffffc0203624:	f406                	sd	ra,40(sp)
ffffffffc0203626:	f022                	sd	s0,32(sp)
ffffffffc0203628:	e44e                	sd	s3,8(sp)
ffffffffc020362a:	8a2a                	mv	s4,a0
ffffffffc020362c:	84ae                	mv	s1,a1
ffffffffc020362e:	8932                	mv	s2,a2
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0203630:	100027f3          	csrr	a5,sstatus
ffffffffc0203634:	8b89                	andi	a5,a5,2
        page = pmm_manager->alloc_pages(n);
ffffffffc0203636:	000ae997          	auipc	s3,0xae
ffffffffc020363a:	fd298993          	addi	s3,s3,-46 # ffffffffc02b1608 <pmm_manager>
ffffffffc020363e:	ef8d                	bnez	a5,ffffffffc0203678 <pgdir_alloc_page+0x5c>
ffffffffc0203640:	0009b783          	ld	a5,0(s3)
ffffffffc0203644:	4505                	li	a0,1
ffffffffc0203646:	6f9c                	ld	a5,24(a5)
ffffffffc0203648:	9782                	jalr	a5
ffffffffc020364a:	842a                	mv	s0,a0
    if (page != NULL)
ffffffffc020364c:	cc09                	beqz	s0,ffffffffc0203666 <pgdir_alloc_page+0x4a>
        if (page_insert(pgdir, page, la, perm) != 0)
ffffffffc020364e:	86ca                	mv	a3,s2
ffffffffc0203650:	8626                	mv	a2,s1
ffffffffc0203652:	85a2                	mv	a1,s0
ffffffffc0203654:	8552                	mv	a0,s4
ffffffffc0203656:	febfe0ef          	jal	ra,ffffffffc0202640 <page_insert>
ffffffffc020365a:	e915                	bnez	a0,ffffffffc020368e <pgdir_alloc_page+0x72>
        assert(page_ref(page) == 1);
ffffffffc020365c:	4018                	lw	a4,0(s0)
        page->pra_vaddr = la;
ffffffffc020365e:	fc04                	sd	s1,56(s0)
        assert(page_ref(page) == 1);
ffffffffc0203660:	4785                	li	a5,1
ffffffffc0203662:	04f71e63          	bne	a4,a5,ffffffffc02036be <pgdir_alloc_page+0xa2>
}
ffffffffc0203666:	70a2                	ld	ra,40(sp)
ffffffffc0203668:	8522                	mv	a0,s0
ffffffffc020366a:	7402                	ld	s0,32(sp)
ffffffffc020366c:	64e2                	ld	s1,24(sp)
ffffffffc020366e:	6942                	ld	s2,16(sp)
ffffffffc0203670:	69a2                	ld	s3,8(sp)
ffffffffc0203672:	6a02                	ld	s4,0(sp)
ffffffffc0203674:	6145                	addi	sp,sp,48
ffffffffc0203676:	8082                	ret
        intr_disable();
ffffffffc0203678:	afcfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc020367c:	0009b783          	ld	a5,0(s3)
ffffffffc0203680:	4505                	li	a0,1
ffffffffc0203682:	6f9c                	ld	a5,24(a5)
ffffffffc0203684:	9782                	jalr	a5
ffffffffc0203686:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0203688:	ae6fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020368c:	b7c1                	j	ffffffffc020364c <pgdir_alloc_page+0x30>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020368e:	100027f3          	csrr	a5,sstatus
ffffffffc0203692:	8b89                	andi	a5,a5,2
ffffffffc0203694:	eb89                	bnez	a5,ffffffffc02036a6 <pgdir_alloc_page+0x8a>
        pmm_manager->free_pages(base, n);
ffffffffc0203696:	0009b783          	ld	a5,0(s3)
ffffffffc020369a:	8522                	mv	a0,s0
ffffffffc020369c:	4585                	li	a1,1
ffffffffc020369e:	739c                	ld	a5,32(a5)
            return NULL;
ffffffffc02036a0:	4401                	li	s0,0
        pmm_manager->free_pages(base, n);
ffffffffc02036a2:	9782                	jalr	a5
    if (flag)
ffffffffc02036a4:	b7c9                	j	ffffffffc0203666 <pgdir_alloc_page+0x4a>
        intr_disable();
ffffffffc02036a6:	acefd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc02036aa:	0009b783          	ld	a5,0(s3)
ffffffffc02036ae:	8522                	mv	a0,s0
ffffffffc02036b0:	4585                	li	a1,1
ffffffffc02036b2:	739c                	ld	a5,32(a5)
            return NULL;
ffffffffc02036b4:	4401                	li	s0,0
        pmm_manager->free_pages(base, n);
ffffffffc02036b6:	9782                	jalr	a5
        intr_enable();
ffffffffc02036b8:	ab6fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02036bc:	b76d                	j	ffffffffc0203666 <pgdir_alloc_page+0x4a>
        assert(page_ref(page) == 1);
ffffffffc02036be:	00003697          	auipc	a3,0x3
ffffffffc02036c2:	7f268693          	addi	a3,a3,2034 # ffffffffc0206eb0 <default_pmm_manager+0x7b8>
ffffffffc02036c6:	00003617          	auipc	a2,0x3
ffffffffc02036ca:	c8260613          	addi	a2,a2,-894 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02036ce:	26600593          	li	a1,614
ffffffffc02036d2:	00003517          	auipc	a0,0x3
ffffffffc02036d6:	17650513          	addi	a0,a0,374 # ffffffffc0206848 <default_pmm_manager+0x150>
ffffffffc02036da:	d75fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02036de <check_vma_overlap.part.0>:
    return vma;
}

// check_vma_overlap - check if vma1 overlaps vma2 ?
static inline void
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc02036de:	1141                	addi	sp,sp,-16
{
    assert(prev->vm_start < prev->vm_end);
    assert(prev->vm_end <= next->vm_start);
    assert(next->vm_start < next->vm_end);
ffffffffc02036e0:	00003697          	auipc	a3,0x3
ffffffffc02036e4:	7e868693          	addi	a3,a3,2024 # ffffffffc0206ec8 <default_pmm_manager+0x7d0>
ffffffffc02036e8:	00003617          	auipc	a2,0x3
ffffffffc02036ec:	c6060613          	addi	a2,a2,-928 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02036f0:	07400593          	li	a1,116
ffffffffc02036f4:	00003517          	auipc	a0,0x3
ffffffffc02036f8:	7f450513          	addi	a0,a0,2036 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc02036fc:	e406                	sd	ra,8(sp)
    assert(next->vm_start < next->vm_end);
ffffffffc02036fe:	d51fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203702 <mm_create>:
{
ffffffffc0203702:	1141                	addi	sp,sp,-16
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203704:	04000513          	li	a0,64
{
ffffffffc0203708:	e406                	sd	ra,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc020370a:	dcafe0ef          	jal	ra,ffffffffc0201cd4 <kmalloc>
    if (mm != NULL)
ffffffffc020370e:	cd19                	beqz	a0,ffffffffc020372c <mm_create+0x2a>
    elm->prev = elm->next = elm;
ffffffffc0203710:	e508                	sd	a0,8(a0)
ffffffffc0203712:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc0203714:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc0203718:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc020371c:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc0203720:	02053423          	sd	zero,40(a0)
}

static inline void
set_mm_count(struct mm_struct *mm, int val)
{
    mm->mm_count = val;
ffffffffc0203724:	02052823          	sw	zero,48(a0)
typedef volatile bool lock_t;

static inline void
lock_init(lock_t *lock)
{
    *lock = 0;
ffffffffc0203728:	02053c23          	sd	zero,56(a0)
}
ffffffffc020372c:	60a2                	ld	ra,8(sp)
ffffffffc020372e:	0141                	addi	sp,sp,16
ffffffffc0203730:	8082                	ret

ffffffffc0203732 <find_vma>:
{
ffffffffc0203732:	86aa                	mv	a3,a0
    if (mm != NULL)
ffffffffc0203734:	c505                	beqz	a0,ffffffffc020375c <find_vma+0x2a>
        vma = mm->mmap_cache;
ffffffffc0203736:	6908                	ld	a0,16(a0)
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc0203738:	c501                	beqz	a0,ffffffffc0203740 <find_vma+0xe>
ffffffffc020373a:	651c                	ld	a5,8(a0)
ffffffffc020373c:	02f5f263          	bgeu	a1,a5,ffffffffc0203760 <find_vma+0x2e>
    return listelm->next;
ffffffffc0203740:	669c                	ld	a5,8(a3)
            while ((le = list_next(le)) != list)
ffffffffc0203742:	00f68d63          	beq	a3,a5,ffffffffc020375c <find_vma+0x2a>
                if (vma->vm_start <= addr && addr < vma->vm_end)
ffffffffc0203746:	fe87b703          	ld	a4,-24(a5)
ffffffffc020374a:	00e5e663          	bltu	a1,a4,ffffffffc0203756 <find_vma+0x24>
ffffffffc020374e:	ff07b703          	ld	a4,-16(a5)
ffffffffc0203752:	00e5ec63          	bltu	a1,a4,ffffffffc020376a <find_vma+0x38>
ffffffffc0203756:	679c                	ld	a5,8(a5)
            while ((le = list_next(le)) != list)
ffffffffc0203758:	fef697e3          	bne	a3,a5,ffffffffc0203746 <find_vma+0x14>
    struct vma_struct *vma = NULL;
ffffffffc020375c:	4501                	li	a0,0
}
ffffffffc020375e:	8082                	ret
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc0203760:	691c                	ld	a5,16(a0)
ffffffffc0203762:	fcf5ffe3          	bgeu	a1,a5,ffffffffc0203740 <find_vma+0xe>
            mm->mmap_cache = vma;
ffffffffc0203766:	ea88                	sd	a0,16(a3)
ffffffffc0203768:	8082                	ret
                vma = le2vma(le, list_link);
ffffffffc020376a:	fe078513          	addi	a0,a5,-32
            mm->mmap_cache = vma;
ffffffffc020376e:	ea88                	sd	a0,16(a3)
ffffffffc0203770:	8082                	ret

ffffffffc0203772 <insert_vma_struct>:
}

// insert_vma_struct -insert vma in mm's list link
void insert_vma_struct(struct mm_struct *mm, struct vma_struct *vma)
{
    assert(vma->vm_start < vma->vm_end);
ffffffffc0203772:	6590                	ld	a2,8(a1)
ffffffffc0203774:	0105b803          	ld	a6,16(a1)
{
ffffffffc0203778:	1141                	addi	sp,sp,-16
ffffffffc020377a:	e406                	sd	ra,8(sp)
ffffffffc020377c:	87aa                	mv	a5,a0
    assert(vma->vm_start < vma->vm_end);
ffffffffc020377e:	01066763          	bltu	a2,a6,ffffffffc020378c <insert_vma_struct+0x1a>
ffffffffc0203782:	a085                	j	ffffffffc02037e2 <insert_vma_struct+0x70>

    list_entry_t *le = list;
    while ((le = list_next(le)) != list)
    {
        struct vma_struct *mmap_prev = le2vma(le, list_link);
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc0203784:	fe87b703          	ld	a4,-24(a5)
ffffffffc0203788:	04e66863          	bltu	a2,a4,ffffffffc02037d8 <insert_vma_struct+0x66>
ffffffffc020378c:	86be                	mv	a3,a5
ffffffffc020378e:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != list)
ffffffffc0203790:	fef51ae3          	bne	a0,a5,ffffffffc0203784 <insert_vma_struct+0x12>
    }

    le_next = list_next(le_prev);

    /* check overlap */
    if (le_prev != list)
ffffffffc0203794:	02a68463          	beq	a3,a0,ffffffffc02037bc <insert_vma_struct+0x4a>
    {
        check_vma_overlap(le2vma(le_prev, list_link), vma);
ffffffffc0203798:	ff06b703          	ld	a4,-16(a3)
    assert(prev->vm_start < prev->vm_end);
ffffffffc020379c:	fe86b883          	ld	a7,-24(a3)
ffffffffc02037a0:	08e8f163          	bgeu	a7,a4,ffffffffc0203822 <insert_vma_struct+0xb0>
    assert(prev->vm_end <= next->vm_start);
ffffffffc02037a4:	04e66f63          	bltu	a2,a4,ffffffffc0203802 <insert_vma_struct+0x90>
    }
    if (le_next != list)
ffffffffc02037a8:	00f50a63          	beq	a0,a5,ffffffffc02037bc <insert_vma_struct+0x4a>
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc02037ac:	fe87b703          	ld	a4,-24(a5)
    assert(prev->vm_end <= next->vm_start);
ffffffffc02037b0:	05076963          	bltu	a4,a6,ffffffffc0203802 <insert_vma_struct+0x90>
    assert(next->vm_start < next->vm_end);
ffffffffc02037b4:	ff07b603          	ld	a2,-16(a5)
ffffffffc02037b8:	02c77363          	bgeu	a4,a2,ffffffffc02037de <insert_vma_struct+0x6c>
    }

    vma->vm_mm = mm;
    list_add_after(le_prev, &(vma->list_link));

    mm->map_count++;
ffffffffc02037bc:	5118                	lw	a4,32(a0)
    vma->vm_mm = mm;
ffffffffc02037be:	e188                	sd	a0,0(a1)
    list_add_after(le_prev, &(vma->list_link));
ffffffffc02037c0:	02058613          	addi	a2,a1,32
    prev->next = next->prev = elm;
ffffffffc02037c4:	e390                	sd	a2,0(a5)
ffffffffc02037c6:	e690                	sd	a2,8(a3)
}
ffffffffc02037c8:	60a2                	ld	ra,8(sp)
    elm->next = next;
ffffffffc02037ca:	f59c                	sd	a5,40(a1)
    elm->prev = prev;
ffffffffc02037cc:	f194                	sd	a3,32(a1)
    mm->map_count++;
ffffffffc02037ce:	0017079b          	addiw	a5,a4,1
ffffffffc02037d2:	d11c                	sw	a5,32(a0)
}
ffffffffc02037d4:	0141                	addi	sp,sp,16
ffffffffc02037d6:	8082                	ret
    if (le_prev != list)
ffffffffc02037d8:	fca690e3          	bne	a3,a0,ffffffffc0203798 <insert_vma_struct+0x26>
ffffffffc02037dc:	bfd1                	j	ffffffffc02037b0 <insert_vma_struct+0x3e>
ffffffffc02037de:	f01ff0ef          	jal	ra,ffffffffc02036de <check_vma_overlap.part.0>
    assert(vma->vm_start < vma->vm_end);
ffffffffc02037e2:	00003697          	auipc	a3,0x3
ffffffffc02037e6:	71668693          	addi	a3,a3,1814 # ffffffffc0206ef8 <default_pmm_manager+0x800>
ffffffffc02037ea:	00003617          	auipc	a2,0x3
ffffffffc02037ee:	b5e60613          	addi	a2,a2,-1186 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02037f2:	07a00593          	li	a1,122
ffffffffc02037f6:	00003517          	auipc	a0,0x3
ffffffffc02037fa:	6f250513          	addi	a0,a0,1778 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc02037fe:	c51fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(prev->vm_end <= next->vm_start);
ffffffffc0203802:	00003697          	auipc	a3,0x3
ffffffffc0203806:	73668693          	addi	a3,a3,1846 # ffffffffc0206f38 <default_pmm_manager+0x840>
ffffffffc020380a:	00003617          	auipc	a2,0x3
ffffffffc020380e:	b3e60613          	addi	a2,a2,-1218 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203812:	07300593          	li	a1,115
ffffffffc0203816:	00003517          	auipc	a0,0x3
ffffffffc020381a:	6d250513          	addi	a0,a0,1746 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc020381e:	c31fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(prev->vm_start < prev->vm_end);
ffffffffc0203822:	00003697          	auipc	a3,0x3
ffffffffc0203826:	6f668693          	addi	a3,a3,1782 # ffffffffc0206f18 <default_pmm_manager+0x820>
ffffffffc020382a:	00003617          	auipc	a2,0x3
ffffffffc020382e:	b1e60613          	addi	a2,a2,-1250 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203832:	07200593          	li	a1,114
ffffffffc0203836:	00003517          	auipc	a0,0x3
ffffffffc020383a:	6b250513          	addi	a0,a0,1714 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc020383e:	c11fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203842 <mm_destroy>:

// mm_destroy - free mm and mm internal fields
void mm_destroy(struct mm_struct *mm)
{
    assert(mm_count(mm) == 0);
ffffffffc0203842:	591c                	lw	a5,48(a0)
{
ffffffffc0203844:	1141                	addi	sp,sp,-16
ffffffffc0203846:	e406                	sd	ra,8(sp)
ffffffffc0203848:	e022                	sd	s0,0(sp)
    assert(mm_count(mm) == 0);
ffffffffc020384a:	e78d                	bnez	a5,ffffffffc0203874 <mm_destroy+0x32>
ffffffffc020384c:	842a                	mv	s0,a0
    return listelm->next;
ffffffffc020384e:	6508                	ld	a0,8(a0)

    list_entry_t *list = &(mm->mmap_list), *le;
    while ((le = list_next(list)) != list)
ffffffffc0203850:	00a40c63          	beq	s0,a0,ffffffffc0203868 <mm_destroy+0x26>
    __list_del(listelm->prev, listelm->next);
ffffffffc0203854:	6118                	ld	a4,0(a0)
ffffffffc0203856:	651c                	ld	a5,8(a0)
    {
        list_del(le);
        kfree(le2vma(le, list_link)); // kfree vma
ffffffffc0203858:	1501                	addi	a0,a0,-32
    prev->next = next;
ffffffffc020385a:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc020385c:	e398                	sd	a4,0(a5)
ffffffffc020385e:	d26fe0ef          	jal	ra,ffffffffc0201d84 <kfree>
    return listelm->next;
ffffffffc0203862:	6408                	ld	a0,8(s0)
    while ((le = list_next(list)) != list)
ffffffffc0203864:	fea418e3          	bne	s0,a0,ffffffffc0203854 <mm_destroy+0x12>
    }
    kfree(mm); // kfree mm
ffffffffc0203868:	8522                	mv	a0,s0
    mm = NULL;
}
ffffffffc020386a:	6402                	ld	s0,0(sp)
ffffffffc020386c:	60a2                	ld	ra,8(sp)
ffffffffc020386e:	0141                	addi	sp,sp,16
    kfree(mm); // kfree mm
ffffffffc0203870:	d14fe06f          	j	ffffffffc0201d84 <kfree>
    assert(mm_count(mm) == 0);
ffffffffc0203874:	00003697          	auipc	a3,0x3
ffffffffc0203878:	6e468693          	addi	a3,a3,1764 # ffffffffc0206f58 <default_pmm_manager+0x860>
ffffffffc020387c:	00003617          	auipc	a2,0x3
ffffffffc0203880:	acc60613          	addi	a2,a2,-1332 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203884:	09e00593          	li	a1,158
ffffffffc0203888:	00003517          	auipc	a0,0x3
ffffffffc020388c:	66050513          	addi	a0,a0,1632 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc0203890:	bbffc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203894 <mm_map>:

int mm_map(struct mm_struct *mm, uintptr_t addr, size_t len, uint32_t vm_flags,
           struct vma_struct **vma_store)
{
ffffffffc0203894:	7139                	addi	sp,sp,-64
ffffffffc0203896:	f822                	sd	s0,48(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc0203898:	6405                	lui	s0,0x1
ffffffffc020389a:	147d                	addi	s0,s0,-1
ffffffffc020389c:	77fd                	lui	a5,0xfffff
ffffffffc020389e:	9622                	add	a2,a2,s0
ffffffffc02038a0:	962e                	add	a2,a2,a1
{
ffffffffc02038a2:	f426                	sd	s1,40(sp)
ffffffffc02038a4:	fc06                	sd	ra,56(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc02038a6:	00f5f4b3          	and	s1,a1,a5
{
ffffffffc02038aa:	f04a                	sd	s2,32(sp)
ffffffffc02038ac:	ec4e                	sd	s3,24(sp)
ffffffffc02038ae:	e852                	sd	s4,16(sp)
ffffffffc02038b0:	e456                	sd	s5,8(sp)
    if (!USER_ACCESS(start, end))
ffffffffc02038b2:	002005b7          	lui	a1,0x200
ffffffffc02038b6:	00f67433          	and	s0,a2,a5
ffffffffc02038ba:	06b4e363          	bltu	s1,a1,ffffffffc0203920 <mm_map+0x8c>
ffffffffc02038be:	0684f163          	bgeu	s1,s0,ffffffffc0203920 <mm_map+0x8c>
ffffffffc02038c2:	4785                	li	a5,1
ffffffffc02038c4:	07fe                	slli	a5,a5,0x1f
ffffffffc02038c6:	0487ed63          	bltu	a5,s0,ffffffffc0203920 <mm_map+0x8c>
ffffffffc02038ca:	89aa                	mv	s3,a0
    {
        return -E_INVAL;
    }

    assert(mm != NULL);
ffffffffc02038cc:	cd21                	beqz	a0,ffffffffc0203924 <mm_map+0x90>

    int ret = -E_INVAL;

    struct vma_struct *vma;
    if ((vma = find_vma(mm, start)) != NULL && end > vma->vm_start)
ffffffffc02038ce:	85a6                	mv	a1,s1
ffffffffc02038d0:	8ab6                	mv	s5,a3
ffffffffc02038d2:	8a3a                	mv	s4,a4
ffffffffc02038d4:	e5fff0ef          	jal	ra,ffffffffc0203732 <find_vma>
ffffffffc02038d8:	c501                	beqz	a0,ffffffffc02038e0 <mm_map+0x4c>
ffffffffc02038da:	651c                	ld	a5,8(a0)
ffffffffc02038dc:	0487e263          	bltu	a5,s0,ffffffffc0203920 <mm_map+0x8c>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc02038e0:	03000513          	li	a0,48
ffffffffc02038e4:	bf0fe0ef          	jal	ra,ffffffffc0201cd4 <kmalloc>
ffffffffc02038e8:	892a                	mv	s2,a0
    {
        goto out;
    }
    ret = -E_NO_MEM;
ffffffffc02038ea:	5571                	li	a0,-4
    if (vma != NULL)
ffffffffc02038ec:	02090163          	beqz	s2,ffffffffc020390e <mm_map+0x7a>

    if ((vma = vma_create(start, end, vm_flags)) == NULL)
    {
        goto out;
    }
    insert_vma_struct(mm, vma);
ffffffffc02038f0:	854e                	mv	a0,s3
        vma->vm_start = vm_start;
ffffffffc02038f2:	00993423          	sd	s1,8(s2)
        vma->vm_end = vm_end;
ffffffffc02038f6:	00893823          	sd	s0,16(s2)
        vma->vm_flags = vm_flags;
ffffffffc02038fa:	01592c23          	sw	s5,24(s2)
    insert_vma_struct(mm, vma);
ffffffffc02038fe:	85ca                	mv	a1,s2
ffffffffc0203900:	e73ff0ef          	jal	ra,ffffffffc0203772 <insert_vma_struct>
    if (vma_store != NULL)
    {
        *vma_store = vma;
    }
    ret = 0;
ffffffffc0203904:	4501                	li	a0,0
    if (vma_store != NULL)
ffffffffc0203906:	000a0463          	beqz	s4,ffffffffc020390e <mm_map+0x7a>
        *vma_store = vma;
ffffffffc020390a:	012a3023          	sd	s2,0(s4)

out:
    return ret;
}
ffffffffc020390e:	70e2                	ld	ra,56(sp)
ffffffffc0203910:	7442                	ld	s0,48(sp)
ffffffffc0203912:	74a2                	ld	s1,40(sp)
ffffffffc0203914:	7902                	ld	s2,32(sp)
ffffffffc0203916:	69e2                	ld	s3,24(sp)
ffffffffc0203918:	6a42                	ld	s4,16(sp)
ffffffffc020391a:	6aa2                	ld	s5,8(sp)
ffffffffc020391c:	6121                	addi	sp,sp,64
ffffffffc020391e:	8082                	ret
        return -E_INVAL;
ffffffffc0203920:	5575                	li	a0,-3
ffffffffc0203922:	b7f5                	j	ffffffffc020390e <mm_map+0x7a>
    assert(mm != NULL);
ffffffffc0203924:	00003697          	auipc	a3,0x3
ffffffffc0203928:	64c68693          	addi	a3,a3,1612 # ffffffffc0206f70 <default_pmm_manager+0x878>
ffffffffc020392c:	00003617          	auipc	a2,0x3
ffffffffc0203930:	a1c60613          	addi	a2,a2,-1508 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203934:	0b300593          	li	a1,179
ffffffffc0203938:	00003517          	auipc	a0,0x3
ffffffffc020393c:	5b050513          	addi	a0,a0,1456 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc0203940:	b0ffc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203944 <dup_mmap>:

//lab5 function3  2510720
//复制父进程的 VMA 和对应的页面映射
int
dup_mmap(struct mm_struct* to, struct mm_struct* from)
{
ffffffffc0203944:	7139                	addi	sp,sp,-64
ffffffffc0203946:	f822                	sd	s0,48(sp)
    return listelm->prev;
ffffffffc0203948:	6180                	ld	s0,0(a1)
ffffffffc020394a:	fc06                	sd	ra,56(sp)
ffffffffc020394c:	f426                	sd	s1,40(sp)
ffffffffc020394e:	f04a                	sd	s2,32(sp)
ffffffffc0203950:	ec4e                	sd	s3,24(sp)
ffffffffc0203952:	e852                	sd	s4,16(sp)
ffffffffc0203954:	e456                	sd	s5,8(sp)
    list_entry_t* head = &from->mmap_list;

    for (list_entry_t* entry = list_prev(head); entry != head;
ffffffffc0203956:	06858363          	beq	a1,s0,ffffffffc02039bc <dup_mmap+0x78>
ffffffffc020395a:	84ae                	mv	s1,a1
ffffffffc020395c:	892a                	mv	s2,a0
ffffffffc020395e:	a03d                	j	ffffffffc020398c <dup_mmap+0x48>
        vma->vm_start = vm_start;
ffffffffc0203960:	0157b423          	sd	s5,8(a5) # fffffffffffff008 <end+0x3fd4d9d4>
        vma->vm_end = vm_end;
ffffffffc0203964:	0147b823          	sd	s4,16(a5)
        vma->vm_flags = vm_flags;
ffffffffc0203968:	0137ac23          	sw	s3,24(a5)
        {
            return -E_NO_MEM;
        }

        // 先登记区间，复制中途失败时可以按 VMA 回收已建立的映射。
        insert_vma_struct(to, dst);
ffffffffc020396c:	e07ff0ef          	jal	ra,ffffffffc0203772 <insert_vma_struct>

        int ret = copy_range(to->pgdir, from->pgdir,
ffffffffc0203970:	ff043683          	ld	a3,-16(s0) # ff0 <_binary_obj___user_faultread_out_size-0x9310>
ffffffffc0203974:	fe843603          	ld	a2,-24(s0)
ffffffffc0203978:	6c8c                	ld	a1,24(s1)
ffffffffc020397a:	01893503          	ld	a0,24(s2)
ffffffffc020397e:	4701                	li	a4,0
ffffffffc0203980:	dcffe0ef          	jal	ra,ffffffffc020274e <copy_range>
            src->vm_start, src->vm_end, 0);
        if (ret != 0)
ffffffffc0203984:	e11d                	bnez	a0,ffffffffc02039aa <dup_mmap+0x66>
ffffffffc0203986:	6000                	ld	s0,0(s0)
    for (list_entry_t* entry = list_prev(head); entry != head;
ffffffffc0203988:	02848a63          	beq	s1,s0,ffffffffc02039bc <dup_mmap+0x78>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc020398c:	03000513          	li	a0,48
            vma_create(src->vm_start, src->vm_end, src->vm_flags);
ffffffffc0203990:	fe843a83          	ld	s5,-24(s0)
ffffffffc0203994:	ff043a03          	ld	s4,-16(s0)
ffffffffc0203998:	ff842983          	lw	s3,-8(s0)
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc020399c:	b38fe0ef          	jal	ra,ffffffffc0201cd4 <kmalloc>
ffffffffc02039a0:	87aa                	mv	a5,a0
        insert_vma_struct(to, dst);
ffffffffc02039a2:	85be                	mv	a1,a5
ffffffffc02039a4:	854a                	mv	a0,s2
    if (vma != NULL)
ffffffffc02039a6:	ffcd                	bnez	a5,ffffffffc0203960 <dup_mmap+0x1c>
            return -E_NO_MEM;
ffffffffc02039a8:	5571                	li	a0,-4
            return ret;
        }
    }

    return 0;
}
ffffffffc02039aa:	70e2                	ld	ra,56(sp)
ffffffffc02039ac:	7442                	ld	s0,48(sp)
ffffffffc02039ae:	74a2                	ld	s1,40(sp)
ffffffffc02039b0:	7902                	ld	s2,32(sp)
ffffffffc02039b2:	69e2                	ld	s3,24(sp)
ffffffffc02039b4:	6a42                	ld	s4,16(sp)
ffffffffc02039b6:	6aa2                	ld	s5,8(sp)
ffffffffc02039b8:	6121                	addi	sp,sp,64
ffffffffc02039ba:	8082                	ret
    return 0;
ffffffffc02039bc:	4501                	li	a0,0
ffffffffc02039be:	b7f5                	j	ffffffffc02039aa <dup_mmap+0x66>

ffffffffc02039c0 <exit_mmap>:

void exit_mmap(struct mm_struct *mm)
{
ffffffffc02039c0:	1101                	addi	sp,sp,-32
ffffffffc02039c2:	ec06                	sd	ra,24(sp)
ffffffffc02039c4:	e822                	sd	s0,16(sp)
ffffffffc02039c6:	e426                	sd	s1,8(sp)
ffffffffc02039c8:	e04a                	sd	s2,0(sp)
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc02039ca:	c531                	beqz	a0,ffffffffc0203a16 <exit_mmap+0x56>
ffffffffc02039cc:	591c                	lw	a5,48(a0)
ffffffffc02039ce:	84aa                	mv	s1,a0
ffffffffc02039d0:	e3b9                	bnez	a5,ffffffffc0203a16 <exit_mmap+0x56>
    return listelm->next;
ffffffffc02039d2:	6500                	ld	s0,8(a0)
    pde_t *pgdir = mm->pgdir;
ffffffffc02039d4:	01853903          	ld	s2,24(a0)
    list_entry_t *list = &(mm->mmap_list), *le = list;
    while ((le = list_next(le)) != list)
ffffffffc02039d8:	02850663          	beq	a0,s0,ffffffffc0203a04 <exit_mmap+0x44>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        unmap_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc02039dc:	ff043603          	ld	a2,-16(s0)
ffffffffc02039e0:	fe843583          	ld	a1,-24(s0)
ffffffffc02039e4:	854a                	mv	a0,s2
ffffffffc02039e6:	801fe0ef          	jal	ra,ffffffffc02021e6 <unmap_range>
ffffffffc02039ea:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc02039ec:	fe8498e3          	bne	s1,s0,ffffffffc02039dc <exit_mmap+0x1c>
ffffffffc02039f0:	6400                	ld	s0,8(s0)
    }
    while ((le = list_next(le)) != list)
ffffffffc02039f2:	00848c63          	beq	s1,s0,ffffffffc0203a0a <exit_mmap+0x4a>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        exit_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc02039f6:	ff043603          	ld	a2,-16(s0)
ffffffffc02039fa:	fe843583          	ld	a1,-24(s0)
ffffffffc02039fe:	854a                	mv	a0,s2
ffffffffc0203a00:	92dfe0ef          	jal	ra,ffffffffc020232c <exit_range>
ffffffffc0203a04:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0203a06:	fe8498e3          	bne	s1,s0,ffffffffc02039f6 <exit_mmap+0x36>
    }
}
ffffffffc0203a0a:	60e2                	ld	ra,24(sp)
ffffffffc0203a0c:	6442                	ld	s0,16(sp)
ffffffffc0203a0e:	64a2                	ld	s1,8(sp)
ffffffffc0203a10:	6902                	ld	s2,0(sp)
ffffffffc0203a12:	6105                	addi	sp,sp,32
ffffffffc0203a14:	8082                	ret
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc0203a16:	00003697          	auipc	a3,0x3
ffffffffc0203a1a:	56a68693          	addi	a3,a3,1386 # ffffffffc0206f80 <default_pmm_manager+0x888>
ffffffffc0203a1e:	00003617          	auipc	a2,0x3
ffffffffc0203a22:	92a60613          	addi	a2,a2,-1750 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203a26:	0f000593          	li	a1,240
ffffffffc0203a2a:	00003517          	auipc	a0,0x3
ffffffffc0203a2e:	4be50513          	addi	a0,a0,1214 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc0203a32:	a1dfc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203a36 <vmm_init>:
}

// vmm_init - initialize virtual memory management
//          - now just call check_vmm to check correctness of vmm
void vmm_init(void)
{
ffffffffc0203a36:	7139                	addi	sp,sp,-64
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203a38:	04000513          	li	a0,64
{
ffffffffc0203a3c:	fc06                	sd	ra,56(sp)
ffffffffc0203a3e:	f822                	sd	s0,48(sp)
ffffffffc0203a40:	f426                	sd	s1,40(sp)
ffffffffc0203a42:	f04a                	sd	s2,32(sp)
ffffffffc0203a44:	ec4e                	sd	s3,24(sp)
ffffffffc0203a46:	e852                	sd	s4,16(sp)
ffffffffc0203a48:	e456                	sd	s5,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203a4a:	a8afe0ef          	jal	ra,ffffffffc0201cd4 <kmalloc>
    if (mm != NULL)
ffffffffc0203a4e:	2e050663          	beqz	a0,ffffffffc0203d3a <vmm_init+0x304>
ffffffffc0203a52:	84aa                	mv	s1,a0
    elm->prev = elm->next = elm;
ffffffffc0203a54:	e508                	sd	a0,8(a0)
ffffffffc0203a56:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc0203a58:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc0203a5c:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc0203a60:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc0203a64:	02053423          	sd	zero,40(a0)
ffffffffc0203a68:	02052823          	sw	zero,48(a0)
ffffffffc0203a6c:	02053c23          	sd	zero,56(a0)
ffffffffc0203a70:	03200413          	li	s0,50
ffffffffc0203a74:	a811                	j	ffffffffc0203a88 <vmm_init+0x52>
        vma->vm_start = vm_start;
ffffffffc0203a76:	e500                	sd	s0,8(a0)
        vma->vm_end = vm_end;
ffffffffc0203a78:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0203a7a:	00052c23          	sw	zero,24(a0)
    assert(mm != NULL);

    int step1 = 10, step2 = step1 * 10;

    int i;
    for (i = step1; i >= 1; i--)
ffffffffc0203a7e:	146d                	addi	s0,s0,-5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0203a80:	8526                	mv	a0,s1
ffffffffc0203a82:	cf1ff0ef          	jal	ra,ffffffffc0203772 <insert_vma_struct>
    for (i = step1; i >= 1; i--)
ffffffffc0203a86:	c80d                	beqz	s0,ffffffffc0203ab8 <vmm_init+0x82>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203a88:	03000513          	li	a0,48
ffffffffc0203a8c:	a48fe0ef          	jal	ra,ffffffffc0201cd4 <kmalloc>
ffffffffc0203a90:	85aa                	mv	a1,a0
ffffffffc0203a92:	00240793          	addi	a5,s0,2
    if (vma != NULL)
ffffffffc0203a96:	f165                	bnez	a0,ffffffffc0203a76 <vmm_init+0x40>
        assert(vma != NULL);
ffffffffc0203a98:	00003697          	auipc	a3,0x3
ffffffffc0203a9c:	68068693          	addi	a3,a3,1664 # ffffffffc0207118 <default_pmm_manager+0xa20>
ffffffffc0203aa0:	00003617          	auipc	a2,0x3
ffffffffc0203aa4:	8a860613          	addi	a2,a2,-1880 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203aa8:	13400593          	li	a1,308
ffffffffc0203aac:	00003517          	auipc	a0,0x3
ffffffffc0203ab0:	43c50513          	addi	a0,a0,1084 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc0203ab4:	99bfc0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0203ab8:	03700413          	li	s0,55
    }

    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203abc:	1f900913          	li	s2,505
ffffffffc0203ac0:	a819                	j	ffffffffc0203ad6 <vmm_init+0xa0>
        vma->vm_start = vm_start;
ffffffffc0203ac2:	e500                	sd	s0,8(a0)
        vma->vm_end = vm_end;
ffffffffc0203ac4:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0203ac6:	00052c23          	sw	zero,24(a0)
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203aca:	0415                	addi	s0,s0,5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0203acc:	8526                	mv	a0,s1
ffffffffc0203ace:	ca5ff0ef          	jal	ra,ffffffffc0203772 <insert_vma_struct>
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203ad2:	03240a63          	beq	s0,s2,ffffffffc0203b06 <vmm_init+0xd0>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203ad6:	03000513          	li	a0,48
ffffffffc0203ada:	9fafe0ef          	jal	ra,ffffffffc0201cd4 <kmalloc>
ffffffffc0203ade:	85aa                	mv	a1,a0
ffffffffc0203ae0:	00240793          	addi	a5,s0,2
    if (vma != NULL)
ffffffffc0203ae4:	fd79                	bnez	a0,ffffffffc0203ac2 <vmm_init+0x8c>
        assert(vma != NULL);
ffffffffc0203ae6:	00003697          	auipc	a3,0x3
ffffffffc0203aea:	63268693          	addi	a3,a3,1586 # ffffffffc0207118 <default_pmm_manager+0xa20>
ffffffffc0203aee:	00003617          	auipc	a2,0x3
ffffffffc0203af2:	85a60613          	addi	a2,a2,-1958 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203af6:	13b00593          	li	a1,315
ffffffffc0203afa:	00003517          	auipc	a0,0x3
ffffffffc0203afe:	3ee50513          	addi	a0,a0,1006 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc0203b02:	94dfc0ef          	jal	ra,ffffffffc020044e <__panic>
    return listelm->next;
ffffffffc0203b06:	649c                	ld	a5,8(s1)
ffffffffc0203b08:	471d                	li	a4,7
    }

    list_entry_t *le = list_next(&(mm->mmap_list));

    for (i = 1; i <= step2; i++)
ffffffffc0203b0a:	1fb00593          	li	a1,507
    {
        assert(le != &(mm->mmap_list));
ffffffffc0203b0e:	16f48663          	beq	s1,a5,ffffffffc0203c7a <vmm_init+0x244>
        struct vma_struct *mmap = le2vma(le, list_link);
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0203b12:	fe87b603          	ld	a2,-24(a5)
ffffffffc0203b16:	ffe70693          	addi	a3,a4,-2 # fffffffffff7fffe <end+0x3fcce9ca>
ffffffffc0203b1a:	10d61063          	bne	a2,a3,ffffffffc0203c1a <vmm_init+0x1e4>
ffffffffc0203b1e:	ff07b683          	ld	a3,-16(a5)
ffffffffc0203b22:	0ed71c63          	bne	a4,a3,ffffffffc0203c1a <vmm_init+0x1e4>
    for (i = 1; i <= step2; i++)
ffffffffc0203b26:	0715                	addi	a4,a4,5
ffffffffc0203b28:	679c                	ld	a5,8(a5)
ffffffffc0203b2a:	feb712e3          	bne	a4,a1,ffffffffc0203b0e <vmm_init+0xd8>
ffffffffc0203b2e:	4a1d                	li	s4,7
ffffffffc0203b30:	4415                	li	s0,5
        le = list_next(le);
    }

    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0203b32:	1f900a93          	li	s5,505
    {
        struct vma_struct *vma1 = find_vma(mm, i);
ffffffffc0203b36:	85a2                	mv	a1,s0
ffffffffc0203b38:	8526                	mv	a0,s1
ffffffffc0203b3a:	bf9ff0ef          	jal	ra,ffffffffc0203732 <find_vma>
ffffffffc0203b3e:	892a                	mv	s2,a0
        assert(vma1 != NULL);
ffffffffc0203b40:	16050d63          	beqz	a0,ffffffffc0203cba <vmm_init+0x284>
        struct vma_struct *vma2 = find_vma(mm, i + 1);
ffffffffc0203b44:	00140593          	addi	a1,s0,1
ffffffffc0203b48:	8526                	mv	a0,s1
ffffffffc0203b4a:	be9ff0ef          	jal	ra,ffffffffc0203732 <find_vma>
ffffffffc0203b4e:	89aa                	mv	s3,a0
        assert(vma2 != NULL);
ffffffffc0203b50:	14050563          	beqz	a0,ffffffffc0203c9a <vmm_init+0x264>
        struct vma_struct *vma3 = find_vma(mm, i + 2);
ffffffffc0203b54:	85d2                	mv	a1,s4
ffffffffc0203b56:	8526                	mv	a0,s1
ffffffffc0203b58:	bdbff0ef          	jal	ra,ffffffffc0203732 <find_vma>
        assert(vma3 == NULL);
ffffffffc0203b5c:	16051f63          	bnez	a0,ffffffffc0203cda <vmm_init+0x2a4>
        struct vma_struct *vma4 = find_vma(mm, i + 3);
ffffffffc0203b60:	00340593          	addi	a1,s0,3
ffffffffc0203b64:	8526                	mv	a0,s1
ffffffffc0203b66:	bcdff0ef          	jal	ra,ffffffffc0203732 <find_vma>
        assert(vma4 == NULL);
ffffffffc0203b6a:	1a051863          	bnez	a0,ffffffffc0203d1a <vmm_init+0x2e4>
        struct vma_struct *vma5 = find_vma(mm, i + 4);
ffffffffc0203b6e:	00440593          	addi	a1,s0,4
ffffffffc0203b72:	8526                	mv	a0,s1
ffffffffc0203b74:	bbfff0ef          	jal	ra,ffffffffc0203732 <find_vma>
        assert(vma5 == NULL);
ffffffffc0203b78:	18051163          	bnez	a0,ffffffffc0203cfa <vmm_init+0x2c4>

        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0203b7c:	00893783          	ld	a5,8(s2)
ffffffffc0203b80:	0a879d63          	bne	a5,s0,ffffffffc0203c3a <vmm_init+0x204>
ffffffffc0203b84:	01093783          	ld	a5,16(s2)
ffffffffc0203b88:	0b479963          	bne	a5,s4,ffffffffc0203c3a <vmm_init+0x204>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0203b8c:	0089b783          	ld	a5,8(s3)
ffffffffc0203b90:	0c879563          	bne	a5,s0,ffffffffc0203c5a <vmm_init+0x224>
ffffffffc0203b94:	0109b783          	ld	a5,16(s3)
ffffffffc0203b98:	0d479163          	bne	a5,s4,ffffffffc0203c5a <vmm_init+0x224>
    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0203b9c:	0415                	addi	s0,s0,5
ffffffffc0203b9e:	0a15                	addi	s4,s4,5
ffffffffc0203ba0:	f9541be3          	bne	s0,s5,ffffffffc0203b36 <vmm_init+0x100>
ffffffffc0203ba4:	4411                	li	s0,4
    }

    for (i = 4; i >= 0; i--)
ffffffffc0203ba6:	597d                	li	s2,-1
    {
        struct vma_struct *vma_below_5 = find_vma(mm, i);
ffffffffc0203ba8:	85a2                	mv	a1,s0
ffffffffc0203baa:	8526                	mv	a0,s1
ffffffffc0203bac:	b87ff0ef          	jal	ra,ffffffffc0203732 <find_vma>
ffffffffc0203bb0:	0004059b          	sext.w	a1,s0
        if (vma_below_5 != NULL)
ffffffffc0203bb4:	c90d                	beqz	a0,ffffffffc0203be6 <vmm_init+0x1b0>
        {
            cprintf("vma_below_5: i %x, start %x, end %x\n", i, vma_below_5->vm_start, vma_below_5->vm_end);
ffffffffc0203bb6:	6914                	ld	a3,16(a0)
ffffffffc0203bb8:	6510                	ld	a2,8(a0)
ffffffffc0203bba:	00003517          	auipc	a0,0x3
ffffffffc0203bbe:	4e650513          	addi	a0,a0,1254 # ffffffffc02070a0 <default_pmm_manager+0x9a8>
ffffffffc0203bc2:	dd2fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
        }
        assert(vma_below_5 == NULL);
ffffffffc0203bc6:	00003697          	auipc	a3,0x3
ffffffffc0203bca:	50268693          	addi	a3,a3,1282 # ffffffffc02070c8 <default_pmm_manager+0x9d0>
ffffffffc0203bce:	00002617          	auipc	a2,0x2
ffffffffc0203bd2:	77a60613          	addi	a2,a2,1914 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203bd6:	16100593          	li	a1,353
ffffffffc0203bda:	00003517          	auipc	a0,0x3
ffffffffc0203bde:	30e50513          	addi	a0,a0,782 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc0203be2:	86dfc0ef          	jal	ra,ffffffffc020044e <__panic>
    for (i = 4; i >= 0; i--)
ffffffffc0203be6:	147d                	addi	s0,s0,-1
ffffffffc0203be8:	fd2410e3          	bne	s0,s2,ffffffffc0203ba8 <vmm_init+0x172>
    }

    mm_destroy(mm);
ffffffffc0203bec:	8526                	mv	a0,s1
ffffffffc0203bee:	c55ff0ef          	jal	ra,ffffffffc0203842 <mm_destroy>

    cprintf("check_vma_struct() succeeded!\n");
ffffffffc0203bf2:	00003517          	auipc	a0,0x3
ffffffffc0203bf6:	4ee50513          	addi	a0,a0,1262 # ffffffffc02070e0 <default_pmm_manager+0x9e8>
ffffffffc0203bfa:	d9afc0ef          	jal	ra,ffffffffc0200194 <cprintf>
}
ffffffffc0203bfe:	7442                	ld	s0,48(sp)
ffffffffc0203c00:	70e2                	ld	ra,56(sp)
ffffffffc0203c02:	74a2                	ld	s1,40(sp)
ffffffffc0203c04:	7902                	ld	s2,32(sp)
ffffffffc0203c06:	69e2                	ld	s3,24(sp)
ffffffffc0203c08:	6a42                	ld	s4,16(sp)
ffffffffc0203c0a:	6aa2                	ld	s5,8(sp)
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203c0c:	00003517          	auipc	a0,0x3
ffffffffc0203c10:	4f450513          	addi	a0,a0,1268 # ffffffffc0207100 <default_pmm_manager+0xa08>
}
ffffffffc0203c14:	6121                	addi	sp,sp,64
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203c16:	d7efc06f          	j	ffffffffc0200194 <cprintf>
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0203c1a:	00003697          	auipc	a3,0x3
ffffffffc0203c1e:	39e68693          	addi	a3,a3,926 # ffffffffc0206fb8 <default_pmm_manager+0x8c0>
ffffffffc0203c22:	00002617          	auipc	a2,0x2
ffffffffc0203c26:	72660613          	addi	a2,a2,1830 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203c2a:	14500593          	li	a1,325
ffffffffc0203c2e:	00003517          	auipc	a0,0x3
ffffffffc0203c32:	2ba50513          	addi	a0,a0,698 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc0203c36:	819fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0203c3a:	00003697          	auipc	a3,0x3
ffffffffc0203c3e:	40668693          	addi	a3,a3,1030 # ffffffffc0207040 <default_pmm_manager+0x948>
ffffffffc0203c42:	00002617          	auipc	a2,0x2
ffffffffc0203c46:	70660613          	addi	a2,a2,1798 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203c4a:	15600593          	li	a1,342
ffffffffc0203c4e:	00003517          	auipc	a0,0x3
ffffffffc0203c52:	29a50513          	addi	a0,a0,666 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc0203c56:	ff8fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0203c5a:	00003697          	auipc	a3,0x3
ffffffffc0203c5e:	41668693          	addi	a3,a3,1046 # ffffffffc0207070 <default_pmm_manager+0x978>
ffffffffc0203c62:	00002617          	auipc	a2,0x2
ffffffffc0203c66:	6e660613          	addi	a2,a2,1766 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203c6a:	15700593          	li	a1,343
ffffffffc0203c6e:	00003517          	auipc	a0,0x3
ffffffffc0203c72:	27a50513          	addi	a0,a0,634 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc0203c76:	fd8fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(le != &(mm->mmap_list));
ffffffffc0203c7a:	00003697          	auipc	a3,0x3
ffffffffc0203c7e:	32668693          	addi	a3,a3,806 # ffffffffc0206fa0 <default_pmm_manager+0x8a8>
ffffffffc0203c82:	00002617          	auipc	a2,0x2
ffffffffc0203c86:	6c660613          	addi	a2,a2,1734 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203c8a:	14300593          	li	a1,323
ffffffffc0203c8e:	00003517          	auipc	a0,0x3
ffffffffc0203c92:	25a50513          	addi	a0,a0,602 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc0203c96:	fb8fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma2 != NULL);
ffffffffc0203c9a:	00003697          	auipc	a3,0x3
ffffffffc0203c9e:	36668693          	addi	a3,a3,870 # ffffffffc0207000 <default_pmm_manager+0x908>
ffffffffc0203ca2:	00002617          	auipc	a2,0x2
ffffffffc0203ca6:	6a660613          	addi	a2,a2,1702 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203caa:	14e00593          	li	a1,334
ffffffffc0203cae:	00003517          	auipc	a0,0x3
ffffffffc0203cb2:	23a50513          	addi	a0,a0,570 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc0203cb6:	f98fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma1 != NULL);
ffffffffc0203cba:	00003697          	auipc	a3,0x3
ffffffffc0203cbe:	33668693          	addi	a3,a3,822 # ffffffffc0206ff0 <default_pmm_manager+0x8f8>
ffffffffc0203cc2:	00002617          	auipc	a2,0x2
ffffffffc0203cc6:	68660613          	addi	a2,a2,1670 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203cca:	14c00593          	li	a1,332
ffffffffc0203cce:	00003517          	auipc	a0,0x3
ffffffffc0203cd2:	21a50513          	addi	a0,a0,538 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc0203cd6:	f78fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma3 == NULL);
ffffffffc0203cda:	00003697          	auipc	a3,0x3
ffffffffc0203cde:	33668693          	addi	a3,a3,822 # ffffffffc0207010 <default_pmm_manager+0x918>
ffffffffc0203ce2:	00002617          	auipc	a2,0x2
ffffffffc0203ce6:	66660613          	addi	a2,a2,1638 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203cea:	15000593          	li	a1,336
ffffffffc0203cee:	00003517          	auipc	a0,0x3
ffffffffc0203cf2:	1fa50513          	addi	a0,a0,506 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc0203cf6:	f58fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma5 == NULL);
ffffffffc0203cfa:	00003697          	auipc	a3,0x3
ffffffffc0203cfe:	33668693          	addi	a3,a3,822 # ffffffffc0207030 <default_pmm_manager+0x938>
ffffffffc0203d02:	00002617          	auipc	a2,0x2
ffffffffc0203d06:	64660613          	addi	a2,a2,1606 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203d0a:	15400593          	li	a1,340
ffffffffc0203d0e:	00003517          	auipc	a0,0x3
ffffffffc0203d12:	1da50513          	addi	a0,a0,474 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc0203d16:	f38fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma4 == NULL);
ffffffffc0203d1a:	00003697          	auipc	a3,0x3
ffffffffc0203d1e:	30668693          	addi	a3,a3,774 # ffffffffc0207020 <default_pmm_manager+0x928>
ffffffffc0203d22:	00002617          	auipc	a2,0x2
ffffffffc0203d26:	62660613          	addi	a2,a2,1574 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203d2a:	15200593          	li	a1,338
ffffffffc0203d2e:	00003517          	auipc	a0,0x3
ffffffffc0203d32:	1ba50513          	addi	a0,a0,442 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc0203d36:	f18fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(mm != NULL);
ffffffffc0203d3a:	00003697          	auipc	a3,0x3
ffffffffc0203d3e:	23668693          	addi	a3,a3,566 # ffffffffc0206f70 <default_pmm_manager+0x878>
ffffffffc0203d42:	00002617          	auipc	a2,0x2
ffffffffc0203d46:	60660613          	addi	a2,a2,1542 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0203d4a:	12c00593          	li	a1,300
ffffffffc0203d4e:	00003517          	auipc	a0,0x3
ffffffffc0203d52:	19a50513          	addi	a0,a0,410 # ffffffffc0206ee8 <default_pmm_manager+0x7f0>
ffffffffc0203d56:	ef8fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203d5a <user_mem_check>:
}
bool user_mem_check(struct mm_struct *mm, uintptr_t addr, size_t len, bool write)
{
ffffffffc0203d5a:	7179                	addi	sp,sp,-48
ffffffffc0203d5c:	f022                	sd	s0,32(sp)
ffffffffc0203d5e:	f406                	sd	ra,40(sp)
ffffffffc0203d60:	ec26                	sd	s1,24(sp)
ffffffffc0203d62:	e84a                	sd	s2,16(sp)
ffffffffc0203d64:	e44e                	sd	s3,8(sp)
ffffffffc0203d66:	e052                	sd	s4,0(sp)
ffffffffc0203d68:	842e                	mv	s0,a1
    if (mm != NULL)
ffffffffc0203d6a:	c135                	beqz	a0,ffffffffc0203dce <user_mem_check+0x74>
    {
        if (!USER_ACCESS(addr, addr + len))
ffffffffc0203d6c:	002007b7          	lui	a5,0x200
ffffffffc0203d70:	04f5e663          	bltu	a1,a5,ffffffffc0203dbc <user_mem_check+0x62>
ffffffffc0203d74:	00c584b3          	add	s1,a1,a2
ffffffffc0203d78:	0495f263          	bgeu	a1,s1,ffffffffc0203dbc <user_mem_check+0x62>
ffffffffc0203d7c:	4785                	li	a5,1
ffffffffc0203d7e:	07fe                	slli	a5,a5,0x1f
ffffffffc0203d80:	0297ee63          	bltu	a5,s1,ffffffffc0203dbc <user_mem_check+0x62>
ffffffffc0203d84:	892a                	mv	s2,a0
ffffffffc0203d86:	89b6                	mv	s3,a3
            {
                return 0;
            }
            if (write && (vma->vm_flags & VM_STACK))
            {
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203d88:	6a05                	lui	s4,0x1
ffffffffc0203d8a:	a821                	j	ffffffffc0203da2 <user_mem_check+0x48>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203d8c:	0027f693          	andi	a3,a5,2
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203d90:	9752                	add	a4,a4,s4
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc0203d92:	8ba1                	andi	a5,a5,8
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203d94:	c685                	beqz	a3,ffffffffc0203dbc <user_mem_check+0x62>
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc0203d96:	c399                	beqz	a5,ffffffffc0203d9c <user_mem_check+0x42>
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203d98:	02e46263          	bltu	s0,a4,ffffffffc0203dbc <user_mem_check+0x62>
                { // check stack start & size
                    return 0;
                }
            }
            start = vma->vm_end;
ffffffffc0203d9c:	6900                	ld	s0,16(a0)
        while (start < end)
ffffffffc0203d9e:	04947663          	bgeu	s0,s1,ffffffffc0203dea <user_mem_check+0x90>
            if ((vma = find_vma(mm, start)) == NULL || start < vma->vm_start)
ffffffffc0203da2:	85a2                	mv	a1,s0
ffffffffc0203da4:	854a                	mv	a0,s2
ffffffffc0203da6:	98dff0ef          	jal	ra,ffffffffc0203732 <find_vma>
ffffffffc0203daa:	c909                	beqz	a0,ffffffffc0203dbc <user_mem_check+0x62>
ffffffffc0203dac:	6518                	ld	a4,8(a0)
ffffffffc0203dae:	00e46763          	bltu	s0,a4,ffffffffc0203dbc <user_mem_check+0x62>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203db2:	4d1c                	lw	a5,24(a0)
ffffffffc0203db4:	fc099ce3          	bnez	s3,ffffffffc0203d8c <user_mem_check+0x32>
ffffffffc0203db8:	8b85                	andi	a5,a5,1
ffffffffc0203dba:	f3ed                	bnez	a5,ffffffffc0203d9c <user_mem_check+0x42>
            return 0;
ffffffffc0203dbc:	4501                	li	a0,0
        }
        return 1;
    }
    return KERN_ACCESS(addr, addr + len);
ffffffffc0203dbe:	70a2                	ld	ra,40(sp)
ffffffffc0203dc0:	7402                	ld	s0,32(sp)
ffffffffc0203dc2:	64e2                	ld	s1,24(sp)
ffffffffc0203dc4:	6942                	ld	s2,16(sp)
ffffffffc0203dc6:	69a2                	ld	s3,8(sp)
ffffffffc0203dc8:	6a02                	ld	s4,0(sp)
ffffffffc0203dca:	6145                	addi	sp,sp,48
ffffffffc0203dcc:	8082                	ret
    return KERN_ACCESS(addr, addr + len);
ffffffffc0203dce:	c02007b7          	lui	a5,0xc0200
ffffffffc0203dd2:	4501                	li	a0,0
ffffffffc0203dd4:	fef5e5e3          	bltu	a1,a5,ffffffffc0203dbe <user_mem_check+0x64>
ffffffffc0203dd8:	962e                	add	a2,a2,a1
ffffffffc0203dda:	fec5f2e3          	bgeu	a1,a2,ffffffffc0203dbe <user_mem_check+0x64>
ffffffffc0203dde:	c8000537          	lui	a0,0xc8000
ffffffffc0203de2:	0505                	addi	a0,a0,1
ffffffffc0203de4:	00a63533          	sltu	a0,a2,a0
ffffffffc0203de8:	bfd9                	j	ffffffffc0203dbe <user_mem_check+0x64>
        return 1;
ffffffffc0203dea:	4505                	li	a0,1
ffffffffc0203dec:	bfc9                	j	ffffffffc0203dbe <user_mem_check+0x64>

ffffffffc0203dee <kernel_thread_entry>:
.text
.globl kernel_thread_entry
kernel_thread_entry:        # void kernel_thread(void)
	move a0, s1
ffffffffc0203dee:	8526                	mv	a0,s1
	jalr s0
ffffffffc0203df0:	9402                	jalr	s0

	jal do_exit
ffffffffc0203df2:	0d5000ef          	jal	ra,ffffffffc02046c6 <do_exit>

ffffffffc0203df6 <alloc_proc>:
// LAB4 function2 2513328
//lab5 function2 2513328 update alloc_proc
// alloc_proc - allocate and initialize a process control block
static struct proc_struct*
alloc_proc(void)
{
ffffffffc0203df6:	1141                	addi	sp,sp,-16
    struct proc_struct* proc = kmalloc(sizeof(struct proc_struct));
ffffffffc0203df8:	10800513          	li	a0,264
{
ffffffffc0203dfc:	e022                	sd	s0,0(sp)
ffffffffc0203dfe:	e406                	sd	ra,8(sp)
    struct proc_struct* proc = kmalloc(sizeof(struct proc_struct));
ffffffffc0203e00:	ed5fd0ef          	jal	ra,ffffffffc0201cd4 <kmalloc>
ffffffffc0203e04:	842a                	mv	s0,a0
    if (proc != NULL)
ffffffffc0203e06:	c525                	beqz	a0,ffffffffc0203e6e <alloc_proc+0x78>
    {
        proc->state = PROC_UNINIT;
ffffffffc0203e08:	57fd                	li	a5,-1
ffffffffc0203e0a:	1782                	slli	a5,a5,0x20
ffffffffc0203e0c:	e11c                	sd	a5,0(a0)
        proc->runs = 0;
        proc->kstack = 0;
        proc->need_resched = 0;
        proc->parent = NULL;
        proc->mm = NULL;
        memset(&(proc->context), 0, sizeof(struct context));
ffffffffc0203e0e:	07000613          	li	a2,112
ffffffffc0203e12:	4581                	li	a1,0
        proc->runs = 0;
ffffffffc0203e14:	00052423          	sw	zero,8(a0) # ffffffffc8000008 <end+0x7d4e9d4>
        proc->kstack = 0;
ffffffffc0203e18:	00053823          	sd	zero,16(a0)
        proc->need_resched = 0;
ffffffffc0203e1c:	00053c23          	sd	zero,24(a0)
        proc->parent = NULL;
ffffffffc0203e20:	02053023          	sd	zero,32(a0)
        proc->mm = NULL;
ffffffffc0203e24:	02053423          	sd	zero,40(a0)
        memset(&(proc->context), 0, sizeof(struct context));
ffffffffc0203e28:	03050513          	addi	a0,a0,48
ffffffffc0203e2c:	29b010ef          	jal	ra,ffffffffc02058c6 <memset>
        proc->tf = NULL;
        proc->pgdir = boot_pgdir_pa;
ffffffffc0203e30:	000ad797          	auipc	a5,0xad
ffffffffc0203e34:	7b87b783          	ld	a5,1976(a5) # ffffffffc02b15e8 <boot_pgdir_pa>
ffffffffc0203e38:	f45c                	sd	a5,168(s0)
        proc->tf = NULL;
ffffffffc0203e3a:	0a043023          	sd	zero,160(s0)
        proc->flags = 0;
ffffffffc0203e3e:	0a042823          	sw	zero,176(s0)
        proc->exit_code = 0;
ffffffffc0203e42:	0e043423          	sd	zero,232(s0)
        proc->wait_state = 0;
        proc->cptr = proc->yptr = proc->optr = NULL;
ffffffffc0203e46:	0e043823          	sd	zero,240(s0)
ffffffffc0203e4a:	0e043c23          	sd	zero,248(s0)
ffffffffc0203e4e:	10043023          	sd	zero,256(s0)
        memset(proc->name, 0, sizeof(proc->name));
ffffffffc0203e52:	4641                	li	a2,16
ffffffffc0203e54:	4581                	li	a1,0
ffffffffc0203e56:	0b440513          	addi	a0,s0,180
ffffffffc0203e5a:	26d010ef          	jal	ra,ffffffffc02058c6 <memset>
        list_init(&(proc->list_link));
ffffffffc0203e5e:	0c840713          	addi	a4,s0,200
        list_init(&(proc->hash_link));
ffffffffc0203e62:	0d840793          	addi	a5,s0,216
    elm->prev = elm->next = elm;
ffffffffc0203e66:	e878                	sd	a4,208(s0)
ffffffffc0203e68:	e478                	sd	a4,200(s0)
ffffffffc0203e6a:	f07c                	sd	a5,224(s0)
ffffffffc0203e6c:	ec7c                	sd	a5,216(s0)
    }
    return proc;
}
ffffffffc0203e6e:	60a2                	ld	ra,8(sp)
ffffffffc0203e70:	8522                	mv	a0,s0
ffffffffc0203e72:	6402                	ld	s0,0(sp)
ffffffffc0203e74:	0141                	addi	sp,sp,16
ffffffffc0203e76:	8082                	ret

ffffffffc0203e78 <forkret>:
// NOTE: the addr of forkret is setted in copy_thread function
//       after switch_to, the current proc will execute here.
static void
forkret(void)
{
    forkrets(current->tf);
ffffffffc0203e78:	000ad797          	auipc	a5,0xad
ffffffffc0203e7c:	7a07b783          	ld	a5,1952(a5) # ffffffffc02b1618 <current>
ffffffffc0203e80:	73c8                	ld	a0,160(a5)
{
ffffffffc0203e82:	1141                	addi	sp,sp,-16
ffffffffc0203e84:	e406                	sd	ra,8(sp)
    forkrets(current->tf);
ffffffffc0203e86:	8b8fd0ef          	jal	ra,ffffffffc0200f3e <forkrets>

ffffffffc0203e8a <exec_source_readable>:
// 除 VMA 权限外，还检查每个页确实可读，避开未映射的栈保护页。
static bool
exec_source_readable(struct mm_struct *mm, const void *src, size_t len)
{
    uintptr_t start = (uintptr_t)src;
    if (len == 0 || len > (uintptr_t)-1 - start || !user_mem_check(mm, start, len, 0))
ffffffffc0203e8a:	c62d                	beqz	a2,ffffffffc0203ef4 <exec_source_readable+0x6a>
{
ffffffffc0203e8c:	7179                	addi	sp,sp,-48
ffffffffc0203e8e:	ec26                	sd	s1,24(sp)
ffffffffc0203e90:	e84a                	sd	s2,16(sp)
ffffffffc0203e92:	f406                	sd	ra,40(sp)
ffffffffc0203e94:	f022                	sd	s0,32(sp)
ffffffffc0203e96:	e44e                	sd	s3,8(sp)
ffffffffc0203e98:	e052                	sd	s4,0(sp)
    if (len == 0 || len > (uintptr_t)-1 - start || !user_mem_check(mm, start, len, 0))
ffffffffc0203e9a:	fff5c793          	not	a5,a1
ffffffffc0203e9e:	8932                	mv	s2,a2
ffffffffc0203ea0:	84ae                	mv	s1,a1
ffffffffc0203ea2:	00c7fb63          	bgeu	a5,a2,ffffffffc0203eb8 <exec_source_readable+0x2e>
                return 0;
            }
        }
    }
    return 1;
}
ffffffffc0203ea6:	70a2                	ld	ra,40(sp)
ffffffffc0203ea8:	7402                	ld	s0,32(sp)
ffffffffc0203eaa:	64e2                	ld	s1,24(sp)
ffffffffc0203eac:	6942                	ld	s2,16(sp)
ffffffffc0203eae:	69a2                	ld	s3,8(sp)
ffffffffc0203eb0:	6a02                	ld	s4,0(sp)
        return 0;
ffffffffc0203eb2:	4501                	li	a0,0
}
ffffffffc0203eb4:	6145                	addi	sp,sp,48
ffffffffc0203eb6:	8082                	ret
    if (len == 0 || len > (uintptr_t)-1 - start || !user_mem_check(mm, start, len, 0))
ffffffffc0203eb8:	4681                	li	a3,0
ffffffffc0203eba:	89aa                	mv	s3,a0
ffffffffc0203ebc:	e9fff0ef          	jal	ra,ffffffffc0203d5a <user_mem_check>
ffffffffc0203ec0:	d17d                	beqz	a0,ffffffffc0203ea6 <exec_source_readable+0x1c>
    if (mm != NULL)
ffffffffc0203ec2:	02098b63          	beqz	s3,ffffffffc0203ef8 <exec_source_readable+0x6e>
        for (uintptr_t va = ROUNDDOWN(start, PGSIZE); va < start + len; va += PGSIZE)
ffffffffc0203ec6:	747d                	lui	s0,0xfffff
ffffffffc0203ec8:	8c65                	and	s0,s0,s1
ffffffffc0203eca:	94ca                	add	s1,s1,s2
ffffffffc0203ecc:	02947663          	bgeu	s0,s1,ffffffffc0203ef8 <exec_source_readable+0x6e>
            if (pte == NULL || (*pte & required) != required)
ffffffffc0203ed0:	4a4d                	li	s4,19
        for (uintptr_t va = ROUNDDOWN(start, PGSIZE); va < start + len; va += PGSIZE)
ffffffffc0203ed2:	6905                	lui	s2,0x1
ffffffffc0203ed4:	a039                	j	ffffffffc0203ee2 <exec_source_readable+0x58>
            if (pte == NULL || (*pte & required) != required)
ffffffffc0203ed6:	611c                	ld	a5,0(a0)
ffffffffc0203ed8:	8bcd                	andi	a5,a5,19
ffffffffc0203eda:	fd4796e3          	bne	a5,s4,ffffffffc0203ea6 <exec_source_readable+0x1c>
        for (uintptr_t va = ROUNDDOWN(start, PGSIZE); va < start + len; va += PGSIZE)
ffffffffc0203ede:	00947d63          	bgeu	s0,s1,ffffffffc0203ef8 <exec_source_readable+0x6e>
            pte_t *pte = get_pte(mm->pgdir, va, 0);
ffffffffc0203ee2:	0189b503          	ld	a0,24(s3)
ffffffffc0203ee6:	85a2                	mv	a1,s0
ffffffffc0203ee8:	4601                	li	a2,0
ffffffffc0203eea:	880fe0ef          	jal	ra,ffffffffc0201f6a <get_pte>
        for (uintptr_t va = ROUNDDOWN(start, PGSIZE); va < start + len; va += PGSIZE)
ffffffffc0203eee:	944a                	add	s0,s0,s2
            if (pte == NULL || (*pte & required) != required)
ffffffffc0203ef0:	f17d                	bnez	a0,ffffffffc0203ed6 <exec_source_readable+0x4c>
ffffffffc0203ef2:	bf55                	j	ffffffffc0203ea6 <exec_source_readable+0x1c>
        return 0;
ffffffffc0203ef4:	4501                	li	a0,0
}
ffffffffc0203ef6:	8082                	ret
ffffffffc0203ef8:	70a2                	ld	ra,40(sp)
ffffffffc0203efa:	7402                	ld	s0,32(sp)
ffffffffc0203efc:	64e2                	ld	s1,24(sp)
ffffffffc0203efe:	6942                	ld	s2,16(sp)
ffffffffc0203f00:	69a2                	ld	s3,8(sp)
ffffffffc0203f02:	6a02                	ld	s4,0(sp)
    return 1;
ffffffffc0203f04:	4505                	li	a0,1
}
ffffffffc0203f06:	6145                	addi	sp,sp,48
ffffffffc0203f08:	8082                	ret

ffffffffc0203f0a <put_pgdir>:
    return pa2page(PADDR(kva));
ffffffffc0203f0a:	6d14                	ld	a3,24(a0)
{
ffffffffc0203f0c:	1141                	addi	sp,sp,-16
ffffffffc0203f0e:	e406                	sd	ra,8(sp)
ffffffffc0203f10:	c02007b7          	lui	a5,0xc0200
ffffffffc0203f14:	02f6ee63          	bltu	a3,a5,ffffffffc0203f50 <put_pgdir+0x46>
ffffffffc0203f18:	000ad517          	auipc	a0,0xad
ffffffffc0203f1c:	6f853503          	ld	a0,1784(a0) # ffffffffc02b1610 <va_pa_offset>
ffffffffc0203f20:	8e89                	sub	a3,a3,a0
    if (PPN(pa) >= npage)
ffffffffc0203f22:	82b1                	srli	a3,a3,0xc
ffffffffc0203f24:	000ad797          	auipc	a5,0xad
ffffffffc0203f28:	6d47b783          	ld	a5,1748(a5) # ffffffffc02b15f8 <npage>
ffffffffc0203f2c:	02f6fe63          	bgeu	a3,a5,ffffffffc0203f68 <put_pgdir+0x5e>
    return &pages[PPN(pa) - nbase];
ffffffffc0203f30:	00004517          	auipc	a0,0x4
ffffffffc0203f34:	94853503          	ld	a0,-1720(a0) # ffffffffc0207878 <nbase>
}
ffffffffc0203f38:	60a2                	ld	ra,8(sp)
ffffffffc0203f3a:	8e89                	sub	a3,a3,a0
ffffffffc0203f3c:	069a                	slli	a3,a3,0x6
    free_page(kva2page(mm->pgdir));
ffffffffc0203f3e:	000ad517          	auipc	a0,0xad
ffffffffc0203f42:	6c253503          	ld	a0,1730(a0) # ffffffffc02b1600 <pages>
ffffffffc0203f46:	4585                	li	a1,1
ffffffffc0203f48:	9536                	add	a0,a0,a3
}
ffffffffc0203f4a:	0141                	addi	sp,sp,16
    free_page(kva2page(mm->pgdir));
ffffffffc0203f4c:	fa5fd06f          	j	ffffffffc0201ef0 <free_pages>
    return pa2page(PADDR(kva));
ffffffffc0203f50:	00002617          	auipc	a2,0x2
ffffffffc0203f54:	7e060613          	addi	a2,a2,2016 # ffffffffc0206730 <default_pmm_manager+0x38>
ffffffffc0203f58:	07700593          	li	a1,119
ffffffffc0203f5c:	00002517          	auipc	a0,0x2
ffffffffc0203f60:	7fc50513          	addi	a0,a0,2044 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc0203f64:	ceafc0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc0203f68:	00003617          	auipc	a2,0x3
ffffffffc0203f6c:	80060613          	addi	a2,a2,-2048 # ffffffffc0206768 <default_pmm_manager+0x70>
ffffffffc0203f70:	06900593          	li	a1,105
ffffffffc0203f74:	00002517          	auipc	a0,0x2
ffffffffc0203f78:	7e450513          	addi	a0,a0,2020 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc0203f7c:	cd2fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203f80 <release_current_mm>:
{
ffffffffc0203f80:	1141                	addi	sp,sp,-16
    struct mm_struct *mm = current->mm;
ffffffffc0203f82:	000ad797          	auipc	a5,0xad
ffffffffc0203f86:	6967b783          	ld	a5,1686(a5) # ffffffffc02b1618 <current>
{
ffffffffc0203f8a:	e022                	sd	s0,0(sp)
    struct mm_struct *mm = current->mm;
ffffffffc0203f8c:	7780                	ld	s0,40(a5)
{
ffffffffc0203f8e:	e406                	sd	ra,8(sp)
    if (mm != NULL)
ffffffffc0203f90:	c415                	beqz	s0,ffffffffc0203fbc <release_current_mm+0x3c>
        current->pgdir = boot_pgdir_pa;
ffffffffc0203f92:	000ad697          	auipc	a3,0xad
ffffffffc0203f96:	6566b683          	ld	a3,1622(a3) # ffffffffc02b15e8 <boot_pgdir_pa>
        current->mm = NULL;
ffffffffc0203f9a:	0207b423          	sd	zero,40(a5)
        current->pgdir = boot_pgdir_pa;
ffffffffc0203f9e:	f7d4                	sd	a3,168(a5)
#define barrier() __asm__ __volatile__("fence" ::: "memory")

static inline void
lsatp(unsigned long pgdir)
{
  write_csr(satp, 0x8000000000000000 | (pgdir >> RISCV_PGSHIFT));
ffffffffc0203fa0:	57fd                	li	a5,-1
ffffffffc0203fa2:	00c6d713          	srli	a4,a3,0xc
ffffffffc0203fa6:	17fe                	slli	a5,a5,0x3f
ffffffffc0203fa8:	8fd9                	or	a5,a5,a4
ffffffffc0203faa:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc0203fae:	12000073          	sfence.vma
}

static inline int
mm_count_dec(struct mm_struct *mm)
{
    mm->mm_count -= 1;
ffffffffc0203fb2:	581c                	lw	a5,48(s0)
ffffffffc0203fb4:	fff7871b          	addiw	a4,a5,-1
ffffffffc0203fb8:	d818                	sw	a4,48(s0)
        if (mm_count_dec(mm) == 0)
ffffffffc0203fba:	c709                	beqz	a4,ffffffffc0203fc4 <release_current_mm+0x44>
}
ffffffffc0203fbc:	60a2                	ld	ra,8(sp)
ffffffffc0203fbe:	6402                	ld	s0,0(sp)
ffffffffc0203fc0:	0141                	addi	sp,sp,16
ffffffffc0203fc2:	8082                	ret
            exit_mmap(mm);
ffffffffc0203fc4:	8522                	mv	a0,s0
ffffffffc0203fc6:	9fbff0ef          	jal	ra,ffffffffc02039c0 <exit_mmap>
            put_pgdir(mm);
ffffffffc0203fca:	8522                	mv	a0,s0
ffffffffc0203fcc:	f3fff0ef          	jal	ra,ffffffffc0203f0a <put_pgdir>
            mm_destroy(mm);
ffffffffc0203fd0:	8522                	mv	a0,s0
}
ffffffffc0203fd2:	6402                	ld	s0,0(sp)
ffffffffc0203fd4:	60a2                	ld	ra,8(sp)
ffffffffc0203fd6:	0141                	addi	sp,sp,16
            mm_destroy(mm);
ffffffffc0203fd8:	86bff06f          	j	ffffffffc0203842 <mm_destroy>

ffffffffc0203fdc <do_fork>:
{
ffffffffc0203fdc:	7119                	addi	sp,sp,-128
ffffffffc0203fde:	f4a6                	sd	s1,104(sp)
    if (nr_process >= MAX_PROCESS)
ffffffffc0203fe0:	000ad497          	auipc	s1,0xad
ffffffffc0203fe4:	65048493          	addi	s1,s1,1616 # ffffffffc02b1630 <nr_process>
ffffffffc0203fe8:	4098                	lw	a4,0(s1)
{
ffffffffc0203fea:	fc86                	sd	ra,120(sp)
ffffffffc0203fec:	f8a2                	sd	s0,112(sp)
ffffffffc0203fee:	f0ca                	sd	s2,96(sp)
ffffffffc0203ff0:	ecce                	sd	s3,88(sp)
ffffffffc0203ff2:	e8d2                	sd	s4,80(sp)
ffffffffc0203ff4:	e4d6                	sd	s5,72(sp)
ffffffffc0203ff6:	e0da                	sd	s6,64(sp)
ffffffffc0203ff8:	fc5e                	sd	s7,56(sp)
ffffffffc0203ffa:	f862                	sd	s8,48(sp)
ffffffffc0203ffc:	f466                	sd	s9,40(sp)
ffffffffc0203ffe:	f06a                	sd	s10,32(sp)
ffffffffc0204000:	ec6e                	sd	s11,24(sp)
    if (nr_process >= MAX_PROCESS)
ffffffffc0204002:	6785                	lui	a5,0x1
ffffffffc0204004:	2cf75863          	bge	a4,a5,ffffffffc02042d4 <do_fork+0x2f8>
ffffffffc0204008:	8a2a                	mv	s4,a0
ffffffffc020400a:	892e                	mv	s2,a1
ffffffffc020400c:	89b2                	mv	s3,a2
    struct proc_struct* proc = alloc_proc();
ffffffffc020400e:	de9ff0ef          	jal	ra,ffffffffc0203df6 <alloc_proc>
ffffffffc0204012:	842a                	mv	s0,a0
    if (proc == NULL)
ffffffffc0204014:	30050763          	beqz	a0,ffffffffc0204322 <do_fork+0x346>
    proc->parent = current;
ffffffffc0204018:	000adb97          	auipc	s7,0xad
ffffffffc020401c:	600b8b93          	addi	s7,s7,1536 # ffffffffc02b1618 <current>
ffffffffc0204020:	000bb783          	ld	a5,0(s7)
    struct Page *page = alloc_pages(KSTACKPAGE);
ffffffffc0204024:	4509                	li	a0,2
    proc->parent = current;
ffffffffc0204026:	f01c                	sd	a5,32(s0)
    struct Page *page = alloc_pages(KSTACKPAGE);
ffffffffc0204028:	e8bfd0ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
    if (page != NULL)
ffffffffc020402c:	28050f63          	beqz	a0,ffffffffc02042ca <do_fork+0x2ee>
    return page - pages + nbase;
ffffffffc0204030:	000add17          	auipc	s10,0xad
ffffffffc0204034:	5d0d0d13          	addi	s10,s10,1488 # ffffffffc02b1600 <pages>
ffffffffc0204038:	000d3683          	ld	a3,0(s10)
ffffffffc020403c:	00004a97          	auipc	s5,0x4
ffffffffc0204040:	83ca8a93          	addi	s5,s5,-1988 # ffffffffc0207878 <nbase>
ffffffffc0204044:	000ab703          	ld	a4,0(s5)
ffffffffc0204048:	40d506b3          	sub	a3,a0,a3
    return KADDR(page2pa(page));
ffffffffc020404c:	000add97          	auipc	s11,0xad
ffffffffc0204050:	5acd8d93          	addi	s11,s11,1452 # ffffffffc02b15f8 <npage>
    return page - pages + nbase;
ffffffffc0204054:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc0204056:	5b7d                	li	s6,-1
ffffffffc0204058:	000db783          	ld	a5,0(s11)
    return page - pages + nbase;
ffffffffc020405c:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc020405e:	00cb5b13          	srli	s6,s6,0xc
ffffffffc0204062:	0166f633          	and	a2,a3,s6
    return page2ppn(page) << PGSHIFT;
ffffffffc0204066:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204068:	2cf67963          	bgeu	a2,a5,ffffffffc020433a <do_fork+0x35e>
    struct mm_struct* old_mm = current->mm;
ffffffffc020406c:	000bb603          	ld	a2,0(s7)
ffffffffc0204070:	000adc97          	auipc	s9,0xad
ffffffffc0204074:	5a0c8c93          	addi	s9,s9,1440 # ffffffffc02b1610 <va_pa_offset>
ffffffffc0204078:	000cb783          	ld	a5,0(s9)
ffffffffc020407c:	02863b83          	ld	s7,40(a2)
ffffffffc0204080:	96be                	add	a3,a3,a5
        proc->kstack = (uintptr_t)page2kva(page);
ffffffffc0204082:	e814                	sd	a3,16(s0)
    if (old_mm == NULL)
ffffffffc0204084:	020b8863          	beqz	s7,ffffffffc02040b4 <do_fork+0xd8>
    if (!(clone_flags & CLONE_VM))
ffffffffc0204088:	100a7a13          	andi	s4,s4,256
ffffffffc020408c:	1a0a0063          	beqz	s4,ffffffffc020422c <do_fork+0x250>
    mm->mm_count += 1;
ffffffffc0204090:	030ba703          	lw	a4,48(s7)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204094:	018bb783          	ld	a5,24(s7)
ffffffffc0204098:	c02006b7          	lui	a3,0xc0200
ffffffffc020409c:	2705                	addiw	a4,a4,1
ffffffffc020409e:	02eba823          	sw	a4,48(s7)
    proc->mm = mm;
ffffffffc02040a2:	03743423          	sd	s7,40(s0) # fffffffffffff028 <end+0x3fd4d9f4>
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc02040a6:	2cd7e263          	bltu	a5,a3,ffffffffc020436a <do_fork+0x38e>
ffffffffc02040aa:	000cb703          	ld	a4,0(s9)
    proc->tf = (struct trapframe*)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc02040ae:	6814                	ld	a3,16(s0)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc02040b0:	8f99                	sub	a5,a5,a4
ffffffffc02040b2:	f45c                	sd	a5,168(s0)
    proc->tf = (struct trapframe*)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc02040b4:	6789                	lui	a5,0x2
ffffffffc02040b6:	ee078793          	addi	a5,a5,-288 # 1ee0 <_binary_obj___user_faultread_out_size-0x8420>
ffffffffc02040ba:	96be                	add	a3,a3,a5
    *(proc->tf) = *tf;
ffffffffc02040bc:	864e                	mv	a2,s3
    proc->tf = (struct trapframe*)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc02040be:	f054                	sd	a3,160(s0)
    *(proc->tf) = *tf;
ffffffffc02040c0:	87b6                	mv	a5,a3
ffffffffc02040c2:	12098893          	addi	a7,s3,288
ffffffffc02040c6:	00063803          	ld	a6,0(a2)
ffffffffc02040ca:	6608                	ld	a0,8(a2)
ffffffffc02040cc:	6a0c                	ld	a1,16(a2)
ffffffffc02040ce:	6e18                	ld	a4,24(a2)
ffffffffc02040d0:	0107b023          	sd	a6,0(a5)
ffffffffc02040d4:	e788                	sd	a0,8(a5)
ffffffffc02040d6:	eb8c                	sd	a1,16(a5)
ffffffffc02040d8:	ef98                	sd	a4,24(a5)
ffffffffc02040da:	02060613          	addi	a2,a2,32
ffffffffc02040de:	02078793          	addi	a5,a5,32
ffffffffc02040e2:	ff1612e3          	bne	a2,a7,ffffffffc02040c6 <do_fork+0xea>
    proc->tf->gpr.a0 = 0;
ffffffffc02040e6:	0406b823          	sd	zero,80(a3) # ffffffffc0200050 <kern_init+0x6>
    proc->tf->gpr.sp = (stack == 0) ? (uintptr_t)proc->tf : stack;
ffffffffc02040ea:	12090f63          	beqz	s2,ffffffffc0204228 <do_fork+0x24c>
ffffffffc02040ee:	0126b823          	sd	s2,16(a3)
    proc->context.ra = (uintptr_t)forkret;
ffffffffc02040f2:	00000797          	auipc	a5,0x0
ffffffffc02040f6:	d8678793          	addi	a5,a5,-634 # ffffffffc0203e78 <forkret>
ffffffffc02040fa:	f81c                	sd	a5,48(s0)
    proc->context.sp = (uintptr_t)proc->tf;
ffffffffc02040fc:	fc14                	sd	a3,56(s0)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02040fe:	100027f3          	csrr	a5,sstatus
ffffffffc0204102:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204104:	4981                	li	s3,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204106:	1a079e63          	bnez	a5,ffffffffc02042c2 <do_fork+0x2e6>
    if (++last_pid >= MAX_PID)
ffffffffc020410a:	000a9517          	auipc	a0,0xa9
ffffffffc020410e:	07650513          	addi	a0,a0,118 # ffffffffc02ad180 <last_pid.2>
ffffffffc0204112:	411c                	lw	a5,0(a0)
ffffffffc0204114:	6709                	lui	a4,0x2
ffffffffc0204116:	00178b1b          	addiw	s6,a5,1
ffffffffc020411a:	01652023          	sw	s6,0(a0)
ffffffffc020411e:	0aeb5063          	bge	s6,a4,ffffffffc02041be <do_fork+0x1e2>
    if (last_pid >= next_safe)
ffffffffc0204122:	000a9897          	auipc	a7,0xa9
ffffffffc0204126:	06288893          	addi	a7,a7,98 # ffffffffc02ad184 <next_safe.1>
ffffffffc020412a:	0008a783          	lw	a5,0(a7)
ffffffffc020412e:	000ad917          	auipc	s2,0xad
ffffffffc0204132:	47290913          	addi	s2,s2,1138 # ffffffffc02b15a0 <proc_list>
ffffffffc0204136:	08fb5b63          	bge	s6,a5,ffffffffc02041cc <do_fork+0x1f0>
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc020413a:	45a9                	li	a1,10
    proc->pid = pid;
ffffffffc020413c:	01642223          	sw	s6,4(s0)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc0204140:	000b051b          	sext.w	a0,s6
ffffffffc0204144:	2dc010ef          	jal	ra,ffffffffc0205420 <hash32>
ffffffffc0204148:	02051713          	slli	a4,a0,0x20
ffffffffc020414c:	01c75793          	srli	a5,a4,0x1c
ffffffffc0204150:	000a9517          	auipc	a0,0xa9
ffffffffc0204154:	45050513          	addi	a0,a0,1104 # ffffffffc02ad5a0 <hash_list>
ffffffffc0204158:	97aa                	add	a5,a5,a0
    __list_add(elm, listelm, listelm->next);
ffffffffc020415a:	6788                	ld	a0,8(a5)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc020415c:	7010                	ld	a2,32(s0)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc020415e:	0d840713          	addi	a4,s0,216
    prev->next = next->prev = elm;
ffffffffc0204162:	e118                	sd	a4,0(a0)
    __list_add(elm, listelm, listelm->next);
ffffffffc0204164:	00893583          	ld	a1,8(s2)
    prev->next = next->prev = elm;
ffffffffc0204168:	e798                	sd	a4,8(a5)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc020416a:	7a74                	ld	a3,240(a2)
    list_add(&proc_list, &(proc->list_link));
ffffffffc020416c:	0c840713          	addi	a4,s0,200
    elm->next = next;
ffffffffc0204170:	f068                	sd	a0,224(s0)
    elm->prev = prev;
ffffffffc0204172:	ec7c                	sd	a5,216(s0)
    prev->next = next->prev = elm;
ffffffffc0204174:	e198                	sd	a4,0(a1)
ffffffffc0204176:	00e93423          	sd	a4,8(s2)
    elm->next = next;
ffffffffc020417a:	e86c                	sd	a1,208(s0)
    elm->prev = prev;
ffffffffc020417c:	0d243423          	sd	s2,200(s0)
    proc->yptr = NULL;
ffffffffc0204180:	0e043c23          	sd	zero,248(s0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc0204184:	10d43023          	sd	a3,256(s0)
ffffffffc0204188:	c291                	beqz	a3,ffffffffc020418c <do_fork+0x1b0>
        proc->optr->yptr = proc;
ffffffffc020418a:	fee0                	sd	s0,248(a3)
    nr_process++;
ffffffffc020418c:	409c                	lw	a5,0(s1)
    proc->parent->cptr = proc;
ffffffffc020418e:	fa60                	sd	s0,240(a2)
    wakeup_proc(proc);
ffffffffc0204190:	8522                	mv	a0,s0
    nr_process++;
ffffffffc0204192:	2785                	addiw	a5,a5,1
ffffffffc0204194:	c09c                	sw	a5,0(s1)
    wakeup_proc(proc);
ffffffffc0204196:	7fb000ef          	jal	ra,ffffffffc0205190 <wakeup_proc>
    if (flag)
ffffffffc020419a:	10099c63          	bnez	s3,ffffffffc02042b2 <do_fork+0x2d6>
}
ffffffffc020419e:	70e6                	ld	ra,120(sp)
ffffffffc02041a0:	7446                	ld	s0,112(sp)
ffffffffc02041a2:	74a6                	ld	s1,104(sp)
ffffffffc02041a4:	7906                	ld	s2,96(sp)
ffffffffc02041a6:	69e6                	ld	s3,88(sp)
ffffffffc02041a8:	6a46                	ld	s4,80(sp)
ffffffffc02041aa:	6aa6                	ld	s5,72(sp)
ffffffffc02041ac:	7be2                	ld	s7,56(sp)
ffffffffc02041ae:	7c42                	ld	s8,48(sp)
ffffffffc02041b0:	7ca2                	ld	s9,40(sp)
ffffffffc02041b2:	7d02                	ld	s10,32(sp)
ffffffffc02041b4:	6de2                	ld	s11,24(sp)
ffffffffc02041b6:	855a                	mv	a0,s6
ffffffffc02041b8:	6b06                	ld	s6,64(sp)
ffffffffc02041ba:	6109                	addi	sp,sp,128
ffffffffc02041bc:	8082                	ret
        last_pid = 1;
ffffffffc02041be:	4785                	li	a5,1
ffffffffc02041c0:	c11c                	sw	a5,0(a0)
        goto inside;
ffffffffc02041c2:	4b05                	li	s6,1
ffffffffc02041c4:	000a9897          	auipc	a7,0xa9
ffffffffc02041c8:	fc088893          	addi	a7,a7,-64 # ffffffffc02ad184 <next_safe.1>
    return listelm->next;
ffffffffc02041cc:	000ad917          	auipc	s2,0xad
ffffffffc02041d0:	3d490913          	addi	s2,s2,980 # ffffffffc02b15a0 <proc_list>
ffffffffc02041d4:	00893303          	ld	t1,8(s2)
        next_safe = MAX_PID;
ffffffffc02041d8:	6789                	lui	a5,0x2
ffffffffc02041da:	00f8a023          	sw	a5,0(a7)
ffffffffc02041de:	86da                	mv	a3,s6
ffffffffc02041e0:	4581                	li	a1,0
        while ((le = list_next(le)) != list)
ffffffffc02041e2:	6e09                	lui	t3,0x2
ffffffffc02041e4:	13230b63          	beq	t1,s2,ffffffffc020431a <do_fork+0x33e>
ffffffffc02041e8:	882e                	mv	a6,a1
ffffffffc02041ea:	879a                	mv	a5,t1
ffffffffc02041ec:	6609                	lui	a2,0x2
ffffffffc02041ee:	a811                	j	ffffffffc0204202 <do_fork+0x226>
            else if (proc->pid > last_pid && next_safe > proc->pid)
ffffffffc02041f0:	00e6d663          	bge	a3,a4,ffffffffc02041fc <do_fork+0x220>
ffffffffc02041f4:	00c75463          	bge	a4,a2,ffffffffc02041fc <do_fork+0x220>
ffffffffc02041f8:	863a                	mv	a2,a4
ffffffffc02041fa:	4805                	li	a6,1
ffffffffc02041fc:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc02041fe:	01278d63          	beq	a5,s2,ffffffffc0204218 <do_fork+0x23c>
            if (proc->pid == last_pid)
ffffffffc0204202:	f3c7a703          	lw	a4,-196(a5) # 1f3c <_binary_obj___user_faultread_out_size-0x83c4>
ffffffffc0204206:	fed715e3          	bne	a4,a3,ffffffffc02041f0 <do_fork+0x214>
                if (++last_pid >= next_safe)
ffffffffc020420a:	2685                	addiw	a3,a3,1
ffffffffc020420c:	0ac6d663          	bge	a3,a2,ffffffffc02042b8 <do_fork+0x2dc>
ffffffffc0204210:	679c                	ld	a5,8(a5)
ffffffffc0204212:	4585                	li	a1,1
        while ((le = list_next(le)) != list)
ffffffffc0204214:	ff2797e3          	bne	a5,s2,ffffffffc0204202 <do_fork+0x226>
ffffffffc0204218:	c199                	beqz	a1,ffffffffc020421e <do_fork+0x242>
ffffffffc020421a:	c114                	sw	a3,0(a0)
ffffffffc020421c:	8b36                	mv	s6,a3
ffffffffc020421e:	f0080ee3          	beqz	a6,ffffffffc020413a <do_fork+0x15e>
ffffffffc0204222:	00c8a023          	sw	a2,0(a7)
ffffffffc0204226:	bf11                	j	ffffffffc020413a <do_fork+0x15e>
    proc->tf->gpr.sp = (stack == 0) ? (uintptr_t)proc->tf : stack;
ffffffffc0204228:	8936                	mv	s2,a3
ffffffffc020422a:	b5d1                	j	ffffffffc02040ee <do_fork+0x112>
ffffffffc020422c:	e43a                	sd	a4,8(sp)
        mm = mm_create();
ffffffffc020422e:	cd4ff0ef          	jal	ra,ffffffffc0203702 <mm_create>
ffffffffc0204232:	8c2a                	mv	s8,a0
        if (mm == NULL)
ffffffffc0204234:	10050163          	beqz	a0,ffffffffc0204336 <do_fork+0x35a>
    if ((page = alloc_page()) == NULL)
ffffffffc0204238:	4505                	li	a0,1
ffffffffc020423a:	c79fd0ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc020423e:	0e050763          	beqz	a0,ffffffffc020432c <do_fork+0x350>
    return page - pages + nbase;
ffffffffc0204242:	000d3683          	ld	a3,0(s10)
ffffffffc0204246:	6722                	ld	a4,8(sp)
    return KADDR(page2pa(page));
ffffffffc0204248:	000db783          	ld	a5,0(s11)
    return page - pages + nbase;
ffffffffc020424c:	40d506b3          	sub	a3,a0,a3
ffffffffc0204250:	8699                	srai	a3,a3,0x6
ffffffffc0204252:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc0204254:	0166fb33          	and	s6,a3,s6
    return page2ppn(page) << PGSHIFT;
ffffffffc0204258:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020425a:	0efb7063          	bgeu	s6,a5,ffffffffc020433a <do_fork+0x35e>
ffffffffc020425e:	000cbb03          	ld	s6,0(s9)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc0204262:	6605                	lui	a2,0x1
ffffffffc0204264:	000ad597          	auipc	a1,0xad
ffffffffc0204268:	38c5b583          	ld	a1,908(a1) # ffffffffc02b15f0 <boot_pgdir_va>
ffffffffc020426c:	9b36                	add	s6,s6,a3
ffffffffc020426e:	855a                	mv	a0,s6
ffffffffc0204270:	668010ef          	jal	ra,ffffffffc02058d8 <memcpy>
static inline void
lock_mm(struct mm_struct *mm)
{
    if (mm != NULL)
    {
        lock(&(mm->mm_lock));
ffffffffc0204274:	038b8a13          	addi	s4,s7,56
    mm->pgdir = pgdir;
ffffffffc0204278:	016c3c23          	sd	s6,24(s8)
 * test_and_set_bit - Atomically set a bit and return its old value
 * @nr:     the bit to set
 * @addr:   the address to count from
 * */
static inline bool test_and_set_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc020427c:	4785                	li	a5,1
ffffffffc020427e:	40fa37af          	amoor.d	a5,a5,(s4)
}

static inline void
lock(lock_t *lock)
{
    while (!try_lock(lock))
ffffffffc0204282:	8b85                	andi	a5,a5,1
ffffffffc0204284:	4b05                	li	s6,1
ffffffffc0204286:	c799                	beqz	a5,ffffffffc0204294 <do_fork+0x2b8>
    {
        schedule();
ffffffffc0204288:	789000ef          	jal	ra,ffffffffc0205210 <schedule>
ffffffffc020428c:	416a37af          	amoor.d	a5,s6,(s4)
    while (!try_lock(lock))
ffffffffc0204290:	8b85                	andi	a5,a5,1
ffffffffc0204292:	fbfd                	bnez	a5,ffffffffc0204288 <do_fork+0x2ac>
        ret = dup_mmap(mm, old_mm);
ffffffffc0204294:	85de                	mv	a1,s7
ffffffffc0204296:	8562                	mv	a0,s8
ffffffffc0204298:	eacff0ef          	jal	ra,ffffffffc0203944 <dup_mmap>
ffffffffc020429c:	8b2a                	mv	s6,a0
 * test_and_clear_bit - Atomically clear a bit and return its old value
 * @nr:     the bit to clear
 * @addr:   the address to count from
 * */
static inline bool test_and_clear_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc020429e:	57f9                	li	a5,-2
ffffffffc02042a0:	60fa37af          	amoand.d	a5,a5,(s4)
ffffffffc02042a4:	8b85                	andi	a5,a5,1
}

static inline void
unlock(lock_t *lock)
{
    if (!test_and_clear_bit(0, lock))
ffffffffc02042a6:	c7d5                	beqz	a5,ffffffffc0204352 <do_fork+0x376>
        if (ret != 0)
ffffffffc02042a8:	e905                	bnez	a0,ffffffffc02042d8 <do_fork+0x2fc>
        asm volatile(
ffffffffc02042aa:	0000100f          	fence.i
ffffffffc02042ae:	8be2                	mv	s7,s8
ffffffffc02042b0:	b3c5                	j	ffffffffc0204090 <do_fork+0xb4>
        intr_enable();
ffffffffc02042b2:	ebcfc0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02042b6:	b5e5                	j	ffffffffc020419e <do_fork+0x1c2>
                    if (last_pid >= MAX_PID)
ffffffffc02042b8:	01c6c363          	blt	a3,t3,ffffffffc02042be <do_fork+0x2e2>
                        last_pid = 1;
ffffffffc02042bc:	4685                	li	a3,1
                    goto repeat;
ffffffffc02042be:	4585                	li	a1,1
ffffffffc02042c0:	b715                	j	ffffffffc02041e4 <do_fork+0x208>
        intr_disable();
ffffffffc02042c2:	eb2fc0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc02042c6:	4985                	li	s3,1
ffffffffc02042c8:	b589                	j	ffffffffc020410a <do_fork+0x12e>
    return -E_NO_MEM;
ffffffffc02042ca:	5b71                	li	s6,-4
    kfree(proc);
ffffffffc02042cc:	8522                	mv	a0,s0
ffffffffc02042ce:	ab7fd0ef          	jal	ra,ffffffffc0201d84 <kfree>
    return ret;
ffffffffc02042d2:	b5f1                	j	ffffffffc020419e <do_fork+0x1c2>
        return -E_NO_FREE_PROC;
ffffffffc02042d4:	5b6d                	li	s6,-5
ffffffffc02042d6:	b5e1                	j	ffffffffc020419e <do_fork+0x1c2>
            exit_mmap(mm);
ffffffffc02042d8:	8562                	mv	a0,s8
ffffffffc02042da:	ee6ff0ef          	jal	ra,ffffffffc02039c0 <exit_mmap>
            put_pgdir(mm);
ffffffffc02042de:	8562                	mv	a0,s8
ffffffffc02042e0:	c2bff0ef          	jal	ra,ffffffffc0203f0a <put_pgdir>
            mm_destroy(mm);
ffffffffc02042e4:	8562                	mv	a0,s8
ffffffffc02042e6:	d5cff0ef          	jal	ra,ffffffffc0203842 <mm_destroy>
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc02042ea:	6814                	ld	a3,16(s0)
    return pa2page(PADDR(kva));
ffffffffc02042ec:	c02007b7          	lui	a5,0xc0200
ffffffffc02042f0:	0af6e663          	bltu	a3,a5,ffffffffc020439c <do_fork+0x3c0>
ffffffffc02042f4:	000cb703          	ld	a4,0(s9)
    if (PPN(pa) >= npage)
ffffffffc02042f8:	000db783          	ld	a5,0(s11)
    return pa2page(PADDR(kva));
ffffffffc02042fc:	8e99                	sub	a3,a3,a4
    if (PPN(pa) >= npage)
ffffffffc02042fe:	82b1                	srli	a3,a3,0xc
ffffffffc0204300:	08f6f263          	bgeu	a3,a5,ffffffffc0204384 <do_fork+0x3a8>
    return &pages[PPN(pa) - nbase];
ffffffffc0204304:	000ab783          	ld	a5,0(s5)
ffffffffc0204308:	000d3503          	ld	a0,0(s10)
ffffffffc020430c:	4589                	li	a1,2
ffffffffc020430e:	8e9d                	sub	a3,a3,a5
ffffffffc0204310:	069a                	slli	a3,a3,0x6
ffffffffc0204312:	9536                	add	a0,a0,a3
ffffffffc0204314:	bddfd0ef          	jal	ra,ffffffffc0201ef0 <free_pages>
}
ffffffffc0204318:	bf55                	j	ffffffffc02042cc <do_fork+0x2f0>
ffffffffc020431a:	c591                	beqz	a1,ffffffffc0204326 <do_fork+0x34a>
ffffffffc020431c:	c114                	sw	a3,0(a0)
    return last_pid;
ffffffffc020431e:	8b36                	mv	s6,a3
ffffffffc0204320:	bd29                	j	ffffffffc020413a <do_fork+0x15e>
        return -E_NO_MEM;
ffffffffc0204322:	5b71                	li	s6,-4
ffffffffc0204324:	bdad                	j	ffffffffc020419e <do_fork+0x1c2>
    return last_pid;
ffffffffc0204326:	00052b03          	lw	s6,0(a0)
ffffffffc020432a:	bd01                	j	ffffffffc020413a <do_fork+0x15e>
            mm_destroy(mm);
ffffffffc020432c:	8562                	mv	a0,s8
ffffffffc020432e:	d14ff0ef          	jal	ra,ffffffffc0203842 <mm_destroy>
ffffffffc0204332:	5b71                	li	s6,-4
ffffffffc0204334:	bf5d                	j	ffffffffc02042ea <do_fork+0x30e>
            return -E_NO_MEM;
ffffffffc0204336:	5b71                	li	s6,-4
ffffffffc0204338:	bf4d                	j	ffffffffc02042ea <do_fork+0x30e>
    return KADDR(page2pa(page));
ffffffffc020433a:	00002617          	auipc	a2,0x2
ffffffffc020433e:	44e60613          	addi	a2,a2,1102 # ffffffffc0206788 <default_pmm_manager+0x90>
ffffffffc0204342:	07100593          	li	a1,113
ffffffffc0204346:	00002517          	auipc	a0,0x2
ffffffffc020434a:	41250513          	addi	a0,a0,1042 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc020434e:	900fc0ef          	jal	ra,ffffffffc020044e <__panic>
    {
        panic("Unlock failed.\n");
ffffffffc0204352:	00003617          	auipc	a2,0x3
ffffffffc0204356:	dd660613          	addi	a2,a2,-554 # ffffffffc0207128 <default_pmm_manager+0xa30>
ffffffffc020435a:	03f00593          	li	a1,63
ffffffffc020435e:	00003517          	auipc	a0,0x3
ffffffffc0204362:	dda50513          	addi	a0,a0,-550 # ffffffffc0207138 <default_pmm_manager+0xa40>
ffffffffc0204366:	8e8fc0ef          	jal	ra,ffffffffc020044e <__panic>
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc020436a:	86be                	mv	a3,a5
ffffffffc020436c:	00002617          	auipc	a2,0x2
ffffffffc0204370:	3c460613          	addi	a2,a2,964 # ffffffffc0206730 <default_pmm_manager+0x38>
ffffffffc0204374:	21500593          	li	a1,533
ffffffffc0204378:	00003517          	auipc	a0,0x3
ffffffffc020437c:	dd850513          	addi	a0,a0,-552 # ffffffffc0207150 <default_pmm_manager+0xa58>
ffffffffc0204380:	8cefc0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc0204384:	00002617          	auipc	a2,0x2
ffffffffc0204388:	3e460613          	addi	a2,a2,996 # ffffffffc0206768 <default_pmm_manager+0x70>
ffffffffc020438c:	06900593          	li	a1,105
ffffffffc0204390:	00002517          	auipc	a0,0x2
ffffffffc0204394:	3c850513          	addi	a0,a0,968 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc0204398:	8b6fc0ef          	jal	ra,ffffffffc020044e <__panic>
    return pa2page(PADDR(kva));
ffffffffc020439c:	00002617          	auipc	a2,0x2
ffffffffc02043a0:	39460613          	addi	a2,a2,916 # ffffffffc0206730 <default_pmm_manager+0x38>
ffffffffc02043a4:	07700593          	li	a1,119
ffffffffc02043a8:	00002517          	auipc	a0,0x2
ffffffffc02043ac:	3b050513          	addi	a0,a0,944 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc02043b0:	89efc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02043b4 <kernel_thread>:
{
ffffffffc02043b4:	7129                	addi	sp,sp,-320
ffffffffc02043b6:	fa22                	sd	s0,304(sp)
ffffffffc02043b8:	f626                	sd	s1,296(sp)
ffffffffc02043ba:	f24a                	sd	s2,288(sp)
ffffffffc02043bc:	84ae                	mv	s1,a1
ffffffffc02043be:	892a                	mv	s2,a0
ffffffffc02043c0:	8432                	mv	s0,a2
    memset(&tf, 0, sizeof(struct trapframe));
ffffffffc02043c2:	4581                	li	a1,0
ffffffffc02043c4:	12000613          	li	a2,288
ffffffffc02043c8:	850a                	mv	a0,sp
{
ffffffffc02043ca:	fe06                	sd	ra,312(sp)
    memset(&tf, 0, sizeof(struct trapframe));
ffffffffc02043cc:	4fa010ef          	jal	ra,ffffffffc02058c6 <memset>
    tf.gpr.s0 = (uintptr_t)fn;
ffffffffc02043d0:	e0ca                	sd	s2,64(sp)
    tf.gpr.s1 = (uintptr_t)arg;
ffffffffc02043d2:	e4a6                	sd	s1,72(sp)
    tf.status = (read_csr(sstatus) | SSTATUS_SPP | SSTATUS_SPIE) & ~SSTATUS_SIE;
ffffffffc02043d4:	100027f3          	csrr	a5,sstatus
ffffffffc02043d8:	edd7f793          	andi	a5,a5,-291
ffffffffc02043dc:	1207e793          	ori	a5,a5,288
ffffffffc02043e0:	e23e                	sd	a5,256(sp)
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc02043e2:	860a                	mv	a2,sp
ffffffffc02043e4:	10046513          	ori	a0,s0,256
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc02043e8:	00000797          	auipc	a5,0x0
ffffffffc02043ec:	a0678793          	addi	a5,a5,-1530 # ffffffffc0203dee <kernel_thread_entry>
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc02043f0:	4581                	li	a1,0
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc02043f2:	e63e                	sd	a5,264(sp)
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc02043f4:	be9ff0ef          	jal	ra,ffffffffc0203fdc <do_fork>
}
ffffffffc02043f8:	70f2                	ld	ra,312(sp)
ffffffffc02043fa:	7452                	ld	s0,304(sp)
ffffffffc02043fc:	74b2                	ld	s1,296(sp)
ffffffffc02043fe:	7912                	ld	s2,288(sp)
ffffffffc0204400:	6131                	addi	sp,sp,320
ffffffffc0204402:	8082                	ret

ffffffffc0204404 <proc_init>:
{
ffffffffc0204404:	1101                	addi	sp,sp,-32
ffffffffc0204406:	e426                	sd	s1,8(sp)
    elm->prev = elm->next = elm;
ffffffffc0204408:	000ad797          	auipc	a5,0xad
ffffffffc020440c:	19878793          	addi	a5,a5,408 # ffffffffc02b15a0 <proc_list>
ffffffffc0204410:	ec06                	sd	ra,24(sp)
ffffffffc0204412:	e822                	sd	s0,16(sp)
ffffffffc0204414:	e04a                	sd	s2,0(sp)
ffffffffc0204416:	000a9497          	auipc	s1,0xa9
ffffffffc020441a:	18a48493          	addi	s1,s1,394 # ffffffffc02ad5a0 <hash_list>
ffffffffc020441e:	e79c                	sd	a5,8(a5)
ffffffffc0204420:	e39c                	sd	a5,0(a5)
    for (i = 0; i < HASH_LIST_SIZE; i++)
ffffffffc0204422:	000ad717          	auipc	a4,0xad
ffffffffc0204426:	17e70713          	addi	a4,a4,382 # ffffffffc02b15a0 <proc_list>
ffffffffc020442a:	87a6                	mv	a5,s1
ffffffffc020442c:	e79c                	sd	a5,8(a5)
ffffffffc020442e:	e39c                	sd	a5,0(a5)
ffffffffc0204430:	07c1                	addi	a5,a5,16
ffffffffc0204432:	fef71de3          	bne	a4,a5,ffffffffc020442c <proc_init+0x28>
    if ((idleproc = alloc_proc()) == NULL)
ffffffffc0204436:	9c1ff0ef          	jal	ra,ffffffffc0203df6 <alloc_proc>
ffffffffc020443a:	000ad917          	auipc	s2,0xad
ffffffffc020443e:	1e690913          	addi	s2,s2,486 # ffffffffc02b1620 <idleproc>
ffffffffc0204442:	00a93023          	sd	a0,0(s2)
ffffffffc0204446:	10050d63          	beqz	a0,ffffffffc0204560 <proc_init+0x15c>
    idleproc->state = PROC_RUNNABLE;
ffffffffc020444a:	4789                	li	a5,2
ffffffffc020444c:	e11c                	sd	a5,0(a0)
    idleproc->kstack = (uintptr_t)bootstack;
ffffffffc020444e:	00004797          	auipc	a5,0x4
ffffffffc0204452:	bb278793          	addi	a5,a5,-1102 # ffffffffc0208000 <bootstack>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204456:	0b450413          	addi	s0,a0,180
    idleproc->kstack = (uintptr_t)bootstack;
ffffffffc020445a:	e91c                	sd	a5,16(a0)
    idleproc->need_resched = 1;
ffffffffc020445c:	4785                	li	a5,1
ffffffffc020445e:	ed1c                	sd	a5,24(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204460:	4641                	li	a2,16
ffffffffc0204462:	4581                	li	a1,0
ffffffffc0204464:	8522                	mv	a0,s0
ffffffffc0204466:	460010ef          	jal	ra,ffffffffc02058c6 <memset>
    return memcpy(proc->name, name, strnlen(name, PROC_NAME_LEN));
ffffffffc020446a:	45bd                	li	a1,15
ffffffffc020446c:	00003517          	auipc	a0,0x3
ffffffffc0204470:	d1450513          	addi	a0,a0,-748 # ffffffffc0207180 <default_pmm_manager+0xa88>
ffffffffc0204474:	3ca010ef          	jal	ra,ffffffffc020583e <strnlen>
ffffffffc0204478:	862a                	mv	a2,a0
ffffffffc020447a:	00003597          	auipc	a1,0x3
ffffffffc020447e:	d0658593          	addi	a1,a1,-762 # ffffffffc0207180 <default_pmm_manager+0xa88>
ffffffffc0204482:	8522                	mv	a0,s0
ffffffffc0204484:	454010ef          	jal	ra,ffffffffc02058d8 <memcpy>
    nr_process++;
ffffffffc0204488:	000ad717          	auipc	a4,0xad
ffffffffc020448c:	1a870713          	addi	a4,a4,424 # ffffffffc02b1630 <nr_process>
ffffffffc0204490:	431c                	lw	a5,0(a4)
    current = idleproc;
ffffffffc0204492:	00093683          	ld	a3,0(s2)
    int pid = kernel_thread(init_main, NULL, 0);
ffffffffc0204496:	4601                	li	a2,0
    nr_process++;
ffffffffc0204498:	2785                	addiw	a5,a5,1
    int pid = kernel_thread(init_main, NULL, 0);
ffffffffc020449a:	4581                	li	a1,0
ffffffffc020449c:	00001517          	auipc	a0,0x1
ffffffffc02044a0:	a9850513          	addi	a0,a0,-1384 # ffffffffc0204f34 <init_main>
    nr_process++;
ffffffffc02044a4:	c31c                	sw	a5,0(a4)
    current = idleproc;
ffffffffc02044a6:	000ad797          	auipc	a5,0xad
ffffffffc02044aa:	16d7b923          	sd	a3,370(a5) # ffffffffc02b1618 <current>
    int pid = kernel_thread(init_main, NULL, 0);
ffffffffc02044ae:	f07ff0ef          	jal	ra,ffffffffc02043b4 <kernel_thread>
ffffffffc02044b2:	842a                	mv	s0,a0
    if (pid <= 0)
ffffffffc02044b4:	08a05a63          	blez	a0,ffffffffc0204548 <proc_init+0x144>
    if (0 < pid && pid < MAX_PID)
ffffffffc02044b8:	6789                	lui	a5,0x2
ffffffffc02044ba:	fff5071b          	addiw	a4,a0,-1
ffffffffc02044be:	17f9                	addi	a5,a5,-2
ffffffffc02044c0:	2501                	sext.w	a0,a0
ffffffffc02044c2:	02e7e363          	bltu	a5,a4,ffffffffc02044e8 <proc_init+0xe4>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc02044c6:	45a9                	li	a1,10
ffffffffc02044c8:	759000ef          	jal	ra,ffffffffc0205420 <hash32>
ffffffffc02044cc:	02051793          	slli	a5,a0,0x20
ffffffffc02044d0:	01c7d693          	srli	a3,a5,0x1c
ffffffffc02044d4:	96a6                	add	a3,a3,s1
ffffffffc02044d6:	87b6                	mv	a5,a3
        while ((le = list_next(le)) != list)
ffffffffc02044d8:	a029                	j	ffffffffc02044e2 <proc_init+0xde>
            if (proc->pid == pid)
ffffffffc02044da:	f2c7a703          	lw	a4,-212(a5) # 1f2c <_binary_obj___user_faultread_out_size-0x83d4>
ffffffffc02044de:	06870263          	beq	a4,s0,ffffffffc0204542 <proc_init+0x13e>
    return listelm->next;
ffffffffc02044e2:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc02044e4:	fef69be3          	bne	a3,a5,ffffffffc02044da <proc_init+0xd6>
    return NULL;
ffffffffc02044e8:	4781                	li	a5,0
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc02044ea:	0b478493          	addi	s1,a5,180
ffffffffc02044ee:	4641                	li	a2,16
ffffffffc02044f0:	4581                	li	a1,0
    initproc = find_proc(pid);
ffffffffc02044f2:	000ad417          	auipc	s0,0xad
ffffffffc02044f6:	13640413          	addi	s0,s0,310 # ffffffffc02b1628 <initproc>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc02044fa:	8526                	mv	a0,s1
    initproc = find_proc(pid);
ffffffffc02044fc:	e01c                	sd	a5,0(s0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc02044fe:	3c8010ef          	jal	ra,ffffffffc02058c6 <memset>
    return memcpy(proc->name, name, strnlen(name, PROC_NAME_LEN));
ffffffffc0204502:	45bd                	li	a1,15
ffffffffc0204504:	00003517          	auipc	a0,0x3
ffffffffc0204508:	ca450513          	addi	a0,a0,-860 # ffffffffc02071a8 <default_pmm_manager+0xab0>
ffffffffc020450c:	332010ef          	jal	ra,ffffffffc020583e <strnlen>
ffffffffc0204510:	862a                	mv	a2,a0
ffffffffc0204512:	00003597          	auipc	a1,0x3
ffffffffc0204516:	c9658593          	addi	a1,a1,-874 # ffffffffc02071a8 <default_pmm_manager+0xab0>
ffffffffc020451a:	8526                	mv	a0,s1
ffffffffc020451c:	3bc010ef          	jal	ra,ffffffffc02058d8 <memcpy>
    assert(idleproc != NULL && idleproc->pid == 0);
ffffffffc0204520:	00093783          	ld	a5,0(s2)
ffffffffc0204524:	cbb5                	beqz	a5,ffffffffc0204598 <proc_init+0x194>
ffffffffc0204526:	43dc                	lw	a5,4(a5)
ffffffffc0204528:	eba5                	bnez	a5,ffffffffc0204598 <proc_init+0x194>
    assert(initproc != NULL && initproc->pid == 1);
ffffffffc020452a:	601c                	ld	a5,0(s0)
ffffffffc020452c:	c7b1                	beqz	a5,ffffffffc0204578 <proc_init+0x174>
ffffffffc020452e:	43d8                	lw	a4,4(a5)
ffffffffc0204530:	4785                	li	a5,1
ffffffffc0204532:	04f71363          	bne	a4,a5,ffffffffc0204578 <proc_init+0x174>
}
ffffffffc0204536:	60e2                	ld	ra,24(sp)
ffffffffc0204538:	6442                	ld	s0,16(sp)
ffffffffc020453a:	64a2                	ld	s1,8(sp)
ffffffffc020453c:	6902                	ld	s2,0(sp)
ffffffffc020453e:	6105                	addi	sp,sp,32
ffffffffc0204540:	8082                	ret
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc0204542:	f2878793          	addi	a5,a5,-216
ffffffffc0204546:	b755                	j	ffffffffc02044ea <proc_init+0xe6>
        panic("create init_main failed.\n");
ffffffffc0204548:	00003617          	auipc	a2,0x3
ffffffffc020454c:	c4060613          	addi	a2,a2,-960 # ffffffffc0207188 <default_pmm_manager+0xa90>
ffffffffc0204550:	0f200593          	li	a1,242
ffffffffc0204554:	00003517          	auipc	a0,0x3
ffffffffc0204558:	bfc50513          	addi	a0,a0,-1028 # ffffffffc0207150 <default_pmm_manager+0xa58>
ffffffffc020455c:	ef3fb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("cannot alloc idleproc.\n");
ffffffffc0204560:	00003617          	auipc	a2,0x3
ffffffffc0204564:	c0860613          	addi	a2,a2,-1016 # ffffffffc0207168 <default_pmm_manager+0xa70>
ffffffffc0204568:	0e400593          	li	a1,228
ffffffffc020456c:	00003517          	auipc	a0,0x3
ffffffffc0204570:	be450513          	addi	a0,a0,-1052 # ffffffffc0207150 <default_pmm_manager+0xa58>
ffffffffc0204574:	edbfb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(initproc != NULL && initproc->pid == 1);
ffffffffc0204578:	00003697          	auipc	a3,0x3
ffffffffc020457c:	c6068693          	addi	a3,a3,-928 # ffffffffc02071d8 <default_pmm_manager+0xae0>
ffffffffc0204580:	00002617          	auipc	a2,0x2
ffffffffc0204584:	dc860613          	addi	a2,a2,-568 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0204588:	0f900593          	li	a1,249
ffffffffc020458c:	00003517          	auipc	a0,0x3
ffffffffc0204590:	bc450513          	addi	a0,a0,-1084 # ffffffffc0207150 <default_pmm_manager+0xa58>
ffffffffc0204594:	ebbfb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(idleproc != NULL && idleproc->pid == 0);
ffffffffc0204598:	00003697          	auipc	a3,0x3
ffffffffc020459c:	c1868693          	addi	a3,a3,-1000 # ffffffffc02071b0 <default_pmm_manager+0xab8>
ffffffffc02045a0:	00002617          	auipc	a2,0x2
ffffffffc02045a4:	da860613          	addi	a2,a2,-600 # ffffffffc0206348 <commands+0x7f0>
ffffffffc02045a8:	0f800593          	li	a1,248
ffffffffc02045ac:	00003517          	auipc	a0,0x3
ffffffffc02045b0:	ba450513          	addi	a0,a0,-1116 # ffffffffc0207150 <default_pmm_manager+0xa58>
ffffffffc02045b4:	e9bfb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02045b8 <cpu_idle>:
{
ffffffffc02045b8:	1141                	addi	sp,sp,-16
ffffffffc02045ba:	e022                	sd	s0,0(sp)
ffffffffc02045bc:	e406                	sd	ra,8(sp)
ffffffffc02045be:	000ad417          	auipc	s0,0xad
ffffffffc02045c2:	05a40413          	addi	s0,s0,90 # ffffffffc02b1618 <current>
        if (current->need_resched)
ffffffffc02045c6:	6018                	ld	a4,0(s0)
ffffffffc02045c8:	6f1c                	ld	a5,24(a4)
ffffffffc02045ca:	dffd                	beqz	a5,ffffffffc02045c8 <cpu_idle+0x10>
            schedule();
ffffffffc02045cc:	445000ef          	jal	ra,ffffffffc0205210 <schedule>
ffffffffc02045d0:	bfdd                	j	ffffffffc02045c6 <cpu_idle+0xe>

ffffffffc02045d2 <proc_run>:
{
ffffffffc02045d2:	7179                	addi	sp,sp,-48
ffffffffc02045d4:	f026                	sd	s1,32(sp)
    if (proc == current)
ffffffffc02045d6:	000ad497          	auipc	s1,0xad
ffffffffc02045da:	04248493          	addi	s1,s1,66 # ffffffffc02b1618 <current>
ffffffffc02045de:	6094                	ld	a3,0(s1)
{
ffffffffc02045e0:	f406                	sd	ra,40(sp)
ffffffffc02045e2:	ec4a                	sd	s2,24(sp)
    if (proc == current)
ffffffffc02045e4:	02a68963          	beq	a3,a0,ffffffffc0204616 <proc_run+0x44>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02045e8:	100027f3          	csrr	a5,sstatus
ffffffffc02045ec:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02045ee:	4901                	li	s2,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02045f0:	ef95                	bnez	a5,ffffffffc020462c <proc_run+0x5a>
                     | (proc->pgdir >> RISCV_PGSHIFT);
ffffffffc02045f2:	755c                	ld	a5,168(a0)
    uintptr_t satp = ((uintptr_t)SATP_MODE_SV39 << 60)
ffffffffc02045f4:	577d                	li	a4,-1
ffffffffc02045f6:	177e                	slli	a4,a4,0x3f
                     | (proc->pgdir >> RISCV_PGSHIFT);
ffffffffc02045f8:	83b1                	srli	a5,a5,0xc
    current = proc;
ffffffffc02045fa:	e088                	sd	a0,0(s1)
    uintptr_t satp = ((uintptr_t)SATP_MODE_SV39 << 60)
ffffffffc02045fc:	8fd9                	or	a5,a5,a4
    write_csr(satp, satp);
ffffffffc02045fe:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc0204602:	12000073          	sfence.vma
    switch_to(&prev->context, &proc->context);
ffffffffc0204606:	03050593          	addi	a1,a0,48
ffffffffc020460a:	03068513          	addi	a0,a3,48
ffffffffc020460e:	319000ef          	jal	ra,ffffffffc0205126 <switch_to>
    if (flag)
ffffffffc0204612:	00091763          	bnez	s2,ffffffffc0204620 <proc_run+0x4e>
}
ffffffffc0204616:	70a2                	ld	ra,40(sp)
ffffffffc0204618:	7482                	ld	s1,32(sp)
ffffffffc020461a:	6962                	ld	s2,24(sp)
ffffffffc020461c:	6145                	addi	sp,sp,48
ffffffffc020461e:	8082                	ret
ffffffffc0204620:	70a2                	ld	ra,40(sp)
ffffffffc0204622:	7482                	ld	s1,32(sp)
ffffffffc0204624:	6962                	ld	s2,24(sp)
ffffffffc0204626:	6145                	addi	sp,sp,48
        intr_enable();
ffffffffc0204628:	b46fc06f          	j	ffffffffc020096e <intr_enable>
ffffffffc020462c:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc020462e:	b46fc0ef          	jal	ra,ffffffffc0200974 <intr_disable>
    struct proc_struct *prev = current;
ffffffffc0204632:	6094                	ld	a3,0(s1)
        return 1;
ffffffffc0204634:	6522                	ld	a0,8(sp)
ffffffffc0204636:	4905                	li	s2,1
ffffffffc0204638:	bf6d                	j	ffffffffc02045f2 <proc_run+0x20>

ffffffffc020463a <set_proc_name>:
{
ffffffffc020463a:	1101                	addi	sp,sp,-32
ffffffffc020463c:	e822                	sd	s0,16(sp)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc020463e:	0b450413          	addi	s0,a0,180
{
ffffffffc0204642:	e426                	sd	s1,8(sp)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204644:	4641                	li	a2,16
{
ffffffffc0204646:	84ae                	mv	s1,a1
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204648:	8522                	mv	a0,s0
ffffffffc020464a:	4581                	li	a1,0
{
ffffffffc020464c:	ec06                	sd	ra,24(sp)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc020464e:	278010ef          	jal	ra,ffffffffc02058c6 <memset>
    return memcpy(proc->name, name, strnlen(name, PROC_NAME_LEN));
ffffffffc0204652:	45bd                	li	a1,15
ffffffffc0204654:	8526                	mv	a0,s1
ffffffffc0204656:	1e8010ef          	jal	ra,ffffffffc020583e <strnlen>
ffffffffc020465a:	862a                	mv	a2,a0
ffffffffc020465c:	8522                	mv	a0,s0
}
ffffffffc020465e:	6442                	ld	s0,16(sp)
ffffffffc0204660:	60e2                	ld	ra,24(sp)
    return memcpy(proc->name, name, strnlen(name, PROC_NAME_LEN));
ffffffffc0204662:	85a6                	mv	a1,s1
}
ffffffffc0204664:	64a2                	ld	s1,8(sp)
ffffffffc0204666:	6105                	addi	sp,sp,32
    return memcpy(proc->name, name, strnlen(name, PROC_NAME_LEN));
ffffffffc0204668:	2700106f          	j	ffffffffc02058d8 <memcpy>

ffffffffc020466c <find_proc>:
    if (0 < pid && pid < MAX_PID)
ffffffffc020466c:	6789                	lui	a5,0x2
ffffffffc020466e:	fff5071b          	addiw	a4,a0,-1
ffffffffc0204672:	17f9                	addi	a5,a5,-2
ffffffffc0204674:	04e7e163          	bltu	a5,a4,ffffffffc02046b6 <find_proc+0x4a>
{
ffffffffc0204678:	1141                	addi	sp,sp,-16
ffffffffc020467a:	e022                	sd	s0,0(sp)
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc020467c:	45a9                	li	a1,10
ffffffffc020467e:	842a                	mv	s0,a0
ffffffffc0204680:	2501                	sext.w	a0,a0
{
ffffffffc0204682:	e406                	sd	ra,8(sp)
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0204684:	59d000ef          	jal	ra,ffffffffc0205420 <hash32>
ffffffffc0204688:	02051793          	slli	a5,a0,0x20
ffffffffc020468c:	01c7d513          	srli	a0,a5,0x1c
ffffffffc0204690:	000a9797          	auipc	a5,0xa9
ffffffffc0204694:	f1078793          	addi	a5,a5,-240 # ffffffffc02ad5a0 <hash_list>
ffffffffc0204698:	953e                	add	a0,a0,a5
ffffffffc020469a:	87aa                	mv	a5,a0
        while ((le = list_next(le)) != list)
ffffffffc020469c:	a029                	j	ffffffffc02046a6 <find_proc+0x3a>
            if (proc->pid == pid)
ffffffffc020469e:	f2c7a703          	lw	a4,-212(a5)
ffffffffc02046a2:	00870c63          	beq	a4,s0,ffffffffc02046ba <find_proc+0x4e>
ffffffffc02046a6:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc02046a8:	fef51be3          	bne	a0,a5,ffffffffc020469e <find_proc+0x32>
}
ffffffffc02046ac:	60a2                	ld	ra,8(sp)
ffffffffc02046ae:	6402                	ld	s0,0(sp)
    return NULL;
ffffffffc02046b0:	4501                	li	a0,0
}
ffffffffc02046b2:	0141                	addi	sp,sp,16
ffffffffc02046b4:	8082                	ret
    return NULL;
ffffffffc02046b6:	4501                	li	a0,0
}
ffffffffc02046b8:	8082                	ret
ffffffffc02046ba:	60a2                	ld	ra,8(sp)
ffffffffc02046bc:	6402                	ld	s0,0(sp)
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc02046be:	f2878513          	addi	a0,a5,-216
}
ffffffffc02046c2:	0141                	addi	sp,sp,16
ffffffffc02046c4:	8082                	ret

ffffffffc02046c6 <do_exit>:
//lab5 function4 2510720
// 模块二需要子进程退出和唤醒父进程，复用这些已声明的系统调用后端。
// lab5 function4: 退出当前进程
int
do_exit(int error_code)
{
ffffffffc02046c6:	7179                	addi	sp,sp,-48
ffffffffc02046c8:	f022                	sd	s0,32(sp)
    if (current == idleproc || current == initproc)
ffffffffc02046ca:	000ad417          	auipc	s0,0xad
ffffffffc02046ce:	f4e40413          	addi	s0,s0,-178 # ffffffffc02b1618 <current>
ffffffffc02046d2:	601c                	ld	a5,0(s0)
{
ffffffffc02046d4:	f406                	sd	ra,40(sp)
ffffffffc02046d6:	ec26                	sd	s1,24(sp)
ffffffffc02046d8:	e84a                	sd	s2,16(sp)
ffffffffc02046da:	e44e                	sd	s3,8(sp)
    if (current == idleproc || current == initproc)
ffffffffc02046dc:	000ad717          	auipc	a4,0xad
ffffffffc02046e0:	f4473703          	ld	a4,-188(a4) # ffffffffc02b1620 <idleproc>
ffffffffc02046e4:	06e78d63          	beq	a5,a4,ffffffffc020475e <do_exit+0x98>
ffffffffc02046e8:	000ad497          	auipc	s1,0xad
ffffffffc02046ec:	f4048493          	addi	s1,s1,-192 # ffffffffc02b1628 <initproc>
ffffffffc02046f0:	6098                	ld	a4,0(s1)
ffffffffc02046f2:	06e78663          	beq	a5,a4,ffffffffc020475e <do_exit+0x98>
    {
        panic("cannot exit idle or init process");
    }

    // 切回内核页表，解除当前进程对用户地址空间的引用。
    release_current_mm();
ffffffffc02046f6:	892a                	mv	s2,a0
ffffffffc02046f8:	889ff0ef          	jal	ra,ffffffffc0203f80 <release_current_mm>

    intr_disable();
ffffffffc02046fc:	a78fc0ef          	jal	ra,ffffffffc0200974 <intr_disable>
    current->exit_code = error_code;
ffffffffc0204700:	601c                	ld	a5,0(s0)
    current->state = PROC_ZOMBIE;
ffffffffc0204702:	470d                	li	a4,3

    struct proc_struct *parent = current->parent;
ffffffffc0204704:	7388                	ld	a0,32(a5)
    current->state = PROC_ZOMBIE;
ffffffffc0204706:	c398                	sw	a4,0(a5)
    current->exit_code = error_code;
ffffffffc0204708:	0f27a423          	sw	s2,232(a5)
    if (parent->wait_state == WT_CHILD)
ffffffffc020470c:	0ec52703          	lw	a4,236(a0)
ffffffffc0204710:	800007b7          	lui	a5,0x80000
ffffffffc0204714:	0785                	addi	a5,a5,1
ffffffffc0204716:	06f70e63          	beq	a4,a5,ffffffffc0204792 <do_exit+0xcc>
    {
        wakeup_proc(parent);
    }

    // 将退出进程的子进程转交给 initproc。
    while (current->cptr != NULL)
ffffffffc020471a:	6018                	ld	a4,0(s0)
ffffffffc020471c:	7b7c                	ld	a5,240(a4)
ffffffffc020471e:	cfa1                	beqz	a5,ffffffffc0204776 <do_exit+0xb0>
        {
            child->optr->yptr = child;
        }
        initproc->cptr = child;

        if (child->state == PROC_ZOMBIE && initproc->wait_state == WT_CHILD)
ffffffffc0204720:	800009b7          	lui	s3,0x80000
ffffffffc0204724:	490d                	li	s2,3
ffffffffc0204726:	0985                	addi	s3,s3,1
ffffffffc0204728:	a021                	j	ffffffffc0204730 <do_exit+0x6a>
    while (current->cptr != NULL)
ffffffffc020472a:	6018                	ld	a4,0(s0)
ffffffffc020472c:	7b7c                	ld	a5,240(a4)
ffffffffc020472e:	c7a1                	beqz	a5,ffffffffc0204776 <do_exit+0xb0>
        current->cptr = child->optr;
ffffffffc0204730:	1007b683          	ld	a3,256(a5) # ffffffff80000100 <_binary_obj___user_exit_out_size+0xffffffff7fff4870>
        child->parent = initproc;
ffffffffc0204734:	6088                	ld	a0,0(s1)
        current->cptr = child->optr;
ffffffffc0204736:	fb74                	sd	a3,240(a4)
        child->optr = initproc->cptr;
ffffffffc0204738:	7978                	ld	a4,240(a0)
        child->parent = initproc;
ffffffffc020473a:	f388                	sd	a0,32(a5)
        child->yptr = NULL;
ffffffffc020473c:	0e07bc23          	sd	zero,248(a5)
        child->optr = initproc->cptr;
ffffffffc0204740:	10e7b023          	sd	a4,256(a5)
        if (child->optr != NULL)
ffffffffc0204744:	c311                	beqz	a4,ffffffffc0204748 <do_exit+0x82>
            child->optr->yptr = child;
ffffffffc0204746:	ff7c                	sd	a5,248(a4)
        if (child->state == PROC_ZOMBIE && initproc->wait_state == WT_CHILD)
ffffffffc0204748:	4398                	lw	a4,0(a5)
        initproc->cptr = child;
ffffffffc020474a:	f97c                	sd	a5,240(a0)
        if (child->state == PROC_ZOMBIE && initproc->wait_state == WT_CHILD)
ffffffffc020474c:	fd271fe3          	bne	a4,s2,ffffffffc020472a <do_exit+0x64>
ffffffffc0204750:	0ec52783          	lw	a5,236(a0)
ffffffffc0204754:	fd379be3          	bne	a5,s3,ffffffffc020472a <do_exit+0x64>
        {
            wakeup_proc(initproc);
ffffffffc0204758:	239000ef          	jal	ra,ffffffffc0205190 <wakeup_proc>
ffffffffc020475c:	b7f9                	j	ffffffffc020472a <do_exit+0x64>
        panic("cannot exit idle or init process");
ffffffffc020475e:	00003617          	auipc	a2,0x3
ffffffffc0204762:	aa260613          	addi	a2,a2,-1374 # ffffffffc0207200 <default_pmm_manager+0xb08>
ffffffffc0204766:	37800593          	li	a1,888
ffffffffc020476a:	00003517          	auipc	a0,0x3
ffffffffc020476e:	9e650513          	addi	a0,a0,-1562 # ffffffffc0207150 <default_pmm_manager+0xa58>
ffffffffc0204772:	cddfb0ef          	jal	ra,ffffffffc020044e <__panic>
        }
    }

    // 内核栈和进程控制块由父进程在 do_wait() 中释放。
    schedule();
ffffffffc0204776:	29b000ef          	jal	ra,ffffffffc0205210 <schedule>
    panic("zombie process resumed");
ffffffffc020477a:	00003617          	auipc	a2,0x3
ffffffffc020477e:	aae60613          	addi	a2,a2,-1362 # ffffffffc0207228 <default_pmm_manager+0xb30>
ffffffffc0204782:	3a000593          	li	a1,928
ffffffffc0204786:	00003517          	auipc	a0,0x3
ffffffffc020478a:	9ca50513          	addi	a0,a0,-1590 # ffffffffc0207150 <default_pmm_manager+0xa58>
ffffffffc020478e:	cc1fb0ef          	jal	ra,ffffffffc020044e <__panic>
        wakeup_proc(parent);
ffffffffc0204792:	1ff000ef          	jal	ra,ffffffffc0205190 <wakeup_proc>
ffffffffc0204796:	b751                	j	ffffffffc020471a <do_exit+0x54>

ffffffffc0204798 <do_execve>:
    struct mm_struct *old_mm = current->mm;
ffffffffc0204798:	000ad797          	auipc	a5,0xad
ffffffffc020479c:	e8078793          	addi	a5,a5,-384 # ffffffffc02b1618 <current>
ffffffffc02047a0:	6398                	ld	a4,0(a5)
{
ffffffffc02047a2:	7129                	addi	sp,sp,-320
ffffffffc02047a4:	fa22                	sd	s0,304(sp)
ffffffffc02047a6:	f626                	sd	s1,296(sp)
ffffffffc02047a8:	f24a                	sd	s2,288(sp)
ffffffffc02047aa:	ee4e                	sd	s3,280(sp)
ffffffffc02047ac:	ea52                	sd	s4,272(sp)
ffffffffc02047ae:	fe06                	sd	ra,312(sp)
ffffffffc02047b0:	e656                	sd	s5,264(sp)
ffffffffc02047b2:	e25a                	sd	s6,256(sp)
ffffffffc02047b4:	fdde                	sd	s7,248(sp)
ffffffffc02047b6:	f9e2                	sd	s8,240(sp)
ffffffffc02047b8:	f5e6                	sd	s9,232(sp)
ffffffffc02047ba:	f1ea                	sd	s10,224(sp)
ffffffffc02047bc:	edee                	sd	s11,216(sp)
ffffffffc02047be:	47bd                	li	a5,15
    struct mm_struct *old_mm = current->mm;
ffffffffc02047c0:	02873983          	ld	s3,40(a4)
{
ffffffffc02047c4:	892a                	mv	s2,a0
ffffffffc02047c6:	84b2                	mv	s1,a2
ffffffffc02047c8:	8a36                	mv	s4,a3
ffffffffc02047ca:	443d                	li	s0,15
ffffffffc02047cc:	00b7e363          	bltu	a5,a1,ffffffffc02047d2 <do_execve+0x3a>
ffffffffc02047d0:	842e                	mv	s0,a1
    if (!exec_source_readable(old_mm, name, len) ||
ffffffffc02047d2:	8622                	mv	a2,s0
ffffffffc02047d4:	85ca                	mv	a1,s2
ffffffffc02047d6:	854e                	mv	a0,s3
ffffffffc02047d8:	eb2ff0ef          	jal	ra,ffffffffc0203e8a <exec_source_readable>
ffffffffc02047dc:	3c050e63          	beqz	a0,ffffffffc0204bb8 <do_execve+0x420>
        !exec_source_readable(old_mm, binary, size))
ffffffffc02047e0:	8652                	mv	a2,s4
ffffffffc02047e2:	85a6                	mv	a1,s1
ffffffffc02047e4:	854e                	mv	a0,s3
ffffffffc02047e6:	ea4ff0ef          	jal	ra,ffffffffc0203e8a <exec_source_readable>
    if (!exec_source_readable(old_mm, name, len) ||
ffffffffc02047ea:	3c050763          	beqz	a0,ffffffffc0204bb8 <do_execve+0x420>
    memcpy(local_name, name, len);
ffffffffc02047ee:	8622                	mv	a2,s0
ffffffffc02047f0:	85ca                	mv	a1,s2
ffffffffc02047f2:	00a8                	addi	a0,sp,72
ffffffffc02047f4:	0e4010ef          	jal	ra,ffffffffc02058d8 <memcpy>
    local_name[len] = '\0';
ffffffffc02047f8:	099c                	addi	a5,sp,208
ffffffffc02047fa:	943e                	add	s0,s0,a5
ffffffffc02047fc:	f6040c23          	sb	zero,-136(s0)
    if (old_mm != NULL)
ffffffffc0204800:	24098563          	beqz	s3,ffffffffc0204a4a <do_execve+0x2b2>
        image_pages = ROUNDUP(size, PGSIZE) / PGSIZE;
ffffffffc0204804:	6785                	lui	a5,0x1
ffffffffc0204806:	17fd                	addi	a5,a5,-1
ffffffffc0204808:	97d2                	add	a5,a5,s4
ffffffffc020480a:	83b1                	srli	a5,a5,0xc
        image = alloc_pages(image_pages);
ffffffffc020480c:	853e                	mv	a0,a5
        image_pages = ROUNDUP(size, PGSIZE) / PGSIZE;
ffffffffc020480e:	e43e                	sd	a5,8(sp)
        image = alloc_pages(image_pages);
ffffffffc0204810:	ea2fd0ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc0204814:	89aa                	mv	s3,a0
        if (image == NULL)
ffffffffc0204816:	3c050f63          	beqz	a0,ffffffffc0204bf4 <do_execve+0x45c>
    return page - pages + nbase;
ffffffffc020481a:	000adb97          	auipc	s7,0xad
ffffffffc020481e:	de6b8b93          	addi	s7,s7,-538 # ffffffffc02b1600 <pages>
ffffffffc0204822:	000bb503          	ld	a0,0(s7)
    return KADDR(page2pa(page));
ffffffffc0204826:	000adb17          	auipc	s6,0xad
ffffffffc020482a:	dd2b0b13          	addi	s6,s6,-558 # ffffffffc02b15f8 <npage>
    return page - pages + nbase;
ffffffffc020482e:	00003a97          	auipc	s5,0x3
ffffffffc0204832:	04aaba83          	ld	s5,74(s5) # ffffffffc0207878 <nbase>
ffffffffc0204836:	40a98533          	sub	a0,s3,a0
ffffffffc020483a:	8519                	srai	a0,a0,0x6
    return KADDR(page2pa(page));
ffffffffc020483c:	547d                	li	s0,-1
ffffffffc020483e:	000b3783          	ld	a5,0(s6)
    return page - pages + nbase;
ffffffffc0204842:	9556                	add	a0,a0,s5
    return KADDR(page2pa(page));
ffffffffc0204844:	8031                	srli	s0,s0,0xc
ffffffffc0204846:	00857733          	and	a4,a0,s0
    return page2ppn(page) << PGSHIFT;
ffffffffc020484a:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc020484c:	44f77363          	bgeu	a4,a5,ffffffffc0204c92 <do_execve+0x4fa>
ffffffffc0204850:	000ad917          	auipc	s2,0xad
ffffffffc0204854:	dc090913          	addi	s2,s2,-576 # ffffffffc02b1610 <va_pa_offset>
ffffffffc0204858:	00093783          	ld	a5,0(s2)
        memcpy(page2kva(image), binary, size);
ffffffffc020485c:	8652                	mv	a2,s4
ffffffffc020485e:	85a6                	mv	a1,s1
ffffffffc0204860:	953e                	add	a0,a0,a5
ffffffffc0204862:	076010ef          	jal	ra,ffffffffc02058d8 <memcpy>
    return page - pages + nbase;
ffffffffc0204866:	000bb683          	ld	a3,0(s7)
    return KADDR(page2pa(page));
ffffffffc020486a:	000b3783          	ld	a5,0(s6)
    return page - pages + nbase;
ffffffffc020486e:	40d986b3          	sub	a3,s3,a3
ffffffffc0204872:	8699                	srai	a3,a3,0x6
ffffffffc0204874:	96d6                	add	a3,a3,s5
    return KADDR(page2pa(page));
ffffffffc0204876:	8c75                	and	s0,s0,a3
    return page2ppn(page) << PGSHIFT;
ffffffffc0204878:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020487a:	40f47d63          	bgeu	s0,a5,ffffffffc0204c94 <do_execve+0x4fc>
ffffffffc020487e:	00093483          	ld	s1,0(s2)
ffffffffc0204882:	94b6                	add	s1,s1,a3
    release_current_mm();
ffffffffc0204884:	efcff0ef          	jal	ra,ffffffffc0203f80 <release_current_mm>
    assert(current->mm == NULL && current->tf != NULL);
ffffffffc0204888:	000ad797          	auipc	a5,0xad
ffffffffc020488c:	d9078793          	addi	a5,a5,-624 # ffffffffc02b1618 <current>
ffffffffc0204890:	639c                	ld	a5,0(a5)
ffffffffc0204892:	7798                	ld	a4,40(a5)
ffffffffc0204894:	40071c63          	bnez	a4,ffffffffc0204cac <do_execve+0x514>
ffffffffc0204898:	73dc                	ld	a5,160(a5)
ffffffffc020489a:	40078963          	beqz	a5,ffffffffc0204cac <do_execve+0x514>
    if (size < sizeof(elf))
ffffffffc020489e:	03f00793          	li	a5,63
ffffffffc02048a2:	2947f563          	bgeu	a5,s4,ffffffffc0204b2c <do_execve+0x394>
    memcpy(&elf, binary, sizeof(elf));
ffffffffc02048a6:	04000613          	li	a2,64
ffffffffc02048aa:	85a6                	mv	a1,s1
ffffffffc02048ac:	0908                	addi	a0,sp,144
ffffffffc02048ae:	02a010ef          	jal	ra,ffffffffc02058d8 <memcpy>
        elf.e_elf[0] != ELF_CLASS_64 || elf.e_elf[1] != ELF_DATA_LSB ||
ffffffffc02048b2:	67ca                	ld	a5,144(sp)
ffffffffc02048b4:	577d                	li	a4,-1
ffffffffc02048b6:	8341                	srli	a4,a4,0x10
ffffffffc02048b8:	8ff9                	and	a5,a5,a4
    if (elf.e_magic != ELF_MAGIC ||
ffffffffc02048ba:	00003717          	auipc	a4,0x3
ffffffffc02048be:	fc673703          	ld	a4,-58(a4) # ffffffffc0207880 <nbase+0x8>
ffffffffc02048c2:	26e79563          	bne	a5,a4,ffffffffc0204b2c <do_execve+0x394>
        elf.e_type != ELF_TYPE_EXEC || elf.e_machine != ELF_MACHINE_RISCV ||
ffffffffc02048c6:	0a016703          	lwu	a4,160(sp)
ffffffffc02048ca:	00f307b7          	lui	a5,0xf30
ffffffffc02048ce:	0789                	addi	a5,a5,2
ffffffffc02048d0:	24f71e63          	bne	a4,a5,ffffffffc0204b2c <do_execve+0x394>
ffffffffc02048d4:	0c615703          	lhu	a4,198(sp)
ffffffffc02048d8:	03800793          	li	a5,56
ffffffffc02048dc:	24f71863          	bne	a4,a5,ffffffffc0204b2c <do_execve+0x394>
        elf.e_phoff > size ||
ffffffffc02048e0:	77ca                	ld	a5,176(sp)
        elf.e_phentsize != sizeof(struct proghdr) ||
ffffffffc02048e2:	24fa6563          	bltu	s4,a5,ffffffffc0204b2c <do_execve+0x394>
        elf.e_phnum > (size - elf.e_phoff) / sizeof(struct proghdr))
ffffffffc02048e6:	40fa07b3          	sub	a5,s4,a5
ffffffffc02048ea:	02e7d7b3          	divu	a5,a5,a4
ffffffffc02048ee:	0c815703          	lhu	a4,200(sp)
        elf.e_phoff > size ||
ffffffffc02048f2:	22e7ed63          	bltu	a5,a4,ffffffffc0204b2c <do_execve+0x394>
    struct mm_struct *mm = mm_create();
ffffffffc02048f6:	e0dfe0ef          	jal	ra,ffffffffc0203702 <mm_create>
ffffffffc02048fa:	842a                	mv	s0,a0
    if (mm == NULL)
ffffffffc02048fc:	2e050463          	beqz	a0,ffffffffc0204be4 <do_execve+0x44c>
    if ((page = alloc_page()) == NULL)
ffffffffc0204900:	4505                	li	a0,1
ffffffffc0204902:	db0fd0ef          	jal	ra,ffffffffc0201eb2 <alloc_pages>
ffffffffc0204906:	2c050d63          	beqz	a0,ffffffffc0204be0 <do_execve+0x448>
    return page - pages + nbase;
ffffffffc020490a:	000add17          	auipc	s10,0xad
ffffffffc020490e:	cf6d0d13          	addi	s10,s10,-778 # ffffffffc02b1600 <pages>
ffffffffc0204912:	000d3683          	ld	a3,0(s10)
ffffffffc0204916:	00003717          	auipc	a4,0x3
ffffffffc020491a:	f6273703          	ld	a4,-158(a4) # ffffffffc0207878 <nbase>
    return KADDR(page2pa(page));
ffffffffc020491e:	000adc97          	auipc	s9,0xad
ffffffffc0204922:	cdac8c93          	addi	s9,s9,-806 # ffffffffc02b15f8 <npage>
    return page - pages + nbase;
ffffffffc0204926:	40d506b3          	sub	a3,a0,a3
ffffffffc020492a:	8699                	srai	a3,a3,0x6
ffffffffc020492c:	96ba                	add	a3,a3,a4
ffffffffc020492e:	f03a                	sd	a4,32(sp)
    return KADDR(page2pa(page));
ffffffffc0204930:	000cb783          	ld	a5,0(s9)
ffffffffc0204934:	577d                	li	a4,-1
ffffffffc0204936:	8331                	srli	a4,a4,0xc
ffffffffc0204938:	e03a                	sd	a4,0(sp)
ffffffffc020493a:	8f75                	and	a4,a4,a3
    return page2ppn(page) << PGSHIFT;
ffffffffc020493c:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020493e:	34f77b63          	bgeu	a4,a5,ffffffffc0204c94 <do_execve+0x4fc>
ffffffffc0204942:	000adc17          	auipc	s8,0xad
ffffffffc0204946:	ccec0c13          	addi	s8,s8,-818 # ffffffffc02b1610 <va_pa_offset>
ffffffffc020494a:	000c3903          	ld	s2,0(s8)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc020494e:	6605                	lui	a2,0x1
ffffffffc0204950:	000ad597          	auipc	a1,0xad
ffffffffc0204954:	ca05b583          	ld	a1,-864(a1) # ffffffffc02b15f0 <boot_pgdir_va>
ffffffffc0204958:	9936                	add	s2,s2,a3
ffffffffc020495a:	854a                	mv	a0,s2
ffffffffc020495c:	77d000ef          	jal	ra,ffffffffc02058d8 <memcpy>
    for (size_t i = 0; i < elf.e_phnum; i++)
ffffffffc0204960:	0c815783          	lhu	a5,200(sp)
    mm->pgdir = pgdir;
ffffffffc0204964:	01243c23          	sd	s2,24(s0)
    for (size_t i = 0; i < elf.e_phnum; i++)
ffffffffc0204968:	24078663          	beqz	a5,ffffffffc0204bb4 <do_execve+0x41c>
ffffffffc020496c:	4a81                	li	s5,0
    bool entry_is_executable = 0;
ffffffffc020496e:	f402                	sd	zero,40(sp)
    for (size_t i = 0; i < elf.e_phnum; i++)
ffffffffc0204970:	4b01                	li	s6,0
        uintptr_t page_end = ROUNDUP(seg_end, PGSIZE);
ffffffffc0204972:	ec4e                	sd	s3,24(sp)
ffffffffc0204974:	e852                	sd	s4,16(sp)
ffffffffc0204976:	a801                	j	ffffffffc0204986 <do_execve+0x1ee>
    for (size_t i = 0; i < elf.e_phnum; i++)
ffffffffc0204978:	0c815783          	lhu	a5,200(sp)
ffffffffc020497c:	0b05                	addi	s6,s6,1
ffffffffc020497e:	038a8a93          	addi	s5,s5,56
ffffffffc0204982:	1afb7d63          	bgeu	s6,a5,ffffffffc0204b3c <do_execve+0x3a4>
        memcpy(&ph, binary + elf.e_phoff + i * sizeof(ph), sizeof(ph));
ffffffffc0204986:	75ca                	ld	a1,176(sp)
ffffffffc0204988:	03800613          	li	a2,56
ffffffffc020498c:	08a8                	addi	a0,sp,88
ffffffffc020498e:	95d6                	add	a1,a1,s5
ffffffffc0204990:	95a6                	add	a1,a1,s1
ffffffffc0204992:	747000ef          	jal	ra,ffffffffc02058d8 <memcpy>
        if (ph.p_type != ELF_PT_LOAD)
ffffffffc0204996:	46e6                	lw	a3,88(sp)
ffffffffc0204998:	4785                	li	a5,1
ffffffffc020499a:	fcf69fe3          	bne	a3,a5,ffffffffc0204978 <do_execve+0x1e0>
        if (ph.p_filesz > ph.p_memsz)
ffffffffc020499e:	7566                	ld	a0,120(sp)
ffffffffc02049a0:	660a                	ld	a2,128(sp)
ffffffffc02049a2:	08a66063          	bltu	a2,a0,ffffffffc0204a22 <do_execve+0x28a>
        if (ph.p_memsz == 0)
ffffffffc02049a6:	da69                	beqz	a2,ffffffffc0204978 <do_execve+0x1e0>
        if (ph.p_offset > size || ph.p_filesz > size - ph.p_offset ||
ffffffffc02049a8:	7786                	ld	a5,96(sp)
ffffffffc02049aa:	6742                	ld	a4,16(sp)
ffffffffc02049ac:	06f76b63          	bltu	a4,a5,ffffffffc0204a22 <do_execve+0x28a>
ffffffffc02049b0:	40f707b3          	sub	a5,a4,a5
ffffffffc02049b4:	06a7e763          	bltu	a5,a0,ffffffffc0204a22 <do_execve+0x28a>
            ph.p_va < USERBASE || ph.p_va >= stack_bottom ||
ffffffffc02049b8:	75a6                	ld	a1,104(sp)
        if (ph.p_offset > size || ph.p_filesz > size - ph.p_offset ||
ffffffffc02049ba:	ffe007b7          	lui	a5,0xffe00
ffffffffc02049be:	7fd00737          	lui	a4,0x7fd00
ffffffffc02049c2:	97ae                	add	a5,a5,a1
ffffffffc02049c4:	04e7ff63          	bgeu	a5,a4,ffffffffc0204a22 <do_execve+0x28a>
            ph.p_memsz > stack_bottom - ph.p_va)
ffffffffc02049c8:	7ff007b7          	lui	a5,0x7ff00
ffffffffc02049cc:	8f8d                	sub	a5,a5,a1
            ph.p_va < USERBASE || ph.p_va >= stack_bottom ||
ffffffffc02049ce:	04c7ea63          	bltu	a5,a2,ffffffffc0204a22 <do_execve+0x28a>
        uintptr_t page_end = ROUNDUP(seg_end, PGSIZE);
ffffffffc02049d2:	6805                	lui	a6,0x1
ffffffffc02049d4:	641c                	ld	a5,8(s0)
        uintptr_t seg_end = ph.p_va + ph.p_memsz;
ffffffffc02049d6:	00b60933          	add	s2,a2,a1
        uintptr_t page_end = ROUNDUP(seg_end, PGSIZE);
ffffffffc02049da:	187d                	addi	a6,a6,-1
        uintptr_t page_start = ROUNDDOWN(ph.p_va, PGSIZE);
ffffffffc02049dc:	777d                	lui	a4,0xfffff
        uintptr_t page_end = ROUNDUP(seg_end, PGSIZE);
ffffffffc02049de:	9942                	add	s2,s2,a6
        uintptr_t page_start = ROUNDDOWN(ph.p_va, PGSIZE);
ffffffffc02049e0:	00e5fa33          	and	s4,a1,a4
        uintptr_t page_end = ROUNDUP(seg_end, PGSIZE);
ffffffffc02049e4:	00e97933          	and	s2,s2,a4
        while ((le = list_next(le)) != list)
ffffffffc02049e8:	00f40d63          	beq	s0,a5,ffffffffc0204a02 <do_execve+0x26a>
            if (page_start < vma->vm_end && page_end > vma->vm_start)
ffffffffc02049ec:	ff07b703          	ld	a4,-16(a5) # 7feffff0 <_binary_obj___user_exit_out_size+0x7fef4760>
ffffffffc02049f0:	00ea7663          	bgeu	s4,a4,ffffffffc02049fc <do_execve+0x264>
ffffffffc02049f4:	fe87b703          	ld	a4,-24(a5)
ffffffffc02049f8:	03276563          	bltu	a4,s2,ffffffffc0204a22 <do_execve+0x28a>
ffffffffc02049fc:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc02049fe:	fef417e3          	bne	s0,a5,ffffffffc02049ec <do_execve+0x254>
        if (ph.p_flags & (ELF_PF_R | ELF_PF_W))
ffffffffc0204a02:	47f6                	lw	a5,92(sp)
ffffffffc0204a04:	0067f713          	andi	a4,a5,6
        if (ph.p_flags & ELF_PF_W)
ffffffffc0204a08:	0027f893          	andi	a7,a5,2
        if (ph.p_flags & ELF_PF_X)
ffffffffc0204a0c:	8b85                	andi	a5,a5,1
        if (ph.p_flags & (ELF_PF_R | ELF_PF_W))
ffffffffc0204a0e:	c321                	beqz	a4,ffffffffc0204a4e <do_execve+0x2b6>
        if (ph.p_flags & ELF_PF_W)
ffffffffc0204a10:	10089a63          	bnez	a7,ffffffffc0204b24 <do_execve+0x38c>
            perm |= PTE_R;
ffffffffc0204a14:	05200d93          	li	s11,82
        if (ph.p_flags & ELF_PF_X)
ffffffffc0204a18:	cba9                	beqz	a5,ffffffffc0204a6a <do_execve+0x2d2>
ffffffffc0204a1a:	05a00d93          	li	s11,90
ffffffffc0204a1e:	4695                	li	a3,5
ffffffffc0204a20:	a82d                	j	ffffffffc0204a5a <do_execve+0x2c2>
        ret = -E_INVAL_ELF;
ffffffffc0204a22:	69e2                	ld	s3,24(sp)
ffffffffc0204a24:	5be1                	li	s7,-8
    exit_mmap(mm);
ffffffffc0204a26:	8522                	mv	a0,s0
ffffffffc0204a28:	f99fe0ef          	jal	ra,ffffffffc02039c0 <exit_mmap>
    put_pgdir(mm);
ffffffffc0204a2c:	8522                	mv	a0,s0
ffffffffc0204a2e:	cdcff0ef          	jal	ra,ffffffffc0203f0a <put_pgdir>
    mm_destroy(mm);
ffffffffc0204a32:	8522                	mv	a0,s0
ffffffffc0204a34:	e0ffe0ef          	jal	ra,ffffffffc0203842 <mm_destroy>
    if (image != NULL)
ffffffffc0204a38:	00098663          	beqz	s3,ffffffffc0204a44 <do_execve+0x2ac>
        free_pages(image, image_pages);
ffffffffc0204a3c:	65a2                	ld	a1,8(sp)
ffffffffc0204a3e:	854e                	mv	a0,s3
ffffffffc0204a40:	cb0fd0ef          	jal	ra,ffffffffc0201ef0 <free_pages>
        return do_exit(ret);
ffffffffc0204a44:	855e                	mv	a0,s7
ffffffffc0204a46:	c81ff0ef          	jal	ra,ffffffffc02046c6 <do_exit>
    size_t image_pages = 0;
ffffffffc0204a4a:	e402                	sd	zero,8(sp)
ffffffffc0204a4c:	bd25                	j	ffffffffc0204884 <do_execve+0xec>
        if (ph.p_flags & ELF_PF_W)
ffffffffc0204a4e:	0c089263          	bnez	a7,ffffffffc0204b12 <do_execve+0x37a>
        if (ph.p_flags & ELF_PF_X)
ffffffffc0204a52:	dbe1                	beqz	a5,ffffffffc0204a22 <do_execve+0x28a>
ffffffffc0204a54:	05800d93          	li	s11,88
ffffffffc0204a58:	4691                	li	a3,4
            if (ph.p_va <= elf.e_entry && elf.e_entry < ph.p_va + ph.p_filesz)
ffffffffc0204a5a:	77aa                	ld	a5,168(sp)
ffffffffc0204a5c:	00b7e763          	bltu	a5,a1,ffffffffc0204a6a <do_execve+0x2d2>
ffffffffc0204a60:	952e                	add	a0,a0,a1
ffffffffc0204a62:	00a7f463          	bgeu	a5,a0,ffffffffc0204a6a <do_execve+0x2d2>
                entry_is_executable = 1;
ffffffffc0204a66:	4785                	li	a5,1
ffffffffc0204a68:	f43e                	sd	a5,40(sp)
        if ((ret = mm_map(mm, ph.p_va, ph.p_memsz, vm_flags, NULL)) != 0)
ffffffffc0204a6a:	4701                	li	a4,0
ffffffffc0204a6c:	8522                	mv	a0,s0
ffffffffc0204a6e:	e27fe0ef          	jal	ra,ffffffffc0203894 <mm_map>
ffffffffc0204a72:	16051463          	bnez	a0,ffffffffc0204bda <do_execve+0x442>
        uintptr_t file_end = ph.p_va + ph.p_filesz;
ffffffffc0204a76:	7ba6                	ld	s7,104(sp)
ffffffffc0204a78:	77e6                	ld	a5,120(sp)
ffffffffc0204a7a:	9bbe                	add	s7,s7,a5
        for (uintptr_t va = page_start; va < page_end; va += PGSIZE)
ffffffffc0204a7c:	ef2a7ee3          	bgeu	s4,s2,ffffffffc0204978 <do_execve+0x1e0>
            struct Page *page = pgdir_alloc_page(mm->pgdir, va, perm);
ffffffffc0204a80:	6c08                	ld	a0,24(s0)
ffffffffc0204a82:	fc56                	sd	s5,56(sp)
ffffffffc0204a84:	8ad2                	mv	s5,s4
ffffffffc0204a86:	866e                	mv	a2,s11
ffffffffc0204a88:	85d6                	mv	a1,s5
ffffffffc0204a8a:	7982                	ld	s3,32(sp)
ffffffffc0204a8c:	f85a                	sd	s6,48(sp)
ffffffffc0204a8e:	b8ffe0ef          	jal	ra,ffffffffc020361c <pgdir_alloc_page>
            if (page == NULL)
ffffffffc0204a92:	cd29                	beqz	a0,ffffffffc0204aec <do_execve+0x354>
    return page - pages + nbase;
ffffffffc0204a94:	000d3683          	ld	a3,0(s10)
    return KADDR(page2pa(page));
ffffffffc0204a98:	6782                	ld	a5,0(sp)
ffffffffc0204a9a:	000cb703          	ld	a4,0(s9)
    return page - pages + nbase;
ffffffffc0204a9e:	8d15                	sub	a0,a0,a3
ffffffffc0204aa0:	8519                	srai	a0,a0,0x6
ffffffffc0204aa2:	954e                	add	a0,a0,s3
    return KADDR(page2pa(page));
ffffffffc0204aa4:	00f576b3          	and	a3,a0,a5
    return page2ppn(page) << PGSHIFT;
ffffffffc0204aa8:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0204aaa:	1ee6f463          	bgeu	a3,a4,ffffffffc0204c92 <do_execve+0x4fa>
ffffffffc0204aae:	000c3a03          	ld	s4,0(s8)
            memset(dst, 0, PGSIZE);
ffffffffc0204ab2:	4581                	li	a1,0
ffffffffc0204ab4:	6605                	lui	a2,0x1
ffffffffc0204ab6:	9a2a                	add	s4,s4,a0
ffffffffc0204ab8:	8552                	mv	a0,s4
ffffffffc0204aba:	60d000ef          	jal	ra,ffffffffc02058c6 <memset>
            uintptr_t from = va < ph.p_va ? ph.p_va : va;
ffffffffc0204abe:	76a6                	ld	a3,104(sp)
ffffffffc0204ac0:	85b6                	mv	a1,a3
ffffffffc0204ac2:	0156f363          	bgeu	a3,s5,ffffffffc0204ac8 <do_execve+0x330>
ffffffffc0204ac6:	85d6                	mv	a1,s5
            uintptr_t to = va + PGSIZE < file_end ? va + PGSIZE : file_end;
ffffffffc0204ac8:	6785                	lui	a5,0x1
ffffffffc0204aca:	00fa8b33          	add	s6,s5,a5
ffffffffc0204ace:	865e                	mv	a2,s7
ffffffffc0204ad0:	017b7363          	bgeu	s6,s7,ffffffffc0204ad6 <do_execve+0x33e>
ffffffffc0204ad4:	865a                	mv	a2,s6
            if (from < to)
ffffffffc0204ad6:	00c5ee63          	bltu	a1,a2,ffffffffc0204af2 <do_execve+0x35a>
        for (uintptr_t va = page_start; va < page_end; va += PGSIZE)
ffffffffc0204ada:	032b7963          	bgeu	s6,s2,ffffffffc0204b0c <do_execve+0x374>
            struct Page *page = pgdir_alloc_page(mm->pgdir, va, perm);
ffffffffc0204ade:	6c08                	ld	a0,24(s0)
ffffffffc0204ae0:	8ada                	mv	s5,s6
ffffffffc0204ae2:	866e                	mv	a2,s11
ffffffffc0204ae4:	85d6                	mv	a1,s5
ffffffffc0204ae6:	b37fe0ef          	jal	ra,ffffffffc020361c <pgdir_alloc_page>
            if (page == NULL)
ffffffffc0204aea:	f54d                	bnez	a0,ffffffffc0204a94 <do_execve+0x2fc>
                ret = -E_NO_MEM;
ffffffffc0204aec:	69e2                	ld	s3,24(sp)
ffffffffc0204aee:	5bf1                	li	s7,-4
ffffffffc0204af0:	bf1d                	j	ffffffffc0204a26 <do_execve+0x28e>
                memcpy(dst + (from - va), binary + ph.p_offset + (from - ph.p_va),
ffffffffc0204af2:	7806                	ld	a6,96(sp)
ffffffffc0204af4:	41558533          	sub	a0,a1,s5
ffffffffc0204af8:	8e0d                	sub	a2,a2,a1
ffffffffc0204afa:	40d806b3          	sub	a3,a6,a3
ffffffffc0204afe:	95b6                	add	a1,a1,a3
ffffffffc0204b00:	95a6                	add	a1,a1,s1
ffffffffc0204b02:	9552                	add	a0,a0,s4
ffffffffc0204b04:	5d5000ef          	jal	ra,ffffffffc02058d8 <memcpy>
        for (uintptr_t va = page_start; va < page_end; va += PGSIZE)
ffffffffc0204b08:	fd2b6be3          	bltu	s6,s2,ffffffffc0204ade <do_execve+0x346>
ffffffffc0204b0c:	7b42                	ld	s6,48(sp)
ffffffffc0204b0e:	7ae2                	ld	s5,56(sp)
ffffffffc0204b10:	b5a5                	j	ffffffffc0204978 <do_execve+0x1e0>
        if (ph.p_flags & ELF_PF_W)
ffffffffc0204b12:	0d400d93          	li	s11,212
ffffffffc0204b16:	4689                	li	a3,2
        if (ph.p_flags & ELF_PF_X)
ffffffffc0204b18:	dba9                	beqz	a5,ffffffffc0204a6a <do_execve+0x2d2>
            vm_flags |= VM_EXEC;
ffffffffc0204b1a:	0046e693          	ori	a3,a3,4
            perm |= PTE_X;
ffffffffc0204b1e:	008ded93          	ori	s11,s11,8
ffffffffc0204b22:	bf25                	j	ffffffffc0204a5a <do_execve+0x2c2>
        if (ph.p_flags & ELF_PF_W)
ffffffffc0204b24:	0d600d93          	li	s11,214
ffffffffc0204b28:	468d                	li	a3,3
ffffffffc0204b2a:	b7fd                	j	ffffffffc0204b18 <do_execve+0x380>
    if (image != NULL)
ffffffffc0204b2c:	00098663          	beqz	s3,ffffffffc0204b38 <do_execve+0x3a0>
        free_pages(image, image_pages);
ffffffffc0204b30:	65a2                	ld	a1,8(sp)
ffffffffc0204b32:	854e                	mv	a0,s3
ffffffffc0204b34:	bbcfd0ef          	jal	ra,ffffffffc0201ef0 <free_pages>
        return -E_INVAL_ELF;
ffffffffc0204b38:	5be1                	li	s7,-8
ffffffffc0204b3a:	b729                	j	ffffffffc0204a44 <do_execve+0x2ac>
    if (!entry_is_executable || (elf.e_entry & 1) != 0)
ffffffffc0204b3c:	77a2                	ld	a5,40(sp)
ffffffffc0204b3e:	69e2                	ld	s3,24(sp)
ffffffffc0204b40:	cbb5                	beqz	a5,ffffffffc0204bb4 <do_execve+0x41c>
ffffffffc0204b42:	77aa                	ld	a5,168(sp)
ffffffffc0204b44:	8b85                	andi	a5,a5,1
ffffffffc0204b46:	e7bd                	bnez	a5,ffffffffc0204bb4 <do_execve+0x41c>
    ret = mm_map(mm, stack_bottom, USTACKSIZE, VM_READ | VM_WRITE | VM_STACK, NULL);
ffffffffc0204b48:	4701                	li	a4,0
ffffffffc0204b4a:	46ad                	li	a3,11
ffffffffc0204b4c:	00100637          	lui	a2,0x100
ffffffffc0204b50:	7ff005b7          	lui	a1,0x7ff00
ffffffffc0204b54:	8522                	mv	a0,s0
ffffffffc0204b56:	d3ffe0ef          	jal	ra,ffffffffc0203894 <mm_map>
ffffffffc0204b5a:	8baa                	mv	s7,a0
    if (ret != 0)
ffffffffc0204b5c:	ec0515e3          	bnez	a0,ffffffffc0204a26 <do_execve+0x28e>
ffffffffc0204b60:	5afd                	li	s5,-1
    for (uintptr_t va = stack_bottom + PGSIZE; va < USTACKTOP; va += PGSIZE)
ffffffffc0204b62:	4a05                	li	s4,1
ffffffffc0204b64:	7d82                	ld	s11,32(sp)
ffffffffc0204b66:	7ff01b37          	lui	s6,0x7ff01
ffffffffc0204b6a:	00cad913          	srli	s2,s5,0xc
ffffffffc0204b6e:	01fa1493          	slli	s1,s4,0x1f
ffffffffc0204b72:	a805                	j	ffffffffc0204ba2 <do_execve+0x40a>
    return page - pages + nbase;
ffffffffc0204b74:	000d3703          	ld	a4,0(s10)
    return KADDR(page2pa(page));
ffffffffc0204b78:	000cb783          	ld	a5,0(s9)
    return page - pages + nbase;
ffffffffc0204b7c:	8d19                	sub	a0,a0,a4
ffffffffc0204b7e:	8519                	srai	a0,a0,0x6
ffffffffc0204b80:	956e                	add	a0,a0,s11
    return KADDR(page2pa(page));
ffffffffc0204b82:	01257733          	and	a4,a0,s2
    return page2ppn(page) << PGSHIFT;
ffffffffc0204b86:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0204b88:	10f77563          	bgeu	a4,a5,ffffffffc0204c92 <do_execve+0x4fa>
ffffffffc0204b8c:	000c3783          	ld	a5,0(s8)
        memset(page2kva(page), 0, PGSIZE);
ffffffffc0204b90:	6605                	lui	a2,0x1
ffffffffc0204b92:	4581                	li	a1,0
ffffffffc0204b94:	953e                	add	a0,a0,a5
ffffffffc0204b96:	531000ef          	jal	ra,ffffffffc02058c6 <memset>
    for (uintptr_t va = stack_bottom + PGSIZE; va < USTACKTOP; va += PGSIZE)
ffffffffc0204b9a:	6785                	lui	a5,0x1
ffffffffc0204b9c:	9b3e                	add	s6,s6,a5
ffffffffc0204b9e:	049b0d63          	beq	s6,s1,ffffffffc0204bf8 <do_execve+0x460>
        struct Page *page = pgdir_alloc_page(mm->pgdir, va,
ffffffffc0204ba2:	6c08                	ld	a0,24(s0)
ffffffffc0204ba4:	0d600613          	li	a2,214
ffffffffc0204ba8:	85da                	mv	a1,s6
ffffffffc0204baa:	a73fe0ef          	jal	ra,ffffffffc020361c <pgdir_alloc_page>
        if (page == NULL)
ffffffffc0204bae:	f179                	bnez	a0,ffffffffc0204b74 <do_execve+0x3dc>
            ret = -E_NO_MEM;
ffffffffc0204bb0:	5bf1                	li	s7,-4
ffffffffc0204bb2:	bd95                	j	ffffffffc0204a26 <do_execve+0x28e>
        ret = -E_INVAL_ELF;
ffffffffc0204bb4:	5be1                	li	s7,-8
ffffffffc0204bb6:	bd85                	j	ffffffffc0204a26 <do_execve+0x28e>
        return -E_INVAL;
ffffffffc0204bb8:	5bf5                	li	s7,-3
}
ffffffffc0204bba:	70f2                	ld	ra,312(sp)
ffffffffc0204bbc:	7452                	ld	s0,304(sp)
ffffffffc0204bbe:	74b2                	ld	s1,296(sp)
ffffffffc0204bc0:	7912                	ld	s2,288(sp)
ffffffffc0204bc2:	69f2                	ld	s3,280(sp)
ffffffffc0204bc4:	6a52                	ld	s4,272(sp)
ffffffffc0204bc6:	6ab2                	ld	s5,264(sp)
ffffffffc0204bc8:	6b12                	ld	s6,256(sp)
ffffffffc0204bca:	7c4e                	ld	s8,240(sp)
ffffffffc0204bcc:	7cae                	ld	s9,232(sp)
ffffffffc0204bce:	7d0e                	ld	s10,224(sp)
ffffffffc0204bd0:	6dee                	ld	s11,216(sp)
ffffffffc0204bd2:	855e                	mv	a0,s7
ffffffffc0204bd4:	7bee                	ld	s7,248(sp)
ffffffffc0204bd6:	6131                	addi	sp,sp,320
ffffffffc0204bd8:	8082                	ret
ffffffffc0204bda:	69e2                	ld	s3,24(sp)
ffffffffc0204bdc:	8baa                	mv	s7,a0
ffffffffc0204bde:	b5a1                	j	ffffffffc0204a26 <do_execve+0x28e>
        return -E_NO_MEM;
ffffffffc0204be0:	5bf1                	li	s7,-4
ffffffffc0204be2:	bd81                	j	ffffffffc0204a32 <do_execve+0x29a>
    if (image != NULL)
ffffffffc0204be4:	0e098463          	beqz	s3,ffffffffc0204ccc <do_execve+0x534>
        free_pages(image, image_pages);
ffffffffc0204be8:	65a2                	ld	a1,8(sp)
ffffffffc0204bea:	854e                	mv	a0,s3
        return -E_NO_MEM;
ffffffffc0204bec:	5bf1                	li	s7,-4
        free_pages(image, image_pages);
ffffffffc0204bee:	b02fd0ef          	jal	ra,ffffffffc0201ef0 <free_pages>
    if (ret != 0)
ffffffffc0204bf2:	bd89                	j	ffffffffc0204a44 <do_execve+0x2ac>
            return -E_NO_MEM;
ffffffffc0204bf4:	5bf1                	li	s7,-4
ffffffffc0204bf6:	b7d1                	j	ffffffffc0204bba <do_execve+0x422>
    current->mm = mm;
ffffffffc0204bf8:	000ad797          	auipc	a5,0xad
ffffffffc0204bfc:	a2078793          	addi	a5,a5,-1504 # ffffffffc02b1618 <current>
ffffffffc0204c00:	6398                	ld	a4,0(a5)
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204c02:	6c14                	ld	a3,24(s0)
    mm->mm_count = val;
ffffffffc0204c04:	03442823          	sw	s4,48(s0)
    current->mm = mm;
ffffffffc0204c08:	f700                	sd	s0,40(a4)
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204c0a:	c02007b7          	lui	a5,0xc0200
ffffffffc0204c0e:	0cf6e663          	bltu	a3,a5,ffffffffc0204cda <do_execve+0x542>
ffffffffc0204c12:	000c3783          	ld	a5,0(s8)
ffffffffc0204c16:	1afe                	slli	s5,s5,0x3f
ffffffffc0204c18:	8e9d                	sub	a3,a3,a5
ffffffffc0204c1a:	00c6d793          	srli	a5,a3,0xc
ffffffffc0204c1e:	f754                	sd	a3,168(a4)
ffffffffc0204c20:	0157eab3          	or	s5,a5,s5
ffffffffc0204c24:	180a9073          	csrw	satp,s5
    asm volatile("sfence.vma");
ffffffffc0204c28:	12000073          	sfence.vma
    asm volatile(
ffffffffc0204c2c:	0000100f          	fence.i
    struct trapframe *tf = current->tf;
ffffffffc0204c30:	000ad797          	auipc	a5,0xad
ffffffffc0204c34:	9e878793          	addi	a5,a5,-1560 # ffffffffc02b1618 <current>
ffffffffc0204c38:	639c                	ld	a5,0(a5)
    memset(tf, 0, sizeof(*tf));
ffffffffc0204c3a:	12000613          	li	a2,288
ffffffffc0204c3e:	4581                	li	a1,0
    struct trapframe *tf = current->tf;
ffffffffc0204c40:	73c0                	ld	s0,160(a5)
    memset(tf, 0, sizeof(*tf));
ffffffffc0204c42:	8522                	mv	a0,s0
ffffffffc0204c44:	483000ef          	jal	ra,ffffffffc02058c6 <memset>
    tf->epc = elf.e_entry;
ffffffffc0204c48:	77aa                	ld	a5,168(sp)
    tf->gpr.sp = USTACKTOP;
ffffffffc0204c4a:	01643823          	sd	s6,16(s0)
    tf->epc = elf.e_entry;
ffffffffc0204c4e:	10f43423          	sd	a5,264(s0)
    tf->status = (read_csr(sstatus) | SSTATUS_SPIE) & ~(SSTATUS_SPP | SSTATUS_SIE);
ffffffffc0204c52:	100027f3          	csrr	a5,sstatus
ffffffffc0204c56:	edd7f793          	andi	a5,a5,-291
ffffffffc0204c5a:	0207e793          	ori	a5,a5,32
ffffffffc0204c5e:	10f43023          	sd	a5,256(s0)
    if (image != NULL)
ffffffffc0204c62:	06099763          	bnez	s3,ffffffffc0204cd0 <do_execve+0x538>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204c66:	000ad797          	auipc	a5,0xad
ffffffffc0204c6a:	9b278793          	addi	a5,a5,-1614 # ffffffffc02b1618 <current>
ffffffffc0204c6e:	6380                	ld	s0,0(a5)
ffffffffc0204c70:	4641                	li	a2,16
ffffffffc0204c72:	4581                	li	a1,0
ffffffffc0204c74:	0b440413          	addi	s0,s0,180
ffffffffc0204c78:	8522                	mv	a0,s0
ffffffffc0204c7a:	44d000ef          	jal	ra,ffffffffc02058c6 <memset>
    return memcpy(proc->name, name, strnlen(name, PROC_NAME_LEN));
ffffffffc0204c7e:	00a8                	addi	a0,sp,72
ffffffffc0204c80:	45bd                	li	a1,15
ffffffffc0204c82:	3bd000ef          	jal	ra,ffffffffc020583e <strnlen>
ffffffffc0204c86:	862a                	mv	a2,a0
ffffffffc0204c88:	00ac                	addi	a1,sp,72
ffffffffc0204c8a:	8522                	mv	a0,s0
ffffffffc0204c8c:	44d000ef          	jal	ra,ffffffffc02058d8 <memcpy>
ffffffffc0204c90:	b72d                	j	ffffffffc0204bba <do_execve+0x422>
    return KADDR(page2pa(page));
ffffffffc0204c92:	86aa                	mv	a3,a0
ffffffffc0204c94:	00002617          	auipc	a2,0x2
ffffffffc0204c98:	af460613          	addi	a2,a2,-1292 # ffffffffc0206788 <default_pmm_manager+0x90>
ffffffffc0204c9c:	07100593          	li	a1,113
ffffffffc0204ca0:	00002517          	auipc	a0,0x2
ffffffffc0204ca4:	ab850513          	addi	a0,a0,-1352 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc0204ca8:	fa6fb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(current->mm == NULL && current->tf != NULL);
ffffffffc0204cac:	00002697          	auipc	a3,0x2
ffffffffc0204cb0:	59468693          	addi	a3,a3,1428 # ffffffffc0207240 <default_pmm_manager+0xb48>
ffffffffc0204cb4:	00001617          	auipc	a2,0x1
ffffffffc0204cb8:	69460613          	addi	a2,a2,1684 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0204cbc:	23600593          	li	a1,566
ffffffffc0204cc0:	00002517          	auipc	a0,0x2
ffffffffc0204cc4:	49050513          	addi	a0,a0,1168 # ffffffffc0207150 <default_pmm_manager+0xa58>
ffffffffc0204cc8:	f86fb0ef          	jal	ra,ffffffffc020044e <__panic>
        return -E_NO_MEM;
ffffffffc0204ccc:	5bf1                	li	s7,-4
ffffffffc0204cce:	bb9d                	j	ffffffffc0204a44 <do_execve+0x2ac>
        free_pages(image, image_pages);
ffffffffc0204cd0:	65a2                	ld	a1,8(sp)
ffffffffc0204cd2:	854e                	mv	a0,s3
ffffffffc0204cd4:	a1cfd0ef          	jal	ra,ffffffffc0201ef0 <free_pages>
    if (ret != 0)
ffffffffc0204cd8:	b779                	j	ffffffffc0204c66 <do_execve+0x4ce>
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204cda:	00002617          	auipc	a2,0x2
ffffffffc0204cde:	a5660613          	addi	a2,a2,-1450 # ffffffffc0206730 <default_pmm_manager+0x38>
ffffffffc0204ce2:	2c600593          	li	a1,710
ffffffffc0204ce6:	00002517          	auipc	a0,0x2
ffffffffc0204cea:	46a50513          	addi	a0,a0,1130 # ffffffffc0207150 <default_pmm_manager+0xa58>
ffffffffc0204cee:	f60fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204cf2 <user_main>:


//lab5 function2 2513328
static int
user_main(void *arg)
{
ffffffffc0204cf2:	1141                	addi	sp,sp,-16
ffffffffc0204cf4:	e022                	sd	s0,0(sp)
#ifdef TEST
    return KERNEL_EXECVE2(TEST, TESTSTART, TESTSIZE);
#else
    return KERNEL_EXECVE(hello);
ffffffffc0204cf6:	000ad417          	auipc	s0,0xad
ffffffffc0204cfa:	92240413          	addi	s0,s0,-1758 # ffffffffc02b1618 <current>
ffffffffc0204cfe:	601c                	ld	a5,0(s0)
ffffffffc0204d00:	00002617          	auipc	a2,0x2
ffffffffc0204d04:	57060613          	addi	a2,a2,1392 # ffffffffc0207270 <default_pmm_manager+0xb78>
ffffffffc0204d08:	00002517          	auipc	a0,0x2
ffffffffc0204d0c:	57050513          	addi	a0,a0,1392 # ffffffffc0207278 <default_pmm_manager+0xb80>
ffffffffc0204d10:	43cc                	lw	a1,4(a5)
{
ffffffffc0204d12:	e406                	sd	ra,8(sp)
    return KERNEL_EXECVE(hello);
ffffffffc0204d14:	c80fb0ef          	jal	ra,ffffffffc0200194 <cprintf>
    int ret = do_execve(name, strlen(name), binary, size);
ffffffffc0204d18:	00002517          	auipc	a0,0x2
ffffffffc0204d1c:	55850513          	addi	a0,a0,1368 # ffffffffc0207270 <default_pmm_manager+0xb78>
ffffffffc0204d20:	305000ef          	jal	ra,ffffffffc0205824 <strlen>
ffffffffc0204d24:	85aa                	mv	a1,a0
ffffffffc0204d26:	3fe05697          	auipc	a3,0x3fe05
ffffffffc0204d2a:	7b268693          	addi	a3,a3,1970 # a4d8 <_binary_obj___user_hello_out_size>
ffffffffc0204d2e:	0005d617          	auipc	a2,0x5d
ffffffffc0204d32:	4d260613          	addi	a2,a2,1234 # ffffffffc0262200 <_binary_obj___user_hello_out_start>
ffffffffc0204d36:	00002517          	auipc	a0,0x2
ffffffffc0204d3a:	53a50513          	addi	a0,a0,1338 # ffffffffc0207270 <default_pmm_manager+0xb78>
ffffffffc0204d3e:	a5bff0ef          	jal	ra,ffffffffc0204798 <do_execve>
    if (ret != 0)
ffffffffc0204d42:	c509                	beqz	a0,ffffffffc0204d4c <user_main+0x5a>
#endif
}
ffffffffc0204d44:	60a2                	ld	ra,8(sp)
ffffffffc0204d46:	6402                	ld	s0,0(sp)
ffffffffc0204d48:	0141                	addi	sp,sp,16
ffffffffc0204d4a:	8082                	ret
    intr_disable();
ffffffffc0204d4c:	c29fb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
    forkrets(current->tf);
ffffffffc0204d50:	601c                	ld	a5,0(s0)
ffffffffc0204d52:	73c8                	ld	a0,160(a5)
ffffffffc0204d54:	9eafc0ef          	jal	ra,ffffffffc0200f3e <forkrets>

ffffffffc0204d58 <do_wait>:
{
ffffffffc0204d58:	715d                	addi	sp,sp,-80
ffffffffc0204d5a:	e85a                	sd	s6,16(sp)
ffffffffc0204d5c:	e062                	sd	s8,0(sp)
ffffffffc0204d5e:	e486                	sd	ra,72(sp)
ffffffffc0204d60:	e0a2                	sd	s0,64(sp)
ffffffffc0204d62:	fc26                	sd	s1,56(sp)
ffffffffc0204d64:	f84a                	sd	s2,48(sp)
ffffffffc0204d66:	f44e                	sd	s3,40(sp)
ffffffffc0204d68:	f052                	sd	s4,32(sp)
ffffffffc0204d6a:	ec56                	sd	s5,24(sp)
ffffffffc0204d6c:	e45e                	sd	s7,8(sp)
ffffffffc0204d6e:	8b2e                	mv	s6,a1
ffffffffc0204d70:	8c2a                	mv	s8,a0
    if (code_store != NULL &&
ffffffffc0204d72:	cd81                	beqz	a1,ffffffffc0204d8a <do_wait+0x32>
        !user_mem_check(current->mm, (uintptr_t)code_store, sizeof(*code_store), 1))
ffffffffc0204d74:	000ad797          	auipc	a5,0xad
ffffffffc0204d78:	8a47b783          	ld	a5,-1884(a5) # ffffffffc02b1618 <current>
ffffffffc0204d7c:	7788                	ld	a0,40(a5)
ffffffffc0204d7e:	4685                	li	a3,1
ffffffffc0204d80:	4611                	li	a2,4
ffffffffc0204d82:	fd9fe0ef          	jal	ra,ffffffffc0203d5a <user_mem_check>
    if (code_store != NULL &&
ffffffffc0204d86:	16050a63          	beqz	a0,ffffffffc0204efa <do_wait+0x1a2>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204d8a:	100027f3          	csrr	a5,sstatus
ffffffffc0204d8e:	8b89                	andi	a5,a5,2
ffffffffc0204d90:	14079663          	bnez	a5,ffffffffc0204edc <do_wait+0x184>
    return 0;
ffffffffc0204d94:	4a81                	li	s5,0
    if (0 < pid && pid < MAX_PID)
ffffffffc0204d96:	6989                	lui	s3,0x2
        current->wait_state = WT_CHILD;
ffffffffc0204d98:	800004b7          	lui	s1,0x80000
        struct proc_struct *child = current->cptr;
ffffffffc0204d9c:	000ad917          	auipc	s2,0xad
ffffffffc0204da0:	87c90913          	addi	s2,s2,-1924 # ffffffffc02b1618 <current>
    if (0 < pid && pid < MAX_PID)
ffffffffc0204da4:	000c0b9b          	sext.w	s7,s8
ffffffffc0204da8:	fffc0a1b          	addiw	s4,s8,-1
ffffffffc0204dac:	19f9                	addi	s3,s3,-2
        current->wait_state = WT_CHILD;
ffffffffc0204dae:	0485                	addi	s1,s1,1
        if (pid != 0)
ffffffffc0204db0:	020c1a63          	bnez	s8,ffffffffc0204de4 <do_wait+0x8c>
        struct proc_struct *child = current->cptr;
ffffffffc0204db4:	00093783          	ld	a5,0(s2)
ffffffffc0204db8:	7be0                	ld	s0,240(a5)
        if (child == NULL)
ffffffffc0204dba:	cc29                	beqz	s0,ffffffffc0204e14 <do_wait+0xbc>
            while (child != NULL && child->state != PROC_ZOMBIE)
ffffffffc0204dbc:	468d                	li	a3,3
ffffffffc0204dbe:	4018                	lw	a4,0(s0)
ffffffffc0204dc0:	08d70663          	beq	a4,a3,ffffffffc0204e4c <do_wait+0xf4>
                child = child->optr;
ffffffffc0204dc4:	10043403          	ld	s0,256(s0)
            while (child != NULL && child->state != PROC_ZOMBIE)
ffffffffc0204dc8:	f87d                	bnez	s0,ffffffffc0204dbe <do_wait+0x66>
        if (current->flags & PF_EXITING)
ffffffffc0204dca:	0b07a703          	lw	a4,176(a5)
ffffffffc0204dce:	8b05                	andi	a4,a4,1
ffffffffc0204dd0:	12071063          	bnez	a4,ffffffffc0204ef0 <do_wait+0x198>
        current->state = PROC_SLEEPING;
ffffffffc0204dd4:	4705                	li	a4,1
        current->wait_state = WT_CHILD;
ffffffffc0204dd6:	0e97a623          	sw	s1,236(a5)
        current->state = PROC_SLEEPING;
ffffffffc0204dda:	c398                	sw	a4,0(a5)
        schedule();
ffffffffc0204ddc:	434000ef          	jal	ra,ffffffffc0205210 <schedule>
        if (pid != 0)
ffffffffc0204de0:	fc0c0ae3          	beqz	s8,ffffffffc0204db4 <do_wait+0x5c>
    if (0 < pid && pid < MAX_PID)
ffffffffc0204de4:	0349e863          	bltu	s3,s4,ffffffffc0204e14 <do_wait+0xbc>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0204de8:	45a9                	li	a1,10
ffffffffc0204dea:	855e                	mv	a0,s7
ffffffffc0204dec:	634000ef          	jal	ra,ffffffffc0205420 <hash32>
ffffffffc0204df0:	02051793          	slli	a5,a0,0x20
ffffffffc0204df4:	01c7d513          	srli	a0,a5,0x1c
ffffffffc0204df8:	000a8797          	auipc	a5,0xa8
ffffffffc0204dfc:	7a878793          	addi	a5,a5,1960 # ffffffffc02ad5a0 <hash_list>
ffffffffc0204e00:	953e                	add	a0,a0,a5
ffffffffc0204e02:	842a                	mv	s0,a0
        while ((le = list_next(le)) != list)
ffffffffc0204e04:	a029                	j	ffffffffc0204e0e <do_wait+0xb6>
            if (proc->pid == pid)
ffffffffc0204e06:	f2c42783          	lw	a5,-212(s0)
ffffffffc0204e0a:	03878463          	beq	a5,s8,ffffffffc0204e32 <do_wait+0xda>
ffffffffc0204e0e:	6400                	ld	s0,8(s0)
        while ((le = list_next(le)) != list)
ffffffffc0204e10:	fe851be3          	bne	a0,s0,ffffffffc0204e06 <do_wait+0xae>
    if (flag)
ffffffffc0204e14:	0c0a9163          	bnez	s5,ffffffffc0204ed6 <do_wait+0x17e>
            return -E_BAD_PROC;
ffffffffc0204e18:	5579                	li	a0,-2
}
ffffffffc0204e1a:	60a6                	ld	ra,72(sp)
ffffffffc0204e1c:	6406                	ld	s0,64(sp)
ffffffffc0204e1e:	74e2                	ld	s1,56(sp)
ffffffffc0204e20:	7942                	ld	s2,48(sp)
ffffffffc0204e22:	79a2                	ld	s3,40(sp)
ffffffffc0204e24:	7a02                	ld	s4,32(sp)
ffffffffc0204e26:	6ae2                	ld	s5,24(sp)
ffffffffc0204e28:	6b42                	ld	s6,16(sp)
ffffffffc0204e2a:	6ba2                	ld	s7,8(sp)
ffffffffc0204e2c:	6c02                	ld	s8,0(sp)
ffffffffc0204e2e:	6161                	addi	sp,sp,80
ffffffffc0204e30:	8082                	ret
            if (child != NULL && child->parent != current)
ffffffffc0204e32:	00093783          	ld	a5,0(s2)
ffffffffc0204e36:	f4843703          	ld	a4,-184(s0)
ffffffffc0204e3a:	fcf71de3          	bne	a4,a5,ffffffffc0204e14 <do_wait+0xbc>
        if (child != NULL && child->state == PROC_ZOMBIE)
ffffffffc0204e3e:	f2842683          	lw	a3,-216(s0)
ffffffffc0204e42:	470d                	li	a4,3
ffffffffc0204e44:	f8e693e3          	bne	a3,a4,ffffffffc0204dca <do_wait+0x72>
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc0204e48:	f2840413          	addi	s0,s0,-216
            if (code_store != NULL)
ffffffffc0204e4c:	000b0663          	beqz	s6,ffffffffc0204e58 <do_wait+0x100>
                *code_store = child->exit_code;
ffffffffc0204e50:	0e842783          	lw	a5,232(s0)
ffffffffc0204e54:	00fb2023          	sw	a5,0(s6) # 7ff01000 <_binary_obj___user_exit_out_size+0x7fef5770>
    __list_del(listelm->prev, listelm->next);
ffffffffc0204e58:	6c74                	ld	a3,216(s0)
ffffffffc0204e5a:	7078                	ld	a4,224(s0)
    if (proc->optr != NULL)
ffffffffc0204e5c:	10043783          	ld	a5,256(s0)
    prev->next = next;
ffffffffc0204e60:	e698                	sd	a4,8(a3)
    next->prev = prev;
ffffffffc0204e62:	e314                	sd	a3,0(a4)
    __list_del(listelm->prev, listelm->next);
ffffffffc0204e64:	6474                	ld	a3,200(s0)
ffffffffc0204e66:	6878                	ld	a4,208(s0)
    prev->next = next;
ffffffffc0204e68:	e698                	sd	a4,8(a3)
    next->prev = prev;
ffffffffc0204e6a:	e314                	sd	a3,0(a4)
ffffffffc0204e6c:	c399                	beqz	a5,ffffffffc0204e72 <do_wait+0x11a>
        proc->optr->yptr = proc->yptr;
ffffffffc0204e6e:	7c78                	ld	a4,248(s0)
ffffffffc0204e70:	fff8                	sd	a4,248(a5)
    if (proc->yptr != NULL)
ffffffffc0204e72:	7c78                	ld	a4,248(s0)
ffffffffc0204e74:	cb3d                	beqz	a4,ffffffffc0204eea <do_wait+0x192>
        proc->yptr->optr = proc->optr;
ffffffffc0204e76:	10f73023          	sd	a5,256(a4) # fffffffffffff100 <end+0x3fd4dacc>
    nr_process--;
ffffffffc0204e7a:	000ac717          	auipc	a4,0xac
ffffffffc0204e7e:	7b670713          	addi	a4,a4,1974 # ffffffffc02b1630 <nr_process>
ffffffffc0204e82:	431c                	lw	a5,0(a4)
ffffffffc0204e84:	37fd                	addiw	a5,a5,-1
ffffffffc0204e86:	c31c                	sw	a5,0(a4)
ffffffffc0204e88:	040a9e63          	bnez	s5,ffffffffc0204ee4 <do_wait+0x18c>
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc0204e8c:	6814                	ld	a3,16(s0)
    return pa2page(PADDR(kva));
ffffffffc0204e8e:	c02007b7          	lui	a5,0xc0200
ffffffffc0204e92:	06f6e963          	bltu	a3,a5,ffffffffc0204f04 <do_wait+0x1ac>
ffffffffc0204e96:	000ac797          	auipc	a5,0xac
ffffffffc0204e9a:	77a7b783          	ld	a5,1914(a5) # ffffffffc02b1610 <va_pa_offset>
ffffffffc0204e9e:	40f687b3          	sub	a5,a3,a5
    if (PPN(pa) >= npage)
ffffffffc0204ea2:	83b1                	srli	a5,a5,0xc
ffffffffc0204ea4:	000ac717          	auipc	a4,0xac
ffffffffc0204ea8:	75473703          	ld	a4,1876(a4) # ffffffffc02b15f8 <npage>
ffffffffc0204eac:	06e7f863          	bgeu	a5,a4,ffffffffc0204f1c <do_wait+0x1c4>
    return &pages[PPN(pa) - nbase];
ffffffffc0204eb0:	00003717          	auipc	a4,0x3
ffffffffc0204eb4:	9c873703          	ld	a4,-1592(a4) # ffffffffc0207878 <nbase>
ffffffffc0204eb8:	8f99                	sub	a5,a5,a4
ffffffffc0204eba:	079a                	slli	a5,a5,0x6
ffffffffc0204ebc:	000ac517          	auipc	a0,0xac
ffffffffc0204ec0:	74453503          	ld	a0,1860(a0) # ffffffffc02b1600 <pages>
ffffffffc0204ec4:	953e                	add	a0,a0,a5
ffffffffc0204ec6:	4589                	li	a1,2
ffffffffc0204ec8:	828fd0ef          	jal	ra,ffffffffc0201ef0 <free_pages>
            kfree(child);
ffffffffc0204ecc:	8522                	mv	a0,s0
ffffffffc0204ece:	eb7fc0ef          	jal	ra,ffffffffc0201d84 <kfree>
            return 0;
ffffffffc0204ed2:	4501                	li	a0,0
ffffffffc0204ed4:	b799                	j	ffffffffc0204e1a <do_wait+0xc2>
        intr_enable();
ffffffffc0204ed6:	a99fb0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0204eda:	bf3d                	j	ffffffffc0204e18 <do_wait+0xc0>
        intr_disable();
ffffffffc0204edc:	a99fb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc0204ee0:	4a85                	li	s5,1
ffffffffc0204ee2:	bd55                	j	ffffffffc0204d96 <do_wait+0x3e>
        intr_enable();
ffffffffc0204ee4:	a8bfb0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0204ee8:	b755                	j	ffffffffc0204e8c <do_wait+0x134>
        proc->parent->cptr = proc->optr;
ffffffffc0204eea:	7018                	ld	a4,32(s0)
ffffffffc0204eec:	fb7c                	sd	a5,240(a4)
ffffffffc0204eee:	b771                	j	ffffffffc0204e7a <do_wait+0x122>
    if (flag)
ffffffffc0204ef0:	000a9763          	bnez	s5,ffffffffc0204efe <do_wait+0x1a6>
            return do_exit(-E_KILLED);
ffffffffc0204ef4:	555d                	li	a0,-9
ffffffffc0204ef6:	fd0ff0ef          	jal	ra,ffffffffc02046c6 <do_exit>
        return -E_INVAL;
ffffffffc0204efa:	5575                	li	a0,-3
ffffffffc0204efc:	bf39                	j	ffffffffc0204e1a <do_wait+0xc2>
        intr_enable();
ffffffffc0204efe:	a71fb0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0204f02:	bfcd                	j	ffffffffc0204ef4 <do_wait+0x19c>
    return pa2page(PADDR(kva));
ffffffffc0204f04:	00002617          	auipc	a2,0x2
ffffffffc0204f08:	82c60613          	addi	a2,a2,-2004 # ffffffffc0206730 <default_pmm_manager+0x38>
ffffffffc0204f0c:	07700593          	li	a1,119
ffffffffc0204f10:	00002517          	auipc	a0,0x2
ffffffffc0204f14:	84850513          	addi	a0,a0,-1976 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc0204f18:	d36fb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc0204f1c:	00002617          	auipc	a2,0x2
ffffffffc0204f20:	84c60613          	addi	a2,a2,-1972 # ffffffffc0206768 <default_pmm_manager+0x70>
ffffffffc0204f24:	06900593          	li	a1,105
ffffffffc0204f28:	00002517          	auipc	a0,0x2
ffffffffc0204f2c:	83050513          	addi	a0,a0,-2000 # ffffffffc0206758 <default_pmm_manager+0x60>
ffffffffc0204f30:	d1efb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204f34 <init_main>:

static int
init_main(void *arg)
{
ffffffffc0204f34:	1141                	addi	sp,sp,-16
ffffffffc0204f36:	e022                	sd	s0,0(sp)
ffffffffc0204f38:	e406                	sd	ra,8(sp)
    size_t free_pages_before = nr_free_pages();
ffffffffc0204f3a:	ff7fc0ef          	jal	ra,ffffffffc0201f30 <nr_free_pages>
ffffffffc0204f3e:	842a                	mv	s0,a0
    int pid = kernel_thread(user_main, NULL, 0);
ffffffffc0204f40:	4601                	li	a2,0
ffffffffc0204f42:	4581                	li	a1,0
ffffffffc0204f44:	00000517          	auipc	a0,0x0
ffffffffc0204f48:	dae50513          	addi	a0,a0,-594 # ffffffffc0204cf2 <user_main>
ffffffffc0204f4c:	c68ff0ef          	jal	ra,ffffffffc02043b4 <kernel_thread>
    if (pid <= 0)
ffffffffc0204f50:	08a05b63          	blez	a0,ffffffffc0204fe6 <init_main+0xb2>
    {
        panic("create user_main failed: %e", pid);
    }
    set_proc_name(find_proc(pid), "user_main");
ffffffffc0204f54:	f18ff0ef          	jal	ra,ffffffffc020466c <find_proc>
ffffffffc0204f58:	00002597          	auipc	a1,0x2
ffffffffc0204f5c:	36858593          	addi	a1,a1,872 # ffffffffc02072c0 <default_pmm_manager+0xbc8>
ffffffffc0204f60:	edaff0ef          	jal	ra,ffffffffc020463a <set_proc_name>

    while (do_wait(0, NULL) == 0)
ffffffffc0204f64:	4581                	li	a1,0
ffffffffc0204f66:	4501                	li	a0,0
ffffffffc0204f68:	df1ff0ef          	jal	ra,ffffffffc0204d58 <do_wait>
ffffffffc0204f6c:	dd65                	beqz	a0,ffffffffc0204f64 <init_main+0x30>
    {
    }
    cprintf("all user-mode processes have quit.\n");
ffffffffc0204f6e:	00002517          	auipc	a0,0x2
ffffffffc0204f72:	36250513          	addi	a0,a0,866 # ffffffffc02072d0 <default_pmm_manager+0xbd8>
ffffffffc0204f76:	a1efb0ef          	jal	ra,ffffffffc0200194 <cprintf>
    assert(initproc->cptr == NULL && nr_process == 2);
ffffffffc0204f7a:	000ac797          	auipc	a5,0xac
ffffffffc0204f7e:	6ae7b783          	ld	a5,1710(a5) # ffffffffc02b1628 <initproc>
ffffffffc0204f82:	7bf8                	ld	a4,240(a5)
ffffffffc0204f84:	c30d                	beqz	a4,ffffffffc0204fa6 <init_main+0x72>
ffffffffc0204f86:	00002697          	auipc	a3,0x2
ffffffffc0204f8a:	37268693          	addi	a3,a3,882 # ffffffffc02072f8 <default_pmm_manager+0xc00>
ffffffffc0204f8e:	00001617          	auipc	a2,0x1
ffffffffc0204f92:	3ba60613          	addi	a2,a2,954 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0204f96:	3f700593          	li	a1,1015
ffffffffc0204f9a:	00002517          	auipc	a0,0x2
ffffffffc0204f9e:	1b650513          	addi	a0,a0,438 # ffffffffc0207150 <default_pmm_manager+0xa58>
ffffffffc0204fa2:	cacfb0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0204fa6:	000ac697          	auipc	a3,0xac
ffffffffc0204faa:	68a6a683          	lw	a3,1674(a3) # ffffffffc02b1630 <nr_process>
ffffffffc0204fae:	4709                	li	a4,2
ffffffffc0204fb0:	fce69be3          	bne	a3,a4,ffffffffc0204f86 <init_main+0x52>
    return listelm->next;
ffffffffc0204fb4:	000ac717          	auipc	a4,0xac
ffffffffc0204fb8:	5ec70713          	addi	a4,a4,1516 # ffffffffc02b15a0 <proc_list>
    assert(list_next(&proc_list) == &initproc->list_link &&
ffffffffc0204fbc:	6714                	ld	a3,8(a4)
ffffffffc0204fbe:	0c878793          	addi	a5,a5,200
ffffffffc0204fc2:	02d78f63          	beq	a5,a3,ffffffffc0205000 <init_main+0xcc>
ffffffffc0204fc6:	00002697          	auipc	a3,0x2
ffffffffc0204fca:	36268693          	addi	a3,a3,866 # ffffffffc0207328 <default_pmm_manager+0xc30>
ffffffffc0204fce:	00001617          	auipc	a2,0x1
ffffffffc0204fd2:	37a60613          	addi	a2,a2,890 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0204fd6:	3f800593          	li	a1,1016
ffffffffc0204fda:	00002517          	auipc	a0,0x2
ffffffffc0204fde:	17650513          	addi	a0,a0,374 # ffffffffc0207150 <default_pmm_manager+0xa58>
ffffffffc0204fe2:	c6cfb0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0204fe6:	86aa                	mv	a3,a0
        panic("create user_main failed: %e", pid);
ffffffffc0204fe8:	00002617          	auipc	a2,0x2
ffffffffc0204fec:	2b860613          	addi	a2,a2,696 # ffffffffc02072a0 <default_pmm_manager+0xba8>
ffffffffc0204ff0:	3ef00593          	li	a1,1007
ffffffffc0204ff4:	00002517          	auipc	a0,0x2
ffffffffc0204ff8:	15c50513          	addi	a0,a0,348 # ffffffffc0207150 <default_pmm_manager+0xa58>
ffffffffc0204ffc:	c52fb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(list_next(&proc_list) == &initproc->list_link &&
ffffffffc0205000:	6318                	ld	a4,0(a4)
ffffffffc0205002:	fce792e3          	bne	a5,a4,ffffffffc0204fc6 <init_main+0x92>
           list_prev(&proc_list) == &initproc->list_link);
    assert(nr_free_pages() == free_pages_before);
ffffffffc0205006:	f2bfc0ef          	jal	ra,ffffffffc0201f30 <nr_free_pages>
ffffffffc020500a:	02850263          	beq	a0,s0,ffffffffc020502e <init_main+0xfa>
ffffffffc020500e:	00002697          	auipc	a3,0x2
ffffffffc0205012:	37a68693          	addi	a3,a3,890 # ffffffffc0207388 <default_pmm_manager+0xc90>
ffffffffc0205016:	00001617          	auipc	a2,0x1
ffffffffc020501a:	33260613          	addi	a2,a2,818 # ffffffffc0206348 <commands+0x7f0>
ffffffffc020501e:	3fa00593          	li	a1,1018
ffffffffc0205022:	00002517          	auipc	a0,0x2
ffffffffc0205026:	12e50513          	addi	a0,a0,302 # ffffffffc0207150 <default_pmm_manager+0xa58>
ffffffffc020502a:	c24fb0ef          	jal	ra,ffffffffc020044e <__panic>
    cprintf("init check memory pass.\n");
ffffffffc020502e:	00002517          	auipc	a0,0x2
ffffffffc0205032:	38250513          	addi	a0,a0,898 # ffffffffc02073b0 <default_pmm_manager+0xcb8>
ffffffffc0205036:	95efb0ef          	jal	ra,ffffffffc0200194 <cprintf>

    // init 是最后保留的内核线程，不能从 kernel_thread_entry 返回并退出。
    for (;;)
    {
        asm volatile("wfi");
ffffffffc020503a:	10500073          	wfi
ffffffffc020503e:	10500073          	wfi
    for (;;)
ffffffffc0205042:	bfe5                	j	ffffffffc020503a <init_main+0x106>

ffffffffc0205044 <do_yield>:
    current->need_resched = 1;
ffffffffc0205044:	000ac797          	auipc	a5,0xac
ffffffffc0205048:	5d47b783          	ld	a5,1492(a5) # ffffffffc02b1618 <current>
ffffffffc020504c:	4705                	li	a4,1
ffffffffc020504e:	ef98                	sd	a4,24(a5)
}
ffffffffc0205050:	4501                	li	a0,0
ffffffffc0205052:	8082                	ret

ffffffffc0205054 <do_kill>:
{
ffffffffc0205054:	7179                	addi	sp,sp,-48
ffffffffc0205056:	f022                	sd	s0,32(sp)
ffffffffc0205058:	f406                	sd	ra,40(sp)
ffffffffc020505a:	ec26                	sd	s1,24(sp)
ffffffffc020505c:	e84a                	sd	s2,16(sp)
ffffffffc020505e:	842a                	mv	s0,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205060:	100027f3          	csrr	a5,sstatus
ffffffffc0205064:	8b89                	andi	a5,a5,2
    if (0 < pid && pid < MAX_PID)
ffffffffc0205066:	2501                	sext.w	a0,a0
ffffffffc0205068:	fff4049b          	addiw	s1,s0,-1
ffffffffc020506c:	e3cd                	bnez	a5,ffffffffc020510e <do_kill+0xba>
ffffffffc020506e:	6789                	lui	a5,0x2
ffffffffc0205070:	17f9                	addi	a5,a5,-2
    return 0;
ffffffffc0205072:	4901                	li	s2,0
ffffffffc0205074:	0897e563          	bltu	a5,s1,ffffffffc02050fe <do_kill+0xaa>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0205078:	45a9                	li	a1,10
ffffffffc020507a:	3a6000ef          	jal	ra,ffffffffc0205420 <hash32>
ffffffffc020507e:	02051793          	slli	a5,a0,0x20
ffffffffc0205082:	01c7d513          	srli	a0,a5,0x1c
ffffffffc0205086:	000a8797          	auipc	a5,0xa8
ffffffffc020508a:	51a78793          	addi	a5,a5,1306 # ffffffffc02ad5a0 <hash_list>
ffffffffc020508e:	953e                	add	a0,a0,a5
ffffffffc0205090:	87aa                	mv	a5,a0
        while ((le = list_next(le)) != list)
ffffffffc0205092:	a029                	j	ffffffffc020509c <do_kill+0x48>
            if (proc->pid == pid)
ffffffffc0205094:	f2c7a703          	lw	a4,-212(a5)
ffffffffc0205098:	02870163          	beq	a4,s0,ffffffffc02050ba <do_kill+0x66>
ffffffffc020509c:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc020509e:	fef51be3          	bne	a0,a5,ffffffffc0205094 <do_kill+0x40>
    int ret = -E_INVAL;
ffffffffc02050a2:	5475                	li	s0,-3
    if (flag)
ffffffffc02050a4:	00090463          	beqz	s2,ffffffffc02050ac <do_kill+0x58>
        intr_enable();
ffffffffc02050a8:	8c7fb0ef          	jal	ra,ffffffffc020096e <intr_enable>
}
ffffffffc02050ac:	70a2                	ld	ra,40(sp)
ffffffffc02050ae:	8522                	mv	a0,s0
ffffffffc02050b0:	7402                	ld	s0,32(sp)
ffffffffc02050b2:	64e2                	ld	s1,24(sp)
ffffffffc02050b4:	6942                	ld	s2,16(sp)
ffffffffc02050b6:	6145                	addi	sp,sp,48
ffffffffc02050b8:	8082                	ret
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc02050ba:	f2878513          	addi	a0,a5,-216
    if (proc != NULL && proc != initproc &&
ffffffffc02050be:	000ac717          	auipc	a4,0xac
ffffffffc02050c2:	56a73703          	ld	a4,1386(a4) # ffffffffc02b1628 <initproc>
ffffffffc02050c6:	fca70ee3          	beq	a4,a0,ffffffffc02050a2 <do_kill+0x4e>
        proc->state != PROC_ZOMBIE && !(proc->flags & PF_EXITING))
ffffffffc02050ca:	f287a683          	lw	a3,-216(a5)
    if (proc != NULL && proc != initproc &&
ffffffffc02050ce:	470d                	li	a4,3
ffffffffc02050d0:	fce689e3          	beq	a3,a4,ffffffffc02050a2 <do_kill+0x4e>
        proc->state != PROC_ZOMBIE && !(proc->flags & PF_EXITING))
ffffffffc02050d4:	fd87a703          	lw	a4,-40(a5)
ffffffffc02050d8:	00177613          	andi	a2,a4,1
ffffffffc02050dc:	f279                	bnez	a2,ffffffffc02050a2 <do_kill+0x4e>
        proc->flags |= PF_EXITING;
ffffffffc02050de:	00176713          	ori	a4,a4,1
ffffffffc02050e2:	fce7ac23          	sw	a4,-40(a5)
        if (proc->state == PROC_SLEEPING &&
ffffffffc02050e6:	4705                	li	a4,1
        ret = 0;
ffffffffc02050e8:	4401                	li	s0,0
        if (proc->state == PROC_SLEEPING &&
ffffffffc02050ea:	fae69de3          	bne	a3,a4,ffffffffc02050a4 <do_kill+0x50>
ffffffffc02050ee:	4bdc                	lw	a5,20(a5)
ffffffffc02050f0:	fa07dae3          	bgez	a5,ffffffffc02050a4 <do_kill+0x50>
            wakeup_proc(proc);
ffffffffc02050f4:	09c000ef          	jal	ra,ffffffffc0205190 <wakeup_proc>
    if (flag)
ffffffffc02050f8:	fa0918e3          	bnez	s2,ffffffffc02050a8 <do_kill+0x54>
ffffffffc02050fc:	bf45                	j	ffffffffc02050ac <do_kill+0x58>
    int ret = -E_INVAL;
ffffffffc02050fe:	5475                	li	s0,-3
}
ffffffffc0205100:	70a2                	ld	ra,40(sp)
ffffffffc0205102:	8522                	mv	a0,s0
ffffffffc0205104:	7402                	ld	s0,32(sp)
ffffffffc0205106:	64e2                	ld	s1,24(sp)
ffffffffc0205108:	6942                	ld	s2,16(sp)
ffffffffc020510a:	6145                	addi	sp,sp,48
ffffffffc020510c:	8082                	ret
ffffffffc020510e:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0205110:	865fb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
    if (0 < pid && pid < MAX_PID)
ffffffffc0205114:	6789                	lui	a5,0x2
ffffffffc0205116:	17f9                	addi	a5,a5,-2
ffffffffc0205118:	0097e563          	bltu	a5,s1,ffffffffc0205122 <do_kill+0xce>
        return 1;
ffffffffc020511c:	6522                	ld	a0,8(sp)
ffffffffc020511e:	4905                	li	s2,1
ffffffffc0205120:	bfa1                	j	ffffffffc0205078 <do_kill+0x24>
    int ret = -E_INVAL;
ffffffffc0205122:	5475                	li	s0,-3
ffffffffc0205124:	b751                	j	ffffffffc02050a8 <do_kill+0x54>

ffffffffc0205126 <switch_to>:
    .text
    .globl switch_to
    .type switch_to, @function
switch_to:
    # a0 = from, a1 = to. Offsets follow struct context (RV64).
    sd ra, 0(a0)
ffffffffc0205126:	00153023          	sd	ra,0(a0)
    sd sp, 8(a0)
ffffffffc020512a:	00253423          	sd	sp,8(a0)
    sd s0, 16(a0)
ffffffffc020512e:	e900                	sd	s0,16(a0)
    sd s1, 24(a0)
ffffffffc0205130:	ed04                	sd	s1,24(a0)
    sd s2, 32(a0)
ffffffffc0205132:	03253023          	sd	s2,32(a0)
    sd s3, 40(a0)
ffffffffc0205136:	03353423          	sd	s3,40(a0)
    sd s4, 48(a0)
ffffffffc020513a:	03453823          	sd	s4,48(a0)
    sd s5, 56(a0)
ffffffffc020513e:	03553c23          	sd	s5,56(a0)
    sd s6, 64(a0)
ffffffffc0205142:	05653023          	sd	s6,64(a0)
    sd s7, 72(a0)
ffffffffc0205146:	05753423          	sd	s7,72(a0)
    sd s8, 80(a0)
ffffffffc020514a:	05853823          	sd	s8,80(a0)
    sd s9, 88(a0)
ffffffffc020514e:	05953c23          	sd	s9,88(a0)
    sd s10, 96(a0)
ffffffffc0205152:	07a53023          	sd	s10,96(a0)
    sd s11, 104(a0)
ffffffffc0205156:	07b53423          	sd	s11,104(a0)

    ld ra, 0(a1)
ffffffffc020515a:	0005b083          	ld	ra,0(a1)
    ld sp, 8(a1)
ffffffffc020515e:	0085b103          	ld	sp,8(a1)
    ld s0, 16(a1)
ffffffffc0205162:	6980                	ld	s0,16(a1)
    ld s1, 24(a1)
ffffffffc0205164:	6d84                	ld	s1,24(a1)
    ld s2, 32(a1)
ffffffffc0205166:	0205b903          	ld	s2,32(a1)
    ld s3, 40(a1)
ffffffffc020516a:	0285b983          	ld	s3,40(a1)
    ld s4, 48(a1)
ffffffffc020516e:	0305ba03          	ld	s4,48(a1)
    ld s5, 56(a1)
ffffffffc0205172:	0385ba83          	ld	s5,56(a1)
    ld s6, 64(a1)
ffffffffc0205176:	0405bb03          	ld	s6,64(a1)
    ld s7, 72(a1)
ffffffffc020517a:	0485bb83          	ld	s7,72(a1)
    ld s8, 80(a1)
ffffffffc020517e:	0505bc03          	ld	s8,80(a1)
    ld s9, 88(a1)
ffffffffc0205182:	0585bc83          	ld	s9,88(a1)
    ld s10, 96(a1)
ffffffffc0205186:	0605bd03          	ld	s10,96(a1)
    ld s11, 104(a1)
ffffffffc020518a:	0685bd83          	ld	s11,104(a1)

    ret
ffffffffc020518e:	8082                	ret

ffffffffc0205190 <wakeup_proc>:
#include <sched.h>
#include <assert.h>

void wakeup_proc(struct proc_struct *proc)
{
    assert(proc->state != PROC_ZOMBIE);
ffffffffc0205190:	4118                	lw	a4,0(a0)
{
ffffffffc0205192:	1101                	addi	sp,sp,-32
ffffffffc0205194:	ec06                	sd	ra,24(sp)
ffffffffc0205196:	e822                	sd	s0,16(sp)
ffffffffc0205198:	e426                	sd	s1,8(sp)
    assert(proc->state != PROC_ZOMBIE);
ffffffffc020519a:	478d                	li	a5,3
ffffffffc020519c:	04f70b63          	beq	a4,a5,ffffffffc02051f2 <wakeup_proc+0x62>
ffffffffc02051a0:	842a                	mv	s0,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02051a2:	100027f3          	csrr	a5,sstatus
ffffffffc02051a6:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02051a8:	4481                	li	s1,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02051aa:	ef9d                	bnez	a5,ffffffffc02051e8 <wakeup_proc+0x58>
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        if (proc->state != PROC_RUNNABLE)
ffffffffc02051ac:	4789                	li	a5,2
ffffffffc02051ae:	02f70163          	beq	a4,a5,ffffffffc02051d0 <wakeup_proc+0x40>
        {
            proc->state = PROC_RUNNABLE;
ffffffffc02051b2:	c01c                	sw	a5,0(s0)
            proc->wait_state = 0;
ffffffffc02051b4:	0e042623          	sw	zero,236(s0)
    if (flag)
ffffffffc02051b8:	e491                	bnez	s1,ffffffffc02051c4 <wakeup_proc+0x34>
        {
            warn("wakeup runnable process.\n");
        }
    }
    local_intr_restore(intr_flag);
}
ffffffffc02051ba:	60e2                	ld	ra,24(sp)
ffffffffc02051bc:	6442                	ld	s0,16(sp)
ffffffffc02051be:	64a2                	ld	s1,8(sp)
ffffffffc02051c0:	6105                	addi	sp,sp,32
ffffffffc02051c2:	8082                	ret
ffffffffc02051c4:	6442                	ld	s0,16(sp)
ffffffffc02051c6:	60e2                	ld	ra,24(sp)
ffffffffc02051c8:	64a2                	ld	s1,8(sp)
ffffffffc02051ca:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc02051cc:	fa2fb06f          	j	ffffffffc020096e <intr_enable>
            warn("wakeup runnable process.\n");
ffffffffc02051d0:	00002617          	auipc	a2,0x2
ffffffffc02051d4:	23860613          	addi	a2,a2,568 # ffffffffc0207408 <default_pmm_manager+0xd10>
ffffffffc02051d8:	45d1                	li	a1,20
ffffffffc02051da:	00002517          	auipc	a0,0x2
ffffffffc02051de:	21650513          	addi	a0,a0,534 # ffffffffc02073f0 <default_pmm_manager+0xcf8>
ffffffffc02051e2:	ad4fb0ef          	jal	ra,ffffffffc02004b6 <__warn>
ffffffffc02051e6:	bfc9                	j	ffffffffc02051b8 <wakeup_proc+0x28>
        intr_disable();
ffffffffc02051e8:	f8cfb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        if (proc->state != PROC_RUNNABLE)
ffffffffc02051ec:	4018                	lw	a4,0(s0)
        return 1;
ffffffffc02051ee:	4485                	li	s1,1
ffffffffc02051f0:	bf75                	j	ffffffffc02051ac <wakeup_proc+0x1c>
    assert(proc->state != PROC_ZOMBIE);
ffffffffc02051f2:	00002697          	auipc	a3,0x2
ffffffffc02051f6:	1de68693          	addi	a3,a3,478 # ffffffffc02073d0 <default_pmm_manager+0xcd8>
ffffffffc02051fa:	00001617          	auipc	a2,0x1
ffffffffc02051fe:	14e60613          	addi	a2,a2,334 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0205202:	45a5                	li	a1,9
ffffffffc0205204:	00002517          	auipc	a0,0x2
ffffffffc0205208:	1ec50513          	addi	a0,a0,492 # ffffffffc02073f0 <default_pmm_manager+0xcf8>
ffffffffc020520c:	a42fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0205210 <schedule>:
//LAB4 function3 YOUR CODE
//2510720 董隽仪

void
schedule(void)
{
ffffffffc0205210:	1141                	addi	sp,sp,-16
ffffffffc0205212:	e406                	sd	ra,8(sp)
ffffffffc0205214:	e022                	sd	s0,0(sp)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205216:	100027f3          	csrr	a5,sstatus
ffffffffc020521a:	8b89                	andi	a5,a5,2
ffffffffc020521c:	4401                	li	s0,0
ffffffffc020521e:	eba5                	bnez	a5,ffffffffc020528e <schedule+0x7e>
    bool intr_flag;
    local_intr_save(intr_flag);
    current->need_resched = 0;
ffffffffc0205220:	000ac817          	auipc	a6,0xac
ffffffffc0205224:	3f883803          	ld	a6,1016(a6) # ffffffffc02b1618 <current>
ffffffffc0205228:	00083c23          	sd	zero,24(a6)

    // 从当前线程的下一个节点开始，最多扫描进程链表一圈。
    list_entry_t *head = &proc_list;
    list_entry_t *start = current == idleproc ? head : &current->list_link;
ffffffffc020522c:	000ac517          	auipc	a0,0xac
ffffffffc0205230:	3f453503          	ld	a0,1012(a0) # ffffffffc02b1620 <idleproc>
ffffffffc0205234:	04a80763          	beq	a6,a0,ffffffffc0205282 <schedule+0x72>
ffffffffc0205238:	0c880693          	addi	a3,a6,200
ffffffffc020523c:	000ac617          	auipc	a2,0xac
ffffffffc0205240:	36460613          	addi	a2,a2,868 # ffffffffc02b15a0 <proc_list>
    list_entry_t *entry = start;
ffffffffc0205244:	87b6                	mv	a5,a3
    {
        entry = list_next(entry);
        if (entry != head)
        {
            struct proc_struct *candidate = le2proc(entry, list_link);
            if (candidate->state == PROC_RUNNABLE)
ffffffffc0205246:	4589                	li	a1,2
ffffffffc0205248:	679c                	ld	a5,8(a5)
        if (entry != head)
ffffffffc020524a:	00c78663          	beq	a5,a2,ffffffffc0205256 <schedule+0x46>
            if (candidate->state == PROC_RUNNABLE)
ffffffffc020524e:	f387a703          	lw	a4,-200(a5) # 1f38 <_binary_obj___user_faultread_out_size-0x83c8>
ffffffffc0205252:	02b70063          	beq	a4,a1,ffffffffc0205272 <schedule+0x62>
            {
                next = candidate;
                break;
            }
        }
    } while (entry != start);
ffffffffc0205256:	fef699e3          	bne	a3,a5,ffffffffc0205248 <schedule+0x38>

    next->runs++;
ffffffffc020525a:	451c                	lw	a5,8(a0)
ffffffffc020525c:	2785                	addiw	a5,a5,1
ffffffffc020525e:	c51c                	sw	a5,8(a0)
    if (next != current)
ffffffffc0205260:	00a80463          	beq	a6,a0,ffffffffc0205268 <schedule+0x58>
    {
        proc_run(next);
ffffffffc0205264:	b6eff0ef          	jal	ra,ffffffffc02045d2 <proc_run>
    if (flag)
ffffffffc0205268:	e801                	bnez	s0,ffffffffc0205278 <schedule+0x68>
    }
    local_intr_restore(intr_flag);
}
ffffffffc020526a:	60a2                	ld	ra,8(sp)
ffffffffc020526c:	6402                	ld	s0,0(sp)
ffffffffc020526e:	0141                	addi	sp,sp,16
ffffffffc0205270:	8082                	ret
            struct proc_struct *candidate = le2proc(entry, list_link);
ffffffffc0205272:	f3878513          	addi	a0,a5,-200
ffffffffc0205276:	b7d5                	j	ffffffffc020525a <schedule+0x4a>
}
ffffffffc0205278:	6402                	ld	s0,0(sp)
ffffffffc020527a:	60a2                	ld	ra,8(sp)
ffffffffc020527c:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc020527e:	ef0fb06f          	j	ffffffffc020096e <intr_enable>
    list_entry_t *start = current == idleproc ? head : &current->list_link;
ffffffffc0205282:	000ac617          	auipc	a2,0xac
ffffffffc0205286:	31e60613          	addi	a2,a2,798 # ffffffffc02b15a0 <proc_list>
ffffffffc020528a:	86b2                	mv	a3,a2
ffffffffc020528c:	bf65                	j	ffffffffc0205244 <schedule+0x34>
        intr_disable();
ffffffffc020528e:	ee6fb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc0205292:	4405                	li	s0,1
ffffffffc0205294:	b771                	j	ffffffffc0205220 <schedule+0x10>

ffffffffc0205296 <sys_getpid>:
    }
    return do_kill((int)arg[0]);
}

static int sys_getpid(uint64_t arg[]) {
    return current->pid;
ffffffffc0205296:	000ac797          	auipc	a5,0xac
ffffffffc020529a:	3827b783          	ld	a5,898(a5) # ffffffffc02b1618 <current>
}
ffffffffc020529e:	43c8                	lw	a0,4(a5)
ffffffffc02052a0:	8082                	ret

ffffffffc02052a2 <sys_pgdir>:
}

static int sys_pgdir(uint64_t arg[]) {
    /* pmm.h declares print_pgdir(), but this tree has no implementation. */
    return -E_UNIMP;
}
ffffffffc02052a2:	5531                	li	a0,-20
ffffffffc02052a4:	8082                	ret

ffffffffc02052a6 <sys_putc>:
    cputchar((int)(unsigned char)arg[0]);
ffffffffc02052a6:	00054503          	lbu	a0,0(a0)
static int sys_putc(uint64_t arg[]) {
ffffffffc02052aa:	1141                	addi	sp,sp,-16
ffffffffc02052ac:	e406                	sd	ra,8(sp)
    cputchar((int)(unsigned char)arg[0]);
ffffffffc02052ae:	f1dfa0ef          	jal	ra,ffffffffc02001ca <cputchar>
}
ffffffffc02052b2:	60a2                	ld	ra,8(sp)
ffffffffc02052b4:	4501                	li	a0,0
ffffffffc02052b6:	0141                	addi	sp,sp,16
ffffffffc02052b8:	8082                	ret

ffffffffc02052ba <sys_kill>:
    if ((int64_t)arg[0] <= 0 || arg[0] >= MAX_PID) {
ffffffffc02052ba:	6108                	ld	a0,0(a0)
ffffffffc02052bc:	6789                	lui	a5,0x2
ffffffffc02052be:	17f9                	addi	a5,a5,-2
ffffffffc02052c0:	fff50713          	addi	a4,a0,-1
ffffffffc02052c4:	00e7e563          	bltu	a5,a4,ffffffffc02052ce <sys_kill+0x14>
    return do_kill((int)arg[0]);
ffffffffc02052c8:	2501                	sext.w	a0,a0
ffffffffc02052ca:	d8bff06f          	j	ffffffffc0205054 <do_kill>
}
ffffffffc02052ce:	5575                	li	a0,-3
ffffffffc02052d0:	8082                	ret

ffffffffc02052d2 <sys_yield>:
    return do_yield();
ffffffffc02052d2:	d73ff06f          	j	ffffffffc0205044 <do_yield>

ffffffffc02052d6 <sys_exec>:
static int sys_exec(uint64_t arg[]) {
ffffffffc02052d6:	7179                	addi	sp,sp,-48
ffffffffc02052d8:	f022                	sd	s0,32(sp)
    const char *name = (const char *)(uintptr_t)arg[0];
ffffffffc02052da:	6100                	ld	s0,0(a0)
static int sys_exec(uint64_t arg[]) {
ffffffffc02052dc:	ec26                	sd	s1,24(sp)
    size_t len = (size_t)arg[1];
ffffffffc02052de:	6504                	ld	s1,8(a0)
static int sys_exec(uint64_t arg[]) {
ffffffffc02052e0:	e84a                	sd	s2,16(sp)
ffffffffc02052e2:	e44e                	sd	s3,8(sp)
ffffffffc02052e4:	f406                	sd	ra,40(sp)
ffffffffc02052e6:	e052                	sd	s4,0(sp)
    if (len > (uintptr_t)-1 - (uintptr_t)name ||
ffffffffc02052e8:	fff44793          	not	a5,s0
    unsigned char *binary = (unsigned char *)(uintptr_t)arg[2];
ffffffffc02052ec:	01053903          	ld	s2,16(a0)
    size_t size = (size_t)arg[3];
ffffffffc02052f0:	01853983          	ld	s3,24(a0)
    if (len > (uintptr_t)-1 - (uintptr_t)name ||
ffffffffc02052f4:	0497e963          	bltu	a5,s1,ffffffffc0205346 <sys_exec+0x70>
        size > (uintptr_t)-1 - (uintptr_t)binary ||
ffffffffc02052f8:	fff94793          	not	a5,s2
    if (len > (uintptr_t)-1 - (uintptr_t)name ||
ffffffffc02052fc:	0537e563          	bltu	a5,s3,ffffffffc0205346 <sys_exec+0x70>
        !user_mem_check(current->mm, (uintptr_t)name, len, 0) ||
ffffffffc0205300:	000aca17          	auipc	s4,0xac
ffffffffc0205304:	318a0a13          	addi	s4,s4,792 # ffffffffc02b1618 <current>
ffffffffc0205308:	000a3783          	ld	a5,0(s4)
ffffffffc020530c:	4681                	li	a3,0
ffffffffc020530e:	8626                	mv	a2,s1
ffffffffc0205310:	7788                	ld	a0,40(a5)
ffffffffc0205312:	85a2                	mv	a1,s0
ffffffffc0205314:	a47fe0ef          	jal	ra,ffffffffc0203d5a <user_mem_check>
        size > (uintptr_t)-1 - (uintptr_t)binary ||
ffffffffc0205318:	c51d                	beqz	a0,ffffffffc0205346 <sys_exec+0x70>
        !user_mem_check(current->mm, (uintptr_t)binary, size, 0)) {
ffffffffc020531a:	000a3783          	ld	a5,0(s4)
ffffffffc020531e:	4681                	li	a3,0
ffffffffc0205320:	864e                	mv	a2,s3
ffffffffc0205322:	7788                	ld	a0,40(a5)
ffffffffc0205324:	85ca                	mv	a1,s2
ffffffffc0205326:	a35fe0ef          	jal	ra,ffffffffc0203d5a <user_mem_check>
        !user_mem_check(current->mm, (uintptr_t)name, len, 0) ||
ffffffffc020532a:	cd11                	beqz	a0,ffffffffc0205346 <sys_exec+0x70>
    return do_execve(name, len, binary, size);
ffffffffc020532c:	8522                	mv	a0,s0
}
ffffffffc020532e:	7402                	ld	s0,32(sp)
ffffffffc0205330:	70a2                	ld	ra,40(sp)
ffffffffc0205332:	6a02                	ld	s4,0(sp)
    return do_execve(name, len, binary, size);
ffffffffc0205334:	86ce                	mv	a3,s3
ffffffffc0205336:	864a                	mv	a2,s2
}
ffffffffc0205338:	69a2                	ld	s3,8(sp)
ffffffffc020533a:	6942                	ld	s2,16(sp)
    return do_execve(name, len, binary, size);
ffffffffc020533c:	85a6                	mv	a1,s1
}
ffffffffc020533e:	64e2                	ld	s1,24(sp)
ffffffffc0205340:	6145                	addi	sp,sp,48
    return do_execve(name, len, binary, size);
ffffffffc0205342:	c56ff06f          	j	ffffffffc0204798 <do_execve>
}
ffffffffc0205346:	70a2                	ld	ra,40(sp)
ffffffffc0205348:	7402                	ld	s0,32(sp)
ffffffffc020534a:	64e2                	ld	s1,24(sp)
ffffffffc020534c:	6942                	ld	s2,16(sp)
ffffffffc020534e:	69a2                	ld	s3,8(sp)
ffffffffc0205350:	6a02                	ld	s4,0(sp)
ffffffffc0205352:	5575                	li	a0,-3
ffffffffc0205354:	6145                	addi	sp,sp,48
ffffffffc0205356:	8082                	ret

ffffffffc0205358 <sys_wait>:
static int sys_wait(uint64_t arg[]) {
ffffffffc0205358:	1101                	addi	sp,sp,-32
ffffffffc020535a:	e426                	sd	s1,8(sp)
    int *store = (int *)(uintptr_t)arg[1];
ffffffffc020535c:	6504                	ld	s1,8(a0)
static int sys_wait(uint64_t arg[]) {
ffffffffc020535e:	e822                	sd	s0,16(sp)
ffffffffc0205360:	ec06                	sd	ra,24(sp)
ffffffffc0205362:	842a                	mv	s0,a0
    if (store != NULL && !user_mem_check(current->mm, (uintptr_t)store,
ffffffffc0205364:	cc81                	beqz	s1,ffffffffc020537c <sys_wait+0x24>
ffffffffc0205366:	000ac797          	auipc	a5,0xac
ffffffffc020536a:	2b27b783          	ld	a5,690(a5) # ffffffffc02b1618 <current>
ffffffffc020536e:	7788                	ld	a0,40(a5)
ffffffffc0205370:	4685                	li	a3,1
ffffffffc0205372:	4611                	li	a2,4
ffffffffc0205374:	85a6                	mv	a1,s1
ffffffffc0205376:	9e5fe0ef          	jal	ra,ffffffffc0203d5a <user_mem_check>
ffffffffc020537a:	c909                	beqz	a0,ffffffffc020538c <sys_wait+0x34>
    return do_wait((int)arg[0], store);
ffffffffc020537c:	4008                	lw	a0,0(s0)
}
ffffffffc020537e:	6442                	ld	s0,16(sp)
ffffffffc0205380:	60e2                	ld	ra,24(sp)
    return do_wait((int)arg[0], store);
ffffffffc0205382:	85a6                	mv	a1,s1
}
ffffffffc0205384:	64a2                	ld	s1,8(sp)
ffffffffc0205386:	6105                	addi	sp,sp,32
    return do_wait((int)arg[0], store);
ffffffffc0205388:	9d1ff06f          	j	ffffffffc0204d58 <do_wait>
}
ffffffffc020538c:	60e2                	ld	ra,24(sp)
ffffffffc020538e:	6442                	ld	s0,16(sp)
ffffffffc0205390:	64a2                	ld	s1,8(sp)
ffffffffc0205392:	5575                	li	a0,-3
ffffffffc0205394:	6105                	addi	sp,sp,32
ffffffffc0205396:	8082                	ret

ffffffffc0205398 <sys_fork>:
    return do_fork(0, current->tf->gpr.sp, current->tf);
ffffffffc0205398:	000ac797          	auipc	a5,0xac
ffffffffc020539c:	2807b783          	ld	a5,640(a5) # ffffffffc02b1618 <current>
ffffffffc02053a0:	73d0                	ld	a2,160(a5)
ffffffffc02053a2:	4501                	li	a0,0
ffffffffc02053a4:	6a0c                	ld	a1,16(a2)
ffffffffc02053a6:	c37fe06f          	j	ffffffffc0203fdc <do_fork>

ffffffffc02053aa <sys_exit>:
    return do_exit((int)arg[0]);
ffffffffc02053aa:	4108                	lw	a0,0(a0)
ffffffffc02053ac:	b1aff06f          	j	ffffffffc02046c6 <do_exit>

ffffffffc02053b0 <syscall>:
    [SYS_pgdir]             sys_pgdir,
};

#define NUM_SYSCALLS        ((sizeof(syscalls)) / (sizeof(syscalls[0])))

void syscall(void) {
ffffffffc02053b0:	7139                	addi	sp,sp,-64
ffffffffc02053b2:	fc06                	sd	ra,56(sp)
ffffffffc02053b4:	f822                	sd	s0,48(sp)
    assert(current != NULL && current->tf != NULL);
ffffffffc02053b6:	000ac797          	auipc	a5,0xac
ffffffffc02053ba:	2627b783          	ld	a5,610(a5) # ffffffffc02b1618 <current>
ffffffffc02053be:	c3a9                	beqz	a5,ffffffffc0205400 <syscall+0x50>
ffffffffc02053c0:	73c0                	ld	s0,160(a5)
ffffffffc02053c2:	cc1d                	beqz	s0,ffffffffc0205400 <syscall+0x50>
    struct trapframe *tf = current->tf;
    uintptr_t num = tf->gpr.a0;
    uint64_t args[5] = {
ffffffffc02053c4:	6c28                	ld	a0,88(s0)
ffffffffc02053c6:	7c38                	ld	a4,120(s0)
ffffffffc02053c8:	702c                	ld	a1,96(s0)
ffffffffc02053ca:	7430                	ld	a2,104(s0)
ffffffffc02053cc:	7834                	ld	a3,112(s0)
    uintptr_t num = tf->gpr.a0;
ffffffffc02053ce:	683c                	ld	a5,80(s0)
    uint64_t args[5] = {
ffffffffc02053d0:	e42a                	sd	a0,8(sp)
ffffffffc02053d2:	f43a                	sd	a4,40(sp)
ffffffffc02053d4:	e82e                	sd	a1,16(sp)
ffffffffc02053d6:	ec32                	sd	a2,24(sp)
ffffffffc02053d8:	f036                	sd	a3,32(sp)
        tf->gpr.a1, tf->gpr.a2, tf->gpr.a3, tf->gpr.a4, tf->gpr.a5
    };
    int ret = -E_INVAL;
    if (num < NUM_SYSCALLS && syscalls[num] != NULL) {
ffffffffc02053da:	477d                	li	a4,31
ffffffffc02053dc:	5575                	li	a0,-3
ffffffffc02053de:	00f76c63          	bltu	a4,a5,ffffffffc02053f6 <syscall+0x46>
ffffffffc02053e2:	078e                	slli	a5,a5,0x3
ffffffffc02053e4:	00002717          	auipc	a4,0x2
ffffffffc02053e8:	08470713          	addi	a4,a4,132 # ffffffffc0207468 <syscalls>
ffffffffc02053ec:	97ba                	add	a5,a5,a4
ffffffffc02053ee:	639c                	ld	a5,0(a5)
ffffffffc02053f0:	c399                	beqz	a5,ffffffffc02053f6 <syscall+0x46>
        ret = syscalls[num](args);
ffffffffc02053f2:	0028                	addi	a0,sp,8
ffffffffc02053f4:	9782                	jalr	a5
    }
    tf->gpr.a0 = (uintptr_t)(intptr_t)ret;
}
ffffffffc02053f6:	70e2                	ld	ra,56(sp)
    tf->gpr.a0 = (uintptr_t)(intptr_t)ret;
ffffffffc02053f8:	e828                	sd	a0,80(s0)
}
ffffffffc02053fa:	7442                	ld	s0,48(sp)
ffffffffc02053fc:	6121                	addi	sp,sp,64
ffffffffc02053fe:	8082                	ret
    assert(current != NULL && current->tf != NULL);
ffffffffc0205400:	00002697          	auipc	a3,0x2
ffffffffc0205404:	02868693          	addi	a3,a3,40 # ffffffffc0207428 <default_pmm_manager+0xd30>
ffffffffc0205408:	00001617          	auipc	a2,0x1
ffffffffc020540c:	f4060613          	addi	a2,a2,-192 # ffffffffc0206348 <commands+0x7f0>
ffffffffc0205410:	05600593          	li	a1,86
ffffffffc0205414:	00002517          	auipc	a0,0x2
ffffffffc0205418:	03c50513          	addi	a0,a0,60 # ffffffffc0207450 <default_pmm_manager+0xd58>
ffffffffc020541c:	832fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0205420 <hash32>:
 *
 * High bits are more random, so we use them.
 * */
uint32_t
hash32(uint32_t val, unsigned int bits) {
    uint32_t hash = val * GOLDEN_RATIO_PRIME_32;
ffffffffc0205420:	9e3707b7          	lui	a5,0x9e370
ffffffffc0205424:	2785                	addiw	a5,a5,1
ffffffffc0205426:	02a7853b          	mulw	a0,a5,a0
    return (hash >> (32 - bits));
ffffffffc020542a:	02000793          	li	a5,32
ffffffffc020542e:	9f8d                	subw	a5,a5,a1
}
ffffffffc0205430:	00f5553b          	srlw	a0,a0,a5
ffffffffc0205434:	8082                	ret

ffffffffc0205436 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
ffffffffc0205436:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc020543a:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
ffffffffc020543c:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0205440:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
ffffffffc0205442:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0205446:	f022                	sd	s0,32(sp)
ffffffffc0205448:	ec26                	sd	s1,24(sp)
ffffffffc020544a:	e84a                	sd	s2,16(sp)
ffffffffc020544c:	f406                	sd	ra,40(sp)
ffffffffc020544e:	e44e                	sd	s3,8(sp)
ffffffffc0205450:	84aa                	mv	s1,a0
ffffffffc0205452:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
ffffffffc0205454:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
ffffffffc0205458:	2a01                	sext.w	s4,s4
    if (num >= base) {
ffffffffc020545a:	03067e63          	bgeu	a2,a6,ffffffffc0205496 <printnum+0x60>
ffffffffc020545e:	89be                	mv	s3,a5
        while (-- width > 0)
ffffffffc0205460:	00805763          	blez	s0,ffffffffc020546e <printnum+0x38>
ffffffffc0205464:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
ffffffffc0205466:	85ca                	mv	a1,s2
ffffffffc0205468:	854e                	mv	a0,s3
ffffffffc020546a:	9482                	jalr	s1
        while (-- width > 0)
ffffffffc020546c:	fc65                	bnez	s0,ffffffffc0205464 <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
ffffffffc020546e:	1a02                	slli	s4,s4,0x20
ffffffffc0205470:	00002797          	auipc	a5,0x2
ffffffffc0205474:	0f878793          	addi	a5,a5,248 # ffffffffc0207568 <syscalls+0x100>
ffffffffc0205478:	020a5a13          	srli	s4,s4,0x20
ffffffffc020547c:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
ffffffffc020547e:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0205480:	000a4503          	lbu	a0,0(s4)
}
ffffffffc0205484:	70a2                	ld	ra,40(sp)
ffffffffc0205486:	69a2                	ld	s3,8(sp)
ffffffffc0205488:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc020548a:	85ca                	mv	a1,s2
ffffffffc020548c:	87a6                	mv	a5,s1
}
ffffffffc020548e:	6942                	ld	s2,16(sp)
ffffffffc0205490:	64e2                	ld	s1,24(sp)
ffffffffc0205492:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0205494:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
ffffffffc0205496:	03065633          	divu	a2,a2,a6
ffffffffc020549a:	8722                	mv	a4,s0
ffffffffc020549c:	f9bff0ef          	jal	ra,ffffffffc0205436 <printnum>
ffffffffc02054a0:	b7f9                	j	ffffffffc020546e <printnum+0x38>

ffffffffc02054a2 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
ffffffffc02054a2:	7119                	addi	sp,sp,-128
ffffffffc02054a4:	f4a6                	sd	s1,104(sp)
ffffffffc02054a6:	f0ca                	sd	s2,96(sp)
ffffffffc02054a8:	ecce                	sd	s3,88(sp)
ffffffffc02054aa:	e8d2                	sd	s4,80(sp)
ffffffffc02054ac:	e4d6                	sd	s5,72(sp)
ffffffffc02054ae:	e0da                	sd	s6,64(sp)
ffffffffc02054b0:	fc5e                	sd	s7,56(sp)
ffffffffc02054b2:	f06a                	sd	s10,32(sp)
ffffffffc02054b4:	fc86                	sd	ra,120(sp)
ffffffffc02054b6:	f8a2                	sd	s0,112(sp)
ffffffffc02054b8:	f862                	sd	s8,48(sp)
ffffffffc02054ba:	f466                	sd	s9,40(sp)
ffffffffc02054bc:	ec6e                	sd	s11,24(sp)
ffffffffc02054be:	892a                	mv	s2,a0
ffffffffc02054c0:	84ae                	mv	s1,a1
ffffffffc02054c2:	8d32                	mv	s10,a2
ffffffffc02054c4:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc02054c6:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
ffffffffc02054ca:	5b7d                	li	s6,-1
ffffffffc02054cc:	00002a97          	auipc	s5,0x2
ffffffffc02054d0:	0c8a8a93          	addi	s5,s5,200 # ffffffffc0207594 <syscalls+0x12c>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc02054d4:	00002b97          	auipc	s7,0x2
ffffffffc02054d8:	2dcb8b93          	addi	s7,s7,732 # ffffffffc02077b0 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc02054dc:	000d4503          	lbu	a0,0(s10)
ffffffffc02054e0:	001d0413          	addi	s0,s10,1
ffffffffc02054e4:	01350a63          	beq	a0,s3,ffffffffc02054f8 <vprintfmt+0x56>
            if (ch == '\0') {
ffffffffc02054e8:	c121                	beqz	a0,ffffffffc0205528 <vprintfmt+0x86>
            putch(ch, putdat);
ffffffffc02054ea:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc02054ec:	0405                	addi	s0,s0,1
            putch(ch, putdat);
ffffffffc02054ee:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc02054f0:	fff44503          	lbu	a0,-1(s0)
ffffffffc02054f4:	ff351ae3          	bne	a0,s3,ffffffffc02054e8 <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc02054f8:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
ffffffffc02054fc:	02000793          	li	a5,32
        lflag = altflag = 0;
ffffffffc0205500:	4c81                	li	s9,0
ffffffffc0205502:	4881                	li	a7,0
        width = precision = -1;
ffffffffc0205504:	5c7d                	li	s8,-1
ffffffffc0205506:	5dfd                	li	s11,-1
ffffffffc0205508:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
ffffffffc020550c:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020550e:	fdd6059b          	addiw	a1,a2,-35
ffffffffc0205512:	0ff5f593          	zext.b	a1,a1
ffffffffc0205516:	00140d13          	addi	s10,s0,1
ffffffffc020551a:	04b56263          	bltu	a0,a1,ffffffffc020555e <vprintfmt+0xbc>
ffffffffc020551e:	058a                	slli	a1,a1,0x2
ffffffffc0205520:	95d6                	add	a1,a1,s5
ffffffffc0205522:	4194                	lw	a3,0(a1)
ffffffffc0205524:	96d6                	add	a3,a3,s5
ffffffffc0205526:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
ffffffffc0205528:	70e6                	ld	ra,120(sp)
ffffffffc020552a:	7446                	ld	s0,112(sp)
ffffffffc020552c:	74a6                	ld	s1,104(sp)
ffffffffc020552e:	7906                	ld	s2,96(sp)
ffffffffc0205530:	69e6                	ld	s3,88(sp)
ffffffffc0205532:	6a46                	ld	s4,80(sp)
ffffffffc0205534:	6aa6                	ld	s5,72(sp)
ffffffffc0205536:	6b06                	ld	s6,64(sp)
ffffffffc0205538:	7be2                	ld	s7,56(sp)
ffffffffc020553a:	7c42                	ld	s8,48(sp)
ffffffffc020553c:	7ca2                	ld	s9,40(sp)
ffffffffc020553e:	7d02                	ld	s10,32(sp)
ffffffffc0205540:	6de2                	ld	s11,24(sp)
ffffffffc0205542:	6109                	addi	sp,sp,128
ffffffffc0205544:	8082                	ret
            padc = '0';
ffffffffc0205546:	87b2                	mv	a5,a2
            goto reswitch;
ffffffffc0205548:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020554c:	846a                	mv	s0,s10
ffffffffc020554e:	00140d13          	addi	s10,s0,1
ffffffffc0205552:	fdd6059b          	addiw	a1,a2,-35
ffffffffc0205556:	0ff5f593          	zext.b	a1,a1
ffffffffc020555a:	fcb572e3          	bgeu	a0,a1,ffffffffc020551e <vprintfmt+0x7c>
            putch('%', putdat);
ffffffffc020555e:	85a6                	mv	a1,s1
ffffffffc0205560:	02500513          	li	a0,37
ffffffffc0205564:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
ffffffffc0205566:	fff44783          	lbu	a5,-1(s0)
ffffffffc020556a:	8d22                	mv	s10,s0
ffffffffc020556c:	f73788e3          	beq	a5,s3,ffffffffc02054dc <vprintfmt+0x3a>
ffffffffc0205570:	ffed4783          	lbu	a5,-2(s10)
ffffffffc0205574:	1d7d                	addi	s10,s10,-1
ffffffffc0205576:	ff379de3          	bne	a5,s3,ffffffffc0205570 <vprintfmt+0xce>
ffffffffc020557a:	b78d                	j	ffffffffc02054dc <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
ffffffffc020557c:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
ffffffffc0205580:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205584:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
ffffffffc0205586:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
ffffffffc020558a:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc020558e:	02d86463          	bltu	a6,a3,ffffffffc02055b6 <vprintfmt+0x114>
                ch = *fmt;
ffffffffc0205592:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
ffffffffc0205596:	002c169b          	slliw	a3,s8,0x2
ffffffffc020559a:	0186873b          	addw	a4,a3,s8
ffffffffc020559e:	0017171b          	slliw	a4,a4,0x1
ffffffffc02055a2:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
ffffffffc02055a4:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
ffffffffc02055a8:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
ffffffffc02055aa:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
ffffffffc02055ae:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc02055b2:	fed870e3          	bgeu	a6,a3,ffffffffc0205592 <vprintfmt+0xf0>
            if (width < 0)
ffffffffc02055b6:	f40ddce3          	bgez	s11,ffffffffc020550e <vprintfmt+0x6c>
                width = precision, precision = -1;
ffffffffc02055ba:	8de2                	mv	s11,s8
ffffffffc02055bc:	5c7d                	li	s8,-1
ffffffffc02055be:	bf81                	j	ffffffffc020550e <vprintfmt+0x6c>
            if (width < 0)
ffffffffc02055c0:	fffdc693          	not	a3,s11
ffffffffc02055c4:	96fd                	srai	a3,a3,0x3f
ffffffffc02055c6:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc02055ca:	00144603          	lbu	a2,1(s0)
ffffffffc02055ce:	2d81                	sext.w	s11,s11
ffffffffc02055d0:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc02055d2:	bf35                	j	ffffffffc020550e <vprintfmt+0x6c>
            precision = va_arg(ap, int);
ffffffffc02055d4:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc02055d8:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
ffffffffc02055dc:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc02055de:	846a                	mv	s0,s10
            goto process_precision;
ffffffffc02055e0:	bfd9                	j	ffffffffc02055b6 <vprintfmt+0x114>
    if (lflag >= 2) {
ffffffffc02055e2:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc02055e4:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc02055e8:	01174463          	blt	a4,a7,ffffffffc02055f0 <vprintfmt+0x14e>
    else if (lflag) {
ffffffffc02055ec:	1a088e63          	beqz	a7,ffffffffc02057a8 <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
ffffffffc02055f0:	000a3603          	ld	a2,0(s4)
ffffffffc02055f4:	46c1                	li	a3,16
ffffffffc02055f6:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
ffffffffc02055f8:	2781                	sext.w	a5,a5
ffffffffc02055fa:	876e                	mv	a4,s11
ffffffffc02055fc:	85a6                	mv	a1,s1
ffffffffc02055fe:	854a                	mv	a0,s2
ffffffffc0205600:	e37ff0ef          	jal	ra,ffffffffc0205436 <printnum>
            break;
ffffffffc0205604:	bde1                	j	ffffffffc02054dc <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
ffffffffc0205606:	000a2503          	lw	a0,0(s4)
ffffffffc020560a:	85a6                	mv	a1,s1
ffffffffc020560c:	0a21                	addi	s4,s4,8
ffffffffc020560e:	9902                	jalr	s2
            break;
ffffffffc0205610:	b5f1                	j	ffffffffc02054dc <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc0205612:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205614:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0205618:	01174463          	blt	a4,a7,ffffffffc0205620 <vprintfmt+0x17e>
    else if (lflag) {
ffffffffc020561c:	18088163          	beqz	a7,ffffffffc020579e <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
ffffffffc0205620:	000a3603          	ld	a2,0(s4)
ffffffffc0205624:	46a9                	li	a3,10
ffffffffc0205626:	8a2e                	mv	s4,a1
ffffffffc0205628:	bfc1                	j	ffffffffc02055f8 <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020562a:	00144603          	lbu	a2,1(s0)
            altflag = 1;
ffffffffc020562e:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205630:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205632:	bdf1                	j	ffffffffc020550e <vprintfmt+0x6c>
            putch(ch, putdat);
ffffffffc0205634:	85a6                	mv	a1,s1
ffffffffc0205636:	02500513          	li	a0,37
ffffffffc020563a:	9902                	jalr	s2
            break;
ffffffffc020563c:	b545                	j	ffffffffc02054dc <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020563e:	00144603          	lbu	a2,1(s0)
            lflag ++;
ffffffffc0205642:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205644:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205646:	b5e1                	j	ffffffffc020550e <vprintfmt+0x6c>
    if (lflag >= 2) {
ffffffffc0205648:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc020564a:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc020564e:	01174463          	blt	a4,a7,ffffffffc0205656 <vprintfmt+0x1b4>
    else if (lflag) {
ffffffffc0205652:	14088163          	beqz	a7,ffffffffc0205794 <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
ffffffffc0205656:	000a3603          	ld	a2,0(s4)
ffffffffc020565a:	46a1                	li	a3,8
ffffffffc020565c:	8a2e                	mv	s4,a1
ffffffffc020565e:	bf69                	j	ffffffffc02055f8 <vprintfmt+0x156>
            putch('0', putdat);
ffffffffc0205660:	03000513          	li	a0,48
ffffffffc0205664:	85a6                	mv	a1,s1
ffffffffc0205666:	e03e                	sd	a5,0(sp)
ffffffffc0205668:	9902                	jalr	s2
            putch('x', putdat);
ffffffffc020566a:	85a6                	mv	a1,s1
ffffffffc020566c:	07800513          	li	a0,120
ffffffffc0205670:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc0205672:	0a21                	addi	s4,s4,8
            goto number;
ffffffffc0205674:	6782                	ld	a5,0(sp)
ffffffffc0205676:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc0205678:	ff8a3603          	ld	a2,-8(s4)
            goto number;
ffffffffc020567c:	bfb5                	j	ffffffffc02055f8 <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc020567e:	000a3403          	ld	s0,0(s4)
ffffffffc0205682:	008a0713          	addi	a4,s4,8
ffffffffc0205686:	e03a                	sd	a4,0(sp)
ffffffffc0205688:	14040263          	beqz	s0,ffffffffc02057cc <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
ffffffffc020568c:	0fb05763          	blez	s11,ffffffffc020577a <vprintfmt+0x2d8>
ffffffffc0205690:	02d00693          	li	a3,45
ffffffffc0205694:	0cd79163          	bne	a5,a3,ffffffffc0205756 <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205698:	00044783          	lbu	a5,0(s0)
ffffffffc020569c:	0007851b          	sext.w	a0,a5
ffffffffc02056a0:	cf85                	beqz	a5,ffffffffc02056d8 <vprintfmt+0x236>
ffffffffc02056a2:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc02056a6:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02056aa:	000c4563          	bltz	s8,ffffffffc02056b4 <vprintfmt+0x212>
ffffffffc02056ae:	3c7d                	addiw	s8,s8,-1
ffffffffc02056b0:	036c0263          	beq	s8,s6,ffffffffc02056d4 <vprintfmt+0x232>
                    putch('?', putdat);
ffffffffc02056b4:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc02056b6:	0e0c8e63          	beqz	s9,ffffffffc02057b2 <vprintfmt+0x310>
ffffffffc02056ba:	3781                	addiw	a5,a5,-32
ffffffffc02056bc:	0ef47b63          	bgeu	s0,a5,ffffffffc02057b2 <vprintfmt+0x310>
                    putch('?', putdat);
ffffffffc02056c0:	03f00513          	li	a0,63
ffffffffc02056c4:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02056c6:	000a4783          	lbu	a5,0(s4)
ffffffffc02056ca:	3dfd                	addiw	s11,s11,-1
ffffffffc02056cc:	0a05                	addi	s4,s4,1
ffffffffc02056ce:	0007851b          	sext.w	a0,a5
ffffffffc02056d2:	ffe1                	bnez	a5,ffffffffc02056aa <vprintfmt+0x208>
            for (; width > 0; width --) {
ffffffffc02056d4:	01b05963          	blez	s11,ffffffffc02056e6 <vprintfmt+0x244>
ffffffffc02056d8:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
ffffffffc02056da:	85a6                	mv	a1,s1
ffffffffc02056dc:	02000513          	li	a0,32
ffffffffc02056e0:	9902                	jalr	s2
            for (; width > 0; width --) {
ffffffffc02056e2:	fe0d9be3          	bnez	s11,ffffffffc02056d8 <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc02056e6:	6a02                	ld	s4,0(sp)
ffffffffc02056e8:	bbd5                	j	ffffffffc02054dc <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc02056ea:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc02056ec:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
ffffffffc02056f0:	01174463          	blt	a4,a7,ffffffffc02056f8 <vprintfmt+0x256>
    else if (lflag) {
ffffffffc02056f4:	08088d63          	beqz	a7,ffffffffc020578e <vprintfmt+0x2ec>
        return va_arg(*ap, long);
ffffffffc02056f8:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
ffffffffc02056fc:	0a044d63          	bltz	s0,ffffffffc02057b6 <vprintfmt+0x314>
            num = getint(&ap, lflag);
ffffffffc0205700:	8622                	mv	a2,s0
ffffffffc0205702:	8a66                	mv	s4,s9
ffffffffc0205704:	46a9                	li	a3,10
ffffffffc0205706:	bdcd                	j	ffffffffc02055f8 <vprintfmt+0x156>
            err = va_arg(ap, int);
ffffffffc0205708:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc020570c:	4761                	li	a4,24
            err = va_arg(ap, int);
ffffffffc020570e:	0a21                	addi	s4,s4,8
            if (err < 0) {
ffffffffc0205710:	41f7d69b          	sraiw	a3,a5,0x1f
ffffffffc0205714:	8fb5                	xor	a5,a5,a3
ffffffffc0205716:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc020571a:	02d74163          	blt	a4,a3,ffffffffc020573c <vprintfmt+0x29a>
ffffffffc020571e:	00369793          	slli	a5,a3,0x3
ffffffffc0205722:	97de                	add	a5,a5,s7
ffffffffc0205724:	639c                	ld	a5,0(a5)
ffffffffc0205726:	cb99                	beqz	a5,ffffffffc020573c <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
ffffffffc0205728:	86be                	mv	a3,a5
ffffffffc020572a:	00000617          	auipc	a2,0x0
ffffffffc020572e:	1ee60613          	addi	a2,a2,494 # ffffffffc0205918 <etext+0x28>
ffffffffc0205732:	85a6                	mv	a1,s1
ffffffffc0205734:	854a                	mv	a0,s2
ffffffffc0205736:	0ce000ef          	jal	ra,ffffffffc0205804 <printfmt>
ffffffffc020573a:	b34d                	j	ffffffffc02054dc <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
ffffffffc020573c:	00002617          	auipc	a2,0x2
ffffffffc0205740:	e4c60613          	addi	a2,a2,-436 # ffffffffc0207588 <syscalls+0x120>
ffffffffc0205744:	85a6                	mv	a1,s1
ffffffffc0205746:	854a                	mv	a0,s2
ffffffffc0205748:	0bc000ef          	jal	ra,ffffffffc0205804 <printfmt>
ffffffffc020574c:	bb41                	j	ffffffffc02054dc <vprintfmt+0x3a>
                p = "(null)";
ffffffffc020574e:	00002417          	auipc	s0,0x2
ffffffffc0205752:	e3240413          	addi	s0,s0,-462 # ffffffffc0207580 <syscalls+0x118>
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0205756:	85e2                	mv	a1,s8
ffffffffc0205758:	8522                	mv	a0,s0
ffffffffc020575a:	e43e                	sd	a5,8(sp)
ffffffffc020575c:	0e2000ef          	jal	ra,ffffffffc020583e <strnlen>
ffffffffc0205760:	40ad8dbb          	subw	s11,s11,a0
ffffffffc0205764:	01b05b63          	blez	s11,ffffffffc020577a <vprintfmt+0x2d8>
                    putch(padc, putdat);
ffffffffc0205768:	67a2                	ld	a5,8(sp)
ffffffffc020576a:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc020576e:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
ffffffffc0205770:	85a6                	mv	a1,s1
ffffffffc0205772:	8552                	mv	a0,s4
ffffffffc0205774:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0205776:	fe0d9ce3          	bnez	s11,ffffffffc020576e <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc020577a:	00044783          	lbu	a5,0(s0)
ffffffffc020577e:	00140a13          	addi	s4,s0,1
ffffffffc0205782:	0007851b          	sext.w	a0,a5
ffffffffc0205786:	d3a5                	beqz	a5,ffffffffc02056e6 <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0205788:	05e00413          	li	s0,94
ffffffffc020578c:	bf39                	j	ffffffffc02056aa <vprintfmt+0x208>
        return va_arg(*ap, int);
ffffffffc020578e:	000a2403          	lw	s0,0(s4)
ffffffffc0205792:	b7ad                	j	ffffffffc02056fc <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
ffffffffc0205794:	000a6603          	lwu	a2,0(s4)
ffffffffc0205798:	46a1                	li	a3,8
ffffffffc020579a:	8a2e                	mv	s4,a1
ffffffffc020579c:	bdb1                	j	ffffffffc02055f8 <vprintfmt+0x156>
ffffffffc020579e:	000a6603          	lwu	a2,0(s4)
ffffffffc02057a2:	46a9                	li	a3,10
ffffffffc02057a4:	8a2e                	mv	s4,a1
ffffffffc02057a6:	bd89                	j	ffffffffc02055f8 <vprintfmt+0x156>
ffffffffc02057a8:	000a6603          	lwu	a2,0(s4)
ffffffffc02057ac:	46c1                	li	a3,16
ffffffffc02057ae:	8a2e                	mv	s4,a1
ffffffffc02057b0:	b5a1                	j	ffffffffc02055f8 <vprintfmt+0x156>
                    putch(ch, putdat);
ffffffffc02057b2:	9902                	jalr	s2
ffffffffc02057b4:	bf09                	j	ffffffffc02056c6 <vprintfmt+0x224>
                putch('-', putdat);
ffffffffc02057b6:	85a6                	mv	a1,s1
ffffffffc02057b8:	02d00513          	li	a0,45
ffffffffc02057bc:	e03e                	sd	a5,0(sp)
ffffffffc02057be:	9902                	jalr	s2
                num = -(long long)num;
ffffffffc02057c0:	6782                	ld	a5,0(sp)
ffffffffc02057c2:	8a66                	mv	s4,s9
ffffffffc02057c4:	40800633          	neg	a2,s0
ffffffffc02057c8:	46a9                	li	a3,10
ffffffffc02057ca:	b53d                	j	ffffffffc02055f8 <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
ffffffffc02057cc:	03b05163          	blez	s11,ffffffffc02057ee <vprintfmt+0x34c>
ffffffffc02057d0:	02d00693          	li	a3,45
ffffffffc02057d4:	f6d79de3          	bne	a5,a3,ffffffffc020574e <vprintfmt+0x2ac>
                p = "(null)";
ffffffffc02057d8:	00002417          	auipc	s0,0x2
ffffffffc02057dc:	da840413          	addi	s0,s0,-600 # ffffffffc0207580 <syscalls+0x118>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02057e0:	02800793          	li	a5,40
ffffffffc02057e4:	02800513          	li	a0,40
ffffffffc02057e8:	00140a13          	addi	s4,s0,1
ffffffffc02057ec:	bd6d                	j	ffffffffc02056a6 <vprintfmt+0x204>
ffffffffc02057ee:	00002a17          	auipc	s4,0x2
ffffffffc02057f2:	d93a0a13          	addi	s4,s4,-621 # ffffffffc0207581 <syscalls+0x119>
ffffffffc02057f6:	02800513          	li	a0,40
ffffffffc02057fa:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc02057fe:	05e00413          	li	s0,94
ffffffffc0205802:	b565                	j	ffffffffc02056aa <vprintfmt+0x208>

ffffffffc0205804 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0205804:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
ffffffffc0205806:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc020580a:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc020580c:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc020580e:	ec06                	sd	ra,24(sp)
ffffffffc0205810:	f83a                	sd	a4,48(sp)
ffffffffc0205812:	fc3e                	sd	a5,56(sp)
ffffffffc0205814:	e0c2                	sd	a6,64(sp)
ffffffffc0205816:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc0205818:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc020581a:	c89ff0ef          	jal	ra,ffffffffc02054a2 <vprintfmt>
}
ffffffffc020581e:	60e2                	ld	ra,24(sp)
ffffffffc0205820:	6161                	addi	sp,sp,80
ffffffffc0205822:	8082                	ret

ffffffffc0205824 <strlen>:
 * The strlen() function returns the length of string @s.
 * */
size_t
strlen(const char *s) {
    size_t cnt = 0;
    while (*s ++ != '\0') {
ffffffffc0205824:	00054783          	lbu	a5,0(a0)
strlen(const char *s) {
ffffffffc0205828:	872a                	mv	a4,a0
    size_t cnt = 0;
ffffffffc020582a:	4501                	li	a0,0
    while (*s ++ != '\0') {
ffffffffc020582c:	cb81                	beqz	a5,ffffffffc020583c <strlen+0x18>
        cnt ++;
ffffffffc020582e:	0505                	addi	a0,a0,1
    while (*s ++ != '\0') {
ffffffffc0205830:	00a707b3          	add	a5,a4,a0
ffffffffc0205834:	0007c783          	lbu	a5,0(a5)
ffffffffc0205838:	fbfd                	bnez	a5,ffffffffc020582e <strlen+0xa>
ffffffffc020583a:	8082                	ret
    }
    return cnt;
}
ffffffffc020583c:	8082                	ret

ffffffffc020583e <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
ffffffffc020583e:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
ffffffffc0205840:	e589                	bnez	a1,ffffffffc020584a <strnlen+0xc>
ffffffffc0205842:	a811                	j	ffffffffc0205856 <strnlen+0x18>
        cnt ++;
ffffffffc0205844:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
ffffffffc0205846:	00f58863          	beq	a1,a5,ffffffffc0205856 <strnlen+0x18>
ffffffffc020584a:	00f50733          	add	a4,a0,a5
ffffffffc020584e:	00074703          	lbu	a4,0(a4)
ffffffffc0205852:	fb6d                	bnez	a4,ffffffffc0205844 <strnlen+0x6>
ffffffffc0205854:	85be                	mv	a1,a5
    }
    return cnt;
}
ffffffffc0205856:	852e                	mv	a0,a1
ffffffffc0205858:	8082                	ret

ffffffffc020585a <strcpy>:
char *
strcpy(char *dst, const char *src) {
#ifdef __HAVE_ARCH_STRCPY
    return __strcpy(dst, src);
#else
    char *p = dst;
ffffffffc020585a:	87aa                	mv	a5,a0
    while ((*p ++ = *src ++) != '\0')
ffffffffc020585c:	0005c703          	lbu	a4,0(a1)
ffffffffc0205860:	0785                	addi	a5,a5,1
ffffffffc0205862:	0585                	addi	a1,a1,1
ffffffffc0205864:	fee78fa3          	sb	a4,-1(a5)
ffffffffc0205868:	fb75                	bnez	a4,ffffffffc020585c <strcpy+0x2>
        /* nothing */;
    return dst;
#endif /* __HAVE_ARCH_STRCPY */
}
ffffffffc020586a:	8082                	ret

ffffffffc020586c <strcmp>:
int
strcmp(const char *s1, const char *s2) {
#ifdef __HAVE_ARCH_STRCMP
    return __strcmp(s1, s2);
#else
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc020586c:	00054783          	lbu	a5,0(a0)
        s1 ++, s2 ++;
    }
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0205870:	0005c703          	lbu	a4,0(a1)
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0205874:	cb89                	beqz	a5,ffffffffc0205886 <strcmp+0x1a>
        s1 ++, s2 ++;
ffffffffc0205876:	0505                	addi	a0,a0,1
ffffffffc0205878:	0585                	addi	a1,a1,1
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc020587a:	fee789e3          	beq	a5,a4,ffffffffc020586c <strcmp>
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc020587e:	0007851b          	sext.w	a0,a5
#endif /* __HAVE_ARCH_STRCMP */
}
ffffffffc0205882:	9d19                	subw	a0,a0,a4
ffffffffc0205884:	8082                	ret
ffffffffc0205886:	4501                	li	a0,0
ffffffffc0205888:	bfed                	j	ffffffffc0205882 <strcmp+0x16>

ffffffffc020588a <strncmp>:
 * the characters differ, until a terminating null-character is reached, or
 * until @n characters match in both strings, whichever happens first.
 * */
int
strncmp(const char *s1, const char *s2, size_t n) {
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc020588a:	c20d                	beqz	a2,ffffffffc02058ac <strncmp+0x22>
ffffffffc020588c:	962e                	add	a2,a2,a1
ffffffffc020588e:	a031                	j	ffffffffc020589a <strncmp+0x10>
        n --, s1 ++, s2 ++;
ffffffffc0205890:	0505                	addi	a0,a0,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0205892:	00e79a63          	bne	a5,a4,ffffffffc02058a6 <strncmp+0x1c>
ffffffffc0205896:	00b60b63          	beq	a2,a1,ffffffffc02058ac <strncmp+0x22>
ffffffffc020589a:	00054783          	lbu	a5,0(a0)
        n --, s1 ++, s2 ++;
ffffffffc020589e:	0585                	addi	a1,a1,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc02058a0:	fff5c703          	lbu	a4,-1(a1)
ffffffffc02058a4:	f7f5                	bnez	a5,ffffffffc0205890 <strncmp+0x6>
    }
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02058a6:	40e7853b          	subw	a0,a5,a4
}
ffffffffc02058aa:	8082                	ret
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02058ac:	4501                	li	a0,0
ffffffffc02058ae:	8082                	ret

ffffffffc02058b0 <strchr>:
 * The strchr() function returns a pointer to the first occurrence of
 * character in @s. If the value is not found, the function returns 'NULL'.
 * */
char *
strchr(const char *s, char c) {
    while (*s != '\0') {
ffffffffc02058b0:	00054783          	lbu	a5,0(a0)
ffffffffc02058b4:	c799                	beqz	a5,ffffffffc02058c2 <strchr+0x12>
        if (*s == c) {
ffffffffc02058b6:	00f58763          	beq	a1,a5,ffffffffc02058c4 <strchr+0x14>
    while (*s != '\0') {
ffffffffc02058ba:	00154783          	lbu	a5,1(a0)
            return (char *)s;
        }
        s ++;
ffffffffc02058be:	0505                	addi	a0,a0,1
    while (*s != '\0') {
ffffffffc02058c0:	fbfd                	bnez	a5,ffffffffc02058b6 <strchr+0x6>
    }
    return NULL;
ffffffffc02058c2:	4501                	li	a0,0
}
ffffffffc02058c4:	8082                	ret

ffffffffc02058c6 <memset>:
memset(void *s, char c, size_t n) {
#ifdef __HAVE_ARCH_MEMSET
    return __memset(s, c, n);
#else
    char *p = s;
    while (n -- > 0) {
ffffffffc02058c6:	ca01                	beqz	a2,ffffffffc02058d6 <memset+0x10>
ffffffffc02058c8:	962a                	add	a2,a2,a0
    char *p = s;
ffffffffc02058ca:	87aa                	mv	a5,a0
        *p ++ = c;
ffffffffc02058cc:	0785                	addi	a5,a5,1
ffffffffc02058ce:	feb78fa3          	sb	a1,-1(a5)
    while (n -- > 0) {
ffffffffc02058d2:	fec79de3          	bne	a5,a2,ffffffffc02058cc <memset+0x6>
    }
    return s;
#endif /* __HAVE_ARCH_MEMSET */
}
ffffffffc02058d6:	8082                	ret

ffffffffc02058d8 <memcpy>:
#ifdef __HAVE_ARCH_MEMCPY
    return __memcpy(dst, src, n);
#else
    const char *s = src;
    char *d = dst;
    while (n -- > 0) {
ffffffffc02058d8:	ca19                	beqz	a2,ffffffffc02058ee <memcpy+0x16>
ffffffffc02058da:	962e                	add	a2,a2,a1
    char *d = dst;
ffffffffc02058dc:	87aa                	mv	a5,a0
        *d ++ = *s ++;
ffffffffc02058de:	0005c703          	lbu	a4,0(a1)
ffffffffc02058e2:	0585                	addi	a1,a1,1
ffffffffc02058e4:	0785                	addi	a5,a5,1
ffffffffc02058e6:	fee78fa3          	sb	a4,-1(a5)
    while (n -- > 0) {
ffffffffc02058ea:	fec59ae3          	bne	a1,a2,ffffffffc02058de <memcpy+0x6>
    }
    return dst;
#endif /* __HAVE_ARCH_MEMCPY */
}
ffffffffc02058ee:	8082                	ret
