/* target: ovr081_C25UNIT */
/* opts: -mm -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* Role: diagnostic helpers (REPORT_DIAGNOSTIC_*, SKIP_TO_SYNC_TOKEN). Entry points:
   REPORT_DIAGNOSTIC_AT, REPORT_DIAGNOSTIC, REPORT_DIAGNOSTIC_LINE, REPORT_NAME_DIAGNOSTIC,
   REPORT_TOKEN_DIAGNOSTIC, REPORT_CURRENT_TOKEN, SKIP_TO_SYNC_TOKEN, SKIP_BRACE_GROUP (+3
   more). Map of all sources: docs/SOURCE-MAP.md. */
#include <dos.h>
#include "DIAG.H"
#include "TOKEN.H"
#include "POOL.H"
/* Overview: the parser's front door to the message printers. Parser code reports through
   REPORT_DIAGNOSTIC (position of the current token), REPORT_DIAGNOSTIC_LINE (line only),
   REPORT_NAME_DIAGNOSTIC (a name as the %s argument) or REPORT_TOKEN_DIAGNOSTIC /
   REPORT_CURRENT_TOKEN (the spelling of a token as the argument). All end in
   REPORT_DIAGNOSTIC_AT, which picks the printer from the message number: below
   FIRST_ERROR fatal (REPORT_FATAL), below FIRST_WARNING an error (REPORT_ERROR), else a
   warning (REPORT_WARNING;
   see MESSAGES.C for the numbering). For the time of the call it sets LOGICAL_LINE to
   the given line and FUNCTION_NAME_TEXT to the name of the function being compiled
   (BCC_TREE_SPECIAL), which the printer adds as "in function ...".
   Message arguments that are names are copied into DIAG_NAME_BUFFER, a 511-byte text
   buffer with a count in front; its text is the same memory as BCC_DEBUG_NAME. Each
   copy is appended after the previous one, so a message can take several names, and
   REPORT_DIAGNOSTIC_AT empties the buffer after printing. TYPESPEL.C appends to the
   same buffer.
   The file also holds the error-recovery skips used by the statement and declaration
   parsers: SKIP_TO_SYNC_TOKEN and SKIP_BRACE_GROUP. */
#ifdef TC101
/* 1.01 numbers its messages differently */
#define FIRST_ERROR 9       /* message numbers below it are fatal */
#define FIRST_WARNING 310   /* message numbers from it on are warnings */
#else
#define FIRST_ERROR 10      /* message numbers below it are fatal */
#define FIRST_WARNING 333   /* message numbers from it on are warnings */
#endif
#define S(n,o) AT_W(SYMBOL_POOL_SEG,(unsigned int)(n)+(o))
#define M(n,o) AT_W(MEMBER_SEGMENT,(unsigned int)(n)+(o))
#define NAME(n) (*(struct NameRecord far *)MK_FP(NAME_POOL_SEG,(n)))

/* APPEND_NAME_BYTE: appends one byte to buffer; bytes beyond its 511 are dropped. */
static void near pascal APPEND_NAME_BYTE(unsigned char value,struct NameBuffer far *buffer)
{
    if(buffer->count<sizeof(buffer->text))
        buffer->text[buffer->count++]=value;
}
/* APPEND_NAME_TEXT: appends the 0-terminated text (without its 0) to buffer. */
static void near pascal APPEND_NAME_TEXT(char far *text,struct NameBuffer far *buffer)
{
    unsigned char value;
    while((value=*text++)!=0)
        APPEND_NAME_BYTE(value,buffer);
}

/* REPORT_DIAGNOSTIC_AT: reports message code with up to two printf arguments first and
   second (each passed as a long so that either a far string pointer or a long number
   fits) at source line line. column is not used. Any error or fatal message clears
   NO_ERRORS_YET, probably so no more code is generated for the file. While
   IN_ERROR_RECOVERY is set (by SKIP_BRACE_GROUP and by the expression parser OPPREC.C,
   probably while tokens are skipped or parsed a second time) only fatal messages are
   printed. Warnings are also dropped while SUPPRESS_WARNINGS_DEPTH is nonzero. In C++
   (CPP_MODE) the function name is spelled with its class and parameters
   (FORMAT_SYMBOL); not while STARTUP_BODY_ACTIVE is set. */
#ifdef IDE
extern unsigned int LOGICAL_COLUMN;
#endif
void far pascal REPORT_DIAGNOSTIC_AT(register int code,long first,long second,
                       unsigned int line,unsigned int column)
{
    unsigned int saved_line;
    char far *saved_name;
    saved_line=LOGICAL_LINE;
    saved_name=FUNCTION_NAME_TEXT;
    if(code<FIRST_WARNING)
        NO_ERRORS_YET=0;
    if(!IN_ERROR_RECOVERY || code<FIRST_ERROR) {
        LOGICAL_LINE=line;
#ifdef IDE
        LOGICAL_COLUMN=column;      /* the IDE puts the cursor on the error */
#endif
        if(BCC_TREE_SPECIAL && !STARTUP_BODY_ACTIVE)
            FUNCTION_NAME_TEXT=CPP_MODE?FORMAT_SYMBOL(BCC_TREE_SPECIAL):SYMBOL_NAME_TEXT(BCC_TREE_SPECIAL);
        else
            FUNCTION_NAME_TEXT=0;
        if(code<FIRST_ERROR)
            REPORT_FATAL(code,first,second);
        else if(code<FIRST_WARNING)
            REPORT_ERROR(code,first,second);
        else if(!SUPPRESS_WARNINGS_DEPTH)
            REPORT_WARNING(code,first,second);
        LOGICAL_LINE=saved_line;
        FUNCTION_NAME_TEXT=saved_name;
    }
    DIAG_NAME_BUFFER.count=0;
}

/* REPORT_DIAGNOSTIC: reports message code at the current line and column. */
void far pascal REPORT_DIAGNOSTIC(int code,long first,long second)
{
    REPORT_DIAGNOSTIC_AT(code,first,second,CURRENT_TOKEN_RECORD.location[LOC_LINE],CURRENT_TOKEN_RECORD.location[LOC_COLUMN]);
}
/* REPORT_DIAGNOSTIC_LINE: reports message code at the current line, without a column. */
void far pascal REPORT_DIAGNOSTIC_LINE(int code,long first,long second)
{
    REPORT_DIAGNOSTIC_AT(code,first,second,CURRENT_TOKEN_RECORD.location[LOC_LINE],0);
}
/* REPORT_NAME_DIAGNOSTIC: name: a NAME_POOL record; its text becomes the message's %s argument. */
void far pascal REPORT_NAME_DIAGNOSTIC(int code,unsigned int name)
{
    REPORT_DIAGNOSTIC_AT(code,(long)NAME_TEXT_COPY(name),0L,CURRENT_TOKEN_RECORD.location[LOC_LINE],CURRENT_TOKEN_RECORD.location[LOC_COLUMN]);
}
/* REPORT_TOKEN_DIAGNOSTIC: reports code at token's position; the argument is the
   identifier's name for an identifier token (kind 0x31), else the token's text from
   TOKEN_NAMES. */
void far pascal REPORT_TOKEN_DIAGNOSTIC(struct TokenRecord far *token,int code)
{
    REPORT_DIAGNOSTIC_AT(code,(long)NAME_TEXT_COPY(token->kind==TOK_IDENT?token->name:TOKEN_NAMES[token->kind]),
        0L,token->location[LOC_LINE],token->location[LOC_COLUMN]);
}
/* REPORT_CURRENT_TOKEN: the same at the current token. */
void far pascal REPORT_CURRENT_TOKEN(int code)
{
    REPORT_TOKEN_DIAGNOSTIC(&CURRENT_TOKEN_RECORD,code);
}
/* SKIP_TO_SYNC_TOKEN: panic-mode recovery: skips tokens until token or any
   synchronizing token (TYPE_FLAGS bit 0x200, probably ';', '}' and the like, and end of
   input). */
void far pascal SKIP_TO_SYNC_TOKEN(unsigned int token)
{
    while(!(TYPE_FLAGS[CURRENT_TOKEN]&0x200) && CURRENT_TOKEN!=token)
        ADVANCE_TOKEN();
}
/* SKIP_BRACE_GROUP: skips a function body or similar after an error: first tokens with
   TYPE_FLAGS bit 0x1000, then, if a '{' follows, everything up to its matching '}' (or
   end of input, token 0). Sets IN_ERROR_RECOVERY, which stops REPORT_DIAGNOSTIC_AT from
   printing non-fatal messages from then on; it is cleared elsewhere (INIT_PARSER,
   INLINEXP.C). */
void far pascal SKIP_BRACE_GROUP(void)
{
    register int nesting;
    nesting=0;
    IN_ERROR_RECOVERY=1;
    while(TYPE_FLAGS[CURRENT_TOKEN]&0x1000)
        ADVANCE_TOKEN();
    if(CURRENT_TOKEN==TOK_LBRACE) {
        do {
            if(CURRENT_TOKEN==TOK_LBRACE)
                ++nesting;
            if(CURRENT_TOKEN==TOK_RBRACE)
                --nesting;
            ADVANCE_TOKEN();
        } while(nesting && CURRENT_TOKEN!=0);
    }
}
/* NAME_TEXT_COPY: copies the text of NAME_POOL record name into DIAG_NAME_BUFFER and
   returns a far pointer to the copy (valid until the next diagnostic). name 0 gives "".
   A name record holds the text's offset and a near pointer to the word that holds its
   segment. */
char far * far pascal NAME_TEXT_COPY(register unsigned int name)
{
    char far *result;
    char far *text;
    if(!name)
        return EMPTY_NAME;
    result=BCC_DEBUG_NAME+DIAG_NAME_BUFFER.count;
    text=MK_FP(*NAME(name).segment,NAME(name).offset);
    APPEND_NAME_TEXT(text,&DIAG_NAME_BUFFER);
    APPEND_NAME_BYTE(0,&DIAG_NAME_BUFFER);
    return result;
}
/* SYMBOL_NAME_TEXT: the name of a symbol (SYM_NAME, offset 2) as text, or "" if it has none. */
char far * far pascal SYMBOL_NAME_TEXT(register unsigned int symbol)
{
    return S(symbol,SYM_NAME)==0?EMPTY_NAME:NAME_TEXT_COPY(S(symbol,SYM_NAME));
}
/* MEMBER_NAME_TEXT: the name of a class member (MEMB_NAME, offset 2) as text, or "" if it has none. */
char far * far pascal MEMBER_NAME_TEXT(register unsigned int member)
{
    return M(member,MEMB_NAME)==0?EMPTY_NAME:NAME_TEXT_COPY(M(member,MEMB_NAME));
}
