/* MSGCOUNT.H: Turbo Profiler 3.0 counts the messages that come to the areas which are window procedures: MSGCOUNT.C */
#ifndef MSGCOUNT_H
#define MSGCOUNT_H

#include "AREAS.H"
#include "COLLECT.H"

void far countMessage(int message, area far *a);		/* MESSAGE has come to A */
void far countMessageTime(unsigned long took, area far *a);	/* and A is done with the last one */

void far moveMessageAreas(segmentMove *move);
int * far messageListOf(void);		/* where the number of the present list is */
void far forgetMessages(void);

#endif
