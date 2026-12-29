/* IDEWIN.H: windows on the screen */
#ifndef IDEWIN_H
#define IDEWIN_H

/* a window; the records are in a segment of their own */
struct window { char place[4], shape[4]; int unused; char border; };
extern struct window _seg *windowSeg;	/* DS:A5A8 */
extern int windowColour;		/* DS:00A0 */

#endif
