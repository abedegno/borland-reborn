/* opts: -O -Z */
/* EXECLP: replace the program with another */
#include <stdio.h>
#include <process.h>
#include <_clib1.h>

/* runs a program: arguments listed in the call, looked for in the PATH; gives -1 if it cannot */
int execlp(char *path, char *arg0, ...)
{
    return _LoadProg(_exec, path, &arg0, NULL, 1);
}
