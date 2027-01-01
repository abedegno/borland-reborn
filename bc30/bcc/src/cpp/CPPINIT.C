/* in BCC: 24 at 0000 */
/* opts: -b- */
/* CPPINIT.C: values of variables in C++. Any expression can be the value of a static variable. What is known when the program is
   linked becomes data; for the rest, code is made: at the start of the program for a variable of the file, and in the first call for
   a static variable of a function, which needs a variable that says whether this was the first call. */
#include "CODE.H"
#include "TOKEN.H"
#include "DECL.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "EXPRPARS.H"
#include "CLASSES.H"

#define MSG_CONFLICTING_MODIFIERS 0x6A
#define APPEND_BLOCK(block) APPEND_BLOCK_CHAIN(FUNCTION_STATE.blocks, block, FUNCTION_STATE.weight)
#define KEEP_SYMBOL     3               /* for KEEP_ALLOC */
#define FIRST_COMMON_SEGMENT 0x4000     /* Symbol.segment from here on: of a variable that several files can have (probably) */
#define VALUE_FLAGS     4               /* for EMIT_INITIALIZER_VALUE */
#define SYMF_IS_USED    (SYMF_USED | SYMF_WARNED | SYMF_ASSIGNED)

/* with -b- an enumeration is a byte, and a local variable of it has a word for itself */
enum Distance { NEAR_POINTER = DIST_NEAR, FAR_POINTER = DIST_FAR };
enum StorageClass { STORAGE_NONE = 0, STORAGE_LAST = SC_INLINE };
enum BaseKinds { ONE_BASE = 1, SEVERAL_BASES, WITH_VIRTUAL_BASES };     /* MemberPtrType.bases */

extern byte near *SYMBOL_SIZES;                         /* 64FC: how long the records of symbols are, by SC_... */
extern void (far pascal *RESERVE_BYTES)(unsigned size);     /* 8426 */

/* the code for a static variable of a function */
void far pascal DO_ONCE(EXPR value)
{
    EXPR test;

    if (NESTED_BODIES)
        return;
    if (!INIT_ONCE_LABEL && !(INIT_OBJECT->flags & SYMF_NAMELESS)) {
        INIT_ONCE_LABEL = NEW_LABEL();
        INIT_ONCE_FLAG = DECLARE_SYMBOL(BLANK_NAME, GLOBAL_SCOPE, 0, SC_BLOCK_STATIC, BASIC_TYPES[TK_SHORT], DATA_SEGMENT, SYMF_NAMELESS);
        test = MAKE_SYMBOL_NODE(INIT_ONCE_FLAG);
        test = MAKE_CHECKED_NODE(EOP_SUB_ASSIGN, test, MAKE_INT_CONSTANT(BASIC_TYPES[TK_SHORT], 1));
        APPEND_BLOCK(NEW_BRANCH_BLOCK(1, test, INIT_ONCE_LABEL, 0, 0, 0, 0));
    }
    MARK_USES(value);
    value = SIMPLIFY_HOOK(value);
    APPEND_BLOCK(NEW_EXPRESSION_BLOCK(value, 0, 0, TOKEN.file, TOKEN.line));
}

/* the end of that code, and the variable: 1 before the first call */
void far pascal DEFINE_ONCE_FLAG(void)
{
    if (INIT_ONCE_LABEL) {
        SELECT_SEGMENT(DATA_SEGMENT);
        if (OPTION_ALIGN)
            ALIGN_SEGMENT(KIND_SIZES[TK_SHORT].align);
        PLACE_SYMBOL(INIT_ONCE_FLAG);
        EMIT_INITIALIZER_VALUE(MAKE_INT_CONSTANT(BASIC_TYPES[TK_SHORT], 1), VALUE_FLAGS);
        APPEND_BLOCK(INIT_ONCE_LABEL);
    }
}

/* a member pointer as data */
void far pascal EMIT_MEMBER_PTR(EXPR value)
{
    SYMBOL member = AS_MEMBER_CONST(value)->member;
    TYPE type = value->type;
    enum BaseKinds bases = AS_MEMBER_PTR(type)->bases;

    if (AS_MEMBER_PTR(type)->target->kind == TK_FUNCTION) {
        int is_far = AS_MEMBER_PTR(type)->flags & 0x10;
        int distance;
        TYPE pointer_type;
        EXPR address;

        if (!member) {
            register int size;

            for (size = MEMBER_PTR_SIZE(type); size; size -= 2)
                EMIT_INITIALIZER_VALUE(MAKE_INT_CONSTANT(BASIC_TYPES[TK_UINT], 0), VALUE_FLAGS);
            return;
        }
        if (AS_MEMBER(member)->flags & FNF_INLINE)
            NEED_FUNCTION(member);
        member->flags |= SYMF_ADDRESSED | SYMF_USED;
        if (AS_MEMBER_CONST(value)->virtual_index)
            member = MAKE_VIRTUAL_THUNK(member);
        distance = is_far ? FAR_POINTER : NEAR_POINTER;
        pointer_type = MAKE_POINTER_TYPE(AS_MEMBER_PTR(type)->target, 0, 0, distance);
        address = MAKE_NAME_NODE(EOP_SYMBOL, member);
        address = MAKE_NODE(EOP_ADDR, pointer_type, address, 0);
        EMIT_INITIALIZER_VALUE(address, VALUE_FLAGS);
        if (bases == ONE_BASE)
            return;
    }
    EMIT_INITIALIZER_VALUE(MAKE_INT_CONSTANT(BASIC_TYPES[TK_UINT], (unsigned) AS_MEMBER_CONST(value)->offset), VALUE_FLAGS);
    if (bases == WITH_VIRTUAL_BASES)
        EMIT_INITIALIZER_VALUE(MAKE_INT_CONSTANT(BASIC_TYPES[TK_UINT], (unsigned) AS_MEMBER_CONST(value)->base), VALUE_FLAGS);
}

/* gives INIT_OBJECT, or the part of it at INIT_OFFSET, its value */
void far pascal INITIALIZE_OBJECT(EXPR value, TYPE type, struct Temporary far *older)
{
    int is_complete;
    EXPR place;
    register int is_emitted = 0;

    value = sub_29_282B(FOR_VARIABLE, value, INIT_OBJECT, type, 0, &is_complete);
    if (is_complete) {
        value = value->left.expr;
        if (INIT_OFFSET) {
            if (value->op == EOP_VIRTUAL_CALL)
                place = AS_VIRTUAL_CALL(value)->object;
            else {
                place = value->right.expr;
                if (place->op == EOP_LIST)
                    place = place->left.expr;
            }
            place->left.expr->right.offset += INIT_OFFSET;
        }
        if (INIT_NOT_PLACED)
            PLACE_INIT_OBJECT();
    } else {
        value = SIMPLIFY_EXPRESSION(value);
        if (INIT_NOT_PLACED)
            PLACE_INIT_OBJECT();
        if (value->op == EOP_MEMBER_PTR_CONST) {
            EMIT_MEMBER_PTR(value);
            return;
        }
        if (IS_LINK_TIME_CONSTANT(value)) {
            MARK_USES(value);
            EMIT_INITIALIZER_VALUE(value, INIT_FLAGS & 2);
            return;
        }
        if (value->op == EOP_COMMA && IS_LINK_TIME_CONSTANT(value->right.expr)) {
            EMIT_INITIALIZER_VALUE(value->right.expr, INIT_FLAGS & 2);
            value = value->left.expr;
            is_emitted = 1;
        } else {
            place = MAKE_STORAGE_NODE(EOP_SYMBOL, type, INIT_OBJECT, INIT_OFFSET, INIT_OBJECT->flags);
            value = MAKE_NODE(EOP_ASSIGN, type, place, value);
        }
    }
    value = SIMPLIFY_EXPRESSION(value);
    if (INIT_ONCE) {
        DO_ONCE(value);
        if (!is_emitted)
            RESERVE_BYTES(TYPE_SIZE(type));
        return;
    }
    if (INIT_IN_FUNCTION) {
        MARK_USES(value);
        value = DROP_UNUSED_VALUE(value);
        value = SIMPLIFY_HOOK(value);
        APPEND_BLOCK(NEW_EXPRESSION_BLOCK(value, 0, 0, TOKEN.file, TOKEN.line));
        return;
    }
    ADD_FILE_INITIALIZER(value, older);
    if (INIT_OBJECT->segment >= FIRST_COMMON_SEGMENT && INIT_OBJECT->segment != -1)
        REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
    if (!is_emitted)
        RESERVE_BYTES(TYPE_SIZE(type));
}

/* reads the value of a const. When it is a number, the symbol becomes the number, and a second symbol in front of it stands for the
   variable, which has the value too. The result is the value when there is still code to make for it, otherwise 0 */
EXPR far pascal MAKE_NAMED_CONSTANT(SYMBOL symbol)
{
    EXPR value;
    enum StorageClass storage;
    SYMBOL variable;

    value = PARSE_EXPRESSION(EXPR_NO_COMMA);
    if (!value || value->kind == TK_UNDEFINED)
        return 0;
    value = SIMPLIFY_EXPRESSION(CONVERT_FOR_ASSIGNMENT(value, symbol->type, 0));
    if (value->op != EOP_CONST)
        return value;
    storage = symbol->storage;
    variable = KEEP_ALLOC(SYMBOL_SIZES[storage], KEEP_SYMBOL);
    RTL_MEMMOVE(variable, symbol, SYMBOL_SIZES[storage]);
    variable->flags &= ~SYMF_IS_USED;
    symbol->storage = SC_KNOWN_CONST;
    *(long far *) &symbol->value = value->left.number;
    variable->owner = symbol->owner;
    symbol->owner = variable;
    variable->serial = 0;
    if (storage == SC_MEMBER)
        symbol->flags |= 0x200;
    if (storage == SC_GLOBAL || storage == SC_MEMBER || storage == SC_BLOCK_STATIC) {
        variable->flags |= SYMF_IS_USED;
        SELECT_SEGMENT(variable->segment);
        if (OPTION_ALIGN)
            ALIGN_SEGMENT(TYPE_ALIGNMENT(variable->type));
        PLACE_SYMBOL(variable);
        EMIT_INITIALIZER_VALUE(value, VALUE_FLAGS);
    } else if (storage == SC_AUTO)
        return value;
    return 0;
}

/* an object whose constructor does everything */
void far pascal INITIALIZE_BY(EXPR call, struct Temporary far *older)
{
    call = SIMPLIFY_EXPRESSION(call);
    if (INIT_ONCE) {
        DO_ONCE(call);
        return;
    }
    if (INIT_IN_FUNCTION) {
        MARK_USES(call);
        call = SIMPLIFY_HOOK(call);
        APPEND_BLOCK(NEW_EXPRESSION_BLOCK(call, 0, 0, TOKEN.file, TOKEN.line));
        return;
    }
    ADD_FILE_INITIALIZER(call, older);
}
