/* target: ovr088_C227UNIT */
/* opts: -mm -O -Z -p -Y -y */
/* Role: inline assembly: what the C++ front end does for names, members and jumps to labels
   in asm statements. Entry points: FIND_ASM_MEMBER, CPP_ENCODE_ASM_SYMBOL,
   CPP_PARSE_ASM_MEMBER, CPP_PARSE_ASM_JUMP. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: the C++ front end's twin of ASMENC.C: the hooks the asm statement scanner
   (parser/ASMSTMT.C) calls for C names (CPP_ENCODE_ASM_SYMBOL, through
   ASM_IDENTIFIER_HOOK) and for '.' member selections (CPP_PARSE_ASM_MEMBER, through
   ASM_DOT_HOOK), and the jump to a C label from asm code (CPP_PARSE_ASM_JUMP).
   They read the C++ symbol records (SYMBOL_POOL_SEG, scopes from CURRENT_SCOPE) and
   leave the replacement text in TOKEN_TEXT_BUFFER: "@S"/"@V" coded names for object output
   (decoded by DECODE_ASM_SYMBOL in ASMOPND.C), real spellings or the 1Ah marker for
   assembly output, decimal values for enum constants, "+offset" for members. */
#include <dos.h>
#include "DATA.H"
#include "OPCODE.H"
#include "SYMCLASS.H"
#include "TOKEN.H"
#include "KIND.H"
#include "MSG.H"
#include "POOL.H"


extern unsigned int SCOPE_POOL_SEG; extern unsigned int NAME_POOL_SEG; extern unsigned int HASH_CHAIN_LINK_SEG;
extern unsigned int near  NAME_HASH_TABLE[];
extern unsigned int far pascal FIND_MEMBER_BY_NAME(unsigned int,unsigned int);
/* FIND_ASM_MEMBER: finds a data member called name for ".name" without a type: first in
   the struct tags of every scope from CURRENT_SCOPE out to (not including) the global
   scope, then in the type of every symbol of the whole name table whose name-space kind
   is 2 (tags) and which is not an enum. Returns the member record or 0. */
unsigned int far pascal FIND_ASM_MEMBER(unsigned int name)
{
#ifdef TC101
    unsigned int scope;
    unsigned int result;
    int bucket;
    register unsigned int entry;
    register unsigned int chain;
#else
    unsigned int result;
    int bucket;
    unsigned int chain;
    register unsigned int entry;
    register unsigned int scope;
#endif
    for(scope=CURRENT_SCOPE;scope!=GLOBAL_SCOPE;scope=SCOPE_W(scope,SCOPE_PARENT)) {
        for(entry=SCOPE_W(scope,SCOPE_TAGS);entry;entry=SYM_W(entry,SYM_NEXT)) {
            result=FIND_MEMBER_BY_NAME(name,SYM_W(entry,SYM_TYPE));
            if(result) return result;
        }
    }
    for(bucket=0;bucket<0x400;bucket++) {
        for(chain=NAME_HASH_TABLE[bucket];chain;chain=HLINK_W(chain,HLINK_NEXT)) {
            for(entry=NAME_W(chain,NAME_SYMBOLS);entry;entry=SYM_W(entry,SYM_NEXT)) {
                if((SYM_B(entry,SYM_STORAGE_CLASS)&7)==2
#ifndef TC101
                   && TYPE_W(SYM_W(entry,SYM_TYPE),TYPE_KIND)!=TK_ENUM
#endif
                   ) {
                    result=FIND_MEMBER_BY_NAME(name,SYM_W(entry,SYM_TYPE));
                    if(result) return result;
                }
            }
        }
    }
    return 0;
}


extern signed char  COMPILER_MODE;
extern unsigned char  OPTION_UNDERSCORES;
extern unsigned int VARIABLE_TABLE_SEG; extern unsigned int STRING_POOL_SEG;
extern unsigned int far pascal BCC_SYMBOL_CREATE(char far *,unsigned int);
extern unsigned int far pascal LOOKUP_NAME(unsigned int);
extern unsigned int far pascal PREPARE_SYMBOL(unsigned int);
extern unsigned int far pascal GET_PREPARED_FLAGS(unsigned int);
extern long far pascal TYPE_SIZE(unsigned int);
extern unsigned int far pascal FIND_OR_ADD_VARIABLE(unsigned int,unsigned char,unsigned char);
extern unsigned int far pascal STRING_LENGTH(char far *);
extern char far *far pascal STRING_COPY(char far *,char far *);
extern void far pascal STRING_APPEND(char far *,char far *);
extern void far pascal RTL_ITOA10(int,char far *);
extern unsigned int far pascal RTL_TOUPPER(int);
extern void far cdecl REPORT_ERROR(unsigned int);
#define NIB(n,s) ((unsigned char)(((n)>>(s))&15)+'a')
/* CPP_ENCODE_ASM_SYMBOL: replaces the identifier in TOKEN_TEXT_BUFFER by its coded form
   if it names a visible symbol (LOOKUP_NAME). The symbol is marked used (SFLAG_USED)
   and, if not a function, defined (SFLAG_DEFINED). Object mode: "@S" + the prepared
   storage record for globals, externals and statics, "@V" + the variable entry for
   autos and parameters (their entry gets a use and VARF_IN_MEMORY), then a size
   letter; enum constants give their value. Assembly mode: publics (data with the data
   group prefix "DGROUP:") fall into externals and get the linker spelling; SC_STATIC
   data gets the group prefix too and falls into block statics, autos and parameters,
   which become the 1Ah marker + variable entry; other classes are "Improper use of a
   typedef symbol". C++ mangled names are not produced here. */
void far pascal CPP_ENCODE_ASM_SYMBOL(void)
{
#ifdef TC101
    long number;
#endif
    char far *p;
    unsigned int name;
    unsigned int entry;
    register unsigned int symbol;
    register char near *dest;
    name=BCC_SYMBOL_CREATE(TOKEN_TEXT_BUFFER,TOK_IDENT);
    symbol=LOOKUP_NAME(name);
    if(symbol==0) return;
    SYM_B(symbol,SYM_FLAGS)|=SFLAG_USED;
    if(TYPE_W(SYM_W(symbol,SYM_TYPE),TYPE_KIND)!=TK_FUNCTION) SYM_B(symbol,SYM_FLAGS)|=SFLAG_DEFINED;
    TOKEN_TEXT_BUFFER[0]=0;
    dest=TOKEN_TEXT_BUFFER;
#ifndef TC101       /* 1.01 has only the assembly output here */
    if(!COMPILER_MODE) {
        switch(SYM_B(symbol,SYM_STORAGE_CLASS)>>3) {
        case SC_GLOBAL: case SC_EXTERN: case SC_STATIC: case SC_BLOCK_STATIC:
            dest[0]='@';dest[1]='S';
            dest[2]=NIB(PREPARE_SYMBOL(symbol),12);dest[3]=NIB(PREPARE_SYMBOL(symbol),8);
            dest[4]=NIB(PREPARE_SYMBOL(symbol),4);dest[5]=NIB(PREPARE_SYMBOL(symbol),0);
            dest[6]=(unsigned char)TYPE_SIZE(SYM_W(symbol,SYM_TYPE))+'a';
            dest[7]=0;
            break;
        case SC_AUTO: case SC_PARAM:
            entry=FIND_OR_ADD_VARIABLE(PREPARE_SYMBOL(symbol),0,GET_PREPARED_FLAGS(PREPARE_SYMBOL(symbol)));
            ++VAR_W(entry,VAR_USE_COUNT);
            VAR_B(entry,VAR_FLAGS)|=VARF_IN_MEMORY;
            dest[0]='@';dest[1]='V';
            dest[2]=NIB(entry,12);dest[3]=NIB(entry,8);
            dest[4]=NIB(entry,4);dest[5]=NIB(entry,0);
            dest[6]=(unsigned char)TYPE_SIZE(SYM_W(symbol,SYM_TYPE))+'a';
            dest[7]=0;
            break;
        case SC_ENUM_CONST:
            RTL_ITOA10(SYM_W(symbol,SYM_STORAGE),TOKEN_TEXT_BUFFER);
            break;
        }
    } else
#endif
    {
        switch(SYM_B(symbol,SYM_STORAGE_CLASS)>>3) {
            /* Falls into SC_EXTERN on purpose; SC_STATIC below likewise falls into SC_BLOCK_STATIC. */
        case SC_GLOBAL:
            if(TYPE_W(SYM_W(symbol,SYM_TYPE),TYPE_KIND)!=TK_FUNCTION && DATA_GROUP_NAME) {
                STRING_COPY(TOKEN_TEXT_BUFFER,(char far *)MK_FP(STRING_POOL_SEG,DATA_GROUP_NAME));
                STRING_APPEND(TOKEN_TEXT_BUFFER,STR_COLON);
            }
        case SC_EXTERN:
            dest=TOKEN_TEXT_BUFFER+STRING_LENGTH(TOKEN_TEXT_BUFFER);
            p=(char far *)MK_FP(*((unsigned int near *)NAME_W(SYM_W(symbol,SYM_NAME),NAME_TEXT_BANK)),
                               NAME_W(SYM_W(symbol,SYM_NAME),NAME_TEXT_OFFSET));
            if(SYM_B(symbol,SYM_FLAGS)&SFLAG_PASCAL) {
                while(*p) *dest++=RTL_TOUPPER((int)*p++);
                *dest++=0;
            } else {
                if(OPTION_UNDERSCORES) *dest++='_';
                STRING_COPY(dest,p);
            }
            break;
        case SC_STATIC:
            if(TYPE_W(SYM_W(symbol,SYM_TYPE),TYPE_KIND)!=TK_FUNCTION && DATA_GROUP_NAME) {
                STRING_COPY(dest,(char far *)MK_FP(STRING_POOL_SEG,DATA_GROUP_NAME));
                STRING_APPEND(dest,STR_COLON);
                dest+=STRING_LENGTH(dest);
            }
        case SC_BLOCK_STATIC: case SC_AUTO: case SC_PARAM:
            {
#ifdef TC101
                dest[0]=0x1A;
#else
                unsigned int number;
#endif
                entry=FIND_OR_ADD_VARIABLE(PREPARE_SYMBOL(symbol),0,GET_PREPARED_FLAGS(PREPARE_SYMBOL(symbol)));
                ++VAR_W(entry,VAR_USE_COUNT);
                VAR_B(entry,VAR_FLAGS)|=VARF_IN_MEMORY;
                number=entry;
#ifndef TC101
                dest[0]=0x1A;
#endif
                dest[1]=NIB(number,12);dest[2]=NIB(number,8);
                dest[3]=NIB(number,4);dest[4]=((unsigned char)number&15)+'a';
                dest[5]=0;
            }
            break;
        case SC_ENUM_CONST:
            RTL_ITOA10(SYM_W(symbol,SYM_STORAGE),TOKEN_TEXT_BUFFER);
            break;
        default:
            REPORT_ERROR(MSG_IMPROPER_USE_TYPEDEF);
        }
    }
}
#undef NIB


extern unsigned int CURRENT_TOKEN_RECORD;
extern int  TOKEN_TYPE;
extern long  TOKEN_CONST_VALUE;
extern int far pascal SCAN_ASM_TOKEN(void);
extern void far pascal ADVANCE_TOKEN(void);
extern unsigned char far pascal TOKEN_IS_TYPE_START(void far *);
extern void far pascal REPORT_CURRENT_TOKEN(unsigned int);
extern unsigned int far pascal PARSE_TYPE_NAME(unsigned int);
extern int far pascal LEX_NEXT_TOKEN(void);
extern void far pascal BCC_LEX_SPECIAL(unsigned char);
#ifdef TC101
#define ASMT_CODE(n) ((n)-1)    /* 1.01 has one class less: no 75h */
#else
#define ASMT_CODE(n) (n)
#endif
/* CPP_PARSE_ASM_MEMBER: handles '.' in an asm operand: ".member" or "(type).member"
   (the type must be a struct). A data member (MEMB_FLAGS kind 0) found in the type, or
   by FIND_ASM_MEMBER, turns TOKEN_TEXT_BUFFER into "+offset" (MEMB_VALUE); otherwise
   the '.' is passed on as an ordinary character. Returns 1 when done, 0 at end of line
   (token 7Ch of SCAN_ASM_TOKEN) or ';', 2 after an error. */
int far pascal CPP_PARSE_ASM_MEMBER(void)
{
#ifdef TC101
    int token;
    unsigned int name;
#else
    unsigned int name;
    int token;
#endif
    register unsigned int type;
    register unsigned int member;
    token=SCAN_ASM_TOKEN();
    if(token==TOK_LPAREN) {
        ADVANCE_TOKEN();
        if(!TOKEN_IS_TYPE_START(&CURRENT_TOKEN_RECORD)) {
            REPORT_CURRENT_TOKEN(MSG_EXPRESSION_SYNTAX);
            return 2;
        }
        type=PARSE_TYPE_NAME(3);
        LEX_NEXT_TOKEN();
        if(!type) return 0;
        if(TYPE_W(type,TYPE_KIND)!=TK_STRUCT) {
            REPORT_CURRENT_TOKEN(MSG_NOT_ALLOWED_TYPE);
            type=0;
        }
        if(TOKEN_TYPE!=TOK_IDENT) {
            REPORT_CURRENT_TOKEN(MSG_INVALID_USE_DOT);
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
        if(type==0) member=FIND_ASM_MEMBER(name);
        else member=FIND_MEMBER_BY_NAME(name,type);
        if(member && (MEMBER_B(member,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FIELD) {
            TOKEN_TEXT_BUFFER[0]='+';
            RTL_ITOA10(MEMBER_W(member,MEMB_VALUE),TOKEN_TEXT_BUFFER+1);
        } else BCC_LEX_SPECIAL('.');
        break;
    default:
        BCC_LEX_SPECIAL('.');
        if(token==ASMT_CODE(0x7C)) return 0;
        else if(token==TOK_SEMICOLON) return 0;
    }
    return 1;
}


extern unsigned int FLOW_BLOCK_POOL_SEG;
extern unsigned int far pascal ALLOC_LABEL_RECORD(void);
extern unsigned int far pascal NEW_LABEL_IF_ENABLED(void);
extern unsigned int far pascal NEW_JUMP_BLOCK(unsigned int,unsigned int,unsigned int,unsigned int,unsigned int);
extern void far pascal APPEND_BLOCK_CHAIN(unsigned int,unsigned int,unsigned int);
/* CPP_PARSE_ASM_JUMP: a jump in asm code to the C label named in TOKEN_TEXT_BUFFER:
   appends '@' to the statement text, finds the label in LABEL_LIST_HEAD (record 0's
   name is set to the name first, as a sentinel, so the search loop always stops; ending
   at 0 means not found) or creates it, and while code is being generated
   (NO_ERRORS_YET) adds a jump block of jump kind jump_kind (a JUMP_ of OPCODE.H; the
   block gets BLOCKF_JUMP_FIXED) to the function's block chain (OPEN_FUNCTION_STATE). */
void far pascal CPP_PARSE_ASM_JUMP(unsigned int jump_kind)
{
    unsigned int name;
    register unsigned int label;
    register unsigned int block;
    BCC_LEX_SPECIAL('@');
    name=BCC_SYMBOL_CREATE(TOKEN_TEXT_BUFFER,TOK_IDENT);
    LABEL_W(0,LABEL_NAME)=name;
    for(label=LABEL_LIST_HEAD;LABEL_W(label,LABEL_NAME)!=name;label=LABEL_W(label,LABEL_NEXT));
    if(!label) {
        label=ALLOC_LABEL_RECORD();
        LABEL_W(label,LABEL_NAME)=name;
        LABEL_W(label,LABEL_BLOCK)=NEW_LABEL_IF_ENABLED();
        LABEL_W(label,LABEL_TEMPS)=0;
        LABEL_W(label,LABEL_SERIAL_LOW)=0;
        LABEL_W(label,LABEL_SERIAL_HIGH)=0x7FFF;
    }
    if(NO_ERRORS_YET) {
        block=NEW_JUMP_BLOCK(LABEL_W(label,LABEL_BLOCK),TOKEN_FILE_NODE,TOKEN_LINE,TOKEN_FILE_NODE,TOKEN_LINE);
        CNODE_W(block,CNODE_JUMP_KIND)=jump_kind;
        CNODE_W(block,CNODE_FLAGS)|=BLOCKF_JUMP_FIXED;
        APPEND_BLOCK_CHAIN(OPEN_FUNCTION_STATE,block,LOOP_NEST_FACTOR);
    }
}
