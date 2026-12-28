/* opts: -O -Z */
/* EXECV: replace the program with another */
#include <stdio.h>
#include <process.h>
#include <_clib1.h>

/* runs a program: arguments in an array; gives -1 if it cannot */
int execv(char *path, char *argv[])
{
    return _LoadProg(_exec, path, argv, NULL, 0);
}
