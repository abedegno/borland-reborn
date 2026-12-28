/* opts: -O -Z */
/* EXECL: replace the program with another */
#include <stdio.h>
#include <process.h>
#include <_clib1.h>

/* runs a program: arguments listed in the call; gives -1 if it cannot */
int execl(char *path, char *arg0, ...)
{
    return _LoadProg(_exec, path, &arg0, NULL, 0);
}
