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
#define FIRST_PROGRAM	10	/* and more: "Transfer to program" 0, 1, ... */

/* what lookUpMessage() and writeMessageAsText() find */
#define NO_MESSAGE	0
#define A_MESSAGE	1
#define A_HEADING	2

/* the variables of MESSAGE.C.
   The compiler puts the uninitialized variables of a file in an order that it works out from their names, not in the order of the source. Borland's
   names are not known; where no plain name gives BC.EXE's place, the plain name stands for a longer one that does */
#define messageIndex		ownMessageIndexData
#define messageGroup		ideMessageGroup_
#define trackedLines		ideTrackedLinesVar
#define messageNumber		ownMessageNumberWord
#define linkLimitNumber	ideLinkLimitNumber
#define messagesFull		theMessagesFullSet
#define messageFile		messageFileVariable
#define messageFunction	messageFunctionSaved
#define messagePosition	messagePositionSlot
#define linkModule		debugLinkModuleSaved
/* two that bcc/src uses by the plain name */
#define LOGICAL_LINE		reportedLine
#define DIAGNOSTIC_COUNT	reportedCount

extern unsigned LOGICAL_LINE;		/* DS:A6BA: the line of a message */
extern int DIAGNOSTIC_COUNT;		/* DS:A6CA: errors and warnings of this run */
extern pool allMessages;			/* DS:A6E2: all messages, see MESSAGE.C */
extern int countedLines;		/* DS:A6D6: messages and headings */
extern int messagesFull;		/* DS:A6C8: 1 when there is no room; the last line then says so */
extern unsigned messageIndex;		/* DS:A6B8: segment of the index, 0 when there is none */
extern unsigned trackedLines;		/* DS:A6BE: segment of the lines followed in an editor window, or 0 */
extern unsigned messagePosition;	/* DS:A6E0: the reading place in the pool */
extern unsigned messageFile;		/* DS:A6DC: offset of the file name that holds at that place, or 0 */
extern unsigned messageFunction;	/* DS:A6DE: likewise the function, or the module when linking */
extern unsigned messageGroup;		/* DS:A6BC: the group it belongs to */
extern unsigned messageNumber;		/* DS:A6C4: the number of its text */
extern char far *linkModule;		/* DS:A6D8: the module being linked, or 0 */
extern unsigned linkLimitNumber;	/* DS:A6C6: the linker's message that there are too many messages */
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

extern char far * far groupTitle(int group);			/* 117C:07AC */
extern char far * far formatOfMessage(int group, unsigned number);	/* 117C:082A */


#endif
