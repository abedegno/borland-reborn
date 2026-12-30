/* target: ovr134_C125UNIT */
/* Role: parser (C mode): declarators: parameter and abstract declarators, declarator trees,
   parameter lists, binding a declarator to its type, building function types. Entry points:
   BCC_STMT_DECL_NEW, PARSE_PARAM_DECLARATOR, PARSE_ABSTRACT_DECLARATOR, BCC_STMT_BEGIN,
   PARSE_PARAMETER_LIST, BCC_STMT_BIND_TYPE, IS_BARE_DECLARATOR, BUILD_FUNCTION_TYPE. Map of
   all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y -y -k- */
/* Overview: declarators in the C front end (COMPILE_C_SOURCE). A declarator is parsed
   in two steps. PARSE_DECLARATOR_TREE reads it into a small tree of temporary DCLR
   nodes in DECLARATOR_NODE_POOL_SEG (kind 0 the name, else TK_NEAR_PTR, TK_ARRAY or
   TK_FUNCTION), the outermost operator at the root, recording the modifiers found next
   to each part (near, far, huge, _cs ... _seg, cdecl, pascal, interrupt, _loadds,
   _saveregs, _export, from BCC_STMT_BEGIN). BCC_STMT_BIND_TYPE then walks the tree from
   the root, applying each operator to the base type from the declaration specifiers
   ("int *a[3]": array of 3, of pointer, to int) and frees the nodes. The three entry
   points differ in the name rule: BCC_STMT_DECL_NEW needs a name (level 1),
   PARSE_PARAM_DECLARATOR allows none (level 0), PARSE_ABSTRACT_DECLARATOR forbids one
   (level -1, type names in casts and sizeof). The declared name is left in
   DECLARATOR_NAME with its line and file.
   Tokens come from the lexer through NEXT() as in STMTC.C.  The C storage
   classes used here: 6 parameter, 13 register (C_DECL_STORAGE_CLASS, set
   by the specifier parser in CDECL.C). */
#include <dos.h>
#include "VERSION.H"
#include "BUILD.H"
#include "DATA.H"
#include "SYMCLASS.H"
#include "TOKEN.H"
#include "KIND.H"
#include "MSG.H"
#include "POOL.H"
#include "IDE.H"


static unsigned int near pascal PARSE_DECLARATOR_TREE(unsigned int input,int level);
/* BCC_STMT_DECL_NEW: parses a declarator that must have a name and returns its DCLR
   tree (0 after an error). input is passed on as permission for an old-style identifier
   list "f(a, b)" (nonzero at file level, probably). Copies the name and its position to
   C_DECLARATOR_NAME and C_DECL_SOURCE_*. */
unsigned int far pascal BCC_STMT_DECL_NEW(unsigned int input)
{
    register unsigned int result=PARSE_DECLARATOR_TREE(input,1);
    if(!result) return 0;
    C_DECLARATOR_NAME=DECLARATOR_NAME;
    C_DECL_SOURCE_LINE=DECLARATOR_NAME_LINE;
    C_DECL_SOURCE_FILE=DECLARATOR_NAME_FILE;
    return result;
}


static unsigned int near pascal PARSE_DECLARATOR_TREE(unsigned int input,int level);
/* PARSE_PARAM_DECLARATOR: parses a parameter's declarator (name optional, left in PARAM_NAME). */
unsigned int far pascal PARSE_PARAM_DECLARATOR(void)
{
    register unsigned int result=PARSE_DECLARATOR_TREE(0,0);
    if(result==0) return 0;
    PARAM_NAME=DECLARATOR_NAME;
    return result;
}


static unsigned int near pascal PARSE_DECLARATOR_TREE(unsigned int input,int level);
/* PARSE_ABSTRACT_DECLARATOR: parses an abstract declarator (no name), for type names. */
unsigned int far pascal PARSE_ABSTRACT_DECLARATOR(void)
{
    return PARSE_DECLARATOR_TREE(0,-1);
}


struct Modifiers { signed char convention,distance,flags; };
extern unsigned int TOKEN_TYPE;
extern unsigned char  TOKEN_PUSHED_BACK;
extern void far cdecl REPORT_ERROR(unsigned int,...);
extern unsigned int far pascal LEX_NEXT_TOKEN(void);
#define NEXT() (TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN())
/* BCC_STMT_BEGIN: reads any run of modifier keywords, adding them to modifiers, which
   is returned. convention is the calling convention (CC_; the token 0x49, which has no
   name in the keyword table, gives 3), distance the distance or segment (DIST_), flags
   a mask of MOD_ bits. Repeats and contradictions are "conflicting type modifiers"
   errors. */
struct Modifiers far pascal BCC_STMT_BEGIN(struct Modifiers modifiers)
{
    int distance,convention,mask;
    for(;;) {
        mask=convention=distance=0;
        switch(TOKEN_TYPE) {
        case TOK_CDECL:convention=CC_CDECL;break;
        case TOK_PASCAL:convention=CC_PASCAL;break;
        case TOK_INTERRUPT:convention=CC_INTERRUPT;break;
        case 0x49:convention=3;break;
        case TOK_LOADDS:mask=MOD_LOADDS;break;
        case TOK_EXPORT:mask=MOD_EXPORT;break;
        case TOK_SAVEREGS:mask=MOD_SAVEREGS;break;
        case TOK_CS:distance=DIST_CS;break;
        case TOK_DS:distance=DIST_DS;break;
        case TOK_ES:distance=DIST_ES;break;
        case TOK_SS:distance=DIST_SS;break;
        case TOK_SEG:distance=DIST_SEG;break;
        case TOK_NEAR:distance=DIST_NEAR;break;
        case TOK_FAR:distance=DIST_FAR;break;
        case TOK_HUGE:distance=DIST_HUGE;break;
        default:
            if(modifiers.convention!=0 && modifiers.distance<=DIST_SS && modifiers.distance>=DIST_CS) {
                modifiers.distance=0;REPORT_ERROR(MSG_CONFLICTING_TYPE);
            }
            return modifiers;
        }
        if(mask&modifiers.flags) REPORT_ERROR(MSG_CONFLICTING_TYPE);
        modifiers.flags|=mask;
        if(convention!=0) {
            if(modifiers.convention!=0) REPORT_ERROR(MSG_CONFLICTING_TYPE);
            modifiers.convention=convention;
        }
        if(distance!=0) {
            if(modifiers.distance!=0) REPORT_ERROR(MSG_CONFLICTING_TYPE);
            modifiers.distance=distance;
        }
        if(modifiers.distance==DIST_NEAR && modifiers.convention==CC_INTERRUPT) {
            REPORT_ERROR(MSG_CONFLICTING_TYPE);modifiers.distance=0;
        }
        NEXT();
        MARK_LOGICAL_LINE();
    }
}
#undef NEXT


extern long  TOKEN_CONST_VALUE;
extern unsigned char PARAM_LIST_KIND;
extern struct Modifiers  C_DECL_MODIFIERS;
extern void far cdecl REPORT_FATAL(unsigned int);
extern void far cdecl REPORT_AND_SKIP(unsigned int,...);
extern unsigned int far pascal FLUSH_PENDING_POOL(void);
extern unsigned int far pascal PARSE_CONSTANT_EXPR(unsigned int);
extern struct Modifiers far pascal BCC_STMT_BEGIN(struct Modifiers);
extern unsigned int far pascal PARSE_PARAMETER_LIST(unsigned int);
static unsigned int near pascal PARSE_CV_QUALIFIERS(void);
static unsigned int near pascal NEW_DECLARATOR_NODE(unsigned int,long,unsigned int,unsigned int,unsigned char,struct Modifiers);
#define NEXT() (TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN())
/* PARSE_DECLARATOR_TREE: parses one declarator into a DCLR tree, recursively for '*'
   and parentheses, then any number of () and [] suffixes; level is the name rule (see
   the file overview). A pointer may be followed by const or volatile and by a string
   literal naming its base (kept in POOL_HASH by FLUSH_PENDING_POOL). Array sizes must
   be positive constants. The test of _SP stops runaway recursion with a fatal "out of
   memory". */
static unsigned int near pascal PARSE_DECLARATOR_TREE(unsigned int input,int level)
{
    int flags,array;
    struct Modifiers local;
    unsigned int base;
    unsigned int node;
#if !defined(IDE) && !defined(TC101)
    if(_SP<STACK_FLOOR) REPORT_FATAL(MSG_OUT_MEMORY);
#endif
    local=BCC_STMT_BEGIN(C_DECL_MODIFIERS);
    C_DECL_MODIFIERS.distance=0;C_DECL_MODIFIERS.convention=0;C_DECL_MODIFIERS.flags=0;
    if(TOKEN_TYPE==TOK_STAR) {
        NEXT();
        flags=PARSE_CV_QUALIFIERS();
        if(TOKEN_TYPE==TOK_STRING) {
            base=FLUSH_PENDING_POOL();
            NEXT();
        } else base=0;
        node=PARSE_DECLARATOR_TREE(input,level);
        if(!node) return 0;
        return NEW_DECLARATOR_NODE(TK_NEAR_PTR,0L,node,base,flags,local);
    }
    DECLARATOR_NAME=0;
    if(TOKEN_TYPE==TOK_LPAREN) {
        NEXT();
        if(TOKEN_TYPE!=TOK_RPAREN) {
            node=PARSE_DECLARATOR_TREE(input,level);
            if(!node) return 0;
        } else if(level<=0) {
            node=NEW_DECLARATOR_NODE(TK_FUNCTION,0L,0,0,0,local);
            local.convention=0;local.distance=0;
        } else {
            REPORT_AND_SKIP(MSG_NEED_IDENTIFIER,0L);
            return 0;
        }
        NEXT();
    } else {
        if(TOKEN_TYPE==TOK_IDENT && level>=0) {
            DECLARATOR_NAME=(unsigned int)TOKEN_CONST_VALUE;
            DECLARATOR_NAME_LINE=TOKEN_LINE;
            DECLARATOR_NAME_FILE=TOKEN_FILE_NODE;
            NEXT();
            node=NEW_DECLARATOR_NODE(0,0L,0,0,0,local);
        } else {
            if(level>0) {
                REPORT_AND_SKIP(MSG_NEED_IDENTIFIER,0L);
                return 0;
            } else
                node=NEW_DECLARATOR_NODE(0,0L,0,0,0,local);
        }
    }
    MARK_LOGICAL_LINE();
    if(TOKEN_TYPE!=TOK_LPAREN && TOKEN_TYPE!=TOK_LBRACKET && local.distance!=0 && local.distance!=DIST_NEAR && local.distance!=DIST_HUGE && local.distance!=DIST_FAR)
        REPORT_ERROR(MSG_CONFLICTING_TYPE);
    array=0;
    while(TOKEN_TYPE==TOK_LPAREN || TOKEN_TYPE==TOK_LBRACKET) {
        if(TOKEN_TYPE!=TOK_LBRACKET) {
            unsigned int size,scope,line,params;
            NEXT();
            size=DECLARATOR_NAME;scope=DECLARATOR_NAME_LINE;line=DECLARATOR_NAME_FILE;
            params=PARSE_PARAMETER_LIST(input);
            DECLARATOR_NAME=size;DECLARATOR_NAME_LINE=scope;DECLARATOR_NAME_FILE=line;
            if(PARAM_LIST_KIND==0) return 0;
            flags=0;
            if(PARAM_LIST_KIND==2) {
                input=0;params=0;flags=FUNCF_NO_PROTOTYPE;
            } else if(PARAM_LIST_KIND==3) {
                if(local.convention!=CC_CDECL && local.convention!=0) REPORT_ERROR(MSG_CONFLICTING_TYPE);
                flags=FUNCF_ELLIPSIS;
            }
            node=NEW_DECLARATOR_NODE(TK_FUNCTION,0L,node,params,flags,local);
        } else {
            unsigned int size;
            if(local.distance==DIST_HUGE) {
                local.distance=DIST_FAR;array=1;
            } else if(local.distance!=0 && local.distance!=DIST_NEAR && local.distance!=DIST_FAR) REPORT_ERROR(MSG_CONFLICTING_TYPE);
            NEXT();
            if(TOKEN_TYPE!=TOK_RBRACKET) {
                size=DECLARATOR_NAME;
                if(!PARSE_CONSTANT_EXPR(1)) return 0;
                DECLARATOR_NAME=size;
                if(TOKEN_CONST_VALUE<=0) {
                    REPORT_ERROR(MSG_ARRAY_MUST_HAVE_LEAST);
                    TOKEN_CONST_VALUE=1;
                }
                node=NEW_DECLARATOR_NODE(TK_ARRAY,TOKEN_CONST_VALUE,node,0,array,local);
                TOKEN_PUSHED_BACK=1;
            } else node=NEW_DECLARATOR_NODE(TK_ARRAY,0L,node,0,array,local);
        }
        NEXT();
        MARK_LOGICAL_LINE();
    }
    return node;
}
#undef NEXT


extern unsigned int C_DECL_SYMBOL_FLAGS; extern unsigned int C_DECL_STORAGE_CLASS;
extern unsigned char  LANGUAGE_MODE;
extern unsigned int SCOPE_POOL_SEG;
extern unsigned int far pascal CREATE_SCOPE(unsigned int);
extern int far pascal TOKEN_STARTS_TYPE(unsigned int);
extern unsigned int far pascal BCC_STMT_BUILD(void);
extern void far pascal BCC_STMT_FUNCTION_NEAR(void);
extern unsigned int far pascal BCC_STMT_ADD_FIELD(unsigned int,unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal PARSE_PARAM_DECLARATOR(void);
extern unsigned int far pascal BCC_STMT_BIND_TYPE(unsigned int input,unsigned int type);
#define NEXT() (TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN())
#ifdef TC101       /* what an error in an identifier list sets */
#define OUTER_SCOPE 0
#else
#define OUTER_SCOPE newscope
#endif
#ifdef TC101       /* 1.01: the parameters have their own scope in every language mode */
#define RESTORE_SCOPE() {C_DECL_SCOPE=SCOPE_W(newscope,SCOPE_NAMES);PARAM_SCOPE_MARK_AUX=0;PARAM_SCOPE_MARK=newscope;}
#else
#define RESTORE_SCOPE() if(LANGUAGE_MODE==LANG_ANSI) {C_DECL_SCOPE=oldscope;PARAM_SCOPE_MARK_AUX=0;PARAM_SCOPE_MARK=newscope;}
#endif
/* PARSE_PARAMETER_LIST: parses what follows '(' in a function declarator, up to ')'.
   Returns the parameter list (C_PARAM_POOL_SEG records) or 0, and sets PARAM_LIST_KIND:
   0 error, 1 prototype, 2 no prototype ("()" or an old-style identifier list, kept in
   C_OLD_STYLE_PARAM_LIST; allowed only when input is nonzero), 3 prototype ending in
   "...". A list that is just "void" becomes empty. In strict ANSI mode the parameters
   get their own scope while being parsed. */
unsigned int far pascal PARSE_PARAMETER_LIST(unsigned int input)
{
#ifdef TC101
    unsigned int decl,type,saved;
    register unsigned int newscope;
    register unsigned int list;
#else
    unsigned int decl,saved,newscope,oldscope;
    register unsigned int list;
    register unsigned int type;
#endif
    saved=C_DECL_SYMBOL_FLAGS;
    if(TOKEN_TYPE==TOK_RPAREN)  {
    PARAM_LIST_KIND=2;
    return 0;
    }
    if(TOKEN_STARTS_TYPE(TOKEN_TYPE)) {
#ifdef TC101
        newscope=CREATE_SCOPE(C_DECL_SCOPE);
        C_DECL_SCOPE=newscope;
#else
        if(LANGUAGE_MODE==LANG_ANSI) {oldscope=C_DECL_SCOPE;C_DECL_SCOPE=newscope=CREATE_SCOPE(C_DECL_SCOPE);}
#endif
        list=0;
        for(;;) {
            type=BCC_STMT_BUILD();
            if(!type) {RESTORE_SCOPE();PARAM_LIST_KIND=0;return 0;}
            if(C_DECL_STORAGE_CLASS==0) C_DECL_STORAGE_CLASS=SC_PARAM;
            else if(C_DECL_STORAGE_CLASS!=SC_REGISTER) {
                REPORT_ERROR(MSG_STORAGE_CLASS_NOT_258,(char far *)STORAGE_CLASS_NAMES[C_DECL_STORAGE_CLASS]);
                C_DECL_STORAGE_CLASS=SC_PARAM;
            }
            if(TOKEN_TYPE!=TOK_COMMA && TOKEN_TYPE!=TOK_RPAREN) {
                decl=PARSE_PARAM_DECLARATOR();
                if(decl==0) {C_DECL_SYMBOL_FLAGS=saved;RESTORE_SCOPE();PARAM_LIST_KIND=0;return 0;}
                type=BCC_STMT_BIND_TYPE(decl,type);
            } else PARAM_NAME=0;
            C_DECL_SYMBOL_FLAGS=saved;
            list=BCC_STMT_ADD_FIELD(list,PARAM_NAME,type,C_DECL_STORAGE_CLASS);
            if(TOKEN_TYPE!=TOK_COMMA) {PARAM_LIST_KIND=1;break;}
            NEXT();
            if(TOKEN_TYPE==TOK_ELLIPSIS) {NEXT();PARAM_LIST_KIND=3;break;}
            if(!TOKEN_STARTS_TYPE(TOKEN_TYPE)) {
                REPORT_AND_SKIP(TOKEN_TYPE==TOK_RPAREN?MSG_DECLARATION_WAS:MSG_EXPECTED_233,0L);
                RESTORE_SCOPE();PARAM_LIST_KIND=0;return 0;
            }
        }
        RESTORE_SCOPE();
        if(TOKEN_TYPE!=TOK_RPAREN) {REPORT_AND_SKIP(MSG_EXPECTED_233,0L);PARAM_LIST_KIND=0;return 0;}
        if(list && TYPE_B(CPARM_W(list,CPARM_TYPE),TYPE_C_KIND)==TK_VOID && CPARM_W(list,CPARM_NEXT)==0 && CPARM_W(list,CPARM_NAME)==0) list=0;
        return list;
    } else {
        if(!input) {REPORT_AND_SKIP(MSG_PARAMETER_NAMES_ARE,0L);PARAM_LIST_KIND=0;return 0;}
#ifndef TC101
        newscope=C_DECL_SCOPE;
#endif
        BCC_STMT_FUNCTION_NEAR();
        list=0;
        for(;;) {
            if(TOKEN_TYPE!=TOK_IDENT) {REPORT_AND_SKIP(MSG_EXPECTED_233,0L);C_DECL_SCOPE=OUTER_SCOPE;PARAM_LIST_KIND=0;return 0;}
            list=BCC_STMT_ADD_FIELD(list,(unsigned int)TOKEN_CONST_VALUE,0,0);
            NEXT();
            if(TOKEN_TYPE==TOK_RPAREN) break;
            if(TOKEN_TYPE!=TOK_COMMA) {REPORT_AND_SKIP(MSG_EXPECTED_202,0L);C_DECL_SCOPE=OUTER_SCOPE;PARAM_LIST_KIND=0;return 0;}
            NEXT();
        }
        C_OLD_STYLE_PARAM_LIST=list;
        PARAM_LIST_KIND=2;
        return 0;
    }
}
#undef NEXT
#undef RESTORE_SCOPE
#undef OUTER_SCOPE


#define NEXT() (TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN())
/* PARSE_CV_QUALIFIERS: reads const (1) and volatile (2) after a '*' and returns the flags. */
static unsigned int near pascal PARSE_CV_QUALIFIERS(void)
{
    register unsigned int flags=0;
    for(;;) {
        switch(TOKEN_TYPE) {
        case TOK_CONST:
            if(flags&1) REPORT_ERROR(MSG_CONFLICTING_TYPE);
            flags|=1;
            break;
        case TOK_VOLATILE:
            if(flags&2) REPORT_ERROR(MSG_CONFLICTING_TYPE);
            flags|=2;
            break;
        default:return flags;
        }
        NEXT();
    }
}
#undef NEXT


extern unsigned int far pascal POOL_ALLOC_REUSE(unsigned int far *,unsigned int);
#ifdef TC101
#define DCLR_RECORD_SIZE (13+WORD_PAD)
#else
#define DCLR_RECORD_SIZE 13
#endif
/* NEW_DECLARATOR_NODE: allocates a 13-byte DCLR node: kind, array size, inner node
   child, parameter list or pointer base extra, flags (cv-qualifiers, function flags, or
   the huge-array mark) and the modifiers local. */
static unsigned int near pascal NEW_DECLARATOR_NODE(unsigned int kind,long array_size,unsigned int child,unsigned int extra,unsigned char flags,struct Modifiers local)
{
    register unsigned int node=POOL_ALLOC_REUSE(&DECLARATOR_NODE_POOL_SEG,DCLR_RECORD_SIZE);
    DCLR_B(node,DCLR_KIND)=kind;
    DCLR_W(node,DCLR_PARAMS)=extra;
    *(long far *)MK_FP(DECLARATOR_NODE_POOL_SEG,node+DCLR_ARRAY_SIZE)=array_size;
    DCLR_B(node,DCLR_FLAGS)=flags;
    DCLR_W(node,DCLR_CHILD)=child;
    *(struct Modifiers far *)MK_FP(DECLARATOR_NODE_POOL_SEG,node+DCLR_CALL_CONV)=local;
    return node;
}


static void near pascal REPORT_TYPE_NOT_ALLOWED(void);
extern unsigned int far pascal BUILD_FUNCTION_TYPE(register unsigned int node,unsigned int value,unsigned char mode,signed char flags);
extern unsigned int far pascal BUILD_POINTER_TYPE(unsigned int,signed char,unsigned int,signed char);
extern unsigned int far pascal NEW_ARRAY_TYPE(long,unsigned int,unsigned int);
extern void far pascal POOL_FREE_ITEM(unsigned int far *,unsigned int);
/* BCC_STMT_BIND_TYPE: applies the DCLR tree input to the base type and returns the
   resulting type, freeing the nodes. Modifiers written before a function's name ("int
   far f()") are moved from the inner node to the function. The name node's modifiers
   are left in C_DECL_CALL_CONVENTION and C_DECL_DISTANCE for the declared object.
   C_DECL_SYMBOL_FLAGS carries cv-qualifiers from one pointer level to the type built at
   the next. */
unsigned int far pascal BCC_STMT_BIND_TYPE(unsigned int input,unsigned int type)
{
    int distance,flags,convention,saved;
    register unsigned int node=input;
    register unsigned int child;
    C_DECL_CALL_CONVENTION=0;C_DECL_DISTANCE=0;
    while(node) {
        child=DCLR_W(node,DCLR_CHILD);
        if(DCLR_SC(node,DCLR_KIND)==TK_ARRAY) {
            if(TYPE_B(type,TYPE_C_KIND)==TK_FUNCTION || TYPE_B(type,TYPE_C_KIND)==TK_VOID) REPORT_TYPE_NOT_ALLOWED();
            if(TYPE_B(type,TYPE_C_KIND)==TK_ARRAY && TYPE_B(type,TYPE_C_BYTE9)!=0) DCLR_SC(node,DCLR_FLAGS)=1;
            type=NEW_ARRAY_TYPE(DCLR_L(node,DCLR_ARRAY_SIZE),type,DCLR_SC(node,DCLR_FLAGS));
        } else if(DCLR_SC(node,DCLR_KIND)==TK_FUNCTION) {
            distance=DCLR_SC(node,DCLR_DISTANCE);convention=DCLR_SC(node,DCLR_CALL_CONV);
            if(child) {
                if(distance==0) distance=DCLR_SC(child,DCLR_DISTANCE);
                if(DCLR_SC(node,DCLR_EXTRA_MODS)==0) {DCLR_SC(node,DCLR_EXTRA_MODS)=DCLR_SC(child,DCLR_EXTRA_MODS);DCLR_SC(child,DCLR_EXTRA_MODS)=0;}
                if(DCLR_SC(child,DCLR_KIND)==TK_NEAR_PTR) {
                    if(DCLR_SC(child,DCLR_DISTANCE)==0) DCLR_SC(child,DCLR_DISTANCE)=distance;
                } else {
                    if(DCLR_SC(child,DCLR_DISTANCE)!=distance) REPORT_ERROR(MSG_CONFLICTING_TYPE);
                    DCLR_SC(child,DCLR_DISTANCE)=0;
                }
                if(convention==0) convention=DCLR_SC(child,DCLR_CALL_CONV);
                DCLR_SC(child,DCLR_CALL_CONV)=0;
            }
            flags=(signed char)(DCLR_SC(node,DCLR_FLAGS)|DCLR_SC(node,DCLR_EXTRA_MODS));
            switch(distance) {
            case DIST_NEAR:flags|=FUNCF_NEAR;break;
            case DIST_FAR:flags|=FUNCF_FAR;break;
            case DIST_HUGE:flags|=3;break;
            }
            type=BUILD_FUNCTION_TYPE(type,DCLR_W(node,DCLR_PARAMS),(unsigned char)convention,(signed char)flags);
            C_DECL_SYMBOL_FLAGS=0;
        } else if(DCLR_SC(node,DCLR_KIND)==TK_NEAR_PTR) {
            if(child && DCLR_SC(child,DCLR_KIND)==TK_UNDEFINED && DCLR_SC(child,DCLR_CALL_CONV)==0) {
                DCLR_SC(child,DCLR_CALL_CONV)=DCLR_SC(node,DCLR_CALL_CONV);DCLR_SC(node,DCLR_CALL_CONV)=0;
            }
            if(DCLR_SC(node,DCLR_CALL_CONV)!=0 || DCLR_SC(node,DCLR_EXTRA_MODS)!=0) REPORT_ERROR(MSG_CONFLICTING_TYPE);
            distance=DCLR_SC(node,DCLR_FLAGS);
            saved=C_DECL_SYMBOL_FLAGS;
            type=BUILD_POINTER_TYPE(type,(signed char)saved,DCLR_W(node,DCLR_PTR_BASE),(signed char)DCLR_SC(node,DCLR_DISTANCE));
            C_DECL_SYMBOL_FLAGS=distance;
        } else {
            C_DECL_CALL_CONVENTION=DCLR_SC(node,DCLR_CALL_CONV);
            if(DCLR_SC(node,DCLR_DISTANCE)==DIST_FAR || DCLR_SC(node,DCLR_DISTANCE)==DIST_HUGE) C_DECL_DISTANCE=DIST_FAR;
            else if(DCLR_SC(node,DCLR_DISTANCE)==DIST_NEAR) C_DECL_DISTANCE=DIST_NEAR;
        }
        POOL_FREE_ITEM(&DECLARATOR_NODE_POOL_SEG,node);
        node=child;
    }
    return type;
}


/* REPORT_TYPE_NOT_ALLOWED: reports "not an allowed type" (an array of functions, a
   function returning an array, and so on). */
static void near pascal REPORT_TYPE_NOT_ALLOWED(void)
{
    REPORT_ERROR(MSG_NOT_ALLOWED_TYPE);
}


/* IS_BARE_DECLARATOR: nonzero if the DCLR tree is just a name (kind 0). */
#ifdef TC101
int far pascal IS_BARE_DECLARATOR(unsigned int node)
#else
int far pascal IS_BARE_DECLARATOR(register unsigned int node)
#endif
{
    return *(unsigned char far *)MK_FP(DECLARATOR_NODE_POOL_SEG,node)==0;
}


extern signed char  OPTION_CALLING_CONVENTION;
extern unsigned char  OPTION_MEMORY_MODEL,MODEL_FAR_CODE;
extern unsigned int far pascal NEW_FUNCTION_TYPE(unsigned int,unsigned int,unsigned char,int);
/* BUILD_FUNCTION_TYPE: builds the type "function returning node" with parameter list
   parameters.
   mode is the calling convention (0 means the default from the -p option,
   OPTION_CALLING_CONVENTION); an interrupt function is always far (flags 3). Without an
   explicit distance (FUNCF_NEAR near, FUNCF_FAR far, 3 huge) the memory model decides.
   A function may not return an array or a function. */
unsigned int far pascal BUILD_FUNCTION_TYPE(register unsigned int node,unsigned int parameters,unsigned char mode,signed char flags)
{
    if(mode==CC_INTERRUPT) flags|=3;
    else {
        if(mode==0) {
            switch(OPTION_CALLING_CONVENTION) {
            case 0:mode=CC_CDECL;break;
            case 1:mode=CC_PASCAL;break;
            case 2:mode=3;break;
            }
        }
        if((unsigned char)(flags&0x43)==0) {
            if(OPTION_MEMORY_MODEL==MM_HUGE) flags|=3;
            else if(MODEL_FAR_CODE) flags|=1;
            else flags|=FUNCF_NEAR;
        }
    }
    switch(*(unsigned char far *)MK_FP(TYPE_POOL,node)) {
    case TK_ARRAY: case TK_FUNCTION:REPORT_TYPE_NOT_ALLOWED();break;
    }
    return NEW_FUNCTION_TYPE(node,parameters,mode,(signed char)flags);
}
#ifdef TC101       /* 1.01 has this function in the same file */
#include "PTRMOD.C"
#endif
