/* DIAG.H: messages and the texts that go with them */
#ifndef DIAG_H
#define DIAG_H

/* numbers for GET_TEXT */
#define TEXT_ERROR      0x1B
#define TEXT_FATAL      0x1C
#define TEXT_WARNING    0x1D
#ifdef IDE
#define TEXT_IN_FUNCTION 0x14
#else
#define TEXT_IN_FUNCTION 0x1E
#endif
#ifdef IDE
#define TEXT_NUMBER(number) ((number) - 2)      /* only for 4 to 13h: the IDE lacks 2 and 3, and has other ones from 14h on */
#else
#define TEXT_NUMBER(number) (number)
#endif

#ifndef DIAG_C     /* defined in DIAG.C */
extern char far *MESSAGE_FILE;          /* what the message is about */
extern unsigned MESSAGE_LINE;
extern unsigned ERROR_COUNT, WARNING_COUNT;     /* errors count as warnings, too */
extern char near *TEXT_AFTER_MESSAGE;   /* goes there once a message is out, when not 0 */
#endif
extern byte MAX_ERRORS, MAX_WARNINGS;   /* -j, -g; 0 is no limit */
#define FIRST_WARNING   0x142           /* the messages from this one on are warnings */
#define NUMBER_OF_WARNINGS 56
#ifndef GLOBALS_C     /* defined in GLOBALS.C */
extern byte WARNING_ENABLED[NUMBER_OF_WARNINGS];
#endif
#ifndef LEXER_C     /* defined in LEXER.C */
extern char near *TEXT_POINTER;         /* where the next character is read */
#endif

struct Warning { char letters[3]; byte on; };
extern struct Warning WARNINGS[];        /* the last one has no letters */

char far *far pascal GET_TEXT(byte number);
char far *far pascal GET_LISTED_TEXT(byte list, int index);
void far cdecl RTL_DPRINTF(char far *format, ...);
void far pascal RTL_DVPRINTF(char far *format, void far *arguments);
void far *far pascal LOCK_SEGMENT(void far *address);
/* PREPFILE.C: the message, and then over the rest of the statement or directive */
void far cdecl REPORT_AND_SKIP(int message);
void far cdecl REPORT_TEXT_AND_SKIP(int message, char far *text);
void far pascal LONG_JUMP(int far *buffer, int value);
#endif
