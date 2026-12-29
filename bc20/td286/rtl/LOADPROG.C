/* opts: -mm */
/* LOADPROG.C: _LoadProg(), the work the spawn and exec functions share */
#include <stdlib.h>
#include <errno.h>
#include <_process.h>

/* finds path, in PATH too if usepath is _USEPATH, makes its command tail and environment and gives them to load. Returns what load
   returns, or -1 with errno set */
int _LoadProg(loader load, char *path, char **argv, char **envp, int usepath)
{
	register char *cmd, *env;
	void *block;
	int ret;

	if ((path = __searchpath(path, usepath | _PROGRAM)) == 0) {
		errno = ENOENT;
		return -1;
	}
	if ((cmd = __DOScmd(argv)) == 0) {
		errno = ENOMEM;
		return -1;
	}
	if (envp == 0)
		envp = environ;
	if ((env = __DOSenv(envp, path, &block)) == 0) {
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
