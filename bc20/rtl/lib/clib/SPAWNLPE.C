/* opts: -O -Z */
/* SPAWNLPE.C: spawnlpe() */
#include <stdio.h>
#include <process.h>
#include <_process.h>
#include <errno.h>

int spawnlpe(int mode, char *path, char *arg0, ...)	/* finds a program in PATH and runs it with these arguments and environment: its exit code, or -1 */
{
	char **envp;

	for (envp = &arg0; *envp++ != NULL; )	/* the environment follows the last argument */
		;
	switch (mode) {
	case P_WAIT:
		return _LoadProg(_spawn, path, &arg0, (char **)*envp, 1);
	case P_OVERLAY:
		return _LoadProg(_exec, path, &arg0, (char **)*envp, 1);
	default:
		errno = EINVAL;
		return -1;
	}
}
