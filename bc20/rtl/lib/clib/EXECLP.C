/* opts: -O -Z */
/* EXECLP.C: execlp(), which replaces the program with another */
#include <stdio.h>
#include <process.h>
#include <_process.h>

/* runs a program: arguments listed in the call, looked for in the PATH; gives -1 if it cannot */
int execlp(char *path, char *arg0, ...)
{
    return _LoadProg(_exec, path, &arg0, NULL, 1);
}
