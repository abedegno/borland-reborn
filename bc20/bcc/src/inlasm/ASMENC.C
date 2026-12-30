/* target: ovr170_C222UNIT */
/* Role: inline assembly: what the C front end does for names, members and jumps to labels
   in asm statements. Entry points: C_ENCODE_ASM_SYMBOL, C_PARSE_ASM_MEMBER,
   C_PARSE_ASM_JUMP. Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y */
/* Overview: front-end support for asm statements in C compiles (the C front end's
   symbol records, CSYM_POOL_SEG; ASMENC2.C holds the same three jobs for C++). The asm
   statement scanner (parser/ASMSTMT.C) rebuilds each statement as text; when it meets a
   C name it calls C_ENCODE_ASM_SYMBOL through ASM_IDENTIFIER_HOOK, and for a '.' it calls
   C_PARSE_ASM_MEMBER through ASM_DOT_HOOK. Both work on the token text in
   TOKEN_TEXT_BUFFER and leave there what goes into the statement:
   - for object output a coded name the inline assembler can resolve later
     (DECODE_ASM_SYMBOL in ASMOPND.C): "@S" + 4 letters (a static or global symbol
     record) or "@V" + 4 letters (a variable table entry for an auto or parameter), then
     a size letter; each letter is 'a' + one hex digit;
   - for assembly output the name as the assembler must spell it, or for a local the
     byte 1Ah + 4 letters of its variable entry, which EMIT_ASM_STATEMENT (BLKLAYOT.C)
     later replaces by the name, register or [bp+n];
   - an enum constant becomes its decimal value; a member selection ".name" becomes
     "+offset".
   C_PARSE_ASM_JUMP handles a jump from asm code to a C label: it makes the
   label known and adds a jump block to the function's flow graph. */
#include <dos.h>
#include "DATA.H"
#include "OPCODE.H"
#include "TOKEN.H"
#include "KIND.H"
#include "MSG.H"
#include "POOL.H"
#include "SYMCLASS.H"


extern signed char COMPILER_MODE;
extern unsigned char OPTION_UNDERSCORES;
extern unsigned int NAME_POOL_SEG; extern unsigned int VARIABLE_TABLE_SEG; extern unsigned int STRING_POOL_SEG;
extern unsigned int (far pascal *SIZE_OF_TYPE_CHECKED_HOOK)(unsigned int);
extern unsigned int far pascal BCC_SYMBOL_CREATE(char far *,unsigned int);
extern unsigned int far pascal LOOKUP_SYMBOL(unsigned int,unsigned int,unsigned char);
extern unsigned int far pascal FIND_OR_ADD_VARIABLE(unsigned int,unsigned char,unsigned char);
extern unsigned int far pascal STRING_LENGTH(char far *);
extern char far *far pascal STRING_COPY(char far *,char far *);
extern void far pascal STRING_APPEND(char far *,char far *);
extern void far pascal RTL_ITOA10(int,char far *);
extern unsigned int far pascal RTL_TOUPPER(int);
extern void far cdecl REPORT_ERROR(unsigned int);
#define NIB(n,s) ((unsigned char)(((n)>>(s))&15)+'a')
/* C_ENCODE_ASM_SYMBOL: replaces the identifier in TOKEN_TEXT_BUFFER by its coded form
   (see the overview), if it names a symbol of the current C scopes. The symbol is
   marked used and assigned (CFLAG_USED, CFLAG_ASSIGNED) and, unless it was declared
   register (CFLAG_REGISTER), gets flag 0x100 (probably "address taken"); its variable
   entry gets one more use and VARF_IN_MEMORY, which keeps it out of registers. In
   assembly mode: a public data symbol gets the data group prefix ("DGROUP:") and falls
   into the external case, which writes the linker spelling (upper case for pascal, '@'
   in front for flag 0x2000, else '_' in front unless underscores are switched off);
   statics, autos and parameters become the 1Ah marker; any other class is "Improper
   use of a typedef symbol". Nothing changes for an unknown name. */
void far pascal C_ENCODE_ASM_SYMBOL(void)
{
    long number;
    char far *p;
#ifdef TC101
    unsigned int name,entry;
    register char near *dest;
    register unsigned int record;
#else
    unsigned int entry,name;
    register unsigned int record;
    register char near *dest;
#endif
    name=BCC_SYMBOL_CREATE(TOKEN_TEXT_BUFFER,TOK_IDENT);
    record=LOOKUP_SYMBOL(name,C_DECL_SCOPE,0);
    if (record) {
        CSYM_W(record,CSYM_FLAGS)|=(CFLAG_ASSIGNED|CFLAG_USED);
        if (!(CSYM_W(record,CSYM_FLAGS)&CFLAG_REGISTER)) CSYM_W(record,CSYM_FLAGS)|=0x100;
        TOKEN_TEXT_BUFFER[0]=0;
        entry=FIND_OR_ADD_VARIABLE(record,0,CSYM_B(record,CSYM_FLAGS));
        ++VAR_W(entry,VAR_USE_COUNT);
        VAR_B(entry,VAR_FLAGS)|=VARF_IN_MEMORY;
#ifndef TC101       /* 1.01 has only the assembly output here */
        if (!COMPILER_MODE) {
            switch((unsigned int)CSYM_B(record,CSYM_CLASS)) {
            case SC_GLOBAL: case SC_EXTERN: case SC_STATIC: case SC_BLOCK_STATIC:
                TOKEN_TEXT_BUFFER[0]='@';TOKEN_TEXT_BUFFER[1]='S';
                TOKEN_TEXT_BUFFER[2]=NIB(record,12);TOKEN_TEXT_BUFFER[3]=NIB(record,8);
                TOKEN_TEXT_BUFFER[4]=NIB(record,4);TOKEN_TEXT_BUFFER[5]=NIB(record,0);
                TOKEN_TEXT_BUFFER[6]=(unsigned char)SIZE_OF_TYPE_CHECKED_HOOK(CSYM_W(record,CSYM_TYPE))+'a';
                TOKEN_TEXT_BUFFER[7]=0;
                break;
            case SC_AUTO: case SC_PARAM:
                TOKEN_TEXT_BUFFER[0]='@';TOKEN_TEXT_BUFFER[1]='V';
                TOKEN_TEXT_BUFFER[2]=NIB(entry,12);TOKEN_TEXT_BUFFER[3]=NIB(entry,8);
                TOKEN_TEXT_BUFFER[4]=NIB(entry,4);TOKEN_TEXT_BUFFER[5]=NIB(entry,0);
                TOKEN_TEXT_BUFFER[6]=(unsigned char)SIZE_OF_TYPE_CHECKED_HOOK(CSYM_W(record,CSYM_TYPE))+'a';
                TOKEN_TEXT_BUFFER[7]=0;
                break;
            case SC_ENUM_CONST:
                RTL_ITOA10(CSYM_W(record,CSYM_OFFSET),TOKEN_TEXT_BUFFER);
                break;
            }
        } else
#endif
        {
            switch((unsigned int)CSYM_B(record,CSYM_CLASS)) {
                /* Falls into SC_EXTERN on purpose. */
            case SC_GLOBAL:
                if (TYPE_B(CSYM_W(record,CSYM_TYPE),TYPE_C_KIND)!=TK_FUNCTION && DATA_GROUP_NAME) {
                    STRING_COPY(TOKEN_TEXT_BUFFER,(char far *)MK_FP(STRING_POOL_SEG,DATA_GROUP_NAME));
                    STRING_APPEND(TOKEN_TEXT_BUFFER,(char near *)(STR_COLON_2));
                }
            case SC_EXTERN:
                dest=TOKEN_TEXT_BUFFER+STRING_LENGTH(TOKEN_TEXT_BUFFER);
                p=(char far *)MK_FP(*((unsigned int near *)NAME_W(CSYM_W(record,CSYM_NAME),NAME_TEXT_BANK)),
                                   NAME_W(CSYM_W(record,CSYM_NAME),NAME_TEXT_OFFSET));
                if (CSYM_W(record,CSYM_FLAGS)&CFLAG_PASCAL) {
                    while (*p) *dest++=RTL_TOUPPER((int)*p++);
                    *dest++=0;
                } else if (CSYM_W(record,CSYM_FLAGS)&0x2000) {
#ifndef TC101
                    *dest++='@';
#endif
                    STRING_COPY(dest,p);
                    dest+=STRING_LENGTH(dest);
#ifdef TC101       /* 1.01 puts a '$' behind such a name */
                    *dest='$';
#endif
                } else {
                    if (OPTION_UNDERSCORES) *dest++='_';
                    STRING_COPY(dest,p);
                }
                break;
            case SC_STATIC: case SC_BLOCK_STATIC: case SC_AUTO: case SC_PARAM:
                TOKEN_TEXT_BUFFER[0]=0x1A;
                number=(unsigned int)entry;
                TOKEN_TEXT_BUFFER[1]=NIB(number,12);TOKEN_TEXT_BUFFER[2]=NIB(number,8);
                TOKEN_TEXT_BUFFER[3]=NIB(number,4);TOKEN_TEXT_BUFFER[4]=((unsigned char)number&15)+'a';
                TOKEN_TEXT_BUFFER[5]=0;
                break;
            case SC_ENUM_CONST:
                RTL_ITOA10(CSYM_W(record,CSYM_OFFSET),TOKEN_TEXT_BUFFER);
                break;
            default:
                REPORT_ERROR(MSG_IMPROPER_USE_TYPEDEF);
            }
        }
    }
}
#undef NIB


extern int TOKEN_TYPE;
extern long TOKEN_CONST_VALUE;
extern unsigned char TOKEN_PUSHED_BACK;
extern int far pascal SCAN_ASM_TOKEN(void);
extern int far pascal LEX_NEXT_TOKEN(void);
extern int far pascal TOKEN_STARTS_TYPE(int);
extern unsigned int far pascal PARSE_TYPE_NAME_PAREN(void);
extern unsigned int far pascal LOOKUP_MEMBER(unsigned int,unsigned int,unsigned int);
#ifdef TC101
extern void far pascal BCC_LEX_SPECIAL(int);
#define ASMT_CODE(n) ((n)-1)    /* 1.01 has one class less: no 75h */
#else
extern void far pascal BCC_LEX_SPECIAL(unsigned char);
#define ASMT_CODE(n) (n)
#endif
/* C_PARSE_ASM_MEMBER: handles '.' in an asm operand. Forms: ".member" or
   "(type).member" (the type must be a struct or union). If the name
   after the dot is a member (looked up in the given type or the C scopes),
   TOKEN_TEXT_BUFFER becomes "+offset" (for C member records MEMB_FLAGS holds the
   offset). Otherwise the '.' is passed on as an ordinary character (BCC_LEX_SPECIAL).
   Returns 1 when done, 0 at end of line (token 7Ch) or ';', 2 after a syntax error. The
   token numbers are the asm scanner's (SCAN_ASM_TOKEN: TOK_IDENT a name, 74h to 81h
   its classes of assembler words, which may also be member names). */
int far pascal C_PARSE_ASM_MEMBER(void)
{
    unsigned int name,member;
    register unsigned int type;
    register int token;
    token=SCAN_ASM_TOKEN();
    if(token==TOK_LPAREN) {
        if(!TOKEN_STARTS_TYPE(TOKEN_PUSHED_BACK!=0 ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN())) {
            REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
            return 2;
        }
        type=PARSE_TYPE_NAME_PAREN();
        if(!type) return 0;
        if(TYPE_B(type,TYPE_C_KIND)!=TK_STRUCT && TYPE_B(type,TYPE_C_KIND)!=TK_UNION) {
            REPORT_ERROR(MSG_NOT_ALLOWED_TYPE);
            type=0;
        }
        if(TOKEN_TYPE!=TOK_IDENT) {
            REPORT_ERROR(MSG_INVALID_USE_DOT);
            return 2;
        }
        STRING_COPY(TOKEN_TEXT_BUFFER,(char far *)MK_FP(
            *((unsigned int near *)NAME_W((unsigned int)TOKEN_CONST_VALUE,NAME_TEXT_BANK)),
            NAME_W((unsigned int)TOKEN_CONST_VALUE,NAME_TEXT_OFFSET)));
        token=TOK_IDENT;
    } else type=0;
    switch(token) {
    case TOK_IDENT: case 0x74: case ASMT_CODE(0x76): case ASMT_CODE(0x77):
    case ASMT_CODE(0x78): case ASMT_CODE(0x79): case ASMT_CODE(0x7A): case ASMT_CODE(0x7B):
    case ASMT_CODE(0x7C): case ASMT_CODE(0x7D): case ASMT_CODE(0x7E): case ASMT_CODE(0x7F):
    case ASMT_CODE(0x80): case ASMT_CODE(0x81):
        name=BCC_SYMBOL_CREATE(TOKEN_TEXT_BUFFER,TOK_IDENT);
        member=LOOKUP_MEMBER(name,C_DECL_SCOPE,type);
        if(member!=0) {
            TOKEN_TEXT_BUFFER[0]='+';
            RTL_ITOA10(MEMBER_W(member,MEMB_FLAGS),TOKEN_TEXT_BUFFER+1);
        } else BCC_LEX_SPECIAL('.');
        break;
    default:
        BCC_LEX_SPECIAL('.');
        if(token==ASMT_CODE(0x7C)) return 0;
        else if(token==TOK_SEMICOLON) return 0;
    }
    return 1;
}


extern unsigned int BCC_TREE_SPECIAL; extern unsigned int LOOP_BLOCK_WEIGHT; extern unsigned int FLOW_BLOCK_POOL_SEG;
extern unsigned int far pascal DECLARE_SYMBOL(unsigned int,unsigned int,unsigned char,unsigned int,unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal NEW_LABEL(void);
extern unsigned int far pascal NEW_JUMP_BLOCK(unsigned int,unsigned int,unsigned int,unsigned int,unsigned int);
extern void far pascal APPEND_BLOCK_CHAIN(unsigned int,unsigned int,unsigned int);
/* C_PARSE_ASM_JUMP: a jump in asm code to the C label named in TOKEN_TEXT_BUFFER:
   appends '@' to the statement text, finds or declares the label in the function scope
   (with a new code label), marks it used, and adds a jump block of jump kind jump_kind
   (a JUMP_ of OPCODE.H; the block gets BLOCKF_JUMP_FIXED) at the current line to the
   function's block chain. */
void far pascal C_PARSE_ASM_JUMP(unsigned int jump_kind)
{
    unsigned int name;
    register unsigned int symbol;
    register unsigned int block;
    BCC_LEX_SPECIAL('@');
    name=BCC_SYMBOL_CREATE(TOKEN_TEXT_BUFFER,TOK_IDENT);
    symbol=LOOKUP_SYMBOL(name,C_FUNCTION_SCOPE,1);
    if(symbol==0) {
        symbol=DECLARE_SYMBOL(name,C_FUNCTION_SCOPE,1,SC_STATIC,0,0,0);
        CSYM_W(symbol,CSYM_LABEL)=NEW_LABEL();
    }
    CSYM_W(symbol,CSYM_FLAGS)|=CFLAG_USED;
    block=NEW_JUMP_BLOCK(CSYM_W(symbol,CSYM_LABEL),TOKEN_FILE_NODE,TOKEN_LINE,TOKEN_FILE_NODE,TOKEN_LINE);
    CNODE_W(block,CNODE_JUMP_KIND)=jump_kind;
    CNODE_W(block,CNODE_FLAGS)|=BLOCKF_JUMP_FIXED;
    APPEND_BLOCK_CHAIN(BCC_TREE_SPECIAL,block,LOOP_BLOCK_WEIGHT);
}
