/* FPUWIN.H: the Numeric Processor window (FPUWIN.C) */
#ifndef FPUWIN_H
#define FPUWIN_H

#include "WINDOWS.H"

/* ---- FPUWIN.C */
int far pascal openCoprocessorWindow(place *size);		/* SIZE 0: the usual one. 0 when there is no
							   coprocessor or no memory */
#ifdef BC30
void far pascal selectCoprocessorLine(window *w, int pane, int line);
#endif
int far pascal setTag(int n, int what);				/* of ST(N). TS_READ: gives its tag, TAG_;
							   the others change it, and give 0 */
#define TAG_VALID	0		/* as the 8087 has them */
#define TAG_ZERO	1
#define TAG_SPECIAL	2
#define TAG_EMPTY	3
#define TS_READ		0
#define TS_VALID	(TAG_VALID + 1)	/* valid or zero: that depends on the number that is there */
#define TS_ZERO		(TAG_ZERO + 1)
#define TS_EMPTY	(TAG_EMPTY + 1)
#ifdef BC30
char * far registerLineText(int n);			/* the lines of its panes, from 1 on */
char * far describeControlValue(int n);
char * far describeStatusValue(int n);
#endif

#endif
