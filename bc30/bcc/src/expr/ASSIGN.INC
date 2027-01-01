/* ASSIGN.INC: the part of ASSIGN.C that only the compiler needs: calls and their arguments */

struct CallState CALL;
unsigned NESTED_CALLS;                  /* calls among the arguments of calls */

/* whether an argument without a cast can be given to a parameter of this type; C only */
int far pascal CAN_BE_ASSIGNED(EXPR value, TYPE type)
{
    register int from, to;

    if (value->type == type)
        return 1;
    from = value->kind;
    to = type->kind;
    switch (to) {
    case TK_ARRAY:
    case TK_FUNCTION:
    case TK_STRUCT:
        return 0;
    }
    switch (from) {
    case TK_NEAR_PTR:
    case TK_SEG_PTR:
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
        if (!(KIND_FLAGS[to] & KF_POINTER)) {
            if (WINDOWS_MODE && to <= TK_ULONG)
                return 1;
            return 0;
        }
        if (from == TK_SEG_PTR && to == TK_NEAR_PTR)
            return 0;
        if (from == TK_NEAR_PTR && to == TK_SEG_PTR)
            return 0;
        if (type->target->kind == TK_FUNCTION && !TYPES_COMPATIBLE(type->target, value->type->target, COMPARE_LOOSELY))
            return 0;
        return 1;
    case TK_CHAR:
    case TK_UCHAR:
    case TK_SHORT:
    case TK_USHORT:
    case TK_INT:
    case TK_UINT:
    case TK_LONG:
    case TK_ULONG:
    case TK_FLOAT:
    case TK_DOUBLE:
    case TK_LDOUBLE:
    case TK_ENUM:
        if (value->op == EOP_CONST && (KIND_FLAGS[to] & KF_POINTER) && value->left.number == 0)
            return 1;
        if (WINDOWS_MODE && from <= TK_ULONG && (KIND_FLAGS[to] & KF_POINTER))
            return 1;
        if (to > TK_LDOUBLE && to != TK_ENUM)
            return 0;
        return 1;
    case TK_STRUCT:
        return 0;
    }
    return 1;
}

/* of the function that is called, for messages; 0 when it has none */
char far *far pascal NAME_OF_CALLED(void)
{
    if (CALL.function)
        return CPLUSPLUS ? (char far *) SPELL_SYMBOL(CALL.function) : CALL.function->name->text;
    return 0;
}

void far pascal WARN_TEMPORARY(void)
{
    NAME name = CALL.parameter;

    if (name)
        REPORT_WARNING(CALL.function ? MSG_TEMPORARY_USED + 1 : MSG_TEMPORARY_USED, name->text, NAME_OF_CALLED());
    else
        REPORT_WARNING(CALL.function ? MSG_TEMPORARY_USED + 3 : MSG_TEMPORARY_USED + 2, CALL.argument, NAME_OF_CALLED());
}

/* as for arguments without a prototype */
EXPR far pascal PROMOTE_ARGUMENTS(EXPR arguments)
{
    int kind;

    if (!arguments)
        return arguments;
    if (arguments->op == EOP_LIST) {
        arguments->left.expr = PROMOTE_ARGUMENTS(arguments->left.expr);
        arguments->right.expr = PROMOTE_ARGUMENTS(arguments->right.expr);
        return arguments;
    }
    kind = arguments->kind;
    if (kind == TK_FLOAT)
        arguments = CONVERT_EXPR_TO_TYPE(arguments, BASIC_TYPES[TK_DOUBLE]);
    else
        arguments = PROMOTE(arguments);
    return arguments;
}

/* gives the arguments the types of CALL.parameters */
EXPR far pascal CONVERT_ARGUMENTS(EXPR arguments)
{
    EXPR rest = arguments;
    struct Param far *param;
    EXPR argument, converted;
    TYPE type;
    register int errors;

    for (;;) {
        argument = rest->op == EOP_LIST ? rest->left.expr : rest;
        if (CALL.parameters) {
            param = CALL.parameters;
            CALL.parameters = param->next;
            type = param->type;
            if (CPLUSPLUS) {
                int w16;

                errors = ERROR_COUNT;
                while (param->qualifiers & PARAM_HIDDEN) {
                    param = CALL.parameters;
                    CALL.parameters = param->next;
                    type = param->type;
                    if (!param)             /* bug, only read in the code: the loop has looked at it already */
                        goto no_parameter;
                }
                if (argument->op == EOP_MEMBER_NAME)
                    argument = RESOLVE_MEMBER_NAME(argument);
                CALL.parameter = param->name;
                /* match: as if (...) {...} Borland's program reads the type again behind the condition */
                if (!(CPLUSPLUS && type->kind == TK_STRUCT && (AS_STRUCT(type)->flags & STF_CONSTRUCTOR) && PASSED_IN_TEMPORARY(type)))
                    goto pass;
                {
                    SYMBOL temporary;
                    EXPR address, made;
                    int reach;

                    temporary = NEW_TEMPORARY(type);
                    address = ADDRESS_OF(MAKE_SYMBOL_NODE(temporary));
                    made = MAKE_CONSTRUCTOR_CALL(address, type, argument, 1);
                    if (made->op == EOP_DEREF)
                        made = made->left.expr;
                    made = CONVERT_FOR_ASSIGNMENT(made, BASIC_TYPES[TK_VOID], 1);
                    if (type->kind == TK_STRUCT && (AS_STRUCT(type)->flags & STF_DESTRUCTOR))
                        DESTROY_LATER(temporary, type);
                    argument = MAKE_SYMBOL_NODE(temporary);
                    argument = MAKE_NODE(EOP_COMMA, type, made, argument);
                    reach = 0;
                    if (AS_STRUCT(type)->flags & (STF_FAR_THIS | STF_FAR_OBJECT))
                        reach = 9;
                    type = MAKE_POINTER_TYPE(type, TA_REFERENCE | TA_CONST, 0, reach);
                }
            pass:
                converted = CONVERT_FOR_INITIALIZATION(1, argument, 0, type, param->qualifiers & 3, (int _ss *) &w16);
                if (errors != ERROR_COUNT && converted->op == EOP_ERROR)
                    goto mismatch;
                goto done;
            } else {
                if (type->kind == TK_ENUM)
                    type = AS_ENUM(type)->base;
                if (CAN_BE_ASSIGNED(argument, type)) {
                    converted = CONVERT_FOR_ASSIGNMENT(argument, type, 0);
                    goto done;
                }
            }
        mismatch:
            {
                NAME name = param->name;

                if (name)
                    REPORT_ERROR(CALL.function ? MSG_PARAMETER_MISMATCH + 1 : MSG_PARAMETER_MISMATCH + 3, name->text, NAME_OF_CALLED());
                else
                    REPORT_ERROR(CALL.function ? MSG_PARAMETER_MISMATCH : MSG_PARAMETER_MISMATCH + 2, CALL.argument, NAME_OF_CALLED());
                converted = MAKE_ERROR_NODE();
            }
        done:
            if (rest->op != EOP_LIST)
                return converted;
            rest->left.expr = converted;
            CALL.argument++;
            argument = rest;
            rest = rest->right.expr;
            if (rest->op == EOP_LIST)
                continue;
            argument->right.expr = CONVERT_ARGUMENTS(rest);
            break;
        } else {
        no_parameter:
            if (!CALL.ellipsis) {
                REPORT_ERROR(CALL.function ? MSG_EXTRA_PARAMETER + 1 : MSG_EXTRA_PARAMETER, NAME_OF_CALLED());
                return MAKE_ERROR_NODE();
            }
            if (argument->op >= EOP_OVERLOADED)
                return REPORT_OVERLOADED_USE(argument);
            if (argument->kind == TK_STRUCT)
                REPORT_WARNING(MSG_STRUCT_BY_VALUE);
            if (!CPLUSPLUS)
                break;
            converted = PROMOTE_ARGUMENTS(argument);
            goto done;
        }
    }
    return arguments;
}

/* for a function that returns its value in memory: the address of the place for it, as the first argument */
EXPR far pascal ADD_RESULT_ARGUMENT(TYPE type, EXPR arguments, SYMBOL place)
{
    EXPR address = MAKE_STORAGE_NODE(EOP_PARAM, type, place, 0, 0);

    address = MAKE_NODE(EOP_ADDR, NEW_POINTER_TYPE(type, TK_FAR_PTR, 0, 0, 0), address, 0);
    if (arguments)
        address = MAKE_NODE(EOP_LIST, type, address, arguments);
    return address;
}

/* a call in C */
EXPR far pascal MAKE_CALL(EXPR function, EXPR arguments)
{
    TYPE type;
    register int intrinsic;

    if (function->kind == TK_UNDEFINED)
        return function;
    intrinsic = 0;
    type = function->type;
    if (KIND_FLAGS[type->kind] & KF_POINTER) {
        type = type->target;
        if (type->kind == TK_FUNCTION) {
            if (function->op == EOP_ADDR && function->left.expr->op == EOP_SYMBOL) {
                SYMBOL symbol;

                function = function->left.expr;
                symbol = function->left.symbol;
                CALL.function = symbol;
                if (symbol->storage == SC_INTRINSIC)
                    intrinsic = 1;
                else if (symbol->segment != CODE_SEGMENT && (type->attributes & FF_FAR))
                    symbol->flags |= SYMF_ADDRESSED;
            } else {
                function = MAKE_NODE(EOP_DEREF, type, function, 0);
                CALL.function = 0;
            }
        } else
            return REPORT_EXPR_ERROR(MSG_CALL_OF_NONFUNCTION);
    } else
        return REPORT_EXPR_ERROR(MSG_CALL_OF_NONFUNCTION);
    arguments = SIMPLIFY_EXPRESSION(arguments);
    if ((type->attributes & FF_NO_PROTOTYPE) == 0) {
        arguments = PROMOTE_ARGUMENTS(arguments);
        CALL.parameters = type->more.params;
        while (CALL.parameters && (CALL.parameters->qualifiers & PARAM_HIDDEN))
            CALL.parameters = CALL.parameters->next;
        if (arguments) {
            CALL.argument = 1;
            CALL.ellipsis = type->attributes & FF_ELLIPSIS;
            arguments = CONVERT_ARGUMENTS(arguments);
        }
        if (CALL.parameters)
            REPORT_ERROR(CALL.function ? MSG_TOO_FEW_PARAMETERS + 1 : MSG_TOO_FEW_PARAMETERS, NAME_OF_CALLED());
    } else if (!intrinsic) {
        arguments = PROMOTE_ARGUMENTS(arguments);
        CALL.parameters = 0;
        CALL.ellipsis = FF_ELLIPSIS;
        if (arguments)
            CONVERT_ARGUMENTS(arguments);
        REPORT_WARNING(CALL.function ? MSG_NO_PROTOTYPE + 1 : MSG_NO_PROTOTYPE, NAME_OF_CALLED());
    } else
        CHECK_EMIT_ARGUMENTS(function->left.symbol->value, arguments);
    type = type->target;
    if (type->kind == TK_ENUM)
        type = AS_ENUM(type)->base;
    else if (type->kind == TK_STRUCT && RETURNED_IN_MEMORY(type)) {
        SYMBOL place = NEW_RESULT_VARIABLE(type);

        arguments = ADD_RESULT_ARGUMENT(type, arguments, place);
        function = MAKE_NODE(EOP_CALL, type, function, arguments);
        arguments = MAKE_NAME_NODE(EOP_PARAM, place);
        function = MAKE_NODE(EOP_COMMA, type, function, arguments);
        if (function->op == EOP_ERROR)
            return function;
        function->flags |= 0x8080;
        return function;
    }
    return MAKE_NODE(EOP_CALL, type, function, arguments);
}

void far pascal CHOOSE_SIMPLIFY(void)
{
    NESTED_CALLS = 0;
}
