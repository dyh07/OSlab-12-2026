
obj/__user_forktree.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	0d6000ef          	jal	ra,8000f6 <umain>
1:  j 1b
  800024:	a001                	j	800024 <_start+0x4>

0000000000800026 <cputch>:
/* *
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt) {
  800026:	1141                	addi	sp,sp,-16
  800028:	e022                	sd	s0,0(sp)
  80002a:	e406                	sd	ra,8(sp)
  80002c:	842e                	mv	s0,a1
    sys_putc(c);
  80002e:	098000ef          	jal	ra,8000c6 <sys_putc>
    (*cnt) ++;
  800032:	401c                	lw	a5,0(s0)
}
  800034:	60a2                	ld	ra,8(sp)
    (*cnt) ++;
  800036:	2785                	addiw	a5,a5,1
  800038:	c01c                	sw	a5,0(s0)
}
  80003a:	6402                	ld	s0,0(sp)
  80003c:	0141                	addi	sp,sp,16
  80003e:	8082                	ret

0000000000800040 <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int
cprintf(const char *fmt, ...) {
  800040:	711d                	addi	sp,sp,-96
    va_list ap;

    va_start(ap, fmt);
  800042:	02810313          	addi	t1,sp,40
cprintf(const char *fmt, ...) {
  800046:	8e2a                	mv	t3,a0
  800048:	f42e                	sd	a1,40(sp)
  80004a:	f832                	sd	a2,48(sp)
  80004c:	fc36                	sd	a3,56(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  80004e:	00000517          	auipc	a0,0x0
  800052:	fd850513          	addi	a0,a0,-40 # 800026 <cputch>
  800056:	004c                	addi	a1,sp,4
  800058:	869a                	mv	a3,t1
  80005a:	8672                	mv	a2,t3
cprintf(const char *fmt, ...) {
  80005c:	ec06                	sd	ra,24(sp)
  80005e:	e0ba                	sd	a4,64(sp)
  800060:	e4be                	sd	a5,72(sp)
  800062:	e8c2                	sd	a6,80(sp)
  800064:	ecc6                	sd	a7,88(sp)
    va_start(ap, fmt);
  800066:	e41a                	sd	t1,8(sp)
    int cnt = 0;
  800068:	c202                	sw	zero,4(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  80006a:	11e000ef          	jal	ra,800188 <vprintfmt>
    int cnt = vcprintf(fmt, ap);
    va_end(ap);

    return cnt;
}
  80006e:	60e2                	ld	ra,24(sp)
  800070:	4512                	lw	a0,4(sp)
  800072:	6125                	addi	sp,sp,96
  800074:	8082                	ret

0000000000800076 <sys_exit>:
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
    return (int)a0;
}

int
sys_exit(int64_t error_code) {
  800076:	85aa                	mv	a1,a0
    register uintptr_t a2 asm("a2") = arg2;
  800078:	4601                	li	a2,0
    register uintptr_t a0 asm("a0") = num;
  80007a:	4505                	li	a0,1
    register uintptr_t a3 asm("a3") = arg3;
  80007c:	4681                	li	a3,0
    register uintptr_t a4 asm("a4") = arg4;
  80007e:	4701                	li	a4,0
    register uintptr_t a5 asm("a5") = arg5;
  800080:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
  800082:	00000073          	ecall
    return syscall(SYS_exit, (uintptr_t)error_code, 0, 0, 0, 0);
}
  800086:	2501                	sext.w	a0,a0
  800088:	8082                	ret

000000000080008a <sys_fork>:
    register uintptr_t a0 asm("a0") = num;
  80008a:	4509                	li	a0,2
    register uintptr_t a1 asm("a1") = arg1;
  80008c:	4581                	li	a1,0
    register uintptr_t a2 asm("a2") = arg2;
  80008e:	4601                	li	a2,0
    register uintptr_t a3 asm("a3") = arg3;
  800090:	4681                	li	a3,0
    register uintptr_t a4 asm("a4") = arg4;
  800092:	4701                	li	a4,0
    register uintptr_t a5 asm("a5") = arg5;
  800094:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
  800096:	00000073          	ecall

int
sys_fork(void) {
    return syscall(SYS_fork, 0, 0, 0, 0, 0);
}
  80009a:	2501                	sext.w	a0,a0
  80009c:	8082                	ret

000000000080009e <sys_yield>:
    register uintptr_t a0 asm("a0") = num;
  80009e:	4529                	li	a0,10
    register uintptr_t a1 asm("a1") = arg1;
  8000a0:	4581                	li	a1,0
    register uintptr_t a2 asm("a2") = arg2;
  8000a2:	4601                	li	a2,0
    register uintptr_t a3 asm("a3") = arg3;
  8000a4:	4681                	li	a3,0
    register uintptr_t a4 asm("a4") = arg4;
  8000a6:	4701                	li	a4,0
    register uintptr_t a5 asm("a5") = arg5;
  8000a8:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
  8000aa:	00000073          	ecall
}

int
sys_yield(void) {
    return syscall(SYS_yield, 0, 0, 0, 0, 0);
}
  8000ae:	2501                	sext.w	a0,a0
  8000b0:	8082                	ret

00000000008000b2 <sys_getpid>:
    register uintptr_t a0 asm("a0") = num;
  8000b2:	4549                	li	a0,18
    register uintptr_t a1 asm("a1") = arg1;
  8000b4:	4581                	li	a1,0
    register uintptr_t a2 asm("a2") = arg2;
  8000b6:	4601                	li	a2,0
    register uintptr_t a3 asm("a3") = arg3;
  8000b8:	4681                	li	a3,0
    register uintptr_t a4 asm("a4") = arg4;
  8000ba:	4701                	li	a4,0
    register uintptr_t a5 asm("a5") = arg5;
  8000bc:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
  8000be:	00000073          	ecall
}

int
sys_getpid(void) {
    return syscall(SYS_getpid, 0, 0, 0, 0, 0);
}
  8000c2:	2501                	sext.w	a0,a0
  8000c4:	8082                	ret

00000000008000c6 <sys_putc>:

int
sys_putc(int64_t c) {
  8000c6:	85aa                	mv	a1,a0
    register uintptr_t a2 asm("a2") = arg2;
  8000c8:	4601                	li	a2,0
    register uintptr_t a0 asm("a0") = num;
  8000ca:	4579                	li	a0,30
    register uintptr_t a3 asm("a3") = arg3;
  8000cc:	4681                	li	a3,0
    register uintptr_t a4 asm("a4") = arg4;
  8000ce:	4701                	li	a4,0
    register uintptr_t a5 asm("a5") = arg5;
  8000d0:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
  8000d2:	00000073          	ecall
    return syscall(SYS_putc, (uintptr_t)c, 0, 0, 0, 0);
}
  8000d6:	2501                	sext.w	a0,a0
  8000d8:	8082                	ret

00000000008000da <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  8000da:	1141                	addi	sp,sp,-16
  8000dc:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  8000de:	f99ff0ef          	jal	ra,800076 <sys_exit>
    cprintf("BUG: exit failed.\n");
  8000e2:	00000517          	auipc	a0,0x0
  8000e6:	56e50513          	addi	a0,a0,1390 # 800650 <main+0x1a>
  8000ea:	f57ff0ef          	jal	ra,800040 <cprintf>
    while (1);
  8000ee:	a001                	j	8000ee <exit+0x14>

00000000008000f0 <fork>:
}

int
fork(void) {
    return sys_fork();
  8000f0:	bf69                	j	80008a <sys_fork>

00000000008000f2 <yield>:
    return sys_wait(pid, store);
}

void
yield(void) {
    sys_yield();
  8000f2:	b775                	j	80009e <sys_yield>

00000000008000f4 <getpid>:
    return sys_kill(pid);
}

int
getpid(void) {
    return sys_getpid();
  8000f4:	bf7d                	j	8000b2 <sys_getpid>

00000000008000f6 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  8000f6:	1141                	addi	sp,sp,-16
  8000f8:	e406                	sd	ra,8(sp)
    int ret = main();
  8000fa:	53c000ef          	jal	ra,800636 <main>
    exit(ret);
  8000fe:	fddff0ef          	jal	ra,8000da <exit>

0000000000800102 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  800102:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800106:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  800108:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80010c:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  80010e:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  800112:	f022                	sd	s0,32(sp)
  800114:	ec26                	sd	s1,24(sp)
  800116:	e84a                	sd	s2,16(sp)
  800118:	f406                	sd	ra,40(sp)
  80011a:	e44e                	sd	s3,8(sp)
  80011c:	84aa                	mv	s1,a0
  80011e:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  800120:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  800124:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800126:	03067e63          	bgeu	a2,a6,800162 <printnum+0x60>
  80012a:	89be                	mv	s3,a5
        while (-- width > 0)
  80012c:	00805763          	blez	s0,80013a <printnum+0x38>
  800130:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  800132:	85ca                	mv	a1,s2
  800134:	854e                	mv	a0,s3
  800136:	9482                	jalr	s1
        while (-- width > 0)
  800138:	fc65                	bnez	s0,800130 <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  80013a:	1a02                	slli	s4,s4,0x20
  80013c:	00000797          	auipc	a5,0x0
  800140:	52c78793          	addi	a5,a5,1324 # 800668 <main+0x32>
  800144:	020a5a13          	srli	s4,s4,0x20
  800148:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  80014a:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  80014c:	000a4503          	lbu	a0,0(s4)
}
  800150:	70a2                	ld	ra,40(sp)
  800152:	69a2                	ld	s3,8(sp)
  800154:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  800156:	85ca                	mv	a1,s2
  800158:	87a6                	mv	a5,s1
}
  80015a:	6942                	ld	s2,16(sp)
  80015c:	64e2                	ld	s1,24(sp)
  80015e:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  800160:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  800162:	03065633          	divu	a2,a2,a6
  800166:	8722                	mv	a4,s0
  800168:	f9bff0ef          	jal	ra,800102 <printnum>
  80016c:	b7f9                	j	80013a <printnum+0x38>

000000000080016e <sprintputch>:
 * @ch:         the character will be printed
 * @b:          the buffer to place the character @ch
 * */
static void
sprintputch(int ch, struct sprintbuf *b) {
    b->cnt ++;
  80016e:	499c                	lw	a5,16(a1)
    if (b->buf < b->ebuf) {
  800170:	6198                	ld	a4,0(a1)
  800172:	6594                	ld	a3,8(a1)
    b->cnt ++;
  800174:	2785                	addiw	a5,a5,1
  800176:	c99c                	sw	a5,16(a1)
    if (b->buf < b->ebuf) {
  800178:	00d77763          	bgeu	a4,a3,800186 <sprintputch+0x18>
        *b->buf ++ = ch;
  80017c:	00170793          	addi	a5,a4,1
  800180:	e19c                	sd	a5,0(a1)
  800182:	00a70023          	sb	a0,0(a4)
    }
}
  800186:	8082                	ret

0000000000800188 <vprintfmt>:
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  800188:	7119                	addi	sp,sp,-128
  80018a:	f4a6                	sd	s1,104(sp)
  80018c:	f0ca                	sd	s2,96(sp)
  80018e:	ecce                	sd	s3,88(sp)
  800190:	e8d2                	sd	s4,80(sp)
  800192:	e4d6                	sd	s5,72(sp)
  800194:	e0da                	sd	s6,64(sp)
  800196:	fc5e                	sd	s7,56(sp)
  800198:	f06a                	sd	s10,32(sp)
  80019a:	fc86                	sd	ra,120(sp)
  80019c:	f8a2                	sd	s0,112(sp)
  80019e:	f862                	sd	s8,48(sp)
  8001a0:	f466                	sd	s9,40(sp)
  8001a2:	ec6e                	sd	s11,24(sp)
  8001a4:	892a                	mv	s2,a0
  8001a6:	84ae                	mv	s1,a1
  8001a8:	8d32                	mv	s10,a2
  8001aa:	8a36                	mv	s4,a3
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001ac:	02500993          	li	s3,37
        width = precision = -1;
  8001b0:	5b7d                	li	s6,-1
  8001b2:	00000a97          	auipc	s5,0x0
  8001b6:	4eaa8a93          	addi	s5,s5,1258 # 80069c <main+0x66>
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8001ba:	00000b97          	auipc	s7,0x0
  8001be:	6feb8b93          	addi	s7,s7,1790 # 8008b8 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001c2:	000d4503          	lbu	a0,0(s10)
  8001c6:	001d0413          	addi	s0,s10,1
  8001ca:	01350a63          	beq	a0,s3,8001de <vprintfmt+0x56>
            if (ch == '\0') {
  8001ce:	c121                	beqz	a0,80020e <vprintfmt+0x86>
            putch(ch, putdat);
  8001d0:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001d2:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  8001d4:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001d6:	fff44503          	lbu	a0,-1(s0)
  8001da:	ff351ae3          	bne	a0,s3,8001ce <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  8001de:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  8001e2:	02000793          	li	a5,32
        lflag = altflag = 0;
  8001e6:	4c81                	li	s9,0
  8001e8:	4881                	li	a7,0
        width = precision = -1;
  8001ea:	5c7d                	li	s8,-1
  8001ec:	5dfd                	li	s11,-1
  8001ee:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  8001f2:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  8001f4:	fdd6059b          	addiw	a1,a2,-35
  8001f8:	0ff5f593          	zext.b	a1,a1
  8001fc:	00140d13          	addi	s10,s0,1
  800200:	04b56263          	bltu	a0,a1,800244 <vprintfmt+0xbc>
  800204:	058a                	slli	a1,a1,0x2
  800206:	95d6                	add	a1,a1,s5
  800208:	4194                	lw	a3,0(a1)
  80020a:	96d6                	add	a3,a3,s5
  80020c:	8682                	jr	a3
}
  80020e:	70e6                	ld	ra,120(sp)
  800210:	7446                	ld	s0,112(sp)
  800212:	74a6                	ld	s1,104(sp)
  800214:	7906                	ld	s2,96(sp)
  800216:	69e6                	ld	s3,88(sp)
  800218:	6a46                	ld	s4,80(sp)
  80021a:	6aa6                	ld	s5,72(sp)
  80021c:	6b06                	ld	s6,64(sp)
  80021e:	7be2                	ld	s7,56(sp)
  800220:	7c42                	ld	s8,48(sp)
  800222:	7ca2                	ld	s9,40(sp)
  800224:	7d02                	ld	s10,32(sp)
  800226:	6de2                	ld	s11,24(sp)
  800228:	6109                	addi	sp,sp,128
  80022a:	8082                	ret
            padc = '0';
  80022c:	87b2                	mv	a5,a2
            goto reswitch;
  80022e:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  800232:	846a                	mv	s0,s10
  800234:	00140d13          	addi	s10,s0,1
  800238:	fdd6059b          	addiw	a1,a2,-35
  80023c:	0ff5f593          	zext.b	a1,a1
  800240:	fcb572e3          	bgeu	a0,a1,800204 <vprintfmt+0x7c>
            putch('%', putdat);
  800244:	85a6                	mv	a1,s1
  800246:	02500513          	li	a0,37
  80024a:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  80024c:	fff44783          	lbu	a5,-1(s0)
  800250:	8d22                	mv	s10,s0
  800252:	f73788e3          	beq	a5,s3,8001c2 <vprintfmt+0x3a>
  800256:	ffed4783          	lbu	a5,-2(s10)
  80025a:	1d7d                	addi	s10,s10,-1
  80025c:	ff379de3          	bne	a5,s3,800256 <vprintfmt+0xce>
  800260:	b78d                	j	8001c2 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  800262:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  800266:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  80026a:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  80026c:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  800270:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  800274:	02d86463          	bltu	a6,a3,80029c <vprintfmt+0x114>
                ch = *fmt;
  800278:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  80027c:	002c169b          	slliw	a3,s8,0x2
  800280:	0186873b          	addw	a4,a3,s8
  800284:	0017171b          	slliw	a4,a4,0x1
  800288:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  80028a:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  80028e:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  800290:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  800294:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  800298:	fed870e3          	bgeu	a6,a3,800278 <vprintfmt+0xf0>
            if (width < 0)
  80029c:	f40ddce3          	bgez	s11,8001f4 <vprintfmt+0x6c>
                width = precision, precision = -1;
  8002a0:	8de2                	mv	s11,s8
  8002a2:	5c7d                	li	s8,-1
  8002a4:	bf81                	j	8001f4 <vprintfmt+0x6c>
            if (width < 0)
  8002a6:	fffdc693          	not	a3,s11
  8002aa:	96fd                	srai	a3,a3,0x3f
  8002ac:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  8002b0:	00144603          	lbu	a2,1(s0)
  8002b4:	2d81                	sext.w	s11,s11
  8002b6:	846a                	mv	s0,s10
            goto reswitch;
  8002b8:	bf35                	j	8001f4 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  8002ba:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  8002be:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  8002c2:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  8002c4:	846a                	mv	s0,s10
            goto process_precision;
  8002c6:	bfd9                	j	80029c <vprintfmt+0x114>
    if (lflag >= 2) {
  8002c8:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8002ca:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  8002ce:	01174463          	blt	a4,a7,8002d6 <vprintfmt+0x14e>
    else if (lflag) {
  8002d2:	1a088e63          	beqz	a7,80048e <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  8002d6:	000a3603          	ld	a2,0(s4)
  8002da:	46c1                	li	a3,16
  8002dc:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  8002de:	2781                	sext.w	a5,a5
  8002e0:	876e                	mv	a4,s11
  8002e2:	85a6                	mv	a1,s1
  8002e4:	854a                	mv	a0,s2
  8002e6:	e1dff0ef          	jal	ra,800102 <printnum>
            break;
  8002ea:	bde1                	j	8001c2 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  8002ec:	000a2503          	lw	a0,0(s4)
  8002f0:	85a6                	mv	a1,s1
  8002f2:	0a21                	addi	s4,s4,8
  8002f4:	9902                	jalr	s2
            break;
  8002f6:	b5f1                	j	8001c2 <vprintfmt+0x3a>
    if (lflag >= 2) {
  8002f8:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8002fa:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  8002fe:	01174463          	blt	a4,a7,800306 <vprintfmt+0x17e>
    else if (lflag) {
  800302:	18088163          	beqz	a7,800484 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  800306:	000a3603          	ld	a2,0(s4)
  80030a:	46a9                	li	a3,10
  80030c:	8a2e                	mv	s4,a1
  80030e:	bfc1                	j	8002de <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  800310:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  800314:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  800316:	846a                	mv	s0,s10
            goto reswitch;
  800318:	bdf1                	j	8001f4 <vprintfmt+0x6c>
            putch(ch, putdat);
  80031a:	85a6                	mv	a1,s1
  80031c:	02500513          	li	a0,37
  800320:	9902                	jalr	s2
            break;
  800322:	b545                	j	8001c2 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  800324:	00144603          	lbu	a2,1(s0)
            lflag ++;
  800328:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  80032a:	846a                	mv	s0,s10
            goto reswitch;
  80032c:	b5e1                	j	8001f4 <vprintfmt+0x6c>
    if (lflag >= 2) {
  80032e:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800330:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800334:	01174463          	blt	a4,a7,80033c <vprintfmt+0x1b4>
    else if (lflag) {
  800338:	14088163          	beqz	a7,80047a <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  80033c:	000a3603          	ld	a2,0(s4)
  800340:	46a1                	li	a3,8
  800342:	8a2e                	mv	s4,a1
  800344:	bf69                	j	8002de <vprintfmt+0x156>
            putch('0', putdat);
  800346:	03000513          	li	a0,48
  80034a:	85a6                	mv	a1,s1
  80034c:	e03e                	sd	a5,0(sp)
  80034e:	9902                	jalr	s2
            putch('x', putdat);
  800350:	85a6                	mv	a1,s1
  800352:	07800513          	li	a0,120
  800356:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800358:	0a21                	addi	s4,s4,8
            goto number;
  80035a:	6782                	ld	a5,0(sp)
  80035c:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80035e:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  800362:	bfb5                	j	8002de <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  800364:	000a3403          	ld	s0,0(s4)
  800368:	008a0713          	addi	a4,s4,8
  80036c:	e03a                	sd	a4,0(sp)
  80036e:	14040263          	beqz	s0,8004b2 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  800372:	0fb05763          	blez	s11,800460 <vprintfmt+0x2d8>
  800376:	02d00693          	li	a3,45
  80037a:	0cd79163          	bne	a5,a3,80043c <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80037e:	00044783          	lbu	a5,0(s0)
  800382:	0007851b          	sext.w	a0,a5
  800386:	cf85                	beqz	a5,8003be <vprintfmt+0x236>
  800388:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  80038c:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800390:	000c4563          	bltz	s8,80039a <vprintfmt+0x212>
  800394:	3c7d                	addiw	s8,s8,-1
  800396:	036c0263          	beq	s8,s6,8003ba <vprintfmt+0x232>
                    putch('?', putdat);
  80039a:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  80039c:	0e0c8e63          	beqz	s9,800498 <vprintfmt+0x310>
  8003a0:	3781                	addiw	a5,a5,-32
  8003a2:	0ef47b63          	bgeu	s0,a5,800498 <vprintfmt+0x310>
                    putch('?', putdat);
  8003a6:	03f00513          	li	a0,63
  8003aa:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003ac:	000a4783          	lbu	a5,0(s4)
  8003b0:	3dfd                	addiw	s11,s11,-1
  8003b2:	0a05                	addi	s4,s4,1
  8003b4:	0007851b          	sext.w	a0,a5
  8003b8:	ffe1                	bnez	a5,800390 <vprintfmt+0x208>
            for (; width > 0; width --) {
  8003ba:	01b05963          	blez	s11,8003cc <vprintfmt+0x244>
  8003be:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  8003c0:	85a6                	mv	a1,s1
  8003c2:	02000513          	li	a0,32
  8003c6:	9902                	jalr	s2
            for (; width > 0; width --) {
  8003c8:	fe0d9be3          	bnez	s11,8003be <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003cc:	6a02                	ld	s4,0(sp)
  8003ce:	bbd5                	j	8001c2 <vprintfmt+0x3a>
    if (lflag >= 2) {
  8003d0:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8003d2:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  8003d6:	01174463          	blt	a4,a7,8003de <vprintfmt+0x256>
    else if (lflag) {
  8003da:	08088d63          	beqz	a7,800474 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  8003de:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  8003e2:	0a044d63          	bltz	s0,80049c <vprintfmt+0x314>
            num = getint(&ap, lflag);
  8003e6:	8622                	mv	a2,s0
  8003e8:	8a66                	mv	s4,s9
  8003ea:	46a9                	li	a3,10
  8003ec:	bdcd                	j	8002de <vprintfmt+0x156>
            err = va_arg(ap, int);
  8003ee:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003f2:	4761                	li	a4,24
            err = va_arg(ap, int);
  8003f4:	0a21                	addi	s4,s4,8
            if (err < 0) {
  8003f6:	41f7d69b          	sraiw	a3,a5,0x1f
  8003fa:	8fb5                	xor	a5,a5,a3
  8003fc:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800400:	02d74163          	blt	a4,a3,800422 <vprintfmt+0x29a>
  800404:	00369793          	slli	a5,a3,0x3
  800408:	97de                	add	a5,a5,s7
  80040a:	639c                	ld	a5,0(a5)
  80040c:	cb99                	beqz	a5,800422 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  80040e:	86be                	mv	a3,a5
  800410:	00000617          	auipc	a2,0x0
  800414:	28860613          	addi	a2,a2,648 # 800698 <main+0x62>
  800418:	85a6                	mv	a1,s1
  80041a:	854a                	mv	a0,s2
  80041c:	0ce000ef          	jal	ra,8004ea <printfmt>
  800420:	b34d                	j	8001c2 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  800422:	00000617          	auipc	a2,0x0
  800426:	26660613          	addi	a2,a2,614 # 800688 <main+0x52>
  80042a:	85a6                	mv	a1,s1
  80042c:	854a                	mv	a0,s2
  80042e:	0bc000ef          	jal	ra,8004ea <printfmt>
  800432:	bb41                	j	8001c2 <vprintfmt+0x3a>
                p = "(null)";
  800434:	00000417          	auipc	s0,0x0
  800438:	24c40413          	addi	s0,s0,588 # 800680 <main+0x4a>
                for (width -= strnlen(p, precision); width > 0; width --) {
  80043c:	85e2                	mv	a1,s8
  80043e:	8522                	mv	a0,s0
  800440:	e43e                	sd	a5,8(sp)
  800442:	128000ef          	jal	ra,80056a <strnlen>
  800446:	40ad8dbb          	subw	s11,s11,a0
  80044a:	01b05b63          	blez	s11,800460 <vprintfmt+0x2d8>
                    putch(padc, putdat);
  80044e:	67a2                	ld	a5,8(sp)
  800450:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  800454:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  800456:	85a6                	mv	a1,s1
  800458:	8552                	mv	a0,s4
  80045a:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  80045c:	fe0d9ce3          	bnez	s11,800454 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800460:	00044783          	lbu	a5,0(s0)
  800464:	00140a13          	addi	s4,s0,1
  800468:	0007851b          	sext.w	a0,a5
  80046c:	d3a5                	beqz	a5,8003cc <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  80046e:	05e00413          	li	s0,94
  800472:	bf39                	j	800390 <vprintfmt+0x208>
        return va_arg(*ap, int);
  800474:	000a2403          	lw	s0,0(s4)
  800478:	b7ad                	j	8003e2 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  80047a:	000a6603          	lwu	a2,0(s4)
  80047e:	46a1                	li	a3,8
  800480:	8a2e                	mv	s4,a1
  800482:	bdb1                	j	8002de <vprintfmt+0x156>
  800484:	000a6603          	lwu	a2,0(s4)
  800488:	46a9                	li	a3,10
  80048a:	8a2e                	mv	s4,a1
  80048c:	bd89                	j	8002de <vprintfmt+0x156>
  80048e:	000a6603          	lwu	a2,0(s4)
  800492:	46c1                	li	a3,16
  800494:	8a2e                	mv	s4,a1
  800496:	b5a1                	j	8002de <vprintfmt+0x156>
                    putch(ch, putdat);
  800498:	9902                	jalr	s2
  80049a:	bf09                	j	8003ac <vprintfmt+0x224>
                putch('-', putdat);
  80049c:	85a6                	mv	a1,s1
  80049e:	02d00513          	li	a0,45
  8004a2:	e03e                	sd	a5,0(sp)
  8004a4:	9902                	jalr	s2
                num = -(long long)num;
  8004a6:	6782                	ld	a5,0(sp)
  8004a8:	8a66                	mv	s4,s9
  8004aa:	40800633          	neg	a2,s0
  8004ae:	46a9                	li	a3,10
  8004b0:	b53d                	j	8002de <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  8004b2:	03b05163          	blez	s11,8004d4 <vprintfmt+0x34c>
  8004b6:	02d00693          	li	a3,45
  8004ba:	f6d79de3          	bne	a5,a3,800434 <vprintfmt+0x2ac>
                p = "(null)";
  8004be:	00000417          	auipc	s0,0x0
  8004c2:	1c240413          	addi	s0,s0,450 # 800680 <main+0x4a>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004c6:	02800793          	li	a5,40
  8004ca:	02800513          	li	a0,40
  8004ce:	00140a13          	addi	s4,s0,1
  8004d2:	bd6d                	j	80038c <vprintfmt+0x204>
  8004d4:	00000a17          	auipc	s4,0x0
  8004d8:	1ada0a13          	addi	s4,s4,429 # 800681 <main+0x4b>
  8004dc:	02800513          	li	a0,40
  8004e0:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  8004e4:	05e00413          	li	s0,94
  8004e8:	b565                	j	800390 <vprintfmt+0x208>

00000000008004ea <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004ea:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  8004ec:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004f0:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004f2:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004f4:	ec06                	sd	ra,24(sp)
  8004f6:	f83a                	sd	a4,48(sp)
  8004f8:	fc3e                	sd	a5,56(sp)
  8004fa:	e0c2                	sd	a6,64(sp)
  8004fc:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  8004fe:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800500:	c89ff0ef          	jal	ra,800188 <vprintfmt>
}
  800504:	60e2                	ld	ra,24(sp)
  800506:	6161                	addi	sp,sp,80
  800508:	8082                	ret

000000000080050a <snprintf>:
 * @str:        the buffer to place the result into
 * @size:       the size of buffer, including the trailing null space
 * @fmt:        the format string to use
 * */
int
snprintf(char *str, size_t size, const char *fmt, ...) {
  80050a:	711d                	addi	sp,sp,-96
 * Call this function if you are already dealing with a va_list.
 * Or you probably want snprintf() instead.
 * */
int
vsnprintf(char *str, size_t size, const char *fmt, va_list ap) {
    struct sprintbuf b = {str, str + size - 1, 0};
  80050c:	15fd                	addi	a1,a1,-1
    va_start(ap, fmt);
  80050e:	03810313          	addi	t1,sp,56
    struct sprintbuf b = {str, str + size - 1, 0};
  800512:	95aa                	add	a1,a1,a0
snprintf(char *str, size_t size, const char *fmt, ...) {
  800514:	f406                	sd	ra,40(sp)
  800516:	fc36                	sd	a3,56(sp)
  800518:	e0ba                	sd	a4,64(sp)
  80051a:	e4be                	sd	a5,72(sp)
  80051c:	e8c2                	sd	a6,80(sp)
  80051e:	ecc6                	sd	a7,88(sp)
    va_start(ap, fmt);
  800520:	e01a                	sd	t1,0(sp)
    struct sprintbuf b = {str, str + size - 1, 0};
  800522:	e42a                	sd	a0,8(sp)
  800524:	e82e                	sd	a1,16(sp)
  800526:	cc02                	sw	zero,24(sp)
    if (str == NULL || b.buf > b.ebuf) {
  800528:	c115                	beqz	a0,80054c <snprintf+0x42>
  80052a:	02a5e163          	bltu	a1,a0,80054c <snprintf+0x42>
        return -E_INVAL;
    }
    // print the string to the buffer
    vprintfmt((void*)sprintputch, &b, fmt, ap);
  80052e:	00000517          	auipc	a0,0x0
  800532:	c4050513          	addi	a0,a0,-960 # 80016e <sprintputch>
  800536:	869a                	mv	a3,t1
  800538:	002c                	addi	a1,sp,8
  80053a:	c4fff0ef          	jal	ra,800188 <vprintfmt>
    // null terminate the buffer
    *b.buf = '\0';
  80053e:	67a2                	ld	a5,8(sp)
  800540:	00078023          	sb	zero,0(a5)
    return b.cnt;
  800544:	4562                	lw	a0,24(sp)
}
  800546:	70a2                	ld	ra,40(sp)
  800548:	6125                	addi	sp,sp,96
  80054a:	8082                	ret
        return -E_INVAL;
  80054c:	5575                	li	a0,-3
  80054e:	bfe5                	j	800546 <snprintf+0x3c>

0000000000800550 <strlen>:
 * The strlen() function returns the length of string @s.
 * */
size_t
strlen(const char *s) {
    size_t cnt = 0;
    while (*s ++ != '\0') {
  800550:	00054783          	lbu	a5,0(a0)
strlen(const char *s) {
  800554:	872a                	mv	a4,a0
    size_t cnt = 0;
  800556:	4501                	li	a0,0
    while (*s ++ != '\0') {
  800558:	cb81                	beqz	a5,800568 <strlen+0x18>
        cnt ++;
  80055a:	0505                	addi	a0,a0,1
    while (*s ++ != '\0') {
  80055c:	00a707b3          	add	a5,a4,a0
  800560:	0007c783          	lbu	a5,0(a5)
  800564:	fbfd                	bnez	a5,80055a <strlen+0xa>
  800566:	8082                	ret
    }
    return cnt;
}
  800568:	8082                	ret

000000000080056a <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  80056a:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  80056c:	e589                	bnez	a1,800576 <strnlen+0xc>
  80056e:	a811                	j	800582 <strnlen+0x18>
        cnt ++;
  800570:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800572:	00f58863          	beq	a1,a5,800582 <strnlen+0x18>
  800576:	00f50733          	add	a4,a0,a5
  80057a:	00074703          	lbu	a4,0(a4)
  80057e:	fb6d                	bnez	a4,800570 <strnlen+0x6>
  800580:	85be                	mv	a1,a5
    }
    return cnt;
}
  800582:	852e                	mv	a0,a1
  800584:	8082                	ret

0000000000800586 <forktree>:
        exit(0);
    }
}

void
forktree(const char *cur) {
  800586:	1101                	addi	sp,sp,-32
  800588:	ec06                	sd	ra,24(sp)
  80058a:	e822                	sd	s0,16(sp)
  80058c:	842a                	mv	s0,a0
    cprintf("%04x: I am '%s'\n", getpid(), cur);
  80058e:	b67ff0ef          	jal	ra,8000f4 <getpid>
  800592:	85aa                	mv	a1,a0
  800594:	8622                	mv	a2,s0
  800596:	00000517          	auipc	a0,0x0
  80059a:	3ea50513          	addi	a0,a0,1002 # 800980 <error_string+0xc8>
  80059e:	aa3ff0ef          	jal	ra,800040 <cprintf>

    forkchild(cur, '0');
  8005a2:	03000593          	li	a1,48
  8005a6:	8522                	mv	a0,s0
  8005a8:	044000ef          	jal	ra,8005ec <forkchild>
    if (strlen(cur) >= DEPTH)
  8005ac:	8522                	mv	a0,s0
  8005ae:	fa3ff0ef          	jal	ra,800550 <strlen>
  8005b2:	478d                	li	a5,3
  8005b4:	00a7f663          	bgeu	a5,a0,8005c0 <forktree+0x3a>
    forkchild(cur, '1');
}
  8005b8:	60e2                	ld	ra,24(sp)
  8005ba:	6442                	ld	s0,16(sp)
  8005bc:	6105                	addi	sp,sp,32
  8005be:	8082                	ret
    snprintf(nxt, DEPTH + 1, "%s%c", cur, branch);
  8005c0:	03100713          	li	a4,49
  8005c4:	86a2                	mv	a3,s0
  8005c6:	00000617          	auipc	a2,0x0
  8005ca:	3d260613          	addi	a2,a2,978 # 800998 <error_string+0xe0>
  8005ce:	4595                	li	a1,5
  8005d0:	0028                	addi	a0,sp,8
  8005d2:	f39ff0ef          	jal	ra,80050a <snprintf>
    if (fork() == 0) {
  8005d6:	b1bff0ef          	jal	ra,8000f0 <fork>
  8005da:	fd79                	bnez	a0,8005b8 <forktree+0x32>
        forktree(nxt);
  8005dc:	0028                	addi	a0,sp,8
  8005de:	fa9ff0ef          	jal	ra,800586 <forktree>
        yield();
  8005e2:	b11ff0ef          	jal	ra,8000f2 <yield>
        exit(0);
  8005e6:	4501                	li	a0,0
  8005e8:	af3ff0ef          	jal	ra,8000da <exit>

00000000008005ec <forkchild>:
forkchild(const char *cur, char branch) {
  8005ec:	7179                	addi	sp,sp,-48
  8005ee:	f022                	sd	s0,32(sp)
  8005f0:	ec26                	sd	s1,24(sp)
  8005f2:	f406                	sd	ra,40(sp)
  8005f4:	842a                	mv	s0,a0
  8005f6:	84ae                	mv	s1,a1
    if (strlen(cur) >= DEPTH)
  8005f8:	f59ff0ef          	jal	ra,800550 <strlen>
  8005fc:	478d                	li	a5,3
  8005fe:	00a7f763          	bgeu	a5,a0,80060c <forkchild+0x20>
}
  800602:	70a2                	ld	ra,40(sp)
  800604:	7402                	ld	s0,32(sp)
  800606:	64e2                	ld	s1,24(sp)
  800608:	6145                	addi	sp,sp,48
  80060a:	8082                	ret
    snprintf(nxt, DEPTH + 1, "%s%c", cur, branch);
  80060c:	8726                	mv	a4,s1
  80060e:	86a2                	mv	a3,s0
  800610:	00000617          	auipc	a2,0x0
  800614:	38860613          	addi	a2,a2,904 # 800998 <error_string+0xe0>
  800618:	4595                	li	a1,5
  80061a:	0028                	addi	a0,sp,8
  80061c:	eefff0ef          	jal	ra,80050a <snprintf>
    if (fork() == 0) {
  800620:	ad1ff0ef          	jal	ra,8000f0 <fork>
  800624:	fd79                	bnez	a0,800602 <forkchild+0x16>
        forktree(nxt);
  800626:	0028                	addi	a0,sp,8
  800628:	f5fff0ef          	jal	ra,800586 <forktree>
        yield();
  80062c:	ac7ff0ef          	jal	ra,8000f2 <yield>
        exit(0);
  800630:	4501                	li	a0,0
  800632:	aa9ff0ef          	jal	ra,8000da <exit>

0000000000800636 <main>:

int
main(void) {
  800636:	1141                	addi	sp,sp,-16
    forktree("");
  800638:	00000517          	auipc	a0,0x0
  80063c:	35850513          	addi	a0,a0,856 # 800990 <error_string+0xd8>
main(void) {
  800640:	e406                	sd	ra,8(sp)
    forktree("");
  800642:	f45ff0ef          	jal	ra,800586 <forktree>
    return 0;
}
  800646:	60a2                	ld	ra,8(sp)
  800648:	4501                	li	a0,0
  80064a:	0141                	addi	sp,sp,16
  80064c:	8082                	ret
