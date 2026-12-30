/* target: ovr072_C16UNIT */
/* opts: -mm -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* opts101: -a -mm -G- -O -Z -p -Y -y */
/* Role: parser (C++ mode): declarations: declaration specifiers, pointer/array/function
   declarators, type modifiers, struct/union/class and enum specifiers, tags, cv-qualifiers.
   Entry points: PARSE_POINTER_DECLARATOR, PARSE_FUNCTION_DECLARATOR, PARSE_TYPE_MODIFIERS,
   PARSE_DECLARATOR, NEW_RECORD_TYPE, ADD_CV_QUALIFIERS, STRIP_CV_QUALIFIERS,
   PARSE_DECL_SPECIFIERS. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: declaration specifiers and declarators for the C++ front end
   (also used for C when CPP_MODE, the C++ language flag, is
   clear).  PARSE_DECL_SPECIFIERS reads the specifiers of a declaration
   (storage class, friend, virtual, inline, type keywords, a typedef name,
   a struct/union/class/enum specifier) and returns the base type;
   PARSE_DECLARATOR then reads one declarator and returns the full type
   and the declared name.  Unlike the C front end (CDECLR.C), declarators
   are built directly as type records: pointer, array and function types
   are created from the outside in with the innermost slot left open, and
   ATTACH_DECLARATOR_BASE fills it with the base type at the end.
   Modifiers travel in a struct DeclAttributes of three bytes: the calling convention
   (CC_), the distance or segment (DIST_) and the other modifiers (MOD_). In TYPE_ATTRS,
   TYPEF_REFERENCE also marks an array
   with a runtime bound, TYPEF_FAR_ARRAY an
   old-style function, and 0x80 a distance given explicitly; 0x80 in TYPE_PTR_MODE marks
   a pointer that is not attached to its target yet. In TAG_CLASS_FLAGS, 0x20 means
   declared with "class" and 0x200 that the definition had errors. The macros T, TB and
   CL read a field of a type record and of a class body record. */
#ifdef TC101      /* 1.01: no scratch parameter */
#define TYPE_PATH_FAR(type,mode,owner,spec,scratch) TYPE_PATH_FAR(type,mode,owner,spec)
#endif
#include <dos.h>
#include "DECLSPEC.H"
#include "SYMCLASS.H"
#include "MSG.H"
#include "TOKEN.H"
#include "POOL.H"
#include "IDE.H"
#define T(n,o) AT_W(TYPE_POOL,(unsigned int)(n)+(o))
#define TB(n,o) AT_B(TYPE_POOL,(unsigned int)(n)+(o))
#define S(n,o) AT_W(SYMBOL_POOL_SEG,(unsigned int)(n)+(o))
#define SB(n,o) AT_B(SYMBOL_POOL_SEG,(unsigned int)(n)+(o))
#define C(n,o) AT_W(TAG_BODY_POOL_SEG,(unsigned int)(n)+(o))
#define CL(n,o) C(CLASS_BODY(n),(o))
#ifdef TC101      /* 1.01 has a byte of class flags */
#define CLASS_FLAGS(n) AT_B(TAG_BODY_POOL_SEG,(n)+TAG_CLASS_FLAGS)
#else
#define CLASS_FLAGS(n) CL(n,TAG_CLASS_FLAGS)
#endif
#define A(n,o) AT_W(FORMAL_POOL_SEG,(unsigned int)(n)+(o))
#define AB(n,o) AT_B(FORMAL_POOL_SEG,(unsigned int)(n)+(o))
#define E(n,o) AT_W(EXPR_POOL_SEG,(unsigned int)(n)+(o))
#define NW(n,o) AT_W(SCOPE_POOL_SEG,(unsigned int)(n)+(o))
#define LINK(n,o) AT_W(NAME_POOL_SEG,(unsigned int)(n)+(o))
#ifdef TC101
#define ARRAY_ELEMENT(n) T(n,TYPE_TARGET)
#define FUNCTION_RESULT(n) T(n,TYPE_TARGET)
#else
#define ARRAY_ELEMENT(n) (((struct ArrayTypeView far *)MK_FP(TYPE_POOL,(n)))->element)
#define FUNCTION_RESULT(n) (((struct FunctionTypeView far *)MK_FP(TYPE_POOL,(n)))->result)
#endif
#ifdef TC101      /* 1.01 does not look for an equal type */
#define FIND_EQUIVALENT_TYPE(type) (type)
#endif
#define TOKEN (*(struct TokenRecord near *)&CURRENT_TOKEN_RECORD)
#ifdef TC101      /* 1.01: two bytes less */
struct ClassContext { unsigned char bytes[42]; };
#define DeclContext ClassContext
#endif
#define CONTEXT (*(struct DeclContext near *)&STRUCT_BODY_TYPE)
#define CTXW(o) (*(unsigned int near *)(CONTEXT.bytes+(o)))
#define CTXB(o) (*(unsigned char near *)(CONTEXT.bytes+(o)))

/* PARSE_OLD_STYLE_PARAMS: reads an old-style identifier list "f(a, b, c)" up to ')' and
   returns it as FORMAL records with names only (types come later, in
   PARSE_KR_PARAMETERS). A repeated name is reported. */
static unsigned int near pascal PARSE_OLD_STYLE_PARAMS(void)
{
    unsigned int tail;
    unsigned int head;
    register unsigned int node;
    register unsigned int next;
    tail=0;
    head=0;
    while(CURRENT_TOKEN==TOK_IDENT) {
        next=ALLOC_FORMAL_RECORD();
        A(next,FORMAL_NAME)=CURRENT_TOKEN_VALUE;
        if(!tail)
            head=next;
        else
            A(tail,FORMAL_NEXT)=next;
        tail=next;
        node=head;
        while(A(node,FORMAL_NAME)!=CURRENT_TOKEN_VALUE)
            node=A(node,FORMAL_NEXT);
        if(node!=tail)
            REPORT_DIAGNOSTIC(MSG_MULTIPLE_DECLARATION,NAME_TEXT_COPY(A(node,FORMAL_NAME)),0L);
        ADVANCE_TOKEN();
        if(CURRENT_TOKEN!=TOK_RPAREN) {
            if(CURRENT_TOKEN==TOK_COMMA) {
                while(CURRENT_TOKEN==TOK_COMMA) {
                    ADVANCE_TOKEN();
                    if(CURRENT_TOKEN==TOK_RPAREN || CURRENT_TOKEN==TOK_COMMA)
                        REPORT_CURRENT_TOKEN(MSG_IDENTIFIER_EXPECTED);
                }
            } else {
                REPORT_CURRENT_TOKEN(MSG_EXPECTED_202);
                IN_ERROR_RECOVERY=1;
            }
        }
    }
    if(CURRENT_TOKEN!=TOK_RPAREN) {
        REPORT_CURRENT_TOKEN(MSG_EXPECTED_233);
        IN_ERROR_RECOVERY=1;
        SKIP_TO_SYNC_TOKEN(TOK_RPAREN);
    }
    if(CURRENT_TOKEN==TOK_RPAREN)
        ADVANCE_TOKEN();
    return head;
}
/* IS_VOID_PARAM_LIST: nonzero if the current token is void or a typedef name for void
   (the caller then checks that ')' follows, for "f(void)"). */
static unsigned char near pascal IS_VOID_PARAM_LIST(void)
{
    return CURRENT_TOKEN==TOK_VOID ||
        (CURRENT_TOKEN==TOK_IDENT && T(TYPE_LOOKUP_FAR(CURRENT_TOKEN_VALUE),TYPE_KIND)==TK_VOID);
}
/* PARSE_PARAM_LIST: parses a prototype parameter list up to and including ')'. *head
   receives the FORMAL list (type, name, register flag, and in C++ a default argument
   checked against the type and stored packed), *variadic 1 if it ends in "...". The
   parameters are parsed in a scope of their own (PARAM_LIST_DEPTH counts nesting; a
   struct first declared inside a parameter list is reported). Arrays and functions
   become pointers. */
static void near pascal PARSE_PARAM_LIST(unsigned int far *head,unsigned char far *variadic)
{
    unsigned int tail;
    unsigned int kind;
    unsigned int type;
    unsigned int name;
    unsigned int expression;
    unsigned int member;
    unsigned int scope;
    struct DeclAttributes spec;
#ifndef TC101
    struct DeclAttributes scratch;
#endif
    unsigned char named;
    unsigned char modifier1;
    unsigned char modifier2;
    unsigned int saved;
    unsigned int context;
#ifdef TC101
    unsigned int defaults;          /* 1 after a default argument, 2 after the message */
#endif
    register unsigned int parameter;
    register unsigned int result;
    saved=PARAM_SCOPE_MARK;
    context=ALLOC_SCOPE();
    NW(context,SCOPE_PARENT)=CURRENT_SCOPE;
    CURRENT_SCOPE=context;
    ++PARAM_LIST_DEPTH;
    *variadic=0;
    *head=0;
    tail=0;
#ifdef TC101
    defaults=0;
#endif
    if(IS_VOID_PARAM_LIST()) {
        PEEK_TOKEN();
        if(TOKEN_TYPE==TOK_RPAREN) {
            ADVANCE_TOKEN();
            goto parameters_done;
        }
    }
    while(TOKEN_IS_TYPE_START(&TOKEN) && (PEEK_TOKEN(),TOKEN_TYPE)!=TOK_SCOPE) {
        parameter=ALLOC_FORMAL_RECORD();
        type=INT_TYPE;
        PARSE_DECL_SPECIFIERS(0,&kind,&modifier1,&modifier2,&type,&spec,&named);
        if((kind!=TOK_NONE && kind!=TOK_REGISTER) || modifier1 || modifier2)
            REPORT_CURRENT_TOKEN(MSG_REGISTER_ONLY_STORAGE);
#ifdef TC101       /* 1.01: one set of modifiers */
        PARSE_DECLARATOR(type,1,&type,&name,&member,&scope,&spec);
#else
        PARSE_DECLARATOR(type,1,&type,&name,&member,&scope,&spec,&scratch);
#endif
        if(T(type,TYPE_KIND)==TK_FUNCTION)
            type=MAKE_POINTER_TYPE(type,0,0);
        else if(T(type,TYPE_KIND)==TK_ARRAY)
            type=MAKE_POINTER_TYPE(T(type,TYPE_TARGET),(TB(type,TYPE_ATTRS)&TYPEF_FAR_ARRAY)?0x10:0,0);
        if(CPP_MODE && (EXPR_FLAGS[T(type,TYPE_KIND)]&TAG_KIND) &&
            (CLASS_FLAGS(type)&TAGF_ABSTRACT))
            REPORT_DIAGNOSTIC(MSG_CANNOT_CREATE_VARIABLE,(char far *)CLASS_NAME_OF_TYPE(type),0L);
        A(parameter,FORMAL_TYPE)=type;
        A(parameter,FORMAL_NAME)=name;
        if(name) {
            if(member)
                REPORT_CURRENT_TOKEN(MSG_NEED_IDENTIFIER);
            if(scope)
                REPORT_CURRENT_TOKEN(MSG_IDENTIFIER_CANNOT_HAVE);
#ifdef TC101
            if(spec.convention || spec.distance || spec.flags)
                REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
#endif
        }
#ifdef TC101       /* 1.01 packs the converted argument, and all after the first need one, too */
        if(CPP_MODE && CURRENT_TOKEN==TOK_ASSIGN) {
            ADVANCE_TOKEN();
            if(!defaults)
                ++defaults;
            result=ANALYZE_AND_DECAY(PARSE_ASSIGNMENT_EXPR(TOK_RPAREN),type);
            result=NULL_CONSTANT_TO_POINTER(type,result);
            if(CANNOT_CONVERT_TYPES(type,E(result,EXPR_TYPE)))
                result=REPORT_EXPR_ERROR(MSG_CANNOT_INITIALIZE,FORMAT_TYPE(type),FORMAT_TYPE(E(result,EXPR_TYPE)),result);
            A(parameter,FORMAL_DEFAULT_ARG)=PACK_EXPR_TREE(result);
            FREE_EXPR_TREE(result);
        } else if(defaults==1) {
            REPORT_CURRENT_TOKEN(MSG_DEFAULT_VALUE_MISSING);
            ++defaults;         /* once is enough */
        }
#else
        if(CPP_MODE && CURRENT_TOKEN==TOK_ASSIGN) {
            ADVANCE_TOKEN();
            expression=PARSE_ASSIGNMENT_EXPR(TOK_RPAREN);
            result=ANALYZE_AND_DECAY(COPY_EXPR_TREE(expression),type);
            result=NULL_CONSTANT_TO_POINTER(type,result);
            if(CANNOT_CONVERT_TYPES(type,E(result,EXPR_TYPE)))
                result=REPORT_EXPR_ERROR(MSG_CANNOT_INITIALIZE,FORMAT_TYPE(type),FORMAT_TYPE(E(result,EXPR_TYPE)),result);
            FREE_EXPR_TREE(result);
            A(parameter,FORMAL_DEFAULT_ARG)=PACK_EXPR_TREE(expression);
            FREE_EXPR_TREE(expression);
        }
#endif
        AB(parameter,FORMAL_IS_REGISTER)=kind==TOK_REGISTER;
        A(parameter,FORMAL_NEXT)=0;
        if(!tail)
            *head=parameter;
        else
            A(tail,FORMAL_NEXT)=parameter;
        tail=parameter;
        if(A(parameter,FORMAL_NAME)) {
            parameter=*head;
            while(A(parameter,FORMAL_NAME)!=name)
                parameter=A(parameter,FORMAL_NEXT);
            if(parameter!=tail)
                REPORT_NAME_DIAGNOSTIC(MSG_MULTIPLE_DECLARATION,name);
        }
        if(CURRENT_TOKEN!=TOK_RPAREN && (CURRENT_TOKEN!=TOK_ELLIPSIS || !CPP_MODE)) {
            if(CURRENT_TOKEN==TOK_COMMA) {
                ADVANCE_TOKEN();
#ifdef TC101
                if(CURRENT_TOKEN==TOK_RPAREN) {
                    REPORT_CURRENT_TOKEN(MSG_DECLARATION_WAS);
                    (void)0;    /* match: keeps this report apart from the next one */
                }
#else
                if(CURRENT_TOKEN==TOK_RPAREN)
                    REPORT_CURRENT_TOKEN(MSG_DECLARATION_WAS);
#endif
            } else if(TOKEN_IS_TYPE_START(&TOKEN))
                REPORT_CURRENT_TOKEN(MSG_EXPECTED_202);
            else if(CURRENT_TOKEN!=TOK_ELLIPSIS) {
                REPORT_CURRENT_TOKEN(MSG_EXPECTED_233);
                IN_ERROR_RECOVERY=1;
                SKIP_TO_SYNC_TOKEN(TOK_RPAREN);
            }
        }
    }
    A(tail,FORMAL_NEXT)=0;
parameters_done:
    if(CURRENT_TOKEN==TOK_ELLIPSIS) {
        *variadic=1;
        ADVANCE_TOKEN();
    }
    if(CURRENT_TOKEN!=TOK_RPAREN) {
        REPORT_CURRENT_TOKEN(MSG_EXPECTED_233);
        IN_ERROR_RECOVERY=1;
        SKIP_TO_SYNC_TOKEN(TOK_RPAREN);
    }
    if(CURRENT_TOKEN==TOK_RPAREN)
        ADVANCE_TOKEN();
    --PARAM_LIST_DEPTH;
    CURRENT_SCOPE=NW(CURRENT_SCOPE,SCOPE_PARENT);
    PARAM_SCOPE_MARK_AUX=0;
    PARAM_SCOPE_MARK=saved;
}
/* PARSE_POINTER_DECLARATOR: at '*' or '&': returns a pointer (or, for '&' in C++,
   reference) type to type. The pointer kind comes from the modifier in spec (near, far,
   huge, _seg, a segment register) or, by default, from the memory model (MODEL_FAR_DATA
   for data, MODEL_FAR_CODE or the function's own distance for code). A string literal
   after '*' names a based pointer's base (FLUSH_PENDING_POOL). const and volatile after
   it qualify the pointer. Pointers to references are errors. */
unsigned int far pascal PARSE_POINTER_DECLARATOR(register unsigned int type,struct DeclAttributes spec)
{
    unsigned int kind;
    unsigned int model;
    unsigned char special;
    register unsigned int result;
    special=0;
#ifndef TC101
    if((EXPR_FLAGS[T(type,TYPE_KIND)]&POINTER_KIND) && (TB(type,TYPE_PTR_MODE)&0x80))
        type=FIND_EQUIVALENT_TYPE(type);
#endif
    model=T(type,TYPE_KIND)==TK_FUNCTION?2:4;
    switch(spec.distance) {
    case DIST_ES:case DIST_CS:case DIST_SS:case DIST_DS:case 5:case 6:case DIST_MEMBER:
        model=spec.distance;
        kind=TK_NEAR_PTR;
        break;
    case DIST_FAR:
        special=1;
        model=0;
        kind=TK_FAR_PTR;
        break;
    case DIST_SEG:
        model=0;
        kind=TK_SEG_PTR;
        break;
    case DIST_HUGE:
        special=1;
        model=0;
        kind=TK_HUGE_PTR;
        break;
    case DIST_NEAR:
        special=1;
        kind=TK_NEAR_PTR;
        break;
    case 0:
        if(T(type,TYPE_KIND)==TK_FUNCTION) {
            unsigned int flags;
            flags=TB(type,TYPE_FUNC_FLAGS);
            kind=(MODEL_FAR_CODE || (flags&FUNCF_FAR))?TK_FAR_PTR:TK_NEAR_PTR;
#ifdef TC101
            (void)0;            /* match: keeps the two choices apart */
#endif
        } else
            kind=MODEL_FAR_DATA?TK_FAR_PTR:TK_NEAR_PTR;
    }
    result=CREATE_TYPE(kind);
    if((EXPR_FLAGS[T(type,TYPE_KIND)]&POINTER_KIND) && (TB(type,TYPE_ATTRS)&TYPEF_REFERENCE))
        REPORT_CURRENT_TOKEN(MSG_CANNOT_DEFINE_POINTER);
    if(CURRENT_TOKEN==TOK_AMPERSAND) {
        if(!CPP_MODE)
            REPORT_CURRENT_TOKEN(MSG_ONLY_ALLOWED_C);
        else {
            TB(result,TYPE_ATTRS)|=TYPEF_REFERENCE;
            if(T(type,TYPE_KIND)==TK_VOID)
                REPORT_WARNING(MSG_VOID_NOT_VALID_TYPE);
        }
    }
    if(special)
        TB(result,TYPE_ATTRS)|=0x80;
    T(result,TYPE_TARGET)=type;
    T(result,TYPE_PTR_BASE)=0;
#ifdef TC101
    TB(result,TYPE_PTR_MODE)=(unsigned char)model;
#else
    TB(result,TYPE_PTR_MODE)=(unsigned char)model|0x80;     /* 0x80: not attached yet */
#endif
    T(result,TYPE_CALL_CONV)=0;
    ADVANCE_TOKEN();
    if(CURRENT_TOKEN==TOK_STRING) {
        if(kind==TK_NEAR_PTR) {
            T(result,TYPE_PTR_BASE)=FLUSH_PENDING_POOL();
            STRING_TOKEN_PENDING=0;
        }
        ADVANCE_TOKEN();
    }
    if(CURRENT_TOKEN==TOK_CONST || CURRENT_TOKEN==TOK_VOLATILE) {
        while(CURRENT_TOKEN==TOK_CONST || CURRENT_TOKEN==TOK_VOLATILE) {
            if(CURRENT_TOKEN==TOK_CONST) {
                if(TB(result,TYPE_ATTRS)&TYPEF_CONST)
                    REPORT_CURRENT_TOKEN(MSG_HAS_ALREADY_BEEN);
                TB(result,TYPE_ATTRS)|=TYPEF_CONST;
            } else {
                if(TB(result,TYPE_ATTRS)&TYPEF_VOLATILE)
                    REPORT_CURRENT_TOKEN(MSG_HAS_ALREADY_BEEN);
                TB(result,TYPE_ATTRS)|=TYPEF_VOLATILE;
            }
            ADVANCE_TOKEN();
        }
    }
    return result;
}
/* PARSE_ARRAY_DECLARATOR: at '[': returns an array type. runtime nonzero (in a new
   expression) allows a non-constant bound, kept as an expression with TYPEF_REFERENCE;
   otherwise the bound must be a positive constant (zero is allowed in C). Further [] or
   () suffixes are parsed first, as they bind to the element. huge marks the array far
   (TYPEF_FAR_ARRAY); TYPEF_CTOR and TYPEF_DTOR are copied from the element type. */
static unsigned int near pascal PARSE_ARRAY_DECLARATOR(unsigned char runtime,
    register unsigned int type,struct DeclAttributes spec)
{
    long count;
    unsigned char expression_bound;
    unsigned int expression;
#ifdef TC101
    register unsigned int result;
#else
    unsigned int result;
#endif
    if((EXPR_FLAGS[T(type,TYPE_KIND)]&POINTER_KIND) && (TB(type,TYPE_ATTRS)&TYPEF_REFERENCE))
        REPORT_CURRENT_TOKEN(MSG_ARRAY_REFERENCES_NOT);
    ADVANCE_TOKEN();
    expression_bound=0;
    if(CURRENT_TOKEN==TOK_RBRACKET)
        count=0L;
    else if(runtime) {
        expression=PARSE_ASSIGNMENT_EXPR(TOK_RBRACKET);
        expression_bound=1;
    } else {
        PARSE_CONSTANT_EXPR_VALUE(TOK_RBRACKET,&count);
        if(count<0L || (count==0L && CPP_MODE)) {
            REPORT_CURRENT_TOKEN(MSG_ARRAY_MUST_HAVE_LEAST);
            count=1L;
        }
    }
    if(CURRENT_TOKEN==TOK_RBRACKET)
        ADVANCE_TOKEN();
    else
        REPORT_DIAGNOSTIC(MSG_MISSING,STR_ARRAY_BOUNDS,0L);
    if(CURRENT_TOKEN==TOK_LBRACKET)
        type=PARSE_ARRAY_DECLARATOR(0,type,spec);
    else if(CURRENT_TOKEN==TOK_LPAREN && !runtime)
        type=PARSE_FUNCTION_DECLARATOR(type,spec);
    result=CREATE_TYPE(TK_ARRAY);
    T(result,TYPE_TARGET)=type;
    if(expression_bound) {
        TB(result,TYPE_ATTRS)|=TYPEF_REFERENCE;
        T(result,TYPE_DIM_EXPR)=expression;
        TYPE_L(result,TYPE_PARAMS)=0;
    } else
        *(long far *)MK_FP(TYPE_POOL,result+TYPE_PARAMS)=count;
    if(spec.distance==DIST_HUGE)
        TB(result,TYPE_ATTRS)|=TYPEF_FAR_ARRAY;
    if(TB(type,TYPE_ATTRS)&TYPEF_CTOR)
        TB(result,TYPE_ATTRS)|=TYPEF_CTOR;
    if(TB(type,TYPE_ATTRS)&TYPEF_DTOR)
        TB(result,TYPE_ATTRS)|=TYPEF_DTOR;
    return result;
}
/* PARSE_FUNCTION_DECLARATOR: at '(': returns a function type with its parameter list.
   "()" is an unprototyped function in C but an empty list in C++; an identifier list is
   old style (attribute 0x40, a warning in C++). The function's distance comes from spec
   or the memory model (FUNCF_NEAR, FUNCF_FAR, 3 huge; interrupt functions are far), its
   calling convention from spec or DEFAULT_CALL_CONVENTION. In C++ trailing const or
   volatile qualify a member function. */
unsigned int far pascal PARSE_FUNCTION_DECLARATOR(register unsigned int type,struct DeclAttributes spec)
{
    unsigned int parameters;
    unsigned char variadic;
    unsigned char unspecified;
    unsigned char old_style;
    unsigned int flags;
    register unsigned int result;
    ADVANCE_TOKEN();
    parameters=0;
    variadic=0;
    unspecified=0;
    old_style=0;
    if(CPP_MODE && CURRENT_TOKEN==TOK_ELLIPSIS) {
        PEEK_TOKEN();
        if(TOKEN_TYPE==TOK_RPAREN) {
            ADVANCE_TOKEN();
            ADVANCE_TOKEN();
            variadic=1;
            goto parameters_done;
        }
    }
    if(!CPP_MODE && CURRENT_TOKEN==TOK_RPAREN) {
        unspecified=1;
        ADVANCE_TOKEN();
    } else if(CURRENT_TOKEN==TOK_IDENT && !TYPE_LOOKUP_FAR(CURRENT_TOKEN_VALUE)) {
        if(CPP_MODE)
            REPORT_CURRENT_TOKEN(MSG_STYLE_FUNCTION);
        parameters=PARSE_OLD_STYLE_PARAMS();
        old_style=1;
    } else
        PARSE_PARAM_LIST(&parameters,&variadic);
parameters_done:
    if(CURRENT_TOKEN==TOK_LBRACKET)
        type=PARSE_ARRAY_DECLARATOR(0,type,spec);
    else if(CURRENT_TOKEN==TOK_LPAREN)
        type=PARSE_FUNCTION_DECLARATOR(type,spec);
    result=CREATE_TYPE(TK_FUNCTION);
    T(result,TYPE_TARGET)=type;
    T(result,TYPE_PARAMS)=parameters;
    flags=spec.flags;
    switch(spec.distance) {
    case 0:
#ifndef TC101
    case DIST_MEMBER:
#endif
        if(OPTION_MEMORY_MODEL==MM_HUGE)
            flags|=3;
        else
            flags|=MODEL_FAR_CODE?FUNCF_FAR:FUNCF_NEAR;
        break;
    case DIST_NEAR:
        flags|=FUNCF_NEAR;
        TB(result,TYPE_ATTRS)|=0x80;
        break;
    case DIST_FAR:
        flags|=1;
        TB(result,TYPE_ATTRS)|=0x80;
        break;
    case DIST_HUGE:
        flags|=3;
        TB(result,TYPE_ATTRS)|=0x80;
        break;
    }
    TB(result,TYPE_CALL_CONV)=spec.convention?spec.convention:DEFAULT_CALL_CONVENTION;
    if(spec.convention==CC_INTERRUPT) {
        flags&=~FUNCF_NEAR;
        flags|=3;
    }
    if(unspecified)
        flags|=FUNCF_NO_PROTOTYPE;
    if(old_style)
        TB(result,TYPE_ATTRS)|=TYPEF_FAR_ARRAY;
    if(variadic)
        flags|=FUNCF_ELLIPSIS;
    if(CPP_MODE) {
        while(CURRENT_TOKEN==TOK_CONST || CURRENT_TOKEN==TOK_VOLATILE) {
            TB(result,TYPE_ATTRS)|=CURRENT_TOKEN==TOK_CONST?TYPEF_CONST:TYPEF_VOLATILE;
            ADVANCE_TOKEN();
        }
    }
    TB(result,TYPE_FUNC_FLAGS)=flags;
    return result;
}
/* ATTACH_DECLARATOR_BASE: walks to the innermost type of the declarator chain and makes
   base its target, then applies the rules that depend on the base: pointers to members
   (base with a member class) become near pointers with mode TO_MEMBER, a pointer's
   explicit distance is moved onto a function base and the pointer kind adjusted to the
   function's distance, an array's size above 64K makes it a far array, and so on.
   Returns the outermost type (base itself when declarator is 0). */
static unsigned int near pascal ATTACH_DECLARATOR_BASE(register unsigned int declarator,
    register unsigned int base)
{
    unsigned int next;
    unsigned int result;
    if(!declarator)
        return base;
#ifndef TC101
    base=FIND_EQUIVALENT_TYPE(base);
#endif
    result=declarator;
    do {
        switch(T(declarator,TYPE_KIND)) {
        case TK_NEAR_PTR:case TK_SEG_PTR:case TK_FAR_PTR:case TK_HUGE_PTR:
            next=T(declarator,TYPE_TARGET);
#ifndef TC101
            TB(declarator,TYPE_PTR_MODE)&=0x7F;
#endif
            break;
        case TK_ARRAY:
            next=ARRAY_ELEMENT(declarator);
            break;
        case TK_FUNCTION:
            next=FUNCTION_RESULT(declarator);
            break;
        default:
            next=0;
            break;
        }
        if(next)
            declarator=next;
    } while(next);
    switch(T(declarator,TYPE_KIND)) {
    case TK_SEG_PTR:
        T(declarator,TYPE_TARGET)=base;
        if((CPP_MODE && T(base,TYPE_MEMBER_CLASS)) || T(base,TYPE_KIND)==TK_FUNCTION)
            REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
        break;
    case TK_NEAR_PTR:
        T(declarator,TYPE_TARGET)=base;
        if((EXPR_FLAGS[T(base,TYPE_KIND)]&POINTER_KIND) && (TB(base,TYPE_ATTRS)&TYPEF_REFERENCE))
            REPORT_CURRENT_TOKEN(MSG_CANNOT_DEFINE_POINTER);
        if(CPP_MODE && T(declarator,TYPE_PTR_WORD_B)) {
            if(!T(base,TYPE_MEMBER_CLASS)) {
                base=COPY_TYPE_RECORD(base);
                T(declarator,TYPE_TARGET)=base;
                T(base,TYPE_MEMBER_CLASS)=T(declarator,TYPE_PTR_WORD_B);
                if(T(base,TYPE_KIND)==TK_FUNCTION)
                    ADD_THIS_PARAMETER(T(declarator,TYPE_PTR_WORD_B),base);
            } else
                REPORT_CURRENT_TOKEN(MSG_MULTIPLE_SCOPE);
        }
        if(CPP_MODE && T(base,TYPE_MEMBER_CLASS))
            TB(declarator,TYPE_PTR_MODE)=TO_MEMBER;
        else if(T(base,TYPE_KIND)==TK_FUNCTION) {
            TB(declarator,TYPE_PTR_MODE)=2;
            if(TB(declarator,TYPE_ATTRS)&0x80) {
                if(!((unsigned int)TB(base,TYPE_ATTRS)&0x80)) {
                    TB(base,TYPE_FUNC_FLAGS)&=~FUNCF_FAR;
                    TB(base,TYPE_FUNC_FLAGS)|=FUNCF_NEAR;
#ifdef TC101
                    (void)0;    /* match: keeps this store apart from the one below */
#endif
                }
            } else if(TB(base,TYPE_FUNC_FLAGS)&FUNCF_FAR)
                T(declarator,TYPE_KIND)=TK_FAR_PTR;
        }
        break;
    case TK_FAR_PTR:case TK_HUGE_PTR:
        T(declarator,TYPE_TARGET)=base;
        if((EXPR_FLAGS[T(base,TYPE_KIND)]&POINTER_KIND) && (TB(base,TYPE_ATTRS)&TYPEF_REFERENCE))
            REPORT_CURRENT_TOKEN(MSG_CANNOT_DEFINE_POINTER);
        if(CPP_MODE && T(base,TYPE_MEMBER_CLASS)) {
            if(TB(declarator,TYPE_ATTRS)&0x80)
                REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
            TB(declarator,TYPE_PTR_MODE)=TO_MEMBER;
            T(declarator,TYPE_KIND)=TK_NEAR_PTR;
        } else if(T(base,TYPE_KIND)==TK_FUNCTION) {
            if(TB(declarator,TYPE_ATTRS)&0x80) {
                if(!((unsigned int)TB(base,TYPE_ATTRS)&0x80)) {
                    TB(base,TYPE_FUNC_FLAGS)&=~FUNCF_NEAR;
                    TB(base,TYPE_FUNC_FLAGS)|=FUNCF_FAR;
                }
            } else if(TB(base,TYPE_FUNC_FLAGS)&FUNCF_NEAR) {
                T(declarator,TYPE_KIND)=TK_NEAR_PTR;
                TB(declarator,TYPE_PTR_MODE)=2;
            }
        }
        break;
    case TK_ARRAY:
        T(declarator,TYPE_TARGET)=base;
        if((EXPR_FLAGS[T(base,TYPE_KIND)]&POINTER_KIND) && (TB(base,TYPE_ATTRS)&TYPEF_REFERENCE))
            REPORT_CURRENT_TOKEN(MSG_ARRAY_REFERENCES_NOT);
        TB(declarator,TYPE_ATTRS)|=TB(base,TYPE_ATTRS)&(TYPEF_CTOR|TYPEF_DTOR);
        if(TYPE_SIZE(declarator)>0xFFFFL)
            TB(declarator,TYPE_ATTRS)|=TYPEF_FAR_ARRAY;
        break;
    case TK_FUNCTION:
        T(declarator,TYPE_TARGET)=base;
        break;
    }
    return result;
}
/* PARSE_TYPE_MODIFIERS: reads a run of modifier keywords into a copy of attributes and
   returns it (by value, through a hidden pointer). Two calling conventions, two
   distances, a repeated flag, or interrupt with near are conflicting modifiers. */
struct DeclAttributes far pascal PARSE_TYPE_MODIFIERS(struct DeclAttributes attributes)
{
    struct DeclAttributes result;
    unsigned int distance;
    unsigned int convention;
    unsigned int flags;
    result=attributes;
    for(;;) {
        flags=convention=distance=0;
        switch(CURRENT_TOKEN) {
        case TOK_CDECL:convention=CC_CDECL;break;
        case TOK_PASCAL:convention=CC_PASCAL;break;
        case TOK_INTERRUPT:convention=CC_INTERRUPT;break;
        case TOK_LOADDS:flags=MOD_LOADDS;break;
        case TOK_EXPORT:flags=MOD_EXPORT;break;
        case TOK_SAVEREGS:flags=MOD_SAVEREGS;break;
        case TOK_CS:distance=DIST_CS;break;
        case TOK_DS:distance=DIST_DS;break;
        case TOK_ES:distance=DIST_ES;break;
        case TOK_SS:distance=DIST_SS;break;
        case TOK_SEG:distance=DIST_SEG;break;
        case TOK_NEAR:distance=DIST_NEAR;break;
        case TOK_FAR:distance=DIST_FAR;break;
        case TOK_HUGE:distance=DIST_HUGE;break;
        default:
            if(result.convention && result.distance<=DIST_SS && result.distance>=DIST_CS)
                REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
            return result;
        }
        if((int)result.flags&flags)
            REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
        result.flags|=flags;
        if(convention) {
            if(result.convention)
                REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
            if(convention==CC_INTERRUPT && result.distance==DIST_NEAR)
                REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
            result.convention=convention;
        }
        if(distance) {
            if(result.distance)
                REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
            result.distance=distance;
        }
        ADVANCE_TOKEN();
    }
}
/* PARSE_DECLARATOR: parses one declarator applied to the base type initial. Outputs:
   *type the declared type, *name the declared name (0 if none), *scope and *owner the
   qualifying class or scope when the name is qualified (C++), *spec the modifiers in
   force. mode says where the declarator is: 0 an ordinary declaration, 1 a parameter, 2
   probably a member, 3 a type name, 4 and 5 the type in a new expression (runtime array
   bounds; in mode 4 no function suffix), 6 only the leading pointer part (C++).
   In C++ the pointer part, including qualified names and member pointers,
   is handled by TYPE_PATH_FAR, and operator or destructor names by
   TYPE_OPERATOR_FAR.  "T x(...)" with T a class may be an object with
   constructor arguments rather than a function: PARSE_STATE_CHECK decides
   and the parentheses are then left for the initializer (retain).
   Arrays larger than 64K (16M for far arrays) are errors. */
#ifdef TC101
/* 1.01: one set of modifiers serves the pointers, the array and the function; there is no
   scratch parameter, modifiers both inside and outside the parentheses always conflict,
   and *spec receives the inner ones. */
void far pascal PARSE_DECLARATOR(unsigned int initial,register unsigned int mode,
    unsigned int far *type,unsigned int far *name,unsigned int far *scope,
    unsigned int far *owner,struct DeclAttributes far *spec)
{
    unsigned int declarator;
    unsigned int built;
    unsigned char retain;
    struct DeclAttributes current;
    struct DeclAttributes nested;
    register unsigned int base;
    base=initial;
    *scope=0;
    declarator=0;
    *owner=0;
    *name=0;
    current=*spec;
    if(CPP_MODE)
        base=TYPE_PATH_FAR(base,mode,owner,&current,scratch);
    if(mode==6) {
        *type=base;
        *spec=current;
        return;
    }
    current=PARSE_TYPE_MODIFIERS(current);
    while(CURRENT_TOKEN==TOK_STAR || CURRENT_TOKEN==TOK_AMPERSAND) {
        base=PARSE_POINTER_DECLARATOR(base,current);
        current=PARSE_TYPE_MODIFIERS(EXPR_TEMP2);
    }
    nested=current;
    if(CURRENT_TOKEN==TOK_IDENT && (!mode || mode==2 || mode==1)) {
        *name=CURRENT_TOKEN_VALUE;
        *scope=0;
        ADVANCE_TOKEN();
    } else if(CPP_MODE && (CURRENT_TOKEN==TOK_OPERATOR || CURRENT_TOKEN==TOK_TILDE))
        base=TYPE_OPERATOR_FAR(base,*owner,name,scope);
    else if(CURRENT_TOKEN==TOK_LPAREN && mode!=4) {
        PEEK_TOKEN();
        if(TYPE_FLAGS[TOKEN_TYPE]&0x10) {
            ADVANCE_TOKEN();
            PARSE_DECLARATOR(0,mode,&declarator,name,scope,owner,&nested);
            if(!declarator) {
                if(nested.distance) {
                    if(current.distance)
                        REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
                    else
                        current.distance=nested.distance;
                }
                if(nested.convention) {
                    if(current.convention)
                        REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
                    else
                        current.convention=nested.convention;
                }
                if(nested.flags) {
                    if(current.flags)
                        REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
                    else
                        current.flags=nested.flags;
                }
            }
            if(CURRENT_TOKEN==TOK_RPAREN)
                ADVANCE_TOKEN();
            else {
                REPORT_CURRENT_TOKEN(MSG_EXPECTED_233);
                IN_ERROR_RECOVERY=1;
                SKIP_TO_SYNC_TOKEN(TOK_RPAREN);
            }
        }
    }
    if(CURRENT_TOKEN==TOK_LBRACKET) {
        built=PARSE_ARRAY_DECLARATOR(mode==4 || mode==5,base,current);
        if(current.distance==DIST_HUGE)
            nested.distance=0;
    } else if(CURRENT_TOKEN==TOK_LPAREN) {
        retain=0;
        if(CPP_MODE) {
            retain=mode==4;
            if(!mode && (EXPR_FLAGS[T(initial,TYPE_KIND)]&TAG_KIND))
                retain=*name!=0 && *scope==0 && !PARSE_STATE_CHECK();
            built=retain?base:PARSE_FUNCTION_DECLARATOR(base,current);
            (void)0;            /* match: keeps the two stores of built apart */
        } else
            built=PARSE_FUNCTION_DECLARATOR(base,current);
    } else
        built=base;
    *type=ATTACH_DECLARATOR_BASE(declarator,built);
    *spec=nested;
    if(T(*type,TYPE_KIND)==TK_ARRAY && *type!=initial) {
        if(TB(*type,TYPE_ATTRS)&TYPEF_FAR_ARRAY) {
            if(TYPE_SIZE(*type)>0xFFFFFFL) {
                REPORT_CURRENT_TOKEN(MSG_ARRAY_SIZE_TOO_LARGE);
                (void)0;        /* match: keeps the two reports apart */
            }
        } else if(TYPE_SIZE(*type)>0x10000L)
            REPORT_CURRENT_TOKEN(MSG_ARRAY_SIZE_TOO_LARGE);
    }
}
#else
void far pascal PARSE_DECLARATOR(unsigned int initial,register unsigned int mode,
    unsigned int far *type,unsigned int far *name,unsigned int far *scope,
    unsigned int far *owner,struct DeclAttributes far *spec,struct DeclAttributes far *scratch)
{
    unsigned int declarator;
    unsigned int built;
    unsigned char retain;
    struct DeclAttributes modifiers;
    struct DeclAttributes nested;
    struct DeclAttributes suffix;
    struct DeclAttributes pointer;
    register unsigned int base;
    base=initial;
    *scope=0;
    declarator=0;
    *owner=0;
    *name=0;
    modifiers=*spec;
    suffix=EXPR_TEMP2;
    if(CPP_MODE) {
        base=TYPE_PATH_FAR(base,mode,owner,&modifiers,scratch);
        if(mode==6) {
            *type=FIND_EQUIVALENT_TYPE(base);
            *spec=modifiers;
            return;
        }
    } else {
        modifiers=PARSE_TYPE_MODIFIERS(modifiers);
        pointer=modifiers;
        while(CURRENT_TOKEN==TOK_STAR || CURRENT_TOKEN==TOK_AMPERSAND) {
            base=PARSE_POINTER_DECLARATOR(base,pointer);
            pointer=PARSE_TYPE_MODIFIERS(EXPR_TEMP2);
        }
    }
    nested=modifiers;
    suffix=modifiers;
    if(CURRENT_TOKEN==TOK_IDENT && (!mode || mode==2 || mode==1)) {
        *name=CURRENT_TOKEN_VALUE;
        *scope=0;
        ADVANCE_TOKEN();
    } else if(CPP_MODE && (CURRENT_TOKEN==TOK_OPERATOR || CURRENT_TOKEN==TOK_TILDE))
        base=TYPE_OPERATOR_FAR(FIND_EQUIVALENT_TYPE(base),*owner,name,scope);
    else if(CURRENT_TOKEN==TOK_LPAREN && mode!=4) {
        PEEK_TOKEN();
        if(TYPE_FLAGS[TOKEN_TYPE]&0x10) {
            ADVANCE_TOKEN();
            PARSE_DECLARATOR(0,mode,&declarator,name,scope,owner,&nested,&suffix);
            if(!declarator) {
                if(nested.distance) {
                    if(modifiers.distance && modifiers.distance!=nested.distance)
                        REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
                    else
                        modifiers.distance=nested.distance;
                }
                if(nested.convention) {
                    if(modifiers.convention && modifiers.convention!=nested.convention)
                        REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
                    else
                        modifiers.convention=nested.convention;
                }
                if(nested.flags) {
                    if(modifiers.flags && nested.flags!=modifiers.flags)
                        REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
                    else
                        modifiers.flags=nested.flags;
                }
            }
            if(CURRENT_TOKEN==TOK_RPAREN)
                ADVANCE_TOKEN();
            else {
                REPORT_CURRENT_TOKEN(MSG_EXPECTED_233);
                IN_ERROR_RECOVERY=1;
                SKIP_TO_SYNC_TOKEN(TOK_RPAREN);
            }
        }
    }
    if(CURRENT_TOKEN==TOK_LBRACKET) {
        built=PARSE_ARRAY_DECLARATOR(mode==4 || mode==5,FIND_EQUIVALENT_TYPE(base),modifiers);
        if(modifiers.distance==DIST_HUGE)
            nested.distance=0;
    } else if(CURRENT_TOKEN==TOK_LPAREN) {
        retain=0;
        if(CPP_MODE) {
            retain=mode==4;
            if(!mode && (EXPR_FLAGS[T(initial,TYPE_KIND)]&TAG_KIND))
                retain=*name!=0 && *scope==0 && !PARSE_STATE_CHECK();
            built=retain?base:PARSE_FUNCTION_DECLARATOR(FIND_EQUIVALENT_TYPE(base),suffix);
        } else
            built=PARSE_FUNCTION_DECLARATOR(base,suffix);
    } else
        built=base;
    *type=FIND_EQUIVALENT_TYPE(ATTACH_DECLARATOR_BASE(declarator,built));
    *spec=modifiers;
    if(T(*type,TYPE_KIND)==TK_ARRAY && *type!=initial) {
        if(TB(*type,TYPE_ATTRS)&TYPEF_FAR_ARRAY) {
            if(TYPE_SIZE(*type)>0xFFFFFFL)
                REPORT_CURRENT_TOKEN(MSG_ARRAY_SIZE_TOO_LARGE);
        } else if(TYPE_SIZE(*type)>0xFFFFL)
            REPORT_CURRENT_TOKEN(MSG_ARRAY_SIZE_TOO_LARGE);
    }
}
#endif
/* NEW_RECORD_TYPE: creates a struct (or union, TOK_UNION) type. In C++ the class flags
   record "class" (TOK_CLASS) and a near, far or huge class (access, that token). */
#ifdef TC101
unsigned int far pascal NEW_RECORD_TYPE(unsigned int token,unsigned int access)
#else
unsigned int far pascal NEW_RECORD_TYPE(unsigned int token,register unsigned int access)
#endif
{
    register unsigned int type;
    type=CREATE_TYPE(token==TOK_UNION?TK_UNION:TK_STRUCT);
#ifdef TC101
    T(type,TYPE_TAG_BODY)=type;
#endif
    if(CPP_MODE) {
        if(token==TOK_CLASS)
            CLASS_FLAGS(type)|=0x20;
        if(access==TOK_NEAR)
            CLASS_FLAGS(type)|=TAGF_NEAR_CLASS;
        else if(access==TOK_FAR)
            CLASS_FLAGS(type)|=TAGF_FAR_CLASS;
#ifndef TC101         /* 1.01 has no huge classes */
        else if(access==TOK_HUGE)
            CLASS_FLAGS(type)|=TAGF_HUGE_CLASS;
#endif
    }
    if(PARAM_LIST_DEPTH)
        REPORT_DIAGNOSTIC(MSG_DECLARE_PRIOR_USE,(char far *)FORMAT_TYPE(type),0L);
    return type;
}
/* DECLARE_TAG_SYMBOL: makes a tag symbol for type (name may be 0 for an anonymous
   struct), storage class SC_TYPEDEF, name-space kind 2, and chains it into the list
   headed at the name record of the keyword "struct" (TOKEN_NAMES[TOK_STRUCT]), which
   probably collects tags that are not in a scope. */
static unsigned int near pascal DECLARE_TAG_SYMBOL(unsigned int type,unsigned int name)
{
    register unsigned int symbol;
#ifdef TC101
    register unsigned int link;
#define result_type type
#else
    unsigned int link;
    register unsigned int result_type;
    result_type=type;
#endif
    symbol=ALLOC_SYMBOL_ENTRY(name,SC_GLOBAL);
    S(symbol,SYM_TYPE)=result_type;
    if(result_type)
        CL(result_type,TAG_SYMBOL)=symbol;
    SB(symbol,SYM_STORAGE_CLASS)=(SB(symbol,SYM_STORAGE_CLASS)&7)|(SC_TYPEDEF<<3);
    SB(symbol,SYM_STORAGE_CLASS)=(SB(symbol,SYM_STORAGE_CLASS)&0xF8)|SK_TAG;
    link=TOKEN_NAMES[TOK_STRUCT];
    S(symbol,0)=LINK(link,NAME_SYMBOLS);
    LINK(link,NAME_SYMBOLS)=symbol;
    KEEP_POOL_RECORDS(1);
    return symbol;
}
#undef result_type
/* LOOKUP_OR_DECLARE_TAG: reads an optional tag name and returns the tag symbol.
   definition nonzero means a body (or a forward declaration "struct S;") follows, so
   only the current scope is searched; otherwise the tag is looked up in all scopes.
   Redefining a defined struct, or using a non-struct name as a tag, is reported and a
   fresh tag is made (*valid 0 tells the caller to skip the body). A new named tag is
   declared in the current scope (storage class SC_TAG). In C++ a struct tag and a
   typedef of the same name for a different type are reported. */
static unsigned int near pascal LOOKUP_OR_DECLARE_TAG(unsigned int token,unsigned int access,
    unsigned char definition,unsigned char far *valid)
{
    unsigned int name;
    unsigned int previous;
#ifdef TC101
    unsigned int type;
#else
    register unsigned int type;
#endif
    register unsigned int symbol;
    symbol=0;
    name=0;
    *valid=1;
    if(CURRENT_TOKEN==TOK_IDENT) {
        name=CURRENT_TOKEN_VALUE;
        ADVANCE_TOKEN();
    }
    if(name) {
        symbol=definition ? FIND_NAME_IN_LIST(name,NW(CURRENT_SCOPE,SCOPE_TAGS)) : BCC_TYPE_PRIMARY(name);
    }
    if(symbol) {
        type=S(symbol,SYM_TYPE);
        if(!((unsigned int)EXPR_FLAGS[T(type,TYPE_KIND)]&TAG_KIND)) {
            REPORT_NAME_DIAGNOSTIC(MSG_MUST_PREVIOUSLY_240,name);
            return DECLARE_TAG_SYMBOL(NEW_RECORD_TYPE(token,access),name);
        }
        if(CL(type,TAG_SIZE) && definition && (!CPP_MODE || CURRENT_TOKEN!=TOK_SEMICOLON)) {
            REPORT_NAME_DIAGNOSTIC(MSG_MULTIPLE_DECLARATION,name);
            *valid=0;
            return DECLARE_TAG_SYMBOL(NEW_RECORD_TYPE(token,access),name);
        }
        if(CPP_MODE) {
            if(token==TOK_CLASS)
                CLASS_FLAGS(type)|=0x20;
#ifdef TC101
            if((access==TOK_NEAR && (CLASS_FLAGS(type)&TAGF_FAR_CLASS)) ||
               (access==TOK_FAR && (CLASS_FLAGS(type)&TAGF_NEAR_CLASS)))
#else
            if((access==TOK_NEAR && (CLASS_FLAGS(type)&(TAGF_FAR_CLASS|TAGF_HUGE_CLASS))) ||
               (access==TOK_FAR && (CLASS_FLAGS(type)&(TAGF_NEAR_CLASS|TAGF_HUGE_CLASS))) ||
               (access==TOK_HUGE && (CLASS_FLAGS(type)&(TAGF_FAR_CLASS|TAGF_NEAR_CLASS))))
#endif
                REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
        }
        return symbol;
    }
    type=NEW_RECORD_TYPE(token,access);
    if(name) {
        symbol=DECLARE_TAG(name);
        SB(symbol,SYM_STORAGE_CLASS)=(SB(symbol,SYM_STORAGE_CLASS)&7)|(SC_TAG<<3);
        S(symbol,SYM_TYPE)=type;
        CL(type,TAG_SYMBOL)=symbol;
    } else
        symbol=DECLARE_TAG_SYMBOL(type,0);
    if(CPP_MODE && name) {
        previous=FIND_NAME_IN_LIST(name,NW(CURRENT_SCOPE,SCOPE_NAMES));
        if(previous && (SB(previous,SYM_STORAGE_CLASS)>>3)==SC_TYPEDEF && S(previous,SYM_TYPE)!=type)
            REPORT_NAME_DIAGNOSTIC(MSG_BOTH_STRUCTURE_TAG,S(previous,SYM_NAME));
    }
    return symbol;
}
/* PARSE_RECORD_SPECIFIER: parses a struct, union or class specifier after its keyword
   (with the C++ class modifiers near, far, huge, _export first) and returns its type.
   With a body ('{', or ':' for C++ base classes) the members are parsed by TYPE_CLOSE
   with the class being defined in STRUCT_BODY_TYPE and CURRENT_CLASS_TYPE; the parse
   state block at STRUCT_BODY_TYPE (struct DeclContext) is saved and restored around
   nested class definitions (BCC_TREE_FLAG counts the nesting). In C++ the
   compiler-generated members are then declared, unless errors occurred (class flag
   0x200 marks a class whose definition had errors). */
static unsigned int near pascal PARSE_RECORD_SPECIFIER(unsigned int token,unsigned char allow_forward)
{
#ifdef TC101
    unsigned int access;
#else
    unsigned int following;
#endif
    unsigned char definition;
    unsigned char valid;
    unsigned int type;
#ifndef TC101
    unsigned char virtual_class;
#endif
    unsigned int saved_scope;
    unsigned int saved_special;
#ifndef TC101
    unsigned int snapshot;
#endif
    struct DeclContext saved_context;
    register unsigned int symbol;
#ifdef TC101
    register unsigned int following;
    access=TOK_NONE;
    if(CURRENT_TOKEN==TOK_NEAR || CURRENT_TOKEN==TOK_FAR) {
        access=CURRENT_TOKEN;
        if(!CPP_MODE)
            REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
        ADVANCE_TOKEN();
    }
#else
    register unsigned int access;
    access=TOK_NONE;
    virtual_class=0;
    snapshot=ERROR_COUNT;
    while(CURRENT_TOKEN==TOK_NEAR || CURRENT_TOKEN==TOK_FAR ||
          CURRENT_TOKEN==TOK_HUGE || CURRENT_TOKEN==TOK_EXPORT) {
        if(CURRENT_TOKEN==TOK_NEAR || CURRENT_TOKEN==TOK_FAR || CURRENT_TOKEN==TOK_HUGE)
            access=CURRENT_TOKEN;
        else {
            virtual_class=1;
            access=TOK_HUGE;
        }
        if(!CPP_MODE)
            REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
        ADVANCE_TOKEN();
    }
#endif
    following=CURRENT_TOKEN==TOK_IDENT?(PEEK_TOKEN(),TOKEN_TYPE):CURRENT_TOKEN;
    definition=following==TOK_LBRACE || (CPP_MODE && following==TOK_COLON);
    symbol=LOOKUP_OR_DECLARE_TAG(token,access,definition || (following==TOK_SEMICOLON && allow_forward),&valid);
    if(!definition)
        return S(symbol,SYM_TYPE);
    saved_special=BCC_TREE_SPECIAL;
    BCC_TREE_SPECIAL=0;
    if(BCC_TREE_FLAG++)
        saved_context=CONTEXT;
    ACTIVE_LIST=symbol;
    STRUCT_BODY_TYPE=S(symbol,SYM_TYPE);
    saved_scope=CURRENT_CLASS_TYPE;
    CURRENT_CLASS_TYPE=STRUCT_BODY_TYPE;
    CLASS_KEY_TOKEN=token;
#ifdef TC101
    CTXW(0x24)=access;
    CTXW(4)=0;
    CTXW(6)=0;
    CTXW(8)=0;
#else
    CTXW(0x25)=access;
    CTXW(6)=0;
    CTXW(4)=0;
    CTXW(8)=0;
    CTXB(0x2B)=virtual_class;
#endif
    if(CPP_MODE)
        TYPE_BASE_FAR();
    /* Native malformed-entry exit deliberately bypasses state restoration. */
    if(CURRENT_TOKEN!=TOK_LBRACE)
        return STRUCT_BODY_TYPE;
    if(!valid) {
        SKIP_BRACE_GROUP();
        IN_ERROR_RECOVERY=0;
    } else {
        ADVANCE_TOKEN();
        if(!CPP_MODE && !NOT_ANSI_FLAG && CURRENT_TOKEN==TOK_RBRACE)
            REPORT_CURRENT_TOKEN(MSG_DECLARATION_WAS);
        TYPE_CLOSE();
#ifdef TC101
        if(CPP_MODE)
#else
        if(CPP_MODE && snapshot==ERROR_COUNT)
#endif
            DECLARE_IMPLICIT_MEMBERS();
    }
    type=STRUCT_BODY_TYPE;
#ifndef TC101
    if(snapshot!=ERROR_COUNT)
        CLASS_FLAGS(type)|=0x200;
#endif
    if(--BCC_TREE_FLAG)
        CONTEXT=saved_context;
    CURRENT_CLASS_TYPE=saved_scope;
    BCC_TREE_SPECIAL=saved_special;
    return type;
}
/* PARSE_ENUM_SPECIFIER: parses an enum specifier after its keyword: a body is built by
   ENUM_BUILD; "enum name" must name an existing enum. Returns the type or 0. */
static unsigned int near pascal PARSE_ENUM_SPECIFIER(void)
{
    unsigned char present;
    struct TokenRecord token;
    register unsigned int symbol;
    register unsigned int type;
    present=0;
    if(CURRENT_TOKEN==TOK_IDENT) {
        token=TOKEN;
        present=1;
        ADVANCE_TOKEN();
    }
    if(CURRENT_TOKEN==TOK_LBRACE) {
        ENUM_BODY_TREE_FLAG=(unsigned char)BCC_TREE_FLAG;
        type=ENUM_BUILD(&token,present);
        if(PARAM_LIST_DEPTH)
            REPORT_DIAGNOSTIC(MSG_DECLARE_PRIOR_USE,(char far *)FORMAT_TYPE(type),0L);
        return type;
    }
    if(present) {
        symbol=BCC_TYPE_PRIMARY(token.name);
        if(!symbol) {
            REPORT_TOKEN_DIAGNOSTIC(&token,MSG_UNDEFINED_SYMBOL);
            return 0;
        }
        if(T(S(symbol,SYM_TYPE),TYPE_KIND)==TK_ENUM)
            return S(symbol,SYM_TYPE);
        REPORT_TOKEN_DIAGNOSTIC(&token,MSG_MUST_PREVIOUSLY_206);
        return 0;
    }
    REPORT_CURRENT_TOKEN(MSG_IDENTIFIER_EXPECTED);
    return 0;
}
/* ADD_CV_QUALIFIERS: returns type with volatile and/or const added. Basic types (kind
   TK_VOID and below) come from the fixed table SCALAR_TYPE_GRID, other types from
   INTERN_QUALIFIED_TYPE, so each qualified type exists once. */
#ifdef TC101      /* 1.01 makes a copy each time */
unsigned int far pascal ADD_CV_QUALIFIERS(register unsigned int type,unsigned char is_volatile,
    unsigned char is_const)
{
    int row;
    int column;
    unsigned int copy;
    is_volatile=is_volatile || (TB(type,TYPE_ATTRS)&TYPEF_VOLATILE);
    is_const=is_const || (TB(type,TYPE_ATTRS)&TYPEF_CONST);
    if(((TB(type,TYPE_ATTRS)&TYPEF_VOLATILE)!=0)==is_volatile && ((TB(type,TYPE_ATTRS)&TYPEF_CONST)!=0)==is_const)
        return type;
    if((int)T(type,TYPE_KIND)>TK_LDOUBLE) {
        copy=COPY_TYPE_RECORD(type);
        if(is_volatile)
            TB(copy,TYPE_ATTRS)|=TYPEF_VOLATILE;
        if(is_const)
            TB(copy,TYPE_ATTRS)|=TYPEF_CONST;
        return copy;
    }
    row=is_volatile?0:1;
    column=is_const?0:1;
    return SCALAR_TYPE_GRID[row][column][T(type,TYPE_KIND)];
}
#else
unsigned int far pascal ADD_CV_QUALIFIERS(register unsigned int type,unsigned char is_volatile,
    unsigned char is_const)
{
    int row;
    int column;
    register unsigned int qualifiers;
    qualifiers=TB(type,TYPE_ATTRS)&(TYPEF_CONST|TYPEF_VOLATILE);
    if(is_volatile)
        qualifiers|=TYPEF_VOLATILE;
    if(is_const)
        qualifiers|=1;
    if((TB(type,TYPE_ATTRS)&(TYPEF_CONST|TYPEF_VOLATILE))==qualifiers)
        return type;
    if((int)T(type,TYPE_KIND)<=TK_VOID) {
        row=(qualifiers&TYPEF_VOLATILE)?0:1;
        column=(qualifiers&1)?0:1;
        return SCALAR_TYPE_GRID[row][column][T(type,TYPE_KIND)];
    }
    return INTERN_QUALIFIED_TYPE(type,qualifiers);
}
#endif
/* STRIP_CV_QUALIFIERS: returns the unqualified version of type. */
#ifndef TC101
unsigned int far pascal STRIP_CV_QUALIFIERS(register unsigned int type)
{
    if(!((unsigned int)TB(type,TYPE_ATTRS)&(TYPEF_CONST|TYPEF_VOLATILE)))
        return type;
    if((int)T(type,TYPE_KIND)<=TK_VOID)
        return SCALAR_TYPE_GRID[1][1][T(type,TYPE_KIND)];
    return INTERN_QUALIFIED_TYPE(type,0);
}
#endif
/* ACCEPT_TYPE_WORD: adds the current type keyword to words (primary: void, char, int,
   float, double, struct ...; sign: signed, unsigned; size: short, long; constant,
   changing: const, volatile) and consumes it, parsing a struct/union/class/enum
   specifier on the spot. Returns 1 when the keyword cannot combine with those already
   seen, which ends the specifiers (a repeated keyword is reported and skipped instead). */
static unsigned char near pascal ACCEPT_TYPE_WORD(unsigned int context,
    struct TypeWords far *words,unsigned int far *type)
{
    if(words->primary==CURRENT_TOKEN || words->sign==CURRENT_TOKEN ||
        words->size==CURRENT_TOKEN) {
        if(CURRENT_TOKEN!=TOK_STRUCT && CURRENT_TOKEN!=TOK_UNION &&
           CURRENT_TOKEN!=TOK_CLASS && CURRENT_TOKEN!=TOK_ENUM) {
            REPORT_CURRENT_TOKEN(MSG_HAS_ALREADY_BEEN);
            ADVANCE_TOKEN();
        }
        return 1;
    }
    switch(CURRENT_TOKEN) {
    case TOK_VOID:
        if(words->primary!=TOK_NONE || words->sign!=TOK_NONE || words->size!=TOK_NONE)
            return 1;
        words->primary=TOK_VOID;
        ADVANCE_TOKEN();
        break;
    case TOK_CHAR:
        if(words->primary!=TOK_NONE || words->size!=TOK_NONE)
            return 1;
        words->primary=TOK_CHAR;
        ADVANCE_TOKEN();
        break;
    case TOK_INT:
        if(words->primary!=TOK_NONE)
            return 1;
        words->primary=TOK_INT;
        ADVANCE_TOKEN();
        break;
    case TOK_FLOAT:case TOK_DOUBLE:
        if(words->primary!=TOK_NONE || words->sign!=TOK_NONE || words->size==TOK_SHORT ||
           (CURRENT_TOKEN==TOK_FLOAT && words->size==TOK_LONG))
            return 1;
        words->primary=CURRENT_TOKEN;
        ADVANCE_TOKEN();
        break;
    case TOK_SHORT:
        if((words->primary!=TOK_NONE && words->primary!=TOK_INT) || words->size!=TOK_NONE)
            return 1;
        words->size=TOK_SHORT;
        ADVANCE_TOKEN();
        break;
    case TOK_LONG:
        if((words->primary!=TOK_NONE && words->primary!=TOK_INT && words->primary!=TOK_DOUBLE) ||
            words->size!=TOK_NONE)
            return 1;
        words->size=TOK_LONG;
        ADVANCE_TOKEN();
        break;
    case TOK_UNSIGNED:case TOK_SIGNED:
        if((words->primary!=TOK_NONE && words->primary!=TOK_CHAR && words->primary!=TOK_INT) ||
            words->sign!=TOK_NONE)
            return 1;
        words->sign=CURRENT_TOKEN;
        ADVANCE_TOKEN();
        break;
    case TOK_CONST:
#ifdef TC101
        if(words->constant || (TB(*type,TYPE_ATTRS)&TYPEF_CONST))
#else
        if(*type && (words->constant || (TB(*type,TYPE_ATTRS)&TYPEF_CONST)))
#endif
            REPORT_CURRENT_TOKEN(MSG_HAS_ALREADY_BEEN);
        words->constant=1;
        ADVANCE_TOKEN();
        break;
    case TOK_VOLATILE:
#ifdef TC101
        if(words->changing || (TB(*type,TYPE_ATTRS)&TYPEF_VOLATILE))
#else
        if(*type && (words->changing || (TB(*type,TYPE_ATTRS)&TYPEF_VOLATILE)))
#endif
            REPORT_CURRENT_TOKEN(MSG_HAS_ALREADY_BEEN);
        words->changing=1;
        ADVANCE_TOKEN();
        break;
    case TOK_STRUCT:case TOK_UNION:case TOK_ENUM:case TOK_CLASS:
        if(words->primary!=TOK_NONE || words->sign!=TOK_NONE || words->size!=TOK_NONE)
            return 1;
        words->primary=CURRENT_TOKEN;
        ADVANCE_TOKEN();
#ifdef IDE
        if(!COMPILING) {        /* the name of a type in the program being debugged */
            *type=FIND_DEBUG_TYPE(CURRENT_TOKEN_VALUE,1);
            if(!*type)
                _REPORT_ERROR(MSG_UNDEFINED_SYMBOL,NAME_TEXT_COPY(CURRENT_TOKEN_VALUE));
            ADVANCE_TOKEN();
            break;
        }
#endif
        if(words->primary==TOK_ENUM)
#ifdef TC101
        {
            *type=PARSE_ENUM_SPECIFIER();
            (void)0;            /* match: keeps the two stores apart */
        }
#else
            *type=PARSE_ENUM_SPECIFIER();
#endif
        else
            *type=PARSE_RECORD_SPECIFIER(words->primary,context==0);
        break;
    }
    return 0;
}
/* BUILD_BASIC_TYPE: turns the collected type words into a type: the basic type indexed
   in BCC_TYPE_PTR (PLAIN_CHAR_KIND for plain char; the unsigned kinds are 1 more than
   the signed; float, double, long double 11, void 12), or type itself for a typedef
   name or a struct specifier. Returns 0 if no type was given at all. const and volatile
   are then added. */
static unsigned int near pascal BUILD_BASIC_TYPE(struct TypeWords words,
    unsigned char named,unsigned int type)
{
    register unsigned int index;
    register unsigned int result;
    index=TK_UNDEFINED;
    if(!named &&
       (words.primary==TOK_VOID || words.primary==TOK_CHAR || words.primary==TOK_INT ||
        words.primary==TOK_FLOAT || words.primary==TOK_DOUBLE ||
        ((words.constant || words.changing) && words.primary==TOK_NONE) ||
        words.sign!=TOK_NONE || words.size!=TOK_NONE))
        result=0;
    else {
        if(!type)
            return 0;
        else
            result=type;
    }
    if(!result) {
        if(words.primary==TOK_FLOAT || words.primary==TOK_DOUBLE) {
            if(words.size==TOK_LONG)
                index=TK_LDOUBLE;
            else if(words.primary==TOK_DOUBLE)
                index=TK_DOUBLE;
            else
                index=TK_FLOAT;
        } else if(words.primary==TOK_CHAR) {
            if(words.sign==TOK_SIGNED)
                index=TK_CHAR;
            else if(words.sign==TOK_UNSIGNED)
                index=TK_UCHAR;
            else
                index=PLAIN_CHAR_KIND;
        } else if(words.primary!=TOK_NONE || words.sign!=TOK_NONE ||
                  words.constant || words.changing || words.size!=TOK_NONE) {
            if(words.primary==TOK_VOID)
                index=TK_VOID;
            else if(words.size==TOK_SHORT)
                index=TK_SHORT;
            else if(words.size==TOK_LONG)
                index=TK_LONG;
            else
                index=TK_INT;
            if(words.sign==TOK_UNSIGNED)
                ++index;
        }
        result=BCC_TYPE_PTR[index];
    }
    return ADD_CV_QUALIFIERS(result,words.changing,words.constant);
}
/* MORE_TYPE_WORDS: nonzero while the current token can continue the specifiers: a type
   start that is not '~', and an identifier only if no type has been seen yet (in C++
   also not when followed by '::', a qualified name). */
static unsigned char near pascal MORE_TYPE_WORDS(register unsigned int primary)
{
    return TOKEN_IS_TYPE_START(&TOKEN) && CURRENT_TOKEN!=TOK_TILDE &&
        (CURRENT_TOKEN!=TOK_IDENT || primary==TOK_NONE) &&
        (!CPP_MODE || CURRENT_TOKEN!=TOK_IDENT ||
         ((PEEK_TOKEN(),TOKEN_TYPE)!=TOK_SCOPE &&
          (primary==TOK_NONE || primary==TOK_VOID || primary==TOK_CHAR || primary==TOK_INT ||
           primary==TOK_FLOAT || primary==TOK_DOUBLE)));
}
/* PARSE_DECL_SPECIFIERS: parses declaration specifiers. Outputs: *kind the
   storage-class or function-specifier token (TOK_NONE if none; static with inline gives
   inline), *modifier1 friend, *modifier2 virtual, *type the base type (the caller
   passes a default in *type), *spec the modifiers attached to a typedef name used as
   the type, *named 1 if the type was a typedef name. context 0 allows a forward
   declaration "struct S;". overload is obsolete and only warned about. */
void far pascal PARSE_DECL_SPECIFIERS(unsigned int context,unsigned int far *kind,
    unsigned char far *modifier1,unsigned char far *modifier2,unsigned int far *type,
    struct DeclAttributes far *spec,unsigned char far *named)
{
    struct TypeWords words;
    unsigned int result;
    result=*type;
    spec->convention=0;
    spec->distance=0;
    spec->flags=0;
    words.primary=TOK_NONE;
    words.sign=TOK_NONE;
    words.size=TOK_NONE;
    words.constant=0;
    words.changing=0;
    *named=0;
    *kind=TOK_NONE;
    *modifier1=0;
    *modifier2=0;
    ENUM_BODY_TREE_FLAG=0;
    while(MORE_TYPE_WORDS(words.primary)) {
        if(TYPE_FLAGS[CURRENT_TOKEN]&1) {
            if(CURRENT_TOKEN==TOK_OVERLOAD) {
                REPORT_CURRENT_TOKEN(MSG_OVERLOAD_NOW);
#ifdef TC101
                if(*kind==TOK_NONE) {
                    *kind=CURRENT_TOKEN;
                    (void)0;    /* match: keeps this store apart from the one below */
                }
#else
                if(*kind==TOK_NONE)
                    *kind=CURRENT_TOKEN;
#endif
            } else if(CURRENT_TOKEN==TOK_FRIEND) {
                if(*modifier1)
                    REPORT_CURRENT_TOKEN(MSG_HAS_ALREADY_BEEN);
                *modifier1=1;
            } else if(CURRENT_TOKEN==TOK_VIRTUAL) {
                if(*modifier2)
                    REPORT_CURRENT_TOKEN(MSG_HAS_ALREADY_BEEN);
                *modifier2=1;
            } else if(CURRENT_TOKEN==TOK_INLINE && *kind==TOK_STATIC)
                *kind=CURRENT_TOKEN;
#ifdef TC101
            else if(!(CURRENT_TOKEN==TOK_STATIC && *kind==TOK_INLINE)) {
                if(*kind!=TOK_NONE && *kind!=TOK_OVERLOAD) {
                    REPORT_CURRENT_TOKEN(MSG_TOO_MANY_STORAGE);
                    (void)0;    /* match: keeps this report apart from the one below */
                } else
                    *kind=CURRENT_TOKEN;
            }
#else
            else if(CURRENT_TOKEN==TOK_STATIC && *kind==TOK_INLINE)
                ;       /* "inline static" is the same as "inline" */
            else if(*kind!=TOK_NONE && *kind!=TOK_OVERLOAD)
                REPORT_CURRENT_TOKEN(MSG_TOO_MANY_STORAGE);
            else
                *kind=CURRENT_TOKEN;
#endif
            ADVANCE_TOKEN();
        } else if(TYPE_FLAGS[CURRENT_TOKEN]&2) {
            if(ACCEPT_TYPE_WORD(context,&words,&result))
                break;
        } else if(CURRENT_TOKEN==TOK_IDENT) {
            result=TYPE_LOOKUP_FAR(CURRENT_TOKEN_VALUE);
            if(words.primary==TOK_NONE && words.sign==TOK_NONE && words.size==TOK_NONE) {
                words.primary=TOK_IDENT;
                *named=1;
                *spec=*(struct DeclAttributes far *)MK_FP(SYMBOL_POOL_SEG,LOOKUP_NAME(CURRENT_TOKEN_VALUE)+SYM_STORAGE);
                if(result && ((words.constant && (TB(result,TYPE_ATTRS)&TYPEF_CONST)) ||
                               (words.changing && (TB(result,TYPE_ATTRS)&TYPEF_VOLATILE))))
                    REPORT_CURRENT_TOKEN(MSG_HAS_ALREADY_BEEN);
                ADVANCE_TOKEN();
            } else {
                result=0;
                break;
            }
        } else
            REPORT_DIAGNOSTIC(MSG_NOT_LEGAL_HERE,NAME_TEXT_COPY(TOKEN_NAMES[CURRENT_TOKEN]),0L);
    }
    *type=BUILD_BASIC_TYPE(words,*named,result);
}
