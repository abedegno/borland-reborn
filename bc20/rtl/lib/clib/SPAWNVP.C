/* opts: -O -Z */
/* SPAWNVP.C: spawnvp() */
#include <stdio.h>
#include <process.h>
#include <_process.h>
#include <errno.h>

int spawnvp(int mode, char *path, char *argv[])	/* finds a program in PATH and runs it with the arguments argv: its exit code, or -1 */
{
	switch (mode) {
	case P_WAIT:
		return _LoadProg(_spawn, path, argv, NULL, 1);
	case P_OVERLAY:
		return _LoadProg(_exec, path, argv, NULL, 1);
	default:
		errno = EINVAL;
		return -1;
	}
}
