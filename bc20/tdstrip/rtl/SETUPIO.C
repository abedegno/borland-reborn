/* opts: -O -Z -k- */
/* SETUPIO.C: _setupio(), which the startup code calls to give stdin and stdout their buffers */
#include <stdio.h>
#include <io.h>

void near _setupio(void)	/* buffers stdin and stdout: by the line, or not at all for output, on a terminal */
{
	if (!isatty(stdin->fd))
		stdin->flags &= ~_F_TERM;
	setvbuf(stdin, NULL, stdin->flags & _F_TERM ? _IOLBF : _IOFBF, BUFSIZ);
	if (!isatty(stdout->fd))
		stdout->flags &= ~_F_TERM;
	setvbuf(stdout, NULL, stdout->flags & _F_TERM ? _IONBF : _IOFBF, BUFSIZ);
}
