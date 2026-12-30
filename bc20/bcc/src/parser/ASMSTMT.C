/* target: ovr117_C129UNIT */
/* opts: -mm -O -Z -p -Y -y */
/* Role: parser: inline assembly statements (asm keyword): scans asm tokens, mnemonics and
   operands and hands each statement to the assembler encoder. Entry points:
   BCC_NAME_COMPARE, SCAN_ASM_TOKEN, PARSE_ASM_STATEMENT, BCC_LEX_SPECIAL, BCC_LEX_SKIP. Map
   of all sources: docs/SOURCE-MAP.md. */
/* Overview: the asm statement ("asm mov ax,1" or "asm { ... }"), used by
   both front ends.  The parser calls PARSE_ASM_STATEMENT with the asm
   keyword as current token.  Assembly text is not tokenised as C: this
   file reads the characters straight from the input buffer (GETBYTE) with
   its own scanner SCAN_ASM_TOKEN, which knows assembler mnemonics and
   register names from ASM_KEYWORD_TABLE (245 sorted entries, found by
   binary search).  Each statement is rebuilt as text in
   ASM_STATEMENT_BUFFER (BCC_LEX_SPECIAL appends a character;
   ASM_STATEMENT_CURSOR is the end) and then stored: inside a function as
   a user-label block in the function's code (NEW_ASM_STATEMENT_BLOCK), so it
   comes out in the generated assembly at that point; at file level it is
   written at once to the data segment through EMIT_ASM_STATEMENT.  C
   names in operands are handed to ASM_IDENTIFIER_HOOK and member
   selections ('.') to ASM_DOT_HOOK, both set by the front end; a
   register name marks that register as used (CODEGEN_USED_REG_MASK), so
   the code generator saves it.  The token codes returned here are the
   asm scanner's own (5 '{', 6 '}', 7 ';', 0x31 name, 0x32 number, 0x7C end
   of line, 0x74 to 0x80 classes of keywords from the table, 123 any other
   character).  In C (CPP_MODE clear) some problems are only
   warnings. */
#include <dos.h>
#include "DATA.H"
#include "MSG.H"
#include "TOKEN.H"
/* The token codes of ASM_KEYWORD_TABLE and SCAN_ASM_TOKEN; the names say what this file
   does with a class.  1.01 has no ASMT_USES_REGS, and its later codes are one lower. */
#ifdef TC101
#define ASMT_CODE(n) ((n)-1)
#define ASM_KEYWORD_COUNT 243
#else
#define ASMT_CODE(n) (n)
#define ASM_KEYWORD_COUNT 245
#endif
#ifdef TC101       /* the two versions keep other variables in registers */
#define REGISTER_20
#else
#define REGISTER_20 register
#endif
#define ASMT_PLAIN       0x74
#ifndef TC101
#define ASMT_USES_REGS   0x75
#endif
#define ASMT_REPEAT      ASMT_CODE(0x76)
#define ASMT_STRING_OP   ASMT_CODE(0x77)
#define ASMT_CHECKED     ASMT_CODE(0x78)
#define ASMT_SKIP_NEXT   ASMT_CODE(0x79)
#define ASMT_REGISTER    ASMT_CODE(0x7A)
#define ASMT_OTHER       ASMT_CODE(0x7B)
#define ASMT_LINE_END    ASMT_CODE(0x7C)
#define ASMT_PREFIX      ASMT_CODE(0x7D)
#define ASMT_NEAR        ASMT_CODE(0x7E)
#define ASMT_FAR         ASMT_CODE(0x7F)
#define ASMT_SHORT       ASMT_CODE(0x80)
#define ASMT_PTR         ASMT_CODE(0x81)


extern void far pascal REPORT_CURRENT_TOKEN(unsigned int);
#ifdef IDE
#define REPORT_WARNING ADD_WARNING_LINE     /* as in RTL.H */
#endif
extern void far cdecl REPORT_WARNING(unsigned int,...);
/* BCC_PARSE_DIAGNOSTIC: reports error as an error in C++ and as a warning in C. */
static void near pascal BCC_PARSE_DIAGNOSTIC(REGISTER_20 unsigned int error)
{
    if(CPP_MODE) REPORT_CURRENT_TOKEN(error);
    else REPORT_WARNING(error);
}


extern void far cdecl REPORT_ERROR(unsigned int);
/* BCC_NODE_ERROR: reports error, at the current token in C++. */
static void near pascal BCC_NODE_ERROR(REGISTER_20 unsigned int error)
{
    if (CPP_MODE!=0) REPORT_CURRENT_TOKEN(error);
    else REPORT_ERROR(error);
}


extern int far pascal STRING_COMPARE_NOCASE(char far *,char far *);
/* BCC_NAME_COMPARE: comparison function for the binary search of ASM_KEYWORD_TABLE:
   entry points at a table entry whose first word is the keyword text. */
int far pascal BCC_NAME_COMPARE(char far *name,char near * far *entry)
{
    return STRING_COMPARE_NOCASE(name,*entry);
}


struct Keyword { char near *name; unsigned char token,flags; };
extern char *TOKEN_PTR;
extern char NAME_LIMIT; extern char _CTYPE[];
extern struct Keyword  ASM_KEYWORD_TABLE[];
extern int (far pascal *ASM_KEYWORD_COMPARE_FUNC)(char far *,char near * far *);
extern unsigned int INPUT_INDEX; extern unsigned int INPUT_LIMIT;
extern unsigned char far pascal INPUT_REFILL(void);
extern void far pascal SCAN_EMIT_FAR(char);
extern void far pascal LEX_SPECIAL_BODY(char);
extern void far pascal COMMENT_BLOCK(void);
extern void far pascal COMMENT_LINE(void);
extern void far pascal LEX_IDENTIFIER(int);
extern int far pascal CLASSIFY_IDENTIFIER(void);
extern void far * far pascal BCC_BINARY_SEARCH(char far *,void far *,int,unsigned int,int (far pascal *)(char far *,char near * far *));
#define GETBYTE (INPUT_INDEX>=INPUT_LIMIT ? INPUT_REFILL() : ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER,0))[INPUT_INDEX++])
/* SCAN_ASM_TOKEN: scans one assembler token into the token text buffer
   (TOKEN_TEXT_BUFFER) and returns its code. Blanks are copied to the statement as a
   separator, comments skipped. A name is first offered to CLASSIFY_IDENTIFIER, so
   macros expand inside asm (an expansion is rescanned); a mnemonic or register gives
   its table token and leaves its flags in ASM_MNEMONIC_FLAGS. Numbers keep their
   assembler form; a C hex number 0x.. is rewritten with a trailing 'H'. A character
   constant 'x' is a number. */
int far pascal SCAN_ASM_TOKEN(void)
{
    register int next,hex;
#ifdef TC101
    int ch;
    struct Keyword far *entry;
    for(;;) {
#else
    for(;;) {
    int ch;
#endif
    TOKEN_PTR=TOKEN_TEXT_BUFFER;
    ch=GETBYTE;
dispatch:
    SCAN_EMIT_FAR((char)ch);
    hex=0;
    switch(ch) {
    case 9:case ' ':
        LEX_SPECIAL_BODY((char)ch);
        break;
    case '{':return 5;
    case '}':return 6;
    case '/':
        next=GETBYTE;
        if(next=='*') {
            COMMENT_BLOCK();TOKEN_PTR=TOKEN_TEXT_BUFFER;
            break;
        } else if(next=='/') {
            COMMENT_LINE();
            TOKEN_PTR=TOKEN_TEXT_BUFFER;
            break;
        }
        --INPUT_INDEX;
        return ASMT_OTHER;
    case '$':case '@':case '_':
    case 'A':case 'B':case 'C':case 'D':case 'E':case 'F':case 'G':case 'H':case 'I':case 'J':case 'K':case 'L':case 'M':
    case 'N':case 'O':case 'P':case 'Q':case 'R':case 'S':case 'T':case 'U':case 'V':case 'W':case 'X':case 'Y':case 'Z':
    case 'a':case 'b':case 'c':case 'd':case 'e':case 'f':case 'g':case 'h':case 'i':case 'j':case 'k':case 'l':case 'm':
    case 'n':case 'o':case 'p':case 'q':case 'r':case 's':case 't':case 'u':case 'v':case 'w':case 'x':case 'y':case 'z': {
#ifndef TC101
        struct Keyword far *entry;
#endif
        TOKEN_PTR=TOKEN_TEXT_BUFFER;
        LEX_IDENTIFIER(ch);
        TOKEN_TEXT_BUFFER[NAME_LIMIT]=0;
        if((ch=CLASSIFY_IDENTIFIER())!=-2 && ch!=-1) goto dispatch;
        entry=BCC_BINARY_SEARCH(TOKEN_TEXT_BUFFER,ASM_KEYWORD_TABLE,ASM_KEYWORD_COUNT,4,ASM_KEYWORD_COMPARE_FUNC);
        if(entry) {ASM_MNEMONIC_FLAGS=entry->flags;return entry->token;}
        return 49;
    }
    case '0':
        ch=GETBYTE;
        if(ch=='x' || ch=='X') hex=1;
        else --INPUT_INDEX;
    case '1':case '2':case '3':case '4':case '5':case '6':case '7':case '8':case '9':
        for(;;) {
            ch=GETBYTE;
            if(!(_CTYPE[ch+1]&0x12)) break;
            SCAN_EMIT_FAR((char)ch);
        }
        if(ch=='.' || ch=='h' || ch=='H') SCAN_EMIT_FAR((char)ch);
        else --INPUT_INDEX;
        if(hex) SCAN_EMIT_FAR('H');
        return 50;
    case ';':return 7;
    case 10:case 13:case 26:
        --INPUT_INDEX;
        return ASMT_LINE_END;
    case '(':return 1;
    case '.':return 47;
    case '\'':
        do {ch=GETBYTE;SCAN_EMIT_FAR((char)ch);} while(ch!='\'');
        return 50;
    case 0xfb:
        break;
    default:
        return ASMT_OTHER;
    }
    }
}
#undef GETBYTE


static int near pascal PARSE_ASM_MNEMONIC(void);
static int near pascal SCAN_ASM_OPERANDS(void);
extern unsigned int TOKEN_TYPE;
extern unsigned long  TOKEN_POSITION;
extern unsigned int STRING_POOL_SEG;
extern char far *ASM_STATEMENT_CURSOR;
static void near pascal BCC_PARSE_DIAGNOSTIC(unsigned int);
static void near pascal BCC_NODE_ERROR(unsigned int);
static int near pascal BCC_LEX_TOKEN(void);
extern void far pascal LEX_HASH(char);
extern unsigned long far pascal INPUT_POSITION(void);
extern unsigned int far pascal NEW_ASM_STATEMENT_BLOCK(char far *,unsigned int,unsigned int,unsigned int);
extern void far pascal APPEND_BLOCK_CHAIN(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal STRING_LENGTH(char far *);
extern unsigned int far pascal POOL_ALLOC(unsigned int far *,unsigned int);
extern char far * far pascal STRING_COPY(char far *,char far *);
extern void far pascal EMIT_ASM_STATEMENT(unsigned int);
extern void (far pascal *STREAM_HOOK)(unsigned int);
#ifdef TC101
#define MSG_RESTARTING_COMPILE 333
extern unsigned char COMPILER_MODE;
extern char far *OPTION_OBJECT_NAME;
extern unsigned int ERROR_JUMP_BUFFER[];
extern void far pascal LONG_JUMP(unsigned int far *,int);
extern void far pascal BCC_OUTPUT_STRING(char far *);
#endif
#define GETBYTE (INPUT_INDEX>=INPUT_LIMIT ? INPUT_REFILL() : \
    ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER,0))[INPUT_INDEX++])
/* PARSE_ASM_STATEMENT: parses one asm statement, or a braced block of them. phase: 0 at
   the start, 1 inside asm { ... } (line ends are then crossed, with directives handled
   through LEX_HASH, until the closing brace), 2 after a single-line statement. Each
   statement is checked through BCC_LEX_TOKEN and PARSE_ASM_MNEMONIC / SCAN_ASM_OPERANDS
   while its text is collected, then stored (see the file overview) unless an error
   occurred earlier (NO_ERRORS_YET). MACRO_MODE is set throughout so the lexer helpers
   stop at line ends. */
void far pascal PARSE_ASM_STATEMENT(void)
{
    register int phase;
#ifdef TC101
    unsigned int valid;
    register unsigned int parsed;
    int result;
    if(!(signed char)COMPILER_MODE) {       /* an OBJ is being written: start again by way of assembler */
        if(OPTION_OBJECT_NAME && *OPTION_OBJECT_NAME==' ')
            OPTION_OBJECT_NAME=MK_FP(STRING_POOL_SEG,ASM_OUTPUT_PATH);
        BCC_PARSE_DIAGNOSTIC(MSG_RESTARTING_COMPILE);
        LONG_JUMP(ERROR_JUMP_BUFFER,3);
    }
#else
    register int result;
#endif
    TOKEN_TYPE=TOK_NONE;
    phase=0;
    ASM_STATEMENT_FLAG=1;
    MACRO_MODE=1;
    {
#ifndef TC101
    unsigned int valid,parsed,ch,copy;
#endif
    for(;;) {
    valid=1;
restart:
    parsed=0;
    result=0;
    ASM_STATEMENT_CURSOR=ASM_STATEMENT_BUFFER;
    switch(BCC_LEX_TOKEN()) {
    case 1:
        LEX_SPECIAL_BODY(9);
    case 4:
        parsed=1;
        result=SCAN_ASM_OPERANDS();
        break;
    case 2:
        parsed=PARSE_ASM_MNEMONIC();
        if(parsed) result=SCAN_ASM_OPERANDS();
        break;
    case 6:
        TOKEN_PTR=TOKEN_TEXT_BUFFER;
        result=1;
        break;
    case 5:
        TOKEN_PTR=TOKEN_TEXT_BUFFER;
        if(!phase) {
            phase=1;
            goto restart;
        }
        BCC_NODE_ERROR(MSG_INLINE_ASSEMBLY_NOT);
        goto restart;
    case ASMT_LINE_END:
        if(phase==1) {
#ifdef TC101
            unsigned int ch;
#endif
            ch=GETBYTE;
            if(ch==0x1A) {
                REPORT_ERROR(MSG_COMPOUND_STATEMENT);
                phase=0;
                break;
            }
            LEX_HASH((char)ch);
            TOKEN_LINE=CURRENT_LINE;
            TOKEN_LENGTH=(unsigned int)INPUT_POSITION()-(unsigned int)TOKEN_POSITION+1;
            TOKEN_FILE_NODE=LEX_FILE_SERIAL_NODE;
            ASM_STATEMENT_CURSOR=ASM_STATEMENT_BUFFER;
            TOKEN_PTR=TOKEN_TEXT_BUFFER;
            goto restart;
        }
    case 3:
        BCC_PARSE_DIAGNOSTIC(MSG_UNKNOWN_ASSEMBLER);
        valid=0;
        parsed=1;
        LEX_SPECIAL_BODY(9);
        result=SCAN_ASM_OPERANDS();
    }
    TOKEN_PTR=TOKEN_TEXT_BUFFER;
    if(!phase) phase=2;
    if(parsed) {
        LEX_SPECIAL_BODY(0);
        if(NO_ERRORS_YET) {
            if(CURRENT_SCOPE!=GLOBAL_SCOPE)
                APPEND_BLOCK_CHAIN(OPEN_FUNCTION_STATE,
                    NEW_ASM_STATEMENT_BLOCK(ASM_STATEMENT_BUFFER,valid,TOKEN_FILE_NODE,TOKEN_LINE),LOOP_NEST_FACTOR);
            else {
#ifdef TC101
                STREAM_HOOK(DATA_SEGMENT_ID);
                BCC_OUTPUT_STRING(ASM_STATEMENT_BUFFER);
                BCC_OUTPUT_STRING(STR_CRLF_2);
#else
                ch=STRING_LENGTH(ASM_STATEMENT_BUFFER);
                copy=POOL_ALLOC(&STRING_POOL_SEG,ch+2);
                STREAM_HOOK(DATA_SEGMENT_ID);
                STRING_COPY(MK_FP(STRING_POOL_SEG,copy),ASM_STATEMENT_BUFFER);
                EMIT_ASM_STATEMENT(copy);
                STRING_COPY(MK_FP(STRING_POOL_SEG,copy),STR_CRLF_2);
                EMIT_ASM_STATEMENT(copy);
#endif
            }
        }
    }
    if(result) {
        if(phase!=1) BCC_NODE_ERROR(MSG_INLINE_ASSEMBLY_NOT);
        break;
    }
    if(phase!=1) break;
    }
    MACRO_MODE=0;
    }
}
#undef GETBYTE


static int near pascal SCAN_ASM_OPERANDS(void);
extern int far pascal SCAN_ASM_TOKEN(void);
static void near pascal BCC_LEX_ADVANCE(void);
extern void (far pascal *ASM_INSTRUCTION_HOOK)(unsigned int);
/* PARSE_ASM_MNEMONIC: reads a mnemonic with any prefix (tokens 0x7E to 0x80 add flags
   0x100 to 0x400, probably rep and segment-override forms). Inside a function, when the
   token after the mnemonic is a name or one of the keyword classes listed, the
   instruction goes to ASM_INSTRUCTION_HOOK instead (probably jumps to C labels, which
   the compiler must resolve itself); then 0 is returned. Otherwise the mnemonic is
   copied to the statement and 1 is returned. */
static int near pascal PARSE_ASM_MNEMONIC(void)
{
#ifdef TC101
    register unsigned int flags=ASM_MNEMONIC_FLAGS;
    int token;
#else
    register int token;
    unsigned int flags=ASM_MNEMONIC_FLAGS;
#endif
    LEX_SPECIAL_BODY(9);
    token=SCAN_ASM_TOKEN();
    switch(token) {
    case ASMT_SHORT:
        flags|=0x100;
        BCC_LEX_ADVANCE();
        token=SCAN_ASM_TOKEN();
        break;
    case ASMT_FAR:
        if((token=SCAN_ASM_TOKEN())!=ASMT_PTR) BCC_LEX_ADVANCE();
        else {
            flags|=0x200;
            BCC_LEX_ADVANCE();
            token=SCAN_ASM_TOKEN();
        }
        break;
    case ASMT_NEAR:
        if((token=SCAN_ASM_TOKEN())!=ASMT_PTR) BCC_LEX_ADVANCE();
        else {
            flags|=0x400;
            BCC_LEX_ADVANCE();
            token=SCAN_ASM_TOKEN();
        }
        break;
    }
    switch(token) {
    case 0x31:case ASMT_PLAIN:
#ifndef TC101
    case ASMT_USES_REGS:
#endif
    case ASMT_REPEAT:case ASMT_STRING_OP:case ASMT_CHECKED:
    case ASMT_OTHER:case ASMT_LINE_END:case ASMT_PREFIX:case ASMT_NEAR:case ASMT_FAR:case ASMT_SHORT:
        if(CURRENT_SCOPE!=GLOBAL_SCOPE) {
            ASM_INSTRUCTION_HOOK(flags);
            if(SCAN_ASM_OPERANDS()) --INPUT_INDEX;
            return 0;
        }
    }
    BCC_LEX_ADVANCE();
    return 1;
}


struct PseudoRegister {
    char near *name;
    unsigned int flags;
    signed char type;
    unsigned char reserved[2];
};
extern struct PseudoRegister  PSEUDO_REGISTER_TABLE[];
extern unsigned int far pascal RTL_TOUPPER(int);
extern int far pascal STRING_COMPARE(char far *,char far *);
extern void (far pascal *ASM_IDENTIFIER_HOOK)(void);
extern int (far pascal *ASM_DOT_HOOK)(void);
/* SCAN_ASM_OPERANDS: copies operands to the statement text up to the end of the
   statement. Returns 1 if it ended at '}' (end of an asm block), 0 at a line end or
   ';'. A register name (token 0x7A) is looked up as "_XX" in PSEUDO_REGISTER_TABLE (the
   pseudo-register symbols) to mark the register used. */
static int near pascal SCAN_ASM_OPERANDS(void)
{
    register struct PseudoRegister near *entry;
    register int result;
    for(;;) switch(SCAN_ASM_TOKEN()) {
    case ASMT_LINE_END:
        return 0;
    case 6:
        return 1;
    case 7:
        return 0;
    case 0x32:
        BCC_LEX_ADVANCE(); continue;
    case ASMT_REGISTER: {
        char name[4];
        name[0]=0x5F;
        name[1]=RTL_TOUPPER(TOKEN_TEXT_BUFFER[0]);
        name[2]=RTL_TOUPPER(TOKEN_TEXT_BUFFER[1]);
        name[3]=0;
        for(entry=PSEUDO_REGISTER_TABLE;entry->name;++entry) {
            if(STRING_COMPARE(entry->name,name)==0) {
                CODEGEN_USED_REG_MASK|=1<<entry->flags;
                break;
            }
        }
        BCC_LEX_ADVANCE(); continue;
    }
    case ASMT_SKIP_NEXT:
        BCC_LEX_ADVANCE();
        SCAN_ASM_TOKEN();
        BCC_LEX_ADVANCE(); continue;
    case 0x31:
        ASM_IDENTIFIER_HOOK();
    case ASMT_PLAIN:case ASMT_REPEAT:case ASMT_STRING_OP:case ASMT_CHECKED:
    case ASMT_PREFIX:case ASMT_NEAR:case ASMT_FAR:case ASMT_SHORT:
        BCC_LEX_ADVANCE(); continue;
    case 0x2F:
        result=ASM_DOT_HOOK();
        if(!result) return 0;
        if(result==1) BCC_LEX_ADVANCE();
        continue;
    default:
        BCC_LEX_ADVANCE(); continue;
    }
}


/* BCC_LEX_TOKEN: classifies the first token of a statement: 0x7C (end of line), 5 or 6
   ('{', '}') are returned as they are; otherwise 1 for an instruction needing no
   further check, 2 for a mnemonic whose operands are checked by PARSE_ASM_MNEMONIC, 3
   for anything unknown, 4 for a '.' directive. Token 0x7D (probably a label or prefix)
   is copied first. Token 0x75 marks a group of registers used (mask 0x1055). */
static int near pascal BCC_LEX_TOKEN(void)
{
    char separator=9;
    register int token;
    token=SCAN_ASM_TOKEN();
    if(token==ASMT_LINE_END || token==5 || token==6) return token;
    if(token==ASMT_PREFIX) {
        LEX_SPECIAL_BODY(separator);
        BCC_LEX_ADVANCE();
        token=SCAN_ASM_TOKEN();
        separator=0x20;
    }
#ifdef TC101
    if(token==ASMT_PLAIN || token==ASMT_STRING_OP) {
#else
    if(token==ASMT_PLAIN || token==ASMT_STRING_OP || token==ASMT_USES_REGS) {
        if(token==ASMT_USES_REGS) CODEGEN_USED_REG_MASK|=0x1055;
#endif
        LEX_SPECIAL_BODY(separator);
        BCC_LEX_ADVANCE();
        return 1;
    } else if(token==ASMT_CHECKED) {
        LEX_SPECIAL_BODY(separator);
        BCC_LEX_ADVANCE();
        return 2;
    } else if(token==ASMT_REPEAT) {
        LEX_SPECIAL_BODY(separator);
        BCC_LEX_ADVANCE();
        token=SCAN_ASM_TOKEN();
        if(token==ASMT_STRING_OP) {
            BCC_LEX_ADVANCE();
            return 1;
        }
    } else if(token==0x2f) {
        LEX_SPECIAL_BODY(separator);
        BCC_LEX_ADVANCE();
        return 4;
    } else
        LEX_SPECIAL_BODY(separator);
    BCC_LEX_ADVANCE();
    return 3;
}


/* Direct same-overlay entry has its own address, distinct from the FBOV stub. */
/* BCC_LEX_ADVANCE: appends the current asm token's text (TOKEN_TEXT_BUFFER) to the statement. */
static void near pascal BCC_LEX_ADVANCE(void)
{
    register char near *cursor;
    cursor=TOKEN_TEXT_BUFFER;
    while(*cursor) {
        LEX_SPECIAL_BODY(*cursor);
        cursor++;
    }
}


/* BCC_LEX_SPECIAL: appends one character to ASM_STATEMENT_BUFFER (at most 0x1E0
   characters). Overflow is reported once the closing 0 is appended. */
void far pascal BCC_LEX_SPECIAL(char ch)
{
    if((unsigned int)ASM_STATEMENT_CURSOR<(unsigned int)(ASM_STATEMENT_BUFFER+0x1E0)) {
        *ASM_STATEMENT_CURSOR=ch;
        ASM_STATEMENT_CURSOR++;
    } else if(ch==0) BCC_NODE_ERROR(MSG_ASSEMBLER_STATEMENT);
}


#define GETBYTE (INPUT_INDEX>=INPUT_LIMIT ? INPUT_REFILL() : \
    ((unsigned char far *)MK_FP(*(unsigned int near *)INPUT_BUFFER,0))[INPUT_INDEX++])
/* BCC_LEX_SKIP: skips the rest of an asm statement: up to a line end or ';' (left
   consumed), stepping over quoted text and comments. */
void far pascal BCC_LEX_SKIP(void)
{
    register unsigned int ch;
    for (;;) {
        ch=GETBYTE;
        if(ch==13 || ch==10 || ch==';')
            return;
        else if (ch=='\'') {
            do { ch=GETBYTE; } while (ch!='\'');
        } else if (ch=='/') {
            ch=GETBYTE;
            if (ch=='*') COMMENT_BLOCK();
            else if (ch=='/') COMMENT_LINE();
            else --INPUT_INDEX;
        }
    }
}
#undef GETBYTE
