
obj/__user_softint.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	094000ef          	jal	ra,8000b4 <umain>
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
  80002e:	05c000ef          	jal	ra,80008a <sys_putc>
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
  80006a:	0c2000ef          	jal	ra,80012c <vprintfmt>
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

000000000080008a <sys_putc>:
sys_getpid(void) {
    return syscall(SYS_getpid, 0, 0, 0, 0, 0);
}

int
sys_putc(int64_t c) {
  80008a:	85aa                	mv	a1,a0
    register uintptr_t a2 asm("a2") = arg2;
  80008c:	4601                	li	a2,0
    register uintptr_t a0 asm("a0") = num;
  80008e:	4579                	li	a0,30
    register uintptr_t a3 asm("a3") = arg3;
  800090:	4681                	li	a3,0
    register uintptr_t a4 asm("a4") = arg4;
  800092:	4701                	li	a4,0
    register uintptr_t a5 asm("a5") = arg5;
  800094:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
  800096:	00000073          	ecall
    return syscall(SYS_putc, (uintptr_t)c, 0, 0, 0, 0);
}
  80009a:	2501                	sext.w	a0,a0
  80009c:	8082                	ret

000000000080009e <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  80009e:	1141                	addi	sp,sp,-16
  8000a0:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  8000a2:	fd5ff0ef          	jal	ra,800076 <sys_exit>
    cprintf("BUG: exit failed.\n");
  8000a6:	00000517          	auipc	a0,0x0
  8000aa:	43250513          	addi	a0,a0,1074 # 8004d8 <main+0xe>
  8000ae:	f93ff0ef          	jal	ra,800040 <cprintf>
    while (1);
  8000b2:	a001                	j	8000b2 <exit+0x14>

00000000008000b4 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  8000b4:	1141                	addi	sp,sp,-16
  8000b6:	e406                	sd	ra,8(sp)
    int ret = main();
  8000b8:	412000ef          	jal	ra,8004ca <main>
    exit(ret);
  8000bc:	fe3ff0ef          	jal	ra,80009e <exit>

00000000008000c0 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  8000c0:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000c4:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  8000c6:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000ca:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  8000cc:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  8000d0:	f022                	sd	s0,32(sp)
  8000d2:	ec26                	sd	s1,24(sp)
  8000d4:	e84a                	sd	s2,16(sp)
  8000d6:	f406                	sd	ra,40(sp)
  8000d8:	e44e                	sd	s3,8(sp)
  8000da:	84aa                	mv	s1,a0
  8000dc:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  8000de:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  8000e2:	2a01                	sext.w	s4,s4
    if (num >= base) {
  8000e4:	03067e63          	bgeu	a2,a6,800120 <printnum+0x60>
  8000e8:	89be                	mv	s3,a5
        while (-- width > 0)
  8000ea:	00805763          	blez	s0,8000f8 <printnum+0x38>
  8000ee:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  8000f0:	85ca                	mv	a1,s2
  8000f2:	854e                	mv	a0,s3
  8000f4:	9482                	jalr	s1
        while (-- width > 0)
  8000f6:	fc65                	bnez	s0,8000ee <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  8000f8:	1a02                	slli	s4,s4,0x20
  8000fa:	00000797          	auipc	a5,0x0
  8000fe:	3f678793          	addi	a5,a5,1014 # 8004f0 <main+0x26>
  800102:	020a5a13          	srli	s4,s4,0x20
  800106:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  800108:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  80010a:	000a4503          	lbu	a0,0(s4)
}
  80010e:	70a2                	ld	ra,40(sp)
  800110:	69a2                	ld	s3,8(sp)
  800112:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  800114:	85ca                	mv	a1,s2
  800116:	87a6                	mv	a5,s1
}
  800118:	6942                	ld	s2,16(sp)
  80011a:	64e2                	ld	s1,24(sp)
  80011c:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  80011e:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  800120:	03065633          	divu	a2,a2,a6
  800124:	8722                	mv	a4,s0
  800126:	f9bff0ef          	jal	ra,8000c0 <printnum>
  80012a:	b7f9                	j	8000f8 <printnum+0x38>

000000000080012c <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  80012c:	7119                	addi	sp,sp,-128
  80012e:	f4a6                	sd	s1,104(sp)
  800130:	f0ca                	sd	s2,96(sp)
  800132:	ecce                	sd	s3,88(sp)
  800134:	e8d2                	sd	s4,80(sp)
  800136:	e4d6                	sd	s5,72(sp)
  800138:	e0da                	sd	s6,64(sp)
  80013a:	fc5e                	sd	s7,56(sp)
  80013c:	f06a                	sd	s10,32(sp)
  80013e:	fc86                	sd	ra,120(sp)
  800140:	f8a2                	sd	s0,112(sp)
  800142:	f862                	sd	s8,48(sp)
  800144:	f466                	sd	s9,40(sp)
  800146:	ec6e                	sd	s11,24(sp)
  800148:	892a                	mv	s2,a0
  80014a:	84ae                	mv	s1,a1
  80014c:	8d32                	mv	s10,a2
  80014e:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800150:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
  800154:	5b7d                	li	s6,-1
  800156:	00000a97          	auipc	s5,0x0
  80015a:	3cea8a93          	addi	s5,s5,974 # 800524 <main+0x5a>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80015e:	00000b97          	auipc	s7,0x0
  800162:	5e2b8b93          	addi	s7,s7,1506 # 800740 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800166:	000d4503          	lbu	a0,0(s10)
  80016a:	001d0413          	addi	s0,s10,1
  80016e:	01350a63          	beq	a0,s3,800182 <vprintfmt+0x56>
            if (ch == '\0') {
  800172:	c121                	beqz	a0,8001b2 <vprintfmt+0x86>
            putch(ch, putdat);
  800174:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800176:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  800178:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80017a:	fff44503          	lbu	a0,-1(s0)
  80017e:	ff351ae3          	bne	a0,s3,800172 <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  800182:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  800186:	02000793          	li	a5,32
        lflag = altflag = 0;
  80018a:	4c81                	li	s9,0
  80018c:	4881                	li	a7,0
        width = precision = -1;
  80018e:	5c7d                	li	s8,-1
  800190:	5dfd                	li	s11,-1
  800192:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  800196:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  800198:	fdd6059b          	addiw	a1,a2,-35
  80019c:	0ff5f593          	zext.b	a1,a1
  8001a0:	00140d13          	addi	s10,s0,1
  8001a4:	04b56263          	bltu	a0,a1,8001e8 <vprintfmt+0xbc>
  8001a8:	058a                	slli	a1,a1,0x2
  8001aa:	95d6                	add	a1,a1,s5
  8001ac:	4194                	lw	a3,0(a1)
  8001ae:	96d6                	add	a3,a3,s5
  8001b0:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  8001b2:	70e6                	ld	ra,120(sp)
  8001b4:	7446                	ld	s0,112(sp)
  8001b6:	74a6                	ld	s1,104(sp)
  8001b8:	7906                	ld	s2,96(sp)
  8001ba:	69e6                	ld	s3,88(sp)
  8001bc:	6a46                	ld	s4,80(sp)
  8001be:	6aa6                	ld	s5,72(sp)
  8001c0:	6b06                	ld	s6,64(sp)
  8001c2:	7be2                	ld	s7,56(sp)
  8001c4:	7c42                	ld	s8,48(sp)
  8001c6:	7ca2                	ld	s9,40(sp)
  8001c8:	7d02                	ld	s10,32(sp)
  8001ca:	6de2                	ld	s11,24(sp)
  8001cc:	6109                	addi	sp,sp,128
  8001ce:	8082                	ret
            padc = '0';
  8001d0:	87b2                	mv	a5,a2
            goto reswitch;
  8001d2:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  8001d6:	846a                	mv	s0,s10
  8001d8:	00140d13          	addi	s10,s0,1
  8001dc:	fdd6059b          	addiw	a1,a2,-35
  8001e0:	0ff5f593          	zext.b	a1,a1
  8001e4:	fcb572e3          	bgeu	a0,a1,8001a8 <vprintfmt+0x7c>
            putch('%', putdat);
  8001e8:	85a6                	mv	a1,s1
  8001ea:	02500513          	li	a0,37
  8001ee:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  8001f0:	fff44783          	lbu	a5,-1(s0)
  8001f4:	8d22                	mv	s10,s0
  8001f6:	f73788e3          	beq	a5,s3,800166 <vprintfmt+0x3a>
  8001fa:	ffed4783          	lbu	a5,-2(s10)
  8001fe:	1d7d                	addi	s10,s10,-1
  800200:	ff379de3          	bne	a5,s3,8001fa <vprintfmt+0xce>
  800204:	b78d                	j	800166 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  800206:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  80020a:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  80020e:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  800210:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  800214:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  800218:	02d86463          	bltu	a6,a3,800240 <vprintfmt+0x114>
                ch = *fmt;
  80021c:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  800220:	002c169b          	slliw	a3,s8,0x2
  800224:	0186873b          	addw	a4,a3,s8
  800228:	0017171b          	slliw	a4,a4,0x1
  80022c:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  80022e:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  800232:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  800234:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  800238:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  80023c:	fed870e3          	bgeu	a6,a3,80021c <vprintfmt+0xf0>
            if (width < 0)
  800240:	f40ddce3          	bgez	s11,800198 <vprintfmt+0x6c>
                width = precision, precision = -1;
  800244:	8de2                	mv	s11,s8
  800246:	5c7d                	li	s8,-1
  800248:	bf81                	j	800198 <vprintfmt+0x6c>
            if (width < 0)
  80024a:	fffdc693          	not	a3,s11
  80024e:	96fd                	srai	a3,a3,0x3f
  800250:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  800254:	00144603          	lbu	a2,1(s0)
  800258:	2d81                	sext.w	s11,s11
  80025a:	846a                	mv	s0,s10
            goto reswitch;
  80025c:	bf35                	j	800198 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  80025e:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  800262:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  800266:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  800268:	846a                	mv	s0,s10
            goto process_precision;
  80026a:	bfd9                	j	800240 <vprintfmt+0x114>
    if (lflag >= 2) {
  80026c:	4705                	li	a4,1
            precision = va_arg(ap, int);
  80026e:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800272:	01174463          	blt	a4,a7,80027a <vprintfmt+0x14e>
    else if (lflag) {
  800276:	1a088e63          	beqz	a7,800432 <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  80027a:	000a3603          	ld	a2,0(s4)
  80027e:	46c1                	li	a3,16
  800280:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  800282:	2781                	sext.w	a5,a5
  800284:	876e                	mv	a4,s11
  800286:	85a6                	mv	a1,s1
  800288:	854a                	mv	a0,s2
  80028a:	e37ff0ef          	jal	ra,8000c0 <printnum>
            break;
  80028e:	bde1                	j	800166 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  800290:	000a2503          	lw	a0,0(s4)
  800294:	85a6                	mv	a1,s1
  800296:	0a21                	addi	s4,s4,8
  800298:	9902                	jalr	s2
            break;
  80029a:	b5f1                	j	800166 <vprintfmt+0x3a>
    if (lflag >= 2) {
  80029c:	4705                	li	a4,1
            precision = va_arg(ap, int);
  80029e:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  8002a2:	01174463          	blt	a4,a7,8002aa <vprintfmt+0x17e>
    else if (lflag) {
  8002a6:	18088163          	beqz	a7,800428 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  8002aa:	000a3603          	ld	a2,0(s4)
  8002ae:	46a9                	li	a3,10
  8002b0:	8a2e                	mv	s4,a1
  8002b2:	bfc1                	j	800282 <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  8002b4:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  8002b8:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  8002ba:	846a                	mv	s0,s10
            goto reswitch;
  8002bc:	bdf1                	j	800198 <vprintfmt+0x6c>
            putch(ch, putdat);
  8002be:	85a6                	mv	a1,s1
  8002c0:	02500513          	li	a0,37
  8002c4:	9902                	jalr	s2
            break;
  8002c6:	b545                	j	800166 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  8002c8:	00144603          	lbu	a2,1(s0)
            lflag ++;
  8002cc:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  8002ce:	846a                	mv	s0,s10
            goto reswitch;
  8002d0:	b5e1                	j	800198 <vprintfmt+0x6c>
    if (lflag >= 2) {
  8002d2:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8002d4:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  8002d8:	01174463          	blt	a4,a7,8002e0 <vprintfmt+0x1b4>
    else if (lflag) {
  8002dc:	14088163          	beqz	a7,80041e <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  8002e0:	000a3603          	ld	a2,0(s4)
  8002e4:	46a1                	li	a3,8
  8002e6:	8a2e                	mv	s4,a1
  8002e8:	bf69                	j	800282 <vprintfmt+0x156>
            putch('0', putdat);
  8002ea:	03000513          	li	a0,48
  8002ee:	85a6                	mv	a1,s1
  8002f0:	e03e                	sd	a5,0(sp)
  8002f2:	9902                	jalr	s2
            putch('x', putdat);
  8002f4:	85a6                	mv	a1,s1
  8002f6:	07800513          	li	a0,120
  8002fa:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002fc:	0a21                	addi	s4,s4,8
            goto number;
  8002fe:	6782                	ld	a5,0(sp)
  800300:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800302:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  800306:	bfb5                	j	800282 <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  800308:	000a3403          	ld	s0,0(s4)
  80030c:	008a0713          	addi	a4,s4,8
  800310:	e03a                	sd	a4,0(sp)
  800312:	14040263          	beqz	s0,800456 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  800316:	0fb05763          	blez	s11,800404 <vprintfmt+0x2d8>
  80031a:	02d00693          	li	a3,45
  80031e:	0cd79163          	bne	a5,a3,8003e0 <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800322:	00044783          	lbu	a5,0(s0)
  800326:	0007851b          	sext.w	a0,a5
  80032a:	cf85                	beqz	a5,800362 <vprintfmt+0x236>
  80032c:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  800330:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800334:	000c4563          	bltz	s8,80033e <vprintfmt+0x212>
  800338:	3c7d                	addiw	s8,s8,-1
  80033a:	036c0263          	beq	s8,s6,80035e <vprintfmt+0x232>
                    putch('?', putdat);
  80033e:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  800340:	0e0c8e63          	beqz	s9,80043c <vprintfmt+0x310>
  800344:	3781                	addiw	a5,a5,-32
  800346:	0ef47b63          	bgeu	s0,a5,80043c <vprintfmt+0x310>
                    putch('?', putdat);
  80034a:	03f00513          	li	a0,63
  80034e:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800350:	000a4783          	lbu	a5,0(s4)
  800354:	3dfd                	addiw	s11,s11,-1
  800356:	0a05                	addi	s4,s4,1
  800358:	0007851b          	sext.w	a0,a5
  80035c:	ffe1                	bnez	a5,800334 <vprintfmt+0x208>
            for (; width > 0; width --) {
  80035e:	01b05963          	blez	s11,800370 <vprintfmt+0x244>
  800362:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  800364:	85a6                	mv	a1,s1
  800366:	02000513          	li	a0,32
  80036a:	9902                	jalr	s2
            for (; width > 0; width --) {
  80036c:	fe0d9be3          	bnez	s11,800362 <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  800370:	6a02                	ld	s4,0(sp)
  800372:	bbd5                	j	800166 <vprintfmt+0x3a>
    if (lflag >= 2) {
  800374:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800376:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  80037a:	01174463          	blt	a4,a7,800382 <vprintfmt+0x256>
    else if (lflag) {
  80037e:	08088d63          	beqz	a7,800418 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  800382:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  800386:	0a044d63          	bltz	s0,800440 <vprintfmt+0x314>
            num = getint(&ap, lflag);
  80038a:	8622                	mv	a2,s0
  80038c:	8a66                	mv	s4,s9
  80038e:	46a9                	li	a3,10
  800390:	bdcd                	j	800282 <vprintfmt+0x156>
            err = va_arg(ap, int);
  800392:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800396:	4761                	li	a4,24
            err = va_arg(ap, int);
  800398:	0a21                	addi	s4,s4,8
            if (err < 0) {
  80039a:	41f7d69b          	sraiw	a3,a5,0x1f
  80039e:	8fb5                	xor	a5,a5,a3
  8003a0:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003a4:	02d74163          	blt	a4,a3,8003c6 <vprintfmt+0x29a>
  8003a8:	00369793          	slli	a5,a3,0x3
  8003ac:	97de                	add	a5,a5,s7
  8003ae:	639c                	ld	a5,0(a5)
  8003b0:	cb99                	beqz	a5,8003c6 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  8003b2:	86be                	mv	a3,a5
  8003b4:	00000617          	auipc	a2,0x0
  8003b8:	16c60613          	addi	a2,a2,364 # 800520 <main+0x56>
  8003bc:	85a6                	mv	a1,s1
  8003be:	854a                	mv	a0,s2
  8003c0:	0ce000ef          	jal	ra,80048e <printfmt>
  8003c4:	b34d                	j	800166 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  8003c6:	00000617          	auipc	a2,0x0
  8003ca:	14a60613          	addi	a2,a2,330 # 800510 <main+0x46>
  8003ce:	85a6                	mv	a1,s1
  8003d0:	854a                	mv	a0,s2
  8003d2:	0bc000ef          	jal	ra,80048e <printfmt>
  8003d6:	bb41                	j	800166 <vprintfmt+0x3a>
                p = "(null)";
  8003d8:	00000417          	auipc	s0,0x0
  8003dc:	13040413          	addi	s0,s0,304 # 800508 <main+0x3e>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8003e0:	85e2                	mv	a1,s8
  8003e2:	8522                	mv	a0,s0
  8003e4:	e43e                	sd	a5,8(sp)
  8003e6:	0c8000ef          	jal	ra,8004ae <strnlen>
  8003ea:	40ad8dbb          	subw	s11,s11,a0
  8003ee:	01b05b63          	blez	s11,800404 <vprintfmt+0x2d8>
                    putch(padc, putdat);
  8003f2:	67a2                	ld	a5,8(sp)
  8003f4:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  8003f8:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  8003fa:	85a6                	mv	a1,s1
  8003fc:	8552                	mv	a0,s4
  8003fe:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  800400:	fe0d9ce3          	bnez	s11,8003f8 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800404:	00044783          	lbu	a5,0(s0)
  800408:	00140a13          	addi	s4,s0,1
  80040c:	0007851b          	sext.w	a0,a5
  800410:	d3a5                	beqz	a5,800370 <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  800412:	05e00413          	li	s0,94
  800416:	bf39                	j	800334 <vprintfmt+0x208>
        return va_arg(*ap, int);
  800418:	000a2403          	lw	s0,0(s4)
  80041c:	b7ad                	j	800386 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  80041e:	000a6603          	lwu	a2,0(s4)
  800422:	46a1                	li	a3,8
  800424:	8a2e                	mv	s4,a1
  800426:	bdb1                	j	800282 <vprintfmt+0x156>
  800428:	000a6603          	lwu	a2,0(s4)
  80042c:	46a9                	li	a3,10
  80042e:	8a2e                	mv	s4,a1
  800430:	bd89                	j	800282 <vprintfmt+0x156>
  800432:	000a6603          	lwu	a2,0(s4)
  800436:	46c1                	li	a3,16
  800438:	8a2e                	mv	s4,a1
  80043a:	b5a1                	j	800282 <vprintfmt+0x156>
                    putch(ch, putdat);
  80043c:	9902                	jalr	s2
  80043e:	bf09                	j	800350 <vprintfmt+0x224>
                putch('-', putdat);
  800440:	85a6                	mv	a1,s1
  800442:	02d00513          	li	a0,45
  800446:	e03e                	sd	a5,0(sp)
  800448:	9902                	jalr	s2
                num = -(long long)num;
  80044a:	6782                	ld	a5,0(sp)
  80044c:	8a66                	mv	s4,s9
  80044e:	40800633          	neg	a2,s0
  800452:	46a9                	li	a3,10
  800454:	b53d                	j	800282 <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  800456:	03b05163          	blez	s11,800478 <vprintfmt+0x34c>
  80045a:	02d00693          	li	a3,45
  80045e:	f6d79de3          	bne	a5,a3,8003d8 <vprintfmt+0x2ac>
                p = "(null)";
  800462:	00000417          	auipc	s0,0x0
  800466:	0a640413          	addi	s0,s0,166 # 800508 <main+0x3e>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80046a:	02800793          	li	a5,40
  80046e:	02800513          	li	a0,40
  800472:	00140a13          	addi	s4,s0,1
  800476:	bd6d                	j	800330 <vprintfmt+0x204>
  800478:	00000a17          	auipc	s4,0x0
  80047c:	091a0a13          	addi	s4,s4,145 # 800509 <main+0x3f>
  800480:	02800513          	li	a0,40
  800484:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  800488:	05e00413          	li	s0,94
  80048c:	b565                	j	800334 <vprintfmt+0x208>

000000000080048e <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80048e:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  800490:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800494:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800496:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800498:	ec06                	sd	ra,24(sp)
  80049a:	f83a                	sd	a4,48(sp)
  80049c:	fc3e                	sd	a5,56(sp)
  80049e:	e0c2                	sd	a6,64(sp)
  8004a0:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  8004a2:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004a4:	c89ff0ef          	jal	ra,80012c <vprintfmt>
}
  8004a8:	60e2                	ld	ra,24(sp)
  8004aa:	6161                	addi	sp,sp,80
  8004ac:	8082                	ret

00000000008004ae <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  8004ae:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  8004b0:	e589                	bnez	a1,8004ba <strnlen+0xc>
  8004b2:	a811                	j	8004c6 <strnlen+0x18>
        cnt ++;
  8004b4:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  8004b6:	00f58863          	beq	a1,a5,8004c6 <strnlen+0x18>
  8004ba:	00f50733          	add	a4,a0,a5
  8004be:	00074703          	lbu	a4,0(a4)
  8004c2:	fb6d                	bnez	a4,8004b4 <strnlen+0x6>
  8004c4:	85be                	mv	a1,a5
    }
    return cnt;
}
  8004c6:	852e                	mv	a0,a1
  8004c8:	8082                	ret

00000000008004ca <main>:
#include <stdio.h>
#include <ulib.h>

int
main(void) {
  8004ca:	1141                	addi	sp,sp,-16
	// Never mind
    // asm volatile("int $14");
    exit(0);
  8004cc:	4501                	li	a0,0
main(void) {
  8004ce:	e406                	sd	ra,8(sp)
    exit(0);
  8004d0:	bcfff0ef          	jal	ra,80009e <exit>
