/* in BCC: 29 at 0000 */
/* in the IDE: 156 at 0000 */
/* CPPCALL.C: calls in C++, and three small functions around them */
#define CPPCALL_C
#include "TREES.H"
#include "CPP.H"
#include "TYPES.H"
#include "TOKEN.H"
#include "DIAG.H"
#include "DECL.H"
#include "MEMORY.H"
#include "EXPRPARS.H"
#include "OPTIONS.H"
#include "CPPFILE.H"
#include "CLASSES.H"

#define VOID_TYPE       BASIC_TYPES[TK_VOID]
#define CALL_OPERATOR_NAME KEYWORDS[TOK_LPAREN]
#define IS_FAR_CLASS(type) (AS_CLASS(type)->flags & (STF_FAR_THIS | STF_FAR_OBJECT))
#define HAS_DESTRUCTOR(type) ((type)->kind == TK_STRUCT && (AS_CLASS(type)->flags & STF_DESTRUCTOR))
#define MSG_CANNOT_CAST 0x23
#define MSG_CANNOT_CONVERT 0x25
#define MSG_CLASS_NOT_CONVERTIBLE 0xA3
#define MSG_CALL_NEEDS_OBJECT 0xDD
#define MSG_TEMPLATE_CALL 0xEE
#define MSG_OVERLOADED_AMBIGUOUS 0xFE
#define MSG_NON_CONST_FUNCTION 0x176
#define MSG_NON_VOLATILE_FUNCTION 0x177

/* a call. FUNCTION is a name, overloaded or not, a bound member, a pointer to a function, or an object with an operator() */
EXPR far pascal BUILD_CPP_CALL(EXPR function, EXPR arguments)
{
    SYMBOL symbol;
    TYPE type;
    EXPR result;
    int is_intrinsic, is_member;
    struct CallState saved;

    if (arguments) {
        if (arguments->op == EOP_ERROR)
            return arguments;
        if (arguments->op == EOP_MEMBER_NAME)
            arguments = RESOLVE_MEMBER_NAME(arguments);
    }
again:
    if (function->kind == TK_UNDEFINED)
        return function;
    if (function->op == EOP_OVERLOADED) {
        symbol = CHOOSE_FUNCTION(function->left.symbol, arguments, 0);
        if (!symbol)
            return MAKE_ERROR_NODE();
    by_name:
        function = MAKE_FUNCTION_NAME(symbol);
    } else if (function->op == EOP_MEMBER_NAME || function->op == EOP_OVERLOADED_MEMBER) {
        symbol = AS_MEMBER_NAME(function)->member;
        if (function->op == EOP_MEMBER_NAME && symbol->type->kind != TK_FUNCTION) {
            function = RESOLVE_MEMBER_NAME(function);
            goto again;
        }
        if (!AS_MEMBER_NAME(function)->qualifier && LOOKUP_CLASS && !IS_ACCESSIBLE_BASE(LOOKUP_CLASS, AS_MEMBER(symbol)->owner)) {
            REPORT_ERROR(MSG_CLASS_NOT_CONVERTIBLE, (char far *) SPELL_STRUCT(LOOKUP_CLASS),
                         (char far *) SPELL_STRUCT(AS_MEMBER(symbol)->owner));
            return MAKE_ERROR_NODE();
        }
        if (!AS_MEMBER(symbol)->overloaded || symbol->name == CONVERSION_NAME) {
            if (!CHECK_ACCESS(symbol, LOOKUP_CLASS))
                return MAKE_ERROR_NODE();
            if (AS_MEMBER(symbol)->flags & FNF_STATIC)
                goto by_name;
        }
        function = MAKE_BOUND_MEMBER(EOP_MEMBER_NAME, 0, AS_MEMBER_NAME(function)->qualifier, LOOKUP_CLASS,
                                     AS_MEMBER_NAME(function)->member, 1);
    }
    is_intrinsic = 0;
    if (function->op == EOP_BOUND_MEMBER) {
        TYPE pointer_type;

        symbol = AS_BOUND_MEMBER(function)->function;
        if (AS_BOUND_MEMBER(function)->operator == EOP_ARROW_STAR)
            goto member_pointer;
        if ((AS_MEMBER(symbol)->flags & FNF_HIDDEN) && (AS_MEMBER(symbol)->more.made & MADE_IMPOSSIBLE))
            return REPORT_IMPOSSIBLE(symbol);
        if (AS_BOUND_MEMBER(function)->is_name && AS_MEMBER(symbol)->overloaded && symbol->name != CONVERSION_NAME) {
            {
                TYPE object_type = 0;

                if (AS_BOUND_MEMBER(function)->operator == EOP_ARROW)
                    object_type = AS_BOUND_MEMBER(function)->object->type;
                else if (FUNCTION_STATE.this_symbol)
                    object_type = FUNCTION_STATE.this_symbol->type;
                symbol = CHOOSE_FUNCTION(symbol, arguments, object_type);
                if (!symbol)
                    return MAKE_ERROR_NODE();
            }
            {
                TYPE used_in = AS_BOUND_MEMBER(function)->used_in;

                if (!CHECK_ACCESS(symbol, used_in))
                    return MAKE_ERROR_NODE();
            }
        }
        if (AS_BOUND_MEMBER(function)->operator == EOP_MEMBER_NAME) {
            EXPR object;

            /* bug, only read in the code: a bound member has its qualifier in another place, so this is never 0 */
            if (!AS_MEMBER_NAME(function)->qualifier && !IS_ACCESSIBLE_BASE(LOOKUP_CLASS, AS_MEMBER(symbol)->owner)) {
                REPORT_ERROR(MSG_CLASS_NOT_CONVERTIBLE, (char far *) SPELL_STRUCT(LOOKUP_CLASS),
                             (char far *) SPELL_STRUCT(AS_MEMBER(symbol)->owner));
                return MAKE_ERROR_NODE();
            }
            if (AS_MEMBER(symbol)->flags & FNF_STATIC)
                goto by_name;
            if (!FUNCTION_STATE.this_symbol) {
            no_object:
                REPORT_ERROR(MSG_CALL_NEEDS_OBJECT, (char far *) SPELL_SYMBOL(symbol));
                return MAKE_ERROR_NODE();
            }
            object = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);
            if (AS_BOUND_MEMBER(function)->qualifier && AS_BOUND_MEMBER(function)->qualifier != LOOKUP_CLASS) {
                if (!IS_ACCESSIBLE_BASE(LOOKUP_CLASS, AS_BOUND_MEMBER(function)->qualifier))
                    goto no_object;
                object = CONVERT_TO_BASE(object, AS_BOUND_MEMBER(function)->qualifier, AS_BOUND_MEMBER(function)->qualifier, 0, 0);
            }
            AS_BOUND_MEMBER(function)->operator = EOP_ARROW;
            AS_BOUND_MEMBER(function)->object = object;
        }
        if (AS_BOUND_MEMBER(function)->object->op == EOP_ADDR &&
            AS_BOUND_MEMBER(function)->object->left.expr->op == EOP_CALL) {         /* f().g(), with an object in registers */
            EXPR call = AS_BOUND_MEMBER(function)->object->left.expr;
            TYPE call_type = call->type;

            if (!RETURNED_IN_MEMORY(call_type)) {
                SYMBOL temporary = NEW_TEMPORARY(call_type);
                EXPR value = MAKE_NODE(EOP_ASSIGN, call_type, MAKE_SYMBOL_NODE(temporary), call);
                EXPR address = ADDRESS_OF(MAKE_SYMBOL_NODE(temporary));

                value = MAKE_NODE(EOP_COMMA, address->type, value, address);
                AS_BOUND_MEMBER(function)->object = value;
            }
        }
        {
            register unsigned allowed = symbol->flags, qualifiers = AS_BOUND_MEMBER(function)->object->type->attributes;

            if ((allowed & TA_CONST) < (qualifiers & TA_CONST) && AS_MEMBER(symbol)->kind != FK_DESTRUCTOR &&
                AS_MEMBER(symbol)->kind != FK_CONSTRUCTOR)
                REPORT_WARNING(MSG_NON_CONST_FUNCTION, (char far *) SPELL_SYMBOL(symbol));
            if ((allowed & TA_VOLATILE) < (qualifiers & TA_VOLATILE) && AS_MEMBER(symbol)->kind != FK_DESTRUCTOR &&
                AS_MEMBER(symbol)->kind != FK_CONSTRUCTOR)
                REPORT_WARNING(MSG_NON_VOLATILE_FUNCTION, (char far *) SPELL_SYMBOL(symbol));
        }
        pointer_type = AS_BOUND_MEMBER(function)->object->type;
        if (IS_FAR_CLASS(AS_MEMBER(symbol)->owner)) {
            if (pointer_type->kind < TK_FAR_PTR) {
                pointer_type = NEW_POINTER_TYPE(pointer_type->target, TK_FAR_PTR, pointer_type->attributes,
                                                pointer_type->more.base, pointer_type->mode);
                AS_BOUND_MEMBER(function)->object = CONVERT_FOR_ASSIGNMENT(AS_BOUND_MEMBER(function)->object, pointer_type, 0);
            }
        } else if (pointer_type->kind != TK_NEAR_PTR)
            REPORT_ERROR(MSG_NEAR_MEMBER_FAR_POINTER, (char far *) SPELL_TYPE(pointer_type, 0));
        function->type = symbol->type;
    member_pointer:
        type = function->type;
        is_member = 1;
    } else {
        is_member = 0;
        type = function->type;
        if (KIND_FLAGS[type->kind] & KF_POINTER) {
            type = type->target;
            if (type->kind == TK_FUNCTION) {
                if (function->op == EOP_ADDR && function->left.expr->op == EOP_SYMBOL) {
                    function = function->left.expr;
                    symbol = function->left.symbol;
                    if (symbol->storage == SC_INTRINSIC)
                        is_intrinsic = 1;
                    else if (symbol->segment != CODE_SEGMENT && (type->attributes & FF_FAR))
                        symbol->flags |= SYMF_ADDRESSED;
                } else {
                    function = MAKE_NODE(EOP_DEREF, type, function, 0);
                    symbol = 0;
                }
            } else
                return REPORT_EXPR_ERROR(MSG_CALL_OF_NONFUNCTION);
        } else {
            if (type->kind == TK_STRUCT && CPLUSPLUS) {
                symbol = FIND_CLASS_MEMBER(CALL_OPERATOR_NAME, 0, type, 1);
                if (LOOKUP_FAILED)
                    return MAKE_ERROR_NODE();
                if (symbol) {
                    function = BUILD_MEMBER_ACCESS(ADDRESS_OF_VALUE(function), CALL_OPERATOR_NAME, 0, 0);
                    goto again;
                }
            }
            return REPORT_EXPR_ERROR(MSG_CALL_OF_NONFUNCTION);
        }
    }
    if (NESTED_CALLS++)
        saved = CALL;
    CALL.function = symbol;
    CALL.parameters = type->more.params;
    if ((type->attributes & FF_NO_PROTOTYPE) == 0) {
        if (symbol && symbol->storage != SC_MEMBER && AS_FUNCTION(symbol)->template_params) {
            SYMBOL made = MATCH_TEMPLATE_CALL(symbol, arguments, 1);

            if (!made) {
                REPORT_ERROR(MSG_TEMPLATE_CALL, (char far *) SPELL_CALL(symbol, arguments), (char far *) SPELL_SYMBOL(symbol));
                return MAKE_ERROR_NODE();
            }
            symbol = CALL.function = made;
            type = symbol->type;
            CALL.parameters = type->more.params;
            function = MAKE_SYMBOL_NODE(symbol);
        }
        while (CALL.parameters && (CALL.parameters->qualifiers & PARAM_HIDDEN))
            CALL.parameters = CALL.parameters->next;
        if (arguments) {
            CALL.argument = 1;
            CALL.ellipsis = type->attributes & FF_ELLIPSIS;
            arguments = CONVERT_ARGUMENTS(arguments);
        }
        if (CALL.parameters) {
            if (PARAM_DEFAULT(CALL.parameters))
                arguments = ADD_DEFAULT_ARGUMENTS(arguments, CALL.parameters);
            else
                REPORT_ERROR(CALL.function ? MSG_TOO_FEW_PARAMETERS + 1 : MSG_TOO_FEW_PARAMETERS, NAME_OF_CALLED());
        }
    } else if (!is_intrinsic) {
        if (arguments) {
            arguments = PROMOTE_ARGUMENTS(arguments);
            CALL.ellipsis = FF_ELLIPSIS;
            CONVERT_ARGUMENTS(arguments);
        }
        REPORT_WARNING(CALL.function ? MSG_NO_PROTOTYPE + 1 : MSG_NO_PROTOTYPE, NAME_OF_CALLED());
    } else
        CHECK_EMIT_ARGUMENTS(function->left.symbol->value, arguments);
    if (--NESTED_CALLS)
        CALL = saved;
    arguments = SIMPLIFY_EXPRESSION(arguments);
    type = type->target;
    if (is_member) {
        if (AS_BOUND_MEMBER(function)->operator == EOP_ARROW_STAR)
            result = MAKE_NODE(EOP_MEMBER_PTR_CALL, type, AS_BOUND_MEMBER(function)->object, arguments);
        else {
            if ((AS_MEMBER(symbol)->virtual_index || (AS_MEMBER(symbol)->flags & FNF_DISPATCHED)) &&
                !AS_BOUND_MEMBER(function)->qualifier) {
                EXPR object = AS_BOUND_MEMBER(function)->object;
                TYPE object_type = object->type->target;
                SYMBOL table_pointer;

                if (object->op == EOP_ADDR) {
                    EXPR variable = object->left.expr;

                    if ((variable->op == EOP_SYMBOL || variable->op == EOP_PARAM || variable->op == EOP_AUTO) &&
                        variable->left.symbol->type == object_type)
                        goto direct;            /* the class of a variable is known */
                }
                result = MAKE_VIRTUAL_CALL(arguments, object, symbol);
                table_pointer = FIND_VTABLE_POINTER(AS_MEMBER(symbol)->owner);
                AS_VIRTUAL_CALL(result)->table_pointer = table_pointer->value;
                goto called;
            }
        direct:
            if ((AS_MEMBER(symbol)->flags & FNF_HIDDEN) && (AS_MEMBER(symbol)->more.made & MADE_IMPOSSIBLE))
                return REPORT_IMPOSSIBLE(symbol);
            if (!(AS_MEMBER(symbol)->flags & FNF_STATIC)) {
                EXPR object = CONVERT_FOR_ASSIGNMENT(AS_BOUND_MEMBER(function)->object, symbol->type->more.params->type, 1);

                arguments = arguments ? MAKE_NODE(EOP_LIST, VOID_TYPE, object, arguments) : object;
            }
            function = MAKE_NAME_NODE(EOP_SYMBOL, symbol);
            result = MAKE_NODE(EOP_CALL, type, function, arguments);
            {
                unsigned flags = AS_MEMBER(symbol)->flags;

                if ((flags & FNF_INLINE) && !(flags & FNF_EXPANDS))
                    NEED_FUNCTION(symbol);
            }
        }
    } else {
        if (symbol) {
            unsigned flags;

            if (symbol->storage == SC_MEMBER)
                flags = AS_MEMBER(symbol)->flags;
            else
                flags = AS_FUNCTION(symbol)->flags;

            if ((flags & FNF_INLINE) && !(flags & FNF_EXPANDS))
                NEED_FUNCTION(symbol);
        }
        result = MAKE_NODE(EOP_CALL, type, function, arguments);
    }
called:
    if ((type->kind == TK_MEMBER_PTR || type->kind == TK_STRUCT) && RETURNED_IN_MEMORY(type)) {
        SYMBOL place = NEW_TEMPORARY(type);

        arguments = ADD_RESULT_ARGUMENT(type, arguments, place);
        switch (result->op) {
        case EOP_CALL:
        case EOP_MEMBER_PTR_CALL:
            result->right.expr = arguments;
            break;
        case EOP_VIRTUAL_CALL:
            result->left.expr = arguments;
            break;
        }
        arguments = MAKE_NAME_NODE(EOP_PARAM, place);
        result = MAKE_NODE(EOP_COMMA, type, result, arguments);
        if (result->op != EOP_ERROR) {
            result->flags |= EF_RESULT_OBJECT | 0x80;
            TEMPORARY_OF(result) = place;
        }
        if (HAS_DESTRUCTOR(type))
            DESTROY_LATER(place, type);
    }
    if (IS_REFERENCE(type))
        result = FOLLOW_REFERENCE(result);
    return result;
}

/* the same member pointer for another class: OFFSET is added to the address of the object, and BASE is the place of the pointer to a
   virtual base, or 0 */
EXPR far pascal ADJUST_MEMBER_PTR(EXPR value, int offset, int base, TYPE type)
{
    if (value->op == EOP_MEMBER_PTR_CONST) {
        if (base) {
            if (AS_MEMBER_CONST(value)->base) {
                SYMBOL member = AS_MEMBER_CONST(value)->member;

                offset = BASE_OFFSET(AS_MEMBER_PTR(type)->owner, AS_MEMBER(member)->owner, (int _ss *) &base);
                if (offset == -1)
                    return MAKE_ERROR_NODE();
                if (member->type->kind != TK_FUNCTION)
                    offset += member->value + 1;
                AS_MEMBER_CONST(value)->offset = offset;
                AS_MEMBER_CONST(value)->base = base;
            } else {
                AS_MEMBER_CONST(value)->offset += offset;
                AS_MEMBER_CONST(value)->base = base;
            }
        } else if (offset) {
            if (AS_MEMBER_CONST(value)->base)
                AS_MEMBER_CONST(value)->base += offset;
            else
                AS_MEMBER_CONST(value)->offset += offset;
        }
    } else
        value = MAKE_MEMBER_PTR_CONVERSION(value, offset, base);
    value->type = type;
    return value;
}

EXPR far pascal REPORT_OVERLOADED_USE(EXPR name)
{
    char far *text;

    if (name->op == EOP_OVERLOADED)
        text = name->left.symbol->name->text;
    else
        text = SPELL_QUALIFIED(AS_MEMBER_NAME(name)->member);
    REPORT_ERROR(MSG_OVERLOADED_AMBIGUOUS, text);
    return MAKE_ERROR_NODE();
}

EXPR far pascal REJECT_CONVERSION(EXPR value, TYPE type, int explicit)
{
    REPORT_ERROR(explicit ? MSG_CANNOT_CAST : MSG_CANNOT_CONVERT, (char far *) SPELL_EXPR_TYPE(value), (char far *) SPELL_TYPE(type, 0));
    return MAKE_ERROR_NODE();
}
