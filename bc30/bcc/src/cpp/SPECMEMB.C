/* in BCC: 44 at 0000 */
/* in the IDE: 173 at 0000 */
/* opts: -b- */
/* SPECMEMB.C: what constructors, destructors and assignments do for the bases and members of an object: the calls of the
   constructors, with the values that the program gives after :, the calls of the destructors, the pointers to the tables of virtual
   functions, and the whole bodies of the copy constructors and assignments that the compiler makes itself.

   The same calls are needed in two forms. In the function itself each one becomes a block of code. Where a constructor is expanded
   inline, all of them together become one expression. ADD_CONSTRUCTION and ADD_DESTRUCTION_CALL do the one or the other. */
#define SPECMEMB_C
#include "CODE.H"
#include "TOKEN.H"
#include "DIAG.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "EXPRPARS.H"
#include "CLASSES.H"
#include "CPPFILE.H"

#define MSG_NOT_INITIALIZED_HERE 0x3D
#define MSG_SEVERAL_BASES 0x58
#define MSG_REFERENCE_NOT_INITIALIZED 0xA6
#define MSG_NO_BASE 0xC6
#define MSG_BASE_WITHOUT_DEFAULT 0xC7
#define MSG_EXPRESSION_EXPECTED 0xCF
#define MSG_LEFT_PARENTHESIS_EXPECTED 0xD6
#define MSG_MEMBER_WITHOUT_DEFAULT 0xDA
#define MSG_NOT_A_BASE_OF 0xE8
#define MSG_CANNOT_COPY_VECTOR 0xF5
#define MSG_BASE_INITIALIZED_TWICE 0x12E
#define MSG_BASE_WITHOUT_NAME 0x145
#define MSG_CONST_NOT_INITIALIZED 0x157

#define VBF_DONE        0x80            /* VirtualBase.flags: the pointers to it are set */
#define HAS_CONSTRUCTOR(type)   ((type)->kind == TK_STRUCT && AS_CLASS(type)->flags & STF_CONSTRUCTOR)
#define HAS_ASSIGNMENT(type)    ((type)->kind == TK_STRUCT && AS_CLASS(type)->flags & STF_ASSIGNMENT)
#define IS_REFERENCE_TYPE(type) (KIND_FLAGS[(type)->kind] & KF_POINTER && (type)->attributes & TA_REFERENCE)
/* FIRST, VALUE: what is there already comes first */
#define JOIN(first, value)      ((first) ? MAKE_NODE(EOP_COMMA, BASIC_TYPES[TK_VOID], first, value) : (value))
#define APPEND_BLOCK(block)     APPEND_BLOCK_CHAIN(FUNCTION_STATE.blocks, block, FUNCTION_STATE.weight)

/* a base or a member with the value that it gets */
struct Construction {
    struct Construction far *next;
    SYMBOL symbol;                      /* 4h: the member; of a base the name of the class */
    EXPR value;                         /* 8h: the call of the constructor, or an assignment */
    int is_virtual;                     /* Ch: a virtual base */
    int line, file;                     /* Eh: where it stands in the program */
    int end_line, end_file;             /* 12h */
};

/* what CONSTRUCT_BASES_AND_MEMBERS and its helpers share, saved when one constructor is expanded in another one */
struct ConstructorState {
    struct Construction far *bases, far *last_base;
    struct Construction far *members;   /* 8h: only those that the program names */
    struct VirtualBase far *virtual_bases;      /* Ch: of TYPE */
    TYPE type;                          /* 10h */
    int as_expression;                  /* 14h */
    EXPR value;                         /* 16h: all calls up to now */
};
struct DestructorState {
    int as_expression;
    EXPR value;                         /* 2h */
    TYPE type;                          /* 6h */
    struct VirtualBase far *virtual_bases;      /* Ah */
};

extern TYPE FAR_TO_NEAR_POINTER, NEAR_TO_NEAR_POINTER;
extern TYPE VOID_FAR_POINTER;
int far pascal PEEK_TOKEN(void);
SYMBOL far pascal FIND_VTABLE_POINTER(TYPE type);       /* 43:0000 */

unsigned CONSTRUCTOR_DEPTH;                    /* how many constructors are being made, one in the other */
unsigned DESTRUCTOR_DEPTH;                         /* the same for destructors */
static SYMBOL VTABLE;                   /* the table whose addresses are stored */
static int VTABLE_PLACE;                /* the offset in it for the next part of the object */
static EXPR VTABLE_ASSIGNMENTS;
static struct ConstructorState CONSTRUCTOR;
static struct DestructorState DESTRUCTOR;
static struct VirtualBase far *BASES_WITH_POINTERS;     /* for SET_BASE_POINTERS */

/* a symbol for the table of virtual functions of a class. -V says whether every file has a copy, one file has it, or the linker
   keeps one of several */
void far pascal DECLARE_VTABLE(TYPE type)
{
    register unsigned flags = SYMF_NAMELESS | 0x200;
    register int mode;
    enum { VTABLE_GLOBAL = SC_GLOBAL, VTABLE_EXTERN, VTABLE_STATIC } storage = VTABLE_STATIC;
    int segment;
    struct WaitingTable far *entry;
    SYMBOL symbol;

    mode = VTABLE_MODE;
    if (mode == 3) {
        segment = -1;
        flags |= SYMF_COMMON;
        if (AS_CLASS(type)->flags & STF_FAR_OBJECT)
            flags |= SYMF_FAR;
    } else {
        segment = DATA_SEGMENT;
        if (mode == 2)
            storage = VTABLE_GLOBAL;
        else if (mode == 1)
            storage = VTABLE_EXTERN;
        if (AS_CLASS(type)->flags & STF_FAR_OBJECT) {
            segment = mode == 1 ? -1 : CODE_SEGMENT;
            flags |= SYMF_FAR;
        }
    }
    symbol = AS_CLASS(type)->vtable = DECLARE_SYMBOL(BLANK_NAME, GLOBAL_SCOPE, 0, storage, NEW_ARRAY_TYPE(1, CHAR_TYPE, 0), segment, flags);
    MEMBER_OWNER(symbol) = type;
    if (mode != 1) {
        entry = KEEP_ALLOC(sizeof(struct WaitingTable), KEEP_SYMBOL_LIST);
        entry->symbol = symbol;
        entry->next = WAITING_TABLES;
        WAITING_TABLES = entry;
    }
}

/* adds to VTABLE_ASSIGNMENTS what stores the address of the table in an object, and in its bases. The object is *SYMBOL, or *POINTER
   when SYMBOL is 0; TYPE is the class itself or a base, and OFFSET its place. SHARED: its pointer is that of the derived class */
static void near pascal ADD_VTABLE_POINTERS(SYMBOL symbol, EXPR pointer, TYPE type, int shared, unsigned offset)
{
    EXPR address;
    struct Base far *base;
    SYMBOL member;
    TYPE pointer_type;
    EXPR place;
    int size = AS_CLASS(type)->vtable_size;

    if ((size || AS_CLASS(type)->flags & STF_DISPATCHED) && !shared) {
        member = FIND_VTABLE_POINTER(type);
        place = symbol ? MAKE_SYMBOL_NODE(symbol) : DUPLICATE_EXPR(pointer);
        pointer_type = place->type;
        if (offset) {
            place = MAKE_NODE(EOP_ADD, pointer_type, place, MAKE_INT_CONSTANT(BASIC_TYPES[TK_UINT], offset));
            place = SIMPLIFY_EXPRESSION(place);
        }
        pointer_type = NEW_POINTER_TYPE(type, pointer_type->kind, pointer_type->attributes, pointer_type->more.base, pointer_type->mode);
        place->type = pointer_type;
        place = ACCESS_MEMBER(place, type, member);
        address = DECAY_TO_POINTER(MAKE_SYMBOL_NODE(VTABLE));
        address->left.expr->right.offset = VTABLE_PLACE;
        VTABLE_PLACE += size;
        pointer_type = AS_CLASS(type)->flags & STF_FAR_OBJECT ? FAR_TO_NEAR_POINTER : NEAR_TO_NEAR_POINTER;
        address = CONVERT_EXPR_TO_TYPE(address, pointer_type);
        place = MAKE_NODE(EOP_ASSIGN, pointer_type, place, address);
        VTABLE_ASSIGNMENTS = JOIN(VTABLE_ASSIGNMENTS, place);
    }
    for (base = AS_CLASS(type)->bases; base; base = base->next) {
        if (base->flags & BASE_VIRTUAL)
            continue;
        ADD_VTABLE_POINTERS(symbol, pointer, base->type, base->flags & BASE_TABLE, offset + base->offset);
    }
}

/* 0 while the body of an inline function is read for the first time, only to see whether it can be expanded */
EXPR far pascal SET_VTABLE_POINTERS(SYMBOL this_symbol, TYPE type)
{
    struct VirtualBase far *base;

    if (READING_INLINE_BODY)
        return 0;
    if (!AS_CLASS(type)->vtable)
        DECLARE_VTABLE(type);
    VTABLE = AS_CLASS(type)->vtable;
    VTABLE_ASSIGNMENTS = 0;
    VTABLE_PLACE = VTABLE_SIZE(type);
    ADD_VTABLE_POINTERS(this_symbol, 0, type, 0, 0);
    if (AS_CLASS(type)->flags & STF_VIRTUAL_BASES) {
        base = AS_CLASS(type)->virtual_bases;
        do {
            TYPE base_type = base->type;
            EXPR place = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);

            place = CONVERT_TO_BASE(place, base_type, base_type, 0, 0);
            ADD_VTABLE_POINTERS(0, place, base_type, 0, 0);
            base = base->next;
        } while (base);
    }
    return VTABLE_ASSIGNMENTS;
}

/* a base that gets no value yet, at the end of the list */
static void near pascal ADD_BASE(SYMBOL class_name, int is_virtual)
{
    struct Construction far *entry = HEAP_ALLOC(sizeof(struct Construction));

    entry->symbol = class_name;
    entry->next = 0;
    entry->value = 0;
    entry->is_virtual = is_virtual;
    entry->line = entry->file = entry->end_line = entry->end_file = 0;
    if (CONSTRUCTOR.bases)
        CONSTRUCTOR.last_base->next = entry;
    else
        CONSTRUCTOR.bases = entry;
    CONSTRUCTOR.last_base = entry;
}

/* this, moved by OFFSET bytes */
static EXPR near pascal THIS_PLUS(unsigned offset)
{
    EXPR value = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);

    if (offset)
        value = MAKE_NODE(EOP_ADD, value->type, value, MAKE_INT_CONSTANT(BASIC_TYPES[TK_INT], offset));
    return value;
}

/* after a mistake: to the next base or member, or to the { */
static void near pascal SKIP_CONSTRUCTION(void)
{
    register int depth = 0;

    for (;;) {
        if (NEXT_TOKEN() == TOK_LPAREN)
            depth++;
        else if (TOKEN.kind == TOK_RPAREN)
            depth--;
        else if (TOKEN.kind == TOK_COMMA) {
            if (depth <= 0)
                return;
        } else if (!(TOKEN_USES[TOKEN.kind] & TU_EXPRESSION))
            return;
    }
}

/* the call of a constructor for a base. OBJECT: a pointer to it, or 0 for this; BY_DEFAULT: without arguments, and the program did
   not ask for it */
static EXPR near pascal CONSTRUCT_BASE(TYPE type, int is_virtual, int by_default, EXPR object, EXPR arguments)
{
    EXPR place;

    if (is_virtual) {
        TYPE pointer_type;

        object = THIS_PLUS(VIRTUAL_BASE_OFFSET(CONSTRUCTOR.virtual_bases, type));
        pointer_type = object->type;
        object->type = NEW_POINTER_TYPE(type, pointer_type->kind, pointer_type->attributes, pointer_type->more.base, pointer_type->mode);
    } else if (!object)
        object = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);
    if (by_default) {
        SYMBOL constructor = FIND_DEFAULT_CONSTRUCTOR(type);
        TYPE qualifier;

        if (LOOKUP_FAILED)
            return 0;
        if (!constructor) {
            REPORT_ERROR(MSG_BASE_WITHOUT_DEFAULT, (char far *) SPELL_STRUCT(type));
            return MAKE_ERROR_NODE();
        }
        qualifier = object->type->target;
        if (is_virtual) {
            if (!CHECK_ACCESS(constructor, CONSTRUCTOR.type))
                return MAKE_ERROR_NODE();
            qualifier = UNCHECKED_CLASS;
        }
        object = ACCESS_MEMBER(object, qualifier, constructor);
    } else {
        object = MAKE_NODE(EOP_KEEP, object->type, object, 0);
        object = BUILD_MEMBER_ACCESS(object, CONSTRUCTOR_NAME, type, 1);
    }
    if (object->op == EOP_ERROR)
        return object;
    AS_BOUND_MEMBER(object)->used_in = CONSTRUCTOR.type;
    place = AS_BOUND_MEMBER(object)->object;
    if (place->op != EOP_KEEP)
        AS_BOUND_MEMBER(object)->object = MAKE_NODE(EOP_KEEP, place->type, place, 0);
    object = BUILD_CPP_CALL(object, arguments);
    if (AS_CLASS(type)->flags & STF_VIRTUAL_BASES && object->op != EOP_ERROR)
        object->right.expr = INSERT_ARGUMENT(object->right.expr, MAKE_INT_CONSTANT(BASIC_TYPES[TK_SHORT], 1));
    return object;
}

/* the value of a base, in parentheses */
static void near pascal PARSE_BASE_VALUE(struct Construction far *entry)
{
    SYMBOL symbol = entry->symbol;
    TYPE type = symbol->type;
    EXPR value;
    EXPR arguments;

    if (entry->value)
        REPORT_SYMBOL_ERROR(MSG_BASE_INITIALIZED_TWICE, symbol);
    if (TOKEN.kind != TOK_LPAREN && NEXT_TOKEN() != TOK_LPAREN) {
        REPORT_ERROR(MSG_LEFT_PARENTHESIS_EXPECTED);
        SKIP_CONSTRUCTION();
        return;
    }
    entry->line = TOKEN.line;
    entry->file = TOKEN.file;
    if (NEXT_TOKEN() == TOK_RPAREN)
        arguments = 0;
    else {
        arguments = PARSE_EXPRESSION(HAS_CONSTRUCTOR(type) ? EXPR_ARGUMENTS : EXPR_ANY);
        if (!arguments || arguments->op == EOP_ERROR) {
            SKIP_CONSTRUCTION();
            return;
        }
        if (TOKEN.kind != TOK_RPAREN) {
            REPORT_ERROR(MSG_PARENTHESIS_EXPECTED);
            SKIP_CONSTRUCTION();
            return;
        }
    }
    if (HAS_CONSTRUCTOR(type))
        value = CONSTRUCT_BASE(type, entry->is_virtual, 0, 0, arguments);
    else {
        value = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);
        value = CONVERT_TO_BASE(value, type, type, 0, 0);
        if (value->op == EOP_KEEP)
            value = value->left.expr;
        value = MAKE_CHECKED_NODE(EOP_DEREF, value, 0);
        value = MAKE_CHECKED_NODE(EOP_ASSIGN, value, arguments);
    }
    entry->value = value;
    entry->end_line = TOKEN.line;
    entry->end_file = TOKEN.file;
    NEXT_TOKEN();
}

/* the value of a member */
static void near pascal PARSE_MEMBER_VALUE(SYMBOL member)
{
    struct Construction far *entry;
    EXPR value;
    TYPE type;
    EXPR place;

    for (entry = CONSTRUCTOR.members; entry; entry = entry->next)
        if (entry->symbol == member) {
            REPORT_SYMBOL_ERROR(MSG_MEMBER_INITIALIZED_TWICE, member);
            goto known;
        }
    entry = HEAP_ALLOC(sizeof(struct Construction));
    entry->line = TOKEN.line;
    entry->file = TOKEN.file;
    entry->symbol = member;
    entry->value = 0;
    entry->next = CONSTRUCTOR.members;
    CONSTRUCTOR.members = entry;
known:
    if (NEXT_TOKEN() != TOK_LPAREN) {
        REPORT_ERROR(MSG_LEFT_PARENTHESIS_EXPECTED);
        SKIP_CONSTRUCTION();
        return;
    }
    NEXT_TOKEN();
    place = ACCESS_MEMBER(MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol), LOOKUP_CLASS, member);
    type = member->type;
    if (HAS_CONSTRUCTOR(type)) {
        EXPR arguments;

        if (TOKEN.kind == TOK_RPAREN)
            arguments = 0;
        else
            arguments = PARSE_EXPRESSION(EXPR_ARGUMENTS);
        place = place->left.expr;
        if (place->op != EOP_KEEP)
            place = MAKE_NODE(EOP_KEEP, place->type, place, 0);
        value = MAKE_CONSTRUCTOR_CALL(place, type, arguments, 0);
    } else {
        int is_complete;

        if (TOKEN.kind == TOK_RPAREN) {
            REPORT_ERROR(MSG_EXPRESSION_EXPECTED);
            SKIP_CONSTRUCTION();
            return;
        }
        value = PARSE_EXPRESSION(EXPR_ANY);
        if (!value || value->op == EOP_ERROR) {
            SKIP_CONSTRUCTION();
            return;
        }
        if (TOKEN.kind != TOK_RPAREN) {
            REPORT_ERROR(MSG_PARENTHESIS_EXPECTED);
            SKIP_CONSTRUCTION();
            return;
        }
        if (IS_REFERENCE_TYPE(type))
            place = place->left.expr;
        value = CONVERT_FOR_INITIALIZATION(FOR_MEMBER, value, member, type, member->flags, &is_complete);
        value = MAKE_NODE(EOP_ASSIGN, type, place, value);
    }
    entry->value = value;
    entry->end_line = TOKEN.line;
    entry->end_file = TOKEN.file;
    NEXT_TOKEN();
}

/* ENTRY says where the value stands in the program, when it does */
static void near pascal ADD_CONSTRUCTION(EXPR value, struct Construction far *entry)
{
    if (!value)
        return;
    if (CONSTRUCTOR.as_expression) {
        if (CONSTRUCTOR.value) {
            CONSTRUCTOR.value = MAKE_NODE(EOP_COMMA, BASIC_TYPES[TK_VOID], CONSTRUCTOR.value, value);
            return;
        }
        else
            CONSTRUCTOR.value = value;
        return;
    } else {
        int line, file, end_line, end_file;

        line = file = end_line = end_file = 0;
        if (entry) {
            file = entry->file;
            line = entry->line;
            end_file = entry->end_file;
            end_line = entry->end_line;
        }
        value = SIMPLIFY_EXPRESSION(value);
        MARK_USES(value);
        value = DROP_UNUSED_VALUE(value);
        value = SIMPLIFY_HOOK(value);
        APPEND_BLOCK(NEW_EXPRESSION_BLOCK(value, file, line, end_file, end_line));
    }
}

/* sets the pointers to virtual bases in an object of TYPE, which stands at OFFSET in the whole object */
#define WHOLE_OBJECT    0
#define DIRECT_BASE     1
#define VIRTUAL_BASE    2               /* it is done only once, however often the class is a base */
static void near pascal SET_BASE_POINTERS(TYPE type, int offset, byte what)
{
    struct VirtualBase far *entry;
    TYPE base;
    EXPR place;
    EXPR address;
    register int base_place;
    register int is_virtual;

    switch (what) {
    case WHOLE_OBJECT:
        for (entry = BASES_WITH_POINTERS = AS_CLASS(type)->virtual_bases; entry; entry = entry->next)
            entry->flags &= ~VBF_DONE;
        break;
    case DIRECT_BASE:
        break;
    case VIRTUAL_BASE:
        for (entry = BASES_WITH_POINTERS; entry; entry = entry->next) {
            if (entry->type != type)
                continue;
            if (entry->flags & VBF_DONE)
                return;
            entry->flags |= VBF_DONE;
            break;
        }
    }
    for (entry = (struct VirtualBase far *) AS_CLASS(type)->bases; entry; entry = entry->next) {
        base = entry->type;
        is_virtual = entry->flags & BASE_VIRTUAL;
        if (is_virtual) {
            base_place = VIRTUAL_BASE_OFFSET(CONSTRUCTOR.virtual_bases, base);
            address = THIS_PLUS(base_place);
            place = THIS_PLUS(offset + entry->offset);
            place = MAKE_NODE(EOP_DEREF, VIRTUAL_BASE_PLACE_TYPE(base), place, 0);
            place = MAKE_NODE(EOP_ASSIGN, VIRTUAL_BASE_PLACE_TYPE(base), place, address);
            ADD_CONSTRUCTION(place, 0);
        }
        if (AS_CLASS(base)->flags & STF_VIRTUAL_BASES) {
            if (!is_virtual)
                base_place = offset + entry->offset;
            SET_BASE_POINTERS(base, base_place, is_virtual ? VIRTUAL_BASE : DIRECT_BASE);
        }
    }
}

/* in front of some virtual bases stand two bytes with the difference between where the base is in the whole object and where BASE, a
   base of TYPE, has it. This adds the difference while the constructor or destructor of BASE works (SIGN 1), and takes it away
   again after it */
static EXPR near pascal CHANGE_HIDDEN_MEMBERS(TYPE type, TYPE base, struct VirtualBase far *virtual_bases, int sign)
{
    EXPR result;
    int base_place;
    int virtual_offset;
    struct VirtualBase far *entry;
    register unsigned change;
    register int direction = sign;

    result = 0;
    entry = AS_CLASS(base)->virtual_bases;
    base_place = BASE_OFFSET(type, base, &virtual_offset);
    do {
        if (entry->flags & VBF_HIDDEN) {
            TYPE its_type = entry->type;
            struct VirtualBase far *same = virtual_bases;

            while (same->type != its_type)
                same = same->next;
            change = same->offset - entry->offset - base_place;
            if (change) {
                EXPR value = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);
                TYPE this_type = value->type;
                TYPE new_type = NEW_POINTER_TYPE(its_type, this_type->kind, this_type->attributes, 0, this_type->mode);

                value = CONVERT_FOR_ASSIGNMENT(value, new_type, 1);
                new_type = NEW_POINTER_TYPE(BASIC_TYPES[TK_UINT], this_type->kind, this_type->attributes, 0, this_type->mode);
                value = CONVERT_FOR_ASSIGNMENT(value, new_type, 1);
                value = MAKE_CHECKED_NODE(EOP_SUB, value, MAKE_INT_CONSTANT(BASIC_TYPES[TK_UINT], 1));
                value = MAKE_CHECKED_NODE(EOP_DEREF, value, 0);
                value = MAKE_CHECKED_NODE(direction > 0 ? EOP_SUB_ASSIGN : EOP_ADD_ASSIGN, value,
                                          MAKE_INT_CONSTANT(BASIC_TYPES[TK_UINT], change));
                value = SIMPLIFY_EXPRESSION(value);
                result = JOIN(result, value);
            }
        }
        entry = entry->next;
    } while (entry);
    return result;
}

/* what a constructor does before its own statements. First come the virtual bases, unless the constructor of a derived class has
   made them already; then the other bases, the pointers to virtual functions, and the members. MADE_BY_COMPILER: there are no values
   to read. */
EXPR far pascal CONSTRUCT_BASES_AND_MEMBERS(TYPE type, int as_expression, int made_by_compiler)
{
    struct VirtualBase far *base;       /* also for the other bases */
    SYMBOL member;
    struct Construction far *entry;
    int in_virtual_bases;
    EXPR bases_made;
    int label;
    EXPR result;
    struct ConstructorState saved;

    if (AS_CLASS(type)->expansion) {
        struct Expansion far *expansion = AS_CLASS(type)->expansion;

        if (expansion->mode == 0 && !READING_INLINE_BODY)
            expansion->needs_members = 1;
    }
    if (CONSTRUCTOR_DEPTH++)
        saved = CONSTRUCTOR;
    CONSTRUCTOR.type = type;
    FUNCTION_STATE.has_this = 1;
    CONSTRUCTOR.bases = CONSTRUCTOR.members = CONSTRUCTOR.last_base = 0;
    if (AS_CLASS(type)->flags & STF_VIRTUAL_BASES) {
        base = CONSTRUCTOR.virtual_bases = AS_CLASS(type)->virtual_bases;
        do {
            ADD_BASE(AS_CLASS(base->type)->tag, 1);
            base = base->next;
        } while (base);
    }
    for (base = (struct VirtualBase far *) AS_CLASS(type)->bases; base; base = base->next)
        if (!(base->flags & BASE_VIRTUAL))
            ADD_BASE(AS_CLASS(base->type)->tag, 0);
    if (!made_by_compiler) {
        if (TOKEN.kind == TOK_COLON) {
            do {
                NEXT_TOKEN();
                if (TOKEN.kind == TOK_IDENT && PEEK_TOKEN() != TOK_SCOPE) {
                    member = FIND_MEMBER(TOKEN.value.name, type);
                    if (member && member->storage != SC_TAG) {
                        if (member->storage != SC_MEMBER || member->type->kind == TK_FUNCTION || AS_MEMBER(member)->flags & FNF_STATIC) {
                            REPORT_SYMBOL_ERROR(MSG_NOT_INITIALIZED_HERE, member);
                            SKIP_CONSTRUCTION();
                            continue;
                        }
                        PARSE_MEMBER_VALUE(member);
                        continue;
                    }
                }
                if (TOKEN.kind == TOK_LPAREN) {
                    base = (struct VirtualBase far *) AS_CLASS(type)->bases;
                    if (!base) {
                        REPORT_ERROR(MSG_NO_BASE);
                        goto skip;
                    }
                    if (base->next) {
                        REPORT_ERROR(MSG_SEVERAL_BASES);
                        goto skip;
                    }
                    REPORT_WARNING(MSG_BASE_WITHOUT_NAME);
                    PARSE_BASE_VALUE(CONSTRUCTOR.bases);
                    continue;
                }
                if (TOKEN.kind == TOK_SCOPE) {
                    NEXT_TOKEN();
                    PARSE_QUALIFIED_NAME(1);
                } else if (TOKEN.kind == TOK_IDENT)
                    PARSE_QUALIFIED_NAME(0);
                else {
                    REPORT_ERROR(MSG_IDENTIFIER_EXPECTED);
                    goto skip;
                }
                if (TOKEN.value.qualified.kind == TOK_IDENT) {
                    if (TOKEN.value.qualified.symbol && TOKEN.value.qualified.symbol->storage == SC_TAG) {
                        struct Construction far *one = CONSTRUCTOR.bases;

                        for (; one; one = one->next)
                            if (one->symbol == AS_CLASS(TOKEN.value.qualified.symbol->type)->tag) {
                                PARSE_BASE_VALUE(one);
                                goto next;
                            }
                    }
                    REPORT_ERROR(MSG_NOT_A_BASE_OF, TOKEN.value.qualified.name->text, (char far *) SPELL_STRUCT(type));
                } else
                    REPORT_ERROR(MSG_IDENTIFIER_EXPECTED);
                SKIP_CONSTRUCTION();
            next:
                ;
            } while (TOKEN.kind == TOK_COMMA);
        }
        if (TOKEN.kind != TOK_LBRACE) {
            REPORT_AND_SKIP(MSG_BRACE_EXPECTED);
        skip:
            while (TOKEN.kind != TOK_LBRACE && TOKEN.kind != TOK_EOF)
                NEXT_TOKEN();
            CONSTRUCTOR.value = 0;
            goto done;
        }
    }
    CONSTRUCTOR.as_expression = as_expression;
    CONSTRUCTOR.value = 0;
    entry = CONSTRUCTOR.bases;
    {
        in_virtual_bases = 0;
        if (AS_CLASS(type)->bases) {
            if (AS_CLASS(type)->flags & STF_VIRTUAL_BASES) {
                SYMBOL flag;

                in_virtual_bases = 1;
                flag = FIND_IN_SCOPE(MAKE_VIRTUAL_NAME, 0, FUNCTION_SCOPE);
                bases_made = MAKE_SYMBOL_NODE(flag);
                if (!as_expression) {
                    label = NEW_LABEL();
                    APPEND_BLOCK(NEW_BRANCH_BLOCK(1, bases_made, label, 0, 0, 0, 0));
                }
                SET_BASE_POINTERS(type, 0, WHOLE_OBJECT);
                for (base = CONSTRUCTOR.virtual_bases; base; base = base->next)
                    if (base->flags & VBF_HIDDEN) {
                        EXPR place = THIS_PLUS((unsigned) base->offset - 2);

                        place = MAKE_NODE(EOP_DEREF, BASIC_TYPES[TK_UINT], place, 0);
                        place = MAKE_NODE(EOP_ASSIGN, BASIC_TYPES[TK_UINT], place, MAKE_INT_CONSTANT(BASIC_TYPES[TK_UINT], 0));
                        ADD_CONSTRUCTION(place, 0);
                    }
            }
            do {
                TYPE base_type;

                if (!entry->value) {
                    TYPE its_type = entry->symbol->type;

                    if (!(AS_CLASS(its_type)->flags & STF_CONSTRUCTOR))
                        goto next_base;
                    entry->value = CONSTRUCT_BASE(its_type, entry->is_virtual, 1, 0, 0);
                }
                base_type = entry->symbol->type;
                if (AS_CLASS(base_type)->bases && AS_CLASS(base_type)->bases->flags & BASE_HIDDEN_MEMBERS) {
                    ADD_CONSTRUCTION(CHANGE_HIDDEN_MEMBERS(type, base_type, CONSTRUCTOR.virtual_bases, 1), 0);
                    ADD_CONSTRUCTION(entry->value, entry);
                    ADD_CONSTRUCTION(CHANGE_HIDDEN_MEMBERS(type, base_type, CONSTRUCTOR.virtual_bases, -1), 0);
                } else
                    ADD_CONSTRUCTION(entry->value, entry);
            next_base:
                entry = entry->next;
                if (in_virtual_bases && (!entry || !entry->is_virtual)) {
                    if (as_expression)
                        CONSTRUCTOR.value = MAKE_IF(bases_made, CONSTRUCTOR.value, 0);
                    else
                        APPEND_BLOCK(label);
                    in_virtual_bases = 0;
                }
            } while (entry);
        }
    }
    if (AS_CLASS(type)->flags & STF_VIRTUAL)
        ADD_CONSTRUCTION(SET_VTABLE_POINTERS(FUNCTION_STATE.this_symbol, type), 0);
    for (member = AS_CLASS(type)->members; member; member = member->next) {
        TYPE member_type;
        TYPE element;
        struct Construction far *given;
        SYMBOL constructor;
        EXPR place;
        register unsigned count;

        if (member->storage != SC_MEMBER)
            continue;
        if (member->type->kind == TK_FUNCTION)
            continue;
        if (AS_MEMBER(member)->flags & FNF_STATIC)
            continue;
        for (given = CONSTRUCTOR.members; given; given = given->next)
            if (given->symbol == member) {
                ADD_CONSTRUCTION(given->value, given);
                goto next_member;
            }
        member_type = member->type;
        element = member_type;
        for (count = 1; element->kind == TK_ARRAY; element = element->target)
            count *= (int) element->more.count;
        if (HAS_CONSTRUCTOR(element)) {
            constructor = FIND_DEFAULT_CONSTRUCTOR(element);
            if (LOOKUP_FAILED) {
                CONSTRUCTOR.value = 0;
                goto done;
            }
            if (!constructor) {
                REPORT_SYMBOL_ERROR(MSG_MEMBER_WITHOUT_DEFAULT, member);
                CONSTRUCTOR.value = 0;
                goto done;
            }
            place = ACCESS_MEMBER(MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol), type, member);
            if (member_type->kind == TK_ARRAY) {
                place = place->left.expr->left.expr;
                place = CONSTRUCT_ARRAY(place, MAKE_INT_CONSTANT(BASIC_TYPES[TK_UINT], count), 0);
            } else {
                place = place->left.expr;
                if (place->op != EOP_KEEP)
                    place = MAKE_NODE(EOP_KEEP, place->type, place, 0);
                place = MAKE_CONSTRUCTOR_CALL(place, member_type, 0, 0);
            }
            ADD_CONSTRUCTION(place, 0);
        } else if (IS_REFERENCE_TYPE(member_type))
            REPORT_SYMBOL_ERROR(MSG_REFERENCE_NOT_INITIALIZED, member);
        else if (member->flags & TA_CONST)
            REPORT_SYMBOL_WARNING(MSG_CONST_NOT_INITIALIZED, member);
    next_member:
        ;
    }
done:
    result = CONSTRUCTOR.value;
    if (--CONSTRUCTOR_DEPTH)
        CONSTRUCTOR = saved;
    return result;
}

static void near pascal ADD_DESTRUCTION_CALL(EXPR value)
{
    if (DESTRUCTOR.as_expression) {
        if (DESTRUCTOR.value) {
            DESTRUCTOR.value = MAKE_NODE(EOP_COMMA, BASIC_TYPES[TK_VOID], DESTRUCTOR.value, value);
            return;
        }
        else
            DESTRUCTOR.value = value;
        return;
    } else {
        value = SIMPLIFY_EXPRESSION(value);
        MARK_USES(value);
        value = SIMPLIFY_HOOK(value);
        APPEND_BLOCK(NEW_EXPRESSION_BLOCK(value, 0, 0, 0, 0));
    }
}

/* the bases from ENTRY on that are not virtual, or the virtual ones; the last one first */
static void near pascal DESTROY_BASES(struct VirtualBase far *entry)
{
    TYPE type;
    EXPR value;
    SYMBOL destructor;

    if (entry->next)
        DESTROY_BASES(entry->next);
    if (entry->flags & BASE_VIRTUAL)
        return;
    type = entry->type;
    if (!(AS_CLASS(type)->flags & STF_DESTRUCTOR))
        return;
    destructor = FIND_CLASS_MEMBER(DESTRUCTOR_NAME, 0, type, 1);
    if (!CHECK_ACCESS(destructor, DESTRUCTOR.type))
        return;
    value = THIS_PLUS(entry->offset);
    value = CONVERT_EXPR_TO_TYPE(value, destructor->type->more.params->type);
    value = MAKE_NODE(EOP_KEEP, value->type, value, 0);
    value = CALL_DESTRUCTOR(value, destructor, 0, 0, 0);
    if (AS_CLASS(type)->bases && AS_CLASS(type)->bases->flags & BASE_HIDDEN_MEMBERS) {
        ADD_DESTRUCTION_CALL(CHANGE_HIDDEN_MEMBERS(DESTRUCTOR.type, type, DESTRUCTOR.virtual_bases, 1));
        ADD_DESTRUCTION_CALL(value);
        ADD_DESTRUCTION_CALL(CHANGE_HIDDEN_MEMBERS(DESTRUCTOR.type, type, DESTRUCTOR.virtual_bases, -1));
    } else
        ADD_DESTRUCTION_CALL(value);
}

/* the members from MEMBER on, the last one first */
static void near pascal DESTROY_MEMBERS(SYMBOL member)
{
    SYMBOL next;
    TYPE type;
    TYPE element;
    EXPR value;

    for (;;) {
        next = member->next;
        if (member->storage != SC_MEMBER)
            goto next_member;
        if (member->type->kind == TK_FUNCTION)
            goto next_member;
        if (AS_MEMBER(member)->flags & FNF_STATIC)
            goto next_member;
        element = type = member->type;
        while (element->kind == TK_ARRAY)
            element = element->target;
        if (element->kind != TK_STRUCT || !(AS_CLASS(element)->flags & STF_DESTRUCTOR))
            goto next_member;
        if (next)
            DESTROY_MEMBERS(next);
        value = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);
        value = ACCESS_MEMBER(value, DESTRUCTOR.type, member);
        if (value->op == EOP_DEREF)
            value = value->left.expr;
        if (value->op != EOP_KEEP)
            value = MAKE_NODE(EOP_KEEP, value->type, value, 0);
        ADD_DESTRUCTION_CALL(DESTROY_OBJECT(value, type, element));
        return;
    next_member:
        member = next;
        if (!member)
            return;
    }
}

/* what a destructor does after its own statements */
EXPR far pascal DESTROY_MEMBERS_AND_BASES(TYPE type, int as_expression)
{
    SYMBOL flags;
    EXPR value;
    EXPR call;
    struct DestructorState saved;

    if (DESTRUCTOR_DEPTH++)
        saved = DESTRUCTOR;
    FUNCTION_STATE.has_this = 1;
    flags = FIND_IN_SCOPE(DESTRUCTOR_FLAGS_NAME, 0, FUNCTION_SCOPE);
    DESTRUCTOR.type = type;
    DESTRUCTOR.as_expression = as_expression;
    DESTRUCTOR.value = 0;
    DESTROY_MEMBERS(AS_CLASS(type)->members);
    if (AS_CLASS(type)->flags & STF_VIRTUAL_BASES)
        DESTRUCTOR.virtual_bases = AS_CLASS(type)->virtual_bases;
    if (AS_CLASS(type)->bases)
        DESTROY_BASES((struct VirtualBase far *) AS_CLASS(type)->bases);
    if (AS_CLASS(type)->flags & STF_VIRTUAL_BASES) {
        int label;
        EXPR before;

        value = MAKE_SYMBOL_NODE(flags);
        value = MAKE_NODE(EOP_AND, BASIC_TYPES[TK_SHORT], value, MAKE_INT_CONSTANT(BASIC_TYPES[TK_SHORT], DTF_VIRTUAL_BASES));
        if (as_expression) {
            before = DESTRUCTOR.value;
            DESTRUCTOR.value = 0;
        } else {
            label = NEW_LABEL();
            APPEND_BLOCK(NEW_BRANCH_BLOCK(0, value, label, 0, 0, 0, 0));
        }
        DESTROY_BASES(DESTRUCTOR.virtual_bases);
        if (as_expression) {
            DESTRUCTOR.value = MAKE_IF(value, DESTRUCTOR.value, 1);
            if (before)
                DESTRUCTOR.value = MAKE_NODE(EOP_COMMA, BASIC_TYPES[TK_VOID], before, DESTRUCTOR.value);
        } else
            APPEND_BLOCK(label);
    }
    value = MAKE_SYMBOL_NODE(flags);
    value = MAKE_NODE(EOP_AND, BASIC_TYPES[TK_SHORT], value, MAKE_INT_CONSTANT(BASIC_TYPES[TK_SHORT], DTF_DELETE));
    call = CALL_OPERATOR_DELETE(type);
    if (as_expression) {
        call = MAKE_IF(value, call, 1);
        ADD_DESTRUCTION_CALL(call);
    } else {
        register int label = NEW_LABEL();

        APPEND_BLOCK(NEW_BRANCH_BLOCK(0, value, label, 0, 0, 0, 0));
        ADD_DESTRUCTION_CALL(call);
        APPEND_BLOCK(label);
    }
    value = DESTRUCTOR.value;
    if (--DESTRUCTOR_DEPTH)
        DESTRUCTOR = saved;
    return value;
}

/* a pointer to the base BASE, at OFFSET in the object that the parameter SYMBOL points to */
static EXPR near pascal BASE_OF_PARAMETER(SYMBOL symbol, unsigned offset, TYPE base)
{
    EXPR value = MAKE_SYMBOL_NODE(symbol);
    TYPE type = symbol->type;

    type = NEW_POINTER_TYPE(base, type->kind, type->attributes, 0, type->mode);
    value->type = type;
    if (offset)
        value = MAKE_NODE(EOP_ADD, value->type, value, MAKE_INT_CONSTANT(BASIC_TYPES[TK_INT], offset));
    return value;
}

/* copies COUNT elements with their function NAME, which has to have one parameter: a reference to another object */
static EXPR near pascal COPY_ARRAY(TYPE type, NAME name, unsigned count, EXPR from, EXPR to)
{
    SYMBOL function;
    SYMBOL functions;
    SYMBOL helper;

    function = functions = FIND_MEMBER(name, type);
    do {
        TYPE function_type = function->type;
        struct Param far *param = function_type->more.params;

        while (param && param->qualifiers & PARAM_HIDDEN)
            param = param->next;
        if (param && !param->next) {
            TYPE wanted = param->type;

            if (IS_REFERENCE_TYPE(wanted) && wanted->target == type)
                goto found;
        }
        function = AS_MEMBER(function)->overloaded;
    } while (function);
    REPORT_ERROR(MSG_CANNOT_COPY_VECTOR, (char far *) SPELL_CALL(functions, MAKE_INT_CONSTANT(type, 0)));
    return MAKE_ERROR_NODE();
found:
    helper = VECTOR_APPLY;
    if (name->token == TOK_LBRACE && AS_CLASS(type)->flags & STF_VIRTUAL_BASES)
        helper = VECTOR_VAPPLY;
    return CALL_LIBRARY(helper, CONVERT_FOR_ASSIGNMENT(to, VOID_FAR_POINTER, 1), CONVERT_FOR_ASSIGNMENT(from, VOID_FAR_POINTER, 1),
                        MAKE_INT_CONSTANT(BASIC_TYPES[TK_UINT], AS_CLASS(type)->size), MAKE_INT_CONSTANT(BASIC_TYPES[TK_UINT], count),
                        MAKE_INT_CONSTANT(BASIC_TYPES[TK_USHORT], (unsigned) VECTOR_FLAGS(function)),
                        CONVERT_FOR_ASSIGNMENT(MAKE_FUNCTION_NAME(function), VOID_FAR_POINTER, 1), 0L);
}

/* TO = FROM with the operator of the class */
static EXPR near pascal CALL_ASSIGNMENT(TYPE type, EXPR from, EXPR to)
{
    SYMBOL function = FIND_MEMBER(KEYWORDS[TOK_ASSIGN], type);
    EXPR value = ACCESS_MEMBER(to, 0, function);

    value = BUILD_CPP_CALL(value, from);
    if (value->op == EOP_DEREF)
        value = value->left.expr;
    return value;
}

/* the body of operator= when the program has none. First come the bases and members whose bytes are copied, and then the calls for
   those that have an operator of their own. The value is this, which the caller reads through */
EXPR far pascal MAKE_ASSIGNMENT_BODY(void)
{
    SYMBOL from;
    SYMBOL to;
    TYPE type;
    struct Base far *base;
    EXPR copies;
    EXPR calls;
    EXPR value;
    SYMBOL member;

    type = LOOKUP_CLASS;
    to = CURRENT_SCOPE->names.symbols;
    from = NEXT_IN_SCOPE(to);
    copies = calls = 0;
    for (base = AS_CLASS(type)->bases; base; base = base->next) {
        EXPR from_place;
        EXPR to_place;
        TYPE base_type = base->type;
        register unsigned offset = base->offset;

        from_place = BASE_OF_PARAMETER(from, offset, base_type);
        to_place = BASE_OF_PARAMETER(to, offset, base_type);
        if (base->flags & BASE_VIRTUAL) {
            from_place = FOLLOW_VIRTUAL_BASE(from_place, base_type);
            to_place = FOLLOW_VIRTUAL_BASE(to_place, base_type);
        }
        from_place = MAKE_NODE(EOP_DEREF, base_type, from_place, 0);
        if (AS_CLASS(base_type)->flags & STF_ASSIGNMENT) {
            value = CALL_ASSIGNMENT(base_type, from_place, to_place);
            calls = JOIN(calls, value);
        } else {
            to_place = MAKE_NODE(EOP_DEREF, base_type, to_place, 0);
            value = MAKE_NODE(EOP_ASSIGN, base_type, to_place, from_place);
            copies = JOIN(copies, value);
        }
    }
    for (member = AS_CLASS(type)->members; member; member = member->next) {
        TYPE member_type;
        EXPR from_place;
        EXPR to_place;
        TYPE element;
        register unsigned count;

        if (member->storage != SC_MEMBER || member->type->kind == TK_FUNCTION || AS_MEMBER(member)->flags & (FNF_STATIC | FNF_OF_ANONYMOUS_UNION))
            continue;
        if (AS_MEMBER(member)->flags & FNF_HIDDEN && (member->name != BLANK_NAME || member->type->kind != TK_STRUCT))
            continue;
        member_type = member->type;
        from_place = ACCESS_MEMBER(MAKE_NAME_NODE(EOP_AUTO, from), 0, member);
        to_place = ACCESS_MEMBER(MAKE_NAME_NODE(EOP_AUTO, to), 0, member);
        if (member_type->kind == TK_ARRAY) {
            from_place = from_place->left.expr;
            to_place = to_place->left.expr;
            element = member_type;
            count = 1;
            do {
                count *= (int) element->more.count;
                element = element->target;
            } while (element->kind == TK_ARRAY);
            if (HAS_ASSIGNMENT(element)) {
                from_place = from_place->left.expr;
                to_place = to_place->left.expr;
                value = COPY_ARRAY(element, KEYWORDS[TOK_ASSIGN], count, from_place, to_place);
                goto call;
            } else {
                value = MAKE_NODE(EOP_ASSIGN, member_type, to_place, from_place);
                goto copy;
            }
            continue;                   /* match: not reached */
        } else if (HAS_ASSIGNMENT(member_type)) {
            value = CALL_ASSIGNMENT(member_type, from_place, to_place->left.expr);
        call:                           /* match: the array uses the same statement */
            calls = JOIN(calls, value);
            continue;
        } else
            value = MAKE_NODE(EOP_ASSIGN, member_type, to_place, from_place);
    copy:
        copies = JOIN(copies, value);
    }
    if (calls)
        copies = copies ? MAKE_NODE(EOP_COMMA, copies->type, copies, calls) : calls;
    value = MAKE_SYMBOL_NODE(to);
    if (copies)
        value = MAKE_NODE(EOP_COMMA, value->type, copies, value);
    return value;
}

/* the bases from ENTRY on, which are not virtual or, with ARE_VIRTUAL, all virtual ones, copied from *FROM to *TO after VALUE */
static EXPR near pascal COPY_BASES(EXPR value, struct VirtualBase far *entry, SYMBOL from, SYMBOL to, int are_virtual)
{
    EXPR from_place;
    EXPR to_place;
    EXPR copy;
    register int all_virtual = are_virtual;

    for (; entry; entry = entry->next) {
        TYPE type = entry->type;
        register unsigned offset = entry->offset;

        if (entry->flags & BASE_VIRTUAL)
            continue;
        if (all_virtual)
            from_place = CONVERT_TO_BASE(MAKE_SYMBOL_NODE(from), type, type, 0, 0);
        else
            from_place = BASE_OF_PARAMETER(from, offset, type);
        to_place = BASE_OF_PARAMETER(to, offset, type);
        from_place = MAKE_NODE(EOP_DEREF, type, from_place, 0);
        if (AS_CLASS(type)->flags & STF_CONSTRUCTOR)
            copy = CONSTRUCT_BASE(type, 0, 0, to_place, from_place);
        else {
            to_place = MAKE_NODE(EOP_DEREF, type, to_place, 0);
            copy = MAKE_NODE(EOP_ASSIGN, type, to_place, from_place);
        }
        value = JOIN(value, copy);
    }
    return value;
}

/* the body of the constructor X(X&) when the program has none */
EXPR far pascal MAKE_COPY_CONSTRUCTOR_BODY(void)
{
    SYMBOL from;
    SYMBOL to;
    SYMBOL bases_made;
    TYPE type;
    EXPR result;
    EXPR value;
    SYMBOL member;
    struct ConstructorState saved;

    type = LOOKUP_CLASS;
    if (AS_CLASS(type)->expansion) {
        struct Expansion far *expansion = AS_CLASS(type)->expansion;

        if (expansion->mode == 0 && !READING_INLINE_BODY)
            expansion->needs_members = 1;
    }
    to = CURRENT_SCOPE->names.symbols;
    if (AS_CLASS(type)->flags & STF_VIRTUAL_BASES) {
        bases_made = NEXT_IN_SCOPE(to);
        from = NEXT_IN_SCOPE(bases_made);
    } else
        from = NEXT_IN_SCOPE(to);
    result = 0;
    if (CONSTRUCTOR_DEPTH++)
        saved = CONSTRUCTOR;
    CONSTRUCTOR.type = type;
    if (AS_CLASS(type)->flags & STF_VIRTUAL_BASES) {
        CONSTRUCTOR.virtual_bases = AS_CLASS(type)->virtual_bases;
        CONSTRUCTOR.as_expression = 1;
        CONSTRUCTOR.value = 0;
        SET_BASE_POINTERS(type, 0, WHOLE_OBJECT);
        result = CONSTRUCTOR.value;
        result = COPY_BASES(result, CONSTRUCTOR.virtual_bases, from, to, 1);
        result = MAKE_IF(MAKE_SYMBOL_NODE(bases_made), result, 1);
    }
    result = COPY_BASES(result, (struct VirtualBase far *) AS_CLASS(type)->bases, from, to, 0);
    if (--CONSTRUCTOR_DEPTH)
        CONSTRUCTOR = saved;
    for (member = AS_CLASS(type)->members; member; member = member->next) {
        TYPE member_type;
        EXPR from_place;
        EXPR to_place;
        TYPE element;
        register unsigned count;

        if (member->storage != SC_MEMBER || member->type->kind == TK_FUNCTION || AS_MEMBER(member)->flags & (FNF_STATIC | FNF_OF_ANONYMOUS_UNION))
            continue;
        if (AS_MEMBER(member)->flags & FNF_HIDDEN && (member->name != BLANK_NAME || member->type->kind != TK_STRUCT))
            continue;
        member_type = member->type;
        from_place = ACCESS_MEMBER(MAKE_NAME_NODE(EOP_AUTO, from), 0, member);
        to_place = ACCESS_MEMBER(MAKE_NAME_NODE(EOP_AUTO, to), 0, member);
        if (member_type->kind == TK_ARRAY) {
            from_place = from_place->left.expr;
            to_place = to_place->left.expr;
            element = member_type;
            count = 1;
            do {
                count *= (int) element->more.count;
                element = element->target;
            } while (element->kind == TK_ARRAY);
            if (HAS_CONSTRUCTOR(element)) {
                from_place = from_place->left.expr;
                to_place = to_place->left.expr;
                value = COPY_ARRAY(element, CONSTRUCTOR_NAME, count, from_place, to_place);
            } else
                value = MAKE_NODE(EOP_ASSIGN, member_type, to_place, from_place);
        } else if (HAS_CONSTRUCTOR(member_type))
            value = MAKE_CONSTRUCTOR_CALL(to_place->left.expr, member_type, from_place, 0);
        else
            value = MAKE_NODE(EOP_ASSIGN, member_type, to_place, from_place);
        result = JOIN(result, value);
    }
    if (AS_CLASS(type)->flags & STF_VIRTUAL) {
        EXPR pointers = SET_VTABLE_POINTERS(FUNCTION_STATE.this_symbol, type);

        result = JOIN(result, pointers);
    }
    value = MAKE_SYMBOL_NODE(to);
    result = result ? MAKE_NODE(EOP_COMMA, value->type, result, value) : value;
    return result;
}
