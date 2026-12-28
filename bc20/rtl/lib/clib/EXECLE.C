/* opts: -O -Z */
/* EXECLE.C: execle(), which replaces the program with another */
#include <stdio.h>
#include <process.h>
#include <_process.h>

/* runs a program: arguments listed in the call, with its own environment; gives -1 if it cannot */
int execle(char *path, char *arg0, ...)
{
    char **arg;

    for (arg = &arg0; *arg++; ) ;      /* the environment comes after the NULL */
    return _LoadProg(_exec, path, &arg0, (char **)*arg, 0);
}
