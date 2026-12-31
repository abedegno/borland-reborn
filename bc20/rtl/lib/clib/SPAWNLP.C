/* opts: -O -Z */
/* SPAWNLP.C: spawnlp() */
#include <stdio.h>
#include <process.h>
#include <_process.h>
#include <errno.h>

int spawnlp(int mode, char *path, char *arg0, ...)	/* finds a program in PATH and runs it with these arguments: its exit code, or -1 */
{
	switch (mode) {
	case P_WAIT:
		return _LoadProg(_spawn, path, &arg0, NULL, 1);
	case P_OVERLAY:
		return _LoadProg(_exec, path, &arg0, NULL, 1);
	default:
		errno = EINVAL;
		return -1;
	}
}
