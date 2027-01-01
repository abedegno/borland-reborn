/* segment: 6 at 0A42 */
/* in BCC: in TYPES.C */
/* in the IDE: in TYPES.C */
/* TYPECOMP.C: whether two types go together */
#include "TREES.H"
#include "CPP.H"
#include "TYPES.H"

/* whether a function may also be declared without its parameters: each must have a type that is passed unchanged then */
static int near pascal PARAMS_UNCHANGED_BY_PROMOTE(TYPE function)
{
    struct Param far *param;

    for (param = function->more.params; param; param = param->next) {
        int kind = param->type->kind;
        if (kind < TK_INT) {
            if (LANGUAGE == LANG_ANSI)
                return 0;
        } else if (kind == TK_FLOAT)
            return 0;
    }
    return 1;
}

/* Of the same type, as strict says:
   COMPARE_EXACTLY      const and volatile of what the pointers point to must be equal, too
   COMPARE_ASSIGN       b may have them where a does not
   COMPARE_TARGETS      the same, but not at the first pointer
   COMPARE_LOOSELY      equal, but void * is also char *, and the segments of near pointers need not be known */
int far pascal TYPES_COMPATIBLE(TYPE a, TYPE b, byte strict)
{
    TYPE a_target, b_target;
    byte a_flags, b_flags;
    struct Param far *a_param, far *b_param;
    int param_strict;

    do {
        if (a == b)
            return 1;
        if (a->kind != b->kind)
            return 0;
        switch (a->kind) {
        case TK_ARRAY:
            if (a->more.count != b->more.count && a->more.count && b->more.count)
                return 0;
            a = a->target;
            b = b->target;
            break;
        case TK_STRUCT:
        case TK_ENUM:
            return 0;
        case TK_TEMPLATE_PARAM:
            return a->debug_id == b->debug_id;
        case TK_FUNCTION:
            if (a->mode != b->mode)
                return 0;
            a_flags = a->attributes & (FF_FAR | FF_ELLIPSIS | FF_NO_PROTOTYPE | FF_NEAR);
            b_flags = b->attributes & (FF_FAR | FF_ELLIPSIS | FF_NO_PROTOTYPE | FF_NEAR);
            if ((a_flags & ~FF_NO_PROTOTYPE) != (b_flags & ~FF_NO_PROTOTYPE))
                return 0;
            a_flags &= FF_NO_PROTOTYPE;
            b_flags &= FF_NO_PROTOTYPE;
            if (a_flags) {
                if (!b_flags && !PARAMS_UNCHANGED_BY_PROMOTE(b))
                    return 0;
            } else if (b_flags) {
                if (!a_flags && !PARAMS_UNCHANGED_BY_PROMOTE(a))
                    return 0;
            } else {
                param_strict = strict;
                if (strict != COMPARE_LOOSELY)
                    param_strict = COMPARE_EXACTLY;
                for (a_param = a->more.params, b_param = b->more.params; a_param && b_param; a_param = a_param->next, b_param = b_param->next)
                    if (!TYPES_COMPATIBLE(a_param->type, b_param->type, param_strict))
                        return 0;
                if (a_param != b_param)
                    return 0;
            }
            a = a->target;
            b = b->target;
            break;
        case TK_NEAR_PTR:
            if (a->more.base == 0) {
                if (b->more.base)
                    return 0;
            } else if (b->more.base == 0 || STRING_COMPARE(a->more.base, b->more.base) != 0)
                return 0;
            /* fall through */
        case TK_SEG_PTR:
        case TK_FAR_PTR:
        case TK_HUGE_PTR:
            {
                int a_segment = a->mode;
                int b_segment = b->mode;

                if (a_segment != b_segment) {
                    if (strict != COMPARE_LOOSELY)
                        return 0;
                    if ((MODEL_FAR_DATA || DS_IS_NOT_SS) && !SS_EQUALS_DS)
                        return 0;
                    if ((a_segment == PM_DATA || a_segment == PM_STACK) && (b_segment == PM_DATA || b_segment == PM_STACK))
                        return 1;
                }
            }
            a_target = a->target;
            b_target = b->target;
            switch (strict) {
            case COMPARE_LOOSELY:
                if (a->attributes != b->attributes)
                    return 0;
                if (a_target->kind == TK_VOID && b_target->kind <= TK_UCHAR || a_target->kind <= TK_UCHAR && b_target->kind == TK_VOID)
                    return 1;
                break;
            case COMPARE_ASSIGN:
                if ((a->attributes & TA_CONST) > (b->attributes & TA_CONST) ||
                    (a->attributes & TA_VOLATILE) > (b->attributes & TA_VOLATILE))
                    return 0;
                break;
            case COMPARE_EXACTLY:
                if (a->attributes != b->attributes)
                    return 0;
            }
            a = a_target;
            b = b_target;
            break;
        case TK_MEMBER_PTR:
            if (AS_MEMBER_PTR(a)->flags != AS_MEMBER_PTR(a)->flags)     /* bug: compares a with itself */
                return 0;
            if (AS_MEMBER_PTR(a)->owner != AS_MEMBER_PTR(b)->owner)
                return 0;
            a = AS_MEMBER_PTR(a)->target;
            b = AS_MEMBER_PTR(b)->target;
        }
        if (strict == COMPARE_TARGETS)
            strict = COMPARE_ASSIGN;
    } while (a && b);
    return a == b;
}

/* of two declarations of the same thing, the type that says more */
TYPE far pascal FULLER_TYPE(TYPE a, TYPE b)
{
    if (a->kind == TK_FUNCTION) {
        if (a->more.params == 0 && (b->more.params || (b->attributes & FF_NO_PROTOTYPE) == 0))
            return b;
        return a;
    }
    if (a->kind == TK_ARRAY) {
        if (a->more.count == 0)
            return b;
        else
            return a;
    } else
        return a;
}
