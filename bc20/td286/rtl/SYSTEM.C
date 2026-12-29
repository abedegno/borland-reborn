/* opts: -mm */
/* SYSTEM.C: system() */
#include <stdlib.h>
#include <string.h>
#include <dos.h>
#include <errno.h>
#include <_process.h>
#define MAXLINE 128		/* the command line with its length byte and the return */

/* runs command with COMMAND.COM; for "" that waits for commands. 0, or -1 when it could not be tried.
   bug (read, not run): an error of _spawn() is not told */
int system(const char *command)
{
	register char *cmd, *env;
	int len;
	void *block;
	char *comspec;

	if ((comspec = getenv("COMSPEC")) == NULL) {
		errno = ENOENT;
		return -1;
	}
	len = strlen(command) + 5;	/* the length byte, "/c " and the return */
	if (len > MAXLINE || (cmd = malloc(len)) == NULL) {
		errno = ENOMEM;
		return -1;
	}
	if (len == 5) {
		cmd[0] = 0;
		cmd[1] = '\r';
	} else {
		*cmd++ = len - 2;
		*cmd++ = getswitchar();
		cmd = stpcpy(cmd, "c ");
		cmd = stpcpy(cmd, command);
		*cmd++ = '\r';
		cmd -= len;
	}
	if ((env = __DOSenv(environ, comspec, &block)) == NULL) {
		errno = ENOMEM;
		free(cmd);
		return -1;
	}
	(*_exitbuf)();
	_spawn(comspec, cmd, env);
	free(block);
	free(cmd);
	return 0;
}
