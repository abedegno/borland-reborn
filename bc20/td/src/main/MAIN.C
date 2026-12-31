/* target: seg034 */
/* tprof: seg005 */
/* td286: seg015 */
/* td286 bc30: seg016 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg005 */
/* td bc30: seg033 */
/* MAIN.C: the first C function of the debugger. It has to be resident: it gets the buffer for the overlays, whose size the
   options -y and -ye set, and starts the overlay manager. All other options are left to CMDLINE.C */
#define _OvrInitEms	released_OvrInitEms	/* DOS.H has it as it became later: not pascal */
#include <dos.h>
#undef _OvrInitEms
#include "PROGRAM.H"
#include "GETINFO.H"
#include "CONFIG.H"
#include "TOOLS.H"

#ifdef TD286
/* no overlays, so nothing to do */
void far main(int argc, char **argv)
{
	runDebugger(argc, argv);
}
#else
int overlayPages = -1;			/* 16 KB pages of expanded memory for overlays: -ye. -1: the usual number */
#ifdef PROFILER
#define USUAL_PAGES	10
#else
#define USUAL_PAGES	12
#endif
#define USUAL_BUFFER	80		/* KB */
#define LEAST_BUFFER	20
#define MOST_BUFFER	256

#ifndef PROFILER
#define MARK		0xFEED7324L	/* in front of the handler of a debugger that is already loaded */
#endif

#ifdef PROFILER
#ifndef BC30				/* there RUNNING.C has it */
unsigned programPsp;		/* match: in Turbo Debugger it is with the other variables of PROGMEM.C; here it lies alone in memory, between
				   those of RUNNING.C and PROFTEXT.C */
#endif
#include "COLLECT.H"
#endif

/* the overlay manager (OVRMAN.ASM, OVRDETEC.ASM) */
int far pascal __OvrInit(unsigned bufferStart, unsigned bufferEnd, char far *name);	/* 0 when it went well */
int far pascal _OvrInitEms(int handle, int first, int pages);
extern unsigned char far _OVRTRAP__[2];		/* the interrupt instruction of the stubs */
extern unsigned far _EmsPages;			/* what _OvrInitEms() got */

#ifndef PROFILER
/* bug (read, not run): nothing in TD.EXE writes this mark, so a second debugger is never noticed */
int far isLoaded(void)
{
	unsigned far *handler;

	handler = *(unsigned far * far *)MK_FP(0, _OVRTRAP__[1] * 4);
	if (FP_SEG(handler) < SCREEN_MEMORY && FP_OFF(handler) >= 4 && handler[-2] == (unsigned)MARK
	 && handler[-1] == (unsigned)(MARK >> 16))
		return 1;
	return 0;
}
#endif

void far main(int argc, char **argv)
{
	register unsigned size = USUAL_BUFFER;
	int n = argc;
	char **p = argv;
	void far *buffer;

#ifndef PROFILER
	if (isLoaded()) {
		printf("Turbo Debugger is already loaded\n");
		quit(1);
	}
#endif
	while (--n && (**++p == '-' || **p == '/')) {
		register char *option = *p;

		if (option[1] == 'y' || option[1] == 'Y') {
			switch (option[2]) {
			case 'e':
				overlayPages = atol(option + 3);
				break;
			default:
				size = atol(option + 2);
				if (size < LEAST_BUFFER)
					size = LEAST_BUFFER;
				if (size > MOST_BUFFER)
					size = MOST_BUFFER;
			}
		}
	}
	buffer = farmalloc((unsigned long)size << 10);
	if (buffer) {
		if (__OvrInit(FP_SEG(buffer) + 1, FP_SEG(buffer) + (size << 6) - 2, 0L)) {
			printf("Overlay initialization failed");
			quit(1);
		}
		if (overlayPages) {
			if (overlayPages == -1)
				overlayPages = USUAL_PAGES;
			_OvrInitEms(0, 0, overlayPages);
			overlayPages = _EmsPages;
		}
	} else {
		printf("Not enough memory for %dKb overlay buffer", size);
		quit(1);
	}
#ifdef PROFILER
	ownSP = _SP;
#endif
	runDebugger(argc, argv);
}
#endif
