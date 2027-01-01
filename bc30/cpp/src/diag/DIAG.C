/* segment: 7 at 0E29 */
/* in BCC: 32 at 05D0 */
/* DIAG.C: printing errors and warnings */
#define DIAG_C
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#ifdef BCC
#include "COMPILER.H"
#endif

#define MK_FP(segment, offset)  ((void far *) ((unsigned long) (segment) << 16 | (offset)))
#define MSG_FIRST_TOO_LATE  7           /* the messages below are for errors that no option can help with */

extern unsigned far MESSAGES[];         /* the offsets of the texts, which are in the same segment */
static char unused_4[4];
unsigned WARNING_COUNT;
unsigned ERROR_COUNT;
int WARNINGS_OFF;
unsigned MESSAGE_LINE;
char far *MESSAGE_FILE;
char far *MAIN_FILE;
char near *TEXT_AFTER_MESSAGE;
extern int COMPILE_JMPBUF[];

static char far *far pascal MESSAGE_TEXT(int message)
{
    unsigned far *messages = LOCK_SEGMENT(MESSAGES);

    return MK_FP(FP_SEG(messages), messages[message]);
}

/* "Error FILE.C 12: text" */
static void near pascal PRINT_MESSAGE(char far *what, void far *arguments, int message)
{
    char far *text;

    RTL_DPRINTF(what);
    if (MESSAGE_FILE)
        RTL_DPRINTF(" %s", MESSAGE_FILE);
    if (MESSAGE_LINE)
        RTL_DPRINTF(" %ld", (long) MESSAGE_LINE);
    RTL_DPRINTF(": ");
    text = MESSAGE_TEXT(message);
    RTL_DVPRINTF(text, arguments);
#ifdef BCC
    if (FUNCTION_STATE.name && !FUNCTION_STATE.made_by_compiler)
        RTL_DPRINTF(GET_TEXT(TEXT_IN_FUNCTION), CPLUSPLUS ? (char far *) SPELL_SYMBOL(FUNCTION_STATE.symbol) : FUNCTION_STATE.name);
#endif
    RTL_DPRINTF("\n");
    if (TEXT_AFTER_MESSAGE) {
        TEXT_POINTER = TEXT_AFTER_MESSAGE;
        TEXT_AFTER_MESSAGE = 0;
    }
}

void far cdecl REPORT_FATAL(int message, ...)
{
    void far *arguments = (...);

    PRINT_MESSAGE(message < MSG_FIRST_TOO_LATE ? GET_TEXT(TEXT_FATAL) : GET_TEXT(TEXT_ERROR), arguments, message);
    ERROR_COUNT++;
    WARNING_COUNT++;
    LONG_JUMP(COMPILE_JMPBUF, 2);
}

void far cdecl REPORT_ERROR(int message, ...)
{
    void far *arguments = (...);

    PRINT_MESSAGE(GET_TEXT(TEXT_ERROR), arguments, message);
    ERROR_COUNT++;
    WARNING_COUNT++;
    if (MAX_ERRORS && MAX_ERRORS <= ERROR_COUNT || MAX_WARNINGS && MAX_WARNINGS <= WARNING_COUNT) {
        PRINT_MESSAGE(GET_TEXT(TEXT_ERROR), arguments, MSG_TOO_MANY);
        ERROR_COUNT++;
        LONG_JUMP(COMPILE_JMPBUF, 2);
    }
#ifdef BCC
    if (NESTED_BODIES && CPLUSPLUS)
        NESTED_BODY_FAILED = 1;
    SIMPLIFY_HOOK = RETURN_ERROR_NODE;
#endif
}

void far cdecl REPORT_WARNING(int message, ...)
{
    void far *arguments;

    if (!WARNING_ENABLED[message - FIRST_WARNING] || WARNINGS_OFF) {
        if (TEXT_AFTER_MESSAGE) {
            TEXT_POINTER = TEXT_AFTER_MESSAGE;
            TEXT_AFTER_MESSAGE = 0;
        }
        return;
    }
    arguments = (...);
    PRINT_MESSAGE(GET_TEXT(TEXT_WARNING), arguments, message);
    WARNING_COUNT++;
    if (MAX_WARNINGS && MAX_WARNINGS <= WARNING_COUNT - ERROR_COUNT) {
        PRINT_MESSAGE(GET_TEXT(TEXT_ERROR), arguments, MSG_TOO_MANY);
        ERROR_COUNT++;
        LONG_JUMP(COMPILE_JMPBUF, 2);
    }
}
