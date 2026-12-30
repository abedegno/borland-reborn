/* target: ovr065_C9INIT */
/* opts: -mm -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* Role: basic types and token tables initialisation. Entry points: INIT_PARSER. Map of all
   sources: docs/SOURCE-MAP.md. */
/* Overview: per-compile start of the parser. INIT_PARSER is called once per source file
   from the external-declaration parser (parser/EXTDECL.C) before the first token is
   read. It copies option bytes into parser flags, then:
   - INIT_TYPE_POOLS / INITTYPE create the parser's pools (symbols, storage records, types, tag
     bodies, list cells, members, formals, labels; in C++ also the temporaries,
     destructor and base-class pools) and the global scope. Many pools get a dummy
     record 0 allocated at once, so that offset 0 can mean "none".
   - BUILD_BASIC_TYPES builds the basic types: SCALAR_TYPE_GRID[v][c][kind] holds every scalar kind
     1..12 in four variants (v=0 volatile, c=0 const; [1][1] is the plain type, which
     BCC_TYPE_PTR points at). Then the common derived types (char *, void *, default
     function types), the hidden return-value parameter, the start-up helpers
     _setargv/_setenvp, and for C++ the operator new/delete and vector helpers and two
     built-in classes: the virtual-table entry and the pointer-to-member layout.
   - DECLARE_PSEUDO_REGISTERS declares the pseudo-register variables _AX, _DX ... (from PSEUDO_REGISTER_TABLE)
     and DECLARE_INTRINSICS the intrinsic functions such as __abs__ and __emit__ (from
     INTRINSIC_TABLE).
   Names to trip over: CPP_MODE is the C++ mode flag (OPTION_FLAGS bit 0);
   NOT_ANSI_FLAG is set when the language mode (LANGUAGE_MODE, set by -A) is not
   ANSI, and enables the pseudo-registers; GLOBAL_SCOPE_NAMES and GLOBAL_SCOPE_TAGS are the heads of
   the global name and tag lists, not types; INT_TYPE is the type int; TYPE_LOCAL is
   a char pointer type chosen together with VTABLE_ENTRY_PTR_TYPE (far in the huge model or when
   OPTION_FLAG is set). MODEL_FAR_DATA set
   means data pointers are far by default, MODEL_FAR_CODE that functions are far. Type
   kinds 13 and 15 are TK_NEAR_PTR and TK_FAR_PTR (KIND.H). */
#include <dos.h>
#include "VERSION.H"
#include "INITTYPE.H"
#include "SYMCLASS.H"
#include "IDE.H"
#include "POOL.H"
#include "TOKEN.H"
#ifdef IDE      /* one variable there: FUNCTION_NAME_TEXT is a far pointer in bc20/bc/src/make/MESSAGE.C */
#define DIAG_FUNC_NAME_HIGH ((&FUNCTION_NAME_TEXT)[1])
#endif

#define BANK(name) (*(struct PoolBank near *)&(name))
#define FIRST(segment) (*(unsigned int far *)MK_FP((segment),0))

#ifdef TC101
#define BASE_RECORD_SIZE (9+WORD_PAD)
#define FUNCTION_STATE_SIZE (0x50+2*WORD_PAD)    /* the per-function parser variables from BCC_TREE_SPECIAL */
#else
#define BASE_RECORD_SIZE 9
#define FUNCTION_STATE_SIZE 0x50
#endif

/* INITTYPE: creates the parser's basic pools, each with the number of bytes that are
   used from the start (capacity and used get the same value), and allocates the dummy
   record 0 in most of them (symbol entry, type, cons cell, member, formal, label). */
static void near pascal INITTYPE(void)
{
    BANK(CSYM_POOL_SEG).used=BANK(CSYM_POOL_SEG).capacity=10;
    BANK(CSYM_POOL_SEG).free_list=0;
    POOL_INIT((unsigned int far *)&BANK(CSYM_POOL_SEG),10);
    STORAGE_RECORD_COUNT=0;

    BANK(STORAGE_POOL_SEG).used=BANK(STORAGE_POOL_SEG).capacity=2;
    BANK(STORAGE_POOL_SEG).free_list=0;
    POOL_INIT((unsigned int far *)&BANK(STORAGE_POOL_SEG),2);

    BANK(SYMBOL_POOL_SEG).used=BANK(SYMBOL_POOL_SEG).capacity=0;
    BANK(SYMBOL_POOL_SEG).free_list=0;
    POOL_INIT((unsigned int far *)&BANK(SYMBOL_POOL_SEG),0);
    ALLOC_SYMBOL_ENTRY(0,0);

    BANK(TYPE_POOL).used=BANK(TYPE_POOL).capacity=0;
    BANK(TYPE_POOL).free_list=0;
    POOL_INIT((unsigned int far *)&BANK(TYPE_POOL),0);
#ifndef TC101
    DUPLICATE_TYPE_FREE_LIST=0;
#endif
    CREATE_TYPE(TK_UNDEFINED);

#ifndef TC101         /* 1.01: no tag bodies */
    BANK(TAG_BODY_POOL_SEG).used=BANK(TAG_BODY_POOL_SEG).capacity=2;
    BANK(TAG_BODY_POOL_SEG).free_list=0;
    POOL_INIT((unsigned int far *)&BANK(TAG_BODY_POOL_SEG),2);
#endif

    BANK(CONS_CELL_POOL_SEG).used=BANK(CONS_CELL_POOL_SEG).capacity=0;
    BANK(CONS_CELL_POOL_SEG).free_list=0;
    POOL_INIT((unsigned int far *)&BANK(CONS_CELL_POOL_SEG),0);
    LIST_CONS(0,0);
    FIRST(CONS_CELL_POOL_SEG)=0;

    BANK(MEMBER_SEGMENT).used=BANK(MEMBER_SEGMENT).capacity=0;
    BANK(MEMBER_SEGMENT).free_list=0;
    POOL_INIT((unsigned int far *)&BANK(MEMBER_SEGMENT),0);
    ALLOC_MEMBER_RECORD(0);
#ifndef TC101         /* 1.01: no member cache */
    CLEAR_MEMBER_CACHE();
#endif

    BANK(LIST_CELL_POOL_SEG).used=BANK(LIST_CELL_POOL_SEG).capacity=0;
    BANK(LIST_CELL_POOL_SEG).free_list=0;
    POOL_INIT((unsigned int far *)&BANK(LIST_CELL_POOL_SEG),0);
    LIST_CONS_ALT(0,0);

    BANK(FORMAL_POOL_SEG).used=BANK(FORMAL_POOL_SEG).capacity=0;
    BANK(FORMAL_POOL_SEG).free_list=0;
    POOL_INIT((unsigned int far *)&BANK(FORMAL_POOL_SEG),0);
    ALLOC_FORMAL_RECORD();
    FIRST(FORMAL_POOL_SEG)=0;

    BANK(LABEL_POOL_SEG).used=BANK(LABEL_POOL_SEG).capacity=0;
    BANK(LABEL_POOL_SEG).free_list=0;
    POOL_INIT((unsigned int far *)&BANK(LABEL_POOL_SEG),0);
    ALLOC_LABEL_RECORD();
    FIRST(LABEL_POOL_SEG)=0;
}


/* INIT_TYPE_POOLS: creates the pools (INITTYPE), the global scope with its name list
   (GLOBAL_SCOPE_NAMES) and tag list (GLOBAL_SCOPE_TAGS), the C++-only pools
   (temporaries, base paths, destructor entries, cache, initializer records, base-class
   list with its record 0 = a public non-virtual base), and resets parser state
   counters. */
static void near pascal INIT_TYPE_POOLS(void)
{
    INITTYPE();
    GLOBAL_SCOPE=ALLOC_SCOPE();
    CURRENT_SCOPE=GLOBAL_SCOPE;
    SCOPE_W(CURRENT_SCOPE,SCOPE_NEST_LEVEL)=0;
    SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES)=ALLOC_SYMBOL_ENTRY(0,0);
    GLOBAL_SCOPE_NAMES=SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES);
    SCOPE_W(CURRENT_SCOPE,SCOPE_TAGS)=ALLOC_SYMBOL_ENTRY(0,0);
    GLOBAL_SCOPE_TAGS=SCOPE_W(CURRENT_SCOPE,SCOPE_TAGS);
    SCOPE_B(CURRENT_SCOPE,SCOPE_IS_FUNCTION)=0;
    if(CPP_MODE) {
        BANK(PACKED_EXPR_POOL_SEG).used=BANK(PACKED_EXPR_POOL_SEG).capacity=2;
        BANK(PACKED_EXPR_POOL_SEG).free_list=0;
        POOL_INIT((unsigned int far *)&BANK(PACKED_EXPR_POOL_SEG),2);
        BANK(BASE_PATH_POOL_SEG).used=BANK(BASE_PATH_POOL_SEG).capacity=2;
        BANK(BASE_PATH_POOL_SEG).free_list=0;
        POOL_INIT((unsigned int far *)&BANK(BASE_PATH_POOL_SEG),2);
        BANK(TEMP_ENTRY_POOL_SEG).used=BANK(TEMP_ENTRY_POOL_SEG).capacity=0;
        BANK(TEMP_ENTRY_POOL_SEG).free_list=0;
        POOL_INIT((unsigned int far *)&BANK(TEMP_ENTRY_POOL_SEG),0);
        SCOPE_W(CURRENT_SCOPE,SCOPE_TEMPS)=ALLOC_TEMP_ENTRY();
        TDTOR_W(SCOPE_W(CURRENT_SCOPE,SCOPE_TEMPS),TDTOR_NEXT)=0;
        TDTOR_W(SCOPE_W(CURRENT_SCOPE,SCOPE_TEMPS),TDTOR_SERIAL)=0;
        TDTOR_W(SCOPE_W(CURRENT_SCOPE,SCOPE_TEMPS),TDTOR_EXPR)=0;
        DESTRUCTOR_ENTRY_SERIAL=1;
        BANK(CACHE_POOL).used=BANK(CACHE_POOL).capacity=2;
        BANK(CACHE_POOL).free_list=0;
        POOL_INIT((unsigned int far *)&BANK(CACHE_POOL),2);
        CACHE_HEAD=0;
    }
    TEMP_NAME_COUNTER=0;
#ifdef TC101
    FUNCTION_NAME_TEXT=0;
    DIAG_FUNC_NAME_HIGH=0;
#else
    DIAG_FUNC_NAME_HIGH=0;
    FUNCTION_NAME_TEXT=0;
#endif
    CURRENT_LINKAGE=0;
    BANK(LINKAGE_STACK_POOL_SEG).used=BANK(LINKAGE_STACK_POOL_SEG).capacity=2;
    BANK(LINKAGE_STACK_POOL_SEG).free_list=0;
    POOL_INIT((unsigned int far *)&BANK(LINKAGE_STACK_POOL_SEG),2);
    LINKAGE_STACK=0;
    CURRENT_CLASS_TYPE=0;
    BCC_TREE_FLAG=0;
    PARAM_LIST_DEPTH=0;
    INLINE_BODY_QUEUE=0;
    FUNCTION_BODY_DEPTH=0;
    RTL_MEMSET((void far *)&BCC_TREE_SPECIAL,0,FUNCTION_STATE_SIZE);
    LOOP_NEST_FACTOR=1;
    CTOR_DTOR_MODE=0;
    if(CPP_MODE) {
        SWITCH_STATE_SCOPE=SCOPE_W(GLOBAL_SCOPE,SCOPE_TEMPS);
        LOOP_CONTEXT=SCOPE_W(GLOBAL_SCOPE,SCOPE_TEMPS);
        LOOP_BREAK_SCOPE=SCOPE_W(GLOBAL_SCOPE,SCOPE_TEMPS);
    }
    STMT_NO_GOTO_OR_LABEL_FLAG=1;
    LOOP_NEST_FACTOR=1;
    if(CPP_MODE) {
        BANK(INIT_RECORD_POOL_SEG).used=BANK(INIT_RECORD_POOL_SEG).capacity=2;
        BANK(INIT_RECORD_POOL_SEG).free_list=0;
        POOL_INIT((unsigned int far *)&BANK(INIT_RECORD_POOL_SEG),2);
        BANK(BASE_LIST_SEG).used=BANK(BASE_LIST_SEG).capacity=0;
        BANK(BASE_LIST_SEG).free_list=0;
        POOL_INIT((unsigned int far *)&BANK(BASE_LIST_SEG),0);
        POOL_ALLOC_REUSE((unsigned int far *)&BASE_LIST_SEG,BASE_RECORD_SIZE);
        BASE_W(0,BASE_NEXT)=0;
        BASE_W(0,BASE_TYPE)=0;
        BASE_W(0,BASE_OFFSET)=0;
        BASE_B(0,BASE_PUBLIC)=1;
        BASE_B(0,BASE_VIRTUAL)=0;
    }
}

/* MAKE_SCALAR_TYPE: creates the scalar type of kind with its debugger type id.
   not_const==0 makes it const, not_volatile==0 volatile (the indexes of
   SCALAR_TYPE_GRID). */
static unsigned int near pascal MAKE_SCALAR_TYPE(register unsigned int kind,
    unsigned int not_volatile,unsigned int not_const)
{
    register unsigned int type;

    type=CREATE_TYPE(kind);
#ifdef TC101
    TYPE_W(type,TYPE_DEBUG_ID)=KIND_DEBUG_TYPES[kind];
#else
    SET_TYPE_DEBUG_ID(type,(unsigned int)KIND_DEBUG_TYPES[kind]);
#endif
    if(!not_const)
        TYPE_B(type,TYPE_ATTRS)|=TYPEF_CONST;
    if(!not_volatile)
        TYPE_B(type,TYPE_ATTRS)|=TYPEF_VOLATILE;
    return type;
}

/* MAKE_BASIC_POINTER_TYPE: returns the pointer-to-type type of pointer kind kind
   (TK_NEAR_PTR or TK_FAR_PTR). kind 0 means the model's default: for a function, far if
   MODEL_FAR_CODE; for data, far if MODEL_FAR_DATA. FIND_EQUIVALENT_TYPE returns an
   existing identical type if one exists. */
static unsigned int near pascal MAKE_BASIC_POINTER_TYPE(register unsigned int type,
    unsigned int kind)
{
    unsigned char flag;
    register unsigned int result;

    if(!kind) {
        flag=TYPE_W(type,TYPE_KIND)==TK_FUNCTION?MODEL_FAR_CODE:MODEL_FAR_DATA;
        kind=flag?TK_FAR_PTR:TK_NEAR_PTR;
    }
    result=CREATE_TYPE(kind);
    TYPE_W(result,TYPE_TARGET)=type;
    TYPE_B(result,TYPE_PTR_MODE)=TYPE_W(type,TYPE_KIND)==TK_FUNCTION?2:4;
    TYPE_W(result,TYPE_PARAMS)=0;
#ifdef TC101
    return result;
#else
    return FIND_EQUIVALENT_TYPE(result);
#endif
}

/* PREPEND_PARAMETER: allocates a formal-parameter record of type type in front of the list next. */
static unsigned int near pascal PREPEND_PARAMETER(unsigned int next,unsigned int type)
{
    register unsigned int result;
    result=ALLOC_FORMAL_RECORD();
    FORMAL_W(result,FORMAL_NEXT)=next;
    FORMAL_W(result,FORMAL_TYPE)=type;
    return result;
}

/* MAKE_FUNCTION_TYPE: creates a function type returning result with parameter list
   parameters, calling convention convention (CC_CDECL, CC_PASCAL, 3 the third
   convention option) and the TYPE_FUNC_FLAGS byte flags; if neither FUNCF_FAR nor
   FUNCF_NEAR is given the model decides. */
static unsigned int near pascal MAKE_FUNCTION_TYPE(unsigned int result,
    unsigned int parameters,unsigned int flags,unsigned int convention)
{
    register unsigned int type;
    type=CREATE_TYPE(TK_FUNCTION);
    TYPE_W(type,TYPE_TARGET)=result;
    TYPE_W(type,TYPE_PARAMS)=parameters;
    TYPE_B(type,TYPE_FUNC_FLAGS)=flags;
    if(!(flags&(FUNCF_FAR|FUNCF_NEAR)))
        TYPE_B(type,TYPE_FUNC_FLAGS)|=MODEL_FAR_CODE?FUNCF_FAR:FUNCF_NEAR;
    TYPE_B(type,TYPE_CALL_CONV)=convention;
    return type;
}

/* DECLARE_BUILTIN_FUNCTION: declares a global function name used by generated code
   (start-up helpers, new, delete, vector helpers) with up to two parameter types first,
   second, result type result and function flags flags; without a first parameter the
   function has no prototype. In C++ linkage is stored as the symbol's linkage. */
static unsigned int near pascal DECLARE_BUILTIN_FUNCTION(char far *name,unsigned int category,
    unsigned int linkage,unsigned int flags,unsigned int result,
    unsigned int first,unsigned int second)
{
    unsigned int type;
    register unsigned int parameters;
    register unsigned int symbol;

    parameters=0;
    if(second)
        parameters=PREPEND_PARAMETER(parameters,second);
    if(first)
        parameters=PREPEND_PARAMETER(parameters,first);
    type=MAKE_FUNCTION_TYPE(result,parameters,flags|(first==0?FUNCF_NO_PROTOTYPE:0),CC_CDECL);
    symbol=DECLARE_GLOBAL_SYMBOL(name,type,0,category);
    SYM_B(symbol,SYM_FLAGS)|=(TYPE_B(type,TYPE_FUNC_FLAGS)&FUNCF_FAR)?SFLAG_FAR:0;
    if(CPP_MODE)
        SYM_W(symbol,SYM_LINKAGE)=linkage;
    return symbol;
}

/* BEGIN_BUILTIN_STRUCT: creates an empty struct type for a built-in class and makes it
   STRUCT_BODY_TYPE, the class ADD_BUILTIN_MEMBER adds to. In C++ the class gets
   TAGF_SIMPLE_BASES and the far or near class flag after the data model. */
static unsigned int near pascal BEGIN_BUILTIN_STRUCT(void)
{
    register unsigned int type;
    STRUCT_BODY_TYPE=type=CREATE_TYPE(TK_STRUCT);
#ifdef TC101
    TYPE_W(type,TYPE_TAG_BODY)=type;
    if(CPP_MODE) {
        TYPE_B(type,TAG_CLASS_FLAGS)|=TAGF_SIMPLE_BASES;
        TYPE_B(type,TAG_CLASS_FLAGS)|=MODEL_FAR_DATA?TAGF_FAR_CLASS:TAGF_NEAR_CLASS;
    }
#else
    SCOPE_STATE=0;
    if(CPP_MODE) {
        TAG_W(CLASS_BODY(type),TAG_CLASS_FLAGS)|=TAGF_SIMPLE_BASES;
        TAG_W(CLASS_BODY(type),TAG_CLASS_FLAGS)|=MODEL_FAR_DATA?TAGF_FAR_CLASS:TAGF_NEAR_CLASS;
    }
#endif
    return type;
}

/* DECLARE_BUILTIN_VARIABLE: returns the global symbol called name, creating it as a variable
   of type type if it does not exist yet (it declares no type, whatever the name says).
   Used for the pseudo-registers and the string-literal symbol. */
static unsigned int near pascal DECLARE_BUILTIN_VARIABLE(char near *name,unsigned int type)
{
    register unsigned int symbol;
#ifdef TC101
    symbol=ALLOC_SYMBOL_ENTRY(BCC_SYMBOL_CREATE((char far *)name,0),SC_AUTO);
#else
    register unsigned int key;

    key=BCC_SYMBOL_CREATE((char far *)name,0);
    symbol=FIND_NAME_IN_LIST(key,SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES));
    if(symbol)
        return symbol;
    symbol=ALLOC_SYMBOL_ENTRY(key,SC_AUTO);
#endif
    SYM_W(symbol,SYM_TYPE)=type;
    SYM_W(symbol,SYM_NEXT)=NAME_W(SYM_W(symbol,SYM_NAME),NAME_SYMBOLS);
    NAME_W(SYM_W(symbol,SYM_NAME),NAME_SYMBOLS)=symbol;
    SYM_B(symbol,SYM_STORAGE_CLASS)=(SYM_B(symbol,SYM_STORAGE_CLASS)&7)|0x18;
    SYM_B(symbol,SYM_STORAGE_CLASS)=(SYM_B(symbol,SYM_STORAGE_CLASS)&0xF8)|1;
    SYM_B(symbol,SYM_FLAGS)=(SFLAG_INITIALIZED|SFLAG_DEFINED|SFLAG_USED);
    return symbol;
}

/* ADD_BUILTIN_MEMBER: appends member name of type type at the end of STRUCT_BODY_TYPE
   and grows the class size. Callers move some members back afterwards to make unions
   (see BUILD_BASIC_TYPES). */
static unsigned int near pascal ADD_BUILTIN_MEMBER(unsigned int type,char far *name)
{
    register unsigned int member;
#ifdef TC101
#define actual type
#else
    register unsigned int actual;

    actual=type;
#endif
    member=DECLARE_MEMBER(BCC_SYMBOL_CREATE(name,0),0);
    MEMBER_W(member,MEMB_TYPE)=actual;
    MEMBER_W(member,MEMB_VALUE)=TAG_W(CLASS_BODY(STRUCT_BODY_TYPE),TAG_SIZE);
#ifndef TC101
    MEMBER_W(member,MEMB_CLASS)=STRUCT_BODY_TYPE;
#endif
    TAG_W(CLASS_BODY(STRUCT_BODY_TYPE),TAG_SIZE)+=(unsigned int)TYPE_SIZE(actual);
    TAG_W(CLASS_BODY(STRUCT_BODY_TYPE),TAG_OWN_SIZE)=TAG_W(CLASS_BODY(STRUCT_BODY_TYPE),TAG_SIZE);
    return member;
}

/* DECLARE_PSEUDO_REGISTERS: declares each pseudo-register variable of
   PSEUDO_REGISTER_TABLE (the table of _AX, _DX, ...) as a register-class symbol of its
   type; entry->number is the register number, given to the back end as the symbol's
   offset. */
static void near pascal DECLARE_PSEUDO_REGISTERS(void)
{
    struct PseudoRegister far *entry=PSEUDO_REGISTER_TABLE;
    register unsigned int symbol;
    register unsigned int expression;

    while(entry->name) {
        if(entry->name) {
            symbol=DECLARE_BUILTIN_VARIABLE(entry->name,BCC_TYPE_PTR[entry->type]);
            SYM_B(symbol,SYM_STORAGE_CLASS)=(SYM_B(symbol,SYM_STORAGE_CLASS)&7)|0x38;
            SYM_B(symbol,SYM_FLAGS)=(SFLAG_DEFINED|SFLAG_USED|SFLAG_REGISTER);
            expression=PREPARE_SYMBOL(symbol);
            SET_SYMBOL_SEGMENT_HOOK(expression,0);
            SET_SYMBOL_OFFSET_HOOK(expression,entry->number);
        }
        ++entry;
    }
}

/* DECLARE_INTRINSICS: declares each intrinsic function of INTRINSIC_TABLE that the
   program has not already declared; SYM_INTRINSIC_NUM is its index in the table.
   __emit__ gets the type void cdecl (...) and is remembered in EMIT_INTRINSIC_SYMBOL.
   Pointer parameter and result kinds are replaced, in the table itself, by the model's
   default data pointer kind. */
static void near pascal DECLARE_INTRINSICS(void)
{
    struct Intrinsic far *entry=INTRINSIC_TABLE;
    int number=0;
    char far *name;
#ifndef TC101
    unsigned int key;
#endif
    register unsigned int symbol;
    register int parameter;

    while(entry->name) {
        name=(char far *)entry->name;
#ifdef TC101
        {
            symbol=BCC_TYPE_CREATE(BCC_SYMBOL_CREATE(name,0),7);
#else
        key=BCC_SYMBOL_CREATE(name,0);
        if(!FIND_NAME_IN_LIST(key,SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES))) {
            symbol=BCC_TYPE_CREATE(key,7);
#endif
            SYM_B(symbol,SYM_STORAGE_CLASS)=(SYM_B(symbol,SYM_STORAGE_CLASS)&7)|0x50;
            SYM_B(symbol,SYM_INLINE_ACCESS)=(SYM_B(symbol,SYM_INLINE_ACCESS)&0xFC)|3;
            SYM_W(symbol,SYM_INTRINSIC_NUM)=number;
            if(STRING_COMPARE(name,(char far *)STR___EMIT__)==0) {
                EMIT_INTRINSIC_SYMBOL=symbol;
                SYM_W(symbol,SYM_TYPE)=MAKE_FUNCTION_TYPE(VOID_TYPE,0,FUNCF_ELLIPSIS,CC_CDECL);
            }
            parameter=0;
            while(parameter<entry->count) {
                if(EXPR_FLAGS[(int)entry->parameters[parameter]]&POINTER_KIND)
                    entry->parameters[parameter]=MODEL_FAR_DATA?TK_FAR_PTR:TK_NEAR_PTR;
                ++parameter;
            }
            if(EXPR_FLAGS[(int)entry->result]&POINTER_KIND)
                entry->result=MODEL_FAR_DATA?TK_FAR_PTR:TK_NEAR_PTR;
        }
        ++entry;
        ++number;
    }
}

/* BUILD_BASIC_TYPES: builds the basic and derived types and the built-in symbols (see
   the overview). In the middle it loads the precompiled header if any (TRY_PCH_LOAD),
   reads the first token and starts the back end's output (BEGIN_BACKEND_OUTPUT_HOOK),
   so the types after that point see what the header defined. */
static void near pascal BUILD_BASIC_TYPES(void)
{
    int kind;
    register int not_volatile;
    register int not_const;

    INT_TYPE_SIZE=2;
    BCC_TYPE_PTR=SCALAR_TYPE_GRID[1][1];
    not_volatile=0;
    while(not_volatile<=1) {
        not_const=0;
        while(not_const<=1) {
            SCALAR_TYPE_GRID[not_volatile][not_const][TK_UNDEFINED]=0;
            kind=TK_CHAR;
            while(kind<=TK_VOID) {
                SCALAR_TYPE_GRID[not_volatile][not_const][kind]=MAKE_SCALAR_TYPE(kind,not_volatile,not_const);
                ++kind;
            }
            ++not_const;
        }
        ++not_volatile;
    }
    PLAIN_CHAR_KIND=UNSIGNED_CHAR?TK_UCHAR:TK_CHAR;
    CHAR_TYPE=BCC_TYPE_PTR[PLAIN_CHAR_KIND];
    PLAIN_CHAR_TYPE=CHAR_TYPE;
    INT_TYPE=BCC_TYPE_PTR[TK_INT];
    INT_TYPE_SIZE=TYPE_SIZE(INT_TYPE);
    LONG_TYPE=BCC_TYPE_PTR[TK_LONG];
    SHORT_TYPE=BCC_TYPE_PTR[TK_SHORT];
    DOUBLE_TYPE=BCC_TYPE_PTR[TK_DOUBLE];
    DOUBLE_TYPE_SIZE=TYPE_SIZE(DOUBLE_TYPE);
    VOID_TYPE=BCC_TYPE_PTR[TK_VOID];
    SIZE_T_TYPE=UNSIGNED_INT_TYPE;
    if(COMPILING) {
#ifndef TC101
        TRY_PCH_LOAD();
#endif
        LEX_NEXT_TOKEN();
    BEGIN_BACKEND_OUTPUT_HOOK();
    }
    PTRDIFF_TYPE=MODEL_FAR_DATA?LONG_TYPE:INT_TYPE;
    CHAR_POINTER_TYPE=MAKE_BASIC_POINTER_TYPE(CHAR_TYPE,0);
    STRING_LITERAL_SYMBOL=DECLARE_BUILTIN_VARIABLE(STR_S_2,INT_TYPE);
    PREPARE_SYMBOL(STRING_LITERAL_SYMBOL);
    if(OPTION_CALLING_CONVENTION==1)
        DEFAULT_CALL_CONVENTION=CC_PASCAL;
    else if(OPTION_CALLING_CONVENTION==2)
        DEFAULT_CALL_CONVENTION=3;
    else
        DEFAULT_CALL_CONVENTION=CC_CDECL;
    HIDDEN_RETURN_PARAM_RECORD=ALLOC_FORMAL_RECORD();
    FORMAL_W(HIDDEN_RETURN_PARAM_RECORD,FORMAL_NEXT)=0;
    FORMAL_W(HIDDEN_RETURN_PARAM_RECORD,FORMAL_TYPE)=0;
    FORMAL_W(HIDDEN_RETURN_PARAM_RECORD,FORMAL_NAME)=HIDDEN_RETURN_PARAM_NAME;
    FORMAL_B(HIDDEN_RETURN_PARAM_RECORD,FORMAL_IMPLICIT)=0;
    VOID_POINTER_TYPE=MAKE_BASIC_POINTER_TYPE(VOID_TYPE,0);
    FAR_VOID_PTR_TYPE=MAKE_BASIC_POINTER_TYPE(VOID_TYPE,TK_FAR_PTR);
    IMPLICIT_FUNC_TYPE=MAKE_FUNCTION_TYPE(INT_TYPE,0,FUNCF_NO_PROTOTYPE,DEFAULT_CALL_CONVENTION);
    INT_FAR_FUNC_TYPE=MAKE_FUNCTION_TYPE(INT_TYPE,0,FUNCF_FAR,DEFAULT_CALL_CONVENTION);
    INT_NEAR_FUNC_TYPE=MAKE_FUNCTION_TYPE(INT_TYPE,0,FUNCF_NEAR,DEFAULT_CALL_CONVENTION);
    VOID_NOARG_FUNC_TYPE=MAKE_FUNCTION_TYPE(VOID_TYPE,0,FUNCF_NO_PROTOTYPE,DEFAULT_CALL_CONVENTION);
    RUNTIME_HELPER_FUNC_TYPE=MAKE_FUNCTION_TYPE(INT_TYPE,0,FUNCF_NO_PROTOTYPE|(NEAR_HELPER_CALLS?FUNCF_NEAR:FUNCF_FAR),DEFAULT_CALL_CONVENTION);
    IMPLICIT_FUNC_PTR_TYPE=MAKE_BASIC_POINTER_TYPE(IMPLICIT_FUNC_TYPE,0);
    INT_NEAR_FUNC_PTR_TYPE=MAKE_BASIC_POINTER_TYPE(INT_NEAR_FUNC_TYPE,TK_NEAR_PTR);
    INT_FAR_FUNC_PTR_TYPE=MAKE_BASIC_POINTER_TYPE(INT_FAR_FUNC_TYPE,TK_FAR_PTR);
    MAIN_SYMBOL=BCC_SYMBOL_CREATE((char far *)STR_MAIN_2,0x31);
    SETARGV_SYMBOL=DECLARE_BUILTIN_FUNCTION((char far *)(OPTION_UNDERSCORES?STR__SETARGV__:STR___SETARGV__),0,2,0,VOID_TYPE,0,0);
    SETENVP_SYMBOL=DECLARE_BUILTIN_FUNCTION((char far *)(OPTION_UNDERSCORES?STR__SETENVP__:STR___SETENVP__),0,2,0,VOID_TYPE,0,0);
    if(CPP_MODE) {
        NEW_OPERATOR_SYMBOL=DECLARE_BUILTIN_FUNCTION((char far *)STR_NEW,1,1,0,VOID_POINTER_TYPE,SIZE_T_TYPE,0);
        VECTOR_NEW_SYMBOL=DECLARE_BUILTIN_FUNCTION((char far *)STR__VECTOR_NEW_,0,2,0,FAR_VOID_PTR_TYPE,0,0);
        VECTOR_VNEW_SYMBOL=DECLARE_BUILTIN_FUNCTION((char far *)STR__VECTOR_VNEW_,0,2,0,FAR_VOID_PTR_TYPE,0,0);
        DELETE_OPERATOR_SYMBOL=DECLARE_BUILTIN_FUNCTION((char far *)STR_DELETE,1,1,0,VOID_TYPE,VOID_POINTER_TYPE,0);
        VECTOR_DELETE_SYMBOL=DECLARE_BUILTIN_FUNCTION((char far *)STR__VECTOR_DELETE_,0,2,0,VOID_TYPE,0,0);
        VECTOR_APPLY_SYMBOL=DECLARE_BUILTIN_FUNCTION((char far *)STR__VECTOR_APPLY_,0,2,0,VOID_TYPE,0,0);
        VECTOR_VAPPLY_SYMBOL=DECLARE_BUILTIN_FUNCTION((char far *)STR__VECTOR_VAPPLY_,0,2,0,VOID_TYPE,0,0);
        FAR_PURE_ERROR_SYMBOL=DECLARE_BUILTIN_FUNCTION((char far *)STR__FPURE_ERROR_,0,2,FUNCF_FAR,VOID_TYPE,0,0);
        NEAR_PURE_ERROR_SYMBOL=DECLARE_BUILTIN_FUNCTION((char far *)STR__NPURE_ERROR_,0,2,FUNCF_NEAR,VOID_TYPE,0,0);
        /* Virtual-table entry: a far and a near function pointer at the same offset
           (a union), sized as the far one. */
        VTABLE_ENTRY_CLASS_TYPE=BEGIN_BUILTIN_STRUCT();
        VTABLE_FAR_FUNC_MEMBER=ADD_BUILTIN_MEMBER(INT_FAR_FUNC_PTR_TYPE,(char far *)STR_FAR_FUNC);
        VTABLE_NEAR_FUNC_MEMBER=ADD_BUILTIN_MEMBER(INT_NEAR_FUNC_PTR_TYPE,(char far *)STR_NEAR_FUNC);
        MEMBER_W(VTABLE_NEAR_FUNC_MEMBER,MEMB_VALUE)=MEMBER_W(VTABLE_FAR_FUNC_MEMBER,MEMB_VALUE);
        TAG_W(CLASS_BODY(VTABLE_ENTRY_CLASS_TYPE),TAG_SIZE)-=(unsigned int)TYPE_SIZE(INT_NEAR_FUNC_PTR_TYPE);
        TAG_W(CLASS_BODY(VTABLE_ENTRY_CLASS_TYPE),TAG_OWN_SIZE)=TAG_W(CLASS_BODY(VTABLE_ENTRY_CLASS_TYPE),TAG_SIZE);
#ifdef TC101
        VTABLE_ENTRY_PTR_TYPE=MAKE_BASIC_POINTER_TYPE(VTABLE_ENTRY_CLASS_TYPE,OPTION_MEMORY_MODEL==MM_HUGE?TK_FAR_PTR:TK_NEAR_PTR);
#endif
        /* Pointer-to-member layout: delta, vindex, then a function pointer (far or
           near) overlaid on offset/pad. */
        MEMBER_PTR_CLASS_TYPE=BEGIN_BUILTIN_STRUCT();
        MEMBER_PTR_DELTA_MEMBER=ADD_BUILTIN_MEMBER(INT_TYPE,(char far *)STR_DELTA);
        MEMBER_PTR_VINDEX_MEMBER=ADD_BUILTIN_MEMBER(INT_TYPE,(char far *)STR_VINDEX);
        MEMBER_PTR_OFFSET_MEMBER=ADD_BUILTIN_MEMBER(SHORT_TYPE,(char far *)STR_OFFSET);
        MEMBER_PTR_PAD_MEMBER=ADD_BUILTIN_MEMBER(SHORT_TYPE,(char far *)STR_PAD);
        MEMBER_PTR_FAR_FUNC_MEMBER=ADD_BUILTIN_MEMBER(INT_FAR_FUNC_PTR_TYPE,(char far *)STR_FAR_FUNC);
        MEMBER_W(MEMBER_PTR_FAR_FUNC_MEMBER,MEMB_VALUE)=MEMBER_W(MEMBER_PTR_OFFSET_MEMBER,MEMB_VALUE);
        TAG_W(CLASS_BODY(MEMBER_PTR_CLASS_TYPE),TAG_SIZE)-=(unsigned int)TYPE_SIZE(INT_FAR_FUNC_PTR_TYPE);
        MEMBER_PTR_NEAR_FUNC_MEMBER=ADD_BUILTIN_MEMBER(INT_NEAR_FUNC_PTR_TYPE,(char far *)STR_NEAR_FUNC);
        MEMBER_W(MEMBER_PTR_NEAR_FUNC_MEMBER,MEMB_VALUE)=MEMBER_W(MEMBER_PTR_OFFSET_MEMBER,MEMB_VALUE);
        TAG_W(CLASS_BODY(MEMBER_PTR_CLASS_TYPE),TAG_SIZE)-=(unsigned int)TYPE_SIZE(INT_NEAR_FUNC_PTR_TYPE);
        TAG_W(CLASS_BODY(MEMBER_PTR_CLASS_TYPE),TAG_OWN_SIZE)=TAG_W(CLASS_BODY(MEMBER_PTR_CLASS_TYPE),TAG_SIZE);
#ifdef TC101
        TYPE_LOCAL=MAKE_BASIC_POINTER_TYPE(CHAR_TYPE,OPTION_MEMORY_MODEL==MM_HUGE?TK_FAR_PTR:TK_NEAR_PTR);
#else
        FAR_CHAR_POINTER_TYPE=MAKE_BASIC_POINTER_TYPE(CHAR_TYPE,TK_FAR_PTR);
        FAR_VTABLE_ENTRY_PTR_TYPE=MAKE_BASIC_POINTER_TYPE(VTABLE_ENTRY_CLASS_TYPE,TK_FAR_PTR);
        if(OPTION_MEMORY_MODEL==MM_HUGE || OPTION_FLAG) {
            TYPE_LOCAL=FAR_CHAR_POINTER_TYPE;
            VTABLE_ENTRY_PTR_TYPE=FAR_VTABLE_ENTRY_PTR_TYPE;
        } else {
            TYPE_LOCAL=MAKE_BASIC_POINTER_TYPE(CHAR_TYPE,TK_NEAR_PTR);
            VTABLE_ENTRY_PTR_TYPE=MAKE_BASIC_POINTER_TYPE(VTABLE_ENTRY_CLASS_TYPE,TK_NEAR_PTR);
        }
#endif
    } else {
        NEW_OPERATOR_SYMBOL=0;
        VECTOR_NEW_SYMBOL=0;
        DELETE_OPERATOR_SYMBOL=0;
        VECTOR_DELETE_SYMBOL=0;
        VTABLE_ENTRY_CLASS_TYPE=0;
        NON_CPP_CLEARED_WORD_A=0;
        NON_CPP_CLEARED_WORD_B=0;
        VTABLE_FAR_FUNC_MEMBER=0;
        MEMBER_PTR_CLASS_TYPE=0;
        MEMBER_PTR_OFFSET_MEMBER=0;
        MEMBER_PTR_VINDEX_MEMBER=0;
        MEMBER_PTR_FAR_FUNC_MEMBER=0;
        MEMBER_PTR_DELTA_MEMBER=0;
    }
    if(CPP_MODE || NOT_ANSI_FLAG)
        DECLARE_PSEUDO_REGISTERS();
    EMIT_INTRINSIC_SYMBOL=0;
    DECLARE_INTRINSICS();
}

/* INIT_PARSER: the file's only exported entry; see the overview. Ends by reading the
   first token (ADVANCE_TOKEN), so the parser can start. */
void far pascal INIT_PARSER(void)
{
    struct NameToken far *entry;

    PARSER_INIT_MARK_A5=0xA5;
    if(COMPILING)
        CPP_MODE=OPTION_FLAGS&1;
    NOT_ANSI_FLAG=LANGUAGE_MODE!=LANG_ANSI;
    PARSER_RESET_BYTE_A=0;
    VTABLES_EXTERNAL=VTABLE_MODE==1;
    VTABLES_PUBLIC=VTABLE_MODE==2;
    EXPAND_INLINES_FLAG=OPTION_EXPAND_INLINES;
    INLINE_OPTION_BLOCK_FLAG=OPTION_BLOCK;
    PARSER_RESET_BYTE_B=0;
    ENUMS_AS_INT_FLAG=OPTION_ENUMS_AS_INT;
    IN_ERROR_RECOVERY=0;
    SUPPRESS_WARNINGS_DEPTH=0;
    CONDITIONAL_ARM_DEPTH=0;
    EXPR_START_FLAG_MASK=0x40;
    TOKEN_MASK=0x18;
    if(CPP_MODE) {
        EXPR_START_FLAG_MASK|=4;
        TOKEN_MASK|=0x20;
    }
    INIT_TYPE_POOLS();
    BANK(TOKEN_STREAM_POOL_SEG).used=BANK(TOKEN_STREAM_POOL_SEG).capacity=0;
    BANK(TOKEN_STREAM_POOL_SEG).free_list=0;
    POOL_INIT((unsigned int far *)&BANK(TOKEN_STREAM_POOL_SEG),0);
    if(CPP_MODE) {
#ifndef TC101
        STREAM_CREATE((unsigned int far *)&REPLAY_STREAM_1,0);
#endif
        STREAM_CREATE((unsigned int far *)&REPLAY_STREAM_2,0);
        STREAM_CREATE((unsigned int far *)&REPLAY_STREAM_3,0);
        STREAM_CREATE((unsigned int far *)&REPLAY_STREAM_4,0);
        STREAM_CREATE((unsigned int far *)&TOKEN_STREAM_HANDLE,0);
        STREAM_CREATE((unsigned int far *)&INLINE_TOKEN_STREAM,TOKEN_STREAM_HANDLE);
        TOKEN_STREAM_POS=0;
            /* Fill each entry's name with the name record of its token (from
               TOKEN_NAMES), walking down from the end; the first entry is left out. */
        for(entry=RESERVED_NAME_TOKENS_END;entry!=(struct NameToken far *)RESERVED_NAME_TOKENS;--entry)
            entry->name=TOKEN_NAMES[entry->token];
    }
    RECORDING_TOKENS=0;
    SCOPE_STACK_DEPTH=0;
    TOKEN_RECORD_STREAM=0;
    PENDING_DEFINITION_LIST=0;
    INLINE_FUNCTION_STACK=0;
    INLINE_EXPANSION_DEPTH=0;
    VTABLE_CLASS_LIST=0;
    TOKEN_STREAM_POS=0;
    FILE_INIT_EXPR_QUEUE=0;
    TEMP_DESTRUCTOR_LIST=0;
    PENDING_INIT_LIST=0;
    TYPE_DEBUG_ID_COUNTER=0x18;
    DEBUG_CLASS_INDEX_NEXT=1;
    DEBUG_MEMBER_COUNTER=0;
    RESET_EXPR_PARSER();
    DIAG_NAME_BUFFER=0;
    CURRENT_TOKEN=TOK_NONE;
    END_OF_INPUT_SEEN=0;
    BUILD_BASIC_TYPES();
    NO_ERRORS_YET=1;
    ENUM_BODY_TREE_FLAG=0;
    if(COMPILING)
        ADVANCE_TOKEN();
}
