/* opts: -O -Z */
/* LOADPROG.C: _LoadProg(), the work the spawn and exec functions share */
#include <_process.h>
#include <stdlib.h>
#include <dos.h>
#include <errno.h>
#include <_dir.h>

/* Finds path (in PATH too if usepath is 1), makes its command tail and environment and
 * gives them to load: what load returns, or -1 with errno set. */
int near _LoadProg(loader load, char *path, char **argv, char **envp, int usepath)
{
	char *cmd, *env;
	void *block;
	int ret;

	if ((path = __searchpath(path, usepath | 2)) == NULL) {
		errno = ENOENT;
		return -1;
	}
	if ((cmd = __DOScmd(argv)) == NULL) {
		errno = ENOMEM;
		return -1;
	}
	if (envp == NULL)
		envp = environ;
	if ((env = __DOSenv(envp, path, &block)) == NULL) {
		errno = ENOMEM;
		free(cmd);
		return -1;
	}
	(*_exitbuf)();
	ret = (*load)(path, cmd, env);
	free(block);
	free(cmd);
	return ret;
}
