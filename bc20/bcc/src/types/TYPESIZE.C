/* target: ovr066_C10TYPE */
/* opts: -mm -y -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* opts101: -a -mm -G- -O -Z -p -Y */
/* Role: type size and compatibility. Entry points: MAKE_POINTER_TYPE, TYPES_COMPATIBLE,
   CPP_TYPE_ALIGNMENT, TYPE_SIZE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: basic questions about type records (TYPE_POOL, the C++ layout, fields
   TYPE_*), asked all over the front end: "make a pointer to T", "are these two types
   compatible", "how big is T", "how is T aligned". Types are shared records:
   MAKE_POINTER_TYPE builds a candidate and FIND_EQUIVALENT_TYPE (cpp/CPPSCOPE.C)
   returns the existing identical record if there is one, so identical types usually
   have the same record number and TYPES_COMPATIBLE can stop at first==second. Tables
   used: EXPR_FLAGS[kind] says what sort of kind it is (KIND.H); KIND_SIZE_TABLE has a
   4-byte row per kind whose first byte is the size of that kind (so it is indexed
   kind*4). BCC_PACK_FLAG is the word-alignment option;
   MODEL_FAR_DATA is set in the models with far data; CPP_MODE is the C++ mode flag.
   PROMOTED_ARGUMENT_TYPE and MATCHES_UNPROTOTYPED implement the old-style
   (unprototyped) function rules of C: a call without a prototype promotes char/short to
   int and float to double. */
#include <dos.h>
#include "TYPESIZE.H"
#include "POOL.H"
#define ARRAY_ELEMENT(n) TYPE_W(n,TYPE_TARGET)
#define POINTER_TARGET(n) TYPE_W(n,TYPE_TARGET)

/* MAKE_POINTER_TYPE: returns the shared type "pointer to type". kind is the pointer
   kind (TK_NEAR_PTR and the others) or 0 for the default: far for a far function
   (FUNCF_FAR), far for data in a far-data model, and in C++ also far for a class
   declared far or huge; else near. reference nonzero makes a C++ reference
   (TYPEF_REFERENCE) instead of a pointer. TYPE_PTR_MODE is set to 2 (code) for function
   targets and 4 (data) otherwise. */
unsigned int far pascal MAKE_POINTER_TYPE(unsigned int type,
    unsigned int kind,unsigned char reference)
{
    register unsigned int result;

    if(!kind) {
#ifdef TC101       /* 1.01 looks at far classes first, and does not know huge ones */
        if(TYPE_W(type,TYPE_KIND)==TK_FUNCTION)
            kind=(TYPE_B(type,TYPE_FUNC_FLAGS)&FUNCF_FAR)?TK_FAR_PTR:TK_NEAR_PTR;
        else if(CPP_MODE && (EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&TAG_KIND))
            kind=(FAR_B(TAG_BODY_POOL_SEG,CLASS_BODY(type),TAG_CLASS_FLAGS)&TAGF_FAR_CLASS)?TK_FAR_PTR:TK_NEAR_PTR;
        else
            kind=MODEL_FAR_DATA?TK_FAR_PTR:TK_NEAR_PTR;
#else
        if(TYPE_W(type,TYPE_KIND)==TK_FUNCTION)
            kind=(TYPE_B(type,TYPE_FUNC_FLAGS)&FUNCF_FAR)?TK_FAR_PTR:TK_NEAR_PTR;
        else if(MODEL_FAR_DATA || (CPP_MODE &&
            (EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&TAG_KIND) &&
            (TAG_W(CLASS_BODY(type),TAG_CLASS_FLAGS)&(TAGF_FAR_CLASS|TAGF_HUGE_CLASS))))
            kind=TK_FAR_PTR;
        else
            kind=TK_NEAR_PTR;
#endif
    }
    result=CREATE_TYPE(kind);
    if(reference)
        TYPE_B(result,TYPE_ATTRS)|=TYPEF_REFERENCE;
    TYPE_W(result,TYPE_TARGET)=type;
    TYPE_B(result,TYPE_PTR_MODE)=TYPE_W(type,TYPE_KIND)==TK_FUNCTION?2:4;
    TYPE_W(result,TYPE_PARAMS)=0;
    TYPE_W(result,TYPE_CALL_CONV)=0;
#ifdef TC101       /* each pointer type is a new record in 1.01 */
    return result;
#else
    return FIND_EQUIVALENT_TYPE(result);
#endif
}

/* PROMOTED_ARGUMENT_TYPE: the default argument promotion of type: an enum is first replaced by its
   underlying integer type; integral kinds smaller than int become int (INT_TYPE is
   the int type); float becomes double; anything else is returned unchanged. */
static unsigned int near pascal PROMOTED_ARGUMENT_TYPE(register unsigned int type)
{
    if(TYPE_W(type,TYPE_KIND)==TK_ENUM)
        type=ENUM_BASE_TYPE(type);
#ifdef TC101       /* 1.01 also drops const and volatile from a class */
    else if(EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&TAG_KIND)
        type=TYPE_W(type,TYPE_TAG_BODY);
#endif
    if((EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&INTEGER_KIND) && (int)TYPE_W(type,TYPE_KIND)<TK_INT)
        return INT_TYPE;
    if((EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&REAL_KIND) && (int)TYPE_W(type,TYPE_KIND)<TK_DOUBLE)
        return DOUBLE_TYPE;
    return type;
}

/* MATCHES_UNPROTOTYPED: returns 1 when the prototyped function type "type" could be
   compatible with an unprototyped declaration of the same function: it must have no
   ellipsis (FUNCF_ELLIPSIS) and every parameter type must already be its own promoted
   type (no char, short or float parameters). */
#ifdef TC101
/* match: 1.01 loads the argument into BX for each use instead of keeping it in DI */
#define FUNCTION_TYPE_W(offset) (_BX=type,TYPE_W(_BX,offset))
#define FUNCTION_TYPE_B(offset) (_BX=type,TYPE_B(_BX,offset))
static unsigned char near pascal MATCHES_UNPROTOTYPED(unsigned int type)
#else
#define FUNCTION_TYPE_W(offset) TYPE_W(type,offset)
#define FUNCTION_TYPE_B(offset) TYPE_B(type,offset)
static unsigned char near pascal MATCHES_UNPROTOTYPED(register unsigned int type)
#endif
{
    register unsigned int parameter;

    if(FUNCTION_TYPE_B(TYPE_FUNC_FLAGS)&FUNCF_ELLIPSIS)
        return 0;
    parameter=FUNCTION_TYPE_W(TYPE_PARAMS);
    while(parameter) {
        if(PROMOTED_ARGUMENT_TYPE(FORMAL_W(parameter,FORMAL_TYPE))!=FORMAL_W(parameter,FORMAL_TYPE))
            return 0;
        parameter=FORMAL_W(parameter,FORMAL_NEXT);
    }
    return 1;
}

/* TYPES_COMPATIBLE: returns 1 when first and second are compatible types (a null type
   is compatible with anything). mode 0: const/volatile must match at every level; mode
   1: the top-level qualifiers are ignored but inner levels must match; mode 2:
   qualifiers are ignored at every level (used by expr/EXPRCHK.C). */
unsigned char far pascal TYPES_COMPATIBLE(register unsigned int first,
    register unsigned int second,unsigned int mode)
{
    int firstkind;
    int secondkind;
    unsigned int firstparameter;
    unsigned int secondparameter;
    unsigned int firsttype;
    unsigned int secondtype;
    unsigned char qualified;

    if(!first || !second || first==second)
        return 1;
    firstkind=TYPE_W(first,TYPE_KIND);
    secondkind=TYPE_W(second,TYPE_KIND);
    qualified=mode || ((TYPE_B(first,TYPE_ATTRS)&(TYPEF_CONST|TYPEF_VOLATILE))==(TYPE_B(second,TYPE_ATTRS)&(TYPEF_CONST|TYPEF_VOLATILE)));
    if(firstkind!=secondkind || !(int)qualified)
        return 0;
    /* arithmetic and void kinds: equal kinds are enough (C++ also compares the
       TYPE_MEMBER_CLASS word, ignoring qualifiers there) */
    if(firstkind<=TK_VOID && (!CPP_MODE ||
        TYPES_COMPATIBLE(TYPE_W(first,TYPE_MEMBER_CLASS),TYPE_W(second,TYPE_MEMBER_CLASS),1)))
        return 1;
    /* below the top level only mode 2 survives: mode 1 becomes 0 */
    if(mode!=2)
        mode=0;
    switch(TYPE_W(first,TYPE_KIND)) {
#ifdef TC101       /* the word that names the enum or class body in 1.01's type records */
    case TK_ENUM:
        return TYPE_W(first,TYPE_TARGET)==TYPE_W(second,TYPE_TARGET);
    case TK_STRUCT:
    case TK_UNION:
        return TYPE_W(first,TYPE_TAG_BODY)==TYPE_W(second,TYPE_TAG_BODY);
#else
    case TK_ENUM:
        return CLASS_BODY(first)==CLASS_BODY(second);
    case TK_STRUCT:
    case TK_UNION:
        return CLASS_BODY(first)==CLASS_BODY(second);
#endif
    case TK_ARRAY:
        return (TYPE_L(first,TYPE_ARRAY_COUNT)==TYPE_L(second,TYPE_ARRAY_COUNT) || TYPE_L(first,TYPE_ARRAY_COUNT)==0 ||
                TYPE_L(second,TYPE_ARRAY_COUNT)==0) &&
            TYPES_COMPATIBLE(TYPE_W(first,TYPE_TARGET),TYPE_W(second,TYPE_TARGET),mode);
    /* near pointers must also agree on their segment mode and on the base name of a
       based pointer (POOL_HASH strings), then fall through to the common pointer test */
    case TK_NEAR_PTR:
        if(TYPE_B(first,TYPE_PTR_MODE)!=TYPE_B(second,TYPE_PTR_MODE))
            return 0;
        if(TYPE_W(first,TYPE_PTR_BASE) || TYPE_W(second,TYPE_PTR_BASE)) {
            if(!TYPE_W(first,TYPE_PTR_BASE) || !TYPE_W(second,TYPE_PTR_BASE) ||
                STRING_COMPARE(AT_NAME(POOL_HASH,TYPE_W(first,TYPE_PTR_BASE)),
                    AT_NAME(POOL_HASH,TYPE_W(second,TYPE_PTR_BASE)))!=0)
                return 0;
        }
    case TK_SEG_PTR:
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
#ifndef TC101
        /* references to arrays need equal element counts; pointer and reference must not
           be mixed; then the targets must be compatible */
        if((TYPE_B(first,TYPE_ATTRS)&TYPEF_REFERENCE) && TYPE_W(TYPE_W(first,TYPE_TARGET),TYPE_KIND)==TK_ARRAY &&
            TYPE_W(TYPE_W(second,TYPE_TARGET),TYPE_KIND)==TK_ARRAY &&
            TYPE_L(TYPE_W(first,TYPE_TARGET),TYPE_ARRAY_COUNT)!=TYPE_L(TYPE_W(second,TYPE_TARGET),TYPE_ARRAY_COUNT))
            return 0;
#endif
        return (TYPE_B(first,TYPE_ATTRS)&TYPEF_REFERENCE)==(TYPE_B(second,TYPE_ATTRS)&TYPEF_REFERENCE) &&
            TYPES_COMPATIBLE(TYPE_W(first,TYPE_TARGET),TYPE_W(second,TYPE_TARGET),mode);
    case TK_FUNCTION:
        if(!TYPES_COMPATIBLE(TYPE_W(first,TYPE_TARGET),TYPE_W(second,TYPE_TARGET),mode))
            return 0;
        /* far/near and the calling convention must agree; in C++ so must the class of a
           member function */
        if((TYPE_B(first,TYPE_FUNC_FLAGS)&(FUNCF_FAR|FUNCF_NEAR))!=(TYPE_B(second,TYPE_FUNC_FLAGS)&(FUNCF_FAR|FUNCF_NEAR)) ||
            TYPE_B(first,TYPE_CALL_CONV)!=TYPE_B(second,TYPE_CALL_CONV))
            return 0;
        if(CPP_MODE && TYPE_W(first,TYPE_MEMBER_CLASS)!=TYPE_W(second,TYPE_MEMBER_CLASS))
            return 0;
        /* one side has no prototype: C accepts it when the other side's parameters
           survive default promotion; C++ always accepts it */
        if(TYPE_B(first,TYPE_FUNC_FLAGS)&FUNCF_NO_PROTOTYPE)
            return CPP_MODE || MATCHES_UNPROTOTYPED(second);
        if(TYPE_B(second,TYPE_FUNC_FLAGS)&FUNCF_NO_PROTOTYPE)
            return CPP_MODE || MATCHES_UNPROTOTYPED(first);
        if((TYPE_B(first,TYPE_FUNC_FLAGS)&FUNCF_ELLIPSIS)!=(TYPE_B(second,TYPE_FUNC_FLAGS)&FUNCF_ELLIPSIS))
            return 0;
        firstparameter=TYPE_W(first,TYPE_PARAMS);
        secondparameter=TYPE_W(second,TYPE_PARAMS);
        /* walk both parameter lists in step. An array parameter, or an unqualified pointer,
           is compared by its element / target type, so int a[] matches int *a. */
        while(firstparameter && secondparameter) {
            firsttype=FORMAL_W(firstparameter,FORMAL_TYPE);
            secondtype=FORMAL_W(secondparameter,FORMAL_TYPE);
            /* match: the "|| 0" does nothing, but the IDE has the extra jump it gives. Probably what
               is left of a macro (inferred) */
            if((TYPE_W(firsttype,TYPE_KIND)==TK_ARRAY ||
                    ((EXPR_FLAGS[TYPE_W(firsttype,TYPE_KIND)]&POINTER_KIND) && TYPE_B(firsttype,TYPE_ATTRS)==0)) &&
                (TYPE_W(secondtype,TYPE_KIND)==TK_ARRAY ||
                    ((EXPR_FLAGS[TYPE_W(secondtype,TYPE_KIND)]&POINTER_KIND) && (TYPE_B(secondtype,TYPE_ATTRS)==0 || 0)))) {
                if(TYPE_W(firsttype,TYPE_KIND)==TK_ARRAY)
                    firsttype=ARRAY_ELEMENT(firsttype);
                else
                    firsttype=POINTER_TARGET(firsttype);
                if(TYPE_W(secondtype,TYPE_KIND)==TK_ARRAY)
                    secondtype=ARRAY_ELEMENT(secondtype);
                else
                    secondtype=POINTER_TARGET(secondtype);
            }
            if(TYPE_B(first,TYPE_FUNC_FLAGS)&FUNCF_NO_PROTOTYPE)
                secondtype=PROMOTED_ARGUMENT_TYPE(secondtype);
            else if(TYPE_B(second,TYPE_FUNC_FLAGS)&FUNCF_NO_PROTOTYPE)
                firsttype=PROMOTED_ARGUMENT_TYPE(firsttype);
            if(!TYPES_COMPATIBLE(firsttype,secondtype,mode))
                return 0;
            firstparameter=FORMAL_W(firstparameter,FORMAL_NEXT);
            secondparameter=FORMAL_W(secondparameter,FORMAL_NEXT);
        }
        /* both lists must end together */
        return firstparameter==secondparameter;
    default:
        return 0;
    }
}

/* CPP_TYPE_ALIGNMENT: returns 2 when word alignment is on and the type is bigger than one
   byte, else 1 (bytes). */
unsigned int far pascal CPP_TYPE_ALIGNMENT(unsigned int type)
{
    return BCC_PACK_FLAG && TYPE_SIZE(type)>1L?2:1;
}

#ifndef IDE     /* it is in the segment of the name pool there */
/* TYPE_SIZE: size of type in bytes (0 for a null type). Arrays multiply the element
   size by the count (0 for an array of unknown size); struct/union read their size from
   the tag body (TAG_SIZE); an enum has the size of its underlying type; a data member
   pointer (near pointer, TO_MEMBER, to a non-function) is as big as an unsigned int
   (its row in KIND_SIZE_TABLE), a member function pointer as big as
   MEMBER_PTR_CLASS_TYPE. All other kinds come from KIND_SIZE_TABLE. */
long far pascal TYPE_SIZE(register unsigned int type)
{
    if(!type)
        return 0L;
    switch(TYPE_W(type,TYPE_KIND)) {
    case TK_ARRAY:
        return TYPE_SIZE(TYPE_W(type,TYPE_TARGET))*TYPE_L(type,TYPE_ARRAY_COUNT);
    case TK_STRUCT:
    case TK_UNION:
#ifdef TC101
        return (long)TAG_W(TYPE_W(type,TYPE_TAG_BODY),TAG_SIZE);
#else
        return (long)TAG_W(CLASS_BODY(type),TAG_SIZE);
#endif
    case TK_NEAR_PTR:
        if(TYPE_B(type,TYPE_PTR_MODE)==TO_MEMBER) {
            if(TYPE_W(TYPE_W(type,TYPE_TARGET),TYPE_KIND)!=TK_FUNCTION)
                return KIND_SIZE_TABLE[TK_UINT*4];
            return TYPE_SIZE(MEMBER_PTR_CLASS_TYPE);
        }
        break;
    case TK_ENUM:
        return TYPE_SIZE(ENUM_BASE_TYPE(type));
    }
    return KIND_SIZE_TABLE[TYPE_W(type,TYPE_KIND)*4];
}
#endif
