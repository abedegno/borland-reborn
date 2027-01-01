/* segment: 6 at 0000 */
/* in BCC: 28 at 0000 */
/* ASSIGN.C: converting a value to the type of the variable, parameter or cast that takes it, with the warnings for that */
#include "TREES.H"
#include "CPP.H"
#include "TYPES.H"
#include "EXPRPARS.H"

EXPR far pascal CONVERT_FOR_ASSIGNMENT(EXPR value, TYPE type, int explicit)
{
    TYPE old;
    int from, to;

    value = SIMPLIFY_EXPRESSION(value);
    if (value->op == EOP_ERROR)
        return value;
    old = value->type;
    if (old == type) {
        if (CPLUSPLUS && type->kind == TK_STRUCT && (AS_STRUCT(type)->flags & 0x20) && (value->flags & (TA_CONST | TA_VOLATILE)))
            ;                           /* a class that is copied in a way of its own */
        else {
            if (LANGUAGE == LANG_ANSI && IS_LVALUE(value))
                value = MAKE_NODE(EOP_CAST, type, value, 0);
            value->flags &= ~(TA_CONST | TA_VOLATILE);
            return value;
        }
    }
    from = value->kind;
    to = type->kind;
    if (from == 0)
        return MAKE_ERROR_NODE();
    switch (to) {
    case TK_VOID:
        return MAKE_NODE(EOP_CAST, type, value, 0);
    case TK_ARRAY:
    case TK_FUNCTION:
    case TK_STRUCT:
        return CPLUSPLUS ? REJECT_CONVERSION(value, type, explicit) : REPORT_EXPR_ERROR(MSG_INCOMPATIBLE_TYPES);
    case TK_NEAR_PTR:
    case TK_SEG_PTR:
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
        if (old->kind == TK_NEAR_PTR && old->more.base && to == TK_FAR_PTR)
            value = APPLY_BASED_POINTER(value);
        from = value->kind;
        old = value->type;
        if (value->op == EOP_CONST && value->left.number == 0 && (from != TK_NEAR_PTR || to != TK_FAR_PTR && to != TK_HUGE_PTR)) {
            value->type = type;
            value->kind = to;
            return value;
        }
        if (KIND_FLAGS[from] & KF_INTEGER) {
            if (explicit) {
                if (CPLUSPLUS && TYPE_SIZE(old) > TYPE_SIZE(type))
                    return REJECT_CONVERSION(value, type, explicit);
            } else if (CPLUSPLUS)
                return REJECT_CONVERSION(value, type, explicit);
            else if (to != TK_FAR_PTR && (from == TK_LONG || from == TK_ULONG))
                REPORT_ERROR(MSG_NONPORTABLE_POINTER_ERROR);
            else
                REPORT_WARNING(MSG_NONPORTABLE_POINTER);
        } else {
            if (!(KIND_FLAGS[from] & KF_POINTER))
                break;
            if (!explicit && type->target->kind != TK_VOID) {
                unsigned from_volatile = old->attributes, to_volatile = type->attributes;
                unsigned from_const = from_volatile & TA_CONST, to_const = to_volatile & TA_CONST;

                from_volatile &= TA_VOLATILE;
                to_volatile &= TA_VOLATILE;
                if (to_volatile < from_volatile || to_const < from_const) {
                    if (CPLUSPLUS)
                        return REJECT_CONVERSION(value, type, explicit);
                    REPORT_WARNING(MSG_SUSPICIOUS_POINTER);
                    goto reported;
                }
            }
            if (!POINTERS_COMPATIBLE(value, type, COMPARE_ASSIGN) && !explicit) {
                if (old->target->kind <= TK_UCHAR && type->target->kind <= TK_UCHAR && POINTER_KINDS_COMPATIBLE(old, type))
                    REPORT_WARNING(MSG_CHAR_SIGNS_MIXED);
                else {
                    if (CPLUSPLUS && !(old->kind == TK_HUGE_PTR && type->kind == TK_FAR_PTR &&
                        TYPES_COMPATIBLE(old->target, type->target, COMPARE_ASSIGN)))
                        return REJECT_CONVERSION(value, type, explicit);
                    REPORT_WARNING(MSG_SUSPICIOUS_POINTER);
                }
            }
        }
    reported:
        if (value->op == EOP_ADDR && from == to && TYPES_COMPATIBLE(old->target, type->target, COMPARE_ASSIGN)) {
            value->type = type;
            return value;
        }
        return CONVERT_EXPR_TO_TYPE(value, type);
    }
    switch (from) {
    case TK_LONG:
    case TK_ULONG:
        if ((to == TK_INT || to == TK_UINT) && !explicit && !(value->op == EOP_CONST && value->left.number == 0))
            REPORT_WARNING(MSG_MAY_LOSE_DIGITS);
        break;
    case TK_NEAR_PTR:
    case TK_SEG_PTR:
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
        if (KIND_FLAGS[to] & KF_REAL)
            return CPLUSPLUS ? REJECT_CONVERSION(value, type, explicit) : REPORT_EXPR_ERROR(MSG_INCOMPATIBLE_TYPES);
        if ((KIND_FLAGS[to] & KF_INTEGER) && !explicit) {
            if (CPLUSPLUS)
                return REJECT_CONVERSION(value, type, explicit);
            if (KIND_SIZES[from].size == KIND_SIZES[to].size)
                REPORT_WARNING(MSG_NONPORTABLE_POINTER);
            else
                REPORT_ERROR(MSG_NONPORTABLE_POINTER_ERROR);
        }
        break;
    case TK_FLOAT:
    case TK_DOUBLE:                     /* bug: long double is missing */
        if (KIND_FLAGS[to] & KF_POINTER)
            REPORT_ERROR(MSG_INCOMPATIBLE_TYPES);
        break;
    case TK_VOID:
        return REPORT_EXPR_ERROR(MSG_VOID_VALUE);
    case TK_STRUCT:
        return CPLUSPLUS ? REJECT_CONVERSION(value, type, explicit) : REPORT_EXPR_ERROR(MSG_INCOMPATIBLE_TYPES);
    }
    return CONVERT_EXPR_TO_TYPE(value, type);
}

/* whether the one kind of pointer can hold the other */
int far pascal POINTER_KINDS_COMPATIBLE(TYPE from, TYPE to)
{
    switch (to->kind) {
    case TK_NEAR_PTR:
        if (from->kind == TK_NEAR_PTR) {
            int from_segment = from->mode, to_segment = to->mode;

            if (from_segment == to_segment)
                return 1;
            if ((MODEL_FAR_DATA || DS_IS_NOT_SS) && !SS_EQUALS_DS)
                return 0;
            if ((from_segment == PM_DATA || from_segment == PM_STACK) && (to_segment == PM_DATA || to_segment == PM_STACK))
                return 1;
        }
        return 0;
    case TK_FAR_PTR:
        if (from->kind == TK_HUGE_PTR && to->target->kind != TK_VOID)
            return 0;
        return 1;
    case TK_HUGE_PTR:
        return 1;
    case TK_SEG_PTR:
        if (from->kind == TK_SEG_PTR)
            return 1;
        return 0;
    }
    return 0;
}

int far pascal POINTERS_COMPATIBLE(EXPR value, TYPE type, byte strict)
{
    TYPE from = value->type;

    if (!POINTER_KINDS_COMPATIBLE(from, type))
        return 0;
    if (type->target->kind == TK_VOID) {
        if (!CPLUSPLUS)
            return 1;
        if (!(from->attributes & ~type->attributes & (TA_CONST | TA_VOLATILE)))
            return 1;
    }
    if (from->target->kind == TK_VOID && (strict == COMPARE_LOOSELY || !CPLUSPLUS || IS_NULL_POINTER(value)))
        return 1;
    return TYPES_COMPATIBLE(from->target, type->target, strict);
}

/* C++: here the compiler would look for a conversion function of a class */
EXPR far pascal REJECT_CONVERSION(EXPR value, TYPE type, int explicit)
{
    return REPORT_EXPR_ERROR(MSG_INCOMPATIBLE_TYPES);
}
