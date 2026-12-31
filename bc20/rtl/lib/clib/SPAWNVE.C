/* opts: -O -Z */
/* SPAWNVE.C: spawnve() */
#include <stdio.h>
#include <process.h>
#include <_process.h>
#include <errno.h>

int spawnve(int mode, char *path, char *argv[], char **envp)	/* runs a program with the arguments argv and environment envp: its exit code, or -1 */
{
	switch (mode) {
	case P_WAIT:
		return _LoadProg(_spawn, path, argv, envp, 0);
	case P_OVERLAY:
		return _LoadProg(_exec, path, argv, envp, 0);
	default:
		errno = EINVAL;
		return -1;
	}
}
