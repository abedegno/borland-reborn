/* segment: 6 at 122F */
/* opts: -b- */
/* in BCC: in BASES.C */
/* in the IDE: 157 at 0E24 */
/* CPPTYPE.C: pointers to members, and member functions */
#include "TREES.H"
#include "CPP.H"
#include "TYPES.H"
#include "TOKEN.H"

enum Bases { LAST_BASES = BASES_VIRTUAL };      /* BASES_...; with -b- it is a byte */

TYPE far pascal NEW_MEMBER_PTR_TYPE(TYPE target, TYPE owner, byte bases, int flags)
{
    TYPE type = KEEP_ALLOC(RECORD_SIZES[TK_MEMBER_PTR], KEEP_TYPE);

    type->kind = TK_MEMBER_PTR;
    AS_MEMBER_PTR(type)->target = target;
    AS_MEMBER_PTR(type)->owner = owner;
    AS_MEMBER_PTR(type)->flags = flags;
    AS_MEMBER_PTR(type)->bases = bases;
    return type;
}

/* a pointer to a function, or the offset of a variable; and then what the base classes need */
int far pascal MEMBER_PTR_SIZE(TYPE type)
{
    TYPE target = AS_MEMBER_PTR(type)->target;
    int size;
    enum Bases bases = AS_MEMBER_PTR(type)->bases;

    if (target->kind == TK_FUNCTION) {
        size = KIND_SIZES[AS_MEMBER_PTR(type)->flags & MPF_FAR ? TK_FAR_PTR : TK_NEAR_PTR].size;
        switch (bases) {
        case BASES_VIRTUAL:
            size += KIND_SIZES[TK_UINT].size;
            /* fall through */
        case BASES_MULTIPLE:
            size += KIND_SIZES[TK_UINT].size;
            break;
        default:
            break;
        }
    } else {
        size = KIND_SIZES[TK_UINT].size;
        if (bases == BASES_VIRTUAL)
            size <<= 1;
    }
    return size;
}

/* whether two member functions have the same type, apart from the class of their `this' */
int far pascal SAME_MEMBER_FUNCTION(TYPE a, TYPE b)
{
    struct Param far *a_param, far *b_param;

    if (!TYPES_COMPATIBLE(a->target, b->target, COMPARE_EXACTLY))
        return 0;
    if ((a->attributes & ~0xB2) != (b->attributes & ~0xB2))
        return 0;
    if (a->mode != b->mode)
        return 0;
    a_param = a->more.params;
    b_param = b->more.params;
    a_param = a_param->next;
    if (b_param && b_param->name == KEYWORDS[TOK_THIS])
        b_param = b_param->next;
    while (a_param && b_param) {
        if (a_param->type != b_param->type && !TYPES_COMPATIBLE(a_param->type, b_param->type, COMPARE_EXACTLY))
            return 0;
        a_param = a_param->next;
        b_param = b_param->next;
    }
    return a_param == b_param;
}
