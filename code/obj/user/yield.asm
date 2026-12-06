
obj/__user_yield.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	0c0000ef          	jal	ra,8000e0 <umain>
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
  80002e:	084000ef          	jal	ra,8000b2 <sys_putc>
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
  80006a:	0ee000ef          	jal	ra,800158 <vprintfmt>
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

000000000080008a <sys_yield>:
    register uintptr_t a0 asm("a0") = num;
  80008a:	4529                	li	a0,10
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
}

int
sys_yield(void) {
    return syscall(SYS_yield, 0, 0, 0, 0, 0);
}
  80009a:	2501                	sext.w	a0,a0
  80009c:	8082                	ret

000000000080009e <sys_getpid>:
    register uintptr_t a0 asm("a0") = num;
  80009e:	4549                	li	a0,18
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
sys_getpid(void) {
    return syscall(SYS_getpid, 0, 0, 0, 0, 0);
}
  8000ae:	2501                	sext.w	a0,a0
  8000b0:	8082                	ret

00000000008000b2 <sys_putc>:

int
sys_putc(int64_t c) {
  8000b2:	85aa                	mv	a1,a0
    register uintptr_t a2 asm("a2") = arg2;
  8000b4:	4601                	li	a2,0
    register uintptr_t a0 asm("a0") = num;
  8000b6:	4579                	li	a0,30
    register uintptr_t a3 asm("a3") = arg3;
  8000b8:	4681                	li	a3,0
    register uintptr_t a4 asm("a4") = arg4;
  8000ba:	4701                	li	a4,0
    register uintptr_t a5 asm("a5") = arg5;
  8000bc:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
  8000be:	00000073          	ecall
    return syscall(SYS_putc, (uintptr_t)c, 0, 0, 0, 0);
}
  8000c2:	2501                	sext.w	a0,a0
  8000c4:	8082                	ret

00000000008000c6 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  8000c6:	1141                	addi	sp,sp,-16
  8000c8:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  8000ca:	fadff0ef          	jal	ra,800076 <sys_exit>
    cprintf("BUG: exit failed.\n");
  8000ce:	00000517          	auipc	a0,0x0
  8000d2:	49a50513          	addi	a0,a0,1178 # 800568 <main+0x72>
  8000d6:	f6bff0ef          	jal	ra,800040 <cprintf>
    while (1);
  8000da:	a001                	j	8000da <exit+0x14>

00000000008000dc <yield>:
    return sys_wait(pid, store);
}

void
yield(void) {
    sys_yield();
  8000dc:	b77d                	j	80008a <sys_yield>

00000000008000de <getpid>:
    return sys_kill(pid);
}

int
getpid(void) {
    return sys_getpid();
  8000de:	b7c1                	j	80009e <sys_getpid>

00000000008000e0 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  8000e0:	1141                	addi	sp,sp,-16
  8000e2:	e406                	sd	ra,8(sp)
    int ret = main();
  8000e4:	412000ef          	jal	ra,8004f6 <main>
    exit(ret);
  8000e8:	fdfff0ef          	jal	ra,8000c6 <exit>

00000000008000ec <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  8000ec:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000f0:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  8000f2:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000f6:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  8000f8:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  8000fc:	f022                	sd	s0,32(sp)
  8000fe:	ec26                	sd	s1,24(sp)
  800100:	e84a                	sd	s2,16(sp)
  800102:	f406                	sd	ra,40(sp)
  800104:	e44e                	sd	s3,8(sp)
  800106:	84aa                	mv	s1,a0
  800108:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  80010a:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  80010e:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800110:	03067e63          	bgeu	a2,a6,80014c <printnum+0x60>
  800114:	89be                	mv	s3,a5
        while (-- width > 0)
  800116:	00805763          	blez	s0,800124 <printnum+0x38>
  80011a:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  80011c:	85ca                	mv	a1,s2
  80011e:	854e                	mv	a0,s3
  800120:	9482                	jalr	s1
        while (-- width > 0)
  800122:	fc65                	bnez	s0,80011a <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  800124:	1a02                	slli	s4,s4,0x20
  800126:	00000797          	auipc	a5,0x0
  80012a:	45a78793          	addi	a5,a5,1114 # 800580 <main+0x8a>
  80012e:	020a5a13          	srli	s4,s4,0x20
  800132:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  800134:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  800136:	000a4503          	lbu	a0,0(s4)
}
  80013a:	70a2                	ld	ra,40(sp)
  80013c:	69a2                	ld	s3,8(sp)
  80013e:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  800140:	85ca                	mv	a1,s2
  800142:	87a6                	mv	a5,s1
}
  800144:	6942                	ld	s2,16(sp)
  800146:	64e2                	ld	s1,24(sp)
  800148:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  80014a:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  80014c:	03065633          	divu	a2,a2,a6
  800150:	8722                	mv	a4,s0
  800152:	f9bff0ef          	jal	ra,8000ec <printnum>
  800156:	b7f9                	j	800124 <printnum+0x38>

0000000000800158 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  800158:	7119                	addi	sp,sp,-128
  80015a:	f4a6                	sd	s1,104(sp)
  80015c:	f0ca                	sd	s2,96(sp)
  80015e:	ecce                	sd	s3,88(sp)
  800160:	e8d2                	sd	s4,80(sp)
  800162:	e4d6                	sd	s5,72(sp)
  800164:	e0da                	sd	s6,64(sp)
  800166:	fc5e                	sd	s7,56(sp)
  800168:	f06a                	sd	s10,32(sp)
  80016a:	fc86                	sd	ra,120(sp)
  80016c:	f8a2                	sd	s0,112(sp)
  80016e:	f862                	sd	s8,48(sp)
  800170:	f466                	sd	s9,40(sp)
  800172:	ec6e                	sd	s11,24(sp)
  800174:	892a                	mv	s2,a0
  800176:	84ae                	mv	s1,a1
  800178:	8d32                	mv	s10,a2
  80017a:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80017c:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
  800180:	5b7d                	li	s6,-1
  800182:	00000a97          	auipc	s5,0x0
  800186:	432a8a93          	addi	s5,s5,1074 # 8005b4 <main+0xbe>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80018a:	00000b97          	auipc	s7,0x0
  80018e:	646b8b93          	addi	s7,s7,1606 # 8007d0 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800192:	000d4503          	lbu	a0,0(s10)
  800196:	001d0413          	addi	s0,s10,1
  80019a:	01350a63          	beq	a0,s3,8001ae <vprintfmt+0x56>
            if (ch == '\0') {
  80019e:	c121                	beqz	a0,8001de <vprintfmt+0x86>
            putch(ch, putdat);
  8001a0:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001a2:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  8001a4:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001a6:	fff44503          	lbu	a0,-1(s0)
  8001aa:	ff351ae3          	bne	a0,s3,80019e <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  8001ae:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  8001b2:	02000793          	li	a5,32
        lflag = altflag = 0;
  8001b6:	4c81                	li	s9,0
  8001b8:	4881                	li	a7,0
        width = precision = -1;
  8001ba:	5c7d                	li	s8,-1
  8001bc:	5dfd                	li	s11,-1
  8001be:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  8001c2:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  8001c4:	fdd6059b          	addiw	a1,a2,-35
  8001c8:	0ff5f593          	zext.b	a1,a1
  8001cc:	00140d13          	addi	s10,s0,1
  8001d0:	04b56263          	bltu	a0,a1,800214 <vprintfmt+0xbc>
  8001d4:	058a                	slli	a1,a1,0x2
  8001d6:	95d6                	add	a1,a1,s5
  8001d8:	4194                	lw	a3,0(a1)
  8001da:	96d6                	add	a3,a3,s5
  8001dc:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  8001de:	70e6                	ld	ra,120(sp)
  8001e0:	7446                	ld	s0,112(sp)
  8001e2:	74a6                	ld	s1,104(sp)
  8001e4:	7906                	ld	s2,96(sp)
  8001e6:	69e6                	ld	s3,88(sp)
  8001e8:	6a46                	ld	s4,80(sp)
  8001ea:	6aa6                	ld	s5,72(sp)
  8001ec:	6b06                	ld	s6,64(sp)
  8001ee:	7be2                	ld	s7,56(sp)
  8001f0:	7c42                	ld	s8,48(sp)
  8001f2:	7ca2                	ld	s9,40(sp)
  8001f4:	7d02                	ld	s10,32(sp)
  8001f6:	6de2                	ld	s11,24(sp)
  8001f8:	6109                	addi	sp,sp,128
  8001fa:	8082                	ret
            padc = '0';
  8001fc:	87b2                	mv	a5,a2
            goto reswitch;
  8001fe:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  800202:	846a                	mv	s0,s10
  800204:	00140d13          	addi	s10,s0,1
  800208:	fdd6059b          	addiw	a1,a2,-35
  80020c:	0ff5f593          	zext.b	a1,a1
  800210:	fcb572e3          	bgeu	a0,a1,8001d4 <vprintfmt+0x7c>
            putch('%', putdat);
  800214:	85a6                	mv	a1,s1
  800216:	02500513          	li	a0,37
  80021a:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  80021c:	fff44783          	lbu	a5,-1(s0)
  800220:	8d22                	mv	s10,s0
  800222:	f73788e3          	beq	a5,s3,800192 <vprintfmt+0x3a>
  800226:	ffed4783          	lbu	a5,-2(s10)
  80022a:	1d7d                	addi	s10,s10,-1
  80022c:	ff379de3          	bne	a5,s3,800226 <vprintfmt+0xce>
  800230:	b78d                	j	800192 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  800232:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  800236:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  80023a:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  80023c:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  800240:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  800244:	02d86463          	bltu	a6,a3,80026c <vprintfmt+0x114>
                ch = *fmt;
  800248:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  80024c:	002c169b          	slliw	a3,s8,0x2
  800250:	0186873b          	addw	a4,a3,s8
  800254:	0017171b          	slliw	a4,a4,0x1
  800258:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  80025a:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  80025e:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  800260:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  800264:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  800268:	fed870e3          	bgeu	a6,a3,800248 <vprintfmt+0xf0>
            if (width < 0)
  80026c:	f40ddce3          	bgez	s11,8001c4 <vprintfmt+0x6c>
                width = precision, precision = -1;
  800270:	8de2                	mv	s11,s8
  800272:	5c7d                	li	s8,-1
  800274:	bf81                	j	8001c4 <vprintfmt+0x6c>
            if (width < 0)
  800276:	fffdc693          	not	a3,s11
  80027a:	96fd                	srai	a3,a3,0x3f
  80027c:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  800280:	00144603          	lbu	a2,1(s0)
  800284:	2d81                	sext.w	s11,s11
  800286:	846a                	mv	s0,s10
            goto reswitch;
  800288:	bf35                	j	8001c4 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  80028a:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  80028e:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  800292:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  800294:	846a                	mv	s0,s10
            goto process_precision;
  800296:	bfd9                	j	80026c <vprintfmt+0x114>
    if (lflag >= 2) {
  800298:	4705                	li	a4,1
            precision = va_arg(ap, int);
  80029a:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  80029e:	01174463          	blt	a4,a7,8002a6 <vprintfmt+0x14e>
    else if (lflag) {
  8002a2:	1a088e63          	beqz	a7,80045e <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  8002a6:	000a3603          	ld	a2,0(s4)
  8002aa:	46c1                	li	a3,16
  8002ac:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  8002ae:	2781                	sext.w	a5,a5
  8002b0:	876e                	mv	a4,s11
  8002b2:	85a6                	mv	a1,s1
  8002b4:	854a                	mv	a0,s2
  8002b6:	e37ff0ef          	jal	ra,8000ec <printnum>
            break;
  8002ba:	bde1                	j	800192 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  8002bc:	000a2503          	lw	a0,0(s4)
  8002c0:	85a6                	mv	a1,s1
  8002c2:	0a21                	addi	s4,s4,8
  8002c4:	9902                	jalr	s2
            break;
  8002c6:	b5f1                	j	800192 <vprintfmt+0x3a>
    if (lflag >= 2) {
  8002c8:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8002ca:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  8002ce:	01174463          	blt	a4,a7,8002d6 <vprintfmt+0x17e>
    else if (lflag) {
  8002d2:	18088163          	beqz	a7,800454 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  8002d6:	000a3603          	ld	a2,0(s4)
  8002da:	46a9                	li	a3,10
  8002dc:	8a2e                	mv	s4,a1
  8002de:	bfc1                	j	8002ae <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  8002e0:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  8002e4:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  8002e6:	846a                	mv	s0,s10
            goto reswitch;
  8002e8:	bdf1                	j	8001c4 <vprintfmt+0x6c>
            putch(ch, putdat);
  8002ea:	85a6                	mv	a1,s1
  8002ec:	02500513          	li	a0,37
  8002f0:	9902                	jalr	s2
            break;
  8002f2:	b545                	j	800192 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  8002f4:	00144603          	lbu	a2,1(s0)
            lflag ++;
  8002f8:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  8002fa:	846a                	mv	s0,s10
            goto reswitch;
  8002fc:	b5e1                	j	8001c4 <vprintfmt+0x6c>
    if (lflag >= 2) {
  8002fe:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800300:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800304:	01174463          	blt	a4,a7,80030c <vprintfmt+0x1b4>
    else if (lflag) {
  800308:	14088163          	beqz	a7,80044a <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  80030c:	000a3603          	ld	a2,0(s4)
  800310:	46a1                	li	a3,8
  800312:	8a2e                	mv	s4,a1
  800314:	bf69                	j	8002ae <vprintfmt+0x156>
            putch('0', putdat);
  800316:	03000513          	li	a0,48
  80031a:	85a6                	mv	a1,s1
  80031c:	e03e                	sd	a5,0(sp)
  80031e:	9902                	jalr	s2
            putch('x', putdat);
  800320:	85a6                	mv	a1,s1
  800322:	07800513          	li	a0,120
  800326:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800328:	0a21                	addi	s4,s4,8
            goto number;
  80032a:	6782                	ld	a5,0(sp)
  80032c:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80032e:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  800332:	bfb5                	j	8002ae <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  800334:	000a3403          	ld	s0,0(s4)
  800338:	008a0713          	addi	a4,s4,8
  80033c:	e03a                	sd	a4,0(sp)
  80033e:	14040263          	beqz	s0,800482 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  800342:	0fb05763          	blez	s11,800430 <vprintfmt+0x2d8>
  800346:	02d00693          	li	a3,45
  80034a:	0cd79163          	bne	a5,a3,80040c <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80034e:	00044783          	lbu	a5,0(s0)
  800352:	0007851b          	sext.w	a0,a5
  800356:	cf85                	beqz	a5,80038e <vprintfmt+0x236>
  800358:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  80035c:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800360:	000c4563          	bltz	s8,80036a <vprintfmt+0x212>
  800364:	3c7d                	addiw	s8,s8,-1
  800366:	036c0263          	beq	s8,s6,80038a <vprintfmt+0x232>
                    putch('?', putdat);
  80036a:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  80036c:	0e0c8e63          	beqz	s9,800468 <vprintfmt+0x310>
  800370:	3781                	addiw	a5,a5,-32
  800372:	0ef47b63          	bgeu	s0,a5,800468 <vprintfmt+0x310>
                    putch('?', putdat);
  800376:	03f00513          	li	a0,63
  80037a:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80037c:	000a4783          	lbu	a5,0(s4)
  800380:	3dfd                	addiw	s11,s11,-1
  800382:	0a05                	addi	s4,s4,1
  800384:	0007851b          	sext.w	a0,a5
  800388:	ffe1                	bnez	a5,800360 <vprintfmt+0x208>
            for (; width > 0; width --) {
  80038a:	01b05963          	blez	s11,80039c <vprintfmt+0x244>
  80038e:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  800390:	85a6                	mv	a1,s1
  800392:	02000513          	li	a0,32
  800396:	9902                	jalr	s2
            for (; width > 0; width --) {
  800398:	fe0d9be3          	bnez	s11,80038e <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  80039c:	6a02                	ld	s4,0(sp)
  80039e:	bbd5                	j	800192 <vprintfmt+0x3a>
    if (lflag >= 2) {
  8003a0:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8003a2:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  8003a6:	01174463          	blt	a4,a7,8003ae <vprintfmt+0x256>
    else if (lflag) {
  8003aa:	08088d63          	beqz	a7,800444 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  8003ae:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  8003b2:	0a044d63          	bltz	s0,80046c <vprintfmt+0x314>
            num = getint(&ap, lflag);
  8003b6:	8622                	mv	a2,s0
  8003b8:	8a66                	mv	s4,s9
  8003ba:	46a9                	li	a3,10
  8003bc:	bdcd                	j	8002ae <vprintfmt+0x156>
            err = va_arg(ap, int);
  8003be:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003c2:	4761                	li	a4,24
            err = va_arg(ap, int);
  8003c4:	0a21                	addi	s4,s4,8
            if (err < 0) {
  8003c6:	41f7d69b          	sraiw	a3,a5,0x1f
  8003ca:	8fb5                	xor	a5,a5,a3
  8003cc:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003d0:	02d74163          	blt	a4,a3,8003f2 <vprintfmt+0x29a>
  8003d4:	00369793          	slli	a5,a3,0x3
  8003d8:	97de                	add	a5,a5,s7
  8003da:	639c                	ld	a5,0(a5)
  8003dc:	cb99                	beqz	a5,8003f2 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  8003de:	86be                	mv	a3,a5
  8003e0:	00000617          	auipc	a2,0x0
  8003e4:	1d060613          	addi	a2,a2,464 # 8005b0 <main+0xba>
  8003e8:	85a6                	mv	a1,s1
  8003ea:	854a                	mv	a0,s2
  8003ec:	0ce000ef          	jal	ra,8004ba <printfmt>
  8003f0:	b34d                	j	800192 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  8003f2:	00000617          	auipc	a2,0x0
  8003f6:	1ae60613          	addi	a2,a2,430 # 8005a0 <main+0xaa>
  8003fa:	85a6                	mv	a1,s1
  8003fc:	854a                	mv	a0,s2
  8003fe:	0bc000ef          	jal	ra,8004ba <printfmt>
  800402:	bb41                	j	800192 <vprintfmt+0x3a>
                p = "(null)";
  800404:	00000417          	auipc	s0,0x0
  800408:	19440413          	addi	s0,s0,404 # 800598 <main+0xa2>
                for (width -= strnlen(p, precision); width > 0; width --) {
  80040c:	85e2                	mv	a1,s8
  80040e:	8522                	mv	a0,s0
  800410:	e43e                	sd	a5,8(sp)
  800412:	0c8000ef          	jal	ra,8004da <strnlen>
  800416:	40ad8dbb          	subw	s11,s11,a0
  80041a:	01b05b63          	blez	s11,800430 <vprintfmt+0x2d8>
                    putch(padc, putdat);
  80041e:	67a2                	ld	a5,8(sp)
  800420:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  800424:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  800426:	85a6                	mv	a1,s1
  800428:	8552                	mv	a0,s4
  80042a:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  80042c:	fe0d9ce3          	bnez	s11,800424 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800430:	00044783          	lbu	a5,0(s0)
  800434:	00140a13          	addi	s4,s0,1
  800438:	0007851b          	sext.w	a0,a5
  80043c:	d3a5                	beqz	a5,80039c <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  80043e:	05e00413          	li	s0,94
  800442:	bf39                	j	800360 <vprintfmt+0x208>
        return va_arg(*ap, int);
  800444:	000a2403          	lw	s0,0(s4)
  800448:	b7ad                	j	8003b2 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  80044a:	000a6603          	lwu	a2,0(s4)
  80044e:	46a1                	li	a3,8
  800450:	8a2e                	mv	s4,a1
  800452:	bdb1                	j	8002ae <vprintfmt+0x156>
  800454:	000a6603          	lwu	a2,0(s4)
  800458:	46a9                	li	a3,10
  80045a:	8a2e                	mv	s4,a1
  80045c:	bd89                	j	8002ae <vprintfmt+0x156>
  80045e:	000a6603          	lwu	a2,0(s4)
  800462:	46c1                	li	a3,16
  800464:	8a2e                	mv	s4,a1
  800466:	b5a1                	j	8002ae <vprintfmt+0x156>
                    putch(ch, putdat);
  800468:	9902                	jalr	s2
  80046a:	bf09                	j	80037c <vprintfmt+0x224>
                putch('-', putdat);
  80046c:	85a6                	mv	a1,s1
  80046e:	02d00513          	li	a0,45
  800472:	e03e                	sd	a5,0(sp)
  800474:	9902                	jalr	s2
                num = -(long long)num;
  800476:	6782                	ld	a5,0(sp)
  800478:	8a66                	mv	s4,s9
  80047a:	40800633          	neg	a2,s0
  80047e:	46a9                	li	a3,10
  800480:	b53d                	j	8002ae <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  800482:	03b05163          	blez	s11,8004a4 <vprintfmt+0x34c>
  800486:	02d00693          	li	a3,45
  80048a:	f6d79de3          	bne	a5,a3,800404 <vprintfmt+0x2ac>
                p = "(null)";
  80048e:	00000417          	auipc	s0,0x0
  800492:	10a40413          	addi	s0,s0,266 # 800598 <main+0xa2>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800496:	02800793          	li	a5,40
  80049a:	02800513          	li	a0,40
  80049e:	00140a13          	addi	s4,s0,1
  8004a2:	bd6d                	j	80035c <vprintfmt+0x204>
  8004a4:	00000a17          	auipc	s4,0x0
  8004a8:	0f5a0a13          	addi	s4,s4,245 # 800599 <main+0xa3>
  8004ac:	02800513          	li	a0,40
  8004b0:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  8004b4:	05e00413          	li	s0,94
  8004b8:	b565                	j	800360 <vprintfmt+0x208>

00000000008004ba <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004ba:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  8004bc:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004c0:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004c2:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004c4:	ec06                	sd	ra,24(sp)
  8004c6:	f83a                	sd	a4,48(sp)
  8004c8:	fc3e                	sd	a5,56(sp)
  8004ca:	e0c2                	sd	a6,64(sp)
  8004cc:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  8004ce:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004d0:	c89ff0ef          	jal	ra,800158 <vprintfmt>
}
  8004d4:	60e2                	ld	ra,24(sp)
  8004d6:	6161                	addi	sp,sp,80
  8004d8:	8082                	ret

00000000008004da <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  8004da:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  8004dc:	e589                	bnez	a1,8004e6 <strnlen+0xc>
  8004de:	a811                	j	8004f2 <strnlen+0x18>
        cnt ++;
  8004e0:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  8004e2:	00f58863          	beq	a1,a5,8004f2 <strnlen+0x18>
  8004e6:	00f50733          	add	a4,a0,a5
  8004ea:	00074703          	lbu	a4,0(a4)
  8004ee:	fb6d                	bnez	a4,8004e0 <strnlen+0x6>
  8004f0:	85be                	mv	a1,a5
    }
    return cnt;
}
  8004f2:	852e                	mv	a0,a1
  8004f4:	8082                	ret

00000000008004f6 <main>:
#include <ulib.h>
#include <stdio.h>

int
main(void) {
  8004f6:	1101                	addi	sp,sp,-32
  8004f8:	ec06                	sd	ra,24(sp)
  8004fa:	e822                	sd	s0,16(sp)
  8004fc:	e426                	sd	s1,8(sp)
  8004fe:	e04a                	sd	s2,0(sp)
    int i;
    cprintf("Hello, I am process %d.\n", getpid());
  800500:	bdfff0ef          	jal	ra,8000de <getpid>
  800504:	85aa                	mv	a1,a0
  800506:	00000517          	auipc	a0,0x0
  80050a:	39250513          	addi	a0,a0,914 # 800898 <error_string+0xc8>
  80050e:	b33ff0ef          	jal	ra,800040 <cprintf>
    for (i = 0; i < 5; i ++) {
  800512:	4401                	li	s0,0
        yield();
        cprintf("Back in process %d, iteration %d.\n", getpid(), i);
  800514:	00000917          	auipc	s2,0x0
  800518:	3a490913          	addi	s2,s2,932 # 8008b8 <error_string+0xe8>
    for (i = 0; i < 5; i ++) {
  80051c:	4495                	li	s1,5
        yield();
  80051e:	bbfff0ef          	jal	ra,8000dc <yield>
        cprintf("Back in process %d, iteration %d.\n", getpid(), i);
  800522:	bbdff0ef          	jal	ra,8000de <getpid>
  800526:	85aa                	mv	a1,a0
  800528:	8622                	mv	a2,s0
  80052a:	854a                	mv	a0,s2
    for (i = 0; i < 5; i ++) {
  80052c:	2405                	addiw	s0,s0,1
        cprintf("Back in process %d, iteration %d.\n", getpid(), i);
  80052e:	b13ff0ef          	jal	ra,800040 <cprintf>
    for (i = 0; i < 5; i ++) {
  800532:	fe9416e3          	bne	s0,s1,80051e <main+0x28>
    }
    cprintf("All done in process %d.\n", getpid());
  800536:	ba9ff0ef          	jal	ra,8000de <getpid>
  80053a:	85aa                	mv	a1,a0
  80053c:	00000517          	auipc	a0,0x0
  800540:	3a450513          	addi	a0,a0,932 # 8008e0 <error_string+0x110>
  800544:	afdff0ef          	jal	ra,800040 <cprintf>
    cprintf("yield pass.\n");
  800548:	00000517          	auipc	a0,0x0
  80054c:	3b850513          	addi	a0,a0,952 # 800900 <error_string+0x130>
  800550:	af1ff0ef          	jal	ra,800040 <cprintf>
    return 0;
}
  800554:	60e2                	ld	ra,24(sp)
  800556:	6442                	ld	s0,16(sp)
  800558:	64a2                	ld	s1,8(sp)
  80055a:	6902                	ld	s2,0(sp)
  80055c:	4501                	li	a0,0
  80055e:	6105                	addi	sp,sp,32
  800560:	8082                	ret
