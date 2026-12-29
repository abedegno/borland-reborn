/* OVERWIN.H: the Overlays window, and counting how often each overlay is loaded: OVERWIN.C (ovr081) */
#ifndef OVERWIN_H
#define OVERWIN_H

#include "WINDOWS.H"

int far pascal openOverlayWindow(place *size);	/* 0376 */
void far pascal noteTheOverlay(unsigned segment);	/* 0512: an overlay has come into memory */
void far zeroTheOverlayCounts(void);	/* 0542 */
void far resetOverlays(void);		/* 0573: and closes the window */
void far pascal refreshTheOverlays(window *w);	/* 06A9 */
void far pascal writeOverlayLoads(int file);	/* 06EA: into a file .tfs */
int far pascal readTheOverlayCounts(int file);	/* 074A: 1 when something was wrong */
void far pascal printOverlays(window *w);	/* 09A4 */
extern char staleOverlays;		/* 709Ch: the window has to find its lines anew */

#define NO_OVERLAYS	17		/* errors: "Program does not have overlays" */

#endif
