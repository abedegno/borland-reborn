/* opts: -B -O -Z -k- */
/* SETUPIO.C: _setupio(), which the startup code calls to give stdin and stdout their buffers. */
#include <io.h>
#include "_clib2.h"

void near _setupio(void)	/* buffers stdin and stdout: by the line, or not at all for output, on a terminal */
{
	if (!isatty(stdin->fd))
		stdin->flags &= ~_F_TERM;
	setvbuf(stdin, NULL, stdin->flags & _F_TERM ? _IOLBF : _IOFBF, BUFSIZ);
	if (!isatty(stdout->fd))
		stdout->flags &= ~_F_TERM;
	setvbuf(stdout, NULL, stdout->flags & _F_TERM ? _IONBF : _IOFBF, BUFSIZ);
}

/* match: "#pragma startup _setupio 2" makes the same record, but with a far fixup for the
 * address; the library's has a near one, so its record was written by hand. */
asm _INIT_	segment word public 'INITDATA'
asm	db	0		/* a near function */
asm	db	2		/* its priority */
asm	dw	offset __setupio
asm	dw	0
asm _INIT_	ends
