/* opts: -O -Z */
/* EXECV.C: execv(), which replaces the program with another */
#include <stdio.h>
#include <process.h>
#include <_process.h>

/* runs a program: arguments in an array; gives -1 if it cannot */
int execv(char *path, char *argv[])
{
    return _LoadProg(_exec, path, argv, NULL, 0);
}
