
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
ffffffffc020004a:	000c6517          	auipc	a0,0xc6
ffffffffc020004e:	4c650513          	addi	a0,a0,1222 # ffffffffc02c6510 <buf>
ffffffffc0200052:	000cb617          	auipc	a2,0xcb
ffffffffc0200056:	96a60613          	addi	a2,a2,-1686 # ffffffffc02ca9bc <end>
{
ffffffffc020005a:	1141                	addi	sp,sp,-16
    memset(edata, 0, end - edata);
ffffffffc020005c:	8e09                	sub	a2,a2,a0
ffffffffc020005e:	4581                	li	a1,0
{
ffffffffc0200060:	e406                	sd	ra,8(sp)
    memset(edata, 0, end - edata);
ffffffffc0200062:	39b050ef          	jal	ra,ffffffffc0205bfc <memset>
    dtb_init();
ffffffffc0200066:	558000ef          	jal	ra,ffffffffc02005be <dtb_init>
    cons_init(); // init the console
ffffffffc020006a:	4e2000ef          	jal	ra,ffffffffc020054c <cons_init>

    const char *message = "(THU.CST) os is loading ...";
    cprintf("%s\n\n", message);
ffffffffc020006e:	00006597          	auipc	a1,0x6
ffffffffc0200072:	bba58593          	addi	a1,a1,-1094 # ffffffffc0205c28 <etext+0x2>
ffffffffc0200076:	00006517          	auipc	a0,0x6
ffffffffc020007a:	bd250513          	addi	a0,a0,-1070 # ffffffffc0205c48 <etext+0x22>
ffffffffc020007e:	116000ef          	jal	ra,ffffffffc0200194 <cprintf>

    print_kerninfo();
ffffffffc0200082:	15a000ef          	jal	ra,ffffffffc02001dc <print_kerninfo>

    // grade_backtrace();

    pmm_init(); // init physical memory management
ffffffffc0200086:	1b5020ef          	jal	ra,ffffffffc0202a3a <pmm_init>

    pic_init(); // init interrupt controller
ffffffffc020008a:	0f1000ef          	jal	ra,ffffffffc020097a <pic_init>
    idt_init(); // init interrupt descriptor table
ffffffffc020008e:	0ef000ef          	jal	ra,ffffffffc020097c <idt_init>

    vmm_init();  // init virtual memory management
ffffffffc0200092:	287030ef          	jal	ra,ffffffffc0203b18 <vmm_init>
    proc_init(); // init process table
ffffffffc0200096:	68c040ef          	jal	ra,ffffffffc0204722 <proc_init>

    clock_init();  // init clock interrupt
ffffffffc020009a:	460000ef          	jal	ra,ffffffffc02004fa <clock_init>
    intr_enable(); // enable irq interrupt
ffffffffc020009e:	0d1000ef          	jal	ra,ffffffffc020096e <intr_enable>

    cpu_idle(); // run idle process
ffffffffc02000a2:	035040ef          	jal	ra,ffffffffc02048d6 <cpu_idle>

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
ffffffffc02000c0:	b9450513          	addi	a0,a0,-1132 # ffffffffc0205c50 <etext+0x2a>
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
ffffffffc02000d2:	000c6b97          	auipc	s7,0xc6
ffffffffc02000d6:	43eb8b93          	addi	s7,s7,1086 # ffffffffc02c6510 <buf>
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
ffffffffc020012e:	000c6517          	auipc	a0,0xc6
ffffffffc0200132:	3e250513          	addi	a0,a0,994 # ffffffffc02c6510 <buf>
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
ffffffffc0200188:	650050ef          	jal	ra,ffffffffc02057d8 <vprintfmt>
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
ffffffffc02001be:	61a050ef          	jal	ra,ffffffffc02057d8 <vprintfmt>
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
ffffffffc02001de:	00006517          	auipc	a0,0x6
ffffffffc02001e2:	a7a50513          	addi	a0,a0,-1414 # ffffffffc0205c58 <etext+0x32>
{
ffffffffc02001e6:	e406                	sd	ra,8(sp)
    cprintf("Special kernel symbols:\n");
ffffffffc02001e8:	fadff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  entry  0x%08x (virtual)\n", kern_init);
ffffffffc02001ec:	00000597          	auipc	a1,0x0
ffffffffc02001f0:	e5e58593          	addi	a1,a1,-418 # ffffffffc020004a <kern_init>
ffffffffc02001f4:	00006517          	auipc	a0,0x6
ffffffffc02001f8:	a8450513          	addi	a0,a0,-1404 # ffffffffc0205c78 <etext+0x52>
ffffffffc02001fc:	f99ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  etext  0x%08x (virtual)\n", etext);
ffffffffc0200200:	00006597          	auipc	a1,0x6
ffffffffc0200204:	a2658593          	addi	a1,a1,-1498 # ffffffffc0205c26 <etext>
ffffffffc0200208:	00006517          	auipc	a0,0x6
ffffffffc020020c:	a9050513          	addi	a0,a0,-1392 # ffffffffc0205c98 <etext+0x72>
ffffffffc0200210:	f85ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  edata  0x%08x (virtual)\n", edata);
ffffffffc0200214:	000c6597          	auipc	a1,0xc6
ffffffffc0200218:	2fc58593          	addi	a1,a1,764 # ffffffffc02c6510 <buf>
ffffffffc020021c:	00006517          	auipc	a0,0x6
ffffffffc0200220:	a9c50513          	addi	a0,a0,-1380 # ffffffffc0205cb8 <etext+0x92>
ffffffffc0200224:	f71ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  end    0x%08x (virtual)\n", end);
ffffffffc0200228:	000ca597          	auipc	a1,0xca
ffffffffc020022c:	79458593          	addi	a1,a1,1940 # ffffffffc02ca9bc <end>
ffffffffc0200230:	00006517          	auipc	a0,0x6
ffffffffc0200234:	aa850513          	addi	a0,a0,-1368 # ffffffffc0205cd8 <etext+0xb2>
ffffffffc0200238:	f5dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("Kernel executable memory footprint: %dKB\n",
            (end - kern_init + 1023) / 1024);
ffffffffc020023c:	000cb597          	auipc	a1,0xcb
ffffffffc0200240:	b7f58593          	addi	a1,a1,-1153 # ffffffffc02cadbb <end+0x3ff>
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
ffffffffc020025e:	00006517          	auipc	a0,0x6
ffffffffc0200262:	a9a50513          	addi	a0,a0,-1382 # ffffffffc0205cf8 <etext+0xd2>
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
ffffffffc020026c:	00006617          	auipc	a2,0x6
ffffffffc0200270:	abc60613          	addi	a2,a2,-1348 # ffffffffc0205d28 <etext+0x102>
ffffffffc0200274:	04f00593          	li	a1,79
ffffffffc0200278:	00006517          	auipc	a0,0x6
ffffffffc020027c:	ac850513          	addi	a0,a0,-1336 # ffffffffc0205d40 <etext+0x11a>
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
ffffffffc0200288:	00006617          	auipc	a2,0x6
ffffffffc020028c:	ad060613          	addi	a2,a2,-1328 # ffffffffc0205d58 <etext+0x132>
ffffffffc0200290:	00006597          	auipc	a1,0x6
ffffffffc0200294:	ae858593          	addi	a1,a1,-1304 # ffffffffc0205d78 <etext+0x152>
ffffffffc0200298:	00006517          	auipc	a0,0x6
ffffffffc020029c:	ae850513          	addi	a0,a0,-1304 # ffffffffc0205d80 <etext+0x15a>
{
ffffffffc02002a0:	e406                	sd	ra,8(sp)
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc02002a2:	ef3ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc02002a6:	00006617          	auipc	a2,0x6
ffffffffc02002aa:	aea60613          	addi	a2,a2,-1302 # ffffffffc0205d90 <etext+0x16a>
ffffffffc02002ae:	00006597          	auipc	a1,0x6
ffffffffc02002b2:	b0a58593          	addi	a1,a1,-1270 # ffffffffc0205db8 <etext+0x192>
ffffffffc02002b6:	00006517          	auipc	a0,0x6
ffffffffc02002ba:	aca50513          	addi	a0,a0,-1334 # ffffffffc0205d80 <etext+0x15a>
ffffffffc02002be:	ed7ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc02002c2:	00006617          	auipc	a2,0x6
ffffffffc02002c6:	b0660613          	addi	a2,a2,-1274 # ffffffffc0205dc8 <etext+0x1a2>
ffffffffc02002ca:	00006597          	auipc	a1,0x6
ffffffffc02002ce:	b1e58593          	addi	a1,a1,-1250 # ffffffffc0205de8 <etext+0x1c2>
ffffffffc02002d2:	00006517          	auipc	a0,0x6
ffffffffc02002d6:	aae50513          	addi	a0,a0,-1362 # ffffffffc0205d80 <etext+0x15a>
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
ffffffffc020030c:	00006517          	auipc	a0,0x6
ffffffffc0200310:	aec50513          	addi	a0,a0,-1300 # ffffffffc0205df8 <etext+0x1d2>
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
ffffffffc020032e:	00006517          	auipc	a0,0x6
ffffffffc0200332:	af250513          	addi	a0,a0,-1294 # ffffffffc0205e20 <etext+0x1fa>
ffffffffc0200336:	e5fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    if (tf != NULL)
ffffffffc020033a:	000b8563          	beqz	s7,ffffffffc0200344 <kmonitor+0x3e>
        print_trapframe(tf);
ffffffffc020033e:	855e                	mv	a0,s7
ffffffffc0200340:	025000ef          	jal	ra,ffffffffc0200b64 <print_trapframe>
ffffffffc0200344:	00006c17          	auipc	s8,0x6
ffffffffc0200348:	b4cc0c13          	addi	s8,s8,-1204 # ffffffffc0205e90 <commands>
        if ((buf = readline("K> ")) != NULL)
ffffffffc020034c:	00006917          	auipc	s2,0x6
ffffffffc0200350:	afc90913          	addi	s2,s2,-1284 # ffffffffc0205e48 <etext+0x222>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc0200354:	00006497          	auipc	s1,0x6
ffffffffc0200358:	afc48493          	addi	s1,s1,-1284 # ffffffffc0205e50 <etext+0x22a>
        if (argc == MAXARGS - 1)
ffffffffc020035c:	49bd                	li	s3,15
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc020035e:	00006b17          	auipc	s6,0x6
ffffffffc0200362:	afab0b13          	addi	s6,s6,-1286 # ffffffffc0205e58 <etext+0x232>
        argv[argc++] = buf;
ffffffffc0200366:	00006a17          	auipc	s4,0x6
ffffffffc020036a:	a12a0a13          	addi	s4,s4,-1518 # ffffffffc0205d78 <etext+0x152>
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
ffffffffc0200388:	00006d17          	auipc	s10,0x6
ffffffffc020038c:	b08d0d13          	addi	s10,s10,-1272 # ffffffffc0205e90 <commands>
        argv[argc++] = buf;
ffffffffc0200390:	8552                	mv	a0,s4
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc0200392:	4401                	li	s0,0
ffffffffc0200394:	0d61                	addi	s10,s10,24
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc0200396:	00d050ef          	jal	ra,ffffffffc0205ba2 <strcmp>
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
ffffffffc02003aa:	7f8050ef          	jal	ra,ffffffffc0205ba2 <strcmp>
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
ffffffffc02003e8:	7fe050ef          	jal	ra,ffffffffc0205be6 <strchr>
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
ffffffffc0200426:	7c0050ef          	jal	ra,ffffffffc0205be6 <strchr>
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
ffffffffc0200440:	00006517          	auipc	a0,0x6
ffffffffc0200444:	a3850513          	addi	a0,a0,-1480 # ffffffffc0205e78 <etext+0x252>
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
ffffffffc020044e:	000ca317          	auipc	t1,0xca
ffffffffc0200452:	4ea30313          	addi	t1,t1,1258 # ffffffffc02ca938 <is_panic>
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
ffffffffc020047c:	00006517          	auipc	a0,0x6
ffffffffc0200480:	a5c50513          	addi	a0,a0,-1444 # ffffffffc0205ed8 <commands+0x48>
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
ffffffffc0200496:	b8e50513          	addi	a0,a0,-1138 # ffffffffc0207020 <default_pmm_manager+0x5f0>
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
ffffffffc02004c6:	00006517          	auipc	a0,0x6
ffffffffc02004ca:	a3250513          	addi	a0,a0,-1486 # ffffffffc0205ef8 <commands+0x68>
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
ffffffffc02004ea:	b3a50513          	addi	a0,a0,-1222 # ffffffffc0207020 <default_pmm_manager+0x5f0>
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
ffffffffc02004fc:	6a078793          	addi	a5,a5,1696 # 186a0 <_binary_obj___user_cowreadonly_out_size+0xafb8>
ffffffffc0200500:	000ca717          	auipc	a4,0xca
ffffffffc0200504:	44f73423          	sd	a5,1096(a4) # ffffffffc02ca948 <timebase>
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
ffffffffc0200520:	00006517          	auipc	a0,0x6
ffffffffc0200524:	9f850513          	addi	a0,a0,-1544 # ffffffffc0205f18 <commands+0x88>
    ticks = 0;
ffffffffc0200528:	000ca797          	auipc	a5,0xca
ffffffffc020052c:	4007bc23          	sd	zero,1048(a5) # ffffffffc02ca940 <ticks>
    cprintf("++ setup timer interrupts\n");
ffffffffc0200530:	b195                	j	ffffffffc0200194 <cprintf>

ffffffffc0200532 <clock_set_next_event>:
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc0200532:	c0102573          	rdtime	a0
void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc0200536:	000ca797          	auipc	a5,0xca
ffffffffc020053a:	4127b783          	ld	a5,1042(a5) # ffffffffc02ca948 <timebase>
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
ffffffffc02005c0:	00006517          	auipc	a0,0x6
ffffffffc02005c4:	97850513          	addi	a0,a0,-1672 # ffffffffc0205f38 <commands+0xa8>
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
ffffffffc02005ee:	00006517          	auipc	a0,0x6
ffffffffc02005f2:	95a50513          	addi	a0,a0,-1702 # ffffffffc0205f48 <commands+0xb8>
ffffffffc02005f6:	b9fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("DTB Address: 0x%lx\n", boot_dtb);
ffffffffc02005fa:	0000b417          	auipc	s0,0xb
ffffffffc02005fe:	a0e40413          	addi	s0,s0,-1522 # ffffffffc020b008 <boot_dtb>
ffffffffc0200602:	600c                	ld	a1,0(s0)
ffffffffc0200604:	00006517          	auipc	a0,0x6
ffffffffc0200608:	95450513          	addi	a0,a0,-1708 # ffffffffc0205f58 <commands+0xc8>
ffffffffc020060c:	b89ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    
    if (boot_dtb == 0) {
ffffffffc0200610:	00043a03          	ld	s4,0(s0)
        cprintf("Error: DTB address is null\n");
ffffffffc0200614:	00006517          	auipc	a0,0x6
ffffffffc0200618:	95c50513          	addi	a0,a0,-1700 # ffffffffc0205f70 <commands+0xe0>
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
ffffffffc020065c:	eed78793          	addi	a5,a5,-275 # ffffffffd00dfeed <end+0xfe15531>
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
ffffffffc02006ce:	00006917          	auipc	s2,0x6
ffffffffc02006d2:	8f290913          	addi	s2,s2,-1806 # ffffffffc0205fc0 <commands+0x130>
ffffffffc02006d6:	49bd                	li	s3,15
        switch (token) {
ffffffffc02006d8:	4d91                	li	s11,4
ffffffffc02006da:	4d05                	li	s10,1
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc02006dc:	00006497          	auipc	s1,0x6
ffffffffc02006e0:	8dc48493          	addi	s1,s1,-1828 # ffffffffc0205fb8 <commands+0x128>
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
ffffffffc0200730:	00006517          	auipc	a0,0x6
ffffffffc0200734:	90850513          	addi	a0,a0,-1784 # ffffffffc0206038 <commands+0x1a8>
ffffffffc0200738:	a5dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    }
    cprintf("DTB init completed\n");
ffffffffc020073c:	00006517          	auipc	a0,0x6
ffffffffc0200740:	93450513          	addi	a0,a0,-1740 # ffffffffc0206070 <commands+0x1e0>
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
ffffffffc020077c:	00006517          	auipc	a0,0x6
ffffffffc0200780:	81450513          	addi	a0,a0,-2028 # ffffffffc0205f90 <commands+0x100>
}
ffffffffc0200784:	6109                	addi	sp,sp,128
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc0200786:	b439                	j	ffffffffc0200194 <cprintf>
                int name_len = strlen(name);
ffffffffc0200788:	8556                	mv	a0,s5
ffffffffc020078a:	3d0050ef          	jal	ra,ffffffffc0205b5a <strlen>
ffffffffc020078e:	8a2a                	mv	s4,a0
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200790:	4619                	li	a2,6
ffffffffc0200792:	85a6                	mv	a1,s1
ffffffffc0200794:	8556                	mv	a0,s5
                int name_len = strlen(name);
ffffffffc0200796:	2a01                	sext.w	s4,s4
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200798:	428050ef          	jal	ra,ffffffffc0205bc0 <strncmp>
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
ffffffffc020082e:	374050ef          	jal	ra,ffffffffc0205ba2 <strcmp>
ffffffffc0200832:	66a2                	ld	a3,8(sp)
ffffffffc0200834:	f94d                	bnez	a0,ffffffffc02007e6 <dtb_init+0x228>
ffffffffc0200836:	fb59f8e3          	bgeu	s3,s5,ffffffffc02007e6 <dtb_init+0x228>
                    *mem_base = fdt64_to_cpu(reg_data[0]);
ffffffffc020083a:	00ca3783          	ld	a5,12(s4)
                    *mem_size = fdt64_to_cpu(reg_data[1]);
ffffffffc020083e:	014a3703          	ld	a4,20(s4)
        cprintf("Physical Memory from DTB:\n");
ffffffffc0200842:	00005517          	auipc	a0,0x5
ffffffffc0200846:	78650513          	addi	a0,a0,1926 # ffffffffc0205fc8 <commands+0x138>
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
ffffffffc0200914:	6d850513          	addi	a0,a0,1752 # ffffffffc0205fe8 <commands+0x158>
ffffffffc0200918:	87dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  Size: 0x%016lx (%ld MB)\n", mem_size, mem_size / (1024 * 1024));
ffffffffc020091c:	014b5613          	srli	a2,s6,0x14
ffffffffc0200920:	85da                	mv	a1,s6
ffffffffc0200922:	00005517          	auipc	a0,0x5
ffffffffc0200926:	6de50513          	addi	a0,a0,1758 # ffffffffc0206000 <commands+0x170>
ffffffffc020092a:	86bff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
ffffffffc020092e:	008b05b3          	add	a1,s6,s0
ffffffffc0200932:	15fd                	addi	a1,a1,-1
ffffffffc0200934:	00005517          	auipc	a0,0x5
ffffffffc0200938:	6ec50513          	addi	a0,a0,1772 # ffffffffc0206020 <commands+0x190>
ffffffffc020093c:	859ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("DTB init completed\n");
ffffffffc0200940:	00005517          	auipc	a0,0x5
ffffffffc0200944:	73050513          	addi	a0,a0,1840 # ffffffffc0206070 <commands+0x1e0>
        memory_base = mem_base;
ffffffffc0200948:	000ca797          	auipc	a5,0xca
ffffffffc020094c:	0087b423          	sd	s0,8(a5) # ffffffffc02ca950 <memory_base>
        memory_size = mem_size;
ffffffffc0200950:	000ca797          	auipc	a5,0xca
ffffffffc0200954:	0167b423          	sd	s6,8(a5) # ffffffffc02ca958 <memory_size>
    cprintf("DTB init completed\n");
ffffffffc0200958:	b3f5                	j	ffffffffc0200744 <dtb_init+0x186>

ffffffffc020095a <get_memory_base>:

uint64_t get_memory_base(void) {
    return memory_base;
}
ffffffffc020095a:	000ca517          	auipc	a0,0xca
ffffffffc020095e:	ff653503          	ld	a0,-10(a0) # ffffffffc02ca950 <memory_base>
ffffffffc0200962:	8082                	ret

ffffffffc0200964 <get_memory_size>:

uint64_t get_memory_size(void) {
    return memory_size;
}
ffffffffc0200964:	000ca517          	auipc	a0,0xca
ffffffffc0200968:	ff453503          	ld	a0,-12(a0) # ffffffffc02ca958 <memory_size>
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
ffffffffc0200984:	50478793          	addi	a5,a5,1284 # ffffffffc0200e84 <__alltraps>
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
ffffffffc02009a2:	6ea50513          	addi	a0,a0,1770 # ffffffffc0206088 <commands+0x1f8>
{
ffffffffc02009a6:	e406                	sd	ra,8(sp)
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc02009a8:	fecff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  ra       0x%08x\n", gpr->ra);
ffffffffc02009ac:	640c                	ld	a1,8(s0)
ffffffffc02009ae:	00005517          	auipc	a0,0x5
ffffffffc02009b2:	6f250513          	addi	a0,a0,1778 # ffffffffc02060a0 <commands+0x210>
ffffffffc02009b6:	fdeff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  sp       0x%08x\n", gpr->sp);
ffffffffc02009ba:	680c                	ld	a1,16(s0)
ffffffffc02009bc:	00005517          	auipc	a0,0x5
ffffffffc02009c0:	6fc50513          	addi	a0,a0,1788 # ffffffffc02060b8 <commands+0x228>
ffffffffc02009c4:	fd0ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  gp       0x%08x\n", gpr->gp);
ffffffffc02009c8:	6c0c                	ld	a1,24(s0)
ffffffffc02009ca:	00005517          	auipc	a0,0x5
ffffffffc02009ce:	70650513          	addi	a0,a0,1798 # ffffffffc02060d0 <commands+0x240>
ffffffffc02009d2:	fc2ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  tp       0x%08x\n", gpr->tp);
ffffffffc02009d6:	700c                	ld	a1,32(s0)
ffffffffc02009d8:	00005517          	auipc	a0,0x5
ffffffffc02009dc:	71050513          	addi	a0,a0,1808 # ffffffffc02060e8 <commands+0x258>
ffffffffc02009e0:	fb4ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t0       0x%08x\n", gpr->t0);
ffffffffc02009e4:	740c                	ld	a1,40(s0)
ffffffffc02009e6:	00005517          	auipc	a0,0x5
ffffffffc02009ea:	71a50513          	addi	a0,a0,1818 # ffffffffc0206100 <commands+0x270>
ffffffffc02009ee:	fa6ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t1       0x%08x\n", gpr->t1);
ffffffffc02009f2:	780c                	ld	a1,48(s0)
ffffffffc02009f4:	00005517          	auipc	a0,0x5
ffffffffc02009f8:	72450513          	addi	a0,a0,1828 # ffffffffc0206118 <commands+0x288>
ffffffffc02009fc:	f98ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t2       0x%08x\n", gpr->t2);
ffffffffc0200a00:	7c0c                	ld	a1,56(s0)
ffffffffc0200a02:	00005517          	auipc	a0,0x5
ffffffffc0200a06:	72e50513          	addi	a0,a0,1838 # ffffffffc0206130 <commands+0x2a0>
ffffffffc0200a0a:	f8aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s0       0x%08x\n", gpr->s0);
ffffffffc0200a0e:	602c                	ld	a1,64(s0)
ffffffffc0200a10:	00005517          	auipc	a0,0x5
ffffffffc0200a14:	73850513          	addi	a0,a0,1848 # ffffffffc0206148 <commands+0x2b8>
ffffffffc0200a18:	f7cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s1       0x%08x\n", gpr->s1);
ffffffffc0200a1c:	642c                	ld	a1,72(s0)
ffffffffc0200a1e:	00005517          	auipc	a0,0x5
ffffffffc0200a22:	74250513          	addi	a0,a0,1858 # ffffffffc0206160 <commands+0x2d0>
ffffffffc0200a26:	f6eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a0       0x%08x\n", gpr->a0);
ffffffffc0200a2a:	682c                	ld	a1,80(s0)
ffffffffc0200a2c:	00005517          	auipc	a0,0x5
ffffffffc0200a30:	74c50513          	addi	a0,a0,1868 # ffffffffc0206178 <commands+0x2e8>
ffffffffc0200a34:	f60ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a1       0x%08x\n", gpr->a1);
ffffffffc0200a38:	6c2c                	ld	a1,88(s0)
ffffffffc0200a3a:	00005517          	auipc	a0,0x5
ffffffffc0200a3e:	75650513          	addi	a0,a0,1878 # ffffffffc0206190 <commands+0x300>
ffffffffc0200a42:	f52ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a2       0x%08x\n", gpr->a2);
ffffffffc0200a46:	702c                	ld	a1,96(s0)
ffffffffc0200a48:	00005517          	auipc	a0,0x5
ffffffffc0200a4c:	76050513          	addi	a0,a0,1888 # ffffffffc02061a8 <commands+0x318>
ffffffffc0200a50:	f44ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a3       0x%08x\n", gpr->a3);
ffffffffc0200a54:	742c                	ld	a1,104(s0)
ffffffffc0200a56:	00005517          	auipc	a0,0x5
ffffffffc0200a5a:	76a50513          	addi	a0,a0,1898 # ffffffffc02061c0 <commands+0x330>
ffffffffc0200a5e:	f36ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a4       0x%08x\n", gpr->a4);
ffffffffc0200a62:	782c                	ld	a1,112(s0)
ffffffffc0200a64:	00005517          	auipc	a0,0x5
ffffffffc0200a68:	77450513          	addi	a0,a0,1908 # ffffffffc02061d8 <commands+0x348>
ffffffffc0200a6c:	f28ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a5       0x%08x\n", gpr->a5);
ffffffffc0200a70:	7c2c                	ld	a1,120(s0)
ffffffffc0200a72:	00005517          	auipc	a0,0x5
ffffffffc0200a76:	77e50513          	addi	a0,a0,1918 # ffffffffc02061f0 <commands+0x360>
ffffffffc0200a7a:	f1aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a6       0x%08x\n", gpr->a6);
ffffffffc0200a7e:	604c                	ld	a1,128(s0)
ffffffffc0200a80:	00005517          	auipc	a0,0x5
ffffffffc0200a84:	78850513          	addi	a0,a0,1928 # ffffffffc0206208 <commands+0x378>
ffffffffc0200a88:	f0cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a7       0x%08x\n", gpr->a7);
ffffffffc0200a8c:	644c                	ld	a1,136(s0)
ffffffffc0200a8e:	00005517          	auipc	a0,0x5
ffffffffc0200a92:	79250513          	addi	a0,a0,1938 # ffffffffc0206220 <commands+0x390>
ffffffffc0200a96:	efeff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s2       0x%08x\n", gpr->s2);
ffffffffc0200a9a:	684c                	ld	a1,144(s0)
ffffffffc0200a9c:	00005517          	auipc	a0,0x5
ffffffffc0200aa0:	79c50513          	addi	a0,a0,1948 # ffffffffc0206238 <commands+0x3a8>
ffffffffc0200aa4:	ef0ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s3       0x%08x\n", gpr->s3);
ffffffffc0200aa8:	6c4c                	ld	a1,152(s0)
ffffffffc0200aaa:	00005517          	auipc	a0,0x5
ffffffffc0200aae:	7a650513          	addi	a0,a0,1958 # ffffffffc0206250 <commands+0x3c0>
ffffffffc0200ab2:	ee2ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s4       0x%08x\n", gpr->s4);
ffffffffc0200ab6:	704c                	ld	a1,160(s0)
ffffffffc0200ab8:	00005517          	auipc	a0,0x5
ffffffffc0200abc:	7b050513          	addi	a0,a0,1968 # ffffffffc0206268 <commands+0x3d8>
ffffffffc0200ac0:	ed4ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s5       0x%08x\n", gpr->s5);
ffffffffc0200ac4:	744c                	ld	a1,168(s0)
ffffffffc0200ac6:	00005517          	auipc	a0,0x5
ffffffffc0200aca:	7ba50513          	addi	a0,a0,1978 # ffffffffc0206280 <commands+0x3f0>
ffffffffc0200ace:	ec6ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s6       0x%08x\n", gpr->s6);
ffffffffc0200ad2:	784c                	ld	a1,176(s0)
ffffffffc0200ad4:	00005517          	auipc	a0,0x5
ffffffffc0200ad8:	7c450513          	addi	a0,a0,1988 # ffffffffc0206298 <commands+0x408>
ffffffffc0200adc:	eb8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s7       0x%08x\n", gpr->s7);
ffffffffc0200ae0:	7c4c                	ld	a1,184(s0)
ffffffffc0200ae2:	00005517          	auipc	a0,0x5
ffffffffc0200ae6:	7ce50513          	addi	a0,a0,1998 # ffffffffc02062b0 <commands+0x420>
ffffffffc0200aea:	eaaff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s8       0x%08x\n", gpr->s8);
ffffffffc0200aee:	606c                	ld	a1,192(s0)
ffffffffc0200af0:	00005517          	auipc	a0,0x5
ffffffffc0200af4:	7d850513          	addi	a0,a0,2008 # ffffffffc02062c8 <commands+0x438>
ffffffffc0200af8:	e9cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s9       0x%08x\n", gpr->s9);
ffffffffc0200afc:	646c                	ld	a1,200(s0)
ffffffffc0200afe:	00005517          	auipc	a0,0x5
ffffffffc0200b02:	7e250513          	addi	a0,a0,2018 # ffffffffc02062e0 <commands+0x450>
ffffffffc0200b06:	e8eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s10      0x%08x\n", gpr->s10);
ffffffffc0200b0a:	686c                	ld	a1,208(s0)
ffffffffc0200b0c:	00005517          	auipc	a0,0x5
ffffffffc0200b10:	7ec50513          	addi	a0,a0,2028 # ffffffffc02062f8 <commands+0x468>
ffffffffc0200b14:	e80ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s11      0x%08x\n", gpr->s11);
ffffffffc0200b18:	6c6c                	ld	a1,216(s0)
ffffffffc0200b1a:	00005517          	auipc	a0,0x5
ffffffffc0200b1e:	7f650513          	addi	a0,a0,2038 # ffffffffc0206310 <commands+0x480>
ffffffffc0200b22:	e72ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t3       0x%08x\n", gpr->t3);
ffffffffc0200b26:	706c                	ld	a1,224(s0)
ffffffffc0200b28:	00006517          	auipc	a0,0x6
ffffffffc0200b2c:	80050513          	addi	a0,a0,-2048 # ffffffffc0206328 <commands+0x498>
ffffffffc0200b30:	e64ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t4       0x%08x\n", gpr->t4);
ffffffffc0200b34:	746c                	ld	a1,232(s0)
ffffffffc0200b36:	00006517          	auipc	a0,0x6
ffffffffc0200b3a:	80a50513          	addi	a0,a0,-2038 # ffffffffc0206340 <commands+0x4b0>
ffffffffc0200b3e:	e56ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t5       0x%08x\n", gpr->t5);
ffffffffc0200b42:	786c                	ld	a1,240(s0)
ffffffffc0200b44:	00006517          	auipc	a0,0x6
ffffffffc0200b48:	81450513          	addi	a0,a0,-2028 # ffffffffc0206358 <commands+0x4c8>
ffffffffc0200b4c:	e48ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b50:	7c6c                	ld	a1,248(s0)
}
ffffffffc0200b52:	6402                	ld	s0,0(sp)
ffffffffc0200b54:	60a2                	ld	ra,8(sp)
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b56:	00006517          	auipc	a0,0x6
ffffffffc0200b5a:	81a50513          	addi	a0,a0,-2022 # ffffffffc0206370 <commands+0x4e0>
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
ffffffffc0200b6c:	00006517          	auipc	a0,0x6
ffffffffc0200b70:	81c50513          	addi	a0,a0,-2020 # ffffffffc0206388 <commands+0x4f8>
{
ffffffffc0200b74:	e406                	sd	ra,8(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b76:	e1eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    print_regs(&tf->gpr);
ffffffffc0200b7a:	8522                	mv	a0,s0
ffffffffc0200b7c:	e1bff0ef          	jal	ra,ffffffffc0200996 <print_regs>
    cprintf("  status   0x%08x\n", tf->status);
ffffffffc0200b80:	10043583          	ld	a1,256(s0)
ffffffffc0200b84:	00006517          	auipc	a0,0x6
ffffffffc0200b88:	81c50513          	addi	a0,a0,-2020 # ffffffffc02063a0 <commands+0x510>
ffffffffc0200b8c:	e08ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  epc      0x%08x\n", tf->epc);
ffffffffc0200b90:	10843583          	ld	a1,264(s0)
ffffffffc0200b94:	00006517          	auipc	a0,0x6
ffffffffc0200b98:	82450513          	addi	a0,a0,-2012 # ffffffffc02063b8 <commands+0x528>
ffffffffc0200b9c:	df8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  tval 0x%08x\n", tf->tval);
ffffffffc0200ba0:	11043583          	ld	a1,272(s0)
ffffffffc0200ba4:	00006517          	auipc	a0,0x6
ffffffffc0200ba8:	82c50513          	addi	a0,a0,-2004 # ffffffffc02063d0 <commands+0x540>
ffffffffc0200bac:	de8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bb0:	11843583          	ld	a1,280(s0)
}
ffffffffc0200bb4:	6402                	ld	s0,0(sp)
ffffffffc0200bb6:	60a2                	ld	ra,8(sp)
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bb8:	00006517          	auipc	a0,0x6
ffffffffc0200bbc:	82850513          	addi	a0,a0,-2008 # ffffffffc02063e0 <commands+0x550>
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
ffffffffc0200bdc:	00006717          	auipc	a4,0x6
ffffffffc0200be0:	9a470713          	addi	a4,a4,-1628 # ffffffffc0206580 <commands+0x6f0>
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
ffffffffc0200bee:	00006517          	auipc	a0,0x6
ffffffffc0200bf2:	93250513          	addi	a0,a0,-1742 # ffffffffc0206520 <commands+0x690>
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
ffffffffc0200c00:	00006517          	auipc	a0,0x6
ffffffffc0200c04:	94050513          	addi	a0,a0,-1728 # ffffffffc0206540 <commands+0x6b0>
ffffffffc0200c08:	b7fd                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("User software interrupt\n");
ffffffffc0200c0a:	00005517          	auipc	a0,0x5
ffffffffc0200c0e:	7ee50513          	addi	a0,a0,2030 # ffffffffc02063f8 <commands+0x568>
ffffffffc0200c12:	b7d5                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("Supervisor software interrupt\n");
ffffffffc0200c14:	00006517          	auipc	a0,0x6
ffffffffc0200c18:	80450513          	addi	a0,a0,-2044 # ffffffffc0206418 <commands+0x588>
ffffffffc0200c1c:	bfe9                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("Hypervisor software interrupt\n");
ffffffffc0200c1e:	00006517          	auipc	a0,0x6
ffffffffc0200c22:	81a50513          	addi	a0,a0,-2022 # ffffffffc0206438 <commands+0x5a8>
ffffffffc0200c26:	bfc1                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("Machine software interrupt\n");
ffffffffc0200c28:	00006517          	auipc	a0,0x6
ffffffffc0200c2c:	83050513          	addi	a0,a0,-2000 # ffffffffc0206458 <commands+0x5c8>
ffffffffc0200c30:	b7d9                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("User timer interrupt\n");
ffffffffc0200c32:	00006517          	auipc	a0,0x6
ffffffffc0200c36:	84650513          	addi	a0,a0,-1978 # ffffffffc0206478 <commands+0x5e8>
ffffffffc0200c3a:	bf75                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        clock_set_next_event();
ffffffffc0200c3c:	8f7ff0ef          	jal	ra,ffffffffc0200532 <clock_set_next_event>
        ticks++;
ffffffffc0200c40:	000ca797          	auipc	a5,0xca
ffffffffc0200c44:	d0078793          	addi	a5,a5,-768 # ffffffffc02ca940 <ticks>
ffffffffc0200c48:	6398                	ld	a4,0(a5)
        if (current != NULL && !trap_in_kernel(tf)) {
ffffffffc0200c4a:	000ca697          	auipc	a3,0xca
ffffffffc0200c4e:	d566b683          	ld	a3,-682(a3) # ffffffffc02ca9a0 <current>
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
ffffffffc0200c76:	00006517          	auipc	a0,0x6
ffffffffc0200c7a:	82a50513          	addi	a0,a0,-2006 # ffffffffc02064a0 <commands+0x610>
ffffffffc0200c7e:	bfa5                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("User external interrupt\n");
ffffffffc0200c80:	00006517          	auipc	a0,0x6
ffffffffc0200c84:	86050513          	addi	a0,a0,-1952 # ffffffffc02064e0 <commands+0x650>
ffffffffc0200c88:	b7bd                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("Supervisor external interrupt\n");
ffffffffc0200c8a:	00006517          	auipc	a0,0x6
ffffffffc0200c8e:	87650513          	addi	a0,a0,-1930 # ffffffffc0206500 <commands+0x670>
ffffffffc0200c92:	b795                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("Machine timer interrupt\n");
ffffffffc0200c94:	00006517          	auipc	a0,0x6
ffffffffc0200c98:	82c50513          	addi	a0,a0,-2004 # ffffffffc02064c0 <commands+0x630>
ffffffffc0200c9c:	bfa9                	j	ffffffffc0200bf6 <interrupt_handler+0x30>
        cprintf("Unknown interrupt: cause %d\n", (int)cause);
ffffffffc0200c9e:	2581                	sext.w	a1,a1
ffffffffc0200ca0:	00006517          	auipc	a0,0x6
ffffffffc0200ca4:	8c050513          	addi	a0,a0,-1856 # ffffffffc0206560 <commands+0x6d0>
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
ffffffffc0200cc4:	7d050513          	addi	a0,a0,2000 # ffffffffc0206490 <commands+0x600>
ffffffffc0200cc8:	cccff0ef          	jal	ra,ffffffffc0200194 <cprintf>
            if (++tick_messages == SHUTDOWN_AFTER) {
ffffffffc0200ccc:	000ca717          	auipc	a4,0xca
ffffffffc0200cd0:	c9470713          	addi	a4,a4,-876 # ffffffffc02ca960 <tick_messages.0>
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
ffffffffc0200d02:	00006697          	auipc	a3,0x6
ffffffffc0200d06:	92e68693          	addi	a3,a3,-1746 # ffffffffc0206630 <commands+0x7a0>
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
ffffffffc0200d1e:	c3e1                	beqz	a5,ffffffffc0200dde <exception_handler+0xf0>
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
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200d2c:	10053783          	ld	a5,256(a0)
ffffffffc0200d30:	1007f793          	andi	a5,a5,256
        if (!trap_in_kernel(tf) && current != NULL && current->mm != NULL) {
ffffffffc0200d34:	e78d                	bnez	a5,ffffffffc0200d5e <exception_handler+0x70>
ffffffffc0200d36:	000ca797          	auipc	a5,0xca
ffffffffc0200d3a:	c6a7b783          	ld	a5,-918(a5) # ffffffffc02ca9a0 <current>
ffffffffc0200d3e:	c385                	beqz	a5,ffffffffc0200d5e <exception_handler+0x70>
ffffffffc0200d40:	7788                	ld	a0,40(a5)
ffffffffc0200d42:	cd11                	beqz	a0,ffffffffc0200d5e <exception_handler+0x70>
            if (tf->cause == CAUSE_STORE_PAGE_FAULT) {
ffffffffc0200d44:	47bd                	li	a5,15
ffffffffc0200d46:	00f49963          	bne	s1,a5,ffffffffc0200d58 <exception_handler+0x6a>
                int ret = cow_resolve(current->mm, tf->tval);
ffffffffc0200d4a:	11043583          	ld	a1,272(s0)
ffffffffc0200d4e:	182030ef          	jal	ra,ffffffffc0203ed0 <cow_resolve>
                if (ret == 0) {
ffffffffc0200d52:	c149                	beqz	a0,ffffffffc0200dd4 <exception_handler+0xe6>
                do_exit(ret);
ffffffffc0200d54:	491030ef          	jal	ra,ffffffffc02049e4 <do_exit>
            do_exit(-E_FAULT);
ffffffffc0200d58:	5569                	li	a0,-6
ffffffffc0200d5a:	48b030ef          	jal	ra,ffffffffc02049e4 <do_exit>
        panic("unexpected kernel page fault at %p", (void *)tf->tval);
ffffffffc0200d5e:	11043683          	ld	a3,272(s0)
ffffffffc0200d62:	00006617          	auipc	a2,0x6
ffffffffc0200d66:	84e60613          	addi	a2,a2,-1970 # ffffffffc02065b0 <commands+0x720>
ffffffffc0200d6a:	0c400593          	li	a1,196
ffffffffc0200d6e:	00006517          	auipc	a0,0x6
ffffffffc0200d72:	86a50513          	addi	a0,a0,-1942 # ffffffffc02065d8 <commands+0x748>
ffffffffc0200d76:	ed8ff0ef          	jal	ra,ffffffffc020044e <__panic>
        cprintf("Breakpoint at 0x%016lx\n", tf->epc);
ffffffffc0200d7a:	10853583          	ld	a1,264(a0)
ffffffffc0200d7e:	00006517          	auipc	a0,0x6
ffffffffc0200d82:	89a50513          	addi	a0,a0,-1894 # ffffffffc0206618 <commands+0x788>
ffffffffc0200d86:	c0eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        tf->epc += trapped_instruction_length(tf->epc);
ffffffffc0200d8a:	10843783          	ld	a5,264(s0)
    return (*(const uint16_t *)epc & 0x3) == 0x3 ? 4 : 2;
ffffffffc0200d8e:	460d                	li	a2,3
ffffffffc0200d90:	4691                	li	a3,4
ffffffffc0200d92:	0007d703          	lhu	a4,0(a5)
ffffffffc0200d96:	8b0d                	andi	a4,a4,3
ffffffffc0200d98:	00c70363          	beq	a4,a2,ffffffffc0200d9e <exception_handler+0xb0>
ffffffffc0200d9c:	4689                	li	a3,2
        tf->epc += trapped_instruction_length(tf->epc);
ffffffffc0200d9e:	97b6                	add	a5,a5,a3
}
ffffffffc0200da0:	60e2                	ld	ra,24(sp)
        tf->epc += trapped_instruction_length(tf->epc);
ffffffffc0200da2:	10f43423          	sd	a5,264(s0)
}
ffffffffc0200da6:	6442                	ld	s0,16(sp)
ffffffffc0200da8:	64a2                	ld	s1,8(sp)
ffffffffc0200daa:	6105                	addi	sp,sp,32
ffffffffc0200dac:	8082                	ret
        cprintf("Illegal instruction at 0x%016lx\n", tf->epc);
ffffffffc0200dae:	10853583          	ld	a1,264(a0)
ffffffffc0200db2:	00006517          	auipc	a0,0x6
ffffffffc0200db6:	83e50513          	addi	a0,a0,-1986 # ffffffffc02065f0 <commands+0x760>
ffffffffc0200dba:	bdaff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        tf->epc += trapped_instruction_length(tf->epc);
ffffffffc0200dbe:	10843783          	ld	a5,264(s0)
    return (*(const uint16_t *)epc & 0x3) == 0x3 ? 4 : 2;
ffffffffc0200dc2:	468d                	li	a3,3
ffffffffc0200dc4:	0007d703          	lhu	a4,0(a5)
ffffffffc0200dc8:	8b0d                	andi	a4,a4,3
ffffffffc0200dca:	02d70563          	beq	a4,a3,ffffffffc0200df4 <exception_handler+0x106>
        tf->epc += trapped_instruction_length(tf->epc);
ffffffffc0200dce:	97a6                	add	a5,a5,s1
ffffffffc0200dd0:	10f43423          	sd	a5,264(s0)
}
ffffffffc0200dd4:	60e2                	ld	ra,24(sp)
ffffffffc0200dd6:	6442                	ld	s0,16(sp)
ffffffffc0200dd8:	64a2                	ld	s1,8(sp)
ffffffffc0200dda:	6105                	addi	sp,sp,32
ffffffffc0200ddc:	8082                	ret
        tf->epc += 4;
ffffffffc0200dde:	10853783          	ld	a5,264(a0)
}
ffffffffc0200de2:	6442                	ld	s0,16(sp)
ffffffffc0200de4:	60e2                	ld	ra,24(sp)
ffffffffc0200de6:	64a2                	ld	s1,8(sp)
        tf->epc += 4;
ffffffffc0200de8:	0791                	addi	a5,a5,4
ffffffffc0200dea:	10f53423          	sd	a5,264(a0)
}
ffffffffc0200dee:	6105                	addi	sp,sp,32
        syscall();
ffffffffc0200df0:	0f70406f          	j	ffffffffc02056e6 <syscall>
    return (*(const uint16_t *)epc & 0x3) == 0x3 ? 4 : 2;
ffffffffc0200df4:	4491                	li	s1,4
ffffffffc0200df6:	bfe1                	j	ffffffffc0200dce <exception_handler+0xe0>

ffffffffc0200df8 <trap>:
 * trap - handles or dispatches an exception/interrupt. if and when trap() returns,
 * the code in kern/trap/trapentry.S restores the old CPU state saved in the
 * trapframe and then uses the iret instruction to return from the exception.
 * */
void trap(struct trapframe *tf)
{
ffffffffc0200df8:	1101                	addi	sp,sp,-32
ffffffffc0200dfa:	e822                	sd	s0,16(sp)
    // dispatch based on what type of trap occurred
    //    cputs("some trap");
    if (current == NULL)
ffffffffc0200dfc:	000ca417          	auipc	s0,0xca
ffffffffc0200e00:	ba440413          	addi	s0,s0,-1116 # ffffffffc02ca9a0 <current>
ffffffffc0200e04:	6018                	ld	a4,0(s0)
{
ffffffffc0200e06:	ec06                	sd	ra,24(sp)
ffffffffc0200e08:	e426                	sd	s1,8(sp)
ffffffffc0200e0a:	e04a                	sd	s2,0(sp)
    if ((intptr_t)tf->cause < 0)
ffffffffc0200e0c:	11853683          	ld	a3,280(a0)
    if (current == NULL)
ffffffffc0200e10:	cf1d                	beqz	a4,ffffffffc0200e4e <trap+0x56>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200e12:	10053483          	ld	s1,256(a0)
    {
        trap_dispatch(tf);
    }
    else
    {
        struct trapframe *otf = current->tf;
ffffffffc0200e16:	0a073903          	ld	s2,160(a4)
        current->tf = tf;
ffffffffc0200e1a:	f348                	sd	a0,160(a4)
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200e1c:	1004f493          	andi	s1,s1,256
    if ((intptr_t)tf->cause < 0)
ffffffffc0200e20:	0206c463          	bltz	a3,ffffffffc0200e48 <trap+0x50>
        exception_handler(tf);
ffffffffc0200e24:	ecbff0ef          	jal	ra,ffffffffc0200cee <exception_handler>

        bool in_kernel = trap_in_kernel(tf);

        trap_dispatch(tf);

        current->tf = otf;
ffffffffc0200e28:	601c                	ld	a5,0(s0)
ffffffffc0200e2a:	0b27b023          	sd	s2,160(a5)
        if (!in_kernel)
ffffffffc0200e2e:	e499                	bnez	s1,ffffffffc0200e3c <trap+0x44>
        {
            if (current->flags & PF_EXITING)
ffffffffc0200e30:	0b07a703          	lw	a4,176(a5)
ffffffffc0200e34:	8b05                	andi	a4,a4,1
ffffffffc0200e36:	e329                	bnez	a4,ffffffffc0200e78 <trap+0x80>
            {
                do_exit(-E_KILLED);
            }
            if (current->need_resched)
ffffffffc0200e38:	6f9c                	ld	a5,24(a5)
ffffffffc0200e3a:	eb85                	bnez	a5,ffffffffc0200e6a <trap+0x72>
            {
                schedule();
            }
        }
    }
}
ffffffffc0200e3c:	60e2                	ld	ra,24(sp)
ffffffffc0200e3e:	6442                	ld	s0,16(sp)
ffffffffc0200e40:	64a2                	ld	s1,8(sp)
ffffffffc0200e42:	6902                	ld	s2,0(sp)
ffffffffc0200e44:	6105                	addi	sp,sp,32
ffffffffc0200e46:	8082                	ret
        interrupt_handler(tf);
ffffffffc0200e48:	d7fff0ef          	jal	ra,ffffffffc0200bc6 <interrupt_handler>
ffffffffc0200e4c:	bff1                	j	ffffffffc0200e28 <trap+0x30>
    if ((intptr_t)tf->cause < 0)
ffffffffc0200e4e:	0006c863          	bltz	a3,ffffffffc0200e5e <trap+0x66>
}
ffffffffc0200e52:	6442                	ld	s0,16(sp)
ffffffffc0200e54:	60e2                	ld	ra,24(sp)
ffffffffc0200e56:	64a2                	ld	s1,8(sp)
ffffffffc0200e58:	6902                	ld	s2,0(sp)
ffffffffc0200e5a:	6105                	addi	sp,sp,32
        exception_handler(tf);
ffffffffc0200e5c:	bd49                	j	ffffffffc0200cee <exception_handler>
}
ffffffffc0200e5e:	6442                	ld	s0,16(sp)
ffffffffc0200e60:	60e2                	ld	ra,24(sp)
ffffffffc0200e62:	64a2                	ld	s1,8(sp)
ffffffffc0200e64:	6902                	ld	s2,0(sp)
ffffffffc0200e66:	6105                	addi	sp,sp,32
        interrupt_handler(tf);
ffffffffc0200e68:	bbb9                	j	ffffffffc0200bc6 <interrupt_handler>
}
ffffffffc0200e6a:	6442                	ld	s0,16(sp)
ffffffffc0200e6c:	60e2                	ld	ra,24(sp)
ffffffffc0200e6e:	64a2                	ld	s1,8(sp)
ffffffffc0200e70:	6902                	ld	s2,0(sp)
ffffffffc0200e72:	6105                	addi	sp,sp,32
                schedule();
ffffffffc0200e74:	6d20406f          	j	ffffffffc0205546 <schedule>
                do_exit(-E_KILLED);
ffffffffc0200e78:	555d                	li	a0,-9
ffffffffc0200e7a:	36b030ef          	jal	ra,ffffffffc02049e4 <do_exit>
            if (current->need_resched)
ffffffffc0200e7e:	601c                	ld	a5,0(s0)
ffffffffc0200e80:	bf65                	j	ffffffffc0200e38 <trap+0x40>
	...

ffffffffc0200e84 <__alltraps>:
        LOAD x2, 2*REGBYTES(sp)
    .endm

    .globl __alltraps
__alltraps:
    SAVE_ALL
ffffffffc0200e84:	14011173          	csrrw	sp,sscratch,sp
ffffffffc0200e88:	00011463          	bnez	sp,ffffffffc0200e90 <__alltraps+0xc>
ffffffffc0200e8c:	14002173          	csrr	sp,sscratch
ffffffffc0200e90:	712d                	addi	sp,sp,-288
ffffffffc0200e92:	e002                	sd	zero,0(sp)
ffffffffc0200e94:	e406                	sd	ra,8(sp)
ffffffffc0200e96:	ec0e                	sd	gp,24(sp)
ffffffffc0200e98:	f012                	sd	tp,32(sp)
ffffffffc0200e9a:	f416                	sd	t0,40(sp)
ffffffffc0200e9c:	f81a                	sd	t1,48(sp)
ffffffffc0200e9e:	fc1e                	sd	t2,56(sp)
ffffffffc0200ea0:	e0a2                	sd	s0,64(sp)
ffffffffc0200ea2:	e4a6                	sd	s1,72(sp)
ffffffffc0200ea4:	e8aa                	sd	a0,80(sp)
ffffffffc0200ea6:	ecae                	sd	a1,88(sp)
ffffffffc0200ea8:	f0b2                	sd	a2,96(sp)
ffffffffc0200eaa:	f4b6                	sd	a3,104(sp)
ffffffffc0200eac:	f8ba                	sd	a4,112(sp)
ffffffffc0200eae:	fcbe                	sd	a5,120(sp)
ffffffffc0200eb0:	e142                	sd	a6,128(sp)
ffffffffc0200eb2:	e546                	sd	a7,136(sp)
ffffffffc0200eb4:	e94a                	sd	s2,144(sp)
ffffffffc0200eb6:	ed4e                	sd	s3,152(sp)
ffffffffc0200eb8:	f152                	sd	s4,160(sp)
ffffffffc0200eba:	f556                	sd	s5,168(sp)
ffffffffc0200ebc:	f95a                	sd	s6,176(sp)
ffffffffc0200ebe:	fd5e                	sd	s7,184(sp)
ffffffffc0200ec0:	e1e2                	sd	s8,192(sp)
ffffffffc0200ec2:	e5e6                	sd	s9,200(sp)
ffffffffc0200ec4:	e9ea                	sd	s10,208(sp)
ffffffffc0200ec6:	edee                	sd	s11,216(sp)
ffffffffc0200ec8:	f1f2                	sd	t3,224(sp)
ffffffffc0200eca:	f5f6                	sd	t4,232(sp)
ffffffffc0200ecc:	f9fa                	sd	t5,240(sp)
ffffffffc0200ece:	fdfe                	sd	t6,248(sp)
ffffffffc0200ed0:	14001473          	csrrw	s0,sscratch,zero
ffffffffc0200ed4:	100024f3          	csrr	s1,sstatus
ffffffffc0200ed8:	14102973          	csrr	s2,sepc
ffffffffc0200edc:	143029f3          	csrr	s3,stval
ffffffffc0200ee0:	14202a73          	csrr	s4,scause
ffffffffc0200ee4:	e822                	sd	s0,16(sp)
ffffffffc0200ee6:	e226                	sd	s1,256(sp)
ffffffffc0200ee8:	e64a                	sd	s2,264(sp)
ffffffffc0200eea:	ea4e                	sd	s3,272(sp)
ffffffffc0200eec:	ee52                	sd	s4,280(sp)

    #lab3:填写你在lab3中实现的代码
    # sp should be the same as before "jal trap"
    
    #将当前Trap frame地址作为参数传递给trap()
    mv a0,sp
ffffffffc0200eee:	850a                	mv	a0,sp

    #调用C语言Trap处理函数
    jal trap
ffffffffc0200ef0:	f09ff0ef          	jal	ra,ffffffffc0200df8 <trap>

ffffffffc0200ef4 <__trapret>:
    # trap() 返回后，进入 __trapret
    # 此时 sp 应当仍然指向当前 Trap frame

    .globl __trapret
__trapret:
    RESTORE_ALL
ffffffffc0200ef4:	6492                	ld	s1,256(sp)
ffffffffc0200ef6:	6932                	ld	s2,264(sp)
ffffffffc0200ef8:	10049073          	csrw	sstatus,s1
ffffffffc0200efc:	14191073          	csrw	sepc,s2
ffffffffc0200f00:	14001073          	csrw	sscratch,zero
ffffffffc0200f04:	1004f413          	andi	s0,s1,256
ffffffffc0200f08:	e401                	bnez	s0,ffffffffc0200f10 <__trapret+0x1c>
ffffffffc0200f0a:	1200                	addi	s0,sp,288
ffffffffc0200f0c:	14041073          	csrw	sscratch,s0
ffffffffc0200f10:	60a2                	ld	ra,8(sp)
ffffffffc0200f12:	61e2                	ld	gp,24(sp)
ffffffffc0200f14:	7202                	ld	tp,32(sp)
ffffffffc0200f16:	72a2                	ld	t0,40(sp)
ffffffffc0200f18:	7342                	ld	t1,48(sp)
ffffffffc0200f1a:	73e2                	ld	t2,56(sp)
ffffffffc0200f1c:	6406                	ld	s0,64(sp)
ffffffffc0200f1e:	64a6                	ld	s1,72(sp)
ffffffffc0200f20:	6546                	ld	a0,80(sp)
ffffffffc0200f22:	65e6                	ld	a1,88(sp)
ffffffffc0200f24:	7606                	ld	a2,96(sp)
ffffffffc0200f26:	76a6                	ld	a3,104(sp)
ffffffffc0200f28:	7746                	ld	a4,112(sp)
ffffffffc0200f2a:	77e6                	ld	a5,120(sp)
ffffffffc0200f2c:	680a                	ld	a6,128(sp)
ffffffffc0200f2e:	68aa                	ld	a7,136(sp)
ffffffffc0200f30:	694a                	ld	s2,144(sp)
ffffffffc0200f32:	69ea                	ld	s3,152(sp)
ffffffffc0200f34:	7a0a                	ld	s4,160(sp)
ffffffffc0200f36:	7aaa                	ld	s5,168(sp)
ffffffffc0200f38:	7b4a                	ld	s6,176(sp)
ffffffffc0200f3a:	7bea                	ld	s7,184(sp)
ffffffffc0200f3c:	6c0e                	ld	s8,192(sp)
ffffffffc0200f3e:	6cae                	ld	s9,200(sp)
ffffffffc0200f40:	6d4e                	ld	s10,208(sp)
ffffffffc0200f42:	6dee                	ld	s11,216(sp)
ffffffffc0200f44:	7e0e                	ld	t3,224(sp)
ffffffffc0200f46:	7eae                	ld	t4,232(sp)
ffffffffc0200f48:	7f4e                	ld	t5,240(sp)
ffffffffc0200f4a:	7fee                	ld	t6,248(sp)
ffffffffc0200f4c:	6142                	ld	sp,16(sp)
    # return from supervisor call
    sret
ffffffffc0200f4e:	10200073          	sret

ffffffffc0200f52 <forkrets>:
 
    .globl forkrets
forkrets:
    # set stack to this new process's trapframe
    move sp, a0
ffffffffc0200f52:	812a                	mv	sp,a0
    j __trapret
ffffffffc0200f54:	b745                	j	ffffffffc0200ef4 <__trapret>

ffffffffc0200f56 <default_init>:
 * list_init - initialize a new entry
 * @elm:        new entry to be initialized
 * */
static inline void
list_init(list_entry_t *elm) {
    elm->prev = elm->next = elm;
ffffffffc0200f56:	000c6797          	auipc	a5,0xc6
ffffffffc0200f5a:	9ba78793          	addi	a5,a5,-1606 # ffffffffc02c6910 <free_area>
ffffffffc0200f5e:	e79c                	sd	a5,8(a5)
ffffffffc0200f60:	e39c                	sd	a5,0(a5)
#define nr_free (free_area.nr_free)

static void
default_init(void) {
    list_init(&free_list);
    nr_free = 0;
ffffffffc0200f62:	0007a823          	sw	zero,16(a5)
}
ffffffffc0200f66:	8082                	ret

ffffffffc0200f68 <default_nr_free_pages>:
}

static size_t
default_nr_free_pages(void) {
    return nr_free;
}
ffffffffc0200f68:	000c6517          	auipc	a0,0xc6
ffffffffc0200f6c:	9b856503          	lwu	a0,-1608(a0) # ffffffffc02c6920 <free_area+0x10>
ffffffffc0200f70:	8082                	ret

ffffffffc0200f72 <default_check>:

// below code is used to check the first fit allocation algorithm (your EXERCISE 1)
// NOTICE: You SHOULD NOT CHANGE basic_check, default_check functions!
static void
default_check(void)
{
ffffffffc0200f72:	715d                	addi	sp,sp,-80
ffffffffc0200f74:	e0a2                	sd	s0,64(sp)
 * list_next - get the next entry
 * @listelm:    the list head
 **/
static inline list_entry_t *
list_next(list_entry_t *listelm) {
    return listelm->next;
ffffffffc0200f76:	000c6417          	auipc	s0,0xc6
ffffffffc0200f7a:	99a40413          	addi	s0,s0,-1638 # ffffffffc02c6910 <free_area>
ffffffffc0200f7e:	641c                	ld	a5,8(s0)
ffffffffc0200f80:	e486                	sd	ra,72(sp)
ffffffffc0200f82:	fc26                	sd	s1,56(sp)
ffffffffc0200f84:	f84a                	sd	s2,48(sp)
ffffffffc0200f86:	f44e                	sd	s3,40(sp)
ffffffffc0200f88:	f052                	sd	s4,32(sp)
ffffffffc0200f8a:	ec56                	sd	s5,24(sp)
ffffffffc0200f8c:	e85a                	sd	s6,16(sp)
ffffffffc0200f8e:	e45e                	sd	s7,8(sp)
ffffffffc0200f90:	e062                	sd	s8,0(sp)
    int count = 0, total = 0;
    list_entry_t *le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc0200f92:	2a878d63          	beq	a5,s0,ffffffffc020124c <default_check+0x2da>
    int count = 0, total = 0;
ffffffffc0200f96:	4481                	li	s1,0
ffffffffc0200f98:	4901                	li	s2,0
 * test_bit - Determine whether a bit is set
 * @nr:     the bit to test
 * @addr:   the address to count from
 * */
static inline bool test_bit(int nr, volatile void *addr) {
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0200f9a:	ff07b703          	ld	a4,-16(a5)
    {
        struct Page *p = le2page(le, page_link);
        assert(PageProperty(p));
ffffffffc0200f9e:	8b09                	andi	a4,a4,2
ffffffffc0200fa0:	2a070a63          	beqz	a4,ffffffffc0201254 <default_check+0x2e2>
        count++, total += p->property;
ffffffffc0200fa4:	ff87a703          	lw	a4,-8(a5)
ffffffffc0200fa8:	679c                	ld	a5,8(a5)
ffffffffc0200faa:	2905                	addiw	s2,s2,1
ffffffffc0200fac:	9cb9                	addw	s1,s1,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc0200fae:	fe8796e3          	bne	a5,s0,ffffffffc0200f9a <default_check+0x28>
    }
    assert(total == nr_free_pages());
ffffffffc0200fb2:	89a6                	mv	s3,s1
ffffffffc0200fb4:	791000ef          	jal	ra,ffffffffc0201f44 <nr_free_pages>
ffffffffc0200fb8:	6f351e63          	bne	a0,s3,ffffffffc02016b4 <default_check+0x742>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0200fbc:	4505                	li	a0,1
ffffffffc0200fbe:	709000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc0200fc2:	8aaa                	mv	s5,a0
ffffffffc0200fc4:	42050863          	beqz	a0,ffffffffc02013f4 <default_check+0x482>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0200fc8:	4505                	li	a0,1
ffffffffc0200fca:	6fd000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc0200fce:	89aa                	mv	s3,a0
ffffffffc0200fd0:	70050263          	beqz	a0,ffffffffc02016d4 <default_check+0x762>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0200fd4:	4505                	li	a0,1
ffffffffc0200fd6:	6f1000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc0200fda:	8a2a                	mv	s4,a0
ffffffffc0200fdc:	48050c63          	beqz	a0,ffffffffc0201474 <default_check+0x502>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc0200fe0:	293a8a63          	beq	s5,s3,ffffffffc0201274 <default_check+0x302>
ffffffffc0200fe4:	28aa8863          	beq	s5,a0,ffffffffc0201274 <default_check+0x302>
ffffffffc0200fe8:	28a98663          	beq	s3,a0,ffffffffc0201274 <default_check+0x302>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc0200fec:	000aa783          	lw	a5,0(s5)
ffffffffc0200ff0:	2a079263          	bnez	a5,ffffffffc0201294 <default_check+0x322>
ffffffffc0200ff4:	0009a783          	lw	a5,0(s3)
ffffffffc0200ff8:	28079e63          	bnez	a5,ffffffffc0201294 <default_check+0x322>
ffffffffc0200ffc:	411c                	lw	a5,0(a0)
ffffffffc0200ffe:	28079b63          	bnez	a5,ffffffffc0201294 <default_check+0x322>
extern uint_t va_pa_offset;

static inline ppn_t
page2ppn(struct Page *page)
{
    return page - pages + nbase;
ffffffffc0201002:	000ca797          	auipc	a5,0xca
ffffffffc0201006:	9867b783          	ld	a5,-1658(a5) # ffffffffc02ca988 <pages>
ffffffffc020100a:	40fa8733          	sub	a4,s5,a5
ffffffffc020100e:	00007617          	auipc	a2,0x7
ffffffffc0201012:	ba263603          	ld	a2,-1118(a2) # ffffffffc0207bb0 <nbase>
ffffffffc0201016:	8719                	srai	a4,a4,0x6
ffffffffc0201018:	9732                	add	a4,a4,a2
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc020101a:	000ca697          	auipc	a3,0xca
ffffffffc020101e:	9666b683          	ld	a3,-1690(a3) # ffffffffc02ca980 <npage>
ffffffffc0201022:	06b2                	slli	a3,a3,0xc
}

static inline uintptr_t
page2pa(struct Page *page)
{
    return page2ppn(page) << PGSHIFT;
ffffffffc0201024:	0732                	slli	a4,a4,0xc
ffffffffc0201026:	28d77763          	bgeu	a4,a3,ffffffffc02012b4 <default_check+0x342>
    return page - pages + nbase;
ffffffffc020102a:	40f98733          	sub	a4,s3,a5
ffffffffc020102e:	8719                	srai	a4,a4,0x6
ffffffffc0201030:	9732                	add	a4,a4,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0201032:	0732                	slli	a4,a4,0xc
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc0201034:	4cd77063          	bgeu	a4,a3,ffffffffc02014f4 <default_check+0x582>
    return page - pages + nbase;
ffffffffc0201038:	40f507b3          	sub	a5,a0,a5
ffffffffc020103c:	8799                	srai	a5,a5,0x6
ffffffffc020103e:	97b2                	add	a5,a5,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0201040:	07b2                	slli	a5,a5,0xc
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc0201042:	30d7f963          	bgeu	a5,a3,ffffffffc0201354 <default_check+0x3e2>
    assert(alloc_page() == NULL);
ffffffffc0201046:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc0201048:	00043c03          	ld	s8,0(s0)
ffffffffc020104c:	00843b83          	ld	s7,8(s0)
    unsigned int nr_free_store = nr_free;
ffffffffc0201050:	01042b03          	lw	s6,16(s0)
    elm->prev = elm->next = elm;
ffffffffc0201054:	e400                	sd	s0,8(s0)
ffffffffc0201056:	e000                	sd	s0,0(s0)
    nr_free = 0;
ffffffffc0201058:	000c6797          	auipc	a5,0xc6
ffffffffc020105c:	8c07a423          	sw	zero,-1848(a5) # ffffffffc02c6920 <free_area+0x10>
    assert(alloc_page() == NULL);
ffffffffc0201060:	667000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc0201064:	2c051863          	bnez	a0,ffffffffc0201334 <default_check+0x3c2>
    free_page(p0);
ffffffffc0201068:	4585                	li	a1,1
ffffffffc020106a:	8556                	mv	a0,s5
ffffffffc020106c:	699000ef          	jal	ra,ffffffffc0201f04 <free_pages>
    free_page(p1);
ffffffffc0201070:	4585                	li	a1,1
ffffffffc0201072:	854e                	mv	a0,s3
ffffffffc0201074:	691000ef          	jal	ra,ffffffffc0201f04 <free_pages>
    free_page(p2);
ffffffffc0201078:	4585                	li	a1,1
ffffffffc020107a:	8552                	mv	a0,s4
ffffffffc020107c:	689000ef          	jal	ra,ffffffffc0201f04 <free_pages>
    assert(nr_free == 3);
ffffffffc0201080:	4818                	lw	a4,16(s0)
ffffffffc0201082:	478d                	li	a5,3
ffffffffc0201084:	28f71863          	bne	a4,a5,ffffffffc0201314 <default_check+0x3a2>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0201088:	4505                	li	a0,1
ffffffffc020108a:	63d000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc020108e:	89aa                	mv	s3,a0
ffffffffc0201090:	26050263          	beqz	a0,ffffffffc02012f4 <default_check+0x382>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201094:	4505                	li	a0,1
ffffffffc0201096:	631000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc020109a:	8aaa                	mv	s5,a0
ffffffffc020109c:	3a050c63          	beqz	a0,ffffffffc0201454 <default_check+0x4e2>
    assert((p2 = alloc_page()) != NULL);
ffffffffc02010a0:	4505                	li	a0,1
ffffffffc02010a2:	625000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc02010a6:	8a2a                	mv	s4,a0
ffffffffc02010a8:	38050663          	beqz	a0,ffffffffc0201434 <default_check+0x4c2>
    assert(alloc_page() == NULL);
ffffffffc02010ac:	4505                	li	a0,1
ffffffffc02010ae:	619000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc02010b2:	36051163          	bnez	a0,ffffffffc0201414 <default_check+0x4a2>
    free_page(p0);
ffffffffc02010b6:	4585                	li	a1,1
ffffffffc02010b8:	854e                	mv	a0,s3
ffffffffc02010ba:	64b000ef          	jal	ra,ffffffffc0201f04 <free_pages>
    assert(!list_empty(&free_list));
ffffffffc02010be:	641c                	ld	a5,8(s0)
ffffffffc02010c0:	20878a63          	beq	a5,s0,ffffffffc02012d4 <default_check+0x362>
    assert((p = alloc_page()) == p0);
ffffffffc02010c4:	4505                	li	a0,1
ffffffffc02010c6:	601000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc02010ca:	30a99563          	bne	s3,a0,ffffffffc02013d4 <default_check+0x462>
    assert(alloc_page() == NULL);
ffffffffc02010ce:	4505                	li	a0,1
ffffffffc02010d0:	5f7000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc02010d4:	2e051063          	bnez	a0,ffffffffc02013b4 <default_check+0x442>
    assert(nr_free == 0);
ffffffffc02010d8:	481c                	lw	a5,16(s0)
ffffffffc02010da:	2a079d63          	bnez	a5,ffffffffc0201394 <default_check+0x422>
    free_page(p);
ffffffffc02010de:	854e                	mv	a0,s3
ffffffffc02010e0:	4585                	li	a1,1
    free_list = free_list_store;
ffffffffc02010e2:	01843023          	sd	s8,0(s0)
ffffffffc02010e6:	01743423          	sd	s7,8(s0)
    nr_free = nr_free_store;
ffffffffc02010ea:	01642823          	sw	s6,16(s0)
    free_page(p);
ffffffffc02010ee:	617000ef          	jal	ra,ffffffffc0201f04 <free_pages>
    free_page(p1);
ffffffffc02010f2:	4585                	li	a1,1
ffffffffc02010f4:	8556                	mv	a0,s5
ffffffffc02010f6:	60f000ef          	jal	ra,ffffffffc0201f04 <free_pages>
    free_page(p2);
ffffffffc02010fa:	4585                	li	a1,1
ffffffffc02010fc:	8552                	mv	a0,s4
ffffffffc02010fe:	607000ef          	jal	ra,ffffffffc0201f04 <free_pages>

    basic_check();

    struct Page *p0 = alloc_pages(5), *p1, *p2;
ffffffffc0201102:	4515                	li	a0,5
ffffffffc0201104:	5c3000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc0201108:	89aa                	mv	s3,a0
    assert(p0 != NULL);
ffffffffc020110a:	26050563          	beqz	a0,ffffffffc0201374 <default_check+0x402>
ffffffffc020110e:	651c                	ld	a5,8(a0)
ffffffffc0201110:	8385                	srli	a5,a5,0x1
ffffffffc0201112:	8b85                	andi	a5,a5,1
    assert(!PageProperty(p0));
ffffffffc0201114:	54079063          	bnez	a5,ffffffffc0201654 <default_check+0x6e2>

    list_entry_t free_list_store = free_list;
    list_init(&free_list);
    assert(list_empty(&free_list));
    assert(alloc_page() == NULL);
ffffffffc0201118:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc020111a:	00043b03          	ld	s6,0(s0)
ffffffffc020111e:	00843a83          	ld	s5,8(s0)
ffffffffc0201122:	e000                	sd	s0,0(s0)
ffffffffc0201124:	e400                	sd	s0,8(s0)
    assert(alloc_page() == NULL);
ffffffffc0201126:	5a1000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc020112a:	50051563          	bnez	a0,ffffffffc0201634 <default_check+0x6c2>

    unsigned int nr_free_store = nr_free;
    nr_free = 0;

    free_pages(p0 + 2, 3);
ffffffffc020112e:	08098a13          	addi	s4,s3,128
ffffffffc0201132:	8552                	mv	a0,s4
ffffffffc0201134:	458d                	li	a1,3
    unsigned int nr_free_store = nr_free;
ffffffffc0201136:	01042b83          	lw	s7,16(s0)
    nr_free = 0;
ffffffffc020113a:	000c5797          	auipc	a5,0xc5
ffffffffc020113e:	7e07a323          	sw	zero,2022(a5) # ffffffffc02c6920 <free_area+0x10>
    free_pages(p0 + 2, 3);
ffffffffc0201142:	5c3000ef          	jal	ra,ffffffffc0201f04 <free_pages>
    assert(alloc_pages(4) == NULL);
ffffffffc0201146:	4511                	li	a0,4
ffffffffc0201148:	57f000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc020114c:	4c051463          	bnez	a0,ffffffffc0201614 <default_check+0x6a2>
ffffffffc0201150:	0889b783          	ld	a5,136(s3)
ffffffffc0201154:	8385                	srli	a5,a5,0x1
ffffffffc0201156:	8b85                	andi	a5,a5,1
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc0201158:	48078e63          	beqz	a5,ffffffffc02015f4 <default_check+0x682>
ffffffffc020115c:	0909a703          	lw	a4,144(s3)
ffffffffc0201160:	478d                	li	a5,3
ffffffffc0201162:	48f71963          	bne	a4,a5,ffffffffc02015f4 <default_check+0x682>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc0201166:	450d                	li	a0,3
ffffffffc0201168:	55f000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc020116c:	8c2a                	mv	s8,a0
ffffffffc020116e:	46050363          	beqz	a0,ffffffffc02015d4 <default_check+0x662>
    assert(alloc_page() == NULL);
ffffffffc0201172:	4505                	li	a0,1
ffffffffc0201174:	553000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc0201178:	42051e63          	bnez	a0,ffffffffc02015b4 <default_check+0x642>
    assert(p0 + 2 == p1);
ffffffffc020117c:	418a1c63          	bne	s4,s8,ffffffffc0201594 <default_check+0x622>

    p2 = p0 + 1;
    free_page(p0);
ffffffffc0201180:	4585                	li	a1,1
ffffffffc0201182:	854e                	mv	a0,s3
ffffffffc0201184:	581000ef          	jal	ra,ffffffffc0201f04 <free_pages>
    free_pages(p1, 3);
ffffffffc0201188:	458d                	li	a1,3
ffffffffc020118a:	8552                	mv	a0,s4
ffffffffc020118c:	579000ef          	jal	ra,ffffffffc0201f04 <free_pages>
ffffffffc0201190:	0089b783          	ld	a5,8(s3)
    p2 = p0 + 1;
ffffffffc0201194:	04098c13          	addi	s8,s3,64
ffffffffc0201198:	8385                	srli	a5,a5,0x1
ffffffffc020119a:	8b85                	andi	a5,a5,1
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc020119c:	3c078c63          	beqz	a5,ffffffffc0201574 <default_check+0x602>
ffffffffc02011a0:	0109a703          	lw	a4,16(s3)
ffffffffc02011a4:	4785                	li	a5,1
ffffffffc02011a6:	3cf71763          	bne	a4,a5,ffffffffc0201574 <default_check+0x602>
ffffffffc02011aa:	008a3783          	ld	a5,8(s4)
ffffffffc02011ae:	8385                	srli	a5,a5,0x1
ffffffffc02011b0:	8b85                	andi	a5,a5,1
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc02011b2:	3a078163          	beqz	a5,ffffffffc0201554 <default_check+0x5e2>
ffffffffc02011b6:	010a2703          	lw	a4,16(s4)
ffffffffc02011ba:	478d                	li	a5,3
ffffffffc02011bc:	38f71c63          	bne	a4,a5,ffffffffc0201554 <default_check+0x5e2>

    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc02011c0:	4505                	li	a0,1
ffffffffc02011c2:	505000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc02011c6:	36a99763          	bne	s3,a0,ffffffffc0201534 <default_check+0x5c2>
    free_page(p0);
ffffffffc02011ca:	4585                	li	a1,1
ffffffffc02011cc:	539000ef          	jal	ra,ffffffffc0201f04 <free_pages>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc02011d0:	4509                	li	a0,2
ffffffffc02011d2:	4f5000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc02011d6:	32aa1f63          	bne	s4,a0,ffffffffc0201514 <default_check+0x5a2>

    free_pages(p0, 2);
ffffffffc02011da:	4589                	li	a1,2
ffffffffc02011dc:	529000ef          	jal	ra,ffffffffc0201f04 <free_pages>
    free_page(p2);
ffffffffc02011e0:	4585                	li	a1,1
ffffffffc02011e2:	8562                	mv	a0,s8
ffffffffc02011e4:	521000ef          	jal	ra,ffffffffc0201f04 <free_pages>

    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc02011e8:	4515                	li	a0,5
ffffffffc02011ea:	4dd000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc02011ee:	89aa                	mv	s3,a0
ffffffffc02011f0:	48050263          	beqz	a0,ffffffffc0201674 <default_check+0x702>
    assert(alloc_page() == NULL);
ffffffffc02011f4:	4505                	li	a0,1
ffffffffc02011f6:	4d1000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc02011fa:	2c051d63          	bnez	a0,ffffffffc02014d4 <default_check+0x562>

    assert(nr_free == 0);
ffffffffc02011fe:	481c                	lw	a5,16(s0)
ffffffffc0201200:	2a079a63          	bnez	a5,ffffffffc02014b4 <default_check+0x542>
    nr_free = nr_free_store;

    free_list = free_list_store;
    free_pages(p0, 5);
ffffffffc0201204:	4595                	li	a1,5
ffffffffc0201206:	854e                	mv	a0,s3
    nr_free = nr_free_store;
ffffffffc0201208:	01742823          	sw	s7,16(s0)
    free_list = free_list_store;
ffffffffc020120c:	01643023          	sd	s6,0(s0)
ffffffffc0201210:	01543423          	sd	s5,8(s0)
    free_pages(p0, 5);
ffffffffc0201214:	4f1000ef          	jal	ra,ffffffffc0201f04 <free_pages>
    return listelm->next;
ffffffffc0201218:	641c                	ld	a5,8(s0)

    le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc020121a:	00878963          	beq	a5,s0,ffffffffc020122c <default_check+0x2ba>
    {
        struct Page *p = le2page(le, page_link);
        count--, total -= p->property;
ffffffffc020121e:	ff87a703          	lw	a4,-8(a5)
ffffffffc0201222:	679c                	ld	a5,8(a5)
ffffffffc0201224:	397d                	addiw	s2,s2,-1
ffffffffc0201226:	9c99                	subw	s1,s1,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc0201228:	fe879be3          	bne	a5,s0,ffffffffc020121e <default_check+0x2ac>
    }
    assert(count == 0);
ffffffffc020122c:	26091463          	bnez	s2,ffffffffc0201494 <default_check+0x522>
    assert(total == 0);
ffffffffc0201230:	46049263          	bnez	s1,ffffffffc0201694 <default_check+0x722>
}
ffffffffc0201234:	60a6                	ld	ra,72(sp)
ffffffffc0201236:	6406                	ld	s0,64(sp)
ffffffffc0201238:	74e2                	ld	s1,56(sp)
ffffffffc020123a:	7942                	ld	s2,48(sp)
ffffffffc020123c:	79a2                	ld	s3,40(sp)
ffffffffc020123e:	7a02                	ld	s4,32(sp)
ffffffffc0201240:	6ae2                	ld	s5,24(sp)
ffffffffc0201242:	6b42                	ld	s6,16(sp)
ffffffffc0201244:	6ba2                	ld	s7,8(sp)
ffffffffc0201246:	6c02                	ld	s8,0(sp)
ffffffffc0201248:	6161                	addi	sp,sp,80
ffffffffc020124a:	8082                	ret
    while ((le = list_next(le)) != &free_list)
ffffffffc020124c:	4981                	li	s3,0
    int count = 0, total = 0;
ffffffffc020124e:	4481                	li	s1,0
ffffffffc0201250:	4901                	li	s2,0
ffffffffc0201252:	b38d                	j	ffffffffc0200fb4 <default_check+0x42>
        assert(PageProperty(p));
ffffffffc0201254:	00005697          	auipc	a3,0x5
ffffffffc0201258:	41c68693          	addi	a3,a3,1052 # ffffffffc0206670 <commands+0x7e0>
ffffffffc020125c:	00005617          	auipc	a2,0x5
ffffffffc0201260:	42460613          	addi	a2,a2,1060 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201264:	0c100593          	li	a1,193
ffffffffc0201268:	00005517          	auipc	a0,0x5
ffffffffc020126c:	43050513          	addi	a0,a0,1072 # ffffffffc0206698 <commands+0x808>
ffffffffc0201270:	9deff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc0201274:	00005697          	auipc	a3,0x5
ffffffffc0201278:	4bc68693          	addi	a3,a3,1212 # ffffffffc0206730 <commands+0x8a0>
ffffffffc020127c:	00005617          	auipc	a2,0x5
ffffffffc0201280:	40460613          	addi	a2,a2,1028 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201284:	08c00593          	li	a1,140
ffffffffc0201288:	00005517          	auipc	a0,0x5
ffffffffc020128c:	41050513          	addi	a0,a0,1040 # ffffffffc0206698 <commands+0x808>
ffffffffc0201290:	9beff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc0201294:	00005697          	auipc	a3,0x5
ffffffffc0201298:	4c468693          	addi	a3,a3,1220 # ffffffffc0206758 <commands+0x8c8>
ffffffffc020129c:	00005617          	auipc	a2,0x5
ffffffffc02012a0:	3e460613          	addi	a2,a2,996 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02012a4:	08d00593          	li	a1,141
ffffffffc02012a8:	00005517          	auipc	a0,0x5
ffffffffc02012ac:	3f050513          	addi	a0,a0,1008 # ffffffffc0206698 <commands+0x808>
ffffffffc02012b0:	99eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc02012b4:	00005697          	auipc	a3,0x5
ffffffffc02012b8:	4e468693          	addi	a3,a3,1252 # ffffffffc0206798 <commands+0x908>
ffffffffc02012bc:	00005617          	auipc	a2,0x5
ffffffffc02012c0:	3c460613          	addi	a2,a2,964 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02012c4:	08f00593          	li	a1,143
ffffffffc02012c8:	00005517          	auipc	a0,0x5
ffffffffc02012cc:	3d050513          	addi	a0,a0,976 # ffffffffc0206698 <commands+0x808>
ffffffffc02012d0:	97eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(!list_empty(&free_list));
ffffffffc02012d4:	00005697          	auipc	a3,0x5
ffffffffc02012d8:	54c68693          	addi	a3,a3,1356 # ffffffffc0206820 <commands+0x990>
ffffffffc02012dc:	00005617          	auipc	a2,0x5
ffffffffc02012e0:	3a460613          	addi	a2,a2,932 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02012e4:	0a800593          	li	a1,168
ffffffffc02012e8:	00005517          	auipc	a0,0x5
ffffffffc02012ec:	3b050513          	addi	a0,a0,944 # ffffffffc0206698 <commands+0x808>
ffffffffc02012f0:	95eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc02012f4:	00005697          	auipc	a3,0x5
ffffffffc02012f8:	3dc68693          	addi	a3,a3,988 # ffffffffc02066d0 <commands+0x840>
ffffffffc02012fc:	00005617          	auipc	a2,0x5
ffffffffc0201300:	38460613          	addi	a2,a2,900 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201304:	0a100593          	li	a1,161
ffffffffc0201308:	00005517          	auipc	a0,0x5
ffffffffc020130c:	39050513          	addi	a0,a0,912 # ffffffffc0206698 <commands+0x808>
ffffffffc0201310:	93eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 3);
ffffffffc0201314:	00005697          	auipc	a3,0x5
ffffffffc0201318:	4fc68693          	addi	a3,a3,1276 # ffffffffc0206810 <commands+0x980>
ffffffffc020131c:	00005617          	auipc	a2,0x5
ffffffffc0201320:	36460613          	addi	a2,a2,868 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201324:	09f00593          	li	a1,159
ffffffffc0201328:	00005517          	auipc	a0,0x5
ffffffffc020132c:	37050513          	addi	a0,a0,880 # ffffffffc0206698 <commands+0x808>
ffffffffc0201330:	91eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201334:	00005697          	auipc	a3,0x5
ffffffffc0201338:	4c468693          	addi	a3,a3,1220 # ffffffffc02067f8 <commands+0x968>
ffffffffc020133c:	00005617          	auipc	a2,0x5
ffffffffc0201340:	34460613          	addi	a2,a2,836 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201344:	09a00593          	li	a1,154
ffffffffc0201348:	00005517          	auipc	a0,0x5
ffffffffc020134c:	35050513          	addi	a0,a0,848 # ffffffffc0206698 <commands+0x808>
ffffffffc0201350:	8feff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc0201354:	00005697          	auipc	a3,0x5
ffffffffc0201358:	48468693          	addi	a3,a3,1156 # ffffffffc02067d8 <commands+0x948>
ffffffffc020135c:	00005617          	auipc	a2,0x5
ffffffffc0201360:	32460613          	addi	a2,a2,804 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201364:	09100593          	li	a1,145
ffffffffc0201368:	00005517          	auipc	a0,0x5
ffffffffc020136c:	33050513          	addi	a0,a0,816 # ffffffffc0206698 <commands+0x808>
ffffffffc0201370:	8deff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 != NULL);
ffffffffc0201374:	00005697          	auipc	a3,0x5
ffffffffc0201378:	4f468693          	addi	a3,a3,1268 # ffffffffc0206868 <commands+0x9d8>
ffffffffc020137c:	00005617          	auipc	a2,0x5
ffffffffc0201380:	30460613          	addi	a2,a2,772 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201384:	0c900593          	li	a1,201
ffffffffc0201388:	00005517          	auipc	a0,0x5
ffffffffc020138c:	31050513          	addi	a0,a0,784 # ffffffffc0206698 <commands+0x808>
ffffffffc0201390:	8beff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 0);
ffffffffc0201394:	00005697          	auipc	a3,0x5
ffffffffc0201398:	4c468693          	addi	a3,a3,1220 # ffffffffc0206858 <commands+0x9c8>
ffffffffc020139c:	00005617          	auipc	a2,0x5
ffffffffc02013a0:	2e460613          	addi	a2,a2,740 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02013a4:	0ae00593          	li	a1,174
ffffffffc02013a8:	00005517          	auipc	a0,0x5
ffffffffc02013ac:	2f050513          	addi	a0,a0,752 # ffffffffc0206698 <commands+0x808>
ffffffffc02013b0:	89eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc02013b4:	00005697          	auipc	a3,0x5
ffffffffc02013b8:	44468693          	addi	a3,a3,1092 # ffffffffc02067f8 <commands+0x968>
ffffffffc02013bc:	00005617          	auipc	a2,0x5
ffffffffc02013c0:	2c460613          	addi	a2,a2,708 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02013c4:	0ac00593          	li	a1,172
ffffffffc02013c8:	00005517          	auipc	a0,0x5
ffffffffc02013cc:	2d050513          	addi	a0,a0,720 # ffffffffc0206698 <commands+0x808>
ffffffffc02013d0:	87eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p = alloc_page()) == p0);
ffffffffc02013d4:	00005697          	auipc	a3,0x5
ffffffffc02013d8:	46468693          	addi	a3,a3,1124 # ffffffffc0206838 <commands+0x9a8>
ffffffffc02013dc:	00005617          	auipc	a2,0x5
ffffffffc02013e0:	2a460613          	addi	a2,a2,676 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02013e4:	0ab00593          	li	a1,171
ffffffffc02013e8:	00005517          	auipc	a0,0x5
ffffffffc02013ec:	2b050513          	addi	a0,a0,688 # ffffffffc0206698 <commands+0x808>
ffffffffc02013f0:	85eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc02013f4:	00005697          	auipc	a3,0x5
ffffffffc02013f8:	2dc68693          	addi	a3,a3,732 # ffffffffc02066d0 <commands+0x840>
ffffffffc02013fc:	00005617          	auipc	a2,0x5
ffffffffc0201400:	28460613          	addi	a2,a2,644 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201404:	08800593          	li	a1,136
ffffffffc0201408:	00005517          	auipc	a0,0x5
ffffffffc020140c:	29050513          	addi	a0,a0,656 # ffffffffc0206698 <commands+0x808>
ffffffffc0201410:	83eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201414:	00005697          	auipc	a3,0x5
ffffffffc0201418:	3e468693          	addi	a3,a3,996 # ffffffffc02067f8 <commands+0x968>
ffffffffc020141c:	00005617          	auipc	a2,0x5
ffffffffc0201420:	26460613          	addi	a2,a2,612 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201424:	0a500593          	li	a1,165
ffffffffc0201428:	00005517          	auipc	a0,0x5
ffffffffc020142c:	27050513          	addi	a0,a0,624 # ffffffffc0206698 <commands+0x808>
ffffffffc0201430:	81eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201434:	00005697          	auipc	a3,0x5
ffffffffc0201438:	2dc68693          	addi	a3,a3,732 # ffffffffc0206710 <commands+0x880>
ffffffffc020143c:	00005617          	auipc	a2,0x5
ffffffffc0201440:	24460613          	addi	a2,a2,580 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201444:	0a300593          	li	a1,163
ffffffffc0201448:	00005517          	auipc	a0,0x5
ffffffffc020144c:	25050513          	addi	a0,a0,592 # ffffffffc0206698 <commands+0x808>
ffffffffc0201450:	ffffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201454:	00005697          	auipc	a3,0x5
ffffffffc0201458:	29c68693          	addi	a3,a3,668 # ffffffffc02066f0 <commands+0x860>
ffffffffc020145c:	00005617          	auipc	a2,0x5
ffffffffc0201460:	22460613          	addi	a2,a2,548 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201464:	0a200593          	li	a1,162
ffffffffc0201468:	00005517          	auipc	a0,0x5
ffffffffc020146c:	23050513          	addi	a0,a0,560 # ffffffffc0206698 <commands+0x808>
ffffffffc0201470:	fdffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201474:	00005697          	auipc	a3,0x5
ffffffffc0201478:	29c68693          	addi	a3,a3,668 # ffffffffc0206710 <commands+0x880>
ffffffffc020147c:	00005617          	auipc	a2,0x5
ffffffffc0201480:	20460613          	addi	a2,a2,516 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201484:	08a00593          	li	a1,138
ffffffffc0201488:	00005517          	auipc	a0,0x5
ffffffffc020148c:	21050513          	addi	a0,a0,528 # ffffffffc0206698 <commands+0x808>
ffffffffc0201490:	fbffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(count == 0);
ffffffffc0201494:	00005697          	auipc	a3,0x5
ffffffffc0201498:	52468693          	addi	a3,a3,1316 # ffffffffc02069b8 <commands+0xb28>
ffffffffc020149c:	00005617          	auipc	a2,0x5
ffffffffc02014a0:	1e460613          	addi	a2,a2,484 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02014a4:	0f700593          	li	a1,247
ffffffffc02014a8:	00005517          	auipc	a0,0x5
ffffffffc02014ac:	1f050513          	addi	a0,a0,496 # ffffffffc0206698 <commands+0x808>
ffffffffc02014b0:	f9ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 0);
ffffffffc02014b4:	00005697          	auipc	a3,0x5
ffffffffc02014b8:	3a468693          	addi	a3,a3,932 # ffffffffc0206858 <commands+0x9c8>
ffffffffc02014bc:	00005617          	auipc	a2,0x5
ffffffffc02014c0:	1c460613          	addi	a2,a2,452 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02014c4:	0eb00593          	li	a1,235
ffffffffc02014c8:	00005517          	auipc	a0,0x5
ffffffffc02014cc:	1d050513          	addi	a0,a0,464 # ffffffffc0206698 <commands+0x808>
ffffffffc02014d0:	f7ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc02014d4:	00005697          	auipc	a3,0x5
ffffffffc02014d8:	32468693          	addi	a3,a3,804 # ffffffffc02067f8 <commands+0x968>
ffffffffc02014dc:	00005617          	auipc	a2,0x5
ffffffffc02014e0:	1a460613          	addi	a2,a2,420 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02014e4:	0e900593          	li	a1,233
ffffffffc02014e8:	00005517          	auipc	a0,0x5
ffffffffc02014ec:	1b050513          	addi	a0,a0,432 # ffffffffc0206698 <commands+0x808>
ffffffffc02014f0:	f5ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc02014f4:	00005697          	auipc	a3,0x5
ffffffffc02014f8:	2c468693          	addi	a3,a3,708 # ffffffffc02067b8 <commands+0x928>
ffffffffc02014fc:	00005617          	auipc	a2,0x5
ffffffffc0201500:	18460613          	addi	a2,a2,388 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201504:	09000593          	li	a1,144
ffffffffc0201508:	00005517          	auipc	a0,0x5
ffffffffc020150c:	19050513          	addi	a0,a0,400 # ffffffffc0206698 <commands+0x808>
ffffffffc0201510:	f3ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc0201514:	00005697          	auipc	a3,0x5
ffffffffc0201518:	46468693          	addi	a3,a3,1124 # ffffffffc0206978 <commands+0xae8>
ffffffffc020151c:	00005617          	auipc	a2,0x5
ffffffffc0201520:	16460613          	addi	a2,a2,356 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201524:	0e300593          	li	a1,227
ffffffffc0201528:	00005517          	auipc	a0,0x5
ffffffffc020152c:	17050513          	addi	a0,a0,368 # ffffffffc0206698 <commands+0x808>
ffffffffc0201530:	f1ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc0201534:	00005697          	auipc	a3,0x5
ffffffffc0201538:	42468693          	addi	a3,a3,1060 # ffffffffc0206958 <commands+0xac8>
ffffffffc020153c:	00005617          	auipc	a2,0x5
ffffffffc0201540:	14460613          	addi	a2,a2,324 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201544:	0e100593          	li	a1,225
ffffffffc0201548:	00005517          	auipc	a0,0x5
ffffffffc020154c:	15050513          	addi	a0,a0,336 # ffffffffc0206698 <commands+0x808>
ffffffffc0201550:	efffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc0201554:	00005697          	auipc	a3,0x5
ffffffffc0201558:	3dc68693          	addi	a3,a3,988 # ffffffffc0206930 <commands+0xaa0>
ffffffffc020155c:	00005617          	auipc	a2,0x5
ffffffffc0201560:	12460613          	addi	a2,a2,292 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201564:	0df00593          	li	a1,223
ffffffffc0201568:	00005517          	auipc	a0,0x5
ffffffffc020156c:	13050513          	addi	a0,a0,304 # ffffffffc0206698 <commands+0x808>
ffffffffc0201570:	edffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc0201574:	00005697          	auipc	a3,0x5
ffffffffc0201578:	39468693          	addi	a3,a3,916 # ffffffffc0206908 <commands+0xa78>
ffffffffc020157c:	00005617          	auipc	a2,0x5
ffffffffc0201580:	10460613          	addi	a2,a2,260 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201584:	0de00593          	li	a1,222
ffffffffc0201588:	00005517          	auipc	a0,0x5
ffffffffc020158c:	11050513          	addi	a0,a0,272 # ffffffffc0206698 <commands+0x808>
ffffffffc0201590:	ebffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 + 2 == p1);
ffffffffc0201594:	00005697          	auipc	a3,0x5
ffffffffc0201598:	36468693          	addi	a3,a3,868 # ffffffffc02068f8 <commands+0xa68>
ffffffffc020159c:	00005617          	auipc	a2,0x5
ffffffffc02015a0:	0e460613          	addi	a2,a2,228 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02015a4:	0d900593          	li	a1,217
ffffffffc02015a8:	00005517          	auipc	a0,0x5
ffffffffc02015ac:	0f050513          	addi	a0,a0,240 # ffffffffc0206698 <commands+0x808>
ffffffffc02015b0:	e9ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc02015b4:	00005697          	auipc	a3,0x5
ffffffffc02015b8:	24468693          	addi	a3,a3,580 # ffffffffc02067f8 <commands+0x968>
ffffffffc02015bc:	00005617          	auipc	a2,0x5
ffffffffc02015c0:	0c460613          	addi	a2,a2,196 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02015c4:	0d800593          	li	a1,216
ffffffffc02015c8:	00005517          	auipc	a0,0x5
ffffffffc02015cc:	0d050513          	addi	a0,a0,208 # ffffffffc0206698 <commands+0x808>
ffffffffc02015d0:	e7ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc02015d4:	00005697          	auipc	a3,0x5
ffffffffc02015d8:	30468693          	addi	a3,a3,772 # ffffffffc02068d8 <commands+0xa48>
ffffffffc02015dc:	00005617          	auipc	a2,0x5
ffffffffc02015e0:	0a460613          	addi	a2,a2,164 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02015e4:	0d700593          	li	a1,215
ffffffffc02015e8:	00005517          	auipc	a0,0x5
ffffffffc02015ec:	0b050513          	addi	a0,a0,176 # ffffffffc0206698 <commands+0x808>
ffffffffc02015f0:	e5ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc02015f4:	00005697          	auipc	a3,0x5
ffffffffc02015f8:	2b468693          	addi	a3,a3,692 # ffffffffc02068a8 <commands+0xa18>
ffffffffc02015fc:	00005617          	auipc	a2,0x5
ffffffffc0201600:	08460613          	addi	a2,a2,132 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201604:	0d600593          	li	a1,214
ffffffffc0201608:	00005517          	auipc	a0,0x5
ffffffffc020160c:	09050513          	addi	a0,a0,144 # ffffffffc0206698 <commands+0x808>
ffffffffc0201610:	e3ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_pages(4) == NULL);
ffffffffc0201614:	00005697          	auipc	a3,0x5
ffffffffc0201618:	27c68693          	addi	a3,a3,636 # ffffffffc0206890 <commands+0xa00>
ffffffffc020161c:	00005617          	auipc	a2,0x5
ffffffffc0201620:	06460613          	addi	a2,a2,100 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201624:	0d500593          	li	a1,213
ffffffffc0201628:	00005517          	auipc	a0,0x5
ffffffffc020162c:	07050513          	addi	a0,a0,112 # ffffffffc0206698 <commands+0x808>
ffffffffc0201630:	e1ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201634:	00005697          	auipc	a3,0x5
ffffffffc0201638:	1c468693          	addi	a3,a3,452 # ffffffffc02067f8 <commands+0x968>
ffffffffc020163c:	00005617          	auipc	a2,0x5
ffffffffc0201640:	04460613          	addi	a2,a2,68 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201644:	0cf00593          	li	a1,207
ffffffffc0201648:	00005517          	auipc	a0,0x5
ffffffffc020164c:	05050513          	addi	a0,a0,80 # ffffffffc0206698 <commands+0x808>
ffffffffc0201650:	dfffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(!PageProperty(p0));
ffffffffc0201654:	00005697          	auipc	a3,0x5
ffffffffc0201658:	22468693          	addi	a3,a3,548 # ffffffffc0206878 <commands+0x9e8>
ffffffffc020165c:	00005617          	auipc	a2,0x5
ffffffffc0201660:	02460613          	addi	a2,a2,36 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201664:	0ca00593          	li	a1,202
ffffffffc0201668:	00005517          	auipc	a0,0x5
ffffffffc020166c:	03050513          	addi	a0,a0,48 # ffffffffc0206698 <commands+0x808>
ffffffffc0201670:	ddffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc0201674:	00005697          	auipc	a3,0x5
ffffffffc0201678:	32468693          	addi	a3,a3,804 # ffffffffc0206998 <commands+0xb08>
ffffffffc020167c:	00005617          	auipc	a2,0x5
ffffffffc0201680:	00460613          	addi	a2,a2,4 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201684:	0e800593          	li	a1,232
ffffffffc0201688:	00005517          	auipc	a0,0x5
ffffffffc020168c:	01050513          	addi	a0,a0,16 # ffffffffc0206698 <commands+0x808>
ffffffffc0201690:	dbffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(total == 0);
ffffffffc0201694:	00005697          	auipc	a3,0x5
ffffffffc0201698:	33468693          	addi	a3,a3,820 # ffffffffc02069c8 <commands+0xb38>
ffffffffc020169c:	00005617          	auipc	a2,0x5
ffffffffc02016a0:	fe460613          	addi	a2,a2,-28 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02016a4:	0f800593          	li	a1,248
ffffffffc02016a8:	00005517          	auipc	a0,0x5
ffffffffc02016ac:	ff050513          	addi	a0,a0,-16 # ffffffffc0206698 <commands+0x808>
ffffffffc02016b0:	d9ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(total == nr_free_pages());
ffffffffc02016b4:	00005697          	auipc	a3,0x5
ffffffffc02016b8:	ffc68693          	addi	a3,a3,-4 # ffffffffc02066b0 <commands+0x820>
ffffffffc02016bc:	00005617          	auipc	a2,0x5
ffffffffc02016c0:	fc460613          	addi	a2,a2,-60 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02016c4:	0c400593          	li	a1,196
ffffffffc02016c8:	00005517          	auipc	a0,0x5
ffffffffc02016cc:	fd050513          	addi	a0,a0,-48 # ffffffffc0206698 <commands+0x808>
ffffffffc02016d0:	d7ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc02016d4:	00005697          	auipc	a3,0x5
ffffffffc02016d8:	01c68693          	addi	a3,a3,28 # ffffffffc02066f0 <commands+0x860>
ffffffffc02016dc:	00005617          	auipc	a2,0x5
ffffffffc02016e0:	fa460613          	addi	a2,a2,-92 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02016e4:	08900593          	li	a1,137
ffffffffc02016e8:	00005517          	auipc	a0,0x5
ffffffffc02016ec:	fb050513          	addi	a0,a0,-80 # ffffffffc0206698 <commands+0x808>
ffffffffc02016f0:	d5ffe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02016f4 <default_free_pages>:
default_free_pages(struct Page *base, size_t n) {
ffffffffc02016f4:	1141                	addi	sp,sp,-16
ffffffffc02016f6:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc02016f8:	14058463          	beqz	a1,ffffffffc0201840 <default_free_pages+0x14c>
    for (; p != base + n; p ++) {
ffffffffc02016fc:	00659693          	slli	a3,a1,0x6
ffffffffc0201700:	96aa                	add	a3,a3,a0
ffffffffc0201702:	87aa                	mv	a5,a0
ffffffffc0201704:	02d50263          	beq	a0,a3,ffffffffc0201728 <default_free_pages+0x34>
ffffffffc0201708:	6798                	ld	a4,8(a5)
ffffffffc020170a:	8b05                	andi	a4,a4,1
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc020170c:	10071a63          	bnez	a4,ffffffffc0201820 <default_free_pages+0x12c>
ffffffffc0201710:	6798                	ld	a4,8(a5)
ffffffffc0201712:	8b09                	andi	a4,a4,2
ffffffffc0201714:	10071663          	bnez	a4,ffffffffc0201820 <default_free_pages+0x12c>
        p->flags = 0;
ffffffffc0201718:	0007b423          	sd	zero,8(a5)
}

static inline void
set_page_ref(struct Page *page, int val)
{
    page->ref = val;
ffffffffc020171c:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p ++) {
ffffffffc0201720:	04078793          	addi	a5,a5,64
ffffffffc0201724:	fed792e3          	bne	a5,a3,ffffffffc0201708 <default_free_pages+0x14>
    base->property = n;
ffffffffc0201728:	2581                	sext.w	a1,a1
ffffffffc020172a:	c90c                	sw	a1,16(a0)
    SetPageProperty(base);
ffffffffc020172c:	00850893          	addi	a7,a0,8
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201730:	4789                	li	a5,2
ffffffffc0201732:	40f8b02f          	amoor.d	zero,a5,(a7)
    nr_free += n;
ffffffffc0201736:	000c5697          	auipc	a3,0xc5
ffffffffc020173a:	1da68693          	addi	a3,a3,474 # ffffffffc02c6910 <free_area>
ffffffffc020173e:	4a98                	lw	a4,16(a3)
    return list->next == list;
ffffffffc0201740:	669c                	ld	a5,8(a3)
        list_add(&free_list, &(base->page_link));
ffffffffc0201742:	01850613          	addi	a2,a0,24
    nr_free += n;
ffffffffc0201746:	9db9                	addw	a1,a1,a4
ffffffffc0201748:	ca8c                	sw	a1,16(a3)
    if (list_empty(&free_list)) {
ffffffffc020174a:	0ad78463          	beq	a5,a3,ffffffffc02017f2 <default_free_pages+0xfe>
            struct Page* page = le2page(le, page_link);
ffffffffc020174e:	fe878713          	addi	a4,a5,-24
ffffffffc0201752:	0006b803          	ld	a6,0(a3)
    if (list_empty(&free_list)) {
ffffffffc0201756:	4581                	li	a1,0
            if (base < page) {
ffffffffc0201758:	00e56a63          	bltu	a0,a4,ffffffffc020176c <default_free_pages+0x78>
    return listelm->next;
ffffffffc020175c:	6798                	ld	a4,8(a5)
            } else if (list_next(le) == &free_list) {
ffffffffc020175e:	04d70c63          	beq	a4,a3,ffffffffc02017b6 <default_free_pages+0xc2>
    for (; p != base + n; p ++) {
ffffffffc0201762:	87ba                	mv	a5,a4
            struct Page* page = le2page(le, page_link);
ffffffffc0201764:	fe878713          	addi	a4,a5,-24
            if (base < page) {
ffffffffc0201768:	fee57ae3          	bgeu	a0,a4,ffffffffc020175c <default_free_pages+0x68>
ffffffffc020176c:	c199                	beqz	a1,ffffffffc0201772 <default_free_pages+0x7e>
ffffffffc020176e:	0106b023          	sd	a6,0(a3)
    __list_add(elm, listelm->prev, listelm);
ffffffffc0201772:	6398                	ld	a4,0(a5)
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_add(list_entry_t *elm, list_entry_t *prev, list_entry_t *next) {
    prev->next = next->prev = elm;
ffffffffc0201774:	e390                	sd	a2,0(a5)
ffffffffc0201776:	e710                	sd	a2,8(a4)
    elm->next = next;
ffffffffc0201778:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc020177a:	ed18                	sd	a4,24(a0)
    if (le != &free_list) {
ffffffffc020177c:	00d70d63          	beq	a4,a3,ffffffffc0201796 <default_free_pages+0xa2>
        if (p + p->property == base) {
ffffffffc0201780:	ff872583          	lw	a1,-8(a4)
        p = le2page(le, page_link);
ffffffffc0201784:	fe870613          	addi	a2,a4,-24
        if (p + p->property == base) {
ffffffffc0201788:	02059813          	slli	a6,a1,0x20
ffffffffc020178c:	01a85793          	srli	a5,a6,0x1a
ffffffffc0201790:	97b2                	add	a5,a5,a2
ffffffffc0201792:	02f50c63          	beq	a0,a5,ffffffffc02017ca <default_free_pages+0xd6>
    return listelm->next;
ffffffffc0201796:	711c                	ld	a5,32(a0)
    if (le != &free_list) {
ffffffffc0201798:	00d78c63          	beq	a5,a3,ffffffffc02017b0 <default_free_pages+0xbc>
        if (base + base->property == p) {
ffffffffc020179c:	4910                	lw	a2,16(a0)
        p = le2page(le, page_link);
ffffffffc020179e:	fe878693          	addi	a3,a5,-24
        if (base + base->property == p) {
ffffffffc02017a2:	02061593          	slli	a1,a2,0x20
ffffffffc02017a6:	01a5d713          	srli	a4,a1,0x1a
ffffffffc02017aa:	972a                	add	a4,a4,a0
ffffffffc02017ac:	04e68a63          	beq	a3,a4,ffffffffc0201800 <default_free_pages+0x10c>
}
ffffffffc02017b0:	60a2                	ld	ra,8(sp)
ffffffffc02017b2:	0141                	addi	sp,sp,16
ffffffffc02017b4:	8082                	ret
    prev->next = next->prev = elm;
ffffffffc02017b6:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc02017b8:	f114                	sd	a3,32(a0)
    return listelm->next;
ffffffffc02017ba:	6798                	ld	a4,8(a5)
    elm->prev = prev;
ffffffffc02017bc:	ed1c                	sd	a5,24(a0)
        while ((le = list_next(le)) != &free_list) {
ffffffffc02017be:	02d70763          	beq	a4,a3,ffffffffc02017ec <default_free_pages+0xf8>
    prev->next = next->prev = elm;
ffffffffc02017c2:	8832                	mv	a6,a2
ffffffffc02017c4:	4585                	li	a1,1
    for (; p != base + n; p ++) {
ffffffffc02017c6:	87ba                	mv	a5,a4
ffffffffc02017c8:	bf71                	j	ffffffffc0201764 <default_free_pages+0x70>
            p->property += base->property;
ffffffffc02017ca:	491c                	lw	a5,16(a0)
ffffffffc02017cc:	9dbd                	addw	a1,a1,a5
ffffffffc02017ce:	feb72c23          	sw	a1,-8(a4)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc02017d2:	57f5                	li	a5,-3
ffffffffc02017d4:	60f8b02f          	amoand.d	zero,a5,(a7)
    __list_del(listelm->prev, listelm->next);
ffffffffc02017d8:	01853803          	ld	a6,24(a0)
ffffffffc02017dc:	710c                	ld	a1,32(a0)
            base = p;
ffffffffc02017de:	8532                	mv	a0,a2
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_del(list_entry_t *prev, list_entry_t *next) {
    prev->next = next;
ffffffffc02017e0:	00b83423          	sd	a1,8(a6)
    return listelm->next;
ffffffffc02017e4:	671c                	ld	a5,8(a4)
    next->prev = prev;
ffffffffc02017e6:	0105b023          	sd	a6,0(a1)
ffffffffc02017ea:	b77d                	j	ffffffffc0201798 <default_free_pages+0xa4>
ffffffffc02017ec:	e290                	sd	a2,0(a3)
        while ((le = list_next(le)) != &free_list) {
ffffffffc02017ee:	873e                	mv	a4,a5
ffffffffc02017f0:	bf41                	j	ffffffffc0201780 <default_free_pages+0x8c>
}
ffffffffc02017f2:	60a2                	ld	ra,8(sp)
    prev->next = next->prev = elm;
ffffffffc02017f4:	e390                	sd	a2,0(a5)
ffffffffc02017f6:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc02017f8:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc02017fa:	ed1c                	sd	a5,24(a0)
ffffffffc02017fc:	0141                	addi	sp,sp,16
ffffffffc02017fe:	8082                	ret
            base->property += p->property;
ffffffffc0201800:	ff87a703          	lw	a4,-8(a5)
ffffffffc0201804:	ff078693          	addi	a3,a5,-16
ffffffffc0201808:	9e39                	addw	a2,a2,a4
ffffffffc020180a:	c910                	sw	a2,16(a0)
ffffffffc020180c:	5775                	li	a4,-3
ffffffffc020180e:	60e6b02f          	amoand.d	zero,a4,(a3)
    __list_del(listelm->prev, listelm->next);
ffffffffc0201812:	6398                	ld	a4,0(a5)
ffffffffc0201814:	679c                	ld	a5,8(a5)
}
ffffffffc0201816:	60a2                	ld	ra,8(sp)
    prev->next = next;
ffffffffc0201818:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc020181a:	e398                	sd	a4,0(a5)
ffffffffc020181c:	0141                	addi	sp,sp,16
ffffffffc020181e:	8082                	ret
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc0201820:	00005697          	auipc	a3,0x5
ffffffffc0201824:	1c068693          	addi	a3,a3,448 # ffffffffc02069e0 <commands+0xb50>
ffffffffc0201828:	00005617          	auipc	a2,0x5
ffffffffc020182c:	e5860613          	addi	a2,a2,-424 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201830:	05100593          	li	a1,81
ffffffffc0201834:	00005517          	auipc	a0,0x5
ffffffffc0201838:	e6450513          	addi	a0,a0,-412 # ffffffffc0206698 <commands+0x808>
ffffffffc020183c:	c13fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(n > 0);
ffffffffc0201840:	00005697          	auipc	a3,0x5
ffffffffc0201844:	19868693          	addi	a3,a3,408 # ffffffffc02069d8 <commands+0xb48>
ffffffffc0201848:	00005617          	auipc	a2,0x5
ffffffffc020184c:	e3860613          	addi	a2,a2,-456 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201850:	04e00593          	li	a1,78
ffffffffc0201854:	00005517          	auipc	a0,0x5
ffffffffc0201858:	e4450513          	addi	a0,a0,-444 # ffffffffc0206698 <commands+0x808>
ffffffffc020185c:	bf3fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201860 <default_alloc_pages>:
    assert(n > 0);
ffffffffc0201860:	c941                	beqz	a0,ffffffffc02018f0 <default_alloc_pages+0x90>
    if (n > nr_free) {
ffffffffc0201862:	000c5597          	auipc	a1,0xc5
ffffffffc0201866:	0ae58593          	addi	a1,a1,174 # ffffffffc02c6910 <free_area>
ffffffffc020186a:	0105a803          	lw	a6,16(a1)
ffffffffc020186e:	872a                	mv	a4,a0
ffffffffc0201870:	02081793          	slli	a5,a6,0x20
ffffffffc0201874:	9381                	srli	a5,a5,0x20
ffffffffc0201876:	00a7ee63          	bltu	a5,a0,ffffffffc0201892 <default_alloc_pages+0x32>
    list_entry_t *le = &free_list;
ffffffffc020187a:	87ae                	mv	a5,a1
ffffffffc020187c:	a801                	j	ffffffffc020188c <default_alloc_pages+0x2c>
        if (p->property >= n) {
ffffffffc020187e:	ff87a683          	lw	a3,-8(a5)
ffffffffc0201882:	02069613          	slli	a2,a3,0x20
ffffffffc0201886:	9201                	srli	a2,a2,0x20
ffffffffc0201888:	00e67763          	bgeu	a2,a4,ffffffffc0201896 <default_alloc_pages+0x36>
    return listelm->next;
ffffffffc020188c:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != &free_list) {
ffffffffc020188e:	feb798e3          	bne	a5,a1,ffffffffc020187e <default_alloc_pages+0x1e>
        return NULL;
ffffffffc0201892:	4501                	li	a0,0
}
ffffffffc0201894:	8082                	ret
    return listelm->prev;
ffffffffc0201896:	0007b883          	ld	a7,0(a5)
    __list_del(listelm->prev, listelm->next);
ffffffffc020189a:	0087b303          	ld	t1,8(a5)
        struct Page *p = le2page(le, page_link);
ffffffffc020189e:	fe878513          	addi	a0,a5,-24
            p->property = page->property - n;
ffffffffc02018a2:	00070e1b          	sext.w	t3,a4
    prev->next = next;
ffffffffc02018a6:	0068b423          	sd	t1,8(a7)
    next->prev = prev;
ffffffffc02018aa:	01133023          	sd	a7,0(t1)
        if (page->property > n) {
ffffffffc02018ae:	02c77863          	bgeu	a4,a2,ffffffffc02018de <default_alloc_pages+0x7e>
            struct Page *p = page + n;
ffffffffc02018b2:	071a                	slli	a4,a4,0x6
ffffffffc02018b4:	972a                	add	a4,a4,a0
            p->property = page->property - n;
ffffffffc02018b6:	41c686bb          	subw	a3,a3,t3
ffffffffc02018ba:	cb14                	sw	a3,16(a4)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc02018bc:	00870613          	addi	a2,a4,8
ffffffffc02018c0:	4689                	li	a3,2
ffffffffc02018c2:	40d6302f          	amoor.d	zero,a3,(a2)
    __list_add(elm, listelm, listelm->next);
ffffffffc02018c6:	0088b683          	ld	a3,8(a7)
            list_add(prev, &(p->page_link));
ffffffffc02018ca:	01870613          	addi	a2,a4,24
        nr_free -= n;
ffffffffc02018ce:	0105a803          	lw	a6,16(a1)
    prev->next = next->prev = elm;
ffffffffc02018d2:	e290                	sd	a2,0(a3)
ffffffffc02018d4:	00c8b423          	sd	a2,8(a7)
    elm->next = next;
ffffffffc02018d8:	f314                	sd	a3,32(a4)
    elm->prev = prev;
ffffffffc02018da:	01173c23          	sd	a7,24(a4)
ffffffffc02018de:	41c8083b          	subw	a6,a6,t3
ffffffffc02018e2:	0105a823          	sw	a6,16(a1)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc02018e6:	5775                	li	a4,-3
ffffffffc02018e8:	17c1                	addi	a5,a5,-16
ffffffffc02018ea:	60e7b02f          	amoand.d	zero,a4,(a5)
}
ffffffffc02018ee:	8082                	ret
default_alloc_pages(size_t n) {
ffffffffc02018f0:	1141                	addi	sp,sp,-16
    assert(n > 0);
ffffffffc02018f2:	00005697          	auipc	a3,0x5
ffffffffc02018f6:	0e668693          	addi	a3,a3,230 # ffffffffc02069d8 <commands+0xb48>
ffffffffc02018fa:	00005617          	auipc	a2,0x5
ffffffffc02018fe:	d8660613          	addi	a2,a2,-634 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201902:	03000593          	li	a1,48
ffffffffc0201906:	00005517          	auipc	a0,0x5
ffffffffc020190a:	d9250513          	addi	a0,a0,-622 # ffffffffc0206698 <commands+0x808>
default_alloc_pages(size_t n) {
ffffffffc020190e:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0201910:	b3ffe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201914 <default_init_memmap>:
default_init_memmap(struct Page *base, size_t n) {
ffffffffc0201914:	1141                	addi	sp,sp,-16
ffffffffc0201916:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0201918:	c5e9                	beqz	a1,ffffffffc02019e2 <default_init_memmap+0xce>
    for (; p != base + n; p ++) {
ffffffffc020191a:	00659693          	slli	a3,a1,0x6
ffffffffc020191e:	96aa                	add	a3,a3,a0
ffffffffc0201920:	87aa                	mv	a5,a0
ffffffffc0201922:	00d50f63          	beq	a0,a3,ffffffffc0201940 <default_init_memmap+0x2c>
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0201926:	6798                	ld	a4,8(a5)
ffffffffc0201928:	8b05                	andi	a4,a4,1
        assert(PageReserved(p));
ffffffffc020192a:	cf49                	beqz	a4,ffffffffc02019c4 <default_init_memmap+0xb0>
        p->flags = p->property = 0;
ffffffffc020192c:	0007a823          	sw	zero,16(a5)
ffffffffc0201930:	0007b423          	sd	zero,8(a5)
ffffffffc0201934:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p ++) {
ffffffffc0201938:	04078793          	addi	a5,a5,64
ffffffffc020193c:	fed795e3          	bne	a5,a3,ffffffffc0201926 <default_init_memmap+0x12>
    base->property = n;
ffffffffc0201940:	2581                	sext.w	a1,a1
ffffffffc0201942:	c90c                	sw	a1,16(a0)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201944:	4789                	li	a5,2
ffffffffc0201946:	00850713          	addi	a4,a0,8
ffffffffc020194a:	40f7302f          	amoor.d	zero,a5,(a4)
    nr_free += n;
ffffffffc020194e:	000c5697          	auipc	a3,0xc5
ffffffffc0201952:	fc268693          	addi	a3,a3,-62 # ffffffffc02c6910 <free_area>
ffffffffc0201956:	4a98                	lw	a4,16(a3)
    return list->next == list;
ffffffffc0201958:	669c                	ld	a5,8(a3)
        list_add(&free_list, &(base->page_link));
ffffffffc020195a:	01850613          	addi	a2,a0,24
    nr_free += n;
ffffffffc020195e:	9db9                	addw	a1,a1,a4
ffffffffc0201960:	ca8c                	sw	a1,16(a3)
    if (list_empty(&free_list)) {
ffffffffc0201962:	04d78a63          	beq	a5,a3,ffffffffc02019b6 <default_init_memmap+0xa2>
            struct Page* page = le2page(le, page_link);
ffffffffc0201966:	fe878713          	addi	a4,a5,-24
ffffffffc020196a:	0006b803          	ld	a6,0(a3)
    if (list_empty(&free_list)) {
ffffffffc020196e:	4581                	li	a1,0
            if (base < page) {
ffffffffc0201970:	00e56a63          	bltu	a0,a4,ffffffffc0201984 <default_init_memmap+0x70>
    return listelm->next;
ffffffffc0201974:	6798                	ld	a4,8(a5)
            } else if (list_next(le) == &free_list) {
ffffffffc0201976:	02d70263          	beq	a4,a3,ffffffffc020199a <default_init_memmap+0x86>
    for (; p != base + n; p ++) {
ffffffffc020197a:	87ba                	mv	a5,a4
            struct Page* page = le2page(le, page_link);
ffffffffc020197c:	fe878713          	addi	a4,a5,-24
            if (base < page) {
ffffffffc0201980:	fee57ae3          	bgeu	a0,a4,ffffffffc0201974 <default_init_memmap+0x60>
ffffffffc0201984:	c199                	beqz	a1,ffffffffc020198a <default_init_memmap+0x76>
ffffffffc0201986:	0106b023          	sd	a6,0(a3)
    __list_add(elm, listelm->prev, listelm);
ffffffffc020198a:	6398                	ld	a4,0(a5)
}
ffffffffc020198c:	60a2                	ld	ra,8(sp)
    prev->next = next->prev = elm;
ffffffffc020198e:	e390                	sd	a2,0(a5)
ffffffffc0201990:	e710                	sd	a2,8(a4)
    elm->next = next;
ffffffffc0201992:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc0201994:	ed18                	sd	a4,24(a0)
ffffffffc0201996:	0141                	addi	sp,sp,16
ffffffffc0201998:	8082                	ret
    prev->next = next->prev = elm;
ffffffffc020199a:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc020199c:	f114                	sd	a3,32(a0)
    return listelm->next;
ffffffffc020199e:	6798                	ld	a4,8(a5)
    elm->prev = prev;
ffffffffc02019a0:	ed1c                	sd	a5,24(a0)
        while ((le = list_next(le)) != &free_list) {
ffffffffc02019a2:	00d70663          	beq	a4,a3,ffffffffc02019ae <default_init_memmap+0x9a>
    prev->next = next->prev = elm;
ffffffffc02019a6:	8832                	mv	a6,a2
ffffffffc02019a8:	4585                	li	a1,1
    for (; p != base + n; p ++) {
ffffffffc02019aa:	87ba                	mv	a5,a4
ffffffffc02019ac:	bfc1                	j	ffffffffc020197c <default_init_memmap+0x68>
}
ffffffffc02019ae:	60a2                	ld	ra,8(sp)
ffffffffc02019b0:	e290                	sd	a2,0(a3)
ffffffffc02019b2:	0141                	addi	sp,sp,16
ffffffffc02019b4:	8082                	ret
ffffffffc02019b6:	60a2                	ld	ra,8(sp)
ffffffffc02019b8:	e390                	sd	a2,0(a5)
ffffffffc02019ba:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc02019bc:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc02019be:	ed1c                	sd	a5,24(a0)
ffffffffc02019c0:	0141                	addi	sp,sp,16
ffffffffc02019c2:	8082                	ret
        assert(PageReserved(p));
ffffffffc02019c4:	00005697          	auipc	a3,0x5
ffffffffc02019c8:	04468693          	addi	a3,a3,68 # ffffffffc0206a08 <commands+0xb78>
ffffffffc02019cc:	00005617          	auipc	a2,0x5
ffffffffc02019d0:	cb460613          	addi	a2,a2,-844 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02019d4:	45dd                	li	a1,23
ffffffffc02019d6:	00005517          	auipc	a0,0x5
ffffffffc02019da:	cc250513          	addi	a0,a0,-830 # ffffffffc0206698 <commands+0x808>
ffffffffc02019de:	a71fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(n > 0);
ffffffffc02019e2:	00005697          	auipc	a3,0x5
ffffffffc02019e6:	ff668693          	addi	a3,a3,-10 # ffffffffc02069d8 <commands+0xb48>
ffffffffc02019ea:	00005617          	auipc	a2,0x5
ffffffffc02019ee:	c9660613          	addi	a2,a2,-874 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02019f2:	45d1                	li	a1,20
ffffffffc02019f4:	00005517          	auipc	a0,0x5
ffffffffc02019f8:	ca450513          	addi	a0,a0,-860 # ffffffffc0206698 <commands+0x808>
ffffffffc02019fc:	a53fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201a00 <slob_free>:
static void slob_free(void* block, int size)
{
	slob_t* cur, * b = (slob_t*)block;
	unsigned long flags;

	if (!block)
ffffffffc0201a00:	12050e63          	beqz	a0,ffffffffc0201b3c <slob_free+0x13c>
{
ffffffffc0201a04:	1101                	addi	sp,sp,-32
ffffffffc0201a06:	e822                	sd	s0,16(sp)
ffffffffc0201a08:	e426                	sd	s1,8(sp)
ffffffffc0201a0a:	ec06                	sd	ra,24(sp)
ffffffffc0201a0c:	e04a                	sd	s2,0(sp)
ffffffffc0201a0e:	842a                	mv	s0,a0
ffffffffc0201a10:	84ae                	mv	s1,a1
		return;

	if (size)
ffffffffc0201a12:	edad                	bnez	a1,ffffffffc0201a8c <slob_free+0x8c>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201a14:	100027f3          	csrr	a5,sstatus
ffffffffc0201a18:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0201a1a:	4901                	li	s2,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201a1c:	e3c9                	bnez	a5,ffffffffc0201a9e <slob_free+0x9e>
		b->units = SLOB_UNITS(size);

	spin_lock_irqsave(&slob_lock, flags);

	// 找到空闲块在循环链表中的插入位置。
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc0201a1e:	000c5617          	auipc	a2,0xc5
ffffffffc0201a22:	ae260613          	addi	a2,a2,-1310 # ffffffffc02c6500 <slobfree>
ffffffffc0201a26:	621c                	ld	a5,0(a2)
ffffffffc0201a28:	873e                	mv	a4,a5
ffffffffc0201a2a:	679c                	ld	a5,8(a5)
ffffffffc0201a2c:	04877563          	bgeu	a4,s0,ffffffffc0201a76 <slob_free+0x76>
ffffffffc0201a30:	00f46463          	bltu	s0,a5,ffffffffc0201a38 <slob_free+0x38>
	{
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0201a34:	fef76ae3          	bltu	a4,a5,ffffffffc0201a28 <slob_free+0x28>
			break;
	}

	// 只合并位于同一个物理页中的相邻空闲块。
	if (b + b->units == cur->next &&
ffffffffc0201a38:	400c                	lw	a1,0(s0)
ffffffffc0201a3a:	00459693          	slli	a3,a1,0x4
ffffffffc0201a3e:	96a2                	add	a3,a3,s0
ffffffffc0201a40:	08d78063          	beq	a5,a3,ffffffffc0201ac0 <slob_free+0xc0>
		b->units += cur->next->units;
		b->next = cur->next->next;
	}
	else
	{
		b->next = cur->next;
ffffffffc0201a44:	e41c                	sd	a5,8(s0)
	}

	if (cur + cur->units == b &&
ffffffffc0201a46:	4314                	lw	a3,0(a4)
ffffffffc0201a48:	00469793          	slli	a5,a3,0x4
ffffffffc0201a4c:	97ba                	add	a5,a5,a4
ffffffffc0201a4e:	04f40c63          	beq	s0,a5,ffffffffc0201aa6 <slob_free+0xa6>
		cur->next = b->next;
		b = cur;
	}
	else
	{
		cur->next = b;
ffffffffc0201a52:	e700                	sd	s0,8(a4)
	}

	// size == PAGE_SIZE 表示分配器刚拿到新页，要留给接下来的分配。
	// 释放小块后，如果整页已经空闲，就交还给物理页分配器。
	if (size != PAGE_SIZE && b->units == PAGE_SIZE / SLOB_UNIT &&
ffffffffc0201a54:	6785                	lui	a5,0x1
ffffffffc0201a56:	00f48763          	beq	s1,a5,ffffffffc0201a64 <slob_free+0x64>
ffffffffc0201a5a:	400c                	lw	a1,0(s0)
ffffffffc0201a5c:	10000693          	li	a3,256
ffffffffc0201a60:	08d58363          	beq	a1,a3,ffffffffc0201ae6 <slob_free+0xe6>
		slobfree = prev;
		__slob_free_pages(b, 0);
	}
	else
	{
		slobfree = cur;
ffffffffc0201a64:	e218                	sd	a4,0(a2)
    if (flag)
ffffffffc0201a66:	06091963          	bnez	s2,ffffffffc0201ad8 <slob_free+0xd8>
	}

	spin_unlock_irqrestore(&slob_lock, flags);
}
ffffffffc0201a6a:	60e2                	ld	ra,24(sp)
ffffffffc0201a6c:	6442                	ld	s0,16(sp)
ffffffffc0201a6e:	64a2                	ld	s1,8(sp)
ffffffffc0201a70:	6902                	ld	s2,0(sp)
ffffffffc0201a72:	6105                	addi	sp,sp,32
ffffffffc0201a74:	8082                	ret
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0201a76:	faf769e3          	bltu	a4,a5,ffffffffc0201a28 <slob_free+0x28>
ffffffffc0201a7a:	faf477e3          	bgeu	s0,a5,ffffffffc0201a28 <slob_free+0x28>
	if (b + b->units == cur->next &&
ffffffffc0201a7e:	400c                	lw	a1,0(s0)
ffffffffc0201a80:	00459693          	slli	a3,a1,0x4
ffffffffc0201a84:	96a2                	add	a3,a3,s0
ffffffffc0201a86:	fad79fe3          	bne	a5,a3,ffffffffc0201a44 <slob_free+0x44>
ffffffffc0201a8a:	a81d                	j	ffffffffc0201ac0 <slob_free+0xc0>
		b->units = SLOB_UNITS(size);
ffffffffc0201a8c:	00f5879b          	addiw	a5,a1,15
ffffffffc0201a90:	8391                	srli	a5,a5,0x4
ffffffffc0201a92:	c11c                	sw	a5,0(a0)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201a94:	100027f3          	csrr	a5,sstatus
ffffffffc0201a98:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0201a9a:	4901                	li	s2,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201a9c:	d3c9                	beqz	a5,ffffffffc0201a1e <slob_free+0x1e>
        intr_disable();
ffffffffc0201a9e:	ed7fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc0201aa2:	4905                	li	s2,1
ffffffffc0201aa4:	bfad                	j	ffffffffc0201a1e <slob_free+0x1e>
		ROUNDDOWN((uintptr_t)cur, PAGE_SIZE) ==
ffffffffc0201aa6:	77fd                	lui	a5,0xfffff
ffffffffc0201aa8:	00f775b3          	and	a1,a4,a5
		ROUNDDOWN((uintptr_t)b, PAGE_SIZE))
ffffffffc0201aac:	8fe1                	and	a5,a5,s0
	if (cur + cur->units == b &&
ffffffffc0201aae:	faf592e3          	bne	a1,a5,ffffffffc0201a52 <slob_free+0x52>
		cur->units += b->units;
ffffffffc0201ab2:	401c                	lw	a5,0(s0)
		cur->next = b->next;
ffffffffc0201ab4:	640c                	ld	a1,8(s0)
		b = cur;
ffffffffc0201ab6:	843a                	mv	s0,a4
		cur->units += b->units;
ffffffffc0201ab8:	9ebd                	addw	a3,a3,a5
ffffffffc0201aba:	c314                	sw	a3,0(a4)
		cur->next = b->next;
ffffffffc0201abc:	e70c                	sd	a1,8(a4)
		b = cur;
ffffffffc0201abe:	bf59                	j	ffffffffc0201a54 <slob_free+0x54>
		ROUNDDOWN((uintptr_t)b, PAGE_SIZE) ==
ffffffffc0201ac0:	76fd                	lui	a3,0xfffff
ffffffffc0201ac2:	00d47533          	and	a0,s0,a3
		ROUNDDOWN((uintptr_t)cur->next, PAGE_SIZE))
ffffffffc0201ac6:	8efd                	and	a3,a3,a5
	if (b + b->units == cur->next &&
ffffffffc0201ac8:	f6d51ee3          	bne	a0,a3,ffffffffc0201a44 <slob_free+0x44>
		b->units += cur->next->units;
ffffffffc0201acc:	4394                	lw	a3,0(a5)
		b->next = cur->next->next;
ffffffffc0201ace:	679c                	ld	a5,8(a5)
		b->units += cur->next->units;
ffffffffc0201ad0:	9db5                	addw	a1,a1,a3
ffffffffc0201ad2:	c00c                	sw	a1,0(s0)
		b->next = cur->next->next;
ffffffffc0201ad4:	e41c                	sd	a5,8(s0)
ffffffffc0201ad6:	bf85                	j	ffffffffc0201a46 <slob_free+0x46>
}
ffffffffc0201ad8:	6442                	ld	s0,16(sp)
ffffffffc0201ada:	60e2                	ld	ra,24(sp)
ffffffffc0201adc:	64a2                	ld	s1,8(sp)
ffffffffc0201ade:	6902                	ld	s2,0(sp)
ffffffffc0201ae0:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0201ae2:	e8dfe06f          	j	ffffffffc020096e <intr_enable>
		(uintptr_t)b % PAGE_SIZE == 0)
ffffffffc0201ae6:	17fd                	addi	a5,a5,-1
ffffffffc0201ae8:	8fe1                	and	a5,a5,s0
	if (size != PAGE_SIZE && b->units == PAGE_SIZE / SLOB_UNIT &&
ffffffffc0201aea:	ffad                	bnez	a5,ffffffffc0201a64 <slob_free+0x64>
ffffffffc0201aec:	86a2                	mv	a3,s0
		while (prev->next != b)
ffffffffc0201aee:	87b6                	mv	a5,a3
ffffffffc0201af0:	6694                	ld	a3,8(a3)
ffffffffc0201af2:	fe869ee3          	bne	a3,s0,ffffffffc0201aee <slob_free+0xee>
		prev->next = b->next;
ffffffffc0201af6:	668c                	ld	a1,8(a3)
		slobfree = prev;
ffffffffc0201af8:	e21c                	sd	a5,0(a2)
    return pa2page(PADDR(kva));
ffffffffc0201afa:	c0200737          	lui	a4,0xc0200
		prev->next = b->next;
ffffffffc0201afe:	e78c                	sd	a1,8(a5)
ffffffffc0201b00:	02e6ef63          	bltu	a3,a4,ffffffffc0201b3e <slob_free+0x13e>
ffffffffc0201b04:	000c9797          	auipc	a5,0xc9
ffffffffc0201b08:	e947b783          	ld	a5,-364(a5) # ffffffffc02ca998 <va_pa_offset>
ffffffffc0201b0c:	40f687b3          	sub	a5,a3,a5
    if (PPN(pa) >= npage)
ffffffffc0201b10:	83b1                	srli	a5,a5,0xc
ffffffffc0201b12:	000c9717          	auipc	a4,0xc9
ffffffffc0201b16:	e6e73703          	ld	a4,-402(a4) # ffffffffc02ca980 <npage>
ffffffffc0201b1a:	02e7fe63          	bgeu	a5,a4,ffffffffc0201b56 <slob_free+0x156>
    return &pages[PPN(pa) - nbase];
ffffffffc0201b1e:	00006717          	auipc	a4,0x6
ffffffffc0201b22:	09273703          	ld	a4,146(a4) # ffffffffc0207bb0 <nbase>
ffffffffc0201b26:	8f99                	sub	a5,a5,a4
ffffffffc0201b28:	079a                	slli	a5,a5,0x6
	free_pages(kva2page(kva), 1 << order);
ffffffffc0201b2a:	000c9517          	auipc	a0,0xc9
ffffffffc0201b2e:	e5e53503          	ld	a0,-418(a0) # ffffffffc02ca988 <pages>
ffffffffc0201b32:	4585                	li	a1,1
ffffffffc0201b34:	953e                	add	a0,a0,a5
ffffffffc0201b36:	3ce000ef          	jal	ra,ffffffffc0201f04 <free_pages>
}
ffffffffc0201b3a:	b735                	j	ffffffffc0201a66 <slob_free+0x66>
ffffffffc0201b3c:	8082                	ret
    return pa2page(PADDR(kva));
ffffffffc0201b3e:	00005617          	auipc	a2,0x5
ffffffffc0201b42:	f2a60613          	addi	a2,a2,-214 # ffffffffc0206a68 <default_pmm_manager+0x38>
ffffffffc0201b46:	07800593          	li	a1,120
ffffffffc0201b4a:	00005517          	auipc	a0,0x5
ffffffffc0201b4e:	f4650513          	addi	a0,a0,-186 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc0201b52:	8fdfe0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc0201b56:	00005617          	auipc	a2,0x5
ffffffffc0201b5a:	f4a60613          	addi	a2,a2,-182 # ffffffffc0206aa0 <default_pmm_manager+0x70>
ffffffffc0201b5e:	06a00593          	li	a1,106
ffffffffc0201b62:	00005517          	auipc	a0,0x5
ffffffffc0201b66:	f2e50513          	addi	a0,a0,-210 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc0201b6a:	8e5fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201b6e <__slob_get_free_pages.constprop.0>:
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201b6e:	4785                	li	a5,1
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc0201b70:	1141                	addi	sp,sp,-16
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201b72:	00a7953b          	sllw	a0,a5,a0
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc0201b76:	e406                	sd	ra,8(sp)
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201b78:	34e000ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
	if (!page)
ffffffffc0201b7c:	c91d                	beqz	a0,ffffffffc0201bb2 <__slob_get_free_pages.constprop.0+0x44>
    return page - pages + nbase;
ffffffffc0201b7e:	000c9697          	auipc	a3,0xc9
ffffffffc0201b82:	e0a6b683          	ld	a3,-502(a3) # ffffffffc02ca988 <pages>
ffffffffc0201b86:	8d15                	sub	a0,a0,a3
ffffffffc0201b88:	8519                	srai	a0,a0,0x6
ffffffffc0201b8a:	00006697          	auipc	a3,0x6
ffffffffc0201b8e:	0266b683          	ld	a3,38(a3) # ffffffffc0207bb0 <nbase>
ffffffffc0201b92:	9536                	add	a0,a0,a3
    return KADDR(page2pa(page));
ffffffffc0201b94:	00c51793          	slli	a5,a0,0xc
ffffffffc0201b98:	83b1                	srli	a5,a5,0xc
ffffffffc0201b9a:	000c9717          	auipc	a4,0xc9
ffffffffc0201b9e:	de673703          	ld	a4,-538(a4) # ffffffffc02ca980 <npage>
    return page2ppn(page) << PGSHIFT;
ffffffffc0201ba2:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0201ba4:	00e7fa63          	bgeu	a5,a4,ffffffffc0201bb8 <__slob_get_free_pages.constprop.0+0x4a>
ffffffffc0201ba8:	000c9697          	auipc	a3,0xc9
ffffffffc0201bac:	df06b683          	ld	a3,-528(a3) # ffffffffc02ca998 <va_pa_offset>
ffffffffc0201bb0:	9536                	add	a0,a0,a3
}
ffffffffc0201bb2:	60a2                	ld	ra,8(sp)
ffffffffc0201bb4:	0141                	addi	sp,sp,16
ffffffffc0201bb6:	8082                	ret
ffffffffc0201bb8:	86aa                	mv	a3,a0
ffffffffc0201bba:	00005617          	auipc	a2,0x5
ffffffffc0201bbe:	f0660613          	addi	a2,a2,-250 # ffffffffc0206ac0 <default_pmm_manager+0x90>
ffffffffc0201bc2:	07200593          	li	a1,114
ffffffffc0201bc6:	00005517          	auipc	a0,0x5
ffffffffc0201bca:	eca50513          	addi	a0,a0,-310 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc0201bce:	881fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201bd2 <slob_alloc.constprop.0>:
static void *slob_alloc(size_t size, gfp_t gfp, int align)
ffffffffc0201bd2:	1101                	addi	sp,sp,-32
ffffffffc0201bd4:	ec06                	sd	ra,24(sp)
ffffffffc0201bd6:	e822                	sd	s0,16(sp)
ffffffffc0201bd8:	e426                	sd	s1,8(sp)
ffffffffc0201bda:	e04a                	sd	s2,0(sp)
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201bdc:	01050713          	addi	a4,a0,16
ffffffffc0201be0:	6785                	lui	a5,0x1
ffffffffc0201be2:	0cf77363          	bgeu	a4,a5,ffffffffc0201ca8 <slob_alloc.constprop.0+0xd6>
	int delta = 0, units = SLOB_UNITS(size);
ffffffffc0201be6:	00f50493          	addi	s1,a0,15
ffffffffc0201bea:	8091                	srli	s1,s1,0x4
ffffffffc0201bec:	2481                	sext.w	s1,s1
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201bee:	10002673          	csrr	a2,sstatus
ffffffffc0201bf2:	8a09                	andi	a2,a2,2
ffffffffc0201bf4:	e25d                	bnez	a2,ffffffffc0201c9a <slob_alloc.constprop.0+0xc8>
	prev = slobfree;
ffffffffc0201bf6:	000c5917          	auipc	s2,0xc5
ffffffffc0201bfa:	90a90913          	addi	s2,s2,-1782 # ffffffffc02c6500 <slobfree>
ffffffffc0201bfe:	00093683          	ld	a3,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201c02:	669c                	ld	a5,8(a3)
		if (cur->units >= units + delta)
ffffffffc0201c04:	4398                	lw	a4,0(a5)
ffffffffc0201c06:	08975e63          	bge	a4,s1,ffffffffc0201ca2 <slob_alloc.constprop.0+0xd0>
		if (cur == slobfree)
ffffffffc0201c0a:	00f68b63          	beq	a3,a5,ffffffffc0201c20 <slob_alloc.constprop.0+0x4e>
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201c0e:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc0201c10:	4018                	lw	a4,0(s0)
ffffffffc0201c12:	02975a63          	bge	a4,s1,ffffffffc0201c46 <slob_alloc.constprop.0+0x74>
		if (cur == slobfree)
ffffffffc0201c16:	00093683          	ld	a3,0(s2)
ffffffffc0201c1a:	87a2                	mv	a5,s0
ffffffffc0201c1c:	fef699e3          	bne	a3,a5,ffffffffc0201c0e <slob_alloc.constprop.0+0x3c>
    if (flag)
ffffffffc0201c20:	ee31                	bnez	a2,ffffffffc0201c7c <slob_alloc.constprop.0+0xaa>
			cur = (slob_t *)__slob_get_free_page(gfp);
ffffffffc0201c22:	4501                	li	a0,0
ffffffffc0201c24:	f4bff0ef          	jal	ra,ffffffffc0201b6e <__slob_get_free_pages.constprop.0>
ffffffffc0201c28:	842a                	mv	s0,a0
			if (!cur)
ffffffffc0201c2a:	cd05                	beqz	a0,ffffffffc0201c62 <slob_alloc.constprop.0+0x90>
			slob_free(cur, PAGE_SIZE);
ffffffffc0201c2c:	6585                	lui	a1,0x1
ffffffffc0201c2e:	dd3ff0ef          	jal	ra,ffffffffc0201a00 <slob_free>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201c32:	10002673          	csrr	a2,sstatus
ffffffffc0201c36:	8a09                	andi	a2,a2,2
ffffffffc0201c38:	ee05                	bnez	a2,ffffffffc0201c70 <slob_alloc.constprop.0+0x9e>
			cur = slobfree;
ffffffffc0201c3a:	00093783          	ld	a5,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201c3e:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc0201c40:	4018                	lw	a4,0(s0)
ffffffffc0201c42:	fc974ae3          	blt	a4,s1,ffffffffc0201c16 <slob_alloc.constprop.0+0x44>
			if (cur->units == units)	/* exact fit? */
ffffffffc0201c46:	04e48763          	beq	s1,a4,ffffffffc0201c94 <slob_alloc.constprop.0+0xc2>
				prev->next = cur + units;
ffffffffc0201c4a:	00449693          	slli	a3,s1,0x4
ffffffffc0201c4e:	96a2                	add	a3,a3,s0
ffffffffc0201c50:	e794                	sd	a3,8(a5)
				prev->next->next = cur->next;
ffffffffc0201c52:	640c                	ld	a1,8(s0)
				prev->next->units = cur->units - units;
ffffffffc0201c54:	9f05                	subw	a4,a4,s1
ffffffffc0201c56:	c298                	sw	a4,0(a3)
				prev->next->next = cur->next;
ffffffffc0201c58:	e68c                	sd	a1,8(a3)
				cur->units = units;
ffffffffc0201c5a:	c004                	sw	s1,0(s0)
			slobfree = prev;
ffffffffc0201c5c:	00f93023          	sd	a5,0(s2)
    if (flag)
ffffffffc0201c60:	e20d                	bnez	a2,ffffffffc0201c82 <slob_alloc.constprop.0+0xb0>
}
ffffffffc0201c62:	60e2                	ld	ra,24(sp)
ffffffffc0201c64:	8522                	mv	a0,s0
ffffffffc0201c66:	6442                	ld	s0,16(sp)
ffffffffc0201c68:	64a2                	ld	s1,8(sp)
ffffffffc0201c6a:	6902                	ld	s2,0(sp)
ffffffffc0201c6c:	6105                	addi	sp,sp,32
ffffffffc0201c6e:	8082                	ret
        intr_disable();
ffffffffc0201c70:	d05fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
			cur = slobfree;
ffffffffc0201c74:	00093783          	ld	a5,0(s2)
        return 1;
ffffffffc0201c78:	4605                	li	a2,1
ffffffffc0201c7a:	b7d1                	j	ffffffffc0201c3e <slob_alloc.constprop.0+0x6c>
        intr_enable();
ffffffffc0201c7c:	cf3fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0201c80:	b74d                	j	ffffffffc0201c22 <slob_alloc.constprop.0+0x50>
ffffffffc0201c82:	cedfe0ef          	jal	ra,ffffffffc020096e <intr_enable>
}
ffffffffc0201c86:	60e2                	ld	ra,24(sp)
ffffffffc0201c88:	8522                	mv	a0,s0
ffffffffc0201c8a:	6442                	ld	s0,16(sp)
ffffffffc0201c8c:	64a2                	ld	s1,8(sp)
ffffffffc0201c8e:	6902                	ld	s2,0(sp)
ffffffffc0201c90:	6105                	addi	sp,sp,32
ffffffffc0201c92:	8082                	ret
				prev->next = cur->next; /* unlink */
ffffffffc0201c94:	6418                	ld	a4,8(s0)
ffffffffc0201c96:	e798                	sd	a4,8(a5)
ffffffffc0201c98:	b7d1                	j	ffffffffc0201c5c <slob_alloc.constprop.0+0x8a>
        intr_disable();
ffffffffc0201c9a:	cdbfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc0201c9e:	4605                	li	a2,1
ffffffffc0201ca0:	bf99                	j	ffffffffc0201bf6 <slob_alloc.constprop.0+0x24>
		if (cur->units >= units + delta)
ffffffffc0201ca2:	843e                	mv	s0,a5
ffffffffc0201ca4:	87b6                	mv	a5,a3
ffffffffc0201ca6:	b745                	j	ffffffffc0201c46 <slob_alloc.constprop.0+0x74>
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201ca8:	00005697          	auipc	a3,0x5
ffffffffc0201cac:	e4068693          	addi	a3,a3,-448 # ffffffffc0206ae8 <default_pmm_manager+0xb8>
ffffffffc0201cb0:	00005617          	auipc	a2,0x5
ffffffffc0201cb4:	9d060613          	addi	a2,a2,-1584 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0201cb8:	06300593          	li	a1,99
ffffffffc0201cbc:	00005517          	auipc	a0,0x5
ffffffffc0201cc0:	e4c50513          	addi	a0,a0,-436 # ffffffffc0206b08 <default_pmm_manager+0xd8>
ffffffffc0201cc4:	f8afe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201cc8 <kmalloc_init>:
	cprintf("use SLOB allocator\n");
}

inline void
kmalloc_init(void)
{
ffffffffc0201cc8:	1141                	addi	sp,sp,-16
	cprintf("use SLOB allocator\n");
ffffffffc0201cca:	00005517          	auipc	a0,0x5
ffffffffc0201cce:	e5650513          	addi	a0,a0,-426 # ffffffffc0206b20 <default_pmm_manager+0xf0>
{
ffffffffc0201cd2:	e406                	sd	ra,8(sp)
	cprintf("use SLOB allocator\n");
ffffffffc0201cd4:	cc0fe0ef          	jal	ra,ffffffffc0200194 <cprintf>
	slob_init();
	cprintf("kmalloc_init() succeeded!\n");
}
ffffffffc0201cd8:	60a2                	ld	ra,8(sp)
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201cda:	00005517          	auipc	a0,0x5
ffffffffc0201cde:	e5e50513          	addi	a0,a0,-418 # ffffffffc0206b38 <default_pmm_manager+0x108>
}
ffffffffc0201ce2:	0141                	addi	sp,sp,16
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201ce4:	cb0fe06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0201ce8 <kmalloc>:
	return 0;
}

void *
kmalloc(size_t size)
{
ffffffffc0201ce8:	1101                	addi	sp,sp,-32
ffffffffc0201cea:	e04a                	sd	s2,0(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201cec:	6905                	lui	s2,0x1
{
ffffffffc0201cee:	e822                	sd	s0,16(sp)
ffffffffc0201cf0:	ec06                	sd	ra,24(sp)
ffffffffc0201cf2:	e426                	sd	s1,8(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201cf4:	fef90793          	addi	a5,s2,-17 # fef <_binary_obj___user_faultread_out_size-0x9311>
{
ffffffffc0201cf8:	842a                	mv	s0,a0
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201cfa:	04a7f963          	bgeu	a5,a0,ffffffffc0201d4c <kmalloc+0x64>
	bb = slob_alloc(sizeof(bigblock_t), gfp, 0);
ffffffffc0201cfe:	4561                	li	a0,24
ffffffffc0201d00:	ed3ff0ef          	jal	ra,ffffffffc0201bd2 <slob_alloc.constprop.0>
ffffffffc0201d04:	84aa                	mv	s1,a0
	if (!bb)
ffffffffc0201d06:	c929                	beqz	a0,ffffffffc0201d58 <kmalloc+0x70>
	bb->order = find_order(size);
ffffffffc0201d08:	0004079b          	sext.w	a5,s0
	int order = 0;
ffffffffc0201d0c:	4501                	li	a0,0
	for (; size > 4096; size >>= 1)
ffffffffc0201d0e:	00f95763          	bge	s2,a5,ffffffffc0201d1c <kmalloc+0x34>
ffffffffc0201d12:	6705                	lui	a4,0x1
ffffffffc0201d14:	8785                	srai	a5,a5,0x1
		order++;
ffffffffc0201d16:	2505                	addiw	a0,a0,1
	for (; size > 4096; size >>= 1)
ffffffffc0201d18:	fef74ee3          	blt	a4,a5,ffffffffc0201d14 <kmalloc+0x2c>
	bb->order = find_order(size);
ffffffffc0201d1c:	c088                	sw	a0,0(s1)
	bb->pages = (void *)__slob_get_free_pages(gfp, bb->order);
ffffffffc0201d1e:	e51ff0ef          	jal	ra,ffffffffc0201b6e <__slob_get_free_pages.constprop.0>
ffffffffc0201d22:	e488                	sd	a0,8(s1)
ffffffffc0201d24:	842a                	mv	s0,a0
	if (bb->pages)
ffffffffc0201d26:	c525                	beqz	a0,ffffffffc0201d8e <kmalloc+0xa6>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201d28:	100027f3          	csrr	a5,sstatus
ffffffffc0201d2c:	8b89                	andi	a5,a5,2
ffffffffc0201d2e:	ef8d                	bnez	a5,ffffffffc0201d68 <kmalloc+0x80>
		bb->next = bigblocks;
ffffffffc0201d30:	000c9797          	auipc	a5,0xc9
ffffffffc0201d34:	c3878793          	addi	a5,a5,-968 # ffffffffc02ca968 <bigblocks>
ffffffffc0201d38:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc0201d3a:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc0201d3c:	e898                	sd	a4,16(s1)
	return __kmalloc(size, 0);
}
ffffffffc0201d3e:	60e2                	ld	ra,24(sp)
ffffffffc0201d40:	8522                	mv	a0,s0
ffffffffc0201d42:	6442                	ld	s0,16(sp)
ffffffffc0201d44:	64a2                	ld	s1,8(sp)
ffffffffc0201d46:	6902                	ld	s2,0(sp)
ffffffffc0201d48:	6105                	addi	sp,sp,32
ffffffffc0201d4a:	8082                	ret
		m = slob_alloc(size + SLOB_UNIT, gfp, 0);
ffffffffc0201d4c:	0541                	addi	a0,a0,16
ffffffffc0201d4e:	e85ff0ef          	jal	ra,ffffffffc0201bd2 <slob_alloc.constprop.0>
		return m ? (void *)(m + 1) : 0;
ffffffffc0201d52:	01050413          	addi	s0,a0,16
ffffffffc0201d56:	f565                	bnez	a0,ffffffffc0201d3e <kmalloc+0x56>
ffffffffc0201d58:	4401                	li	s0,0
}
ffffffffc0201d5a:	60e2                	ld	ra,24(sp)
ffffffffc0201d5c:	8522                	mv	a0,s0
ffffffffc0201d5e:	6442                	ld	s0,16(sp)
ffffffffc0201d60:	64a2                	ld	s1,8(sp)
ffffffffc0201d62:	6902                	ld	s2,0(sp)
ffffffffc0201d64:	6105                	addi	sp,sp,32
ffffffffc0201d66:	8082                	ret
        intr_disable();
ffffffffc0201d68:	c0dfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
		bb->next = bigblocks;
ffffffffc0201d6c:	000c9797          	auipc	a5,0xc9
ffffffffc0201d70:	bfc78793          	addi	a5,a5,-1028 # ffffffffc02ca968 <bigblocks>
ffffffffc0201d74:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc0201d76:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc0201d78:	e898                	sd	a4,16(s1)
        intr_enable();
ffffffffc0201d7a:	bf5fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
		return bb->pages;
ffffffffc0201d7e:	6480                	ld	s0,8(s1)
}
ffffffffc0201d80:	60e2                	ld	ra,24(sp)
ffffffffc0201d82:	64a2                	ld	s1,8(sp)
ffffffffc0201d84:	8522                	mv	a0,s0
ffffffffc0201d86:	6442                	ld	s0,16(sp)
ffffffffc0201d88:	6902                	ld	s2,0(sp)
ffffffffc0201d8a:	6105                	addi	sp,sp,32
ffffffffc0201d8c:	8082                	ret
	slob_free(bb, sizeof(bigblock_t));
ffffffffc0201d8e:	45e1                	li	a1,24
ffffffffc0201d90:	8526                	mv	a0,s1
ffffffffc0201d92:	c6fff0ef          	jal	ra,ffffffffc0201a00 <slob_free>
	return __kmalloc(size, 0);
ffffffffc0201d96:	b765                	j	ffffffffc0201d3e <kmalloc+0x56>

ffffffffc0201d98 <kfree>:
void kfree(void *block)
{
	bigblock_t *bb, **last = &bigblocks;
	unsigned long flags;

	if (!block)
ffffffffc0201d98:	c169                	beqz	a0,ffffffffc0201e5a <kfree+0xc2>
{
ffffffffc0201d9a:	1101                	addi	sp,sp,-32
ffffffffc0201d9c:	e822                	sd	s0,16(sp)
ffffffffc0201d9e:	ec06                	sd	ra,24(sp)
ffffffffc0201da0:	e426                	sd	s1,8(sp)
		return;

	if (!((unsigned long)block & (PAGE_SIZE - 1)))
ffffffffc0201da2:	03451793          	slli	a5,a0,0x34
ffffffffc0201da6:	842a                	mv	s0,a0
ffffffffc0201da8:	e3d9                	bnez	a5,ffffffffc0201e2e <kfree+0x96>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201daa:	100027f3          	csrr	a5,sstatus
ffffffffc0201dae:	8b89                	andi	a5,a5,2
ffffffffc0201db0:	e7d9                	bnez	a5,ffffffffc0201e3e <kfree+0xa6>
	{
		/* might be on the big block list */
		spin_lock_irqsave(&block_lock, flags);
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201db2:	000c9797          	auipc	a5,0xc9
ffffffffc0201db6:	bb67b783          	ld	a5,-1098(a5) # ffffffffc02ca968 <bigblocks>
    return 0;
ffffffffc0201dba:	4601                	li	a2,0
ffffffffc0201dbc:	cbad                	beqz	a5,ffffffffc0201e2e <kfree+0x96>
	bigblock_t *bb, **last = &bigblocks;
ffffffffc0201dbe:	000c9697          	auipc	a3,0xc9
ffffffffc0201dc2:	baa68693          	addi	a3,a3,-1110 # ffffffffc02ca968 <bigblocks>
ffffffffc0201dc6:	a021                	j	ffffffffc0201dce <kfree+0x36>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201dc8:	01048693          	addi	a3,s1,16
ffffffffc0201dcc:	c3a5                	beqz	a5,ffffffffc0201e2c <kfree+0x94>
		{
			if (bb->pages == block)
ffffffffc0201dce:	6798                	ld	a4,8(a5)
ffffffffc0201dd0:	84be                	mv	s1,a5
			{
				*last = bb->next;
ffffffffc0201dd2:	6b9c                	ld	a5,16(a5)
			if (bb->pages == block)
ffffffffc0201dd4:	fe871ae3          	bne	a4,s0,ffffffffc0201dc8 <kfree+0x30>
				*last = bb->next;
ffffffffc0201dd8:	e29c                	sd	a5,0(a3)
    if (flag)
ffffffffc0201dda:	ee2d                	bnez	a2,ffffffffc0201e54 <kfree+0xbc>
    return pa2page(PADDR(kva));
ffffffffc0201ddc:	c02007b7          	lui	a5,0xc0200
				spin_unlock_irqrestore(&block_lock, flags);
				__slob_free_pages(block, bb->order);
ffffffffc0201de0:	4098                	lw	a4,0(s1)
ffffffffc0201de2:	08f46963          	bltu	s0,a5,ffffffffc0201e74 <kfree+0xdc>
ffffffffc0201de6:	000c9697          	auipc	a3,0xc9
ffffffffc0201dea:	bb26b683          	ld	a3,-1102(a3) # ffffffffc02ca998 <va_pa_offset>
ffffffffc0201dee:	8c15                	sub	s0,s0,a3
    if (PPN(pa) >= npage)
ffffffffc0201df0:	8031                	srli	s0,s0,0xc
ffffffffc0201df2:	000c9797          	auipc	a5,0xc9
ffffffffc0201df6:	b8e7b783          	ld	a5,-1138(a5) # ffffffffc02ca980 <npage>
ffffffffc0201dfa:	06f47163          	bgeu	s0,a5,ffffffffc0201e5c <kfree+0xc4>
    return &pages[PPN(pa) - nbase];
ffffffffc0201dfe:	00006517          	auipc	a0,0x6
ffffffffc0201e02:	db253503          	ld	a0,-590(a0) # ffffffffc0207bb0 <nbase>
ffffffffc0201e06:	8c09                	sub	s0,s0,a0
ffffffffc0201e08:	041a                	slli	s0,s0,0x6
	free_pages(kva2page(kva), 1 << order);
ffffffffc0201e0a:	000c9517          	auipc	a0,0xc9
ffffffffc0201e0e:	b7e53503          	ld	a0,-1154(a0) # ffffffffc02ca988 <pages>
ffffffffc0201e12:	4585                	li	a1,1
ffffffffc0201e14:	9522                	add	a0,a0,s0
ffffffffc0201e16:	00e595bb          	sllw	a1,a1,a4
ffffffffc0201e1a:	0ea000ef          	jal	ra,ffffffffc0201f04 <free_pages>
		spin_unlock_irqrestore(&block_lock, flags);
	}

	slob_free((slob_t *)block - 1, 0);
	return;
}
ffffffffc0201e1e:	6442                	ld	s0,16(sp)
ffffffffc0201e20:	60e2                	ld	ra,24(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc0201e22:	8526                	mv	a0,s1
}
ffffffffc0201e24:	64a2                	ld	s1,8(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc0201e26:	45e1                	li	a1,24
}
ffffffffc0201e28:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201e2a:	bed9                	j	ffffffffc0201a00 <slob_free>
ffffffffc0201e2c:	e20d                	bnez	a2,ffffffffc0201e4e <kfree+0xb6>
ffffffffc0201e2e:	ff040513          	addi	a0,s0,-16
}
ffffffffc0201e32:	6442                	ld	s0,16(sp)
ffffffffc0201e34:	60e2                	ld	ra,24(sp)
ffffffffc0201e36:	64a2                	ld	s1,8(sp)
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201e38:	4581                	li	a1,0
}
ffffffffc0201e3a:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201e3c:	b6d1                	j	ffffffffc0201a00 <slob_free>
        intr_disable();
ffffffffc0201e3e:	b37fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201e42:	000c9797          	auipc	a5,0xc9
ffffffffc0201e46:	b267b783          	ld	a5,-1242(a5) # ffffffffc02ca968 <bigblocks>
        return 1;
ffffffffc0201e4a:	4605                	li	a2,1
ffffffffc0201e4c:	fbad                	bnez	a5,ffffffffc0201dbe <kfree+0x26>
        intr_enable();
ffffffffc0201e4e:	b21fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0201e52:	bff1                	j	ffffffffc0201e2e <kfree+0x96>
ffffffffc0201e54:	b1bfe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0201e58:	b751                	j	ffffffffc0201ddc <kfree+0x44>
ffffffffc0201e5a:	8082                	ret
        panic("pa2page called with invalid pa");
ffffffffc0201e5c:	00005617          	auipc	a2,0x5
ffffffffc0201e60:	c4460613          	addi	a2,a2,-956 # ffffffffc0206aa0 <default_pmm_manager+0x70>
ffffffffc0201e64:	06a00593          	li	a1,106
ffffffffc0201e68:	00005517          	auipc	a0,0x5
ffffffffc0201e6c:	c2850513          	addi	a0,a0,-984 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc0201e70:	ddefe0ef          	jal	ra,ffffffffc020044e <__panic>
    return pa2page(PADDR(kva));
ffffffffc0201e74:	86a2                	mv	a3,s0
ffffffffc0201e76:	00005617          	auipc	a2,0x5
ffffffffc0201e7a:	bf260613          	addi	a2,a2,-1038 # ffffffffc0206a68 <default_pmm_manager+0x38>
ffffffffc0201e7e:	07800593          	li	a1,120
ffffffffc0201e82:	00005517          	auipc	a0,0x5
ffffffffc0201e86:	c0e50513          	addi	a0,a0,-1010 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc0201e8a:	dc4fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201e8e <pa2page.part.0>:
pa2page(uintptr_t pa)
ffffffffc0201e8e:	1141                	addi	sp,sp,-16
        panic("pa2page called with invalid pa");
ffffffffc0201e90:	00005617          	auipc	a2,0x5
ffffffffc0201e94:	c1060613          	addi	a2,a2,-1008 # ffffffffc0206aa0 <default_pmm_manager+0x70>
ffffffffc0201e98:	06a00593          	li	a1,106
ffffffffc0201e9c:	00005517          	auipc	a0,0x5
ffffffffc0201ea0:	bf450513          	addi	a0,a0,-1036 # ffffffffc0206a90 <default_pmm_manager+0x60>
pa2page(uintptr_t pa)
ffffffffc0201ea4:	e406                	sd	ra,8(sp)
        panic("pa2page called with invalid pa");
ffffffffc0201ea6:	da8fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201eaa <pte2page.part.0>:
pte2page(pte_t pte)
ffffffffc0201eaa:	1141                	addi	sp,sp,-16
        panic("pte2page called with invalid pte");
ffffffffc0201eac:	00005617          	auipc	a2,0x5
ffffffffc0201eb0:	cac60613          	addi	a2,a2,-852 # ffffffffc0206b58 <default_pmm_manager+0x128>
ffffffffc0201eb4:	08000593          	li	a1,128
ffffffffc0201eb8:	00005517          	auipc	a0,0x5
ffffffffc0201ebc:	bd850513          	addi	a0,a0,-1064 # ffffffffc0206a90 <default_pmm_manager+0x60>
pte2page(pte_t pte)
ffffffffc0201ec0:	e406                	sd	ra,8(sp)
        panic("pte2page called with invalid pte");
ffffffffc0201ec2:	d8cfe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201ec6 <alloc_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201ec6:	100027f3          	csrr	a5,sstatus
ffffffffc0201eca:	8b89                	andi	a5,a5,2
ffffffffc0201ecc:	e799                	bnez	a5,ffffffffc0201eda <alloc_pages+0x14>
{
    struct Page *page = NULL;
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        page = pmm_manager->alloc_pages(n);
ffffffffc0201ece:	000c9797          	auipc	a5,0xc9
ffffffffc0201ed2:	ac27b783          	ld	a5,-1342(a5) # ffffffffc02ca990 <pmm_manager>
ffffffffc0201ed6:	6f9c                	ld	a5,24(a5)
ffffffffc0201ed8:	8782                	jr	a5
{
ffffffffc0201eda:	1141                	addi	sp,sp,-16
ffffffffc0201edc:	e406                	sd	ra,8(sp)
ffffffffc0201ede:	e022                	sd	s0,0(sp)
ffffffffc0201ee0:	842a                	mv	s0,a0
        intr_disable();
ffffffffc0201ee2:	a93fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201ee6:	000c9797          	auipc	a5,0xc9
ffffffffc0201eea:	aaa7b783          	ld	a5,-1366(a5) # ffffffffc02ca990 <pmm_manager>
ffffffffc0201eee:	6f9c                	ld	a5,24(a5)
ffffffffc0201ef0:	8522                	mv	a0,s0
ffffffffc0201ef2:	9782                	jalr	a5
ffffffffc0201ef4:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201ef6:	a79fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
    }
    local_intr_restore(intr_flag);
    return page;
}
ffffffffc0201efa:	60a2                	ld	ra,8(sp)
ffffffffc0201efc:	8522                	mv	a0,s0
ffffffffc0201efe:	6402                	ld	s0,0(sp)
ffffffffc0201f00:	0141                	addi	sp,sp,16
ffffffffc0201f02:	8082                	ret

ffffffffc0201f04 <free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201f04:	100027f3          	csrr	a5,sstatus
ffffffffc0201f08:	8b89                	andi	a5,a5,2
ffffffffc0201f0a:	e799                	bnez	a5,ffffffffc0201f18 <free_pages+0x14>
void free_pages(struct Page *base, size_t n)
{
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        pmm_manager->free_pages(base, n);
ffffffffc0201f0c:	000c9797          	auipc	a5,0xc9
ffffffffc0201f10:	a847b783          	ld	a5,-1404(a5) # ffffffffc02ca990 <pmm_manager>
ffffffffc0201f14:	739c                	ld	a5,32(a5)
ffffffffc0201f16:	8782                	jr	a5
{
ffffffffc0201f18:	1101                	addi	sp,sp,-32
ffffffffc0201f1a:	ec06                	sd	ra,24(sp)
ffffffffc0201f1c:	e822                	sd	s0,16(sp)
ffffffffc0201f1e:	e426                	sd	s1,8(sp)
ffffffffc0201f20:	842a                	mv	s0,a0
ffffffffc0201f22:	84ae                	mv	s1,a1
        intr_disable();
ffffffffc0201f24:	a51fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0201f28:	000c9797          	auipc	a5,0xc9
ffffffffc0201f2c:	a687b783          	ld	a5,-1432(a5) # ffffffffc02ca990 <pmm_manager>
ffffffffc0201f30:	739c                	ld	a5,32(a5)
ffffffffc0201f32:	85a6                	mv	a1,s1
ffffffffc0201f34:	8522                	mv	a0,s0
ffffffffc0201f36:	9782                	jalr	a5
    }
    local_intr_restore(intr_flag);
}
ffffffffc0201f38:	6442                	ld	s0,16(sp)
ffffffffc0201f3a:	60e2                	ld	ra,24(sp)
ffffffffc0201f3c:	64a2                	ld	s1,8(sp)
ffffffffc0201f3e:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0201f40:	a2ffe06f          	j	ffffffffc020096e <intr_enable>

ffffffffc0201f44 <nr_free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201f44:	100027f3          	csrr	a5,sstatus
ffffffffc0201f48:	8b89                	andi	a5,a5,2
ffffffffc0201f4a:	e799                	bnez	a5,ffffffffc0201f58 <nr_free_pages+0x14>
{
    size_t ret;
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        ret = pmm_manager->nr_free_pages();
ffffffffc0201f4c:	000c9797          	auipc	a5,0xc9
ffffffffc0201f50:	a447b783          	ld	a5,-1468(a5) # ffffffffc02ca990 <pmm_manager>
ffffffffc0201f54:	779c                	ld	a5,40(a5)
ffffffffc0201f56:	8782                	jr	a5
{
ffffffffc0201f58:	1141                	addi	sp,sp,-16
ffffffffc0201f5a:	e406                	sd	ra,8(sp)
ffffffffc0201f5c:	e022                	sd	s0,0(sp)
        intr_disable();
ffffffffc0201f5e:	a17fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0201f62:	000c9797          	auipc	a5,0xc9
ffffffffc0201f66:	a2e7b783          	ld	a5,-1490(a5) # ffffffffc02ca990 <pmm_manager>
ffffffffc0201f6a:	779c                	ld	a5,40(a5)
ffffffffc0201f6c:	9782                	jalr	a5
ffffffffc0201f6e:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201f70:	9fffe0ef          	jal	ra,ffffffffc020096e <intr_enable>
    }
    local_intr_restore(intr_flag);
    return ret;
}
ffffffffc0201f74:	60a2                	ld	ra,8(sp)
ffffffffc0201f76:	8522                	mv	a0,s0
ffffffffc0201f78:	6402                	ld	s0,0(sp)
ffffffffc0201f7a:	0141                	addi	sp,sp,16
ffffffffc0201f7c:	8082                	ret

ffffffffc0201f7e <get_pte>:
//  la:     the linear address need to map
//  create: a logical value to decide if alloc a page for PT
// return vaule: the kernel virtual address of this pte
pte_t *get_pte(pde_t *pgdir, uintptr_t la, bool create)
{
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201f7e:	01e5d793          	srli	a5,a1,0x1e
ffffffffc0201f82:	1ff7f793          	andi	a5,a5,511
{
ffffffffc0201f86:	7139                	addi	sp,sp,-64
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201f88:	078e                	slli	a5,a5,0x3
{
ffffffffc0201f8a:	f426                	sd	s1,40(sp)
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201f8c:	00f504b3          	add	s1,a0,a5
    if (!(*pdep1 & PTE_V))
ffffffffc0201f90:	6094                	ld	a3,0(s1)
{
ffffffffc0201f92:	f04a                	sd	s2,32(sp)
ffffffffc0201f94:	ec4e                	sd	s3,24(sp)
ffffffffc0201f96:	e852                	sd	s4,16(sp)
ffffffffc0201f98:	fc06                	sd	ra,56(sp)
ffffffffc0201f9a:	f822                	sd	s0,48(sp)
ffffffffc0201f9c:	e456                	sd	s5,8(sp)
ffffffffc0201f9e:	e05a                	sd	s6,0(sp)
    if (!(*pdep1 & PTE_V))
ffffffffc0201fa0:	0016f793          	andi	a5,a3,1
{
ffffffffc0201fa4:	892e                	mv	s2,a1
ffffffffc0201fa6:	8a32                	mv	s4,a2
ffffffffc0201fa8:	000c9997          	auipc	s3,0xc9
ffffffffc0201fac:	9d898993          	addi	s3,s3,-1576 # ffffffffc02ca980 <npage>
    if (!(*pdep1 & PTE_V))
ffffffffc0201fb0:	efbd                	bnez	a5,ffffffffc020202e <get_pte+0xb0>
    {
        struct Page *page;
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201fb2:	14060c63          	beqz	a2,ffffffffc020210a <get_pte+0x18c>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201fb6:	100027f3          	csrr	a5,sstatus
ffffffffc0201fba:	8b89                	andi	a5,a5,2
ffffffffc0201fbc:	14079963          	bnez	a5,ffffffffc020210e <get_pte+0x190>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201fc0:	000c9797          	auipc	a5,0xc9
ffffffffc0201fc4:	9d07b783          	ld	a5,-1584(a5) # ffffffffc02ca990 <pmm_manager>
ffffffffc0201fc8:	6f9c                	ld	a5,24(a5)
ffffffffc0201fca:	4505                	li	a0,1
ffffffffc0201fcc:	9782                	jalr	a5
ffffffffc0201fce:	842a                	mv	s0,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201fd0:	12040d63          	beqz	s0,ffffffffc020210a <get_pte+0x18c>
    return page - pages + nbase;
ffffffffc0201fd4:	000c9b17          	auipc	s6,0xc9
ffffffffc0201fd8:	9b4b0b13          	addi	s6,s6,-1612 # ffffffffc02ca988 <pages>
ffffffffc0201fdc:	000b3503          	ld	a0,0(s6)
ffffffffc0201fe0:	00080ab7          	lui	s5,0x80
        {
            return NULL;
        }
        set_page_ref(page, 1);
        uintptr_t pa = page2pa(page);
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0201fe4:	000c9997          	auipc	s3,0xc9
ffffffffc0201fe8:	99c98993          	addi	s3,s3,-1636 # ffffffffc02ca980 <npage>
ffffffffc0201fec:	40a40533          	sub	a0,s0,a0
ffffffffc0201ff0:	8519                	srai	a0,a0,0x6
ffffffffc0201ff2:	9556                	add	a0,a0,s5
ffffffffc0201ff4:	0009b703          	ld	a4,0(s3)
ffffffffc0201ff8:	00c51793          	slli	a5,a0,0xc
    page->ref = val;
ffffffffc0201ffc:	4685                	li	a3,1
ffffffffc0201ffe:	c014                	sw	a3,0(s0)
ffffffffc0202000:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0202002:	0532                	slli	a0,a0,0xc
ffffffffc0202004:	16e7f763          	bgeu	a5,a4,ffffffffc0202172 <get_pte+0x1f4>
ffffffffc0202008:	000c9797          	auipc	a5,0xc9
ffffffffc020200c:	9907b783          	ld	a5,-1648(a5) # ffffffffc02ca998 <va_pa_offset>
ffffffffc0202010:	6605                	lui	a2,0x1
ffffffffc0202012:	4581                	li	a1,0
ffffffffc0202014:	953e                	add	a0,a0,a5
ffffffffc0202016:	3e7030ef          	jal	ra,ffffffffc0205bfc <memset>
    return page - pages + nbase;
ffffffffc020201a:	000b3683          	ld	a3,0(s6)
ffffffffc020201e:	40d406b3          	sub	a3,s0,a3
ffffffffc0202022:	8699                	srai	a3,a3,0x6
ffffffffc0202024:	96d6                	add	a3,a3,s5
}

// construct PTE from a page and permission bits
static inline pte_t pte_create(uintptr_t ppn, int type)
{
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0202026:	06aa                	slli	a3,a3,0xa
ffffffffc0202028:	0116e693          	ori	a3,a3,17
        *pdep1 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc020202c:	e094                	sd	a3,0(s1)
    }

    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc020202e:	77fd                	lui	a5,0xfffff
ffffffffc0202030:	068a                	slli	a3,a3,0x2
ffffffffc0202032:	0009b703          	ld	a4,0(s3)
ffffffffc0202036:	8efd                	and	a3,a3,a5
ffffffffc0202038:	00c6d793          	srli	a5,a3,0xc
ffffffffc020203c:	10e7ff63          	bgeu	a5,a4,ffffffffc020215a <get_pte+0x1dc>
ffffffffc0202040:	000c9a97          	auipc	s5,0xc9
ffffffffc0202044:	958a8a93          	addi	s5,s5,-1704 # ffffffffc02ca998 <va_pa_offset>
ffffffffc0202048:	000ab403          	ld	s0,0(s5)
ffffffffc020204c:	01595793          	srli	a5,s2,0x15
ffffffffc0202050:	1ff7f793          	andi	a5,a5,511
ffffffffc0202054:	96a2                	add	a3,a3,s0
ffffffffc0202056:	00379413          	slli	s0,a5,0x3
ffffffffc020205a:	9436                	add	s0,s0,a3
    if (!(*pdep0 & PTE_V))
ffffffffc020205c:	6014                	ld	a3,0(s0)
ffffffffc020205e:	0016f793          	andi	a5,a3,1
ffffffffc0202062:	ebad                	bnez	a5,ffffffffc02020d4 <get_pte+0x156>
    {
        struct Page *page;
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0202064:	0a0a0363          	beqz	s4,ffffffffc020210a <get_pte+0x18c>
ffffffffc0202068:	100027f3          	csrr	a5,sstatus
ffffffffc020206c:	8b89                	andi	a5,a5,2
ffffffffc020206e:	efcd                	bnez	a5,ffffffffc0202128 <get_pte+0x1aa>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202070:	000c9797          	auipc	a5,0xc9
ffffffffc0202074:	9207b783          	ld	a5,-1760(a5) # ffffffffc02ca990 <pmm_manager>
ffffffffc0202078:	6f9c                	ld	a5,24(a5)
ffffffffc020207a:	4505                	li	a0,1
ffffffffc020207c:	9782                	jalr	a5
ffffffffc020207e:	84aa                	mv	s1,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0202080:	c4c9                	beqz	s1,ffffffffc020210a <get_pte+0x18c>
    return page - pages + nbase;
ffffffffc0202082:	000c9b17          	auipc	s6,0xc9
ffffffffc0202086:	906b0b13          	addi	s6,s6,-1786 # ffffffffc02ca988 <pages>
ffffffffc020208a:	000b3503          	ld	a0,0(s6)
ffffffffc020208e:	00080a37          	lui	s4,0x80
        {
            return NULL;
        }
        set_page_ref(page, 1);
        uintptr_t pa = page2pa(page);
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0202092:	0009b703          	ld	a4,0(s3)
ffffffffc0202096:	40a48533          	sub	a0,s1,a0
ffffffffc020209a:	8519                	srai	a0,a0,0x6
ffffffffc020209c:	9552                	add	a0,a0,s4
ffffffffc020209e:	00c51793          	slli	a5,a0,0xc
    page->ref = val;
ffffffffc02020a2:	4685                	li	a3,1
ffffffffc02020a4:	c094                	sw	a3,0(s1)
ffffffffc02020a6:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc02020a8:	0532                	slli	a0,a0,0xc
ffffffffc02020aa:	0ee7f163          	bgeu	a5,a4,ffffffffc020218c <get_pte+0x20e>
ffffffffc02020ae:	000ab783          	ld	a5,0(s5)
ffffffffc02020b2:	6605                	lui	a2,0x1
ffffffffc02020b4:	4581                	li	a1,0
ffffffffc02020b6:	953e                	add	a0,a0,a5
ffffffffc02020b8:	345030ef          	jal	ra,ffffffffc0205bfc <memset>
    return page - pages + nbase;
ffffffffc02020bc:	000b3683          	ld	a3,0(s6)
ffffffffc02020c0:	40d486b3          	sub	a3,s1,a3
ffffffffc02020c4:	8699                	srai	a3,a3,0x6
ffffffffc02020c6:	96d2                	add	a3,a3,s4
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc02020c8:	06aa                	slli	a3,a3,0xa
ffffffffc02020ca:	0116e693          	ori	a3,a3,17
        *pdep0 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc02020ce:	e014                	sd	a3,0(s0)
    }
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc02020d0:	0009b703          	ld	a4,0(s3)
ffffffffc02020d4:	068a                	slli	a3,a3,0x2
ffffffffc02020d6:	757d                	lui	a0,0xfffff
ffffffffc02020d8:	8ee9                	and	a3,a3,a0
ffffffffc02020da:	00c6d793          	srli	a5,a3,0xc
ffffffffc02020de:	06e7f263          	bgeu	a5,a4,ffffffffc0202142 <get_pte+0x1c4>
ffffffffc02020e2:	000ab503          	ld	a0,0(s5)
ffffffffc02020e6:	00c95913          	srli	s2,s2,0xc
ffffffffc02020ea:	1ff97913          	andi	s2,s2,511
ffffffffc02020ee:	96aa                	add	a3,a3,a0
ffffffffc02020f0:	00391513          	slli	a0,s2,0x3
ffffffffc02020f4:	9536                	add	a0,a0,a3
}
ffffffffc02020f6:	70e2                	ld	ra,56(sp)
ffffffffc02020f8:	7442                	ld	s0,48(sp)
ffffffffc02020fa:	74a2                	ld	s1,40(sp)
ffffffffc02020fc:	7902                	ld	s2,32(sp)
ffffffffc02020fe:	69e2                	ld	s3,24(sp)
ffffffffc0202100:	6a42                	ld	s4,16(sp)
ffffffffc0202102:	6aa2                	ld	s5,8(sp)
ffffffffc0202104:	6b02                	ld	s6,0(sp)
ffffffffc0202106:	6121                	addi	sp,sp,64
ffffffffc0202108:	8082                	ret
            return NULL;
ffffffffc020210a:	4501                	li	a0,0
ffffffffc020210c:	b7ed                	j	ffffffffc02020f6 <get_pte+0x178>
        intr_disable();
ffffffffc020210e:	867fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202112:	000c9797          	auipc	a5,0xc9
ffffffffc0202116:	87e7b783          	ld	a5,-1922(a5) # ffffffffc02ca990 <pmm_manager>
ffffffffc020211a:	6f9c                	ld	a5,24(a5)
ffffffffc020211c:	4505                	li	a0,1
ffffffffc020211e:	9782                	jalr	a5
ffffffffc0202120:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0202122:	84dfe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202126:	b56d                	j	ffffffffc0201fd0 <get_pte+0x52>
        intr_disable();
ffffffffc0202128:	84dfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc020212c:	000c9797          	auipc	a5,0xc9
ffffffffc0202130:	8647b783          	ld	a5,-1948(a5) # ffffffffc02ca990 <pmm_manager>
ffffffffc0202134:	6f9c                	ld	a5,24(a5)
ffffffffc0202136:	4505                	li	a0,1
ffffffffc0202138:	9782                	jalr	a5
ffffffffc020213a:	84aa                	mv	s1,a0
        intr_enable();
ffffffffc020213c:	833fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202140:	b781                	j	ffffffffc0202080 <get_pte+0x102>
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc0202142:	00005617          	auipc	a2,0x5
ffffffffc0202146:	97e60613          	addi	a2,a2,-1666 # ffffffffc0206ac0 <default_pmm_manager+0x90>
ffffffffc020214a:	16300593          	li	a1,355
ffffffffc020214e:	00005517          	auipc	a0,0x5
ffffffffc0202152:	a3250513          	addi	a0,a0,-1486 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc0202156:	af8fe0ef          	jal	ra,ffffffffc020044e <__panic>
    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc020215a:	00005617          	auipc	a2,0x5
ffffffffc020215e:	96660613          	addi	a2,a2,-1690 # ffffffffc0206ac0 <default_pmm_manager+0x90>
ffffffffc0202162:	15600593          	li	a1,342
ffffffffc0202166:	00005517          	auipc	a0,0x5
ffffffffc020216a:	a1a50513          	addi	a0,a0,-1510 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020216e:	ae0fe0ef          	jal	ra,ffffffffc020044e <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0202172:	86aa                	mv	a3,a0
ffffffffc0202174:	00005617          	auipc	a2,0x5
ffffffffc0202178:	94c60613          	addi	a2,a2,-1716 # ffffffffc0206ac0 <default_pmm_manager+0x90>
ffffffffc020217c:	15200593          	li	a1,338
ffffffffc0202180:	00005517          	auipc	a0,0x5
ffffffffc0202184:	a0050513          	addi	a0,a0,-1536 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc0202188:	ac6fe0ef          	jal	ra,ffffffffc020044e <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc020218c:	86aa                	mv	a3,a0
ffffffffc020218e:	00005617          	auipc	a2,0x5
ffffffffc0202192:	93260613          	addi	a2,a2,-1742 # ffffffffc0206ac0 <default_pmm_manager+0x90>
ffffffffc0202196:	16000593          	li	a1,352
ffffffffc020219a:	00005517          	auipc	a0,0x5
ffffffffc020219e:	9e650513          	addi	a0,a0,-1562 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02021a2:	aacfe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02021a6 <get_page>:

// get_page - get related Page struct for linear address la using PDT pgdir
struct Page *get_page(pde_t *pgdir, uintptr_t la, pte_t **ptep_store)
{
ffffffffc02021a6:	1141                	addi	sp,sp,-16
ffffffffc02021a8:	e022                	sd	s0,0(sp)
ffffffffc02021aa:	8432                	mv	s0,a2
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02021ac:	4601                	li	a2,0
{
ffffffffc02021ae:	e406                	sd	ra,8(sp)
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02021b0:	dcfff0ef          	jal	ra,ffffffffc0201f7e <get_pte>
    if (ptep_store != NULL)
ffffffffc02021b4:	c011                	beqz	s0,ffffffffc02021b8 <get_page+0x12>
    {
        *ptep_store = ptep;
ffffffffc02021b6:	e008                	sd	a0,0(s0)
    }
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc02021b8:	c511                	beqz	a0,ffffffffc02021c4 <get_page+0x1e>
ffffffffc02021ba:	611c                	ld	a5,0(a0)
    {
        return pte2page(*ptep);
    }
    return NULL;
ffffffffc02021bc:	4501                	li	a0,0
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc02021be:	0017f713          	andi	a4,a5,1
ffffffffc02021c2:	e709                	bnez	a4,ffffffffc02021cc <get_page+0x26>
}
ffffffffc02021c4:	60a2                	ld	ra,8(sp)
ffffffffc02021c6:	6402                	ld	s0,0(sp)
ffffffffc02021c8:	0141                	addi	sp,sp,16
ffffffffc02021ca:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc02021cc:	078a                	slli	a5,a5,0x2
ffffffffc02021ce:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02021d0:	000c8717          	auipc	a4,0xc8
ffffffffc02021d4:	7b073703          	ld	a4,1968(a4) # ffffffffc02ca980 <npage>
ffffffffc02021d8:	00e7ff63          	bgeu	a5,a4,ffffffffc02021f6 <get_page+0x50>
ffffffffc02021dc:	60a2                	ld	ra,8(sp)
ffffffffc02021de:	6402                	ld	s0,0(sp)
    return &pages[PPN(pa) - nbase];
ffffffffc02021e0:	fff80537          	lui	a0,0xfff80
ffffffffc02021e4:	97aa                	add	a5,a5,a0
ffffffffc02021e6:	079a                	slli	a5,a5,0x6
ffffffffc02021e8:	000c8517          	auipc	a0,0xc8
ffffffffc02021ec:	7a053503          	ld	a0,1952(a0) # ffffffffc02ca988 <pages>
ffffffffc02021f0:	953e                	add	a0,a0,a5
ffffffffc02021f2:	0141                	addi	sp,sp,16
ffffffffc02021f4:	8082                	ret
ffffffffc02021f6:	c99ff0ef          	jal	ra,ffffffffc0201e8e <pa2page.part.0>

ffffffffc02021fa <unmap_range>:
        tlb_invalidate(pgdir, la);
    }
}

void unmap_range(pde_t *pgdir, uintptr_t start, uintptr_t end)
{
ffffffffc02021fa:	7159                	addi	sp,sp,-112
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02021fc:	00c5e7b3          	or	a5,a1,a2
{
ffffffffc0202200:	f486                	sd	ra,104(sp)
ffffffffc0202202:	f0a2                	sd	s0,96(sp)
ffffffffc0202204:	eca6                	sd	s1,88(sp)
ffffffffc0202206:	e8ca                	sd	s2,80(sp)
ffffffffc0202208:	e4ce                	sd	s3,72(sp)
ffffffffc020220a:	e0d2                	sd	s4,64(sp)
ffffffffc020220c:	fc56                	sd	s5,56(sp)
ffffffffc020220e:	f85a                	sd	s6,48(sp)
ffffffffc0202210:	f45e                	sd	s7,40(sp)
ffffffffc0202212:	f062                	sd	s8,32(sp)
ffffffffc0202214:	ec66                	sd	s9,24(sp)
ffffffffc0202216:	e86a                	sd	s10,16(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202218:	17d2                	slli	a5,a5,0x34
ffffffffc020221a:	e3ed                	bnez	a5,ffffffffc02022fc <unmap_range+0x102>
    assert(USER_ACCESS(start, end));
ffffffffc020221c:	002007b7          	lui	a5,0x200
ffffffffc0202220:	842e                	mv	s0,a1
ffffffffc0202222:	0ef5ed63          	bltu	a1,a5,ffffffffc020231c <unmap_range+0x122>
ffffffffc0202226:	8932                	mv	s2,a2
ffffffffc0202228:	0ec5fa63          	bgeu	a1,a2,ffffffffc020231c <unmap_range+0x122>
ffffffffc020222c:	4785                	li	a5,1
ffffffffc020222e:	07fe                	slli	a5,a5,0x1f
ffffffffc0202230:	0ec7e663          	bltu	a5,a2,ffffffffc020231c <unmap_range+0x122>
ffffffffc0202234:	89aa                	mv	s3,a0
        }
        if (*ptep != 0)
        {
            page_remove_pte(pgdir, start, ptep);
        }
        start += PGSIZE;
ffffffffc0202236:	6a05                	lui	s4,0x1
    if (PPN(pa) >= npage)
ffffffffc0202238:	000c8c97          	auipc	s9,0xc8
ffffffffc020223c:	748c8c93          	addi	s9,s9,1864 # ffffffffc02ca980 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc0202240:	000c8c17          	auipc	s8,0xc8
ffffffffc0202244:	748c0c13          	addi	s8,s8,1864 # ffffffffc02ca988 <pages>
ffffffffc0202248:	fff80bb7          	lui	s7,0xfff80
        pmm_manager->free_pages(base, n);
ffffffffc020224c:	000c8d17          	auipc	s10,0xc8
ffffffffc0202250:	744d0d13          	addi	s10,s10,1860 # ffffffffc02ca990 <pmm_manager>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc0202254:	00200b37          	lui	s6,0x200
ffffffffc0202258:	ffe00ab7          	lui	s5,0xffe00
        pte_t *ptep = get_pte(pgdir, start, 0);
ffffffffc020225c:	4601                	li	a2,0
ffffffffc020225e:	85a2                	mv	a1,s0
ffffffffc0202260:	854e                	mv	a0,s3
ffffffffc0202262:	d1dff0ef          	jal	ra,ffffffffc0201f7e <get_pte>
ffffffffc0202266:	84aa                	mv	s1,a0
        if (ptep == NULL)
ffffffffc0202268:	cd29                	beqz	a0,ffffffffc02022c2 <unmap_range+0xc8>
        if (*ptep != 0)
ffffffffc020226a:	611c                	ld	a5,0(a0)
ffffffffc020226c:	e395                	bnez	a5,ffffffffc0202290 <unmap_range+0x96>
        start += PGSIZE;
ffffffffc020226e:	9452                	add	s0,s0,s4
    } while (start != 0 && start < end);
ffffffffc0202270:	ff2466e3          	bltu	s0,s2,ffffffffc020225c <unmap_range+0x62>
}
ffffffffc0202274:	70a6                	ld	ra,104(sp)
ffffffffc0202276:	7406                	ld	s0,96(sp)
ffffffffc0202278:	64e6                	ld	s1,88(sp)
ffffffffc020227a:	6946                	ld	s2,80(sp)
ffffffffc020227c:	69a6                	ld	s3,72(sp)
ffffffffc020227e:	6a06                	ld	s4,64(sp)
ffffffffc0202280:	7ae2                	ld	s5,56(sp)
ffffffffc0202282:	7b42                	ld	s6,48(sp)
ffffffffc0202284:	7ba2                	ld	s7,40(sp)
ffffffffc0202286:	7c02                	ld	s8,32(sp)
ffffffffc0202288:	6ce2                	ld	s9,24(sp)
ffffffffc020228a:	6d42                	ld	s10,16(sp)
ffffffffc020228c:	6165                	addi	sp,sp,112
ffffffffc020228e:	8082                	ret
    if (*ptep & PTE_V)
ffffffffc0202290:	0017f713          	andi	a4,a5,1
ffffffffc0202294:	df69                	beqz	a4,ffffffffc020226e <unmap_range+0x74>
    if (PPN(pa) >= npage)
ffffffffc0202296:	000cb703          	ld	a4,0(s9)
    return pa2page(PTE_ADDR(pte));
ffffffffc020229a:	078a                	slli	a5,a5,0x2
ffffffffc020229c:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020229e:	08e7ff63          	bgeu	a5,a4,ffffffffc020233c <unmap_range+0x142>
    return &pages[PPN(pa) - nbase];
ffffffffc02022a2:	000c3503          	ld	a0,0(s8)
ffffffffc02022a6:	97de                	add	a5,a5,s7
ffffffffc02022a8:	079a                	slli	a5,a5,0x6
ffffffffc02022aa:	953e                	add	a0,a0,a5
    page->ref -= 1;
ffffffffc02022ac:	411c                	lw	a5,0(a0)
ffffffffc02022ae:	fff7871b          	addiw	a4,a5,-1
ffffffffc02022b2:	c118                	sw	a4,0(a0)
        if (page_ref(page) == 0)
ffffffffc02022b4:	cf11                	beqz	a4,ffffffffc02022d0 <unmap_range+0xd6>
        *ptep = 0;
ffffffffc02022b6:	0004b023          	sd	zero,0(s1)

// invalidate a TLB entry, but only if the page tables being
// edited are the ones currently in use by the processor.
void tlb_invalidate(pde_t *pgdir, uintptr_t la)
{
    asm volatile("sfence.vma %0" : : "r"(la) : "memory");
ffffffffc02022ba:	12040073          	sfence.vma	s0
        start += PGSIZE;
ffffffffc02022be:	9452                	add	s0,s0,s4
    } while (start != 0 && start < end);
ffffffffc02022c0:	bf45                	j	ffffffffc0202270 <unmap_range+0x76>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc02022c2:	945a                	add	s0,s0,s6
ffffffffc02022c4:	01547433          	and	s0,s0,s5
    } while (start != 0 && start < end);
ffffffffc02022c8:	d455                	beqz	s0,ffffffffc0202274 <unmap_range+0x7a>
ffffffffc02022ca:	f92469e3          	bltu	s0,s2,ffffffffc020225c <unmap_range+0x62>
ffffffffc02022ce:	b75d                	j	ffffffffc0202274 <unmap_range+0x7a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02022d0:	100027f3          	csrr	a5,sstatus
ffffffffc02022d4:	8b89                	andi	a5,a5,2
ffffffffc02022d6:	e799                	bnez	a5,ffffffffc02022e4 <unmap_range+0xea>
        pmm_manager->free_pages(base, n);
ffffffffc02022d8:	000d3783          	ld	a5,0(s10)
ffffffffc02022dc:	4585                	li	a1,1
ffffffffc02022de:	739c                	ld	a5,32(a5)
ffffffffc02022e0:	9782                	jalr	a5
    if (flag)
ffffffffc02022e2:	bfd1                	j	ffffffffc02022b6 <unmap_range+0xbc>
ffffffffc02022e4:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc02022e6:	e8efe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc02022ea:	000d3783          	ld	a5,0(s10)
ffffffffc02022ee:	6522                	ld	a0,8(sp)
ffffffffc02022f0:	4585                	li	a1,1
ffffffffc02022f2:	739c                	ld	a5,32(a5)
ffffffffc02022f4:	9782                	jalr	a5
        intr_enable();
ffffffffc02022f6:	e78fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02022fa:	bf75                	j	ffffffffc02022b6 <unmap_range+0xbc>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02022fc:	00005697          	auipc	a3,0x5
ffffffffc0202300:	89468693          	addi	a3,a3,-1900 # ffffffffc0206b90 <default_pmm_manager+0x160>
ffffffffc0202304:	00004617          	auipc	a2,0x4
ffffffffc0202308:	37c60613          	addi	a2,a2,892 # ffffffffc0206680 <commands+0x7f0>
ffffffffc020230c:	18900593          	li	a1,393
ffffffffc0202310:	00005517          	auipc	a0,0x5
ffffffffc0202314:	87050513          	addi	a0,a0,-1936 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc0202318:	936fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(USER_ACCESS(start, end));
ffffffffc020231c:	00005697          	auipc	a3,0x5
ffffffffc0202320:	8a468693          	addi	a3,a3,-1884 # ffffffffc0206bc0 <default_pmm_manager+0x190>
ffffffffc0202324:	00004617          	auipc	a2,0x4
ffffffffc0202328:	35c60613          	addi	a2,a2,860 # ffffffffc0206680 <commands+0x7f0>
ffffffffc020232c:	18a00593          	li	a1,394
ffffffffc0202330:	00005517          	auipc	a0,0x5
ffffffffc0202334:	85050513          	addi	a0,a0,-1968 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc0202338:	916fe0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc020233c:	b53ff0ef          	jal	ra,ffffffffc0201e8e <pa2page.part.0>

ffffffffc0202340 <exit_range>:
{
ffffffffc0202340:	7175                	addi	sp,sp,-144
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202342:	00c5e7b3          	or	a5,a1,a2
{
ffffffffc0202346:	e506                	sd	ra,136(sp)
ffffffffc0202348:	e122                	sd	s0,128(sp)
ffffffffc020234a:	fca6                	sd	s1,120(sp)
ffffffffc020234c:	f8ca                	sd	s2,112(sp)
ffffffffc020234e:	f4ce                	sd	s3,104(sp)
ffffffffc0202350:	f0d2                	sd	s4,96(sp)
ffffffffc0202352:	ecd6                	sd	s5,88(sp)
ffffffffc0202354:	e8da                	sd	s6,80(sp)
ffffffffc0202356:	e4de                	sd	s7,72(sp)
ffffffffc0202358:	e0e2                	sd	s8,64(sp)
ffffffffc020235a:	fc66                	sd	s9,56(sp)
ffffffffc020235c:	f86a                	sd	s10,48(sp)
ffffffffc020235e:	f46e                	sd	s11,40(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202360:	17d2                	slli	a5,a5,0x34
ffffffffc0202362:	1e079d63          	bnez	a5,ffffffffc020255c <exit_range+0x21c>
    assert(USER_ACCESS(start, end));
ffffffffc0202366:	002007b7          	lui	a5,0x200
ffffffffc020236a:	22f5e763          	bltu	a1,a5,ffffffffc0202598 <exit_range+0x258>
ffffffffc020236e:	8ab2                	mv	s5,a2
ffffffffc0202370:	22c5f463          	bgeu	a1,a2,ffffffffc0202598 <exit_range+0x258>
ffffffffc0202374:	4785                	li	a5,1
ffffffffc0202376:	07fe                	slli	a5,a5,0x1f
ffffffffc0202378:	22c7e063          	bltu	a5,a2,ffffffffc0202598 <exit_range+0x258>
    d1start = ROUNDDOWN(start, PDSIZE);
ffffffffc020237c:	c0000a37          	lui	s4,0xc0000
    d0start = ROUNDDOWN(start, PTSIZE);
ffffffffc0202380:	ffe00437          	lui	s0,0xffe00
    return KADDR(page2pa(page));
ffffffffc0202384:	5bfd                	li	s7,-1
ffffffffc0202386:	8b2a                	mv	s6,a0
    d1start = ROUNDDOWN(start, PDSIZE);
ffffffffc0202388:	0145fa33          	and	s4,a1,s4
    d0start = ROUNDDOWN(start, PTSIZE);
ffffffffc020238c:	8c6d                	and	s0,s0,a1
    if (PPN(pa) >= npage)
ffffffffc020238e:	000c8c17          	auipc	s8,0xc8
ffffffffc0202392:	5f2c0c13          	addi	s8,s8,1522 # ffffffffc02ca980 <npage>
    return KADDR(page2pa(page));
ffffffffc0202396:	00cbdb93          	srli	s7,s7,0xc
    return &pages[PPN(pa) - nbase];
ffffffffc020239a:	000c8d17          	auipc	s10,0xc8
ffffffffc020239e:	5eed0d13          	addi	s10,s10,1518 # ffffffffc02ca988 <pages>
        pmm_manager->free_pages(base, n);
ffffffffc02023a2:	000c8c97          	auipc	s9,0xc8
ffffffffc02023a6:	5eec8c93          	addi	s9,s9,1518 # ffffffffc02ca990 <pmm_manager>
ffffffffc02023aa:	a809                	j	ffffffffc02023bc <exit_range+0x7c>
        d1start += PDSIZE;
ffffffffc02023ac:	40000437          	lui	s0,0x40000
ffffffffc02023b0:	9452                	add	s0,s0,s4
    } while (d1start != 0 && d1start < end);
ffffffffc02023b2:	12040e63          	beqz	s0,ffffffffc02024ee <exit_range+0x1ae>
ffffffffc02023b6:	13547c63          	bgeu	s0,s5,ffffffffc02024ee <exit_range+0x1ae>
ffffffffc02023ba:	8a22                	mv	s4,s0
        pde1 = pgdir[PDX1(d1start)];
ffffffffc02023bc:	01ea5993          	srli	s3,s4,0x1e
ffffffffc02023c0:	1ff9f993          	andi	s3,s3,511
ffffffffc02023c4:	098e                	slli	s3,s3,0x3
ffffffffc02023c6:	99da                	add	s3,s3,s6
ffffffffc02023c8:	0009bd83          	ld	s11,0(s3)
        if (pde1 & PTE_V)
ffffffffc02023cc:	001df793          	andi	a5,s11,1
ffffffffc02023d0:	dff1                	beqz	a5,ffffffffc02023ac <exit_range+0x6c>
    if (PPN(pa) >= npage)
ffffffffc02023d2:	000c3783          	ld	a5,0(s8)
    return pa2page(PDE_ADDR(pde));
ffffffffc02023d6:	0d8a                	slli	s11,s11,0x2
ffffffffc02023d8:	00cddd93          	srli	s11,s11,0xc
    if (PPN(pa) >= npage)
ffffffffc02023dc:	1afdfc63          	bgeu	s11,a5,ffffffffc0202594 <exit_range+0x254>
    return &pages[PPN(pa) - nbase];
ffffffffc02023e0:	fff80737          	lui	a4,0xfff80
ffffffffc02023e4:	976e                	add	a4,a4,s11
    return page - pages + nbase;
ffffffffc02023e6:	000806b7          	lui	a3,0x80
ffffffffc02023ea:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc02023ec:	0176f633          	and	a2,a3,s7
    return &pages[PPN(pa) - nbase];
ffffffffc02023f0:	071a                	slli	a4,a4,0x6
    return page2ppn(page) << PGSHIFT;
ffffffffc02023f2:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02023f4:	18f67463          	bgeu	a2,a5,ffffffffc020257c <exit_range+0x23c>
ffffffffc02023f8:	000c8817          	auipc	a6,0xc8
ffffffffc02023fc:	5a080813          	addi	a6,a6,1440 # ffffffffc02ca998 <va_pa_offset>
ffffffffc0202400:	00083483          	ld	s1,0(a6)
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc0202404:	40000637          	lui	a2,0x40000
    return &pages[PPN(pa) - nbase];
ffffffffc0202408:	fff808b7          	lui	a7,0xfff80
    return KADDR(page2pa(page));
ffffffffc020240c:	94b6                	add	s1,s1,a3
    return page - pages + nbase;
ffffffffc020240e:	00080337          	lui	t1,0x80
ffffffffc0202412:	9652                	add	a2,a2,s4
ffffffffc0202414:	a809                	j	ffffffffc0202426 <exit_range+0xe6>
                d0start += PTSIZE;
ffffffffc0202416:	002007b7          	lui	a5,0x200
ffffffffc020241a:	943e                	add	s0,s0,a5
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc020241c:	c849                	beqz	s0,ffffffffc02024ae <exit_range+0x16e>
ffffffffc020241e:	08c47863          	bgeu	s0,a2,ffffffffc02024ae <exit_range+0x16e>
ffffffffc0202422:	09547663          	bgeu	s0,s5,ffffffffc02024ae <exit_range+0x16e>
                pde0 = pd0[PDX0(d0start)];
ffffffffc0202426:	01545913          	srli	s2,s0,0x15
ffffffffc020242a:	1ff97913          	andi	s2,s2,511
ffffffffc020242e:	090e                	slli	s2,s2,0x3
ffffffffc0202430:	9926                	add	s2,s2,s1
ffffffffc0202432:	00093783          	ld	a5,0(s2)
                if (pde0 & PTE_V)
ffffffffc0202436:	0017f693          	andi	a3,a5,1
ffffffffc020243a:	def1                	beqz	a3,ffffffffc0202416 <exit_range+0xd6>
    if (PPN(pa) >= npage)
ffffffffc020243c:	000c3583          	ld	a1,0(s8)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202440:	078a                	slli	a5,a5,0x2
ffffffffc0202442:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202444:	14b7f863          	bgeu	a5,a1,ffffffffc0202594 <exit_range+0x254>
    return &pages[PPN(pa) - nbase];
ffffffffc0202448:	97c6                	add	a5,a5,a7
    return page - pages + nbase;
ffffffffc020244a:	006786b3          	add	a3,a5,t1
    return KADDR(page2pa(page));
ffffffffc020244e:	0176fe33          	and	t3,a3,s7
    return &pages[PPN(pa) - nbase];
ffffffffc0202452:	00679513          	slli	a0,a5,0x6
    return page2ppn(page) << PGSHIFT;
ffffffffc0202456:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202458:	12be7263          	bgeu	t3,a1,ffffffffc020257c <exit_range+0x23c>
ffffffffc020245c:	00083783          	ld	a5,0(a6)
ffffffffc0202460:	6585                	lui	a1,0x1
ffffffffc0202462:	96be                	add	a3,a3,a5
                    for (int i = 0; i < NPTEENTRY; i++)
ffffffffc0202464:	95b6                	add	a1,a1,a3
                        if (pt[i] & PTE_V)
ffffffffc0202466:	629c                	ld	a5,0(a3)
ffffffffc0202468:	8b85                	andi	a5,a5,1
ffffffffc020246a:	f7d5                	bnez	a5,ffffffffc0202416 <exit_range+0xd6>
                    for (int i = 0; i < NPTEENTRY; i++)
ffffffffc020246c:	06a1                	addi	a3,a3,8
ffffffffc020246e:	fed59ce3          	bne	a1,a3,ffffffffc0202466 <exit_range+0x126>
    return &pages[PPN(pa) - nbase];
ffffffffc0202472:	000d3783          	ld	a5,0(s10)
ffffffffc0202476:	953e                	add	a0,a0,a5
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202478:	100027f3          	csrr	a5,sstatus
ffffffffc020247c:	8b89                	andi	a5,a5,2
ffffffffc020247e:	e7d9                	bnez	a5,ffffffffc020250c <exit_range+0x1cc>
        pmm_manager->free_pages(base, n);
ffffffffc0202480:	000cb783          	ld	a5,0(s9)
ffffffffc0202484:	4585                	li	a1,1
ffffffffc0202486:	e832                	sd	a2,16(sp)
ffffffffc0202488:	739c                	ld	a5,32(a5)
ffffffffc020248a:	e43a                	sd	a4,8(sp)
ffffffffc020248c:	9782                	jalr	a5
    if (flag)
ffffffffc020248e:	6722                	ld	a4,8(sp)
ffffffffc0202490:	6642                	ld	a2,16(sp)
                        pd0[PDX0(d0start)] = 0;
ffffffffc0202492:	000c8817          	auipc	a6,0xc8
ffffffffc0202496:	50680813          	addi	a6,a6,1286 # ffffffffc02ca998 <va_pa_offset>
ffffffffc020249a:	fff808b7          	lui	a7,0xfff80
ffffffffc020249e:	00080337          	lui	t1,0x80
ffffffffc02024a2:	00093023          	sd	zero,0(s2)
                d0start += PTSIZE;
ffffffffc02024a6:	002007b7          	lui	a5,0x200
ffffffffc02024aa:	943e                	add	s0,s0,a5
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc02024ac:	f82d                	bnez	s0,ffffffffc020241e <exit_range+0xde>
ffffffffc02024ae:	6685                	lui	a3,0x1
ffffffffc02024b0:	96a6                	add	a3,a3,s1
                if (pd0[i] & PTE_V)
ffffffffc02024b2:	609c                	ld	a5,0(s1)
ffffffffc02024b4:	8b85                	andi	a5,a5,1
ffffffffc02024b6:	ee079be3          	bnez	a5,ffffffffc02023ac <exit_range+0x6c>
            for (int i = 0; i < NPDEENTRY; i++)
ffffffffc02024ba:	04a1                	addi	s1,s1,8
ffffffffc02024bc:	fe969be3          	bne	a3,s1,ffffffffc02024b2 <exit_range+0x172>
    if (PPN(pa) >= npage)
ffffffffc02024c0:	000c3783          	ld	a5,0(s8)
ffffffffc02024c4:	0cfdf863          	bgeu	s11,a5,ffffffffc0202594 <exit_range+0x254>
    return &pages[PPN(pa) - nbase];
ffffffffc02024c8:	000d3503          	ld	a0,0(s10)
ffffffffc02024cc:	953a                	add	a0,a0,a4
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02024ce:	100027f3          	csrr	a5,sstatus
ffffffffc02024d2:	8b89                	andi	a5,a5,2
ffffffffc02024d4:	e7b5                	bnez	a5,ffffffffc0202540 <exit_range+0x200>
        pmm_manager->free_pages(base, n);
ffffffffc02024d6:	000cb783          	ld	a5,0(s9)
ffffffffc02024da:	4585                	li	a1,1
ffffffffc02024dc:	739c                	ld	a5,32(a5)
ffffffffc02024de:	9782                	jalr	a5
                pgdir[PDX1(d1start)] = 0;
ffffffffc02024e0:	0009b023          	sd	zero,0(s3)
        d1start += PDSIZE;
ffffffffc02024e4:	40000437          	lui	s0,0x40000
ffffffffc02024e8:	9452                	add	s0,s0,s4
    } while (d1start != 0 && d1start < end);
ffffffffc02024ea:	ec0416e3          	bnez	s0,ffffffffc02023b6 <exit_range+0x76>
}
ffffffffc02024ee:	60aa                	ld	ra,136(sp)
ffffffffc02024f0:	640a                	ld	s0,128(sp)
ffffffffc02024f2:	74e6                	ld	s1,120(sp)
ffffffffc02024f4:	7946                	ld	s2,112(sp)
ffffffffc02024f6:	79a6                	ld	s3,104(sp)
ffffffffc02024f8:	7a06                	ld	s4,96(sp)
ffffffffc02024fa:	6ae6                	ld	s5,88(sp)
ffffffffc02024fc:	6b46                	ld	s6,80(sp)
ffffffffc02024fe:	6ba6                	ld	s7,72(sp)
ffffffffc0202500:	6c06                	ld	s8,64(sp)
ffffffffc0202502:	7ce2                	ld	s9,56(sp)
ffffffffc0202504:	7d42                	ld	s10,48(sp)
ffffffffc0202506:	7da2                	ld	s11,40(sp)
ffffffffc0202508:	6149                	addi	sp,sp,144
ffffffffc020250a:	8082                	ret
ffffffffc020250c:	ec32                	sd	a2,24(sp)
ffffffffc020250e:	e43a                	sd	a4,8(sp)
        intr_disable();
ffffffffc0202510:	e82a                	sd	a0,16(sp)
ffffffffc0202512:	c62fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202516:	000cb783          	ld	a5,0(s9)
ffffffffc020251a:	6542                	ld	a0,16(sp)
ffffffffc020251c:	4585                	li	a1,1
ffffffffc020251e:	739c                	ld	a5,32(a5)
ffffffffc0202520:	9782                	jalr	a5
        intr_enable();
ffffffffc0202522:	c4cfe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202526:	6662                	ld	a2,24(sp)
ffffffffc0202528:	6722                	ld	a4,8(sp)
ffffffffc020252a:	00080337          	lui	t1,0x80
ffffffffc020252e:	fff808b7          	lui	a7,0xfff80
ffffffffc0202532:	000c8817          	auipc	a6,0xc8
ffffffffc0202536:	46680813          	addi	a6,a6,1126 # ffffffffc02ca998 <va_pa_offset>
                        pd0[PDX0(d0start)] = 0;
ffffffffc020253a:	00093023          	sd	zero,0(s2)
ffffffffc020253e:	b7a5                	j	ffffffffc02024a6 <exit_range+0x166>
ffffffffc0202540:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202542:	c32fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202546:	000cb783          	ld	a5,0(s9)
ffffffffc020254a:	6522                	ld	a0,8(sp)
ffffffffc020254c:	4585                	li	a1,1
ffffffffc020254e:	739c                	ld	a5,32(a5)
ffffffffc0202550:	9782                	jalr	a5
        intr_enable();
ffffffffc0202552:	c1cfe0ef          	jal	ra,ffffffffc020096e <intr_enable>
                pgdir[PDX1(d1start)] = 0;
ffffffffc0202556:	0009b023          	sd	zero,0(s3)
ffffffffc020255a:	b769                	j	ffffffffc02024e4 <exit_range+0x1a4>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc020255c:	00004697          	auipc	a3,0x4
ffffffffc0202560:	63468693          	addi	a3,a3,1588 # ffffffffc0206b90 <default_pmm_manager+0x160>
ffffffffc0202564:	00004617          	auipc	a2,0x4
ffffffffc0202568:	11c60613          	addi	a2,a2,284 # ffffffffc0206680 <commands+0x7f0>
ffffffffc020256c:	19e00593          	li	a1,414
ffffffffc0202570:	00004517          	auipc	a0,0x4
ffffffffc0202574:	61050513          	addi	a0,a0,1552 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc0202578:	ed7fd0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc020257c:	00004617          	auipc	a2,0x4
ffffffffc0202580:	54460613          	addi	a2,a2,1348 # ffffffffc0206ac0 <default_pmm_manager+0x90>
ffffffffc0202584:	07200593          	li	a1,114
ffffffffc0202588:	00004517          	auipc	a0,0x4
ffffffffc020258c:	50850513          	addi	a0,a0,1288 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc0202590:	ebffd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0202594:	8fbff0ef          	jal	ra,ffffffffc0201e8e <pa2page.part.0>
    assert(USER_ACCESS(start, end));
ffffffffc0202598:	00004697          	auipc	a3,0x4
ffffffffc020259c:	62868693          	addi	a3,a3,1576 # ffffffffc0206bc0 <default_pmm_manager+0x190>
ffffffffc02025a0:	00004617          	auipc	a2,0x4
ffffffffc02025a4:	0e060613          	addi	a2,a2,224 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02025a8:	19f00593          	li	a1,415
ffffffffc02025ac:	00004517          	auipc	a0,0x4
ffffffffc02025b0:	5d450513          	addi	a0,a0,1492 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02025b4:	e9bfd0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02025b8 <cow_protect_range>:
    while (start < end)
ffffffffc02025b8:	06c5fa63          	bgeu	a1,a2,ffffffffc020262c <cow_protect_range+0x74>
{
ffffffffc02025bc:	7139                	addi	sp,sp,-64
ffffffffc02025be:	f822                	sd	s0,48(sp)
ffffffffc02025c0:	f426                	sd	s1,40(sp)
ffffffffc02025c2:	f04a                	sd	s2,32(sp)
ffffffffc02025c4:	ec4e                	sd	s3,24(sp)
ffffffffc02025c6:	e852                	sd	s4,16(sp)
ffffffffc02025c8:	e456                	sd	s5,8(sp)
ffffffffc02025ca:	e05a                	sd	s6,0(sp)
ffffffffc02025cc:	fc06                	sd	ra,56(sp)
ffffffffc02025ce:	842e                	mv	s0,a1
ffffffffc02025d0:	84b2                	mv	s1,a2
ffffffffc02025d2:	892a                	mv	s2,a0
        if ((*pte & (PTE_V | PTE_W)) == (PTE_V | PTE_W))
ffffffffc02025d4:	4a15                	li	s4,5
        start += PGSIZE;
ffffffffc02025d6:	6985                	lui	s3,0x1
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc02025d8:	00200b37          	lui	s6,0x200
ffffffffc02025dc:	ffe00ab7          	lui	s5,0xffe00
        pte_t *pte = get_pte(pgdir, start, 0);
ffffffffc02025e0:	85a2                	mv	a1,s0
ffffffffc02025e2:	4601                	li	a2,0
ffffffffc02025e4:	854a                	mv	a0,s2
ffffffffc02025e6:	999ff0ef          	jal	ra,ffffffffc0201f7e <get_pte>
        if (pte == NULL)
ffffffffc02025ea:	c91d                	beqz	a0,ffffffffc0202620 <cow_protect_range+0x68>
        if ((*pte & (PTE_V | PTE_W)) == (PTE_V | PTE_W))
ffffffffc02025ec:	611c                	ld	a5,0(a0)
        start += PGSIZE;
ffffffffc02025ee:	944e                	add	s0,s0,s3
        if ((*pte & (PTE_V | PTE_W)) == (PTE_V | PTE_W))
ffffffffc02025f0:	0057f713          	andi	a4,a5,5
ffffffffc02025f4:	01470e63          	beq	a4,s4,ffffffffc0202610 <cow_protect_range+0x58>
    while (start < end)
ffffffffc02025f8:	fe9464e3          	bltu	s0,s1,ffffffffc02025e0 <cow_protect_range+0x28>
}
ffffffffc02025fc:	70e2                	ld	ra,56(sp)
ffffffffc02025fe:	7442                	ld	s0,48(sp)
ffffffffc0202600:	74a2                	ld	s1,40(sp)
ffffffffc0202602:	7902                	ld	s2,32(sp)
ffffffffc0202604:	69e2                	ld	s3,24(sp)
ffffffffc0202606:	6a42                	ld	s4,16(sp)
ffffffffc0202608:	6aa2                	ld	s5,8(sp)
ffffffffc020260a:	6b02                	ld	s6,0(sp)
ffffffffc020260c:	6121                	addi	sp,sp,64
ffffffffc020260e:	8082                	ret
            *pte = (*pte & ~PTE_W) | PTE_COW;
ffffffffc0202610:	efb7f793          	andi	a5,a5,-261
ffffffffc0202614:	1007e793          	ori	a5,a5,256
ffffffffc0202618:	e11c                	sd	a5,0(a0)
    while (start < end)
ffffffffc020261a:	fc9463e3          	bltu	s0,s1,ffffffffc02025e0 <cow_protect_range+0x28>
ffffffffc020261e:	bff9                	j	ffffffffc02025fc <cow_protect_range+0x44>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc0202620:	945a                	add	s0,s0,s6
ffffffffc0202622:	01547433          	and	s0,s0,s5
    while (start < end)
ffffffffc0202626:	fa946de3          	bltu	s0,s1,ffffffffc02025e0 <cow_protect_range+0x28>
ffffffffc020262a:	bfc9                	j	ffffffffc02025fc <cow_protect_range+0x44>
ffffffffc020262c:	8082                	ret

ffffffffc020262e <page_remove>:
{
ffffffffc020262e:	1101                	addi	sp,sp,-32
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0202630:	4601                	li	a2,0
{
ffffffffc0202632:	e822                	sd	s0,16(sp)
ffffffffc0202634:	ec06                	sd	ra,24(sp)
ffffffffc0202636:	e426                	sd	s1,8(sp)
ffffffffc0202638:	842e                	mv	s0,a1
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc020263a:	945ff0ef          	jal	ra,ffffffffc0201f7e <get_pte>
    if (ptep != NULL && (*ptep & PTE_V))
ffffffffc020263e:	c509                	beqz	a0,ffffffffc0202648 <page_remove+0x1a>
ffffffffc0202640:	611c                	ld	a5,0(a0)
ffffffffc0202642:	0017f713          	andi	a4,a5,1
ffffffffc0202646:	e711                	bnez	a4,ffffffffc0202652 <page_remove+0x24>
}
ffffffffc0202648:	60e2                	ld	ra,24(sp)
ffffffffc020264a:	6442                	ld	s0,16(sp)
ffffffffc020264c:	64a2                	ld	s1,8(sp)
ffffffffc020264e:	6105                	addi	sp,sp,32
ffffffffc0202650:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc0202652:	078a                	slli	a5,a5,0x2
ffffffffc0202654:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202656:	000c8717          	auipc	a4,0xc8
ffffffffc020265a:	32a73703          	ld	a4,810(a4) # ffffffffc02ca980 <npage>
ffffffffc020265e:	06e7f463          	bgeu	a5,a4,ffffffffc02026c6 <page_remove+0x98>
    return &pages[PPN(pa) - nbase];
ffffffffc0202662:	fff80737          	lui	a4,0xfff80
ffffffffc0202666:	97ba                	add	a5,a5,a4
ffffffffc0202668:	000c8497          	auipc	s1,0xc8
ffffffffc020266c:	3204b483          	ld	s1,800(s1) # ffffffffc02ca988 <pages>
ffffffffc0202670:	079a                	slli	a5,a5,0x6
ffffffffc0202672:	94be                	add	s1,s1,a5
        *ptep = 0;
ffffffffc0202674:	00053023          	sd	zero,0(a0)
    asm volatile("sfence.vma %0" : : "r"(la) : "memory");
ffffffffc0202678:	12040073          	sfence.vma	s0
    page->ref -= 1;
ffffffffc020267c:	409c                	lw	a5,0(s1)
ffffffffc020267e:	fff7871b          	addiw	a4,a5,-1
ffffffffc0202682:	c098                	sw	a4,0(s1)
        if (page_ref_dec(page) == 0)
ffffffffc0202684:	f371                	bnez	a4,ffffffffc0202648 <page_remove+0x1a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202686:	100027f3          	csrr	a5,sstatus
ffffffffc020268a:	8b89                	andi	a5,a5,2
ffffffffc020268c:	ef89                	bnez	a5,ffffffffc02026a6 <page_remove+0x78>
}
ffffffffc020268e:	6442                	ld	s0,16(sp)
        pmm_manager->free_pages(base, n);
ffffffffc0202690:	000c8797          	auipc	a5,0xc8
ffffffffc0202694:	3007b783          	ld	a5,768(a5) # ffffffffc02ca990 <pmm_manager>
}
ffffffffc0202698:	60e2                	ld	ra,24(sp)
        pmm_manager->free_pages(base, n);
ffffffffc020269a:	739c                	ld	a5,32(a5)
ffffffffc020269c:	8526                	mv	a0,s1
}
ffffffffc020269e:	64a2                	ld	s1,8(sp)
        pmm_manager->free_pages(base, n);
ffffffffc02026a0:	4585                	li	a1,1
}
ffffffffc02026a2:	6105                	addi	sp,sp,32
        pmm_manager->free_pages(base, n);
ffffffffc02026a4:	8782                	jr	a5
        intr_disable();
ffffffffc02026a6:	acefe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc02026aa:	000c8797          	auipc	a5,0xc8
ffffffffc02026ae:	2e67b783          	ld	a5,742(a5) # ffffffffc02ca990 <pmm_manager>
ffffffffc02026b2:	739c                	ld	a5,32(a5)
ffffffffc02026b4:	8526                	mv	a0,s1
ffffffffc02026b6:	4585                	li	a1,1
ffffffffc02026b8:	9782                	jalr	a5
}
ffffffffc02026ba:	6442                	ld	s0,16(sp)
ffffffffc02026bc:	60e2                	ld	ra,24(sp)
ffffffffc02026be:	64a2                	ld	s1,8(sp)
ffffffffc02026c0:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc02026c2:	aacfe06f          	j	ffffffffc020096e <intr_enable>
ffffffffc02026c6:	fc8ff0ef          	jal	ra,ffffffffc0201e8e <pa2page.part.0>

ffffffffc02026ca <page_insert>:
{
ffffffffc02026ca:	7139                	addi	sp,sp,-64
ffffffffc02026cc:	f426                	sd	s1,40(sp)
    bool had_pgdir_entry = (pgdir[PDX1(la)] & PTE_V) != 0;
ffffffffc02026ce:	01e65493          	srli	s1,a2,0x1e
ffffffffc02026d2:	1ff4f493          	andi	s1,s1,511
{
ffffffffc02026d6:	ec4e                	sd	s3,24(sp)
    bool had_pgdir_entry = (pgdir[PDX1(la)] & PTE_V) != 0;
ffffffffc02026d8:	048e                	slli	s1,s1,0x3
{
ffffffffc02026da:	89b2                	mv	s3,a2
ffffffffc02026dc:	f822                	sd	s0,48(sp)
    bool had_pgdir_entry = (pgdir[PDX1(la)] & PTE_V) != 0;
ffffffffc02026de:	94aa                	add	s1,s1,a0
{
ffffffffc02026e0:	842e                	mv	s0,a1
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc02026e2:	4605                	li	a2,1
ffffffffc02026e4:	85ce                	mv	a1,s3
{
ffffffffc02026e6:	f04a                	sd	s2,32(sp)
ffffffffc02026e8:	e456                	sd	s5,8(sp)
ffffffffc02026ea:	e05a                	sd	s6,0(sp)
ffffffffc02026ec:	fc06                	sd	ra,56(sp)
ffffffffc02026ee:	e852                	sd	s4,16(sp)
    bool had_pgdir_entry = (pgdir[PDX1(la)] & PTE_V) != 0;
ffffffffc02026f0:	0004bb03          	ld	s6,0(s1)
{
ffffffffc02026f4:	8aaa                	mv	s5,a0
ffffffffc02026f6:	8936                	mv	s2,a3
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc02026f8:	887ff0ef          	jal	ra,ffffffffc0201f7e <get_pte>
    if (ptep == NULL)
ffffffffc02026fc:	c159                	beqz	a0,ffffffffc0202782 <page_insert+0xb8>
    page->ref += 1;
ffffffffc02026fe:	4014                	lw	a3,0(s0)
    if (*ptep & PTE_V)
ffffffffc0202700:	611c                	ld	a5,0(a0)
ffffffffc0202702:	8a2a                	mv	s4,a0
ffffffffc0202704:	0016871b          	addiw	a4,a3,1
ffffffffc0202708:	c018                	sw	a4,0(s0)
ffffffffc020270a:	0017f713          	andi	a4,a5,1
ffffffffc020270e:	ef15                	bnez	a4,ffffffffc020274a <page_insert+0x80>
    return page - pages + nbase;
ffffffffc0202710:	000c8717          	auipc	a4,0xc8
ffffffffc0202714:	27873703          	ld	a4,632(a4) # ffffffffc02ca988 <pages>
ffffffffc0202718:	8c19                	sub	s0,s0,a4
ffffffffc020271a:	000807b7          	lui	a5,0x80
ffffffffc020271e:	8419                	srai	s0,s0,0x6
ffffffffc0202720:	943e                	add	s0,s0,a5
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0202722:	042a                	slli	s0,s0,0xa
ffffffffc0202724:	00896933          	or	s2,s2,s0
ffffffffc0202728:	00196913          	ori	s2,s2,1
    *ptep = pte_create(page2ppn(page), perm | PTE_V);
ffffffffc020272c:	012a3023          	sd	s2,0(s4) # ffffffffc0000000 <_binary_obj___user_cowreadonly_out_size+0xffffffffbfff2918>
    asm volatile("sfence.vma %0" : : "r"(la) : "memory");
ffffffffc0202730:	12098073          	sfence.vma	s3
    return 0;
ffffffffc0202734:	4501                	li	a0,0
}
ffffffffc0202736:	70e2                	ld	ra,56(sp)
ffffffffc0202738:	7442                	ld	s0,48(sp)
ffffffffc020273a:	74a2                	ld	s1,40(sp)
ffffffffc020273c:	7902                	ld	s2,32(sp)
ffffffffc020273e:	69e2                	ld	s3,24(sp)
ffffffffc0202740:	6a42                	ld	s4,16(sp)
ffffffffc0202742:	6aa2                	ld	s5,8(sp)
ffffffffc0202744:	6b02                	ld	s6,0(sp)
ffffffffc0202746:	6121                	addi	sp,sp,64
ffffffffc0202748:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc020274a:	078a                	slli	a5,a5,0x2
ffffffffc020274c:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020274e:	000c8717          	auipc	a4,0xc8
ffffffffc0202752:	23273703          	ld	a4,562(a4) # ffffffffc02ca980 <npage>
ffffffffc0202756:	06e7ff63          	bgeu	a5,a4,ffffffffc02027d4 <page_insert+0x10a>
    return &pages[PPN(pa) - nbase];
ffffffffc020275a:	000c8497          	auipc	s1,0xc8
ffffffffc020275e:	22e48493          	addi	s1,s1,558 # ffffffffc02ca988 <pages>
ffffffffc0202762:	6098                	ld	a4,0(s1)
ffffffffc0202764:	fff80637          	lui	a2,0xfff80
ffffffffc0202768:	97b2                	add	a5,a5,a2
ffffffffc020276a:	079a                	slli	a5,a5,0x6
ffffffffc020276c:	97ba                	add	a5,a5,a4
        if (old_page == page)
ffffffffc020276e:	00f40863          	beq	s0,a5,ffffffffc020277e <page_insert+0xb4>
            page_remove(pgdir, la);
ffffffffc0202772:	85ce                	mv	a1,s3
ffffffffc0202774:	8556                	mv	a0,s5
ffffffffc0202776:	eb9ff0ef          	jal	ra,ffffffffc020262e <page_remove>
    return page - pages + nbase;
ffffffffc020277a:	6098                	ld	a4,0(s1)
ffffffffc020277c:	bf71                	j	ffffffffc0202718 <page_insert+0x4e>
    page->ref -= 1;
ffffffffc020277e:	c014                	sw	a3,0(s0)
    return page->ref;
ffffffffc0202780:	bf61                	j	ffffffffc0202718 <page_insert+0x4e>
    bool had_pgdir_entry = (pgdir[PDX1(la)] & PTE_V) != 0;
ffffffffc0202782:	001b7b13          	andi	s6,s6,1
        if (!had_pgdir_entry && (pgdir[PDX1(la)] & PTE_V))
ffffffffc0202786:	000b1663          	bnez	s6,ffffffffc0202792 <page_insert+0xc8>
ffffffffc020278a:	609c                	ld	a5,0(s1)
ffffffffc020278c:	0017f713          	andi	a4,a5,1
ffffffffc0202790:	e319                	bnez	a4,ffffffffc0202796 <page_insert+0xcc>
        return -E_NO_MEM;
ffffffffc0202792:	5571                	li	a0,-4
ffffffffc0202794:	b74d                	j	ffffffffc0202736 <page_insert+0x6c>
    return pa2page(PDE_ADDR(pde));
ffffffffc0202796:	078a                	slli	a5,a5,0x2
ffffffffc0202798:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020279a:	000c8717          	auipc	a4,0xc8
ffffffffc020279e:	1e673703          	ld	a4,486(a4) # ffffffffc02ca980 <npage>
ffffffffc02027a2:	02e7f963          	bgeu	a5,a4,ffffffffc02027d4 <page_insert+0x10a>
    return &pages[PPN(pa) - nbase];
ffffffffc02027a6:	fff80737          	lui	a4,0xfff80
ffffffffc02027aa:	97ba                	add	a5,a5,a4
ffffffffc02027ac:	000c8517          	auipc	a0,0xc8
ffffffffc02027b0:	1dc53503          	ld	a0,476(a0) # ffffffffc02ca988 <pages>
ffffffffc02027b4:	079a                	slli	a5,a5,0x6
ffffffffc02027b6:	953e                	add	a0,a0,a5
            pgdir[PDX1(la)] = 0;
ffffffffc02027b8:	0004b023          	sd	zero,0(s1)
    asm volatile("sfence.vma %0" : : "r"(la) : "memory");
ffffffffc02027bc:	12098073          	sfence.vma	s3
    page->ref -= 1;
ffffffffc02027c0:	411c                	lw	a5,0(a0)
ffffffffc02027c2:	fff7871b          	addiw	a4,a5,-1
ffffffffc02027c6:	c118                	sw	a4,0(a0)
            if (page_ref_dec(table) == 0)
ffffffffc02027c8:	f769                	bnez	a4,ffffffffc0202792 <page_insert+0xc8>
                free_page(table);
ffffffffc02027ca:	4585                	li	a1,1
ffffffffc02027cc:	f38ff0ef          	jal	ra,ffffffffc0201f04 <free_pages>
        return -E_NO_MEM;
ffffffffc02027d0:	5571                	li	a0,-4
ffffffffc02027d2:	b795                	j	ffffffffc0202736 <page_insert+0x6c>
ffffffffc02027d4:	ebaff0ef          	jal	ra,ffffffffc0201e8e <pa2page.part.0>

ffffffffc02027d8 <copy_range>:
{
ffffffffc02027d8:	7175                	addi	sp,sp,-144
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02027da:	00d667b3          	or	a5,a2,a3
{
ffffffffc02027de:	e506                	sd	ra,136(sp)
ffffffffc02027e0:	e122                	sd	s0,128(sp)
ffffffffc02027e2:	fca6                	sd	s1,120(sp)
ffffffffc02027e4:	f8ca                	sd	s2,112(sp)
ffffffffc02027e6:	f4ce                	sd	s3,104(sp)
ffffffffc02027e8:	f0d2                	sd	s4,96(sp)
ffffffffc02027ea:	ecd6                	sd	s5,88(sp)
ffffffffc02027ec:	e8da                	sd	s6,80(sp)
ffffffffc02027ee:	e4de                	sd	s7,72(sp)
ffffffffc02027f0:	e0e2                	sd	s8,64(sp)
ffffffffc02027f2:	fc66                	sd	s9,56(sp)
ffffffffc02027f4:	f86a                	sd	s10,48(sp)
ffffffffc02027f6:	f46e                	sd	s11,40(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02027f8:	17d2                	slli	a5,a5,0x34
ffffffffc02027fa:	1e079663          	bnez	a5,ffffffffc02029e6 <copy_range+0x20e>
    assert(USER_ACCESS(start, end));
ffffffffc02027fe:	002007b7          	lui	a5,0x200
ffffffffc0202802:	8432                	mv	s0,a2
ffffffffc0202804:	1af66563          	bltu	a2,a5,ffffffffc02029ae <copy_range+0x1d6>
ffffffffc0202808:	84b6                	mv	s1,a3
ffffffffc020280a:	1ad67263          	bgeu	a2,a3,ffffffffc02029ae <copy_range+0x1d6>
ffffffffc020280e:	4785                	li	a5,1
ffffffffc0202810:	07fe                	slli	a5,a5,0x1f
ffffffffc0202812:	18d7ee63          	bltu	a5,a3,ffffffffc02029ae <copy_range+0x1d6>
    return KADDR(page2pa(page));
ffffffffc0202816:	5c7d                	li	s8,-1
ffffffffc0202818:	00cc5793          	srli	a5,s8,0xc
ffffffffc020281c:	8aaa                	mv	s5,a0
ffffffffc020281e:	892e                	mv	s2,a1
ffffffffc0202820:	8a3a                	mv	s4,a4
        start += PGSIZE;
ffffffffc0202822:	6985                	lui	s3,0x1
    if (PPN(pa) >= npage)
ffffffffc0202824:	000c8b97          	auipc	s7,0xc8
ffffffffc0202828:	15cb8b93          	addi	s7,s7,348 # ffffffffc02ca980 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc020282c:	000c8b17          	auipc	s6,0xc8
ffffffffc0202830:	15cb0b13          	addi	s6,s6,348 # ffffffffc02ca988 <pages>
ffffffffc0202834:	fff80cb7          	lui	s9,0xfff80
    return KADDR(page2pa(page));
ffffffffc0202838:	e43e                	sd	a5,8(sp)
        page = pmm_manager->alloc_pages(n);
ffffffffc020283a:	000c8d17          	auipc	s10,0xc8
ffffffffc020283e:	156d0d13          	addi	s10,s10,342 # ffffffffc02ca990 <pmm_manager>
        pte_t *pte = get_pte(from, start, 0);
ffffffffc0202842:	4601                	li	a2,0
ffffffffc0202844:	85a2                	mv	a1,s0
ffffffffc0202846:	854a                	mv	a0,s2
ffffffffc0202848:	f36ff0ef          	jal	ra,ffffffffc0201f7e <get_pte>
        if (pte == NULL)
ffffffffc020284c:	c959                	beqz	a0,ffffffffc02028e2 <copy_range+0x10a>
        if (*pte & PTE_V)
ffffffffc020284e:	6114                	ld	a3,0(a0)
ffffffffc0202850:	0016f793          	andi	a5,a3,1
ffffffffc0202854:	e78d                	bnez	a5,ffffffffc020287e <copy_range+0xa6>
        start += PGSIZE;
ffffffffc0202856:	944e                	add	s0,s0,s3
    while (start < end)
ffffffffc0202858:	fe9465e3          	bltu	s0,s1,ffffffffc0202842 <copy_range+0x6a>
    return 0;
ffffffffc020285c:	4701                	li	a4,0
}
ffffffffc020285e:	60aa                	ld	ra,136(sp)
ffffffffc0202860:	640a                	ld	s0,128(sp)
ffffffffc0202862:	74e6                	ld	s1,120(sp)
ffffffffc0202864:	7946                	ld	s2,112(sp)
ffffffffc0202866:	79a6                	ld	s3,104(sp)
ffffffffc0202868:	7a06                	ld	s4,96(sp)
ffffffffc020286a:	6ae6                	ld	s5,88(sp)
ffffffffc020286c:	6b46                	ld	s6,80(sp)
ffffffffc020286e:	6ba6                	ld	s7,72(sp)
ffffffffc0202870:	6c06                	ld	s8,64(sp)
ffffffffc0202872:	7ce2                	ld	s9,56(sp)
ffffffffc0202874:	7d42                	ld	s10,48(sp)
ffffffffc0202876:	7da2                	ld	s11,40(sp)
ffffffffc0202878:	853a                	mv	a0,a4
ffffffffc020287a:	6149                	addi	sp,sp,144
ffffffffc020287c:	8082                	ret
    if (PPN(pa) >= npage)
ffffffffc020287e:	000bb703          	ld	a4,0(s7)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202882:	00269793          	slli	a5,a3,0x2
ffffffffc0202886:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202888:	14e7f363          	bgeu	a5,a4,ffffffffc02029ce <copy_range+0x1f6>
    return &pages[PPN(pa) - nbase];
ffffffffc020288c:	000b3703          	ld	a4,0(s6)
ffffffffc0202890:	97e6                	add	a5,a5,s9
ffffffffc0202892:	079a                	slli	a5,a5,0x6
            uint32_t perm = *pte & (PTE_USER | PTE_A | PTE_D | PTE_COW);
ffffffffc0202894:	00068c1b          	sext.w	s8,a3
ffffffffc0202898:	00f70db3          	add	s11,a4,a5
ffffffffc020289c:	1df6f693          	andi	a3,a3,479
            if (cow)
ffffffffc02028a0:	040a0a63          	beqz	s4,ffffffffc02028f4 <copy_range+0x11c>
                if (perm & PTE_W)
ffffffffc02028a4:	004c7713          	andi	a4,s8,4
ffffffffc02028a8:	c709                	beqz	a4,ffffffffc02028b2 <copy_range+0xda>
                    perm = (perm & ~PTE_W) | PTE_COW;
ffffffffc02028aa:	0dbc7693          	andi	a3,s8,219
ffffffffc02028ae:	1006e693          	ori	a3,a3,256
            int ret = page_insert(to, dst, start, perm);
ffffffffc02028b2:	8622                	mv	a2,s0
ffffffffc02028b4:	85ee                	mv	a1,s11
ffffffffc02028b6:	8556                	mv	a0,s5
ffffffffc02028b8:	e13ff0ef          	jal	ra,ffffffffc02026ca <page_insert>
ffffffffc02028bc:	872a                	mv	a4,a0
            if (ret != 0)
ffffffffc02028be:	dd41                	beqz	a0,ffffffffc0202856 <copy_range+0x7e>
                if (!cow)
ffffffffc02028c0:	f80a1fe3          	bnez	s4,ffffffffc020285e <copy_range+0x86>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02028c4:	100026f3          	csrr	a3,sstatus
ffffffffc02028c8:	8a89                	andi	a3,a3,2
ffffffffc02028ca:	e42a                	sd	a0,8(sp)
ffffffffc02028cc:	e2f9                	bnez	a3,ffffffffc0202992 <copy_range+0x1ba>
        pmm_manager->free_pages(base, n);
ffffffffc02028ce:	000c8697          	auipc	a3,0xc8
ffffffffc02028d2:	0c26b683          	ld	a3,194(a3) # ffffffffc02ca990 <pmm_manager>
ffffffffc02028d6:	7294                	ld	a3,32(a3)
ffffffffc02028d8:	4585                	li	a1,1
ffffffffc02028da:	856e                	mv	a0,s11
ffffffffc02028dc:	9682                	jalr	a3
    if (flag)
ffffffffc02028de:	6722                	ld	a4,8(sp)
ffffffffc02028e0:	bfbd                	j	ffffffffc020285e <copy_range+0x86>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc02028e2:	00200637          	lui	a2,0x200
ffffffffc02028e6:	9432                	add	s0,s0,a2
ffffffffc02028e8:	ffe00637          	lui	a2,0xffe00
ffffffffc02028ec:	8c71                	and	s0,s0,a2
    while (start < end)
ffffffffc02028ee:	f4946ae3          	bltu	s0,s1,ffffffffc0202842 <copy_range+0x6a>
ffffffffc02028f2:	b7ad                	j	ffffffffc020285c <copy_range+0x84>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02028f4:	10002773          	csrr	a4,sstatus
ffffffffc02028f8:	8b09                	andi	a4,a4,2
ffffffffc02028fa:	ef25                	bnez	a4,ffffffffc0202972 <copy_range+0x19a>
        page = pmm_manager->alloc_pages(n);
ffffffffc02028fc:	000d3703          	ld	a4,0(s10)
ffffffffc0202900:	4505                	li	a0,1
ffffffffc0202902:	e836                	sd	a3,16(sp)
ffffffffc0202904:	6f18                	ld	a4,24(a4)
ffffffffc0202906:	9702                	jalr	a4
ffffffffc0202908:	66c2                	ld	a3,16(sp)
ffffffffc020290a:	88aa                	mv	a7,a0
                if (dst == NULL)
ffffffffc020290c:	08088163          	beqz	a7,ffffffffc020298e <copy_range+0x1b6>
    return page - pages + nbase;
ffffffffc0202910:	000b3703          	ld	a4,0(s6)
    return KADDR(page2pa(page));
ffffffffc0202914:	67a2                	ld	a5,8(sp)
    return page - pages + nbase;
ffffffffc0202916:	00080537          	lui	a0,0x80
ffffffffc020291a:	40e88633          	sub	a2,a7,a4
ffffffffc020291e:	8619                	srai	a2,a2,0x6
    return KADDR(page2pa(page));
ffffffffc0202920:	000bb303          	ld	t1,0(s7)
    return page - pages + nbase;
ffffffffc0202924:	962a                	add	a2,a2,a0
    return KADDR(page2pa(page));
ffffffffc0202926:	00f675b3          	and	a1,a2,a5
    return page2ppn(page) << PGSHIFT;
ffffffffc020292a:	0632                	slli	a2,a2,0xc
    return KADDR(page2pa(page));
ffffffffc020292c:	0e65fa63          	bgeu	a1,t1,ffffffffc0202a20 <copy_range+0x248>
    return page - pages + nbase;
ffffffffc0202930:	40ed87b3          	sub	a5,s11,a4
    return KADDR(page2pa(page));
ffffffffc0202934:	000c8717          	auipc	a4,0xc8
ffffffffc0202938:	06470713          	addi	a4,a4,100 # ffffffffc02ca998 <va_pa_offset>
ffffffffc020293c:	630c                	ld	a1,0(a4)
ffffffffc020293e:	6722                	ld	a4,8(sp)
    return page - pages + nbase;
ffffffffc0202940:	8799                	srai	a5,a5,0x6
ffffffffc0202942:	97aa                	add	a5,a5,a0
    return KADDR(page2pa(page));
ffffffffc0202944:	8f7d                	and	a4,a4,a5
ffffffffc0202946:	00b60533          	add	a0,a2,a1
    return page2ppn(page) << PGSHIFT;
ffffffffc020294a:	07b2                	slli	a5,a5,0xc
    return KADDR(page2pa(page));
ffffffffc020294c:	0a677d63          	bgeu	a4,t1,ffffffffc0202a06 <copy_range+0x22e>
                memcpy(page2kva(dst), page2kva(src), PGSIZE);
ffffffffc0202950:	6605                	lui	a2,0x1
ffffffffc0202952:	95be                	add	a1,a1,a5
ffffffffc0202954:	ec46                	sd	a7,24(sp)
ffffffffc0202956:	e836                	sd	a3,16(sp)
ffffffffc0202958:	2b6030ef          	jal	ra,ffffffffc0205c0e <memcpy>
                if (perm & PTE_COW)
ffffffffc020295c:	68e2                	ld	a7,24(sp)
ffffffffc020295e:	100c7713          	andi	a4,s8,256
ffffffffc0202962:	66c2                	ld	a3,16(sp)
ffffffffc0202964:	8dc6                	mv	s11,a7
ffffffffc0202966:	d731                	beqz	a4,ffffffffc02028b2 <copy_range+0xda>
                    perm = (perm & ~PTE_COW) | PTE_W;
ffffffffc0202968:	0dbc7693          	andi	a3,s8,219
ffffffffc020296c:	0046e693          	ori	a3,a3,4
ffffffffc0202970:	b789                	j	ffffffffc02028b2 <copy_range+0xda>
ffffffffc0202972:	ec36                	sd	a3,24(sp)
        intr_disable();
ffffffffc0202974:	800fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202978:	000d3703          	ld	a4,0(s10)
ffffffffc020297c:	4505                	li	a0,1
ffffffffc020297e:	6f18                	ld	a4,24(a4)
ffffffffc0202980:	9702                	jalr	a4
ffffffffc0202982:	e82a                	sd	a0,16(sp)
        intr_enable();
ffffffffc0202984:	febfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202988:	66e2                	ld	a3,24(sp)
ffffffffc020298a:	68c2                	ld	a7,16(sp)
ffffffffc020298c:	b741                	j	ffffffffc020290c <copy_range+0x134>
                    return -E_NO_MEM;
ffffffffc020298e:	5771                	li	a4,-4
ffffffffc0202990:	b5f9                	j	ffffffffc020285e <copy_range+0x86>
        intr_disable();
ffffffffc0202992:	fe3fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202996:	000c8697          	auipc	a3,0xc8
ffffffffc020299a:	ffa6b683          	ld	a3,-6(a3) # ffffffffc02ca990 <pmm_manager>
ffffffffc020299e:	7294                	ld	a3,32(a3)
ffffffffc02029a0:	4585                	li	a1,1
ffffffffc02029a2:	856e                	mv	a0,s11
ffffffffc02029a4:	9682                	jalr	a3
        intr_enable();
ffffffffc02029a6:	fc9fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02029aa:	6722                	ld	a4,8(sp)
ffffffffc02029ac:	bd4d                	j	ffffffffc020285e <copy_range+0x86>
    assert(USER_ACCESS(start, end));
ffffffffc02029ae:	00004697          	auipc	a3,0x4
ffffffffc02029b2:	21268693          	addi	a3,a3,530 # ffffffffc0206bc0 <default_pmm_manager+0x190>
ffffffffc02029b6:	00004617          	auipc	a2,0x4
ffffffffc02029ba:	cca60613          	addi	a2,a2,-822 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02029be:	1e600593          	li	a1,486
ffffffffc02029c2:	00004517          	auipc	a0,0x4
ffffffffc02029c6:	1be50513          	addi	a0,a0,446 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02029ca:	a85fd0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc02029ce:	00004617          	auipc	a2,0x4
ffffffffc02029d2:	0d260613          	addi	a2,a2,210 # ffffffffc0206aa0 <default_pmm_manager+0x70>
ffffffffc02029d6:	06a00593          	li	a1,106
ffffffffc02029da:	00004517          	auipc	a0,0x4
ffffffffc02029de:	0b650513          	addi	a0,a0,182 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc02029e2:	a6dfd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02029e6:	00004697          	auipc	a3,0x4
ffffffffc02029ea:	1aa68693          	addi	a3,a3,426 # ffffffffc0206b90 <default_pmm_manager+0x160>
ffffffffc02029ee:	00004617          	auipc	a2,0x4
ffffffffc02029f2:	c9260613          	addi	a2,a2,-878 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02029f6:	1e500593          	li	a1,485
ffffffffc02029fa:	00004517          	auipc	a0,0x4
ffffffffc02029fe:	18650513          	addi	a0,a0,390 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc0202a02:	a4dfd0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc0202a06:	86be                	mv	a3,a5
ffffffffc0202a08:	00004617          	auipc	a2,0x4
ffffffffc0202a0c:	0b860613          	addi	a2,a2,184 # ffffffffc0206ac0 <default_pmm_manager+0x90>
ffffffffc0202a10:	07200593          	li	a1,114
ffffffffc0202a14:	00004517          	auipc	a0,0x4
ffffffffc0202a18:	07c50513          	addi	a0,a0,124 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc0202a1c:	a33fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0202a20:	86b2                	mv	a3,a2
ffffffffc0202a22:	07200593          	li	a1,114
ffffffffc0202a26:	00004617          	auipc	a2,0x4
ffffffffc0202a2a:	09a60613          	addi	a2,a2,154 # ffffffffc0206ac0 <default_pmm_manager+0x90>
ffffffffc0202a2e:	00004517          	auipc	a0,0x4
ffffffffc0202a32:	06250513          	addi	a0,a0,98 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc0202a36:	a19fd0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0202a3a <pmm_init>:
    pmm_manager = &default_pmm_manager;
ffffffffc0202a3a:	00004797          	auipc	a5,0x4
ffffffffc0202a3e:	ff678793          	addi	a5,a5,-10 # ffffffffc0206a30 <default_pmm_manager>
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202a42:	638c                	ld	a1,0(a5)
{
ffffffffc0202a44:	7159                	addi	sp,sp,-112
ffffffffc0202a46:	f85a                	sd	s6,48(sp)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202a48:	00004517          	auipc	a0,0x4
ffffffffc0202a4c:	19050513          	addi	a0,a0,400 # ffffffffc0206bd8 <default_pmm_manager+0x1a8>
    pmm_manager = &default_pmm_manager;
ffffffffc0202a50:	000c8b17          	auipc	s6,0xc8
ffffffffc0202a54:	f40b0b13          	addi	s6,s6,-192 # ffffffffc02ca990 <pmm_manager>
{
ffffffffc0202a58:	f486                	sd	ra,104(sp)
ffffffffc0202a5a:	f0a2                	sd	s0,96(sp)
ffffffffc0202a5c:	e4ce                	sd	s3,72(sp)
ffffffffc0202a5e:	eca6                	sd	s1,88(sp)
ffffffffc0202a60:	e8ca                	sd	s2,80(sp)
ffffffffc0202a62:	e0d2                	sd	s4,64(sp)
ffffffffc0202a64:	fc56                	sd	s5,56(sp)
ffffffffc0202a66:	f45e                	sd	s7,40(sp)
ffffffffc0202a68:	f062                	sd	s8,32(sp)
ffffffffc0202a6a:	ec66                	sd	s9,24(sp)
    pmm_manager = &default_pmm_manager;
ffffffffc0202a6c:	00fb3023          	sd	a5,0(s6)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202a70:	f24fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    pmm_manager->init();
ffffffffc0202a74:	000b3783          	ld	a5,0(s6)
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc0202a78:	000c8997          	auipc	s3,0xc8
ffffffffc0202a7c:	f2098993          	addi	s3,s3,-224 # ffffffffc02ca998 <va_pa_offset>
    pmm_manager->init();
ffffffffc0202a80:	679c                	ld	a5,8(a5)
ffffffffc0202a82:	9782                	jalr	a5
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc0202a84:	57f5                	li	a5,-3
ffffffffc0202a86:	07fa                	slli	a5,a5,0x1e
ffffffffc0202a88:	00f9b023          	sd	a5,0(s3)
    uint64_t mem_base = get_memory_base();
ffffffffc0202a8c:	ecffd0ef          	jal	ra,ffffffffc020095a <get_memory_base>
ffffffffc0202a90:	842a                	mv	s0,a0
    uint64_t mem_size = get_memory_size();
ffffffffc0202a92:	ed3fd0ef          	jal	ra,ffffffffc0200964 <get_memory_size>
    if (mem_base == 0 || mem_size == 0) {
ffffffffc0202a96:	060400e3          	beqz	s0,ffffffffc02032f6 <pmm_init+0x8bc>
ffffffffc0202a9a:	8a2a                	mv	s4,a0
ffffffffc0202a9c:	04050de3          	beqz	a0,ffffffffc02032f6 <pmm_init+0x8bc>
    uint64_t detected_mem_end = mem_base + mem_size;
ffffffffc0202aa0:	00a40ab3          	add	s5,s0,a0
    if (detected_mem_end < mem_base) {
ffffffffc0202aa4:	028aede3          	bltu	s5,s0,ffffffffc02032de <pmm_init+0x8a4>
    maxpa = ROUNDDOWN(maxpa, PGSIZE);
ffffffffc0202aa8:	47c5                	li	a5,17
ffffffffc0202aaa:	07ee                	slli	a5,a5,0x1b
ffffffffc0202aac:	84d6                	mv	s1,s5
ffffffffc0202aae:	5b57e263          	bltu	a5,s5,ffffffffc0203052 <pmm_init+0x618>
    if (mem_base > KERNEL_BEGIN_PADDR || maxpa <= KERNEL_BEGIN_PADDR) {
ffffffffc0202ab2:	40100713          	li	a4,1025
    maxpa = ROUNDDOWN(maxpa, PGSIZE);
ffffffffc0202ab6:	7bfd                	lui	s7,0xfffff
    if (mem_base > KERNEL_BEGIN_PADDR || maxpa <= KERNEL_BEGIN_PADDR) {
ffffffffc0202ab8:	0756                	slli	a4,a4,0x15
    maxpa = ROUNDDOWN(maxpa, PGSIZE);
ffffffffc0202aba:	0174f4b3          	and	s1,s1,s7
    if (mem_base > KERNEL_BEGIN_PADDR || maxpa <= KERNEL_BEGIN_PADDR) {
ffffffffc0202abe:	22876ae3          	bltu	a4,s0,ffffffffc02034f2 <pmm_init+0xab8>
ffffffffc0202ac2:	229778e3          	bgeu	a4,s1,ffffffffc02034f2 <pmm_init+0xab8>
    npage = PPN(maxpa);
ffffffffc0202ac6:	00c4d793          	srli	a5,s1,0xc
ffffffffc0202aca:	000c8917          	auipc	s2,0xc8
ffffffffc0202ace:	eb690913          	addi	s2,s2,-330 # ffffffffc02ca980 <npage>
    cprintf("physical memory map:\n");
ffffffffc0202ad2:	00004517          	auipc	a0,0x4
ffffffffc0202ad6:	19e50513          	addi	a0,a0,414 # ffffffffc0206c70 <default_pmm_manager+0x240>
    npage = PPN(maxpa);
ffffffffc0202ada:	00f93023          	sd	a5,0(s2)
    cprintf("physical memory map:\n");
ffffffffc0202ade:	eb6fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  memory: 0x%016lx, [0x%016lx, 0x%016lx].\n",
ffffffffc0202ae2:	fffa8693          	addi	a3,s5,-1 # ffffffffffdfffff <end+0x3fb35643>
ffffffffc0202ae6:	8622                	mv	a2,s0
ffffffffc0202ae8:	85d2                	mv	a1,s4
ffffffffc0202aea:	00004517          	auipc	a0,0x4
ffffffffc0202aee:	19e50513          	addi	a0,a0,414 # ffffffffc0206c88 <default_pmm_manager+0x258>
ffffffffc0202af2:	ea2fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    size_t page_count = npage - nbase;
ffffffffc0202af6:	00093783          	ld	a5,0(s2)
ffffffffc0202afa:	fff80637          	lui	a2,0xfff80
    uintptr_t pages_end_pa = PADDR(pages_end_va);
ffffffffc0202afe:	c0200737          	lui	a4,0xc0200
    size_t page_count = npage - nbase;
ffffffffc0202b02:	963e                	add	a2,a2,a5
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc0202b04:	000c9797          	auipc	a5,0xc9
ffffffffc0202b08:	eb778793          	addi	a5,a5,-329 # ffffffffc02cb9bb <end+0xfff>
ffffffffc0202b0c:	0177f7b3          	and	a5,a5,s7
    uintptr_t pages_end_va = (uintptr_t)(pages + page_count);
ffffffffc0202b10:	00661693          	slli	a3,a2,0x6
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc0202b14:	000c8b97          	auipc	s7,0xc8
ffffffffc0202b18:	e74b8b93          	addi	s7,s7,-396 # ffffffffc02ca988 <pages>
ffffffffc0202b1c:	00fbb023          	sd	a5,0(s7)
    uintptr_t pages_end_va = (uintptr_t)(pages + page_count);
ffffffffc0202b20:	96be                	add	a3,a3,a5
    uintptr_t pages_end_pa = PADDR(pages_end_va);
ffffffffc0202b22:	7ae6e263          	bltu	a3,a4,ffffffffc02032c6 <pmm_init+0x88c>
ffffffffc0202b26:	0009b703          	ld	a4,0(s3)
ffffffffc0202b2a:	8e99                	sub	a3,a3,a4
    if (pages_end_pa > maxpa) {
ffffffffc0202b2c:	78d4e163          	bltu	s1,a3,ffffffffc02032ae <pmm_init+0x874>
    for (size_t i = 0; i < page_count; i++) {
ffffffffc0202b30:	4701                	li	a4,0
ffffffffc0202b32:	4505                	li	a0,1
ffffffffc0202b34:	e601                	bnez	a2,ffffffffc0202b3c <pmm_init+0x102>
ffffffffc0202b36:	a015                	j	ffffffffc0202b5a <pmm_init+0x120>
        pages[i].flags = 0;
ffffffffc0202b38:	000bb783          	ld	a5,0(s7)
ffffffffc0202b3c:	00671593          	slli	a1,a4,0x6
ffffffffc0202b40:	97ae                	add	a5,a5,a1
ffffffffc0202b42:	0007b423          	sd	zero,8(a5)
        pages[i].property = 0;
ffffffffc0202b46:	0007a823          	sw	zero,16(a5)
    page->ref = val;
ffffffffc0202b4a:	0007a023          	sw	zero,0(a5)
ffffffffc0202b4e:	07a1                	addi	a5,a5,8
ffffffffc0202b50:	40a7b02f          	amoor.d	zero,a0,(a5)
    for (size_t i = 0; i < page_count; i++) {
ffffffffc0202b54:	0705                	addi	a4,a4,1
ffffffffc0202b56:	fee611e3          	bne	a2,a4,ffffffffc0202b38 <pmm_init+0xfe>
    uintptr_t free_begin = ROUNDUP(pages_end_pa, PGSIZE);
ffffffffc0202b5a:	6605                	lui	a2,0x1
ffffffffc0202b5c:	167d                	addi	a2,a2,-1
ffffffffc0202b5e:	77fd                	lui	a5,0xfffff
ffffffffc0202b60:	96b2                	add	a3,a3,a2
    uintptr_t aligned_mem_base = ROUNDUP(mem_base, PGSIZE);
ffffffffc0202b62:	9432                	add	s0,s0,a2
ffffffffc0202b64:	8c7d                	and	s0,s0,a5
ffffffffc0202b66:	8ff5                	and	a5,a5,a3
ffffffffc0202b68:	4a87ee63          	bltu	a5,s0,ffffffffc0203024 <pmm_init+0x5ea>
    if (free_begin < free_end) {
ffffffffc0202b6c:	4a97ef63          	bltu	a5,s1,ffffffffc020302a <pmm_init+0x5f0>
    return page;
}

static void check_alloc_page(void)
{
    pmm_manager->check();
ffffffffc0202b70:	000b3783          	ld	a5,0(s6)
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc0202b74:	000c8497          	auipc	s1,0xc8
ffffffffc0202b78:	e0448493          	addi	s1,s1,-508 # ffffffffc02ca978 <boot_pgdir_va>
    pmm_manager->check();
ffffffffc0202b7c:	7b9c                	ld	a5,48(a5)
ffffffffc0202b7e:	9782                	jalr	a5
    cprintf("check_alloc_page() succeeded!\n");
ffffffffc0202b80:	00004517          	auipc	a0,0x4
ffffffffc0202b84:	16050513          	addi	a0,a0,352 # ffffffffc0206ce0 <default_pmm_manager+0x2b0>
ffffffffc0202b88:	e0cfd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc0202b8c:	00007697          	auipc	a3,0x7
ffffffffc0202b90:	47468693          	addi	a3,a3,1140 # ffffffffc020a000 <boot_page_table_sv39>
ffffffffc0202b94:	e094                	sd	a3,0(s1)
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc0202b96:	c02007b7          	lui	a5,0xc0200
ffffffffc0202b9a:	1cf6e8e3          	bltu	a3,a5,ffffffffc020356a <pmm_init+0xb30>
ffffffffc0202b9e:	0009b783          	ld	a5,0(s3)
ffffffffc0202ba2:	8e9d                	sub	a3,a3,a5
ffffffffc0202ba4:	000c8797          	auipc	a5,0xc8
ffffffffc0202ba8:	dcd7b623          	sd	a3,-564(a5) # ffffffffc02ca970 <boot_pgdir_pa>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202bac:	100027f3          	csrr	a5,sstatus
ffffffffc0202bb0:	8b89                	andi	a5,a5,2
ffffffffc0202bb2:	4c079863          	bnez	a5,ffffffffc0203082 <pmm_init+0x648>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202bb6:	000b3783          	ld	a5,0(s6)
ffffffffc0202bba:	779c                	ld	a5,40(a5)
ffffffffc0202bbc:	9782                	jalr	a5
ffffffffc0202bbe:	842a                	mv	s0,a0
    // so npage is always larger than KMEMSIZE / PGSIZE
    size_t nr_free_store;

    nr_free_store = nr_free_pages();

    assert(npage <= KERNTOP / PGSIZE);
ffffffffc0202bc0:	00093703          	ld	a4,0(s2)
ffffffffc0202bc4:	c80007b7          	lui	a5,0xc8000
ffffffffc0202bc8:	83b1                	srli	a5,a5,0xc
ffffffffc0202bca:	6ce7e263          	bltu	a5,a4,ffffffffc020328e <pmm_init+0x854>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc0202bce:	6088                	ld	a0,0(s1)
ffffffffc0202bd0:	66050f63          	beqz	a0,ffffffffc020324e <pmm_init+0x814>
ffffffffc0202bd4:	03451793          	slli	a5,a0,0x34
ffffffffc0202bd8:	66079b63          	bnez	a5,ffffffffc020324e <pmm_init+0x814>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc0202bdc:	4601                	li	a2,0
ffffffffc0202bde:	4581                	li	a1,0
ffffffffc0202be0:	dc6ff0ef          	jal	ra,ffffffffc02021a6 <get_page>
ffffffffc0202be4:	64051563          	bnez	a0,ffffffffc020322e <pmm_init+0x7f4>
ffffffffc0202be8:	100027f3          	csrr	a5,sstatus
ffffffffc0202bec:	8b89                	andi	a5,a5,2
ffffffffc0202bee:	46079f63          	bnez	a5,ffffffffc020306c <pmm_init+0x632>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202bf2:	000b3783          	ld	a5,0(s6)
ffffffffc0202bf6:	4505                	li	a0,1
ffffffffc0202bf8:	6f9c                	ld	a5,24(a5)
ffffffffc0202bfa:	9782                	jalr	a5
ffffffffc0202bfc:	8a2a                	mv	s4,a0

    struct Page *p1, *p2;
    p1 = alloc_page();
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc0202bfe:	6088                	ld	a0,0(s1)
ffffffffc0202c00:	4681                	li	a3,0
ffffffffc0202c02:	4601                	li	a2,0
ffffffffc0202c04:	85d2                	mv	a1,s4
ffffffffc0202c06:	ac5ff0ef          	jal	ra,ffffffffc02026ca <page_insert>
ffffffffc0202c0a:	66051263          	bnez	a0,ffffffffc020326e <pmm_init+0x834>

    pte_t *ptep;
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc0202c0e:	6088                	ld	a0,0(s1)
ffffffffc0202c10:	4601                	li	a2,0
ffffffffc0202c12:	4581                	li	a1,0
ffffffffc0202c14:	b6aff0ef          	jal	ra,ffffffffc0201f7e <get_pte>
ffffffffc0202c18:	72050d63          	beqz	a0,ffffffffc0203352 <pmm_init+0x918>
    assert(pte2page(*ptep) == p1);
ffffffffc0202c1c:	611c                	ld	a5,0(a0)
    if (!(pte & PTE_V))
ffffffffc0202c1e:	0017f713          	andi	a4,a5,1
ffffffffc0202c22:	72070663          	beqz	a4,ffffffffc020334e <pmm_init+0x914>
    if (PPN(pa) >= npage)
ffffffffc0202c26:	00093703          	ld	a4,0(s2)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202c2a:	078a                	slli	a5,a5,0x2
ffffffffc0202c2c:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202c2e:	58e7f563          	bgeu	a5,a4,ffffffffc02031b8 <pmm_init+0x77e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202c32:	000bb683          	ld	a3,0(s7)
ffffffffc0202c36:	fff80637          	lui	a2,0xfff80
ffffffffc0202c3a:	97b2                	add	a5,a5,a2
ffffffffc0202c3c:	079a                	slli	a5,a5,0x6
ffffffffc0202c3e:	97b6                	add	a5,a5,a3
ffffffffc0202c40:	6cfa1763          	bne	s4,a5,ffffffffc020330e <pmm_init+0x8d4>
    assert(page_ref(p1) == 1);
ffffffffc0202c44:	000a2683          	lw	a3,0(s4)
ffffffffc0202c48:	4785                	li	a5,1
ffffffffc0202c4a:	5cf69263          	bne	a3,a5,ffffffffc020320e <pmm_init+0x7d4>

    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc0202c4e:	6088                	ld	a0,0(s1)
ffffffffc0202c50:	77fd                	lui	a5,0xfffff
ffffffffc0202c52:	6114                	ld	a3,0(a0)
ffffffffc0202c54:	068a                	slli	a3,a3,0x2
ffffffffc0202c56:	8efd                	and	a3,a3,a5
ffffffffc0202c58:	00c6d613          	srli	a2,a3,0xc
ffffffffc0202c5c:	58e67d63          	bgeu	a2,a4,ffffffffc02031f6 <pmm_init+0x7bc>
ffffffffc0202c60:	0009bc03          	ld	s8,0(s3)
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202c64:	96e2                	add	a3,a3,s8
ffffffffc0202c66:	0006ba83          	ld	s5,0(a3)
ffffffffc0202c6a:	0a8a                	slli	s5,s5,0x2
ffffffffc0202c6c:	00fafab3          	and	s5,s5,a5
ffffffffc0202c70:	00cad793          	srli	a5,s5,0xc
ffffffffc0202c74:	56e7f463          	bgeu	a5,a4,ffffffffc02031dc <pmm_init+0x7a2>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202c78:	4601                	li	a2,0
ffffffffc0202c7a:	6585                	lui	a1,0x1
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202c7c:	9ae2                	add	s5,s5,s8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202c7e:	b00ff0ef          	jal	ra,ffffffffc0201f7e <get_pte>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202c82:	0aa1                	addi	s5,s5,8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202c84:	53551c63          	bne	a0,s5,ffffffffc02031bc <pmm_init+0x782>
ffffffffc0202c88:	100027f3          	csrr	a5,sstatus
ffffffffc0202c8c:	8b89                	andi	a5,a5,2
ffffffffc0202c8e:	3c079463          	bnez	a5,ffffffffc0203056 <pmm_init+0x61c>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202c92:	000b3783          	ld	a5,0(s6)
ffffffffc0202c96:	4505                	li	a0,1
ffffffffc0202c98:	6f9c                	ld	a5,24(a5)
ffffffffc0202c9a:	9782                	jalr	a5
ffffffffc0202c9c:	8c2a                	mv	s8,a0

    p2 = alloc_page();
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc0202c9e:	6088                	ld	a0,0(s1)
ffffffffc0202ca0:	46d1                	li	a3,20
ffffffffc0202ca2:	6605                	lui	a2,0x1
ffffffffc0202ca4:	85e2                	mv	a1,s8
ffffffffc0202ca6:	a25ff0ef          	jal	ra,ffffffffc02026ca <page_insert>
ffffffffc0202caa:	76051463          	bnez	a0,ffffffffc0203412 <pmm_init+0x9d8>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202cae:	6088                	ld	a0,0(s1)
ffffffffc0202cb0:	4601                	li	a2,0
ffffffffc0202cb2:	6585                	lui	a1,0x1
ffffffffc0202cb4:	acaff0ef          	jal	ra,ffffffffc0201f7e <get_pte>
ffffffffc0202cb8:	78050d63          	beqz	a0,ffffffffc0203452 <pmm_init+0xa18>
    assert(*ptep & PTE_U);
ffffffffc0202cbc:	611c                	ld	a5,0(a0)
ffffffffc0202cbe:	0107f713          	andi	a4,a5,16
ffffffffc0202cc2:	76070863          	beqz	a4,ffffffffc0203432 <pmm_init+0x9f8>
    assert(*ptep & PTE_W);
ffffffffc0202cc6:	8b91                	andi	a5,a5,4
ffffffffc0202cc8:	000785e3          	beqz	a5,ffffffffc02034d2 <pmm_init+0xa98>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc0202ccc:	6088                	ld	a0,0(s1)
ffffffffc0202cce:	611c                	ld	a5,0(a0)
ffffffffc0202cd0:	8bc1                	andi	a5,a5,16
ffffffffc0202cd2:	7e078063          	beqz	a5,ffffffffc02034b2 <pmm_init+0xa78>
    assert(page_ref(p2) == 1);
ffffffffc0202cd6:	000c2703          	lw	a4,0(s8)
ffffffffc0202cda:	4785                	li	a5,1
ffffffffc0202cdc:	7af71b63          	bne	a4,a5,ffffffffc0203492 <pmm_init+0xa58>

    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc0202ce0:	4681                	li	a3,0
ffffffffc0202ce2:	6605                	lui	a2,0x1
ffffffffc0202ce4:	85d2                	mv	a1,s4
ffffffffc0202ce6:	9e5ff0ef          	jal	ra,ffffffffc02026ca <page_insert>
ffffffffc0202cea:	78051463          	bnez	a0,ffffffffc0203472 <pmm_init+0xa38>
    assert(page_ref(p1) == 2);
ffffffffc0202cee:	000a2703          	lw	a4,0(s4)
ffffffffc0202cf2:	4789                	li	a5,2
ffffffffc0202cf4:	6ef71f63          	bne	a4,a5,ffffffffc02033f2 <pmm_init+0x9b8>
    assert(page_ref(p2) == 0);
ffffffffc0202cf8:	000c2783          	lw	a5,0(s8)
ffffffffc0202cfc:	1a0793e3          	bnez	a5,ffffffffc02036a2 <pmm_init+0xc68>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202d00:	6088                	ld	a0,0(s1)
ffffffffc0202d02:	4601                	li	a2,0
ffffffffc0202d04:	6585                	lui	a1,0x1
ffffffffc0202d06:	a78ff0ef          	jal	ra,ffffffffc0201f7e <get_pte>
ffffffffc0202d0a:	16050ce3          	beqz	a0,ffffffffc0203682 <pmm_init+0xc48>
    assert(pte2page(*ptep) == p1);
ffffffffc0202d0e:	6118                	ld	a4,0(a0)
    if (!(pte & PTE_V))
ffffffffc0202d10:	00177793          	andi	a5,a4,1
ffffffffc0202d14:	62078d63          	beqz	a5,ffffffffc020334e <pmm_init+0x914>
    if (PPN(pa) >= npage)
ffffffffc0202d18:	00093683          	ld	a3,0(s2)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202d1c:	00271793          	slli	a5,a4,0x2
ffffffffc0202d20:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202d22:	48d7fb63          	bgeu	a5,a3,ffffffffc02031b8 <pmm_init+0x77e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202d26:	000bb683          	ld	a3,0(s7)
ffffffffc0202d2a:	fff80ab7          	lui	s5,0xfff80
ffffffffc0202d2e:	97d6                	add	a5,a5,s5
ffffffffc0202d30:	079a                	slli	a5,a5,0x6
ffffffffc0202d32:	97b6                	add	a5,a5,a3
ffffffffc0202d34:	5efa1d63          	bne	s4,a5,ffffffffc020332e <pmm_init+0x8f4>
    assert((*ptep & PTE_U) == 0);
ffffffffc0202d38:	8b41                	andi	a4,a4,16
ffffffffc0202d3a:	68071c63          	bnez	a4,ffffffffc02033d2 <pmm_init+0x998>

    page_remove(boot_pgdir_va, 0x0);
ffffffffc0202d3e:	6088                	ld	a0,0(s1)
ffffffffc0202d40:	4581                	li	a1,0
ffffffffc0202d42:	8edff0ef          	jal	ra,ffffffffc020262e <page_remove>
    assert(page_ref(p1) == 1);
ffffffffc0202d46:	000a2c83          	lw	s9,0(s4)
ffffffffc0202d4a:	4785                	li	a5,1
ffffffffc0202d4c:	66fc9363          	bne	s9,a5,ffffffffc02033b2 <pmm_init+0x978>
    assert(page_ref(p2) == 0);
ffffffffc0202d50:	000c2783          	lw	a5,0(s8)
ffffffffc0202d54:	62079f63          	bnez	a5,ffffffffc0203392 <pmm_init+0x958>

    page_remove(boot_pgdir_va, PGSIZE);
ffffffffc0202d58:	6088                	ld	a0,0(s1)
ffffffffc0202d5a:	6585                	lui	a1,0x1
ffffffffc0202d5c:	8d3ff0ef          	jal	ra,ffffffffc020262e <page_remove>
    assert(page_ref(p1) == 0);
ffffffffc0202d60:	000a2783          	lw	a5,0(s4)
ffffffffc0202d64:	60079763          	bnez	a5,ffffffffc0203372 <pmm_init+0x938>
    assert(page_ref(p2) == 0);
ffffffffc0202d68:	000c2783          	lw	a5,0(s8)
ffffffffc0202d6c:	04079be3          	bnez	a5,ffffffffc02035c2 <pmm_init+0xb88>

    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc0202d70:	0004ba03          	ld	s4,0(s1)
    if (PPN(pa) >= npage)
ffffffffc0202d74:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202d78:	000a3683          	ld	a3,0(s4)
ffffffffc0202d7c:	068a                	slli	a3,a3,0x2
ffffffffc0202d7e:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc0202d80:	42e6fc63          	bgeu	a3,a4,ffffffffc02031b8 <pmm_init+0x77e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202d84:	000bb503          	ld	a0,0(s7)
ffffffffc0202d88:	96d6                	add	a3,a3,s5
ffffffffc0202d8a:	069a                	slli	a3,a3,0x6
    return page->ref;
ffffffffc0202d8c:	00d507b3          	add	a5,a0,a3
ffffffffc0202d90:	439c                	lw	a5,0(a5)
ffffffffc0202d92:	019798e3          	bne	a5,s9,ffffffffc02035a2 <pmm_init+0xb68>
    return page - pages + nbase;
ffffffffc0202d96:	8699                	srai	a3,a3,0x6
ffffffffc0202d98:	000805b7          	lui	a1,0x80
ffffffffc0202d9c:	96ae                	add	a3,a3,a1
    return KADDR(page2pa(page));
ffffffffc0202d9e:	00c69613          	slli	a2,a3,0xc
ffffffffc0202da2:	8231                	srli	a2,a2,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0202da4:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202da6:	10e67ee3          	bgeu	a2,a4,ffffffffc02036c2 <pmm_init+0xc88>

    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
    free_page(pde2page(pd0[0]));
ffffffffc0202daa:	0009b603          	ld	a2,0(s3)
ffffffffc0202dae:	96b2                	add	a3,a3,a2
    return pa2page(PDE_ADDR(pde));
ffffffffc0202db0:	629c                	ld	a5,0(a3)
ffffffffc0202db2:	078a                	slli	a5,a5,0x2
ffffffffc0202db4:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202db6:	40e7f163          	bgeu	a5,a4,ffffffffc02031b8 <pmm_init+0x77e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202dba:	8f8d                	sub	a5,a5,a1
ffffffffc0202dbc:	079a                	slli	a5,a5,0x6
ffffffffc0202dbe:	953e                	add	a0,a0,a5
ffffffffc0202dc0:	100027f3          	csrr	a5,sstatus
ffffffffc0202dc4:	8b89                	andi	a5,a5,2
ffffffffc0202dc6:	30079863          	bnez	a5,ffffffffc02030d6 <pmm_init+0x69c>
        pmm_manager->free_pages(base, n);
ffffffffc0202dca:	000b3783          	ld	a5,0(s6)
ffffffffc0202dce:	4585                	li	a1,1
ffffffffc0202dd0:	739c                	ld	a5,32(a5)
ffffffffc0202dd2:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202dd4:	000a3783          	ld	a5,0(s4)
    if (PPN(pa) >= npage)
ffffffffc0202dd8:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202ddc:	078a                	slli	a5,a5,0x2
ffffffffc0202dde:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202de0:	3ce7fc63          	bgeu	a5,a4,ffffffffc02031b8 <pmm_init+0x77e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202de4:	000bb503          	ld	a0,0(s7)
ffffffffc0202de8:	fff80737          	lui	a4,0xfff80
ffffffffc0202dec:	97ba                	add	a5,a5,a4
ffffffffc0202dee:	079a                	slli	a5,a5,0x6
ffffffffc0202df0:	953e                	add	a0,a0,a5
ffffffffc0202df2:	100027f3          	csrr	a5,sstatus
ffffffffc0202df6:	8b89                	andi	a5,a5,2
ffffffffc0202df8:	2c079363          	bnez	a5,ffffffffc02030be <pmm_init+0x684>
ffffffffc0202dfc:	000b3783          	ld	a5,0(s6)
ffffffffc0202e00:	4585                	li	a1,1
ffffffffc0202e02:	739c                	ld	a5,32(a5)
ffffffffc0202e04:	9782                	jalr	a5
    free_page(pde2page(pd1[0]));
    boot_pgdir_va[0] = 0;
ffffffffc0202e06:	609c                	ld	a5,0(s1)
ffffffffc0202e08:	0007b023          	sd	zero,0(a5) # fffffffffffff000 <end+0x3fd34644>
    asm volatile("sfence.vma" ::: "memory");
ffffffffc0202e0c:	12000073          	sfence.vma
ffffffffc0202e10:	100027f3          	csrr	a5,sstatus
ffffffffc0202e14:	8b89                	andi	a5,a5,2
ffffffffc0202e16:	28079a63          	bnez	a5,ffffffffc02030aa <pmm_init+0x670>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202e1a:	000b3783          	ld	a5,0(s6)
ffffffffc0202e1e:	779c                	ld	a5,40(a5)
ffffffffc0202e20:	9782                	jalr	a5
ffffffffc0202e22:	8a2a                	mv	s4,a0
    flush_tlb();

    assert(nr_free_store == nr_free_pages());
ffffffffc0202e24:	75441f63          	bne	s0,s4,ffffffffc0203582 <pmm_init+0xb48>

    cprintf("check_pgdir() succeeded!\n");
ffffffffc0202e28:	00004517          	auipc	a0,0x4
ffffffffc0202e2c:	1e050513          	addi	a0,a0,480 # ffffffffc0207008 <default_pmm_manager+0x5d8>
ffffffffc0202e30:	b64fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc0202e34:	100027f3          	csrr	a5,sstatus
ffffffffc0202e38:	8b89                	andi	a5,a5,2
ffffffffc0202e3a:	24079e63          	bnez	a5,ffffffffc0203096 <pmm_init+0x65c>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202e3e:	000b3783          	ld	a5,0(s6)
ffffffffc0202e42:	779c                	ld	a5,40(a5)
ffffffffc0202e44:	9782                	jalr	a5
ffffffffc0202e46:	8c2a                	mv	s8,a0
    pte_t *ptep;
    int i;

    nr_free_store = nr_free_pages();

    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202e48:	00093703          	ld	a4,0(s2)
ffffffffc0202e4c:	c0200437          	lui	s0,0xc0200
    {
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202e50:	7afd                	lui	s5,0xfffff
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202e52:	00c71793          	slli	a5,a4,0xc
ffffffffc0202e56:	6a05                	lui	s4,0x1
ffffffffc0202e58:	02f47c63          	bgeu	s0,a5,ffffffffc0202e90 <pmm_init+0x456>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0202e5c:	00c45793          	srli	a5,s0,0xc
ffffffffc0202e60:	6088                	ld	a0,0(s1)
ffffffffc0202e62:	32e7fe63          	bgeu	a5,a4,ffffffffc020319e <pmm_init+0x764>
ffffffffc0202e66:	0009b583          	ld	a1,0(s3)
ffffffffc0202e6a:	4601                	li	a2,0
ffffffffc0202e6c:	95a2                	add	a1,a1,s0
ffffffffc0202e6e:	910ff0ef          	jal	ra,ffffffffc0201f7e <get_pte>
ffffffffc0202e72:	30050663          	beqz	a0,ffffffffc020317e <pmm_init+0x744>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202e76:	611c                	ld	a5,0(a0)
ffffffffc0202e78:	078a                	slli	a5,a5,0x2
ffffffffc0202e7a:	0157f7b3          	and	a5,a5,s5
ffffffffc0202e7e:	2e879063          	bne	a5,s0,ffffffffc020315e <pmm_init+0x724>
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202e82:	00093703          	ld	a4,0(s2)
ffffffffc0202e86:	9452                	add	s0,s0,s4
ffffffffc0202e88:	00c71793          	slli	a5,a4,0xc
ffffffffc0202e8c:	fcf468e3          	bltu	s0,a5,ffffffffc0202e5c <pmm_init+0x422>
    }

    assert(boot_pgdir_va[0] == 0);
ffffffffc0202e90:	609c                	ld	a5,0(s1)
ffffffffc0202e92:	639c                	ld	a5,0(a5)
ffffffffc0202e94:	74079763          	bnez	a5,ffffffffc02035e2 <pmm_init+0xba8>
ffffffffc0202e98:	100027f3          	csrr	a5,sstatus
ffffffffc0202e9c:	8b89                	andi	a5,a5,2
ffffffffc0202e9e:	24079863          	bnez	a5,ffffffffc02030ee <pmm_init+0x6b4>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202ea2:	000b3783          	ld	a5,0(s6)
ffffffffc0202ea6:	4505                	li	a0,1
ffffffffc0202ea8:	6f9c                	ld	a5,24(a5)
ffffffffc0202eaa:	9782                	jalr	a5
ffffffffc0202eac:	8a2a                	mv	s4,a0

    struct Page *p;
    p = alloc_page();
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc0202eae:	6088                	ld	a0,0(s1)
ffffffffc0202eb0:	4699                	li	a3,6
ffffffffc0202eb2:	10000613          	li	a2,256
ffffffffc0202eb6:	85d2                	mv	a1,s4
ffffffffc0202eb8:	813ff0ef          	jal	ra,ffffffffc02026ca <page_insert>
ffffffffc0202ebc:	74051363          	bnez	a0,ffffffffc0203602 <pmm_init+0xbc8>
    assert(page_ref(p) == 1);
ffffffffc0202ec0:	000a2703          	lw	a4,0(s4) # 1000 <_binary_obj___user_faultread_out_size-0x9300>
ffffffffc0202ec4:	4785                	li	a5,1
ffffffffc0202ec6:	76f71e63          	bne	a4,a5,ffffffffc0203642 <pmm_init+0xc08>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc0202eca:	6088                	ld	a0,0(s1)
ffffffffc0202ecc:	6405                	lui	s0,0x1
ffffffffc0202ece:	4699                	li	a3,6
ffffffffc0202ed0:	10040613          	addi	a2,s0,256 # 1100 <_binary_obj___user_faultread_out_size-0x9200>
ffffffffc0202ed4:	85d2                	mv	a1,s4
ffffffffc0202ed6:	ff4ff0ef          	jal	ra,ffffffffc02026ca <page_insert>
ffffffffc0202eda:	74051463          	bnez	a0,ffffffffc0203622 <pmm_init+0xbe8>
    assert(page_ref(p) == 2);
ffffffffc0202ede:	000a2703          	lw	a4,0(s4)
ffffffffc0202ee2:	4789                	li	a5,2
ffffffffc0202ee4:	66f71363          	bne	a4,a5,ffffffffc020354a <pmm_init+0xb10>

    const char *str = "ucore: Hello world!!";
    strcpy((void *)0x100, str);
ffffffffc0202ee8:	00004597          	auipc	a1,0x4
ffffffffc0202eec:	26858593          	addi	a1,a1,616 # ffffffffc0207150 <default_pmm_manager+0x720>
ffffffffc0202ef0:	10000513          	li	a0,256
ffffffffc0202ef4:	49d020ef          	jal	ra,ffffffffc0205b90 <strcpy>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc0202ef8:	10040593          	addi	a1,s0,256
ffffffffc0202efc:	10000513          	li	a0,256
ffffffffc0202f00:	4a3020ef          	jal	ra,ffffffffc0205ba2 <strcmp>
ffffffffc0202f04:	62051363          	bnez	a0,ffffffffc020352a <pmm_init+0xaf0>
    return page - pages + nbase;
ffffffffc0202f08:	000bb683          	ld	a3,0(s7)
ffffffffc0202f0c:	00080737          	lui	a4,0x80
    return KADDR(page2pa(page));
ffffffffc0202f10:	547d                	li	s0,-1
    return page - pages + nbase;
ffffffffc0202f12:	40da06b3          	sub	a3,s4,a3
ffffffffc0202f16:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc0202f18:	00093783          	ld	a5,0(s2)
    return page - pages + nbase;
ffffffffc0202f1c:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc0202f1e:	8031                	srli	s0,s0,0xc
ffffffffc0202f20:	0086f733          	and	a4,a3,s0
    return page2ppn(page) << PGSHIFT;
ffffffffc0202f24:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202f26:	78f77e63          	bgeu	a4,a5,ffffffffc02036c2 <pmm_init+0xc88>

    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc0202f2a:	0009b783          	ld	a5,0(s3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202f2e:	10000513          	li	a0,256
    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc0202f32:	96be                	add	a3,a3,a5
ffffffffc0202f34:	10068023          	sb	zero,256(a3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202f38:	423020ef          	jal	ra,ffffffffc0205b5a <strlen>
ffffffffc0202f3c:	5c051763          	bnez	a0,ffffffffc020350a <pmm_init+0xad0>

    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
ffffffffc0202f40:	0004ba83          	ld	s5,0(s1)
    if (PPN(pa) >= npage)
ffffffffc0202f44:	00093783          	ld	a5,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202f48:	000ab683          	ld	a3,0(s5) # fffffffffffff000 <end+0x3fd34644>
ffffffffc0202f4c:	068a                	slli	a3,a3,0x2
ffffffffc0202f4e:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc0202f50:	26f6f463          	bgeu	a3,a5,ffffffffc02031b8 <pmm_init+0x77e>
    return KADDR(page2pa(page));
ffffffffc0202f54:	8c75                	and	s0,s0,a3
    return page2ppn(page) << PGSHIFT;
ffffffffc0202f56:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202f58:	76f47563          	bgeu	s0,a5,ffffffffc02036c2 <pmm_init+0xc88>
ffffffffc0202f5c:	0009b403          	ld	s0,0(s3)
ffffffffc0202f60:	9436                	add	s0,s0,a3
ffffffffc0202f62:	100027f3          	csrr	a5,sstatus
ffffffffc0202f66:	8b89                	andi	a5,a5,2
ffffffffc0202f68:	1e079063          	bnez	a5,ffffffffc0203148 <pmm_init+0x70e>
        pmm_manager->free_pages(base, n);
ffffffffc0202f6c:	000b3783          	ld	a5,0(s6)
ffffffffc0202f70:	4585                	li	a1,1
ffffffffc0202f72:	8552                	mv	a0,s4
ffffffffc0202f74:	739c                	ld	a5,32(a5)
ffffffffc0202f76:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202f78:	601c                	ld	a5,0(s0)
    if (PPN(pa) >= npage)
ffffffffc0202f7a:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202f7e:	078a                	slli	a5,a5,0x2
ffffffffc0202f80:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202f82:	22e7fb63          	bgeu	a5,a4,ffffffffc02031b8 <pmm_init+0x77e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202f86:	000bb503          	ld	a0,0(s7)
ffffffffc0202f8a:	fff80737          	lui	a4,0xfff80
ffffffffc0202f8e:	97ba                	add	a5,a5,a4
ffffffffc0202f90:	079a                	slli	a5,a5,0x6
ffffffffc0202f92:	953e                	add	a0,a0,a5
ffffffffc0202f94:	100027f3          	csrr	a5,sstatus
ffffffffc0202f98:	8b89                	andi	a5,a5,2
ffffffffc0202f9a:	18079b63          	bnez	a5,ffffffffc0203130 <pmm_init+0x6f6>
ffffffffc0202f9e:	000b3783          	ld	a5,0(s6)
ffffffffc0202fa2:	4585                	li	a1,1
ffffffffc0202fa4:	739c                	ld	a5,32(a5)
ffffffffc0202fa6:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202fa8:	000ab783          	ld	a5,0(s5)
    if (PPN(pa) >= npage)
ffffffffc0202fac:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202fb0:	078a                	slli	a5,a5,0x2
ffffffffc0202fb2:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202fb4:	20e7f263          	bgeu	a5,a4,ffffffffc02031b8 <pmm_init+0x77e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202fb8:	000bb503          	ld	a0,0(s7)
ffffffffc0202fbc:	fff80737          	lui	a4,0xfff80
ffffffffc0202fc0:	97ba                	add	a5,a5,a4
ffffffffc0202fc2:	079a                	slli	a5,a5,0x6
ffffffffc0202fc4:	953e                	add	a0,a0,a5
ffffffffc0202fc6:	100027f3          	csrr	a5,sstatus
ffffffffc0202fca:	8b89                	andi	a5,a5,2
ffffffffc0202fcc:	14079663          	bnez	a5,ffffffffc0203118 <pmm_init+0x6de>
ffffffffc0202fd0:	000b3783          	ld	a5,0(s6)
ffffffffc0202fd4:	4585                	li	a1,1
ffffffffc0202fd6:	739c                	ld	a5,32(a5)
ffffffffc0202fd8:	9782                	jalr	a5
    free_page(p);
    free_page(pde2page(pd0[0]));
    free_page(pde2page(pd1[0]));
    boot_pgdir_va[0] = 0;
ffffffffc0202fda:	609c                	ld	a5,0(s1)
ffffffffc0202fdc:	0007b023          	sd	zero,0(a5)
    asm volatile("sfence.vma" ::: "memory");
ffffffffc0202fe0:	12000073          	sfence.vma
ffffffffc0202fe4:	100027f3          	csrr	a5,sstatus
ffffffffc0202fe8:	8b89                	andi	a5,a5,2
ffffffffc0202fea:	10079d63          	bnez	a5,ffffffffc0203104 <pmm_init+0x6ca>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202fee:	000b3783          	ld	a5,0(s6)
ffffffffc0202ff2:	779c                	ld	a5,40(a5)
ffffffffc0202ff4:	9782                	jalr	a5
ffffffffc0202ff6:	842a                	mv	s0,a0
    flush_tlb();

    assert(nr_free_store == nr_free_pages());
ffffffffc0202ff8:	668c1563          	bne	s8,s0,ffffffffc0203662 <pmm_init+0xc28>

    cprintf("check_boot_pgdir() succeeded!\n");
ffffffffc0202ffc:	00004517          	auipc	a0,0x4
ffffffffc0203000:	1cc50513          	addi	a0,a0,460 # ffffffffc02071c8 <default_pmm_manager+0x798>
ffffffffc0203004:	990fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
}
ffffffffc0203008:	7406                	ld	s0,96(sp)
ffffffffc020300a:	70a6                	ld	ra,104(sp)
ffffffffc020300c:	64e6                	ld	s1,88(sp)
ffffffffc020300e:	6946                	ld	s2,80(sp)
ffffffffc0203010:	69a6                	ld	s3,72(sp)
ffffffffc0203012:	6a06                	ld	s4,64(sp)
ffffffffc0203014:	7ae2                	ld	s5,56(sp)
ffffffffc0203016:	7b42                	ld	s6,48(sp)
ffffffffc0203018:	7ba2                	ld	s7,40(sp)
ffffffffc020301a:	7c02                	ld	s8,32(sp)
ffffffffc020301c:	6ce2                	ld	s9,24(sp)
ffffffffc020301e:	6165                	addi	sp,sp,112
    kmalloc_init();
ffffffffc0203020:	ca9fe06f          	j	ffffffffc0201cc8 <kmalloc_init>
ffffffffc0203024:	87a2                	mv	a5,s0
    if (free_begin < free_end) {
ffffffffc0203026:	b497f5e3          	bgeu	a5,s1,ffffffffc0202b70 <pmm_init+0x136>
    if (PPN(pa) >= npage)
ffffffffc020302a:	00093703          	ld	a4,0(s2)
        size_t free_page_count = (free_end - free_begin) / PGSIZE;
ffffffffc020302e:	40f485b3          	sub	a1,s1,a5
ffffffffc0203032:	83b1                	srli	a5,a5,0xc
ffffffffc0203034:	81b1                	srli	a1,a1,0xc
ffffffffc0203036:	18e7f163          	bgeu	a5,a4,ffffffffc02031b8 <pmm_init+0x77e>
    pmm_manager->init_memmap(base, n);
ffffffffc020303a:	000b3703          	ld	a4,0(s6)
    return &pages[PPN(pa) - nbase];
ffffffffc020303e:	000bb503          	ld	a0,0(s7)
ffffffffc0203042:	fff806b7          	lui	a3,0xfff80
ffffffffc0203046:	97b6                	add	a5,a5,a3
ffffffffc0203048:	6b18                	ld	a4,16(a4)
ffffffffc020304a:	079a                	slli	a5,a5,0x6
ffffffffc020304c:	953e                	add	a0,a0,a5
ffffffffc020304e:	9702                	jalr	a4
}
ffffffffc0203050:	b605                	j	ffffffffc0202b70 <pmm_init+0x136>
    maxpa = ROUNDDOWN(maxpa, PGSIZE);
ffffffffc0203052:	84be                	mv	s1,a5
ffffffffc0203054:	bcb9                	j	ffffffffc0202ab2 <pmm_init+0x78>
        intr_disable();
ffffffffc0203056:	91ffd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc020305a:	000b3783          	ld	a5,0(s6)
ffffffffc020305e:	4505                	li	a0,1
ffffffffc0203060:	6f9c                	ld	a5,24(a5)
ffffffffc0203062:	9782                	jalr	a5
ffffffffc0203064:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc0203066:	909fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020306a:	b915                	j	ffffffffc0202c9e <pmm_init+0x264>
        intr_disable();
ffffffffc020306c:	909fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0203070:	000b3783          	ld	a5,0(s6)
ffffffffc0203074:	4505                	li	a0,1
ffffffffc0203076:	6f9c                	ld	a5,24(a5)
ffffffffc0203078:	9782                	jalr	a5
ffffffffc020307a:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc020307c:	8f3fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203080:	bebd                	j	ffffffffc0202bfe <pmm_init+0x1c4>
        intr_disable();
ffffffffc0203082:	8f3fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0203086:	000b3783          	ld	a5,0(s6)
ffffffffc020308a:	779c                	ld	a5,40(a5)
ffffffffc020308c:	9782                	jalr	a5
ffffffffc020308e:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0203090:	8dffd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203094:	b635                	j	ffffffffc0202bc0 <pmm_init+0x186>
        intr_disable();
ffffffffc0203096:	8dffd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc020309a:	000b3783          	ld	a5,0(s6)
ffffffffc020309e:	779c                	ld	a5,40(a5)
ffffffffc02030a0:	9782                	jalr	a5
ffffffffc02030a2:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc02030a4:	8cbfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02030a8:	b345                	j	ffffffffc0202e48 <pmm_init+0x40e>
        intr_disable();
ffffffffc02030aa:	8cbfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc02030ae:	000b3783          	ld	a5,0(s6)
ffffffffc02030b2:	779c                	ld	a5,40(a5)
ffffffffc02030b4:	9782                	jalr	a5
ffffffffc02030b6:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc02030b8:	8b7fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02030bc:	b3a5                	j	ffffffffc0202e24 <pmm_init+0x3ea>
ffffffffc02030be:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc02030c0:	8b5fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02030c4:	000b3783          	ld	a5,0(s6)
ffffffffc02030c8:	6522                	ld	a0,8(sp)
ffffffffc02030ca:	4585                	li	a1,1
ffffffffc02030cc:	739c                	ld	a5,32(a5)
ffffffffc02030ce:	9782                	jalr	a5
        intr_enable();
ffffffffc02030d0:	89ffd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02030d4:	bb0d                	j	ffffffffc0202e06 <pmm_init+0x3cc>
ffffffffc02030d6:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc02030d8:	89dfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc02030dc:	000b3783          	ld	a5,0(s6)
ffffffffc02030e0:	6522                	ld	a0,8(sp)
ffffffffc02030e2:	4585                	li	a1,1
ffffffffc02030e4:	739c                	ld	a5,32(a5)
ffffffffc02030e6:	9782                	jalr	a5
        intr_enable();
ffffffffc02030e8:	887fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02030ec:	b1e5                	j	ffffffffc0202dd4 <pmm_init+0x39a>
        intr_disable();
ffffffffc02030ee:	887fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc02030f2:	000b3783          	ld	a5,0(s6)
ffffffffc02030f6:	4505                	li	a0,1
ffffffffc02030f8:	6f9c                	ld	a5,24(a5)
ffffffffc02030fa:	9782                	jalr	a5
ffffffffc02030fc:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc02030fe:	871fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203102:	b375                	j	ffffffffc0202eae <pmm_init+0x474>
        intr_disable();
ffffffffc0203104:	871fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0203108:	000b3783          	ld	a5,0(s6)
ffffffffc020310c:	779c                	ld	a5,40(a5)
ffffffffc020310e:	9782                	jalr	a5
ffffffffc0203110:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0203112:	85dfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203116:	b5cd                	j	ffffffffc0202ff8 <pmm_init+0x5be>
ffffffffc0203118:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc020311a:	85bfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc020311e:	000b3783          	ld	a5,0(s6)
ffffffffc0203122:	6522                	ld	a0,8(sp)
ffffffffc0203124:	4585                	li	a1,1
ffffffffc0203126:	739c                	ld	a5,32(a5)
ffffffffc0203128:	9782                	jalr	a5
        intr_enable();
ffffffffc020312a:	845fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020312e:	b575                	j	ffffffffc0202fda <pmm_init+0x5a0>
ffffffffc0203130:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0203132:	843fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0203136:	000b3783          	ld	a5,0(s6)
ffffffffc020313a:	6522                	ld	a0,8(sp)
ffffffffc020313c:	4585                	li	a1,1
ffffffffc020313e:	739c                	ld	a5,32(a5)
ffffffffc0203140:	9782                	jalr	a5
        intr_enable();
ffffffffc0203142:	82dfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203146:	b58d                	j	ffffffffc0202fa8 <pmm_init+0x56e>
        intr_disable();
ffffffffc0203148:	82dfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc020314c:	000b3783          	ld	a5,0(s6)
ffffffffc0203150:	4585                	li	a1,1
ffffffffc0203152:	8552                	mv	a0,s4
ffffffffc0203154:	739c                	ld	a5,32(a5)
ffffffffc0203156:	9782                	jalr	a5
        intr_enable();
ffffffffc0203158:	817fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020315c:	bd31                	j	ffffffffc0202f78 <pmm_init+0x53e>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc020315e:	00004697          	auipc	a3,0x4
ffffffffc0203162:	f0a68693          	addi	a3,a3,-246 # ffffffffc0207068 <default_pmm_manager+0x638>
ffffffffc0203166:	00003617          	auipc	a2,0x3
ffffffffc020316a:	51a60613          	addi	a2,a2,1306 # ffffffffc0206680 <commands+0x7f0>
ffffffffc020316e:	2d800593          	li	a1,728
ffffffffc0203172:	00004517          	auipc	a0,0x4
ffffffffc0203176:	a0e50513          	addi	a0,a0,-1522 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020317a:	ad4fd0ef          	jal	ra,ffffffffc020044e <__panic>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc020317e:	00004697          	auipc	a3,0x4
ffffffffc0203182:	eaa68693          	addi	a3,a3,-342 # ffffffffc0207028 <default_pmm_manager+0x5f8>
ffffffffc0203186:	00003617          	auipc	a2,0x3
ffffffffc020318a:	4fa60613          	addi	a2,a2,1274 # ffffffffc0206680 <commands+0x7f0>
ffffffffc020318e:	2d700593          	li	a1,727
ffffffffc0203192:	00004517          	auipc	a0,0x4
ffffffffc0203196:	9ee50513          	addi	a0,a0,-1554 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020319a:	ab4fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc020319e:	86a2                	mv	a3,s0
ffffffffc02031a0:	00004617          	auipc	a2,0x4
ffffffffc02031a4:	92060613          	addi	a2,a2,-1760 # ffffffffc0206ac0 <default_pmm_manager+0x90>
ffffffffc02031a8:	2d700593          	li	a1,727
ffffffffc02031ac:	00004517          	auipc	a0,0x4
ffffffffc02031b0:	9d450513          	addi	a0,a0,-1580 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02031b4:	a9afd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc02031b8:	cd7fe0ef          	jal	ra,ffffffffc0201e8e <pa2page.part.0>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc02031bc:	00004697          	auipc	a3,0x4
ffffffffc02031c0:	c6468693          	addi	a3,a3,-924 # ffffffffc0206e20 <default_pmm_manager+0x3f0>
ffffffffc02031c4:	00003617          	auipc	a2,0x3
ffffffffc02031c8:	4bc60613          	addi	a2,a2,1212 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02031cc:	2a700593          	li	a1,679
ffffffffc02031d0:	00004517          	auipc	a0,0x4
ffffffffc02031d4:	9b050513          	addi	a0,a0,-1616 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02031d8:	a76fd0ef          	jal	ra,ffffffffc020044e <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc02031dc:	86d6                	mv	a3,s5
ffffffffc02031de:	00004617          	auipc	a2,0x4
ffffffffc02031e2:	8e260613          	addi	a2,a2,-1822 # ffffffffc0206ac0 <default_pmm_manager+0x90>
ffffffffc02031e6:	2a600593          	li	a1,678
ffffffffc02031ea:	00004517          	auipc	a0,0x4
ffffffffc02031ee:	99650513          	addi	a0,a0,-1642 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02031f2:	a5cfd0ef          	jal	ra,ffffffffc020044e <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc02031f6:	00004617          	auipc	a2,0x4
ffffffffc02031fa:	8ca60613          	addi	a2,a2,-1846 # ffffffffc0206ac0 <default_pmm_manager+0x90>
ffffffffc02031fe:	2a500593          	li	a1,677
ffffffffc0203202:	00004517          	auipc	a0,0x4
ffffffffc0203206:	97e50513          	addi	a0,a0,-1666 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020320a:	a44fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 1);
ffffffffc020320e:	00004697          	auipc	a3,0x4
ffffffffc0203212:	bfa68693          	addi	a3,a3,-1030 # ffffffffc0206e08 <default_pmm_manager+0x3d8>
ffffffffc0203216:	00003617          	auipc	a2,0x3
ffffffffc020321a:	46a60613          	addi	a2,a2,1130 # ffffffffc0206680 <commands+0x7f0>
ffffffffc020321e:	2a300593          	li	a1,675
ffffffffc0203222:	00004517          	auipc	a0,0x4
ffffffffc0203226:	95e50513          	addi	a0,a0,-1698 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020322a:	a24fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc020322e:	00004697          	auipc	a3,0x4
ffffffffc0203232:	b3268693          	addi	a3,a3,-1230 # ffffffffc0206d60 <default_pmm_manager+0x330>
ffffffffc0203236:	00003617          	auipc	a2,0x3
ffffffffc020323a:	44a60613          	addi	a2,a2,1098 # ffffffffc0206680 <commands+0x7f0>
ffffffffc020323e:	29a00593          	li	a1,666
ffffffffc0203242:	00004517          	auipc	a0,0x4
ffffffffc0203246:	93e50513          	addi	a0,a0,-1730 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020324a:	a04fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc020324e:	00004697          	auipc	a3,0x4
ffffffffc0203252:	ad268693          	addi	a3,a3,-1326 # ffffffffc0206d20 <default_pmm_manager+0x2f0>
ffffffffc0203256:	00003617          	auipc	a2,0x3
ffffffffc020325a:	42a60613          	addi	a2,a2,1066 # ffffffffc0206680 <commands+0x7f0>
ffffffffc020325e:	29900593          	li	a1,665
ffffffffc0203262:	00004517          	auipc	a0,0x4
ffffffffc0203266:	91e50513          	addi	a0,a0,-1762 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020326a:	9e4fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc020326e:	00004697          	auipc	a3,0x4
ffffffffc0203272:	b2268693          	addi	a3,a3,-1246 # ffffffffc0206d90 <default_pmm_manager+0x360>
ffffffffc0203276:	00003617          	auipc	a2,0x3
ffffffffc020327a:	40a60613          	addi	a2,a2,1034 # ffffffffc0206680 <commands+0x7f0>
ffffffffc020327e:	29e00593          	li	a1,670
ffffffffc0203282:	00004517          	auipc	a0,0x4
ffffffffc0203286:	8fe50513          	addi	a0,a0,-1794 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020328a:	9c4fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(npage <= KERNTOP / PGSIZE);
ffffffffc020328e:	00004697          	auipc	a3,0x4
ffffffffc0203292:	a7268693          	addi	a3,a3,-1422 # ffffffffc0206d00 <default_pmm_manager+0x2d0>
ffffffffc0203296:	00003617          	auipc	a2,0x3
ffffffffc020329a:	3ea60613          	addi	a2,a2,1002 # ffffffffc0206680 <commands+0x7f0>
ffffffffc020329e:	29800593          	li	a1,664
ffffffffc02032a2:	00004517          	auipc	a0,0x4
ffffffffc02032a6:	8de50513          	addi	a0,a0,-1826 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02032aa:	9a4fd0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("not enough memory for Page descriptors");
ffffffffc02032ae:	00004617          	auipc	a2,0x4
ffffffffc02032b2:	a0a60613          	addi	a2,a2,-1526 # ffffffffc0206cb8 <default_pmm_manager+0x288>
ffffffffc02032b6:	0c700593          	li	a1,199
ffffffffc02032ba:	00004517          	auipc	a0,0x4
ffffffffc02032be:	8c650513          	addi	a0,a0,-1850 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02032c2:	98cfd0ef          	jal	ra,ffffffffc020044e <__panic>
    uintptr_t pages_end_pa = PADDR(pages_end_va);
ffffffffc02032c6:	00003617          	auipc	a2,0x3
ffffffffc02032ca:	7a260613          	addi	a2,a2,1954 # ffffffffc0206a68 <default_pmm_manager+0x38>
ffffffffc02032ce:	0c100593          	li	a1,193
ffffffffc02032d2:	00004517          	auipc	a0,0x4
ffffffffc02032d6:	8ae50513          	addi	a0,a0,-1874 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02032da:	974fd0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("physical memory range overflow");
ffffffffc02032de:	00004617          	auipc	a2,0x4
ffffffffc02032e2:	94260613          	addi	a2,a2,-1726 # ffffffffc0206c20 <default_pmm_manager+0x1f0>
ffffffffc02032e6:	07b00593          	li	a1,123
ffffffffc02032ea:	00004517          	auipc	a0,0x4
ffffffffc02032ee:	89650513          	addi	a0,a0,-1898 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02032f2:	95cfd0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("invalid physical memory information from DTB");
ffffffffc02032f6:	00004617          	auipc	a2,0x4
ffffffffc02032fa:	8fa60613          	addi	a2,a2,-1798 # ffffffffc0206bf0 <default_pmm_manager+0x1c0>
ffffffffc02032fe:	07200593          	li	a1,114
ffffffffc0203302:	00004517          	auipc	a0,0x4
ffffffffc0203306:	87e50513          	addi	a0,a0,-1922 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020330a:	944fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc020330e:	00004697          	auipc	a3,0x4
ffffffffc0203312:	ae268693          	addi	a3,a3,-1310 # ffffffffc0206df0 <default_pmm_manager+0x3c0>
ffffffffc0203316:	00003617          	auipc	a2,0x3
ffffffffc020331a:	36a60613          	addi	a2,a2,874 # ffffffffc0206680 <commands+0x7f0>
ffffffffc020331e:	2a200593          	li	a1,674
ffffffffc0203322:	00004517          	auipc	a0,0x4
ffffffffc0203326:	85e50513          	addi	a0,a0,-1954 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020332a:	924fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc020332e:	00004697          	auipc	a3,0x4
ffffffffc0203332:	ac268693          	addi	a3,a3,-1342 # ffffffffc0206df0 <default_pmm_manager+0x3c0>
ffffffffc0203336:	00003617          	auipc	a2,0x3
ffffffffc020333a:	34a60613          	addi	a2,a2,842 # ffffffffc0206680 <commands+0x7f0>
ffffffffc020333e:	2b500593          	li	a1,693
ffffffffc0203342:	00004517          	auipc	a0,0x4
ffffffffc0203346:	83e50513          	addi	a0,a0,-1986 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020334a:	904fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc020334e:	b5dfe0ef          	jal	ra,ffffffffc0201eaa <pte2page.part.0>
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc0203352:	00004697          	auipc	a3,0x4
ffffffffc0203356:	a6e68693          	addi	a3,a3,-1426 # ffffffffc0206dc0 <default_pmm_manager+0x390>
ffffffffc020335a:	00003617          	auipc	a2,0x3
ffffffffc020335e:	32660613          	addi	a2,a2,806 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203362:	2a100593          	li	a1,673
ffffffffc0203366:	00004517          	auipc	a0,0x4
ffffffffc020336a:	81a50513          	addi	a0,a0,-2022 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020336e:	8e0fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 0);
ffffffffc0203372:	00004697          	auipc	a3,0x4
ffffffffc0203376:	c2668693          	addi	a3,a3,-986 # ffffffffc0206f98 <default_pmm_manager+0x568>
ffffffffc020337a:	00003617          	auipc	a2,0x3
ffffffffc020337e:	30660613          	addi	a2,a2,774 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203382:	2bd00593          	li	a1,701
ffffffffc0203386:	00003517          	auipc	a0,0x3
ffffffffc020338a:	7fa50513          	addi	a0,a0,2042 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020338e:	8c0fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc0203392:	00004697          	auipc	a3,0x4
ffffffffc0203396:	bd668693          	addi	a3,a3,-1066 # ffffffffc0206f68 <default_pmm_manager+0x538>
ffffffffc020339a:	00003617          	auipc	a2,0x3
ffffffffc020339e:	2e660613          	addi	a2,a2,742 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02033a2:	2ba00593          	li	a1,698
ffffffffc02033a6:	00003517          	auipc	a0,0x3
ffffffffc02033aa:	7da50513          	addi	a0,a0,2010 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02033ae:	8a0fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 1);
ffffffffc02033b2:	00004697          	auipc	a3,0x4
ffffffffc02033b6:	a5668693          	addi	a3,a3,-1450 # ffffffffc0206e08 <default_pmm_manager+0x3d8>
ffffffffc02033ba:	00003617          	auipc	a2,0x3
ffffffffc02033be:	2c660613          	addi	a2,a2,710 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02033c2:	2b900593          	li	a1,697
ffffffffc02033c6:	00003517          	auipc	a0,0x3
ffffffffc02033ca:	7ba50513          	addi	a0,a0,1978 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02033ce:	880fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((*ptep & PTE_U) == 0);
ffffffffc02033d2:	00004697          	auipc	a3,0x4
ffffffffc02033d6:	bae68693          	addi	a3,a3,-1106 # ffffffffc0206f80 <default_pmm_manager+0x550>
ffffffffc02033da:	00003617          	auipc	a2,0x3
ffffffffc02033de:	2a660613          	addi	a2,a2,678 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02033e2:	2b600593          	li	a1,694
ffffffffc02033e6:	00003517          	auipc	a0,0x3
ffffffffc02033ea:	79a50513          	addi	a0,a0,1946 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02033ee:	860fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 2);
ffffffffc02033f2:	00004697          	auipc	a3,0x4
ffffffffc02033f6:	b5e68693          	addi	a3,a3,-1186 # ffffffffc0206f50 <default_pmm_manager+0x520>
ffffffffc02033fa:	00003617          	auipc	a2,0x3
ffffffffc02033fe:	28660613          	addi	a2,a2,646 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203402:	2b200593          	li	a1,690
ffffffffc0203406:	00003517          	auipc	a0,0x3
ffffffffc020340a:	77a50513          	addi	a0,a0,1914 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020340e:	840fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc0203412:	00004697          	auipc	a3,0x4
ffffffffc0203416:	a3e68693          	addi	a3,a3,-1474 # ffffffffc0206e50 <default_pmm_manager+0x420>
ffffffffc020341a:	00003617          	auipc	a2,0x3
ffffffffc020341e:	26660613          	addi	a2,a2,614 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203422:	2aa00593          	li	a1,682
ffffffffc0203426:	00003517          	auipc	a0,0x3
ffffffffc020342a:	75a50513          	addi	a0,a0,1882 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020342e:	820fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(*ptep & PTE_U);
ffffffffc0203432:	00004697          	auipc	a3,0x4
ffffffffc0203436:	a9668693          	addi	a3,a3,-1386 # ffffffffc0206ec8 <default_pmm_manager+0x498>
ffffffffc020343a:	00003617          	auipc	a2,0x3
ffffffffc020343e:	24660613          	addi	a2,a2,582 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203442:	2ac00593          	li	a1,684
ffffffffc0203446:	00003517          	auipc	a0,0x3
ffffffffc020344a:	73a50513          	addi	a0,a0,1850 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020344e:	800fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0203452:	00004697          	auipc	a3,0x4
ffffffffc0203456:	a3e68693          	addi	a3,a3,-1474 # ffffffffc0206e90 <default_pmm_manager+0x460>
ffffffffc020345a:	00003617          	auipc	a2,0x3
ffffffffc020345e:	22660613          	addi	a2,a2,550 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203462:	2ab00593          	li	a1,683
ffffffffc0203466:	00003517          	auipc	a0,0x3
ffffffffc020346a:	71a50513          	addi	a0,a0,1818 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020346e:	fe1fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc0203472:	00004697          	auipc	a3,0x4
ffffffffc0203476:	aae68693          	addi	a3,a3,-1362 # ffffffffc0206f20 <default_pmm_manager+0x4f0>
ffffffffc020347a:	00003617          	auipc	a2,0x3
ffffffffc020347e:	20660613          	addi	a2,a2,518 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203482:	2b100593          	li	a1,689
ffffffffc0203486:	00003517          	auipc	a0,0x3
ffffffffc020348a:	6fa50513          	addi	a0,a0,1786 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020348e:	fc1fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 1);
ffffffffc0203492:	00004697          	auipc	a3,0x4
ffffffffc0203496:	a7668693          	addi	a3,a3,-1418 # ffffffffc0206f08 <default_pmm_manager+0x4d8>
ffffffffc020349a:	00003617          	auipc	a2,0x3
ffffffffc020349e:	1e660613          	addi	a2,a2,486 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02034a2:	2af00593          	li	a1,687
ffffffffc02034a6:	00003517          	auipc	a0,0x3
ffffffffc02034aa:	6da50513          	addi	a0,a0,1754 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02034ae:	fa1fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc02034b2:	00004697          	auipc	a3,0x4
ffffffffc02034b6:	a3668693          	addi	a3,a3,-1482 # ffffffffc0206ee8 <default_pmm_manager+0x4b8>
ffffffffc02034ba:	00003617          	auipc	a2,0x3
ffffffffc02034be:	1c660613          	addi	a2,a2,454 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02034c2:	2ae00593          	li	a1,686
ffffffffc02034c6:	00003517          	auipc	a0,0x3
ffffffffc02034ca:	6ba50513          	addi	a0,a0,1722 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02034ce:	f81fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(*ptep & PTE_W);
ffffffffc02034d2:	00004697          	auipc	a3,0x4
ffffffffc02034d6:	a0668693          	addi	a3,a3,-1530 # ffffffffc0206ed8 <default_pmm_manager+0x4a8>
ffffffffc02034da:	00003617          	auipc	a2,0x3
ffffffffc02034de:	1a660613          	addi	a2,a2,422 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02034e2:	2ad00593          	li	a1,685
ffffffffc02034e6:	00003517          	auipc	a0,0x3
ffffffffc02034ea:	69a50513          	addi	a0,a0,1690 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02034ee:	f61fc0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("physical memory does not contain the kernel");
ffffffffc02034f2:	00003617          	auipc	a2,0x3
ffffffffc02034f6:	74e60613          	addi	a2,a2,1870 # ffffffffc0206c40 <default_pmm_manager+0x210>
ffffffffc02034fa:	09200593          	li	a1,146
ffffffffc02034fe:	00003517          	auipc	a0,0x3
ffffffffc0203502:	68250513          	addi	a0,a0,1666 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc0203506:	f49fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(strlen((const char *)0x100) == 0);
ffffffffc020350a:	00004697          	auipc	a3,0x4
ffffffffc020350e:	c9668693          	addi	a3,a3,-874 # ffffffffc02071a0 <default_pmm_manager+0x770>
ffffffffc0203512:	00003617          	auipc	a2,0x3
ffffffffc0203516:	16e60613          	addi	a2,a2,366 # ffffffffc0206680 <commands+0x7f0>
ffffffffc020351a:	2e900593          	li	a1,745
ffffffffc020351e:	00003517          	auipc	a0,0x3
ffffffffc0203522:	66250513          	addi	a0,a0,1634 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc0203526:	f29fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc020352a:	00004697          	auipc	a3,0x4
ffffffffc020352e:	c3e68693          	addi	a3,a3,-962 # ffffffffc0207168 <default_pmm_manager+0x738>
ffffffffc0203532:	00003617          	auipc	a2,0x3
ffffffffc0203536:	14e60613          	addi	a2,a2,334 # ffffffffc0206680 <commands+0x7f0>
ffffffffc020353a:	2e600593          	li	a1,742
ffffffffc020353e:	00003517          	auipc	a0,0x3
ffffffffc0203542:	64250513          	addi	a0,a0,1602 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc0203546:	f09fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p) == 2);
ffffffffc020354a:	00004697          	auipc	a3,0x4
ffffffffc020354e:	bee68693          	addi	a3,a3,-1042 # ffffffffc0207138 <default_pmm_manager+0x708>
ffffffffc0203552:	00003617          	auipc	a2,0x3
ffffffffc0203556:	12e60613          	addi	a2,a2,302 # ffffffffc0206680 <commands+0x7f0>
ffffffffc020355a:	2e200593          	li	a1,738
ffffffffc020355e:	00003517          	auipc	a0,0x3
ffffffffc0203562:	62250513          	addi	a0,a0,1570 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc0203566:	ee9fc0ef          	jal	ra,ffffffffc020044e <__panic>
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc020356a:	00003617          	auipc	a2,0x3
ffffffffc020356e:	4fe60613          	addi	a2,a2,1278 # ffffffffc0206a68 <default_pmm_manager+0x38>
ffffffffc0203572:	13200593          	li	a1,306
ffffffffc0203576:	00003517          	auipc	a0,0x3
ffffffffc020357a:	60a50513          	addi	a0,a0,1546 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020357e:	ed1fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc0203582:	00004697          	auipc	a3,0x4
ffffffffc0203586:	a5e68693          	addi	a3,a3,-1442 # ffffffffc0206fe0 <default_pmm_manager+0x5b0>
ffffffffc020358a:	00003617          	auipc	a2,0x3
ffffffffc020358e:	0f660613          	addi	a2,a2,246 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203592:	2c800593          	li	a1,712
ffffffffc0203596:	00003517          	auipc	a0,0x3
ffffffffc020359a:	5ea50513          	addi	a0,a0,1514 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020359e:	eb1fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc02035a2:	00004697          	auipc	a3,0x4
ffffffffc02035a6:	a0e68693          	addi	a3,a3,-1522 # ffffffffc0206fb0 <default_pmm_manager+0x580>
ffffffffc02035aa:	00003617          	auipc	a2,0x3
ffffffffc02035ae:	0d660613          	addi	a2,a2,214 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02035b2:	2c000593          	li	a1,704
ffffffffc02035b6:	00003517          	auipc	a0,0x3
ffffffffc02035ba:	5ca50513          	addi	a0,a0,1482 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02035be:	e91fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc02035c2:	00004697          	auipc	a3,0x4
ffffffffc02035c6:	9a668693          	addi	a3,a3,-1626 # ffffffffc0206f68 <default_pmm_manager+0x538>
ffffffffc02035ca:	00003617          	auipc	a2,0x3
ffffffffc02035ce:	0b660613          	addi	a2,a2,182 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02035d2:	2be00593          	li	a1,702
ffffffffc02035d6:	00003517          	auipc	a0,0x3
ffffffffc02035da:	5aa50513          	addi	a0,a0,1450 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02035de:	e71fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va[0] == 0);
ffffffffc02035e2:	00004697          	auipc	a3,0x4
ffffffffc02035e6:	a9e68693          	addi	a3,a3,-1378 # ffffffffc0207080 <default_pmm_manager+0x650>
ffffffffc02035ea:	00003617          	auipc	a2,0x3
ffffffffc02035ee:	09660613          	addi	a2,a2,150 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02035f2:	2db00593          	li	a1,731
ffffffffc02035f6:	00003517          	auipc	a0,0x3
ffffffffc02035fa:	58a50513          	addi	a0,a0,1418 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02035fe:	e51fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc0203602:	00004697          	auipc	a3,0x4
ffffffffc0203606:	a9668693          	addi	a3,a3,-1386 # ffffffffc0207098 <default_pmm_manager+0x668>
ffffffffc020360a:	00003617          	auipc	a2,0x3
ffffffffc020360e:	07660613          	addi	a2,a2,118 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203612:	2df00593          	li	a1,735
ffffffffc0203616:	00003517          	auipc	a0,0x3
ffffffffc020361a:	56a50513          	addi	a0,a0,1386 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020361e:	e31fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc0203622:	00004697          	auipc	a3,0x4
ffffffffc0203626:	ace68693          	addi	a3,a3,-1330 # ffffffffc02070f0 <default_pmm_manager+0x6c0>
ffffffffc020362a:	00003617          	auipc	a2,0x3
ffffffffc020362e:	05660613          	addi	a2,a2,86 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203632:	2e100593          	li	a1,737
ffffffffc0203636:	00003517          	auipc	a0,0x3
ffffffffc020363a:	54a50513          	addi	a0,a0,1354 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020363e:	e11fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p) == 1);
ffffffffc0203642:	00004697          	auipc	a3,0x4
ffffffffc0203646:	a9668693          	addi	a3,a3,-1386 # ffffffffc02070d8 <default_pmm_manager+0x6a8>
ffffffffc020364a:	00003617          	auipc	a2,0x3
ffffffffc020364e:	03660613          	addi	a2,a2,54 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203652:	2e000593          	li	a1,736
ffffffffc0203656:	00003517          	auipc	a0,0x3
ffffffffc020365a:	52a50513          	addi	a0,a0,1322 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020365e:	df1fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc0203662:	00004697          	auipc	a3,0x4
ffffffffc0203666:	97e68693          	addi	a3,a3,-1666 # ffffffffc0206fe0 <default_pmm_manager+0x5b0>
ffffffffc020366a:	00003617          	auipc	a2,0x3
ffffffffc020366e:	01660613          	addi	a2,a2,22 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203672:	2f200593          	li	a1,754
ffffffffc0203676:	00003517          	auipc	a0,0x3
ffffffffc020367a:	50a50513          	addi	a0,a0,1290 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020367e:	dd1fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0203682:	00004697          	auipc	a3,0x4
ffffffffc0203686:	80e68693          	addi	a3,a3,-2034 # ffffffffc0206e90 <default_pmm_manager+0x460>
ffffffffc020368a:	00003617          	auipc	a2,0x3
ffffffffc020368e:	ff660613          	addi	a2,a2,-10 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203692:	2b400593          	li	a1,692
ffffffffc0203696:	00003517          	auipc	a0,0x3
ffffffffc020369a:	4ea50513          	addi	a0,a0,1258 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020369e:	db1fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc02036a2:	00004697          	auipc	a3,0x4
ffffffffc02036a6:	8c668693          	addi	a3,a3,-1850 # ffffffffc0206f68 <default_pmm_manager+0x538>
ffffffffc02036aa:	00003617          	auipc	a2,0x3
ffffffffc02036ae:	fd660613          	addi	a2,a2,-42 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02036b2:	2b300593          	li	a1,691
ffffffffc02036b6:	00003517          	auipc	a0,0x3
ffffffffc02036ba:	4ca50513          	addi	a0,a0,1226 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc02036be:	d91fc0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc02036c2:	00003617          	auipc	a2,0x3
ffffffffc02036c6:	3fe60613          	addi	a2,a2,1022 # ffffffffc0206ac0 <default_pmm_manager+0x90>
ffffffffc02036ca:	07200593          	li	a1,114
ffffffffc02036ce:	00003517          	auipc	a0,0x3
ffffffffc02036d2:	3c250513          	addi	a0,a0,962 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc02036d6:	d79fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02036da <tlb_invalidate>:
    asm volatile("sfence.vma %0" : : "r"(la) : "memory");
ffffffffc02036da:	12058073          	sfence.vma	a1
}
ffffffffc02036de:	8082                	ret

ffffffffc02036e0 <pgdir_alloc_page>:
{
ffffffffc02036e0:	7179                	addi	sp,sp,-48
ffffffffc02036e2:	ec26                	sd	s1,24(sp)
ffffffffc02036e4:	e84a                	sd	s2,16(sp)
ffffffffc02036e6:	e052                	sd	s4,0(sp)
ffffffffc02036e8:	f406                	sd	ra,40(sp)
ffffffffc02036ea:	f022                	sd	s0,32(sp)
ffffffffc02036ec:	e44e                	sd	s3,8(sp)
ffffffffc02036ee:	8a2a                	mv	s4,a0
ffffffffc02036f0:	84ae                	mv	s1,a1
ffffffffc02036f2:	8932                	mv	s2,a2
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02036f4:	100027f3          	csrr	a5,sstatus
ffffffffc02036f8:	8b89                	andi	a5,a5,2
        page = pmm_manager->alloc_pages(n);
ffffffffc02036fa:	000c7997          	auipc	s3,0xc7
ffffffffc02036fe:	29698993          	addi	s3,s3,662 # ffffffffc02ca990 <pmm_manager>
ffffffffc0203702:	ef8d                	bnez	a5,ffffffffc020373c <pgdir_alloc_page+0x5c>
ffffffffc0203704:	0009b783          	ld	a5,0(s3)
ffffffffc0203708:	4505                	li	a0,1
ffffffffc020370a:	6f9c                	ld	a5,24(a5)
ffffffffc020370c:	9782                	jalr	a5
ffffffffc020370e:	842a                	mv	s0,a0
    if (page != NULL)
ffffffffc0203710:	cc09                	beqz	s0,ffffffffc020372a <pgdir_alloc_page+0x4a>
        if (page_insert(pgdir, page, la, perm) != 0)
ffffffffc0203712:	86ca                	mv	a3,s2
ffffffffc0203714:	8626                	mv	a2,s1
ffffffffc0203716:	85a2                	mv	a1,s0
ffffffffc0203718:	8552                	mv	a0,s4
ffffffffc020371a:	fb1fe0ef          	jal	ra,ffffffffc02026ca <page_insert>
ffffffffc020371e:	e915                	bnez	a0,ffffffffc0203752 <pgdir_alloc_page+0x72>
        assert(page_ref(page) == 1);
ffffffffc0203720:	4018                	lw	a4,0(s0)
        page->pra_vaddr = la;
ffffffffc0203722:	fc04                	sd	s1,56(s0)
        assert(page_ref(page) == 1);
ffffffffc0203724:	4785                	li	a5,1
ffffffffc0203726:	04f71e63          	bne	a4,a5,ffffffffc0203782 <pgdir_alloc_page+0xa2>
}
ffffffffc020372a:	70a2                	ld	ra,40(sp)
ffffffffc020372c:	8522                	mv	a0,s0
ffffffffc020372e:	7402                	ld	s0,32(sp)
ffffffffc0203730:	64e2                	ld	s1,24(sp)
ffffffffc0203732:	6942                	ld	s2,16(sp)
ffffffffc0203734:	69a2                	ld	s3,8(sp)
ffffffffc0203736:	6a02                	ld	s4,0(sp)
ffffffffc0203738:	6145                	addi	sp,sp,48
ffffffffc020373a:	8082                	ret
        intr_disable();
ffffffffc020373c:	a38fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0203740:	0009b783          	ld	a5,0(s3)
ffffffffc0203744:	4505                	li	a0,1
ffffffffc0203746:	6f9c                	ld	a5,24(a5)
ffffffffc0203748:	9782                	jalr	a5
ffffffffc020374a:	842a                	mv	s0,a0
        intr_enable();
ffffffffc020374c:	a22fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203750:	b7c1                	j	ffffffffc0203710 <pgdir_alloc_page+0x30>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0203752:	100027f3          	csrr	a5,sstatus
ffffffffc0203756:	8b89                	andi	a5,a5,2
ffffffffc0203758:	eb89                	bnez	a5,ffffffffc020376a <pgdir_alloc_page+0x8a>
        pmm_manager->free_pages(base, n);
ffffffffc020375a:	0009b783          	ld	a5,0(s3)
ffffffffc020375e:	8522                	mv	a0,s0
ffffffffc0203760:	4585                	li	a1,1
ffffffffc0203762:	739c                	ld	a5,32(a5)
            return NULL;
ffffffffc0203764:	4401                	li	s0,0
        pmm_manager->free_pages(base, n);
ffffffffc0203766:	9782                	jalr	a5
    if (flag)
ffffffffc0203768:	b7c9                	j	ffffffffc020372a <pgdir_alloc_page+0x4a>
        intr_disable();
ffffffffc020376a:	a0afd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc020376e:	0009b783          	ld	a5,0(s3)
ffffffffc0203772:	8522                	mv	a0,s0
ffffffffc0203774:	4585                	li	a1,1
ffffffffc0203776:	739c                	ld	a5,32(a5)
            return NULL;
ffffffffc0203778:	4401                	li	s0,0
        pmm_manager->free_pages(base, n);
ffffffffc020377a:	9782                	jalr	a5
        intr_enable();
ffffffffc020377c:	9f2fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203780:	b76d                	j	ffffffffc020372a <pgdir_alloc_page+0x4a>
        assert(page_ref(page) == 1);
ffffffffc0203782:	00004697          	auipc	a3,0x4
ffffffffc0203786:	a6668693          	addi	a3,a3,-1434 # ffffffffc02071e8 <default_pmm_manager+0x7b8>
ffffffffc020378a:	00003617          	auipc	a2,0x3
ffffffffc020378e:	ef660613          	addi	a2,a2,-266 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203792:	27f00593          	li	a1,639
ffffffffc0203796:	00003517          	auipc	a0,0x3
ffffffffc020379a:	3ea50513          	addi	a0,a0,1002 # ffffffffc0206b80 <default_pmm_manager+0x150>
ffffffffc020379e:	cb1fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02037a2 <check_vma_overlap.part.0>:
    return vma;
}

// check_vma_overlap - check if vma1 overlaps vma2 ?
static inline void
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc02037a2:	1141                	addi	sp,sp,-16
{
    assert(prev->vm_start < prev->vm_end);
    assert(prev->vm_end <= next->vm_start);
    assert(next->vm_start < next->vm_end);
ffffffffc02037a4:	00004697          	auipc	a3,0x4
ffffffffc02037a8:	a5c68693          	addi	a3,a3,-1444 # ffffffffc0207200 <default_pmm_manager+0x7d0>
ffffffffc02037ac:	00003617          	auipc	a2,0x3
ffffffffc02037b0:	ed460613          	addi	a2,a2,-300 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02037b4:	07400593          	li	a1,116
ffffffffc02037b8:	00004517          	auipc	a0,0x4
ffffffffc02037bc:	a6850513          	addi	a0,a0,-1432 # ffffffffc0207220 <default_pmm_manager+0x7f0>
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc02037c0:	e406                	sd	ra,8(sp)
    assert(next->vm_start < next->vm_end);
ffffffffc02037c2:	c8dfc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02037c6 <mm_create>:
{
ffffffffc02037c6:	1141                	addi	sp,sp,-16
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc02037c8:	04000513          	li	a0,64
{
ffffffffc02037cc:	e406                	sd	ra,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc02037ce:	d1afe0ef          	jal	ra,ffffffffc0201ce8 <kmalloc>
    if (mm != NULL)
ffffffffc02037d2:	cd19                	beqz	a0,ffffffffc02037f0 <mm_create+0x2a>
    elm->prev = elm->next = elm;
ffffffffc02037d4:	e508                	sd	a0,8(a0)
ffffffffc02037d6:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc02037d8:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc02037dc:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc02037e0:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc02037e4:	02053423          	sd	zero,40(a0)
}

static inline void
set_mm_count(struct mm_struct *mm, int val)
{
    mm->mm_count = val;
ffffffffc02037e8:	02052823          	sw	zero,48(a0)
typedef volatile bool lock_t;

static inline void
lock_init(lock_t *lock)
{
    *lock = 0;
ffffffffc02037ec:	02053c23          	sd	zero,56(a0)
}
ffffffffc02037f0:	60a2                	ld	ra,8(sp)
ffffffffc02037f2:	0141                	addi	sp,sp,16
ffffffffc02037f4:	8082                	ret

ffffffffc02037f6 <find_vma>:
{
ffffffffc02037f6:	86aa                	mv	a3,a0
    if (mm != NULL)
ffffffffc02037f8:	c505                	beqz	a0,ffffffffc0203820 <find_vma+0x2a>
        vma = mm->mmap_cache;
ffffffffc02037fa:	6908                	ld	a0,16(a0)
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc02037fc:	c501                	beqz	a0,ffffffffc0203804 <find_vma+0xe>
ffffffffc02037fe:	651c                	ld	a5,8(a0)
ffffffffc0203800:	02f5f263          	bgeu	a1,a5,ffffffffc0203824 <find_vma+0x2e>
    return listelm->next;
ffffffffc0203804:	669c                	ld	a5,8(a3)
            while ((le = list_next(le)) != list)
ffffffffc0203806:	00f68d63          	beq	a3,a5,ffffffffc0203820 <find_vma+0x2a>
                if (vma->vm_start <= addr && addr < vma->vm_end)
ffffffffc020380a:	fe87b703          	ld	a4,-24(a5)
ffffffffc020380e:	00e5e663          	bltu	a1,a4,ffffffffc020381a <find_vma+0x24>
ffffffffc0203812:	ff07b703          	ld	a4,-16(a5)
ffffffffc0203816:	00e5ec63          	bltu	a1,a4,ffffffffc020382e <find_vma+0x38>
ffffffffc020381a:	679c                	ld	a5,8(a5)
            while ((le = list_next(le)) != list)
ffffffffc020381c:	fef697e3          	bne	a3,a5,ffffffffc020380a <find_vma+0x14>
    struct vma_struct *vma = NULL;
ffffffffc0203820:	4501                	li	a0,0
}
ffffffffc0203822:	8082                	ret
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc0203824:	691c                	ld	a5,16(a0)
ffffffffc0203826:	fcf5ffe3          	bgeu	a1,a5,ffffffffc0203804 <find_vma+0xe>
            mm->mmap_cache = vma;
ffffffffc020382a:	ea88                	sd	a0,16(a3)
ffffffffc020382c:	8082                	ret
                vma = le2vma(le, list_link);
ffffffffc020382e:	fe078513          	addi	a0,a5,-32
            mm->mmap_cache = vma;
ffffffffc0203832:	ea88                	sd	a0,16(a3)
ffffffffc0203834:	8082                	ret

ffffffffc0203836 <insert_vma_struct>:
}

// insert_vma_struct -insert vma in mm's list link
void insert_vma_struct(struct mm_struct *mm, struct vma_struct *vma)
{
    assert(vma->vm_start < vma->vm_end);
ffffffffc0203836:	6590                	ld	a2,8(a1)
ffffffffc0203838:	0105b803          	ld	a6,16(a1)
{
ffffffffc020383c:	1141                	addi	sp,sp,-16
ffffffffc020383e:	e406                	sd	ra,8(sp)
ffffffffc0203840:	87aa                	mv	a5,a0
    assert(vma->vm_start < vma->vm_end);
ffffffffc0203842:	01066763          	bltu	a2,a6,ffffffffc0203850 <insert_vma_struct+0x1a>
ffffffffc0203846:	a085                	j	ffffffffc02038a6 <insert_vma_struct+0x70>

    list_entry_t *le = list;
    while ((le = list_next(le)) != list)
    {
        struct vma_struct *mmap_prev = le2vma(le, list_link);
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc0203848:	fe87b703          	ld	a4,-24(a5)
ffffffffc020384c:	04e66863          	bltu	a2,a4,ffffffffc020389c <insert_vma_struct+0x66>
ffffffffc0203850:	86be                	mv	a3,a5
ffffffffc0203852:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != list)
ffffffffc0203854:	fef51ae3          	bne	a0,a5,ffffffffc0203848 <insert_vma_struct+0x12>
    }

    le_next = list_next(le_prev);

    /* check overlap */
    if (le_prev != list)
ffffffffc0203858:	02a68463          	beq	a3,a0,ffffffffc0203880 <insert_vma_struct+0x4a>
    {
        check_vma_overlap(le2vma(le_prev, list_link), vma);
ffffffffc020385c:	ff06b703          	ld	a4,-16(a3)
    assert(prev->vm_start < prev->vm_end);
ffffffffc0203860:	fe86b883          	ld	a7,-24(a3)
ffffffffc0203864:	08e8f163          	bgeu	a7,a4,ffffffffc02038e6 <insert_vma_struct+0xb0>
    assert(prev->vm_end <= next->vm_start);
ffffffffc0203868:	04e66f63          	bltu	a2,a4,ffffffffc02038c6 <insert_vma_struct+0x90>
    }
    if (le_next != list)
ffffffffc020386c:	00f50a63          	beq	a0,a5,ffffffffc0203880 <insert_vma_struct+0x4a>
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc0203870:	fe87b703          	ld	a4,-24(a5)
    assert(prev->vm_end <= next->vm_start);
ffffffffc0203874:	05076963          	bltu	a4,a6,ffffffffc02038c6 <insert_vma_struct+0x90>
    assert(next->vm_start < next->vm_end);
ffffffffc0203878:	ff07b603          	ld	a2,-16(a5)
ffffffffc020387c:	02c77363          	bgeu	a4,a2,ffffffffc02038a2 <insert_vma_struct+0x6c>
    }

    vma->vm_mm = mm;
    list_add_after(le_prev, &(vma->list_link));

    mm->map_count++;
ffffffffc0203880:	5118                	lw	a4,32(a0)
    vma->vm_mm = mm;
ffffffffc0203882:	e188                	sd	a0,0(a1)
    list_add_after(le_prev, &(vma->list_link));
ffffffffc0203884:	02058613          	addi	a2,a1,32
    prev->next = next->prev = elm;
ffffffffc0203888:	e390                	sd	a2,0(a5)
ffffffffc020388a:	e690                	sd	a2,8(a3)
}
ffffffffc020388c:	60a2                	ld	ra,8(sp)
    elm->next = next;
ffffffffc020388e:	f59c                	sd	a5,40(a1)
    elm->prev = prev;
ffffffffc0203890:	f194                	sd	a3,32(a1)
    mm->map_count++;
ffffffffc0203892:	0017079b          	addiw	a5,a4,1
ffffffffc0203896:	d11c                	sw	a5,32(a0)
}
ffffffffc0203898:	0141                	addi	sp,sp,16
ffffffffc020389a:	8082                	ret
    if (le_prev != list)
ffffffffc020389c:	fca690e3          	bne	a3,a0,ffffffffc020385c <insert_vma_struct+0x26>
ffffffffc02038a0:	bfd1                	j	ffffffffc0203874 <insert_vma_struct+0x3e>
ffffffffc02038a2:	f01ff0ef          	jal	ra,ffffffffc02037a2 <check_vma_overlap.part.0>
    assert(vma->vm_start < vma->vm_end);
ffffffffc02038a6:	00004697          	auipc	a3,0x4
ffffffffc02038aa:	98a68693          	addi	a3,a3,-1654 # ffffffffc0207230 <default_pmm_manager+0x800>
ffffffffc02038ae:	00003617          	auipc	a2,0x3
ffffffffc02038b2:	dd260613          	addi	a2,a2,-558 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02038b6:	07a00593          	li	a1,122
ffffffffc02038ba:	00004517          	auipc	a0,0x4
ffffffffc02038be:	96650513          	addi	a0,a0,-1690 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc02038c2:	b8dfc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(prev->vm_end <= next->vm_start);
ffffffffc02038c6:	00004697          	auipc	a3,0x4
ffffffffc02038ca:	9aa68693          	addi	a3,a3,-1622 # ffffffffc0207270 <default_pmm_manager+0x840>
ffffffffc02038ce:	00003617          	auipc	a2,0x3
ffffffffc02038d2:	db260613          	addi	a2,a2,-590 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02038d6:	07300593          	li	a1,115
ffffffffc02038da:	00004517          	auipc	a0,0x4
ffffffffc02038de:	94650513          	addi	a0,a0,-1722 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc02038e2:	b6dfc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(prev->vm_start < prev->vm_end);
ffffffffc02038e6:	00004697          	auipc	a3,0x4
ffffffffc02038ea:	96a68693          	addi	a3,a3,-1686 # ffffffffc0207250 <default_pmm_manager+0x820>
ffffffffc02038ee:	00003617          	auipc	a2,0x3
ffffffffc02038f2:	d9260613          	addi	a2,a2,-622 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02038f6:	07200593          	li	a1,114
ffffffffc02038fa:	00004517          	auipc	a0,0x4
ffffffffc02038fe:	92650513          	addi	a0,a0,-1754 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203902:	b4dfc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203906 <mm_destroy>:

// mm_destroy - free mm and mm internal fields
void mm_destroy(struct mm_struct *mm)
{
    assert(mm_count(mm) == 0);
ffffffffc0203906:	591c                	lw	a5,48(a0)
{
ffffffffc0203908:	1141                	addi	sp,sp,-16
ffffffffc020390a:	e406                	sd	ra,8(sp)
ffffffffc020390c:	e022                	sd	s0,0(sp)
    assert(mm_count(mm) == 0);
ffffffffc020390e:	e78d                	bnez	a5,ffffffffc0203938 <mm_destroy+0x32>
ffffffffc0203910:	842a                	mv	s0,a0
    return listelm->next;
ffffffffc0203912:	6508                	ld	a0,8(a0)

    list_entry_t *list = &(mm->mmap_list), *le;
    while ((le = list_next(list)) != list)
ffffffffc0203914:	00a40c63          	beq	s0,a0,ffffffffc020392c <mm_destroy+0x26>
    __list_del(listelm->prev, listelm->next);
ffffffffc0203918:	6118                	ld	a4,0(a0)
ffffffffc020391a:	651c                	ld	a5,8(a0)
    {
        list_del(le);
        kfree(le2vma(le, list_link)); // kfree vma
ffffffffc020391c:	1501                	addi	a0,a0,-32
    prev->next = next;
ffffffffc020391e:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc0203920:	e398                	sd	a4,0(a5)
ffffffffc0203922:	c76fe0ef          	jal	ra,ffffffffc0201d98 <kfree>
    return listelm->next;
ffffffffc0203926:	6408                	ld	a0,8(s0)
    while ((le = list_next(list)) != list)
ffffffffc0203928:	fea418e3          	bne	s0,a0,ffffffffc0203918 <mm_destroy+0x12>
    }
    kfree(mm); // kfree mm
ffffffffc020392c:	8522                	mv	a0,s0
    mm = NULL;
}
ffffffffc020392e:	6402                	ld	s0,0(sp)
ffffffffc0203930:	60a2                	ld	ra,8(sp)
ffffffffc0203932:	0141                	addi	sp,sp,16
    kfree(mm); // kfree mm
ffffffffc0203934:	c64fe06f          	j	ffffffffc0201d98 <kfree>
    assert(mm_count(mm) == 0);
ffffffffc0203938:	00004697          	auipc	a3,0x4
ffffffffc020393c:	95868693          	addi	a3,a3,-1704 # ffffffffc0207290 <default_pmm_manager+0x860>
ffffffffc0203940:	00003617          	auipc	a2,0x3
ffffffffc0203944:	d4060613          	addi	a2,a2,-704 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203948:	09e00593          	li	a1,158
ffffffffc020394c:	00004517          	auipc	a0,0x4
ffffffffc0203950:	8d450513          	addi	a0,a0,-1836 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203954:	afbfc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203958 <mm_map>:

int mm_map(struct mm_struct *mm, uintptr_t addr, size_t len, uint32_t vm_flags,
           struct vma_struct **vma_store)
{
ffffffffc0203958:	7139                	addi	sp,sp,-64
ffffffffc020395a:	f822                	sd	s0,48(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc020395c:	6405                	lui	s0,0x1
ffffffffc020395e:	147d                	addi	s0,s0,-1
ffffffffc0203960:	77fd                	lui	a5,0xfffff
ffffffffc0203962:	9622                	add	a2,a2,s0
ffffffffc0203964:	962e                	add	a2,a2,a1
{
ffffffffc0203966:	f426                	sd	s1,40(sp)
ffffffffc0203968:	fc06                	sd	ra,56(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc020396a:	00f5f4b3          	and	s1,a1,a5
{
ffffffffc020396e:	f04a                	sd	s2,32(sp)
ffffffffc0203970:	ec4e                	sd	s3,24(sp)
ffffffffc0203972:	e852                	sd	s4,16(sp)
ffffffffc0203974:	e456                	sd	s5,8(sp)
    if (!USER_ACCESS(start, end))
ffffffffc0203976:	002005b7          	lui	a1,0x200
ffffffffc020397a:	00f67433          	and	s0,a2,a5
ffffffffc020397e:	06b4e363          	bltu	s1,a1,ffffffffc02039e4 <mm_map+0x8c>
ffffffffc0203982:	0684f163          	bgeu	s1,s0,ffffffffc02039e4 <mm_map+0x8c>
ffffffffc0203986:	4785                	li	a5,1
ffffffffc0203988:	07fe                	slli	a5,a5,0x1f
ffffffffc020398a:	0487ed63          	bltu	a5,s0,ffffffffc02039e4 <mm_map+0x8c>
ffffffffc020398e:	89aa                	mv	s3,a0
    {
        return -E_INVAL;
    }

    assert(mm != NULL);
ffffffffc0203990:	cd21                	beqz	a0,ffffffffc02039e8 <mm_map+0x90>

    int ret = -E_INVAL;

    struct vma_struct *vma;
    if ((vma = find_vma(mm, start)) != NULL && end > vma->vm_start)
ffffffffc0203992:	85a6                	mv	a1,s1
ffffffffc0203994:	8ab6                	mv	s5,a3
ffffffffc0203996:	8a3a                	mv	s4,a4
ffffffffc0203998:	e5fff0ef          	jal	ra,ffffffffc02037f6 <find_vma>
ffffffffc020399c:	c501                	beqz	a0,ffffffffc02039a4 <mm_map+0x4c>
ffffffffc020399e:	651c                	ld	a5,8(a0)
ffffffffc02039a0:	0487e263          	bltu	a5,s0,ffffffffc02039e4 <mm_map+0x8c>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc02039a4:	03000513          	li	a0,48
ffffffffc02039a8:	b40fe0ef          	jal	ra,ffffffffc0201ce8 <kmalloc>
ffffffffc02039ac:	892a                	mv	s2,a0
    {
        goto out;
    }
    ret = -E_NO_MEM;
ffffffffc02039ae:	5571                	li	a0,-4
    if (vma != NULL)
ffffffffc02039b0:	02090163          	beqz	s2,ffffffffc02039d2 <mm_map+0x7a>

    if ((vma = vma_create(start, end, vm_flags)) == NULL)
    {
        goto out;
    }
    insert_vma_struct(mm, vma);
ffffffffc02039b4:	854e                	mv	a0,s3
        vma->vm_start = vm_start;
ffffffffc02039b6:	00993423          	sd	s1,8(s2)
        vma->vm_end = vm_end;
ffffffffc02039ba:	00893823          	sd	s0,16(s2)
        vma->vm_flags = vm_flags;
ffffffffc02039be:	01592c23          	sw	s5,24(s2)
    insert_vma_struct(mm, vma);
ffffffffc02039c2:	85ca                	mv	a1,s2
ffffffffc02039c4:	e73ff0ef          	jal	ra,ffffffffc0203836 <insert_vma_struct>
    if (vma_store != NULL)
    {
        *vma_store = vma;
    }
    ret = 0;
ffffffffc02039c8:	4501                	li	a0,0
    if (vma_store != NULL)
ffffffffc02039ca:	000a0463          	beqz	s4,ffffffffc02039d2 <mm_map+0x7a>
        *vma_store = vma;
ffffffffc02039ce:	012a3023          	sd	s2,0(s4)

out:
    return ret;
}
ffffffffc02039d2:	70e2                	ld	ra,56(sp)
ffffffffc02039d4:	7442                	ld	s0,48(sp)
ffffffffc02039d6:	74a2                	ld	s1,40(sp)
ffffffffc02039d8:	7902                	ld	s2,32(sp)
ffffffffc02039da:	69e2                	ld	s3,24(sp)
ffffffffc02039dc:	6a42                	ld	s4,16(sp)
ffffffffc02039de:	6aa2                	ld	s5,8(sp)
ffffffffc02039e0:	6121                	addi	sp,sp,64
ffffffffc02039e2:	8082                	ret
        return -E_INVAL;
ffffffffc02039e4:	5575                	li	a0,-3
ffffffffc02039e6:	b7f5                	j	ffffffffc02039d2 <mm_map+0x7a>
    assert(mm != NULL);
ffffffffc02039e8:	00004697          	auipc	a3,0x4
ffffffffc02039ec:	8c068693          	addi	a3,a3,-1856 # ffffffffc02072a8 <default_pmm_manager+0x878>
ffffffffc02039f0:	00003617          	auipc	a2,0x3
ffffffffc02039f4:	c9060613          	addi	a2,a2,-880 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02039f8:	0b300593          	li	a1,179
ffffffffc02039fc:	00004517          	auipc	a0,0x4
ffffffffc0203a00:	82450513          	addi	a0,a0,-2012 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203a04:	a4bfc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203a08 <dup_mmap>:

//lab5 function3  2510720
//复制父进程的 VMA 和对应的页面映射
int
dup_mmap(struct mm_struct* to, struct mm_struct* from)
{
ffffffffc0203a08:	7139                	addi	sp,sp,-64
ffffffffc0203a0a:	f822                	sd	s0,48(sp)
    return listelm->prev;
ffffffffc0203a0c:	6180                	ld	s0,0(a1)
ffffffffc0203a0e:	f426                	sd	s1,40(sp)
ffffffffc0203a10:	fc06                	sd	ra,56(sp)
ffffffffc0203a12:	f04a                	sd	s2,32(sp)
ffffffffc0203a14:	ec4e                	sd	s3,24(sp)
ffffffffc0203a16:	e852                	sd	s4,16(sp)
ffffffffc0203a18:	e456                	sd	s5,8(sp)
ffffffffc0203a1a:	84ae                	mv	s1,a1
    list_entry_t* head = &from->mmap_list;

    for (list_entry_t* entry = list_prev(head); entry != head;
ffffffffc0203a1c:	06858263          	beq	a1,s0,ffffffffc0203a80 <dup_mmap+0x78>
ffffffffc0203a20:	892a                	mv	s2,a0
ffffffffc0203a22:	a03d                	j	ffffffffc0203a50 <dup_mmap+0x48>
        vma->vm_start = vm_start;
ffffffffc0203a24:	0157b423          	sd	s5,8(a5) # fffffffffffff008 <end+0x3fd3464c>
        vma->vm_end = vm_end;
ffffffffc0203a28:	0147b823          	sd	s4,16(a5)
        vma->vm_flags = vm_flags;
ffffffffc0203a2c:	0137ac23          	sw	s3,24(a5)
        {
            return -E_NO_MEM;
        }

        // 先登记区间，复制中途失败时可以按 VMA 回收已建立的映射。
        insert_vma_struct(to, dst);
ffffffffc0203a30:	e07ff0ef          	jal	ra,ffffffffc0203836 <insert_vma_struct>

        int ret = copy_range(to->pgdir, from->pgdir,
ffffffffc0203a34:	ff043683          	ld	a3,-16(s0) # ff0 <_binary_obj___user_faultread_out_size-0x9310>
ffffffffc0203a38:	fe843603          	ld	a2,-24(s0)
ffffffffc0203a3c:	6c8c                	ld	a1,24(s1)
ffffffffc0203a3e:	01893503          	ld	a0,24(s2)
ffffffffc0203a42:	4705                	li	a4,1
ffffffffc0203a44:	d95fe0ef          	jal	ra,ffffffffc02027d8 <copy_range>
                             src->vm_start, src->vm_end, 1);
        if (ret != 0)
ffffffffc0203a48:	e11d                	bnez	a0,ffffffffc0203a6e <dup_mmap+0x66>
ffffffffc0203a4a:	6000                	ld	s0,0(s0)
    for (list_entry_t* entry = list_prev(head); entry != head;
ffffffffc0203a4c:	02848a63          	beq	s1,s0,ffffffffc0203a80 <dup_mmap+0x78>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203a50:	03000513          	li	a0,48
            vma_create(src->vm_start, src->vm_end, src->vm_flags);
ffffffffc0203a54:	fe843a83          	ld	s5,-24(s0)
ffffffffc0203a58:	ff043a03          	ld	s4,-16(s0)
ffffffffc0203a5c:	ff842983          	lw	s3,-8(s0)
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203a60:	a88fe0ef          	jal	ra,ffffffffc0201ce8 <kmalloc>
ffffffffc0203a64:	87aa                	mv	a5,a0
        insert_vma_struct(to, dst);
ffffffffc0203a66:	85be                	mv	a1,a5
ffffffffc0203a68:	854a                	mv	a0,s2
    if (vma != NULL)
ffffffffc0203a6a:	ffcd                	bnez	a5,ffffffffc0203a24 <dup_mmap+0x1c>
            return -E_NO_MEM;
ffffffffc0203a6c:	5571                	li	a0,-4
        struct vma_struct *vma = le2vma(entry, list_link);
        cow_protect_range(from->pgdir, vma->vm_start, vma->vm_end);
    }
    flush_tlb();
    return 0;
}
ffffffffc0203a6e:	70e2                	ld	ra,56(sp)
ffffffffc0203a70:	7442                	ld	s0,48(sp)
ffffffffc0203a72:	74a2                	ld	s1,40(sp)
ffffffffc0203a74:	7902                	ld	s2,32(sp)
ffffffffc0203a76:	69e2                	ld	s3,24(sp)
ffffffffc0203a78:	6a42                	ld	s4,16(sp)
ffffffffc0203a7a:	6aa2                	ld	s5,8(sp)
ffffffffc0203a7c:	6121                	addi	sp,sp,64
ffffffffc0203a7e:	8082                	ret
    return listelm->next;
ffffffffc0203a80:	6480                	ld	s0,8(s1)
    for (list_entry_t *entry = list_next(head); entry != head;
ffffffffc0203a82:	00848c63          	beq	s1,s0,ffffffffc0203a9a <dup_mmap+0x92>
        cow_protect_range(from->pgdir, vma->vm_start, vma->vm_end);
ffffffffc0203a86:	ff043603          	ld	a2,-16(s0)
ffffffffc0203a8a:	fe843583          	ld	a1,-24(s0)
ffffffffc0203a8e:	6c88                	ld	a0,24(s1)
ffffffffc0203a90:	b29fe0ef          	jal	ra,ffffffffc02025b8 <cow_protect_range>
ffffffffc0203a94:	6400                	ld	s0,8(s0)
    for (list_entry_t *entry = list_next(head); entry != head;
ffffffffc0203a96:	fe8498e3          	bne	s1,s0,ffffffffc0203a86 <dup_mmap+0x7e>
    asm volatile("sfence.vma" ::: "memory");
ffffffffc0203a9a:	12000073          	sfence.vma
    return 0;
ffffffffc0203a9e:	4501                	li	a0,0
ffffffffc0203aa0:	b7f9                	j	ffffffffc0203a6e <dup_mmap+0x66>

ffffffffc0203aa2 <exit_mmap>:
    }
    return ret;
}

void exit_mmap(struct mm_struct *mm)
{
ffffffffc0203aa2:	1101                	addi	sp,sp,-32
ffffffffc0203aa4:	ec06                	sd	ra,24(sp)
ffffffffc0203aa6:	e822                	sd	s0,16(sp)
ffffffffc0203aa8:	e426                	sd	s1,8(sp)
ffffffffc0203aaa:	e04a                	sd	s2,0(sp)
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc0203aac:	c531                	beqz	a0,ffffffffc0203af8 <exit_mmap+0x56>
ffffffffc0203aae:	591c                	lw	a5,48(a0)
ffffffffc0203ab0:	84aa                	mv	s1,a0
ffffffffc0203ab2:	e3b9                	bnez	a5,ffffffffc0203af8 <exit_mmap+0x56>
ffffffffc0203ab4:	6500                	ld	s0,8(a0)
    pde_t *pgdir = mm->pgdir;
ffffffffc0203ab6:	01853903          	ld	s2,24(a0)
    list_entry_t *list = &(mm->mmap_list), *le = list;
    while ((le = list_next(le)) != list)
ffffffffc0203aba:	02850663          	beq	a0,s0,ffffffffc0203ae6 <exit_mmap+0x44>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        unmap_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc0203abe:	ff043603          	ld	a2,-16(s0)
ffffffffc0203ac2:	fe843583          	ld	a1,-24(s0)
ffffffffc0203ac6:	854a                	mv	a0,s2
ffffffffc0203ac8:	f32fe0ef          	jal	ra,ffffffffc02021fa <unmap_range>
ffffffffc0203acc:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0203ace:	fe8498e3          	bne	s1,s0,ffffffffc0203abe <exit_mmap+0x1c>
ffffffffc0203ad2:	6400                	ld	s0,8(s0)
    }
    while ((le = list_next(le)) != list)
ffffffffc0203ad4:	00848c63          	beq	s1,s0,ffffffffc0203aec <exit_mmap+0x4a>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        exit_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc0203ad8:	ff043603          	ld	a2,-16(s0)
ffffffffc0203adc:	fe843583          	ld	a1,-24(s0)
ffffffffc0203ae0:	854a                	mv	a0,s2
ffffffffc0203ae2:	85ffe0ef          	jal	ra,ffffffffc0202340 <exit_range>
ffffffffc0203ae6:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0203ae8:	fe8498e3          	bne	s1,s0,ffffffffc0203ad8 <exit_mmap+0x36>
    }
}
ffffffffc0203aec:	60e2                	ld	ra,24(sp)
ffffffffc0203aee:	6442                	ld	s0,16(sp)
ffffffffc0203af0:	64a2                	ld	s1,8(sp)
ffffffffc0203af2:	6902                	ld	s2,0(sp)
ffffffffc0203af4:	6105                	addi	sp,sp,32
ffffffffc0203af6:	8082                	ret
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc0203af8:	00003697          	auipc	a3,0x3
ffffffffc0203afc:	7c068693          	addi	a3,a3,1984 # ffffffffc02072b8 <default_pmm_manager+0x888>
ffffffffc0203b00:	00003617          	auipc	a2,0x3
ffffffffc0203b04:	b8060613          	addi	a2,a2,-1152 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203b08:	12a00593          	li	a1,298
ffffffffc0203b0c:	00003517          	auipc	a0,0x3
ffffffffc0203b10:	71450513          	addi	a0,a0,1812 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203b14:	93bfc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203b18 <vmm_init>:
}

// vmm_init - initialize virtual memory management
//          - now just call check_vmm to check correctness of vmm
void vmm_init(void)
{
ffffffffc0203b18:	7139                	addi	sp,sp,-64
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203b1a:	04000513          	li	a0,64
{
ffffffffc0203b1e:	fc06                	sd	ra,56(sp)
ffffffffc0203b20:	f822                	sd	s0,48(sp)
ffffffffc0203b22:	f426                	sd	s1,40(sp)
ffffffffc0203b24:	f04a                	sd	s2,32(sp)
ffffffffc0203b26:	ec4e                	sd	s3,24(sp)
ffffffffc0203b28:	e852                	sd	s4,16(sp)
ffffffffc0203b2a:	e456                	sd	s5,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203b2c:	9bcfe0ef          	jal	ra,ffffffffc0201ce8 <kmalloc>
    if (mm != NULL)
ffffffffc0203b30:	2e050663          	beqz	a0,ffffffffc0203e1c <vmm_init+0x304>
ffffffffc0203b34:	84aa                	mv	s1,a0
    elm->prev = elm->next = elm;
ffffffffc0203b36:	e508                	sd	a0,8(a0)
ffffffffc0203b38:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc0203b3a:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc0203b3e:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc0203b42:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc0203b46:	02053423          	sd	zero,40(a0)
ffffffffc0203b4a:	02052823          	sw	zero,48(a0)
ffffffffc0203b4e:	02053c23          	sd	zero,56(a0)
ffffffffc0203b52:	03200413          	li	s0,50
ffffffffc0203b56:	a811                	j	ffffffffc0203b6a <vmm_init+0x52>
        vma->vm_start = vm_start;
ffffffffc0203b58:	e500                	sd	s0,8(a0)
        vma->vm_end = vm_end;
ffffffffc0203b5a:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0203b5c:	00052c23          	sw	zero,24(a0)
    assert(mm != NULL);

    int step1 = 10, step2 = step1 * 10;

    int i;
    for (i = step1; i >= 1; i--)
ffffffffc0203b60:	146d                	addi	s0,s0,-5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0203b62:	8526                	mv	a0,s1
ffffffffc0203b64:	cd3ff0ef          	jal	ra,ffffffffc0203836 <insert_vma_struct>
    for (i = step1; i >= 1; i--)
ffffffffc0203b68:	c80d                	beqz	s0,ffffffffc0203b9a <vmm_init+0x82>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203b6a:	03000513          	li	a0,48
ffffffffc0203b6e:	97afe0ef          	jal	ra,ffffffffc0201ce8 <kmalloc>
ffffffffc0203b72:	85aa                	mv	a1,a0
ffffffffc0203b74:	00240793          	addi	a5,s0,2
    if (vma != NULL)
ffffffffc0203b78:	f165                	bnez	a0,ffffffffc0203b58 <vmm_init+0x40>
        assert(vma != NULL);
ffffffffc0203b7a:	00004697          	auipc	a3,0x4
ffffffffc0203b7e:	8d668693          	addi	a3,a3,-1834 # ffffffffc0207450 <default_pmm_manager+0xa20>
ffffffffc0203b82:	00003617          	auipc	a2,0x3
ffffffffc0203b86:	afe60613          	addi	a2,a2,-1282 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203b8a:	18100593          	li	a1,385
ffffffffc0203b8e:	00003517          	auipc	a0,0x3
ffffffffc0203b92:	69250513          	addi	a0,a0,1682 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203b96:	8b9fc0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0203b9a:	03700413          	li	s0,55
    }

    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203b9e:	1f900913          	li	s2,505
ffffffffc0203ba2:	a819                	j	ffffffffc0203bb8 <vmm_init+0xa0>
        vma->vm_start = vm_start;
ffffffffc0203ba4:	e500                	sd	s0,8(a0)
        vma->vm_end = vm_end;
ffffffffc0203ba6:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0203ba8:	00052c23          	sw	zero,24(a0)
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203bac:	0415                	addi	s0,s0,5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0203bae:	8526                	mv	a0,s1
ffffffffc0203bb0:	c87ff0ef          	jal	ra,ffffffffc0203836 <insert_vma_struct>
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203bb4:	03240a63          	beq	s0,s2,ffffffffc0203be8 <vmm_init+0xd0>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203bb8:	03000513          	li	a0,48
ffffffffc0203bbc:	92cfe0ef          	jal	ra,ffffffffc0201ce8 <kmalloc>
ffffffffc0203bc0:	85aa                	mv	a1,a0
ffffffffc0203bc2:	00240793          	addi	a5,s0,2
    if (vma != NULL)
ffffffffc0203bc6:	fd79                	bnez	a0,ffffffffc0203ba4 <vmm_init+0x8c>
        assert(vma != NULL);
ffffffffc0203bc8:	00004697          	auipc	a3,0x4
ffffffffc0203bcc:	88868693          	addi	a3,a3,-1912 # ffffffffc0207450 <default_pmm_manager+0xa20>
ffffffffc0203bd0:	00003617          	auipc	a2,0x3
ffffffffc0203bd4:	ab060613          	addi	a2,a2,-1360 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203bd8:	18800593          	li	a1,392
ffffffffc0203bdc:	00003517          	auipc	a0,0x3
ffffffffc0203be0:	64450513          	addi	a0,a0,1604 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203be4:	86bfc0ef          	jal	ra,ffffffffc020044e <__panic>
    return listelm->next;
ffffffffc0203be8:	649c                	ld	a5,8(s1)
ffffffffc0203bea:	471d                	li	a4,7
    }

    list_entry_t *le = list_next(&(mm->mmap_list));

    for (i = 1; i <= step2; i++)
ffffffffc0203bec:	1fb00593          	li	a1,507
    {
        assert(le != &(mm->mmap_list));
ffffffffc0203bf0:	16f48663          	beq	s1,a5,ffffffffc0203d5c <vmm_init+0x244>
        struct vma_struct *mmap = le2vma(le, list_link);
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0203bf4:	fe87b603          	ld	a2,-24(a5)
ffffffffc0203bf8:	ffe70693          	addi	a3,a4,-2 # fffffffffff7fffe <end+0x3fcb5642>
ffffffffc0203bfc:	10d61063          	bne	a2,a3,ffffffffc0203cfc <vmm_init+0x1e4>
ffffffffc0203c00:	ff07b683          	ld	a3,-16(a5)
ffffffffc0203c04:	0ed71c63          	bne	a4,a3,ffffffffc0203cfc <vmm_init+0x1e4>
    for (i = 1; i <= step2; i++)
ffffffffc0203c08:	0715                	addi	a4,a4,5
ffffffffc0203c0a:	679c                	ld	a5,8(a5)
ffffffffc0203c0c:	feb712e3          	bne	a4,a1,ffffffffc0203bf0 <vmm_init+0xd8>
ffffffffc0203c10:	4a1d                	li	s4,7
ffffffffc0203c12:	4415                	li	s0,5
        le = list_next(le);
    }

    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0203c14:	1f900a93          	li	s5,505
    {
        struct vma_struct *vma1 = find_vma(mm, i);
ffffffffc0203c18:	85a2                	mv	a1,s0
ffffffffc0203c1a:	8526                	mv	a0,s1
ffffffffc0203c1c:	bdbff0ef          	jal	ra,ffffffffc02037f6 <find_vma>
ffffffffc0203c20:	892a                	mv	s2,a0
        assert(vma1 != NULL);
ffffffffc0203c22:	16050d63          	beqz	a0,ffffffffc0203d9c <vmm_init+0x284>
        struct vma_struct *vma2 = find_vma(mm, i + 1);
ffffffffc0203c26:	00140593          	addi	a1,s0,1
ffffffffc0203c2a:	8526                	mv	a0,s1
ffffffffc0203c2c:	bcbff0ef          	jal	ra,ffffffffc02037f6 <find_vma>
ffffffffc0203c30:	89aa                	mv	s3,a0
        assert(vma2 != NULL);
ffffffffc0203c32:	14050563          	beqz	a0,ffffffffc0203d7c <vmm_init+0x264>
        struct vma_struct *vma3 = find_vma(mm, i + 2);
ffffffffc0203c36:	85d2                	mv	a1,s4
ffffffffc0203c38:	8526                	mv	a0,s1
ffffffffc0203c3a:	bbdff0ef          	jal	ra,ffffffffc02037f6 <find_vma>
        assert(vma3 == NULL);
ffffffffc0203c3e:	16051f63          	bnez	a0,ffffffffc0203dbc <vmm_init+0x2a4>
        struct vma_struct *vma4 = find_vma(mm, i + 3);
ffffffffc0203c42:	00340593          	addi	a1,s0,3
ffffffffc0203c46:	8526                	mv	a0,s1
ffffffffc0203c48:	bafff0ef          	jal	ra,ffffffffc02037f6 <find_vma>
        assert(vma4 == NULL);
ffffffffc0203c4c:	1a051863          	bnez	a0,ffffffffc0203dfc <vmm_init+0x2e4>
        struct vma_struct *vma5 = find_vma(mm, i + 4);
ffffffffc0203c50:	00440593          	addi	a1,s0,4
ffffffffc0203c54:	8526                	mv	a0,s1
ffffffffc0203c56:	ba1ff0ef          	jal	ra,ffffffffc02037f6 <find_vma>
        assert(vma5 == NULL);
ffffffffc0203c5a:	18051163          	bnez	a0,ffffffffc0203ddc <vmm_init+0x2c4>

        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0203c5e:	00893783          	ld	a5,8(s2)
ffffffffc0203c62:	0a879d63          	bne	a5,s0,ffffffffc0203d1c <vmm_init+0x204>
ffffffffc0203c66:	01093783          	ld	a5,16(s2)
ffffffffc0203c6a:	0b479963          	bne	a5,s4,ffffffffc0203d1c <vmm_init+0x204>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0203c6e:	0089b783          	ld	a5,8(s3)
ffffffffc0203c72:	0c879563          	bne	a5,s0,ffffffffc0203d3c <vmm_init+0x224>
ffffffffc0203c76:	0109b783          	ld	a5,16(s3)
ffffffffc0203c7a:	0d479163          	bne	a5,s4,ffffffffc0203d3c <vmm_init+0x224>
    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0203c7e:	0415                	addi	s0,s0,5
ffffffffc0203c80:	0a15                	addi	s4,s4,5
ffffffffc0203c82:	f9541be3          	bne	s0,s5,ffffffffc0203c18 <vmm_init+0x100>
ffffffffc0203c86:	4411                	li	s0,4
    }

    for (i = 4; i >= 0; i--)
ffffffffc0203c88:	597d                	li	s2,-1
    {
        struct vma_struct *vma_below_5 = find_vma(mm, i);
ffffffffc0203c8a:	85a2                	mv	a1,s0
ffffffffc0203c8c:	8526                	mv	a0,s1
ffffffffc0203c8e:	b69ff0ef          	jal	ra,ffffffffc02037f6 <find_vma>
ffffffffc0203c92:	0004059b          	sext.w	a1,s0
        if (vma_below_5 != NULL)
ffffffffc0203c96:	c90d                	beqz	a0,ffffffffc0203cc8 <vmm_init+0x1b0>
        {
            cprintf("vma_below_5: i %x, start %x, end %x\n", i, vma_below_5->vm_start, vma_below_5->vm_end);
ffffffffc0203c98:	6914                	ld	a3,16(a0)
ffffffffc0203c9a:	6510                	ld	a2,8(a0)
ffffffffc0203c9c:	00003517          	auipc	a0,0x3
ffffffffc0203ca0:	73c50513          	addi	a0,a0,1852 # ffffffffc02073d8 <default_pmm_manager+0x9a8>
ffffffffc0203ca4:	cf0fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
        }
        assert(vma_below_5 == NULL);
ffffffffc0203ca8:	00003697          	auipc	a3,0x3
ffffffffc0203cac:	75868693          	addi	a3,a3,1880 # ffffffffc0207400 <default_pmm_manager+0x9d0>
ffffffffc0203cb0:	00003617          	auipc	a2,0x3
ffffffffc0203cb4:	9d060613          	addi	a2,a2,-1584 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203cb8:	1ae00593          	li	a1,430
ffffffffc0203cbc:	00003517          	auipc	a0,0x3
ffffffffc0203cc0:	56450513          	addi	a0,a0,1380 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203cc4:	f8afc0ef          	jal	ra,ffffffffc020044e <__panic>
    for (i = 4; i >= 0; i--)
ffffffffc0203cc8:	147d                	addi	s0,s0,-1
ffffffffc0203cca:	fd2410e3          	bne	s0,s2,ffffffffc0203c8a <vmm_init+0x172>
    }

    mm_destroy(mm);
ffffffffc0203cce:	8526                	mv	a0,s1
ffffffffc0203cd0:	c37ff0ef          	jal	ra,ffffffffc0203906 <mm_destroy>

    cprintf("check_vma_struct() succeeded!\n");
ffffffffc0203cd4:	00003517          	auipc	a0,0x3
ffffffffc0203cd8:	74450513          	addi	a0,a0,1860 # ffffffffc0207418 <default_pmm_manager+0x9e8>
ffffffffc0203cdc:	cb8fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
}
ffffffffc0203ce0:	7442                	ld	s0,48(sp)
ffffffffc0203ce2:	70e2                	ld	ra,56(sp)
ffffffffc0203ce4:	74a2                	ld	s1,40(sp)
ffffffffc0203ce6:	7902                	ld	s2,32(sp)
ffffffffc0203ce8:	69e2                	ld	s3,24(sp)
ffffffffc0203cea:	6a42                	ld	s4,16(sp)
ffffffffc0203cec:	6aa2                	ld	s5,8(sp)
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203cee:	00003517          	auipc	a0,0x3
ffffffffc0203cf2:	74a50513          	addi	a0,a0,1866 # ffffffffc0207438 <default_pmm_manager+0xa08>
}
ffffffffc0203cf6:	6121                	addi	sp,sp,64
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203cf8:	c9cfc06f          	j	ffffffffc0200194 <cprintf>
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0203cfc:	00003697          	auipc	a3,0x3
ffffffffc0203d00:	5f468693          	addi	a3,a3,1524 # ffffffffc02072f0 <default_pmm_manager+0x8c0>
ffffffffc0203d04:	00003617          	auipc	a2,0x3
ffffffffc0203d08:	97c60613          	addi	a2,a2,-1668 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203d0c:	19200593          	li	a1,402
ffffffffc0203d10:	00003517          	auipc	a0,0x3
ffffffffc0203d14:	51050513          	addi	a0,a0,1296 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203d18:	f36fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0203d1c:	00003697          	auipc	a3,0x3
ffffffffc0203d20:	65c68693          	addi	a3,a3,1628 # ffffffffc0207378 <default_pmm_manager+0x948>
ffffffffc0203d24:	00003617          	auipc	a2,0x3
ffffffffc0203d28:	95c60613          	addi	a2,a2,-1700 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203d2c:	1a300593          	li	a1,419
ffffffffc0203d30:	00003517          	auipc	a0,0x3
ffffffffc0203d34:	4f050513          	addi	a0,a0,1264 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203d38:	f16fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0203d3c:	00003697          	auipc	a3,0x3
ffffffffc0203d40:	66c68693          	addi	a3,a3,1644 # ffffffffc02073a8 <default_pmm_manager+0x978>
ffffffffc0203d44:	00003617          	auipc	a2,0x3
ffffffffc0203d48:	93c60613          	addi	a2,a2,-1732 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203d4c:	1a400593          	li	a1,420
ffffffffc0203d50:	00003517          	auipc	a0,0x3
ffffffffc0203d54:	4d050513          	addi	a0,a0,1232 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203d58:	ef6fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(le != &(mm->mmap_list));
ffffffffc0203d5c:	00003697          	auipc	a3,0x3
ffffffffc0203d60:	57c68693          	addi	a3,a3,1404 # ffffffffc02072d8 <default_pmm_manager+0x8a8>
ffffffffc0203d64:	00003617          	auipc	a2,0x3
ffffffffc0203d68:	91c60613          	addi	a2,a2,-1764 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203d6c:	19000593          	li	a1,400
ffffffffc0203d70:	00003517          	auipc	a0,0x3
ffffffffc0203d74:	4b050513          	addi	a0,a0,1200 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203d78:	ed6fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma2 != NULL);
ffffffffc0203d7c:	00003697          	auipc	a3,0x3
ffffffffc0203d80:	5bc68693          	addi	a3,a3,1468 # ffffffffc0207338 <default_pmm_manager+0x908>
ffffffffc0203d84:	00003617          	auipc	a2,0x3
ffffffffc0203d88:	8fc60613          	addi	a2,a2,-1796 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203d8c:	19b00593          	li	a1,411
ffffffffc0203d90:	00003517          	auipc	a0,0x3
ffffffffc0203d94:	49050513          	addi	a0,a0,1168 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203d98:	eb6fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma1 != NULL);
ffffffffc0203d9c:	00003697          	auipc	a3,0x3
ffffffffc0203da0:	58c68693          	addi	a3,a3,1420 # ffffffffc0207328 <default_pmm_manager+0x8f8>
ffffffffc0203da4:	00003617          	auipc	a2,0x3
ffffffffc0203da8:	8dc60613          	addi	a2,a2,-1828 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203dac:	19900593          	li	a1,409
ffffffffc0203db0:	00003517          	auipc	a0,0x3
ffffffffc0203db4:	47050513          	addi	a0,a0,1136 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203db8:	e96fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma3 == NULL);
ffffffffc0203dbc:	00003697          	auipc	a3,0x3
ffffffffc0203dc0:	58c68693          	addi	a3,a3,1420 # ffffffffc0207348 <default_pmm_manager+0x918>
ffffffffc0203dc4:	00003617          	auipc	a2,0x3
ffffffffc0203dc8:	8bc60613          	addi	a2,a2,-1860 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203dcc:	19d00593          	li	a1,413
ffffffffc0203dd0:	00003517          	auipc	a0,0x3
ffffffffc0203dd4:	45050513          	addi	a0,a0,1104 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203dd8:	e76fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma5 == NULL);
ffffffffc0203ddc:	00003697          	auipc	a3,0x3
ffffffffc0203de0:	58c68693          	addi	a3,a3,1420 # ffffffffc0207368 <default_pmm_manager+0x938>
ffffffffc0203de4:	00003617          	auipc	a2,0x3
ffffffffc0203de8:	89c60613          	addi	a2,a2,-1892 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203dec:	1a100593          	li	a1,417
ffffffffc0203df0:	00003517          	auipc	a0,0x3
ffffffffc0203df4:	43050513          	addi	a0,a0,1072 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203df8:	e56fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma4 == NULL);
ffffffffc0203dfc:	00003697          	auipc	a3,0x3
ffffffffc0203e00:	55c68693          	addi	a3,a3,1372 # ffffffffc0207358 <default_pmm_manager+0x928>
ffffffffc0203e04:	00003617          	auipc	a2,0x3
ffffffffc0203e08:	87c60613          	addi	a2,a2,-1924 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203e0c:	19f00593          	li	a1,415
ffffffffc0203e10:	00003517          	auipc	a0,0x3
ffffffffc0203e14:	41050513          	addi	a0,a0,1040 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203e18:	e36fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(mm != NULL);
ffffffffc0203e1c:	00003697          	auipc	a3,0x3
ffffffffc0203e20:	48c68693          	addi	a3,a3,1164 # ffffffffc02072a8 <default_pmm_manager+0x878>
ffffffffc0203e24:	00003617          	auipc	a2,0x3
ffffffffc0203e28:	85c60613          	addi	a2,a2,-1956 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0203e2c:	17900593          	li	a1,377
ffffffffc0203e30:	00003517          	auipc	a0,0x3
ffffffffc0203e34:	3f050513          	addi	a0,a0,1008 # ffffffffc0207220 <default_pmm_manager+0x7f0>
ffffffffc0203e38:	e16fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203e3c <user_mem_check>:
}
bool user_mem_check(struct mm_struct *mm, uintptr_t addr, size_t len, bool write)
{
ffffffffc0203e3c:	7179                	addi	sp,sp,-48
ffffffffc0203e3e:	f022                	sd	s0,32(sp)
ffffffffc0203e40:	f406                	sd	ra,40(sp)
ffffffffc0203e42:	ec26                	sd	s1,24(sp)
ffffffffc0203e44:	e84a                	sd	s2,16(sp)
ffffffffc0203e46:	e44e                	sd	s3,8(sp)
ffffffffc0203e48:	e052                	sd	s4,0(sp)
ffffffffc0203e4a:	842e                	mv	s0,a1
    if (mm != NULL)
ffffffffc0203e4c:	c135                	beqz	a0,ffffffffc0203eb0 <user_mem_check+0x74>
    {
        if (!USER_ACCESS(addr, addr + len))
ffffffffc0203e4e:	002007b7          	lui	a5,0x200
ffffffffc0203e52:	04f5e663          	bltu	a1,a5,ffffffffc0203e9e <user_mem_check+0x62>
ffffffffc0203e56:	00c584b3          	add	s1,a1,a2
ffffffffc0203e5a:	0495f263          	bgeu	a1,s1,ffffffffc0203e9e <user_mem_check+0x62>
ffffffffc0203e5e:	4785                	li	a5,1
ffffffffc0203e60:	07fe                	slli	a5,a5,0x1f
ffffffffc0203e62:	0297ee63          	bltu	a5,s1,ffffffffc0203e9e <user_mem_check+0x62>
ffffffffc0203e66:	892a                	mv	s2,a0
ffffffffc0203e68:	89b6                	mv	s3,a3
            {
                return 0;
            }
            if (write && (vma->vm_flags & VM_STACK))
            {
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203e6a:	6a05                	lui	s4,0x1
ffffffffc0203e6c:	a821                	j	ffffffffc0203e84 <user_mem_check+0x48>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203e6e:	0027f693          	andi	a3,a5,2
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203e72:	9752                	add	a4,a4,s4
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc0203e74:	8ba1                	andi	a5,a5,8
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203e76:	c685                	beqz	a3,ffffffffc0203e9e <user_mem_check+0x62>
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc0203e78:	c399                	beqz	a5,ffffffffc0203e7e <user_mem_check+0x42>
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203e7a:	02e46263          	bltu	s0,a4,ffffffffc0203e9e <user_mem_check+0x62>
                { // check stack start & size
                    return 0;
                }
            }
            start = vma->vm_end;
ffffffffc0203e7e:	6900                	ld	s0,16(a0)
        while (start < end)
ffffffffc0203e80:	04947663          	bgeu	s0,s1,ffffffffc0203ecc <user_mem_check+0x90>
            if ((vma = find_vma(mm, start)) == NULL || start < vma->vm_start)
ffffffffc0203e84:	85a2                	mv	a1,s0
ffffffffc0203e86:	854a                	mv	a0,s2
ffffffffc0203e88:	96fff0ef          	jal	ra,ffffffffc02037f6 <find_vma>
ffffffffc0203e8c:	c909                	beqz	a0,ffffffffc0203e9e <user_mem_check+0x62>
ffffffffc0203e8e:	6518                	ld	a4,8(a0)
ffffffffc0203e90:	00e46763          	bltu	s0,a4,ffffffffc0203e9e <user_mem_check+0x62>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203e94:	4d1c                	lw	a5,24(a0)
ffffffffc0203e96:	fc099ce3          	bnez	s3,ffffffffc0203e6e <user_mem_check+0x32>
ffffffffc0203e9a:	8b85                	andi	a5,a5,1
ffffffffc0203e9c:	f3ed                	bnez	a5,ffffffffc0203e7e <user_mem_check+0x42>
            return 0;
ffffffffc0203e9e:	4501                	li	a0,0
        }
        return 1;
    }
    return KERN_ACCESS(addr, addr + len);
ffffffffc0203ea0:	70a2                	ld	ra,40(sp)
ffffffffc0203ea2:	7402                	ld	s0,32(sp)
ffffffffc0203ea4:	64e2                	ld	s1,24(sp)
ffffffffc0203ea6:	6942                	ld	s2,16(sp)
ffffffffc0203ea8:	69a2                	ld	s3,8(sp)
ffffffffc0203eaa:	6a02                	ld	s4,0(sp)
ffffffffc0203eac:	6145                	addi	sp,sp,48
ffffffffc0203eae:	8082                	ret
    return KERN_ACCESS(addr, addr + len);
ffffffffc0203eb0:	c02007b7          	lui	a5,0xc0200
ffffffffc0203eb4:	4501                	li	a0,0
ffffffffc0203eb6:	fef5e5e3          	bltu	a1,a5,ffffffffc0203ea0 <user_mem_check+0x64>
ffffffffc0203eba:	962e                	add	a2,a2,a1
ffffffffc0203ebc:	fec5f2e3          	bgeu	a1,a2,ffffffffc0203ea0 <user_mem_check+0x64>
ffffffffc0203ec0:	c8000537          	lui	a0,0xc8000
ffffffffc0203ec4:	0505                	addi	a0,a0,1
ffffffffc0203ec6:	00a63533          	sltu	a0,a2,a0
ffffffffc0203eca:	bfd9                	j	ffffffffc0203ea0 <user_mem_check+0x64>
        return 1;
ffffffffc0203ecc:	4505                	li	a0,1
ffffffffc0203ece:	bfc9                	j	ffffffffc0203ea0 <user_mem_check+0x64>

ffffffffc0203ed0 <cow_resolve>:
{
ffffffffc0203ed0:	715d                	addi	sp,sp,-80
ffffffffc0203ed2:	e486                	sd	ra,72(sp)
ffffffffc0203ed4:	e0a2                	sd	s0,64(sp)
ffffffffc0203ed6:	fc26                	sd	s1,56(sp)
ffffffffc0203ed8:	f84a                	sd	s2,48(sp)
ffffffffc0203eda:	f44e                	sd	s3,40(sp)
ffffffffc0203edc:	f052                	sd	s4,32(sp)
ffffffffc0203ede:	ec56                	sd	s5,24(sp)
ffffffffc0203ee0:	e85a                	sd	s6,16(sp)
ffffffffc0203ee2:	e45e                	sd	s7,8(sp)
ffffffffc0203ee4:	e062                	sd	s8,0(sp)
    if (mm == NULL || !user_mem_check(mm, addr, 1, 1))
ffffffffc0203ee6:	12050a63          	beqz	a0,ffffffffc020401a <cow_resolve+0x14a>
ffffffffc0203eea:	4685                	li	a3,1
ffffffffc0203eec:	4605                	li	a2,1
ffffffffc0203eee:	892a                	mv	s2,a0
ffffffffc0203ef0:	84ae                	mv	s1,a1
ffffffffc0203ef2:	f4bff0ef          	jal	ra,ffffffffc0203e3c <user_mem_check>
ffffffffc0203ef6:	12050263          	beqz	a0,ffffffffc020401a <cow_resolve+0x14a>
    uintptr_t va = ROUNDDOWN(addr, PGSIZE);
ffffffffc0203efa:	75fd                	lui	a1,0xfffff
    pte_t *pte = get_pte(mm->pgdir, va, 0);
ffffffffc0203efc:	01893503          	ld	a0,24(s2)
    uintptr_t va = ROUNDDOWN(addr, PGSIZE);
ffffffffc0203f00:	8ced                	and	s1,s1,a1
    pte_t *pte = get_pte(mm->pgdir, va, 0);
ffffffffc0203f02:	4601                	li	a2,0
ffffffffc0203f04:	85a6                	mv	a1,s1
ffffffffc0203f06:	878fe0ef          	jal	ra,ffffffffc0201f7e <get_pte>
ffffffffc0203f0a:	872a                	mv	a4,a0
    if (pte == NULL || (*pte & (required | PTE_W)) != required)
ffffffffc0203f0c:	10050763          	beqz	a0,ffffffffc020401a <cow_resolve+0x14a>
ffffffffc0203f10:	00053a03          	ld	s4,0(a0) # ffffffffc8000000 <end+0x7d35644>
ffffffffc0203f14:	11300793          	li	a5,275
ffffffffc0203f18:	117a7693          	andi	a3,s4,279
ffffffffc0203f1c:	0ef69f63          	bne	a3,a5,ffffffffc020401a <cow_resolve+0x14a>
    if (!(pte & PTE_V))
ffffffffc0203f20:	001a7793          	andi	a5,s4,1
ffffffffc0203f24:	0e078f63          	beqz	a5,ffffffffc0204022 <cow_resolve+0x152>
    if (PPN(pa) >= npage)
ffffffffc0203f28:	000c7b17          	auipc	s6,0xc7
ffffffffc0203f2c:	a58b0b13          	addi	s6,s6,-1448 # ffffffffc02ca980 <npage>
ffffffffc0203f30:	000b3683          	ld	a3,0(s6)
    return pa2page(PTE_ADDR(pte));
ffffffffc0203f34:	002a1793          	slli	a5,s4,0x2
ffffffffc0203f38:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0203f3a:	10d7f063          	bgeu	a5,a3,ffffffffc020403a <cow_resolve+0x16a>
    return &pages[PPN(pa) - nbase];
ffffffffc0203f3e:	000c7b97          	auipc	s7,0xc7
ffffffffc0203f42:	a4ab8b93          	addi	s7,s7,-1462 # ffffffffc02ca988 <pages>
ffffffffc0203f46:	000bb403          	ld	s0,0(s7)
ffffffffc0203f4a:	00004c17          	auipc	s8,0x4
ffffffffc0203f4e:	c66c3c03          	ld	s8,-922(s8) # ffffffffc0207bb0 <nbase>
ffffffffc0203f52:	418787b3          	sub	a5,a5,s8
ffffffffc0203f56:	079a                	slli	a5,a5,0x6
ffffffffc0203f58:	943e                	add	s0,s0,a5
    if (page_ref(old_page) == 1)
ffffffffc0203f5a:	400c                	lw	a1,0(s0)
    uint32_t perm = (*pte & PTE_USER) | PTE_W | PTE_A | PTE_D;
ffffffffc0203f5c:	01ba7693          	andi	a3,s4,27
    if (page_ref(old_page) == 1)
ffffffffc0203f60:	4605                	li	a2,1
    uint32_t perm = (*pte & PTE_USER) | PTE_W | PTE_A | PTE_D;
ffffffffc0203f62:	2a01                	sext.w	s4,s4
ffffffffc0203f64:	0c46e993          	ori	s3,a3,196
    if (page_ref(old_page) == 1)
ffffffffc0203f68:	08c58963          	beq	a1,a2,ffffffffc0203ffa <cow_resolve+0x12a>
    struct Page *new_page = alloc_page();
ffffffffc0203f6c:	4505                	li	a0,1
ffffffffc0203f6e:	f59fd0ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc0203f72:	8aaa                	mv	s5,a0
    if (new_page == NULL)
ffffffffc0203f74:	c54d                	beqz	a0,ffffffffc020401e <cow_resolve+0x14e>
    return page - pages + nbase;
ffffffffc0203f76:	000bb683          	ld	a3,0(s7)
    return KADDR(page2pa(page));
ffffffffc0203f7a:	567d                	li	a2,-1
ffffffffc0203f7c:	000b3803          	ld	a6,0(s6)
    return page - pages + nbase;
ffffffffc0203f80:	40d50733          	sub	a4,a0,a3
ffffffffc0203f84:	8719                	srai	a4,a4,0x6
ffffffffc0203f86:	9762                	add	a4,a4,s8
    return KADDR(page2pa(page));
ffffffffc0203f88:	8231                	srli	a2,a2,0xc
ffffffffc0203f8a:	00c777b3          	and	a5,a4,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0203f8e:	0732                	slli	a4,a4,0xc
    return KADDR(page2pa(page));
ffffffffc0203f90:	0d07f163          	bgeu	a5,a6,ffffffffc0204052 <cow_resolve+0x182>
    return page - pages + nbase;
ffffffffc0203f94:	40d406b3          	sub	a3,s0,a3
ffffffffc0203f98:	8699                	srai	a3,a3,0x6
ffffffffc0203f9a:	96e2                	add	a3,a3,s8
    return KADDR(page2pa(page));
ffffffffc0203f9c:	000c7597          	auipc	a1,0xc7
ffffffffc0203fa0:	9fc5b583          	ld	a1,-1540(a1) # ffffffffc02ca998 <va_pa_offset>
ffffffffc0203fa4:	8e75                	and	a2,a2,a3
ffffffffc0203fa6:	00b70533          	add	a0,a4,a1
    return page2ppn(page) << PGSHIFT;
ffffffffc0203faa:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0203fac:	0d067063          	bgeu	a2,a6,ffffffffc020406c <cow_resolve+0x19c>
    memcpy(page2kva(new_page), page2kva(old_page), PGSIZE);
ffffffffc0203fb0:	95b6                	add	a1,a1,a3
ffffffffc0203fb2:	6605                	lui	a2,0x1
ffffffffc0203fb4:	45b010ef          	jal	ra,ffffffffc0205c0e <memcpy>
    int ret = page_insert(mm->pgdir, new_page, va, perm);
ffffffffc0203fb8:	01893503          	ld	a0,24(s2)
ffffffffc0203fbc:	86ce                	mv	a3,s3
ffffffffc0203fbe:	8626                	mv	a2,s1
ffffffffc0203fc0:	85d6                	mv	a1,s5
ffffffffc0203fc2:	f08fe0ef          	jal	ra,ffffffffc02026ca <page_insert>
ffffffffc0203fc6:	842a                	mv	s0,a0
    if (ret != 0)
ffffffffc0203fc8:	e505                	bnez	a0,ffffffffc0203ff0 <cow_resolve+0x120>
    else if (perm & PTE_X)
ffffffffc0203fca:	008a7a13          	andi	s4,s4,8
ffffffffc0203fce:	000a0463          	beqz	s4,ffffffffc0203fd6 <cow_resolve+0x106>
        asm volatile(
ffffffffc0203fd2:	0000100f          	fence.i
}
ffffffffc0203fd6:	60a6                	ld	ra,72(sp)
ffffffffc0203fd8:	8522                	mv	a0,s0
ffffffffc0203fda:	6406                	ld	s0,64(sp)
ffffffffc0203fdc:	74e2                	ld	s1,56(sp)
ffffffffc0203fde:	7942                	ld	s2,48(sp)
ffffffffc0203fe0:	79a2                	ld	s3,40(sp)
ffffffffc0203fe2:	7a02                	ld	s4,32(sp)
ffffffffc0203fe4:	6ae2                	ld	s5,24(sp)
ffffffffc0203fe6:	6b42                	ld	s6,16(sp)
ffffffffc0203fe8:	6ba2                	ld	s7,8(sp)
ffffffffc0203fea:	6c02                	ld	s8,0(sp)
ffffffffc0203fec:	6161                	addi	sp,sp,80
ffffffffc0203fee:	8082                	ret
        free_page(new_page);
ffffffffc0203ff0:	4585                	li	a1,1
ffffffffc0203ff2:	8556                	mv	a0,s5
ffffffffc0203ff4:	f11fd0ef          	jal	ra,ffffffffc0201f04 <free_pages>
ffffffffc0203ff8:	bff9                	j	ffffffffc0203fd6 <cow_resolve+0x106>
    return page - pages + nbase;
ffffffffc0203ffa:	8799                	srai	a5,a5,0x6
ffffffffc0203ffc:	018786b3          	add	a3,a5,s8
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0204000:	06aa                	slli	a3,a3,0xa
        tlb_invalidate(mm->pgdir, va);
ffffffffc0204002:	01893503          	ld	a0,24(s2)
ffffffffc0204006:	0136e6b3          	or	a3,a3,s3
ffffffffc020400a:	0016e693          	ori	a3,a3,1
        *pte = pte_create(page2ppn(old_page), perm);
ffffffffc020400e:	e314                	sd	a3,0(a4)
        tlb_invalidate(mm->pgdir, va);
ffffffffc0204010:	85a6                	mv	a1,s1
ffffffffc0204012:	ec8ff0ef          	jal	ra,ffffffffc02036da <tlb_invalidate>
        return 0;
ffffffffc0204016:	4401                	li	s0,0
ffffffffc0204018:	bf7d                	j	ffffffffc0203fd6 <cow_resolve+0x106>
        return -E_FAULT;
ffffffffc020401a:	5469                	li	s0,-6
ffffffffc020401c:	bf6d                	j	ffffffffc0203fd6 <cow_resolve+0x106>
        return -E_NO_MEM;
ffffffffc020401e:	5471                	li	s0,-4
ffffffffc0204020:	bf5d                	j	ffffffffc0203fd6 <cow_resolve+0x106>
        panic("pte2page called with invalid pte");
ffffffffc0204022:	00003617          	auipc	a2,0x3
ffffffffc0204026:	b3660613          	addi	a2,a2,-1226 # ffffffffc0206b58 <default_pmm_manager+0x128>
ffffffffc020402a:	08000593          	li	a1,128
ffffffffc020402e:	00003517          	auipc	a0,0x3
ffffffffc0204032:	a6250513          	addi	a0,a0,-1438 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc0204036:	c18fc0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc020403a:	00003617          	auipc	a2,0x3
ffffffffc020403e:	a6660613          	addi	a2,a2,-1434 # ffffffffc0206aa0 <default_pmm_manager+0x70>
ffffffffc0204042:	06a00593          	li	a1,106
ffffffffc0204046:	00003517          	auipc	a0,0x3
ffffffffc020404a:	a4a50513          	addi	a0,a0,-1462 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc020404e:	c00fc0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc0204052:	86ba                	mv	a3,a4
ffffffffc0204054:	00003617          	auipc	a2,0x3
ffffffffc0204058:	a6c60613          	addi	a2,a2,-1428 # ffffffffc0206ac0 <default_pmm_manager+0x90>
ffffffffc020405c:	07200593          	li	a1,114
ffffffffc0204060:	00003517          	auipc	a0,0x3
ffffffffc0204064:	a3050513          	addi	a0,a0,-1488 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc0204068:	be6fc0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc020406c:	00003617          	auipc	a2,0x3
ffffffffc0204070:	a5460613          	addi	a2,a2,-1452 # ffffffffc0206ac0 <default_pmm_manager+0x90>
ffffffffc0204074:	07200593          	li	a1,114
ffffffffc0204078:	00003517          	auipc	a0,0x3
ffffffffc020407c:	a1850513          	addi	a0,a0,-1512 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc0204080:	bcefc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204084 <copy_to_user>:
{
ffffffffc0204084:	715d                	addi	sp,sp,-80
ffffffffc0204086:	f052                	sd	s4,32(sp)
ffffffffc0204088:	8a36                	mv	s4,a3
ffffffffc020408a:	e85a                	sd	s6,16(sp)
    if (!user_mem_check(mm, addr, len, 1))
ffffffffc020408c:	4685                	li	a3,1
{
ffffffffc020408e:	8b32                	mv	s6,a2
    if (!user_mem_check(mm, addr, len, 1))
ffffffffc0204090:	8652                	mv	a2,s4
{
ffffffffc0204092:	fc26                	sd	s1,56(sp)
ffffffffc0204094:	ec56                	sd	s5,24(sp)
ffffffffc0204096:	e486                	sd	ra,72(sp)
ffffffffc0204098:	e0a2                	sd	s0,64(sp)
ffffffffc020409a:	f84a                	sd	s2,48(sp)
ffffffffc020409c:	f44e                	sd	s3,40(sp)
ffffffffc020409e:	e45e                	sd	s7,8(sp)
ffffffffc02040a0:	84aa                	mv	s1,a0
ffffffffc02040a2:	8aae                	mv	s5,a1
    if (!user_mem_check(mm, addr, len, 1))
ffffffffc02040a4:	d99ff0ef          	jal	ra,ffffffffc0203e3c <user_mem_check>
ffffffffc02040a8:	c129                	beqz	a0,ffffffffc02040ea <copy_to_user+0x66>
    if (mm != NULL)
ffffffffc02040aa:	cca1                	beqz	s1,ffffffffc0204102 <copy_to_user+0x7e>
        for (uintptr_t va = ROUNDDOWN(addr, PGSIZE); va < addr + len; va += PGSIZE)
ffffffffc02040ac:	747d                	lui	s0,0xfffff
ffffffffc02040ae:	008af433          	and	s0,s5,s0
ffffffffc02040b2:	014a8933          	add	s2,s5,s4
ffffffffc02040b6:	05247663          	bgeu	s0,s2,ffffffffc0204102 <copy_to_user+0x7e>
            if (pte == NULL || (*pte & required) != required)
ffffffffc02040ba:	49c5                	li	s3,17
        for (uintptr_t va = ROUNDDOWN(addr, PGSIZE); va < addr + len; va += PGSIZE)
ffffffffc02040bc:	6b85                	lui	s7,0x1
ffffffffc02040be:	a021                	j	ffffffffc02040c6 <copy_to_user+0x42>
ffffffffc02040c0:	945e                	add	s0,s0,s7
ffffffffc02040c2:	05247063          	bgeu	s0,s2,ffffffffc0204102 <copy_to_user+0x7e>
            pte_t *pte = get_pte(mm->pgdir, va, 0);
ffffffffc02040c6:	6c88                	ld	a0,24(s1)
ffffffffc02040c8:	85a2                	mv	a1,s0
ffffffffc02040ca:	4601                	li	a2,0
ffffffffc02040cc:	eb3fd0ef          	jal	ra,ffffffffc0201f7e <get_pte>
            if (pte == NULL || (*pte & required) != required)
ffffffffc02040d0:	cd09                	beqz	a0,ffffffffc02040ea <copy_to_user+0x66>
ffffffffc02040d2:	611c                	ld	a5,0(a0)
ffffffffc02040d4:	0117f713          	andi	a4,a5,17
            if (!(*pte & PTE_W) && cow_resolve(mm, va) != 0)
ffffffffc02040d8:	8b91                	andi	a5,a5,4
            if (pte == NULL || (*pte & required) != required)
ffffffffc02040da:	01371863          	bne	a4,s3,ffffffffc02040ea <copy_to_user+0x66>
            if (!(*pte & PTE_W) && cow_resolve(mm, va) != 0)
ffffffffc02040de:	f3ed                	bnez	a5,ffffffffc02040c0 <copy_to_user+0x3c>
ffffffffc02040e0:	85a2                	mv	a1,s0
ffffffffc02040e2:	8526                	mv	a0,s1
ffffffffc02040e4:	dedff0ef          	jal	ra,ffffffffc0203ed0 <cow_resolve>
ffffffffc02040e8:	dd61                	beqz	a0,ffffffffc02040c0 <copy_to_user+0x3c>
        return 0;
ffffffffc02040ea:	4501                	li	a0,0
}
ffffffffc02040ec:	60a6                	ld	ra,72(sp)
ffffffffc02040ee:	6406                	ld	s0,64(sp)
ffffffffc02040f0:	74e2                	ld	s1,56(sp)
ffffffffc02040f2:	7942                	ld	s2,48(sp)
ffffffffc02040f4:	79a2                	ld	s3,40(sp)
ffffffffc02040f6:	7a02                	ld	s4,32(sp)
ffffffffc02040f8:	6ae2                	ld	s5,24(sp)
ffffffffc02040fa:	6b42                	ld	s6,16(sp)
ffffffffc02040fc:	6ba2                	ld	s7,8(sp)
ffffffffc02040fe:	6161                	addi	sp,sp,80
ffffffffc0204100:	8082                	ret
    memcpy(dst, src, len);
ffffffffc0204102:	8652                	mv	a2,s4
ffffffffc0204104:	85da                	mv	a1,s6
ffffffffc0204106:	8556                	mv	a0,s5
ffffffffc0204108:	307010ef          	jal	ra,ffffffffc0205c0e <memcpy>
    return 1;
ffffffffc020410c:	4505                	li	a0,1
ffffffffc020410e:	bff9                	j	ffffffffc02040ec <copy_to_user+0x68>

ffffffffc0204110 <kernel_thread_entry>:
.text
.globl kernel_thread_entry
kernel_thread_entry:        # void kernel_thread(void)
	move a0, s1
ffffffffc0204110:	8526                	mv	a0,s1
	jalr s0
ffffffffc0204112:	9402                	jalr	s0

	jal do_exit
ffffffffc0204114:	0d1000ef          	jal	ra,ffffffffc02049e4 <do_exit>

ffffffffc0204118 <alloc_proc>:
// LAB4 function2 2513328
//lab5 function2 2513328 update alloc_proc
// alloc_proc - allocate and initialize a process control block
static struct proc_struct*
alloc_proc(void)
{
ffffffffc0204118:	1141                	addi	sp,sp,-16
    struct proc_struct* proc = kmalloc(sizeof(struct proc_struct));
ffffffffc020411a:	10800513          	li	a0,264
{
ffffffffc020411e:	e022                	sd	s0,0(sp)
ffffffffc0204120:	e406                	sd	ra,8(sp)
    struct proc_struct* proc = kmalloc(sizeof(struct proc_struct));
ffffffffc0204122:	bc7fd0ef          	jal	ra,ffffffffc0201ce8 <kmalloc>
ffffffffc0204126:	842a                	mv	s0,a0
    if (proc != NULL)
ffffffffc0204128:	c525                	beqz	a0,ffffffffc0204190 <alloc_proc+0x78>
    {
        proc->state = PROC_UNINIT;
ffffffffc020412a:	57fd                	li	a5,-1
ffffffffc020412c:	1782                	slli	a5,a5,0x20
ffffffffc020412e:	e11c                	sd	a5,0(a0)
        proc->runs = 0;
        proc->kstack = 0;
        proc->need_resched = 0;
        proc->parent = NULL;
        proc->mm = NULL;
        memset(&(proc->context), 0, sizeof(struct context));
ffffffffc0204130:	07000613          	li	a2,112
ffffffffc0204134:	4581                	li	a1,0
        proc->runs = 0;
ffffffffc0204136:	00052423          	sw	zero,8(a0)
        proc->kstack = 0;
ffffffffc020413a:	00053823          	sd	zero,16(a0)
        proc->need_resched = 0;
ffffffffc020413e:	00053c23          	sd	zero,24(a0)
        proc->parent = NULL;
ffffffffc0204142:	02053023          	sd	zero,32(a0)
        proc->mm = NULL;
ffffffffc0204146:	02053423          	sd	zero,40(a0)
        memset(&(proc->context), 0, sizeof(struct context));
ffffffffc020414a:	03050513          	addi	a0,a0,48
ffffffffc020414e:	2af010ef          	jal	ra,ffffffffc0205bfc <memset>
        proc->tf = NULL;
        proc->pgdir = boot_pgdir_pa;
ffffffffc0204152:	000c7797          	auipc	a5,0xc7
ffffffffc0204156:	81e7b783          	ld	a5,-2018(a5) # ffffffffc02ca970 <boot_pgdir_pa>
ffffffffc020415a:	f45c                	sd	a5,168(s0)
        proc->tf = NULL;
ffffffffc020415c:	0a043023          	sd	zero,160(s0) # fffffffffffff0a0 <end+0x3fd346e4>
        proc->flags = 0;
ffffffffc0204160:	0a042823          	sw	zero,176(s0)
        proc->exit_code = 0;
ffffffffc0204164:	0e043423          	sd	zero,232(s0)
        proc->wait_state = 0;
        proc->cptr = proc->yptr = proc->optr = NULL;
ffffffffc0204168:	0e043823          	sd	zero,240(s0)
ffffffffc020416c:	0e043c23          	sd	zero,248(s0)
ffffffffc0204170:	10043023          	sd	zero,256(s0)
        memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204174:	4641                	li	a2,16
ffffffffc0204176:	4581                	li	a1,0
ffffffffc0204178:	0b440513          	addi	a0,s0,180
ffffffffc020417c:	281010ef          	jal	ra,ffffffffc0205bfc <memset>
        list_init(&(proc->list_link));
ffffffffc0204180:	0c840713          	addi	a4,s0,200
        list_init(&(proc->hash_link));
ffffffffc0204184:	0d840793          	addi	a5,s0,216
    elm->prev = elm->next = elm;
ffffffffc0204188:	e878                	sd	a4,208(s0)
ffffffffc020418a:	e478                	sd	a4,200(s0)
ffffffffc020418c:	f07c                	sd	a5,224(s0)
ffffffffc020418e:	ec7c                	sd	a5,216(s0)
    }
    return proc;
}
ffffffffc0204190:	60a2                	ld	ra,8(sp)
ffffffffc0204192:	8522                	mv	a0,s0
ffffffffc0204194:	6402                	ld	s0,0(sp)
ffffffffc0204196:	0141                	addi	sp,sp,16
ffffffffc0204198:	8082                	ret

ffffffffc020419a <forkret>:
// NOTE: the addr of forkret is setted in copy_thread function
//       after switch_to, the current proc will execute here.
static void
forkret(void)
{
    forkrets(current->tf);
ffffffffc020419a:	000c7797          	auipc	a5,0xc7
ffffffffc020419e:	8067b783          	ld	a5,-2042(a5) # ffffffffc02ca9a0 <current>
ffffffffc02041a2:	73c8                	ld	a0,160(a5)
{
ffffffffc02041a4:	1141                	addi	sp,sp,-16
ffffffffc02041a6:	e406                	sd	ra,8(sp)
    forkrets(current->tf);
ffffffffc02041a8:	dabfc0ef          	jal	ra,ffffffffc0200f52 <forkrets>

ffffffffc02041ac <exec_source_readable>:
// 除 VMA 权限外，还检查每个页确实可读，避开未映射的栈保护页。
static bool
exec_source_readable(struct mm_struct *mm, const void *src, size_t len)
{
    uintptr_t start = (uintptr_t)src;
    if (len == 0 || len > (uintptr_t)-1 - start || !user_mem_check(mm, start, len, 0))
ffffffffc02041ac:	c62d                	beqz	a2,ffffffffc0204216 <exec_source_readable+0x6a>
{
ffffffffc02041ae:	7179                	addi	sp,sp,-48
ffffffffc02041b0:	ec26                	sd	s1,24(sp)
ffffffffc02041b2:	e84a                	sd	s2,16(sp)
ffffffffc02041b4:	f406                	sd	ra,40(sp)
ffffffffc02041b6:	f022                	sd	s0,32(sp)
ffffffffc02041b8:	e44e                	sd	s3,8(sp)
ffffffffc02041ba:	e052                	sd	s4,0(sp)
    if (len == 0 || len > (uintptr_t)-1 - start || !user_mem_check(mm, start, len, 0))
ffffffffc02041bc:	fff5c793          	not	a5,a1
ffffffffc02041c0:	8932                	mv	s2,a2
ffffffffc02041c2:	84ae                	mv	s1,a1
ffffffffc02041c4:	00c7fb63          	bgeu	a5,a2,ffffffffc02041da <exec_source_readable+0x2e>
                return 0;
            }
        }
    }
    return 1;
}
ffffffffc02041c8:	70a2                	ld	ra,40(sp)
ffffffffc02041ca:	7402                	ld	s0,32(sp)
ffffffffc02041cc:	64e2                	ld	s1,24(sp)
ffffffffc02041ce:	6942                	ld	s2,16(sp)
ffffffffc02041d0:	69a2                	ld	s3,8(sp)
ffffffffc02041d2:	6a02                	ld	s4,0(sp)
        return 0;
ffffffffc02041d4:	4501                	li	a0,0
}
ffffffffc02041d6:	6145                	addi	sp,sp,48
ffffffffc02041d8:	8082                	ret
    if (len == 0 || len > (uintptr_t)-1 - start || !user_mem_check(mm, start, len, 0))
ffffffffc02041da:	4681                	li	a3,0
ffffffffc02041dc:	89aa                	mv	s3,a0
ffffffffc02041de:	c5fff0ef          	jal	ra,ffffffffc0203e3c <user_mem_check>
ffffffffc02041e2:	d17d                	beqz	a0,ffffffffc02041c8 <exec_source_readable+0x1c>
    if (mm != NULL)
ffffffffc02041e4:	02098b63          	beqz	s3,ffffffffc020421a <exec_source_readable+0x6e>
        for (uintptr_t va = ROUNDDOWN(start, PGSIZE); va < start + len; va += PGSIZE)
ffffffffc02041e8:	747d                	lui	s0,0xfffff
ffffffffc02041ea:	8c65                	and	s0,s0,s1
ffffffffc02041ec:	94ca                	add	s1,s1,s2
ffffffffc02041ee:	02947663          	bgeu	s0,s1,ffffffffc020421a <exec_source_readable+0x6e>
            if (pte == NULL || (*pte & required) != required)
ffffffffc02041f2:	4a4d                	li	s4,19
        for (uintptr_t va = ROUNDDOWN(start, PGSIZE); va < start + len; va += PGSIZE)
ffffffffc02041f4:	6905                	lui	s2,0x1
ffffffffc02041f6:	a039                	j	ffffffffc0204204 <exec_source_readable+0x58>
            if (pte == NULL || (*pte & required) != required)
ffffffffc02041f8:	611c                	ld	a5,0(a0)
ffffffffc02041fa:	8bcd                	andi	a5,a5,19
ffffffffc02041fc:	fd4796e3          	bne	a5,s4,ffffffffc02041c8 <exec_source_readable+0x1c>
        for (uintptr_t va = ROUNDDOWN(start, PGSIZE); va < start + len; va += PGSIZE)
ffffffffc0204200:	00947d63          	bgeu	s0,s1,ffffffffc020421a <exec_source_readable+0x6e>
            pte_t *pte = get_pte(mm->pgdir, va, 0);
ffffffffc0204204:	0189b503          	ld	a0,24(s3)
ffffffffc0204208:	85a2                	mv	a1,s0
ffffffffc020420a:	4601                	li	a2,0
ffffffffc020420c:	d73fd0ef          	jal	ra,ffffffffc0201f7e <get_pte>
        for (uintptr_t va = ROUNDDOWN(start, PGSIZE); va < start + len; va += PGSIZE)
ffffffffc0204210:	944a                	add	s0,s0,s2
            if (pte == NULL || (*pte & required) != required)
ffffffffc0204212:	f17d                	bnez	a0,ffffffffc02041f8 <exec_source_readable+0x4c>
ffffffffc0204214:	bf55                	j	ffffffffc02041c8 <exec_source_readable+0x1c>
        return 0;
ffffffffc0204216:	4501                	li	a0,0
}
ffffffffc0204218:	8082                	ret
ffffffffc020421a:	70a2                	ld	ra,40(sp)
ffffffffc020421c:	7402                	ld	s0,32(sp)
ffffffffc020421e:	64e2                	ld	s1,24(sp)
ffffffffc0204220:	6942                	ld	s2,16(sp)
ffffffffc0204222:	69a2                	ld	s3,8(sp)
ffffffffc0204224:	6a02                	ld	s4,0(sp)
    return 1;
ffffffffc0204226:	4505                	li	a0,1
}
ffffffffc0204228:	6145                	addi	sp,sp,48
ffffffffc020422a:	8082                	ret

ffffffffc020422c <put_pgdir>:
    return pa2page(PADDR(kva));
ffffffffc020422c:	6d14                	ld	a3,24(a0)
{
ffffffffc020422e:	1141                	addi	sp,sp,-16
ffffffffc0204230:	e406                	sd	ra,8(sp)
ffffffffc0204232:	c02007b7          	lui	a5,0xc0200
ffffffffc0204236:	02f6ee63          	bltu	a3,a5,ffffffffc0204272 <put_pgdir+0x46>
ffffffffc020423a:	000c6517          	auipc	a0,0xc6
ffffffffc020423e:	75e53503          	ld	a0,1886(a0) # ffffffffc02ca998 <va_pa_offset>
ffffffffc0204242:	8e89                	sub	a3,a3,a0
    if (PPN(pa) >= npage)
ffffffffc0204244:	82b1                	srli	a3,a3,0xc
ffffffffc0204246:	000c6797          	auipc	a5,0xc6
ffffffffc020424a:	73a7b783          	ld	a5,1850(a5) # ffffffffc02ca980 <npage>
ffffffffc020424e:	02f6fe63          	bgeu	a3,a5,ffffffffc020428a <put_pgdir+0x5e>
    return &pages[PPN(pa) - nbase];
ffffffffc0204252:	00004517          	auipc	a0,0x4
ffffffffc0204256:	95e53503          	ld	a0,-1698(a0) # ffffffffc0207bb0 <nbase>
}
ffffffffc020425a:	60a2                	ld	ra,8(sp)
ffffffffc020425c:	8e89                	sub	a3,a3,a0
ffffffffc020425e:	069a                	slli	a3,a3,0x6
    free_page(kva2page(mm->pgdir));
ffffffffc0204260:	000c6517          	auipc	a0,0xc6
ffffffffc0204264:	72853503          	ld	a0,1832(a0) # ffffffffc02ca988 <pages>
ffffffffc0204268:	4585                	li	a1,1
ffffffffc020426a:	9536                	add	a0,a0,a3
}
ffffffffc020426c:	0141                	addi	sp,sp,16
    free_page(kva2page(mm->pgdir));
ffffffffc020426e:	c97fd06f          	j	ffffffffc0201f04 <free_pages>
    return pa2page(PADDR(kva));
ffffffffc0204272:	00002617          	auipc	a2,0x2
ffffffffc0204276:	7f660613          	addi	a2,a2,2038 # ffffffffc0206a68 <default_pmm_manager+0x38>
ffffffffc020427a:	07800593          	li	a1,120
ffffffffc020427e:	00003517          	auipc	a0,0x3
ffffffffc0204282:	81250513          	addi	a0,a0,-2030 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc0204286:	9c8fc0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc020428a:	00003617          	auipc	a2,0x3
ffffffffc020428e:	81660613          	addi	a2,a2,-2026 # ffffffffc0206aa0 <default_pmm_manager+0x70>
ffffffffc0204292:	06a00593          	li	a1,106
ffffffffc0204296:	00002517          	auipc	a0,0x2
ffffffffc020429a:	7fa50513          	addi	a0,a0,2042 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc020429e:	9b0fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02042a2 <release_current_mm>:
{
ffffffffc02042a2:	1141                	addi	sp,sp,-16
    struct mm_struct *mm = current->mm;
ffffffffc02042a4:	000c6797          	auipc	a5,0xc6
ffffffffc02042a8:	6fc7b783          	ld	a5,1788(a5) # ffffffffc02ca9a0 <current>
{
ffffffffc02042ac:	e022                	sd	s0,0(sp)
    struct mm_struct *mm = current->mm;
ffffffffc02042ae:	7780                	ld	s0,40(a5)
{
ffffffffc02042b0:	e406                	sd	ra,8(sp)
    if (mm != NULL)
ffffffffc02042b2:	c415                	beqz	s0,ffffffffc02042de <release_current_mm+0x3c>
        current->pgdir = boot_pgdir_pa;
ffffffffc02042b4:	000c6697          	auipc	a3,0xc6
ffffffffc02042b8:	6bc6b683          	ld	a3,1724(a3) # ffffffffc02ca970 <boot_pgdir_pa>
        current->mm = NULL;
ffffffffc02042bc:	0207b423          	sd	zero,40(a5)
        current->pgdir = boot_pgdir_pa;
ffffffffc02042c0:	f7d4                	sd	a3,168(a5)
#define barrier() __asm__ __volatile__("fence" ::: "memory")

static inline void
lsatp(unsigned long pgdir)
{
  write_csr(satp, 0x8000000000000000 | (pgdir >> RISCV_PGSHIFT));
ffffffffc02042c2:	57fd                	li	a5,-1
ffffffffc02042c4:	00c6d713          	srli	a4,a3,0xc
ffffffffc02042c8:	17fe                	slli	a5,a5,0x3f
ffffffffc02042ca:	8fd9                	or	a5,a5,a4
ffffffffc02042cc:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma" ::: "memory");
ffffffffc02042d0:	12000073          	sfence.vma
}

static inline int
mm_count_dec(struct mm_struct *mm)
{
    mm->mm_count -= 1;
ffffffffc02042d4:	581c                	lw	a5,48(s0)
ffffffffc02042d6:	fff7871b          	addiw	a4,a5,-1
ffffffffc02042da:	d818                	sw	a4,48(s0)
        if (mm_count_dec(mm) == 0)
ffffffffc02042dc:	c709                	beqz	a4,ffffffffc02042e6 <release_current_mm+0x44>
}
ffffffffc02042de:	60a2                	ld	ra,8(sp)
ffffffffc02042e0:	6402                	ld	s0,0(sp)
ffffffffc02042e2:	0141                	addi	sp,sp,16
ffffffffc02042e4:	8082                	ret
            exit_mmap(mm);
ffffffffc02042e6:	8522                	mv	a0,s0
ffffffffc02042e8:	fbaff0ef          	jal	ra,ffffffffc0203aa2 <exit_mmap>
            put_pgdir(mm);
ffffffffc02042ec:	8522                	mv	a0,s0
ffffffffc02042ee:	f3fff0ef          	jal	ra,ffffffffc020422c <put_pgdir>
            mm_destroy(mm);
ffffffffc02042f2:	8522                	mv	a0,s0
}
ffffffffc02042f4:	6402                	ld	s0,0(sp)
ffffffffc02042f6:	60a2                	ld	ra,8(sp)
ffffffffc02042f8:	0141                	addi	sp,sp,16
            mm_destroy(mm);
ffffffffc02042fa:	e0cff06f          	j	ffffffffc0203906 <mm_destroy>

ffffffffc02042fe <do_fork>:
{
ffffffffc02042fe:	7119                	addi	sp,sp,-128
ffffffffc0204300:	f4a6                	sd	s1,104(sp)
    if (nr_process >= MAX_PROCESS)
ffffffffc0204302:	000c6497          	auipc	s1,0xc6
ffffffffc0204306:	6b648493          	addi	s1,s1,1718 # ffffffffc02ca9b8 <nr_process>
ffffffffc020430a:	4098                	lw	a4,0(s1)
{
ffffffffc020430c:	fc86                	sd	ra,120(sp)
ffffffffc020430e:	f8a2                	sd	s0,112(sp)
ffffffffc0204310:	f0ca                	sd	s2,96(sp)
ffffffffc0204312:	ecce                	sd	s3,88(sp)
ffffffffc0204314:	e8d2                	sd	s4,80(sp)
ffffffffc0204316:	e4d6                	sd	s5,72(sp)
ffffffffc0204318:	e0da                	sd	s6,64(sp)
ffffffffc020431a:	fc5e                	sd	s7,56(sp)
ffffffffc020431c:	f862                	sd	s8,48(sp)
ffffffffc020431e:	f466                	sd	s9,40(sp)
ffffffffc0204320:	f06a                	sd	s10,32(sp)
ffffffffc0204322:	ec6e                	sd	s11,24(sp)
    if (nr_process >= MAX_PROCESS)
ffffffffc0204324:	6785                	lui	a5,0x1
ffffffffc0204326:	30f75763          	bge	a4,a5,ffffffffc0204634 <do_fork+0x336>
ffffffffc020432a:	8a2a                	mv	s4,a0
ffffffffc020432c:	892e                	mv	s2,a1
ffffffffc020432e:	89b2                	mv	s3,a2
    struct proc_struct* proc = alloc_proc();
ffffffffc0204330:	de9ff0ef          	jal	ra,ffffffffc0204118 <alloc_proc>
ffffffffc0204334:	842a                	mv	s0,a0
    if (proc == NULL)
ffffffffc0204336:	30050563          	beqz	a0,ffffffffc0204640 <do_fork+0x342>
    proc->parent = current;
ffffffffc020433a:	000c6b97          	auipc	s7,0xc6
ffffffffc020433e:	666b8b93          	addi	s7,s7,1638 # ffffffffc02ca9a0 <current>
ffffffffc0204342:	000bb783          	ld	a5,0(s7)
    struct Page *page = alloc_pages(KSTACKPAGE);
ffffffffc0204346:	4509                	li	a0,2
    proc->parent = current;
ffffffffc0204348:	f01c                	sd	a5,32(s0)
    struct Page *page = alloc_pages(KSTACKPAGE);
ffffffffc020434a:	b7dfd0ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
    if (page != NULL)
ffffffffc020434e:	2e050163          	beqz	a0,ffffffffc0204630 <do_fork+0x332>
    return page - pages + nbase;
ffffffffc0204352:	000c6d17          	auipc	s10,0xc6
ffffffffc0204356:	636d0d13          	addi	s10,s10,1590 # ffffffffc02ca988 <pages>
ffffffffc020435a:	000d3683          	ld	a3,0(s10)
ffffffffc020435e:	00004a97          	auipc	s5,0x4
ffffffffc0204362:	852a8a93          	addi	s5,s5,-1966 # ffffffffc0207bb0 <nbase>
ffffffffc0204366:	000ab703          	ld	a4,0(s5)
ffffffffc020436a:	40d506b3          	sub	a3,a0,a3
    return KADDR(page2pa(page));
ffffffffc020436e:	000c6d97          	auipc	s11,0xc6
ffffffffc0204372:	612d8d93          	addi	s11,s11,1554 # ffffffffc02ca980 <npage>
    return page - pages + nbase;
ffffffffc0204376:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc0204378:	5b7d                	li	s6,-1
ffffffffc020437a:	000db783          	ld	a5,0(s11)
    return page - pages + nbase;
ffffffffc020437e:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc0204380:	00cb5b13          	srli	s6,s6,0xc
ffffffffc0204384:	0166f633          	and	a2,a3,s6
    return page2ppn(page) << PGSHIFT;
ffffffffc0204388:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020438a:	2cf67763          	bgeu	a2,a5,ffffffffc0204658 <do_fork+0x35a>
    struct mm_struct* old_mm = current->mm;
ffffffffc020438e:	000bb603          	ld	a2,0(s7)
ffffffffc0204392:	000c6c97          	auipc	s9,0xc6
ffffffffc0204396:	606c8c93          	addi	s9,s9,1542 # ffffffffc02ca998 <va_pa_offset>
ffffffffc020439a:	000cb783          	ld	a5,0(s9)
ffffffffc020439e:	02863b83          	ld	s7,40(a2)
ffffffffc02043a2:	96be                	add	a3,a3,a5
        proc->kstack = (uintptr_t)page2kva(page);
ffffffffc02043a4:	e814                	sd	a3,16(s0)
    if (old_mm == NULL)
ffffffffc02043a6:	020b8863          	beqz	s7,ffffffffc02043d6 <do_fork+0xd8>
    if (!(clone_flags & CLONE_VM))
ffffffffc02043aa:	100a7a13          	andi	s4,s4,256
ffffffffc02043ae:	1a0a0063          	beqz	s4,ffffffffc020454e <do_fork+0x250>
    mm->mm_count += 1;
ffffffffc02043b2:	030ba703          	lw	a4,48(s7)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc02043b6:	018bb783          	ld	a5,24(s7)
ffffffffc02043ba:	c02006b7          	lui	a3,0xc0200
ffffffffc02043be:	2705                	addiw	a4,a4,1
ffffffffc02043c0:	02eba823          	sw	a4,48(s7)
    proc->mm = mm;
ffffffffc02043c4:	03743423          	sd	s7,40(s0) # fffffffffffff028 <end+0x3fd3466c>
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc02043c8:	2cd7e063          	bltu	a5,a3,ffffffffc0204688 <do_fork+0x38a>
ffffffffc02043cc:	000cb703          	ld	a4,0(s9)
    proc->tf = (struct trapframe*)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc02043d0:	6814                	ld	a3,16(s0)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc02043d2:	8f99                	sub	a5,a5,a4
ffffffffc02043d4:	f45c                	sd	a5,168(s0)
    proc->tf = (struct trapframe*)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc02043d6:	6789                	lui	a5,0x2
ffffffffc02043d8:	ee078793          	addi	a5,a5,-288 # 1ee0 <_binary_obj___user_faultread_out_size-0x8420>
ffffffffc02043dc:	96be                	add	a3,a3,a5
    *(proc->tf) = *tf;
ffffffffc02043de:	864e                	mv	a2,s3
    proc->tf = (struct trapframe*)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc02043e0:	f054                	sd	a3,160(s0)
    *(proc->tf) = *tf;
ffffffffc02043e2:	87b6                	mv	a5,a3
ffffffffc02043e4:	12098893          	addi	a7,s3,288
ffffffffc02043e8:	00063803          	ld	a6,0(a2)
ffffffffc02043ec:	6608                	ld	a0,8(a2)
ffffffffc02043ee:	6a0c                	ld	a1,16(a2)
ffffffffc02043f0:	6e18                	ld	a4,24(a2)
ffffffffc02043f2:	0107b023          	sd	a6,0(a5)
ffffffffc02043f6:	e788                	sd	a0,8(a5)
ffffffffc02043f8:	eb8c                	sd	a1,16(a5)
ffffffffc02043fa:	ef98                	sd	a4,24(a5)
ffffffffc02043fc:	02060613          	addi	a2,a2,32
ffffffffc0204400:	02078793          	addi	a5,a5,32
ffffffffc0204404:	ff1612e3          	bne	a2,a7,ffffffffc02043e8 <do_fork+0xea>
    proc->tf->gpr.a0 = 0;
ffffffffc0204408:	0406b823          	sd	zero,80(a3) # ffffffffc0200050 <kern_init+0x6>
    proc->tf->gpr.sp = (stack == 0) ? (uintptr_t)proc->tf : stack;
ffffffffc020440c:	12090f63          	beqz	s2,ffffffffc020454a <do_fork+0x24c>
ffffffffc0204410:	0126b823          	sd	s2,16(a3)
    proc->context.ra = (uintptr_t)forkret;
ffffffffc0204414:	00000797          	auipc	a5,0x0
ffffffffc0204418:	d8678793          	addi	a5,a5,-634 # ffffffffc020419a <forkret>
ffffffffc020441c:	f81c                	sd	a5,48(s0)
    proc->context.sp = (uintptr_t)proc->tf;
ffffffffc020441e:	fc14                	sd	a3,56(s0)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204420:	100027f3          	csrr	a5,sstatus
ffffffffc0204424:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204426:	4981                	li	s3,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204428:	20079063          	bnez	a5,ffffffffc0204628 <do_fork+0x32a>
    if (++last_pid >= MAX_PID)
ffffffffc020442c:	000c2517          	auipc	a0,0xc2
ffffffffc0204430:	0dc50513          	addi	a0,a0,220 # ffffffffc02c6508 <last_pid.2>
ffffffffc0204434:	411c                	lw	a5,0(a0)
ffffffffc0204436:	6709                	lui	a4,0x2
ffffffffc0204438:	00178b1b          	addiw	s6,a5,1
ffffffffc020443c:	01652023          	sw	s6,0(a0)
ffffffffc0204440:	0aeb5063          	bge	s6,a4,ffffffffc02044e0 <do_fork+0x1e2>
    if (last_pid >= next_safe)
ffffffffc0204444:	000c2897          	auipc	a7,0xc2
ffffffffc0204448:	0c888893          	addi	a7,a7,200 # ffffffffc02c650c <next_safe.1>
ffffffffc020444c:	0008a783          	lw	a5,0(a7)
ffffffffc0204450:	000c6917          	auipc	s2,0xc6
ffffffffc0204454:	4d890913          	addi	s2,s2,1240 # ffffffffc02ca928 <proc_list>
ffffffffc0204458:	08fb5b63          	bge	s6,a5,ffffffffc02044ee <do_fork+0x1f0>
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc020445c:	45a9                	li	a1,10
    proc->pid = pid;
ffffffffc020445e:	01642223          	sw	s6,4(s0)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc0204462:	000b051b          	sext.w	a0,s6
ffffffffc0204466:	2f0010ef          	jal	ra,ffffffffc0205756 <hash32>
ffffffffc020446a:	02051713          	slli	a4,a0,0x20
ffffffffc020446e:	01c75793          	srli	a5,a4,0x1c
ffffffffc0204472:	000c2517          	auipc	a0,0xc2
ffffffffc0204476:	4b650513          	addi	a0,a0,1206 # ffffffffc02c6928 <hash_list>
ffffffffc020447a:	97aa                	add	a5,a5,a0
    __list_add(elm, listelm, listelm->next);
ffffffffc020447c:	6788                	ld	a0,8(a5)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc020447e:	7010                	ld	a2,32(s0)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc0204480:	0d840713          	addi	a4,s0,216
    prev->next = next->prev = elm;
ffffffffc0204484:	e118                	sd	a4,0(a0)
    __list_add(elm, listelm, listelm->next);
ffffffffc0204486:	00893583          	ld	a1,8(s2)
    prev->next = next->prev = elm;
ffffffffc020448a:	e798                	sd	a4,8(a5)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc020448c:	7a74                	ld	a3,240(a2)
    list_add(&proc_list, &(proc->list_link));
ffffffffc020448e:	0c840713          	addi	a4,s0,200
    elm->next = next;
ffffffffc0204492:	f068                	sd	a0,224(s0)
    elm->prev = prev;
ffffffffc0204494:	ec7c                	sd	a5,216(s0)
    prev->next = next->prev = elm;
ffffffffc0204496:	e198                	sd	a4,0(a1)
ffffffffc0204498:	00e93423          	sd	a4,8(s2)
    elm->next = next;
ffffffffc020449c:	e86c                	sd	a1,208(s0)
    elm->prev = prev;
ffffffffc020449e:	0d243423          	sd	s2,200(s0)
    proc->yptr = NULL;
ffffffffc02044a2:	0e043c23          	sd	zero,248(s0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc02044a6:	10d43023          	sd	a3,256(s0)
ffffffffc02044aa:	c291                	beqz	a3,ffffffffc02044ae <do_fork+0x1b0>
        proc->optr->yptr = proc;
ffffffffc02044ac:	fee0                	sd	s0,248(a3)
    nr_process++;
ffffffffc02044ae:	409c                	lw	a5,0(s1)
    proc->parent->cptr = proc;
ffffffffc02044b0:	fa60                	sd	s0,240(a2)
    wakeup_proc(proc);
ffffffffc02044b2:	8522                	mv	a0,s0
    nr_process++;
ffffffffc02044b4:	2785                	addiw	a5,a5,1
ffffffffc02044b6:	c09c                	sw	a5,0(s1)
    wakeup_proc(proc);
ffffffffc02044b8:	00e010ef          	jal	ra,ffffffffc02054c6 <wakeup_proc>
    if (flag)
ffffffffc02044bc:	14099e63          	bnez	s3,ffffffffc0204618 <do_fork+0x31a>
}
ffffffffc02044c0:	70e6                	ld	ra,120(sp)
ffffffffc02044c2:	7446                	ld	s0,112(sp)
ffffffffc02044c4:	74a6                	ld	s1,104(sp)
ffffffffc02044c6:	7906                	ld	s2,96(sp)
ffffffffc02044c8:	69e6                	ld	s3,88(sp)
ffffffffc02044ca:	6a46                	ld	s4,80(sp)
ffffffffc02044cc:	6aa6                	ld	s5,72(sp)
ffffffffc02044ce:	7be2                	ld	s7,56(sp)
ffffffffc02044d0:	7c42                	ld	s8,48(sp)
ffffffffc02044d2:	7ca2                	ld	s9,40(sp)
ffffffffc02044d4:	7d02                	ld	s10,32(sp)
ffffffffc02044d6:	6de2                	ld	s11,24(sp)
ffffffffc02044d8:	855a                	mv	a0,s6
ffffffffc02044da:	6b06                	ld	s6,64(sp)
ffffffffc02044dc:	6109                	addi	sp,sp,128
ffffffffc02044de:	8082                	ret
        last_pid = 1;
ffffffffc02044e0:	4785                	li	a5,1
ffffffffc02044e2:	c11c                	sw	a5,0(a0)
        goto inside;
ffffffffc02044e4:	4b05                	li	s6,1
ffffffffc02044e6:	000c2897          	auipc	a7,0xc2
ffffffffc02044ea:	02688893          	addi	a7,a7,38 # ffffffffc02c650c <next_safe.1>
    return listelm->next;
ffffffffc02044ee:	000c6917          	auipc	s2,0xc6
ffffffffc02044f2:	43a90913          	addi	s2,s2,1082 # ffffffffc02ca928 <proc_list>
ffffffffc02044f6:	00893303          	ld	t1,8(s2)
        next_safe = MAX_PID;
ffffffffc02044fa:	6789                	lui	a5,0x2
ffffffffc02044fc:	00f8a023          	sw	a5,0(a7)
ffffffffc0204500:	86da                	mv	a3,s6
ffffffffc0204502:	4581                	li	a1,0
        while ((le = list_next(le)) != list)
ffffffffc0204504:	6e09                	lui	t3,0x2
ffffffffc0204506:	13230963          	beq	t1,s2,ffffffffc0204638 <do_fork+0x33a>
ffffffffc020450a:	882e                	mv	a6,a1
ffffffffc020450c:	879a                	mv	a5,t1
ffffffffc020450e:	6609                	lui	a2,0x2
ffffffffc0204510:	a811                	j	ffffffffc0204524 <do_fork+0x226>
            else if (proc->pid > last_pid && next_safe > proc->pid)
ffffffffc0204512:	00e6d663          	bge	a3,a4,ffffffffc020451e <do_fork+0x220>
ffffffffc0204516:	00c75463          	bge	a4,a2,ffffffffc020451e <do_fork+0x220>
ffffffffc020451a:	863a                	mv	a2,a4
ffffffffc020451c:	4805                	li	a6,1
ffffffffc020451e:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc0204520:	01278d63          	beq	a5,s2,ffffffffc020453a <do_fork+0x23c>
            if (proc->pid == last_pid)
ffffffffc0204524:	f3c7a703          	lw	a4,-196(a5) # 1f3c <_binary_obj___user_faultread_out_size-0x83c4>
ffffffffc0204528:	fed715e3          	bne	a4,a3,ffffffffc0204512 <do_fork+0x214>
                if (++last_pid >= next_safe)
ffffffffc020452c:	2685                	addiw	a3,a3,1
ffffffffc020452e:	0ec6d863          	bge	a3,a2,ffffffffc020461e <do_fork+0x320>
ffffffffc0204532:	679c                	ld	a5,8(a5)
ffffffffc0204534:	4585                	li	a1,1
        while ((le = list_next(le)) != list)
ffffffffc0204536:	ff2797e3          	bne	a5,s2,ffffffffc0204524 <do_fork+0x226>
ffffffffc020453a:	c199                	beqz	a1,ffffffffc0204540 <do_fork+0x242>
ffffffffc020453c:	c114                	sw	a3,0(a0)
ffffffffc020453e:	8b36                	mv	s6,a3
ffffffffc0204540:	f0080ee3          	beqz	a6,ffffffffc020445c <do_fork+0x15e>
ffffffffc0204544:	00c8a023          	sw	a2,0(a7)
ffffffffc0204548:	bf11                	j	ffffffffc020445c <do_fork+0x15e>
    proc->tf->gpr.sp = (stack == 0) ? (uintptr_t)proc->tf : stack;
ffffffffc020454a:	8936                	mv	s2,a3
ffffffffc020454c:	b5d1                	j	ffffffffc0204410 <do_fork+0x112>
ffffffffc020454e:	e43a                	sd	a4,8(sp)
        mm = mm_create();
ffffffffc0204550:	a76ff0ef          	jal	ra,ffffffffc02037c6 <mm_create>
ffffffffc0204554:	8c2a                	mv	s8,a0
        if (mm == NULL)
ffffffffc0204556:	0e050f63          	beqz	a0,ffffffffc0204654 <do_fork+0x356>
    if ((page = alloc_page()) == NULL)
ffffffffc020455a:	4505                	li	a0,1
ffffffffc020455c:	96bfd0ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc0204560:	0e050563          	beqz	a0,ffffffffc020464a <do_fork+0x34c>
    return page - pages + nbase;
ffffffffc0204564:	000d3683          	ld	a3,0(s10)
ffffffffc0204568:	6722                	ld	a4,8(sp)
    return KADDR(page2pa(page));
ffffffffc020456a:	000db783          	ld	a5,0(s11)
    return page - pages + nbase;
ffffffffc020456e:	40d506b3          	sub	a3,a0,a3
ffffffffc0204572:	8699                	srai	a3,a3,0x6
ffffffffc0204574:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc0204576:	0166fb33          	and	s6,a3,s6
    return page2ppn(page) << PGSHIFT;
ffffffffc020457a:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020457c:	0cfb7e63          	bgeu	s6,a5,ffffffffc0204658 <do_fork+0x35a>
ffffffffc0204580:	000cbb03          	ld	s6,0(s9)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc0204584:	6605                	lui	a2,0x1
ffffffffc0204586:	000c6597          	auipc	a1,0xc6
ffffffffc020458a:	3f25b583          	ld	a1,1010(a1) # ffffffffc02ca978 <boot_pgdir_va>
ffffffffc020458e:	9b36                	add	s6,s6,a3
ffffffffc0204590:	855a                	mv	a0,s6
ffffffffc0204592:	67c010ef          	jal	ra,ffffffffc0205c0e <memcpy>
static inline void
lock_mm(struct mm_struct *mm)
{
    if (mm != NULL)
    {
        lock(&(mm->mm_lock));
ffffffffc0204596:	038b8a13          	addi	s4,s7,56
    mm->pgdir = pgdir;
ffffffffc020459a:	016c3c23          	sd	s6,24(s8)
 * test_and_set_bit - Atomically set a bit and return its old value
 * @nr:     the bit to set
 * @addr:   the address to count from
 * */
static inline bool test_and_set_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc020459e:	4785                	li	a5,1
ffffffffc02045a0:	40fa37af          	amoor.d	a5,a5,(s4)
}

static inline void
lock(lock_t *lock)
{
    while (!try_lock(lock))
ffffffffc02045a4:	8b85                	andi	a5,a5,1
ffffffffc02045a6:	4b05                	li	s6,1
ffffffffc02045a8:	c799                	beqz	a5,ffffffffc02045b6 <do_fork+0x2b8>
    {
        schedule();
ffffffffc02045aa:	79d000ef          	jal	ra,ffffffffc0205546 <schedule>
ffffffffc02045ae:	416a37af          	amoor.d	a5,s6,(s4)
    while (!try_lock(lock))
ffffffffc02045b2:	8b85                	andi	a5,a5,1
ffffffffc02045b4:	fbfd                	bnez	a5,ffffffffc02045aa <do_fork+0x2ac>
        ret = dup_mmap(mm, old_mm);
ffffffffc02045b6:	85de                	mv	a1,s7
ffffffffc02045b8:	8562                	mv	a0,s8
ffffffffc02045ba:	c4eff0ef          	jal	ra,ffffffffc0203a08 <dup_mmap>
ffffffffc02045be:	8b2a                	mv	s6,a0
 * test_and_clear_bit - Atomically clear a bit and return its old value
 * @nr:     the bit to clear
 * @addr:   the address to count from
 * */
static inline bool test_and_clear_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc02045c0:	57f9                	li	a5,-2
ffffffffc02045c2:	60fa37af          	amoand.d	a5,a5,(s4)
ffffffffc02045c6:	8b85                	andi	a5,a5,1
}

static inline void
unlock(lock_t *lock)
{
    if (!test_and_clear_bit(0, lock))
ffffffffc02045c8:	c7c5                	beqz	a5,ffffffffc0204670 <do_fork+0x372>
        if (ret != 0)
ffffffffc02045ca:	8be2                	mv	s7,s8
ffffffffc02045cc:	de0503e3          	beqz	a0,ffffffffc02043b2 <do_fork+0xb4>
            exit_mmap(mm);
ffffffffc02045d0:	8562                	mv	a0,s8
ffffffffc02045d2:	cd0ff0ef          	jal	ra,ffffffffc0203aa2 <exit_mmap>
            put_pgdir(mm);
ffffffffc02045d6:	8562                	mv	a0,s8
ffffffffc02045d8:	c55ff0ef          	jal	ra,ffffffffc020422c <put_pgdir>
            mm_destroy(mm);
ffffffffc02045dc:	8562                	mv	a0,s8
ffffffffc02045de:	b28ff0ef          	jal	ra,ffffffffc0203906 <mm_destroy>
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc02045e2:	6814                	ld	a3,16(s0)
    return pa2page(PADDR(kva));
ffffffffc02045e4:	c02007b7          	lui	a5,0xc0200
ffffffffc02045e8:	0cf6e963          	bltu	a3,a5,ffffffffc02046ba <do_fork+0x3bc>
ffffffffc02045ec:	000cb703          	ld	a4,0(s9)
    if (PPN(pa) >= npage)
ffffffffc02045f0:	000db783          	ld	a5,0(s11)
    return pa2page(PADDR(kva));
ffffffffc02045f4:	8e99                	sub	a3,a3,a4
    if (PPN(pa) >= npage)
ffffffffc02045f6:	82b1                	srli	a3,a3,0xc
ffffffffc02045f8:	0af6f563          	bgeu	a3,a5,ffffffffc02046a2 <do_fork+0x3a4>
    return &pages[PPN(pa) - nbase];
ffffffffc02045fc:	000ab783          	ld	a5,0(s5)
ffffffffc0204600:	000d3503          	ld	a0,0(s10)
ffffffffc0204604:	4589                	li	a1,2
ffffffffc0204606:	8e9d                	sub	a3,a3,a5
ffffffffc0204608:	069a                	slli	a3,a3,0x6
ffffffffc020460a:	9536                	add	a0,a0,a3
ffffffffc020460c:	8f9fd0ef          	jal	ra,ffffffffc0201f04 <free_pages>
    kfree(proc);
ffffffffc0204610:	8522                	mv	a0,s0
ffffffffc0204612:	f86fd0ef          	jal	ra,ffffffffc0201d98 <kfree>
    return ret;
ffffffffc0204616:	b56d                	j	ffffffffc02044c0 <do_fork+0x1c2>
        intr_enable();
ffffffffc0204618:	b56fc0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020461c:	b555                	j	ffffffffc02044c0 <do_fork+0x1c2>
                    if (last_pid >= MAX_PID)
ffffffffc020461e:	01c6c363          	blt	a3,t3,ffffffffc0204624 <do_fork+0x326>
                        last_pid = 1;
ffffffffc0204622:	4685                	li	a3,1
                    goto repeat;
ffffffffc0204624:	4585                	li	a1,1
ffffffffc0204626:	b5c5                	j	ffffffffc0204506 <do_fork+0x208>
        intr_disable();
ffffffffc0204628:	b4cfc0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc020462c:	4985                	li	s3,1
ffffffffc020462e:	bbfd                	j	ffffffffc020442c <do_fork+0x12e>
    return -E_NO_MEM;
ffffffffc0204630:	5b71                	li	s6,-4
ffffffffc0204632:	bff9                	j	ffffffffc0204610 <do_fork+0x312>
        return -E_NO_FREE_PROC;
ffffffffc0204634:	5b6d                	li	s6,-5
ffffffffc0204636:	b569                	j	ffffffffc02044c0 <do_fork+0x1c2>
ffffffffc0204638:	c591                	beqz	a1,ffffffffc0204644 <do_fork+0x346>
ffffffffc020463a:	c114                	sw	a3,0(a0)
    return last_pid;
ffffffffc020463c:	8b36                	mv	s6,a3
ffffffffc020463e:	bd39                	j	ffffffffc020445c <do_fork+0x15e>
        return -E_NO_MEM;
ffffffffc0204640:	5b71                	li	s6,-4
ffffffffc0204642:	bdbd                	j	ffffffffc02044c0 <do_fork+0x1c2>
    return last_pid;
ffffffffc0204644:	00052b03          	lw	s6,0(a0)
ffffffffc0204648:	bd11                	j	ffffffffc020445c <do_fork+0x15e>
            mm_destroy(mm);
ffffffffc020464a:	8562                	mv	a0,s8
ffffffffc020464c:	abaff0ef          	jal	ra,ffffffffc0203906 <mm_destroy>
ffffffffc0204650:	5b71                	li	s6,-4
ffffffffc0204652:	bf41                	j	ffffffffc02045e2 <do_fork+0x2e4>
            return -E_NO_MEM;
ffffffffc0204654:	5b71                	li	s6,-4
ffffffffc0204656:	b771                	j	ffffffffc02045e2 <do_fork+0x2e4>
    return KADDR(page2pa(page));
ffffffffc0204658:	00002617          	auipc	a2,0x2
ffffffffc020465c:	46860613          	addi	a2,a2,1128 # ffffffffc0206ac0 <default_pmm_manager+0x90>
ffffffffc0204660:	07200593          	li	a1,114
ffffffffc0204664:	00002517          	auipc	a0,0x2
ffffffffc0204668:	42c50513          	addi	a0,a0,1068 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc020466c:	de3fb0ef          	jal	ra,ffffffffc020044e <__panic>
    {
        panic("Unlock failed.\n");
ffffffffc0204670:	00003617          	auipc	a2,0x3
ffffffffc0204674:	df060613          	addi	a2,a2,-528 # ffffffffc0207460 <default_pmm_manager+0xa30>
ffffffffc0204678:	03f00593          	li	a1,63
ffffffffc020467c:	00003517          	auipc	a0,0x3
ffffffffc0204680:	df450513          	addi	a0,a0,-524 # ffffffffc0207470 <default_pmm_manager+0xa40>
ffffffffc0204684:	dcbfb0ef          	jal	ra,ffffffffc020044e <__panic>
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204688:	86be                	mv	a3,a5
ffffffffc020468a:	00002617          	auipc	a2,0x2
ffffffffc020468e:	3de60613          	addi	a2,a2,990 # ffffffffc0206a68 <default_pmm_manager+0x38>
ffffffffc0204692:	20d00593          	li	a1,525
ffffffffc0204696:	00003517          	auipc	a0,0x3
ffffffffc020469a:	df250513          	addi	a0,a0,-526 # ffffffffc0207488 <default_pmm_manager+0xa58>
ffffffffc020469e:	db1fb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc02046a2:	00002617          	auipc	a2,0x2
ffffffffc02046a6:	3fe60613          	addi	a2,a2,1022 # ffffffffc0206aa0 <default_pmm_manager+0x70>
ffffffffc02046aa:	06a00593          	li	a1,106
ffffffffc02046ae:	00002517          	auipc	a0,0x2
ffffffffc02046b2:	3e250513          	addi	a0,a0,994 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc02046b6:	d99fb0ef          	jal	ra,ffffffffc020044e <__panic>
    return pa2page(PADDR(kva));
ffffffffc02046ba:	00002617          	auipc	a2,0x2
ffffffffc02046be:	3ae60613          	addi	a2,a2,942 # ffffffffc0206a68 <default_pmm_manager+0x38>
ffffffffc02046c2:	07800593          	li	a1,120
ffffffffc02046c6:	00002517          	auipc	a0,0x2
ffffffffc02046ca:	3ca50513          	addi	a0,a0,970 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc02046ce:	d81fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02046d2 <kernel_thread>:
{
ffffffffc02046d2:	7129                	addi	sp,sp,-320
ffffffffc02046d4:	fa22                	sd	s0,304(sp)
ffffffffc02046d6:	f626                	sd	s1,296(sp)
ffffffffc02046d8:	f24a                	sd	s2,288(sp)
ffffffffc02046da:	84ae                	mv	s1,a1
ffffffffc02046dc:	892a                	mv	s2,a0
ffffffffc02046de:	8432                	mv	s0,a2
    memset(&tf, 0, sizeof(struct trapframe));
ffffffffc02046e0:	4581                	li	a1,0
ffffffffc02046e2:	12000613          	li	a2,288
ffffffffc02046e6:	850a                	mv	a0,sp
{
ffffffffc02046e8:	fe06                	sd	ra,312(sp)
    memset(&tf, 0, sizeof(struct trapframe));
ffffffffc02046ea:	512010ef          	jal	ra,ffffffffc0205bfc <memset>
    tf.gpr.s0 = (uintptr_t)fn;
ffffffffc02046ee:	e0ca                	sd	s2,64(sp)
    tf.gpr.s1 = (uintptr_t)arg;
ffffffffc02046f0:	e4a6                	sd	s1,72(sp)
    tf.status = (read_csr(sstatus) | SSTATUS_SPP | SSTATUS_SPIE) & ~SSTATUS_SIE;
ffffffffc02046f2:	100027f3          	csrr	a5,sstatus
ffffffffc02046f6:	edd7f793          	andi	a5,a5,-291
ffffffffc02046fa:	1207e793          	ori	a5,a5,288
ffffffffc02046fe:	e23e                	sd	a5,256(sp)
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc0204700:	860a                	mv	a2,sp
ffffffffc0204702:	10046513          	ori	a0,s0,256
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc0204706:	00000797          	auipc	a5,0x0
ffffffffc020470a:	a0a78793          	addi	a5,a5,-1526 # ffffffffc0204110 <kernel_thread_entry>
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc020470e:	4581                	li	a1,0
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc0204710:	e63e                	sd	a5,264(sp)
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc0204712:	bedff0ef          	jal	ra,ffffffffc02042fe <do_fork>
}
ffffffffc0204716:	70f2                	ld	ra,312(sp)
ffffffffc0204718:	7452                	ld	s0,304(sp)
ffffffffc020471a:	74b2                	ld	s1,296(sp)
ffffffffc020471c:	7912                	ld	s2,288(sp)
ffffffffc020471e:	6131                	addi	sp,sp,320
ffffffffc0204720:	8082                	ret

ffffffffc0204722 <proc_init>:
{
ffffffffc0204722:	1101                	addi	sp,sp,-32
ffffffffc0204724:	e426                	sd	s1,8(sp)
    elm->prev = elm->next = elm;
ffffffffc0204726:	000c6797          	auipc	a5,0xc6
ffffffffc020472a:	20278793          	addi	a5,a5,514 # ffffffffc02ca928 <proc_list>
ffffffffc020472e:	ec06                	sd	ra,24(sp)
ffffffffc0204730:	e822                	sd	s0,16(sp)
ffffffffc0204732:	e04a                	sd	s2,0(sp)
ffffffffc0204734:	000c2497          	auipc	s1,0xc2
ffffffffc0204738:	1f448493          	addi	s1,s1,500 # ffffffffc02c6928 <hash_list>
ffffffffc020473c:	e79c                	sd	a5,8(a5)
ffffffffc020473e:	e39c                	sd	a5,0(a5)
    for (i = 0; i < HASH_LIST_SIZE; i++)
ffffffffc0204740:	000c6717          	auipc	a4,0xc6
ffffffffc0204744:	1e870713          	addi	a4,a4,488 # ffffffffc02ca928 <proc_list>
ffffffffc0204748:	87a6                	mv	a5,s1
ffffffffc020474a:	e79c                	sd	a5,8(a5)
ffffffffc020474c:	e39c                	sd	a5,0(a5)
ffffffffc020474e:	07c1                	addi	a5,a5,16
ffffffffc0204750:	fef71de3          	bne	a4,a5,ffffffffc020474a <proc_init+0x28>
    if ((idleproc = alloc_proc()) == NULL)
ffffffffc0204754:	9c5ff0ef          	jal	ra,ffffffffc0204118 <alloc_proc>
ffffffffc0204758:	000c6917          	auipc	s2,0xc6
ffffffffc020475c:	25090913          	addi	s2,s2,592 # ffffffffc02ca9a8 <idleproc>
ffffffffc0204760:	00a93023          	sd	a0,0(s2)
ffffffffc0204764:	10050d63          	beqz	a0,ffffffffc020487e <proc_init+0x15c>
    idleproc->state = PROC_RUNNABLE;
ffffffffc0204768:	4789                	li	a5,2
ffffffffc020476a:	e11c                	sd	a5,0(a0)
    idleproc->kstack = (uintptr_t)bootstack;
ffffffffc020476c:	00004797          	auipc	a5,0x4
ffffffffc0204770:	89478793          	addi	a5,a5,-1900 # ffffffffc0208000 <bootstack>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204774:	0b450413          	addi	s0,a0,180
    idleproc->kstack = (uintptr_t)bootstack;
ffffffffc0204778:	e91c                	sd	a5,16(a0)
    idleproc->need_resched = 1;
ffffffffc020477a:	4785                	li	a5,1
ffffffffc020477c:	ed1c                	sd	a5,24(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc020477e:	4641                	li	a2,16
ffffffffc0204780:	4581                	li	a1,0
ffffffffc0204782:	8522                	mv	a0,s0
ffffffffc0204784:	478010ef          	jal	ra,ffffffffc0205bfc <memset>
    return memcpy(proc->name, name, strnlen(name, PROC_NAME_LEN));
ffffffffc0204788:	45bd                	li	a1,15
ffffffffc020478a:	00003517          	auipc	a0,0x3
ffffffffc020478e:	d2e50513          	addi	a0,a0,-722 # ffffffffc02074b8 <default_pmm_manager+0xa88>
ffffffffc0204792:	3e2010ef          	jal	ra,ffffffffc0205b74 <strnlen>
ffffffffc0204796:	862a                	mv	a2,a0
ffffffffc0204798:	00003597          	auipc	a1,0x3
ffffffffc020479c:	d2058593          	addi	a1,a1,-736 # ffffffffc02074b8 <default_pmm_manager+0xa88>
ffffffffc02047a0:	8522                	mv	a0,s0
ffffffffc02047a2:	46c010ef          	jal	ra,ffffffffc0205c0e <memcpy>
    nr_process++;
ffffffffc02047a6:	000c6717          	auipc	a4,0xc6
ffffffffc02047aa:	21270713          	addi	a4,a4,530 # ffffffffc02ca9b8 <nr_process>
ffffffffc02047ae:	431c                	lw	a5,0(a4)
    current = idleproc;
ffffffffc02047b0:	00093683          	ld	a3,0(s2)
    int pid = kernel_thread(init_main, NULL, 0);
ffffffffc02047b4:	4601                	li	a2,0
    nr_process++;
ffffffffc02047b6:	2785                	addiw	a5,a5,1
    int pid = kernel_thread(init_main, NULL, 0);
ffffffffc02047b8:	4581                	li	a1,0
ffffffffc02047ba:	00001517          	auipc	a0,0x1
ffffffffc02047be:	ab050513          	addi	a0,a0,-1360 # ffffffffc020526a <init_main>
    nr_process++;
ffffffffc02047c2:	c31c                	sw	a5,0(a4)
    current = idleproc;
ffffffffc02047c4:	000c6797          	auipc	a5,0xc6
ffffffffc02047c8:	1cd7be23          	sd	a3,476(a5) # ffffffffc02ca9a0 <current>
    int pid = kernel_thread(init_main, NULL, 0);
ffffffffc02047cc:	f07ff0ef          	jal	ra,ffffffffc02046d2 <kernel_thread>
ffffffffc02047d0:	842a                	mv	s0,a0
    if (pid <= 0)
ffffffffc02047d2:	08a05a63          	blez	a0,ffffffffc0204866 <proc_init+0x144>
    if (0 < pid && pid < MAX_PID)
ffffffffc02047d6:	6789                	lui	a5,0x2
ffffffffc02047d8:	fff5071b          	addiw	a4,a0,-1
ffffffffc02047dc:	17f9                	addi	a5,a5,-2
ffffffffc02047de:	2501                	sext.w	a0,a0
ffffffffc02047e0:	02e7e363          	bltu	a5,a4,ffffffffc0204806 <proc_init+0xe4>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc02047e4:	45a9                	li	a1,10
ffffffffc02047e6:	771000ef          	jal	ra,ffffffffc0205756 <hash32>
ffffffffc02047ea:	02051793          	slli	a5,a0,0x20
ffffffffc02047ee:	01c7d693          	srli	a3,a5,0x1c
ffffffffc02047f2:	96a6                	add	a3,a3,s1
ffffffffc02047f4:	87b6                	mv	a5,a3
        while ((le = list_next(le)) != list)
ffffffffc02047f6:	a029                	j	ffffffffc0204800 <proc_init+0xde>
            if (proc->pid == pid)
ffffffffc02047f8:	f2c7a703          	lw	a4,-212(a5) # 1f2c <_binary_obj___user_faultread_out_size-0x83d4>
ffffffffc02047fc:	06870263          	beq	a4,s0,ffffffffc0204860 <proc_init+0x13e>
    return listelm->next;
ffffffffc0204800:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc0204802:	fef69be3          	bne	a3,a5,ffffffffc02047f8 <proc_init+0xd6>
    return NULL;
ffffffffc0204806:	4781                	li	a5,0
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204808:	0b478493          	addi	s1,a5,180
ffffffffc020480c:	4641                	li	a2,16
ffffffffc020480e:	4581                	li	a1,0
    initproc = find_proc(pid);
ffffffffc0204810:	000c6417          	auipc	s0,0xc6
ffffffffc0204814:	1a040413          	addi	s0,s0,416 # ffffffffc02ca9b0 <initproc>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204818:	8526                	mv	a0,s1
    initproc = find_proc(pid);
ffffffffc020481a:	e01c                	sd	a5,0(s0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc020481c:	3e0010ef          	jal	ra,ffffffffc0205bfc <memset>
    return memcpy(proc->name, name, strnlen(name, PROC_NAME_LEN));
ffffffffc0204820:	45bd                	li	a1,15
ffffffffc0204822:	00003517          	auipc	a0,0x3
ffffffffc0204826:	cbe50513          	addi	a0,a0,-834 # ffffffffc02074e0 <default_pmm_manager+0xab0>
ffffffffc020482a:	34a010ef          	jal	ra,ffffffffc0205b74 <strnlen>
ffffffffc020482e:	862a                	mv	a2,a0
ffffffffc0204830:	00003597          	auipc	a1,0x3
ffffffffc0204834:	cb058593          	addi	a1,a1,-848 # ffffffffc02074e0 <default_pmm_manager+0xab0>
ffffffffc0204838:	8526                	mv	a0,s1
ffffffffc020483a:	3d4010ef          	jal	ra,ffffffffc0205c0e <memcpy>
    assert(idleproc != NULL && idleproc->pid == 0);
ffffffffc020483e:	00093783          	ld	a5,0(s2)
ffffffffc0204842:	cbb5                	beqz	a5,ffffffffc02048b6 <proc_init+0x194>
ffffffffc0204844:	43dc                	lw	a5,4(a5)
ffffffffc0204846:	eba5                	bnez	a5,ffffffffc02048b6 <proc_init+0x194>
    assert(initproc != NULL && initproc->pid == 1);
ffffffffc0204848:	601c                	ld	a5,0(s0)
ffffffffc020484a:	c7b1                	beqz	a5,ffffffffc0204896 <proc_init+0x174>
ffffffffc020484c:	43d8                	lw	a4,4(a5)
ffffffffc020484e:	4785                	li	a5,1
ffffffffc0204850:	04f71363          	bne	a4,a5,ffffffffc0204896 <proc_init+0x174>
}
ffffffffc0204854:	60e2                	ld	ra,24(sp)
ffffffffc0204856:	6442                	ld	s0,16(sp)
ffffffffc0204858:	64a2                	ld	s1,8(sp)
ffffffffc020485a:	6902                	ld	s2,0(sp)
ffffffffc020485c:	6105                	addi	sp,sp,32
ffffffffc020485e:	8082                	ret
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc0204860:	f2878793          	addi	a5,a5,-216
ffffffffc0204864:	b755                	j	ffffffffc0204808 <proc_init+0xe6>
        panic("create init_main failed.\n");
ffffffffc0204866:	00003617          	auipc	a2,0x3
ffffffffc020486a:	c5a60613          	addi	a2,a2,-934 # ffffffffc02074c0 <default_pmm_manager+0xa90>
ffffffffc020486e:	0f200593          	li	a1,242
ffffffffc0204872:	00003517          	auipc	a0,0x3
ffffffffc0204876:	c1650513          	addi	a0,a0,-1002 # ffffffffc0207488 <default_pmm_manager+0xa58>
ffffffffc020487a:	bd5fb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("cannot alloc idleproc.\n");
ffffffffc020487e:	00003617          	auipc	a2,0x3
ffffffffc0204882:	c2260613          	addi	a2,a2,-990 # ffffffffc02074a0 <default_pmm_manager+0xa70>
ffffffffc0204886:	0e400593          	li	a1,228
ffffffffc020488a:	00003517          	auipc	a0,0x3
ffffffffc020488e:	bfe50513          	addi	a0,a0,-1026 # ffffffffc0207488 <default_pmm_manager+0xa58>
ffffffffc0204892:	bbdfb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(initproc != NULL && initproc->pid == 1);
ffffffffc0204896:	00003697          	auipc	a3,0x3
ffffffffc020489a:	c7a68693          	addi	a3,a3,-902 # ffffffffc0207510 <default_pmm_manager+0xae0>
ffffffffc020489e:	00002617          	auipc	a2,0x2
ffffffffc02048a2:	de260613          	addi	a2,a2,-542 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02048a6:	0f900593          	li	a1,249
ffffffffc02048aa:	00003517          	auipc	a0,0x3
ffffffffc02048ae:	bde50513          	addi	a0,a0,-1058 # ffffffffc0207488 <default_pmm_manager+0xa58>
ffffffffc02048b2:	b9dfb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(idleproc != NULL && idleproc->pid == 0);
ffffffffc02048b6:	00003697          	auipc	a3,0x3
ffffffffc02048ba:	c3268693          	addi	a3,a3,-974 # ffffffffc02074e8 <default_pmm_manager+0xab8>
ffffffffc02048be:	00002617          	auipc	a2,0x2
ffffffffc02048c2:	dc260613          	addi	a2,a2,-574 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02048c6:	0f800593          	li	a1,248
ffffffffc02048ca:	00003517          	auipc	a0,0x3
ffffffffc02048ce:	bbe50513          	addi	a0,a0,-1090 # ffffffffc0207488 <default_pmm_manager+0xa58>
ffffffffc02048d2:	b7dfb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02048d6 <cpu_idle>:
{
ffffffffc02048d6:	1141                	addi	sp,sp,-16
ffffffffc02048d8:	e022                	sd	s0,0(sp)
ffffffffc02048da:	e406                	sd	ra,8(sp)
ffffffffc02048dc:	000c6417          	auipc	s0,0xc6
ffffffffc02048e0:	0c440413          	addi	s0,s0,196 # ffffffffc02ca9a0 <current>
        if (current->need_resched)
ffffffffc02048e4:	6018                	ld	a4,0(s0)
ffffffffc02048e6:	6f1c                	ld	a5,24(a4)
ffffffffc02048e8:	dffd                	beqz	a5,ffffffffc02048e6 <cpu_idle+0x10>
            schedule();
ffffffffc02048ea:	45d000ef          	jal	ra,ffffffffc0205546 <schedule>
ffffffffc02048ee:	bfdd                	j	ffffffffc02048e4 <cpu_idle+0xe>

ffffffffc02048f0 <proc_run>:
{
ffffffffc02048f0:	7179                	addi	sp,sp,-48
ffffffffc02048f2:	f026                	sd	s1,32(sp)
    if (proc == current)
ffffffffc02048f4:	000c6497          	auipc	s1,0xc6
ffffffffc02048f8:	0ac48493          	addi	s1,s1,172 # ffffffffc02ca9a0 <current>
ffffffffc02048fc:	6094                	ld	a3,0(s1)
{
ffffffffc02048fe:	f406                	sd	ra,40(sp)
ffffffffc0204900:	ec4a                	sd	s2,24(sp)
    if (proc == current)
ffffffffc0204902:	02a68963          	beq	a3,a0,ffffffffc0204934 <proc_run+0x44>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204906:	100027f3          	csrr	a5,sstatus
ffffffffc020490a:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc020490c:	4901                	li	s2,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020490e:	ef95                	bnez	a5,ffffffffc020494a <proc_run+0x5a>
                     | (proc->pgdir >> RISCV_PGSHIFT);
ffffffffc0204910:	755c                	ld	a5,168(a0)
    uintptr_t satp = ((uintptr_t)SATP_MODE_SV39 << 60)
ffffffffc0204912:	577d                	li	a4,-1
ffffffffc0204914:	177e                	slli	a4,a4,0x3f
                     | (proc->pgdir >> RISCV_PGSHIFT);
ffffffffc0204916:	83b1                	srli	a5,a5,0xc
    current = proc;
ffffffffc0204918:	e088                	sd	a0,0(s1)
    uintptr_t satp = ((uintptr_t)SATP_MODE_SV39 << 60)
ffffffffc020491a:	8fd9                	or	a5,a5,a4
    write_csr(satp, satp);
ffffffffc020491c:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma" ::: "memory");
ffffffffc0204920:	12000073          	sfence.vma
    switch_to(&prev->context, &proc->context);
ffffffffc0204924:	03050593          	addi	a1,a0,48
ffffffffc0204928:	03068513          	addi	a0,a3,48
ffffffffc020492c:	331000ef          	jal	ra,ffffffffc020545c <switch_to>
    if (flag)
ffffffffc0204930:	00091763          	bnez	s2,ffffffffc020493e <proc_run+0x4e>
}
ffffffffc0204934:	70a2                	ld	ra,40(sp)
ffffffffc0204936:	7482                	ld	s1,32(sp)
ffffffffc0204938:	6962                	ld	s2,24(sp)
ffffffffc020493a:	6145                	addi	sp,sp,48
ffffffffc020493c:	8082                	ret
ffffffffc020493e:	70a2                	ld	ra,40(sp)
ffffffffc0204940:	7482                	ld	s1,32(sp)
ffffffffc0204942:	6962                	ld	s2,24(sp)
ffffffffc0204944:	6145                	addi	sp,sp,48
        intr_enable();
ffffffffc0204946:	828fc06f          	j	ffffffffc020096e <intr_enable>
ffffffffc020494a:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc020494c:	828fc0ef          	jal	ra,ffffffffc0200974 <intr_disable>
    struct proc_struct *prev = current;
ffffffffc0204950:	6094                	ld	a3,0(s1)
        return 1;
ffffffffc0204952:	6522                	ld	a0,8(sp)
ffffffffc0204954:	4905                	li	s2,1
ffffffffc0204956:	bf6d                	j	ffffffffc0204910 <proc_run+0x20>

ffffffffc0204958 <set_proc_name>:
{
ffffffffc0204958:	1101                	addi	sp,sp,-32
ffffffffc020495a:	e822                	sd	s0,16(sp)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc020495c:	0b450413          	addi	s0,a0,180
{
ffffffffc0204960:	e426                	sd	s1,8(sp)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204962:	4641                	li	a2,16
{
ffffffffc0204964:	84ae                	mv	s1,a1
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204966:	8522                	mv	a0,s0
ffffffffc0204968:	4581                	li	a1,0
{
ffffffffc020496a:	ec06                	sd	ra,24(sp)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc020496c:	290010ef          	jal	ra,ffffffffc0205bfc <memset>
    return memcpy(proc->name, name, strnlen(name, PROC_NAME_LEN));
ffffffffc0204970:	45bd                	li	a1,15
ffffffffc0204972:	8526                	mv	a0,s1
ffffffffc0204974:	200010ef          	jal	ra,ffffffffc0205b74 <strnlen>
ffffffffc0204978:	862a                	mv	a2,a0
ffffffffc020497a:	8522                	mv	a0,s0
}
ffffffffc020497c:	6442                	ld	s0,16(sp)
ffffffffc020497e:	60e2                	ld	ra,24(sp)
    return memcpy(proc->name, name, strnlen(name, PROC_NAME_LEN));
ffffffffc0204980:	85a6                	mv	a1,s1
}
ffffffffc0204982:	64a2                	ld	s1,8(sp)
ffffffffc0204984:	6105                	addi	sp,sp,32
    return memcpy(proc->name, name, strnlen(name, PROC_NAME_LEN));
ffffffffc0204986:	2880106f          	j	ffffffffc0205c0e <memcpy>

ffffffffc020498a <find_proc>:
    if (0 < pid && pid < MAX_PID)
ffffffffc020498a:	6789                	lui	a5,0x2
ffffffffc020498c:	fff5071b          	addiw	a4,a0,-1
ffffffffc0204990:	17f9                	addi	a5,a5,-2
ffffffffc0204992:	04e7e163          	bltu	a5,a4,ffffffffc02049d4 <find_proc+0x4a>
{
ffffffffc0204996:	1141                	addi	sp,sp,-16
ffffffffc0204998:	e022                	sd	s0,0(sp)
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc020499a:	45a9                	li	a1,10
ffffffffc020499c:	842a                	mv	s0,a0
ffffffffc020499e:	2501                	sext.w	a0,a0
{
ffffffffc02049a0:	e406                	sd	ra,8(sp)
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc02049a2:	5b5000ef          	jal	ra,ffffffffc0205756 <hash32>
ffffffffc02049a6:	02051793          	slli	a5,a0,0x20
ffffffffc02049aa:	01c7d513          	srli	a0,a5,0x1c
ffffffffc02049ae:	000c2797          	auipc	a5,0xc2
ffffffffc02049b2:	f7a78793          	addi	a5,a5,-134 # ffffffffc02c6928 <hash_list>
ffffffffc02049b6:	953e                	add	a0,a0,a5
ffffffffc02049b8:	87aa                	mv	a5,a0
        while ((le = list_next(le)) != list)
ffffffffc02049ba:	a029                	j	ffffffffc02049c4 <find_proc+0x3a>
            if (proc->pid == pid)
ffffffffc02049bc:	f2c7a703          	lw	a4,-212(a5)
ffffffffc02049c0:	00870c63          	beq	a4,s0,ffffffffc02049d8 <find_proc+0x4e>
ffffffffc02049c4:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc02049c6:	fef51be3          	bne	a0,a5,ffffffffc02049bc <find_proc+0x32>
}
ffffffffc02049ca:	60a2                	ld	ra,8(sp)
ffffffffc02049cc:	6402                	ld	s0,0(sp)
    return NULL;
ffffffffc02049ce:	4501                	li	a0,0
}
ffffffffc02049d0:	0141                	addi	sp,sp,16
ffffffffc02049d2:	8082                	ret
    return NULL;
ffffffffc02049d4:	4501                	li	a0,0
}
ffffffffc02049d6:	8082                	ret
ffffffffc02049d8:	60a2                	ld	ra,8(sp)
ffffffffc02049da:	6402                	ld	s0,0(sp)
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc02049dc:	f2878513          	addi	a0,a5,-216
}
ffffffffc02049e0:	0141                	addi	sp,sp,16
ffffffffc02049e2:	8082                	ret

ffffffffc02049e4 <do_exit>:
//lab5 function4 2510720
// 模块二需要子进程退出和唤醒父进程，复用这些已声明的系统调用后端。
// lab5 function4: 退出当前进程
int
do_exit(int error_code)
{
ffffffffc02049e4:	7179                	addi	sp,sp,-48
ffffffffc02049e6:	f022                	sd	s0,32(sp)
    if (current == idleproc || current == initproc)
ffffffffc02049e8:	000c6417          	auipc	s0,0xc6
ffffffffc02049ec:	fb840413          	addi	s0,s0,-72 # ffffffffc02ca9a0 <current>
ffffffffc02049f0:	601c                	ld	a5,0(s0)
{
ffffffffc02049f2:	f406                	sd	ra,40(sp)
ffffffffc02049f4:	ec26                	sd	s1,24(sp)
ffffffffc02049f6:	e84a                	sd	s2,16(sp)
ffffffffc02049f8:	e44e                	sd	s3,8(sp)
    if (current == idleproc || current == initproc)
ffffffffc02049fa:	000c6717          	auipc	a4,0xc6
ffffffffc02049fe:	fae73703          	ld	a4,-82(a4) # ffffffffc02ca9a8 <idleproc>
ffffffffc0204a02:	06e78d63          	beq	a5,a4,ffffffffc0204a7c <do_exit+0x98>
ffffffffc0204a06:	000c6497          	auipc	s1,0xc6
ffffffffc0204a0a:	faa48493          	addi	s1,s1,-86 # ffffffffc02ca9b0 <initproc>
ffffffffc0204a0e:	6098                	ld	a4,0(s1)
ffffffffc0204a10:	06e78663          	beq	a5,a4,ffffffffc0204a7c <do_exit+0x98>
    {
        panic("cannot exit idle or init process");
    }

    // 切回内核页表，解除当前进程对用户地址空间的引用。
    release_current_mm();
ffffffffc0204a14:	892a                	mv	s2,a0
ffffffffc0204a16:	88dff0ef          	jal	ra,ffffffffc02042a2 <release_current_mm>

    intr_disable();
ffffffffc0204a1a:	f5bfb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
    current->exit_code = error_code;
ffffffffc0204a1e:	601c                	ld	a5,0(s0)
    current->state = PROC_ZOMBIE;
ffffffffc0204a20:	470d                	li	a4,3

    struct proc_struct *parent = current->parent;
ffffffffc0204a22:	7388                	ld	a0,32(a5)
    current->state = PROC_ZOMBIE;
ffffffffc0204a24:	c398                	sw	a4,0(a5)
    current->exit_code = error_code;
ffffffffc0204a26:	0f27a423          	sw	s2,232(a5)
    if (parent->wait_state == WT_CHILD)
ffffffffc0204a2a:	0ec52703          	lw	a4,236(a0)
ffffffffc0204a2e:	800007b7          	lui	a5,0x80000
ffffffffc0204a32:	0785                	addi	a5,a5,1
ffffffffc0204a34:	06f70e63          	beq	a4,a5,ffffffffc0204ab0 <do_exit+0xcc>
    {
        wakeup_proc(parent);
    }

    // 将退出进程的子进程转交给 initproc。
    while (current->cptr != NULL)
ffffffffc0204a38:	6018                	ld	a4,0(s0)
ffffffffc0204a3a:	7b7c                	ld	a5,240(a4)
ffffffffc0204a3c:	cfa1                	beqz	a5,ffffffffc0204a94 <do_exit+0xb0>
        {
            child->optr->yptr = child;
        }
        initproc->cptr = child;

        if (child->state == PROC_ZOMBIE && initproc->wait_state == WT_CHILD)
ffffffffc0204a3e:	800009b7          	lui	s3,0x80000
ffffffffc0204a42:	490d                	li	s2,3
ffffffffc0204a44:	0985                	addi	s3,s3,1
ffffffffc0204a46:	a021                	j	ffffffffc0204a4e <do_exit+0x6a>
    while (current->cptr != NULL)
ffffffffc0204a48:	6018                	ld	a4,0(s0)
ffffffffc0204a4a:	7b7c                	ld	a5,240(a4)
ffffffffc0204a4c:	c7a1                	beqz	a5,ffffffffc0204a94 <do_exit+0xb0>
        current->cptr = child->optr;
ffffffffc0204a4e:	1007b683          	ld	a3,256(a5) # ffffffff80000100 <_binary_obj___user_cowreadonly_out_size+0xffffffff7fff2a18>
        child->parent = initproc;
ffffffffc0204a52:	6088                	ld	a0,0(s1)
        current->cptr = child->optr;
ffffffffc0204a54:	fb74                	sd	a3,240(a4)
        child->optr = initproc->cptr;
ffffffffc0204a56:	7978                	ld	a4,240(a0)
        child->parent = initproc;
ffffffffc0204a58:	f388                	sd	a0,32(a5)
        child->yptr = NULL;
ffffffffc0204a5a:	0e07bc23          	sd	zero,248(a5)
        child->optr = initproc->cptr;
ffffffffc0204a5e:	10e7b023          	sd	a4,256(a5)
        if (child->optr != NULL)
ffffffffc0204a62:	c311                	beqz	a4,ffffffffc0204a66 <do_exit+0x82>
            child->optr->yptr = child;
ffffffffc0204a64:	ff7c                	sd	a5,248(a4)
        if (child->state == PROC_ZOMBIE && initproc->wait_state == WT_CHILD)
ffffffffc0204a66:	4398                	lw	a4,0(a5)
        initproc->cptr = child;
ffffffffc0204a68:	f97c                	sd	a5,240(a0)
        if (child->state == PROC_ZOMBIE && initproc->wait_state == WT_CHILD)
ffffffffc0204a6a:	fd271fe3          	bne	a4,s2,ffffffffc0204a48 <do_exit+0x64>
ffffffffc0204a6e:	0ec52783          	lw	a5,236(a0)
ffffffffc0204a72:	fd379be3          	bne	a5,s3,ffffffffc0204a48 <do_exit+0x64>
        {
            wakeup_proc(initproc);
ffffffffc0204a76:	251000ef          	jal	ra,ffffffffc02054c6 <wakeup_proc>
ffffffffc0204a7a:	b7f9                	j	ffffffffc0204a48 <do_exit+0x64>
        panic("cannot exit idle or init process");
ffffffffc0204a7c:	00003617          	auipc	a2,0x3
ffffffffc0204a80:	abc60613          	addi	a2,a2,-1348 # ffffffffc0207538 <default_pmm_manager+0xb08>
ffffffffc0204a84:	37500593          	li	a1,885
ffffffffc0204a88:	00003517          	auipc	a0,0x3
ffffffffc0204a8c:	a0050513          	addi	a0,a0,-1536 # ffffffffc0207488 <default_pmm_manager+0xa58>
ffffffffc0204a90:	9bffb0ef          	jal	ra,ffffffffc020044e <__panic>
        }
    }

    // 内核栈和进程控制块由父进程在 do_wait() 中释放。
    schedule();
ffffffffc0204a94:	2b3000ef          	jal	ra,ffffffffc0205546 <schedule>
    panic("zombie process resumed");
ffffffffc0204a98:	00003617          	auipc	a2,0x3
ffffffffc0204a9c:	ac860613          	addi	a2,a2,-1336 # ffffffffc0207560 <default_pmm_manager+0xb30>
ffffffffc0204aa0:	39d00593          	li	a1,925
ffffffffc0204aa4:	00003517          	auipc	a0,0x3
ffffffffc0204aa8:	9e450513          	addi	a0,a0,-1564 # ffffffffc0207488 <default_pmm_manager+0xa58>
ffffffffc0204aac:	9a3fb0ef          	jal	ra,ffffffffc020044e <__panic>
        wakeup_proc(parent);
ffffffffc0204ab0:	217000ef          	jal	ra,ffffffffc02054c6 <wakeup_proc>
ffffffffc0204ab4:	b751                	j	ffffffffc0204a38 <do_exit+0x54>

ffffffffc0204ab6 <do_execve>:
    struct mm_struct *old_mm = current->mm;
ffffffffc0204ab6:	000c6797          	auipc	a5,0xc6
ffffffffc0204aba:	eea78793          	addi	a5,a5,-278 # ffffffffc02ca9a0 <current>
ffffffffc0204abe:	6398                	ld	a4,0(a5)
{
ffffffffc0204ac0:	7129                	addi	sp,sp,-320
ffffffffc0204ac2:	fa22                	sd	s0,304(sp)
ffffffffc0204ac4:	f626                	sd	s1,296(sp)
ffffffffc0204ac6:	f24a                	sd	s2,288(sp)
ffffffffc0204ac8:	ee4e                	sd	s3,280(sp)
ffffffffc0204aca:	ea52                	sd	s4,272(sp)
ffffffffc0204acc:	fe06                	sd	ra,312(sp)
ffffffffc0204ace:	e656                	sd	s5,264(sp)
ffffffffc0204ad0:	e25a                	sd	s6,256(sp)
ffffffffc0204ad2:	fdde                	sd	s7,248(sp)
ffffffffc0204ad4:	f9e2                	sd	s8,240(sp)
ffffffffc0204ad6:	f5e6                	sd	s9,232(sp)
ffffffffc0204ad8:	f1ea                	sd	s10,224(sp)
ffffffffc0204ada:	edee                	sd	s11,216(sp)
ffffffffc0204adc:	47bd                	li	a5,15
    struct mm_struct *old_mm = current->mm;
ffffffffc0204ade:	02873983          	ld	s3,40(a4)
{
ffffffffc0204ae2:	892a                	mv	s2,a0
ffffffffc0204ae4:	84b2                	mv	s1,a2
ffffffffc0204ae6:	8a36                	mv	s4,a3
ffffffffc0204ae8:	443d                	li	s0,15
ffffffffc0204aea:	00b7e363          	bltu	a5,a1,ffffffffc0204af0 <do_execve+0x3a>
ffffffffc0204aee:	842e                	mv	s0,a1
    if (!exec_source_readable(old_mm, name, len) ||
ffffffffc0204af0:	8622                	mv	a2,s0
ffffffffc0204af2:	85ca                	mv	a1,s2
ffffffffc0204af4:	854e                	mv	a0,s3
ffffffffc0204af6:	eb6ff0ef          	jal	ra,ffffffffc02041ac <exec_source_readable>
ffffffffc0204afa:	3c050e63          	beqz	a0,ffffffffc0204ed6 <do_execve+0x420>
        !exec_source_readable(old_mm, binary, size))
ffffffffc0204afe:	8652                	mv	a2,s4
ffffffffc0204b00:	85a6                	mv	a1,s1
ffffffffc0204b02:	854e                	mv	a0,s3
ffffffffc0204b04:	ea8ff0ef          	jal	ra,ffffffffc02041ac <exec_source_readable>
    if (!exec_source_readable(old_mm, name, len) ||
ffffffffc0204b08:	3c050763          	beqz	a0,ffffffffc0204ed6 <do_execve+0x420>
    memcpy(local_name, name, len);
ffffffffc0204b0c:	8622                	mv	a2,s0
ffffffffc0204b0e:	85ca                	mv	a1,s2
ffffffffc0204b10:	00a8                	addi	a0,sp,72
ffffffffc0204b12:	0fc010ef          	jal	ra,ffffffffc0205c0e <memcpy>
    local_name[len] = '\0';
ffffffffc0204b16:	099c                	addi	a5,sp,208
ffffffffc0204b18:	943e                	add	s0,s0,a5
ffffffffc0204b1a:	f6040c23          	sb	zero,-136(s0)
    if (old_mm != NULL)
ffffffffc0204b1e:	24098563          	beqz	s3,ffffffffc0204d68 <do_execve+0x2b2>
        image_pages = ROUNDUP(size, PGSIZE) / PGSIZE;
ffffffffc0204b22:	6785                	lui	a5,0x1
ffffffffc0204b24:	17fd                	addi	a5,a5,-1
ffffffffc0204b26:	97d2                	add	a5,a5,s4
ffffffffc0204b28:	83b1                	srli	a5,a5,0xc
        image = alloc_pages(image_pages);
ffffffffc0204b2a:	853e                	mv	a0,a5
        image_pages = ROUNDUP(size, PGSIZE) / PGSIZE;
ffffffffc0204b2c:	e43e                	sd	a5,8(sp)
        image = alloc_pages(image_pages);
ffffffffc0204b2e:	b98fd0ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc0204b32:	89aa                	mv	s3,a0
        if (image == NULL)
ffffffffc0204b34:	3c050f63          	beqz	a0,ffffffffc0204f12 <do_execve+0x45c>
    return page - pages + nbase;
ffffffffc0204b38:	000c6b97          	auipc	s7,0xc6
ffffffffc0204b3c:	e50b8b93          	addi	s7,s7,-432 # ffffffffc02ca988 <pages>
ffffffffc0204b40:	000bb503          	ld	a0,0(s7)
    return KADDR(page2pa(page));
ffffffffc0204b44:	000c6b17          	auipc	s6,0xc6
ffffffffc0204b48:	e3cb0b13          	addi	s6,s6,-452 # ffffffffc02ca980 <npage>
    return page - pages + nbase;
ffffffffc0204b4c:	00003a97          	auipc	s5,0x3
ffffffffc0204b50:	064aba83          	ld	s5,100(s5) # ffffffffc0207bb0 <nbase>
ffffffffc0204b54:	40a98533          	sub	a0,s3,a0
ffffffffc0204b58:	8519                	srai	a0,a0,0x6
    return KADDR(page2pa(page));
ffffffffc0204b5a:	547d                	li	s0,-1
ffffffffc0204b5c:	000b3783          	ld	a5,0(s6)
    return page - pages + nbase;
ffffffffc0204b60:	9556                	add	a0,a0,s5
    return KADDR(page2pa(page));
ffffffffc0204b62:	8031                	srli	s0,s0,0xc
ffffffffc0204b64:	00857733          	and	a4,a0,s0
    return page2ppn(page) << PGSHIFT;
ffffffffc0204b68:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0204b6a:	44f77363          	bgeu	a4,a5,ffffffffc0204fb0 <do_execve+0x4fa>
ffffffffc0204b6e:	000c6917          	auipc	s2,0xc6
ffffffffc0204b72:	e2a90913          	addi	s2,s2,-470 # ffffffffc02ca998 <va_pa_offset>
ffffffffc0204b76:	00093783          	ld	a5,0(s2)
        memcpy(page2kva(image), binary, size);
ffffffffc0204b7a:	8652                	mv	a2,s4
ffffffffc0204b7c:	85a6                	mv	a1,s1
ffffffffc0204b7e:	953e                	add	a0,a0,a5
ffffffffc0204b80:	08e010ef          	jal	ra,ffffffffc0205c0e <memcpy>
    return page - pages + nbase;
ffffffffc0204b84:	000bb683          	ld	a3,0(s7)
    return KADDR(page2pa(page));
ffffffffc0204b88:	000b3783          	ld	a5,0(s6)
    return page - pages + nbase;
ffffffffc0204b8c:	40d986b3          	sub	a3,s3,a3
ffffffffc0204b90:	8699                	srai	a3,a3,0x6
ffffffffc0204b92:	96d6                	add	a3,a3,s5
    return KADDR(page2pa(page));
ffffffffc0204b94:	8c75                	and	s0,s0,a3
    return page2ppn(page) << PGSHIFT;
ffffffffc0204b96:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204b98:	40f47d63          	bgeu	s0,a5,ffffffffc0204fb2 <do_execve+0x4fc>
ffffffffc0204b9c:	00093483          	ld	s1,0(s2)
ffffffffc0204ba0:	94b6                	add	s1,s1,a3
    release_current_mm();
ffffffffc0204ba2:	f00ff0ef          	jal	ra,ffffffffc02042a2 <release_current_mm>
    assert(current->mm == NULL && current->tf != NULL);
ffffffffc0204ba6:	000c6797          	auipc	a5,0xc6
ffffffffc0204baa:	dfa78793          	addi	a5,a5,-518 # ffffffffc02ca9a0 <current>
ffffffffc0204bae:	639c                	ld	a5,0(a5)
ffffffffc0204bb0:	7798                	ld	a4,40(a5)
ffffffffc0204bb2:	40071c63          	bnez	a4,ffffffffc0204fca <do_execve+0x514>
ffffffffc0204bb6:	73dc                	ld	a5,160(a5)
ffffffffc0204bb8:	40078963          	beqz	a5,ffffffffc0204fca <do_execve+0x514>
    if (size < sizeof(elf))
ffffffffc0204bbc:	03f00793          	li	a5,63
ffffffffc0204bc0:	2947f563          	bgeu	a5,s4,ffffffffc0204e4a <do_execve+0x394>
    memcpy(&elf, binary, sizeof(elf));
ffffffffc0204bc4:	04000613          	li	a2,64
ffffffffc0204bc8:	85a6                	mv	a1,s1
ffffffffc0204bca:	0908                	addi	a0,sp,144
ffffffffc0204bcc:	042010ef          	jal	ra,ffffffffc0205c0e <memcpy>
        elf.e_elf[0] != ELF_CLASS_64 || elf.e_elf[1] != ELF_DATA_LSB ||
ffffffffc0204bd0:	67ca                	ld	a5,144(sp)
ffffffffc0204bd2:	577d                	li	a4,-1
ffffffffc0204bd4:	8341                	srli	a4,a4,0x10
ffffffffc0204bd6:	8ff9                	and	a5,a5,a4
    if (elf.e_magic != ELF_MAGIC ||
ffffffffc0204bd8:	00003717          	auipc	a4,0x3
ffffffffc0204bdc:	fe073703          	ld	a4,-32(a4) # ffffffffc0207bb8 <nbase+0x8>
ffffffffc0204be0:	26e79563          	bne	a5,a4,ffffffffc0204e4a <do_execve+0x394>
        elf.e_type != ELF_TYPE_EXEC || elf.e_machine != ELF_MACHINE_RISCV ||
ffffffffc0204be4:	0a016703          	lwu	a4,160(sp)
ffffffffc0204be8:	00f307b7          	lui	a5,0xf30
ffffffffc0204bec:	0789                	addi	a5,a5,2
ffffffffc0204bee:	24f71e63          	bne	a4,a5,ffffffffc0204e4a <do_execve+0x394>
ffffffffc0204bf2:	0c615703          	lhu	a4,198(sp)
ffffffffc0204bf6:	03800793          	li	a5,56
ffffffffc0204bfa:	24f71863          	bne	a4,a5,ffffffffc0204e4a <do_execve+0x394>
        elf.e_phoff > size ||
ffffffffc0204bfe:	77ca                	ld	a5,176(sp)
        elf.e_phentsize != sizeof(struct proghdr) ||
ffffffffc0204c00:	24fa6563          	bltu	s4,a5,ffffffffc0204e4a <do_execve+0x394>
        elf.e_phnum > (size - elf.e_phoff) / sizeof(struct proghdr))
ffffffffc0204c04:	40fa07b3          	sub	a5,s4,a5
ffffffffc0204c08:	02e7d7b3          	divu	a5,a5,a4
ffffffffc0204c0c:	0c815703          	lhu	a4,200(sp)
        elf.e_phoff > size ||
ffffffffc0204c10:	22e7ed63          	bltu	a5,a4,ffffffffc0204e4a <do_execve+0x394>
    struct mm_struct *mm = mm_create();
ffffffffc0204c14:	bb3fe0ef          	jal	ra,ffffffffc02037c6 <mm_create>
ffffffffc0204c18:	842a                	mv	s0,a0
    if (mm == NULL)
ffffffffc0204c1a:	2e050463          	beqz	a0,ffffffffc0204f02 <do_execve+0x44c>
    if ((page = alloc_page()) == NULL)
ffffffffc0204c1e:	4505                	li	a0,1
ffffffffc0204c20:	aa6fd0ef          	jal	ra,ffffffffc0201ec6 <alloc_pages>
ffffffffc0204c24:	2c050d63          	beqz	a0,ffffffffc0204efe <do_execve+0x448>
    return page - pages + nbase;
ffffffffc0204c28:	000c6d17          	auipc	s10,0xc6
ffffffffc0204c2c:	d60d0d13          	addi	s10,s10,-672 # ffffffffc02ca988 <pages>
ffffffffc0204c30:	000d3683          	ld	a3,0(s10)
ffffffffc0204c34:	00003717          	auipc	a4,0x3
ffffffffc0204c38:	f7c73703          	ld	a4,-132(a4) # ffffffffc0207bb0 <nbase>
    return KADDR(page2pa(page));
ffffffffc0204c3c:	000c6c97          	auipc	s9,0xc6
ffffffffc0204c40:	d44c8c93          	addi	s9,s9,-700 # ffffffffc02ca980 <npage>
    return page - pages + nbase;
ffffffffc0204c44:	40d506b3          	sub	a3,a0,a3
ffffffffc0204c48:	8699                	srai	a3,a3,0x6
ffffffffc0204c4a:	96ba                	add	a3,a3,a4
ffffffffc0204c4c:	f03a                	sd	a4,32(sp)
    return KADDR(page2pa(page));
ffffffffc0204c4e:	000cb783          	ld	a5,0(s9)
ffffffffc0204c52:	577d                	li	a4,-1
ffffffffc0204c54:	8331                	srli	a4,a4,0xc
ffffffffc0204c56:	e03a                	sd	a4,0(sp)
ffffffffc0204c58:	8f75                	and	a4,a4,a3
    return page2ppn(page) << PGSHIFT;
ffffffffc0204c5a:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204c5c:	34f77b63          	bgeu	a4,a5,ffffffffc0204fb2 <do_execve+0x4fc>
ffffffffc0204c60:	000c6c17          	auipc	s8,0xc6
ffffffffc0204c64:	d38c0c13          	addi	s8,s8,-712 # ffffffffc02ca998 <va_pa_offset>
ffffffffc0204c68:	000c3903          	ld	s2,0(s8)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc0204c6c:	6605                	lui	a2,0x1
ffffffffc0204c6e:	000c6597          	auipc	a1,0xc6
ffffffffc0204c72:	d0a5b583          	ld	a1,-758(a1) # ffffffffc02ca978 <boot_pgdir_va>
ffffffffc0204c76:	9936                	add	s2,s2,a3
ffffffffc0204c78:	854a                	mv	a0,s2
ffffffffc0204c7a:	795000ef          	jal	ra,ffffffffc0205c0e <memcpy>
    for (size_t i = 0; i < elf.e_phnum; i++)
ffffffffc0204c7e:	0c815783          	lhu	a5,200(sp)
    mm->pgdir = pgdir;
ffffffffc0204c82:	01243c23          	sd	s2,24(s0)
    for (size_t i = 0; i < elf.e_phnum; i++)
ffffffffc0204c86:	24078663          	beqz	a5,ffffffffc0204ed2 <do_execve+0x41c>
ffffffffc0204c8a:	4a81                	li	s5,0
    bool entry_is_executable = 0;
ffffffffc0204c8c:	f402                	sd	zero,40(sp)
    for (size_t i = 0; i < elf.e_phnum; i++)
ffffffffc0204c8e:	4b01                	li	s6,0
        uintptr_t page_end = ROUNDUP(seg_end, PGSIZE);
ffffffffc0204c90:	ec4e                	sd	s3,24(sp)
ffffffffc0204c92:	e852                	sd	s4,16(sp)
ffffffffc0204c94:	a801                	j	ffffffffc0204ca4 <do_execve+0x1ee>
    for (size_t i = 0; i < elf.e_phnum; i++)
ffffffffc0204c96:	0c815783          	lhu	a5,200(sp)
ffffffffc0204c9a:	0b05                	addi	s6,s6,1
ffffffffc0204c9c:	038a8a93          	addi	s5,s5,56
ffffffffc0204ca0:	1afb7d63          	bgeu	s6,a5,ffffffffc0204e5a <do_execve+0x3a4>
        memcpy(&ph, binary + elf.e_phoff + i * sizeof(ph), sizeof(ph));
ffffffffc0204ca4:	75ca                	ld	a1,176(sp)
ffffffffc0204ca6:	03800613          	li	a2,56
ffffffffc0204caa:	08a8                	addi	a0,sp,88
ffffffffc0204cac:	95d6                	add	a1,a1,s5
ffffffffc0204cae:	95a6                	add	a1,a1,s1
ffffffffc0204cb0:	75f000ef          	jal	ra,ffffffffc0205c0e <memcpy>
        if (ph.p_type != ELF_PT_LOAD)
ffffffffc0204cb4:	46e6                	lw	a3,88(sp)
ffffffffc0204cb6:	4785                	li	a5,1
ffffffffc0204cb8:	fcf69fe3          	bne	a3,a5,ffffffffc0204c96 <do_execve+0x1e0>
        if (ph.p_filesz > ph.p_memsz)
ffffffffc0204cbc:	7566                	ld	a0,120(sp)
ffffffffc0204cbe:	660a                	ld	a2,128(sp)
ffffffffc0204cc0:	08a66063          	bltu	a2,a0,ffffffffc0204d40 <do_execve+0x28a>
        if (ph.p_memsz == 0)
ffffffffc0204cc4:	da69                	beqz	a2,ffffffffc0204c96 <do_execve+0x1e0>
        if (ph.p_offset > size || ph.p_filesz > size - ph.p_offset ||
ffffffffc0204cc6:	7786                	ld	a5,96(sp)
ffffffffc0204cc8:	6742                	ld	a4,16(sp)
ffffffffc0204cca:	06f76b63          	bltu	a4,a5,ffffffffc0204d40 <do_execve+0x28a>
ffffffffc0204cce:	40f707b3          	sub	a5,a4,a5
ffffffffc0204cd2:	06a7e763          	bltu	a5,a0,ffffffffc0204d40 <do_execve+0x28a>
            ph.p_va < USERBASE || ph.p_va >= stack_bottom ||
ffffffffc0204cd6:	75a6                	ld	a1,104(sp)
        if (ph.p_offset > size || ph.p_filesz > size - ph.p_offset ||
ffffffffc0204cd8:	ffe007b7          	lui	a5,0xffe00
ffffffffc0204cdc:	7fd00737          	lui	a4,0x7fd00
ffffffffc0204ce0:	97ae                	add	a5,a5,a1
ffffffffc0204ce2:	04e7ff63          	bgeu	a5,a4,ffffffffc0204d40 <do_execve+0x28a>
            ph.p_memsz > stack_bottom - ph.p_va)
ffffffffc0204ce6:	7ff007b7          	lui	a5,0x7ff00
ffffffffc0204cea:	8f8d                	sub	a5,a5,a1
            ph.p_va < USERBASE || ph.p_va >= stack_bottom ||
ffffffffc0204cec:	04c7ea63          	bltu	a5,a2,ffffffffc0204d40 <do_execve+0x28a>
        uintptr_t page_end = ROUNDUP(seg_end, PGSIZE);
ffffffffc0204cf0:	6805                	lui	a6,0x1
ffffffffc0204cf2:	641c                	ld	a5,8(s0)
        uintptr_t seg_end = ph.p_va + ph.p_memsz;
ffffffffc0204cf4:	00b60933          	add	s2,a2,a1
        uintptr_t page_end = ROUNDUP(seg_end, PGSIZE);
ffffffffc0204cf8:	187d                	addi	a6,a6,-1
        uintptr_t page_start = ROUNDDOWN(ph.p_va, PGSIZE);
ffffffffc0204cfa:	777d                	lui	a4,0xfffff
        uintptr_t page_end = ROUNDUP(seg_end, PGSIZE);
ffffffffc0204cfc:	9942                	add	s2,s2,a6
        uintptr_t page_start = ROUNDDOWN(ph.p_va, PGSIZE);
ffffffffc0204cfe:	00e5fa33          	and	s4,a1,a4
        uintptr_t page_end = ROUNDUP(seg_end, PGSIZE);
ffffffffc0204d02:	00e97933          	and	s2,s2,a4
        while ((le = list_next(le)) != list)
ffffffffc0204d06:	00f40d63          	beq	s0,a5,ffffffffc0204d20 <do_execve+0x26a>
            if (page_start < vma->vm_end && page_end > vma->vm_start)
ffffffffc0204d0a:	ff07b703          	ld	a4,-16(a5) # 7feffff0 <_binary_obj___user_cowreadonly_out_size+0x7fef2908>
ffffffffc0204d0e:	00ea7663          	bgeu	s4,a4,ffffffffc0204d1a <do_execve+0x264>
ffffffffc0204d12:	fe87b703          	ld	a4,-24(a5)
ffffffffc0204d16:	03276563          	bltu	a4,s2,ffffffffc0204d40 <do_execve+0x28a>
ffffffffc0204d1a:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc0204d1c:	fef417e3          	bne	s0,a5,ffffffffc0204d0a <do_execve+0x254>
        if (ph.p_flags & (ELF_PF_R | ELF_PF_W))
ffffffffc0204d20:	47f6                	lw	a5,92(sp)
ffffffffc0204d22:	0067f713          	andi	a4,a5,6
        if (ph.p_flags & ELF_PF_W)
ffffffffc0204d26:	0027f893          	andi	a7,a5,2
        if (ph.p_flags & ELF_PF_X)
ffffffffc0204d2a:	8b85                	andi	a5,a5,1
        if (ph.p_flags & (ELF_PF_R | ELF_PF_W))
ffffffffc0204d2c:	c321                	beqz	a4,ffffffffc0204d6c <do_execve+0x2b6>
        if (ph.p_flags & ELF_PF_W)
ffffffffc0204d2e:	10089a63          	bnez	a7,ffffffffc0204e42 <do_execve+0x38c>
            perm |= PTE_R;
ffffffffc0204d32:	05200d93          	li	s11,82
        if (ph.p_flags & ELF_PF_X)
ffffffffc0204d36:	cba9                	beqz	a5,ffffffffc0204d88 <do_execve+0x2d2>
ffffffffc0204d38:	05a00d93          	li	s11,90
ffffffffc0204d3c:	4695                	li	a3,5
ffffffffc0204d3e:	a82d                	j	ffffffffc0204d78 <do_execve+0x2c2>
        ret = -E_INVAL_ELF;
ffffffffc0204d40:	69e2                	ld	s3,24(sp)
ffffffffc0204d42:	5be1                	li	s7,-8
    exit_mmap(mm);
ffffffffc0204d44:	8522                	mv	a0,s0
ffffffffc0204d46:	d5dfe0ef          	jal	ra,ffffffffc0203aa2 <exit_mmap>
    put_pgdir(mm);
ffffffffc0204d4a:	8522                	mv	a0,s0
ffffffffc0204d4c:	ce0ff0ef          	jal	ra,ffffffffc020422c <put_pgdir>
    mm_destroy(mm);
ffffffffc0204d50:	8522                	mv	a0,s0
ffffffffc0204d52:	bb5fe0ef          	jal	ra,ffffffffc0203906 <mm_destroy>
    if (image != NULL)
ffffffffc0204d56:	00098663          	beqz	s3,ffffffffc0204d62 <do_execve+0x2ac>
        free_pages(image, image_pages);
ffffffffc0204d5a:	65a2                	ld	a1,8(sp)
ffffffffc0204d5c:	854e                	mv	a0,s3
ffffffffc0204d5e:	9a6fd0ef          	jal	ra,ffffffffc0201f04 <free_pages>
        return do_exit(ret);
ffffffffc0204d62:	855e                	mv	a0,s7
ffffffffc0204d64:	c81ff0ef          	jal	ra,ffffffffc02049e4 <do_exit>
    size_t image_pages = 0;
ffffffffc0204d68:	e402                	sd	zero,8(sp)
ffffffffc0204d6a:	bd25                	j	ffffffffc0204ba2 <do_execve+0xec>
        if (ph.p_flags & ELF_PF_W)
ffffffffc0204d6c:	0c089263          	bnez	a7,ffffffffc0204e30 <do_execve+0x37a>
        if (ph.p_flags & ELF_PF_X)
ffffffffc0204d70:	dbe1                	beqz	a5,ffffffffc0204d40 <do_execve+0x28a>
ffffffffc0204d72:	05800d93          	li	s11,88
ffffffffc0204d76:	4691                	li	a3,4
            if (ph.p_va <= elf.e_entry && elf.e_entry < ph.p_va + ph.p_filesz)
ffffffffc0204d78:	77aa                	ld	a5,168(sp)
ffffffffc0204d7a:	00b7e763          	bltu	a5,a1,ffffffffc0204d88 <do_execve+0x2d2>
ffffffffc0204d7e:	952e                	add	a0,a0,a1
ffffffffc0204d80:	00a7f463          	bgeu	a5,a0,ffffffffc0204d88 <do_execve+0x2d2>
                entry_is_executable = 1;
ffffffffc0204d84:	4785                	li	a5,1
ffffffffc0204d86:	f43e                	sd	a5,40(sp)
        if ((ret = mm_map(mm, ph.p_va, ph.p_memsz, vm_flags, NULL)) != 0)
ffffffffc0204d88:	4701                	li	a4,0
ffffffffc0204d8a:	8522                	mv	a0,s0
ffffffffc0204d8c:	bcdfe0ef          	jal	ra,ffffffffc0203958 <mm_map>
ffffffffc0204d90:	16051463          	bnez	a0,ffffffffc0204ef8 <do_execve+0x442>
        uintptr_t file_end = ph.p_va + ph.p_filesz;
ffffffffc0204d94:	7ba6                	ld	s7,104(sp)
ffffffffc0204d96:	77e6                	ld	a5,120(sp)
ffffffffc0204d98:	9bbe                	add	s7,s7,a5
        for (uintptr_t va = page_start; va < page_end; va += PGSIZE)
ffffffffc0204d9a:	ef2a7ee3          	bgeu	s4,s2,ffffffffc0204c96 <do_execve+0x1e0>
            struct Page *page = pgdir_alloc_page(mm->pgdir, va, perm);
ffffffffc0204d9e:	6c08                	ld	a0,24(s0)
ffffffffc0204da0:	fc56                	sd	s5,56(sp)
ffffffffc0204da2:	8ad2                	mv	s5,s4
ffffffffc0204da4:	866e                	mv	a2,s11
ffffffffc0204da6:	85d6                	mv	a1,s5
ffffffffc0204da8:	7982                	ld	s3,32(sp)
ffffffffc0204daa:	f85a                	sd	s6,48(sp)
ffffffffc0204dac:	935fe0ef          	jal	ra,ffffffffc02036e0 <pgdir_alloc_page>
            if (page == NULL)
ffffffffc0204db0:	cd29                	beqz	a0,ffffffffc0204e0a <do_execve+0x354>
    return page - pages + nbase;
ffffffffc0204db2:	000d3683          	ld	a3,0(s10)
    return KADDR(page2pa(page));
ffffffffc0204db6:	6782                	ld	a5,0(sp)
ffffffffc0204db8:	000cb703          	ld	a4,0(s9)
    return page - pages + nbase;
ffffffffc0204dbc:	8d15                	sub	a0,a0,a3
ffffffffc0204dbe:	8519                	srai	a0,a0,0x6
ffffffffc0204dc0:	954e                	add	a0,a0,s3
    return KADDR(page2pa(page));
ffffffffc0204dc2:	00f576b3          	and	a3,a0,a5
    return page2ppn(page) << PGSHIFT;
ffffffffc0204dc6:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0204dc8:	1ee6f463          	bgeu	a3,a4,ffffffffc0204fb0 <do_execve+0x4fa>
ffffffffc0204dcc:	000c3a03          	ld	s4,0(s8)
            memset(dst, 0, PGSIZE);
ffffffffc0204dd0:	4581                	li	a1,0
ffffffffc0204dd2:	6605                	lui	a2,0x1
ffffffffc0204dd4:	9a2a                	add	s4,s4,a0
ffffffffc0204dd6:	8552                	mv	a0,s4
ffffffffc0204dd8:	625000ef          	jal	ra,ffffffffc0205bfc <memset>
            uintptr_t from = va < ph.p_va ? ph.p_va : va;
ffffffffc0204ddc:	76a6                	ld	a3,104(sp)
ffffffffc0204dde:	85b6                	mv	a1,a3
ffffffffc0204de0:	0156f363          	bgeu	a3,s5,ffffffffc0204de6 <do_execve+0x330>
ffffffffc0204de4:	85d6                	mv	a1,s5
            uintptr_t to = va + PGSIZE < file_end ? va + PGSIZE : file_end;
ffffffffc0204de6:	6785                	lui	a5,0x1
ffffffffc0204de8:	00fa8b33          	add	s6,s5,a5
ffffffffc0204dec:	865e                	mv	a2,s7
ffffffffc0204dee:	017b7363          	bgeu	s6,s7,ffffffffc0204df4 <do_execve+0x33e>
ffffffffc0204df2:	865a                	mv	a2,s6
            if (from < to)
ffffffffc0204df4:	00c5ee63          	bltu	a1,a2,ffffffffc0204e10 <do_execve+0x35a>
        for (uintptr_t va = page_start; va < page_end; va += PGSIZE)
ffffffffc0204df8:	032b7963          	bgeu	s6,s2,ffffffffc0204e2a <do_execve+0x374>
            struct Page *page = pgdir_alloc_page(mm->pgdir, va, perm);
ffffffffc0204dfc:	6c08                	ld	a0,24(s0)
ffffffffc0204dfe:	8ada                	mv	s5,s6
ffffffffc0204e00:	866e                	mv	a2,s11
ffffffffc0204e02:	85d6                	mv	a1,s5
ffffffffc0204e04:	8ddfe0ef          	jal	ra,ffffffffc02036e0 <pgdir_alloc_page>
            if (page == NULL)
ffffffffc0204e08:	f54d                	bnez	a0,ffffffffc0204db2 <do_execve+0x2fc>
                ret = -E_NO_MEM;
ffffffffc0204e0a:	69e2                	ld	s3,24(sp)
ffffffffc0204e0c:	5bf1                	li	s7,-4
ffffffffc0204e0e:	bf1d                	j	ffffffffc0204d44 <do_execve+0x28e>
                memcpy(dst + (from - va), binary + ph.p_offset + (from - ph.p_va),
ffffffffc0204e10:	7806                	ld	a6,96(sp)
ffffffffc0204e12:	41558533          	sub	a0,a1,s5
ffffffffc0204e16:	8e0d                	sub	a2,a2,a1
ffffffffc0204e18:	40d806b3          	sub	a3,a6,a3
ffffffffc0204e1c:	95b6                	add	a1,a1,a3
ffffffffc0204e1e:	95a6                	add	a1,a1,s1
ffffffffc0204e20:	9552                	add	a0,a0,s4
ffffffffc0204e22:	5ed000ef          	jal	ra,ffffffffc0205c0e <memcpy>
        for (uintptr_t va = page_start; va < page_end; va += PGSIZE)
ffffffffc0204e26:	fd2b6be3          	bltu	s6,s2,ffffffffc0204dfc <do_execve+0x346>
ffffffffc0204e2a:	7b42                	ld	s6,48(sp)
ffffffffc0204e2c:	7ae2                	ld	s5,56(sp)
ffffffffc0204e2e:	b5a5                	j	ffffffffc0204c96 <do_execve+0x1e0>
        if (ph.p_flags & ELF_PF_W)
ffffffffc0204e30:	0d400d93          	li	s11,212
ffffffffc0204e34:	4689                	li	a3,2
        if (ph.p_flags & ELF_PF_X)
ffffffffc0204e36:	dba9                	beqz	a5,ffffffffc0204d88 <do_execve+0x2d2>
            vm_flags |= VM_EXEC;
ffffffffc0204e38:	0046e693          	ori	a3,a3,4
            perm |= PTE_X;
ffffffffc0204e3c:	008ded93          	ori	s11,s11,8
ffffffffc0204e40:	bf25                	j	ffffffffc0204d78 <do_execve+0x2c2>
        if (ph.p_flags & ELF_PF_W)
ffffffffc0204e42:	0d600d93          	li	s11,214
ffffffffc0204e46:	468d                	li	a3,3
ffffffffc0204e48:	b7fd                	j	ffffffffc0204e36 <do_execve+0x380>
    if (image != NULL)
ffffffffc0204e4a:	00098663          	beqz	s3,ffffffffc0204e56 <do_execve+0x3a0>
        free_pages(image, image_pages);
ffffffffc0204e4e:	65a2                	ld	a1,8(sp)
ffffffffc0204e50:	854e                	mv	a0,s3
ffffffffc0204e52:	8b2fd0ef          	jal	ra,ffffffffc0201f04 <free_pages>
        return -E_INVAL_ELF;
ffffffffc0204e56:	5be1                	li	s7,-8
ffffffffc0204e58:	b729                	j	ffffffffc0204d62 <do_execve+0x2ac>
    if (!entry_is_executable || (elf.e_entry & 1) != 0)
ffffffffc0204e5a:	77a2                	ld	a5,40(sp)
ffffffffc0204e5c:	69e2                	ld	s3,24(sp)
ffffffffc0204e5e:	cbb5                	beqz	a5,ffffffffc0204ed2 <do_execve+0x41c>
ffffffffc0204e60:	77aa                	ld	a5,168(sp)
ffffffffc0204e62:	8b85                	andi	a5,a5,1
ffffffffc0204e64:	e7bd                	bnez	a5,ffffffffc0204ed2 <do_execve+0x41c>
    ret = mm_map(mm, stack_bottom, USTACKSIZE, VM_READ | VM_WRITE | VM_STACK, NULL);
ffffffffc0204e66:	4701                	li	a4,0
ffffffffc0204e68:	46ad                	li	a3,11
ffffffffc0204e6a:	00100637          	lui	a2,0x100
ffffffffc0204e6e:	7ff005b7          	lui	a1,0x7ff00
ffffffffc0204e72:	8522                	mv	a0,s0
ffffffffc0204e74:	ae5fe0ef          	jal	ra,ffffffffc0203958 <mm_map>
ffffffffc0204e78:	8baa                	mv	s7,a0
    if (ret != 0)
ffffffffc0204e7a:	ec0515e3          	bnez	a0,ffffffffc0204d44 <do_execve+0x28e>
ffffffffc0204e7e:	5afd                	li	s5,-1
    for (uintptr_t va = stack_bottom + PGSIZE; va < USTACKTOP; va += PGSIZE)
ffffffffc0204e80:	4a05                	li	s4,1
ffffffffc0204e82:	7d82                	ld	s11,32(sp)
ffffffffc0204e84:	7ff01b37          	lui	s6,0x7ff01
ffffffffc0204e88:	00cad913          	srli	s2,s5,0xc
ffffffffc0204e8c:	01fa1493          	slli	s1,s4,0x1f
ffffffffc0204e90:	a805                	j	ffffffffc0204ec0 <do_execve+0x40a>
    return page - pages + nbase;
ffffffffc0204e92:	000d3703          	ld	a4,0(s10)
    return KADDR(page2pa(page));
ffffffffc0204e96:	000cb783          	ld	a5,0(s9)
    return page - pages + nbase;
ffffffffc0204e9a:	8d19                	sub	a0,a0,a4
ffffffffc0204e9c:	8519                	srai	a0,a0,0x6
ffffffffc0204e9e:	956e                	add	a0,a0,s11
    return KADDR(page2pa(page));
ffffffffc0204ea0:	01257733          	and	a4,a0,s2
    return page2ppn(page) << PGSHIFT;
ffffffffc0204ea4:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0204ea6:	10f77563          	bgeu	a4,a5,ffffffffc0204fb0 <do_execve+0x4fa>
ffffffffc0204eaa:	000c3783          	ld	a5,0(s8)
        memset(page2kva(page), 0, PGSIZE);
ffffffffc0204eae:	6605                	lui	a2,0x1
ffffffffc0204eb0:	4581                	li	a1,0
ffffffffc0204eb2:	953e                	add	a0,a0,a5
ffffffffc0204eb4:	549000ef          	jal	ra,ffffffffc0205bfc <memset>
    for (uintptr_t va = stack_bottom + PGSIZE; va < USTACKTOP; va += PGSIZE)
ffffffffc0204eb8:	6785                	lui	a5,0x1
ffffffffc0204eba:	9b3e                	add	s6,s6,a5
ffffffffc0204ebc:	049b0d63          	beq	s6,s1,ffffffffc0204f16 <do_execve+0x460>
        struct Page *page = pgdir_alloc_page(mm->pgdir, va,
ffffffffc0204ec0:	6c08                	ld	a0,24(s0)
ffffffffc0204ec2:	0d600613          	li	a2,214
ffffffffc0204ec6:	85da                	mv	a1,s6
ffffffffc0204ec8:	819fe0ef          	jal	ra,ffffffffc02036e0 <pgdir_alloc_page>
        if (page == NULL)
ffffffffc0204ecc:	f179                	bnez	a0,ffffffffc0204e92 <do_execve+0x3dc>
            ret = -E_NO_MEM;
ffffffffc0204ece:	5bf1                	li	s7,-4
ffffffffc0204ed0:	bd95                	j	ffffffffc0204d44 <do_execve+0x28e>
        ret = -E_INVAL_ELF;
ffffffffc0204ed2:	5be1                	li	s7,-8
ffffffffc0204ed4:	bd85                	j	ffffffffc0204d44 <do_execve+0x28e>
        return -E_INVAL;
ffffffffc0204ed6:	5bf5                	li	s7,-3
}
ffffffffc0204ed8:	70f2                	ld	ra,312(sp)
ffffffffc0204eda:	7452                	ld	s0,304(sp)
ffffffffc0204edc:	74b2                	ld	s1,296(sp)
ffffffffc0204ede:	7912                	ld	s2,288(sp)
ffffffffc0204ee0:	69f2                	ld	s3,280(sp)
ffffffffc0204ee2:	6a52                	ld	s4,272(sp)
ffffffffc0204ee4:	6ab2                	ld	s5,264(sp)
ffffffffc0204ee6:	6b12                	ld	s6,256(sp)
ffffffffc0204ee8:	7c4e                	ld	s8,240(sp)
ffffffffc0204eea:	7cae                	ld	s9,232(sp)
ffffffffc0204eec:	7d0e                	ld	s10,224(sp)
ffffffffc0204eee:	6dee                	ld	s11,216(sp)
ffffffffc0204ef0:	855e                	mv	a0,s7
ffffffffc0204ef2:	7bee                	ld	s7,248(sp)
ffffffffc0204ef4:	6131                	addi	sp,sp,320
ffffffffc0204ef6:	8082                	ret
ffffffffc0204ef8:	69e2                	ld	s3,24(sp)
ffffffffc0204efa:	8baa                	mv	s7,a0
ffffffffc0204efc:	b5a1                	j	ffffffffc0204d44 <do_execve+0x28e>
        return -E_NO_MEM;
ffffffffc0204efe:	5bf1                	li	s7,-4
ffffffffc0204f00:	bd81                	j	ffffffffc0204d50 <do_execve+0x29a>
    if (image != NULL)
ffffffffc0204f02:	0e098463          	beqz	s3,ffffffffc0204fea <do_execve+0x534>
        free_pages(image, image_pages);
ffffffffc0204f06:	65a2                	ld	a1,8(sp)
ffffffffc0204f08:	854e                	mv	a0,s3
        return -E_NO_MEM;
ffffffffc0204f0a:	5bf1                	li	s7,-4
        free_pages(image, image_pages);
ffffffffc0204f0c:	ff9fc0ef          	jal	ra,ffffffffc0201f04 <free_pages>
    if (ret != 0)
ffffffffc0204f10:	bd89                	j	ffffffffc0204d62 <do_execve+0x2ac>
            return -E_NO_MEM;
ffffffffc0204f12:	5bf1                	li	s7,-4
ffffffffc0204f14:	b7d1                	j	ffffffffc0204ed8 <do_execve+0x422>
    current->mm = mm;
ffffffffc0204f16:	000c6797          	auipc	a5,0xc6
ffffffffc0204f1a:	a8a78793          	addi	a5,a5,-1398 # ffffffffc02ca9a0 <current>
ffffffffc0204f1e:	6398                	ld	a4,0(a5)
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204f20:	6c14                	ld	a3,24(s0)
    mm->mm_count = val;
ffffffffc0204f22:	03442823          	sw	s4,48(s0)
    current->mm = mm;
ffffffffc0204f26:	f700                	sd	s0,40(a4)
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204f28:	c02007b7          	lui	a5,0xc0200
ffffffffc0204f2c:	0cf6e663          	bltu	a3,a5,ffffffffc0204ff8 <do_execve+0x542>
ffffffffc0204f30:	000c3783          	ld	a5,0(s8)
ffffffffc0204f34:	1afe                	slli	s5,s5,0x3f
ffffffffc0204f36:	8e9d                	sub	a3,a3,a5
ffffffffc0204f38:	00c6d793          	srli	a5,a3,0xc
ffffffffc0204f3c:	f754                	sd	a3,168(a4)
ffffffffc0204f3e:	0157eab3          	or	s5,a5,s5
ffffffffc0204f42:	180a9073          	csrw	satp,s5
    asm volatile("sfence.vma" ::: "memory");
ffffffffc0204f46:	12000073          	sfence.vma
    asm volatile(
ffffffffc0204f4a:	0000100f          	fence.i
    struct trapframe *tf = current->tf;
ffffffffc0204f4e:	000c6797          	auipc	a5,0xc6
ffffffffc0204f52:	a5278793          	addi	a5,a5,-1454 # ffffffffc02ca9a0 <current>
ffffffffc0204f56:	639c                	ld	a5,0(a5)
    memset(tf, 0, sizeof(*tf));
ffffffffc0204f58:	12000613          	li	a2,288
ffffffffc0204f5c:	4581                	li	a1,0
    struct trapframe *tf = current->tf;
ffffffffc0204f5e:	73c0                	ld	s0,160(a5)
    memset(tf, 0, sizeof(*tf));
ffffffffc0204f60:	8522                	mv	a0,s0
ffffffffc0204f62:	49b000ef          	jal	ra,ffffffffc0205bfc <memset>
    tf->epc = elf.e_entry;
ffffffffc0204f66:	77aa                	ld	a5,168(sp)
    tf->gpr.sp = USTACKTOP;
ffffffffc0204f68:	01643823          	sd	s6,16(s0)
    tf->epc = elf.e_entry;
ffffffffc0204f6c:	10f43423          	sd	a5,264(s0)
    tf->status = (read_csr(sstatus) | SSTATUS_SPIE) & ~(SSTATUS_SPP | SSTATUS_SIE);
ffffffffc0204f70:	100027f3          	csrr	a5,sstatus
ffffffffc0204f74:	edd7f793          	andi	a5,a5,-291
ffffffffc0204f78:	0207e793          	ori	a5,a5,32
ffffffffc0204f7c:	10f43023          	sd	a5,256(s0)
    if (image != NULL)
ffffffffc0204f80:	06099763          	bnez	s3,ffffffffc0204fee <do_execve+0x538>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204f84:	000c6797          	auipc	a5,0xc6
ffffffffc0204f88:	a1c78793          	addi	a5,a5,-1508 # ffffffffc02ca9a0 <current>
ffffffffc0204f8c:	6380                	ld	s0,0(a5)
ffffffffc0204f8e:	4641                	li	a2,16
ffffffffc0204f90:	4581                	li	a1,0
ffffffffc0204f92:	0b440413          	addi	s0,s0,180
ffffffffc0204f96:	8522                	mv	a0,s0
ffffffffc0204f98:	465000ef          	jal	ra,ffffffffc0205bfc <memset>
    return memcpy(proc->name, name, strnlen(name, PROC_NAME_LEN));
ffffffffc0204f9c:	00a8                	addi	a0,sp,72
ffffffffc0204f9e:	45bd                	li	a1,15
ffffffffc0204fa0:	3d5000ef          	jal	ra,ffffffffc0205b74 <strnlen>
ffffffffc0204fa4:	862a                	mv	a2,a0
ffffffffc0204fa6:	00ac                	addi	a1,sp,72
ffffffffc0204fa8:	8522                	mv	a0,s0
ffffffffc0204faa:	465000ef          	jal	ra,ffffffffc0205c0e <memcpy>
ffffffffc0204fae:	b72d                	j	ffffffffc0204ed8 <do_execve+0x422>
    return KADDR(page2pa(page));
ffffffffc0204fb0:	86aa                	mv	a3,a0
ffffffffc0204fb2:	00002617          	auipc	a2,0x2
ffffffffc0204fb6:	b0e60613          	addi	a2,a2,-1266 # ffffffffc0206ac0 <default_pmm_manager+0x90>
ffffffffc0204fba:	07200593          	li	a1,114
ffffffffc0204fbe:	00002517          	auipc	a0,0x2
ffffffffc0204fc2:	ad250513          	addi	a0,a0,-1326 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc0204fc6:	c88fb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(current->mm == NULL && current->tf != NULL);
ffffffffc0204fca:	00002697          	auipc	a3,0x2
ffffffffc0204fce:	5ae68693          	addi	a3,a3,1454 # ffffffffc0207578 <default_pmm_manager+0xb48>
ffffffffc0204fd2:	00001617          	auipc	a2,0x1
ffffffffc0204fd6:	6ae60613          	addi	a2,a2,1710 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0204fda:	22e00593          	li	a1,558
ffffffffc0204fde:	00002517          	auipc	a0,0x2
ffffffffc0204fe2:	4aa50513          	addi	a0,a0,1194 # ffffffffc0207488 <default_pmm_manager+0xa58>
ffffffffc0204fe6:	c68fb0ef          	jal	ra,ffffffffc020044e <__panic>
        return -E_NO_MEM;
ffffffffc0204fea:	5bf1                	li	s7,-4
ffffffffc0204fec:	bb9d                	j	ffffffffc0204d62 <do_execve+0x2ac>
        free_pages(image, image_pages);
ffffffffc0204fee:	65a2                	ld	a1,8(sp)
ffffffffc0204ff0:	854e                	mv	a0,s3
ffffffffc0204ff2:	f13fc0ef          	jal	ra,ffffffffc0201f04 <free_pages>
    if (ret != 0)
ffffffffc0204ff6:	b779                	j	ffffffffc0204f84 <do_execve+0x4ce>
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204ff8:	00002617          	auipc	a2,0x2
ffffffffc0204ffc:	a7060613          	addi	a2,a2,-1424 # ffffffffc0206a68 <default_pmm_manager+0x38>
ffffffffc0205000:	2be00593          	li	a1,702
ffffffffc0205004:	00002517          	auipc	a0,0x2
ffffffffc0205008:	48450513          	addi	a0,a0,1156 # ffffffffc0207488 <default_pmm_manager+0xa58>
ffffffffc020500c:	c42fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0205010 <user_main>:


//lab5 function2 2513328
static int
user_main(void *arg)
{
ffffffffc0205010:	1141                	addi	sp,sp,-16
ffffffffc0205012:	e022                	sd	s0,0(sp)
#ifdef TEST
    return KERNEL_EXECVE2(TEST, TESTSTART, TESTSIZE);
ffffffffc0205014:	000c6417          	auipc	s0,0xc6
ffffffffc0205018:	98c40413          	addi	s0,s0,-1652 # ffffffffc02ca9a0 <current>
ffffffffc020501c:	601c                	ld	a5,0(s0)
ffffffffc020501e:	00002617          	auipc	a2,0x2
ffffffffc0205022:	58a60613          	addi	a2,a2,1418 # ffffffffc02075a8 <default_pmm_manager+0xb78>
ffffffffc0205026:	00002517          	auipc	a0,0x2
ffffffffc020502a:	58a50513          	addi	a0,a0,1418 # ffffffffc02075b0 <default_pmm_manager+0xb80>
ffffffffc020502e:	43cc                	lw	a1,4(a5)
{
ffffffffc0205030:	e406                	sd	ra,8(sp)
    return KERNEL_EXECVE2(TEST, TESTSTART, TESTSIZE);
ffffffffc0205032:	962fb0ef          	jal	ra,ffffffffc0200194 <cprintf>
    int ret = do_execve(name, strlen(name), binary, size);
ffffffffc0205036:	00002517          	auipc	a0,0x2
ffffffffc020503a:	57250513          	addi	a0,a0,1394 # ffffffffc02075a8 <default_pmm_manager+0xb78>
ffffffffc020503e:	31d000ef          	jal	ra,ffffffffc0205b5a <strlen>
ffffffffc0205042:	85aa                	mv	a1,a0
ffffffffc0205044:	3fe07697          	auipc	a3,0x3fe07
ffffffffc0205048:	c4c68693          	addi	a3,a3,-948 # bc90 <_binary_obj___user_cowtest_out_size>
ffffffffc020504c:	00029617          	auipc	a2,0x29
ffffffffc0205050:	4e460613          	addi	a2,a2,1252 # ffffffffc022e530 <_binary_obj___user_cowtest_out_start>
ffffffffc0205054:	00002517          	auipc	a0,0x2
ffffffffc0205058:	55450513          	addi	a0,a0,1364 # ffffffffc02075a8 <default_pmm_manager+0xb78>
ffffffffc020505c:	a5bff0ef          	jal	ra,ffffffffc0204ab6 <do_execve>
    if (ret != 0)
ffffffffc0205060:	c509                	beqz	a0,ffffffffc020506a <user_main+0x5a>
#else
    return KERNEL_EXECVE(hello);
#endif
}
ffffffffc0205062:	60a2                	ld	ra,8(sp)
ffffffffc0205064:	6402                	ld	s0,0(sp)
ffffffffc0205066:	0141                	addi	sp,sp,16
ffffffffc0205068:	8082                	ret
    intr_disable();
ffffffffc020506a:	90bfb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
    forkrets(current->tf);
ffffffffc020506e:	601c                	ld	a5,0(s0)
ffffffffc0205070:	73c8                	ld	a0,160(a5)
ffffffffc0205072:	ee1fb0ef          	jal	ra,ffffffffc0200f52 <forkrets>

ffffffffc0205076 <do_wait>:
{
ffffffffc0205076:	711d                	addi	sp,sp,-96
ffffffffc0205078:	f05a                	sd	s6,32(sp)
ffffffffc020507a:	e862                	sd	s8,16(sp)
ffffffffc020507c:	ec86                	sd	ra,88(sp)
ffffffffc020507e:	e8a2                	sd	s0,80(sp)
ffffffffc0205080:	e4a6                	sd	s1,72(sp)
ffffffffc0205082:	e0ca                	sd	s2,64(sp)
ffffffffc0205084:	fc4e                	sd	s3,56(sp)
ffffffffc0205086:	f852                	sd	s4,48(sp)
ffffffffc0205088:	f456                	sd	s5,40(sp)
ffffffffc020508a:	ec5e                	sd	s7,24(sp)
ffffffffc020508c:	8b2e                	mv	s6,a1
ffffffffc020508e:	8c2a                	mv	s8,a0
    if (code_store != NULL &&
ffffffffc0205090:	cd81                	beqz	a1,ffffffffc02050a8 <do_wait+0x32>
        !user_mem_check(current->mm, (uintptr_t)code_store, sizeof(*code_store), 1))
ffffffffc0205092:	000c6797          	auipc	a5,0xc6
ffffffffc0205096:	90e7b783          	ld	a5,-1778(a5) # ffffffffc02ca9a0 <current>
ffffffffc020509a:	7788                	ld	a0,40(a5)
ffffffffc020509c:	4685                	li	a3,1
ffffffffc020509e:	4611                	li	a2,4
ffffffffc02050a0:	d9dfe0ef          	jal	ra,ffffffffc0203e3c <user_mem_check>
    if (code_store != NULL &&
ffffffffc02050a4:	18050163          	beqz	a0,ffffffffc0205226 <do_wait+0x1b0>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02050a8:	100027f3          	csrr	a5,sstatus
ffffffffc02050ac:	8b89                	andi	a5,a5,2
ffffffffc02050ae:	14079e63          	bnez	a5,ffffffffc020520a <do_wait+0x194>
    return 0;
ffffffffc02050b2:	4a81                	li	s5,0
    if (0 < pid && pid < MAX_PID)
ffffffffc02050b4:	6989                	lui	s3,0x2
        current->wait_state = WT_CHILD;
ffffffffc02050b6:	800004b7          	lui	s1,0x80000
        struct proc_struct *child = current->cptr;
ffffffffc02050ba:	000c6917          	auipc	s2,0xc6
ffffffffc02050be:	8e690913          	addi	s2,s2,-1818 # ffffffffc02ca9a0 <current>
    if (0 < pid && pid < MAX_PID)
ffffffffc02050c2:	000c0b9b          	sext.w	s7,s8
ffffffffc02050c6:	fffc0a1b          	addiw	s4,s8,-1
ffffffffc02050ca:	19f9                	addi	s3,s3,-2
        current->wait_state = WT_CHILD;
ffffffffc02050cc:	0485                	addi	s1,s1,1
        if (pid != 0)
ffffffffc02050ce:	020c1a63          	bnez	s8,ffffffffc0205102 <do_wait+0x8c>
        struct proc_struct *child = current->cptr;
ffffffffc02050d2:	00093783          	ld	a5,0(s2)
ffffffffc02050d6:	7be0                	ld	s0,240(a5)
        if (child == NULL)
ffffffffc02050d8:	cc29                	beqz	s0,ffffffffc0205132 <do_wait+0xbc>
            while (child != NULL && child->state != PROC_ZOMBIE)
ffffffffc02050da:	468d                	li	a3,3
ffffffffc02050dc:	4018                	lw	a4,0(s0)
ffffffffc02050de:	08d70663          	beq	a4,a3,ffffffffc020516a <do_wait+0xf4>
                child = child->optr;
ffffffffc02050e2:	10043403          	ld	s0,256(s0)
            while (child != NULL && child->state != PROC_ZOMBIE)
ffffffffc02050e6:	f87d                	bnez	s0,ffffffffc02050dc <do_wait+0x66>
        if (current->flags & PF_EXITING)
ffffffffc02050e8:	0b07a703          	lw	a4,176(a5)
ffffffffc02050ec:	8b05                	andi	a4,a4,1
ffffffffc02050ee:	12071e63          	bnez	a4,ffffffffc020522a <do_wait+0x1b4>
        current->state = PROC_SLEEPING;
ffffffffc02050f2:	4705                	li	a4,1
        current->wait_state = WT_CHILD;
ffffffffc02050f4:	0e97a623          	sw	s1,236(a5)
        current->state = PROC_SLEEPING;
ffffffffc02050f8:	c398                	sw	a4,0(a5)
        schedule();
ffffffffc02050fa:	44c000ef          	jal	ra,ffffffffc0205546 <schedule>
        if (pid != 0)
ffffffffc02050fe:	fc0c0ae3          	beqz	s8,ffffffffc02050d2 <do_wait+0x5c>
    if (0 < pid && pid < MAX_PID)
ffffffffc0205102:	0349e863          	bltu	s3,s4,ffffffffc0205132 <do_wait+0xbc>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0205106:	45a9                	li	a1,10
ffffffffc0205108:	855e                	mv	a0,s7
ffffffffc020510a:	64c000ef          	jal	ra,ffffffffc0205756 <hash32>
ffffffffc020510e:	02051793          	slli	a5,a0,0x20
ffffffffc0205112:	01c7d513          	srli	a0,a5,0x1c
ffffffffc0205116:	000c2797          	auipc	a5,0xc2
ffffffffc020511a:	81278793          	addi	a5,a5,-2030 # ffffffffc02c6928 <hash_list>
ffffffffc020511e:	953e                	add	a0,a0,a5
ffffffffc0205120:	842a                	mv	s0,a0
        while ((le = list_next(le)) != list)
ffffffffc0205122:	a029                	j	ffffffffc020512c <do_wait+0xb6>
            if (proc->pid == pid)
ffffffffc0205124:	f2c42783          	lw	a5,-212(s0)
ffffffffc0205128:	03878463          	beq	a5,s8,ffffffffc0205150 <do_wait+0xda>
ffffffffc020512c:	6400                	ld	s0,8(s0)
        while ((le = list_next(le)) != list)
ffffffffc020512e:	fe851be3          	bne	a0,s0,ffffffffc0205124 <do_wait+0xae>
    if (flag)
ffffffffc0205132:	0c0a9963          	bnez	s5,ffffffffc0205204 <do_wait+0x18e>
            return -E_BAD_PROC;
ffffffffc0205136:	5579                	li	a0,-2
}
ffffffffc0205138:	60e6                	ld	ra,88(sp)
ffffffffc020513a:	6446                	ld	s0,80(sp)
ffffffffc020513c:	64a6                	ld	s1,72(sp)
ffffffffc020513e:	6906                	ld	s2,64(sp)
ffffffffc0205140:	79e2                	ld	s3,56(sp)
ffffffffc0205142:	7a42                	ld	s4,48(sp)
ffffffffc0205144:	7aa2                	ld	s5,40(sp)
ffffffffc0205146:	7b02                	ld	s6,32(sp)
ffffffffc0205148:	6be2                	ld	s7,24(sp)
ffffffffc020514a:	6c42                	ld	s8,16(sp)
ffffffffc020514c:	6125                	addi	sp,sp,96
ffffffffc020514e:	8082                	ret
            if (child != NULL && child->parent != current)
ffffffffc0205150:	00093783          	ld	a5,0(s2)
ffffffffc0205154:	f4843703          	ld	a4,-184(s0)
ffffffffc0205158:	fcf71de3          	bne	a4,a5,ffffffffc0205132 <do_wait+0xbc>
        if (child != NULL && child->state == PROC_ZOMBIE)
ffffffffc020515c:	f2842683          	lw	a3,-216(s0)
ffffffffc0205160:	470d                	li	a4,3
ffffffffc0205162:	f8e693e3          	bne	a3,a4,ffffffffc02050e8 <do_wait+0x72>
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc0205166:	f2840413          	addi	s0,s0,-216
            if (code_store != NULL)
ffffffffc020516a:	000b0e63          	beqz	s6,ffffffffc0205186 <do_wait+0x110>
                if (!copy_to_user(current->mm, code_store, &code, sizeof(code)))
ffffffffc020516e:	00093703          	ld	a4,0(s2)
                int code = child->exit_code;
ffffffffc0205172:	0e842783          	lw	a5,232(s0)
                if (!copy_to_user(current->mm, code_store, &code, sizeof(code)))
ffffffffc0205176:	4691                	li	a3,4
ffffffffc0205178:	7708                	ld	a0,40(a4)
ffffffffc020517a:	0070                	addi	a2,sp,12
ffffffffc020517c:	85da                	mv	a1,s6
                int code = child->exit_code;
ffffffffc020517e:	c63e                	sw	a5,12(sp)
                if (!copy_to_user(current->mm, code_store, &code, sizeof(code)))
ffffffffc0205180:	f05fe0ef          	jal	ra,ffffffffc0204084 <copy_to_user>
ffffffffc0205184:	cd49                	beqz	a0,ffffffffc020521e <do_wait+0x1a8>
    __list_del(listelm->prev, listelm->next);
ffffffffc0205186:	6c70                	ld	a2,216(s0)
ffffffffc0205188:	7074                	ld	a3,224(s0)
    if (proc->optr != NULL)
ffffffffc020518a:	10043703          	ld	a4,256(s0)
        proc->optr->yptr = proc->yptr;
ffffffffc020518e:	7c7c                	ld	a5,248(s0)
    prev->next = next;
ffffffffc0205190:	e614                	sd	a3,8(a2)
    next->prev = prev;
ffffffffc0205192:	e290                	sd	a2,0(a3)
    __list_del(listelm->prev, listelm->next);
ffffffffc0205194:	6470                	ld	a2,200(s0)
ffffffffc0205196:	6874                	ld	a3,208(s0)
    prev->next = next;
ffffffffc0205198:	e614                	sd	a3,8(a2)
    next->prev = prev;
ffffffffc020519a:	e290                	sd	a2,0(a3)
    if (proc->optr != NULL)
ffffffffc020519c:	c319                	beqz	a4,ffffffffc02051a2 <do_wait+0x12c>
        proc->optr->yptr = proc->yptr;
ffffffffc020519e:	ff7c                	sd	a5,248(a4)
    if (proc->yptr != NULL)
ffffffffc02051a0:	7c7c                	ld	a5,248(s0)
ffffffffc02051a2:	cbbd                	beqz	a5,ffffffffc0205218 <do_wait+0x1a2>
        proc->yptr->optr = proc->optr;
ffffffffc02051a4:	10e7b023          	sd	a4,256(a5)
    nr_process--;
ffffffffc02051a8:	000c6717          	auipc	a4,0xc6
ffffffffc02051ac:	81070713          	addi	a4,a4,-2032 # ffffffffc02ca9b8 <nr_process>
ffffffffc02051b0:	431c                	lw	a5,0(a4)
ffffffffc02051b2:	37fd                	addiw	a5,a5,-1
ffffffffc02051b4:	c31c                	sw	a5,0(a4)
ffffffffc02051b6:	040a9e63          	bnez	s5,ffffffffc0205212 <do_wait+0x19c>
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc02051ba:	6814                	ld	a3,16(s0)
    return pa2page(PADDR(kva));
ffffffffc02051bc:	c02007b7          	lui	a5,0xc0200
ffffffffc02051c0:	06f6ed63          	bltu	a3,a5,ffffffffc020523a <do_wait+0x1c4>
ffffffffc02051c4:	000c5797          	auipc	a5,0xc5
ffffffffc02051c8:	7d47b783          	ld	a5,2004(a5) # ffffffffc02ca998 <va_pa_offset>
ffffffffc02051cc:	40f687b3          	sub	a5,a3,a5
    if (PPN(pa) >= npage)
ffffffffc02051d0:	83b1                	srli	a5,a5,0xc
ffffffffc02051d2:	000c5717          	auipc	a4,0xc5
ffffffffc02051d6:	7ae73703          	ld	a4,1966(a4) # ffffffffc02ca980 <npage>
ffffffffc02051da:	06e7fc63          	bgeu	a5,a4,ffffffffc0205252 <do_wait+0x1dc>
    return &pages[PPN(pa) - nbase];
ffffffffc02051de:	00003717          	auipc	a4,0x3
ffffffffc02051e2:	9d273703          	ld	a4,-1582(a4) # ffffffffc0207bb0 <nbase>
ffffffffc02051e6:	8f99                	sub	a5,a5,a4
ffffffffc02051e8:	079a                	slli	a5,a5,0x6
ffffffffc02051ea:	000c5517          	auipc	a0,0xc5
ffffffffc02051ee:	79e53503          	ld	a0,1950(a0) # ffffffffc02ca988 <pages>
ffffffffc02051f2:	953e                	add	a0,a0,a5
ffffffffc02051f4:	4589                	li	a1,2
ffffffffc02051f6:	d0ffc0ef          	jal	ra,ffffffffc0201f04 <free_pages>
            kfree(child);
ffffffffc02051fa:	8522                	mv	a0,s0
ffffffffc02051fc:	b9dfc0ef          	jal	ra,ffffffffc0201d98 <kfree>
            return 0;
ffffffffc0205200:	4501                	li	a0,0
ffffffffc0205202:	bf1d                	j	ffffffffc0205138 <do_wait+0xc2>
        intr_enable();
ffffffffc0205204:	f6afb0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0205208:	b73d                	j	ffffffffc0205136 <do_wait+0xc0>
        intr_disable();
ffffffffc020520a:	f6afb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc020520e:	4a85                	li	s5,1
ffffffffc0205210:	b555                	j	ffffffffc02050b4 <do_wait+0x3e>
        intr_enable();
ffffffffc0205212:	f5cfb0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0205216:	b755                	j	ffffffffc02051ba <do_wait+0x144>
        proc->parent->cptr = proc->optr;
ffffffffc0205218:	701c                	ld	a5,32(s0)
ffffffffc020521a:	fbf8                	sd	a4,240(a5)
ffffffffc020521c:	b771                	j	ffffffffc02051a8 <do_wait+0x132>
    if (flag)
ffffffffc020521e:	000a8463          	beqz	s5,ffffffffc0205226 <do_wait+0x1b0>
        intr_enable();
ffffffffc0205222:	f4cfb0ef          	jal	ra,ffffffffc020096e <intr_enable>
        return -E_INVAL;
ffffffffc0205226:	5575                	li	a0,-3
ffffffffc0205228:	bf01                	j	ffffffffc0205138 <do_wait+0xc2>
    if (flag)
ffffffffc020522a:	000a9563          	bnez	s5,ffffffffc0205234 <do_wait+0x1be>
            return do_exit(-E_KILLED);
ffffffffc020522e:	555d                	li	a0,-9
ffffffffc0205230:	fb4ff0ef          	jal	ra,ffffffffc02049e4 <do_exit>
        intr_enable();
ffffffffc0205234:	f3afb0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0205238:	bfdd                	j	ffffffffc020522e <do_wait+0x1b8>
    return pa2page(PADDR(kva));
ffffffffc020523a:	00002617          	auipc	a2,0x2
ffffffffc020523e:	82e60613          	addi	a2,a2,-2002 # ffffffffc0206a68 <default_pmm_manager+0x38>
ffffffffc0205242:	07800593          	li	a1,120
ffffffffc0205246:	00002517          	auipc	a0,0x2
ffffffffc020524a:	84a50513          	addi	a0,a0,-1974 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc020524e:	a00fb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc0205252:	00002617          	auipc	a2,0x2
ffffffffc0205256:	84e60613          	addi	a2,a2,-1970 # ffffffffc0206aa0 <default_pmm_manager+0x70>
ffffffffc020525a:	06a00593          	li	a1,106
ffffffffc020525e:	00002517          	auipc	a0,0x2
ffffffffc0205262:	83250513          	addi	a0,a0,-1998 # ffffffffc0206a90 <default_pmm_manager+0x60>
ffffffffc0205266:	9e8fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020526a <init_main>:

static int
init_main(void *arg)
{
ffffffffc020526a:	1141                	addi	sp,sp,-16
ffffffffc020526c:	e022                	sd	s0,0(sp)
ffffffffc020526e:	e406                	sd	ra,8(sp)
    size_t free_pages_before = nr_free_pages();
ffffffffc0205270:	cd5fc0ef          	jal	ra,ffffffffc0201f44 <nr_free_pages>
ffffffffc0205274:	842a                	mv	s0,a0
    int pid = kernel_thread(user_main, NULL, 0);
ffffffffc0205276:	4601                	li	a2,0
ffffffffc0205278:	4581                	li	a1,0
ffffffffc020527a:	00000517          	auipc	a0,0x0
ffffffffc020527e:	d9650513          	addi	a0,a0,-618 # ffffffffc0205010 <user_main>
ffffffffc0205282:	c50ff0ef          	jal	ra,ffffffffc02046d2 <kernel_thread>
    if (pid <= 0)
ffffffffc0205286:	08a05b63          	blez	a0,ffffffffc020531c <init_main+0xb2>
    {
        panic("create user_main failed: %e", pid);
    }
    set_proc_name(find_proc(pid), "user_main");
ffffffffc020528a:	f00ff0ef          	jal	ra,ffffffffc020498a <find_proc>
ffffffffc020528e:	00002597          	auipc	a1,0x2
ffffffffc0205292:	36a58593          	addi	a1,a1,874 # ffffffffc02075f8 <default_pmm_manager+0xbc8>
ffffffffc0205296:	ec2ff0ef          	jal	ra,ffffffffc0204958 <set_proc_name>

    while (do_wait(0, NULL) == 0)
ffffffffc020529a:	4581                	li	a1,0
ffffffffc020529c:	4501                	li	a0,0
ffffffffc020529e:	dd9ff0ef          	jal	ra,ffffffffc0205076 <do_wait>
ffffffffc02052a2:	dd65                	beqz	a0,ffffffffc020529a <init_main+0x30>
    {
    }
    cprintf("all user-mode processes have quit.\n");
ffffffffc02052a4:	00002517          	auipc	a0,0x2
ffffffffc02052a8:	36450513          	addi	a0,a0,868 # ffffffffc0207608 <default_pmm_manager+0xbd8>
ffffffffc02052ac:	ee9fa0ef          	jal	ra,ffffffffc0200194 <cprintf>
    assert(initproc->cptr == NULL && nr_process == 2);
ffffffffc02052b0:	000c5797          	auipc	a5,0xc5
ffffffffc02052b4:	7007b783          	ld	a5,1792(a5) # ffffffffc02ca9b0 <initproc>
ffffffffc02052b8:	7bf8                	ld	a4,240(a5)
ffffffffc02052ba:	c30d                	beqz	a4,ffffffffc02052dc <init_main+0x72>
ffffffffc02052bc:	00002697          	auipc	a3,0x2
ffffffffc02052c0:	37468693          	addi	a3,a3,884 # ffffffffc0207630 <default_pmm_manager+0xc00>
ffffffffc02052c4:	00001617          	auipc	a2,0x1
ffffffffc02052c8:	3bc60613          	addi	a2,a2,956 # ffffffffc0206680 <commands+0x7f0>
ffffffffc02052cc:	3f400593          	li	a1,1012
ffffffffc02052d0:	00002517          	auipc	a0,0x2
ffffffffc02052d4:	1b850513          	addi	a0,a0,440 # ffffffffc0207488 <default_pmm_manager+0xa58>
ffffffffc02052d8:	976fb0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc02052dc:	000c5697          	auipc	a3,0xc5
ffffffffc02052e0:	6dc6a683          	lw	a3,1756(a3) # ffffffffc02ca9b8 <nr_process>
ffffffffc02052e4:	4709                	li	a4,2
ffffffffc02052e6:	fce69be3          	bne	a3,a4,ffffffffc02052bc <init_main+0x52>
    return listelm->next;
ffffffffc02052ea:	000c5717          	auipc	a4,0xc5
ffffffffc02052ee:	63e70713          	addi	a4,a4,1598 # ffffffffc02ca928 <proc_list>
    assert(list_next(&proc_list) == &initproc->list_link &&
ffffffffc02052f2:	6714                	ld	a3,8(a4)
ffffffffc02052f4:	0c878793          	addi	a5,a5,200
ffffffffc02052f8:	02d78f63          	beq	a5,a3,ffffffffc0205336 <init_main+0xcc>
ffffffffc02052fc:	00002697          	auipc	a3,0x2
ffffffffc0205300:	36468693          	addi	a3,a3,868 # ffffffffc0207660 <default_pmm_manager+0xc30>
ffffffffc0205304:	00001617          	auipc	a2,0x1
ffffffffc0205308:	37c60613          	addi	a2,a2,892 # ffffffffc0206680 <commands+0x7f0>
ffffffffc020530c:	3f500593          	li	a1,1013
ffffffffc0205310:	00002517          	auipc	a0,0x2
ffffffffc0205314:	17850513          	addi	a0,a0,376 # ffffffffc0207488 <default_pmm_manager+0xa58>
ffffffffc0205318:	936fb0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc020531c:	86aa                	mv	a3,a0
        panic("create user_main failed: %e", pid);
ffffffffc020531e:	00002617          	auipc	a2,0x2
ffffffffc0205322:	2ba60613          	addi	a2,a2,698 # ffffffffc02075d8 <default_pmm_manager+0xba8>
ffffffffc0205326:	3ec00593          	li	a1,1004
ffffffffc020532a:	00002517          	auipc	a0,0x2
ffffffffc020532e:	15e50513          	addi	a0,a0,350 # ffffffffc0207488 <default_pmm_manager+0xa58>
ffffffffc0205332:	91cfb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(list_next(&proc_list) == &initproc->list_link &&
ffffffffc0205336:	6318                	ld	a4,0(a4)
ffffffffc0205338:	fce792e3          	bne	a5,a4,ffffffffc02052fc <init_main+0x92>
           list_prev(&proc_list) == &initproc->list_link);
    assert(nr_free_pages() == free_pages_before);
ffffffffc020533c:	c09fc0ef          	jal	ra,ffffffffc0201f44 <nr_free_pages>
ffffffffc0205340:	02850263          	beq	a0,s0,ffffffffc0205364 <init_main+0xfa>
ffffffffc0205344:	00002697          	auipc	a3,0x2
ffffffffc0205348:	37c68693          	addi	a3,a3,892 # ffffffffc02076c0 <default_pmm_manager+0xc90>
ffffffffc020534c:	00001617          	auipc	a2,0x1
ffffffffc0205350:	33460613          	addi	a2,a2,820 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0205354:	3f700593          	li	a1,1015
ffffffffc0205358:	00002517          	auipc	a0,0x2
ffffffffc020535c:	13050513          	addi	a0,a0,304 # ffffffffc0207488 <default_pmm_manager+0xa58>
ffffffffc0205360:	8eefb0ef          	jal	ra,ffffffffc020044e <__panic>
    cprintf("init check memory pass.\n");
ffffffffc0205364:	00002517          	auipc	a0,0x2
ffffffffc0205368:	38450513          	addi	a0,a0,900 # ffffffffc02076e8 <default_pmm_manager+0xcb8>
ffffffffc020536c:	e29fa0ef          	jal	ra,ffffffffc0200194 <cprintf>

    // init 是最后保留的内核线程，不能从 kernel_thread_entry 返回并退出。
    for (;;)
    {
        asm volatile("wfi");
ffffffffc0205370:	10500073          	wfi
ffffffffc0205374:	10500073          	wfi
    for (;;)
ffffffffc0205378:	bfe5                	j	ffffffffc0205370 <init_main+0x106>

ffffffffc020537a <do_yield>:
    current->need_resched = 1;
ffffffffc020537a:	000c5797          	auipc	a5,0xc5
ffffffffc020537e:	6267b783          	ld	a5,1574(a5) # ffffffffc02ca9a0 <current>
ffffffffc0205382:	4705                	li	a4,1
ffffffffc0205384:	ef98                	sd	a4,24(a5)
}
ffffffffc0205386:	4501                	li	a0,0
ffffffffc0205388:	8082                	ret

ffffffffc020538a <do_kill>:
{
ffffffffc020538a:	7179                	addi	sp,sp,-48
ffffffffc020538c:	f022                	sd	s0,32(sp)
ffffffffc020538e:	f406                	sd	ra,40(sp)
ffffffffc0205390:	ec26                	sd	s1,24(sp)
ffffffffc0205392:	e84a                	sd	s2,16(sp)
ffffffffc0205394:	842a                	mv	s0,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205396:	100027f3          	csrr	a5,sstatus
ffffffffc020539a:	8b89                	andi	a5,a5,2
    if (0 < pid && pid < MAX_PID)
ffffffffc020539c:	2501                	sext.w	a0,a0
ffffffffc020539e:	fff4049b          	addiw	s1,s0,-1
ffffffffc02053a2:	e3cd                	bnez	a5,ffffffffc0205444 <do_kill+0xba>
ffffffffc02053a4:	6789                	lui	a5,0x2
ffffffffc02053a6:	17f9                	addi	a5,a5,-2
    return 0;
ffffffffc02053a8:	4901                	li	s2,0
ffffffffc02053aa:	0897e563          	bltu	a5,s1,ffffffffc0205434 <do_kill+0xaa>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc02053ae:	45a9                	li	a1,10
ffffffffc02053b0:	3a6000ef          	jal	ra,ffffffffc0205756 <hash32>
ffffffffc02053b4:	02051793          	slli	a5,a0,0x20
ffffffffc02053b8:	01c7d513          	srli	a0,a5,0x1c
ffffffffc02053bc:	000c1797          	auipc	a5,0xc1
ffffffffc02053c0:	56c78793          	addi	a5,a5,1388 # ffffffffc02c6928 <hash_list>
ffffffffc02053c4:	953e                	add	a0,a0,a5
ffffffffc02053c6:	87aa                	mv	a5,a0
        while ((le = list_next(le)) != list)
ffffffffc02053c8:	a029                	j	ffffffffc02053d2 <do_kill+0x48>
            if (proc->pid == pid)
ffffffffc02053ca:	f2c7a703          	lw	a4,-212(a5)
ffffffffc02053ce:	02870163          	beq	a4,s0,ffffffffc02053f0 <do_kill+0x66>
ffffffffc02053d2:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc02053d4:	fef51be3          	bne	a0,a5,ffffffffc02053ca <do_kill+0x40>
    int ret = -E_INVAL;
ffffffffc02053d8:	5475                	li	s0,-3
    if (flag)
ffffffffc02053da:	00090463          	beqz	s2,ffffffffc02053e2 <do_kill+0x58>
        intr_enable();
ffffffffc02053de:	d90fb0ef          	jal	ra,ffffffffc020096e <intr_enable>
}
ffffffffc02053e2:	70a2                	ld	ra,40(sp)
ffffffffc02053e4:	8522                	mv	a0,s0
ffffffffc02053e6:	7402                	ld	s0,32(sp)
ffffffffc02053e8:	64e2                	ld	s1,24(sp)
ffffffffc02053ea:	6942                	ld	s2,16(sp)
ffffffffc02053ec:	6145                	addi	sp,sp,48
ffffffffc02053ee:	8082                	ret
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc02053f0:	f2878513          	addi	a0,a5,-216
    if (proc != NULL && proc != initproc &&
ffffffffc02053f4:	000c5717          	auipc	a4,0xc5
ffffffffc02053f8:	5bc73703          	ld	a4,1468(a4) # ffffffffc02ca9b0 <initproc>
ffffffffc02053fc:	fca70ee3          	beq	a4,a0,ffffffffc02053d8 <do_kill+0x4e>
        proc->state != PROC_ZOMBIE && !(proc->flags & PF_EXITING))
ffffffffc0205400:	f287a683          	lw	a3,-216(a5)
    if (proc != NULL && proc != initproc &&
ffffffffc0205404:	470d                	li	a4,3
ffffffffc0205406:	fce689e3          	beq	a3,a4,ffffffffc02053d8 <do_kill+0x4e>
        proc->state != PROC_ZOMBIE && !(proc->flags & PF_EXITING))
ffffffffc020540a:	fd87a703          	lw	a4,-40(a5)
ffffffffc020540e:	00177613          	andi	a2,a4,1
ffffffffc0205412:	f279                	bnez	a2,ffffffffc02053d8 <do_kill+0x4e>
        proc->flags |= PF_EXITING;
ffffffffc0205414:	00176713          	ori	a4,a4,1
ffffffffc0205418:	fce7ac23          	sw	a4,-40(a5)
        if (proc->state == PROC_SLEEPING &&
ffffffffc020541c:	4705                	li	a4,1
        ret = 0;
ffffffffc020541e:	4401                	li	s0,0
        if (proc->state == PROC_SLEEPING &&
ffffffffc0205420:	fae69de3          	bne	a3,a4,ffffffffc02053da <do_kill+0x50>
ffffffffc0205424:	4bdc                	lw	a5,20(a5)
ffffffffc0205426:	fa07dae3          	bgez	a5,ffffffffc02053da <do_kill+0x50>
            wakeup_proc(proc);
ffffffffc020542a:	09c000ef          	jal	ra,ffffffffc02054c6 <wakeup_proc>
    if (flag)
ffffffffc020542e:	fa0918e3          	bnez	s2,ffffffffc02053de <do_kill+0x54>
ffffffffc0205432:	bf45                	j	ffffffffc02053e2 <do_kill+0x58>
    int ret = -E_INVAL;
ffffffffc0205434:	5475                	li	s0,-3
}
ffffffffc0205436:	70a2                	ld	ra,40(sp)
ffffffffc0205438:	8522                	mv	a0,s0
ffffffffc020543a:	7402                	ld	s0,32(sp)
ffffffffc020543c:	64e2                	ld	s1,24(sp)
ffffffffc020543e:	6942                	ld	s2,16(sp)
ffffffffc0205440:	6145                	addi	sp,sp,48
ffffffffc0205442:	8082                	ret
ffffffffc0205444:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0205446:	d2efb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
    if (0 < pid && pid < MAX_PID)
ffffffffc020544a:	6789                	lui	a5,0x2
ffffffffc020544c:	17f9                	addi	a5,a5,-2
ffffffffc020544e:	0097e563          	bltu	a5,s1,ffffffffc0205458 <do_kill+0xce>
        return 1;
ffffffffc0205452:	6522                	ld	a0,8(sp)
ffffffffc0205454:	4905                	li	s2,1
ffffffffc0205456:	bfa1                	j	ffffffffc02053ae <do_kill+0x24>
    int ret = -E_INVAL;
ffffffffc0205458:	5475                	li	s0,-3
ffffffffc020545a:	b751                	j	ffffffffc02053de <do_kill+0x54>

ffffffffc020545c <switch_to>:
    .text
    .globl switch_to
    .type switch_to, @function
switch_to:
    # a0 = from, a1 = to. Offsets follow struct context (RV64).
    sd ra, 0(a0)
ffffffffc020545c:	00153023          	sd	ra,0(a0)
    sd sp, 8(a0)
ffffffffc0205460:	00253423          	sd	sp,8(a0)
    sd s0, 16(a0)
ffffffffc0205464:	e900                	sd	s0,16(a0)
    sd s1, 24(a0)
ffffffffc0205466:	ed04                	sd	s1,24(a0)
    sd s2, 32(a0)
ffffffffc0205468:	03253023          	sd	s2,32(a0)
    sd s3, 40(a0)
ffffffffc020546c:	03353423          	sd	s3,40(a0)
    sd s4, 48(a0)
ffffffffc0205470:	03453823          	sd	s4,48(a0)
    sd s5, 56(a0)
ffffffffc0205474:	03553c23          	sd	s5,56(a0)
    sd s6, 64(a0)
ffffffffc0205478:	05653023          	sd	s6,64(a0)
    sd s7, 72(a0)
ffffffffc020547c:	05753423          	sd	s7,72(a0)
    sd s8, 80(a0)
ffffffffc0205480:	05853823          	sd	s8,80(a0)
    sd s9, 88(a0)
ffffffffc0205484:	05953c23          	sd	s9,88(a0)
    sd s10, 96(a0)
ffffffffc0205488:	07a53023          	sd	s10,96(a0)
    sd s11, 104(a0)
ffffffffc020548c:	07b53423          	sd	s11,104(a0)

    ld ra, 0(a1)
ffffffffc0205490:	0005b083          	ld	ra,0(a1)
    ld sp, 8(a1)
ffffffffc0205494:	0085b103          	ld	sp,8(a1)
    ld s0, 16(a1)
ffffffffc0205498:	6980                	ld	s0,16(a1)
    ld s1, 24(a1)
ffffffffc020549a:	6d84                	ld	s1,24(a1)
    ld s2, 32(a1)
ffffffffc020549c:	0205b903          	ld	s2,32(a1)
    ld s3, 40(a1)
ffffffffc02054a0:	0285b983          	ld	s3,40(a1)
    ld s4, 48(a1)
ffffffffc02054a4:	0305ba03          	ld	s4,48(a1)
    ld s5, 56(a1)
ffffffffc02054a8:	0385ba83          	ld	s5,56(a1)
    ld s6, 64(a1)
ffffffffc02054ac:	0405bb03          	ld	s6,64(a1)
    ld s7, 72(a1)
ffffffffc02054b0:	0485bb83          	ld	s7,72(a1)
    ld s8, 80(a1)
ffffffffc02054b4:	0505bc03          	ld	s8,80(a1)
    ld s9, 88(a1)
ffffffffc02054b8:	0585bc83          	ld	s9,88(a1)
    ld s10, 96(a1)
ffffffffc02054bc:	0605bd03          	ld	s10,96(a1)
    ld s11, 104(a1)
ffffffffc02054c0:	0685bd83          	ld	s11,104(a1)

    ret
ffffffffc02054c4:	8082                	ret

ffffffffc02054c6 <wakeup_proc>:
#include <sched.h>
#include <assert.h>

void wakeup_proc(struct proc_struct *proc)
{
    assert(proc->state != PROC_ZOMBIE);
ffffffffc02054c6:	4118                	lw	a4,0(a0)
{
ffffffffc02054c8:	1101                	addi	sp,sp,-32
ffffffffc02054ca:	ec06                	sd	ra,24(sp)
ffffffffc02054cc:	e822                	sd	s0,16(sp)
ffffffffc02054ce:	e426                	sd	s1,8(sp)
    assert(proc->state != PROC_ZOMBIE);
ffffffffc02054d0:	478d                	li	a5,3
ffffffffc02054d2:	04f70b63          	beq	a4,a5,ffffffffc0205528 <wakeup_proc+0x62>
ffffffffc02054d6:	842a                	mv	s0,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02054d8:	100027f3          	csrr	a5,sstatus
ffffffffc02054dc:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02054de:	4481                	li	s1,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02054e0:	ef9d                	bnez	a5,ffffffffc020551e <wakeup_proc+0x58>
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        if (proc->state != PROC_RUNNABLE)
ffffffffc02054e2:	4789                	li	a5,2
ffffffffc02054e4:	02f70163          	beq	a4,a5,ffffffffc0205506 <wakeup_proc+0x40>
        {
            proc->state = PROC_RUNNABLE;
ffffffffc02054e8:	c01c                	sw	a5,0(s0)
            proc->wait_state = 0;
ffffffffc02054ea:	0e042623          	sw	zero,236(s0)
    if (flag)
ffffffffc02054ee:	e491                	bnez	s1,ffffffffc02054fa <wakeup_proc+0x34>
        {
            warn("wakeup runnable process.\n");
        }
    }
    local_intr_restore(intr_flag);
}
ffffffffc02054f0:	60e2                	ld	ra,24(sp)
ffffffffc02054f2:	6442                	ld	s0,16(sp)
ffffffffc02054f4:	64a2                	ld	s1,8(sp)
ffffffffc02054f6:	6105                	addi	sp,sp,32
ffffffffc02054f8:	8082                	ret
ffffffffc02054fa:	6442                	ld	s0,16(sp)
ffffffffc02054fc:	60e2                	ld	ra,24(sp)
ffffffffc02054fe:	64a2                	ld	s1,8(sp)
ffffffffc0205500:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0205502:	c6cfb06f          	j	ffffffffc020096e <intr_enable>
            warn("wakeup runnable process.\n");
ffffffffc0205506:	00002617          	auipc	a2,0x2
ffffffffc020550a:	23a60613          	addi	a2,a2,570 # ffffffffc0207740 <default_pmm_manager+0xd10>
ffffffffc020550e:	45d1                	li	a1,20
ffffffffc0205510:	00002517          	auipc	a0,0x2
ffffffffc0205514:	21850513          	addi	a0,a0,536 # ffffffffc0207728 <default_pmm_manager+0xcf8>
ffffffffc0205518:	f9ffa0ef          	jal	ra,ffffffffc02004b6 <__warn>
ffffffffc020551c:	bfc9                	j	ffffffffc02054ee <wakeup_proc+0x28>
        intr_disable();
ffffffffc020551e:	c56fb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        if (proc->state != PROC_RUNNABLE)
ffffffffc0205522:	4018                	lw	a4,0(s0)
        return 1;
ffffffffc0205524:	4485                	li	s1,1
ffffffffc0205526:	bf75                	j	ffffffffc02054e2 <wakeup_proc+0x1c>
    assert(proc->state != PROC_ZOMBIE);
ffffffffc0205528:	00002697          	auipc	a3,0x2
ffffffffc020552c:	1e068693          	addi	a3,a3,480 # ffffffffc0207708 <default_pmm_manager+0xcd8>
ffffffffc0205530:	00001617          	auipc	a2,0x1
ffffffffc0205534:	15060613          	addi	a2,a2,336 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0205538:	45a5                	li	a1,9
ffffffffc020553a:	00002517          	auipc	a0,0x2
ffffffffc020553e:	1ee50513          	addi	a0,a0,494 # ffffffffc0207728 <default_pmm_manager+0xcf8>
ffffffffc0205542:	f0dfa0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0205546 <schedule>:
//LAB4 function3 YOUR CODE
//2510720 董隽仪

void
schedule(void)
{
ffffffffc0205546:	1141                	addi	sp,sp,-16
ffffffffc0205548:	e406                	sd	ra,8(sp)
ffffffffc020554a:	e022                	sd	s0,0(sp)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020554c:	100027f3          	csrr	a5,sstatus
ffffffffc0205550:	8b89                	andi	a5,a5,2
ffffffffc0205552:	4401                	li	s0,0
ffffffffc0205554:	eba5                	bnez	a5,ffffffffc02055c4 <schedule+0x7e>
    bool intr_flag;
    local_intr_save(intr_flag);
    current->need_resched = 0;
ffffffffc0205556:	000c5817          	auipc	a6,0xc5
ffffffffc020555a:	44a83803          	ld	a6,1098(a6) # ffffffffc02ca9a0 <current>
ffffffffc020555e:	00083c23          	sd	zero,24(a6)

    // 从当前线程的下一个节点开始，最多扫描进程链表一圈。
    list_entry_t *head = &proc_list;
    list_entry_t *start = current == idleproc ? head : &current->list_link;
ffffffffc0205562:	000c5517          	auipc	a0,0xc5
ffffffffc0205566:	44653503          	ld	a0,1094(a0) # ffffffffc02ca9a8 <idleproc>
ffffffffc020556a:	04a80763          	beq	a6,a0,ffffffffc02055b8 <schedule+0x72>
ffffffffc020556e:	0c880693          	addi	a3,a6,200
ffffffffc0205572:	000c5617          	auipc	a2,0xc5
ffffffffc0205576:	3b660613          	addi	a2,a2,950 # ffffffffc02ca928 <proc_list>
    list_entry_t *entry = start;
ffffffffc020557a:	87b6                	mv	a5,a3
    {
        entry = list_next(entry);
        if (entry != head)
        {
            struct proc_struct *candidate = le2proc(entry, list_link);
            if (candidate->state == PROC_RUNNABLE)
ffffffffc020557c:	4589                	li	a1,2
ffffffffc020557e:	679c                	ld	a5,8(a5)
        if (entry != head)
ffffffffc0205580:	00c78663          	beq	a5,a2,ffffffffc020558c <schedule+0x46>
            if (candidate->state == PROC_RUNNABLE)
ffffffffc0205584:	f387a703          	lw	a4,-200(a5) # 1f38 <_binary_obj___user_faultread_out_size-0x83c8>
ffffffffc0205588:	02b70063          	beq	a4,a1,ffffffffc02055a8 <schedule+0x62>
            {
                next = candidate;
                break;
            }
        }
    } while (entry != start);
ffffffffc020558c:	fef699e3          	bne	a3,a5,ffffffffc020557e <schedule+0x38>

    next->runs++;
ffffffffc0205590:	451c                	lw	a5,8(a0)
ffffffffc0205592:	2785                	addiw	a5,a5,1
ffffffffc0205594:	c51c                	sw	a5,8(a0)
    if (next != current)
ffffffffc0205596:	00a80463          	beq	a6,a0,ffffffffc020559e <schedule+0x58>
    {
        proc_run(next);
ffffffffc020559a:	b56ff0ef          	jal	ra,ffffffffc02048f0 <proc_run>
    if (flag)
ffffffffc020559e:	e801                	bnez	s0,ffffffffc02055ae <schedule+0x68>
    }
    local_intr_restore(intr_flag);
}
ffffffffc02055a0:	60a2                	ld	ra,8(sp)
ffffffffc02055a2:	6402                	ld	s0,0(sp)
ffffffffc02055a4:	0141                	addi	sp,sp,16
ffffffffc02055a6:	8082                	ret
            struct proc_struct *candidate = le2proc(entry, list_link);
ffffffffc02055a8:	f3878513          	addi	a0,a5,-200
ffffffffc02055ac:	b7d5                	j	ffffffffc0205590 <schedule+0x4a>
}
ffffffffc02055ae:	6402                	ld	s0,0(sp)
ffffffffc02055b0:	60a2                	ld	ra,8(sp)
ffffffffc02055b2:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc02055b4:	bbafb06f          	j	ffffffffc020096e <intr_enable>
    list_entry_t *start = current == idleproc ? head : &current->list_link;
ffffffffc02055b8:	000c5617          	auipc	a2,0xc5
ffffffffc02055bc:	37060613          	addi	a2,a2,880 # ffffffffc02ca928 <proc_list>
ffffffffc02055c0:	86b2                	mv	a3,a2
ffffffffc02055c2:	bf65                	j	ffffffffc020557a <schedule+0x34>
        intr_disable();
ffffffffc02055c4:	bb0fb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc02055c8:	4405                	li	s0,1
ffffffffc02055ca:	b771                	j	ffffffffc0205556 <schedule+0x10>

ffffffffc02055cc <sys_getpid>:
    }
    return do_kill((int)arg[0]);
}

static int sys_getpid(uint64_t arg[]) {
    return current->pid;
ffffffffc02055cc:	000c5797          	auipc	a5,0xc5
ffffffffc02055d0:	3d47b783          	ld	a5,980(a5) # ffffffffc02ca9a0 <current>
}
ffffffffc02055d4:	43c8                	lw	a0,4(a5)
ffffffffc02055d6:	8082                	ret

ffffffffc02055d8 <sys_pgdir>:
}

static int sys_pgdir(uint64_t arg[]) {
    /* pmm.h declares print_pgdir(), but this tree has no implementation. */
    return -E_UNIMP;
}
ffffffffc02055d8:	5531                	li	a0,-20
ffffffffc02055da:	8082                	ret

ffffffffc02055dc <sys_putc>:
    cputchar((int)(unsigned char)arg[0]);
ffffffffc02055dc:	00054503          	lbu	a0,0(a0)
static int sys_putc(uint64_t arg[]) {
ffffffffc02055e0:	1141                	addi	sp,sp,-16
ffffffffc02055e2:	e406                	sd	ra,8(sp)
    cputchar((int)(unsigned char)arg[0]);
ffffffffc02055e4:	be7fa0ef          	jal	ra,ffffffffc02001ca <cputchar>
}
ffffffffc02055e8:	60a2                	ld	ra,8(sp)
ffffffffc02055ea:	4501                	li	a0,0
ffffffffc02055ec:	0141                	addi	sp,sp,16
ffffffffc02055ee:	8082                	ret

ffffffffc02055f0 <sys_kill>:
    if ((int64_t)arg[0] <= 0 || arg[0] >= MAX_PID) {
ffffffffc02055f0:	6108                	ld	a0,0(a0)
ffffffffc02055f2:	6789                	lui	a5,0x2
ffffffffc02055f4:	17f9                	addi	a5,a5,-2
ffffffffc02055f6:	fff50713          	addi	a4,a0,-1
ffffffffc02055fa:	00e7e563          	bltu	a5,a4,ffffffffc0205604 <sys_kill+0x14>
    return do_kill((int)arg[0]);
ffffffffc02055fe:	2501                	sext.w	a0,a0
ffffffffc0205600:	d8bff06f          	j	ffffffffc020538a <do_kill>
}
ffffffffc0205604:	5575                	li	a0,-3
ffffffffc0205606:	8082                	ret

ffffffffc0205608 <sys_yield>:
    return do_yield();
ffffffffc0205608:	d73ff06f          	j	ffffffffc020537a <do_yield>

ffffffffc020560c <sys_exec>:
static int sys_exec(uint64_t arg[]) {
ffffffffc020560c:	7179                	addi	sp,sp,-48
ffffffffc020560e:	f022                	sd	s0,32(sp)
    const char *name = (const char *)(uintptr_t)arg[0];
ffffffffc0205610:	6100                	ld	s0,0(a0)
static int sys_exec(uint64_t arg[]) {
ffffffffc0205612:	ec26                	sd	s1,24(sp)
    size_t len = (size_t)arg[1];
ffffffffc0205614:	6504                	ld	s1,8(a0)
static int sys_exec(uint64_t arg[]) {
ffffffffc0205616:	e84a                	sd	s2,16(sp)
ffffffffc0205618:	e44e                	sd	s3,8(sp)
ffffffffc020561a:	f406                	sd	ra,40(sp)
ffffffffc020561c:	e052                	sd	s4,0(sp)
    if (len > (uintptr_t)-1 - (uintptr_t)name ||
ffffffffc020561e:	fff44793          	not	a5,s0
    unsigned char *binary = (unsigned char *)(uintptr_t)arg[2];
ffffffffc0205622:	01053903          	ld	s2,16(a0)
    size_t size = (size_t)arg[3];
ffffffffc0205626:	01853983          	ld	s3,24(a0)
    if (len > (uintptr_t)-1 - (uintptr_t)name ||
ffffffffc020562a:	0497e963          	bltu	a5,s1,ffffffffc020567c <sys_exec+0x70>
        size > (uintptr_t)-1 - (uintptr_t)binary ||
ffffffffc020562e:	fff94793          	not	a5,s2
    if (len > (uintptr_t)-1 - (uintptr_t)name ||
ffffffffc0205632:	0537e563          	bltu	a5,s3,ffffffffc020567c <sys_exec+0x70>
        !user_mem_check(current->mm, (uintptr_t)name, len, 0) ||
ffffffffc0205636:	000c5a17          	auipc	s4,0xc5
ffffffffc020563a:	36aa0a13          	addi	s4,s4,874 # ffffffffc02ca9a0 <current>
ffffffffc020563e:	000a3783          	ld	a5,0(s4)
ffffffffc0205642:	4681                	li	a3,0
ffffffffc0205644:	8626                	mv	a2,s1
ffffffffc0205646:	7788                	ld	a0,40(a5)
ffffffffc0205648:	85a2                	mv	a1,s0
ffffffffc020564a:	ff2fe0ef          	jal	ra,ffffffffc0203e3c <user_mem_check>
        size > (uintptr_t)-1 - (uintptr_t)binary ||
ffffffffc020564e:	c51d                	beqz	a0,ffffffffc020567c <sys_exec+0x70>
        !user_mem_check(current->mm, (uintptr_t)binary, size, 0)) {
ffffffffc0205650:	000a3783          	ld	a5,0(s4)
ffffffffc0205654:	4681                	li	a3,0
ffffffffc0205656:	864e                	mv	a2,s3
ffffffffc0205658:	7788                	ld	a0,40(a5)
ffffffffc020565a:	85ca                	mv	a1,s2
ffffffffc020565c:	fe0fe0ef          	jal	ra,ffffffffc0203e3c <user_mem_check>
        !user_mem_check(current->mm, (uintptr_t)name, len, 0) ||
ffffffffc0205660:	cd11                	beqz	a0,ffffffffc020567c <sys_exec+0x70>
    return do_execve(name, len, binary, size);
ffffffffc0205662:	8522                	mv	a0,s0
}
ffffffffc0205664:	7402                	ld	s0,32(sp)
ffffffffc0205666:	70a2                	ld	ra,40(sp)
ffffffffc0205668:	6a02                	ld	s4,0(sp)
    return do_execve(name, len, binary, size);
ffffffffc020566a:	86ce                	mv	a3,s3
ffffffffc020566c:	864a                	mv	a2,s2
}
ffffffffc020566e:	69a2                	ld	s3,8(sp)
ffffffffc0205670:	6942                	ld	s2,16(sp)
    return do_execve(name, len, binary, size);
ffffffffc0205672:	85a6                	mv	a1,s1
}
ffffffffc0205674:	64e2                	ld	s1,24(sp)
ffffffffc0205676:	6145                	addi	sp,sp,48
    return do_execve(name, len, binary, size);
ffffffffc0205678:	c3eff06f          	j	ffffffffc0204ab6 <do_execve>
}
ffffffffc020567c:	70a2                	ld	ra,40(sp)
ffffffffc020567e:	7402                	ld	s0,32(sp)
ffffffffc0205680:	64e2                	ld	s1,24(sp)
ffffffffc0205682:	6942                	ld	s2,16(sp)
ffffffffc0205684:	69a2                	ld	s3,8(sp)
ffffffffc0205686:	6a02                	ld	s4,0(sp)
ffffffffc0205688:	5575                	li	a0,-3
ffffffffc020568a:	6145                	addi	sp,sp,48
ffffffffc020568c:	8082                	ret

ffffffffc020568e <sys_wait>:
static int sys_wait(uint64_t arg[]) {
ffffffffc020568e:	1101                	addi	sp,sp,-32
ffffffffc0205690:	e426                	sd	s1,8(sp)
    int *store = (int *)(uintptr_t)arg[1];
ffffffffc0205692:	6504                	ld	s1,8(a0)
static int sys_wait(uint64_t arg[]) {
ffffffffc0205694:	e822                	sd	s0,16(sp)
ffffffffc0205696:	ec06                	sd	ra,24(sp)
ffffffffc0205698:	842a                	mv	s0,a0
    if (store != NULL && !user_mem_check(current->mm, (uintptr_t)store,
ffffffffc020569a:	cc81                	beqz	s1,ffffffffc02056b2 <sys_wait+0x24>
ffffffffc020569c:	000c5797          	auipc	a5,0xc5
ffffffffc02056a0:	3047b783          	ld	a5,772(a5) # ffffffffc02ca9a0 <current>
ffffffffc02056a4:	7788                	ld	a0,40(a5)
ffffffffc02056a6:	4685                	li	a3,1
ffffffffc02056a8:	4611                	li	a2,4
ffffffffc02056aa:	85a6                	mv	a1,s1
ffffffffc02056ac:	f90fe0ef          	jal	ra,ffffffffc0203e3c <user_mem_check>
ffffffffc02056b0:	c909                	beqz	a0,ffffffffc02056c2 <sys_wait+0x34>
    return do_wait((int)arg[0], store);
ffffffffc02056b2:	4008                	lw	a0,0(s0)
}
ffffffffc02056b4:	6442                	ld	s0,16(sp)
ffffffffc02056b6:	60e2                	ld	ra,24(sp)
    return do_wait((int)arg[0], store);
ffffffffc02056b8:	85a6                	mv	a1,s1
}
ffffffffc02056ba:	64a2                	ld	s1,8(sp)
ffffffffc02056bc:	6105                	addi	sp,sp,32
    return do_wait((int)arg[0], store);
ffffffffc02056be:	9b9ff06f          	j	ffffffffc0205076 <do_wait>
}
ffffffffc02056c2:	60e2                	ld	ra,24(sp)
ffffffffc02056c4:	6442                	ld	s0,16(sp)
ffffffffc02056c6:	64a2                	ld	s1,8(sp)
ffffffffc02056c8:	5575                	li	a0,-3
ffffffffc02056ca:	6105                	addi	sp,sp,32
ffffffffc02056cc:	8082                	ret

ffffffffc02056ce <sys_fork>:
    return do_fork(0, current->tf->gpr.sp, current->tf);
ffffffffc02056ce:	000c5797          	auipc	a5,0xc5
ffffffffc02056d2:	2d27b783          	ld	a5,722(a5) # ffffffffc02ca9a0 <current>
ffffffffc02056d6:	73d0                	ld	a2,160(a5)
ffffffffc02056d8:	4501                	li	a0,0
ffffffffc02056da:	6a0c                	ld	a1,16(a2)
ffffffffc02056dc:	c23fe06f          	j	ffffffffc02042fe <do_fork>

ffffffffc02056e0 <sys_exit>:
    return do_exit((int)arg[0]);
ffffffffc02056e0:	4108                	lw	a0,0(a0)
ffffffffc02056e2:	b02ff06f          	j	ffffffffc02049e4 <do_exit>

ffffffffc02056e6 <syscall>:
    [SYS_pgdir]             sys_pgdir,
};

#define NUM_SYSCALLS        ((sizeof(syscalls)) / (sizeof(syscalls[0])))

void syscall(void) {
ffffffffc02056e6:	7139                	addi	sp,sp,-64
ffffffffc02056e8:	fc06                	sd	ra,56(sp)
ffffffffc02056ea:	f822                	sd	s0,48(sp)
    assert(current != NULL && current->tf != NULL);
ffffffffc02056ec:	000c5797          	auipc	a5,0xc5
ffffffffc02056f0:	2b47b783          	ld	a5,692(a5) # ffffffffc02ca9a0 <current>
ffffffffc02056f4:	c3a9                	beqz	a5,ffffffffc0205736 <syscall+0x50>
ffffffffc02056f6:	73c0                	ld	s0,160(a5)
ffffffffc02056f8:	cc1d                	beqz	s0,ffffffffc0205736 <syscall+0x50>
    struct trapframe *tf = current->tf;
    uintptr_t num = tf->gpr.a0;
    uint64_t args[5] = {
ffffffffc02056fa:	6c28                	ld	a0,88(s0)
ffffffffc02056fc:	7c38                	ld	a4,120(s0)
ffffffffc02056fe:	702c                	ld	a1,96(s0)
ffffffffc0205700:	7430                	ld	a2,104(s0)
ffffffffc0205702:	7834                	ld	a3,112(s0)
    uintptr_t num = tf->gpr.a0;
ffffffffc0205704:	683c                	ld	a5,80(s0)
    uint64_t args[5] = {
ffffffffc0205706:	e42a                	sd	a0,8(sp)
ffffffffc0205708:	f43a                	sd	a4,40(sp)
ffffffffc020570a:	e82e                	sd	a1,16(sp)
ffffffffc020570c:	ec32                	sd	a2,24(sp)
ffffffffc020570e:	f036                	sd	a3,32(sp)
        tf->gpr.a1, tf->gpr.a2, tf->gpr.a3, tf->gpr.a4, tf->gpr.a5
    };
    int ret = -E_INVAL;
    if (num < NUM_SYSCALLS && syscalls[num] != NULL) {
ffffffffc0205710:	477d                	li	a4,31
ffffffffc0205712:	5575                	li	a0,-3
ffffffffc0205714:	00f76c63          	bltu	a4,a5,ffffffffc020572c <syscall+0x46>
ffffffffc0205718:	078e                	slli	a5,a5,0x3
ffffffffc020571a:	00002717          	auipc	a4,0x2
ffffffffc020571e:	08670713          	addi	a4,a4,134 # ffffffffc02077a0 <syscalls>
ffffffffc0205722:	97ba                	add	a5,a5,a4
ffffffffc0205724:	639c                	ld	a5,0(a5)
ffffffffc0205726:	c399                	beqz	a5,ffffffffc020572c <syscall+0x46>
        ret = syscalls[num](args);
ffffffffc0205728:	0028                	addi	a0,sp,8
ffffffffc020572a:	9782                	jalr	a5
    }
    tf->gpr.a0 = (uintptr_t)(intptr_t)ret;
}
ffffffffc020572c:	70e2                	ld	ra,56(sp)
    tf->gpr.a0 = (uintptr_t)(intptr_t)ret;
ffffffffc020572e:	e828                	sd	a0,80(s0)
}
ffffffffc0205730:	7442                	ld	s0,48(sp)
ffffffffc0205732:	6121                	addi	sp,sp,64
ffffffffc0205734:	8082                	ret
    assert(current != NULL && current->tf != NULL);
ffffffffc0205736:	00002697          	auipc	a3,0x2
ffffffffc020573a:	02a68693          	addi	a3,a3,42 # ffffffffc0207760 <default_pmm_manager+0xd30>
ffffffffc020573e:	00001617          	auipc	a2,0x1
ffffffffc0205742:	f4260613          	addi	a2,a2,-190 # ffffffffc0206680 <commands+0x7f0>
ffffffffc0205746:	05600593          	li	a1,86
ffffffffc020574a:	00002517          	auipc	a0,0x2
ffffffffc020574e:	03e50513          	addi	a0,a0,62 # ffffffffc0207788 <default_pmm_manager+0xd58>
ffffffffc0205752:	cfdfa0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0205756 <hash32>:
 *
 * High bits are more random, so we use them.
 * */
uint32_t
hash32(uint32_t val, unsigned int bits) {
    uint32_t hash = val * GOLDEN_RATIO_PRIME_32;
ffffffffc0205756:	9e3707b7          	lui	a5,0x9e370
ffffffffc020575a:	2785                	addiw	a5,a5,1
ffffffffc020575c:	02a7853b          	mulw	a0,a5,a0
    return (hash >> (32 - bits));
ffffffffc0205760:	02000793          	li	a5,32
ffffffffc0205764:	9f8d                	subw	a5,a5,a1
}
ffffffffc0205766:	00f5553b          	srlw	a0,a0,a5
ffffffffc020576a:	8082                	ret

ffffffffc020576c <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
ffffffffc020576c:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0205770:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
ffffffffc0205772:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0205776:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
ffffffffc0205778:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc020577c:	f022                	sd	s0,32(sp)
ffffffffc020577e:	ec26                	sd	s1,24(sp)
ffffffffc0205780:	e84a                	sd	s2,16(sp)
ffffffffc0205782:	f406                	sd	ra,40(sp)
ffffffffc0205784:	e44e                	sd	s3,8(sp)
ffffffffc0205786:	84aa                	mv	s1,a0
ffffffffc0205788:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
ffffffffc020578a:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
ffffffffc020578e:	2a01                	sext.w	s4,s4
    if (num >= base) {
ffffffffc0205790:	03067e63          	bgeu	a2,a6,ffffffffc02057cc <printnum+0x60>
ffffffffc0205794:	89be                	mv	s3,a5
        while (-- width > 0)
ffffffffc0205796:	00805763          	blez	s0,ffffffffc02057a4 <printnum+0x38>
ffffffffc020579a:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
ffffffffc020579c:	85ca                	mv	a1,s2
ffffffffc020579e:	854e                	mv	a0,s3
ffffffffc02057a0:	9482                	jalr	s1
        while (-- width > 0)
ffffffffc02057a2:	fc65                	bnez	s0,ffffffffc020579a <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02057a4:	1a02                	slli	s4,s4,0x20
ffffffffc02057a6:	00002797          	auipc	a5,0x2
ffffffffc02057aa:	0fa78793          	addi	a5,a5,250 # ffffffffc02078a0 <syscalls+0x100>
ffffffffc02057ae:	020a5a13          	srli	s4,s4,0x20
ffffffffc02057b2:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
ffffffffc02057b4:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02057b6:	000a4503          	lbu	a0,0(s4)
}
ffffffffc02057ba:	70a2                	ld	ra,40(sp)
ffffffffc02057bc:	69a2                	ld	s3,8(sp)
ffffffffc02057be:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02057c0:	85ca                	mv	a1,s2
ffffffffc02057c2:	87a6                	mv	a5,s1
}
ffffffffc02057c4:	6942                	ld	s2,16(sp)
ffffffffc02057c6:	64e2                	ld	s1,24(sp)
ffffffffc02057c8:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02057ca:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
ffffffffc02057cc:	03065633          	divu	a2,a2,a6
ffffffffc02057d0:	8722                	mv	a4,s0
ffffffffc02057d2:	f9bff0ef          	jal	ra,ffffffffc020576c <printnum>
ffffffffc02057d6:	b7f9                	j	ffffffffc02057a4 <printnum+0x38>

ffffffffc02057d8 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
ffffffffc02057d8:	7119                	addi	sp,sp,-128
ffffffffc02057da:	f4a6                	sd	s1,104(sp)
ffffffffc02057dc:	f0ca                	sd	s2,96(sp)
ffffffffc02057de:	ecce                	sd	s3,88(sp)
ffffffffc02057e0:	e8d2                	sd	s4,80(sp)
ffffffffc02057e2:	e4d6                	sd	s5,72(sp)
ffffffffc02057e4:	e0da                	sd	s6,64(sp)
ffffffffc02057e6:	fc5e                	sd	s7,56(sp)
ffffffffc02057e8:	f06a                	sd	s10,32(sp)
ffffffffc02057ea:	fc86                	sd	ra,120(sp)
ffffffffc02057ec:	f8a2                	sd	s0,112(sp)
ffffffffc02057ee:	f862                	sd	s8,48(sp)
ffffffffc02057f0:	f466                	sd	s9,40(sp)
ffffffffc02057f2:	ec6e                	sd	s11,24(sp)
ffffffffc02057f4:	892a                	mv	s2,a0
ffffffffc02057f6:	84ae                	mv	s1,a1
ffffffffc02057f8:	8d32                	mv	s10,a2
ffffffffc02057fa:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc02057fc:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
ffffffffc0205800:	5b7d                	li	s6,-1
ffffffffc0205802:	00002a97          	auipc	s5,0x2
ffffffffc0205806:	0caa8a93          	addi	s5,s5,202 # ffffffffc02078cc <syscalls+0x12c>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc020580a:	00002b97          	auipc	s7,0x2
ffffffffc020580e:	2deb8b93          	addi	s7,s7,734 # ffffffffc0207ae8 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205812:	000d4503          	lbu	a0,0(s10)
ffffffffc0205816:	001d0413          	addi	s0,s10,1
ffffffffc020581a:	01350a63          	beq	a0,s3,ffffffffc020582e <vprintfmt+0x56>
            if (ch == '\0') {
ffffffffc020581e:	c121                	beqz	a0,ffffffffc020585e <vprintfmt+0x86>
            putch(ch, putdat);
ffffffffc0205820:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205822:	0405                	addi	s0,s0,1
            putch(ch, putdat);
ffffffffc0205824:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205826:	fff44503          	lbu	a0,-1(s0)
ffffffffc020582a:	ff351ae3          	bne	a0,s3,ffffffffc020581e <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020582e:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
ffffffffc0205832:	02000793          	li	a5,32
        lflag = altflag = 0;
ffffffffc0205836:	4c81                	li	s9,0
ffffffffc0205838:	4881                	li	a7,0
        width = precision = -1;
ffffffffc020583a:	5c7d                	li	s8,-1
ffffffffc020583c:	5dfd                	li	s11,-1
ffffffffc020583e:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
ffffffffc0205842:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205844:	fdd6059b          	addiw	a1,a2,-35
ffffffffc0205848:	0ff5f593          	zext.b	a1,a1
ffffffffc020584c:	00140d13          	addi	s10,s0,1
ffffffffc0205850:	04b56263          	bltu	a0,a1,ffffffffc0205894 <vprintfmt+0xbc>
ffffffffc0205854:	058a                	slli	a1,a1,0x2
ffffffffc0205856:	95d6                	add	a1,a1,s5
ffffffffc0205858:	4194                	lw	a3,0(a1)
ffffffffc020585a:	96d6                	add	a3,a3,s5
ffffffffc020585c:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
ffffffffc020585e:	70e6                	ld	ra,120(sp)
ffffffffc0205860:	7446                	ld	s0,112(sp)
ffffffffc0205862:	74a6                	ld	s1,104(sp)
ffffffffc0205864:	7906                	ld	s2,96(sp)
ffffffffc0205866:	69e6                	ld	s3,88(sp)
ffffffffc0205868:	6a46                	ld	s4,80(sp)
ffffffffc020586a:	6aa6                	ld	s5,72(sp)
ffffffffc020586c:	6b06                	ld	s6,64(sp)
ffffffffc020586e:	7be2                	ld	s7,56(sp)
ffffffffc0205870:	7c42                	ld	s8,48(sp)
ffffffffc0205872:	7ca2                	ld	s9,40(sp)
ffffffffc0205874:	7d02                	ld	s10,32(sp)
ffffffffc0205876:	6de2                	ld	s11,24(sp)
ffffffffc0205878:	6109                	addi	sp,sp,128
ffffffffc020587a:	8082                	ret
            padc = '0';
ffffffffc020587c:	87b2                	mv	a5,a2
            goto reswitch;
ffffffffc020587e:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205882:	846a                	mv	s0,s10
ffffffffc0205884:	00140d13          	addi	s10,s0,1
ffffffffc0205888:	fdd6059b          	addiw	a1,a2,-35
ffffffffc020588c:	0ff5f593          	zext.b	a1,a1
ffffffffc0205890:	fcb572e3          	bgeu	a0,a1,ffffffffc0205854 <vprintfmt+0x7c>
            putch('%', putdat);
ffffffffc0205894:	85a6                	mv	a1,s1
ffffffffc0205896:	02500513          	li	a0,37
ffffffffc020589a:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
ffffffffc020589c:	fff44783          	lbu	a5,-1(s0)
ffffffffc02058a0:	8d22                	mv	s10,s0
ffffffffc02058a2:	f73788e3          	beq	a5,s3,ffffffffc0205812 <vprintfmt+0x3a>
ffffffffc02058a6:	ffed4783          	lbu	a5,-2(s10)
ffffffffc02058aa:	1d7d                	addi	s10,s10,-1
ffffffffc02058ac:	ff379de3          	bne	a5,s3,ffffffffc02058a6 <vprintfmt+0xce>
ffffffffc02058b0:	b78d                	j	ffffffffc0205812 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
ffffffffc02058b2:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
ffffffffc02058b6:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc02058ba:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
ffffffffc02058bc:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
ffffffffc02058c0:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc02058c4:	02d86463          	bltu	a6,a3,ffffffffc02058ec <vprintfmt+0x114>
                ch = *fmt;
ffffffffc02058c8:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
ffffffffc02058cc:	002c169b          	slliw	a3,s8,0x2
ffffffffc02058d0:	0186873b          	addw	a4,a3,s8
ffffffffc02058d4:	0017171b          	slliw	a4,a4,0x1
ffffffffc02058d8:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
ffffffffc02058da:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
ffffffffc02058de:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
ffffffffc02058e0:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
ffffffffc02058e4:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc02058e8:	fed870e3          	bgeu	a6,a3,ffffffffc02058c8 <vprintfmt+0xf0>
            if (width < 0)
ffffffffc02058ec:	f40ddce3          	bgez	s11,ffffffffc0205844 <vprintfmt+0x6c>
                width = precision, precision = -1;
ffffffffc02058f0:	8de2                	mv	s11,s8
ffffffffc02058f2:	5c7d                	li	s8,-1
ffffffffc02058f4:	bf81                	j	ffffffffc0205844 <vprintfmt+0x6c>
            if (width < 0)
ffffffffc02058f6:	fffdc693          	not	a3,s11
ffffffffc02058fa:	96fd                	srai	a3,a3,0x3f
ffffffffc02058fc:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205900:	00144603          	lbu	a2,1(s0)
ffffffffc0205904:	2d81                	sext.w	s11,s11
ffffffffc0205906:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205908:	bf35                	j	ffffffffc0205844 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
ffffffffc020590a:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020590e:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
ffffffffc0205912:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205914:	846a                	mv	s0,s10
            goto process_precision;
ffffffffc0205916:	bfd9                	j	ffffffffc02058ec <vprintfmt+0x114>
    if (lflag >= 2) {
ffffffffc0205918:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc020591a:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc020591e:	01174463          	blt	a4,a7,ffffffffc0205926 <vprintfmt+0x14e>
    else if (lflag) {
ffffffffc0205922:	1a088e63          	beqz	a7,ffffffffc0205ade <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
ffffffffc0205926:	000a3603          	ld	a2,0(s4)
ffffffffc020592a:	46c1                	li	a3,16
ffffffffc020592c:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
ffffffffc020592e:	2781                	sext.w	a5,a5
ffffffffc0205930:	876e                	mv	a4,s11
ffffffffc0205932:	85a6                	mv	a1,s1
ffffffffc0205934:	854a                	mv	a0,s2
ffffffffc0205936:	e37ff0ef          	jal	ra,ffffffffc020576c <printnum>
            break;
ffffffffc020593a:	bde1                	j	ffffffffc0205812 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
ffffffffc020593c:	000a2503          	lw	a0,0(s4)
ffffffffc0205940:	85a6                	mv	a1,s1
ffffffffc0205942:	0a21                	addi	s4,s4,8
ffffffffc0205944:	9902                	jalr	s2
            break;
ffffffffc0205946:	b5f1                	j	ffffffffc0205812 <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc0205948:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc020594a:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc020594e:	01174463          	blt	a4,a7,ffffffffc0205956 <vprintfmt+0x17e>
    else if (lflag) {
ffffffffc0205952:	18088163          	beqz	a7,ffffffffc0205ad4 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
ffffffffc0205956:	000a3603          	ld	a2,0(s4)
ffffffffc020595a:	46a9                	li	a3,10
ffffffffc020595c:	8a2e                	mv	s4,a1
ffffffffc020595e:	bfc1                	j	ffffffffc020592e <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205960:	00144603          	lbu	a2,1(s0)
            altflag = 1;
ffffffffc0205964:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205966:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205968:	bdf1                	j	ffffffffc0205844 <vprintfmt+0x6c>
            putch(ch, putdat);
ffffffffc020596a:	85a6                	mv	a1,s1
ffffffffc020596c:	02500513          	li	a0,37
ffffffffc0205970:	9902                	jalr	s2
            break;
ffffffffc0205972:	b545                	j	ffffffffc0205812 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205974:	00144603          	lbu	a2,1(s0)
            lflag ++;
ffffffffc0205978:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020597a:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc020597c:	b5e1                	j	ffffffffc0205844 <vprintfmt+0x6c>
    if (lflag >= 2) {
ffffffffc020597e:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205980:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0205984:	01174463          	blt	a4,a7,ffffffffc020598c <vprintfmt+0x1b4>
    else if (lflag) {
ffffffffc0205988:	14088163          	beqz	a7,ffffffffc0205aca <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
ffffffffc020598c:	000a3603          	ld	a2,0(s4)
ffffffffc0205990:	46a1                	li	a3,8
ffffffffc0205992:	8a2e                	mv	s4,a1
ffffffffc0205994:	bf69                	j	ffffffffc020592e <vprintfmt+0x156>
            putch('0', putdat);
ffffffffc0205996:	03000513          	li	a0,48
ffffffffc020599a:	85a6                	mv	a1,s1
ffffffffc020599c:	e03e                	sd	a5,0(sp)
ffffffffc020599e:	9902                	jalr	s2
            putch('x', putdat);
ffffffffc02059a0:	85a6                	mv	a1,s1
ffffffffc02059a2:	07800513          	li	a0,120
ffffffffc02059a6:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc02059a8:	0a21                	addi	s4,s4,8
            goto number;
ffffffffc02059aa:	6782                	ld	a5,0(sp)
ffffffffc02059ac:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc02059ae:	ff8a3603          	ld	a2,-8(s4)
            goto number;
ffffffffc02059b2:	bfb5                	j	ffffffffc020592e <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc02059b4:	000a3403          	ld	s0,0(s4)
ffffffffc02059b8:	008a0713          	addi	a4,s4,8
ffffffffc02059bc:	e03a                	sd	a4,0(sp)
ffffffffc02059be:	14040263          	beqz	s0,ffffffffc0205b02 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
ffffffffc02059c2:	0fb05763          	blez	s11,ffffffffc0205ab0 <vprintfmt+0x2d8>
ffffffffc02059c6:	02d00693          	li	a3,45
ffffffffc02059ca:	0cd79163          	bne	a5,a3,ffffffffc0205a8c <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02059ce:	00044783          	lbu	a5,0(s0)
ffffffffc02059d2:	0007851b          	sext.w	a0,a5
ffffffffc02059d6:	cf85                	beqz	a5,ffffffffc0205a0e <vprintfmt+0x236>
ffffffffc02059d8:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc02059dc:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02059e0:	000c4563          	bltz	s8,ffffffffc02059ea <vprintfmt+0x212>
ffffffffc02059e4:	3c7d                	addiw	s8,s8,-1
ffffffffc02059e6:	036c0263          	beq	s8,s6,ffffffffc0205a0a <vprintfmt+0x232>
                    putch('?', putdat);
ffffffffc02059ea:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc02059ec:	0e0c8e63          	beqz	s9,ffffffffc0205ae8 <vprintfmt+0x310>
ffffffffc02059f0:	3781                	addiw	a5,a5,-32
ffffffffc02059f2:	0ef47b63          	bgeu	s0,a5,ffffffffc0205ae8 <vprintfmt+0x310>
                    putch('?', putdat);
ffffffffc02059f6:	03f00513          	li	a0,63
ffffffffc02059fa:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02059fc:	000a4783          	lbu	a5,0(s4)
ffffffffc0205a00:	3dfd                	addiw	s11,s11,-1
ffffffffc0205a02:	0a05                	addi	s4,s4,1
ffffffffc0205a04:	0007851b          	sext.w	a0,a5
ffffffffc0205a08:	ffe1                	bnez	a5,ffffffffc02059e0 <vprintfmt+0x208>
            for (; width > 0; width --) {
ffffffffc0205a0a:	01b05963          	blez	s11,ffffffffc0205a1c <vprintfmt+0x244>
ffffffffc0205a0e:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
ffffffffc0205a10:	85a6                	mv	a1,s1
ffffffffc0205a12:	02000513          	li	a0,32
ffffffffc0205a16:	9902                	jalr	s2
            for (; width > 0; width --) {
ffffffffc0205a18:	fe0d9be3          	bnez	s11,ffffffffc0205a0e <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc0205a1c:	6a02                	ld	s4,0(sp)
ffffffffc0205a1e:	bbd5                	j	ffffffffc0205812 <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc0205a20:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205a22:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
ffffffffc0205a26:	01174463          	blt	a4,a7,ffffffffc0205a2e <vprintfmt+0x256>
    else if (lflag) {
ffffffffc0205a2a:	08088d63          	beqz	a7,ffffffffc0205ac4 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
ffffffffc0205a2e:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
ffffffffc0205a32:	0a044d63          	bltz	s0,ffffffffc0205aec <vprintfmt+0x314>
            num = getint(&ap, lflag);
ffffffffc0205a36:	8622                	mv	a2,s0
ffffffffc0205a38:	8a66                	mv	s4,s9
ffffffffc0205a3a:	46a9                	li	a3,10
ffffffffc0205a3c:	bdcd                	j	ffffffffc020592e <vprintfmt+0x156>
            err = va_arg(ap, int);
ffffffffc0205a3e:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0205a42:	4761                	li	a4,24
            err = va_arg(ap, int);
ffffffffc0205a44:	0a21                	addi	s4,s4,8
            if (err < 0) {
ffffffffc0205a46:	41f7d69b          	sraiw	a3,a5,0x1f
ffffffffc0205a4a:	8fb5                	xor	a5,a5,a3
ffffffffc0205a4c:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0205a50:	02d74163          	blt	a4,a3,ffffffffc0205a72 <vprintfmt+0x29a>
ffffffffc0205a54:	00369793          	slli	a5,a3,0x3
ffffffffc0205a58:	97de                	add	a5,a5,s7
ffffffffc0205a5a:	639c                	ld	a5,0(a5)
ffffffffc0205a5c:	cb99                	beqz	a5,ffffffffc0205a72 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
ffffffffc0205a5e:	86be                	mv	a3,a5
ffffffffc0205a60:	00000617          	auipc	a2,0x0
ffffffffc0205a64:	1f060613          	addi	a2,a2,496 # ffffffffc0205c50 <etext+0x2a>
ffffffffc0205a68:	85a6                	mv	a1,s1
ffffffffc0205a6a:	854a                	mv	a0,s2
ffffffffc0205a6c:	0ce000ef          	jal	ra,ffffffffc0205b3a <printfmt>
ffffffffc0205a70:	b34d                	j	ffffffffc0205812 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
ffffffffc0205a72:	00002617          	auipc	a2,0x2
ffffffffc0205a76:	e4e60613          	addi	a2,a2,-434 # ffffffffc02078c0 <syscalls+0x120>
ffffffffc0205a7a:	85a6                	mv	a1,s1
ffffffffc0205a7c:	854a                	mv	a0,s2
ffffffffc0205a7e:	0bc000ef          	jal	ra,ffffffffc0205b3a <printfmt>
ffffffffc0205a82:	bb41                	j	ffffffffc0205812 <vprintfmt+0x3a>
                p = "(null)";
ffffffffc0205a84:	00002417          	auipc	s0,0x2
ffffffffc0205a88:	e3440413          	addi	s0,s0,-460 # ffffffffc02078b8 <syscalls+0x118>
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0205a8c:	85e2                	mv	a1,s8
ffffffffc0205a8e:	8522                	mv	a0,s0
ffffffffc0205a90:	e43e                	sd	a5,8(sp)
ffffffffc0205a92:	0e2000ef          	jal	ra,ffffffffc0205b74 <strnlen>
ffffffffc0205a96:	40ad8dbb          	subw	s11,s11,a0
ffffffffc0205a9a:	01b05b63          	blez	s11,ffffffffc0205ab0 <vprintfmt+0x2d8>
                    putch(padc, putdat);
ffffffffc0205a9e:	67a2                	ld	a5,8(sp)
ffffffffc0205aa0:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0205aa4:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
ffffffffc0205aa6:	85a6                	mv	a1,s1
ffffffffc0205aa8:	8552                	mv	a0,s4
ffffffffc0205aaa:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0205aac:	fe0d9ce3          	bnez	s11,ffffffffc0205aa4 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205ab0:	00044783          	lbu	a5,0(s0)
ffffffffc0205ab4:	00140a13          	addi	s4,s0,1
ffffffffc0205ab8:	0007851b          	sext.w	a0,a5
ffffffffc0205abc:	d3a5                	beqz	a5,ffffffffc0205a1c <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0205abe:	05e00413          	li	s0,94
ffffffffc0205ac2:	bf39                	j	ffffffffc02059e0 <vprintfmt+0x208>
        return va_arg(*ap, int);
ffffffffc0205ac4:	000a2403          	lw	s0,0(s4)
ffffffffc0205ac8:	b7ad                	j	ffffffffc0205a32 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
ffffffffc0205aca:	000a6603          	lwu	a2,0(s4)
ffffffffc0205ace:	46a1                	li	a3,8
ffffffffc0205ad0:	8a2e                	mv	s4,a1
ffffffffc0205ad2:	bdb1                	j	ffffffffc020592e <vprintfmt+0x156>
ffffffffc0205ad4:	000a6603          	lwu	a2,0(s4)
ffffffffc0205ad8:	46a9                	li	a3,10
ffffffffc0205ada:	8a2e                	mv	s4,a1
ffffffffc0205adc:	bd89                	j	ffffffffc020592e <vprintfmt+0x156>
ffffffffc0205ade:	000a6603          	lwu	a2,0(s4)
ffffffffc0205ae2:	46c1                	li	a3,16
ffffffffc0205ae4:	8a2e                	mv	s4,a1
ffffffffc0205ae6:	b5a1                	j	ffffffffc020592e <vprintfmt+0x156>
                    putch(ch, putdat);
ffffffffc0205ae8:	9902                	jalr	s2
ffffffffc0205aea:	bf09                	j	ffffffffc02059fc <vprintfmt+0x224>
                putch('-', putdat);
ffffffffc0205aec:	85a6                	mv	a1,s1
ffffffffc0205aee:	02d00513          	li	a0,45
ffffffffc0205af2:	e03e                	sd	a5,0(sp)
ffffffffc0205af4:	9902                	jalr	s2
                num = -(long long)num;
ffffffffc0205af6:	6782                	ld	a5,0(sp)
ffffffffc0205af8:	8a66                	mv	s4,s9
ffffffffc0205afa:	40800633          	neg	a2,s0
ffffffffc0205afe:	46a9                	li	a3,10
ffffffffc0205b00:	b53d                	j	ffffffffc020592e <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
ffffffffc0205b02:	03b05163          	blez	s11,ffffffffc0205b24 <vprintfmt+0x34c>
ffffffffc0205b06:	02d00693          	li	a3,45
ffffffffc0205b0a:	f6d79de3          	bne	a5,a3,ffffffffc0205a84 <vprintfmt+0x2ac>
                p = "(null)";
ffffffffc0205b0e:	00002417          	auipc	s0,0x2
ffffffffc0205b12:	daa40413          	addi	s0,s0,-598 # ffffffffc02078b8 <syscalls+0x118>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205b16:	02800793          	li	a5,40
ffffffffc0205b1a:	02800513          	li	a0,40
ffffffffc0205b1e:	00140a13          	addi	s4,s0,1
ffffffffc0205b22:	bd6d                	j	ffffffffc02059dc <vprintfmt+0x204>
ffffffffc0205b24:	00002a17          	auipc	s4,0x2
ffffffffc0205b28:	d95a0a13          	addi	s4,s4,-619 # ffffffffc02078b9 <syscalls+0x119>
ffffffffc0205b2c:	02800513          	li	a0,40
ffffffffc0205b30:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0205b34:	05e00413          	li	s0,94
ffffffffc0205b38:	b565                	j	ffffffffc02059e0 <vprintfmt+0x208>

ffffffffc0205b3a <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0205b3a:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
ffffffffc0205b3c:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0205b40:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc0205b42:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0205b44:	ec06                	sd	ra,24(sp)
ffffffffc0205b46:	f83a                	sd	a4,48(sp)
ffffffffc0205b48:	fc3e                	sd	a5,56(sp)
ffffffffc0205b4a:	e0c2                	sd	a6,64(sp)
ffffffffc0205b4c:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc0205b4e:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc0205b50:	c89ff0ef          	jal	ra,ffffffffc02057d8 <vprintfmt>
}
ffffffffc0205b54:	60e2                	ld	ra,24(sp)
ffffffffc0205b56:	6161                	addi	sp,sp,80
ffffffffc0205b58:	8082                	ret

ffffffffc0205b5a <strlen>:
 * The strlen() function returns the length of string @s.
 * */
size_t
strlen(const char *s) {
    size_t cnt = 0;
    while (*s ++ != '\0') {
ffffffffc0205b5a:	00054783          	lbu	a5,0(a0)
strlen(const char *s) {
ffffffffc0205b5e:	872a                	mv	a4,a0
    size_t cnt = 0;
ffffffffc0205b60:	4501                	li	a0,0
    while (*s ++ != '\0') {
ffffffffc0205b62:	cb81                	beqz	a5,ffffffffc0205b72 <strlen+0x18>
        cnt ++;
ffffffffc0205b64:	0505                	addi	a0,a0,1
    while (*s ++ != '\0') {
ffffffffc0205b66:	00a707b3          	add	a5,a4,a0
ffffffffc0205b6a:	0007c783          	lbu	a5,0(a5)
ffffffffc0205b6e:	fbfd                	bnez	a5,ffffffffc0205b64 <strlen+0xa>
ffffffffc0205b70:	8082                	ret
    }
    return cnt;
}
ffffffffc0205b72:	8082                	ret

ffffffffc0205b74 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
ffffffffc0205b74:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
ffffffffc0205b76:	e589                	bnez	a1,ffffffffc0205b80 <strnlen+0xc>
ffffffffc0205b78:	a811                	j	ffffffffc0205b8c <strnlen+0x18>
        cnt ++;
ffffffffc0205b7a:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
ffffffffc0205b7c:	00f58863          	beq	a1,a5,ffffffffc0205b8c <strnlen+0x18>
ffffffffc0205b80:	00f50733          	add	a4,a0,a5
ffffffffc0205b84:	00074703          	lbu	a4,0(a4)
ffffffffc0205b88:	fb6d                	bnez	a4,ffffffffc0205b7a <strnlen+0x6>
ffffffffc0205b8a:	85be                	mv	a1,a5
    }
    return cnt;
}
ffffffffc0205b8c:	852e                	mv	a0,a1
ffffffffc0205b8e:	8082                	ret

ffffffffc0205b90 <strcpy>:
char *
strcpy(char *dst, const char *src) {
#ifdef __HAVE_ARCH_STRCPY
    return __strcpy(dst, src);
#else
    char *p = dst;
ffffffffc0205b90:	87aa                	mv	a5,a0
    while ((*p ++ = *src ++) != '\0')
ffffffffc0205b92:	0005c703          	lbu	a4,0(a1)
ffffffffc0205b96:	0785                	addi	a5,a5,1
ffffffffc0205b98:	0585                	addi	a1,a1,1
ffffffffc0205b9a:	fee78fa3          	sb	a4,-1(a5)
ffffffffc0205b9e:	fb75                	bnez	a4,ffffffffc0205b92 <strcpy+0x2>
        /* nothing */;
    return dst;
#endif /* __HAVE_ARCH_STRCPY */
}
ffffffffc0205ba0:	8082                	ret

ffffffffc0205ba2 <strcmp>:
int
strcmp(const char *s1, const char *s2) {
#ifdef __HAVE_ARCH_STRCMP
    return __strcmp(s1, s2);
#else
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0205ba2:	00054783          	lbu	a5,0(a0)
        s1 ++, s2 ++;
    }
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0205ba6:	0005c703          	lbu	a4,0(a1)
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0205baa:	cb89                	beqz	a5,ffffffffc0205bbc <strcmp+0x1a>
        s1 ++, s2 ++;
ffffffffc0205bac:	0505                	addi	a0,a0,1
ffffffffc0205bae:	0585                	addi	a1,a1,1
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0205bb0:	fee789e3          	beq	a5,a4,ffffffffc0205ba2 <strcmp>
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0205bb4:	0007851b          	sext.w	a0,a5
#endif /* __HAVE_ARCH_STRCMP */
}
ffffffffc0205bb8:	9d19                	subw	a0,a0,a4
ffffffffc0205bba:	8082                	ret
ffffffffc0205bbc:	4501                	li	a0,0
ffffffffc0205bbe:	bfed                	j	ffffffffc0205bb8 <strcmp+0x16>

ffffffffc0205bc0 <strncmp>:
 * the characters differ, until a terminating null-character is reached, or
 * until @n characters match in both strings, whichever happens first.
 * */
int
strncmp(const char *s1, const char *s2, size_t n) {
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0205bc0:	c20d                	beqz	a2,ffffffffc0205be2 <strncmp+0x22>
ffffffffc0205bc2:	962e                	add	a2,a2,a1
ffffffffc0205bc4:	a031                	j	ffffffffc0205bd0 <strncmp+0x10>
        n --, s1 ++, s2 ++;
ffffffffc0205bc6:	0505                	addi	a0,a0,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0205bc8:	00e79a63          	bne	a5,a4,ffffffffc0205bdc <strncmp+0x1c>
ffffffffc0205bcc:	00b60b63          	beq	a2,a1,ffffffffc0205be2 <strncmp+0x22>
ffffffffc0205bd0:	00054783          	lbu	a5,0(a0)
        n --, s1 ++, s2 ++;
ffffffffc0205bd4:	0585                	addi	a1,a1,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0205bd6:	fff5c703          	lbu	a4,-1(a1)
ffffffffc0205bda:	f7f5                	bnez	a5,ffffffffc0205bc6 <strncmp+0x6>
    }
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0205bdc:	40e7853b          	subw	a0,a5,a4
}
ffffffffc0205be0:	8082                	ret
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0205be2:	4501                	li	a0,0
ffffffffc0205be4:	8082                	ret

ffffffffc0205be6 <strchr>:
 * The strchr() function returns a pointer to the first occurrence of
 * character in @s. If the value is not found, the function returns 'NULL'.
 * */
char *
strchr(const char *s, char c) {
    while (*s != '\0') {
ffffffffc0205be6:	00054783          	lbu	a5,0(a0)
ffffffffc0205bea:	c799                	beqz	a5,ffffffffc0205bf8 <strchr+0x12>
        if (*s == c) {
ffffffffc0205bec:	00f58763          	beq	a1,a5,ffffffffc0205bfa <strchr+0x14>
    while (*s != '\0') {
ffffffffc0205bf0:	00154783          	lbu	a5,1(a0)
            return (char *)s;
        }
        s ++;
ffffffffc0205bf4:	0505                	addi	a0,a0,1
    while (*s != '\0') {
ffffffffc0205bf6:	fbfd                	bnez	a5,ffffffffc0205bec <strchr+0x6>
    }
    return NULL;
ffffffffc0205bf8:	4501                	li	a0,0
}
ffffffffc0205bfa:	8082                	ret

ffffffffc0205bfc <memset>:
memset(void *s, char c, size_t n) {
#ifdef __HAVE_ARCH_MEMSET
    return __memset(s, c, n);
#else
    char *p = s;
    while (n -- > 0) {
ffffffffc0205bfc:	ca01                	beqz	a2,ffffffffc0205c0c <memset+0x10>
ffffffffc0205bfe:	962a                	add	a2,a2,a0
    char *p = s;
ffffffffc0205c00:	87aa                	mv	a5,a0
        *p ++ = c;
ffffffffc0205c02:	0785                	addi	a5,a5,1
ffffffffc0205c04:	feb78fa3          	sb	a1,-1(a5)
    while (n -- > 0) {
ffffffffc0205c08:	fec79de3          	bne	a5,a2,ffffffffc0205c02 <memset+0x6>
    }
    return s;
#endif /* __HAVE_ARCH_MEMSET */
}
ffffffffc0205c0c:	8082                	ret

ffffffffc0205c0e <memcpy>:
#ifdef __HAVE_ARCH_MEMCPY
    return __memcpy(dst, src, n);
#else
    const char *s = src;
    char *d = dst;
    while (n -- > 0) {
ffffffffc0205c0e:	ca19                	beqz	a2,ffffffffc0205c24 <memcpy+0x16>
ffffffffc0205c10:	962e                	add	a2,a2,a1
    char *d = dst;
ffffffffc0205c12:	87aa                	mv	a5,a0
        *d ++ = *s ++;
ffffffffc0205c14:	0005c703          	lbu	a4,0(a1)
ffffffffc0205c18:	0585                	addi	a1,a1,1
ffffffffc0205c1a:	0785                	addi	a5,a5,1
ffffffffc0205c1c:	fee78fa3          	sb	a4,-1(a5)
    while (n -- > 0) {
ffffffffc0205c20:	fec59ae3          	bne	a1,a2,ffffffffc0205c14 <memcpy+0x6>
    }
    return dst;
#endif /* __HAVE_ARCH_MEMCPY */
}
ffffffffc0205c24:	8082                	ret
