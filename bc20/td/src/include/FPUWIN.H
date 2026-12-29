/* FPUWIN.H: the Numeric Processor window (FPUWIN.C, ovr178 and ovr179) */
#ifndef FPUWIN_H
#define FPUWIN_H

#include "WINDOWS.H"

/* ---- FPUWIN.C (ovr178 and ovr179) */
int far pascal openCoprocessorWindow(place *size);		/* ovr178_0084: SIZE 0: the usual one. 0 when there is no
							   coprocessor or no memory */
int far pascal setTag(int n, int what);				/* ovr178_033E: of ST(N). TS_READ: gives its tag, TAG_;
							   the others change it, and give 0 */
#define TAG_VALID	0		/* as the 8087 has them */
#define TAG_ZERO	1
#define TAG_SPECIAL	2
#define TAG_EMPTY	3
#define TS_READ		0
#define TS_VALID	(TAG_VALID + 1)	/* valid or zero: that depends on the number that is there */
#define TS_ZERO		(TAG_ZERO + 1)
#define TS_EMPTY	(TAG_EMPTY + 1)

#endif
