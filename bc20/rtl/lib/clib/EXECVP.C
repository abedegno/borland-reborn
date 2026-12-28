/* opts: -O -Z */
/* EXECVP.C: execvp(), which replaces the program with another */
#include <stdio.h>
#include <process.h>
#include <_process.h>

/* runs a program: arguments in an array, looked for in the PATH; gives -1 if it cannot */
int execvp(char *path, char *argv[])
{
    return _LoadProg(_exec, path, argv, NULL, 1);
}
