/* DECLARE.INC: the names of a declaration, and function definitions in C; a part of DECLSPEC.C */

#define PARAM_IN_REGISTER       0xFE    /* Param.wC of a parameter with the word register */
#define TEXT_CONSTANT           TEXT_NUMBER(0x0B)    /* for GET_TEXT */
#define TEXT_REFERENCE          TEXT_NUMBER(0x0C)
#define TEXT_STATIC_VARIABLES   TEXT_NUMBER(0x11)

/* with -b- an enumeration is a byte, and a local variable of it has a word for itself */
enum StorageClass { STORAGE_NONE = 0, STORAGE_LAST = SC_INLINE };

extern NAME MAIN_NAME;
extern int PROMOTED_KINDS[];            /* by kind: what a small integer becomes as an argument, or 0 */

/* gives NAME in an old-style parameter list its type */
static void near pascal SET_PARAMETER_TYPE(struct Param far *params, NAME name, int storage, TYPE type)
{
    struct Param far *param = params;

    while (param) {
        if (param->name == name) {
            if (param->type) {
                REPORT_MULTIPLE_DECLARATION(name);
                return;
            }
            if (type) {
                if (type->kind == TK_ARRAY) {
                    int distance = DIST_DEFAULT;

                    if (type->attributes & TA_HUGE_ARRAY)
                        distance = DIST_HUGE;
                    type = MAKE_POINTER_TYPE(type->target, 0, 0, distance);
                } else if (type->kind == TK_FUNCTION)
                    type = MAKE_POINTER_TYPE(type, 0, 0, DIST_DEFAULT);
            }
            param->type = type;
            if (storage & SYMF_REGISTER)
                param->wC = PARAM_IN_REGISTER;
            return;
        }
        param = param->next;
    }
    REPORT_NAME_ERROR(MSG_NOT_IN_PARAMETERS, name);
}

/* a parameter without a declaration is an int */
void far pascal DEFAULT_PARAMETER_TYPES(struct Param far *params)
{
    struct Param far *param = params;

    while (param) {
        if (!param->type)
            param->type = BASIC_TYPES[TK_INT];
        param = param->next;
    }
}

/* declares the parameters of FUNCTION_STATE as variables of the present scope, in their order, and returns how many there are. A
   result in memory adds a hidden first one. */
int far pascal DECLARE_PARAMETERS(struct Param far *params)
{
    int number;
    SYMBOL previous;
    SYMBOL this_symbol;
    int find_this;
    struct Param far *param = params;
    int count;
    int flags;

    count = 0;
    previous = 0;
    if ((FUNCTION_STATE.result->kind == TK_MEMBER_PTR || FUNCTION_STATE.result->kind == TK_STRUCT) &&
        RETURNED_IN_MEMORY(FUNCTION_STATE.result)) {
        TYPE type = NEW_POINTER_TYPE(FUNCTION_STATE.result, TK_FAR_PTR, 0, 0, 0);

        previous = FUNCTION_STATE.result_pointer =
            DECLARE_SYMBOL(RESULT_POINTER_NAME, CURRENT_SCOPE, 0, SC_PARAM, type, 0, SYMF_USED | SYMF_WARNED);
        if (!NESTED_BODIES)
            previous->w8 = FIND_OR_ADD_VARIABLE(FUNCTION_STATE.result_pointer, TK_FAR_PTR, 0);
        count++;
        previous->value = count;
        previous->uses = 0;
    }
    /* "this" of a pascal function is the last parameter, and its variable then comes after the others */
    this_symbol = 0;
    find_this = 0;
    if (CPLUSPLUS && FUNCTION_STATE.symbol->type->mode == CONV_PASCAL && FUNCTION_STATE.symbol->storage == SC_MEMBER &&
        !(STRUCT_OPTIONS(MEMBER_OWNER(FUNCTION_STATE.symbol)) & STO_PASCAL_THIS_FIRST) && !NESTED_BODIES && params && params->next)
        find_this = 1;
    number = 1;
    while (params) {
        NAME name;
        SYMBOL symbol;
        TYPE type;

        flags = SYMF_WARNED | params->qualifiers & (TA_CONST | TA_VOLATILE);
        name = params->name;
        if (!name) {
            if (!CPLUSPLUS)
                REPORT_ERROR(MSG_PARAMETER_WITHOUT_NAME, number);
            name = BLANK_NAME;
            flags |= SYMF_NAMELESS;
        }
        if (params->wC == PARAM_IN_REGISTER)
            flags |= SYMF_REGISTER;
        type = params->type;
        if (type->kind == TK_STRUCT && AS_STRUCT(type)->flags & STF_CONSTRUCTOR && STRUCT_OPTIONS(type) & STO_ARGUMENTS_BY_ADDRESS) {
            int distance = DIST_DEFAULT;

            if (AS_STRUCT(type)->flags & (STF_FAR_THIS | STF_FAR_OBJECT))
                distance = DIST_FAR;
            type = MAKE_POINTER_TYPE(type, TA_REFERENCE, 0, distance);
        }
        symbol = DECLARE_SYMBOL(name, CURRENT_SCOPE, 0, SC_PARAM, type, 0, flags);
        if (previous) {                 /* a new symbol is put in front of the others; this one belongs behind the one before */
            CURRENT_SCOPE->names.symbols = NEXT_IN_SCOPE(symbol);
            NEXT_IN_SCOPE(symbol) = NEXT_IN_SCOPE(previous);
            NEXT_IN_SCOPE(previous) = symbol;
        }
        previous = symbol;
        if (CPLUSPLUS && params->qualifiers & 0x80)
            symbol->flags |= SYMF_USED;
        if (!NESTED_BODIES) {
            if (find_this && name == THIS_NAME) {
                this_symbol = symbol;
                find_this = 0;
            } else
                symbol->w8 = FIND_OR_ADD_VARIABLE(symbol, symbol->type->kind, symbol->flags);
        }
        count++;
        symbol->value = count;
        symbol->uses = 0;
        params = params->next;
        number++;
    }
    if (LANGUAGE == LANG_ANSI)
        while (param) {                 /* the constants of an enum that begins in the parameter list */
            TYPE type;
            SYMBOL constant;

            type = param->type;
            while (KIND_FLAGS[type->kind] & KF_POINTER)
                type = type->target;
            if (type->kind == TK_ENUM && AS_ENUM(type)->w10[0]) {
                constant = ENUM_CONSTANTS(type);
                while (constant) {
                    DECLARE_SYMBOL(constant->name, CURRENT_SCOPE, 0, SC_ENUM_CONST, type, 0, SYMF_USED | SYMF_WARNED);
                    constant = constant->next;
                }
            }
            param = param->next;
        }
    if (this_symbol)
        this_symbol->w8 = FIND_OR_ADD_VARIABLE(this_symbol, this_symbol->type->kind, this_symbol->flags);
    return count;
}

/* one declaration of old-style parameters, from the first declarator on; 0 after a mistake */
int far pascal PARSE_OLD_PARAMETERS(byte storage, TYPE base)
{
    DECLARATOR declarator;
    TYPE type;
    int qualifiers = DECL_QUALIFIERS;

    for (;;) {
        DECL_QUALIFIERS = qualifiers;
        declarator = PARSE_DECLARATOR(0, 1);
        if (!declarator)
            return 0;
        type = BIND_DECLARATOR(declarator, base);
        if (type->kind == TK_FUNCTION)
            type = MAKE_POINTER_TYPE(type, 0, 0, DIST_DEFAULT);
        if (storage == SC_TYPEDEF)
            DECLARE_SYMBOL(LAST_DECLARATION.name, GLOBAL_SCOPE, 0, storage, type, 0, DECL_QUALIFIERS & (TA_CONST | TA_VOLATILE));
        else
            SET_PARAMETER_TYPE(OLD_STYLE_PARAMS, LAST_DECLARATION.name, storage, type);
        if (TOKEN.kind != TOK_COMMA)
            break;
        NEXT_TOKEN();
    }
    if (TOKEN.kind != TOK_SEMICOLON) {
        REPORT_AND_SKIP(MSG_COMMA_EXPECTED);
        return 0;
    }
    return 1;
}

/* compares old-style parameters with those of a prototype before. A small integer and a float are passed as int and double. */
void far pascal CHECK_OLD_PARAMETERS(SYMBOL function, struct Param far *prototype, struct Param far *given)
{
    while (given && prototype) {
        TYPE type = given->type;
        int promoted;

        if (type->kind == TK_FLOAT)
            promoted = TK_DOUBLE;
        else
            promoted = PROMOTED_KINDS[type->kind];
        if (promoted) {
            TYPE expected = BASIC_TYPES[promoted];

            if (!TYPES_COMPATIBLE(expected, prototype->type, COMPARE_EXACTLY)) {
                if (LANGUAGE == LANG_ANSI || type->kind == TK_FLOAT)
                    REPORT_NAME_ERROR(MSG_PARAMETER_TYPE, given->name);
            }
        } else if (!TYPES_COMPATIBLE(type, prototype->type, COMPARE_EXACTLY))
            REPORT_NAME_ERROR(MSG_PARAMETER_TYPE, given->name);
        prototype->name = given->name;
        given = given->next;
        prototype = prototype->next;
    }
    if (function->type->attributes & FF_ELLIPSIS) {
        if (prototype)
            REPORT_NAME_ERROR(MSG_REDECLARED_TYPE, function->name);
    } else if (given || prototype)
        REPORT_NAME_ERROR(MSG_REDECLARED_TYPE, function->name);
}

/* at the end of a function: labels that only a goto names */
void far pascal REPORT_UNDEFINED_LABELS(void)
{
    SYMBOL symbol = FUNCTION_SCOPE->names.symbols;

    while (symbol) {
        if (SYMBOL_SPACE(symbol) == SPACE_LABEL && !(symbol->flags & SYMF_WARNED))
            REPORT_NAME_ERROR(MSG_UNDEFINED_LABEL, symbol->name);
        symbol = NEXT_IN_SCOPE(symbol);
    }
}

void far pascal ENTER_FUNCTION_SCOPE(void)
{
    FUNCTION_SCOPE = ENTER_SCOPE(SCOPE_FUNCTION, CURRENT_SCOPE);
}

/* a function definition in C, after its parameter list */
static void near pascal DEFINE_FUNCTION(enum StorageClass storage, TYPE type, int flags)
{
    SYMBOL symbol;
    struct Param far *params;
    int saveregs;
    int end_reached;
    unsigned count;

    if (storage == SC_EXTERN)
        storage = SC_GLOBAL;
    symbol = DECLARE_SYMBOL(LAST_DECLARATION.name, GLOBAL_SCOPE, 0, storage, type, CODE_SEGMENT,
                            flags | SYMF_ASSIGNED | SYMF_IN_NEAR_SEGMENT);
    if (type->attributes & TA_REFERENCE)
        symbol->flags |= SYMF_EXPORT;
    FUNCTION_STATE.result = type->target;
    FUNCTION_STATE.name = symbol->name->text;
    saveregs = 0;
    if (SAVEREGS_PENDING)
        saveregs = 0x20;
    SAVEREGS_PENDING = 0;
    FUNCTION_STATE.weight = 1;
    FUNCTION_STATE.blocks = INIT_FUNCTION_STATE(symbol, FUNCTION_STATE.result, type->more.params, type->mode,
                                                type->attributes | saveregs, CODE_SEGMENT, DECLARATION_FILE, DECLARATION_LINE,
                                                DECLARATION_POSITION);
    if (!type->more.params && OLD_STYLE_PARAMS) {
        while (TOKEN.kind && TOKEN.kind != TOK_LBRACE) {
            if (TOKEN_IS_TYPE_START(TOKEN.kind)) {
                TYPE base = PARSE_DECL_SPECIFIERS();

                if (!base)
                    continue;
                if (DECL_STORAGE == 0)
                    DECL_STORAGE = SC_PARAM;
                else if (DECL_STORAGE != SC_DECL_REGISTER && DECL_STORAGE != SC_TYPEDEF) {
                    REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[DECL_STORAGE]);
                    DECL_STORAGE = SC_PARAM;
                }
                if (TOKEN.kind != TOK_SEMICOLON && !PARSE_OLD_PARAMETERS(DECL_STORAGE, base)) {
                    CURRENT_SCOPE = GLOBAL_SCOPE;
                    return;
                }
            } else {
                REPORT_AND_SKIP(MSG_DECLARATION_EXPECTED);
                if (TOKEN.kind == TOK_RBRACE) {
                    UNREAD_TOKEN();
                    break;
                }
            }
            NEXT_TOKEN();
        }
        DEFAULT_PARAMETER_TYPES(params = OLD_STYLE_PARAMS);
        if ((symbol->type->attributes & FF_NO_PROTOTYPE) == 0 && symbol->type->kind == TK_FUNCTION)
            CHECK_OLD_PARAMETERS(symbol, symbol->type->more.params, params);
    } else
        params = type->more.params;
    FUNCTION_STATE.scope_block = NEW_SCOPE_ENTER_BLOCK(FUNCTION_SCOPE, 0);
    APPEND_BLOCK_CHAIN(FUNCTION_STATE.blocks, FUNCTION_STATE.scope_block, FUNCTION_STATE.weight);
    FUNCTION_STATE.symbol = symbol;
    count = DECLARE_PARAMETERS(params);
    if (symbol->name == MAIN_NAME) {
        if (LANGUAGE == LANG_ANSI && type->target->kind != TK_INT)
            REPORT_ERROR(MSG_MAIN_RESULT);
        if (count) {                    /* the parts of the library that make argv and envp */
            DECLARE_NAMED_GLOBAL(OPTION_UNDERSCORES ? "_setargv__" : "__setargv__", 0);
            if (count >= 3)
                DECLARE_NAMED_GLOBAL(OPTION_UNDERSCORES ? "_setenvp__" : "__setenvp__", 0);
        }
    }
    if (TOKEN.kind) {
        end_reached = PARSE_BLOCK_BODY(1);
        REPORT_UNDEFINED_LABELS();
        if (end_reached) {
            if (FUNCTION_STATE.result->kind != TK_VOID)
                REPORT_WARNING(MSG_NO_RESULT);
            else if (FUNCTION_STATE.returns_value == 2)
                REPORT_WARNING(MSG_RETURNS_MIXED);
        }
    }
    APPEND_BLOCK_CHAIN(FUNCTION_STATE.blocks, NEW_SCOPE_EXIT_BLOCK(FUNCTION_STATE.scope_block), FUNCTION_STATE.weight);
    LEAVE_SCOPE();
    MESSAGE_LINE = TOKEN.line;
    SET_MESSAGE_COLUMN();
    FINISH_FUNCTION_BLOCKS(FUNCTION_STATE.blocks, TOKEN.file, TOKEN.line);
    RTL_MEMSET(&FUNCTION_STATE, 0, sizeof(FUNCTION_STATE));
    ARGSUSED_PENDING = 0;
    CURRENT_SCOPE = GLOBAL_SCOPE;
    if (TOKEN.kind == TOK_RBRACE)
        NEXT_TOKEN();
    if (SCRATCH_COUNT) {
        RESET_SCRATCH();
        return;
    }
    (void) 0;                           /* match: the original does not merge the two returns */
}

/* the symbol of a static member of a class that is defined outside it, or 0 after a mistake */
SYMBOL far pascal FIND_STATIC_MEMBER(TYPE type, byte storage)
{
    SYMBOL symbol = FIND_MEMBER(LAST_DECLARATION.name, LAST_DECLARATION.qualifier);

    if (!symbol) {
        REPORT_ERROR(MSG_NOT_A_MEMBER, (char far *) LAST_DECLARATION.name->text, (char far *) SPELL_STRUCT(LAST_DECLARATION.qualifier));
        REPORT_AND_SKIP(0);
        return 0;
    }
    if (symbol->storage != SC_MEMBER || !(symbol->more_flags & 8)) {
        REPORT_ERROR(MSG_MULTIPLE_DECLARATION, (char far *) SPELL_MEMBER(LAST_DECLARATION.name, LAST_DECLARATION.qualifier));
        REPORT_AND_SKIP(0);
        return 0;
    }
    if (!TYPES_COMPATIBLE(symbol->type, type, COMPARE_EXACTLY) ||
        (int) (symbol->flags & (TA_CONST | TA_VOLATILE)) != (DECL_QUALIFIERS & (TA_CONST | TA_VOLATILE))) {
        REPORT_ERROR(MSG_REDECLARED_TYPE, (char far *) SPELL_SYMBOL(symbol));
        REPORT_AND_SKIP(0);
        return 0;
    }
    if (storage != SC_GLOBAL) {
        REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[storage]);
        REPORT_AND_SKIP(0);
        return 0;
    }
    if (symbol->flags & SYMF_ASSIGNED) {
        REPORT_ERROR(MSG_MEMBER_INITIALIZED_TWICE, (char far *) SPELL_SYMBOL(symbol));
        REPORT_AND_SKIP(0);
        return 0;
    }
    if (LAST_DECLARATION.distance == 0 && AS_STRUCT(MEMBER_OWNER(symbol))->flags & STF_FAR_OBJECT)
        LAST_DECLARATION.distance = DIST_FAR;
    return symbol;
}

/* the declarators after the specifiers, with their values, to the ; or to the end of a function. For AT_MEMBER base is the whole
   type. */
void far pascal PARSE_DECLARATORS(byte storage, TYPE base, byte place)
{
    DECLARATOR declarator;
    TYPE type;
    enum StorageClass used_storage;
    SYMBOL symbol;
    int qualifiers;
    TYPE decl_type;
    struct Modifiers modifiers;
    int word;
    int in_register;
    int segment;
    int body_allowed;
    int has_value, is_defined;
    int flags, more_flags;

    in_register = 0;
    if (storage == SC_DECL_REGISTER) {
        in_register = SYMF_REGISTER;
        storage = SC_AUTO;
    }
    qualifiers = DECL_QUALIFIERS;
    decl_type = DECL_TYPE;
    modifiers = DECL_MODIFIERS;
    word = DECL_WORD;
    body_allowed = place == AT_FILE;
    for (;;) {
        DECL_QUALIFIERS = qualifiers;
        DECL_TYPE = decl_type;
        DECL_MODIFIERS = modifiers;
        modifiers.distance = word;      /* far is only for the first name, but that of a typedef is for all */
        if (place != AT_MEMBER) {
            PARAMETER_DEPTH = 1;
            declarator = PARSE_DECLARATOR(body_allowed, 0);
            PARAMETER_DEPTH = 0;
            if (!declarator)
                return;
        }
        more_flags = 0;
        has_value = is_defined = 0;
        if (TOKEN.kind == TOK_ASSIGN || TOKEN.kind == TOK_LPAREN && CPLUSPLUS)
            has_value = 1;
        if (has_value || CPLUSPLUS && storage != SC_EXTERN)
            is_defined = 1;
        if (place == AT_MEMBER)
            type = base;
        else {
            if (!base) {
                if ((TOKEN.kind == TOK_SEMICOLON || TOKEN.kind == TOK_COMMA || has_value) && declarator->kind == 0)
                    REPORT_ERROR(MSG_TYPE_NAME_EXPECTED);
                base = BASIC_TYPES[TK_INT];
            }
            type = BIND_DECLARATOR(declarator, base);
        }
        used_storage = storage;
        flags = 0;
        if (CPLUSPLUS) {
            if (LAST_DECLARATION.name_kind && type->kind != TK_FUNCTION) {
                if (LAST_DECLARATION.name_kind == NAME_OPERATOR || LAST_DECLARATION.name_kind == NAME_CONVERSION) {
                    REPORT_AND_SKIP(MSG_OPERATOR_NOT_FUNCTION);
                    return;
                } else {                /* match: the original has the same call twice */
                    REPORT_AND_SKIP(MSG_OPERATOR_NOT_FUNCTION);
                    return;
                }
                return;
            }
            if (place == AT_BLOCK && LAST_DECLARATION.qualifier) {
                REPORT_NAME_ERROR(MSG_NAME_WITH_QUALIFIER, LAST_DECLARATION.name);
                REPORT_AND_SKIP(0);
                return;
            }
        }
        if (used_storage == SC_TYPEDEF) {
            if (LAST_DECLARATION.qualifier) {
                REPORT_NAME_ERROR(MSG_NAME_WITH_QUALIFIER, LAST_DECLARATION.name);
                LAST_DECLARATION.qualifier = 0;
            }
            if (LAST_DECLARATION.distance == DIST_FAR && type->kind != TK_FUNCTION)
                flags = SYMF_FAR;
        } else if (type->kind == TK_FUNCTION) {
            if ((OLD_STYLE_PARAMS || (TOKEN.kind == TOK_LBRACE || TOKEN.kind == TOK_COLON) && CURRENT_SCOPE == GLOBAL_SCOPE) &&
                place != AT_BLOCK)
                ENTER_FUNCTION_SCOPE();
            flags = type->attributes & FF_FAR ? SYMF_FAR : SYMF_IN_NEAR_SEGMENT;
            if (type->mode == CONV_PASCAL)
                more_flags |= SYMF_PASCAL;
            else if (type->mode == CONV_FASTCALL)
                more_flags |= SYMF_FASTCALL;
            more_flags |= LAST_DECLARATION.this_qualifiers;
            if (CURRENT_SCOPE != GLOBAL_SCOPE && place != AT_BLOCK) {
                if (LANGUAGE == LANG_ANSI && base == type)
                    REPORT_ERROR(MSG_FUNCTION_BY_TYPEDEF);
                more_flags |= in_register | flags;
                if (CPLUSPLUS) {
                    DEFINE_CPP_FUNCTION(used_storage, type, more_flags, declarator->modifiers.distance, 0);
                    return;
                } else {
                    DEFINE_FUNCTION(used_storage, type, more_flags);
                    return;
                }
                return;
            }
            if (storage == SC_STATIC) {
                if (LANGUAGE == LANG_ANSI && place == AT_BLOCK)
                    REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[SC_STATIC]);
            } else
                used_storage = storage == SC_INLINE ? SC_STATIC : SC_EXTERN;
            if (CPLUSPLUS) {
                int unused;

                TEMPLATE_MAY_MATCH = 0;
                symbol = DECLARE_CPP_FUNCTION(CURRENT_SCOPE, used_storage, type, 0, more_flags | in_register | flags, &unused);
                if (TEMPLATE_MAY_MATCH)
                    MATCH_TEMPLATES(symbol);
                if (storage == SC_INLINE)
                    FUNCTION_FLAGS(symbol) |= 0x10;
            } else
                symbol = DECLARE_SYMBOL(LAST_DECLARATION.name, CURRENT_SCOPE, 0, used_storage, type, -1,
                                        more_flags | in_register | flags);
            if (type->attributes & TA_REFERENCE)
                symbol->flags |= SYMF_EXPORT;
            if (TOKEN.kind == TOK_COMMA) {
                NEXT_TOKEN();
                continue;
            }
            if (TOKEN.kind != TOK_SEMICOLON) {
                REPORT_SYMBOL_AND_SKIP(MSG_DECLARATION_SYNTAX, symbol);
                return;
            }
            return;
        } else {
            segment = BSS_SEGMENT;
            if (type->kind == TK_STRUCT)
                in_register &= ~SYMF_REGISTER;
            else if (type->kind == TK_VOID)
                REPORT_NAME_ERROR(MSG_SIZE_OF_UNKNOWN, LAST_DECLARATION.name);
            if (LAST_DECLARATION.qualifier) {
                symbol = FIND_STATIC_MEMBER(type, used_storage);
                if (!symbol)
                    return;
                goto defined;
            }
            /* a constant is static in C++ */
            if (DECL_QUALIFIERS & TA_CONST && CPLUSPLUS && used_storage == SC_GLOBAL) {
                symbol = FIND_IN_SCOPE(LAST_DECLARATION.name, 0, CURRENT_SCOPE);
                if (!symbol || symbol->storage != SC_EXTERN)
                    used_storage = SC_STATIC;
            }
            switch (used_storage) {
            case SC_EXTERN:
                if (!has_value) {
                    if (LAST_DECLARATION.convention == CONV_PASCAL)
                        flags |= SYMF_PASCAL;
                    else if (LAST_DECLARATION.convention == 0 && CALLING_CONVENTION == CALL_PASCAL)
                        flags |= SYMF_PASCAL;
                    if (LAST_DECLARATION.distance == DIST_NEAR)
                        flags |= SYMF_IN_NEAR_SEGMENT;
                    else if (LAST_DECLARATION.distance == DIST_FAR || MEMORY_MODEL == MODEL_HUGE || DATA_IS_FAR) {
                        flags |= SYMF_FAR;
                        segment = -1;
                    } else
                        flags |= SYMF_IN_NEAR_SEGMENT;
                    break;
                }
                if (place == AT_BLOCK) {
                    REPORT_AND_SKIP(MSG_EXTERN_WITH_VALUE);
                    return;
                }
                used_storage = SC_GLOBAL;
                /* fall through */
            case SC_GLOBAL:
defined:
                if (LAST_DECLARATION.convention == CONV_PASCAL)
                    flags |= SYMF_PASCAL;
                else if (LAST_DECLARATION.convention == 0 && CALLING_CONVENTION == CALL_PASCAL)
                    flags |= SYMF_PASCAL;
                /* fall through */
            case SC_STATIC:
                if (CURRENT_SCOPE != GLOBAL_SCOPE && CURRENT_SCOPE->kind != SCOPE_TEMPLATE) {
                    flags |= SYMF_ASSIGNED;
                    used_storage = SC_BLOCK_STATIC;
                    if (READING_INLINE_BODY && !NESTED_BODY_FAILED) {
                        REPORT_WARNING(MSG_NOT_INLINE, GET_TEXT(TEXT_STATIC_VARIABLES));
                        NESTED_BODY_FAILED = 1;
                    }
                }
                if (place == AT_MEMBER && TEMPLATE_MEMBER) {
                    int group, common;

                    flags |= symbol->flags & SYMF_FAR;
                    group = DATA_SEGMENT;
                    if (flags & SYMF_FAR)
                        group |= 0x8000;
                    common = DEFINE_COMMON_SEGMENT(COMMON_SEGMENTS + 0x4000, group, 2, KEEP_TEXT(LINKER_NAME(symbol)));
                    symbol->flags |= SYMF_COMMON;
                    segment = common;
                    symbol->value = COMMON_SEGMENTS++;
                } else if (LAST_DECLARATION.distance == DIST_FAR) {
                    segment = -1;
                    if (has_value) {
                        if (type->kind == TK_ARRAY && type->attributes & TA_HUGE_ARRAY)
                            segment = DEFINE_ARRAY_SEGMENTS(type);
                        else
                            segment = DEFINE_FAR_SEGMENT(TYPE_SIZE(type));
                    } else if (!TYPE_SIZE(type))
                        REPORT_NAME_ERROR(MSG_SIZE_OF_UNKNOWN, LAST_DECLARATION.name);
                    flags |= SYMF_FAR;
                } else if (DATA_IS_FAR && !is_defined)
                    flags |= SYMF_FAR;
                else {
                    flags |= SYMF_IN_NEAR_SEGMENT;
                    if (is_defined)
                        segment = DATA_SEGMENT;
                }
                if (is_defined)
                    flags |= SYMF_ASSIGNED;
                break;
            case SC_AUTO:
                if (LAST_DECLARATION.distance)
                    REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
                if (is_defined)
                    flags |= SYMF_ASSIGNED | SYMF_IN_NEAR_SEGMENT;
                else if (!TYPE_SIZE(type))
                    REPORT_NAME_ERROR(MSG_SIZE_OF_UNKNOWN, LAST_DECLARATION.name);
            }
        }
        if (CPLUSPLUS && used_storage != SC_EXTERN && used_storage != SC_TYPEDEF) {
            if (used_storage == SC_INLINE) {
                REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[SC_INLINE]);
                used_storage = SC_EXTERN;
            } else if (type->kind == TK_STRUCT && AS_STRUCT(type)->flags & STF_ABSTRACT)
                REPORT_ERROR(MSG_ABSTRACT_CLASS, (char far *) SPELL_STRUCT(type));
            flags |= SYMF_ASSIGNED;
        }
        if (AUTO_FAR_DATA && MODEL_FAR_DATA && LAST_DECLARATION.distance != DIST_NEAR && !(flags & SYMF_FAR)) {
            if (used_storage == SC_EXTERN) {
                segment = -1;
                flags &= ~SYMF_IN_NEAR_SEGMENT;
                flags |= SYMF_FAR;
            } else if (used_storage != SC_AUTO) {
                if (has_value || !COMDEF_VARIABLES && (used_storage == SC_GLOBAL || used_storage == SC_STATIC)) {
                    unsigned long size = TYPE_SIZE(type);

                    if (size >= FAR_DATA_THRESHOLD) {
                        if (has_value)
                            segment = DEFINE_FAR_SEGMENT(size);
                        else
                            segment = -1;
                        flags &= ~SYMF_IN_NEAR_SEGMENT;
                        flags |= SYMF_FAR;
                    }
                } else if (used_storage == SC_GLOBAL && COMDEF_VARIABLES) {
                    segment = -1;
                    flags &= ~SYMF_IN_NEAR_SEGMENT;
                    flags |= SYMF_FAR;
                }
            }
        }
        if (!has_value && !CPLUSPLUS && COMDEF_VARIABLES && used_storage == SC_GLOBAL) {
            used_storage = SC_EXTERN;
            flags |= SYMF_SIZE_UNKNOWN;
            if (MODEL_FAR_DATA && AUTO_FAR_DATA && LAST_DECLARATION.distance != DIST_NEAR) {
                segment = -1;
                flags &= ~SYMF_IN_NEAR_SEGMENT;
                flags |= SYMF_FAR;
            }
        }
        more_flags = in_register | flags | DECL_QUALIFIERS;
        if (LAST_DECLARATION.qualifier) {
            if ((int) (symbol->flags & SYMF_FAR) != (more_flags & SYMF_FAR))
                REPORT_ERROR(MSG_REDECLARED_TYPE, (char far *) SPELL_SYMBOL(symbol));
            symbol->type = FULLER_TYPE(type, symbol->type);
            symbol->segment = segment;
            symbol->flags |= more_flags & ~SYMF_PASCAL;
        } else {
            symbol = DECLARE_SYMBOL(LAST_DECLARATION.name, CURRENT_SCOPE, 0, used_storage, type, segment, more_flags);
            if (BROWSER_INFO && !NESTED_BODIES &&
                (more_flags & (SYMF_ASSIGNED | SYMF_SIZE_UNKNOWN) || used_storage == SC_TYPEDEF || used_storage == SC_GLOBAL)) {
                symbol->defined_file = SOURCE_FILE_NUMBER();
                symbol->defined_line = MESSAGE_LINE;
            }
        }
        type = symbol->type;
        if (used_storage == SC_AUTO || used_storage == SC_PARAM)
            symbol->w8 = FIND_OR_ADD_VARIABLE(symbol, type->kind, symbol->flags);
        if (has_value) {
            int in_parentheses = 0;

            symbol->flags |= SYMF_WARNED;
            if (TOKEN.kind == TOK_LPAREN) {
                if (type->kind == TK_STRUCT && AS_STRUCT(type)->flags & STF_CONSTRUCTOR) {
                    if (used_storage <= SC_BLOCK_STATIC)
                        RESERVE_VARIABLE(symbol);
                    CONSTRUCT_VARIABLE(symbol, used_storage);
                    goto declared;
                }
                in_parentheses = 1;
            }
            NEXT_TOKEN();
            if (used_storage == SC_GLOBAL || used_storage == SC_BLOCK_STATIC || used_storage == SC_STATIC) {
                int mode = 1;
                TYPE lookup_class;
                SCOPE lookup_scope;

                if (symbol->flags & TA_CONST && MERGE_STRINGS && used_storage != SC_BLOCK_STATIC && type->kind == TK_ARRAY &&
                    type->target->kind <= TK_UCHAR && LAST_DECLARATION.distance != DIST_FAR && LAST_DECLARATION.distance != DIST_HUGE)
                    mode = 2;           /* it goes to the strings */
                lookup_class = LOOKUP_CLASS;
                lookup_scope = LOOKUP_SCOPE;
                if (symbol->storage == SC_MEMBER) {
                    LOOKUP_CLASS = MEMBER_OWNER(symbol);
                    LOOKUP_SCOPE = CLASS_SCOPE(LOOKUP_CLASS);
                }
                INITIALIZE_STATIC(symbol, mode);
                LOOKUP_CLASS = lookup_class;
                LOOKUP_SCOPE = lookup_scope;
                if (AUTO_FAR_DATA && MODEL_FAR_DATA && LAST_DECLARATION.distance != DIST_NEAR && !(flags & SYMF_FAR) &&
                    TYPE_SIZE(symbol->type) >= FAR_DATA_THRESHOLD)
                    REPORT_SYMBOL_WARNING(MSG_NEAR_ARRAY, symbol);
            } else if (used_storage == SC_AUTO || used_storage == SC_DECL_REGISTER)
                INITIALIZE_AUTO(symbol);
            if (in_parentheses) {
                if (TOKEN.kind == TOK_RPAREN)
                    NEXT_TOKEN();
                else
                    REPORT_AND_SKIP(MSG_PARENTHESIS_EXPECTED);
            }
        } else if (CPLUSPLUS) {
            if (used_storage == SC_EXTERN)
                ;
            else if (used_storage == SC_TYPEDEF) {
                if (type->kind == TK_STRUCT) {
                    if (AS_STRUCT(type)->tag->name == BLANK_NAME)
                        AS_STRUCT(type)->tag = symbol;
                } else if (type->kind == TK_ENUM) {
                    if (!ENUM_TAG(type))
                        ENUM_TAG(type) = symbol;
                }
            } else {
                TYPE object;

                symbol->flags |= SYMF_ASSIGNED;
                object = type;
                while (object->kind == TK_ARRAY) {
                    if (!object->more.count) {
                        REPORT_SYMBOL_ERROR(MSG_SIZE_OF_UNKNOWN, symbol);
                        goto declared;
                    }
                    object = object->target;
                }
                if (object->kind == TK_STRUCT && AS_STRUCT(object)->flags & STF_CONSTRUCTOR) {
                    symbol->flags |= SYMF_WARNED;
                    if (!(AS_STRUCT(object)->flags & STF_CONSTRUCTOR_RUNS) &&
                        (used_storage <= SC_BLOCK_STATIC || used_storage == SC_MEMBER) && type == object)
                        EMIT_OBJECT_AS_DATA(symbol);
                    else {
                        if (used_storage <= SC_BLOCK_STATIC)
                            RESERVE_VARIABLE(symbol);
                        CONSTRUCT_VARIABLE(symbol, used_storage);
                        goto declared;
                    }
                } else {
                    if (KIND_FLAGS[type->kind] & KF_POINTER && type->attributes & TA_REFERENCE)
                        REPORT_ERROR(MSG_MUST_BE_INITIALIZED, GET_TEXT(TEXT_REFERENCE), (char far *) symbol->name->text);
                    if (DECL_QUALIFIERS & TA_CONST)
                        REPORT_ERROR(MSG_MUST_BE_INITIALIZED, GET_TEXT(TEXT_CONSTANT), (char far *) symbol->name->text);
                    if (used_storage <= SC_BLOCK_STATIC)
                        RESERVE_VARIABLE(symbol);
                }
                if (object->kind == TK_STRUCT && AS_STRUCT(object)->flags & STF_DESTRUCTOR) {
                    if (used_storage == SC_AUTO || used_storage == SC_DECL_REGISTER)
                        FUNCTION_STATE.destructions = ADD_DESTRUCTION(symbol, object, 0, FUNCTION_STATE.destructions);
                    else
                        FILE_DESTRUCTORS = ADD_DESTRUCTION(symbol, object, 0, FILE_DESTRUCTORS);
                }
            }
        } else if (used_storage == SC_BLOCK_STATIC)
            RESERVE_VARIABLE(symbol);
        else if ((used_storage == SC_AUTO || used_storage == SC_DECL_REGISTER) && !TYPE_SIZE(type))
            REPORT_SYMBOL_ERROR(MSG_SIZE_OF_UNKNOWN, symbol);
declared:
        if (TOKEN.kind == TOK_COMMA && place != AT_MEMBER) {
            NEXT_TOKEN();
            continue;
        }
        if (TOKEN.kind != TOK_SEMICOLON)
            REPORT_SYMBOL_AND_SKIP(used_storage == SC_TYPEDEF ? MSG_COMMA_EXPECTED : MSG_DECLARATION_SYNTAX, symbol);
        return;
    }
}
