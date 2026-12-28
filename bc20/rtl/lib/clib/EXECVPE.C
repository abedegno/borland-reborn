/* opts: -O -Z */
/* EXECVPE.C: execvpe(), which replaces the program with another */
#include <stdio.h>
#include <process.h>
#include <_process.h>

/* runs a program: arguments in an array, looked for in the PATH, with its own environment; gives -1 if it cannot */
int execvpe(char *path, char *argv[], char **env)
{
    return _LoadProg(_exec, path, argv, env, 1);
}
