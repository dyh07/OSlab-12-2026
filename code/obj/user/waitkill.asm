
obj/__user_waitkill.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	166000ef          	jal	ra,800186 <umain>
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
  80003a:	69a50513          	addi	a0,a0,1690 # 8006d0 <main+0xac>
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
  80005a:	9d250513          	addi	a0,a0,-1582 # 800a28 <error_string+0xd0>
  80005e:	044000ef          	jal	ra,8000a2 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  800062:	5559                	li	a0,-10
  800064:	102000ef          	jal	ra,800166 <exit>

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
  800070:	0e2000ef          	jal	ra,800152 <sys_putc>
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
  800096:	168000ef          	jal	ra,8001fe <vprintfmt>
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
  8000cc:	132000ef          	jal	ra,8001fe <vprintfmt>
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

0000000000800116 <sys_yield>:
    register uintptr_t a0 asm("a0") = num;
  800116:	4529                	li	a0,10
    register uintptr_t a1 asm("a1") = arg1;
  800118:	4581                	li	a1,0
    register uintptr_t a2 asm("a2") = arg2;
  80011a:	4601                	li	a2,0
    register uintptr_t a3 asm("a3") = arg3;
  80011c:	4681                	li	a3,0
    register uintptr_t a4 asm("a4") = arg4;
  80011e:	4701                	li	a4,0
    register uintptr_t a5 asm("a5") = arg5;
  800120:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
  800122:	00000073          	ecall

int
sys_yield(void) {
    return syscall(SYS_yield, 0, 0, 0, 0, 0);
}
  800126:	2501                	sext.w	a0,a0
  800128:	8082                	ret

000000000080012a <sys_kill>:

int
sys_kill(int64_t pid) {
  80012a:	85aa                	mv	a1,a0
    register uintptr_t a2 asm("a2") = arg2;
  80012c:	4601                	li	a2,0
    register uintptr_t a0 asm("a0") = num;
  80012e:	4531                	li	a0,12
    register uintptr_t a3 asm("a3") = arg3;
  800130:	4681                	li	a3,0
    register uintptr_t a4 asm("a4") = arg4;
  800132:	4701                	li	a4,0
    register uintptr_t a5 asm("a5") = arg5;
  800134:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
  800136:	00000073          	ecall
    return syscall(SYS_kill, (uintptr_t)pid, 0, 0, 0, 0);
}
  80013a:	2501                	sext.w	a0,a0
  80013c:	8082                	ret

000000000080013e <sys_getpid>:
    register uintptr_t a0 asm("a0") = num;
  80013e:	4549                	li	a0,18
    register uintptr_t a1 asm("a1") = arg1;
  800140:	4581                	li	a1,0
    register uintptr_t a2 asm("a2") = arg2;
  800142:	4601                	li	a2,0
    register uintptr_t a3 asm("a3") = arg3;
  800144:	4681                	li	a3,0
    register uintptr_t a4 asm("a4") = arg4;
  800146:	4701                	li	a4,0
    register uintptr_t a5 asm("a5") = arg5;
  800148:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
  80014a:	00000073          	ecall

int
sys_getpid(void) {
    return syscall(SYS_getpid, 0, 0, 0, 0, 0);
}
  80014e:	2501                	sext.w	a0,a0
  800150:	8082                	ret

0000000000800152 <sys_putc>:

int
sys_putc(int64_t c) {
  800152:	85aa                	mv	a1,a0
    register uintptr_t a2 asm("a2") = arg2;
  800154:	4601                	li	a2,0
    register uintptr_t a0 asm("a0") = num;
  800156:	4579                	li	a0,30
    register uintptr_t a3 asm("a3") = arg3;
  800158:	4681                	li	a3,0
    register uintptr_t a4 asm("a4") = arg4;
  80015a:	4701                	li	a4,0
    register uintptr_t a5 asm("a5") = arg5;
  80015c:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a5) : "memory");
  80015e:	00000073          	ecall
    return syscall(SYS_putc, (uintptr_t)c, 0, 0, 0, 0);
}
  800162:	2501                	sext.w	a0,a0
  800164:	8082                	ret

0000000000800166 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  800166:	1141                	addi	sp,sp,-16
  800168:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  80016a:	f6fff0ef          	jal	ra,8000d8 <sys_exit>
    cprintf("BUG: exit failed.\n");
  80016e:	00000517          	auipc	a0,0x0
  800172:	58250513          	addi	a0,a0,1410 # 8006f0 <main+0xcc>
  800176:	f2dff0ef          	jal	ra,8000a2 <cprintf>
    while (1);
  80017a:	a001                	j	80017a <exit+0x14>

000000000080017c <fork>:
}

int
fork(void) {
    return sys_fork();
  80017c:	bf85                	j	8000ec <sys_fork>

000000000080017e <waitpid>:
    return sys_wait(0, NULL);
}

int
waitpid(int pid, int *store) {
    return sys_wait(pid, store);
  80017e:	b749                	j	800100 <sys_wait>

0000000000800180 <yield>:
}

void
yield(void) {
    sys_yield();
  800180:	bf59                	j	800116 <sys_yield>

0000000000800182 <kill>:
}

int
kill(int pid) {
    return sys_kill(pid);
  800182:	b765                	j	80012a <sys_kill>

0000000000800184 <getpid>:
}

int
getpid(void) {
    return sys_getpid();
  800184:	bf6d                	j	80013e <sys_getpid>

0000000000800186 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  800186:	1141                	addi	sp,sp,-16
  800188:	e406                	sd	ra,8(sp)
    int ret = main();
  80018a:	49a000ef          	jal	ra,800624 <main>
    exit(ret);
  80018e:	fd9ff0ef          	jal	ra,800166 <exit>

0000000000800192 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  800192:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800196:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  800198:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80019c:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  80019e:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  8001a2:	f022                	sd	s0,32(sp)
  8001a4:	ec26                	sd	s1,24(sp)
  8001a6:	e84a                	sd	s2,16(sp)
  8001a8:	f406                	sd	ra,40(sp)
  8001aa:	e44e                	sd	s3,8(sp)
  8001ac:	84aa                	mv	s1,a0
  8001ae:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  8001b0:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  8001b4:	2a01                	sext.w	s4,s4
    if (num >= base) {
  8001b6:	03067e63          	bgeu	a2,a6,8001f2 <printnum+0x60>
  8001ba:	89be                	mv	s3,a5
        while (-- width > 0)
  8001bc:	00805763          	blez	s0,8001ca <printnum+0x38>
  8001c0:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  8001c2:	85ca                	mv	a1,s2
  8001c4:	854e                	mv	a0,s3
  8001c6:	9482                	jalr	s1
        while (-- width > 0)
  8001c8:	fc65                	bnez	s0,8001c0 <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  8001ca:	1a02                	slli	s4,s4,0x20
  8001cc:	00000797          	auipc	a5,0x0
  8001d0:	53c78793          	addi	a5,a5,1340 # 800708 <main+0xe4>
  8001d4:	020a5a13          	srli	s4,s4,0x20
  8001d8:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  8001da:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001dc:	000a4503          	lbu	a0,0(s4)
}
  8001e0:	70a2                	ld	ra,40(sp)
  8001e2:	69a2                	ld	s3,8(sp)
  8001e4:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001e6:	85ca                	mv	a1,s2
  8001e8:	87a6                	mv	a5,s1
}
  8001ea:	6942                	ld	s2,16(sp)
  8001ec:	64e2                	ld	s1,24(sp)
  8001ee:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8001f0:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  8001f2:	03065633          	divu	a2,a2,a6
  8001f6:	8722                	mv	a4,s0
  8001f8:	f9bff0ef          	jal	ra,800192 <printnum>
  8001fc:	b7f9                	j	8001ca <printnum+0x38>

00000000008001fe <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8001fe:	7119                	addi	sp,sp,-128
  800200:	f4a6                	sd	s1,104(sp)
  800202:	f0ca                	sd	s2,96(sp)
  800204:	ecce                	sd	s3,88(sp)
  800206:	e8d2                	sd	s4,80(sp)
  800208:	e4d6                	sd	s5,72(sp)
  80020a:	e0da                	sd	s6,64(sp)
  80020c:	fc5e                	sd	s7,56(sp)
  80020e:	f06a                	sd	s10,32(sp)
  800210:	fc86                	sd	ra,120(sp)
  800212:	f8a2                	sd	s0,112(sp)
  800214:	f862                	sd	s8,48(sp)
  800216:	f466                	sd	s9,40(sp)
  800218:	ec6e                	sd	s11,24(sp)
  80021a:	892a                	mv	s2,a0
  80021c:	84ae                	mv	s1,a1
  80021e:	8d32                	mv	s10,a2
  800220:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800222:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
  800226:	5b7d                	li	s6,-1
  800228:	00000a97          	auipc	s5,0x0
  80022c:	514a8a93          	addi	s5,s5,1300 # 80073c <main+0x118>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800230:	00000b97          	auipc	s7,0x0
  800234:	728b8b93          	addi	s7,s7,1832 # 800958 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800238:	000d4503          	lbu	a0,0(s10)
  80023c:	001d0413          	addi	s0,s10,1
  800240:	01350a63          	beq	a0,s3,800254 <vprintfmt+0x56>
            if (ch == '\0') {
  800244:	c121                	beqz	a0,800284 <vprintfmt+0x86>
            putch(ch, putdat);
  800246:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800248:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  80024a:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80024c:	fff44503          	lbu	a0,-1(s0)
  800250:	ff351ae3          	bne	a0,s3,800244 <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  800254:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  800258:	02000793          	li	a5,32
        lflag = altflag = 0;
  80025c:	4c81                	li	s9,0
  80025e:	4881                	li	a7,0
        width = precision = -1;
  800260:	5c7d                	li	s8,-1
  800262:	5dfd                	li	s11,-1
  800264:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  800268:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  80026a:	fdd6059b          	addiw	a1,a2,-35
  80026e:	0ff5f593          	zext.b	a1,a1
  800272:	00140d13          	addi	s10,s0,1
  800276:	04b56263          	bltu	a0,a1,8002ba <vprintfmt+0xbc>
  80027a:	058a                	slli	a1,a1,0x2
  80027c:	95d6                	add	a1,a1,s5
  80027e:	4194                	lw	a3,0(a1)
  800280:	96d6                	add	a3,a3,s5
  800282:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  800284:	70e6                	ld	ra,120(sp)
  800286:	7446                	ld	s0,112(sp)
  800288:	74a6                	ld	s1,104(sp)
  80028a:	7906                	ld	s2,96(sp)
  80028c:	69e6                	ld	s3,88(sp)
  80028e:	6a46                	ld	s4,80(sp)
  800290:	6aa6                	ld	s5,72(sp)
  800292:	6b06                	ld	s6,64(sp)
  800294:	7be2                	ld	s7,56(sp)
  800296:	7c42                	ld	s8,48(sp)
  800298:	7ca2                	ld	s9,40(sp)
  80029a:	7d02                	ld	s10,32(sp)
  80029c:	6de2                	ld	s11,24(sp)
  80029e:	6109                	addi	sp,sp,128
  8002a0:	8082                	ret
            padc = '0';
  8002a2:	87b2                	mv	a5,a2
            goto reswitch;
  8002a4:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  8002a8:	846a                	mv	s0,s10
  8002aa:	00140d13          	addi	s10,s0,1
  8002ae:	fdd6059b          	addiw	a1,a2,-35
  8002b2:	0ff5f593          	zext.b	a1,a1
  8002b6:	fcb572e3          	bgeu	a0,a1,80027a <vprintfmt+0x7c>
            putch('%', putdat);
  8002ba:	85a6                	mv	a1,s1
  8002bc:	02500513          	li	a0,37
  8002c0:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  8002c2:	fff44783          	lbu	a5,-1(s0)
  8002c6:	8d22                	mv	s10,s0
  8002c8:	f73788e3          	beq	a5,s3,800238 <vprintfmt+0x3a>
  8002cc:	ffed4783          	lbu	a5,-2(s10)
  8002d0:	1d7d                	addi	s10,s10,-1
  8002d2:	ff379de3          	bne	a5,s3,8002cc <vprintfmt+0xce>
  8002d6:	b78d                	j	800238 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  8002d8:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  8002dc:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  8002e0:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  8002e2:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  8002e6:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  8002ea:	02d86463          	bltu	a6,a3,800312 <vprintfmt+0x114>
                ch = *fmt;
  8002ee:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  8002f2:	002c169b          	slliw	a3,s8,0x2
  8002f6:	0186873b          	addw	a4,a3,s8
  8002fa:	0017171b          	slliw	a4,a4,0x1
  8002fe:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  800300:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  800304:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  800306:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  80030a:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  80030e:	fed870e3          	bgeu	a6,a3,8002ee <vprintfmt+0xf0>
            if (width < 0)
  800312:	f40ddce3          	bgez	s11,80026a <vprintfmt+0x6c>
                width = precision, precision = -1;
  800316:	8de2                	mv	s11,s8
  800318:	5c7d                	li	s8,-1
  80031a:	bf81                	j	80026a <vprintfmt+0x6c>
            if (width < 0)
  80031c:	fffdc693          	not	a3,s11
  800320:	96fd                	srai	a3,a3,0x3f
  800322:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  800326:	00144603          	lbu	a2,1(s0)
  80032a:	2d81                	sext.w	s11,s11
  80032c:	846a                	mv	s0,s10
            goto reswitch;
  80032e:	bf35                	j	80026a <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  800330:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  800334:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  800338:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  80033a:	846a                	mv	s0,s10
            goto process_precision;
  80033c:	bfd9                	j	800312 <vprintfmt+0x114>
    if (lflag >= 2) {
  80033e:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800340:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800344:	01174463          	blt	a4,a7,80034c <vprintfmt+0x14e>
    else if (lflag) {
  800348:	1a088e63          	beqz	a7,800504 <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  80034c:	000a3603          	ld	a2,0(s4)
  800350:	46c1                	li	a3,16
  800352:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  800354:	2781                	sext.w	a5,a5
  800356:	876e                	mv	a4,s11
  800358:	85a6                	mv	a1,s1
  80035a:	854a                	mv	a0,s2
  80035c:	e37ff0ef          	jal	ra,800192 <printnum>
            break;
  800360:	bde1                	j	800238 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  800362:	000a2503          	lw	a0,0(s4)
  800366:	85a6                	mv	a1,s1
  800368:	0a21                	addi	s4,s4,8
  80036a:	9902                	jalr	s2
            break;
  80036c:	b5f1                	j	800238 <vprintfmt+0x3a>
    if (lflag >= 2) {
  80036e:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800370:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800374:	01174463          	blt	a4,a7,80037c <vprintfmt+0x17e>
    else if (lflag) {
  800378:	18088163          	beqz	a7,8004fa <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  80037c:	000a3603          	ld	a2,0(s4)
  800380:	46a9                	li	a3,10
  800382:	8a2e                	mv	s4,a1
  800384:	bfc1                	j	800354 <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  800386:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  80038a:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  80038c:	846a                	mv	s0,s10
            goto reswitch;
  80038e:	bdf1                	j	80026a <vprintfmt+0x6c>
            putch(ch, putdat);
  800390:	85a6                	mv	a1,s1
  800392:	02500513          	li	a0,37
  800396:	9902                	jalr	s2
            break;
  800398:	b545                	j	800238 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  80039a:	00144603          	lbu	a2,1(s0)
            lflag ++;
  80039e:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  8003a0:	846a                	mv	s0,s10
            goto reswitch;
  8003a2:	b5e1                	j	80026a <vprintfmt+0x6c>
    if (lflag >= 2) {
  8003a4:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8003a6:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  8003aa:	01174463          	blt	a4,a7,8003b2 <vprintfmt+0x1b4>
    else if (lflag) {
  8003ae:	14088163          	beqz	a7,8004f0 <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  8003b2:	000a3603          	ld	a2,0(s4)
  8003b6:	46a1                	li	a3,8
  8003b8:	8a2e                	mv	s4,a1
  8003ba:	bf69                	j	800354 <vprintfmt+0x156>
            putch('0', putdat);
  8003bc:	03000513          	li	a0,48
  8003c0:	85a6                	mv	a1,s1
  8003c2:	e03e                	sd	a5,0(sp)
  8003c4:	9902                	jalr	s2
            putch('x', putdat);
  8003c6:	85a6                	mv	a1,s1
  8003c8:	07800513          	li	a0,120
  8003cc:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8003ce:	0a21                	addi	s4,s4,8
            goto number;
  8003d0:	6782                	ld	a5,0(sp)
  8003d2:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8003d4:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  8003d8:	bfb5                	j	800354 <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003da:	000a3403          	ld	s0,0(s4)
  8003de:	008a0713          	addi	a4,s4,8
  8003e2:	e03a                	sd	a4,0(sp)
  8003e4:	14040263          	beqz	s0,800528 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  8003e8:	0fb05763          	blez	s11,8004d6 <vprintfmt+0x2d8>
  8003ec:	02d00693          	li	a3,45
  8003f0:	0cd79163          	bne	a5,a3,8004b2 <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003f4:	00044783          	lbu	a5,0(s0)
  8003f8:	0007851b          	sext.w	a0,a5
  8003fc:	cf85                	beqz	a5,800434 <vprintfmt+0x236>
  8003fe:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  800402:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800406:	000c4563          	bltz	s8,800410 <vprintfmt+0x212>
  80040a:	3c7d                	addiw	s8,s8,-1
  80040c:	036c0263          	beq	s8,s6,800430 <vprintfmt+0x232>
                    putch('?', putdat);
  800410:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  800412:	0e0c8e63          	beqz	s9,80050e <vprintfmt+0x310>
  800416:	3781                	addiw	a5,a5,-32
  800418:	0ef47b63          	bgeu	s0,a5,80050e <vprintfmt+0x310>
                    putch('?', putdat);
  80041c:	03f00513          	li	a0,63
  800420:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800422:	000a4783          	lbu	a5,0(s4)
  800426:	3dfd                	addiw	s11,s11,-1
  800428:	0a05                	addi	s4,s4,1
  80042a:	0007851b          	sext.w	a0,a5
  80042e:	ffe1                	bnez	a5,800406 <vprintfmt+0x208>
            for (; width > 0; width --) {
  800430:	01b05963          	blez	s11,800442 <vprintfmt+0x244>
  800434:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  800436:	85a6                	mv	a1,s1
  800438:	02000513          	li	a0,32
  80043c:	9902                	jalr	s2
            for (; width > 0; width --) {
  80043e:	fe0d9be3          	bnez	s11,800434 <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  800442:	6a02                	ld	s4,0(sp)
  800444:	bbd5                	j	800238 <vprintfmt+0x3a>
    if (lflag >= 2) {
  800446:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800448:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  80044c:	01174463          	blt	a4,a7,800454 <vprintfmt+0x256>
    else if (lflag) {
  800450:	08088d63          	beqz	a7,8004ea <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  800454:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  800458:	0a044d63          	bltz	s0,800512 <vprintfmt+0x314>
            num = getint(&ap, lflag);
  80045c:	8622                	mv	a2,s0
  80045e:	8a66                	mv	s4,s9
  800460:	46a9                	li	a3,10
  800462:	bdcd                	j	800354 <vprintfmt+0x156>
            err = va_arg(ap, int);
  800464:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800468:	4761                	li	a4,24
            err = va_arg(ap, int);
  80046a:	0a21                	addi	s4,s4,8
            if (err < 0) {
  80046c:	41f7d69b          	sraiw	a3,a5,0x1f
  800470:	8fb5                	xor	a5,a5,a3
  800472:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800476:	02d74163          	blt	a4,a3,800498 <vprintfmt+0x29a>
  80047a:	00369793          	slli	a5,a3,0x3
  80047e:	97de                	add	a5,a5,s7
  800480:	639c                	ld	a5,0(a5)
  800482:	cb99                	beqz	a5,800498 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  800484:	86be                	mv	a3,a5
  800486:	00000617          	auipc	a2,0x0
  80048a:	2b260613          	addi	a2,a2,690 # 800738 <main+0x114>
  80048e:	85a6                	mv	a1,s1
  800490:	854a                	mv	a0,s2
  800492:	0ce000ef          	jal	ra,800560 <printfmt>
  800496:	b34d                	j	800238 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  800498:	00000617          	auipc	a2,0x0
  80049c:	29060613          	addi	a2,a2,656 # 800728 <main+0x104>
  8004a0:	85a6                	mv	a1,s1
  8004a2:	854a                	mv	a0,s2
  8004a4:	0bc000ef          	jal	ra,800560 <printfmt>
  8004a8:	bb41                	j	800238 <vprintfmt+0x3a>
                p = "(null)";
  8004aa:	00000417          	auipc	s0,0x0
  8004ae:	27640413          	addi	s0,s0,630 # 800720 <main+0xfc>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004b2:	85e2                	mv	a1,s8
  8004b4:	8522                	mv	a0,s0
  8004b6:	e43e                	sd	a5,8(sp)
  8004b8:	0c8000ef          	jal	ra,800580 <strnlen>
  8004bc:	40ad8dbb          	subw	s11,s11,a0
  8004c0:	01b05b63          	blez	s11,8004d6 <vprintfmt+0x2d8>
                    putch(padc, putdat);
  8004c4:	67a2                	ld	a5,8(sp)
  8004c6:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004ca:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  8004cc:	85a6                	mv	a1,s1
  8004ce:	8552                	mv	a0,s4
  8004d0:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004d2:	fe0d9ce3          	bnez	s11,8004ca <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004d6:	00044783          	lbu	a5,0(s0)
  8004da:	00140a13          	addi	s4,s0,1
  8004de:	0007851b          	sext.w	a0,a5
  8004e2:	d3a5                	beqz	a5,800442 <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  8004e4:	05e00413          	li	s0,94
  8004e8:	bf39                	j	800406 <vprintfmt+0x208>
        return va_arg(*ap, int);
  8004ea:	000a2403          	lw	s0,0(s4)
  8004ee:	b7ad                	j	800458 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  8004f0:	000a6603          	lwu	a2,0(s4)
  8004f4:	46a1                	li	a3,8
  8004f6:	8a2e                	mv	s4,a1
  8004f8:	bdb1                	j	800354 <vprintfmt+0x156>
  8004fa:	000a6603          	lwu	a2,0(s4)
  8004fe:	46a9                	li	a3,10
  800500:	8a2e                	mv	s4,a1
  800502:	bd89                	j	800354 <vprintfmt+0x156>
  800504:	000a6603          	lwu	a2,0(s4)
  800508:	46c1                	li	a3,16
  80050a:	8a2e                	mv	s4,a1
  80050c:	b5a1                	j	800354 <vprintfmt+0x156>
                    putch(ch, putdat);
  80050e:	9902                	jalr	s2
  800510:	bf09                	j	800422 <vprintfmt+0x224>
                putch('-', putdat);
  800512:	85a6                	mv	a1,s1
  800514:	02d00513          	li	a0,45
  800518:	e03e                	sd	a5,0(sp)
  80051a:	9902                	jalr	s2
                num = -(long long)num;
  80051c:	6782                	ld	a5,0(sp)
  80051e:	8a66                	mv	s4,s9
  800520:	40800633          	neg	a2,s0
  800524:	46a9                	li	a3,10
  800526:	b53d                	j	800354 <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  800528:	03b05163          	blez	s11,80054a <vprintfmt+0x34c>
  80052c:	02d00693          	li	a3,45
  800530:	f6d79de3          	bne	a5,a3,8004aa <vprintfmt+0x2ac>
                p = "(null)";
  800534:	00000417          	auipc	s0,0x0
  800538:	1ec40413          	addi	s0,s0,492 # 800720 <main+0xfc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80053c:	02800793          	li	a5,40
  800540:	02800513          	li	a0,40
  800544:	00140a13          	addi	s4,s0,1
  800548:	bd6d                	j	800402 <vprintfmt+0x204>
  80054a:	00000a17          	auipc	s4,0x0
  80054e:	1d7a0a13          	addi	s4,s4,471 # 800721 <main+0xfd>
  800552:	02800513          	li	a0,40
  800556:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  80055a:	05e00413          	li	s0,94
  80055e:	b565                	j	800406 <vprintfmt+0x208>

0000000000800560 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800560:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  800562:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800566:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800568:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80056a:	ec06                	sd	ra,24(sp)
  80056c:	f83a                	sd	a4,48(sp)
  80056e:	fc3e                	sd	a5,56(sp)
  800570:	e0c2                	sd	a6,64(sp)
  800572:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  800574:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800576:	c89ff0ef          	jal	ra,8001fe <vprintfmt>
}
  80057a:	60e2                	ld	ra,24(sp)
  80057c:	6161                	addi	sp,sp,80
  80057e:	8082                	ret

0000000000800580 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  800580:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  800582:	e589                	bnez	a1,80058c <strnlen+0xc>
  800584:	a811                	j	800598 <strnlen+0x18>
        cnt ++;
  800586:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800588:	00f58863          	beq	a1,a5,800598 <strnlen+0x18>
  80058c:	00f50733          	add	a4,a0,a5
  800590:	00074703          	lbu	a4,0(a4)
  800594:	fb6d                	bnez	a4,800586 <strnlen+0x6>
  800596:	85be                	mv	a1,a5
    }
    return cnt;
}
  800598:	852e                	mv	a0,a1
  80059a:	8082                	ret

000000000080059c <do_yield>:
#include <ulib.h>
#include <stdio.h>

void
do_yield(void) {
  80059c:	1141                	addi	sp,sp,-16
  80059e:	e406                	sd	ra,8(sp)
    yield();
  8005a0:	be1ff0ef          	jal	ra,800180 <yield>
    yield();
  8005a4:	bddff0ef          	jal	ra,800180 <yield>
    yield();
  8005a8:	bd9ff0ef          	jal	ra,800180 <yield>
    yield();
  8005ac:	bd5ff0ef          	jal	ra,800180 <yield>
    yield();
  8005b0:	bd1ff0ef          	jal	ra,800180 <yield>
    yield();
}
  8005b4:	60a2                	ld	ra,8(sp)
  8005b6:	0141                	addi	sp,sp,16
    yield();
  8005b8:	b6e1                	j	800180 <yield>

00000000008005ba <loop>:

int parent, pid1, pid2;

void
loop(void) {
  8005ba:	1141                	addi	sp,sp,-16
    cprintf("child 1.\n");
  8005bc:	00000517          	auipc	a0,0x0
  8005c0:	46450513          	addi	a0,a0,1124 # 800a20 <error_string+0xc8>
loop(void) {
  8005c4:	e406                	sd	ra,8(sp)
    cprintf("child 1.\n");
  8005c6:	addff0ef          	jal	ra,8000a2 <cprintf>
    while (1);
  8005ca:	a001                	j	8005ca <loop+0x10>

00000000008005cc <work>:
}

void
work(void) {
  8005cc:	1141                	addi	sp,sp,-16
    cprintf("child 2.\n");
  8005ce:	00000517          	auipc	a0,0x0
  8005d2:	46250513          	addi	a0,a0,1122 # 800a30 <error_string+0xd8>
work(void) {
  8005d6:	e406                	sd	ra,8(sp)
    cprintf("child 2.\n");
  8005d8:	acbff0ef          	jal	ra,8000a2 <cprintf>
    do_yield();
  8005dc:	fc1ff0ef          	jal	ra,80059c <do_yield>
    if (kill(parent) == 0) {
  8005e0:	00001517          	auipc	a0,0x1
  8005e4:	a2052503          	lw	a0,-1504(a0) # 801000 <parent>
  8005e8:	b9bff0ef          	jal	ra,800182 <kill>
  8005ec:	e105                	bnez	a0,80060c <work+0x40>
        cprintf("kill parent ok.\n");
  8005ee:	00000517          	auipc	a0,0x0
  8005f2:	45250513          	addi	a0,a0,1106 # 800a40 <error_string+0xe8>
  8005f6:	aadff0ef          	jal	ra,8000a2 <cprintf>
        do_yield();
  8005fa:	fa3ff0ef          	jal	ra,80059c <do_yield>
        if (kill(pid1) == 0) {
  8005fe:	00001517          	auipc	a0,0x1
  800602:	a0652503          	lw	a0,-1530(a0) # 801004 <pid1>
  800606:	b7dff0ef          	jal	ra,800182 <kill>
  80060a:	c501                	beqz	a0,800612 <work+0x46>
            cprintf("kill child1 ok.\n");
            exit(0);
        }
    }
    exit(-1);
  80060c:	557d                	li	a0,-1
  80060e:	b59ff0ef          	jal	ra,800166 <exit>
            cprintf("kill child1 ok.\n");
  800612:	00000517          	auipc	a0,0x0
  800616:	44650513          	addi	a0,a0,1094 # 800a58 <error_string+0x100>
  80061a:	a89ff0ef          	jal	ra,8000a2 <cprintf>
            exit(0);
  80061e:	4501                	li	a0,0
  800620:	b47ff0ef          	jal	ra,800166 <exit>

0000000000800624 <main>:
}

int
main(void) {
  800624:	1141                	addi	sp,sp,-16
  800626:	e406                	sd	ra,8(sp)
  800628:	e022                	sd	s0,0(sp)
    parent = getpid();
  80062a:	b5bff0ef          	jal	ra,800184 <getpid>
  80062e:	00001797          	auipc	a5,0x1
  800632:	9ca7a923          	sw	a0,-1582(a5) # 801000 <parent>
    if ((pid1 = fork()) == 0) {
  800636:	00001417          	auipc	s0,0x1
  80063a:	9ce40413          	addi	s0,s0,-1586 # 801004 <pid1>
  80063e:	b3fff0ef          	jal	ra,80017c <fork>
  800642:	c008                	sw	a0,0(s0)
  800644:	c13d                	beqz	a0,8006aa <main+0x86>
        loop();
    }

    assert(pid1 > 0);
  800646:	04a05263          	blez	a0,80068a <main+0x66>

    if ((pid2 = fork()) == 0) {
  80064a:	b33ff0ef          	jal	ra,80017c <fork>
  80064e:	00001797          	auipc	a5,0x1
  800652:	9aa7ad23          	sw	a0,-1606(a5) # 801008 <pid2>
  800656:	c93d                	beqz	a0,8006cc <main+0xa8>
        work();
    }
    if (pid2 > 0) {
  800658:	04a05b63          	blez	a0,8006ae <main+0x8a>
        cprintf("wait child 1.\n");
  80065c:	00000517          	auipc	a0,0x0
  800660:	44c50513          	addi	a0,a0,1100 # 800aa8 <error_string+0x150>
  800664:	a3fff0ef          	jal	ra,8000a2 <cprintf>
        waitpid(pid1, NULL);
  800668:	4008                	lw	a0,0(s0)
  80066a:	4581                	li	a1,0
  80066c:	b13ff0ef          	jal	ra,80017e <waitpid>
        panic("waitpid %d returns\n", pid1);
  800670:	4014                	lw	a3,0(s0)
  800672:	00000617          	auipc	a2,0x0
  800676:	44660613          	addi	a2,a2,1094 # 800ab8 <error_string+0x160>
  80067a:	03400593          	li	a1,52
  80067e:	00000517          	auipc	a0,0x0
  800682:	41a50513          	addi	a0,a0,1050 # 800a98 <error_string+0x140>
  800686:	9a1ff0ef          	jal	ra,800026 <__panic>
    assert(pid1 > 0);
  80068a:	00000697          	auipc	a3,0x0
  80068e:	3e668693          	addi	a3,a3,998 # 800a70 <error_string+0x118>
  800692:	00000617          	auipc	a2,0x0
  800696:	3ee60613          	addi	a2,a2,1006 # 800a80 <error_string+0x128>
  80069a:	02c00593          	li	a1,44
  80069e:	00000517          	auipc	a0,0x0
  8006a2:	3fa50513          	addi	a0,a0,1018 # 800a98 <error_string+0x140>
  8006a6:	981ff0ef          	jal	ra,800026 <__panic>
        loop();
  8006aa:	f11ff0ef          	jal	ra,8005ba <loop>
    }
    else {
        kill(pid1);
  8006ae:	4008                	lw	a0,0(s0)
  8006b0:	ad3ff0ef          	jal	ra,800182 <kill>
    }
    panic("FAIL: T.T\n");
  8006b4:	00000617          	auipc	a2,0x0
  8006b8:	41c60613          	addi	a2,a2,1052 # 800ad0 <error_string+0x178>
  8006bc:	03900593          	li	a1,57
  8006c0:	00000517          	auipc	a0,0x0
  8006c4:	3d850513          	addi	a0,a0,984 # 800a98 <error_string+0x140>
  8006c8:	95fff0ef          	jal	ra,800026 <__panic>
        work();
  8006cc:	f01ff0ef          	jal	ra,8005cc <work>
