/* target: ovr107_C133UNIT */
/* Role: lexer and input: the input stack: opening source files, macro-expansion and
   argument contexts, buffer refill, string literal copying, input position, source echo.
   Entry points: OPEN_SOURCE_FILE, POP_INPUT_CONTEXT, PUSH_MACRO_EXPANSION, BCC_INPUT_BYTE,
   BCC_INPUT_STRING, BCC_INPUT_STRING_PTR, INPUT_REFILL, COPY_STRING_LITERAL (+4 more). Map
   of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -O -Z -p -Y -y */
/* Overview: the input stack under the lexer.  The lexer reads bytes from
   one buffer (INPUT_BUFFER holds the near address of a variable that holds
   the buffer's segment; INPUT_INDEX and INPUT_LIMIT are offsets in it) and
   calls INPUT_REFILL when INPUT_INDEX reaches INPUT_LIMIT.  What the buffer
   holds depends on the input context on top of the stack (CONTEXT_PTR, a
   record in CONTEXT_SEG; fields CTX_*; CTX_PREV links to the outer
   context).  CTX_KIND says what kind of context it is:
     a DOS file handle: a source or #include file, read 4096 bytes at a
       time into a buffer that follows the context record; at the end of
       the file the buffer becomes EOF_BUFFER_TEXT (a line end, then the
       end-of-input byte 26);
     CTX_IS_MACRO: a macro expansion, reading a macro definition (POOL_E or POOL_F; the
       parity of the offset picks the pool) or a macro argument's text (POOL_A or
       TOKEN_POOL);
     CTX_IS_STRING: a plain string pushed back into the input (BCC_INPUT_STRING).
   Pushing saves the read position of the old top in its context and loads
   the new one; popping does the reverse.  CURRENT_FILE_CONTEXT is the
   innermost file context, the one line numbers and positions refer to.
   Macro expansion works through INPUT_REFILL: a macro's text is fed to
   the lexer one chunk at a time, a chunk ending at the next marker byte
   (0x80 or above: a parameter, # or ## operator, no-expand mark), and
   INPUT_REFILL then acts on the marker (pushes the argument's text, turns
   a # parameter into a string, ...).  While a macro is being expanded its
   name's HLINK_MACRO is cleared so it cannot expand itself; it is put
   back when its context is popped.  MACRO_EXPANSION_DEPTH counts open
   expansions; when it drops to 0 the argument pools are emptied.
   Popped macro contexts are kept on FREE_MACRO_CONTEXT_LIST for reuse.
   The last functions (SEEK_ECHO_FILE, DUMP_SOURCE_LINES and helpers) are
   separate: they read source lines through the file handle again to copy
   them into assembly output as comments, probably for -S listings with
   source lines. */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "LEXER.H"
#include "TOKEN.H"
#include "MSG.H"
#include "POOL.H"
#include "IDE.H"
#ifdef TC101       /* the two versions keep other variables in registers */
#define REGISTER_101 register
#define REGISTER_20
extern unsigned char OPTION_LINE_NUMBERS,OPTION_SOURCE_DEBUG,COMPILER_MODE;
#else
#define REGISTER_101
#define REGISTER_20 register
#endif
#ifdef IDE          /* a source may be an editor's text, which has a position of its own */
#define RTL_LSEEK IDE_LSEEK
#endif


extern unsigned int INPUT_INDEX; extern unsigned int INPUT_LIMIT;
/* BCC_INPUT_POP: pops the input stack: makes the outer context current and reloads the
   buffer variables from its saved read position. The caller releases the popped record. */
static void near pascal BCC_INPUT_POP(void)
{
    register unsigned int cursor;
    cursor=CTX_W(CONTEXT_PTR,CTX_PREV);
    CONTEXT_PTR=cursor;
    INPUT_BUFFER=CTX_W(cursor,CTX_BUFFER_SEG_VAR);
    INPUT_INDEX=CTX_W(cursor,CTX_BUFFER_BASE)+CTX_W(cursor,CTX_READ_POS);
    INPUT_LIMIT=CTX_W(cursor,CTX_BUFFER_BASE)+CTX_W(cursor,CTX_LENGTH);
}


/* BCC_INPUT_PUSH: pushes context onto the input stack: saves the current read position
   in the old top, links the new record to it and makes its buffer current. */
static void near pascal BCC_INPUT_PUSH(register unsigned int context)
{
    if(CONTEXT_PTR!=0)
        CTX_W(CONTEXT_PTR,CTX_READ_POS)=INPUT_INDEX-CTX_W(CONTEXT_PTR,CTX_BUFFER_BASE);
    CTX_W(context,CTX_PREV)=CONTEXT_PTR;
    CONTEXT_PTR=context;
    INPUT_BUFFER=CTX_W(context,CTX_BUFFER_SEG_VAR);
    INPUT_INDEX=CTX_W(context,CTX_BUFFER_BASE)+CTX_W(context,CTX_READ_POS);
    INPUT_LIMIT=CTX_W(context,CTX_BUFFER_BASE)+CTX_W(context,CTX_LENGTH);
}


extern unsigned int STRING_POOL_SEG;
extern unsigned int far pascal POOL_ALLOC(unsigned int far *,unsigned int);
extern unsigned int far pascal NEW_SERIAL_NODE(unsigned int);
static void near pascal BCC_INPUT_PUSH(unsigned int);
void far pascal BCC_INPUT_STRING(char far *);

/* OPEN_SOURCE_FILE: returns 0 if the file cannot be opened, else 1. The context record
   (CTX_FILE_SIZE bytes, then the buffer) saves the including file's name, line and
   conditional state so POP_INPUT_CONTEXT can restore them. A line end is pushed in
   front of the file's text, so the first real line is line 1 and a '#' on it is seen as
   the start of a line. The new file gets its own serial node (LEX_FILE_SERIAL_NODE),
   which identifies it in token positions. */
unsigned int far pascal OPEN_SOURCE_FILE(char far *path)
{
    register unsigned int context;
    register int handle;
#ifdef IDE
    unsigned int segment;
    segment=FP_SEG(path);
    handle=IDE_OPEN(&segment,FP_OFF(path),0);
#else
    handle=RTL_OPEN(path,0);
#endif
    if(handle==-1) return 0;
    context=POOL_ALLOC(&CONTEXT_SEG,CTX_FILE_SIZE+INPUT_BUFFER_SIZE);
    CTX_W(context,CTX_FILE_HANDLE)=handle;
    CTX_W(context,CTX_LENGTH)=0;
    CTX_W(context,CTX_BUFFER_SEG_VAR)=(unsigned int)&CONTEXT_SEG;
    CTX_W(context,CTX_BUFFER_BASE)=context+CTX_FILE_SIZE;
    CTX_W(context,CTX_READ_POS)=0;
    CTX_W(context,CTX_SAVED_FILE_NAME)=CURRENT_FILE_NAME;
    CTX_W(context,CTX_SAVED_LINE)=CURRENT_LINE;
    CTX_W(context,CTX_SAVED_LINE_RECORD)=LINE_RECORD;
    BCC_INPUT_PUSH(context);
    CURRENT_FILE_CONTEXT=context;
    CURRENT_FILE_NAME=POOL_ALLOC(&STRING_POOL_SEG,STRING_LENGTH(path)+1);
#ifdef IDE
    CURRENT_FILE_POOL=&STRING_POOL_SEG;
#endif
    STRING_COPY((char far *)MK_FP(STRING_POOL_SEG,CURRENT_FILE_NAME),path);
    CURRENT_LINE=0;
    BCC_INPUT_STRING(STR_NEWLINE_INPUT);
    CTX_W(context,CTX_FILE_POS)=0;
#ifdef IDE
    STATUS_FILE_CHANGED=1;
    ABORT_AFTER_BREAK();
#endif
#ifdef TC101       /* 1.01 numbers the files only when something uses the numbers */
    if(OPTION_LINE_NUMBERS || OPTION_SOURCE_DEBUG || COMPILER_MODE)
#endif
    {
        CTX_W(context,CTX_SAVED_SERIAL_NODE)=LEX_FILE_SERIAL_NODE;
        LEX_FILE_SERIAL_NODE=NEW_SERIAL_NODE(CURRENT_FILE_NAME);
    }
    return 1;
}


/* RETURN_MINUS_ONE_STUB: nothing calls it. */

static int near pascal RETURN_MINUS_ONE_STUB(void)
{
    return -1;
}


extern unsigned int far pascal CLONE_NODE_NEW_SERIAL(unsigned int);
extern void far pascal REPLAY_PREAMBLE(void);
static void near pascal BCC_INPUT_POP(void);
#define C(o,n) FAR_W(CONTEXT_SEG,(o),(n))

/* POP_INPUT_CONTEXT: returns 1 if a context was popped and reading can go on, 0 at the
   end of the main file (or with an empty stack). String and macro contexts are simply
   popped. For a file: an #if left open in it is reported unless quiet (LINE_RECORD is
   probably the innermost open conditional, and the word before it in LINE_POOL its line
   number); the file is closed and the including file's name, line and serial node are
   restored. When reading returns to the main file, REPLAY_PREAMBLE (PCH.C) is called
   for the precompiled-header logic. quiet is nonzero when unwinding after a fatal error
   (OPTIONS.C pops every context that way). */
unsigned int far pascal POP_INPUT_CONTEXT(REGISTER_20 unsigned int quiet)
{
    register unsigned int context;
    if(CONTEXT_PTR==0) return 0;
    if(C(CONTEXT_PTR,CTX_FILE_HANDLE)==CTX_IS_STRING) {
        CONTEXT_SEG_USED=0;
        CONTEXT_SEG_UNIT=CONTEXT_PTR;
        BCC_INPUT_POP();
        return 1;
    }
    context=CONTEXT_PTR;
    /* Strings were dealt with above; the case stands here again. */
    switch(C(CONTEXT_PTR,CTX_FILE_HANDLE)) {
    case CTX_IS_STRING:
    case CTX_IS_MACRO:
        CONTEXT_SEG_USED=0;
        CONTEXT_SEG_UNIT=CONTEXT_PTR;
        BCC_INPUT_POP();
        return 1;
    }
    if(C(context,CTX_SAVED_LINE_RECORD)!=LINE_RECORD && !quiet) REPORT_ERROR(MSG_UNEXPECTED_END_FILE_42,FAR_W(LINE_POOL,LINE_RECORD,-2));
    LINE_RECORD=C(context,CTX_SAVED_LINE_RECORD);
    RTL_CLOSE(C(CONTEXT_PTR,CTX_FILE_HANDLE));
    if(C(CONTEXT_PTR,CTX_PREV)==0) return 0;
    CURRENT_LINE=C(context,CTX_SAVED_LINE);
#ifdef TC101
    if(!quiet && (OPTION_LINE_NUMBERS || OPTION_SOURCE_DEBUG || COMPILER_MODE))
#endif
        LEX_FILE_SERIAL_NODE=CLONE_NODE_NEW_SERIAL(C(context,CTX_SAVED_SERIAL_NODE));
    LOGICAL_LINE=CURRENT_LINE;
#ifdef IDE
    STATUS_FILE_CHANGED=1;
#endif
    CURRENT_FILE_NAME=C(context,CTX_SAVED_FILE_NAME);
#ifdef IDE
    CURRENT_FILE_POOL=&STRING_POOL_SEG;
#endif
    CONTEXT_SEG_USED=0;
    CONTEXT_SEG_UNIT=CONTEXT_PTR;
    BCC_INPUT_POP();
    CURRENT_FILE_CONTEXT=CONTEXT_PTR;
    FREE_MACRO_CONTEXT_LIST=0;
#ifndef TC101      /* 1.01 has no precompiled headers */
    if(C(CONTEXT_PTR,CTX_PREV)==0 && !quiet) REPLAY_PREAMBLE();
#endif
    return 1;
}
#undef C

#ifdef IDE
/* SET_LOGICAL_COLUMN: only in the IDE: LOGICAL_COLUMN becomes the distance of the read
   position from TOKEN_POSITION, probably the position of the line's start. */
extern unsigned long TOKEN_POSITION;
void far pascal SET_LOGICAL_COLUMN(void)
{
    LOGICAL_COLUMN=CTX_W(CURRENT_FILE_CONTEXT,CTX_FILE_POS) + (CONTEXT_PTR==CURRENT_FILE_CONTEXT ? INPUT_INDEX-((unsigned int far *)MK_FP(CONTEXT_SEG,CURRENT_FILE_CONTEXT))[4] : ((unsigned int far *)MK_FP(CONTEXT_SEG,CURRENT_FILE_CONTEXT))[2])-TOKEN_POSITION;
}

/* BEGIN_EXPRESSION_TEXT: only in the IDE: makes the text at offset text of a pool the
   input, as CTX_IS_EXPRESSION, and reads the first token. For expressions of the
   debugger. */
void far pascal BEGIN_EXPRESSION_TEXT(unsigned int near *pool,unsigned int text)
{
    unsigned int context;
    COMPILER_USE=3;
    INIT_LEXER_STATE();
    context=POOL_ALLOC(&CONTEXT_SEG,CTX_FILE_SIZE);
    CTX_W(context,CTX_KIND)=CTX_IS_EXPRESSION;
    CTX_W(context,CTX_LENGTH)=STRING_LENGTH((char far *)MK_FP(*pool,text));
    CTX_W(context,CTX_BUFFER_SEG_VAR)=(unsigned int)pool;
    CTX_W(context,CTX_BUFFER_BASE)=text;
    CTX_W(context,CTX_READ_POS)=0;
    CTX_W(context,CTX_SAVED_FILE_NAME)=0;
    CTX_W(context,CTX_SAVED_LINE)=0;
    CTX_W(context,CTX_SAVED_LINE_RECORD)=0;
    CONTEXT_PTR=0;
    BCC_INPUT_PUSH(context);
    CURRENT_FILE_CONTEXT=context;
    CURRENT_FILE_NAME=0;
    CURRENT_LINE=0;
    LOGICAL_LINE=0;
    CTX_W(context,CTX_FILE_POS)=0;
    ADVANCE_TOKEN();
}

/* PARSE_EXPRESSION_TEXT: only in the IDE: the node of the expression in that text. With
   one_expression set a comma may follow (the rest is then probably a format, as in the
   Watch window). */
unsigned int far pascal PARSE_EXPRESSION_TEXT(unsigned int near *pool,unsigned int text,int one_expression)
{
    unsigned int node;
    BEGIN_EXPRESSION_TEXT(pool,text);
    node=one_expression ? PARSE_ASSIGNMENT_EXPR(8) : PARSE_COMMA_EXPRESSION(7);
    if(CURRENT_TOKEN!=0 && (!one_expression || CURRENT_TOKEN!=TOK_COMMA))
        REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
    return node;
}
#endif


extern unsigned int HASH_CHAIN_LINK_SEG;
#define C(o,n) FAR_W(CONTEXT_SEG,(o),(n))

/* PUSH_MACRO_EXPANSION: macro: the name record (HASH_CHAIN_LINK_SEG) of the macro, or 0
   for an anonymous text such as an argument being pre-expanded; its definition is
   disabled for the duration. arguments: the POOL_A list of collected arguments, or 0.
   token: the offset of the macro text (odd in POOL_F, even in POOL_E); its first byte
   is the parameter count and is skipped. The first chunk runs up to the first marker
   byte. */
void far pascal PUSH_MACRO_EXPANSION(unsigned int macro,unsigned int arguments,REGISTER_20 unsigned int token)
{
    register unsigned int context;
    unsigned char far *cursor;
    REGISTER_101 unsigned int length;
    if(macro) HLINK_W(macro,HLINK_MACRO)=0;
    if(FREE_MACRO_CONTEXT_LIST) {
        context=FREE_MACRO_CONTEXT_LIST;
        FREE_MACRO_CONTEXT_LIST=C(context,CTX_PREV);
    } else {
        context=POOL_ALLOC(&CONTEXT_SEG,CTX_MACRO_SIZE);
        C(context,CTX_KIND)=CTX_IS_MACRO;
    }
    C(context,CTX_READ_POS)=0;
    C(context,CTX_BUFFER_SEG_VAR)=(unsigned int)((token&1)?&POOL_F:&POOL_E);
    cursor=(unsigned char far *)MK_FP((token&1)?POOL_F:POOL_E,token);
    ++cursor;
    length=0;
    while(*cursor!=0 && (*cursor&MARK_PARAMETER)==0) { ++cursor; ++length; }
    C(context,CTX_LENGTH)=length;
    C(context,CTX_MACRO_HLINK)=macro;
    C(context,CTX_MACRO_DEF)=token;
    C(context,CTX_MACRO_ARGS)=arguments;
    C(context,CTX_BUFFER_BASE)=token+1;
    BCC_INPUT_PUSH(context);
}
#undef C


/* BCC_INPUT_BYTE: returns the byte of macro text at offset (POOL_F if odd, POOL_E if
   even). */
unsigned char far pascal BCC_INPUT_BYTE(register unsigned int offset)
{
    return *((unsigned char far *)MK_FP((offset&1) ? POOL_F : POOL_E,offset));
}


extern unsigned int MACRO_EXPANSION_DEPTH;
/* PUSH_ARGUMENT_TEXT: pushes an input context that reads a macro argument's text in POOL_A. */
static void near pascal PUSH_ARGUMENT_TEXT(unsigned int offset)
{
    register unsigned int context;
    register unsigned int length;
    unsigned char far *cursor;
    if(FREE_MACRO_CONTEXT_LIST) {
        context=FREE_MACRO_CONTEXT_LIST;
        FREE_MACRO_CONTEXT_LIST=CTX_W(context,CTX_PREV);
    } else {
        context=POOL_ALLOC(&CONTEXT_SEG,CTX_MACRO_SIZE);
        CTX_W(context,CTX_KIND)=CTX_IS_MACRO;
    }
    CTX_W(context,CTX_READ_POS)=0;
    cursor=(unsigned char far *)MK_FP(POOL_A,offset);
    length=0;
    while(*cursor!=0 && (*cursor&MARK_PARAMETER)==0) { ++cursor; ++length; }
    CTX_W(context,CTX_LENGTH)=length;
    CTX_W(context,CTX_MACRO_HLINK)=0;
    CTX_W(context,CTX_MACRO_DEF)=0;
    CTX_W(context,CTX_MACRO_ARGS)=0;
    CTX_W(context,CTX_BUFFER_SEG_VAR)=(unsigned int)&POOL_A;
    CTX_W(context,CTX_BUFFER_BASE)=offset;
    ++MACRO_EXPANSION_DEPTH;
    BCC_INPUT_PUSH(context);
}


/* PUSH_ARGUMENT_TOKENS: pushes an input context that reads a value in TOKEN_POOL. */
static void near pascal PUSH_ARGUMENT_TOKENS(unsigned int offset)
{
    register unsigned int context;
    register unsigned int length;
    unsigned char far *cursor;
    if(FREE_MACRO_CONTEXT_LIST) {
        context=FREE_MACRO_CONTEXT_LIST;
        FREE_MACRO_CONTEXT_LIST=CTX_W(context,CTX_PREV);
    } else {
        context=POOL_ALLOC(&CONTEXT_SEG,CTX_MACRO_SIZE);
        CTX_W(context,CTX_KIND)=CTX_IS_MACRO;
    }
    CTX_W(context,CTX_READ_POS)=0;
    cursor=(unsigned char far *)MK_FP(TOKEN_POOL,offset);
    length=0;
    while(*cursor!=0) {
        if(*cursor&MARK_PARAMETER)
            break;
        else if(*cursor==CHAR_EOF) break;
        ++cursor;
        ++length;
    }
    CTX_W(context,CTX_LENGTH)=length;
    CTX_W(context,CTX_MACRO_HLINK)=0;
    CTX_W(context,CTX_MACRO_DEF)=0;
    CTX_W(context,CTX_MACRO_ARGS)=0;
    CTX_W(context,CTX_BUFFER_SEG_VAR)=(unsigned int)&TOKEN_POOL;
    CTX_W(context,CTX_BUFFER_BASE)=offset;
    ++MACRO_EXPANSION_DEPTH;
    BCC_INPUT_PUSH(context);
}


/* BCC_INPUT_STRING: pushes a string as input (CTX_IS_STRING), so the lexer reads it
   next. Used for the line end before each file, the digits of __LINE__ and the quote
   that starts a stringized argument. The string's segment is kept in STRING_DATA, so
   only one far string can be pushed at a time. */
void far pascal BCC_INPUT_STRING(char far *text)
{
    unsigned int node;
    STRING_DATA=FP_SEG(text);
    node=POOL_ALLOC(&CONTEXT_SEG,CTX_STRING_SIZE);
    CTX_W(node,CTX_KIND)=CTX_IS_STRING;
    CTX_W(node,CTX_BUFFER_SEG_VAR)=(unsigned int)&STRING_DATA;
    CTX_W(node,CTX_BUFFER_BASE)=FP_OFF(text);
    CTX_W(node,CTX_READ_POS)=0;
    CTX_W(node,CTX_LENGTH)=STRING_LENGTH(text);
    BCC_INPUT_PUSH(node);
}


/* -Z: ES is kept across far stores into the same segment. */
/* BCC_INPUT_STRING_PTR: like BCC_INPUT_STRING, but the string is given as the near
   address of a variable holding its segment (as pools are) and an offset. */
void far pascal BCC_INPUT_STRING_PTR(register unsigned int segment_word,unsigned int offset)
{
    register unsigned int context;
    context=POOL_ALLOC(&CONTEXT_SEG,CTX_STRING_SIZE);
    CTX_W(context,CTX_KIND)=CTX_IS_STRING;
    CTX_W(context,CTX_BUFFER_SEG_VAR)=segment_word;
    CTX_W(context,CTX_BUFFER_BASE)=offset;
    CTX_W(context,CTX_READ_POS)=0;
    CTX_W(context,CTX_LENGTH)=STRING_LENGTH((char far *)MK_FP(*((unsigned int near *)segment_word),offset));
    BCC_INPUT_PUSH(context);
}


extern unsigned int PENDING_STRING_TEXT;
extern unsigned char MACRO_MARK_FC_PENDING;
void far pascal BCC_INPUT_STRING(char far *);
#define C(o,n) FAR_W(CONTEXT_SEG,(o),(n))
#define CONTEXT(o) ((unsigned int far *)MK_FP(CONTEXT_SEG,(o)))
#define SEGMENT_OF(w) (*(unsigned int near *)(w))
#define BUFFER_SEGMENT SEGMENT_OF(INPUT_BUFFER)
#define DATA_SEGMENT FP_SEG((void far *)&STRING_DATA)
/* Skip to macro argument number (value&0x7F); argument offsets are in POOL_A. */
#define FIND_ARGUMENT() \
    argument=C(context,CTX_MACRO_ARGS); \
    value&=0x7F; \
    while(value>1) { \
        argument+=2; \
        argument+=STRING_LENGTH((char far *)MK_FP(POOL_A,argument))+1; \
        --value; \
    }

/* INPUT_REFILL: called when INPUT_INDEX has reached INPUT_LIMIT: returns the next input
   byte (and consumes it), after loading more input. For a file context that means
   reading the next 4096 bytes; for a macro context, acting on the marker byte that
   ended the chunk (see below); a finished string or macro context is popped and reading
   goes on in the outer one. Loops until some byte is available. */
unsigned char far pascal INPUT_REFILL(void)
{
    register unsigned int context;
    register unsigned int cursor;
    int value;
    unsigned int argument;
    for(;;) {
        switch(C(CONTEXT_PTR,CTX_KIND)) {
        default:
#ifndef TC101      /* 1.01 reads again even when EOF_BUFFER_TEXT is the buffer */
            if(SEGMENT_OF(C(CONTEXT_PTR,CTX_BUFFER_SEG_VAR))==DATA_SEGMENT) value=0;
            else
#endif
#ifdef IDE
            value=IDE_READ(C(CONTEXT_PTR,CTX_FILE_HANDLE),(unsigned int near *)C(CONTEXT_PTR,CTX_BUFFER_SEG_VAR),C(CONTEXT_PTR,CTX_BUFFER_BASE),INPUT_BUFFER_SIZE);
#else
            value=RTL_READ(C(CONTEXT_PTR,CTX_FILE_HANDLE),
                       MK_FP(SEGMENT_OF(C(CONTEXT_PTR,CTX_BUFFER_SEG_VAR)),C(CONTEXT_PTR,CTX_BUFFER_BASE)),INPUT_BUFFER_SIZE);
#endif
            if(value>0) {
                C(CONTEXT_PTR,CTX_FILE_POS)+=C(CONTEXT_PTR,CTX_LENGTH);
                C(CONTEXT_PTR,CTX_LENGTH)=value;
                C(CONTEXT_PTR,CTX_READ_POS)=1;
                INPUT_INDEX=C(CONTEXT_PTR,CTX_BUFFER_BASE);
                INPUT_LIMIT=C(CONTEXT_PTR,CTX_BUFFER_BASE)+value;
                return AT_B(BUFFER_SEGMENT,INPUT_INDEX++);
            }
#ifdef IDE
            /* fall through */
        case CTX_IS_EXPRESSION:       /* the end of a debugger's expression */
            --LINES_COMPILED;
#endif
            STRING_DATA=DATA_SEGMENT;
            C(CONTEXT_PTR,CTX_BUFFER_SEG_VAR)=(unsigned int)&STRING_DATA;
            C(CONTEXT_PTR,CTX_READ_POS)=1;
            C(CONTEXT_PTR,CTX_LENGTH)=2;
            C(CONTEXT_PTR,CTX_BUFFER_BASE)=(unsigned int)EOF_BUFFER_TEXT;
            INPUT_BUFFER=(unsigned int)&STRING_DATA;
            INPUT_INDEX=(unsigned int)(EOF_BUFFER_TEXT+1);
            INPUT_LIMIT=(unsigned int)(EOF_BUFFER_TEXT+2);
            return '\n';
        /* Macro context: the current chunk is used up.  The byte at
           INPUT_LIMIT is the marker that ended it; 0 is the end of the whole
           text, which pops the context. */
        case CTX_IS_MACRO:
            context=CONTEXT_PTR;
            if((value=AT_B(BUFFER_SEGMENT,INPUT_LIMIT))==0) {
                if(C(context,CTX_MACRO_HLINK)) HLINK_W(C(context,CTX_MACRO_HLINK),HLINK_MACRO)=C(context,CTX_MACRO_DEF);
                --MACRO_EXPANSION_DEPTH;
                if(MACRO_EXPANSION_DEPTH==0) {
                    POOL_A_USED=0;
                    POOL_A_UNIT=1;
                    TOKEN_POOL_USED=0;
                    TOKEN_POOL_UNIT=1;
                    FREE_MACRO_CONTEXT_LIST=0;
                    CONTEXT_SEG_USED=0;
                    CONTEXT_SEG_UNIT=CONTEXT_PTR;
                    BCC_INPUT_POP();
                } else {
                    BCC_INPUT_POP();
                    C(context,CTX_PREV)=FREE_MACRO_CONTEXT_LIST;
                    FREE_MACRO_CONTEXT_LIST=context;
                }
                break;
            }
            /* Act on the marker byte: MARK_PASTE is ## (the argument after it is used
               unexpanded), MARK_STRINGIZE is # (the argument becomes a string:
               PENDING_STRING_TEXT points at its raw text and a '"' is pushed for the
               lexer to start a string literal), MARK_NO_EXPAND is for the next name,
               MARK_LITERAL for the next byte, other values are a parameter: the
               expanded argument text, or the raw text if a ## follows. */
            cursor=INPUT_LIMIT+1;
            switch(value) {
            case MARK_END:
                break;
            case MARK_PASTE:
                MACRO_MARK_FE_SEEN=1;
                value=AT_B(BUFFER_SEGMENT,cursor);
                if((value&MARK_PARAMETER) && value<MARK_END) {
                    ++cursor;
                    value&=0x7F;    /* masked again in FIND_ARGUMENT */
                    FIND_ARGUMENT();
                    PUSH_ARGUMENT_TOKENS(FAR_W(POOL_A,argument,MARG_TEXT_OFFSET));
                }
                value=0;
                break;
            case MARK_STRINGIZE:
                value=AT_B(BUFFER_SEGMENT,cursor++);
                if(!(value&MARK_PARAMETER) || value>=MARK_END) {
                    REPORT_ERROR(MSG_OPERATOR_NOT_FOLLOWED);
                    --cursor;
                    value=0;
                    break;
                }
                FIND_ARGUMENT();
                PENDING_STRING_TEXT=FAR_W(POOL_A,argument,MARG_TEXT_OFFSET);
                BCC_INPUT_STRING(STR_DOUBLE_QUOTE);
                value=0;
                break;
            case MARK_NO_EXPAND:
                value=0;
                MACRO_MARK_FC_PENDING=1;
                break;
            case MARK_LITERAL:
                value=AT_B(BUFFER_SEGMENT,cursor++);
                break;
            case CHAR_EOF:
                if(C(context,CTX_MACRO_DEF)==0) value=0;
                break;
            default:
                value&=0x7F;    /* masked again in FIND_ARGUMENT */
                FIND_ARGUMENT();
                if(AT_B(SEGMENT_OF(C(context,CTX_BUFFER_SEG_VAR)),cursor)==MARK_PASTE)
                    PUSH_ARGUMENT_TOKENS(FAR_W(POOL_A,argument,MARG_TEXT_OFFSET));
                else PUSH_ARGUMENT_TEXT(argument+2);
                value=0;
            }
            /* Set up the next chunk, up to the next marker or the end. */
            C(context,CTX_BUFFER_BASE)=cursor;
            if(CONTEXT(context)==CONTEXT(CONTEXT_PTR)) INPUT_INDEX=cursor;
            while(AT_B(SEGMENT_OF(C(context,CTX_BUFFER_SEG_VAR)),cursor)!=0 &&
                  (AT_B(SEGMENT_OF(C(context,CTX_BUFFER_SEG_VAR)),cursor)&MARK_PARAMETER)==0 &&
                  AT_B(SEGMENT_OF(C(context,CTX_BUFFER_SEG_VAR)),cursor)!=CHAR_EOF) ++cursor;
            C(context,CTX_READ_POS)=0;
            C(context,CTX_LENGTH)=cursor-C(context,CTX_BUFFER_BASE);
            if(CONTEXT(context)==CONTEXT(CONTEXT_PTR)) INPUT_LIMIT=cursor;
            if(value!=0) return value;
            break;
        case CTX_IS_STRING:
            CONTEXT_SEG_USED=0;
            CONTEXT_SEG_UNIT=CONTEXT_PTR;
            BCC_INPUT_POP();
            break;
        }
        if(INPUT_INDEX<INPUT_LIMIT)
            return AT_B(BUFFER_SEGMENT,INPUT_INDEX++);
    }
}
#undef C
#undef CONTEXT
#undef SEGMENT_OF
#undef BUFFER_SEGMENT
#undef DATA_SEGMENT
#undef FIND_ARGUMENT


extern void far pascal LEX_NEWLINE(char);
unsigned char far pascal INPUT_REFILL(void);
typedef void (far pascal *EMIT)(signed char);
#define BUFFER_SEGMENT (*(unsigned int near *)INPUT_BUFFER)
#define NEXT_INPUT() (INPUT_INDEX>=INPUT_LIMIT ? INPUT_REFILL() : AT_B(BUFFER_SEGMENT,INPUT_INDEX++))

/* COPY_STRING_LITERAL: copies a quoted string or character constant, whose opening
   quote has been read, through emit, quotes included and escapes left as written.
   If PENDING_STRING_TEXT is set the text comes from TOKEN_POOL instead (a
   stringized macro argument: quotes and backslashes in it are escaped).
   Returns 1 when the closing quote was found, 0 at a line end or end of
   input (an "unterminated string" error if diagnose is nonzero). */
int far pascal COPY_STRING_LITERAL(signed char quote,EMIT emit,unsigned int diagnose)
{
    register unsigned int cursor;
    int value;
    emit(quote);
    if(PENDING_STRING_TEXT) {
        for(cursor=PENDING_STRING_TEXT;AT_B(TOKEN_POOL,cursor)!=0;++cursor) {
            if(AT_B(TOKEN_POOL,cursor)==CHAR_EOF) break;
            if(AT_B(TOKEN_POOL,cursor)=='"' || AT_B(TOKEN_POOL,cursor)=='\\') emit('\\');
            else if(AT_B(TOKEN_POOL,cursor)==MARK_NO_EXPAND || AT_B(TOKEN_POOL,cursor)==MARK_END) continue;
            else if(AT_B(TOKEN_POOL,cursor)==MARK_LITERAL) ++cursor;
            emit(AT_B(TOKEN_POOL,cursor));
        }
        emit(quote);
        PENDING_STRING_TEXT=0;
        return 1;
    }
    while((value=NEXT_INPUT())!=CHAR_EOF && value!='\n' && value!='\r') {
        if(value=='\\') {
            value=NEXT_INPUT();
            if(value!='\r' && value!='\n') {
                emit('\\');
                emit(value);
            } else
                LEX_NEWLINE(value);
        } else if(value==quote) {
            emit(value);
            return 1;
        } else
            emit(value);
    }
    if(diagnose) {
        REPORT_ERROR(MSG_UNTERMINATED_STRING);
        emit(quote);
        --INPUT_INDEX;
        return 0;
    }
    --INPUT_INDEX;
    return 0;
}
#undef BUFFER_SEGMENT
#undef NEXT_INPUT


/* INPUT_POSITION: returns the byte position reached in the current file. */
unsigned long far pascal INPUT_POSITION(void)
{
    return (unsigned int)(CTX_W(CURRENT_FILE_CONTEXT,CTX_FILE_POS) + (CONTEXT_PTR==CURRENT_FILE_CONTEXT ? INPUT_INDEX-((unsigned int far *)MK_FP(CONTEXT_SEG,CURRENT_FILE_CONTEXT))[4] : ((unsigned int far *)MK_FP(CONTEXT_SEG,CURRENT_FILE_CONTEXT))[2]));
}


/* SEEK_ECHO_FILE: prepares to echo source lines: the next line to copy is line, and if
   the current file is the one identified by the serial node source the file handle
   (INPUT_ACTIVE) is moved to position, after saving its current position in
   INPUT_FILE_POS. Otherwise echoing is turned off (INPUT_ACTIVE 0). */
void far pascal SEEK_ECHO_FILE(unsigned int line,unsigned int source,long position)
{
    ECHO_NEXT_LINE=line-1;
    if(LEX_FILE_SERIAL_NODE==source) {
        INPUT_ACTIVE=*((unsigned int far *)MK_FP(CONTEXT_SEG,CURRENT_FILE_CONTEXT));
#ifndef TC101
        if(INPUT_ACTIVE>=200 && INPUT_ACTIVE<=CTX_IS_EXPRESSION) {
            INPUT_ACTIVE=0;
            return;
        }
#endif
    } else {
        INPUT_ACTIVE=0;
#ifndef TC101
        return;
#endif
    }
    INPUT_FILE_POS=RTL_LSEEK(INPUT_ACTIVE,0L,1);
    RTL_LSEEK(INPUT_ACTIVE,position,0);
    INPUT_UNGET_FLAG=0;
}


/* BCC_INPUT_GET: reads one byte for the echo, honouring a byte put back with
   INPUT_UNGET; 26 at the end of the file. */
static int near pascal BCC_INPUT_GET(void)
{
    int value;
#ifdef IDE
    unsigned int stack=_SS;
#endif
    if (INPUT_UNGET_FLAG) {
        INPUT_UNGET_FLAG=0;
        return INPUT_UNGET_CHAR;
    }
#ifdef IDE
    if(IDE_READ(INPUT_ACTIVE,&stack,(unsigned int)&value,1)==1)
#else
    if(RTL_READ(INPUT_ACTIVE,&value,1)==1)
#endif
        return value&255;
    else
        return CHAR_EOF;
}


/* INPUT_UNGET: puts back one byte for BCC_INPUT_GET. */
static void near pascal INPUT_UNGET(int c)
{
    INPUT_UNGET_FLAG = 1;
    INPUT_UNGET_CHAR = c;
}


static int near pascal BCC_INPUT_GET(void);
static void near pascal INPUT_UNGET(int);
/* DUMP_SOURCE_LINES: copies source lines up to, not including, line limit into the
   output through BCC_OUTPUT_STRING and OUTPUT_CHAR, each line indented as a comment
   (STR_COMMENT_INDENT) and cut to 128 characters, with a blank comment line before and
   after the group. */
void far pascal DUMP_SOURCE_LINES(register unsigned int limit)
{
    register int count;
    int value;
    if(INPUT_ACTIVE==0) return;
    if(ECHO_NEXT_LINE>=limit) return;
    BCC_OUTPUT_STRING(STR_BLANK_COMMENT_LINE);
    while(ECHO_NEXT_LINE<limit) {
        count=0;
        BCC_OUTPUT_STRING(STR_COMMENT_INDENT);
        for(;;) {
            value=BCC_INPUT_GET();
            if(value=='\r') {
                value=BCC_INPUT_GET();
                if(value!='\n') INPUT_UNGET(value);
                break;
            } else if(value=='\n') {
                value=BCC_INPUT_GET();
                if(value!='\r') INPUT_UNGET(value);
                break;
            } else if(value==CHAR_EOF) {
                ECHO_NEXT_LINE=limit-1;
                break;
            } else if(count<128) {
                OUTPUT_CHAR((unsigned char)value);
                count++;
            }
        }
        BCC_OUTPUT_STRING(STR_CRLF_ECHO);
        ECHO_NEXT_LINE++;
    }
    BCC_OUTPUT_STRING(STR_BLANK_COMMENT_LINE);
}


/* DOS INT 21h/AH=42h: seek(handle, signed offset, origin), returning DX:AX. */
/* RESTORE_ECHO_POSITION: puts the file handle back where the lexer left it (INPUT_FILE_POS). */
void far pascal RESTORE_ECHO_POSITION(void)
{
    if(!INPUT_ACTIVE)
        return;
    RTL_LSEEK(INPUT_ACTIVE,
        INPUT_FILE_POS,0);
}
