/* opts: -B -Tm2 -O -Z */
/* PARSFNM.C: parsfnm() */
#include <dos.h>
#include <_clib4.h>

/* parses a file name in cmdline into fcb, with DOS's option bits opt; what follows the name, or NULL when the drive is not valid */
char *parsfnm(const char *cmdline, struct fcb *fcb, int opt)
{
#if LDATA
	asm	push	ds
#else
	_ES = _DS;
#endif
	asm	LDS_	si, cmdline
	asm	LES_	di, fcb
	asm	mov	al, byte ptr opt
	asm	mov	ah, 29h
	asm	int	21h
	POP_DS
	asm	cmp	al, 0FFh
	asm	jne	parsed
	return 0;
parsed:
#if LDATA
	_ES = FP_SEG(cmdline);
	return (char _es *)_SI;
#else
	return (char *)_SI;
#endif
}
