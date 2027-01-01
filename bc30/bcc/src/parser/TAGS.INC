/* TAGS.INC: enum, struct, union and class, a part of DECLSPEC.C */

/* SYMBOL when it is the name of a type, otherwise 0. For a template the rest of the name is read. An unknown name can be that of a
   type inside a class; with WARN a message says so. */
static SYMBOL near pascal TYPE_SYMBOL(SYMBOL symbol, int warn)
{
    if (!symbol && CPLUSPLUS && TOKEN.kind == TOK_IDENT)
        symbol = FIND_NESTED_TYPE(TOKEN.value.name, warn);
    if (symbol) {
        if (symbol->storage == SC_TYPEDEF || symbol->storage == SC_TAG)
            return symbol;
        if (symbol->storage == SC_TEMPLATE) {
            PARSE_QUALIFIED_NAME(0);
            if (TOKEN.value.qualified.kind == TOK_IDENT) {
                symbol = TOKEN.value.qualified.symbol;
                if (!symbol)
                    return symbol;
                if (symbol->storage == SC_TYPEDEF || symbol->storage == SC_TAG)
                    return symbol;
            }
        }
        symbol = 0;
    }
    return symbol;
}

/* the name after struct, class, union or enum; mentioned: without a body, and not in a declaration of only this name */
static SYMBOL near pascal DECLARE_TAG(NAME name, TYPE type, int mentioned)
{
    SCOPE scope;
    int flags = name == BLANK_NAME ? SYMF_NAMELESS : 0;

    if (CPLUSPLUS) {
        if (mentioned)
            return DECLARE_SYMBOL(name, GLOBAL_SCOPE, 1, SC_TAG, type, 0, flags);
        if (READING_MEMBERS)
            return DECLARE_MEMBER(name, 1, SC_TAG, type, flags);
    }
    scope = CURRENT_SCOPE;
    if (scope->kind == SCOPE_PROTOTYPE) {
        if (LANGUAGE == LANG_ANSI && !CPLUSPLUS)
            REPORT_NAME_WARNING(MSG_DECLARE_BEFORE_PROTOTYPE, name);
        else
            scope = GLOBAL_SCOPE;
    }
    return DECLARE_SYMBOL(name, scope, 1, SC_TAG, type, 0, flags);
}

/* an enum, from that word on. 0 after a mistake. */
static TYPE near pascal PARSE_ENUM(void)
{
    TYPE type;
    SYMBOL symbol;
    NAME name = 0;
    SYMBOL first, last;
    long value, minimum, maximum;
    int too_large;                      /* for an int or a char */

    if (NEXT_TOKEN() == TOK_IDENT) {
        if (CPLUSPLUS && PEEK_TOKEN() == TOK_SCOPE) {
            PARSE_QUALIFIED_NAME(0);
            if (TOKEN.value.qualified.kind == TOK_NONE) {
                REPORT_AND_SKIP(0);
                return 0;
            }
            symbol = TOKEN.value.qualified.symbol;
            if (PEEK_TOKEN() == TOK_LBRACE) {
                REPORT_ERROR(MSG_MULTIPLE_DECLARATION, (char far *) SPELL_SYMBOL(symbol));
                REPORT_AND_SKIP(0);
            } else
                NEXT_TOKEN();
            return symbol ? symbol->type : 0;
        }
        name = TOKEN.value.name;
        NEXT_TOKEN();
    }
    first = last = 0;
    if (TOKEN.kind == TOK_LBRACE) {
        too_large = 0;
        if (name) {
            symbol = FIND_IN_SCOPE(name, 1, CURRENT_SCOPE);
            if (!symbol) {
                type = NEW_ENUM_TYPE();
                symbol = DECLARE_TAG(name, type, 0);
            } else {
                type = symbol->type;
                if (ENUM_CONSTANTS(type))
                    REPORT_MULTIPLE_DECLARATION(name);
            }
        } else {
            symbol = 0;
            type = NEW_ENUM_TYPE();
        }
        ENUM_TAG(type) = symbol;
        AS_ENUM(type)->w10[0] = CURRENT_SCOPE->kind == SCOPE_PROTOTYPE;
        value = -1;
        minimum = 0;
        maximum = 0;
        while (NEXT_TOKEN() != TOK_RBRACE) {
            if (TOKEN.kind != TOK_IDENT)
                break;
            name = TOKEN.value.name;
            if (READING_MEMBERS && CPLUSPLUS && name == CLASS_BEING_DEFINED_NAME)
                REPORT_NAME_ERROR(MSG_MEMBER_NAMED_AS_CLASS, name);
            if (NEXT_TOKEN() == TOK_ASSIGN) {
                NEXT_TOKEN();
                PARSE_CONSTANT_EXPR(CONST_ENUM, &value);
                if (KIND_FLAGS[CONSTANT_KIND] & KF_UNSIGNED) {
                    if ((unsigned long) value > KIND_RANGE(TK_INT).maximum) {
                        too_large = 1;
                        if (LANGUAGE == LANG_ANSI || (unsigned long) value > KIND_RANGE(TK_UINT).maximum)
                            goto out_of_range;
                    }
                } else if (value < KIND_RANGE(TK_INT).minimum || value > KIND_RANGE(TK_INT).maximum) {
                    too_large = 1;
out_of_range:
                    REPORT_NAME_ERROR(MSG_ENUM_VALUE_TOO_LARGE, name);
                }
            } else {
                if (value == KIND_RANGE(TK_INT).maximum)
                    REPORT_ERROR(MSG_CONSTANT_TOO_LARGE);
                value++;
            }
            symbol = READING_MEMBERS ? DECLARE_MEMBER(name, 0, SC_ENUM_CONST, type, SYMF_USED | SYMF_WARNED) :
                DECLARE_SYMBOL(name, CURRENT_SCOPE, 0, SC_ENUM_CONST, type, 0, SYMF_USED | SYMF_WARNED);
            if (last)
                last->next = symbol;
            else
                first = symbol;
            last = symbol;
            symbol->value = value;
            if (value < minimum)
                minimum = value;
            if (value > maximum)
                maximum = value;
            if (TOKEN.kind != TOK_COMMA)
                break;
        }
        if (TOKEN.kind != TOK_RBRACE) {
            REPORT_AND_SKIP(MSG_ENUM_SYNTAX);
            return 0;
        }
        if (!first && !CPLUSPLUS)
            REPORT_ERROR(MSG_IDENTIFIER_EXPECTED);
        NEXT_TOKEN();
        if (!ENUMS_ARE_INT && !too_large) {
            if (minimum >= 0 && maximum <= 255)
                AS_ENUM(type)->base = BASIC_TYPES[TK_UCHAR];
            else if (minimum >= -128 && maximum <= 127)
                AS_ENUM(type)->base = BASIC_TYPES[TK_CHAR];
        }
        ENUM_CONSTANTS(type) = first;
    } else if (name) {
        symbol = FIND_SYMBOL(name, 1);
        if (!symbol) {
            if (CPLUSPLUS) {
                symbol = FIND_NESTED_TYPE(name, 0);
                if (symbol && symbol->type->kind == TK_ENUM) {
                    REPORT_WARNING(MSG_USE_QUALIFIED_NAME, (char far *) SPELL_SYMBOL(symbol));
                    return symbol->type;
                }
            }
            if (!ENUMS_ARE_INT || LANGUAGE == LANG_ANSI)
                REPORT_NAME_ERROR(MSG_NOT_AN_ENUM_TAG, name);
            type = NEW_ENUM_TYPE();
            DECLARE_TAG(name, type, 1);
            ENUM_TAG(type) = symbol;    /* bug, only read in the code: this is not the new symbol but 0, or the other type found */
        } else
            type = symbol->type;
    } else {
        REPORT_AND_SKIP(MSG_ENUM_SYNTAX);
        return 0;
    }
    return type;
}

/* a struct, union or class, from that word on. Members in C are read here, and in C++ by PARSE_CLASS_BODY. 0 after a mistake. */
static TYPE near pascal PARSE_STRUCT(void)
{
    TYPE type;
    NAME name;
    unsigned flags;                     /* STF_... */
    int options;
    int scope;
    SYMBOL first, last;
    SYMBOL symbol;
    int storage;
    unsigned long size;
    int has_modifier;
    int file, line;
    TYPE base;
    DECLARATOR declarator;
    TYPE member_type;
    NAME member;
    long value;
    register unsigned bits;                      /* of the bit fields since SIZE */

    switch (TOKEN.kind) {
    case TOK_STRUCT:
        flags = 0;
        break;
    case TOK_UNION:
        flags = STF_UNION;
        break;
    case TOK_CLASS:
        flags = STF_CLASS;
        break;
    }
    NEXT_TOKEN();
    if (CPLUSPLUS) {
        has_modifier = 0;
        options = 0;
        for (;;) {
            switch (TOKEN.kind) {
            case TOK_NEAR:
                break;
            case TOK_FAR:
                flags |= STF_FAR_THIS;
                break;
            case TOK_HUGE:
                flags |= STF_FAR_THIS | STF_FAR_OBJECT;
                break;
            case TOK_EXPORT:
                flags |= STF_EXPORT | STF_FAR_THIS | STF_FAR_OBJECT;
                break;
            default:
                goto modifiers_read;
            }
            if (has_modifier)
                REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
            has_modifier = 1;
            NEXT_TOKEN();
        }
modifiers_read:
        if (DEEP_VIRTUAL_BASES | THIS_SIZED_BASES | CLASS_ARGUMENTS_BY_ADDRESS | PASCAL_THIS_FIRST | VTABLE_POINTER_LAST |
            NO_HIDDEN_MEMBERS) {
            if (DEEP_VIRTUAL_BASES)
                options |= STO_DEEP_VIRTUAL_BASES;
            if (THIS_SIZED_BASES)
                options |= STO_THIS_SIZED_BASES;
            if (CLASS_ARGUMENTS_BY_ADDRESS)
                options |= STO_ARGUMENTS_BY_ADDRESS;
            if (PASCAL_THIS_FIRST)
                options |= STO_PASCAL_THIS_FIRST;
            if (VTABLE_POINTER_LAST)
                options |= STO_VTABLE_POINTER_LAST;
            if (NO_HIDDEN_MEMBERS)
                options |= STO_NO_HIDDEN_MEMBERS;
        }
    }
    name = 0;
    if (TOKEN.kind == TOK_IDENT) {
        if (BROWSER_INFO && !NESTED_BODIES) {
            file = SOURCE_FILE_NUMBER();
            line = MESSAGE_LINE;
        }
        if (CPLUSPLUS) {
            int next = PEEK_TOKEN();

            if (next == TOK_SCOPE) {
                PARSE_QUALIFIED_NAME(0);
                if (TOKEN.value.qualified.kind == TOK_NONE) {
                    REPORT_AND_SKIP(0);
                    return 0;
                }
                symbol = TOKEN.value.qualified.symbol;
                if (!symbol) {
                    if (TOKEN.value.qualified.name)
                        REPORT_NAME_ERROR(MSG_UNDEFINED_SYMBOL, TOKEN.value.qualified.name);
                    REPORT_AND_SKIP(0);
                    return 0;
                }
                next = PEEK_TOKEN();
                if (next == TOK_LBRACE || next == TOK_COLON) {
                    REPORT_ERROR(MSG_MULTIPLE_DECLARATION, (char far *) SPELL_SYMBOL(symbol));
                    REPORT_AND_SKIP(0);
                    return symbol->type;
                }
                NEXT_TOKEN();
                goto known;
            }
            if (next == TOK_LT) {
                symbol = FIND_SYMBOL(TOKEN.value.name, 0);
                if (symbol && symbol->storage == SC_TEMPLATE) {
                    symbol = EXPAND_TEMPLATE(symbol, 0, 1);
                    if (!symbol)
                        return 0;
                    NEXT_TOKEN();
                    if (TOKEN.kind != TOK_LBRACE && TOKEN.kind != TOK_COLON)
                        goto known;
                    goto known_with_body;
                }
            }
        }
        name = TOKEN.value.name;
        NEXT_TOKEN();
    }
    if (TOKEN.kind != TOK_LBRACE && !(TOKEN.kind == TOK_COLON && CPLUSPLUS)) {
        if (name) {
            if (CPLUSPLUS && FRIEND_COUNT)
                symbol = FIND_IN_SCOPE(name, 1, GLOBAL_SCOPE);
            else if (TOKEN.kind == TOK_SEMICOLON)
                symbol = FIND_IN_SCOPE(name, 1, CURRENT_SCOPE);
            else
                symbol = FIND_SYMBOL(name, 1);
            if (!symbol) {
                if (CPLUSPLUS && !has_modifier) {
                    if (FAR_VTABLES || MEMORY_MODEL == MODEL_HUGE)
                        flags |= STF_FAR_THIS | STF_FAR_OBJECT;
                    else if (MODEL_FAR_DATA || DS_IS_NOT_SS)
                        flags |= STF_FAR_THIS;
                }
                type = NEW_STRUCT_TYPE(flags);
                if (CPLUSPLUS)
                    STRUCT_OPTIONS(type) = options;
                if (FRIEND_COUNT)
                    AS_STRUCT(type)->tag = DECLARE_SYMBOL(name, GLOBAL_SCOPE, 1, SC_TAG, type, 0, 0);
                else
                    AS_STRUCT(type)->tag = DECLARE_TAG(name, type, TOKEN.kind != TOK_SEMICOLON);
            } else {
                unsigned old;

known:
                type = symbol->type;
                old = AS_STRUCT(type)->flags;
                if (CPLUSPLUS) {
                    if (has_modifier && (old & (STF_FAR_THIS | STF_FAR_OBJECT)) != (flags & (STF_FAR_THIS | STF_FAR_OBJECT))) {
                        REPORT_ERROR(MSG_REDECLARED_TYPE, (char far *) SPELL_SYMBOL(symbol));
                        return type;
                    }
                } else if ((old & (STF_UNION | STF_CLASS)) != (flags & (STF_UNION | STF_CLASS)))
                    REPORT_NAME_ERROR(MSG_REDECLARED_TYPE, name);
            }
        } else {
            REPORT_AND_SKIP(MSG_BRACE_EXPECTED);
            type = 0;
        }
        return type;
    }
    if (name) {
        symbol = FIND_IN_SCOPE(name, 1, CURRENT_SCOPE);
        if (!symbol) {
            if (CPLUSPLUS && !has_modifier) {
                if (FAR_VTABLES || MEMORY_MODEL == MODEL_HUGE)
                    flags |= STF_FAR_THIS | STF_FAR_OBJECT;
                else if (MODEL_FAR_DATA || DS_IS_NOT_SS)
                    flags |= STF_FAR_THIS;
            }
            type = NEW_STRUCT_TYPE(flags);
            symbol = AS_STRUCT(type)->tag = DECLARE_TAG(name, type, 0);
            if (CPLUSPLUS)
                STRUCT_OPTIONS(type) = options;
        } else {
            unsigned old;

known_with_body:
            type = symbol->type;
            if (type->kind != TK_STRUCT) {
                REPORT_MULTIPLE_DECLARATION(name);
                REPORT_AND_SKIP(0);
                return type;
            }
            if (AS_STRUCT(type)->size) {
                if (CPLUSPLUS) {
                    REPORT_ERROR(MSG_MULTIPLE_DECLARATION, (char far *) SPELL_STRUCT(type));
                    REPORT_AND_SKIP(0);
                    return type;
                }
                REPORT_MULTIPLE_DECLARATION(name);
            }
            old = AS_STRUCT(type)->flags;
            if (CPLUSPLUS) {
                if (has_modifier && (old & (STF_FAR_THIS | STF_FAR_OBJECT)) != (flags & (STF_FAR_THIS | STF_FAR_OBJECT)))
                    REPORT_NAME_ERROR(MSG_REDECLARED_TYPE, name);
                AS_STRUCT(type)->flags |= flags & STF_EXPORT;
            } else if ((flags & (STF_UNION | STF_CLASS)) != (old & (STF_UNION | STF_CLASS)))
                REPORT_NAME_ERROR(MSG_REDECLARED_TYPE, name);
        }
        if (BROWSER_INFO && !NESTED_BODIES) {
            symbol->defined_file = file;
            symbol->defined_line = line;
        }
    } else {
        type = NEW_STRUCT_TYPE(flags);
        AS_STRUCT(type)->tag = DECLARE_TAG(BLANK_NAME, type, 0);
        if (CPLUSPLUS)
            STRUCT_OPTIONS(type) = options;
    }
    AS_STRUCT(type)->size = 0;
    if (CPLUSPLUS) {
        AS_STRUCT(type)->flags &= ~(STF_UNION | STF_CLASS);
        AS_STRUCT(type)->flags |= (STF_UNION | STF_CLASS) & flags;
        storage = DECL_STORAGE;
        type = PARSE_CLASS_BODY(type, has_modifier, 0);
        DECL_STORAGE = storage;
        return type;
    }
    scope = NEW_SCOPE_NUMBER();
    size = 0;
    bits = 0;
    first = 0;
    storage = DECL_STORAGE;
    while (NEXT_TOKEN() != TOK_RBRACE) {
        if (!TOKEN.kind)
            break;
        NO_TYPE_GIVEN = 0;
        base = PARSE_DECL_SPECIFIERS();
        if (DECL_STORAGE)
            REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[DECL_STORAGE]);
        if (!base) {
            if (TOKEN.kind == TOK_RBRACE)
                break;
            continue;
        }
        if (LANGUAGE == LANG_ANSI && NO_TYPE_GIVEN)
            REPORT_ERROR(MSG_TYPE_NAME_EXPECTED);
        for (;;) {
            int width;

            if (TOKEN.kind == TOK_COLON) {      /* bits without a name */
                NEXT_TOKEN();
                if (!PARSE_CONSTANT_EXPR(CONST_BITFIELD, &value))
                    continue;
                width = value;
                if (value > 16) {
                    REPORT_ERROR(MSG_BITFIELD_TOO_LARGE);
                    width = 1;
                }
                if (width == 0) {
                    if (bits) {
                        if (OPTION_ALIGN)
                            size += KIND_SIZES[TK_SHORT].size;
                        else
                            size += 1;
                        bits = 0;
                    }
                } else if (bits + width > 16) {
                    if (OPTION_ALIGN)
                        size += KIND_SIZES[TK_SHORT].size;
                    else
                        size += 1;
                    bits = 0;
                }
                bits += width;
                if (!OPTION_ALIGN && bits > 8) {
                    size += bits / 8;
                    bits %= 8;
                }
                if (TOKEN.kind == TOK_COMMA) {
                    NEXT_TOKEN();
                    continue;
                }
                if (TOKEN.kind != TOK_SEMICOLON)
                    REPORT_AND_SKIP(MSG_SEMICOLON_MISSING);
                break;
            }
            declarator = PARSE_DECLARATOR(0, 2);
            if (!declarator)
                break;
            member = LAST_DECLARATION.name;
            member_type = BIND_DECLARATOR(declarator, base);
            if (LANGUAGE == LANG_ANSI && member_type->kind == TK_ARRAY && !member_type->more.count)
                REPORT_NAME_ERROR(MSG_SIZE_OF_UNKNOWN, member);
            if (TOKEN.kind == TOK_COLON) {
                NEXT_TOKEN();
                if (!PARSE_CONSTANT_EXPR(CONST_BITFIELD, &value))
                    continue;
                width = value;
                if (value > 16) {
                    REPORT_ERROR(MSG_BITFIELD_TOO_LARGE);
                    width = 1;
                }
                if (value <= 0)
                    REPORT_ERROR(MSG_BITFIELD_EMPTY);
                if (width == 16)
                    width = 0;
                if (bits + width > 16) {
                    if (OPTION_ALIGN)
                        size += KIND_SIZES[TK_SHORT].size;
                    else
                        size += 1;
                    bits = 0;
                }
                if (member_type->kind != TK_INT && member_type->kind != TK_UINT) {
                    if (LANGUAGE == LANG_ANSI) {
                        REPORT_ERROR(MSG_BITFIELD_TYPE);
                        member_type = BASIC_TYPES[TK_INT];
                    } else if (member_type->kind > TK_UINT) {
                        REPORT_ERROR(MSG_BITFIELD_TYPE);
                        member_type = BASIC_TYPES[TK_INT];
                    } else if (member_type->kind <= TK_UCHAR && value > 8) {
                        REPORT_ERROR(MSG_BITFIELD_TOO_LARGE);
                        width = 1;
                    } else
                        REPORT_WARNING(MSG_BITFIELD_TYPE_WARNING);
                }
            } else {
                width = 0;
                if (member_type->kind == TK_FUNCTION)
                    REPORT_ERROR(MSG_FUNCTION_IN_STRUCT);
            }
            if (!(flags & STF_UNION)) {
                if (!width && bits) {
                    size += (bits + 8 - 1) / 8;
                    bits = 0;
                }
                if (OPTION_ALIGN)
                    size += (unsigned) size % TYPE_ALIGNMENT(member_type);
                ADD_STRUCT_MEMBER(member, &first, &last, member_type, size, bits, width, DECL_QUALIFIERS, scope);
                if (!width)
                    size += TYPE_SIZE(member_type);
                else {
                    bits += width;
                    if (!OPTION_ALIGN && bits >= 8) {
                        size += bits / 8;
                        bits %= 8;
                    }
                }
            } else {
                ADD_STRUCT_MEMBER(member, &first, &last, member_type, 0, 0, width, DECL_QUALIFIERS, scope);
                if (!width) {
                    if (TYPE_SIZE(member_type) > size)
                        size = TYPE_SIZE(member_type);
                } else if (KIND_SIZES[TK_SHORT].size > size)
                    size = KIND_SIZES[TK_SHORT].size;
            }
            if (TOKEN.kind == TOK_COMMA) {
                NEXT_TOKEN();
                continue;
            }
            if (TOKEN.kind != TOK_SEMICOLON)
                REPORT_AND_SKIP(MSG_SEMICOLON_MISSING);
            break;
        }
        if (TOKEN.kind == TOK_RBRACE)
            break;
    }
    if (bits) {
        if (OPTION_ALIGN)
            size += KIND_SIZES[TK_SHORT].size;
        else
            size += 1;
    } else if (!size) {
        if (!CPLUSPLUS)
            REPORT_ERROR(MSG_SIZE_UNKNOWN);
        size = 1;
    }
    if (OPTION_ALIGN) {
        size += 1;
        size &= ~1L;
    }
    if (size > 0xFFFF) {
        REPORT_ERROR(MSG_STRUCT_TOO_LARGE);
        size = 1;
    }
    AS_STRUCT(type)->size = size;
    AS_STRUCT(type)->members = first;
    AS_STRUCT(type)->tag->value = scope;
    if (TOKEN.kind == TOK_RBRACE)
        NEXT_TOKEN();
    DECL_STORAGE = storage;
    return type;
}
