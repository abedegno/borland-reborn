/* segment: 7 at 103D */
/* in BCC: 32 at 0847 */
/* in the IDE: 159 at 05E0 */
/* opts: -d */
/* PREPFILE.C: writing out the tokens of a file; errors about names and tokens, and going on after an error; and the pointer types
   that C++ needs for functions the compiler calls itself.  In the compiler this is the top level: it reads the
   declarations of the file, and the pointer types are in BUILTINS.C. */
#include "TREES.H"
#include "CPP.H"
#include "TOKEN.H"
#include "DIAG.H"
#ifdef BCC
#include "OPTIONS.H"
#include "MEMORY.H"
#include "INPUT.H"
#include "RTL.H"
#include "DECL.H"
#include "COMPILER.H"
#include "CPPFILE.H"
#include "PCH.H"
#include "TYPEPOOL.H"

TYPE EMPTY_STRUCT;
#else
static char unused_4[4];                /* a variable of the compiler */
#endif

extern int COMMON_SEGMENTS;
extern char near *TOKEN_TEXTS[];        /* by TOK_... */
extern char NUMBER_TEXT[];              /* the number as it was written */
extern void far *LITERAL_SOURCE;
void far pascal BEGIN_OUTPUT(void);
void far pascal INIT_DECLARATIONS(void);
void far pascal FREE_DECLARATIONS(void);
void far pascal OUTPUT_TEXT(char far *text);
void far pascal OUTPUT_CHAR(byte c);
int far pascal NEXT_LITERAL_CHAR(void);

extern TYPE VOID_POINTER, VOID_NEAR_POINTER, VOID_FAR_POINTER;
extern TYPE CHAR_NEAR_POINTER, CHAR_FAR_POINTER;
extern TYPE NEAR_TO_NEAR_POINTER, FAR_TO_NEAR_POINTER, NEAR_TO_FAR_POINTER, FAR_TO_FAR_POINTER;      /* char **, outer first */

/* how far the pointer reaches */
#define POINTER_DEFAULT 0               /* by the memory model */
#define POINTER_NEAR    8
#define POINTER_FAR     9

#ifndef BCC
TYPE far pascal MAKE_POINTER_TYPE(TYPE target, int attributes, void far *base, byte reach);
#endif

void far pascal RESET_MESSAGES(void);
void far pascal INIT_CPP_TYPES(void);

#ifdef BCC
#include "TOPLEVEL.INC"
#else
void far pascal BEGIN_FILE(void)
{
    COMMON_SEGMENTS = 1;
    BEGIN_OUTPUT();
    NEXT_TOKEN();
    INIT_DECLARATIONS();
    RESET_MESSAGES();
    if (CPLUSPLUS)
        INIT_CPP_TYPES();
}

static void near pascal END_FILE(void)
{
    FREE_DECLARATIONS();
}

void far pascal PROCESS_FILE(void)
{
    int c;

    BEGIN_FILE();
    while (TOKEN.kind != TOK_EOF) {
        switch (TOKEN.kind) {
        case TOK_IDENT:
            OUTPUT_TEXT(TOKEN.value.name->text);
            break;
        case TOK_INT_CONST:
        case TOK_FLOAT_CONST:
        case TOK_CHAR_CONST:
            OUTPUT_TEXT(NUMBER_TEXT);
            break;
        case TOK_STRING:
            OUTPUT_CHAR('"');
            while ((c = NEXT_LITERAL_CHAR()) != -1 && c != 26) {
                if (c == '"' && LITERAL_SOURCE)
                    OUTPUT_CHAR('\\');
                OUTPUT_CHAR(c);
            }
            OUTPUT_CHAR('"');
            break;
        default:
            OUTPUT_TEXT(TOKEN_TEXTS[TOKEN.kind]);
        }
        NEXT_TOKEN();
    }
    END_FILE();
}

/* reports an error, unless message is 0, and goes to the next ; or }, or in a directive to the end of the line */
void far cdecl REPORT_AND_SKIP(int message)
{
    MESSAGE_LINE = TOKEN.line;
    if (message)
        REPORT_ERROR(message);
    if (IN_DIRECTIVE) {
        while (TOKEN.kind != TOK_EOF && TOKEN.kind != TOK_END_OF_LINE)
            NEXT_TOKEN();
        return;
    }
    if (TOKEN.kind == TOK_RBRACE)
        return;
    while (TOKEN.kind != TOK_EOF && TOKEN.kind != TOK_SEMICOLON && TOKEN.kind != TOK_RBRACE) {
        if (TOKEN.kind == TOK_STRING)
            ;                           /* match: the program compares and does nothing with it */
        NEXT_TOKEN();
        MESSAGE_LINE = TOKEN.line;
    }
}
#endif

void far cdecl REPORT_TEXT_AND_SKIP(int message, char far *text)
{
    REPORT_ERROR(message, text);
    REPORT_AND_SKIP(0);
}

void far cdecl REPORT_SYMBOL_AND_SKIP(int message, SYMBOL symbol)
{
    REPORT_SYMBOL_ERROR(message, symbol);
    REPORT_AND_SKIP(0);
}

void far cdecl REPORT_NAME_AND_SKIP(int message, NAME name)
{
    REPORT_NAME_ERROR(message, name);
    REPORT_AND_SKIP(0);
}

/* the argument is a word of the language */
void far cdecl REPORT_KEYWORD_ERROR(int message, int token)
{
    REPORT_ERROR(message, KEYWORDS[token]->text);
}

void far cdecl REPORT_TOKEN_ERROR(int message)
{
    REPORT_ERROR(message, TOKEN.kind == TOK_IDENT ? TOKEN.value.name->text : KEYWORDS[TOKEN.kind]->text);
}

void far cdecl REPORT_SYMBOL_ERROR(int message, SYMBOL symbol)
{
    REPORT_ERROR(message, symbol->name->text);
}

void far cdecl REPORT_NAME_ERROR(int message, NAME name)
{
    REPORT_ERROR(message, name->text);
}

void far cdecl REPORT_SYMBOL_WARNING(int message, SYMBOL symbol)
{
    REPORT_WARNING(message, symbol->name->text);
}

void far cdecl REPORT_NAME_WARNING(int message, NAME name)
{
    REPORT_WARNING(message, name->text);
}

#ifndef BCC
void far pascal INIT_CPP_TYPES(void)
{
    VOID_POINTER = MAKE_POINTER_TYPE(BASIC_TYPES[TK_VOID], 0, 0, POINTER_DEFAULT);
    VOID_NEAR_POINTER = MAKE_POINTER_TYPE(BASIC_TYPES[TK_VOID], 0, 0, POINTER_NEAR);
    VOID_FAR_POINTER = MAKE_POINTER_TYPE(BASIC_TYPES[TK_VOID], 0, 0, POINTER_FAR);
    CHAR_NEAR_POINTER = MAKE_POINTER_TYPE(CHAR_TYPE, 0, 0, POINTER_NEAR);
    CHAR_FAR_POINTER = MAKE_POINTER_TYPE(CHAR_TYPE, 0, 0, POINTER_FAR);
    FAR_TO_FAR_POINTER = MAKE_POINTER_TYPE(CHAR_FAR_POINTER, 0, 0, POINTER_FAR);
    NEAR_TO_FAR_POINTER = MAKE_POINTER_TYPE(CHAR_FAR_POINTER, 0, 0, POINTER_NEAR);
    FAR_TO_NEAR_POINTER = MAKE_POINTER_TYPE(CHAR_NEAR_POINTER, 0, 0, POINTER_FAR);
    NEAR_TO_NEAR_POINTER = MAKE_POINTER_TYPE(CHAR_NEAR_POINTER, 0, 0, POINTER_NEAR);
}

void far pascal RESET_MESSAGES(void)
{
    TEXT_AFTER_MESSAGE = 0;
}
#endif
