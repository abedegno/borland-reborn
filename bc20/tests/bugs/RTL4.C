/* A command line for a child process that is too long for DOS: RTL4 n makes n arguments of 20 letters. */
#include <stdio.h>
#include <stdlib.h>
#include <process.h>
#include <alloc.h>
int main(int argc, char **argv)
{
    static char *args[20];
    int i, n = atoi(argv[1]);
    char *p, *q;
    args[0] = "RTL1";
    for (i = 1; i <= n; i++) args[i] = "abcdefghijklmnopqrst";
    p = malloc(600);
    q = malloc(600);        /* so that a block that is in use follows the free one */
    free(p);
    printf("%d arguments, heap before %d, ", n, heapcheck());
    i = spawnv(P_WAIT, "RTL1.EXE", args);
    printf("spawnv %d, heap after %d (2: right, -1: damaged)\n", i, heapcheck());
    return argc - argc + (q == NULL);
}
