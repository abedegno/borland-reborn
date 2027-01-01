/* in BCC: 23 at 0000 */
/* in the IDE: 124 at 0255 */
/* opts: -b- */
/* INITLIST.C: what a variable begins with: the value after =, a list in braces, or a constructor with its arguments. The value of a
   static variable goes into its segment while it is read, and CPPINIT.C has what C++ adds; an automatic variable gets its value
   from code. */
#include "CODE.H"
#include "TOKEN.H"
#include "DECL.H"
#include "DIAG.H"
#include "INPUT.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "TYPES.H"
#include "EXPRPARS.H"
#define INITLIST_C
#include "CLASSES.H"

#define MSG_INITIALIZER_WITH_BRACES 0x65 /* Objects of type '%s' cannot be initialized with { } */
#define MSG_TOO_MANY_INITIALIZERS 0xB3
#define MSG_EXPRESSION_EXPECTED 0xCF
#define MSG_CLOSING_BRACE_EXPECTED 0xE4
#define MSG_PARTIALLY_BRACKETED 0x163
#define TEXT_INITIALIZED_AUTO   TEXT_NUMBER(0x12)    /* for GET_TEXT */
#define EOP_BLOCK_COPY          0x3A    /* copies as many bytes as the right side says; the left one is an assignment (probably) */

/* the second parameter of INITIALIZE_STATIC */
#define IN_SEGMENT      1
#define IN_STRINGS      2               /* among the strings of the program, where an equal one can be used instead */

/* with -b- it is a byte */
enum Answer { NO, YES };

#define NO_LIMIT        0xFFFF
#define NO_SEGMENT      0xFFFF          /* Symbol.segment: to be chosen here */
#define APPEND_BLOCK(block) APPEND_BLOCK_CHAIN(FUNCTION_STATE.blocks, block, FUNCTION_STATE.weight)

extern void (far pascal *RESERVE_BYTES)(unsigned size);     /* 8426 */
unsigned long far pascal CURRENT_SEGMENT_SIZE(void);

/* where a bit field is: what Symbol has from value on */
struct BitPlace { unsigned offset; byte shift, width; };
#define BIT_PLACE(member)       (*(struct BitPlace far *) &(member)->value)

/* bit fields are collected until the next byte begins */
static int field_bits;                  /* those that have not been written */
static int field_open;                  /* the last member was a bit field */
static unsigned field_offset;           /* where the lowest byte of field_bits belongs */
int INIT_FLAGS;
SYMBOL INIT_OBJECT;
unsigned INIT_OFFSET;
static int list_depth;                  /* 0 for the variable itself */
enum Answer INIT_ONCE, INIT_IN_FUNCTION;
int INIT_ONCE_LABEL;
SYMBOL INIT_ONCE_FLAG;
int INIT_NOT_PLACED;

static int near pascal INITIALIZE_BIT_FIELD(SYMBOL member);
static void near pascal NEXT_ARRAY_SEGMENT(void);
static SYMBOL near pascal NEXT_DATA_MEMBER(SYMBOL member);
static EXPR near pascal CONSTRUCT_REMAINDER(TYPE type, unsigned count);
static void near pascal EMIT_FIELD_BYTE(int value);

/* reads a value for an object of TYPE: an expression or, for arrays and structs, also a list. Returns TYPE, or a new type when it
   is an array whose size comes from the list; 0 after a mistake, when the rest has been skipped */
static TYPE near pascal READ_INITIALIZER(TYPE type)
{
    EXPR value;
    int braces;
    register unsigned count;            /* elements, or bytes of a struct, so far */
    register unsigned limit;            /* elements; in a struct the alignment of a member */

    list_depth++;
    braces = 0;
    if (TOKEN.kind == TOK_LBRACE) {
        braces++;
        NEXT_TOKEN();
    }
    switch (type->kind) {
        struct Destruction far *older;

    case TK_ARRAY: {
        TYPE element = type->target;
        int is_huge = type->attributes & TA_HUGE_ARRAY;
        unsigned elements;

        limit = elements = type->more.count;
        count = 0;
        if (is_huge && (unsigned long) type->more.count >= 0x10000)
            limit = NO_LIMIT;
        if (!limit) {
            if (list_depth)
                REPORT_ERROR(MSG_SIZE_UNKNOWN);
            limit = NO_LIMIT;
        }
        if (TOKEN.kind == TOK_STRING && element->kind <= TK_UCHAR) {
            do {
                WRITE_STRING(INIT_FLAGS);
                count += TOKEN.value.length;
            } while (NEXT_TOKEN() == TOK_STRING);
            if (!elements) {
                if (INIT_FLAGS == IN_SEGMENT)
                    EMIT_BYTE(0);
                else
                    KEEP_STRING_BYTE(0);
                count++;
            } else if (INIT_FLAGS == IN_STRINGS)
                while (count < elements) {
                    count++;
                    KEEP_STRING_BYTE(0);
                }
            if (count + CPLUSPLUS > limit && (count > limit || LANGUAGE == LANG_ANSI)) {
                REPORT_ERROR(MSG_TOO_MANY_INITIALIZERS);
                limit = NO_LIMIT;
            }
            if (braces) {
                if (TOKEN.kind != TOK_RBRACE) {
                    REPORT_AND_SKIP(MSG_CLOSING_BRACE_EXPECTED);
                    return 0;
                }
                NEXT_TOKEN();
            }
            INIT_OFFSET += count;
        } else if (!braces) {
            if (!list_depth) {
                REPORT_AND_SKIP(MSG_BRACE_EXPECTED);
                return 0;
            }
            REPORT_WARNING(MSG_PARTIALLY_BRACKETED);
            for (;;) {
                if (!READ_INITIALIZER(element))
                    return 0;
                count++;
                if (is_huge)
                    NEXT_ARRAY_SEGMENT();
                if (TOKEN.kind == TOK_COMMA) {
                    if (count >= limit)
                        break;
                    if (NEXT_TOKEN() == TOK_RBRACE)
                        break;
                } else if (TOKEN.kind == TOK_RBRACE)
                    break;
                else if (TOKEN.kind == TOK_SEMICOLON)
                    break;
                else {
                    REPORT_AND_SKIP(MSG_COMMA_EXPECTED);
                    return 0;
                }
            }
        } else {
            if (TOKEN.kind == TOK_RBRACE)
                REPORT_ERROR(MSG_EXPRESSION_EXPECTED);
            else
                for (;;) {
                    if (!READ_INITIALIZER(element))
                        return 0;
                    count++;
                    if (is_huge)
                        NEXT_ARRAY_SEGMENT();
                    if (TOKEN.kind == TOK_COMMA) {
                        if (NEXT_TOKEN() == TOK_RBRACE)
                            break;
                        if (count >= limit) {
                            REPORT_ERROR(MSG_TOO_MANY_INITIALIZERS);
                            limit = NO_LIMIT;
                        }
                    } else if (TOKEN.kind == TOK_RBRACE)
                        break;
                    else {
                        REPORT_AND_SKIP(MSG_COMMA_EXPECTED);
                        return 0;
                    }
                }
            NEXT_TOKEN();
        }
        if (!elements)
            type = NEW_ARRAY_TYPE(count, element, 0);
        else if (elements > count) {
            if (is_huge)
                RESERVE_ARRAY_REMAINDER(type, count);
            else if (CPLUSPLUS && element->kind == TK_STRUCT && AS_STRUCT(element)->flags & STF_CONSTRUCTOR) {
                struct Destruction far *older;

                TEMPORARY_COUNT = 0;
                older = *TEMPORARIES;
                value = CONSTRUCT_REMAINDER(element, elements - count);
                INITIALIZE_BY(value, older);
            } else
                RESERVE_BYTES((elements - count) * (unsigned) TYPE_SIZE(element));
        }
        break;
    }
    case TK_STRUCT: {
        SYMBOL member;

        if (!braces) {
            if (!list_depth)
                goto one_value;
            if (!(AS_STRUCT(type)->flags & STF_UNION))
                REPORT_WARNING(MSG_PARTIALLY_BRACKETED);
        }
        member = AS_STRUCT(type)->members;
        if (CPLUSPLUS) {
            if (braces && !list_depth && AS_STRUCT(type)->flags & STF_NOT_PUBLIC) {
                REPORT_ERROR(MSG_INITIALIZER_WITH_BRACES, (char far *) SPELL_STRUCT(type));
                REPORT_AND_SKIP(0);
            end_list:
                if (TOKEN.kind == TOK_RBRACE)
                    NEXT_TOKEN();
                return 0;
            }
            if (AS_STRUCT(type)->flags & STF_CONSTRUCTOR)
                goto one_value;
            member = NEXT_DATA_MEMBER(member);
            if (!member) {
                REPORT_AND_SKIP(MSG_TOO_MANY_INITIALIZERS);
                if (braces && TOKEN.kind == TOK_RBRACE)
                    NEXT_TOKEN();
                return 0;
            }
        }
        if (!member) {
            REPORT_AND_SKIP(0);
            goto end_list;
        }
        field_bits = 0;
        field_open = 0;
        if (AS_STRUCT(type)->flags & STF_UNION) {
            TYPE member_type = member->type;

            if (BIT_WIDTH(member)) {
                if (!INITIALIZE_BIT_FIELD(member))
                    return 0;
            } else if (!READ_INITIALIZER(member_type))
                return 0;
            count = TYPE_SIZE(member_type);
            if (braces) {
                if (TOKEN.kind != TOK_RBRACE) {
                    REPORT_AND_SKIP(MSG_CLOSING_BRACE_EXPECTED);
                    return 0;
                }
                NEXT_TOKEN();
            } else if (TOKEN.kind != TOK_COMMA && TOKEN.kind != TOK_SEMICOLON && TOKEN.kind != TOK_RBRACE) {
                REPORT_AND_SKIP(MSG_COMMA_EXPECTED);
                return 0;
            }
        } else if (!braces) {
            if (!list_depth) {
                REPORT_AND_SKIP(MSG_BRACE_EXPECTED);
                return 0;
            }
            count = 0;
            for (;;) {
                struct BitPlace place;
                int rest;

                place = BIT_PLACE(member);
                if (field_open) {
                    while (field_offset < place.offset) {
                        EMIT_FIELD_BYTE(field_bits);
                        field_bits >>= 8;
                        field_offset++;
                        count++;
                    }
                    if (!field_bits)
                        field_open = 0;
                }
                limit = TYPE_ALIGNMENT(member->type);
                if (OPTION_ALIGN && limit > 1) {
                    rest = count & (limit - 1);
                    if (rest) {
                        ALIGN_SEGMENT(limit);
                        count += limit - rest;
                        INIT_OFFSET += limit - rest;
                    }
                }
                if (place.width) {
                    if (!INITIALIZE_BIT_FIELD(member))
                        return 0;
                } else if (!READ_INITIALIZER(member->type))
                    return 0;
                if (!field_open)
                    count += (unsigned) TYPE_SIZE(member->type);
                member = member->next;
                if (CPLUSPLUS)
                    member = NEXT_DATA_MEMBER(member);
                if (!member)
                    break;
                if (TOKEN.kind == TOK_COMMA) {
                    if (NEXT_TOKEN() == TOK_RBRACE)
                        break;
                } else if (TOKEN.kind == TOK_SEMICOLON)
                    break;
                else if (TOKEN.kind == TOK_RBRACE)
                    break;
                else {
                    REPORT_AND_SKIP(MSG_COMMA_EXPECTED);
                    return 0;
                }
            }
        } else {
            /* after this error count has no value (only read in the code) */
            if (TOKEN.kind == TOK_RBRACE)
                REPORT_ERROR(MSG_EXPRESSION_EXPECTED);
            else {
                /* the same loop as above, but the list ends at the brace */
                count = 0;
                for (;;) {
                    struct BitPlace place;
                        int rest;

                    place = BIT_PLACE(member);
                    if (field_open) {
                        while (field_offset < place.offset) {
                            EMIT_FIELD_BYTE(field_bits);
                            field_bits >>= 8;
                            field_offset++;
                            count++;
                        }
                        if (!field_bits)
                            field_open = 0;
                    }
                    limit = TYPE_ALIGNMENT(member->type);
                    if (OPTION_ALIGN && limit > 1) {
                        rest = count & (limit - 1);
                        if (rest) {
                            ALIGN_SEGMENT(limit);
                            count += limit - rest;
                            INIT_OFFSET += limit - rest;
                        }
                    }
                    if (place.width) {
                        if (!INITIALIZE_BIT_FIELD(member))
                            return 0;
                    } else if (!READ_INITIALIZER(member->type))
                        return 0;
                    if (!field_open)
                        count += (unsigned) TYPE_SIZE(member->type);
                    member = member->next;
                    if (CPLUSPLUS)
                        member = NEXT_DATA_MEMBER(member);
                    if (TOKEN.kind == TOK_COMMA) {
                        if (NEXT_TOKEN() == TOK_RBRACE)
                            break;
                        if (member)
                            continue;
                        REPORT_AND_SKIP(MSG_TOO_MANY_INITIALIZERS);
                        if (TOKEN.kind == TOK_RBRACE)
                            NEXT_TOKEN();
                        return 0;
                    } else if (TOKEN.kind == TOK_RBRACE)
                        break;
                    else {
                        REPORT_AND_SKIP(MSG_COMMA_EXPECTED);
                        return 0;
                    }
                }
            }
            NEXT_TOKEN();
        }
        if (field_open) {
            while (field_bits) {
                EMIT_FIELD_BYTE(field_bits);
                field_bits >>= 8;
                count++;
            }
            field_open = 0;
        }
        if (AS_STRUCT(type)->size > count)
            RESERVE_BYTES(AS_STRUCT(type)->size - count);
        break;
    }
    case TK_VOID:
    case TK_FUNCTION:
        REPORT_ERROR(MSG_ILLEGAL_INITIALIZATION);
        break;
    default:
    one_value:
        TEMPORARY_COUNT = 0;
        older = *TEMPORARIES;
        value = PARSE_EXPRESSION_FOR(EXPR_NO_COMMA, type);
        if (!value || value->op == EOP_ERROR)
            return 0;
        if (CPLUSPLUS)
            INITIALIZE_OBJECT(value, type, older);
        else {
            value = CONVERT_FOR_ASSIGNMENT(value, type, 0);
            value = SIMPLIFY_EXPRESSION(value);
            MARK_USES(value);
            if (INIT_NOT_PLACED)
                PLACE_INIT_OBJECT();
            EMIT_INITIALIZER_VALUE(value, INIT_FLAGS & 2);
        }
        INIT_OFFSET += OBJECT_SIZE(type);
        if (braces) {
            if (TOKEN.kind != TOK_RBRACE) {
                REPORT_AND_SKIP(MSG_CLOSING_BRACE_EXPECTED);
                return 0;
            }
            NEXT_TOKEN();
        }
    }
    list_depth--;
    return type;
}

void far pascal PLACE_INIT_OBJECT(void)
{
    INIT_NOT_PLACED = 0;
    SELECT_SEGMENT(INIT_OBJECT->segment);
    if (OPTION_ALIGN)
        ALIGN_SEGMENT(TYPE_ALIGNMENT(INIT_OBJECT->type));
    PLACE_SYMBOL(INIT_OBJECT);
}

/* adds the value of a bit field to field_bits. A value that is not known yet becomes an assignment, and the bits are 0 until then.
   Returns 0 after a mistake */
static int near pascal INITIALIZE_BIT_FIELD(SYMBOL member)
{
    int bits;
    EXPR value;
    struct BitPlace place;
    struct Destruction far *older;
    EXPR field;
    register int braces = 0;

    if (TOKEN.kind == TOK_LBRACE) {
        braces++;
        NEXT_TOKEN();
    }
    TEMPORARY_COUNT = 0;
    older = *TEMPORARIES;
    value = PARSE_EXPRESSION(EXPR_NO_COMMA);
    if (!value)
        return 0;
    value = SIMPLIFY_EXPRESSION(CONVERT_FOR_ASSIGNMENT(value, member->type, 0));
    if (!field_open)
        field_bits = 0;
    field_open = 1;
    if (value->op != EOP_CONST || CPLUSPLUS && *TEMPORARIES != older) {
        if (CPLUSPLUS) {
            field = MAKE_SYMBOL_NODE(INIT_OBJECT);
            field->right.offset = INIT_OFFSET;
            field = MAKE_BITFIELD_NODE(field, member->type, BIT_WIDTH(member), BIT_POSITION(member));
            value = MAKE_NODE(EOP_ASSIGN, field->type, field, value);
            INITIALIZE_BY(value, older);
        } else
            REPORT_ERROR(MSG_ILLEGAL_INITIALIZATION);
        value = MAKE_INT_CONSTANT(BASIC_TYPES[TK_SHORT], 0);
    }
    place = BIT_PLACE(member);
    bits = (1 << place.width) - 1 & (int) value->left.number;
    field_bits += bits << place.shift;
    field_offset = place.offset;
    if (braces) {
        if (TOKEN.kind != TOK_RBRACE) {
            REPORT_AND_SKIP(MSG_CLOSING_BRACE_EXPECTED);
            return 0;
        }
        NEXT_TOKEN();
    }
    return 1;
}

/* a variable with a value in a segment; the value, or the brace before it, is the present token */
void far pascal INITIALIZE_STATIC(SYMBOL symbol, int mode)
{
    TYPE type;
    int position;

    FUNCTION_STATE.initialized++;
    type = symbol->type;
    INIT_FLAGS = mode;
    INIT_OBJECT = symbol;
    INIT_OFFSET = 0;
    list_depth = -1;
    INIT_ONCE = symbol->storage == SC_BLOCK_STATIC;
    INIT_ONCE_LABEL = 0;
    INIT_NOT_PLACED = 0;
    if (CPLUSPLUS && KIND_FLAGS[type->kind] & KF_INTEGER && symbol->flags & TA_CONST && TOKEN.kind != TOK_LBRACE) {
        struct Destruction far *older;
        EXPR value;

        TEMPORARY_COUNT = 0;
        older = *TEMPORARIES;
        value = MAKE_NAMED_CONSTANT(symbol);
        if (!value)
            return;
        INIT_NOT_PLACED = 1;
        INITIALIZE_OBJECT(value, type, older);
        return;
    }
    INIT_IN_FUNCTION = symbol->storage == SC_DECL_REGISTER || symbol->storage == SC_AUTO;
    if (!INIT_IN_FUNCTION) {
        if (mode == IN_STRINGS) {
            position = STRING_POOL_LENGTH();
            symbol->segment = 0;
        } else {
            INIT_NOT_PLACED = 1;
            if (type->kind == TK_ARRAY || type->kind == TK_STRUCT)
                PLACE_INIT_OBJECT();
        }
    }
    type = READ_INITIALIZER(type);
    if (type)
        symbol->type = type;
    if (mode == IN_STRINGS)
        symbol->value = MERGE_DUPLICATE_STRING(position);
    symbol->flags |= SYMF_ASSIGNED | SYMF_WARNED;
    if (CPLUSPLUS && !INIT_IN_FUNCTION) {
        DEFINE_ONCE_FLAG();
        type = symbol->type;
        while (type->kind == TK_ARRAY)
            type = type->target;
        if (type->kind == TK_STRUCT && AS_STRUCT(type)->flags & STF_DESTRUCTOR)
            FILE_DESTRUCTORS = ADD_DESTRUCTION(symbol, type, 0, FILE_DESTRUCTORS);
    }
}

/* SYMBOL = VALUE, for an automatic variable */
static EXPR near pascal MAKE_INITIALIZATION(SYMBOL symbol, EXPR value)
{
    TYPE type;
    EXPR name;
    int is_complete;

    if (value->kind == TK_UNDEFINED)
        return value;
    type = symbol->type;
    if (CPLUSPLUS) {
        value = CONVERT_FOR_INITIALIZATION(FOR_VARIABLE, value, symbol, type, symbol->flags, &is_complete);
        if (is_complete)
            value = DROP_UNUSED_VALUE(value);
        else {
            name = MAKE_NAME_NODE(EOP_PARAM, symbol);
            value = MAKE_NODE(EOP_ASSIGN, type, name, value);
        }
    } else {
        if (type->kind == TK_STRUCT || value->kind == TK_STRUCT) {
            if (!TYPES_COMPATIBLE(type, value->type, 2))
                return REPORT_EXPR_ERROR(MSG_STRUCT_MISUSED);
        } else {
            if (type->kind == TK_ENUM)
                type = AS_ENUM(type)->base;
            value = CONVERT_FOR_ASSIGNMENT(value, type, 0);
        }
        name = MAKE_NAME_NODE(EOP_PARAM, symbol);
        value = MAKE_NODE(EOP_ASSIGN, type, name, value);
    }
    return value;
}

/* an automatic variable with a value. A list makes a static object without a name, which is copied into the variable */
void far pascal INITIALIZE_AUTO(SYMBOL symbol)
{
    EXPR value;
    TYPE type;
    int file, line;
    register int kind;

    FUNCTION_STATE.initialized++;
    type = symbol->type;
    kind = type->kind;
    file = TOKEN.file;
    line = TOKEN.line;
    if ((TOKEN.kind == TOK_LBRACE || TOKEN.kind == TOK_STRING) && (kind == TK_ARRAY || kind == TK_STRUCT)) {
        SYMBOL copy;
        EXPR operand;

        if (CPLUSPLUS) {
            TYPE object = type;

            while (object->kind == TK_ARRAY)
                object = object->target;
            if (object->kind == TK_STRUCT && AS_STRUCT(object)->flags & STF_CONSTRUCTOR) {
                INITIALIZE_STATIC(symbol, IN_SEGMENT);
                if (object->kind == TK_STRUCT && AS_STRUCT(object)->flags & STF_DESTRUCTOR)
                    FUNCTION_STATE.destructions = ADD_DESTRUCTION(symbol, object, 0, FUNCTION_STATE.destructions);
                return;
            }
        }
        if (NESTED_BODIES) {
            if (!NESTED_BODY_FAILED) {
                REPORT_WARNING(MSG_NOT_INLINE, GET_TEXT(TEXT_INITIALIZED_AUTO));
                NESTED_BODY_FAILED = 1;
            }
            REPORT_AND_SKIP(0);
            return;
        }
        copy = DECLARE_SYMBOL(BLANK_NAME, FUNCTION_SCOPE, 0, SC_BLOCK_STATIC, type, DATA_SEGMENT, SYMF_NAMELESS);
        INITIALIZE_STATIC(copy, IN_SEGMENT);
        type = symbol->type = copy->type;
        value = MAKE_NAME_NODE(EOP_SYMBOL, copy);
        operand = MAKE_NAME_NODE(EOP_PARAM, symbol);
        value = MAKE_NODE(EOP_ASSIGN, type, operand, value);
        if (type->kind == TK_ARRAY) {
            operand = MAKE_INT_CONSTANT(BASIC_TYPES[TK_INT], TYPE_SIZE(type));
            value = MAKE_NODE(EOP_BLOCK_COPY, type, value, operand);
        }
    } else {
        if (TOKEN.kind == TOK_LBRACE) {
            NEXT_TOKEN();
            value = PARSE_EXPRESSION_FOR(EXPR_NO_COMMA, type);
            if (TOKEN.kind == TOK_RBRACE)
                NEXT_TOKEN();
            else
                REPORT_AND_SKIP(MSG_CLOSING_BRACE_EXPECTED);
        } else if (CPLUSPLUS && KIND_FLAGS[kind] & KF_INTEGER && symbol->flags & TA_CONST) {
            value = MAKE_NAMED_CONSTANT(symbol);
            if (!value)
                return;
        } else
            value = PARSE_EXPRESSION_FOR(EXPR_NO_COMMA, type);
        value = MAKE_INITIALIZATION(symbol, value);
        if (type->kind == TK_STRUCT && AS_STRUCT(type)->flags & STF_DESTRUCTOR)
            FUNCTION_STATE.destructions = ADD_DESTRUCTION(symbol, type, 0, FUNCTION_STATE.destructions);
    }
    if (NESTED_BODIES) {
        NESTED_BODY.value = value;
        return;
    }
    value = SIMPLIFY_EXPRESSION(value);
    MARK_USES(value);
    value = SIMPLIFY_HOOK(value);
    APPEND_BLOCK(NEW_EXPRESSION_BLOCK(value, file, line, TOKEN.file, TOKEN.line));
}

/* when the segment is full, a huge array goes on in the next one */
static void near pascal NEXT_ARRAY_SEGMENT(void)
{
    if (CURRENT_SEGMENT_SIZE() == 0x10000)
        SELECT_SEGMENT(SELECT_SEGMENT(0) + 1);
}

/* room for the elements of a huge array after the first DONE */
void far pascal RESERVE_ARRAY_REMAINDER(TYPE type, unsigned done)
{
    unsigned long room;
    unsigned long left;
    int padding;

    left = ARRAY_SIZE(type->target, &padding);
    left -= (unsigned) padding;
    left *= type->more.count - done;
    room = 0x10000 - CURRENT_SEGMENT_SIZE();
    for (;;) {
        if (room > left)
            room = left;
        if (room == 0x10000) {
            RESERVE_BYTES(0x8000);
            RESERVE_BYTES(0x8000);
        } else
            RESERVE_BYTES(room);
        left -= room;
        if (!left)
            break;
        room = 0x10000;
        NEXT_ARRAY_SEGMENT();
    }
}

/* a variable without a value */
void far pascal RESERVE_VARIABLE(SYMBOL variable)
{
    TYPE type;
    register int is_huge;
    register unsigned segment;
    unsigned size;

    type = variable->type;
    is_huge = type->kind == TK_ARRAY && type->attributes & TA_HUGE_ARRAY ? 1 : 0;
    segment = variable->segment;
    if (segment == NO_SEGMENT) {
        if (variable->flags & SYMF_FAR)
            segment = is_huge ? DEFINE_ARRAY_SEGMENTS(type) : DEFINE_FAR_SEGMENT(TYPE_SIZE(type));
        else
            segment = DATA_SEGMENT;
        variable->segment = segment;
    }
    SELECT_SEGMENT(segment);
    if (OPTION_ALIGN)
        ALIGN_SEGMENT(TYPE_ALIGNMENT(type));
    PLACE_SYMBOL(variable);
    if (is_huge) {
        RESERVE_ARRAY_REMAINDER(type, 0);
        return;
    }
    size = TYPE_SIZE(type);
    if (!size) {
        REPORT_SYMBOL_ERROR(MSG_SIZE_OF_UNKNOWN, variable);
        return;
    }
    RESERVE_BYTES(size);
}

/* in C++: the first member from this one on that has a place of its own in the object */
static SYMBOL near pascal NEXT_DATA_MEMBER(SYMBOL member)
{
    while (member) {
        if (member->storage == SC_MEMBER && member->type->kind != TK_FUNCTION &&
            !(AS_MEMBER(member)->flags & (FNF_STATIC | FNF_HIDDEN)))
            return member;
        member = member->next;
    }
    return member;
}

/* the call of the constructor for the last COUNT elements of an array */
static EXPR near pascal CONSTRUCT_REMAINDER(TYPE type, unsigned count)
{
    EXPR value;

    value = MAKE_SYMBOL_NODE(INIT_OBJECT);
    value->right.offset = INIT_OFFSET;
    value = MAKE_ADDRESS_NODE(type, value, 0);
    INIT_OFFSET += OBJECT_SIZE(type) * count;
    value = CONSTRUCT_ARRAY(value, MAKE_INT_CONSTANT(BASIC_TYPES[TK_UINT], count), 0);
    return SIMPLIFY_EXPRESSION(value);
}

/* calls the constructor of a variable, or of each element of an array. The arguments in parentheses, if there are any, are still to
   be read. STORAGE is that of the declaration */
void far pascal CONSTRUCT_VARIABLE(SYMBOL symbol, byte storage)
{
    TYPE type;
    EXPR value;
    EXPR arguments;
    struct Destruction far *older;
    register int file, line;

    file = TOKEN.file;
    line = TOKEN.line;
    FUNCTION_STATE.initialized++;
    INIT_ONCE_LABEL = 0;
    INIT_ONCE_FLAG = 0;
    INIT_OBJECT = symbol;
    type = symbol->type;
    TEMPORARY_COUNT = 0;
    older = *TEMPORARIES;
    arguments = 0;
    TEMPORARY_COUNT = 0;
    if (TOKEN.kind == TOK_LPAREN) {
        if (NEXT_TOKEN() != TOK_RPAREN)
            arguments = PARSE_EXPRESSION(EXPR_ARGUMENTS);
        if (TOKEN.kind == TOK_RPAREN)
            NEXT_TOKEN();
        else
            REPORT_AND_SKIP(MSG_PARENTHESIS_EXPECTED);
    } else if (type->kind == TK_ARRAY) {
        unsigned long count;
        TYPE count_type;

        count_type = type->attributes & TA_HUGE_ARRAY ? BASIC_TYPES[TK_ULONG] : BASIC_TYPES[TK_UINT];
        count = 1;
        do {
            count *= type->more.count;
            type = type->target;
        } while (type->kind == TK_ARRAY);
        value = symbol->storage == SC_MEMBER ? MAKE_NAME_NODE(EOP_SYMBOL, symbol) : MAKE_SYMBOL_NODE(symbol);
        value = DECAY_TO_POINTER(value);
        value = CONSTRUCT_ARRAY(value, MAKE_INT_CONSTANT(count_type, count), 0);
        value = SIMPLIFY_EXPRESSION(value);
        if (symbol->storage == SC_AUTO || symbol->storage == SC_DECL_REGISTER) {
            MARK_USES(value);
            value = DROP_UNUSED_VALUE(value);
            value = SIMPLIFY_HOOK(value);
            APPEND_BLOCK(NEW_EXPRESSION_BLOCK(value, file, line, TOKEN.file, TOKEN.line));
            if (type->kind == TK_STRUCT && AS_STRUCT(type)->flags & STF_DESTRUCTOR)
                FUNCTION_STATE.destructions = ADD_DESTRUCTION(symbol, type, 0, FUNCTION_STATE.destructions);
        } else {
            if (storage == SC_BLOCK_STATIC) {
                DO_ONCE(value);
                DEFINE_ONCE_FLAG();
            } else
                ADD_FILE_INITIALIZER(value, older);
            if (type->kind == TK_STRUCT && AS_STRUCT(type)->flags & STF_DESTRUCTOR)
                FILE_DESTRUCTORS = ADD_DESTRUCTION(symbol, type, INIT_ONCE_FLAG, FILE_DESTRUCTORS);
        }
        return;
    }
    value = symbol->storage == SC_MEMBER ? MAKE_NAME_NODE(EOP_SYMBOL, symbol) : MAKE_SYMBOL_NODE(symbol);
    value->flags &= ~TA_CONST;
    value = MAKE_ADDRESS_NODE(type, value, 0);
    value = SIMPLIFY_EXPRESSION(MAKE_CONSTRUCTOR_CALL(value, type, arguments, 0));
    if (storage == SC_BLOCK_STATIC) {
        INIT_OBJECT = symbol;
        DO_ONCE(value);
        DEFINE_ONCE_FLAG();
        if (type->kind == TK_STRUCT && AS_STRUCT(type)->flags & STF_DESTRUCTOR)
            FILE_DESTRUCTORS = ADD_DESTRUCTION(symbol, type, INIT_ONCE_FLAG, FILE_DESTRUCTORS);
    } else if (storage == SC_AUTO || storage == SC_DECL_REGISTER) {
        if (NESTED_BODIES)
            NESTED_BODY.value = value;
        else {
            int block;

            MARK_USES(value);
            value = DROP_UNUSED_VALUE(value);
            value = SIMPLIFY_HOOK(value);
            block = NEW_EXPRESSION_BLOCK(value, file, line, TOKEN.file, TOKEN.line);
            APPEND_BLOCK(block);
        }
        if (type->kind == TK_STRUCT && AS_STRUCT(type)->flags & STF_DESTRUCTOR)
            FUNCTION_STATE.destructions = ADD_DESTRUCTION(symbol, type, 0, FUNCTION_STATE.destructions);
    } else {
        ADD_FILE_INITIALIZER(value, older);
        if (type->kind == TK_STRUCT && AS_STRUCT(type)->flags & STF_DESTRUCTOR)
            FILE_DESTRUCTORS = ADD_DESTRUCTION(symbol, type, 0, FILE_DESTRUCTORS);
    }
}

/* a static object whose constructor would only set the pointer to the virtual functions: that is done here, as data */
void far pascal EMIT_OBJECT_AS_DATA(SYMBOL symbol)
{
    TYPE type;
    register unsigned size;

    type = symbol->type;
    symbol->segment = DATA_SEGMENT;
    symbol->flags |= SYMF_ASSIGNED;
    SELECT_SEGMENT(DATA_SEGMENT);
    if (OPTION_ALIGN)
        ALIGN_SEGMENT(TYPE_ALIGNMENT(type));
    PLACE_SYMBOL(symbol);
    size = AS_STRUCT(type)->size;
    if (AS_STRUCT(type)->flags & STF_VIRTUAL) {
        SYMBOL pointer;
        TYPE pointer_type;
        SYMBOL table;
        EXPR value;
        register int offset;

        pointer = FIND_VTABLE_POINTER(type);
        pointer_type = pointer->type;
        offset = pointer->value;
        if (offset) {
            RESERVE_BYTES(offset);
            size -= offset;
        }
        table = AS_CLASS(type)->vtable;
        if (!table) {
            DECLARE_VTABLE(type);
            table = AS_CLASS(type)->vtable;
        }
        table->flags |= SYMF_USED;
        value = DECAY_TO_POINTER(MAKE_SYMBOL_NODE(table));
        value->left.expr->right.offset = VTABLE_SIZE(type);
        value = CONVERT_EXPR_TO_TYPE(value, pointer_type);
        EMIT_INITIALIZER_VALUE(value, 0);
        size -= (unsigned) TYPE_SIZE(pointer_type);
    }
    if (size)
        RESERVE_BYTES(size);
}

static void near pascal EMIT_FIELD_BYTE(int value)
{
    SELECT_SEGMENT(INIT_OBJECT->segment);
    EMIT_BYTE(value);
    INIT_OFFSET++;
}
