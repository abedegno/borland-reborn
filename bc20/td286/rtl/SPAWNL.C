/* opts: -mm */
/* SPAWNL.C: spawnl() */
#include <process.h>
#include <errno.h>
#include <_process.h>

/* runs a program with the arguments in the call: its exit code, or -1 */
int spawnl(int mode, char *path, char *arg0, ...)
{
	loader load;

	switch (mode) {
	case P_WAIT:
		load = _spawn;
		break;
	case P_OVERLAY:
		load = _exec;
		break;
	default:
		errno = EINVAL;
		return -1;
	}
	return _LoadProg(load, path, &arg0, 0, 0);
}
