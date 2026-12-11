/* padtest workload: a small program for BCCX and TLINKX (tools/padtest.py --workload) */
#include <stdio.h>
#include <string.h>

static char buf[64];

int main(void)
{
    int i, sum = 0;
    for (i = 1; i <= 10; i++)
        sum += i * i;
    strcpy(buf, "TKERNEL");
    printf("%s %d %ld\n", buf, sum, 70000L * 3);
    return 0;
}
