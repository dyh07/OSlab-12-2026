#include <stdio.h>
#include <ulib.h>

#define PAGE_SIZE 4096

// 把数据、退出码和退出后再写的变量放在不同页。
static volatile int data[2][PAGE_SIZE / sizeof(int)]
    __attribute__((aligned(PAGE_SIZE)));
static int status_page[PAGE_SIZE / sizeof(int)]
    __attribute__((aligned(PAGE_SIZE)));
static volatile int last_owner[PAGE_SIZE / sizeof(int)]
    __attribute__((aligned(PAGE_SIZE)));

int
main(void)
{
    data[0][0] = 11;
    data[1][0] = 22;
    last_owner[0] = 33;
    status_page[0] = -1;

    int child = fork();
    assert(child >= 0);
    if (child == 0)
    {
        // 父进程无论何时写入，子进程看到的初始值都相同。
        assert(data[0][0] == 11);
        data[1][0] = 44;
        assert(data[1][0] == 44);
        assert(last_owner[0] == 33);
        exit(37);
    }

    // 再次 fork，覆盖父进程已经含 COW PTE 的情况。
    int observer = fork();
    assert(observer >= 0);
    if (observer == 0)
    {
        assert(data[0][0] == 11 && data[1][0] == 22);
        assert(status_page[0] == -1);
        // 持有一份映射，父进程可以在 waitpid 写回后回收本进程。
        for (;;)
            yield();
    }

    data[0][0] = 55;
    assert(waitpid(child, &status_page[0]) == 0);
    assert(status_page[0] == 37);
    assert(data[0][0] == 55 && data[1][0] == 22);

    assert(kill(observer) == 0);
    assert(waitpid(observer, &status_page[0]) == 0);

    // 子进程都已退出，该页仅剩父进程引用。
    last_owner[0] = 66;
    assert(last_owner[0] == 66);
    cprintf("cowtest pass.\n");
    return 0;
}
