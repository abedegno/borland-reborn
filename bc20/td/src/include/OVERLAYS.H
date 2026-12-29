/* OVERLAYS.H: the program's overlays (OVERLAYS.C, ovr152) */
#ifndef OVERLAYS_H
#define OVERLAYS_H

#include "SYMTAB.H"

/* ---- the program's overlays (OVERLAYS.C, ovr152). Each has a stub, a segment that stays, whose word at 0 is
   overlayInstruction. A debugger's address for code in an overlay has the segment of the stub */
#define STUB_RETURN	2		/* offsets in a stub: where to go on in the overlay after a call from it (inferred) */
#define STUB_LOADED	0x10		/* the segment that the overlay is in now, or 0 */
void far pascal toStubAddress(address *at);
void far pascal codeToStubSegment(address *at);
void far stubCodeOffset(address *at);
void far pascal plantHookHere(void far *hook);
void far lookForOverlayNames(void);
#ifdef PROFILER
void far findOverlays(void);		/* only whether the program has overlays: sets withOverlays */
void far zeroTheOverlayCounts(void);	/* OVERWIN.C (ovr082) */
#endif
int far atMovableEntry(address *at);
int far pascal compareInOverlayCode(address *at, segmentRecord far *s);
void far pascal behindStub(address *at, int flow);
int far pascal inStub(unsigned segment);
void far overlayHook(void);	/* the overlay manager calls it when it has loaded an overlay (inferred) */
int far pascal adjustSegment(unsigned *segment);			/* ovr152_0073 */
extern unsigned overlayInstruction;		/* 5631h: INT 3Fh, or the program's own number: the first word of a stub */
void far pascal setMonitorOverlayHook(void far *pointer);	/* plantHookHere() when TD386 runs */

#endif
