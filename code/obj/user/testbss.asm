
obj/__user_testbss.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	0f6000ef          	jal	ra,800116 <umain>
1:  j 1b
  800024:	a001                	j	800024 <_start+0x4>

0000000000800026 <__panic>:
#include <stdio.h>
#include <ulib.h>
#include <error.h>

void
__panic(const char *file, int line, const char *fmt, ...) {
  800026:	715d                	addi	sp,sp,-80
  800028:	8e2e                	mv	t3,a1
  80002a:	e822                	sd	s0,16(sp)
    // print the 'message'
    va_list ap;
    va_start(ap, fmt);
    cprintf("user panic at %s:%d:\n    ", file, line);
  80002c:	85aa                	mv	a1,a0
__panic(const char *file, int line, const char *fmt, ...) {
  80002e:	8432                	mv	s0,a2
  800030:	fc3e                	sd	a5,56(sp)
    cprintf("user panic at %s:%d:\n    ", file, line);
  800032:	8672                	mv	a2,t3
    va_start(ap, fmt);
  800034:	103c                	addi	a5,sp,40
    cprintf("user panic at %s:%d:\n    ", file, line);
  800036:	00000517          	auipc	a0,0x0
  80003a:	5aa50513          	addi	a0,a0,1450 # 8005e0 <main+0xb4>
__panic(const char *file, int line, const char *fmt, ...) {
  80003e:	ec06                	sd	ra,24(sp)
  800040:	f436                	sd	a3,40(sp)
  800042:	f83a                	sd	a4,48(sp)
  800044:	e0c2                	sd	a6,64(sp)
  800046:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  800048:	e43e                	sd	a5,8(sp)
    cprintf("user panic at %s:%d:\n    ", file, line);
  80004a:	058000ef          	jal	ra,8000a2 <cprintf>
    vcprintf(fmt, ap);
  80004e:	65a2                	ld	a1,8(sp)
  800050:	8522                	mv	a0,s0
  800052:	030000ef          	jal	ra,800082 <vcprintf>
    cprintf("\n");
  800056:	00000517          	auipc	a0,0x0
  80005a:	5aa50513          	addi	a0,a0,1450 # 800600 <main+0xd4>
  80005e:	044000ef          	jal	ra,8000a2 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  800062:	5559                	li	a0,-10
  800064:	09c000ef          	jal	ra,800100 <exit>

0000000000800068 <cputch>:
/* *
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt) {
  800068:	1141                	addi	sp,sp,-16
  80006a:	e022                	sd	s0,0(sp)
  80006c:	e406                	sd	ra,8(sp)
  80006e:	842e                	mv	s0,a1
    sys_putc(c);
  800070:	07c000ef          	jal	ra,8000ec <sys_putc>
    (*cnt) ++;
  800074:	401c                	lw	a5,0(s0)
}
  800076:	60a2                	ld	ra,8(sp)
    (*cnt) ++;
  800078:	2785                	addiw	a5,a5,1
  80007a:	c01c                	sw	a5,0(s0)
}
  80007c:	6402                	ld	s0,0(sp)
  80007e:	0141                	addi	sp,sp,16
  800080:	8082                	ret

0000000000800082 <vcprintf>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want cprintf() instead.
 * */
int
vcprintf(const char *fmt, va_list ap) {
  800082:	1101                	addi	sp,sp,-32
  800084:	862a                	mv	a2,a0
  800086:	86ae                	mv	a3,a1
    int cnt = 0;
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  800088:	00000517          	auipc	a0,0x0
  80008c:	fe050513          	addi	a0,a0,-32 # 800068 <cputch>
  800090:	006c                	addi	a1,sp,12
vcprintf(const char *fmt, va_list ap) {
  800092:	ec06                	sd	ra,24(sp)
    int cnt = 0;
  800094:	c602                	sw	zero,12(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  800096:	0f8000ef          	jal	ra,80018e <vprintfmt>
    return cnt;
}
  80009a:	60e2                	ld	ra,24(sp)
  80009c:	4532                	lw	a0,12(sp)
  80009e:	6105                	addi	sp,sp,32
  8000a0:	8082                	ret

00000000008000a2 <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int
cprintf(const char *fmt, ...) {
  8000a2:	711d                	addi	sp,sp,-96
    va_list ap;

    va_start(ap, fmt);
  8000a4:	02810313          	addi	t1,sp,40
cprintf(const char *fmt, ...) {
  8000a8:	8e2a                	mv	t3,a0
  8000aa:	f42e                	sd	a1,40(sp)
  8000ac:	f832                	sd	a2,48(sp)
  8000ae:	fc36                	sd	a3,56(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  8000b0:	00000517          	auipc	a0,0x0
  8000b4:	fb850513          	addi	a0,a0,-72 # 800068 <cputch>
  8000b8:	004c                	addi	a1,sp,4
  8000ba:	869a                	mv	a3,t1
  8000bc:	8672                	mv	a2,t3
cprintf(const char *fmt, ...) {
  8000be:	ec06                	sd	ra,24(sp)
  8000c0:	e0ba                	sd	a4,64(sp)
  8000c2:	e4be                	sd	a5,72(sp)
  8000c4:	e8c2                	sd	a6,80(sp)
  8000c6:	ecc6                	sd	a7,88(sp)
    va_start(ap, fmt);
  8000c8:	e41a                	sd	t1,8(sp)
    int cnt = 0;
  8000ca:	c202                	sw	zero,4(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  8000cc:	0c2000ef          	jal	ra,80018e <vprintfmt>
    int cnt = vcprintf(fmt, ap);
    va_end(ap);

    return cnt;
}
  8000d0:	60e2                	ld	ra,24(sp)
  8000d2:	4512                	lw	a0,4(sp)
  8000d4:	6125                	addi	sp,sp,96
  8000d6:	8082                	ret

00000000008000d8 <sys_exit>:
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
    return (int)a0;
}

int
sys_exit(int64_t error_code) {
  8000d8:	85aa                	mv	a1,a0
    register uintptr_t a2 asm("a2") = arg2;
  8000da:	4601                	li	a2,0
    register uintptr_t a0 asm("a0") = num;
  8000dc:	4505                	li	a0,1
    register uintptr_t a3 asm("a3") = arg3;
  8000de:	4681                	li	a3,0
    register uintptr_t a4 asm("a4") = arg4;
  8000e0:	4701                	li	a4,0
    register uintptr_t a5 asm("a5") = arg5;
  8000e2:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
  8000e4:	00000073          	ecall
    return syscall(SYS_exit, (uintptr_t)error_code, 0, 0, 0, 0);
}
  8000e8:	2501                	sext.w	a0,a0
  8000ea:	8082                	ret

00000000008000ec <sys_putc>:
sys_getpid(void) {
    return syscall(SYS_getpid, 0, 0, 0, 0, 0);
}

int
sys_putc(int64_t c) {
  8000ec:	85aa                	mv	a1,a0
    register uintptr_t a2 asm("a2") = arg2;
  8000ee:	4601                	li	a2,0
    register uintptr_t a0 asm("a0") = num;
  8000f0:	4579                	li	a0,30
    register uintptr_t a3 asm("a3") = arg3;
  8000f2:	4681                	li	a3,0
    register uintptr_t a4 asm("a4") = arg4;
  8000f4:	4701                	li	a4,0
    register uintptr_t a5 asm("a5") = arg5;
  8000f6:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
  8000f8:	00000073          	ecall
    return syscall(SYS_putc, (uintptr_t)c, 0, 0, 0, 0);
}
  8000fc:	2501                	sext.w	a0,a0
  8000fe:	8082                	ret

0000000000800100 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  800100:	1141                	addi	sp,sp,-16
  800102:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  800104:	fd5ff0ef          	jal	ra,8000d8 <sys_exit>
    cprintf("BUG: exit failed.\n");
  800108:	00000517          	auipc	a0,0x0
  80010c:	50050513          	addi	a0,a0,1280 # 800608 <main+0xdc>
  800110:	f93ff0ef          	jal	ra,8000a2 <cprintf>
    while (1);
  800114:	a001                	j	800114 <exit+0x14>

0000000000800116 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  800116:	1141                	addi	sp,sp,-16
  800118:	e406                	sd	ra,8(sp)
    int ret = main();
  80011a:	412000ef          	jal	ra,80052c <main>
    exit(ret);
  80011e:	fe3ff0ef          	jal	ra,800100 <exit>

0000000000800122 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  800122:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800126:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  800128:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80012c:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  80012e:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  800132:	f022                	sd	s0,32(sp)
  800134:	ec26                	sd	s1,24(sp)
  800136:	e84a                	sd	s2,16(sp)
  800138:	f406                	sd	ra,40(sp)
  80013a:	e44e                	sd	s3,8(sp)
  80013c:	84aa                	mv	s1,a0
  80013e:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  800140:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  800144:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800146:	03067e63          	bgeu	a2,a6,800182 <printnum+0x60>
  80014a:	89be                	mv	s3,a5
        while (-- width > 0)
  80014c:	00805763          	blez	s0,80015a <printnum+0x38>
  800150:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  800152:	85ca                	mv	a1,s2
  800154:	854e                	mv	a0,s3
  800156:	9482                	jalr	s1
        while (-- width > 0)
  800158:	fc65                	bnez	s0,800150 <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  80015a:	1a02                	slli	s4,s4,0x20
  80015c:	00000797          	auipc	a5,0x0
  800160:	4c478793          	addi	a5,a5,1220 # 800620 <main+0xf4>
  800164:	020a5a13          	srli	s4,s4,0x20
  800168:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  80016a:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  80016c:	000a4503          	lbu	a0,0(s4)
}
  800170:	70a2                	ld	ra,40(sp)
  800172:	69a2                	ld	s3,8(sp)
  800174:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  800176:	85ca                	mv	a1,s2
  800178:	87a6                	mv	a5,s1
}
  80017a:	6942                	ld	s2,16(sp)
  80017c:	64e2                	ld	s1,24(sp)
  80017e:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  800180:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  800182:	03065633          	divu	a2,a2,a6
  800186:	8722                	mv	a4,s0
  800188:	f9bff0ef          	jal	ra,800122 <printnum>
  80018c:	b7f9                	j	80015a <printnum+0x38>

000000000080018e <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  80018e:	7119                	addi	sp,sp,-128
  800190:	f4a6                	sd	s1,104(sp)
  800192:	f0ca                	sd	s2,96(sp)
  800194:	ecce                	sd	s3,88(sp)
  800196:	e8d2                	sd	s4,80(sp)
  800198:	e4d6                	sd	s5,72(sp)
  80019a:	e0da                	sd	s6,64(sp)
  80019c:	fc5e                	sd	s7,56(sp)
  80019e:	f06a                	sd	s10,32(sp)
  8001a0:	fc86                	sd	ra,120(sp)
  8001a2:	f8a2                	sd	s0,112(sp)
  8001a4:	f862                	sd	s8,48(sp)
  8001a6:	f466                	sd	s9,40(sp)
  8001a8:	ec6e                	sd	s11,24(sp)
  8001aa:	892a                	mv	s2,a0
  8001ac:	84ae                	mv	s1,a1
  8001ae:	8d32                	mv	s10,a2
  8001b0:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001b2:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
  8001b6:	5b7d                	li	s6,-1
  8001b8:	00000a97          	auipc	s5,0x0
  8001bc:	49ca8a93          	addi	s5,s5,1180 # 800654 <main+0x128>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8001c0:	00000b97          	auipc	s7,0x0
  8001c4:	6b0b8b93          	addi	s7,s7,1712 # 800870 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001c8:	000d4503          	lbu	a0,0(s10)
  8001cc:	001d0413          	addi	s0,s10,1
  8001d0:	01350a63          	beq	a0,s3,8001e4 <vprintfmt+0x56>
            if (ch == '\0') {
  8001d4:	c121                	beqz	a0,800214 <vprintfmt+0x86>
            putch(ch, putdat);
  8001d6:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001d8:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  8001da:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001dc:	fff44503          	lbu	a0,-1(s0)
  8001e0:	ff351ae3          	bne	a0,s3,8001d4 <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  8001e4:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  8001e8:	02000793          	li	a5,32
        lflag = altflag = 0;
  8001ec:	4c81                	li	s9,0
  8001ee:	4881                	li	a7,0
        width = precision = -1;
  8001f0:	5c7d                	li	s8,-1
  8001f2:	5dfd                	li	s11,-1
  8001f4:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  8001f8:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  8001fa:	fdd6059b          	addiw	a1,a2,-35
  8001fe:	0ff5f593          	zext.b	a1,a1
  800202:	00140d13          	addi	s10,s0,1
  800206:	04b56263          	bltu	a0,a1,80024a <vprintfmt+0xbc>
  80020a:	058a                	slli	a1,a1,0x2
  80020c:	95d6                	add	a1,a1,s5
  80020e:	4194                	lw	a3,0(a1)
  800210:	96d6                	add	a3,a3,s5
  800212:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  800214:	70e6                	ld	ra,120(sp)
  800216:	7446                	ld	s0,112(sp)
  800218:	74a6                	ld	s1,104(sp)
  80021a:	7906                	ld	s2,96(sp)
  80021c:	69e6                	ld	s3,88(sp)
  80021e:	6a46                	ld	s4,80(sp)
  800220:	6aa6                	ld	s5,72(sp)
  800222:	6b06                	ld	s6,64(sp)
  800224:	7be2                	ld	s7,56(sp)
  800226:	7c42                	ld	s8,48(sp)
  800228:	7ca2                	ld	s9,40(sp)
  80022a:	7d02                	ld	s10,32(sp)
  80022c:	6de2                	ld	s11,24(sp)
  80022e:	6109                	addi	sp,sp,128
  800230:	8082                	ret
            padc = '0';
  800232:	87b2                	mv	a5,a2
            goto reswitch;
  800234:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  800238:	846a                	mv	s0,s10
  80023a:	00140d13          	addi	s10,s0,1
  80023e:	fdd6059b          	addiw	a1,a2,-35
  800242:	0ff5f593          	zext.b	a1,a1
  800246:	fcb572e3          	bgeu	a0,a1,80020a <vprintfmt+0x7c>
            putch('%', putdat);
  80024a:	85a6                	mv	a1,s1
  80024c:	02500513          	li	a0,37
  800250:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  800252:	fff44783          	lbu	a5,-1(s0)
  800256:	8d22                	mv	s10,s0
  800258:	f73788e3          	beq	a5,s3,8001c8 <vprintfmt+0x3a>
  80025c:	ffed4783          	lbu	a5,-2(s10)
  800260:	1d7d                	addi	s10,s10,-1
  800262:	ff379de3          	bne	a5,s3,80025c <vprintfmt+0xce>
  800266:	b78d                	j	8001c8 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  800268:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  80026c:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  800270:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  800272:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  800276:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  80027a:	02d86463          	bltu	a6,a3,8002a2 <vprintfmt+0x114>
                ch = *fmt;
  80027e:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  800282:	002c169b          	slliw	a3,s8,0x2
  800286:	0186873b          	addw	a4,a3,s8
  80028a:	0017171b          	slliw	a4,a4,0x1
  80028e:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  800290:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  800294:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  800296:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  80029a:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  80029e:	fed870e3          	bgeu	a6,a3,80027e <vprintfmt+0xf0>
            if (width < 0)
  8002a2:	f40ddce3          	bgez	s11,8001fa <vprintfmt+0x6c>
                width = precision, precision = -1;
  8002a6:	8de2                	mv	s11,s8
  8002a8:	5c7d                	li	s8,-1
  8002aa:	bf81                	j	8001fa <vprintfmt+0x6c>
            if (width < 0)
  8002ac:	fffdc693          	not	a3,s11
  8002b0:	96fd                	srai	a3,a3,0x3f
  8002b2:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  8002b6:	00144603          	lbu	a2,1(s0)
  8002ba:	2d81                	sext.w	s11,s11
  8002bc:	846a                	mv	s0,s10
            goto reswitch;
  8002be:	bf35                	j	8001fa <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  8002c0:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  8002c4:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  8002c8:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  8002ca:	846a                	mv	s0,s10
            goto process_precision;
  8002cc:	bfd9                	j	8002a2 <vprintfmt+0x114>
    if (lflag >= 2) {
  8002ce:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8002d0:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  8002d4:	01174463          	blt	a4,a7,8002dc <vprintfmt+0x14e>
    else if (lflag) {
  8002d8:	1a088e63          	beqz	a7,800494 <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  8002dc:	000a3603          	ld	a2,0(s4)
  8002e0:	46c1                	li	a3,16
  8002e2:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  8002e4:	2781                	sext.w	a5,a5
  8002e6:	876e                	mv	a4,s11
  8002e8:	85a6                	mv	a1,s1
  8002ea:	854a                	mv	a0,s2
  8002ec:	e37ff0ef          	jal	ra,800122 <printnum>
            break;
  8002f0:	bde1                	j	8001c8 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  8002f2:	000a2503          	lw	a0,0(s4)
  8002f6:	85a6                	mv	a1,s1
  8002f8:	0a21                	addi	s4,s4,8
  8002fa:	9902                	jalr	s2
            break;
  8002fc:	b5f1                	j	8001c8 <vprintfmt+0x3a>
    if (lflag >= 2) {
  8002fe:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800300:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800304:	01174463          	blt	a4,a7,80030c <vprintfmt+0x17e>
    else if (lflag) {
  800308:	18088163          	beqz	a7,80048a <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  80030c:	000a3603          	ld	a2,0(s4)
  800310:	46a9                	li	a3,10
  800312:	8a2e                	mv	s4,a1
  800314:	bfc1                	j	8002e4 <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  800316:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  80031a:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  80031c:	846a                	mv	s0,s10
            goto reswitch;
  80031e:	bdf1                	j	8001fa <vprintfmt+0x6c>
            putch(ch, putdat);
  800320:	85a6                	mv	a1,s1
  800322:	02500513          	li	a0,37
  800326:	9902                	jalr	s2
            break;
  800328:	b545                	j	8001c8 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  80032a:	00144603          	lbu	a2,1(s0)
            lflag ++;
  80032e:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  800330:	846a                	mv	s0,s10
            goto reswitch;
  800332:	b5e1                	j	8001fa <vprintfmt+0x6c>
    if (lflag >= 2) {
  800334:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800336:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  80033a:	01174463          	blt	a4,a7,800342 <vprintfmt+0x1b4>
    else if (lflag) {
  80033e:	14088163          	beqz	a7,800480 <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  800342:	000a3603          	ld	a2,0(s4)
  800346:	46a1                	li	a3,8
  800348:	8a2e                	mv	s4,a1
  80034a:	bf69                	j	8002e4 <vprintfmt+0x156>
            putch('0', putdat);
  80034c:	03000513          	li	a0,48
  800350:	85a6                	mv	a1,s1
  800352:	e03e                	sd	a5,0(sp)
  800354:	9902                	jalr	s2
            putch('x', putdat);
  800356:	85a6                	mv	a1,s1
  800358:	07800513          	li	a0,120
  80035c:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80035e:	0a21                	addi	s4,s4,8
            goto number;
  800360:	6782                	ld	a5,0(sp)
  800362:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800364:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  800368:	bfb5                	j	8002e4 <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  80036a:	000a3403          	ld	s0,0(s4)
  80036e:	008a0713          	addi	a4,s4,8
  800372:	e03a                	sd	a4,0(sp)
  800374:	14040263          	beqz	s0,8004b8 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  800378:	0fb05763          	blez	s11,800466 <vprintfmt+0x2d8>
  80037c:	02d00693          	li	a3,45
  800380:	0cd79163          	bne	a5,a3,800442 <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800384:	00044783          	lbu	a5,0(s0)
  800388:	0007851b          	sext.w	a0,a5
  80038c:	cf85                	beqz	a5,8003c4 <vprintfmt+0x236>
  80038e:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  800392:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800396:	000c4563          	bltz	s8,8003a0 <vprintfmt+0x212>
  80039a:	3c7d                	addiw	s8,s8,-1
  80039c:	036c0263          	beq	s8,s6,8003c0 <vprintfmt+0x232>
                    putch('?', putdat);
  8003a0:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  8003a2:	0e0c8e63          	beqz	s9,80049e <vprintfmt+0x310>
  8003a6:	3781                	addiw	a5,a5,-32
  8003a8:	0ef47b63          	bgeu	s0,a5,80049e <vprintfmt+0x310>
                    putch('?', putdat);
  8003ac:	03f00513          	li	a0,63
  8003b0:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003b2:	000a4783          	lbu	a5,0(s4)
  8003b6:	3dfd                	addiw	s11,s11,-1
  8003b8:	0a05                	addi	s4,s4,1
  8003ba:	0007851b          	sext.w	a0,a5
  8003be:	ffe1                	bnez	a5,800396 <vprintfmt+0x208>
            for (; width > 0; width --) {
  8003c0:	01b05963          	blez	s11,8003d2 <vprintfmt+0x244>
  8003c4:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  8003c6:	85a6                	mv	a1,s1
  8003c8:	02000513          	li	a0,32
  8003cc:	9902                	jalr	s2
            for (; width > 0; width --) {
  8003ce:	fe0d9be3          	bnez	s11,8003c4 <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003d2:	6a02                	ld	s4,0(sp)
  8003d4:	bbd5                	j	8001c8 <vprintfmt+0x3a>
    if (lflag >= 2) {
  8003d6:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8003d8:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  8003dc:	01174463          	blt	a4,a7,8003e4 <vprintfmt+0x256>
    else if (lflag) {
  8003e0:	08088d63          	beqz	a7,80047a <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  8003e4:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  8003e8:	0a044d63          	bltz	s0,8004a2 <vprintfmt+0x314>
            num = getint(&ap, lflag);
  8003ec:	8622                	mv	a2,s0
  8003ee:	8a66                	mv	s4,s9
  8003f0:	46a9                	li	a3,10
  8003f2:	bdcd                	j	8002e4 <vprintfmt+0x156>
            err = va_arg(ap, int);
  8003f4:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003f8:	4761                	li	a4,24
            err = va_arg(ap, int);
  8003fa:	0a21                	addi	s4,s4,8
            if (err < 0) {
  8003fc:	41f7d69b          	sraiw	a3,a5,0x1f
  800400:	8fb5                	xor	a5,a5,a3
  800402:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800406:	02d74163          	blt	a4,a3,800428 <vprintfmt+0x29a>
  80040a:	00369793          	slli	a5,a3,0x3
  80040e:	97de                	add	a5,a5,s7
  800410:	639c                	ld	a5,0(a5)
  800412:	cb99                	beqz	a5,800428 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  800414:	86be                	mv	a3,a5
  800416:	00000617          	auipc	a2,0x0
  80041a:	23a60613          	addi	a2,a2,570 # 800650 <main+0x124>
  80041e:	85a6                	mv	a1,s1
  800420:	854a                	mv	a0,s2
  800422:	0ce000ef          	jal	ra,8004f0 <printfmt>
  800426:	b34d                	j	8001c8 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  800428:	00000617          	auipc	a2,0x0
  80042c:	21860613          	addi	a2,a2,536 # 800640 <main+0x114>
  800430:	85a6                	mv	a1,s1
  800432:	854a                	mv	a0,s2
  800434:	0bc000ef          	jal	ra,8004f0 <printfmt>
  800438:	bb41                	j	8001c8 <vprintfmt+0x3a>
                p = "(null)";
  80043a:	00000417          	auipc	s0,0x0
  80043e:	1fe40413          	addi	s0,s0,510 # 800638 <main+0x10c>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800442:	85e2                	mv	a1,s8
  800444:	8522                	mv	a0,s0
  800446:	e43e                	sd	a5,8(sp)
  800448:	0c8000ef          	jal	ra,800510 <strnlen>
  80044c:	40ad8dbb          	subw	s11,s11,a0
  800450:	01b05b63          	blez	s11,800466 <vprintfmt+0x2d8>
                    putch(padc, putdat);
  800454:	67a2                	ld	a5,8(sp)
  800456:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  80045a:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  80045c:	85a6                	mv	a1,s1
  80045e:	8552                	mv	a0,s4
  800460:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  800462:	fe0d9ce3          	bnez	s11,80045a <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800466:	00044783          	lbu	a5,0(s0)
  80046a:	00140a13          	addi	s4,s0,1
  80046e:	0007851b          	sext.w	a0,a5
  800472:	d3a5                	beqz	a5,8003d2 <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  800474:	05e00413          	li	s0,94
  800478:	bf39                	j	800396 <vprintfmt+0x208>
        return va_arg(*ap, int);
  80047a:	000a2403          	lw	s0,0(s4)
  80047e:	b7ad                	j	8003e8 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  800480:	000a6603          	lwu	a2,0(s4)
  800484:	46a1                	li	a3,8
  800486:	8a2e                	mv	s4,a1
  800488:	bdb1                	j	8002e4 <vprintfmt+0x156>
  80048a:	000a6603          	lwu	a2,0(s4)
  80048e:	46a9                	li	a3,10
  800490:	8a2e                	mv	s4,a1
  800492:	bd89                	j	8002e4 <vprintfmt+0x156>
  800494:	000a6603          	lwu	a2,0(s4)
  800498:	46c1                	li	a3,16
  80049a:	8a2e                	mv	s4,a1
  80049c:	b5a1                	j	8002e4 <vprintfmt+0x156>
                    putch(ch, putdat);
  80049e:	9902                	jalr	s2
  8004a0:	bf09                	j	8003b2 <vprintfmt+0x224>
                putch('-', putdat);
  8004a2:	85a6                	mv	a1,s1
  8004a4:	02d00513          	li	a0,45
  8004a8:	e03e                	sd	a5,0(sp)
  8004aa:	9902                	jalr	s2
                num = -(long long)num;
  8004ac:	6782                	ld	a5,0(sp)
  8004ae:	8a66                	mv	s4,s9
  8004b0:	40800633          	neg	a2,s0
  8004b4:	46a9                	li	a3,10
  8004b6:	b53d                	j	8002e4 <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  8004b8:	03b05163          	blez	s11,8004da <vprintfmt+0x34c>
  8004bc:	02d00693          	li	a3,45
  8004c0:	f6d79de3          	bne	a5,a3,80043a <vprintfmt+0x2ac>
                p = "(null)";
  8004c4:	00000417          	auipc	s0,0x0
  8004c8:	17440413          	addi	s0,s0,372 # 800638 <main+0x10c>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004cc:	02800793          	li	a5,40
  8004d0:	02800513          	li	a0,40
  8004d4:	00140a13          	addi	s4,s0,1
  8004d8:	bd6d                	j	800392 <vprintfmt+0x204>
  8004da:	00000a17          	auipc	s4,0x0
  8004de:	15fa0a13          	addi	s4,s4,351 # 800639 <main+0x10d>
  8004e2:	02800513          	li	a0,40
  8004e6:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  8004ea:	05e00413          	li	s0,94
  8004ee:	b565                	j	800396 <vprintfmt+0x208>

00000000008004f0 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004f0:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  8004f2:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004f6:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004f8:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004fa:	ec06                	sd	ra,24(sp)
  8004fc:	f83a                	sd	a4,48(sp)
  8004fe:	fc3e                	sd	a5,56(sp)
  800500:	e0c2                	sd	a6,64(sp)
  800502:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  800504:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800506:	c89ff0ef          	jal	ra,80018e <vprintfmt>
}
  80050a:	60e2                	ld	ra,24(sp)
  80050c:	6161                	addi	sp,sp,80
  80050e:	8082                	ret

0000000000800510 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  800510:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  800512:	e589                	bnez	a1,80051c <strnlen+0xc>
  800514:	a811                	j	800528 <strnlen+0x18>
        cnt ++;
  800516:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800518:	00f58863          	beq	a1,a5,800528 <strnlen+0x18>
  80051c:	00f50733          	add	a4,a0,a5
  800520:	00074703          	lbu	a4,0(a4)
  800524:	fb6d                	bnez	a4,800516 <strnlen+0x6>
  800526:	85be                	mv	a1,a5
    }
    return cnt;
}
  800528:	852e                	mv	a0,a1
  80052a:	8082                	ret

000000000080052c <main>:
#define ARRAYSIZE (1024*1024)

uint32_t bigarray[ARRAYSIZE];

int
main(void) {
  80052c:	1141                	addi	sp,sp,-16
    cprintf("Making sure bss works right...\n");
  80052e:	00000517          	auipc	a0,0x0
  800532:	40a50513          	addi	a0,a0,1034 # 800938 <error_string+0xc8>
main(void) {
  800536:	e406                	sd	ra,8(sp)
    cprintf("Making sure bss works right...\n");
  800538:	b6bff0ef          	jal	ra,8000a2 <cprintf>
    int i;
    for (i = 0; i < ARRAYSIZE; i ++) {
  80053c:	00001597          	auipc	a1,0x1
  800540:	ac458593          	addi	a1,a1,-1340 # 801000 <bigarray>
    cprintf("Making sure bss works right...\n");
  800544:	87ae                	mv	a5,a1
    for (i = 0; i < ARRAYSIZE; i ++) {
  800546:	4681                	li	a3,0
  800548:	00100637          	lui	a2,0x100
  80054c:	a029                	j	800556 <main+0x2a>
  80054e:	2685                	addiw	a3,a3,1
  800550:	0791                	addi	a5,a5,4
  800552:	00c68f63          	beq	a3,a2,800570 <main+0x44>
        if (bigarray[i] != 0) {
  800556:	4398                	lw	a4,0(a5)
  800558:	db7d                	beqz	a4,80054e <main+0x22>
            panic("bigarray[%d] isn't cleared!\n", i);
  80055a:	00000617          	auipc	a2,0x0
  80055e:	3fe60613          	addi	a2,a2,1022 # 800958 <error_string+0xe8>
  800562:	45b9                	li	a1,14
  800564:	00000517          	auipc	a0,0x0
  800568:	41450513          	addi	a0,a0,1044 # 800978 <error_string+0x108>
  80056c:	abbff0ef          	jal	ra,800026 <__panic>
  800570:	00001717          	auipc	a4,0x1
  800574:	a9070713          	addi	a4,a4,-1392 # 801000 <bigarray>
        }
    }
    for (i = 0; i < ARRAYSIZE; i ++) {
  800578:	4781                	li	a5,0
  80057a:	001006b7          	lui	a3,0x100
        bigarray[i] = i;
  80057e:	c31c                	sw	a5,0(a4)
    for (i = 0; i < ARRAYSIZE; i ++) {
  800580:	2785                	addiw	a5,a5,1
  800582:	0711                	addi	a4,a4,4
  800584:	fed79de3          	bne	a5,a3,80057e <main+0x52>
    }
    for (i = 0; i < ARRAYSIZE; i ++) {
  800588:	4681                	li	a3,0
  80058a:	00100737          	lui	a4,0x100
  80058e:	a029                	j	800598 <main+0x6c>
  800590:	2685                	addiw	a3,a3,1
  800592:	0591                	addi	a1,a1,4
  800594:	02e68063          	beq	a3,a4,8005b4 <main+0x88>
        if (bigarray[i] != i) {
  800598:	419c                	lw	a5,0(a1)
  80059a:	fed78be3          	beq	a5,a3,800590 <main+0x64>
            panic("bigarray[%d] didn't hold its value!\n", i);
  80059e:	00000617          	auipc	a2,0x0
  8005a2:	3ea60613          	addi	a2,a2,1002 # 800988 <error_string+0x118>
  8005a6:	45d9                	li	a1,22
  8005a8:	00000517          	auipc	a0,0x0
  8005ac:	3d050513          	addi	a0,a0,976 # 800978 <error_string+0x108>
  8005b0:	a77ff0ef          	jal	ra,800026 <__panic>
        }
    }

    cprintf("Yes, good.  Now doing a wild write off the end...\n");
  8005b4:	00000517          	auipc	a0,0x0
  8005b8:	3fc50513          	addi	a0,a0,1020 # 8009b0 <error_string+0x140>
  8005bc:	ae7ff0ef          	jal	ra,8000a2 <cprintf>
    cprintf("testbss may pass.\n");
  8005c0:	00000517          	auipc	a0,0x0
  8005c4:	42850513          	addi	a0,a0,1064 # 8009e8 <error_string+0x178>
  8005c8:	adbff0ef          	jal	ra,8000a2 <cprintf>

    bigarray[ARRAYSIZE + 1024] = 0;
    // asm volatile ("int $0x14");
    exit(0);
  8005cc:	4501                	li	a0,0
    bigarray[ARRAYSIZE + 1024] = 0;
  8005ce:	00402797          	auipc	a5,0x402
  8005d2:	a207a923          	sw	zero,-1486(a5) # c02000 <bigarray+0x401000>
    exit(0);
  8005d6:	b2bff0ef          	jal	ra,800100 <exit>
