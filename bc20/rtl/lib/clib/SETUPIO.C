/* opts: -B -O -Z -k- */
/* opts30: -B -O1 -k- */
/* SETUPIO.C: _setupio(), which the startup code calls to give stdin and stdout their buffers */
#include <stdio.h>
#include <io.h>
#ifdef BC30
extern unsigned _nfile, _openfd[];
#endif

void near _setupio(void)	/* buffers stdin and stdout: by the line, or not at all for output, on a terminal */
{
#ifndef _RTLDLL                         /* the DLL has the streams */
#ifdef BC30
	unsigned i;

	for (i = 5; i < _nfile; i++) {		/* the others are closed; 2.0 sets that in FILES.C */
		_openfd[i] = 0;
		_streams[i].fd = -1;
		_streams[i].token = (short)&_streams[i];
	}
#endif
	if (!isatty(stdin->fd))
		stdin->flags &= ~_F_TERM;
	setvbuf(stdin, NULL, stdin->flags & _F_TERM ? _IOLBF : _IOFBF, BUFSIZ);
	if (!isatty(stdout->fd))
		stdout->flags &= ~_F_TERM;
	setvbuf(stdout, NULL, stdout->flags & _F_TERM ? _IONBF : _IOFBF, BUFSIZ);
#endif
}

/* match: "#pragma startup _setupio 2" makes the same record, but with a far fixup for the
 * address; the library's has a near one, so its record was written by hand. */
asm _INIT_	segment word public 'INITDATA'
asm	db	0		/* a near function */
asm	db	2		/* its priority */
asm	dw	offset __setupio
asm	dw	0
asm _INIT_	ends
