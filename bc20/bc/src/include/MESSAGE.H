/* MESSAGE.H: the messages that the IDE collects from the compiler, the linker and other programs */
#ifndef MESSAGE_H
#define MESSAGE_H

/* a pool as POOLS.C keeps it: the variable that holds its segment, and three words behind it */
typedef struct {
	unsigned segment;
	unsigned size;
	unsigned next;		/* the first free byte */
	unsigned freed;
} pool;

/* the groups of messages */
#define COMPILING_GROUP	1
#define LINKING_GROUP	2
#ifdef BC30
#define LIBRARIAN_GROUP	3		/* the librarian that is part of the IDE */
#define RESOURCE_GROUP	4		/* the compiler of the resources */
#endif
#define FIRST_PROGRAM	10	/* and more: "Transfer to program" 0, 1, ... */

/* what lookUpMessage() and writeMessageAsText() find */
#define NO_MESSAGE	0
#define A_MESSAGE	1
#define A_HEADING	2

#ifdef BC30
/* the variables of MESSAGE.C. Two of them are the compiler's */
#define LOGICAL_LINE	MESSAGE_LINE
#define LOGICAL_COLUMN	MESSAGE_COLUMN
#else
/* the variables of MESSAGE.C.
   The compiler puts the uninitialized variables of a file in an order that it works out from their names, not in the order of the source. Where the
   plain name would give another place, it stands for a longer one that keeps this place */
#define messageIndex		ownMessageIndexData
#define messageGroup		ideMessageGroup_
#define trackedLines		filePositions
#define messageNumber		currentMessage
#define linkLimitNumber	theLinkLimitNumber
#define messagesFull		theMessagesFullSet
#define messageFile		messageFileVariable
#define messageFunction	messageFunctionSaved
#define messagePosition	messagePositionSlot
#define linkModule		debugLinkModuleSaved
/* two that bcc/src uses by the plain name */
#define LOGICAL_LINE		reportedLine
#define DIAGNOSTIC_COUNT	reportedCount
#endif

/* in the order of 3.0's _BSS, the last one first; those of the compiler are between them */
#ifdef BC30
extern unsigned far *MESSAGE_FILE_SEGMENT;	/* where the segment of MESSAGE_FILE is, because the pool moves */
#endif
extern int countedLines;		/* messages and headings */
#ifdef BC30
extern unsigned WARNING_COUNT, ERROR_COUNT;	/* of the file that is compiled: the compiler's own */
extern int WARNINGS_OFF;
#endif
extern unsigned LOGICAL_LINE;		/* the line of a message */
#ifdef BC30
extern unsigned LOGICAL_COLUMN;
extern char far *MESSAGE_FILE;
extern char far *MAIN_FILE;
extern char near *TEXT_AFTER_MESSAGE;	/* the compiler reads on there once a message is out, when not 0 */
#endif
extern unsigned linkLimitNumber;	/* the linker's message that there are too many messages */
extern pool allMessages;		/* all messages, see MESSAGE.C */
extern unsigned messageIndex;		/* segment of the index, 0 when there is none */
extern unsigned trackedLines;		/* segment of the lines followed in an editor window, or 0 */
extern int messagesFull;		/* 1 when there is no room; the last line then says so */
#ifdef BC30
extern char far *FUNCTION_NAME_TEXT;	/* the function that the message is about, or 0 */
#endif
extern char far *linkModule;		/* the module being linked, or 0 */
extern unsigned messageFile;		/* offset of the file name that holds at the reading place, or 0 */
extern unsigned messageFunction;	/* likewise the function, or the module when linking */
extern unsigned messageGroup;		/* the group it belongs to */
extern unsigned messageNumber;		/* the number of its text */
extern unsigned messagePosition;	/* the reading place in the pool */
#ifdef BC30
extern unsigned ERROR_TOTAL;
#endif
extern int DIAGNOSTIC_COUNT;		/* errors and warnings of this run */
extern int firstWarning, firstError;	/* the message numbers below firstError are fatal */

extern void far prepareMessageText(void);
extern int far trimMessageText(unsigned long limit);
extern void far refreshMovedLines(void);
extern void far dropTracking(void);
extern void far restartMessages(int keep);
extern int far indexMessageList(void);
extern int far forgetMessages(int group, char far *file);
extern int far eraseMessage(int number);
extern int far followLines(char far *file);
extern int far writeMessageAsText(unsigned number);
extern int far lookUpMessage(unsigned number);
extern int far addHeader(int group, char far *text);
extern void far putMessage(char far *arguments, unsigned number, char far *function, unsigned line, unsigned column);
extern int far checkErrors(char far *arguments);
extern void far SHOW_FILE_IN_MESSAGES(char far *file);
extern void far showLinkModule(char far *module, int ask);
extern void far beginLinkerMessages(void);

extern char far * far groupTitle(int group);
extern char far * far formatOfMessage(int group, unsigned number);


#endif
