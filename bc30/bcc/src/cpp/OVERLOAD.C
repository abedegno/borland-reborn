/* in BCC: 45 at 04F1 */
/* OVERLOAD.C: which of several functions with one name fits the arguments of a call best, and which function of a class converts a value.
   For every argument there is a number that says how well it fits (FIT_...). A function is better than another when it is better for one
   argument and worse for none; when no function is better than all the others the call is ambiguous. */
#define OVERLOAD_C
#include "TREES.H"
#include "CPP.H"
#include "MSG.H"
#include "TOKEN.H"
#include "EXPRPARS.H"
#include "CLASSES.H"

int CONVERSION_FAILED;
unsigned DEPTH_7D88;                         /* how many CALL_OPERATOR are running */
/* the operator that is looked at: CALL_OPERATOR sets these, and TRY_BUILT_IN_OPERATOR uses them */
static int OPERATOR;
static int LEFT_KINDS, RIGHT_KINDS;     /* KF_...: what the operator itself takes */
static EXPR LEFT, RIGHT;
static EXPR BUILT_IN_RESULT;            /* the operator itself, with converted operands; 0 when it was not chosen */

/* how well an argument fits a parameter */
#define FIT_NONE        0
#define FIT_ELLIPSIS    1
#define FIT_USER        2               /* with a conversion of a class */
#define FIT_STANDARD    3
#define FIT_PROMOTED    4
#define FIT_QUALIFIED   5               /* const or volatile is added */
#define FIT_FAR         6               /* a near pointer becomes a far one */
#define FIT_SAME        7
#define FIT_END         8               /* stands behind the last one of a function */

#define MAX_ARGUMENTS   64              /* nothing tests this */

#define IS_POINTER(type)        (KIND_FLAGS[(type)->kind] & KF_POINTER)
#define QUALIFIERS(type)        ((type)->attributes & (TA_CONST | TA_VOLATILE))
#define THIS_NAME               KEYWORDS[TOK_THIS]
#define DEFAULT_VALUE(param)    (*(EXPR far *) &(param)->wF)
#define TEMPLATE_OF(function)   (*(void far *far *) ((char far *) (function) + 0x2C))   /* of a function that is not a member */

/* flags of an argument: those of its node, and */
#define NULL_ARGUMENT   0x1000          /* it is 0, which fits every pointer */

/* A value of type FROM goes to the pointers FIRST and SECOND: 1 the first fits better, 2 the second, 0 neither */
static int near pascal COMPARE_POINTERS(TYPE first, TYPE second, TYPE from, int qualifiers)
{
    int first_qualifiers, second_qualifiers;
    if (!(KIND_FLAGS[first->kind] & KF_POINTER)) return 0;
    if (!(KIND_FLAGS[second->kind] & KF_POINTER)) return 0;
    if (IS_POINTER(from)) {
        qualifiers = from->attributes;
        from = from->target;
    }
    if (from->kind != TK_STRUCT) return 0;
    qualifiers &= TA_CONST | TA_VOLATILE;
    first_qualifiers = QUALIFIERS(first);
    second_qualifiers = QUALIFIERS(second);
    first = first->target;
    second = second->target;
    if (first->kind == TK_VOID) {
        if (IS_ACCESSIBLE_BASE(from, second)) return 2;
        return 0;
    }
    if (second->kind == TK_VOID) {
        if (IS_ACCESSIBLE_BASE(from, first)) return 1;
        return 0;
    }
    if (qualifiers & ~(first_qualifiers & second_qualifiers)) {
        if (first_qualifiers & ~second_qualifiers) return 1;
        if (second_qualifiers & ~first_qualifiers) return 2;
    }
    if ((first_qualifiers | second_qualifiers) & ~qualifiers) {
        if (first_qualifiers & ~second_qualifiers) return 2;
        if (second_qualifiers & ~first_qualifiers) return 1;
    }
    if (first->kind != TK_STRUCT) return 0;
    if (second->kind != TK_STRUCT) return 0;
    if (first == second) return 0;
    if (IS_ACCESSIBLE_BASE(first, second)) return 2;
    if (IS_ACCESSIBLE_BASE(second, first)) return 2;
    return 0;
}

/* Which of two functions fits better: 1 the first, 2 the second, 0 neither. WITH_OBJECT: the first number may be that of the object. */
static int near pascal COMPARE_FITS(int _ss *first_fits, int _ss *second_fits, struct Param far *first, struct Param far *second,
                                    EXPR arguments, int with_object, TYPE object)
{
    int _ss *next_first, _ss *next_second;
    int first_fit, second_fit;
    int better;
    next_first = first_fits;
    next_second = second_fits;
    better = 0;
    for (;;) {
        first_fit = *next_first++;
        second_fit = *next_second++;
        if (second_fit > first_fit) {
second_better:
            if (better == 1) return 0;
            better = 2;
            if (first_fit == FIT_ELLIPSIS) return 2;
        }
        else if (second_fit < first_fit) {
first_better:
            if (better == 2) return 0;
            better = 1;
            if (second_fit == FIT_ELLIPSIS) return 1;
        }
        else if (second_fit == FIT_END) break;
        else if (second_fit == FIT_STANDARD) {
            TYPE type;
            EXPR value;
            int qualifiers;
            qualifiers = 0;
            if (with_object) {
                if (first->name == THIS_NAME && second->name == THIS_NAME) {
                    type = object;
                    if (!type) goto next;
                }
            }
            else {
                value = arguments;
                if (value->op == EOP_LIST) value = value->left.expr;
                if (IS_NULL_POINTER(value)) goto next;
                type = value->type;
                qualifiers = value->flags;
            }
            switch (COMPARE_POINTERS(first->type, second->type, type, qualifiers)) {
            case 1: goto first_better;
            case 2: goto second_better;
            }
        }
        else if (second_fit == FIT_USER) {
            EXPR value;
            TYPE from;
            int qualifiers, first_converts, second_converts;
            if (first->type != second->type) {
                value = arguments;
                if (value->op == EOP_LIST) value = value->left.expr;
                from = value->type;
                qualifiers = value->flags & (TA_CONST | TA_VOLATILE);
                first_converts = FIND_USER_CONVERSION(first->type, 0, from, qualifiers, 1, 0) != 0;
                second_converts = FIND_USER_CONVERSION(second->type, 0, from, qualifiers, 1, 0) != 0;
                if (first_converts != second_converts) {
                    if (first_converts) goto first_better;
                    goto second_better;
                }
            }
        }
next:
        if (with_object) {
            with_object = 0;
            if (object) {
                if (first->name == THIS_NAME) first = first->next;
                if (second->name == THIS_NAME) second = second->next;
            }
        }
        else {
            if (arguments->op == EOP_LIST) arguments = arguments->right.expr;
            else arguments = 0;
            if (first) first = first->next;
            if (second) second = second->next;
        }
    }
    return better;
}

static int near pascal FIT_OF(TYPE to, TYPE from, int from_flags, int is_object, int least);
static int near pascal TRY_BUILT_IN_OPERATOR(SYMBOL function, int _ss *fits);

/* The best one of FUNCTIONS and MORE_FUNCTIONS. 0: none; then FAILED says whether there are several. OBJECT: the type of the object of a
   call, or 0; LEAST: for FIT_OF; IS_OPERATOR: an object is the first argument. */
static SYMBOL near pascal CHOOSE(SYMBOL function, SYMBOL more_functions, EXPR arguments, TYPE object, int least, int is_operator,
                                 int far *failed, int report)
{
    int is_member;
    SYMBOL best, second;
    int count;
    int _ss *fits, _ss *best_fits;
    int best_worst;                     /* the least of the best function's */
    int has_templates;
    SYMBOL functions;
    int fits_1[MAX_ARGUMENTS], fits_2[MAX_ARGUMENTS];
    fits = fits_1;
    best_fits = fits_2;
    functions = function;
    count = 0;
    best = second = 0;
    *failed = 0;
    best_worst = 0;
    has_templates = 0;
    is_member = function->storage == SC_MEMBER;
    for (;;) {
        do {
            EXPR argument;
            struct Param far *param;
            int worst;
            TYPE type;
            EXPR value;
            TYPE from;
            int from_flags;
            int fit;
            int _ss *next_fit;
            if (function->storage != SC_MEMBER && TEMPLATE_OF(function)) {
                has_templates = 1;
                goto next;
            }
            argument = arguments;
            param = function->type->more.params;
            worst = FIT_END;
            next_fit = fits;
            if (!is_operator && function->storage == SC_MEMBER && AS_MEMBER(function)->flags & FNF_STATIC) {
                *fits = FIT_SAME;
                next_fit++;
            }
            while (param) {
                type = param->type;
                value = argument;
                if (value) {
                    if (value->op == EOP_LIST) value = value->left.expr;
                    from = value->type;
                    from_flags = value->flags & (EF_IMPLICIT | TA_CONST | TA_VOLATILE);
                    if (value->op == EOP_CONST && !value->left.number || value->op == EOP_CAST && IS_NULL_POINTER(value))
                        from_flags |= NULL_ARGUMENT;
                }
                if (param->qualifiers & PARAM_HIDDEN) {
                    if (param->name == THIS_NAME) {
                        if (is_operator) {
                            type->attributes |= TA_REFERENCE;   /* the object fits as it does a reference */
                            fit = FIT_OF(type, from, from_flags, 1, least);
                            type->attributes &= ~TA_REFERENCE;
                            goto note;
                        }
                        if (AS_MEMBER(function)->kind == FK_CONSTRUCTOR) {
                            *next_fit++ = FIT_SAME;
                            goto next_param;
                        }
                        if (!object) goto next;
                        *next_fit++ = FIT_OF(type, object, 0, 0, least);
                    }
                    param = param->next;
                    continue;
                }
                if (!argument) {
                    if (!DEFAULT_VALUE(param)) goto next;
                    break;
                }
                if (value->op >= EOP_OVERLOADED) {
                    fit = FIT_NONE;
                    if (MATCH_OVERLOADED(value, type)) fit = FIT_SAME;
                }
                else fit = FIT_OF(type, from, from_flags, 0, least);
note:
                if (!fit) goto next;
                if (worst > fit) worst = fit;
                *next_fit++ = fit;
                if (argument->op == EOP_LIST) argument = argument->right.expr;
                else argument = 0;
next_param:
                param = param->next;
            }
            if (argument) {
                if (!(function->type->attributes & FF_ELLIPSIS)) goto next;
                *next_fit++ = worst = FIT_ELLIPSIS;
            }
            *next_fit = FIT_END;
            if (function->storage != SC_MEMBER && AS_FUNCTION(function)->flags & FNF_DISPATCHED && worst < FIT_QUALIFIED) goto next;
            if (!count++) {
                best = function;
                fits = fits_2;
                best_fits = fits_1;
                best_worst = worst;
            }
            else switch (COMPARE_FITS(best_fits, fits, best->type->more.params, function->type->more.params, arguments, !is_operator, object)) {
            case 0:
                if (!second) second = function;
                break;
            case 1:
                count--;
                break;
            case 2:
                best = function;
                second = 0;
                count = 1;
                next_fit = fits;
                fits = best_fits;
                best_fits = next_fit;
                best_worst = worst;
                break;
            }
next:
            function = is_member ? AS_MEMBER(function)->overloaded : AS_FUNCTION(function)->overloaded;
        } while (function);
        if (!more_functions) break;
        function = more_functions;
        more_functions = 0;
        is_member = function->storage == SC_MEMBER;
    }
    if (is_operator && TRY_BUILT_IN_OPERATOR(best, best_fits)) {
        *failed = CONVERSION_FAILED;
        return 0;
    }
    if (has_templates && best_worst < FIT_QUALIFIED) {
        SYMBOL template, second_template;
        template = 0;
        second_template = 0;
        for (function = functions; function; function = AS_FUNCTION(function)->overloaded) {
            if (!TEMPLATE_OF(function)) continue;
            if (!MATCH_TEMPLATE_CALL(function, arguments, 0)) continue;
            if (template) second_template = function;
            else template = function;
        }
        if (template) {
            if (second_template) {
                best = template;
                second = second_template;
                goto ambiguous;
            }
            return MATCH_TEMPLATE_CALL(template, arguments, 1);
        }
    }
    if (!count) return 0;
    if (count == 1) return best;
ambiguous:
    if (report) REPORT_ERROR(MSG_AMBIGUITY, (char far *) SPELL_SYMBOL(best), (char far *) SPELL_SYMBOL(second));
    *failed = 1;
    return 0;
}

SYMBOL far pascal CHOOSE_FUNCTION(SYMBOL functions, EXPR arguments, TYPE object)
{
    SYMBOL function;
    int failed;
    function = CHOOSE(functions, 0, arguments, object, 0, 0, &failed, 1);
    if (!function && !failed) REPORT_ERROR(MSG_NO_MATCH, (char far *) SPELL_CALL(functions, arguments));
    return function;
}

/* 0 as well when there are several */
SYMBOL far pascal TRY_CHOOSE_FUNCTION(SYMBOL functions, EXPR arguments, TYPE object)
{
    SYMBOL function;
    int failed;
    function = CHOOSE(functions, 0, arguments, object, 0, 0, &failed, 0);
    if (failed) function = 0;
    return function;
}

/* An operator whose operands have classes: a call, or the operator itself with converted operands. 0: neither is possible. */
EXPR far pascal CALL_OPERATOR(int op, SYMBOL functions, SYMBOL member_functions, EXPR left, EXPR right, int left_kinds, int right_kinds)
{
    int old_operator, old_left_kinds, old_right_kinds;
    EXPR old_left, old_right, old_result;
    SYMBOL function;
    int failed;
    EXPR result;
    if (DEPTH_7D88++) {
        old_operator = OPERATOR;
        old_left_kinds = LEFT_KINDS;
        old_right_kinds = RIGHT_KINDS;
        old_left = LEFT;
        old_right = RIGHT;
        old_result = BUILT_IN_RESULT;
    }
    OPERATOR = op;
    LEFT_KINDS = left_kinds;
    RIGHT_KINDS = right_kinds;
    LEFT = left;
    RIGHT = right;
    BUILT_IN_RESULT = 0;
    if (right) left = MAKE_NODE(EOP_LIST, BASIC_TYPES[TK_INT], left, right);
    if (functions) {
        function = CHOOSE(functions, member_functions, left, 0, 0, 1, &failed, 1);
        if (failed) {
            result = MAKE_ERROR_NODE();
            goto done;
        }
    }
    else if (member_functions) {
        function = CHOOSE(member_functions, functions, left, 0, 0, 1, &failed, 1);
        if (failed) {
            result = MAKE_ERROR_NODE();
            goto done;
        }
    }
    else {
        TRY_BUILT_IN_OPERATOR(0, 0);
        result = BUILT_IN_RESULT;
        if (CONVERSION_FAILED) result = MAKE_ERROR_NODE();
        goto done;
    }
    if (BUILT_IN_RESULT) result = BUILT_IN_RESULT;
    else result = function ? CALL_OPERATOR_FUNCTION(function, left) : 0;
done:
    if (--DEPTH_7D88) {
        OPERATOR = old_operator;
        LEFT_KINDS = old_left_kinds;
        RIGHT_KINDS = old_right_kinds;
        LEFT = old_left;
        RIGHT = old_right;
        BUILT_IN_RESULT = old_result;
    }
    return result;
}

/* How well a value of type FROM fits TO. FROM_FLAGS: those of its node, with NULL_ARGUMENT; IS_OBJECT: it is the object of a call, where
   access is not looked at; LEAST: 0, or FIT_QUALIFIED or FIT_STANDARD when nothing worse is wanted. */
static int near pascal FIT_OF(TYPE to, TYPE from, int from_flags, int is_object, int least)
{
    int to_qualifiers, is_null;
    TYPE to_target, from_target;
    int fit, to_kind, from_kind;
    if (to == from) return FIT_SAME;
    is_null = from_flags & NULL_ARGUMENT;
    if (IS_REFERENCE(to)) {
        fit = FIT_OF(to->target, from, 0, is_object, least);
        if (fit >= FIT_PROMOTED) {
            if (fit == FIT_SAME && QUALIFIERS(to) != (from_flags & (TA_CONST | TA_VOLATILE))) fit = FIT_QUALIFIED;
            return fit;
        }
    }
    to_kind = to->kind;
    from_kind = from->kind;
    if (KIND_FLAGS[from_kind] & KF_POINTER) {
        if (!(KIND_FLAGS[to_kind] & KF_POINTER)) goto differ;
        if (to->attributes & TA_REFERENCE && (to->target->kind != TK_FUNCTION || !(from_flags & EF_IMPLICIT))) goto reference;
        from_flags = QUALIFIERS(from);
        from_target = from->target;
        to_qualifiers = QUALIFIERS(to);
        to_target = to->target;
        goto compare;
    }
    else if (KIND_FLAGS[to_kind] & KF_POINTER) {
        if (!(to->attributes & TA_REFERENCE)) goto differ;
reference:
        from_kind = to_kind;
        from_target = from;
        to_qualifiers = QUALIFIERS(to);
        to_target = to->target;
compare:
        from_flags &= TA_CONST | TA_VOLATILE;
        if (TYPES_COMPATIBLE(to_target, from_target, 0)) {
            if (to_qualifiers == from_flags) {
                if (to_kind == from_kind) return FIT_SAME;
                if (to_kind >= from_kind) return FIT_FAR;
            }
            else if (!(from_flags & ~to_qualifiers)) return FIT_QUALIFIED;
        }
    }
    else if (TYPES_COMPATIBLE(to, from, 0)) return FIT_SAME;
differ:
    if (least == FIT_QUALIFIED) return FIT_NONE;
    if (from_kind == TK_ENUM) from_kind = AS_ENUM(from)->base->kind;
    if (KIND_FLAGS[from_kind] & KF_INTEGER) {
        if (to_kind == from_kind) return FIT_PROMOTED;
        if (to_kind == TK_INT && from_kind < TK_USHORT) return FIT_PROMOTED;
        if (to_kind == TK_UINT && from_kind == TK_USHORT) return FIT_PROMOTED;
    }
    else if (to_kind == TK_DOUBLE && from_kind == TK_FLOAT) return FIT_PROMOTED;
    from_kind = from->kind;
    if (KIND_FLAGS[to_kind] & (KF_INTEGER | KF_REAL) && to_kind != TK_ENUM) {
        if (KIND_FLAGS[from_kind] & (KF_INTEGER | KF_REAL)) return FIT_STANDARD;
    }
    else if (KIND_FLAGS[to_kind] & KF_POINTER) {
        int qualifiers;
        TYPE target;
        qualifiers = QUALIFIERS(to);
        target = to->target;
        if (to->attributes & TA_REFERENCE) {
            if (FIT_OF(target, from, from_flags, 0, FIT_STANDARD)) return FIT_STANDARD;
            if (target->kind == TK_STRUCT && from_kind == TK_STRUCT) {
                if (is_object) {
                    if (IS_DERIVED_FROM(from, target, 0)) return FIT_STANDARD;
                }
                else if (!(from_flags & ~qualifiers) && IS_ACCESSIBLE_BASE(from, target)) return FIT_STANDARD;
            }
        }
        else if (KIND_FLAGS[from_kind] & KF_POINTER) {
            if (from_kind < TK_FAR_PTR || to_kind >= TK_FAR_PTR) {
                if (target->kind == TK_VOID) {
                    if (!(from_flags & ~qualifiers)) return FIT_STANDARD;
                }
                else if (from->target->kind == TK_VOID) {
                    if (is_null) return FIT_STANDARD;
                }
                else if (IS_ACCESSIBLE_BASE(from->target, to->target)) return FIT_STANDARD;
            }
        }
        else if (is_null) return FIT_STANDARD;
    }
    else if (to_kind == TK_MEMBER_PTR) {
        if (from_kind == TK_MEMBER_PTR) {
            if (IS_ACCESSIBLE_BASE(AS_MEMBER_PTR(to)->owner, AS_MEMBER_PTR(from)->owner)) return FIT_STANDARD;
        }
        else if (is_null) return FIT_STANDARD;
    }
    if (least == FIT_STANDARD) return FIT_NONE;
    if (IS_REFERENCE(to)) to = to->target;
    if (FIND_USER_CONVERSION(to, 0, from, from_flags, 0, 0)) return FIT_USER;
    return FIT_NONE;
}

/* The function that makes a TO of a value of type FROM: a conversion of its class, or a constructor of TO. KINDS: for CHOOSE_CONVERSION;
   EXACT: only a conversion to that very type. It sets CONVERSION_FAILED. */
SYMBOL far pascal FIND_USER_CONVERSION(TYPE to, int kinds, TYPE from, int from_flags, int exact, int report)
{
    SYMBOL conversion;
    CONVERSION_FAILED = 0;
    conversion = 0;
    if (from->kind == TK_STRUCT) {
        int failed;
        conversion = CHOOSE_CONVERSION(to, kinds, from, exact, &failed, report);
        if ((CONVERSION_FAILED = failed) != 0) return conversion;
    }
    if (to && to->kind == TK_STRUCT) {
        SYMBOL constructor;
        EXPR value;
        constructor = FIND_MEMBER(CONSTRUCTOR_NAME, to);
        if (!constructor) return conversion;
        value = MAKE_INT_CONSTANT(from, 1L);            /* stands for the value */
        value->flags = from_flags;
        constructor = CHOOSE(constructor, 0, value, 0, FIT_STANDARD, 0, &CONVERSION_FAILED, report);
        if (!constructor) return conversion;
        if (conversion) {
            if (report) REPORT_ERROR(MSG_AMBIGUITY, (char far *) SPELL_SYMBOL(conversion), (char far *) SPELL_SYMBOL(constructor));
            CONVERSION_FAILED = 1;
            constructor = 0;
        }
        return constructor;
    }
    return conversion;
}

/* The conversion function of a class, or of its bases when it has none itself. WANTED: to which type, or 0; KINDS: KF_... of the result
   when that matters; EXACT: the result must be WANTED itself. FAILED is set when there are several. */
SYMBOL far pascal CHOOSE_CONVERSION(TYPE wanted, int kinds, TYPE type, int exact, int _ss *failed, int report)
{
    SYMBOL function;
    int has_first, has_second;
    SYMBOL first, second;
    unsigned count;
    *failed = has_first = has_second = 0;
    first = second = 0;
    count = 0;
    for (function = FIND_MEMBER(CONVERSION_NAME, type); function; function = AS_MEMBER(function)->overloaded) {
        TYPE result;
        int fit;
        result = function->type->target;
        if (IS_REFERENCE(result) && !(wanted && IS_REFERENCE(wanted))) result = result->target;
        if (exact) {
            if (!TYPES_COMPATIBLE(wanted, result, 0)) continue;
        }
        else if (kinds) {
            if (wanted && TYPES_COMPATIBLE(wanted, result, 0)) return function;
            if (IS_REFERENCE(result)) result = result->target;
            if (!(KIND_FLAGS[result->kind] & kinds)) continue;
            if (wanted && !FIT_OF(wanted, result, 0, 0, FIT_STANDARD)) continue;
        }
        else {
            if (IS_REFERENCE(result)) result = result->target;
            fit = FIT_OF(wanted, result, 0, 0, FIT_STANDARD);
            if (!fit) continue;
            if (fit >= FIT_QUALIFIED) return function;
        }
        if (count++) {
            second = function;
            has_second = 1;
        }
        else {
            first = function;
            has_first = 1;
        }
    }
    if (count < 2) {
        struct Base far *base;
        int has_exact;
        for (base = AS_CLASS(type)->bases, has_exact = 0; base; base = base->next) {
            TYPE result;
            if (base->flags & BASE_UNREACHABLE) continue;
            function = CHOOSE_CONVERSION(wanted, kinds, base->type, exact, failed, report);
            if (!function) continue;
            if (function == first) continue;
            if (function == second) continue;
            result = function->type->target;
            if (has_first) {
                if (TYPES_COMPATIBLE(first->type->target, result, 0)) continue;
                if (has_second && TYPES_COMPATIBLE(second->type->target, result, 0)) continue;
            }
            if (IS_REFERENCE(result)) result = result->target;
            if (wanted && FIT_OF(wanted, result, 0, 0, FIT_QUALIFIED)) {
                if (has_exact) {
                    second = function;
                    goto ambiguous;
                }
                first = function;
                has_exact = 1;
            }
            else if (!has_exact) {
                if (count++) second = function;
                else first = function;
            }
        }
        if (has_exact) return first;
    }
    if (count > 1) {
ambiguous:
        if (report && !*failed) {
            REPORT_ERROR(MSG_AMBIGUITY, (char far *) SPELL_SYMBOL(first), (char far *) SPELL_SYMBOL(second));
            *failed = 1;
        }
        first = 0;
    }
    return first;
}

/* Converts the operands of OPERATOR, unless FUNCTION fits better: FITS is how well. 1: BUILT_IN_RESULT is the operator itself, or
   CONVERSION_FAILED is set. */
static int near pascal TRY_BUILT_IN_OPERATOR(SYMBOL function, int _ss *fits)
{
    int failed;
    SYMBOL left_conversion, right_conversion;
    int is_ambiguous, left_fit, right_fit;
    is_ambiguous = CONVERSION_FAILED = 0;
    if (function) {
        left_fit = *fits;
        if (RIGHT) {
            right_fit = *++fits;
            if (left_fit > FIT_USER && right_fit > FIT_USER) return 0;
            if (left_fit < FIT_USER && right_fit < FIT_USER) function = 0;
            if (left_fit != right_fit) is_ambiguous = 1;
        }
        else {
            if (left_fit > FIT_USER) return 0;
            if (left_fit < FIT_USER) function = 0;
        }
    }
    left_conversion = right_conversion = 0;
    if (LEFT->kind == TK_STRUCT) {
        if (!LEFT_KINDS) return 0;
        left_conversion = CHOOSE_CONVERSION(0, LEFT_KINDS, LEFT->type, 0, &failed, 1);
        if ((CONVERSION_FAILED = failed) != 0) return 1;
        if (!left_conversion) return 0;
    }
    if (RIGHT && RIGHT->kind == TK_STRUCT) {
        if (!RIGHT_KINDS) return 0;
        right_conversion = CHOOSE_CONVERSION(0, RIGHT_KINDS, RIGHT->type, 0, &failed, 1);
        if ((CONVERSION_FAILED = failed) != 0) return 1;
        if (!right_conversion) return 0;
    }
    if (is_ambiguous) {
        if (!left_conversion) left_conversion = right_conversion;
        REPORT_ERROR(MSG_AMBIGUITY, (char far *) SPELL_SYMBOL(function), (char far *) SPELL_SYMBOL(left_conversion));
        return CONVERSION_FAILED = 1;
    }
    if (left_conversion) LEFT = CALL_CONVERSION(LEFT, left_conversion);
    if (right_conversion) RIGHT = CALL_CONVERSION(RIGHT, right_conversion);
    BUILT_IN_RESULT = MAKE_CHECKED_NODE(OPERATOR, LEFT, RIGHT);
    return 1;
}
