/* opts: -O -Z */
/* SPAWNL.C: spawnl() */
#include <stdio.h>
#include <process.h>
#include <_process.h>
#include <errno.h>

int spawnl(int mode, char *path, char *arg0, ...)	/* runs a program with these arguments: its exit code, or -1 */
{
	switch (mode) {
	case P_WAIT:
		return _LoadProg(_spawn, path, &arg0, NULL, 0);
	case P_OVERLAY:
		return _LoadProg(_exec, path, &arg0, NULL, 0);
	default:
		errno = EINVAL;
		return -1;
	}
}
