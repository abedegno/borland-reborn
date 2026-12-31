/* opts: -O -Z */
/* SPAWNV.C: spawnv() */
#include <stdio.h>
#include <process.h>
#include <_process.h>
#include <errno.h>

int spawnv(int mode, char *path, char *argv[])	/* runs a program with the arguments argv: its exit code, or -1 */
{
	switch (mode) {
	case P_WAIT:
		return _LoadProg(_spawn, path, argv, NULL, 0);
	case P_OVERLAY:
		return _LoadProg(_exec, path, argv, NULL, 0);
	default:
		errno = EINVAL;
		return -1;
	}
}
