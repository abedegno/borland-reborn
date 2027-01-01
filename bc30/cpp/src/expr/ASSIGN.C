/* segment: 6 at 0000 */
/* in BCC: 28 at 0000 */
/* in the IDE: 155 at 0000 */
/* opts: -b- */
/* ASSIGN.C: converting a value to the type of the variable, parameter or cast that takes it, with the warnings for that */
#define ASSIGN_C
#include "TREES.H"
#include "CPP.H"
#include "TYPES.H"
#include "EXPRPARS.H"
#ifdef BCC
#include "COMPILER.H"
#include "DECL.H"
#include "DIAG.H"
#include "OPTIONS.H"
#include "DEBUGEXP.H"
extern int UNEVALUATED;

enum Bases { LAST_BASES = BASES_VIRTUAL };      /* BASES_...; with -b- it is a byte */
#endif

#ifdef IDE
/* in an expression of the debugger a near or a _seg address, as a number, becomes a far one: a near one is in the data segment of
   the program */
#define MAKE_ADDRESS_FAR(value, from, to) \
    if (COMPILER_USE == USE_EXPRESSION && value->op == EOP_CONST && to == TK_FAR_PTR && from != TK_FAR_PTR) { \
        if (from == TK_SEG_PTR) { \
            value->left.words.high = value->left.words.low; \
            value->left.words.low = 0; \
            return value; \
        } else if (DEBUG_STATE == DEBUG_STOPPED) { \
            value->left.number = (unsigned long) DEBUG_DS << 16 | value->left.words.low; \
            return value; \
        } else \
            REPORT_ERROR(MSG_NO_PROGRAM_RUNNING); \
    }
#endif

EXPR far pascal CONVERT_FOR_ASSIGNMENT(EXPR value, TYPE type, int explicit)
{
    TYPE old;
    int from, to;
#ifdef BCC
    TYPE written;

    written = value->type;
    if (CPLUSPLUS) {
        if (value->op >= EOP_OVERLOADED)
            return REPORT_OVERLOADED_USE(value);
        if (value->op == EOP_MEMBER_NAME) {
            value = RESOLVE_MEMBER_NAME(value);
            written = value->type;
        }
        if ((KIND_FLAGS[type->kind] & KF_POINTER) && (type->attributes & TA_REFERENCE)) {
            if (value->flags & EF_IMPLICIT) {
                EXPR inner = value->left.expr;

                /* the address of what a reference stands for is the reference */
                if (inner->op == EOP_DEREF) {
                    inner = inner->left.expr;
                    if ((KIND_FLAGS[inner->type->kind] & KF_POINTER) && (inner->type->attributes & TA_REFERENCE))
                        value = inner;
                }
            }
            UNEVALUATED++;
            value = SIMPLIFY_EXPRESSION(value);
            UNEVALUATED--;
            goto simplified;
        }
    }
#endif
    value = SIMPLIFY_EXPRESSION(value);
#ifdef BCC
simplified:
#endif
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
    case TK_STRUCT:
#ifdef BCC
        if (CPLUSPLUS) {
            if (AS_STRUCT(type)->flags & STF_CONSTRUCTOR) {
                SYMBOL symbol;
                EXPR address;

                if (written->kind == TK_ENUM) {
                    old = written;
                    value->type = old;
                    value->kind = TK_ENUM;
                }
                symbol = FIND_USER_CONVERSION(type, 0, old, value->flags, 1, 1);
                if (CONVERSION_FAILED)
                    return MAKE_ERROR_NODE();
                if (symbol && symbol->storage == SC_MEMBER && FUNCTION_KIND(symbol) == FK_CONVERSION)
                    break;
                symbol = NEW_TEMPORARY(type);
                symbol->flags |= SYMF_USED;
                address = ADDRESS_OF(MAKE_SYMBOL_NODE(symbol));
                value = MAKE_CONSTRUCTOR_CALL(address, type, value, 1);
                if (value->op == EOP_ERROR)
                    return value;
                value->flags |= 0x8080;
                TEMPORARY_OF(value) = symbol;
                if (type->kind == TK_STRUCT && (AS_STRUCT(type)->flags & STF_DESTRUCTOR))
                    DESTROY_LATER(symbol, type);
                return value;
            }
            if (from == TK_STRUCT)
                break;
        }
        /* fall through */
#endif
    case TK_ARRAY:
    case TK_FUNCTION:
        return CPLUSPLUS ? REJECT_CONVERSION(value, type, explicit) : REPORT_EXPR_ERROR(MSG_INCOMPATIBLE_TYPES);
    case TK_NEAR_PTR:
    case TK_SEG_PTR:
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
        if (old->kind == TK_NEAR_PTR && old->more.base && to == TK_FAR_PTR)
            value = APPLY_BASED_POINTER(value);
#ifdef BCC
        if (value->kind == TK_FAR_PTR && !explicit)
            value = MAKE_POINTER_NEAR(value);
        if ((type->attributes & TA_REFERENCE) && explicit &&
            !((KIND_FLAGS[old->kind] & KF_POINTER) && (old->attributes & TA_REFERENCE))) {
            if (!IS_LVALUE(value))
                return REJECT_CONVERSION(value, type, explicit);
            if (value->kind == TK_STRUCT && value->type != type->target) {
                SYMBOL conversion = FIND_USER_CONVERSION(type, 0, old, value->flags, 1, 1);

                if (CONVERSION_FAILED)
                    return MAKE_ERROR_NODE();
                if (conversion)
                    return CALL_CONVERSION(value, conversion);
            }
            value = ADDRESS_OF(value);
        }
#endif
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
                unsigned from_volatile = old->attributes, from_const;
                unsigned to_volatile = type->attributes, to_const;

                from_const = from_volatile & TA_CONST;
                to_const = to_volatile & TA_CONST;
                from_volatile &= TA_VOLATILE;
                to_volatile &= TA_VOLATILE;
                if (to_volatile < from_volatile || to_const < from_const) {
                    if (CPLUSPLUS)
                        return REJECT_CONVERSION(value, type, explicit);
                    REPORT_WARNING(MSG_SUSPICIOUS_POINTER);
                    goto reported;
                }
            }
            if (!POINTERS_COMPATIBLE(value, type, COMPARE_ASSIGN)) {
#ifdef BCC
                if (CPLUSPLUS) {
                    TYPE from_target = old->target, to_target = type->target;

                    /* match: as if (...) {...} the program pushes to_target below from a register */
                    if (!(from_target->kind == TK_STRUCT && to_target->kind == TK_STRUCT))
                        ;
                    else {
                        if (IS_DERIVED_FROM(from_target, to_target, 0)) {
                            if (!IS_ACCESSIBLE_BASE(from_target, to_target) && (!explicit || !IS_ONE_BASE(from_target, to_target)))
                                return REJECT_CONVERSION(value, type, explicit);
                            value = CONVERT_TO_BASE(value, to_target, to_target, type->attributes & TA_REFERENCE, 1);
                            if (value->type == type)
                                return value;
                            if (value->kind > type->kind) {
                                if (type->kind < TK_FAR_PTR) {
                                    if (!explicit)
                                        return REJECT_CONVERSION(value, type, explicit);
                                } else if (!explicit)
                                    REPORT_WARNING(MSG_SUSPICIOUS_POINTER);
                            }
                            goto reported;
                        }
                        if (IS_DERIVED_FROM(to_target, from_target, 0)) {
                            if (!explicit || !IS_ONE_BASE(to_target, from_target) || BASE_IS_VIRTUAL)
                                return REJECT_CONVERSION(value, type, explicit);
                            return CONVERT_TO_DERIVED(value, type, 1);
                        }
                    }
                }
#endif
                if (explicit)
                    goto reported;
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
#ifdef IDE
        MAKE_ADDRESS_FAR(value, from, to)
#endif
        if (value->op == EOP_ADDR && from == to && TYPES_COMPATIBLE(old->target, type->target, COMPARE_ASSIGN)) {
            value->type = type;
#ifdef IDE
            if (COMPILER_USE == USE_EXPRESSION)
                value->left.expr->kind = TK_INT;
#endif
            return value;
        }
        return CONVERT_EXPR_TO_TYPE(value, type);
#ifdef BCC
    case TK_MEMBER_PTR:
        if (from == TK_MEMBER_PTR) {
            int from_flags = AS_MEMBER_PTR(old)->flags, to_flags = AS_MEMBER_PTR(type)->flags;
            TYPE from_target, to_target, from_owner, to_owner;

            if ((from_flags & MPF_FAR) != (to_flags & MPF_FAR))
                return REJECT_CONVERSION(value, type, explicit);
            if ((from_flags & 3) != (to_flags & 3) && !explicit)
                return REJECT_CONVERSION(value, type, explicit);
            from_target = AS_MEMBER_PTR(old)->target;
            to_target = AS_MEMBER_PTR(type)->target;
            if (from_target->kind == TK_FUNCTION && to_target->kind == TK_FUNCTION) {
                if (!SAME_MEMBER_FUNCTION(from_target, to_target))
                    goto other_target;
                if (!TYPES_COMPATIBLE(from_target->target, to_target->target, COMPARE_EXACTLY))
                    goto other_target;
            } else if (!TYPES_COMPATIBLE(from_target, to_target, COMPARE_EXACTLY)) {
            other_target:
                if (!explicit)
                    return REJECT_CONVERSION(value, type, explicit);
            }
            from_owner = AS_MEMBER_PTR(old)->owner;
            to_owner = AS_MEMBER_PTR(type)->owner;
            if (AS_MEMBER_PTR(old)->bases > AS_MEMBER_PTR(type)->bases) {
                enum Bases bases = AS_MEMBER_PTR(old)->bases;

                /* a bug, only read in the code: the size is that of the class, but read from the pointer type, where it is a part of
                   the address of the target */
                if (AS_STRUCT(old)->size) {
                    if (bases == BASES_VIRTUAL) {
                        if (!(AS_STRUCT(from_owner)->flags & STF_VIRTUAL_BASES)) {
                            bases = BASES_MULTIPLE;
                            old = NEW_MEMBER_PTR_TYPE(AS_MEMBER_PTR(old)->target, from_owner, bases, AS_MEMBER_PTR(old)->flags);
                            goto bases_fit;
                        }
                    } else if (bases == BASES_MULTIPLE) {
                        if (!HAS_SEVERAL_BASES(from_owner)) {
                            bases = BASES_SINGLE;
                            old = NEW_MEMBER_PTR_TYPE(AS_MEMBER_PTR(old)->target, from_owner, bases, AS_MEMBER_PTR(old)->flags);
                            goto bases_fit;
                        }
                    }
                }
                if (!explicit)
                    return REJECT_CONVERSION(value, type, explicit);
            }
        bases_fit:
            if (from_owner == to_owner) {
                if (value->op == EOP_MEMBER_PTR_CONST) {
                    value->type = type;
                    return value;
                }
                value = MAKE_MEMBER_PTR_CONVERSION(value, 0, 0);
                value->type = type;
                return value;
            }
            if (IS_DERIVED_FROM(to_owner, from_owner, 1)) {
                int offset, virtual_offset;

                offset = BASE_OFFSET(to_owner, from_owner, (int _ss *) &virtual_offset);

                if (offset == -1)
                    return MAKE_ERROR_NODE();
                switch (AS_MEMBER_PTR(type)->bases) {
                case BASES_SINGLE:
                    if (offset && from_target->kind == TK_FUNCTION)
                        return REJECT_CONVERSION(value, type, explicit);
                    /* fall through */
                case BASES_MULTIPLE:
                    if (virtual_offset)
                        return REJECT_CONVERSION(value, type, explicit);
                    /* fall through */
                case BASES_VIRTUAL:
                    break;
                }
                return ADJUST_MEMBER_PTR(value, offset, virtual_offset, type);
            }
            if (!explicit)
                return REJECT_CONVERSION(value, type, explicit);
            if (IS_DERIVED_FROM(from_owner, to_owner, 1)) {
                int offset, virtual_offset;

                offset = BASE_OFFSET(from_owner, to_owner, (int _ss *) &virtual_offset);

                if (offset == -1)
                    return MAKE_ERROR_NODE();
                return ADJUST_MEMBER_PTR(value, -offset, -virtual_offset, type);
            }
        } else if (value->op == EOP_CONST && value->left.number == 0)
            return MAKE_MEMBER_PTR_CONSTANT(type, 0, 0, 0, 0, 0);
        return REJECT_CONVERSION(value, type, explicit);
#endif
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
#ifdef IDE
        MAKE_ADDRESS_FAR(value, from, to)
#endif
        break;
    case TK_FLOAT:
    case TK_DOUBLE:                     /* bug: long double is missing */
        if (KIND_FLAGS[to] & KF_POINTER)
            REPORT_ERROR(MSG_INCOMPATIBLE_TYPES);
        break;
    case TK_VOID:
        return REPORT_EXPR_ERROR(MSG_VOID_VALUE);
    case TK_STRUCT:
#ifdef BCC
        if (CPLUSPLUS) {
            SYMBOL conversion = FIND_USER_CONVERSION(type, 0, old, value->flags, 0, 1);

            if (CONVERSION_FAILED)
                return MAKE_ERROR_NODE();
            if (conversion)
                return CALL_CONVERSION(value, conversion);
        }
#endif
        return CPLUSPLUS ? REJECT_CONVERSION(value, type, explicit) : REPORT_EXPR_ERROR(MSG_INCOMPATIBLE_TYPES);
#ifdef BCC
    case TK_MEMBER_PTR:
        return REJECT_CONVERSION(value, type, explicit);
#endif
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

#ifdef BCC
#include "ASSIGN.INC"
#else
/* C++: the compiler writes the names of both types here */
EXPR far pascal REJECT_CONVERSION(EXPR value, TYPE type, int explicit)
{
    return REPORT_EXPR_ERROR(MSG_INCOMPATIBLE_TYPES);
}
#endif
