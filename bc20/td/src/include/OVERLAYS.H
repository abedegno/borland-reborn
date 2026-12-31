/* OVERLAYS.H: the program's overlays (OVERLAYS.C) */
#ifndef OVERLAYS_H
#define OVERLAYS_H

#include "SYMTAB.H"

/* ---- the program's overlays (OVERLAYS.C). Each has a stub, a segment that stays, whose word at 0 is
   overlayInstruction. A debugger's address for code in an overlay has the segment of the stub */
#define STUB_RETURN	2		/* offsets in a stub: where to go on in the overlay after a call from it */
#define STUB_LOADED	0x10		/* the segment that the overlay is in now, or 0 */
void far pascal plantHookHere(void far *hook);
int far pascal adjustSegment(unsigned *segment);
void far pascal toStubAddress(address *at);
void far pascal codeToStubSegment(address *at);
int far pascal inStub(unsigned segment);
#ifdef PROFILER
void far findOverlays(void);		/* only whether the program has overlays: sets withOverlays */
#endif
void far lookForOverlayNames(void);
#ifndef TDW
int far pascal compareInOverlayCode(address *at, segmentRecord far *s);
#endif
void far stubCodeOffset(address *at);
int far atMovableEntry(address *at);
void far overlayHook(void);	/* the overlay manager calls it when it has loaded an overlay, or let one go */
void far pascal behindStub(address *at, int flow);
extern unsigned overlayInstruction;		/* INT 3Fh, or the program's own number: the first word of a stub */
void far pascal setMonitorOverlayHook(void far *pointer);	/* plantHookHere() when TD386 runs */

#endif
