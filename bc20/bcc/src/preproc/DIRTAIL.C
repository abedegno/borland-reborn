/* target: ovr105_C137UNIT */
/* opts: -mm -O -Z -p -Y -y -B */
/* opts101: -a -mm -O -Z -p -Y -y */
/* Role: preprocessor: checks the rest of a directive line, skipping blanks, comments and
   line splices and reporting extra characters. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: one helper for the directive handlers in PREPROC.C, called
   once a directive's arguments have been read (after the file name of
   #include, the name of #undef, #ifdef and #ifndef, and after #else and
   #endif).  It reads the rest of the line, skipping blanks, comments and
   line splices, and stops in front of the line end.  Any other text is
   extra: in strict ANSI mode (LANGUAGE_MODE 1) it is reported as an
   illegal character; in every mode the rest of the line is then skipped
   with SCAN_FINISH. */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "LEXER.H"
#include "SYMCLASS.H"
#include "MSG.H"


#include <dos.h>
extern unsigned int INPUT_INDEX; extern unsigned int INPUT_LIMIT;
extern signed char  LANGUAGE_MODE;
extern unsigned char far pascal INPUT_REFILL(void);
extern void far pascal COMMENT_BLOCK_BODY(void);
extern void far pascal COMMENT_LINE_BODY(void);
extern void far pascal LEX_NEWLINE(char);
#ifdef TC101
extern void near pascal SCAN_FINISH(int);
#else
extern void far pascal SCAN_FINISH(int);
#endif
#define GETBYTE (INPUT_INDEX>=INPUT_LIMIT ? INPUT_REFILL() : ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER,0))[INPUT_INDEX++])
/* CHECK_DIRECTIVE_END: value is the first character after the directive's arguments. */
static void near pascal CHECK_DIRECTIVE_END(int value)
{
    for(;;) {
        switch(value) {
        case '\n':case '\r':
            --INPUT_INDEX;
        case CHAR_EOF:
            return;
        case '/':
            value=GETBYTE;
            if(value=='*') COMMENT_BLOCK_BODY();
            else if(LANGUAGE_MODE!=LANG_ANSI && value=='/') COMMENT_LINE_BODY();
            else --INPUT_INDEX;
            break;
        case '\\':
            value=GETBYTE;
            if(value=='\n' || value=='\r') LEX_NEWLINE((char)value);
            break;
        case '\t':case ' ':
            break;
        default:
            if(LANGUAGE_MODE==LANG_ANSI) REPORT_ERROR(MSG_ILLEGAL_CHARACTER_0X,value,value);
            SCAN_FINISH(value);
            return;
        }
        value=GETBYTE;
    }
}
#undef GETBYTE
