/* OVERWIN.H: the Overlays window, and counting how often each overlay is loaded: OVERWIN.C */
#ifndef OVERWIN_H
#define OVERWIN_H

#include "WINDOWS.H"

void far zeroTheOverlayCounts(void);
void far pascal noteTheOverlay(unsigned segment);	/* an overlay has come into memory */
int far pascal openOverlayWindow(place *size);
void far resetOverlays(void);		/* and closes the window */
void far pascal refreshTheOverlays(window *w);
void far pascal writeOverlayLoads(int file);	/* into a file .tfs */
int far pascal readTheOverlayCounts(int file);	/* 1 when something was wrong */
#define LOADS_BEGIN	0x6000		/* the first record. The caller of readTheOverlayCounts() has read it */
void far pascal printOverlays(window *w);
extern char staleOverlays;		/* the window has to find its lines anew */

#define NO_OVERLAYS	17		/* errors: "Program does not have overlays" */

#endif
