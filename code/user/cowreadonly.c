#include <error.h>
#include <stdio.h>
#include <ulib.h>

static const unsigned char readonly_page[4096]
    __attribute__((aligned(4096))) = { 0x5A };

int
main(void)
{
    int child = fork();
    assert(child >= 0);
    if (child == 0)
    {
        // 用真实的机器写指令检查页权限，避免 C 编译器优化 const 写入。
        asm volatile("sb zero, 0(%0)" :: "r"(readonly_page) : "memory");
        panic("write to read-only page unexpectedly returned");
    }

    int status;
    assert(waitpid(child, &status) == 0);
    assert(status == -E_FAULT);
    unsigned char value = *(const volatile unsigned char *)readonly_page;
    assert(value == 0x5A);
    cprintf("cowreadonly pass.\n");
    return 0;
}
