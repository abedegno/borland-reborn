/* opts: -O -Z */
/* SYSTEM.C: system() */
#include <errno.h>
#include <dos.h>
#include <stdlib.h>
#include <_process.h>
#include <string.h>

#ifdef BC30
char *_stpcpy(char *dest, const char *src);
#define stpcpy	_stpcpy		/* the library's own name for it */
#endif

int system(const char *command)	/* runs command with COMMAND.COM: 0, or -1; for NULL, whether there is a COMMAND.COM */
{
	register char *cmd;
	int len;
	register char *env;
	void *block;
	char *comspec;
	int ret;

	if (command == NULL) {
		if ((comspec = getenv("COMSPEC")) == NULL) {
			errno = ENOENT;
			return 0;
		}
		return 1;
	}
	if ((comspec = getenv("COMSPEC")) == NULL) {
		errno = ENOENT;
		return -1;
	}
	len = strlen(command) + 5;	/* its length byte, "/c " and '\r' */
	if (len > 128) {
		errno = E2BIG;
		return -1;
	}
	if ((cmd = malloc(len)) == NULL) {
		errno = ENOMEM;
		return -1;
	}
	if (len == 5) {			/* no command: an interactive COMMAND.COM */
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
	ret = _spawn(comspec, cmd, env);
	free(block);
	free(cmd);
	return ret == -1 ? -1 : 0;
}
