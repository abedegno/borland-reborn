/* target: ovr105_C130UNIT */
/* opts: -mm -O -Z -p -Y -y */
/* Role: preprocessor directives and #pragma handlers (PRAGMA_*). Entry points:
   REPORT_PRAGMA_ERROR, DIRECTIVE_START, TOKEN_TRIM, SCAN_TOKEN, SCAN_WRITE, SCAN_EMIT_FAR,
   SCAN_NEXT. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: the preprocessor directives.  The lexer calls DIRECTIVE_START
   when a line starts with '#' (LEX_HASH in LEXER.C).  DIRECTIVE_START reads
   the directive name, looks it up in DIRECTIVE_TABLE (12 entries: name,
   code, handler) and calls the handler with the first character after
   the name.  Handlers read the rest of the line straight from the input
   buffer, character by character (GETBYTE, SCAN_NEXT, SCAN_TOKEN), not
   through tokens.  The handlers here: DIRECTIVE_INCLUDE (#include),
   BCC_PARSE_MACRO (#define), PARSE_UNDEF, PARSE_CONDITIONAL (#if),
   PARSE_IFDEF_DIRECTIVE and PARSE_IFNDEF_DIRECTIVE (#ifdef and #ifndef),
   PARSE_ELIF, PARSE_ELSE, PARSE_ENDIF, BCC_PARSE_LINE (#line),
   PARSE_ERROR_DIRECTIVE (#error) and PARSE_PRAGMA (#pragma,
   which dispatches again through PRAGMA_TABLE to the PRAGMA_* handlers,
   CHECK_NAME_CONTEXT and PRAGMA_CODESEG).
   Conditional compilation: each open #if group has a 4-byte record in LINE_POOL (a
   state word, then the line of the #if); LINE_RECORD points just past the innermost
   record (0 when none is open). State 1 means the lines being compiled belong to a
   taken branch, so a later #elif or #else starts lines to skip; state 2 means the #else
   has been seen. Skipped lines are passed over by CONDITIONAL_SCAN, which only looks at
   directives to track nesting and stops at the matching #elif, #else or #endif.
   DIRECTIVE_MODE tells it which directive it found, by the DIR_ code in
   DIRECTIVE_TABLE. The #if expression is evaluated through EVAL_EXPRESSION, a pointer
   to the front end's evaluator (CPP_EVAL_PP_CONDITION in CPPIFEXP.C for the C++ front
   end), which leaves the value in TOKEN_CONST_VALUE.
   Text is collected in the token text buffer (TOKEN_PTR, in the buffer
   named TOKEN_TEXT_BUFFER); names go to NAME_BUFFER.  Many #pragma settings made
   inside an included file are also saved (SAVE_OPTION_STRING,
   SAVE_WARNING_SWITCH in PCH.C) so they can be replayed when a
   precompiled header is loaded. */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "LEXER.H"
#include "SYMCLASS.H"
#include "MSG.H"
#include "FIELDS.H"
#include "IDE.H"


extern signed char  LANGUAGE_MODE;
/* REPORT_PRAGMA_ERROR: reports an error in a #pragma, except in strict ANSI mode
   (LANGUAGE_MODE 1), where unknown or malformed pragmas are silently ignored. */
void far pascal REPORT_PRAGMA_ERROR(unsigned int error,char far *name)
{
    if(LANGUAGE_MODE!=LANG_ANSI) REPORT_ERROR(error,name);
}


#include <dos.h>
struct Keyword { char near *name; signed char token; void (near pascal *function)(int); };
extern struct Keyword  DIRECTIVE_TABLE[];
extern char _CTYPE[];
extern unsigned int INPUT_INDEX; extern unsigned int INPUT_LIMIT;
extern int far pascal SCAN_NEXT(volatile int);
#ifdef TC101
static void near pascal SCAN_FINISH(int);      /* 1.01 has it in this segment */
#else
extern void far pascal SCAN_FINISH(int);
#endif
extern unsigned char far pascal INPUT_REFILL(void);
#define GETBYTE (INPUT_INDEX>=INPUT_LIMIT ? INPUT_REFILL() : ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER,0))[INPUT_INDEX++])
/* DIRECTIVE_START: reads a directive name after '#'. With process nonzero the directive
   is executed. With process 0 (from CONDITIONAL_SCAN, inside skipped lines) it is only
   identified: its code is left in DIRECTIVE_MODE (0 if the name is unknown) and the
   rest of the line is left unread. A '#' alone on a line is allowed; an unknown name is
   an error only when processing. */
void far pascal DIRECTIVE_START(unsigned int process)
{
    int value;
    register struct Keyword near *entry;
    register char near *text;
    value=SCAN_NEXT(' ');
    if(value=='\n' || value=='\r' || value==CHAR_EOF) {
        DIRECTIVE_MODE=0;
        if(value=='\n' || value=='\r') --INPUT_INDEX;
        return;
    }
    MARK_LOGICAL_LINE();
    if(!(_CTYPE[value+1]&CT_LETTER)) {
        TOKEN_TEXT_BUFFER[0]=(char)value;
        TOKEN_TEXT_BUFFER[1]=0;
        REPORT_ERROR(MSG_UNKNOWN_PREPROCESSOR,(char far *)TOKEN_TEXT_BUFFER);
        SCAN_FINISH(value);
        return;
    }
    text=TOKEN_TEXT_BUFFER;
    while(_CTYPE[value+1]&CT_LETTER) {
        *text++=(char)value;
        value=GETBYTE;
    }
    *text=0;
    value=SCAN_NEXT(value);
    for(entry=DIRECTIVE_TABLE;entry<DIRECTIVE_TABLE+12;entry++) {
        if(STRING_COMPARE(entry->name,TOKEN_TEXT_BUFFER)==0) {
            if(process) {
                MARK_LOGICAL_LINE();
                entry->function(value);
                return;
            } else {
                DIRECTIVE_MODE=entry->token;
                --INPUT_INDEX;
                return;
            }
        }
    }
    DIRECTIVE_MODE=0;
#ifndef TC101      /* 1.01 reports it in skipped lines as well */
    if(process)
#endif
        REPORT_ERROR(MSG_UNKNOWN_PREPROCESSOR,(char far *)TOKEN_TEXT_BUFFER);
    SCAN_FINISH(value);
    return;
}
#undef GETBYTE


#include <dos.h>
extern int far pascal SCAN_TOKEN(int);
extern void far pascal REPORT_PRAGMA_ERROR(unsigned int,char far *);
extern void far pascal SAVE_WARNING_SWITCH(char far *,unsigned char);
/* PRAGMA_WARN: #pragma warn +xxx, -xxx or .xxx: turns the warning with the three-letter
   name on, off, or back to its default (the fourth byte of its WARNING_SWITCH_TABLE
   entry). input is the first character after "warn"; the return value is the character
   after the pragma, like every PRAGMA_* handler. Note that entry is never null after
   the table loop, so an unknown warning name is silently ignored. */
static int near pascal PRAGMA_WARN(int input)
{
    int prefix;
    unsigned char far *entry;
    unsigned int index;
    register int value=input;
    if(value!='-' && value!='+' && value!='.') {
        REPORT_PRAGMA_ERROR(MSG_UNKNOWN_PREPROCESSOR,STR_PRAGMA);
        return value;
    }
    prefix=value;
    value=SCAN_NEXT(' ');
    if(!(_CTYPE[value+1]&CT_LETTER)) {
        REPORT_PRAGMA_ERROR(MSG_UNKNOWN_PREPROCESSOR,STR_PRAGMA);
        return value;
    }
    value=SCAN_TOKEN(value);
    for(index=0,entry=WARNING_SWITCH_TABLE;*entry;entry+=4,++index) {
        if(entry[0]==NAME_BUFFER[0] && entry[1]==NAME_BUFFER[1] && entry[2]==NAME_BUFFER[2]) {
            if(prefix=='.') WARNING_SWITCH_STATE[index]=entry[3];
            else if(prefix=='+') WARNING_SWITCH_STATE[index]=1;
            else WARNING_SWITCH_STATE[index]=0;
        }
    }
#ifndef TC101
    if(*(unsigned int far *)MK_FP(CONTEXT_SEG,CONTEXT_PTR+CTX_PREV)) SAVE_WARNING_SWITCH(NAME_BUFFER,(unsigned char)prefix);
#endif
    if(!entry) {
        REPORT_PRAGMA_ERROR(MSG_UNKNOWN_PREPROCESSOR,STR_PRAGMA);
    }
    return value;
}


#include <dos.h>

extern void far CONTEXT_DIAGNOSTIC(void);
extern void far MODE_FALLBACK(int mode);
extern unsigned char COMPILER_MODE;

/* CHECK_NAME_CONTEXT: probably the #pragma inline handler: inline assembly needs the
   compile to go through the assembler, so unless that is already the case
   (COMPILER_MODE) the compile is abandoned with MODE_FALLBACK(3) and restarted that way
   (see COMPILE_ONE_FILE in OPTIONS.C). In an included file it also marks the
   precompiled header as unusable (CONTEXT_DIAGNOSTIC sets PCH_DIAGNOSTIC_ISSUED). */
static int near pascal CHECK_NAME_CONTEXT(int value)
{
#ifndef TC101
    if (((int far *)MK_FP(CONTEXT_SEG, (int near *)CONTEXT_PTR + CTX_PREV_WORD_INDEX))[0] != 0)
        CONTEXT_DIAGNOSTIC();
#endif
    if (!(char)COMPILER_MODE)
        MODE_FALLBACK(3);
    return value;
}


#include <dos.h>
extern int (far pascal *PRAGMA_FUNC_LOOKUP_HOOK)(int);
extern void far pascal ADD_STARTUP_ENTRY(unsigned int,unsigned int);
extern void far pascal ADD_EXIT_ENTRY(unsigned int,unsigned int);
#define GETBYTE (INPUT_INDEX>=INPUT_LIMIT ? INPUT_REFILL() : ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER,0))[INPUT_INDEX++])

/* PARSE_STARTUP_EXIT: #pragma startup name [priority] (mode 0) or #pragma exit (mode
   1). The function is looked up through PRAGMA_FUNC_LOOKUP_HOOK (C_FIND_FUNCTION or
   CPP_FIND_FUNCTION, by front end), which returns -1 if the name is undefined (already
   reported), 0 if it is not a suitable function, or the symbol. The priority defaults
   to 100. The entry is added to the startup or exit table. */
static int near pascal PARSE_STARTUP_EXIT(int input,unsigned int mode)
{
    int found;
    register int value=input;
    register int number;

    if(!(_CTYPE[value+1]&CT_LETTER) && value!='_') {
        REPORT_PRAGMA_ERROR(MSG_UNKNOWN_PREPROCESSOR,STR_MISSING_FUNCTION);
        return value;
    }
    value=SCAN_TOKEN(value);
    found=PRAGMA_FUNC_LOOKUP_HOOK(0);
    if(found==-1) return value;
    else if(found) {
        value=SCAN_NEXT(value);
        if(_CTYPE[value+1]&CT_DIGIT) {
            number=0;
            while(_CTYPE[value+1]&CT_DIGIT) {
                number=number*10+value-'0';
                value=GETBYTE;
            }
            value=SCAN_NEXT(value);
        } else number=100;
        if(value!='\n' && value!='\r' && value!=CHAR_EOF) {
            REPORT_PRAGMA_ERROR(MSG_UNKNOWN_PREPROCESSOR,STR_PRAGMA);
            return value;
        }
        if(mode) ADD_EXIT_ENTRY(found,number);
        else ADD_STARTUP_ENTRY(found,number);
        return value;
    }
    REPORT_PRAGMA_ERROR(MSG_NOT_ALLOWED_TYPE,(char far *)0);
    return value;
}
#undef GETBYTE


/* PRAGMA_STARTUP: #pragma startup: adds the named function to the startup table. */
static int near pascal PRAGMA_STARTUP(int input)
{
    return PARSE_STARTUP_EXIT(input,0);
}


/* PRAGMA_EXIT: #pragma exit: adds the named function to the exit table. */
static int near pascal PRAGMA_EXIT(int input)
{
    return PARSE_STARTUP_EXIT(input,1);
}


extern char  PRAGMA_SAVEREGS_PENDING;

/* PRAGMA_SAVEREGS: #pragma saveregs: the next function gets the _saveregs treatment. */
static int near pascal PRAGMA_SAVEREGS(int value)
{
    PRAGMA_SAVEREGS_PENDING=1;
    return value;
}


#include <dos.h>
extern char *TOKEN_PTR;
extern char  CHAR_CLASS[];
extern void far pascal SCAN_EMIT_FAR(char);
extern int far pascal APPLY_OPTION(char far *,int);
extern void far pascal SAVE_OPTION_STRING(char far *);
#define GETBYTE (INPUT_INDEX>=INPUT_LIMIT ? INPUT_REFILL() : ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER,0))[INPUT_INDEX++])

/* PRAGMA_OPTION: #pragma option -x -y ...: applies each blank-separated command-line
   option with APPLY_OPTION (the leading '-' is skipped); a bad option is an error
   unless in strict ANSI mode. In an included file the option is also saved for the
   precompiled header. */
static int near pascal PRAGMA_OPTION(int value)
{
    while(value!=CHAR_EOF && value!='\n' && value!='\r') {
        TOKEN_PTR=TOKEN_TEXT_BUFFER;
        while(CHAR_CLASS[value+1]!=(char)CHC_BLANK && value!=CHAR_EOF && value!='\n' && value!='\r') {
            SCAN_EMIT_FAR((char)value);
            value=GETBYTE;
        }
        if(!APPLY_OPTION(TOKEN_TEXT_BUFFER+1,1) && LANGUAGE_MODE!=LANG_ANSI)
            REPORT_ERROR(MSG_INCORRECT_OPTION,(char far *)STR_PRAGMA_DIRECTIVE,(char far *)TOKEN_TEXT_BUFFER);
#ifndef TC101
        if(((int far *)MK_FP(CONTEXT_SEG,(int near *)CONTEXT_PTR+CTX_PREV_WORD_INDEX))[0]!=0)
            SAVE_OPTION_STRING(TOKEN_TEXT_BUFFER+1);
#endif
        value=SCAN_NEXT(value);
    }
    TOKEN_PTR=TOKEN_TEXT_BUFFER;
    return value;
}
#undef GETBYTE

#ifdef IDE
/* APPLY_OPTION_TEXT: only in the IDE: applies the options in text, separated by blanks,
   as #pragma option does. For the options that the project file has for one source;
   messages call them "project override". */
void far pascal APPLY_OPTION_TEXT(char far *text)
{
    while(*text) {
        TOKEN_PTR=TOKEN_TEXT_BUFFER;
        while(*text && CHAR_CLASS[*text+1]!=(char)CHC_BLANK) {
            SCAN_EMIT_FAR(*text);
            ++text;
        }
        if(!APPLY_OPTION(TOKEN_TEXT_BUFFER+1,1) && LANGUAGE_MODE!=LANG_ANSI)
            REPORT_ERROR(MSG_INCORRECT_OPTION,(char far *)"project override",(char far *)TOKEN_TEXT_BUFFER);
        while(CHAR_CLASS[*text+1]==(char)CHC_BLANK) ++text;
    }
    TOKEN_PTR=TOKEN_TEXT_BUFFER;
}
#endif


extern char  PRAGMA_ARGSUSED_PENDING;

/* PRAGMA_ARGSUSED: #pragma argsused: no "parameter never used" warnings for the next
   function. */
static int near pascal PRAGMA_ARGSUSED(int value)
{
    PRAGMA_ARGSUSED_PENDING=1;
    return value;
}


extern char  PRAGMA_NORETVAL_PENDING;

/* PRAGMA_NORETVAL: sets PRAGMA_NORETVAL_PENDING, probably to suppress the "function
   should return a value" warning for the next function. */
static int near pascal PRAGMA_NORETVAL(int value)
{
    PRAGMA_NORETVAL_PENDING=1;
    return value;
}


#include <dos.h>


#if !defined(TC101) || !defined(IDE)      /* the IDE of 1.01 has no #pragma codeseg */
/* SCAN_ALNUM: copies a run of letters, digits and '_' that starts with value into the
   token text buffer; returns the first other character. */
static int far pascal SCAN_ALNUM(int value)
{
    while ((_CTYPE[value + 1] & CT_ALNUM) || value == '_') {
        SCAN_EMIT_FAR(value);
        value = INPUT_INDEX >= INPUT_LIMIT ? INPUT_REFILL() :
            ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER, 0))[INPUT_INDEX++];
    }
    return value;
}


#include <dos.h>
extern char PRAGMA_CODESEG_SEEN,OPTION_WINDOWS_MODE;
extern unsigned int CODE_SEGMENT_ID;
extern void (far pascal *BEGIN_BACKEND_OUTPUT_HOOK)(void);
extern unsigned int far pascal BCC_INTERN_STRING(char far *);
extern unsigned int far pascal DEFINE_SEGMENT(unsigned int,unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal CLONE_NODE_KEEP_SERIAL(unsigned int);
#define GETBYTE ((unsigned char)(INPUT_INDEX>=INPUT_LIMIT ? INPUT_REFILL() : ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER,0))[INPUT_INDEX++]))
/* PRAGMA_CODESEG: the handler of #pragma codeseg [name [group] ["class"]]: makes the
   named segment (names upper-cased; class defaults to CODE_CLASS_NAME) the code segment
   for the following functions, or with no arguments goes back to the default code
   segment. Starts the back end first, since segments are defined there. Malformed forms
   only warn. */
static int near pascal PRAGMA_CODESEG(int input)
{
    unsigned int name;
    unsigned int extra;
    register int value=input;
    register unsigned int quoted;
    BEGIN_BACKEND_OUTPUT_HOOK();
    PRAGMA_CODESEG_SEEN=1;
    extra=0;
    quoted=0;
    value=SCAN_NEXT(value);
    if(value=='\n' || value=='\r' || value==CHAR_EOF) {
        CODE_SEGMENT_ID=DEFAULT_CODE_SEGMENT_ID;
    } else if((_CTYPE[value+1]&CT_ALNUM)!=0 || value=='_') {
        TOKEN_PTR=TOKEN_TEXT_BUFFER;
        value=SCAN_ALNUM(value);
        RTL_STRUPR(TOKEN_TEXT_BUFFER);
        name=BCC_INTERN_STRING(TOKEN_TEXT_BUFFER);
        for(;;) {
            value=SCAN_NEXT(value);
            if((_CTYPE[value+1]&CT_ALNUM)!=0 || value=='_') {
                if(extra) REPORT_WARNING(MSG_ILL_FORMED_PRAGMA);
                TOKEN_PTR=TOKEN_TEXT_BUFFER;
                value=SCAN_ALNUM(value);
                RTL_STRUPR(TOKEN_TEXT_BUFFER);
                extra=BCC_INTERN_STRING(TOKEN_TEXT_BUFFER);
            } else if(value=='"') {
                if(quoted) REPORT_WARNING(MSG_ILL_FORMED_PRAGMA);
                value=GETBYTE;
                TOKEN_PTR=TOKEN_TEXT_BUFFER;
                value=SCAN_ALNUM(value);
                RTL_STRUPR(TOKEN_TEXT_BUFFER);
                quoted=BCC_INTERN_STRING(TOKEN_TEXT_BUFFER);
                if(value=='"') value=GETBYTE;
                else {
                    REPORT_WARNING(MSG_ILL_FORMED_PRAGMA);
                    TOKEN_PTR=TOKEN_TEXT_BUFFER;
                    return value;
                }
            } else if(value=='\n' || value=='\r' || value==CHAR_EOF) break;
            else {
                REPORT_WARNING(MSG_ILL_FORMED_PRAGMA);
                TOKEN_PTR=TOKEN_TEXT_BUFFER;
                return value;
            }
        }
        if(!quoted) quoted=CODE_CLASS_NAME;
#ifdef TC101
        CODE_SEGMENT_ID=DEFINE_SEGMENT(1,name,extra,quoted);
#else
        CODE_SEGMENT_ID=DEFINE_SEGMENT(OPTION_WINDOWS_MODE?2:1,name,extra,quoted);
#endif
    } else {
        REPORT_WARNING(MSG_ILL_FORMED_PRAGMA);
        TOKEN_PTR=TOKEN_TEXT_BUFFER;
        return value;
    }
    CLONE_NODE_KEEP_SERIAL(LEX_FILE_SERIAL_NODE);
    TOKEN_PTR=TOKEN_TEXT_BUFFER;
    return value;
}
#undef GETBYTE
#endif


struct Handler { int (near pascal *function)(int); char near *name; };
extern struct Handler  PRAGMA_TABLE[];
/* PARSE_PRAGMA: the #pragma handler: reads the pragma name and calls its handler from
   PRAGMA_TABLE; unknown pragmas are ignored. The rest of the line is then skipped. */
static void near pascal PARSE_PRAGMA(register int value)
{
    struct Handler far *entry;
    if(_CTYPE[value+1]&CT_LETTER) {
        value=SCAN_NEXT(SCAN_TOKEN(value));
        entry=PRAGMA_TABLE;
        while(entry->name!=0) {
            if(STRING_COMPARE(NAME_BUFFER,entry->name)==0) {
                value=entry->function(value);
                break;
            }
            entry++;
        }
    }
    SCAN_FINISH(value);
}


#include <dos.h>

extern void far LEX_NEWLINE(char value);

/* PARSE_ERROR_DIRECTIVE: the #error handler: collects the rest of the line (with line
   splices joined) and stops the compile with a fatal error that shows the text. */
static void near pascal PARSE_ERROR_DIRECTIVE(int value)
{
    TOKEN_PTR = TOKEN_TEXT_BUFFER;
    *TOKEN_PTR = 0;
    while (value != CHAR_EOF && value != '\n' && value != '\r') {
        SCAN_EMIT_FAR(value);
        value = INPUT_INDEX >= INPUT_LIMIT ? INPUT_REFILL() :
            ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER, 0))[INPUT_INDEX++];
        if (value == '\\') {
            value = INPUT_INDEX >= INPUT_LIMIT ? INPUT_REFILL() :
                ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER, 0))[INPUT_INDEX++];
            if (value == '\n' || value == '\r') {
                LEX_NEWLINE(value);
                value = INPUT_INDEX >= INPUT_LIMIT ? INPUT_REFILL() :
                    ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER, 0))[INPUT_INDEX++];
            } else {
                SCAN_EMIT_FAR('\\');
            }
        }
    }
    REPORT_FATAL(MSG_ERROR_DIRECTIVE, (char far *)TOKEN_TEXT_BUFFER);
}


#include <dos.h>
extern char far *INCLUDE_OPTION_TEXT_PTR;
extern void near pascal CHECK_DIRECTIVE_END(int);
extern void far pascal LEX_READ(int,int);
#ifdef TC101
static char * near pascal TOKEN_TRIM(void);
#else
extern char * far pascal TOKEN_TRIM(void);
#endif
extern unsigned int far pascal OPEN_SOURCE_FILE(char far *);
extern int far pascal OPEN_INCLUDE_FILE(char far *);
extern void far pascal RECORD_SOURCE_NAME(void);
#define GETBYTE (INPUT_INDEX>=INPUT_LIMIT ? INPUT_REFILL() : ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER,0))[INPUT_INDEX++])
/* DIRECTIVE_INCLUDE: #include "file" or <file>, or #include NAME where the macro NAME
   expands to one of those (read with LEX_READ mode 1). A "file" name, or a name with a
   drive or a leading slash, or any name when no -I directories are given, is first
   tried as it stands; otherwise, or if that fails, the include directories are searched
   (OPEN_INCLUDE_FILE). The opened file becomes the new top input context, and its name
   is recorded for the dependency list. */
static void near pascal DIRECTIVE_INCLUDE(int value)
{
    char near *end;
    int delimiter,length;
    register char near *text;
    register char near *path;
    TOKEN_PTR=TOKEN_TEXT_BUFFER;
    if(value=='<' || value=='"') {
        TOKEN_TEXT_BUFFER[0]=0;
        if(value=='<') delimiter='>';
        else delimiter='"';
        do {
            SCAN_EMIT_FAR((char)value);
            value=GETBYTE;
        } while(value!=CHAR_EOF && value!='\n' && value!='\r' && value!=delimiter);
        if(value==delimiter) {
            SCAN_EMIT_FAR((char)value);
            value=' ';
        }
        TOKEN_PTR=TOKEN_TEXT_BUFFER;
        CHECK_DIRECTIVE_END(value);
    } else {
        --INPUT_INDEX;
        LEX_READ(0,1);
    }
    text=TOKEN_TRIM();
    end=text+STRING_LENGTH(text)-1;
    if(*text!='"' && *text!='<') {
        REPORT_ERROR(MSG_BAD_FILE_NAME_FORMAT);
        return;
    }
    if((*text=='"' && *end!='"') || (*text=='<' && *end!='>')) {
        REPORT_ERROR(MSG_NO_FILE_NAME_ENDING);
        return;
    }
    delimiter=*text;
    *end=0;
    ++text;
    length=STRING_LENGTH(text);
    if(length>80) {
        REPORT_ERROR(MSG_FILE_NAME_TOO_LONG);
        return;
    }
    path=NAME_BUFFER-(length+1);
    STRING_COPY(path,text);
#ifdef IDE
    STRING_TO_UPPER(path);          /* the project manager keeps file names in capitals (inferred) */
#endif
    STRING_COPY(TOKEN_TEXT_BUFFER,path);
    if(delimiter=='"' || path[1]==':' || *path=='/' || *path=='\\' || *INCLUDE_OPTION_TEXT_PTR==0) {
        if(OPEN_SOURCE_FILE(path)) {
            RECORD_SOURCE_NAME();
            return;
        }
    }
    if(!OPEN_INCLUDE_FILE(path)) REPORT_ERROR(MSG_UNABLE_OPEN_INCLUDE,(char far *)path);
    RECORD_SOURCE_NAME();
}
#undef GETBYTE


/* TOKEN_TRIM: strips trailing blanks, tabs and MARK_END bytes from the text in the
   token buffer (TOKEN_TEXT_BUFFER) and returns a pointer past its leading blanks. */
#ifdef TC101
static char *near pascal TOKEN_TRIM(void)
#else
char *far pascal TOKEN_TRIM(void)
#endif
{
    char *p;

    if (TOKEN_TEXT_BUFFER[0] == 0)
        return TOKEN_TEXT_BUFFER;
    p = TOKEN_TEXT_BUFFER + STRING_LENGTH((char far *)TOKEN_TEXT_BUFFER) - 1;
    while (p >= TOKEN_TEXT_BUFFER) {
        if (*p == ' ' || *p == '\t' || *p == (char)MARK_END)
            *p = 0;
        else
            break;
        p--;
    }
    p = TOKEN_TEXT_BUFFER;
    while (*p == ' ' || *p == '\t')
        p++;
    return p;
}


#include <dos.h>
extern int far pascal NAME_VALIDATE(char far *);
extern unsigned int far pascal POOL_ALLOC(unsigned int far *,unsigned int);
extern unsigned int far pascal MACRO_DEFINE(char far *,char far *,signed char,unsigned int);
/* BCC_PARSE_MACRO: #define. Reads the macro name (refusing the predefined names), an
   optional parameter list in parentheses (names collected in POOL_A from start,
   duplicates reported) and the body with LEX_READ, which turns each parameter into
   MARK_PARAMETER + its number. parameters stays -1 for an object-like macro. Checks
   that # is followed by a parameter and that ## is not at either end of the body,
   appends MARK_END, and stores the macro with MACRO_DEFINE (MACROS.C). POOL_A is
   released afterwards. */
static void near pascal BCC_PARSE_MACRO(int input)
{
    unsigned int start;
    int parameters;
    char far *text;
    char far *end;
    char name[34];
    register int value=input;
    register unsigned int parameter;
    if(!(_CTYPE[value+1]&CT_LETTER) && value!='_') {
        REPORT_ERROR(MSG_DEFINE_DIRECTIVE_NEEDS);
        SCAN_FINISH(value);
        return;
    }
    value=SCAN_TOKEN(value);
    if(NAME_VALIDATE(NAME_BUFFER)) REPORT_ERROR(MSG_DEFINE_DIRECTIVE_NEEDS);
    STRING_COPY(name,NAME_BUFFER);
    parameters=-1;
    start=POOL_ALLOC(&POOL_A,0);
    if(value!='(') {
        --INPUT_INDEX;
        LEX_READ(0,0);
        goto trim;
    }
    parameters=0;
    value=SCAN_NEXT(' ');
    if(value==')') {
        LEX_READ(0,0);
        goto trim;
    }
    for(;;) {
        if(!(_CTYPE[value+1]&CT_LETTER) && value!='_') {
            REPORT_ERROR(MSG_MACRO_ARGUMENT_SYNTAX);
            SCAN_FINISH(value);
            return;
        }
        value=SCAN_TOKEN(value);
        for(parameter=start;parameter<POOL_A_UNIT;parameter+=STRING_LENGTH(MK_FP(POOL_A,parameter))+1) {
            if(STRING_COMPARE(MK_FP(POOL_A,parameter),NAME_BUFFER)==0) {
                REPORT_ERROR(MSG_MULTIPLE_DECLARATION,(char far *)NAME_BUFFER);
                break;
            }
        }
        parameter=POOL_ALLOC(&POOL_A,STRING_LENGTH(NAME_BUFFER)+1);
        STRING_COPY(MK_FP(POOL_A,parameter),NAME_BUFFER);
        ++parameters;
        value=SCAN_NEXT(value);
        if(value==')') break;
        else if(value!=',') {
            REPORT_ERROR(MSG_INVALID_MACRO_ARGUMENT);
            SCAN_FINISH(value);
            return;
        }
        value=SCAN_NEXT(' ');
    }
    value=SCAN_NEXT(' ');
    --INPUT_INDEX;
    TOKEN_PTR=TOKEN_TEXT_BUFFER;
    *TOKEN_PTR=0;
    parameter=POOL_ALLOC(&POOL_A,1);
    *(char far *)MK_FP(POOL_A,parameter)=0;
    LEX_READ(start,0);
    for(text=(char far *)TOKEN_TEXT_BUFFER;*text;++text) {
        if(*text==(char)MARK_STRINGIZE && ((text[1]&MARK_PARAMETER)==0 || (unsigned char)text[1]>=MARK_END)) {
            REPORT_ERROR(MSG_UNKNOWN_PREPROCESSOR,(char far *)STR_DEFINE);
            break;
        }
    }
trim:
    text=(char far *)TOKEN_TRIM();
    end=text+STRING_LENGTH((char far *)text);
    if(text+1<end && end[-1]==(char)MARK_PASTE)
        REPORT_ERROR(MSG_UNKNOWN_PREPROCESSOR,(char far *)STR_DEFINE);
    else if(*text==(char)MARK_PASTE)
        REPORT_ERROR(MSG_UNKNOWN_PREPROCESSOR,(char far *)STR_DEFINE);
    *end=MARK_END;
    ++end;
    *end=0;
    MACRO_DEFINE(name,(char far *)text,(signed char)parameters,start);
    POOL_A_USED=0;
    POOL_A_UNIT=start;
}


extern void far MACRO_REMOVE(char far *name);

/* PARSE_UNDEF: #undef name (the predefined names cannot be undefined). */
static void near pascal PARSE_UNDEF(int value)
{
    if (!((int)_CTYPE[value + 1] & CT_LETTER) && value != '_') {
        REPORT_ERROR(MSG_BAD_UNDEF_DIRECTIVE);
        SCAN_FINISH(value);
    } else {
        CHECK_DIRECTIVE_END(SCAN_TOKEN(value));
        if (NAME_VALIDATE((char far *)NAME_BUFFER) != 0)
            REPORT_ERROR(MSG_BAD_UNDEF_DIRECTIVE);
        MACRO_REMOVE((char far *)NAME_BUFFER);
    }
}


#include <dos.h>


/* SAVE_LINE_MARKER: pushes a conditional record: a state (COND_) and the current line. */
static void near pascal SAVE_LINE_MARKER(int value)
{
    unsigned int offset;

    offset = POOL_ALLOC(&LINE_POOL, 4);
    ((int far *)MK_FP(LINE_POOL, offset))[0] = value;
    ((int far *)MK_FP(LINE_POOL, offset))[1] = CURRENT_LINE;
    LINE_RECORD = offset + 4;
}


extern int (far *EVAL_EXPRESSION)(void);
static void near CONDITIONAL_SCAN();
static void near SAVE_LINE_MARKER(int value);
extern unsigned long  TOKEN_CONST_VALUE;

/* PARSE_CONDITIONAL: #if. If the expression is valid and nonzero the group is compiled
   (COND_TAKEN). Otherwise its lines are skipped up to a true #elif (then that group is
   compiled, state 1), an #else (state 2), or the #endif (nothing is pushed: the whole
   conditional is done). */
static void near pascal PARSE_CONDITIONAL(int value)
{
    INPUT_INDEX--;
    value = EVAL_EXPRESSION();
    INPUT_INDEX--;
    if (value != 0 && TOKEN_CONST_VALUE != 0L) {
        SAVE_LINE_MARKER(COND_TAKEN);
        return;
    }
    CONDITIONAL_SCAN(1, 0);
    if (DIRECTIVE_MODE == DIR_ELSE)
        SAVE_LINE_MARKER(COND_ELSE);
    else if (DIRECTIVE_MODE == DIR_ELIF)
        SAVE_LINE_MARKER(COND_TAKEN);
}


extern int far MACRO_DEFINED(char far *name);

/* PARSE_IFDEF: #ifdef (expected 1) and #ifndef (expected 0): like PARSE_CONDITIONAL,
   with "is the name a macro" as the condition. A missing name is an error and the group
   is then compiled. */
#ifdef TC101
static void near pascal PARSE_IFDEF(register int value, int expected)
#else
static void near pascal PARSE_IFDEF(register int value, register int expected)
#endif
{
    if (!((int)_CTYPE[value + 1] & CT_LETTER) && value != '_') {
        REPORT_ERROR(expected != 0 ? MSG_BAD_IFDEF_DIRECTIVE : MSG_BAD_IFNDEF_DIRECTIVE);
        SCAN_FINISH(value);
        SAVE_LINE_MARKER(COND_TAKEN);
        return;
    }
    CHECK_DIRECTIVE_END(SCAN_TOKEN(value));
    if (MACRO_DEFINED((char far *)NAME_BUFFER) == expected) {
        SAVE_LINE_MARKER(COND_TAKEN);
        return;
    }
    CONDITIONAL_SCAN(1, 0);
    if (DIRECTIVE_MODE == DIR_ELSE) {
        SAVE_LINE_MARKER(COND_ELSE);
        return;
    }
    if (DIRECTIVE_MODE == DIR_ELIF)
        SAVE_LINE_MARKER(COND_TAKEN);
}


static void near PARSE_IFDEF();
/* PARSE_IFDEF_DIRECTIVE: the #ifdef handler. */
static void near pascal PARSE_IFDEF_DIRECTIVE(int value)
{
    PARSE_IFDEF(value, 1);
}


/* PARSE_IFNDEF_DIRECTIVE: the #ifndef handler. */
static void near pascal PARSE_IFNDEF_DIRECTIVE(int value)
{
    PARSE_IFDEF(value, 0);
}


#include <dos.h>


/* PARSE_ELSE: #else met while compiling a taken branch (COND_TAKEN): skips to the
   matching #endif and pops the record. Anywhere else it is misplaced. CONDITION_STATE
   and CONDITION_MARK are probably used by the precompiled header code to know where the
   conditional stack stands. */
static void near pascal PARSE_ELSE(int value)
{
    if (LINE_RECORD != 0 &&
            ((int far *)MK_FP(LINE_POOL, (int near *)LINE_RECORD - 2))[0] == COND_TAKEN) {
        CHECK_DIRECTIVE_END(value);
        CONDITIONAL_SCAN(0, 0);
        LINE_RECORD -= 4;
        CONDITION_STATE = 0;
        CONDITION_MARK = LINE_RECORD;
    } else {
        SCAN_FINISH(value);
        REPORT_ERROR(MSG_MISPLACED_ELSE);
    }
}


#include <dos.h>


/* PARSE_ELIF: #elif met while compiling a taken branch: every later group is skipped,
   up to the matching #endif, and the record is popped. */
static void near pascal PARSE_ELIF(int value)
{
    if (LINE_RECORD != 0 &&
            ((int far *)MK_FP(LINE_POOL, (int near *)LINE_RECORD - 2))[0] == COND_TAKEN) {
        SCAN_FINISH(value);
        do
            CONDITIONAL_SCAN(1, 1);
        while (DIRECTIVE_MODE == DIR_ELIF || DIRECTIVE_MODE == DIR_ELSE);
        LINE_RECORD -= 4;
        CONDITION_STATE = 0;
        CONDITION_MARK = LINE_RECORD;
    } else {
        SCAN_FINISH(value);
        REPORT_ERROR(MSG_MISPLACED_ELIF);
    }
}


/* PARSE_ENDIF: #endif: pops the innermost conditional record. */
static void near pascal PARSE_ENDIF(int value)
{
    if (LINE_RECORD != 0) {
        LINE_RECORD -= 4;
        CONDITION_STATE = 0;
        CONDITION_MARK = LINE_RECORD;
    } else {
        REPORT_ERROR(MSG_MISPLACED_ENDIF);
    }
    CHECK_DIRECTIVE_END(value);
}


#include <dos.h>
#ifdef IDE
/* BCC_PARSE_LINE: #line in the IDE: the line is read and nothing is done with it, so
   that the message window and the debugger keep to the lines of the file being edited
   (inferred). */
static void near pascal BCC_PARSE_LINE(int input)
{
    TOKEN_PTR=TOKEN_TEXT_BUFFER;
    --INPUT_INDEX;
    LEX_READ(0,1);
    TOKEN_PTR=TOKEN_TEXT_BUFFER;
}
#else
extern unsigned int STRING_POOL_SEG;
/* BCC_PARSE_LINE: #line number ["file"]: the line is read with macros expanded. The
   next line will be number; the file name, if given and different, becomes
   CURRENT_FILE_NAME. */
static void near pascal BCC_PARSE_LINE(int input)
{
    int line;
    register char near *text;
    register char near *end;
    TOKEN_PTR=TOKEN_TEXT_BUFFER;
    --INPUT_INDEX;
    LEX_READ(0,1);
    TOKEN_PTR=TOKEN_TEXT_BUFFER;
    text=TOKEN_TRIM();
    line=0;
    if(!(_CTYPE[*text+1]&CT_DIGIT)) {
        REPORT_ERROR(MSG_UNKNOWN_PREPROCESSOR,(char far *)STR_LINE);
        return;
    }
    while(_CTYPE[*text+1]&CT_DIGIT) {
        line=line*10+*text-'0';
        ++text;
    }
    while(*text==' ') ++text;
    if(*text!=0) {
        end=text+STRING_LENGTH(text)-1;
        if(*text!='"' || *end!='"') {
            REPORT_ERROR(MSG_BAD_FILE_NAME_FORMAT);
            return;
        }
        ++text;
        *end=0;
        if(STRING_COMPARE_NOCASE(MK_FP(STRING_POOL_SEG,CURRENT_FILE_NAME),text)!=0) {
            CURRENT_FILE_NAME=POOL_ALLOC(&STRING_POOL_SEG,STRING_LENGTH(text)+1);
            STRING_COPY(MK_FP(STRING_POOL_SEG,CURRENT_FILE_NAME),text);
        }
    }
    LOGICAL_LINE=CURRENT_LINE=line-1;
}
#endif


#include <dos.h>

extern char  NAME_LIMIT;

/* SCAN_TOKEN: reads a name that starts with value into NAME_BUFFER (letters, digits,
   '_', cut to NAME_LIMIT characters) and returns the first character after it. */
int far pascal SCAN_TOKEN(int value)
{
    char far *p;

    p = NAME_BUFFER;
    while ((_CTYPE[value + 1] & CT_ALNUM) || value == '_') {
        if (p < (char far *)(NAME_BUFFER + NAME_LIMIT))
            *p++ = value;
        value = INPUT_INDEX >= INPUT_LIMIT ? INPUT_REFILL() :
            ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER, 0))[INPUT_INDEX++];
    }
    *p = 0;
    return value;
}


#include <dos.h>
extern int (far *EVAL_EXPRESSION)(void);
extern void far pascal DIRECTIVE_START(unsigned int);
#define GETBYTE (INPUT_INDEX>=INPUT_LIMIT ? INPUT_REFILL() : ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER,0))[INPUT_INDEX++])
/* CONDITIONAL_SCAN: skips the lines of a group that is not compiled, looking only at
   directive lines. depth counts nested conditionals. At depth 0:
   #endif ends the scan; #else ends it too unless skip is set (then
   another #else is misplaced); #elif, unless skip is set, has its
   expression evaluated and ends the scan if it is true.  allowed 0 means
   an #else or #elif here is misplaced.  The directive that ended the scan
   is left in DIRECTIVE_MODE.  End of input inside the group is an error
   naming the line where the scan began. */
static void near pascal CONDITIONAL_SCAN(int allowed,unsigned int skip)
{
    int value,line;
#ifdef TC101
#define enabled allowed
    register int depth;
#else
    register int enabled=allowed;
    register int depth;
#endif
    line=CURRENT_LINE;
    depth=0;
    for(;;) {
        value=SCAN_NEXT(GETBYTE);
        if(value==CHAR_EOF) {
            REPORT_ERROR(MSG_UNEXPECTED_END_FILE_42,line);
            return;
        } else if(value=='#') {
            DIRECTIVE_START(0);
            if(DIRECTIVE_MODE==DIR_IF || DIRECTIVE_MODE==DIR_IFDEF || DIRECTIVE_MODE==DIR_IFNDEF) ++depth;
            else if(DIRECTIVE_MODE==DIR_ENDIF) --depth;
            else if(DIRECTIVE_MODE==DIR_ELSE && depth==0) {
                if(enabled) {
                    if(!skip) --depth;
                    else enabled=0;
                } else REPORT_ERROR(MSG_MISPLACED_ELSE);
            } else if(DIRECTIVE_MODE==DIR_ELIF && depth==0) {
                if(!enabled) REPORT_ERROR(MSG_MISPLACED_ELIF);
                else if(!skip) {
                    --INPUT_INDEX;
                    if(EVAL_EXPRESSION() && TOKEN_CONST_VALUE!=0L) break;
                    continue;
                }
            }
            value=GETBYTE;
        }
        SCAN_FINISH(value);
        value=GETBYTE;
        if(depth<0) break;
        if(value=='\n' || value=='\r') LEX_NEWLINE((char)value);
    }
    --INPUT_INDEX;
}
#ifdef TC101
#undef enabled
#endif
#undef GETBYTE


extern char  TOKEN_LIMIT;

/* SCAN_WRITE: appends a byte to the token text buffer unchanged (used for marker bytes)
   and keeps the text zero-terminated. */
void far pascal SCAN_WRITE(char value)
{
    if (TOKEN_PTR < &TOKEN_LIMIT)
        *TOKEN_PTR++ = value;
    *TOKEN_PTR = 0;
}


/* SCAN_EMIT_FAR: appends a text character to the token text buffer. A character with
   the high bit set (except MARK_END) is preceded by MARK_LITERAL so it cannot be taken
   for a marker byte. Characters past EMIT_LIMIT are dropped. */
void far pascal SCAN_EMIT_FAR(char value)
{
    if (TOKEN_PTR < &EMIT_LIMIT) {
        if ((value & MARK_PARAMETER) && value != (char)MARK_END)
            *TOKEN_PTR++ = -1;
        *TOKEN_PTR++ = value;
    }
    *TOKEN_PTR = 0;
}


#ifndef IDE     /* the IDE has the same function in another overlay */
#include <dos.h>

extern void far pascal COMMENT_BLOCK_BODY(void);
extern void far pascal COMMENT_LINE_BODY(void);

/* SCAN_NEXT: skips blanks, comments and line splices starting at character value and
   returns the first other character (it has been consumed). A '/' or a backslash that
   does not start a comment or splice is returned as itself. */
int far pascal SCAN_NEXT(volatile int value)
{
    for (;;) {
        if (value == '/') {
            value = INPUT_INDEX >= INPUT_LIMIT ? INPUT_REFILL() :
                ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER, 0))[INPUT_INDEX++];
            if (value == '*') {
                COMMENT_BLOCK_BODY();
            } else {
                if (LANGUAGE_MODE != LANG_ANSI && value == '/') {
                    COMMENT_LINE_BODY();
                } else {
                    INPUT_INDEX--;
                    return '/';
                }
            }
        } else if (value == '\\') {
            value = INPUT_INDEX >= INPUT_LIMIT ? INPUT_REFILL() :
                ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER, 0))[INPUT_INDEX++];
            if (CHAR_CLASS[value + 1] == CHC_LINE_END) {
                LEX_NEWLINE(value);
            } else {
                INPUT_INDEX--;
                return '\\';
            }
        } else if (CHAR_CLASS[value + 1] != CHC_BLANK) {
            goto return_character;
        }
        value = INPUT_INDEX >= INPUT_LIMIT ? INPUT_REFILL() :
            ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER, 0))[INPUT_INDEX++];
    }
return_character:
    return value;
}
#endif
#ifdef TC101
/* 1.01 has these three in the same object */
#include "DIRTAIL.C"
#include "SKIPLINE.C"
#include "COMMENT.C"
#endif
