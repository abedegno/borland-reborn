/* target: ovr085_C29UNIT */
/* opts: -mm -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* Role: C++ initialization: references, class objects through constructors, constant
   initializers, array element construction, queued initializer expressions. Entry points:
   QUEUE_INIT_EXPR, INIT_REFERENCE, PARSE_OBJECT_INIT, INIT_CLASS_OBJECT,
   DEFINE_SCALAR_INITIALIZER, PARSE_CONST_INITIALIZER, CONSTRUCT_ARRAY_ELEMENTS. Map of all
   sources: docs/SOURCE-MAP.md. */
/* Overview: initializers of C++ declarations, called by the declaration parser
   (parser/INITLIST.C and STMTCPP.C) once a declarator is known. A static object's
   initial value is written straight into its data segment when it is a constant
   (EMIT_CONST_INIT_VALUE after SELECT_SYMBOL_STREAM picks the symbol's segment);
   anything that needs code at run time (constructor calls, non-constant values) is
   reserved as zero bytes (EMIT_ZERO_BYTES, which emits that many zero bytes) and its
   initialization expression is queued by QUEUE_INIT_EXPR: on FILE_INIT_EXPR_QUEUE at
   file scope, from which CPPFINAL.C builds the static initialization function, or on
   LOCAL_INIT_EXPR_LIST inside a function, which STMTCPP.C turns into a comma expression
   at the declaration. Initializations are first analyzed with NO_ERRORS_YET forced to 0
   (only to check them and to see if they are constant), then the flag is put back (and
   stays off if errors occurred). Objects with destructors at file scope get their
   destructor registered on TEMP_DESTRUCTOR_LIST (for the static destructor function).
   The local macros read a field of a record: E an expression node, S a symbol, T a
   type, LINK a tag body; a B in the name reads a byte, an L a long. TOK_LBRACE builds
   an initialization node (EOP_INIT). */
#include <dos.h>
#include "CPPINIT.H"
#include "MSG.H"
#include "TOKEN.H"
#include "POOL.H"
#include "SYMCLASS.H"
#include "VERSION.H"
#ifdef TC101
/* 1.01 keeps the class flags in a byte. */
#define CLASS_FLAGS_OF(t) FAR_B(TAG_BODY_POOL_SEG,CLASS_BODY(t),TAG_CLASS_FLAGS)
#define REGISTER_101 register           /* a variable that only 1.01 keeps in a register */
#else
#define CLASS_FLAGS_OF(t) TAG_W(CLASS_BODY(t),TAG_CLASS_FLAGS)
#define REGISTER_101
#endif
#define T(n,o) AT_W(TYPE_POOL,(unsigned int)(n)+(o))
#define TB(n,o) AT_B(TYPE_POOL,(unsigned int)(n)+(o))
#define TL(n,o) AT_L(TYPE_POOL,(unsigned int)(n)+(o))
#define S(n,o) AT_W(SYMBOL_POOL_SEG,(unsigned int)(n)+(o))
#define SB(n,o) AT_B(SYMBOL_POOL_SEG,(unsigned int)(n)+(o))
#define SL(n,o) AT_L(SYMBOL_POOL_SEG,(unsigned int)(n)+(o))
#define E(n,o) AT_W(EXPR_POOL_SEG,(unsigned int)(n)+(o))
#define EL(n,o) AT_L(EXPR_POOL_SEG,(unsigned int)(n)+(o))
#define LOCATION(n) (*(struct SourceLocation far *)MK_FP(EXPR_POOL_SEG,(unsigned int)(n)+20))

/* QUEUE_INIT_EXPR: packs initialization expression (consumed) into a
   PACKED_EXPR_POOL_SEG record and links it (word 10 of the record) in front of
   FILE_INIT_EXPR_QUEUE outside functions or LOCAL_INIT_EXPR_LIST inside one
   (BCC_TREE_SPECIAL.root is the function being compiled). */
void far pascal QUEUE_INIT_EXPR(register unsigned int expression)
{
    register unsigned int record;
    expression=MAKE_LIST_NODE(expression,0);
    record=PACK_EXPR_TREE(expression);
    FREE_EXPR_TREE(expression);
    if(!BCC_TREE_SPECIAL.root) {
        AT_W(PACKED_EXPR_POOL_SEG,record+10)=FILE_INIT_EXPR_QUEUE;
        FILE_INIT_EXPR_QUEUE=record;
    } else {
        AT_W(PACKED_EXPR_POOL_SEG,record+10)=LOCAL_INIT_EXPR_LIST;
        LOCAL_INIT_EXPR_LIST=record;
    }
}
/* PAD_TO_POSITION: emits zero bytes until the data position *cursor reaches end. */
static void near pascal PAD_TO_POSITION(long end,long far *cursor)
{
    if(*cursor<end) {
        EMIT_ZERO_BYTES((unsigned int)(end-*cursor));
        *cursor=end;
    }
}
/* INIT_REFERENCE: parses "= expression" for reference symbol of reference type type
   and emits or queues the stored address. An lvalue of the referred type is bound
   directly. Otherwise a temporary object of the referred type is created (and linked
   into its name's symbol chain), initialized from the value (MSG_TEMPORARY_USED for a
   reference to non-const), and the reference is bound to it; the temporary's own
   initializer is emitted when constant, else queued. The reference itself is then
   emitted as a constant address or queued as symbol = &object. Array references with
   a different known size are an error. */
void far pascal INIT_REFERENCE(unsigned int symbol,unsigned int type)
{
#ifdef TC101
#define initial_type E(expression,EXPR_TYPE)
#else
    unsigned int initial_type;
#endif
    unsigned int object;
    unsigned int saved_scope;
    unsigned int tree;
    unsigned char saved_parse;
    register unsigned int expression;
    saved_parse=NO_ERRORS_YET;
    ADVANCE_TOKEN();
    tree=PARSE_ASSIGNMENT_EXPR(8);
    NO_ERRORS_YET=0;
    expression=SIMPLIFY_EXPRESSION(ANALYZE_EXPRESSION(COPY_EXPR_TREE(tree),type,0),0);
#ifndef TC101
    initial_type=E(expression,EXPR_TYPE);
#endif
    if(!IS_ASSIGNABLE_TYPE(type,initial_type,0)) {
        if(IS_BIT_FIELD_NODE(expression)==0 && IS_LVALUE(expression) &&
           TYPES_COMPATIBLE(T(type,TYPE_TARGET),initial_type,1))
            goto finish_tree;
        if(IS_LVALUE(expression) && !(TB(T(type,TYPE_TARGET),TYPE_ATTRS)&TYPEF_CONST))
            REPORT_DIAGNOSTIC(MSG_TEMPORARY_USED,SYMBOL_NAME_TEXT(symbol),0L);
        object=CREATE_TEMP_SYMBOL(T(type,TYPE_TARGET),1);
        S(object,SYM_NEXT)=AT_W(NAME_POOL_SEG,S(object,SYM_NAME));
        AT_W(NAME_POOL_SEG,S(object,SYM_NAME))=object;
        if((EXPR_FLAGS[T(T(type,TYPE_TARGET),TYPE_KIND)]&TAG_KIND) &&
           (CLASS_FLAGS_OF(T(type,TYPE_TARGET))&TAGF_ABSTRACT))
            REPORT_DIAGNOSTIC(MSG_CANNOT_CREATE_VARIABLE,(char far *)CLASS_NAME_OF_TYPE(T(type,TYPE_TARGET)),0L);
        expression=MAKE_BINARY_NODE(TOK_LBRACE,MAKE_SYMBOL_NODE(object),expression);
        expression=SIMPLIFY_EXPRESSION(ANALYZE_AND_DECAY(expression,0),0);
        NO_ERRORS_YET=saved_parse && !ERROR_COUNT;
        saved_scope=SELECT_SYMBOL_STREAM(object);
        if(E(expression,EXPR_OP)==EOP_ASSIGN && IS_CONSTANT_INITIALIZER(E(expression,EXPR_RIGHT)))
            EMIT_CONST_INIT_VALUE(E(expression,EXPR_RIGHT));
        else {
            EMIT_ZERO_BYTES((unsigned int)TYPE_SIZE(E(expression,EXPR_TYPE)));
            tree=MAKE_BINARY_NODE(TOK_LBRACE,MAKE_SYMBOL_NODE(object),tree);
            QUEUE_INIT_EXPR(tree);
            FREE_EXPR_TREE(expression);
        }
        SET_STREAM(saved_scope);
        tree=MAKE_SYMBOL_NODE(object);
finish_tree:
        tree=MAKE_UNARY_NODE(TOK_XOR,tree);
        NO_ERRORS_YET=0;
        expression=SIMPLIFY_EXPRESSION(ANALYZE_AND_DECAY(COPY_EXPR_TREE(tree),0),0);
    }
    NO_ERRORS_YET=saved_parse && !ERROR_COUNT;
    saved_scope=SELECT_SYMBOL_STREAM(symbol);
#ifndef TC101                   /* 1.01 does not compare the sizes of arrays */
    if(T(T(type,TYPE_TARGET),TYPE_KIND)==TK_ARRAY && T(initial_type,TYPE_KIND)==TK_ARRAY &&
       TL(T(type,TYPE_TARGET),TYPE_ARRAY_COUNT)!=0L && TL(T(type,TYPE_TARGET),TYPE_ARRAY_COUNT)!=TL(initial_type,TYPE_ARRAY_COUNT))
        REPORT_DIAGNOSTIC(MSG_CANNOT_INITIALIZE,(char far *)FORMAT_TYPE(type),FORMAT_TYPE(initial_type));
#endif
    if(!IS_CONSTANT_INITIALIZER(expression)) {
        tree=MAKE_BINARY_NODE(TOK_LBRACE,MAKE_SYMBOL_NODE(symbol),tree);
        EMIT_ZERO_BYTES((unsigned int)TYPE_SIZE(type));
        QUEUE_INIT_EXPR(tree);
        FREE_EXPR_TREE(expression);
    } else
        EMIT_CONST_INIT_VALUE(CONVERT_EXPR_TO_TYPE(MAKE_POINTER_TYPE(T(type,TYPE_TARGET),T(type,TYPE_KIND),0),expression,0));
    SET_STREAM(saved_scope);
}
#ifdef TC101
#undef initial_type
#endif
#ifdef TC101
extern unsigned int CURRENT_TOKEN_VALUE;
extern unsigned int far pascal TYPE_LOOKUP_FAR(unsigned int);
/* PARSE_OBJECT_INIT: parses the initializer of class object symbol: "(args)" and
   "= X(args)", where X is the object's own class (a constructor call through
   BUILD_INIT_CALL), "= expression" (the same with one argument), or nothing (default
   construction; arrays element by element through INIT_VECTOR_ELEMENTS; arrays cannot
   take arguments, MSG_VECTORS_CLASSES_MUST). The result carries the position where the
   initializer started. */
unsigned int far pascal PARSE_OBJECT_INIT(unsigned int symbol,unsigned int type)
{
    unsigned int named;
    struct SourceLocation location;
    register unsigned int initial;
    register unsigned int expression;
    location.file=CURRENT_TOKEN_RECORD.location.file;
    location.line=CURRENT_TOKEN_RECORD.location.line;
    location.column=CURRENT_TOKEN_RECORD.location.column;
    if(CURRENT_TOKEN==TOK_LPAREN)
        initial=PARSE_ARGUMENT_LIST(0);
    else if(CURRENT_TOKEN==TOK_ASSIGN) {
        ADVANCE_TOKEN();
        if(CURRENT_TOKEN==TOK_IDENT && (named=TYPE_LOOKUP_FAR(CURRENT_TOKEN_VALUE))!=0 &&
           TYPES_COMPATIBLE(named,type,1)) {
            ADVANCE_TOKEN();
            initial=PARSE_ARGUMENT_LIST(0);
        } else
            initial=MAKE_LIST_NODE(PARSE_ASSIGNMENT_EXPR(8),0);
    } else
        initial=0;
    if(T(type,TYPE_KIND)==TK_ARRAY) {
        if(initial)
            expression=REPORT_EXPR_ERROR_PLAIN(MSG_VECTORS_CLASSES_MUST,0);
        else
            expression=INIT_VECTOR_ELEMENTS(MAKE_SYMBOL_NODE(symbol),type);
    } else
        expression=BUILD_INIT_CALL(MAKE_SYMBOL_NODE(symbol),type,initial,0,0);
    LOCATION(expression)=location;
    return expression;
}
#else
/* PARSE_OBJECT_INIT: parses the initializer of class object symbol: "= expression"
   (an initialization node), "(args)" (a constructor call through BUILD_INIT_CALL), or
   nothing (default construction; arrays element by element through
   INIT_VECTOR_ELEMENTS; arrays cannot take arguments, MSG_VECTORS_CLASSES_MUST).
   The result carries the position where the initializer started. */
unsigned int far pascal PARSE_OBJECT_INIT(unsigned int symbol,register unsigned int type)
{
    unsigned int initial;
    struct SourceLocation location;
    register unsigned int expression;
    location.file=CURRENT_TOKEN_RECORD.location.file;
    location.line=CURRENT_TOKEN_RECORD.location.line;
    location.column=CURRENT_TOKEN_RECORD.location.column;
    if(CURRENT_TOKEN==TOK_ASSIGN) {
        ADVANCE_TOKEN();
        expression=MAKE_BINARY_NODE(TOK_LBRACE,MAKE_SYMBOL_NODE(symbol),PARSE_ASSIGNMENT_EXPR(8));
        LOCATION(expression)=location;
        return expression;
    }
    initial=CURRENT_TOKEN==TOK_LPAREN ? PARSE_ARGUMENT_LIST(0) : 0;
    if(T(type,TYPE_KIND)==TK_ARRAY) {
        if(initial)
            expression=REPORT_EXPR_ERROR_PLAIN(MSG_VECTORS_CLASSES_MUST,0);
        else
            expression=INIT_VECTOR_ELEMENTS(MAKE_SYMBOL_NODE(symbol),type);
    } else
        expression=BUILD_INIT_CALL(MAKE_SYMBOL_NODE(symbol),type,initial,0,0);
    LOCATION(expression)=location;
    return expression;
}
#endif
/* INIT_CLASS_OBJECT: initializes class object symbol. "= {" is an aggregate list
   (INIT_DECLARATOR); anything else goes through PARSE_OBJECT_INIT, is checked and
   queued, and a static object's storage is reserved as zeros. At file scope the
   object's destructor is registered for the end of the program. */
void far pascal INIT_CLASS_OBJECT(register unsigned int symbol,REGISTER_20 unsigned int type)
{
    long cursor;
    unsigned int saved_scope;
    REGISTER_101 unsigned int expression;
    unsigned char saved_parse;
    saved_parse=NO_ERRORS_YET;
    if(CURRENT_TOKEN==TOK_ASSIGN && (PEEK_TOKEN(),TOKEN_TYPE.kind)==5) {
        ADVANCE_TOKEN();
        INIT_DECLARATOR(symbol,type);
    } else {
        expression=PARSE_OBJECT_INIT(symbol,type);
        NO_ERRORS_YET=0;
        ANALYZE_AND_DECAY(COPY_EXPR_TREE(expression),VOID_TYPE);
        NO_ERRORS_YET=saved_parse && !ERROR_COUNT;
        QUEUE_INIT_EXPR(expression);
        if((SB(symbol,SYM_STORAGE_CLASS)>>3)!=SC_AUTO) {
            saved_scope=SELECT_SYMBOL_STREAM(symbol);
            cursor=0L;
            PAD_TO_POSITION(TYPE_SIZE(type),&cursor);
            SET_STREAM(saved_scope);
        }
    }
    if(!BCC_TREE_SPECIAL.root)
        TEMP_DESTRUCTOR_LIST=REGISTER_TEMP_DESTRUCTOR(MAKE_SYMBOL_NODE(symbol),type,TEMP_DESTRUCTOR_LIST);
}
/* DEFINE_SCALAR_INITIALIZER: turns symbol into a real variable of type initialized by
   the (non-constant) expression initial: at file scope a static (storage class
   SC_STATIC) with storage in its data segment, inside a function an auto variable
   registered with REGISTER_SYMBOL_VARIABLE; INIT_SCALAR does the initialization. */
void far pascal DEFINE_SCALAR_INITIALIZER(register unsigned int symbol,REGISTER_20 unsigned int type,unsigned int initial)
{
    long cursor;
    REGISTER_101 unsigned int saved_scope;
    cursor=0L;
    saved_scope=0;
    S(symbol,SYM_STORAGE)=0;
    SB(symbol,SYM_FLAGS)|=(SFLAG_INITIALIZED|SFLAG_DEFINED);
    S(symbol,SYM_TYPE)=type;
    if(!BCC_TREE_SPECIAL.root) {
        SB(symbol,SYM_STORAGE_CLASS)=(SB(symbol,SYM_STORAGE_CLASS)&7)|0x18;
        PREPARE_SYMBOL(symbol);
        saved_scope=SELECT_SYMBOL_STREAM(symbol);
    } else {
        SB(symbol,SYM_STORAGE_CLASS)=(SB(symbol,SYM_STORAGE_CLASS)&7)|0x28;
        REGISTER_SYMBOL_VARIABLE(symbol);
    }
    INIT_SCALAR(symbol,type,&cursor,initial);
    if(!BCC_TREE_SPECIAL.root)
        SET_STREAM(saved_scope);
}
/* PARSE_CONST_INITIALIZER: initializer of a const scalar. A value known at compile time
   is stored in the symbol itself (SYM_CONST_VALUE: a long, or the 10-byte real) so uses
   fold to the constant (RESOLVE_SYMBOL_NODE in CPPCAST.C does that for SC_ENUM_CONST,
   probably set by the caller); otherwise the symbol becomes an ordinary initialized
   variable (DEFINE_SCALAR_INITIALIZER). An incompatible or non-arithmetic constant is
   reported and the symbol's type cleared. */
void far pascal PARSE_CONST_INITIALIZER(register unsigned int symbol,unsigned int type)
{
    register unsigned int expression;
    expression=ANALYZE_AND_DECAY(PARSE_ASSIGNMENT_EXPR(8),type);
    if(!IS_LINK_TIME_CONSTANT(expression))
        DEFINE_SCALAR_INITIALIZER(symbol,type,expression);
    else {
        expression=NULL_CONSTANT_TO_POINTER(type,expression);
        if(IS_ASSIGNABLE_TYPE(type,E(expression,EXPR_TYPE),NOT_ANSI_FLAG))
            expression=SIMPLIFY_EXPRESSION(CONVERT_EXPR_TO_TYPE(type,expression,0),0);
        else
            expression=REPORT_EXPR_ERROR(MSG_CANNOT_INITIALIZE,(char far *)FORMAT_TYPE(E(expression,EXPR_TYPE)),FORMAT_TYPE(type),expression);
        if(E(expression,EXPR_OP)==EOP_CONST) {
            SL(symbol,SYM_CONST_VALUE)=EL(expression,EXPR_VALUE);
store_type:
            S(symbol,SYM_TYPE)=type;
        } else if(E(expression,EXPR_OP)==EOP_REAL_CONST) {
            RTL_MEMMOVE(MK_FP(SYMBOL_POOL_SEG,symbol+SYM_STORAGE),MK_FP(EXPR_POOL_SEG,expression+EXPR_LEFT),10);
            S(symbol,SYM_TYPE)=type;
        } else {
            expression=REPORT_EXPR_ERROR_PLAIN(MSG_ILLEGAL_INITIALIZATION,expression);
            S(symbol,SYM_TYPE)=0;
            SL(symbol,SYM_CONST_VALUE)=0L;
        }
        FREE_EXPR_TREE(expression);
    }
}
/* CONSTRUCT_ARRAY_ELEMENTS: inside an aggregate initializer, the remaining count
   elements of class type (from position *cursor of array symbol) are default
   constructed: queues a call of VECTOR_NEW_SYMBOL (VECTOR_VNEW_SYMBOL with virtual
   bases) with the address, element size, element count, mode and the default
   constructor, and pads a static array's storage up to the end. forbidden reports
   MSG_ARRAY_SIZE_TOO_LARGE instead. */
void far pascal CONSTRUCT_ARRAY_ELEMENTS(long count,REGISTER_20 unsigned int symbol,register unsigned int type,
    long far *cursor,unsigned char forbidden,unsigned char unused)
{
    REGISTER_101 unsigned int constructor;
    unsigned int target;
    unsigned int expression;
    unsigned int owner_type;
    if(forbidden) {
        REPORT_CURRENT_TOKEN(MSG_ARRAY_SIZE_TOO_LARGE);
        return;
    }
    while(T(type,TYPE_KIND)==TK_ARRAY) {
        count*=TL(type,TYPE_ARRAY_COUNT);
        type=T(type,TYPE_TARGET);
    }
    constructor=FIND_DEFAULT_CTOR(type,1);
    if(!constructor) {
        REPORT_DIAGNOSTIC(MSG_CANNOT_FIND_INITIALIZE_225,(char far *)FORMAT_SPECIAL_MEMBER(NAME_CONSTRUCTOR,0,type),0L);
        return;
    }
    target=MAKE_SYMBOL_NODE(symbol);
    E(target,EXPR_RIGHT)+=(unsigned int)*cursor;
    owner_type=(CLASS_FLAGS_OF(type)&TAGF_VIRTUAL_BASES)?VECTOR_VNEW_SYMBOL:VECTOR_NEW_SYMBOL;
    expression=MAKE_CALL_NODE(
        MAKE_SYMBOL_NODE(owner_type),
        MAKE_CAST_NODE(FAR_VOID_PTR_TYPE,MAKE_UNARY_NODE(TOK_XOR,target)),
        MAKE_INT_CONSTANT(SIZE_T_TYPE,TYPE_SIZE(type)),
        MAKE_INT_CONSTANT(INT_TYPE,count),
        MAKE_INT_CONSTANT(INT_TYPE,(long)(int)DESTRUCTOR_CALL_FLAGS(type,constructor)),
        MAKE_UNARY_NODE(TOK_XOR,MAKE_SYMBOL_NODE(constructor)));
    QUEUE_INIT_EXPR(expression);
    if((SB(symbol,SYM_STORAGE_CLASS)>>3)!=SC_AUTO)
        PAD_TO_POSITION(*cursor+count*TYPE_SIZE(type),cursor);
}
