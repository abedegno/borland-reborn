/* target: seg104 */
/* opts: -mm -p -Y -Z -d -y -B -DIDE */
/* COPYPROG.C: the evaluator's way to the memory of the debugged program, and two small functions about a program that is gone */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "DEBUGTAB.H"
#include "INSPITEM.H"
#include "IDE.H"

#define VECTORS		0x400		/* bytes that the interrupt vectors take, from 0:0 */

extern unsigned long IDE_MEMORY_LIMIT;	/* DS:C7EA */
extern char programVectors[VECTORS];	/* DS:1906: the program's, while the IDE's are set */

/* there is no program, and no symbols */
void far forgetProgram(void)
{
	DEBUG_LANGUAGE = symbolsLoaded = overlaid = 0;
}

/* copies N bytes from or to the program. What it should see as interrupt vectors is in programVectors[]; the protected-mode IDE,
   BCX, does not look after that */
void far copyProgram(void far *to, void far *from, unsigned n)
{
#ifndef BCX
	unsigned at, part;

	if (!(FP_OFF(from) & ~(VECTORS - 1)) && !(FP_SEG(from) & ~(VECTORS / 16 - 1))) {
		at = FP_SEG(from) << 4 | FP_OFF(from);
		if (at < VECTORS) {
			part = VECTORS - at;
			if (part > n) part = n;
			RTL_MEMMOVE(to, programVectors + at, part);
			FP_OFF(to) = FP_OFF(to) + part;
			FP_OFF(from) = FP_OFF(from) + part;
			n -= part;
			if (n == 0) return;
		}
	} else if (!(FP_OFF(to) & ~(VECTORS - 1)) && !(FP_SEG(to) & ~(VECTORS / 16 - 1))) {
		at = FP_SEG(from) << 4 | FP_OFF(from);		/* bug (read, not run): the place in TO is meant */
		if (at < VECTORS) {
			part = VECTORS - at;
			if (part > n) part = n;
			RTL_MEMMOVE(programVectors + at, from, part);
			FP_OFF(to) = FP_OFF(to) + part;
			FP_OFF(from) = FP_OFF(from) + part;
			n -= part;
			if (n == 0) return;
		}
	}
#endif
	asm push	ds
	asm mov	cx, n
	asm les	di, to
	asm lds	si, from
	asm cld
	asm rep	movsb
	asm pop	ds
}

/* the evaluator or the compiler has no memory: what was going on ends */
void far outOfMemoryInCompiler(void)
{
	switch (USE_STATE) {
		case 1:
		case 2:
		case 3:
			USE_STATE = 0;
			LONG_JUMP((void far *)EVALUATION_JUMP_BUFFER, -1);
		case 0:
			SET_MEMORY_LIMIT(IDE_MEMORY_LIMIT);
			REPORT_FATAL(6);
	}
}
