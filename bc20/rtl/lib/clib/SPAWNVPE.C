/* opts: -O -Z */
/* SPAWNVPE.C: spawnvpe() */
#include <stdio.h>
#include <process.h>
#include <_process.h>
#include <errno.h>

int spawnvpe(int mode, char *path, char *argv[], char **envp)	/* finds a program in PATH and runs it with the arguments argv and environment envp: its exit code, or -1 */
{
	switch (mode) {
	case P_WAIT:
		return _LoadProg(_spawn, path, argv, envp, 1);
	case P_OVERLAY:
		return _LoadProg(_exec, path, argv, envp, 1);
	default:
		errno = EINVAL;
		return -1;
	}
}
