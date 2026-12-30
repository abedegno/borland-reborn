/* target: ovr067_C11FIND */
/* opts: -mm -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* opts101: -a -mm -G- -O -Z -p -Y -y */
/* Role: C++ classes: parses constructor member-initializer lists and compiles constructor
   and destructor bodies with base, virtual-base, member and vptr setup. Entry points:
   PARSE_MEMBER_INITIALIZERS, COMPILE_CONSTRUCTOR, COMPILE_DESTRUCTOR. Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: compiles the bodies of constructors and destructors. parser/FUNCDEF.C
   calls COMPILE_CONSTRUCTOR or COMPILE_DESTRUCTOR instead of the ordinary body parser
   when the function being defined is one; the current token is then the ':' of a
   mem-initializer list or the '{'. Both wrap the user's statements
   (PARSE_STATEMENT_LIST) in the code the language requires, built by CPPCTOR.C.
   Constructor, in order: if this is 0 allocate the object (this = operator new), and
   return 0 if that failed; then construct the virtual bases (only for the complete
   object, by the hidden flag parameter), the other bases, store the virtual table
   pointers, construct the members; then the body; destroy temporaries; return this.
   Destructor: if this is 0 skip everything; store this class's virtual table pointers
   (so virtual calls in the body see this class); the body; destroy temporaries; then
   BUILD_DESTRUCTOR_BODY (members, bases, virtual bases, operator delete, by the hidden
   flags parameter).
   Old-style constructors may assign to this. That is allowed for classes with
   TAGF_SIMPLE_BASES (no bases, or one non-virtual base that has the flag; set by
   DECLARE_IMPLICIT_MEMBERS), called "hidden" here: for them the initialization code is
   kept packed in PACKED_INIT_EXPR and CHECK_CPP_ASSIGNMENT inserts it after the
   assignment to this; if the body turns out not to assign to this, the normal sequence
   is spliced in at the start after all. The hidden parameters are found by name:
   THIS_NAME is this, VTABLE_PTR_NAME the constructor's virtual-base flag and
   OPERATOR_DELETE_NAME the destructor's flags; see CPPCTOR.C. BCC_TREE_LINK is the
   function's outermost scope and BCC_TREE_SPECIAL the function symbol. */
#include <dos.h>
#include "CTORBODY.H"
#include "SYMCLASS.H"
#include "MSG.H"
#include "TOKEN.H"
#include "POOL.H"
#ifdef TC101
/* 1.01 reads the class flags of a class as a byte */
#define TAG_B(r,o) (*(unsigned char far *)MK_FP(TAG_BODY_POOL_SEG,(r)+(o)))
#define CLASS_FLAGS_OF(t) TAG_B(CLASS_BODY(t),TAG_CLASS_FLAGS)
#else
#define CLASS_FLAGS_OF(t) TAG_W(CLASS_BODY(t),TAG_CLASS_FLAGS)
#endif


/* discards a parsed tree while suppressing ordinary call handling. */
/* SKIP_INITIALIZER_ARGUMENTS: skips a parenthesized argument list after an error: parses it with
   IN_ERROR_RECOVERY set (so no calls are processed, probably) and frees it. */
static void near pascal SKIP_INITIALIZER_ARGUMENTS(void)
{
    unsigned char saved;

    saved=IN_ERROR_RECOVERY;
    IN_ERROR_RECOVERY=1;
    FREE_EXPR_TREE(PARSE_ARGUMENT_LIST(0));
    IN_ERROR_RECOVERY=saved;
}

/* the direct bases first, then the bases of each */
/* CTORBODY: finds the base-list entry for class target among the bases of owner:
   first the direct bases, then, recursively, deeper bases, but a deeper one is only
   accepted when it is a virtual base (only virtual bases may be initialized by a more
   derived class). Returns the BASE record or 0. The name is the file's, not the
   function's job. */
static unsigned int near pascal CTORBODY(
#ifdef TC101
    unsigned int owner,
#else
    register unsigned int owner,
#endif
    unsigned int target)
{
#ifdef TC101
    register unsigned int parameter;
    register unsigned int found;
#else
    unsigned int found;
    register unsigned int parameter;
#endif

    parameter=TAG_W(CLASS_BODY(owner),TAG_BASES);
    while(parameter) {
        if(CLASS_BODY(BASE_W(parameter,BASE_TYPE))==CLASS_BODY(target))
            return parameter;
        parameter=BASE_W(parameter,BASE_NEXT);
    }
    parameter=TAG_W(CLASS_BODY(owner),TAG_BASES);
    while(parameter) {
        found=CTORBODY(BASE_W(parameter,BASE_TYPE),target);
        if(found)
            return BASE_B(found,BASE_VIRTUAL)?found:0;
        parameter=BASE_W(parameter,BASE_NEXT);
    }
    return 0;
}


/* PARSE_MEMBER_INITIALIZER: one mem-initializer member(args): parses the arguments and adds an entry
   with this->member initialized from them (BUILD_INIT_CALL) in front of list. Reports a
   name that is not a data member (MSG_NOT_DATA_MEMBER_CAN_T) and a member initialized
   twice (MSG_MEMBER_INITIALIZED; the arguments are skipped). Returns the new list. */
static unsigned int near pascal PARSE_MEMBER_INITIALIZER(register unsigned int member,
    unsigned int list)
{
    unsigned int expression;
    unsigned int entry;
    register unsigned int scan;

    if(MEMBER_B(member,MEMB_FLAGS)&MEMBF_KIND)
        REPORT_NAME_DIAGNOSTIC(MSG_NOT_DATA_MEMBER_CAN_T,MEMBER_W(member,MEMB_NAME));
    scan=list;
    while(scan) {
        if(MINIT_W(scan,MINIT_TARGET)==member) {
            REPORT_NAME_DIAGNOSTIC(MSG_MEMBER_INITIALIZED,MEMBER_W(member,MEMB_NAME));
            SKIP_INITIALIZER_ARGUMENTS();
            return list;
        }
        scan=MINIT_W(scan,MINIT_NEXT);
    }
    expression=MAKE_BINARY_NODE(TOK_DOT,MAKE_SYMBOL_NODE(CTOR_THIS_SYMBOL),
        MAKE_FIELD_REF_NODE(member));
    expression=BUILD_INIT_CALL(expression,MEMBER_W(member,MEMB_TYPE),PARSE_ARGUMENT_LIST(0),0,0);
    entry=ALLOC_INIT_ENTRY(list);
    MINIT_W(entry,MINIT_TARGET)=member;
    MINIT_W(entry,MINIT_EXPR)=expression;
    return entry;
}

/* PARSE_BASE_INITIALIZER: one mem-initializer Base(args) for base entry parameter:
   parses the arguments and adds an entry for the base class to list. A base with
   constructors is initialized by a base-constructor call on this; one without is
   assigned at its subobject address (virtual bases through the virtual base pointer).
   When the class may assign to this (hidden) the result is stored back into this,
   marked with NODEF_SETS_THIS so CHECK_CPP_ASSIGNMENT does not warn. A base initialized
   twice is MSG_BASE_CLASS_INITIALIZED. */
static unsigned int near pascal PARSE_BASE_INITIALIZER(unsigned int parameter,
    unsigned char hidden,unsigned int list)
{
    unsigned int scan;
    unsigned int entry;
    register unsigned int expression;
    register unsigned int type;

    type=BASE_W(parameter,BASE_TYPE);
    for(scan=list;scan;scan=MINIT_W(scan,MINIT_NEXT)) {
        if(MINIT_W(scan,MINIT_TARGET)==type) {
            REPORT_NAME_DIAGNOSTIC(MSG_BASE_CLASS_INITIALIZED,SYM_W(TAG_W(CLASS_BODY(type),TAG_SYMBOL),SYM_NAME));
            SKIP_INITIALIZER_ARGUMENTS();
            return list;
        }
    }
    expression=MAKE_SYMBOL_NODE(CTOR_THIS_SYMBOL);
    if(!((unsigned int)TYPE_B(type,TYPE_ATTRS)&TYPEF_CTOR)) {
        if(BASE_B(parameter,BASE_VIRTUAL))
            expression=BUILD_VBASE_ADDRESS(expression,BASE_W(parameter,BASE_OFFSET),type);
        else
            expression=BUILD_BASE_ADDRESS(expression,BASE_W(parameter,BASE_OFFSET),type);
    }
    expression=BUILD_INIT_CALL(expression,type,PARSE_ARGUMENT_LIST(0),0,1);
    if(hidden && (TYPE_B(type,TYPE_ATTRS)&TYPEF_CTOR)) {
        expression=MAKE_CAST_NODE(MAKE_POINTER_TYPE(CURRENT_CLASS_TYPE,0,0),expression);
        expression=MAKE_BINARY_NODE(TOK_ASSIGN,BUILD_THIS_NODE(CTOR_THIS_SYMBOL),expression);
        EXPR_B(expression,EXPR_NODE_FLAGS)|=NODEF_SETS_THIS;
    }
    entry=ALLOC_INIT_ENTRY(list);
    MINIT_W(entry,MINIT_TARGET)=type;
    MINIT_W(entry,MINIT_EXPR)=expression;
    return entry;
}

/* PARSE_UNNAMED_INITIALIZER: an old-style mem-initializer with no name, (args), which initializes the
   first base class; reports MSG_MULTIPLE_BASE_CLASSES when the class has more than one
   base, else MSG_BASE_INITIALIZATION (probably an anachronism warning). */
static unsigned int near pascal PARSE_UNNAMED_INITIALIZER(unsigned char hidden,
    unsigned int list)
{
    unsigned int result;

    result=PARSE_BASE_INITIALIZER(TAG_W(CLASS_BODY(CURRENT_CLASS_TYPE),TAG_BASES),hidden,list);
    if(BASE_W(TAG_W(CLASS_BODY(CURRENT_CLASS_TYPE),TAG_BASES),BASE_NEXT))
        REPORT_CURRENT_TOKEN(MSG_MULTIPLE_BASE_CLASSES);
    else
        REPORT_CURRENT_TOKEN(MSG_BASE_INITIALIZATION);
    return result;
}

/* PARSE_MEMBER_INITIALIZERS: parses an optional ": init, init ..." list of the
   constructor of CURRENT_CLASS_TYPE, sorting the entries into members, ordinary bases
   and virtual bases, and returns the whole initialization expression: virtual bases
   (guarded by the flag parameter symbol initial), bases, vptr stores, members.
   hidden is the class's assigns-to-this flag. Called here and from INLINEXP.C. */
unsigned int far pascal PARSE_MEMBER_INITIALIZERS(unsigned char hidden,unsigned int initial)
{
    unsigned int name;
    unsigned int member;
    unsigned int type;
    unsigned int parameters;
    unsigned int found;
    unsigned int ordinary;
    unsigned int inherited;
    unsigned int members;
    register unsigned int result;
    register unsigned int symbol;

    members=ordinary=inherited=0;
    parameters=TAG_W(CLASS_BODY(CURRENT_CLASS_TYPE),TAG_BASES);
    result=0;
    if(CURRENT_TOKEN==TOK_COLON) {
        ADVANCE_TOKEN();
        if(CURRENT_TOKEN!=TOK_IDENT && CURRENT_TOKEN!=TOK_LPAREN)
            REPORT_CURRENT_TOKEN(MSG_IDENTIFIER_EXPECTED);
        while(CURRENT_TOKEN==TOK_IDENT || CURRENT_TOKEN==TOK_LPAREN) {
            if(CURRENT_TOKEN==TOK_IDENT) {
                name=CURRENT_TOKEN_VALUE;
                ADVANCE_TOKEN();
                if((member=FIND_MEMBER_BY_NAME(name,CURRENT_CLASS_TYPE))) {
                    members=PARSE_MEMBER_INITIALIZER(member,members);
                    goto next;
                }
                if(!(symbol=LOOKUP_NAME(name))) {
                    REPORT_NAME_DIAGNOSTIC(MSG_UNDEFINED_SYMBOL,name);
                    SKIP_INITIALIZER_ARGUMENTS();
                    goto next;
                }
                type=SYM_W(symbol,SYM_TYPE);
                if(((int)SYM_B(symbol,SYM_STORAGE_CLASS)>>3)!=SC_TAG &&
                    ((int)SYM_B(symbol,SYM_STORAGE_CLASS)>>3)!=SC_TYPEDEF) {
                    REPORT_DIAGNOSTIC(MSG_NOT_MEMBER,(long)NAME_TEXT_COPY(name),
                        (long)FORMAT_TYPE(CURRENT_CLASS_TYPE));
                    SKIP_INITIALIZER_ARGUMENTS();
                    goto next;
                }
                found=CTORBODY(CURRENT_CLASS_TYPE,type);
                if(!found) {
                    REPORT_DIAGNOSTIC(MSG_NOT_BASE_CLASS,(long)NAME_TEXT_COPY(name),
                        (long)FORMAT_TYPE(CURRENT_CLASS_TYPE));
                    SKIP_INITIALIZER_ARGUMENTS();
                    goto next;
                }
                if(BASE_B(found,BASE_VIRTUAL))
                    inherited=PARSE_BASE_INITIALIZER(found,hidden,inherited);
                else
                    ordinary=PARSE_BASE_INITIALIZER(found,hidden,ordinary);
            } else if(!parameters) {
                REPORT_CURRENT_TOKEN(MSG_NO_BASE_CLASS);
                SKIP_INITIALIZER_ARGUMENTS();
            } else
                ordinary=PARSE_UNNAMED_INITIALIZER(hidden,ordinary);
        next:
            ACCEPT_LIST_SEPARATOR(5);
        }
    }
    result=BUILD_VBASE_INITS(initial,inherited);
    result=JOIN_COMMA_EXPR(result,BUILD_BASE_INITS(hidden,ordinary));
    result=JOIN_COMMA_EXPR(result,BUILD_VPTR_INITS(CTOR_THIS_SYMBOL,CURRENT_CLASS_TYPE));
    result=JOIN_COMMA_EXPR(result,BUILD_MEMBER_INITS(members));
    return result;
}

/* COMPILE_CONSTRUCTOR: compiles a constructor body (see the overview for the shape).
   The pieces are built as statement blocks first (allocate: allocate if this is 0;
   skip: jump to begin if this is not 0; leave: return this; finish: the
   initializations) and appended in that order, or, for a class that may assign to this,
   held back and spliced in at insertion only if the body did not assign to this.
   SYMF_CTOR_ASSIGNS_THIS of the constructor (assigns to this) is cleared when it does
   not. CTOR_DTOR_MODE is 1 while compiling. */
void far pascal COMPILE_CONSTRUCTOR(void)
{
#ifdef TC101
    unsigned int insertion;
    unsigned int allocate;
    unsigned int skip;
    unsigned int leave;
    unsigned int initial;
    unsigned int finish;
    unsigned char hidden;
    unsigned int checkpoint;
    register unsigned int expression;
    register unsigned int begin;
#else
    unsigned int allocate;
    unsigned int skip;
    unsigned int leave;
    unsigned int begin;
    unsigned int initial;
    unsigned int finish;
    unsigned char hidden;
    unsigned int checkpoint;
    register unsigned int expression;
    register unsigned int insertion;
#endif

    CTOR_DTOR_MODE=1;
    CTOR_THIS_SYMBOL=FIND_NAME_IN_LIST(THIS_NAME,SCOPE_W(BCC_TREE_LINK,SCOPE_NAMES));
    CTOR_CHECK_THIS_ASSIGN=0;
    hidden=(CLASS_FLAGS_OF(CURRENT_CLASS_TYPE)&TAGF_SIMPLE_BASES)!=0;
    CPP_BODY_END_LABEL=NEW_LABEL_IF_ENABLED();
    initial=FIND_NAME_IN_LIST(VTABLE_PTR_NAME,SCOPE_W(BCC_TREE_LINK,SCOPE_NAMES));
    expression=PARSE_MEMBER_INITIALIZERS(hidden,initial);
    CTOR_THIS_ASSIGNED=0;
    REQUIRE_TOKEN_ELSE_ERROR(TOK_LBRACE,MSG_EXPECTED_216);
    ++BLOCK_NEST_LEVEL;
    expression=SIMPLIFY_EXPRESSION(ANALYZE_AND_DECAY(expression,VOID_TYPE),1);
    begin=NEW_LABEL_IF_ENABLED();
    /* Class may assign to this: keep the initializations packed for
       CHECK_CPP_ASSIGNMENT and mark where the normal sequence would go. */
    if(hidden) {
        checkpoint=EXPR_BANK_MARK();
        PACKED_INIT_EXPR=PACK_EXPR_TREE(expression);
        insertion=NEW_LABEL_IF_ENABLED();
        APPEND_BLOCK_IF_NONZERO(insertion);
        APPEND_BLOCK_IF_NONZERO(begin);
    }
    finish=MAKE_EXPRESSION_BLOCK(hidden?UNPACK_EXPR_TREE(PACKED_INIT_EXPR):expression,NO_SOURCE_LOCATION);
    expression=SIMPLIFY_EXPRESSION(ANALYZE_AND_DECAY(BUILD_THIS_ALLOC_IF_NULL(CTOR_THIS_SYMBOL,CURRENT_CLASS_TYPE),VOID_TYPE),1);
    allocate=MAKE_EXPRESSION_BLOCK(expression,NO_SOURCE_LOCATION);
    expression=CONVERT_CLASS_TO_SCALAR(BUILD_THIS_NODE(CTOR_THIS_SYMBOL));
    skip=MAKE_JUMP_IF_TRUE_BLOCK(SIMPLIFY_EXPRESSION(expression,0),begin,NO_SOURCE_LOCATION);
    leave=MAKE_RETURN_JUMP_BLOCK(BUILD_THIS_NODE(CTOR_THIS_SYMBOL),NO_SOURCE_LOCATION);
    if(hidden)
        CTOR_CHECK_THIS_ASSIGN=1;
    else {
        APPEND_BLOCK_IF_NONZERO(allocate);
        APPEND_BLOCK_IF_NONZERO(skip);
        APPEND_BLOCK_IF_NONZERO(leave);
        APPEND_BLOCK_IF_NONZERO(begin);
#ifdef TC101
        SYM_B(BCC_TREE_SPECIAL,SYM_FUNC_FLAGS)&=0xEF;
#else
        SYM_W(BCC_TREE_SPECIAL,SYM_FUNC_FLAGS)&=0xFFEF;
#endif
        APPEND_BLOCK_IF_NONZERO(finish);
    }
    /* The constructor's own statements, then temporaries' destructors, return this. */
    PARSE_STATEMENT_LIST();
    APPEND_ANALYZED_EXPRESSION(BUILD_TEMP_DESTRUCTORS(SCOPE_W(CURRENT_SCOPE,SCOPE_TEMPS),SCOPE_W(GLOBAL_SCOPE,SCOPE_TEMPS)));
    APPEND_BLOCK_IF_NONZERO(CPP_BODY_END_LABEL);
    APPEND_RETURN_JUMP_BLOCK(BUILD_THIS_NODE(CTOR_THIS_SYMBOL),NO_SOURCE_LOCATION);
    /* No assignment to this was found: put the normal start sequence back in. */
    if(hidden) {
        if(!(int)CTOR_THIS_ASSIGNED) {
            SPLICE_STATEMENT_CHAIN(leave,insertion);
            SPLICE_STATEMENT_CHAIN(skip,insertion);
            SPLICE_STATEMENT_CHAIN(allocate,insertion);
            SPLICE_STATEMENT_CHAIN(finish,begin);
#ifdef TC101
            SYM_B(BCC_TREE_SPECIAL,SYM_FUNC_FLAGS)&=0xEF;
#else
            SYM_W(BCC_TREE_SPECIAL,SYM_FUNC_FLAGS)&=0xFFEF;
#endif
        }
        EXPR_BANK_RESET(checkpoint);
    }
    CTOR_THIS_SYMBOL=0;
    CTOR_CHECK_THIS_ASSIGN=0;
    CODE_UNREACHABLE=1;
    CHECK_UNDEFINED_LABELS();
    CTOR_DTOR_MODE=0;
}

/* COMPILE_DESTRUCTOR: compiles a destructor body (see the overview). CTOR_DTOR_MODE is
   2 while compiling. CTOR_THIS_ASSIGNED, set if the body assigned to this, is passed
   to BUILD_DESTRUCTOR_BODY so the whole tail is then guarded by this != 0. */
void far pascal COMPILE_DESTRUCTOR(void)
{
    unsigned int expression;
    unsigned int member;
    register unsigned int begin;

    REQUIRE_TOKEN_ELSE_ERROR(TOK_LBRACE,MSG_EXPECTED_216);
    ++BLOCK_NEST_LEVEL;
    CTOR_DTOR_MODE=2;
    CPP_BODY_END_LABEL=NEW_LABEL_IF_ENABLED();
    begin=NEW_LABEL_IF_ENABLED();
    CTOR_CHECK_THIS_ASSIGN=(CLASS_FLAGS_OF(CURRENT_CLASS_TYPE)&TAGF_SIMPLE_BASES)!=0;
    PACKED_INIT_EXPR=0;
    CTOR_THIS_ASSIGNED=0;
    CTOR_THIS_SYMBOL=LOOKUP_NAME(THIS_NAME);
    member=LOOKUP_NAME(OPERATOR_DELETE_NAME);
    expression=CONVERT_CLASS_TO_SCALAR(BUILD_THIS_NODE(CTOR_THIS_SYMBOL));
    APPEND_JUMP_IF_FALSE_BLOCK(SIMPLIFY_EXPRESSION(expression,0),begin,NO_SOURCE_LOCATION);
    APPEND_ANALYZED_EXPRESSION(BUILD_VPTR_INITS(CTOR_THIS_SYMBOL,CURRENT_CLASS_TYPE));
    PARSE_STATEMENT_LIST();
    APPEND_BLOCK_IF_NONZERO(CPP_BODY_END_LABEL);
    APPEND_ANALYZED_EXPRESSION(BUILD_TEMP_DESTRUCTORS(SCOPE_W(CURRENT_SCOPE,SCOPE_TEMPS),SCOPE_W(GLOBAL_SCOPE,SCOPE_TEMPS)));
    APPEND_ANALYZED_EXPRESSION(BUILD_DESTRUCTOR_BODY(CURRENT_CLASS_TYPE,CTOR_THIS_SYMBOL,CTOR_THIS_ASSIGNED,member));
    APPEND_BLOCK_IF_NONZERO(begin);
    CHECK_UNDEFINED_LABELS();
    CTOR_DTOR_MODE=0;
}
