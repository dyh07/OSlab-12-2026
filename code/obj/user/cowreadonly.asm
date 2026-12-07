
obj/__user_cowreadonly.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	124000ef          	jal	ra,800144 <umain>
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
  800036:	00001517          	auipc	a0,0x1
  80003a:	fca50513          	addi	a0,a0,-54 # 801000 <main+0xaa6>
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
  800056:	00001517          	auipc	a0,0x1
  80005a:	fca50513          	addi	a0,a0,-54 # 801020 <main+0xac6>
  80005e:	044000ef          	jal	ra,8000a2 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  800062:	5559                	li	a0,-10
  800064:	0c6000ef          	jal	ra,80012a <exit>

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
  800070:	0a6000ef          	jal	ra,800116 <sys_putc>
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
  800096:	126000ef          	jal	ra,8001bc <vprintfmt>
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
  8000cc:	0f0000ef          	jal	ra,8001bc <vprintfmt>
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

00000000008000ec <sys_fork>:
    register uintptr_t a0 asm("a0") = num;
  8000ec:	4509                	li	a0,2
    register uintptr_t a1 asm("a1") = arg1;
  8000ee:	4581                	li	a1,0
    register uintptr_t a2 asm("a2") = arg2;
  8000f0:	4601                	li	a2,0
    register uintptr_t a3 asm("a3") = arg3;
  8000f2:	4681                	li	a3,0
    register uintptr_t a4 asm("a4") = arg4;
  8000f4:	4701                	li	a4,0
    register uintptr_t a5 asm("a5") = arg5;
  8000f6:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
  8000f8:	00000073          	ecall

int
sys_fork(void) {
    return syscall(SYS_fork, 0, 0, 0, 0, 0);
}
  8000fc:	2501                	sext.w	a0,a0
  8000fe:	8082                	ret

0000000000800100 <sys_wait>:

int
sys_wait(int64_t pid, int *store) {
  800100:	87aa                	mv	a5,a0
  800102:	862e                	mv	a2,a1
    register uintptr_t a0 asm("a0") = num;
  800104:	450d                	li	a0,3
    register uintptr_t a1 asm("a1") = arg1;
  800106:	85be                	mv	a1,a5
    register uintptr_t a3 asm("a3") = arg3;
  800108:	4681                	li	a3,0
    register uintptr_t a4 asm("a4") = arg4;
  80010a:	4701                	li	a4,0
    register uintptr_t a5 asm("a5") = arg5;
  80010c:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
  80010e:	00000073          	ecall
    return syscall(SYS_wait, (uintptr_t)pid, (uintptr_t)store, 0, 0, 0);
}
  800112:	2501                	sext.w	a0,a0
  800114:	8082                	ret

0000000000800116 <sys_putc>:
sys_getpid(void) {
    return syscall(SYS_getpid, 0, 0, 0, 0, 0);
}

int
sys_putc(int64_t c) {
  800116:	85aa                	mv	a1,a0
    register uintptr_t a2 asm("a2") = arg2;
  800118:	4601                	li	a2,0
    register uintptr_t a0 asm("a0") = num;
  80011a:	4579                	li	a0,30
    register uintptr_t a3 asm("a3") = arg3;
  80011c:	4681                	li	a3,0
    register uintptr_t a4 asm("a4") = arg4;
  80011e:	4701                	li	a4,0
    register uintptr_t a5 asm("a5") = arg5;
  800120:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
  800122:	00000073          	ecall
    return syscall(SYS_putc, (uintptr_t)c, 0, 0, 0, 0);
}
  800126:	2501                	sext.w	a0,a0
  800128:	8082                	ret

000000000080012a <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  80012a:	1141                	addi	sp,sp,-16
  80012c:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  80012e:	fabff0ef          	jal	ra,8000d8 <sys_exit>
    cprintf("BUG: exit failed.\n");
  800132:	00001517          	auipc	a0,0x1
  800136:	ef650513          	addi	a0,a0,-266 # 801028 <main+0xace>
  80013a:	f69ff0ef          	jal	ra,8000a2 <cprintf>
    while (1);
  80013e:	a001                	j	80013e <exit+0x14>

0000000000800140 <fork>:
}

int
fork(void) {
    return sys_fork();
  800140:	b775                	j	8000ec <sys_fork>

0000000000800142 <waitpid>:
    return sys_wait(0, NULL);
}

int
waitpid(int pid, int *store) {
    return sys_wait(pid, store);
  800142:	bf7d                	j	800100 <sys_wait>

0000000000800144 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  800144:	1141                	addi	sp,sp,-16
  800146:	e406                	sd	ra,8(sp)
    int ret = main();
  800148:	412000ef          	jal	ra,80055a <main>
    exit(ret);
  80014c:	fdfff0ef          	jal	ra,80012a <exit>

0000000000800150 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  800150:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800154:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  800156:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80015a:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  80015c:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  800160:	f022                	sd	s0,32(sp)
  800162:	ec26                	sd	s1,24(sp)
  800164:	e84a                	sd	s2,16(sp)
  800166:	f406                	sd	ra,40(sp)
  800168:	e44e                	sd	s3,8(sp)
  80016a:	84aa                	mv	s1,a0
  80016c:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  80016e:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  800172:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800174:	03067e63          	bgeu	a2,a6,8001b0 <printnum+0x60>
  800178:	89be                	mv	s3,a5
        while (-- width > 0)
  80017a:	00805763          	blez	s0,800188 <printnum+0x38>
  80017e:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  800180:	85ca                	mv	a1,s2
  800182:	854e                	mv	a0,s3
  800184:	9482                	jalr	s1
        while (-- width > 0)
  800186:	fc65                	bnez	s0,80017e <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  800188:	1a02                	slli	s4,s4,0x20
  80018a:	00001797          	auipc	a5,0x1
  80018e:	eb678793          	addi	a5,a5,-330 # 801040 <main+0xae6>
  800192:	020a5a13          	srli	s4,s4,0x20
  800196:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  800198:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  80019a:	000a4503          	lbu	a0,0(s4)
}
  80019e:	70a2                	ld	ra,40(sp)
  8001a0:	69a2                	ld	s3,8(sp)
  8001a2:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001a4:	85ca                	mv	a1,s2
  8001a6:	87a6                	mv	a5,s1
}
  8001a8:	6942                	ld	s2,16(sp)
  8001aa:	64e2                	ld	s1,24(sp)
  8001ac:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8001ae:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  8001b0:	03065633          	divu	a2,a2,a6
  8001b4:	8722                	mv	a4,s0
  8001b6:	f9bff0ef          	jal	ra,800150 <printnum>
  8001ba:	b7f9                	j	800188 <printnum+0x38>

00000000008001bc <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8001bc:	7119                	addi	sp,sp,-128
  8001be:	f4a6                	sd	s1,104(sp)
  8001c0:	f0ca                	sd	s2,96(sp)
  8001c2:	ecce                	sd	s3,88(sp)
  8001c4:	e8d2                	sd	s4,80(sp)
  8001c6:	e4d6                	sd	s5,72(sp)
  8001c8:	e0da                	sd	s6,64(sp)
  8001ca:	fc5e                	sd	s7,56(sp)
  8001cc:	f06a                	sd	s10,32(sp)
  8001ce:	fc86                	sd	ra,120(sp)
  8001d0:	f8a2                	sd	s0,112(sp)
  8001d2:	f862                	sd	s8,48(sp)
  8001d4:	f466                	sd	s9,40(sp)
  8001d6:	ec6e                	sd	s11,24(sp)
  8001d8:	892a                	mv	s2,a0
  8001da:	84ae                	mv	s1,a1
  8001dc:	8d32                	mv	s10,a2
  8001de:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001e0:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
  8001e4:	5b7d                	li	s6,-1
  8001e6:	00001a97          	auipc	s5,0x1
  8001ea:	e8ea8a93          	addi	s5,s5,-370 # 801074 <main+0xb1a>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8001ee:	00001b97          	auipc	s7,0x1
  8001f2:	0a2b8b93          	addi	s7,s7,162 # 801290 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001f6:	000d4503          	lbu	a0,0(s10)
  8001fa:	001d0413          	addi	s0,s10,1
  8001fe:	01350a63          	beq	a0,s3,800212 <vprintfmt+0x56>
            if (ch == '\0') {
  800202:	c121                	beqz	a0,800242 <vprintfmt+0x86>
            putch(ch, putdat);
  800204:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800206:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  800208:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80020a:	fff44503          	lbu	a0,-1(s0)
  80020e:	ff351ae3          	bne	a0,s3,800202 <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  800212:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  800216:	02000793          	li	a5,32
        lflag = altflag = 0;
  80021a:	4c81                	li	s9,0
  80021c:	4881                	li	a7,0
        width = precision = -1;
  80021e:	5c7d                	li	s8,-1
  800220:	5dfd                	li	s11,-1
  800222:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  800226:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  800228:	fdd6059b          	addiw	a1,a2,-35
  80022c:	0ff5f593          	zext.b	a1,a1
  800230:	00140d13          	addi	s10,s0,1
  800234:	04b56263          	bltu	a0,a1,800278 <vprintfmt+0xbc>
  800238:	058a                	slli	a1,a1,0x2
  80023a:	95d6                	add	a1,a1,s5
  80023c:	4194                	lw	a3,0(a1)
  80023e:	96d6                	add	a3,a3,s5
  800240:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  800242:	70e6                	ld	ra,120(sp)
  800244:	7446                	ld	s0,112(sp)
  800246:	74a6                	ld	s1,104(sp)
  800248:	7906                	ld	s2,96(sp)
  80024a:	69e6                	ld	s3,88(sp)
  80024c:	6a46                	ld	s4,80(sp)
  80024e:	6aa6                	ld	s5,72(sp)
  800250:	6b06                	ld	s6,64(sp)
  800252:	7be2                	ld	s7,56(sp)
  800254:	7c42                	ld	s8,48(sp)
  800256:	7ca2                	ld	s9,40(sp)
  800258:	7d02                	ld	s10,32(sp)
  80025a:	6de2                	ld	s11,24(sp)
  80025c:	6109                	addi	sp,sp,128
  80025e:	8082                	ret
            padc = '0';
  800260:	87b2                	mv	a5,a2
            goto reswitch;
  800262:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  800266:	846a                	mv	s0,s10
  800268:	00140d13          	addi	s10,s0,1
  80026c:	fdd6059b          	addiw	a1,a2,-35
  800270:	0ff5f593          	zext.b	a1,a1
  800274:	fcb572e3          	bgeu	a0,a1,800238 <vprintfmt+0x7c>
            putch('%', putdat);
  800278:	85a6                	mv	a1,s1
  80027a:	02500513          	li	a0,37
  80027e:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  800280:	fff44783          	lbu	a5,-1(s0)
  800284:	8d22                	mv	s10,s0
  800286:	f73788e3          	beq	a5,s3,8001f6 <vprintfmt+0x3a>
  80028a:	ffed4783          	lbu	a5,-2(s10)
  80028e:	1d7d                	addi	s10,s10,-1
  800290:	ff379de3          	bne	a5,s3,80028a <vprintfmt+0xce>
  800294:	b78d                	j	8001f6 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  800296:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  80029a:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  80029e:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  8002a0:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  8002a4:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  8002a8:	02d86463          	bltu	a6,a3,8002d0 <vprintfmt+0x114>
                ch = *fmt;
  8002ac:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  8002b0:	002c169b          	slliw	a3,s8,0x2
  8002b4:	0186873b          	addw	a4,a3,s8
  8002b8:	0017171b          	slliw	a4,a4,0x1
  8002bc:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  8002be:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  8002c2:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8002c4:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  8002c8:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  8002cc:	fed870e3          	bgeu	a6,a3,8002ac <vprintfmt+0xf0>
            if (width < 0)
  8002d0:	f40ddce3          	bgez	s11,800228 <vprintfmt+0x6c>
                width = precision, precision = -1;
  8002d4:	8de2                	mv	s11,s8
  8002d6:	5c7d                	li	s8,-1
  8002d8:	bf81                	j	800228 <vprintfmt+0x6c>
            if (width < 0)
  8002da:	fffdc693          	not	a3,s11
  8002de:	96fd                	srai	a3,a3,0x3f
  8002e0:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  8002e4:	00144603          	lbu	a2,1(s0)
  8002e8:	2d81                	sext.w	s11,s11
  8002ea:	846a                	mv	s0,s10
            goto reswitch;
  8002ec:	bf35                	j	800228 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  8002ee:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  8002f2:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  8002f6:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  8002f8:	846a                	mv	s0,s10
            goto process_precision;
  8002fa:	bfd9                	j	8002d0 <vprintfmt+0x114>
    if (lflag >= 2) {
  8002fc:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8002fe:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800302:	01174463          	blt	a4,a7,80030a <vprintfmt+0x14e>
    else if (lflag) {
  800306:	1a088e63          	beqz	a7,8004c2 <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  80030a:	000a3603          	ld	a2,0(s4)
  80030e:	46c1                	li	a3,16
  800310:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  800312:	2781                	sext.w	a5,a5
  800314:	876e                	mv	a4,s11
  800316:	85a6                	mv	a1,s1
  800318:	854a                	mv	a0,s2
  80031a:	e37ff0ef          	jal	ra,800150 <printnum>
            break;
  80031e:	bde1                	j	8001f6 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  800320:	000a2503          	lw	a0,0(s4)
  800324:	85a6                	mv	a1,s1
  800326:	0a21                	addi	s4,s4,8
  800328:	9902                	jalr	s2
            break;
  80032a:	b5f1                	j	8001f6 <vprintfmt+0x3a>
    if (lflag >= 2) {
  80032c:	4705                	li	a4,1
            precision = va_arg(ap, int);
  80032e:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800332:	01174463          	blt	a4,a7,80033a <vprintfmt+0x17e>
    else if (lflag) {
  800336:	18088163          	beqz	a7,8004b8 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  80033a:	000a3603          	ld	a2,0(s4)
  80033e:	46a9                	li	a3,10
  800340:	8a2e                	mv	s4,a1
  800342:	bfc1                	j	800312 <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  800344:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  800348:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  80034a:	846a                	mv	s0,s10
            goto reswitch;
  80034c:	bdf1                	j	800228 <vprintfmt+0x6c>
            putch(ch, putdat);
  80034e:	85a6                	mv	a1,s1
  800350:	02500513          	li	a0,37
  800354:	9902                	jalr	s2
            break;
  800356:	b545                	j	8001f6 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  800358:	00144603          	lbu	a2,1(s0)
            lflag ++;
  80035c:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  80035e:	846a                	mv	s0,s10
            goto reswitch;
  800360:	b5e1                	j	800228 <vprintfmt+0x6c>
    if (lflag >= 2) {
  800362:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800364:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800368:	01174463          	blt	a4,a7,800370 <vprintfmt+0x1b4>
    else if (lflag) {
  80036c:	14088163          	beqz	a7,8004ae <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  800370:	000a3603          	ld	a2,0(s4)
  800374:	46a1                	li	a3,8
  800376:	8a2e                	mv	s4,a1
  800378:	bf69                	j	800312 <vprintfmt+0x156>
            putch('0', putdat);
  80037a:	03000513          	li	a0,48
  80037e:	85a6                	mv	a1,s1
  800380:	e03e                	sd	a5,0(sp)
  800382:	9902                	jalr	s2
            putch('x', putdat);
  800384:	85a6                	mv	a1,s1
  800386:	07800513          	li	a0,120
  80038a:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80038c:	0a21                	addi	s4,s4,8
            goto number;
  80038e:	6782                	ld	a5,0(sp)
  800390:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800392:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  800396:	bfb5                	j	800312 <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  800398:	000a3403          	ld	s0,0(s4)
  80039c:	008a0713          	addi	a4,s4,8
  8003a0:	e03a                	sd	a4,0(sp)
  8003a2:	14040263          	beqz	s0,8004e6 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  8003a6:	0fb05763          	blez	s11,800494 <vprintfmt+0x2d8>
  8003aa:	02d00693          	li	a3,45
  8003ae:	0cd79163          	bne	a5,a3,800470 <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003b2:	00044783          	lbu	a5,0(s0)
  8003b6:	0007851b          	sext.w	a0,a5
  8003ba:	cf85                	beqz	a5,8003f2 <vprintfmt+0x236>
  8003bc:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  8003c0:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003c4:	000c4563          	bltz	s8,8003ce <vprintfmt+0x212>
  8003c8:	3c7d                	addiw	s8,s8,-1
  8003ca:	036c0263          	beq	s8,s6,8003ee <vprintfmt+0x232>
                    putch('?', putdat);
  8003ce:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  8003d0:	0e0c8e63          	beqz	s9,8004cc <vprintfmt+0x310>
  8003d4:	3781                	addiw	a5,a5,-32
  8003d6:	0ef47b63          	bgeu	s0,a5,8004cc <vprintfmt+0x310>
                    putch('?', putdat);
  8003da:	03f00513          	li	a0,63
  8003de:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003e0:	000a4783          	lbu	a5,0(s4)
  8003e4:	3dfd                	addiw	s11,s11,-1
  8003e6:	0a05                	addi	s4,s4,1
  8003e8:	0007851b          	sext.w	a0,a5
  8003ec:	ffe1                	bnez	a5,8003c4 <vprintfmt+0x208>
            for (; width > 0; width --) {
  8003ee:	01b05963          	blez	s11,800400 <vprintfmt+0x244>
  8003f2:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  8003f4:	85a6                	mv	a1,s1
  8003f6:	02000513          	li	a0,32
  8003fa:	9902                	jalr	s2
            for (; width > 0; width --) {
  8003fc:	fe0d9be3          	bnez	s11,8003f2 <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  800400:	6a02                	ld	s4,0(sp)
  800402:	bbd5                	j	8001f6 <vprintfmt+0x3a>
    if (lflag >= 2) {
  800404:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800406:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  80040a:	01174463          	blt	a4,a7,800412 <vprintfmt+0x256>
    else if (lflag) {
  80040e:	08088d63          	beqz	a7,8004a8 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  800412:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  800416:	0a044d63          	bltz	s0,8004d0 <vprintfmt+0x314>
            num = getint(&ap, lflag);
  80041a:	8622                	mv	a2,s0
  80041c:	8a66                	mv	s4,s9
  80041e:	46a9                	li	a3,10
  800420:	bdcd                	j	800312 <vprintfmt+0x156>
            err = va_arg(ap, int);
  800422:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800426:	4761                	li	a4,24
            err = va_arg(ap, int);
  800428:	0a21                	addi	s4,s4,8
            if (err < 0) {
  80042a:	41f7d69b          	sraiw	a3,a5,0x1f
  80042e:	8fb5                	xor	a5,a5,a3
  800430:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800434:	02d74163          	blt	a4,a3,800456 <vprintfmt+0x29a>
  800438:	00369793          	slli	a5,a3,0x3
  80043c:	97de                	add	a5,a5,s7
  80043e:	639c                	ld	a5,0(a5)
  800440:	cb99                	beqz	a5,800456 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  800442:	86be                	mv	a3,a5
  800444:	00001617          	auipc	a2,0x1
  800448:	c2c60613          	addi	a2,a2,-980 # 801070 <main+0xb16>
  80044c:	85a6                	mv	a1,s1
  80044e:	854a                	mv	a0,s2
  800450:	0ce000ef          	jal	ra,80051e <printfmt>
  800454:	b34d                	j	8001f6 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  800456:	00001617          	auipc	a2,0x1
  80045a:	c0a60613          	addi	a2,a2,-1014 # 801060 <main+0xb06>
  80045e:	85a6                	mv	a1,s1
  800460:	854a                	mv	a0,s2
  800462:	0bc000ef          	jal	ra,80051e <printfmt>
  800466:	bb41                	j	8001f6 <vprintfmt+0x3a>
                p = "(null)";
  800468:	00001417          	auipc	s0,0x1
  80046c:	bf040413          	addi	s0,s0,-1040 # 801058 <main+0xafe>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800470:	85e2                	mv	a1,s8
  800472:	8522                	mv	a0,s0
  800474:	e43e                	sd	a5,8(sp)
  800476:	0c8000ef          	jal	ra,80053e <strnlen>
  80047a:	40ad8dbb          	subw	s11,s11,a0
  80047e:	01b05b63          	blez	s11,800494 <vprintfmt+0x2d8>
                    putch(padc, putdat);
  800482:	67a2                	ld	a5,8(sp)
  800484:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  800488:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  80048a:	85a6                	mv	a1,s1
  80048c:	8552                	mv	a0,s4
  80048e:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  800490:	fe0d9ce3          	bnez	s11,800488 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800494:	00044783          	lbu	a5,0(s0)
  800498:	00140a13          	addi	s4,s0,1
  80049c:	0007851b          	sext.w	a0,a5
  8004a0:	d3a5                	beqz	a5,800400 <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  8004a2:	05e00413          	li	s0,94
  8004a6:	bf39                	j	8003c4 <vprintfmt+0x208>
        return va_arg(*ap, int);
  8004a8:	000a2403          	lw	s0,0(s4)
  8004ac:	b7ad                	j	800416 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  8004ae:	000a6603          	lwu	a2,0(s4)
  8004b2:	46a1                	li	a3,8
  8004b4:	8a2e                	mv	s4,a1
  8004b6:	bdb1                	j	800312 <vprintfmt+0x156>
  8004b8:	000a6603          	lwu	a2,0(s4)
  8004bc:	46a9                	li	a3,10
  8004be:	8a2e                	mv	s4,a1
  8004c0:	bd89                	j	800312 <vprintfmt+0x156>
  8004c2:	000a6603          	lwu	a2,0(s4)
  8004c6:	46c1                	li	a3,16
  8004c8:	8a2e                	mv	s4,a1
  8004ca:	b5a1                	j	800312 <vprintfmt+0x156>
                    putch(ch, putdat);
  8004cc:	9902                	jalr	s2
  8004ce:	bf09                	j	8003e0 <vprintfmt+0x224>
                putch('-', putdat);
  8004d0:	85a6                	mv	a1,s1
  8004d2:	02d00513          	li	a0,45
  8004d6:	e03e                	sd	a5,0(sp)
  8004d8:	9902                	jalr	s2
                num = -(long long)num;
  8004da:	6782                	ld	a5,0(sp)
  8004dc:	8a66                	mv	s4,s9
  8004de:	40800633          	neg	a2,s0
  8004e2:	46a9                	li	a3,10
  8004e4:	b53d                	j	800312 <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  8004e6:	03b05163          	blez	s11,800508 <vprintfmt+0x34c>
  8004ea:	02d00693          	li	a3,45
  8004ee:	f6d79de3          	bne	a5,a3,800468 <vprintfmt+0x2ac>
                p = "(null)";
  8004f2:	00001417          	auipc	s0,0x1
  8004f6:	b6640413          	addi	s0,s0,-1178 # 801058 <main+0xafe>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004fa:	02800793          	li	a5,40
  8004fe:	02800513          	li	a0,40
  800502:	00140a13          	addi	s4,s0,1
  800506:	bd6d                	j	8003c0 <vprintfmt+0x204>
  800508:	00001a17          	auipc	s4,0x1
  80050c:	b51a0a13          	addi	s4,s4,-1199 # 801059 <main+0xaff>
  800510:	02800513          	li	a0,40
  800514:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  800518:	05e00413          	li	s0,94
  80051c:	b565                	j	8003c4 <vprintfmt+0x208>

000000000080051e <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80051e:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  800520:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800524:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800526:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800528:	ec06                	sd	ra,24(sp)
  80052a:	f83a                	sd	a4,48(sp)
  80052c:	fc3e                	sd	a5,56(sp)
  80052e:	e0c2                	sd	a6,64(sp)
  800530:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  800532:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800534:	c89ff0ef          	jal	ra,8001bc <vprintfmt>
}
  800538:	60e2                	ld	ra,24(sp)
  80053a:	6161                	addi	sp,sp,80
  80053c:	8082                	ret

000000000080053e <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  80053e:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  800540:	e589                	bnez	a1,80054a <strnlen+0xc>
  800542:	a811                	j	800556 <strnlen+0x18>
        cnt ++;
  800544:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800546:	00f58863          	beq	a1,a5,800556 <strnlen+0x18>
  80054a:	00f50733          	add	a4,a0,a5
  80054e:	00074703          	lbu	a4,0(a4)
  800552:	fb6d                	bnez	a4,800544 <strnlen+0x6>
  800554:	85be                	mv	a1,a5
    }
    return cnt;
}
  800556:	852e                	mv	a0,a1
  800558:	8082                	ret

000000000080055a <main>:
static const unsigned char readonly_page[4096]
    __attribute__((aligned(4096))) = { 0x5A };

int
main(void)
{
  80055a:	1101                	addi	sp,sp,-32
  80055c:	ec06                	sd	ra,24(sp)
    int child = fork();
  80055e:	be3ff0ef          	jal	ra,800140 <fork>
    assert(child >= 0);
  800562:	02054563          	bltz	a0,80058c <main+0x32>
    if (child == 0)
  800566:	c141                	beqz	a0,8005e6 <main+0x8c>
        asm volatile("sb zero, 0(%0)" :: "r"(readonly_page) : "memory");
        panic("write to read-only page unexpectedly returned");
    }

    int status;
    assert(waitpid(child, &status) == 0);
  800568:	006c                	addi	a1,sp,12
  80056a:	bd9ff0ef          	jal	ra,800142 <waitpid>
  80056e:	ed29                	bnez	a0,8005c8 <main+0x6e>
    assert(status == -E_FAULT);
  800570:	4732                	lw	a4,12(sp)
  800572:	57e9                	li	a5,-6
  800574:	02f71b63          	bne	a4,a5,8005aa <main+0x50>
    unsigned char value = *(const volatile unsigned char *)readonly_page;
    assert(value == 0x5A);
    cprintf("cowreadonly pass.\n");
  800578:	00001517          	auipc	a0,0x1
  80057c:	e9850513          	addi	a0,a0,-360 # 801410 <error_string+0x180>
  800580:	b23ff0ef          	jal	ra,8000a2 <cprintf>
    return 0;
}
  800584:	60e2                	ld	ra,24(sp)
  800586:	4501                	li	a0,0
  800588:	6105                	addi	sp,sp,32
  80058a:	8082                	ret
    assert(child >= 0);
  80058c:	00001697          	auipc	a3,0x1
  800590:	dcc68693          	addi	a3,a3,-564 # 801358 <error_string+0xc8>
  800594:	00001617          	auipc	a2,0x1
  800598:	dd460613          	addi	a2,a2,-556 # 801368 <error_string+0xd8>
  80059c:	45b1                	li	a1,12
  80059e:	00001517          	auipc	a0,0x1
  8005a2:	de250513          	addi	a0,a0,-542 # 801380 <error_string+0xf0>
  8005a6:	a81ff0ef          	jal	ra,800026 <__panic>
    assert(status == -E_FAULT);
  8005aa:	00001697          	auipc	a3,0x1
  8005ae:	e3e68693          	addi	a3,a3,-450 # 8013e8 <error_string+0x158>
  8005b2:	00001617          	auipc	a2,0x1
  8005b6:	db660613          	addi	a2,a2,-586 # 801368 <error_string+0xd8>
  8005ba:	45d9                	li	a1,22
  8005bc:	00001517          	auipc	a0,0x1
  8005c0:	dc450513          	addi	a0,a0,-572 # 801380 <error_string+0xf0>
  8005c4:	a63ff0ef          	jal	ra,800026 <__panic>
    assert(waitpid(child, &status) == 0);
  8005c8:	00001697          	auipc	a3,0x1
  8005cc:	e0068693          	addi	a3,a3,-512 # 8013c8 <error_string+0x138>
  8005d0:	00001617          	auipc	a2,0x1
  8005d4:	d9860613          	addi	a2,a2,-616 # 801368 <error_string+0xd8>
  8005d8:	45d5                	li	a1,21
  8005da:	00001517          	auipc	a0,0x1
  8005de:	da650513          	addi	a0,a0,-602 # 801380 <error_string+0xf0>
  8005e2:	a45ff0ef          	jal	ra,800026 <__panic>
        asm volatile("sb zero, 0(%0)" :: "r"(readonly_page) : "memory");
  8005e6:	00002797          	auipc	a5,0x2
  8005ea:	a1a78793          	addi	a5,a5,-1510 # 802000 <readonly_page>
  8005ee:	00078023          	sb	zero,0(a5)
        panic("write to read-only page unexpectedly returned");
  8005f2:	00001617          	auipc	a2,0x1
  8005f6:	da660613          	addi	a2,a2,-602 # 801398 <error_string+0x108>
  8005fa:	45c5                	li	a1,17
  8005fc:	00001517          	auipc	a0,0x1
  800600:	d8450513          	addi	a0,a0,-636 # 801380 <error_string+0xf0>
  800604:	a23ff0ef          	jal	ra,800026 <__panic>
