/* MSGCOUNT.H: Turbo Profiler 3.0 counts the messages that come to the areas which are window procedures: MSGCOUNT.C */
#ifndef MSGCOUNT_H
#define MSGCOUNT_H

#include "AREAS.H"
#include "COLLECT.H"

/* what is counted for an area is a message, by its number, or a class of them, MC_ (MSGWIN.H) with this bit: */
#define MESSAGE_CLASS	0x8000

/* the counters of messages lie behind those of the areas. timeBefore is not used there, and has these instead */
typedef struct {
	int area;			/* from 0 */
	int message;
} messageOwner;
#define AREA_OF_MESSAGE(c)	((messageOwner far *)&(c)->timeBefore)->area
#define MESSAGE_OF(c)		((messageOwner far *)&(c)->timeBefore)->message

typedef int (far *messageListVisitor)(area far *a, list *messages, int context);	/* MESSAGES: their numbers. For forEach() */

void far renewMessageAreas(void);	/* after areas have come or gone */
void far countMessageTime(unsigned long took, area far *a);	/* A is done with the last message */
void far countMessage(int message, area far *a);		/* MESSAGE has come to A */
int far chooseMessages(area far *a);	/* asks which are to be counted; 0 when nothing was changed */
int far nextMessage(void);	/* a number for runCounters[], or 0 when that was the last one */
void far firstMessage(void);	/* nextMessage() begins again */
void far nameTheMessage(char *to, unsigned message);		/* in brackets */
list ** far messageListOf(void);	/* where the present list of areas is */
int far readMessageCounts(int file);	/* 1 when something was wrong */
int far saveMessageCounts(int file);	/* 1 when it went well. It begins with: */
#define AR_MESSAGE_COUNTS	0xA000	/* empty: for readMessageCounts() */

#ifndef DEFINES_MSGCOUNT		/* match: MSGCOUNT.C does not see these, for they are not among its first entries */
void far moveMessageAreas(segmentMove *move);
void far forEachMessageList(messageListVisitor visit, int context);	/* a list for each window procedure */
void far addMessageArea(address *at, int *messages, int count);	/* COUNT messages of the area at AT are counted from now on */
int far setWindowProcedure(area far *a, int on);	/* 0, and a message, when there are no counters left */
void far forgetMessages(void);
#endif

#endif
