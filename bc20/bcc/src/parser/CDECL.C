/* target: ovr127_C202UNIT */
/* Role: parser (C mode): external and local declarations: storage classes, struct fields
   and bitfields, initializers and their data, function definitions. Entry points:
   BCC_STATEMENT_MAIN, TOKEN_STARTS_TYPE, BCC_STMT_BUILD, REPORT_AND_SKIP,
   BCC_STMT_DECL_PARSE, BCC_STMT_FUNCTION_NEAR, BCC_STMT_BIND_FIELD, STBEGIN (+3 more). Map
   of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y -y */
/* Overview: declarations in the C front end (COMPILE_C_SOURCE, for .c
   files).  BCC_STATEMENT_MAIN is the top of the C parse: it reads external
   declarations until end of input.  A declaration is: specifiers
   (BCC_STMT_BUILD: storage class, type keywords, struct/union/enum
   bodies, typedef names, modifiers), then a list of declarators
   (BCC_STMT_PARSE_NEXT), each declared with DECLARE_SYMBOL and perhaps
   initialised (STINIT for static data written as bytes,
   BCC_STMT_FINISH_NEAR for locals initialised by code).  A function
   declarator followed by '{' is a definition (BCC_STMT_MEMBER_NEAR), whose
   body goes to PARSE_BLOCK_BODY in STMTC.C.  Local declarations at the
   start of a block come through BCC_STMT_DECL_PARSE.
   Tokens come straight from the lexer: NEXT() returns the next token code (TOKEN_TYPE),
   with one token of push-back (TOKEN_PUSHED_BACK); names and constant values are in
   TOKEN_CONST_VALUE. Symbols are C symbol records (CSYM_*) in scopes C_GLOBAL_SCOPE,
   C_FUNCTION_SCOPE and the block scope C_DECL_SCOPE. C symbol classes (CSYM_CLASS,
   C_DECL_STORAGE_CLASS) are the SC_ numbers. Types use the C layout of the type pool
   (TYPE_C_* fields).
   Some functions are written with pseudo-variables (_SI, _DI, _ES, _BX, _AX) and
   ES_W/ES_B accessors: _SI is usually the symbol, _DI the type or the flag word passed
   to DECLARE_SYMBOL. */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "SYMCLASS.H"
#include "TOKEN.H"
#include "KIND.H"
#include "EXPROP.H"
#include "MSG.H"
#include "POOL.H"
#include "IDE.H"
#ifdef TC101
#undef TYPE_C_FUNC_FLAGS
#define TYPE_C_FUNC_FLAGS 0x09
#undef MEMB_C_TYPE
#define MEMB_C_TYPE 0x0A
#endif
static unsigned int near pascal BCC_STMT_CHECK_TYPE_NEAR(unsigned int kind,unsigned int type);


int far pascal TOKEN_STARTS_TYPE(unsigned int kind);
unsigned int far pascal BCC_STMT_BUILD(void);
static int near pascal BCC_STMT_PARSE_NEXT(unsigned int kind,unsigned int base,unsigned int allowed);
extern unsigned int TOKEN_TYPE; extern unsigned int C_DECL_STORAGE_CLASS;
extern unsigned long TOKEN_POSITION;
extern unsigned char TOKEN_PUSHED_BACK,LANGUAGE_MODE;
extern void (far pascal *BEGIN_BACKEND_OUTPUT_HOOK)(void);
extern void (far pascal *RESET_EXPR_POOL_HOOK)(void);
extern int far pascal LEX_NEXT_TOKEN(void);
extern void far pascal CHECK_CTRL_BREAK(void);
extern void far pascal PARSE_ASM_STATEMENT(void);
#define NEXT() (TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN())
/* BCC_STATEMENT_MAIN: parses a whole C file: external declarations, file-level asm
   statements, stray '}' errors. A declaration without storage class is a global
   definition; auto and are not allowed here.
   The expression pool is reset after each declaration
   (RESET_EXPR_POOL_HOOK).  The back end is started first, as functions
   are compiled as soon as they are parsed. */
void far pascal BCC_STATEMENT_MAIN(void)
{
    unsigned int statement;
    C_CURRENT_FUNCTION_SYMBOL=0;
    NEXT();
    BEGIN_BACKEND_OUTPUT_HOOK();
#ifndef TC101
    if(TOKEN_TYPE==0 && LANGUAGE_MODE==LANG_ANSI) REPORT_ERROR(MSG_FILE_MUST_CONTAIN);
#endif
    for(;;) {
        CHECK_CTRL_BREAK();
        if(TOKEN_TYPE==0) break;
        MARK_LOGICAL_LINE();
        C_DECL_START_POSITION=TOKEN_POSITION;
        if(TOKEN_TYPE==TOK_ASM) PARSE_ASM_STATEMENT();
        else if(TOKEN_TYPE==TOK_RBRACE) REPORT_ERROR(MSG_UNEXPECTED);
        else {
            if(TOKEN_STARTS_TYPE(TOKEN_TYPE)) {
                statement=BCC_STMT_BUILD();
                if(statement==0) goto next;
                if(C_DECL_STORAGE_CLASS==0) C_DECL_STORAGE_CLASS=SC_GLOBAL;
                else if(C_DECL_STORAGE_CLASS==SC_AUTO || C_DECL_STORAGE_CLASS==SC_REGISTER) {
                    REPORT_ERROR(MSG_STORAGE_CLASS_NOT_258,(char far *)STORAGE_CLASS_NAMES[C_DECL_STORAGE_CLASS]);
                    C_DECL_STORAGE_CLASS=SC_GLOBAL;
                }
            } else {C_DECL_STORAGE_CLASS=SC_GLOBAL;statement=0;}
            if(TOKEN_TYPE!=TOK_SEMICOLON) {
                C_OLD_STYLE_PARAM_LIST=0;
                BCC_STMT_PARSE_NEXT(C_DECL_STORAGE_CLASS,statement,1);
            }
        }
        RESET_EXPR_POOL_HOOK();
next:
        NEXT();
    }
#ifdef IDE
    SET_CODE_SEGMENT_LAST_LINE(CURRENT_LINE-1);
#endif
}
#undef NEXT


static unsigned int near pascal BCC_STMT_SPECIAL_CHECK(unsigned int name);
extern long TOKEN_CONST_VALUE;
/* TOKEN_STARTS_TYPE: nonzero if token kind can start declaration specifiers: a keyword
   with flag 0x30 in TOKEN_START_FLAGS, or an identifier naming a typedef
   (BCC_STMT_SPECIAL_CHECK reads the identifier from TOKEN_CONST_VALUE). */
int far pascal TOKEN_STARTS_TYPE(unsigned int kind)
{
    if(TOKEN_START_FLAGS[kind]&0x30)
        return 1;
    else if(kind==TOK_IDENT && BCC_STMT_SPECIAL_CHECK((unsigned int)TOKEN_CONST_VALUE)) return 1;
    return 0;
}


static unsigned int near pascal BCC_STMT_ALLOC(int kind);
static unsigned int near pascal BCC_STMT_LOOKUP(void);
struct Modifiers { unsigned char convention,distance,flags; };
extern struct Modifiers C_DECL_MODIFIERS;
extern unsigned int C_DECL_STORAGE_CLASS; extern unsigned int C_DECL_SYMBOL_FLAGS; extern unsigned int TOKEN_TYPE;
extern unsigned char TOKEN_PUSHED_BACK,UNSIGNED_CHAR;
extern unsigned int (far pascal *MODE_HOOK)(unsigned int);
extern struct Modifiers far pascal BCC_STMT_BEGIN(struct Modifiers);
/* BCC_STMT_BUILD: parses declaration specifiers and returns the base type (0 after an
   error). Leaves the storage class in C_DECL_STORAGE_CLASS (0 if none), const and
   volatile in C_DECL_SYMBOL_FLAGS and modifiers in C_DECL_MODIFIERS. short, long,
   signed and unsigned are collected in is_short, is_long, is_signed and is_unsigned and
   combined with the base kind at the end (plain char is unsigned with -K,
   UNSIGNED_CHAR). The basic types come from MODE_HOOK(kind).
   The first token after the specifiers is left pushed back. */
unsigned int far pascal BCC_STMT_BUILD(void)
{
    unsigned int node=0;
    unsigned int is_unsigned=0,is_signed=0,is_short=0,is_long=0;
    unsigned int kind=TK_UNDEFINED;
    unsigned int qualifiers=0,done;
    C_DECL_MODIFIERS.convention=0;C_DECL_MODIFIERS.distance=0;C_DECL_MODIFIERS.flags=0;C_DECL_STORAGE_CLASS=0;
    do {
        done=0;
        C_DECL_MODIFIERS=BCC_STMT_BEGIN(C_DECL_MODIFIERS);
        switch(TOKEN_TYPE) {
        case TOK_STATIC: if(C_DECL_STORAGE_CLASS) REPORT_ERROR(MSG_TOO_MANY_STORAGE);C_DECL_STORAGE_CLASS=SC_STATIC;break;
        case TOK_EXTERN: if(C_DECL_STORAGE_CLASS) REPORT_ERROR(MSG_TOO_MANY_STORAGE);C_DECL_STORAGE_CLASS=SC_EXTERN;break;
        case TOK_TYPEDEF: if(C_DECL_STORAGE_CLASS) REPORT_ERROR(MSG_TOO_MANY_STORAGE);C_DECL_STORAGE_CLASS=SC_TYPEDEF;break;
        case TOK_AUTO: if(C_DECL_STORAGE_CLASS) REPORT_ERROR(MSG_TOO_MANY_STORAGE);C_DECL_STORAGE_CLASS=SC_AUTO;break;
        case TOK_REGISTER: if(C_DECL_STORAGE_CLASS) REPORT_ERROR(MSG_TOO_MANY_STORAGE);C_DECL_STORAGE_CLASS=SC_REGISTER;break;
        case TOK_CONST: if(qualifiers&TYPEF_CONST) REPORT_ERROR(MSG_CONFLICTING_TYPE);qualifiers|=TYPEF_CONST;break;
        case TOK_VOLATILE: if(qualifiers&TYPEF_VOLATILE) REPORT_ERROR(MSG_CONFLICTING_TYPE);qualifiers|=TYPEF_VOLATILE;break;
        case TOK_VOID: if(kind) REPORT_ERROR(MSG_TOO_MANY_TYPES);kind=TK_VOID;break;
        case TOK_CHAR: if(kind) REPORT_ERROR(MSG_TOO_MANY_TYPES);kind=TK_CHAR;break;
        case TOK_SHORT: is_short=1;break;
        case TOK_LONG: is_long=1;break;
        case TOK_UNSIGNED: is_unsigned=1;break;
        case TOK_SIGNED: is_signed=1;break;
        case TOK_INT: if(kind) REPORT_ERROR(MSG_TOO_MANY_TYPES);kind=TK_INT;break;
        case TOK_DOUBLE: if(kind) REPORT_ERROR(MSG_TOO_MANY_TYPES);kind=TK_DOUBLE;break;
        case TOK_FLOAT: if(kind) REPORT_ERROR(MSG_TOO_MANY_TYPES);kind=TK_FLOAT;break;
        case TOK_ENUM:
            if(kind || is_short || is_unsigned || is_long || is_signed) REPORT_ERROR(MSG_TOO_MANY_TYPES);
            node=BCC_STMT_LOOKUP();if(!node) return 0;
            kind=TK_ENUM;TOKEN_PUSHED_BACK=1;break;
        case TOK_STRUCT:
            if(kind) REPORT_ERROR(MSG_TOO_MANY_TYPES);
            node=BCC_STMT_ALLOC(1);if(!node) return 0;
            kind=TK_STRUCT;TOKEN_PUSHED_BACK=1;break;
        case TOK_UNION:
            if(kind) REPORT_ERROR(MSG_TOO_MANY_TYPES);
            node=BCC_STMT_ALLOC(2);if(!node) return 0;
            kind=TK_STRUCT;TOKEN_PUSHED_BACK=1;break;
        case TOK_IDENT:
            if(kind) {
                TOKEN_PUSHED_BACK=1;done=1;
                break;
            }
            node=BCC_STMT_SPECIAL_CHECK(TOKEN_CONST_VALUE);
            if(node) kind=-1;
            else {TOKEN_PUSHED_BACK=1;done=1;}
            break;
        default:
            TOKEN_PUSHED_BACK=1;done=1;
        }
        TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN();
        MARK_LOGICAL_LINE();
    } while(!done);
    if(is_long&&is_short) REPORT_ERROR(MSG_TOO_MANY_TYPES);
    else if(is_signed&&is_unsigned) REPORT_ERROR(MSG_TOO_MANY_TYPES);
    switch(kind) {
    case TK_CHAR:
        if(is_unsigned) kind=TK_UCHAR;
        else if(!is_signed && UNSIGNED_CHAR) kind=TK_UCHAR;
        break;
    case TK_FLOAT:
        if(is_long) kind=TK_DOUBLE;
        if(is_unsigned||is_signed) REPORT_ERROR(MSG_TOO_MANY_TYPES);
        break;
    case TK_DOUBLE:
        if(is_long) kind=TK_LDOUBLE;
        if(is_unsigned||is_signed) REPORT_ERROR(MSG_TOO_MANY_TYPES);
        break;
    case 0: case TK_INT:
        if(is_long&&is_unsigned) kind=TK_ULONG;
        else if(is_long) kind=TK_LONG;
        else if(is_short&&is_unsigned) kind=TK_USHORT;
        else if(is_short) kind=TK_SHORT;
        else if(is_unsigned) kind=TK_UINT;
        else kind=TK_INT;
    }
    if(!node) node=MODE_HOOK(kind);
    C_DECL_SYMBOL_FLAGS=qualifiers;
    return node;
}


extern unsigned int far pascal LOOKUP_SYMBOL(unsigned int,unsigned int,unsigned char);
/* BCC_STMT_SPECIAL_CHECK: if name is a typedef in scope, returns its type (a typedef
   declared far also sets the far modifier); else 0. */
static unsigned int near pascal BCC_STMT_SPECIAL_CHECK(unsigned int name)
{
    unsigned int record;
    record=LOOKUP_SYMBOL(name,C_DECL_SCOPE,0);
    if(record && CSYM_B(record,CSYM_CLASS)==SC_TYPEDEF) {
        if(CSYM_W(record,CSYM_FLAGS)&CFLAG_FAR) {
            if(C_DECL_MODIFIERS.distance) REPORT_ERROR(MSG_CONFLICTING_TYPE);
            C_DECL_MODIFIERS.distance=DIST_FAR;
        }
        return CSYM_W(record,CSYM_TYPE);
    } else
        return 0;
}


static void near pascal BCC_STMT_CHECK_NEAR(unsigned int name);
extern unsigned int C_DECL_STORAGE_CLASS; extern unsigned int TOKEN_TYPE; extern unsigned int DIAG_NAME_BUFFER; extern unsigned int C_DECL_SYMBOL_FLAGS;
extern signed char BCC_PACK_FLAG;
extern unsigned int far pascal BCC_STMT_FIND2(unsigned int,unsigned int,unsigned char);
extern unsigned int far pascal NEW_STRUCT_TYPE(signed char);
extern unsigned int far pascal DECLARE_SYMBOL(unsigned int,unsigned int,unsigned char,unsigned int,unsigned int,unsigned int,unsigned int);
extern char far *far pascal NAME_TEXT_COPY(unsigned int);

extern void far cdecl BCC_STMT_ERROR_NEAR(unsigned int,char far *);
extern unsigned int far pascal PARSE_CONSTANT_EXPR(unsigned int);
extern unsigned int far pascal BCC_STMT_DECL_NEW(unsigned int);
extern unsigned int far pascal BCC_STMT_BIND_TYPE(unsigned int,unsigned int);
extern unsigned int (far pascal *TYPE_ALIGNMENT_HOOK)(unsigned int);
extern unsigned int (far pascal *SIZE_OF_TYPE_CHECKED_HOOK)(unsigned int);
extern unsigned int far pascal ADD_STRUCT_MEMBER(unsigned int,unsigned int,unsigned int,unsigned int,unsigned char,unsigned char,unsigned int);
#define NEXT() (TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN())
/* BCC_STMT_ALLOC: parses a struct (kind 1) or union (kind 2) specifier after its
   keyword and returns the type. "struct name" without a body refers to (or
   forward-declares) the tag; with a body, the members are laid out: offsets, bitfields
   packed into 16-bit units (a width of 16 is stored as 0), word alignment when
   BCC_PACK_FLAG (probably the -a option) is set, and the total size (an empty struct is
   an error and gets size 1;
   more than 64K is an error). Unnamed bitfields only advance the bit position. The tag
   symbol is in C_DECL_SCOPE. */
static unsigned int near pascal BCC_STMT_ALLOC(int kind)
{
    unsigned int base,type,result,declaration,symbol,head,field,name,saved_kind;
    int width,bits;
    unsigned long size;
    int named=0;
    saved_kind=C_DECL_STORAGE_CLASS;
    if(NEXT()==TOK_IDENT) {name=TOKEN_CONST_VALUE;NEXT();}
    else name=0;
    if(TOKEN_TYPE!=TOK_LBRACE) {
        if(name) {
            if(TOKEN_TYPE==TOK_SEMICOLON)
                symbol=BCC_STMT_FIND2(name,C_DECL_SCOPE,2);
            else
                symbol=LOOKUP_SYMBOL(name,C_DECL_SCOPE,2);
            if(!symbol) {
                result=NEW_STRUCT_TYPE((signed char)kind);
                TYPE_POOL_LENGTH_MARK=TYPE_POOL_LENGTH;
                TYPE_W(result,TYPE_C_TAG_SYMBOL)=DECLARE_SYMBOL(name,C_DECL_SCOPE,2,SC_TAG,result,0,0);
            } else {
                result=CSYM_W(symbol,CSYM_TYPE);
                if(TYPE_SC(result,TYPE_C_BYTE9)!=kind) {
                    DIAG_NAME_BUFFER=0;
                    REPORT_ERROR(MSG_TYPE_MISMATCH,NAME_TEXT_COPY(name));
                }
            }
        } else {
            BCC_STMT_ERROR_NEAR(MSG_EXPECTED_216,(char far *)0);
            result=0;
        }
        C_DECL_STORAGE_CLASS=saved_kind;
        return result;
    }
    size=0;bits=0;head=0;
    if(name) {
        symbol=BCC_STMT_FIND2(name,C_DECL_SCOPE,2);
        if(!symbol) {
            result=NEW_STRUCT_TYPE((signed char)kind);
            TYPE_W(result,TYPE_C_TAG_SYMBOL)=DECLARE_SYMBOL(name,C_DECL_SCOPE,2,SC_TAG,result,0,0);
        } else {
            result=CSYM_W(symbol,CSYM_TYPE);
            if(TYPE_W(result,TYPE_C_MEMBERS)) BCC_STMT_CHECK_NEAR(name);
            if(TYPE_SC(result,TYPE_C_BYTE9)!=kind) {
                DIAG_NAME_BUFFER=0;
                REPORT_ERROR(MSG_TYPE_MISMATCH,NAME_TEXT_COPY(name));
            }
        }
        named=1;
    } else {
        result=NEW_STRUCT_TYPE((signed char)kind);
        DECLARE_SYMBOL(0,C_DECL_SCOPE,2,SC_TAG,result,0,0);
    }
    TYPE_W(result,TYPE_C_SIZE)=1;
    while(NEXT()!=TOK_RBRACE && TOKEN_TYPE!=0) {
#ifndef TC101
        if(LANGUAGE_MODE==LANG_ANSI && !TOKEN_STARTS_TYPE(TOKEN_TYPE)) REPORT_ERROR(MSG_TYPE_NAME_EXPECTED);
#endif
        base=BCC_STMT_BUILD();
        if(C_DECL_STORAGE_CLASS) REPORT_ERROR(MSG_STORAGE_CLASS_NOT_258,(char far *)STORAGE_CLASS_NAMES[C_DECL_STORAGE_CLASS]);
        if(base) {
            for(;;) {
                if(TOKEN_TYPE==TOK_COLON) {
                    NEXT();
                    if(!PARSE_CONSTANT_EXPR(2)) continue;
#ifdef TC101       /* 1.01 looks for the ',' before it uses the width */
                    if(TOKEN_TYPE!=TOK_COMMA) {
                        if(TOKEN_TYPE!=TOK_SEMICOLON)
                            BCC_STMT_ERROR_NEAR(MSG_DECLARATION_MISSING,(char far *)0);
                        break;
                    }
#endif
                    width=TOKEN_CONST_VALUE;
                    if(width>16) {REPORT_ERROR(MSG_BIT_FIELD_TOO_LARGE);width=0;}
#ifdef TC101
                    NEXT();
#endif
                    if(width==0) {
                        if(bits) {
                            if(BCC_PACK_FLAG!=0) size+=BITFIELD_UNIT_BYTES;
                            else size+=1;
                            bits=0;
                        }
                    } else if(bits+width>16) {
                        if(BCC_PACK_FLAG!=0) size+=BITFIELD_UNIT_BYTES;
                        else size+=1;
                        bits=0;
                    }
                    bits+=width;
                    if(!BCC_PACK_FLAG && bits>8) {
                        size+=(unsigned int)bits>>3;
                        bits=bits&7;
                    }
#ifndef TC101
                    if(TOKEN_TYPE!=TOK_COMMA) {
                        if(TOKEN_TYPE!=TOK_SEMICOLON)
                            BCC_STMT_ERROR_NEAR(MSG_DECLARATION_MISSING,(char far *)0);
                        break;
                    }
                    NEXT();
#endif
                    continue;
                }
                declaration=BCC_STMT_DECL_NEW(0);
                if(!declaration) break;
                name=C_DECLARATOR_NAME;
                type=BCC_STMT_BIND_TYPE(declaration,base);
                if(TOKEN_TYPE==TOK_COLON) {
                    NEXT();
                    if(!PARSE_CONSTANT_EXPR(2)) break;
                    width=TOKEN_CONST_VALUE;
                    if(width==0) REPORT_ERROR(MSG_BIT_FIELDS_MUST);
                    if(width==16) width=0;
                    else if(width>16) {REPORT_ERROR(MSG_BIT_FIELD_TOO_LARGE);width=0;}
                    if(bits+width>16) {
                        if(BCC_PACK_FLAG!=0) size+=BITFIELD_UNIT_BYTES;
                        else size+=1;
                        bits=0;
                    }
                    if(TYPE_B(type,TYPE_C_KIND)>TK_UINT) {REPORT_ERROR(MSG_BIT_FIELDS_MUST_SIGNED);type=MODE_HOOK(TK_INT);}
                } else {
                    width=0;
                    if(TYPE_B(type,TYPE_C_KIND)==TK_FUNCTION) REPORT_ERROR(MSG_FUNCTIONS_MAY_NOT_PART);
                }
                if(kind==1) {
                    if(!width && bits) {
                        size+=1;
#ifndef TC101
                        if(bits>8) size+=1;
#endif
                        bits=0;
                    }
                    if(BCC_PACK_FLAG!=0) size+=(unsigned int)size%TYPE_ALIGNMENT_HOOK(type);
                    field=ADD_STRUCT_MEMBER(name,head,type,(unsigned int)size,(unsigned char)bits,(unsigned char)width,C_DECL_SYMBOL_FLAGS);
                    if(!head) head=field;
                    if(!width) size+=SIZE_OF_TYPE_CHECKED_HOOK(type);
                    else {
                        bits+=width;
                        if(!BCC_PACK_FLAG && bits>=8) {
                            size+=(unsigned int)bits>>3;
                            bits=bits&7;
                        }
                    }
                } else {
                    field=ADD_STRUCT_MEMBER(name,head,type,0,0,(unsigned char)width,C_DECL_SYMBOL_FLAGS);
                    if(!head) head=field;
                    if(!width) {
                        if(SIZE_OF_TYPE_CHECKED_HOOK(type)>size) size=SIZE_OF_TYPE_CHECKED_HOOK(type);
                    } else {
                        if(BITFIELD_UNIT_BYTES>size) size=BITFIELD_UNIT_BYTES;
                    }
                }
                if(TOKEN_TYPE!=TOK_COMMA) {
                    if(TOKEN_TYPE!=TOK_SEMICOLON)
                        BCC_STMT_ERROR_NEAR(MSG_DECLARATION_MISSING,(char far *)0);
                    break;
                }
                NEXT();
            }
        }
        if(TOKEN_TYPE==TOK_RBRACE) break;
    }
    if(bits) {
        if(BCC_PACK_FLAG!=0) size+=BITFIELD_UNIT_BYTES;
        else size+=1;
    } else if(size==0) {REPORT_ERROR(MSG_SIZE_TYPE_UNKNOWN_ZERO);size=1;}
    if(BCC_PACK_FLAG!=0) {size+=1;size&=0xFFFFFFFEUL;}
    if(size&0xFFFF0000UL) {REPORT_ERROR(MSG_STRUCTURE_SIZE_TOO);size=1;}
    TYPE_W(result,TYPE_C_SIZE)=(unsigned int)size;TYPE_W(result,TYPE_C_MEMBERS)=head;
    NEXT();
    if(named) TYPE_POOL_LENGTH_MARK=TYPE_POOL_LENGTH;
    C_DECL_STORAGE_CLASS=saved_kind;
    return result;
}
#undef NEXT


extern unsigned char TOKEN_PUSHED_BACK,OPTION_SOURCE_DEBUG;
extern signed char OPTION_ENUMS_AS_INT;
extern unsigned int TOKEN_TYPE;
extern long BCC_ENUM_LIMIT_LO;
extern unsigned int far pascal MAKE_ENUM_TYPE(unsigned int);
#define NEXT() (TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN())
/* BCC_STMT_LOOKUP: parses an enum specifier after its keyword and returns the type.
   Each enumerator becomes an SC_ENUM_CONST symbol holding its value; values count up
   from the previous one unless given. An enum whose values fit in a signed char is
   marked byte-sized (TYPE_C_TARGET 1) unless -b (OPTION_ENUMS_AS_INT). With debug
   information the enumerators are also kept as a field list (TYPE_C_MEMBERS). */
static unsigned int near pascal BCC_STMT_LOOKUP(void)
{
    unsigned int type,record,head,field;
    int next_value;
    int minimum,maximum;
    unsigned int name;
    if(NEXT()==TOK_IDENT) {
        name=TOKEN_CONST_VALUE;
        NEXT();
    } else name=0;
    head=0;
    if(TOKEN_TYPE==TOK_LBRACE) {
        if(name) {
            record=BCC_STMT_FIND2(name,C_DECL_SCOPE,2);
            if(!record) {
                type=MAKE_ENUM_TYPE(0);
                DECLARE_SYMBOL(name,C_DECL_SCOPE,2,SC_TAG,type,0,0);
            } else {
                type=CSYM_W(record,CSYM_TYPE);
                if(TYPE_W(type,TYPE_C_MEMBERS)) BCC_STMT_CHECK_NEAR(name);
            }
        } else type=MAKE_ENUM_TYPE(0);
        next_value=-1;
        minimum=0;maximum=0;
        while(NEXT()!=TOK_RBRACE) {
            if(TOKEN_TYPE!=TOK_IDENT) break;
            name=TOKEN_CONST_VALUE;
            NEXT();
            if(TOKEN_TYPE==TOK_ASSIGN) {
                NEXT();
                PARSE_CONSTANT_EXPR(4);
                next_value=TOKEN_CONST_VALUE;
            } else {
                if(next_value==BCC_ENUM_LIMIT_LO) REPORT_ERROR(MSG_NUMERIC_CONSTANT_TOO);
                next_value++;
            }
            record=DECLARE_SYMBOL(name,C_DECL_SCOPE,0,SC_ENUM_CONST,type,0,0);
            if(OPTION_SOURCE_DEBUG) {
                field=ADD_STRUCT_MEMBER(name,head,PLAIN_INT_TYPE,next_value,0,0,0);
                if(!head) head=field;
            }
            if(next_value<minimum) minimum=next_value;
            if(next_value>maximum) maximum=next_value;
            CSYM_W(record,CSYM_OFFSET)=next_value;
            if(TOKEN_TYPE!=TOK_COMMA) break;
        }
        if(TOKEN_TYPE!=TOK_RBRACE) {
            BCC_STMT_ERROR_NEAR(MSG_ENUM_SYNTAX_ERROR,(char far *)0);
            return 0;
        }
        NEXT();
        if(OPTION_ENUMS_AS_INT==0 && minimum>=-128 && maximum<=127) {
            TYPE_W(type,TYPE_C_TARGET)=1;
        }
        TYPE_W(type,TYPE_C_MEMBERS)=head;
    } else {
        if(name) {
            record=LOOKUP_SYMBOL(name,C_DECL_SCOPE,2);
            if(!record) {
                if(!OPTION_ENUMS_AS_INT) REPORT_ERROR(MSG_MUST_PREVIOUSLY_206);
                type=MAKE_ENUM_TYPE(0);
                DECLARE_SYMBOL(name,C_DECL_SCOPE,2,SC_TAG,type,0,0);
            } else {
                type=CSYM_W(record,CSYM_TYPE);
            }
        } else {
            BCC_STMT_ERROR_NEAR(MSG_ENUM_SYNTAX_ERROR,(char far *)0);
            return 0;
        }
    }
    TYPE_POOL_LENGTH_MARK=TYPE_POOL_LENGTH;
    return type;
}
#undef NEXT


extern unsigned char TOKEN_PUSHED_BACK;
extern void far pascal BCC_LEX_RESTORE(unsigned int);

#define NEXT() (TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN())
/* REPORT_AND_SKIP: reports error (with text) and recovers: skips tokens up to ';' or a
   '}' (left pushed back), stepping over whole brace groups and draining the characters
   of string literals. In MACRO_MODE (inside #if) it skips to the end of the line
   instead. */
void far cdecl REPORT_AND_SKIP(unsigned int error,char far *text)
{
    int token;
    int depth;
    MARK_LOGICAL_LINE();
    token=TOKEN_TYPE;
    REPORT_ERROR(error,text);
    if(MACRO_MODE) {
        while(token && token!=10) token=NEXT();
    } else {
        if(token==TOK_RBRACE) TOKEN_PUSHED_BACK=1;
        else {
            while(token && token!=TOK_SEMICOLON && token!=TOK_RBRACE) {
                if(token==TOK_LBRACE) {
                    depth=1;
                    for(;;) {
                        token=NEXT();
                        MARK_LOGICAL_LINE();
                        if(!token) return;
                        if(token==TOK_RBRACE) {
                            depth--;
                            if(depth<=0) break;
                        } else if(token==TOK_LBRACE) depth++;
                        else if(token==TOK_STRING) BCC_LEX_RESTORE(0);
                    }
                } else if(token==TOK_STRING) BCC_LEX_RESTORE(0);
                token=NEXT();
                MARK_LOGICAL_LINE();
            }
            if(token==TOK_RBRACE) TOKEN_PUSHED_BACK=1;
        }
    }
}
#undef NEXT


extern unsigned int C_DECL_STORAGE_CLASS,TOKEN_TYPE;
/* BCC_STMT_DECL_PARSE: parses one local declaration (no storage class means auto). */
void far pascal BCC_STMT_DECL_PARSE(void)
{
    unsigned int node=BCC_STMT_BUILD();
    if(!node)
        return;
    if(C_DECL_STORAGE_CLASS==0) C_DECL_STORAGE_CLASS=SC_AUTO;
    if(TOKEN_TYPE!=TOK_SEMICOLON) BCC_STMT_PARSE_NEXT(C_DECL_STORAGE_CLASS,node,0);
}


static int near pascal BCC_STMT_MEMBER_NEAR(unsigned int kind,unsigned int binding,unsigned int flags);
void far pascal BCC_STMT_FUNCTION_NEAR(void);
unsigned int far pascal STINIT(unsigned int type,unsigned int fixed,unsigned int mode);
static void near pascal BCC_STMT_FINISH_NEAR(unsigned int record);
extern unsigned int C_DECL_SYMBOL_FLAGS; extern unsigned int TOKEN_TYPE; extern unsigned int DIAG_NAME_BUFFER;
extern unsigned char LANGUAGE_MODE; extern unsigned char TOKEN_PUSHED_BACK; extern unsigned char OPTION_CALLING_CONVENTION; extern unsigned char OPTION_MEMORY_MODEL;
extern signed char OPTION_AUTO_FAR_DATA;
extern int far pascal IS_BARE_DECLARATOR(unsigned int);

extern unsigned int far pascal ALLOC_ARRAY_SEGMENTS(unsigned int);
extern unsigned int far pascal DEFINE_FAR_SEGMENT(void);
extern unsigned int far pascal FIND_OR_ADD_VARIABLE(unsigned int,unsigned char,unsigned char);
extern unsigned int far pascal BYTE_POOL_LENGTH(void);
extern unsigned int far pascal MERGE_DUPLICATE_BYTES(unsigned int);
extern void (far pascal *STREAM_HOOK)(unsigned int);
extern void (far pascal *ALIGN_OUTPUT_HOOK)(unsigned int);
extern void (far pascal *DEFINE_SYMBOL_HERE_HOOK)(unsigned int);
extern void (far pascal *RESERVE_BYTES_HOOK)(unsigned int);
#define NEXT() (TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN())
/* BCC_STMT_PARSE_NEXT: parses the declarators of one declaration with storage class
   kind and base type base. allowed is nonzero at file level (function definitions and
   old-style parameter lists allowed). For each declarator: a function is declared
   (extern or static; a definition goes to BCC_STMT_MEMBER_NEAR); an object gets its
   class, its segment (linkage: BSS, data, a far segment, or 0xFFFF for a communal
   variable with -Fc, OPTION_COMDEFS) and its flag word (symbol_flags, the CFLAG_ bits),
   possibly moved to far data by automatic far data (-Ff, FAR_DATA_THRESHOLD). Then the
   initializer: a static object is written as data by STINIT (char arrays of strings
   with -d, OPTION_MERGE_STRINGS, go to the merged string pool instead), an auto or
   object is initialised by code (BCC_STMT_FINISH_NEAR); a block static without
   initializer reserves its storage at once. Returns 1 if the declaration ended with
   ';'. */
static int near pascal BCC_STMT_PARSE_NEXT(unsigned int kind,unsigned int base,unsigned int allowed)
{
    unsigned int symbol,symbol_flags;
    unsigned int type,class_number,declarator,saved_flags,flags,linkage,result,temporary,output,buffer;
    if(kind==SC_REGISTER) {flags=CFLAG_REGISTER;kind=SC_AUTO;} else flags=0;
    saved_flags=C_DECL_SYMBOL_FLAGS;
    for(;;) {
        C_DECL_SYMBOL_FLAGS=saved_flags;
        declarator=BCC_STMT_DECL_NEW(allowed);
        symbol_flags=0;
        if(declarator==0) return 0;
        if((TOKEN_TYPE==TOK_SEMICOLON || TOKEN_TYPE==TOK_COMMA || TOKEN_TYPE==TOK_ASSIGN) && base==0 && IS_BARE_DECLARATOR(declarator)) REPORT_ERROR(MSG_TYPE_NAME_EXPECTED);
        if(base==0) base=PLAIN_INT_TYPE;
        type=BCC_STMT_BIND_TYPE(declarator,base);
        class_number=kind;
        if(kind==SC_TYPEDEF) {
            if(C_DECL_DISTANCE==DIST_FAR) {if(TYPE_B(type,TYPE_C_KIND)!=TK_FUNCTION) symbol_flags=CFLAG_FAR;}
        } else if(TYPE_B(type,TYPE_C_KIND)==TK_FUNCTION) {
            if(C_DECL_SCOPE==C_GLOBAL_SCOPE && allowed!=0 && TOKEN_TYPE==TOK_LBRACE) BCC_STMT_FUNCTION_NEAR();
            if(TYPE_B(type,TYPE_C_FUNC_FLAGS)&FUNCF_FAR) symbol_flags=CFLAG_FAR;else symbol_flags=CFLAG_NEAR;
            if(TYPE_B(type,TYPE_C_CALL_CONV)==CC_PASCAL) flags|=CFLAG_PASCAL;
            else {if(TYPE_B(type,TYPE_C_CALL_CONV)==3) flags|=0x2000;}
            if(C_DECL_SCOPE!=C_GLOBAL_SCOPE && allowed!=0) {
                if(LANGUAGE_MODE==LANG_ANSI && base==type) REPORT_ERROR(MSG_FUNCTION_DEFINITION);
                return BCC_STMT_MEMBER_NEAR(kind,type,flags);
            }
            if(kind==SC_STATIC) {
#ifndef TC101
                if(allowed==0) {REPORT_ERROR(MSG_STORAGE_CLASS_NOT_258,(char far *)STR_STATIC);class_number=SC_EXTERN;}
#endif
            } else class_number=SC_EXTERN;
            symbol=DECLARE_SYMBOL(C_DECLARATOR_NAME,C_DECL_SCOPE,0,class_number,type,0,flags|symbol_flags);
            if(TOKEN_TYPE==TOK_COMMA) {NEXT();continue;}
            if(TOKEN_TYPE!=TOK_SEMICOLON) {
                DIAG_NAME_BUFFER=0;
                REPORT_AND_SKIP(MSG_DECLARATION_SYNTAX,NAME_TEXT_COPY(CSYM_W(symbol,CSYM_NAME)));
                return 0;
            }
            return 1;
        } else {
            linkage=BSS_SEGMENT_ID;
            if(TYPE_B(type,TYPE_C_KIND)==TK_STRUCT) flags&=~CFLAG_REGISTER;
            switch(class_number) {
            case SC_EXTERN:
                if(TOKEN_TYPE!=TOK_ASSIGN) {
                    if(C_DECL_CALL_CONVENTION==CC_PASCAL) symbol_flags|=CFLAG_PASCAL;
                    else if(C_DECL_CALL_CONVENTION==0 && OPTION_CALLING_CONVENTION==1) symbol_flags|=CFLAG_PASCAL;
                    if(C_DECL_DISTANCE==DIST_NEAR) symbol_flags|=CFLAG_NEAR;
                    else if(C_DECL_DISTANCE==DIST_FAR || OPTION_MEMORY_MODEL==MM_HUGE || DATA_BSS_GROUPS_DIFFER!=0) {symbol_flags|=CFLAG_FAR;linkage=0xFFFF;}
                    else symbol_flags|=CFLAG_NEAR;
                    break;
                }
                if(allowed==0) {REPORT_AND_SKIP(MSG_EXTERN_VARIABLE_CANNOT,(char far *)0);return 0;}
                class_number=SC_GLOBAL;
            case SC_GLOBAL:
                if(C_DECL_CALL_CONVENTION==CC_PASCAL) symbol_flags|=CFLAG_PASCAL;
                else if(C_DECL_CALL_CONVENTION==0 && OPTION_CALLING_CONVENTION==1) symbol_flags|=CFLAG_PASCAL;
            case SC_STATIC:
                if(C_DECL_SCOPE!=C_GLOBAL_SCOPE) {symbol_flags|=CFLAG_HAS_DEFINITION;class_number=SC_BLOCK_STATIC;}
                if(C_DECL_DISTANCE==DIST_FAR) {
#ifndef TC101      /* 1.01 has no communal variables and no automatic far data */
                    if(OPTION_COMDEFS!=0 && class_number==SC_GLOBAL && TOKEN_TYPE!=TOK_ASSIGN) linkage=0xFFFF;
                    else
#endif
                    {
                        if(TYPE_B(type,TYPE_C_KIND)==TK_ARRAY && TYPE_B(type,TYPE_C_BYTE9)!=0) 
                            linkage=ALLOC_ARRAY_SEGMENTS(type);
                        else
                            linkage=DEFINE_FAR_SEGMENT();
                    }
                    symbol_flags|=CFLAG_FAR;
                } else if(DATA_BSS_GROUPS_DIFFER!=0 && TOKEN_TYPE!=TOK_ASSIGN) symbol_flags|=CFLAG_FAR;
                else {symbol_flags|=CFLAG_NEAR;if(TOKEN_TYPE==TOK_ASSIGN) linkage=DATA_SEGMENT_ID;}
                if(TOKEN_TYPE==TOK_ASSIGN) symbol_flags|=CFLAG_HAS_DEFINITION;
                break;
            case SC_AUTO:
                if(C_DECL_DISTANCE!=0) REPORT_ERROR(MSG_CONFLICTING_TYPE);
                if(TOKEN_TYPE==TOK_ASSIGN) symbol_flags|=CFLAG_HAS_DEFINITION|CFLAG_NEAR;
                else if(!SIZE_OF_TYPE_CHECKED_HOOK(type)) {
                    DIAG_NAME_BUFFER=0;
                    REPORT_ERROR(MSG_SIZE_UNKNOWN_ZERO,NAME_TEXT_COPY(C_DECLARATOR_NAME));
                }
            }
        }
#ifndef TC101
        if(OPTION_AUTO_FAR_DATA!=0 && MODEL_FAR_DATA!=0 && C_DECL_DISTANCE!=DIST_NEAR && !(symbol_flags&CFLAG_FAR)) {
            if(class_number==SC_EXTERN) {
                linkage=0xFFFF;symbol_flags&=~CFLAG_NEAR;symbol_flags|=CFLAG_FAR;
            } else if(TOKEN_TYPE==TOK_ASSIGN || (!OPTION_COMDEFS && class_number==SC_GLOBAL)) {
                if(SIZE_OF_TYPE_CHECKED_HOOK(type)>=FAR_DATA_THRESHOLD) {
                    linkage=DEFINE_FAR_SEGMENT();symbol_flags&=~CFLAG_NEAR;symbol_flags|=CFLAG_FAR;
                }
            } else if(class_number==SC_GLOBAL && OPTION_COMDEFS!=0) {
                linkage=0xFFFF;symbol_flags&=~CFLAG_NEAR;symbol_flags|=CFLAG_FAR;
            }
        }
#endif
        symbol=DECLARE_SYMBOL(C_DECLARATOR_NAME,C_DECL_SCOPE,0,class_number,type,linkage,flags|symbol_flags|C_DECL_SYMBOL_FLAGS);
        if(class_number==SC_AUTO || class_number==SC_PARAM) {
            CSYM_W(symbol,CSYM_VAR_ENTRY)=FIND_OR_ADD_VARIABLE(symbol,(TYPE_B(type,TYPE_C_KIND)),(CSYM_B(symbol,CSYM_FLAGS)));
        }
        if(TOKEN_TYPE==TOK_ASSIGN) {
            NEXT();
            if(class_number==SC_GLOBAL || class_number==SC_BLOCK_STATIC || class_number==SC_STATIC) {
#ifndef TC101
                CSYM_W(symbol,CSYM_FLAGS)&=~CFLAG_TENTATIVE;
#endif
                if((CSYM_W(symbol,CSYM_FLAGS)&CFLAG_CONST) && OPTION_MERGE_STRINGS &&
#ifndef TC101
                   class_number!=SC_BLOCK_STATIC &&
#endif
                   TYPE_B(CSYM_W(symbol,CSYM_TYPE),TYPE_C_KIND)==TK_ARRAY && TYPE_B(TYPE_W(CSYM_W(symbol,CSYM_TYPE),TYPE_TARGET),TYPE_C_KIND)<=TK_UCHAR) {
                    temporary=1;buffer=BYTE_POOL_LENGTH();output=2;
                    CSYM_W(symbol,CSYM_SEGMENT)=0;
                } else {
                    output=1;
                    STREAM_HOOK(CSYM_W(symbol,CSYM_SEGMENT));
                    if(BCC_PACK_FLAG) ALIGN_OUTPUT_HOOK(TYPE_ALIGNMENT_HOOK((CSYM_W(symbol,CSYM_TYPE))));
                    DEFINE_SYMBOL_HERE_HOOK(symbol);temporary=0;
                }
                result=STINIT((CSYM_W(symbol,CSYM_TYPE)),1,output);
                if(temporary) {CSYM_W(symbol,CSYM_OFFSET)=MERGE_DUPLICATE_BYTES(buffer);}
                if(result) {
                    CSYM_W(symbol,CSYM_TYPE)=result;
#ifndef TC101
                    if(OPTION_AUTO_FAR_DATA!=0 && MODEL_FAR_DATA!=0 && C_DECL_DISTANCE!=DIST_NEAR && !(symbol_flags&CFLAG_FAR) && SIZE_OF_TYPE_CHECKED_HOOK(result)>=FAR_DATA_THRESHOLD) {
                        DIAG_NAME_BUFFER=0;
                        REPORT_WARNING(MSG_ARRAY_VARIABLE_NEAR,NAME_TEXT_COPY(CSYM_W(symbol,CSYM_NAME)));
                    }
#endif
                }
                CSYM_W(symbol,CSYM_FLAGS)|=(CFLAG_ASSIGNED|CFLAG_VISIBLE);
            } else if(class_number==SC_AUTO || class_number==SC_REGISTER) BCC_STMT_FINISH_NEAR(symbol);
        } else if(class_number==SC_BLOCK_STATIC) {
            STREAM_HOOK(CSYM_W(symbol,CSYM_SEGMENT));
            if(BCC_PACK_FLAG) ALIGN_OUTPUT_HOOK(TYPE_ALIGNMENT_HOOK((CSYM_W(symbol,CSYM_TYPE))));
            DEFINE_SYMBOL_HERE_HOOK(symbol);
            result=SIZE_OF_TYPE_CHECKED_HOOK((CSYM_W(symbol,CSYM_TYPE)));
            if(result==0) {
                DIAG_NAME_BUFFER=0;
                REPORT_ERROR(MSG_SIZE_UNKNOWN_ZERO,NAME_TEXT_COPY(CSYM_W(symbol,CSYM_NAME)));
            } else RESERVE_BYTES_HOOK(result);
        }
#ifndef TC101
        else if(OPTION_COMDEFS!=0 && class_number==SC_GLOBAL) {
            CSYM_B(symbol,CSYM_CLASS)=SC_EXTERN;CSYM_W(symbol,CSYM_FLAGS)|=CFLAG_TENTATIVE;
        }
#endif
        if(TOKEN_TYPE==TOK_COMMA) {NEXT();continue;}
        if(TOKEN_TYPE!=TOK_SEMICOLON) {
            DIAG_NAME_BUFFER=0;
            REPORT_AND_SKIP(class_number==SC_TYPEDEF?MSG_EXPECTED_202:MSG_DECLARATION_SYNTAX,NAME_TEXT_COPY(CSYM_W(symbol,CSYM_NAME)));
            return 0;
        }
        return 1;
    }
}
#undef NEXT


static void near pascal BCC_STMT_END_NEAR(unsigned int record,unsigned int right,unsigned int left);
void far pascal STBEGIN(unsigned int node);
unsigned int far pascal BCC_STMT_COUNT_NEAR(unsigned int item);
static void near pascal BCC_STMT_FLUSH_NEAR(void);
extern unsigned int CODE_SEGMENT_ID; extern unsigned int DIAG_NAME_BUFFER; extern unsigned int BCC_TREE_SPECIAL; extern unsigned int TOKEN_TYPE; extern unsigned int C_DECL_STORAGE_CLASS; extern unsigned int LOOP_BLOCK_WEIGHT;
extern unsigned char PRAGMA_SAVEREGS_PENDING; extern unsigned char TOKEN_PUSHED_BACK; extern unsigned char OPTION_UNDERSCORES; extern unsigned char RETURN_FORM_SEEN; extern unsigned char PRAGMA_ARGSUSED_PENDING;
extern signed char OPTION_WINDOWS_MODE;
extern char far *FUNCTION_NAME_TEXT;
extern void far pascal POOL_TRIM(unsigned int far *,unsigned int);
extern unsigned int far pascal INIT_FUNCTION_STATE(unsigned int,unsigned int,unsigned int,unsigned char,unsigned char,unsigned int,unsigned int,unsigned int,unsigned int,unsigned int);

extern unsigned int far pascal NEW_SCOPE_ENTER_BLOCK(unsigned int,unsigned int);
extern void far pascal APPEND_BLOCK_CHAIN(unsigned int,unsigned int,unsigned int);
extern unsigned int (far pascal *DECLARE_NAMED_GLOBAL_HOOK)(char near *,unsigned int);
extern int far pascal PARSE_BLOCK_BODY(unsigned int,unsigned int);
extern unsigned int far pascal NEW_SCOPE_EXIT_BLOCK(unsigned int);
extern void far pascal FINISH_FUNCTION_BLOCKS(unsigned int,unsigned int,unsigned int);
#define NEXT() (TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN())
/* BCC_STMT_MEMBER_NEAR: compiles a function definition; binding is the function type,
   kind its storage class, flags its symbol flags. Declares the function in the global
   scope, sets up the per-function state (INIT_FUNCTION_STATE, BCC_TREE_SPECIAL), reads
   old-style parameter declarations and checks them against an earlier prototype,
   declares the parameters, makes main with parameters pull in the start-up helpers
   _setargv (and _setenvp for three), parses the body, reports undefined labels and a
   missing return value, and finishes the function's block chain
   (FINISH_FUNCTION_BLOCKS). #pragma saveregs applies here. */
static int near pascal BCC_STMT_MEMBER_NEAR(unsigned int kind,unsigned int binding,unsigned int flags)
{
#ifdef TC101
    register unsigned int function_symbol;
    register unsigned int type;
    unsigned int parameters,unused;
#define function_type binding
#else
    unsigned int type,parameters,unused;
#define function_symbol _SI
#define function_type _DI
#endif
    int count;
    unsigned int access;
#ifndef TC101
    function_type=binding;
#endif
    if(kind==SC_EXTERN) kind=SC_GLOBAL;
    function_symbol=DECLARE_SYMBOL(C_DECLARATOR_NAME,C_GLOBAL_SCOPE,0,kind,function_type,CODE_SEGMENT_ID,flags|CFLAG_HAS_DEFINITION|CFLAG_NEAR);
    CURRENT_FUNCTION_TYPE=TYPE_W(function_type,TYPE_C_TARGET);
    C_FUNC_DEF_SET_ONLY_FLAG=1;
    FUNCTION_NAME_TEXT=STRING_COPY(C_FUNCTION_NAME_BUFFER,(DIAG_NAME_BUFFER=0,NAME_TEXT_COPY(CSYM_W(function_symbol,CSYM_NAME))));
    access=0;
    if(PRAGMA_SAVEREGS_PENDING) access=0x20;
    PRAGMA_SAVEREGS_PENDING=0;
    POOL_TRIM(&CONTEXT_SEG,100);
    BCC_TREE_SPECIAL=INIT_FUNCTION_STATE(function_symbol,CURRENT_FUNCTION_TYPE,(TYPE_W(function_type,TYPE_C_PARAMS)),TYPE_B(function_type,TYPE_C_CALL_CONV),TYPE_B(function_type,TYPE_C_FUNC_FLAGS)|(unsigned char)access,CODE_SEGMENT_ID,C_DECL_SOURCE_FILE,C_DECL_SOURCE_LINE,C_DECL_START_POSITION_HIGH,C_DECL_START_POSITION);
    if(TYPE_W(function_type,TYPE_C_PARAMS)==0 && C_OLD_STYLE_PARAM_LIST!=0) {
        while(TOKEN_TYPE && TOKEN_TYPE!=TOK_LBRACE) {
            if(TOKEN_STARTS_TYPE(TOKEN_TYPE)) {
                type=BCC_STMT_BUILD();
                if(type==0) continue;
                if(C_DECL_STORAGE_CLASS==0) C_DECL_STORAGE_CLASS=SC_PARAM;
                else if(C_DECL_STORAGE_CLASS!=SC_REGISTER && C_DECL_STORAGE_CLASS!=SC_TYPEDEF) {
                    REPORT_ERROR(MSG_STORAGE_CLASS_NOT_258,(char far *)STORAGE_CLASS_NAMES[C_DECL_STORAGE_CLASS]);
                    C_DECL_STORAGE_CLASS=SC_PARAM;
                }
                if(TOKEN_TYPE!=TOK_SEMICOLON && !BCC_STMT_CHECK_TYPE_NEAR(C_DECL_STORAGE_CLASS,type)) {
                    C_DECL_SCOPE=C_GLOBAL_SCOPE;CURRENT_SCOPE=GLOBAL_SCOPE;return 0;
                }
            } else {
                REPORT_AND_SKIP(MSG_DECLARATION_WAS,(char far *)0);
                if(TOKEN_TYPE==TOK_RBRACE) {TOKEN_PUSHED_BACK=1;break;}
            }
            NEXT();
        }
        STBEGIN(parameters=C_OLD_STYLE_PARAM_LIST);
        unused=TYPE_W(function_type,TYPE_C_PARAMS);
        if((TYPE_B(CSYM_W(function_symbol,CSYM_TYPE),TYPE_C_FUNC_FLAGS)&FUNCF_NO_PROTOTYPE)==0) {
            BCC_STMT_END_NEAR(function_symbol,(TYPE_W(CSYM_W(function_symbol,CSYM_TYPE),TYPE_C_PARAMS)),parameters);
        }
    } else {parameters=TYPE_W(function_type,TYPE_C_PARAMS);}
    APPEND_BLOCK_CHAIN(BCC_TREE_SPECIAL,STMT_SCOPE_BLOCK=NEW_SCOPE_ENTER_BLOCK(C_FUNCTION_SCOPE,0),LOOP_BLOCK_WEIGHT);
    count=BCC_STMT_COUNT_NEAR(parameters);
    if(CSYM_W(function_symbol,CSYM_NAME)==MAIN_SYMBOL &&
#ifndef TC101
       !OPTION_WINDOWS_MODE &&
#endif
       count>0) {
        DECLARE_NAMED_GLOBAL_HOOK(OPTION_UNDERSCORES?STR_SETARGV:STR_SETARGV_2,0);
        if(count>=3) DECLARE_NAMED_GLOBAL_HOOK(OPTION_UNDERSCORES?STR_SETENVP:STR_SETENVP_2,0);
    }
    C_CURRENT_FUNCTION_SYMBOL=function_symbol;
    count=PARSE_BLOCK_BODY(1,1);
    C_CURRENT_FUNCTION_SYMBOL=0;
    C_DECL_SCOPE=C_GLOBAL_SCOPE;CURRENT_SCOPE=GLOBAL_SCOPE;
    BCC_STMT_FLUSH_NEAR();
    if(count) {
        if(TYPE_B(CURRENT_FUNCTION_TYPE,TYPE_C_KIND)!=TK_VOID) REPORT_WARNING(MSG_FUNCTION_SHOULD_RETURN_367);
        else if(RETURN_FORM_SEEN==2) REPORT_WARNING(MSG_BOTH_RETURN_RETURN);
    }
    APPEND_BLOCK_CHAIN(BCC_TREE_SPECIAL,NEW_SCOPE_EXIT_BLOCK(STMT_SCOPE_BLOCK),LOOP_BLOCK_WEIGHT);
    MARK_LOGICAL_LINE();
    FINISH_FUNCTION_BLOCKS(BCC_TREE_SPECIAL,TOKEN_FILE_NODE,TOKEN_LINE);
    FUNCTION_NAME_TEXT=0;
    C_FUNC_DEF_SET_ONLY_FLAG=1;PRAGMA_ARGSUSED_PENDING=0;
    return 1;
}
#undef function_symbol
#undef function_type
#undef NEXT


extern unsigned int DIAG_NAME_BUFFER;
extern unsigned char LANGUAGE_MODE;
extern int far pascal TYPE_RECORDS_COMPATIBLE(unsigned int,unsigned int,unsigned char);
/* BCC_STMT_END_NEAR: checks old-style parameter types left (after the default
   promotions:
   float to double, small integers by INTEGRAL_PROMOTION_KIND) against the
   prototype parameter list right of function record, then the counts:
   with FUNCF_ELLIPSIS (the prototype ends in "...") only leftover prototype parameters
   are an error, otherwise any difference is. */
static void near pascal BCC_STMT_END_NEAR(unsigned int record,unsigned int right,unsigned int left)
{
    unsigned int size,type,expected;
    while(left && right) {
        type=CPARM_W(left,CPARM_TYPE);
        if(TYPE_B(type,TYPE_C_KIND)==TK_FLOAT) size=10;
        else size=INTEGRAL_PROMOTION_KIND[TYPE_B(type,TYPE_C_KIND)];
        if(size) {
            expected=MODE_HOOK(size);
            if(!TYPE_RECORDS_COMPATIBLE(expected,CPARM_W(right,CPARM_TYPE),0)) {
                if(LANGUAGE_MODE==LANG_ANSI || TYPE_B(type,TYPE_C_KIND)==TK_FLOAT) {
                    DIAG_NAME_BUFFER=0;
                    REPORT_ERROR(MSG_TYPE_MISMATCH_80,NAME_TEXT_COPY(CPARM_W(left,CPARM_NAME)));
                }
            }
        } else {
            if(!TYPE_RECORDS_COMPATIBLE(type,CPARM_W(right,CPARM_TYPE),0)) {
                DIAG_NAME_BUFFER=0;
                REPORT_ERROR(MSG_TYPE_MISMATCH_80,NAME_TEXT_COPY(CPARM_W(left,CPARM_NAME)));
            }
        }
        left=CPARM_W(left,CPARM_NEXT);
        right=CPARM_W(right,CPARM_NEXT);
    }
    if(TYPE_B(CSYM_W(record,CSYM_TYPE),TYPE_C_FUNC_FLAGS)&FUNCF_ELLIPSIS) {
        if(right) {
            DIAG_NAME_BUFFER=0;
            REPORT_ERROR(MSG_TYPE_MISMATCH,NAME_TEXT_COPY(CSYM_W(record,CSYM_NAME)));
        }
    } else if(left || right) {
        DIAG_NAME_BUFFER=0;
        REPORT_ERROR(MSG_TYPE_MISMATCH,NAME_TEXT_COPY(CSYM_W(record,CSYM_NAME)));
    }
}


void far pascal BCC_STMT_BIND_FIELD(unsigned int field,unsigned int name,unsigned int flags,unsigned int type);
extern unsigned int C_DECL_SYMBOL_FLAGS; extern unsigned int TOKEN_TYPE;
extern unsigned int far pascal PTR_TYPE_FOR_MODIFIER(unsigned int,unsigned char,unsigned int,unsigned char);
#define NEXT() (TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN())
/* BCC_STMT_CHECK_TYPE_NEAR: parses the declarators of one old-style parameter
   declaration ("int a, *b;") and gives each named parameter its type (functions become
   pointers); a typedef here is declared globally instead.
   Returns 0 after a syntax error. */
static unsigned int near pascal BCC_STMT_CHECK_TYPE_NEAR(unsigned int kind,unsigned int type)
{
    unsigned int declaration,saved;
    unsigned int bound;
    saved=C_DECL_SYMBOL_FLAGS;
    for(;;) {
        C_DECL_SYMBOL_FLAGS=saved;
        declaration=BCC_STMT_DECL_NEW(0);
        if(!declaration) return 0;
        bound=BCC_STMT_BIND_TYPE(declaration,type);
        if(TYPE_B(bound,TYPE_C_KIND)==TK_FUNCTION) bound=PTR_TYPE_FOR_MODIFIER(bound,0,0,0);
        if(kind==SC_TYPEDEF) DECLARE_SYMBOL(C_DECLARATOR_NAME,C_GLOBAL_SCOPE,0,kind,bound,0,0);
        else BCC_STMT_BIND_FIELD(C_OLD_STYLE_PARAM_LIST,C_DECLARATOR_NAME,kind,bound);
        if(TOKEN_TYPE!=TOK_COMMA)
            break;
        NEXT();
    }
    if(TOKEN_TYPE!=TOK_SEMICOLON) {
        REPORT_AND_SKIP(MSG_EXPECTED_202,(char far *)0);
        return 0;
    }
    return 1;
}
#undef NEXT


extern unsigned int SCOPE_POOL_SEG;
extern unsigned int BCC_TREE_SPECIAL;
/* BCC_STMT_FUNCTION_NEAR: begins a function's parameter scope: clears the per-function
   state and makes C_FUNCTION_SCOPE (emptied) the current scope. An old-style parameter
   list inside a block is an error. */
void far pascal BCC_STMT_FUNCTION_NEAR(void)
{
    if(C_DECL_SCOPE!=C_GLOBAL_SCOPE) REPORT_ERROR(MSG_PARAMETER_NAMES_ARE);
    else {
#ifdef TC101       /* 1.01's state is one byte longer */
        RTL_MEMSET(&BCC_TREE_SPECIAL,0,10);
#else
        RTL_MEMSET(&BCC_TREE_SPECIAL,0,9);
#endif
        C_FUNC_START_CLEARED_WORD=0;
        C_DECL_SCOPE=C_FUNCTION_SCOPE;
        CURRENT_SCOPE=C_FUNCTION_SCOPE;
        RTL_MEMSET(MK_FP(SCOPE_POOL_SEG,C_FUNCTION_SCOPE),0,8);
        C_OLD_STYLE_PARAM_LIST=0;
    }
}


/* BCC_STMT_BIND_FIELD: sets the type of parameter name in the old-style list field
   (arrays and functions become pointers; a register parameter is marked 0xFE). A name
   not in the list, or declared twice, is an error. */
void far pascal BCC_STMT_BIND_FIELD(unsigned int field,unsigned int name,unsigned int flags,unsigned int type)
{
        unsigned int param;
        param=field;
    while(param) {
        if(CPARM_W(param,CPARM_NAME)==name) {
            if(CPARM_W(param,CPARM_TYPE)) {
                BCC_STMT_CHECK_NEAR(name);
                return;
            }
            if(type) {
                if(TYPE_B(type,TYPE_C_KIND)==TK_ARRAY)
                    type=PTR_TYPE_FOR_MODIFIER(TYPE_W(type,TYPE_TARGET),0,0,0);
                else {
                    if(TYPE_B(type,TYPE_C_KIND)==TK_FUNCTION)
                        type=PTR_TYPE_FOR_MODIFIER(type,0,0,0);
                }
            }
            CPARM_W(param,CPARM_TYPE)=type;
            if(flags&CFLAG_REGISTER) CPARM_B(param,CPARM_REG_MARK)=0xFE;
            return;
        }
        param=CPARM_W(param,CPARM_NEXT);
    }
    DIAG_NAME_BUFFER=0;
    REPORT_ERROR(MSG_NOT_PARAMETER,NAME_TEXT_COPY(name));
}


/* STBEGIN: gives every old-style parameter that was never declared the type int. */
void far pascal STBEGIN(unsigned int node)
{
    while(node!=0) {
        if(CPARM_W(node,CPARM_TYPE)==0) CPARM_W(node,CPARM_TYPE)=PLAIN_INT_TYPE;
        node=CPARM_W(node,CPARM_NEXT);
    }
}


extern unsigned int far pascal POOL_ALLOC_REUSE(char far *,unsigned int);
/* BCC_STMT_ADD_FIELD: appends a parameter (name, type adjusted as for
   BCC_STMT_BIND_FIELD, mark 0xFE if flags has CFLAG_REGISTER, else 0xFF) to the
   C_PARAM_POOL_SEG list head and returns the list. A repeated name is reported. */
unsigned int far pascal BCC_STMT_ADD_FIELD(unsigned int head,unsigned int name,unsigned int type,unsigned int flags)
{
    unsigned int param,last;
    if(name) {
        param=head;
        while(param) {
            if(CPARM_W(param,CPARM_NAME)==name) {
                BCC_STMT_CHECK_NEAR(name);
                return param;
            }
            param=CPARM_W(param,CPARM_NEXT);
        }
    }
    param=POOL_ALLOC_REUSE((char far *)&C_PARAM_POOL_SEG,8);
    if(head) {
        last=head;
        while(CPARM_W(last,CPARM_NEXT)) {
            last=CPARM_W(last,CPARM_NEXT);
        }
        CPARM_W(last,CPARM_NEXT)=param;
    } else head=param;
    _AL=(flags&CFLAG_REGISTER)?0xFE:0xFF;
    CPARM_B(param,CPARM_REG_MARK)=_AL;
    CPARM_B(param,CPARM_BYTE1)=0xFF;
    CPARM_W(param,CPARM_NEXT)=0;
    CPARM_W(param,CPARM_NAME)=name;
    if(type) {
        if(TYPE_B(type,TYPE_C_KIND)==TK_ARRAY)
            type=PTR_TYPE_FOR_MODIFIER(TYPE_W(type,TYPE_TARGET),0,0,0);
        else {
            if(TYPE_B(type,TYPE_C_KIND)==TK_FUNCTION)
                type=PTR_TYPE_FOR_MODIFIER(type,0,0,0);
        }
    }
    CPARM_W(param,CPARM_TYPE)=type;
    return head;
}


extern unsigned int far pascal NEW_POINTER_TYPE(unsigned int,unsigned char,unsigned int,unsigned int,unsigned int);
/* BCC_STMT_COUNT_NEAR: declares the parameters in a list as symbols of the current
   function with their variable entries, and returns their count. A function returning a
   struct not of size 1, 2 or 4 first gets the hidden parameter STRUCT_RETURN_PARAM, a
   far pointer to the result. A parameter without a name is an error. */
unsigned int far pascal BCC_STMT_COUNT_NEAR(unsigned int parameter)
{
    int count;
    unsigned int record;
    unsigned int type;
    if(TYPE_B(CURRENT_FUNCTION_TYPE,TYPE_C_KIND)==TK_STRUCT) {
        count=TYPE_W(CURRENT_FUNCTION_TYPE,TYPE_C_TARGET);
        if(count!=1 && count!=2 && count!=4) {
            type=NEW_POINTER_TYPE(CURRENT_FUNCTION_TYPE,TK_FAR_PTR,0,0,0);
            STRUCT_RETURN_PARAM=DECLARE_SYMBOL(0,C_DECL_SCOPE,0,SC_PARAM,type,0,CFLAG_ASSIGNED);
            CSYM_W(STRUCT_RETURN_PARAM,CSYM_VAR_ENTRY)=FIND_OR_ADD_VARIABLE(STRUCT_RETURN_PARAM,15,0);
        }
    }
    count=1;
    while(parameter) {
        if(!CPARM_W(parameter,CPARM_NAME)) REPORT_ERROR(MSG_PARAMETER_D_MISSING,(long)count);
        record=DECLARE_SYMBOL(CPARM_W(parameter,CPARM_NAME),C_DECL_SCOPE,0,SC_PARAM,CPARM_W(parameter,CPARM_TYPE),0,CPARM_B(parameter,CPARM_REG_MARK)==0xFE ? CFLAG_ASSIGNED|CFLAG_REGISTER : CFLAG_ASSIGNED);
        CSYM_W(record,CSYM_VAR_ENTRY)=FIND_OR_ADD_VARIABLE(record,TYPE_B(CSYM_W(record,CSYM_TYPE),TYPE_C_KIND),CSYM_B(record,CSYM_FLAGS));
        parameter=CPARM_W(parameter,CPARM_NEXT);
        count++;
    }
    return count-1;
}


/* BCC_STMT_CHECK_NEAR: reports "multiple declaration" of name. */
static void near pascal BCC_STMT_CHECK_NEAR(unsigned int name)
{
    DIAG_NAME_BUFFER=0;
    REPORT_ERROR(MSG_MULTIPLE_DECLARATION,NAME_TEXT_COPY(name));
}


#pragma option -G- -k-   /* STFLUSH was compiled without -G and with -k- */
extern unsigned int SCOPE_POOL_SEG; extern unsigned int DIAG_NAME_BUFFER;
/* BCC_STMT_FLUSH_NEAR: at the end of a function: reports every label used by goto but
   never defined (labels are name-space 1 in C_FUNCTION_SCOPE; CFLAG_ASSIGNED means
   defined). */
static void near pascal BCC_STMT_FLUSH_NEAR(void)
{
    unsigned int record;
    record=SCOPE_W(C_FUNCTION_SCOPE,SCOPE_C_SYMBOLS);
    while(record) {
        if(CSYM_B(record,CSYM_NAMESPACE)==1 && !(CSYM_W(record,CSYM_FLAGS)&CFLAG_ASSIGNED)) {
            DIAG_NAME_BUFFER=0;
            REPORT_ERROR(MSG_UNDEFINED_LABEL,NAME_TEXT_COPY(CSYM_W(record,CSYM_NAME)));
        }
        record=CSYM_W(record,CSYM_NEXT);
    }
}

#pragma option -G -k

static unsigned int near pascal BCC_STMT_BITFIELD_NEAR(unsigned int member);
static void near pascal BCC_STMT_OUTPUT_NEAR(unsigned char value);

extern void far pascal APPEND_POOL_BYTE(unsigned char);
extern unsigned int far pascal NEW_ARRAY_TYPE(unsigned long,unsigned int,unsigned int);
extern void far pascal RESERVE_ARRAY_REMAINDER(unsigned int,unsigned int);
extern void far pascal ADVANCE_IF_SEGMENT_FULL(void);
extern unsigned int far pascal PARSE_EXPRESSION(unsigned int,unsigned int);
extern unsigned int far pascal STASSIGN(unsigned int,unsigned int);
extern void far pascal MARK_SYMBOLS_REFERENCED(unsigned int);
extern unsigned int far pascal FOLD_EXPRESSION(unsigned int);
extern void far pascal EMIT_INITIALIZER_VALUE_FAR(unsigned int,unsigned int);
extern void (far pascal *BYTE_HOOK)(unsigned char);
#define NEXT() (TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN())
#define FAIL(n) {REPORT_AND_SKIP(n,(char far *)0);return 0;}
/* STINIT: parses a static initializer for an object of type and writes it as data
   bytes. fixed is nonzero at the top level (an unsized array may get its size from the
   initializer; the new array type is returned); mode is the output: 1 the current
   segment through BYTE_HOOK, 2 the data byte pool (merged strings). Arrays: from string
   literals (char arrays) or from elements, braces optional for inner levels; the rest
   of a sized array is reserved. Structs and unions: members in order, bitfields
   collected in BITFIELD_INIT_BITS and written byte by byte, alignment padding when
   packing; a union takes its first member. Scalars: an expression folded and written by
   EMIT_INITIALIZER_VALUE_FAR. Returns the type, or 0 after an error (already reported
   and skipped). */
unsigned int far pascal STINIT(unsigned int type,unsigned int fixed,unsigned int mode)
{
    register unsigned int index,member;
    unsigned int node;
    int alignment;
    unsigned int braces,limit,initialized;
    if(TOKEN_TYPE==TOK_LBRACE) {braces=1;initialized=0;NEXT();}
    else braces=0;
    TYPE_POOL_LENGTH_MARK=TYPE_POOL_LENGTH;
    switch(TYPE_B(type,TYPE_C_KIND)) {
    case TK_ARRAY:
        if(TYPE_L(type,TYPE_C_SIZE)==0L) limit=0xFFFF;
        else {limit=TYPE_W(type,TYPE_C_SIZE);}
        if(TYPE_B(TYPE_W(type,TYPE_TARGET),TYPE_C_KIND)<=TK_UCHAR && TOKEN_TYPE==TOK_STRING) {
            index=0;
            do {BCC_LEX_RESTORE(mode);index+=(unsigned int)TOKEN_CONST_VALUE;} while(NEXT()==TOK_STRING);
            initialized=1;
            if(TYPE_L(type,TYPE_C_SIZE)==0L) {
                if(mode==1) BYTE_HOOK(0);else APPEND_POOL_BYTE(0);
                ++index;
            } else if(mode==2) {
                while((long)index<(*((long far *)MK_FP(TYPE_POOL,type+TYPE_C_TARGET)))) {++index;APPEND_POOL_BYTE(0);}
            }
            if(index>limit) {REPORT_ERROR(MSG_TOO_MANY_INITIALIZERS);limit=0xFFFF;}
            if(braces) {
                if(TOKEN_TYPE!=TOK_RBRACE) FAIL(MSG_EXPECTED_230);
                NEXT();
            }
            goto array_done;
        }
        if(braces==0) {
            if(fixed) FAIL(MSG_EXPECTED_216);
            initialized=1;index=0;
            while(index<limit) {
                if(!STINIT((TYPE_W(type,TYPE_TARGET)),0,mode)) return 0;
                if(TOKEN_TYPE!=TOK_COMMA && TOKEN_TYPE!=TOK_SEMICOLON && TOKEN_TYPE!=TOK_RBRACE) FAIL(MSG_EXPECTED_202);
                ++index;
                if(TYPE_B(type,TYPE_C_BYTE9)) ADVANCE_IF_SEGMENT_FULL();
                if(TOKEN_TYPE==TOK_COMMA && index<limit) NEXT();
                if(TOKEN_TYPE==TOK_RBRACE || TOKEN_TYPE==TOK_SEMICOLON) break;
            }
            goto array_done;
        }
        index=0;
        while(TOKEN_TYPE!=TOK_RBRACE) {
            if(index>=limit) {REPORT_ERROR(MSG_TOO_MANY_INITIALIZERS);limit=0xFFFF;}
            initialized=1;
            if(!STINIT((TYPE_W(type,TYPE_TARGET)),0,mode)) return 0;
            if(TOKEN_TYPE!=TOK_COMMA && TOKEN_TYPE!=TOK_RBRACE) FAIL(MSG_EXPECTED_202);
            if(TYPE_B(type,TYPE_C_BYTE9)) ADVANCE_IF_SEGMENT_FULL();
            if(TOKEN_TYPE==TOK_COMMA) NEXT();
            ++index;
        }
        NEXT();
array_done:
        if(initialized==0) REPORT_ERROR(MSG_EXPRESSION_EXPECTED);
        if(TYPE_L(type,TYPE_C_SIZE)==0L) {
            if(fixed==0) REPORT_ERROR(MSG_SIZE_TYPE_UNKNOWN_ZERO);
            else type=NEW_ARRAY_TYPE((unsigned long)index,(TYPE_W(type,TYPE_TARGET)),0);
            TYPE_POOL_LENGTH_MARK=TYPE_POOL_LENGTH;
        } else if(TYPE_L(type,TYPE_C_SIZE)>(long)index) {
            if(TYPE_B(type,TYPE_C_BYTE9)) RESERVE_ARRAY_REMAINDER(type,index);
            else {
                RESERVE_BYTES_HOOK((unsigned int)(((*((long far *)MK_FP(TYPE_POOL,type+TYPE_C_TARGET)))-(long)index)*(unsigned long)SIZE_OF_TYPE_CHECKED_HOOK(TYPE_W(type,TYPE_TARGET))));
            }
        }
        break;
    case TK_STRUCT:
        member=TYPE_W(type,TYPE_C_MEMBERS);
        BITFIELD_INIT_BITS=0;BITFIELD_INIT_PENDING=0;
        if(TYPE_B(type,TYPE_C_BYTE9)==2) {
            if(MEMBER_B(member,MEMB_C_BIT_WIDTH)) {if(!BCC_STMT_BITFIELD_NEAR(member)) return 0;}
            else if(!STINIT((MEMBER_W(member,MEMB_C_TYPE)),0,mode)) return 0;
            initialized=1;
            if(TOKEN_TYPE!=TOK_COMMA && TOKEN_TYPE!=TOK_SEMICOLON && TOKEN_TYPE!=TOK_RBRACE) FAIL(MSG_EXPECTED_202);
            index=SIZE_OF_TYPE_CHECKED_HOOK(MEMBER_W(member,MEMB_C_TYPE));
            if(braces) {
                if(TOKEN_TYPE!=TOK_RBRACE) FAIL(MSG_EXPECTED_230);
                NEXT();
            }
            goto struct_done;
        }
        if(braces==0) {
            if(fixed) FAIL(MSG_EXPECTED_216);
            initialized=1;index=0;
            while(member) {
                if(BITFIELD_INIT_PENDING) {
                    while((MEMBER_W(member,MEMB_FLAGS))!=BITFIELD_INIT_OFFSET) {
                        BCC_STMT_OUTPUT_NEAR((unsigned char)BITFIELD_INIT_BITS);BITFIELD_INIT_BITS>>=8;++BITFIELD_INIT_OFFSET;++index;
                    }
                    if(BITFIELD_INIT_BITS==0) BITFIELD_INIT_PENDING=0;
                }
                alignment=TYPE_ALIGNMENT_HOOK(MEMBER_W(member,MEMB_C_TYPE));
                if(BCC_PACK_FLAG && alignment>1 && index%alignment) {ALIGN_OUTPUT_HOOK(alignment);index+=alignment-index%alignment;}
                if(MEMBER_B(member,MEMB_C_BIT_WIDTH)) {if(!BCC_STMT_BITFIELD_NEAR(member)) return 0;}
                else if(!STINIT((MEMBER_W(member,MEMB_C_TYPE)),0,mode)) return 0;
                if(TOKEN_TYPE!=TOK_COMMA && TOKEN_TYPE!=TOK_SEMICOLON && TOKEN_TYPE!=TOK_RBRACE) FAIL(MSG_EXPECTED_202);
                if(BITFIELD_INIT_PENDING==0) {index+=SIZE_OF_TYPE_CHECKED_HOOK(MEMBER_W(member,MEMB_C_TYPE));}
                if(TOKEN_TYPE==TOK_COMMA && (MEMBER_W(member,MEMB_NEXT))) NEXT();
                if(TOKEN_TYPE==TOK_SEMICOLON || TOKEN_TYPE==TOK_RBRACE) break;
                member=MEMBER_W(member,MEMB_NEXT);
            }
            goto struct_done;
        }
        index=0;
        while(TOKEN_TYPE!=TOK_RBRACE && member) {
            initialized=1;
            if(BITFIELD_INIT_PENDING) {
                while((MEMBER_W(member,MEMB_FLAGS))>BITFIELD_INIT_OFFSET) {
                    BCC_STMT_OUTPUT_NEAR((unsigned char)BITFIELD_INIT_BITS);BITFIELD_INIT_BITS>>=8;++BITFIELD_INIT_OFFSET;++index;
                }
                if(BITFIELD_INIT_BITS==0) BITFIELD_INIT_PENDING=0;
            }
            alignment=TYPE_ALIGNMENT_HOOK(MEMBER_W(member,MEMB_C_TYPE));
            if(BCC_PACK_FLAG && alignment>1 && index%alignment) {ALIGN_OUTPUT_HOOK(alignment);index+=alignment-index%alignment;}
            if(MEMBER_B(member,MEMB_C_BIT_WIDTH)) {if(!BCC_STMT_BITFIELD_NEAR(member)) return 0;}
            else if(!STINIT((MEMBER_W(member,MEMB_C_TYPE)),0,mode)) return 0;
            if(TOKEN_TYPE!=TOK_COMMA && TOKEN_TYPE!=TOK_RBRACE) FAIL(MSG_EXPECTED_202);
            if(TOKEN_TYPE==TOK_COMMA) NEXT();
            if(BITFIELD_INIT_PENDING==0) {index+=SIZE_OF_TYPE_CHECKED_HOOK(MEMBER_W(member,MEMB_C_TYPE));}
            member=MEMBER_W(member,MEMB_NEXT);
        }
        if(TOKEN_TYPE!=TOK_RBRACE) FAIL(MSG_TOO_MANY_INITIALIZERS);
        NEXT();
struct_done:
        if(initialized==0) REPORT_ERROR(MSG_EXPRESSION_EXPECTED);
        if(BITFIELD_INIT_PENDING) {
            while(BITFIELD_INIT_BITS) {BCC_STMT_OUTPUT_NEAR((unsigned char)BITFIELD_INIT_BITS);BITFIELD_INIT_BITS>>=8;++index;}
            BITFIELD_INIT_PENDING=0;
        }
        if(TYPE_W(type,TYPE_C_SIZE)>index) RESERVE_BYTES_HOOK(TYPE_W(type,TYPE_C_SIZE)-index);
        break;
    case TK_VOID:case TK_FUNCTION:
        REPORT_ERROR(MSG_ILLEGAL_INITIALIZATION);break;
    default:
        node=PARSE_EXPRESSION(0,2);if(node==0) return 0;
        node=STASSIGN(node,type);MARK_SYMBOLS_REFERENCED(node);node=FOLD_EXPRESSION(node);
        EMIT_INITIALIZER_VALUE_FAR(node,mode&2);
        TYPE_POOL_WORD6=0;TYPE_POOL_LENGTH=TYPE_POOL_LENGTH_MARK;
        if(braces) {
            if(TOKEN_TYPE!=TOK_RBRACE) FAIL(MSG_EXPECTED_230);
            NEXT();
        }
    }
    return type;
}
#undef NEXT
#undef FAIL


extern unsigned int TOKEN_TYPE; extern unsigned int EXPR_POOL_SEG;

#define NEXT() (TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN())
/* BCC_STMT_BITFIELD_NEAR: parses the constant value of bitfield member and adds it,
   masked to its width and shifted to its bit position, into BITFIELD_INIT_BITS (the
   bitfield's byte offset goes to BITFIELD_INIT_OFFSET). */
static unsigned int near pascal BCC_STMT_BITFIELD_NEAR(unsigned int member)
{
    unsigned int node;
    unsigned int braces,bits;
        if(TOKEN_TYPE==TOK_LBRACE) {braces=1;NEXT();}
    else braces=0;
    node=PARSE_EXPRESSION(0,2);
    if(node==0) return 0;
    node=FOLD_EXPRESSION(STASSIGN(node,(MEMBER_W(member,MEMB_C_TYPE))));
    if(BITFIELD_INIT_PENDING==0) BITFIELD_INIT_BITS=0;
    BITFIELD_INIT_PENDING=1;
    if(EXPR_W(node,EXPR_OP)!=EOP_CONST) REPORT_ERROR(MSG_ILLEGAL_INITIALIZATION);
    bits=((1<<MEMBER_B(member,MEMB_C_BIT_WIDTH))-1)&(EXPR_W(node,EXPR_LEFT));
    BITFIELD_INIT_BITS+=bits<<MEMBER_B(member,MEMB_VALUE);
    BITFIELD_INIT_OFFSET=MEMBER_W(member,MEMB_FLAGS);
    if(braces) {
        if(TOKEN_TYPE!=TOK_RBRACE) {REPORT_AND_SKIP(MSG_EXPECTED_230,(char far *)0);return 0;}
        NEXT();
    }
    return 1;
}
#undef NEXT


/* BCC_STMT_OUTPUT_NEAR: writes one byte of initialised data to the data segment. */
static void near pascal BCC_STMT_OUTPUT_NEAR(unsigned char value)
{
    STREAM_HOOK(DATA_SEGMENT_ID);
    BYTE_HOOK(value);
}


static unsigned int near pascal BCC_STMT_CONVERT_NEAR(unsigned int left,unsigned int right);
extern unsigned int TOKEN_TYPE; extern unsigned int LOOP_BLOCK_WEIGHT; extern unsigned int BCC_TREE_SPECIAL;
extern unsigned int far pascal NEW_EXPRESSION_BLOCK(unsigned int,unsigned int,unsigned int,unsigned int,unsigned int);
extern unsigned int (far pascal *NEW_SYMBOL_NODE_HOOK)(unsigned int,unsigned int,unsigned int,unsigned int,unsigned int);
extern unsigned int (far pascal *NEW_EXPR_NODE_HOOK)(unsigned int,unsigned int,unsigned int,unsigned int);
extern unsigned int (far pascal *NEW_CONST_NODE_HOOK)(unsigned int,unsigned long);
#define NEXT() (TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN())
/* BCC_STMT_FINISH_NEAR: initialises the local (auto or register) variable record. An
   array or struct with a brace or string initializer is built as an unnamed static copy
   in the data segment and copied in at run time ("record = copy", with a size for
   arrays); anything else becomes the assignment "record = value". Either way an
   expression block is appended to the function. */
static void near pascal BCC_STMT_FINISH_NEAR(unsigned int record)
{
    unsigned int type_node,source;
    unsigned int node,result,oldlow,oldhigh,temporary;
    TYPE_POOL_LENGTH_MARK=TYPE_POOL_LENGTH;
    type_node=CSYM_W(record,CSYM_TYPE);
    oldlow=TOKEN_FILE_NODE;oldhigh=TOKEN_LINE;
    if(TOKEN_TYPE!=TOK_LBRACE && TOKEN_TYPE!=TOK_STRING) goto ordinary;
    if(TYPE_B(type_node,TYPE_C_KIND)!=TK_ARRAY && TYPE_B(type_node,TYPE_C_KIND)!=TK_STRUCT) goto ordinary;
    {
        STREAM_HOOK(DATA_SEGMENT_ID);
        if(BCC_PACK_FLAG) ALIGN_OUTPUT_HOOK(TYPE_ALIGNMENT_HOOK(type_node));
        temporary=DECLARE_SYMBOL(0,C_FUNCTION_SCOPE,0,SC_BLOCK_STATIC,type_node,0,0);
        DEFINE_SYMBOL_HERE_HOOK(temporary);
        type_node=STINIT(type_node,1,1);
        if(type_node) {CSYM_W(record,CSYM_TYPE)=type_node;}
        else {type_node=CSYM_W(record,CSYM_TYPE);}
        CSYM_W(record,CSYM_FLAGS)|=CFLAG_VISIBLE|CFLAG_ASSIGNED|CFLAG_HAS_DEFINITION;
        source=NEW_SYMBOL_NODE_HOOK(EOP_SYMBOL,type_node,temporary,0,0);
        node=NEW_SYMBOL_NODE_HOOK(EOP_LOCAL,type_node,record,0,0);
        source=NEW_EXPR_NODE_HOOK(EOP_ASSIGN,type_node,node,source);
        if(TYPE_B(type_node,TYPE_C_KIND)==TK_ARRAY) {
            node=NEW_CONST_NODE_HOOK(PLAIN_INT_TYPE,(unsigned long)SIZE_OF_TYPE_CHECKED_HOOK(type_node));
            source=NEW_EXPR_NODE_HOOK(EOP_C_INIT,type_node,source,node);
        }
        result=NEW_EXPRESSION_BLOCK(source,0,0,0,0);
    } 
    goto emitted;
ordinary:
    {
        if(TOKEN_TYPE==TOK_LBRACE) {
            NEXT();
            source=PARSE_EXPRESSION(0,2);
            if(TOKEN_TYPE!=TOK_RBRACE) REPORT_AND_SKIP(MSG_EXPECTED_230,(char far *)0);
            else NEXT();
        } else source=PARSE_EXPRESSION(0,2);
        if(TYPE_B(type_node,TYPE_C_KIND)==TK_ENUM) {
            if(TYPE_W(type_node,TYPE_C_SIZE)==1) type_node=MODE_HOOK(TK_CHAR);
            else type_node=PLAIN_INT_TYPE;
        }
        node=NEW_SYMBOL_NODE_HOOK(EOP_LOCAL,type_node,record,0,(CSYM_W(record,CSYM_FLAGS)));
        source=FOLD_EXPRESSION(source);
        source=BCC_STMT_CONVERT_NEAR(node,source);
        MARK_SYMBOLS_REFERENCED(source);
        result=NEW_EXPRESSION_BLOCK(source,oldlow,oldhigh,TOKEN_FILE_NODE,TOKEN_LINE);
    }
emitted:
    APPEND_BLOCK_CHAIN(BCC_TREE_SPECIAL,result,LOOP_BLOCK_WEIGHT);
    TYPE_POOL_WORD6=0;
    TYPE_POOL_LENGTH=TYPE_POOL_LENGTH_MARK;
}
#undef NEXT


extern unsigned int EXPR_POOL_SEG;
extern unsigned int far pascal STCVT8(void);
/* BCC_STMT_CONVERT_NEAR: builds the assignment node "left = right" for an
   initialisation, converting right to left's type (STASSIGN); struct values must have
   compatible types. Error nodes (kind TK_UNDEFINED) pass through. */
static unsigned int near pascal BCC_STMT_CONVERT_NEAR(unsigned int left,unsigned int right)
{
    unsigned int result;
    if(EXPR_W(left,EXPR_KIND)==TK_UNDEFINED)
        return left;
    else if(right && EXPR_W(right,EXPR_KIND)==TK_UNDEFINED) return right;
    if(EXPR_W(left,EXPR_KIND)==TK_STRUCT || EXPR_W(right,EXPR_KIND)==TK_STRUCT) {
        if(!TYPE_RECORDS_COMPATIBLE(EXPR_W(left,EXPR_TYPE),EXPR_W(right,EXPR_TYPE),2)) {
            REPORT_ERROR(MSG_ILLEGAL_STRUCTURE);
            return STCVT8();
        }
        result=NEW_EXPR_NODE_HOOK(EOP_ASSIGN,EXPR_W(left,EXPR_TYPE),left,right);
        return result;
    }
    right=STASSIGN(right,EXPR_W(left,EXPR_TYPE));
    return NEW_EXPR_NODE_HOOK(EOP_ASSIGN,EXPR_W(left,EXPR_TYPE),left,right);
}
