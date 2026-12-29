/* opts: -ms -O -Z -k- -y -d */
/* GUARD.C: errors go back to the last guarded() */
#include "INSTALL.H"

int trylevel = -1;		/* the last guarded(); -1: there is none */
jmp_buf trybuffer[MAXTRY];

/* go back to the last guarded(), which then returns 1, and forget it */
int rethrow(void)
{
	register struct __jmp_buf *buffer;

	buffer = trybuffer[trylevel];
	if (trylevel != -1 && buffer->j_cs != 0xffff) {
		trylevel--;
		longjmp(buffer, 1);
	} else
		fatal(FATAL_INTERNAL);
	return 0;
}

/* forget the last guarded() */
int unguard(void)
{
	if (trylevel > -1)
		trylevel--;
	else
		fatal(FATAL_INTERNAL);
	return 0;
}
