/* in BCC: 17 at 0000 */
/* CPPFINAL.C: what C++ does when a scope or the file ends: the destruction of objects, and the code that is still missing when the
   whole file has been read.

   While the file is read the other parts only put into the lists of CPPFILE.H what they need. FINISH_CPP_FILE makes
     - the code of inline functions that are also needed as ordinary ones, and of those that the compiler makes itself;
     - _STCON_, which gives variables of the file their values before main, and _STDES_, which destroys them after it;
     - constructors without arguments for those whose arguments all have default values;
     - functions for pointers to virtual functions;
     - the tables of virtual functions.
   Each of them can need others, so this goes on until the lists are empty.

   The table of a class has a part for the class itself, with that of its first base, then one for every other base that has virtual
   functions, and for every virtual base. A part begins as the table of the base. Then each function is replaced by the one that
   the most derived class has for it. When that class begins at another place of the object, `this' has to be moved before the call:
   the table gets a small function that does this and jumps to the other one. */
#include "CODE.H"
#include "TOKEN.H"
#include "INPUT.H"
#include "DIAG.H"
#include "RTL.H"
#include "DECL.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "TYPES.H"
#include "EXPRPARS.H"
#include "CLASSES.H"
#include "CPPFILE.H"

#define KEEP_NEEDED_FUNCTION 13         /* for KEEP_ALLOC */
#define FIRST_COMMON_SEGMENT 0x4000     /* numbers from here on are segments that several files can have (DEFINE_COMMON_SEGMENT) */
#define FAR_CODE        0x8000          /* with the number of a segment for DEFINE_COMMON_SEGMENT: its functions are far (probably) */
#define INIT_PRIORITY   32              /* of _STCON_ and _STDES_, as #pragma startup has it */
#define MOST_ON_STACK   128             /* entries of a table */
#define SYMF_IS_USED    (SYMF_USED | SYMF_WARNED | SYMF_ASSIGNED)
#define APPEND_BLOCK(block) APPEND_BLOCK_CHAIN(FUNCTION_STATE.blocks, block, FUNCTION_STATE.weight)
#define DESTRUCTIONS    ((struct Destruction far *) FUNCTION_STATE.destructions)
#define DESTRUCTION_LIST (*(struct Destruction far *near *) TEMPORARIES)       /* of the function, or that of the file */
#define NAME_OF(text)   (_SI = (unsigned) (text), FIND_NAME())

/* a function that moves `this' and then jumps to a virtual function */
struct AdjustThunk {
    struct AdjustThunk far *next;
    SYMBOL function;                    /* 4h */
    SYMBOL symbol;                      /* 8h */
    int adjustment;                     /* Ch: of this */
    int hidden;                         /* Eh: VtableSlot.hidden */
};

/* an entry of a table that is being made */
struct VtableSlot {
    SYMBOL function;
    int adjustment;                     /* 4h: from the part of the object that the table is for to the class of the function */
    int hidden;                         /* 6h: the distance has a part that stands in the two hidden bytes before a virtual base */
};

/* the way from the class whose table is made to the base in work; the records stand on the stack */
struct ClassPath {
    struct ClassPath _ss *derived;
    struct ClassPath _ss *base;
    TYPE type;                          /* 4h */
    unsigned offset;                    /* 8h: in the whole object */
};

extern int SCRATCH_COUNT;
extern NAME THIS_NAME, THUNK_NAME;
extern TYPE CHAR_FAR_POINTER, CHAR_NEAR_POINTER;
extern byte ARGSUSED_PENDING;
extern char far *VTABLE_SEGMENT_OPTION, far *VTABLE_CLASS_OPTION;       /* -zV, -zW */
void far pascal RTL_STRUPR(char far *text);
/* functions in front of others, in the output: see ASM_THIS_ADJUST_THUNK and the two after it in ASMTEXT.C */
extern void (far pascal *EMIT_THIS_ADJUST_THUNK)(SYMBOL thunk, SYMBOL function, int adjustment, int is_far, int this_offset);   /* 8472 */
extern void (far pascal *EMIT_VIRTUAL_CALL_THUNK)(unsigned vtable_offset, unsigned slot, unsigned this_offset, int far_this,
                                                  int far_vtable, int is_far);                                                  /* 8476 */
extern void (far pascal *EMIT_VIRTUAL_BASE_THUNK)(SYMBOL thunk, SYMBOL function, int adjustment, int is_far, int this_offset,
                                                  int far_this);                                                                /* 847A */

struct Temporary far *near *TEMPORARIES;                 /* FUNCTION_STATE.destructions, or FILE_DESTRUCTORS outside of functions */
struct FileInitializerQueue FILE_INITIALIZERS;
static struct AdjustThunk far *NEAR_ADJUST_THUNKS;      /* those that the present table needs */
static struct AdjustThunk far *FAR_ADJUST_THUNKS;
static struct VtableSlot far *VTABLE_SLOTS;             /* the part of the table that is being made */
static struct VtableSlot far *VTABLE_SLOTS_END;
static unsigned HIGHEST_INDEX;                          /* of the functions in it */
static struct ClassPath _ss *CLASS_PATH;                /* its beginning: the class itself */
static int IN_VIRTUAL_BASE;                             /* the part is for a virtual base */
static TYPE OVERRIDDEN_BASE;                            /* the virtual base for which OVERRIDE_ALONG_PATHS looks */
static struct VirtualBase far *VIRTUAL_BASES;           /* of VTABLE_CLASS */
static struct VirtualBase far *VIRTUAL_BASE;            /* the one in work */
static int COMPLETE_OFFSET;                             /* from there back to the beginning of the object */
static TYPE VTABLE_CLASS;
static int FAR_VTABLE_SEGMENT;                          /* for the tables of huge classes; 0 until one needs it */

/* keeps VALUE for the start of the program */
void far pascal ADD_FILE_INITIALIZER(EXPR value, struct Temporary far *older)
{
    struct FileInitializer far *entry = HEAP_ALLOC(sizeof(struct FileInitializer));

    entry->next = 0;
    entry->value = PACK_EXPR(value, older);
    if (FILE_INITIALIZERS.last)
        FILE_INITIALIZERS.last->next = entry;
    else
        FILE_INITIALIZERS.first = entry;
    FILE_INITIALIZERS.last = entry;
}

/* drops the records from FIRST to the one before LAST, when their scope has ended */
struct Destruction far *far pascal FORGET_DESTRUCTIONS(struct Destruction far *first, struct Destruction far *last)
{
    struct Destruction far *entry;

    do {
        entry = first;
        first = first->next;
        HEAP_FREE(entry);
    } while (first != last);
    return last;
}

/* the call that destroys the object at POINTER, or an array of them. ITS_CLASS is the class when TYPE is an array */
EXPR far pascal DESTROY_OBJECT(EXPR pointer, TYPE type, TYPE its_class)
{
    SYMBOL destructor = FIND_CLASS_MEMBER(DESTRUCTOR_NAME, 0, its_class, 1);

    if (!CHECK_ACCESS(destructor, its_class))
        return MAKE_ERROR_NODE();
    if (type->kind == TK_ARRAY) {
        long count;
        TYPE count_type = type->attributes & TA_HUGE_ARRAY ? BASIC_TYPES[TK_ULONG] : BASIC_TYPES[TK_UINT];

        count = 1;
        do {
            count *= type->more.count;
            type = type->target;
        } while (type->kind == TK_ARRAY);
        return DESTROY_ARRAY(pointer, MAKE_INT_CONSTANT(count_type, count), OBJECT_SIZE(type), destructor, 0);
    }
    return CALL_DESTRUCTOR(pointer, destructor, DTF_VIRTUAL_BASES, 0, 0);
}

/* destroys the objects from FIRST to the one before LAST: with blocks of the present function, or as an expression, the result */
EXPR far pascal DESTROY_OBJECTS(struct Destruction far *first, struct Destruction far *last, int as_expression)
{
    EXPR result = 0;
    TYPE type;
    SYMBOL symbol;
    EXPR value;
    int label;

    do {
        if (first->flag) {
            EXPR test;

            label = NEW_LABEL();
            test = MAKE_SYMBOL_NODE(first->flag);
            test = MAKE_CHECKED_NODE(EOP_EQ, test, MAKE_INT_CONSTANT(BASIC_TYPES[TK_SHORT], 1));
            APPEND_BLOCK(NEW_BRANCH_BLOCK(1, test, label, 0, 0, 0, 0));
        }
        symbol = first->symbol;
        type = symbol->type;
        value = symbol->storage == SC_MEMBER ? MAKE_NAME_NODE(EOP_SYMBOL, symbol) : MAKE_SYMBOL_NODE(symbol);
        value = MAKE_ADDRESS_NODE(type, value, 0);
        value = DESTROY_OBJECT(value, type, first->type);
        value = SIMPLIFY_EXPRESSION(value);
        MARK_USES(value);
        value = SIMPLIFY_HOOK(value);
        if (!as_expression)
            APPEND_BLOCK(NEW_EXPRESSION_BLOCK(value, 0, 0, 0, 0));
        else if (result)
            result = MAKE_NODE(EOP_COMMA, BASIC_TYPES[TK_VOID], result, value);
        else
            result = value;
        if (first->flag)
            APPEND_BLOCK(label);
        first = first->next;
    } while (first != last);
    return result;
}

/* puts SYMBOL in front of LIST, to be destroyed first. TYPE is its class, or that of the elements of an array */
struct Destruction far *far pascal ADD_DESTRUCTION(SYMBOL symbol, TYPE type, SYMBOL flag, struct Destruction far *list)
{
    SYMBOL destructor = FIND_MEMBER(DESTRUCTOR_NAME, type);

    if (AS_MEMBER(destructor)->flags & FNF_HIDDEN && AS_MEMBER(destructor)->more.made & MADE_IMPOSSIBLE)
        REPORT_IMPOSSIBLE(destructor);
    else if (CHECK_ACCESS(destructor, type)) {
        struct Destruction far *entry = HEAP_ALLOC(sizeof(struct Destruction));

        entry->symbol = symbol;
        entry->type = type;
        entry->flag = flag;
        entry->next = list;
        list = entry;
        if (AS_MEMBER(destructor)->flags & FNF_INLINE && !(AS_MEMBER(destructor)->flags & FNF_EXPANDS))
            NEED_FUNCTION(destructor);
    }
    return list;
}

/* an object that an expression has made */
void far pascal DESTROY_LATER(SYMBOL object, TYPE type)
{
    if (!PARSE_STATE)
        DESTRUCTION_LIST = ADD_DESTRUCTION(object, type, 0, DESTRUCTION_LIST);
}

/* LIST without SYMBOL, which has to be in it */
static struct Destruction far *near pascal REMOVE_DESTRUCTION(SYMBOL symbol, struct Destruction far *list)
{
    struct Destruction far *previous = 0;
    struct Destruction far *entry = list;
    struct Destruction far *next;

    for (;;) {
        next = entry->next;
        if (entry->symbol == symbol) {
            if (previous) {
                previous->next = next;
                return list;
            }
            return next;
        }
        previous = entry;
        entry = next;
    }
}

/* (in spite of its name) the opposite of DESTROY_LATER: something else has taken the object over */
void far pascal ADD_TEMPORARY(SYMBOL symbol)
{
    if (!PARSE_STATE)
        DESTRUCTION_LIST = REMOVE_DESTRUCTION(symbol, DESTRUCTION_LIST);
}

/* where `this' is on the stack of a member function, behind the return address: for the other convention it is the last argument, and
   at 0; a pascal function can have it as the first one */
static int near pascal THIS_STACK_OFFSET(SYMBOL function)
{
    TYPE result;
    TYPE type;
    struct Param far *param;
    int this_end;
    int is_pascal;
    register int size = 0;
    register int is_this;

    type = function->type;
    result = type->target;
    is_pascal = (byte) (type->mode & CONV_PASCAL);
    if (is_pascal && !(AS_CLASS(AS_MEMBER(function)->owner)->options & STO_PASCAL_THIS_FIRST))
        return 0;
    if ((result->kind == TK_MEMBER_PTR || result->kind == TK_STRUCT) && RETURNED_IN_MEMORY(result) && !is_pascal)
        size += SIZE_OF_VALUE(TK_FAR_PTR, 0);
    for (param = type->more.params; param; param = param->next) {
        TYPE param_type;

        is_this = 0;
        if (param->name && param->name->token == TOK_THIS) {
            if (!is_pascal)
                return size;
            is_this = 1;
        }
        param_type = param->type;
        size += SIZE_OF_VALUE(param_type->kind, param_type);
        if (is_this)
            this_end = size;
    }
    return size - this_end;
}

/* a symbol for a function that moves `this' by ADJUSTMENT and goes on with FUNCTION; its code is made behind the table */
static SYMBOL near pascal MAKE_ADJUST_THUNK(SYMBOL function, int adjustment, int hidden)
{
    SYMBOL symbol;
    struct AdjustThunk far *thunk;
    register int is_far = function->flags & SYMF_FAR;

    symbol = DECLARE_SYMBOL(NEW_HIDDEN_NAME(), GLOBAL_SCOPE, 0, SC_STATIC, is_far ? FAR_PURE_TYPE : NEAR_PURE_TYPE, -1,
                            SYMF_NAMELESS | SYMF_ADDRESSED | SYMF_IS_USED | is_far);
    thunk = HEAP_ALLOC(sizeof(struct AdjustThunk));
    thunk->adjustment = adjustment;
    thunk->function = function;
    thunk->symbol = symbol;
    thunk->hidden = hidden;
    if (is_far) {
        thunk->next = FAR_ADJUST_THUNKS;
        FAR_ADJUST_THUNKS = thunk;
    } else {
        thunk->next = NEAR_ADJUST_THUNKS;
        NEAR_ADJUST_THUNKS = thunk;
    }
    return symbol;
}

/* the code of these functions. With -V each table has a segment for them that the linker keeps only once, as the table */
static void near pascal EMIT_ADJUST_THUNKS(TYPE type, struct AdjustThunk far *thunks, int is_far)
{
    int segment = DEFAULT_CODE_SEGMENT;

    if (VTABLE_MODE == 3) {
        char far *name = LINKER_NAME(AS_CLASS(type)->vtable);

        STRING_APPEND(name, is_far ? (char near *) "$vsf" : (char near *) "$vsn");
        if (is_far)
            segment |= FAR_CODE;
        segment = DEFINE_COMMON_SEGMENT(COMMON_SEGMENTS++ + FIRST_COMMON_SEGMENT, segment, 2, KEEP_TEXT(name));
    }
    SELECT_SEGMENT(segment);
    do {
        struct AdjustThunk far *old;
        SYMBOL symbol = thunks->symbol;
        SYMBOL function = thunks->function;

        symbol->segment = segment;
        if (thunks->hidden) {
            int far_this = AS_CLASS(type)->flags & STF_FAR_THIS;

            EMIT_VIRTUAL_BASE_THUNK(symbol, function, thunks->adjustment, is_far, THIS_STACK_OFFSET(function), far_this);
        } else
            EMIT_THIS_ADJUST_THUNK(symbol, function, thunks->adjustment, is_far, THIS_STACK_OFFSET(function));
        old = thunks;
        thunks = thunks->next;
        HEAP_FREE(old);
    } while (thunks);
}

/* the addresses in VTABLE_SLOTS as data */
static void near pascal EMIT_VTABLE_SLOTS(void)
{
    struct VtableSlot far *slot;

    for (slot = VTABLE_SLOTS; slot < VTABLE_SLOTS_END; slot++) {
        register int adjustment = slot->adjustment;
        SYMBOL function = slot->function;

        if (adjustment > 0)
            adjustment = 0;
        if (AS_MEMBER(function)->flags & FNF_PURE)
            function = function->flags & SYMF_FAR ? FAR_PURE_ERROR : NEAR_PURE_ERROR;
        else {
            if (AS_MEMBER(function)->flags & FNF_INLINE)
                NEED_FUNCTION(function);
            if (adjustment)
                function = MAKE_ADJUST_THUNK(function, adjustment, slot->hidden);
        }
        function->flags |= SYMF_USED;
        EMIT_INITIALIZER_VALUE(MAKE_FUNCTION_NAME(function), 0);
    }
}

/* from SLOT on, every function is replaced by that of the most derived class of CLASS_PATH that has the same one. OFFSET is the
   place of the part of the object that the table is for */
static void near pascal APPLY_OVERRIDERS(struct VtableSlot far *slot, int offset)
{
    do {
        SYMBOL function = slot->function;
        NAME name = function->name;
        TYPE type = function->type;
        SYMBOL member;
        int flags = function->flags;
        struct ClassPath _ss *path = CLASS_PATH;

        do {
            member = FIND_MEMBER(name, path->type);
            if (member) {
                member = FIND_SAME_FUNCTION(member, type, flags, 0);
                if (member) {
                    slot->function = member;
                    slot->adjustment = path->offset - offset;
                    if (IN_VIRTUAL_BASE) {
                        TYPE owner = path->type;

                        if (AS_CLASS(owner)->bases->flags & BASE_HIDDEN_MEMBERS) {
                            struct VirtualBase far *base;

                            for (base = AS_CLASS(owner)->virtual_bases; base->type != OVERRIDDEN_BASE; base = base->next)
                                ;
                            if (base->flags & VBF_HIDDEN)
                                slot->hidden = 1;
                        }
                    }
                    break;
                }
            }
            path = path->base;
        } while (path);
        slot++;
    } while (slot < VTABLE_SLOTS_END);
}

static void near pascal OVERRIDE_IN_VIRTUAL_BASE(struct VtableSlot far *slots, TYPE part, int offset, struct ClassPath _ss *path);

/* adds the virtual functions that TYPE has and its first base does not have */
static void near pascal COLLECT_VIRTUALS(TYPE type, int offset, struct ClassPath _ss *path)
{
    SYMBOL member;
    struct VtableSlot far *first = VTABLE_SLOTS_END;

    for (member = AS_CLASS(type)->members; member; member = member->next) {
        if (member->storage != SC_MEMBER || member->type->kind != TK_FUNCTION)
            continue;
        if (AS_MEMBER(member)->virtual_index <= HIGHEST_INDEX)
            continue;
        if (AS_MEMBER(member)->flags & FNF_DISPATCHED)
            continue;
        VTABLE_SLOTS_END->function = member;
        VTABLE_SLOTS_END->adjustment = offset;
        VTABLE_SLOTS_END->hidden = 0;
        HIGHEST_INDEX = AS_MEMBER(member)->virtual_index;
        VTABLE_SLOTS_END++;
    }
    if (first != VTABLE_SLOTS_END) {
        if (IN_VIRTUAL_BASE) {
            OVERRIDE_IN_VIRTUAL_BASE(first, type, offset, path);
            return;
        }
        if (path)
            APPLY_OVERRIDERS(first, offset);
    }
}

/* all virtual functions of TYPE, those of its first base first */
static void near pascal COLLECT_INHERITED_VIRTUALS(TYPE type, int offset, struct ClassPath _ss *path)
{
    struct Base far *base;

    if (AS_CLASS(type)->vtable_size) {
        for (base = AS_CLASS(type)->bases; base; base = base->next) {
            if (base->flags & BASE_TABLE) {
                struct ClassPath here;

                here.type = type;
                here.offset = offset;
                here.derived = path;
                here.base = 0;
                if (path)
                    path->base = &here;
                else
                    CLASS_PATH = &here;
                COLLECT_INHERITED_VIRTUALS(base->type, offset, &here);
                if (path)
                    path->base = 0;
                else
                    CLASS_PATH = 0;
                break;
            }
        }
        COLLECT_VIRTUALS(type, offset, path);
    }
}

/* the part of the table for TYPE, which begins at OFFSET in the object. PATH: the classes that are derived from it */
static void near pascal EMIT_VTABLE_PART(TYPE type, int offset, struct ClassPath _ss *path)
{
    unsigned count;
    struct VtableSlot slots[MOST_ON_STACK];
    register int on_heap = 0;

    VTABLE_SLOTS = slots;
    if (_SP < STACK_LIMIT)
        REPORT_FATAL(MSG_OUT_OF_MEMORY);
    if ((count = (unsigned) AS_CLASS(type)->vtable_size >> 1) > MOST_ON_STACK) {        /* there are at most as many */
        on_heap = 1;
        VTABLE_SLOTS = HEAP_ALLOC(count * sizeof(struct VtableSlot));
    }
    VTABLE_SLOTS_END = VTABLE_SLOTS;
    HIGHEST_INDEX = 0;
    COLLECT_INHERITED_VIRTUALS(type, offset, path);
    EMIT_VTABLE_SLOTS();
    if (on_heap)
        HEAP_FREE(VTABLE_SLOTS);
}

/* the parts for TYPE and its bases, without the virtual ones. SHARED: the derived class has used that of TYPE for itself */
static void near pascal EMIT_BASE_VTABLES(TYPE type, int offset, struct ClassPath _ss *path, int shared)
{
    struct Base far *base;

    if (AS_CLASS(type)->vtable_size && !shared)
        EMIT_VTABLE_PART(type, offset, path);
    base = AS_CLASS(type)->bases;
    if (base) {
        struct ClassPath here;

        here.type = type;
        here.offset = offset;
        here.derived = path;
        here.base = 0;
        if (path)
            path->base = &here;
        else
            CLASS_PATH = &here;
        do {
            int flags;

            if (!((flags = base->flags) & BASE_VIRTUAL))
                EMIT_BASE_VTABLES(base->type, base->offset + offset, &here, flags & BASE_TABLE);
            base = base->next;
        } while (base);
        if (path)
            path->base = 0;
        else
            CLASS_PATH = 0;
    }
}

/* a virtual base can be overridden in every class on every way that leads to it: looks for the ways from TYPE, at OFFSET, down to the
   virtual base BASE. PART, PART_OFFSET and PART_PATH say for which part of it the slots are, DERIVED where TYPE was reached */
static void near pascal OVERRIDE_ALONG_PATHS(struct VtableSlot far *slots, TYPE type, int offset, TYPE base, TYPE part,
                                             int part_offset, struct ClassPath _ss *part_path, struct ClassPath _ss *derived)
{
    struct ClassPath here;
    struct Base far *entry;

    here.type = type;
    here.offset = offset;
    here.derived = derived;
    here.base = 0;
    if (derived)
        derived->base = &here;
    else
        CLASS_PATH = &here;
    OVERRIDDEN_BASE = base;
    for (entry = AS_CLASS(type)->bases; entry; entry = entry->next) {
        TYPE entry_type = entry->type;

        if (entry->flags & BASE_VIRTUAL && entry_type == base) {
            if (!part_path)
                APPLY_OVERRIDERS(slots, 0);
            else {
                register struct ClassPath _ss *first = part_path;

                for (;;) {
                    struct ClassPath _ss *next = first->derived;

                    if (!next)
                        break;
                    first = next;
                }
                here.base = first;
                first->derived = &here;
                APPLY_OVERRIDERS(slots, 0);
                here.base = 0;
                first->derived = 0;
            }
        } else {
            int entry_offset;

            if (entry->flags & BASE_VIRTUAL)
                entry_offset = VIRTUAL_BASE_OFFSET(VIRTUAL_BASES, entry_type) + COMPLETE_OFFSET;
            else
                entry_offset = entry->offset + offset;
            OVERRIDE_ALONG_PATHS(slots, entry_type, entry_offset, base, part, part_offset, part_path, &here);
        }
    }
    if (derived)
        derived->base = 0;
    else
        CLASS_PATH = 0;
}

/* the same from the whole class on, for the virtual base VIRTUAL_BASE. Places count from the beginning of this base */
static void near pascal OVERRIDE_IN_VIRTUAL_BASE(struct VtableSlot far *slots, TYPE part, int offset, struct ClassPath _ss *path)
{
    OVERRIDE_ALONG_PATHS(slots, VTABLE_CLASS, COMPLETE_OFFSET = -VIRTUAL_BASE->offset, VIRTUAL_BASE->type, part, offset, path, 0);
}

/* the parts for the virtual bases */
static void near pascal EMIT_VIRTUAL_BASE_VTABLES(TYPE type)
{
    struct VirtualBase far *base;

    VIRTUAL_BASES = base = AS_CLASS(type)->virtual_bases;
    VTABLE_CLASS = type;
    do {
        TYPE base_type = base->type;

        if (AS_CLASS(base_type)->vtable_size) {
            VIRTUAL_BASE = base;
            EMIT_BASE_VTABLES(base_type, 0, 0, 0);
        }
        base = base->next;
    } while (base);
}

/* for the functions of TYPE that are found by a number: their addresses, or the numbers */
static void near pascal EMIT_DISPATCHED(TYPE type, int addresses)
{
    SYMBOL member;
    EXPR value;
    TYPE pointer_type;

    for (member = AS_CLASS(type)->members; member; member = member->next) {
        if (member->storage != SC_MEMBER || member->type->kind != TK_FUNCTION)
            continue;
        if (!(AS_MEMBER(member)->flags & FNF_DISPATCHED))
            continue;
        if (!(AS_MEMBER(member)->flags & FNF_OVERRIDES))
            continue;
        member->flags |= SYMF_ADDRESSED | SYMF_USED;
        if (AS_MEMBER(member)->flags & FNF_INLINE)
            NEED_FUNCTION(member);
        if (addresses) {
            value = MAKE_NAME_NODE(EOP_SYMBOL, member);
            pointer_type = MAKE_POINTER_TYPE(value->type, 0, 0, DIST_FAR);
            value = MAKE_NODE(EOP_ADDR, pointer_type, value, 0);
        } else
            value = MAKE_INT_CONSTANT(BASIC_TYPES[TK_INT], (unsigned) AS_MEMBER(member)->virtual_index);
        EMIT_INITIALIZER_VALUE(value, 0);
    }
}

/* what stands before the table of a class with such functions, and _DDVTdispatch reads: the addresses, the numbers, how many there
   are, and the table of the next base that has some, or 0 */
static void near pascal EMIT_DISPATCH_TABLE(TYPE type)
{
    struct Base far *base;
    TYPE base_type;
    TYPE pointer_type;
    EXPR value;

    EMIT_DISPATCHED(type, 1);
    EMIT_DISPATCHED(type, 0);
    EMIT_INITIALIZER_VALUE(MAKE_INT_CONSTANT(BASIC_TYPES[TK_INT], AS_CLASS(type)->dispatched_functions), 0);
    base_type = type;
    do {
        base = AS_CLASS(base_type)->bases;
        if (!base)
            break;
        base_type = base->type;
    } while (!(AS_CLASS(base_type)->flags & STF_DISPATCHED));
    pointer_type = AS_CLASS(type)->flags & STF_FAR_OBJECT ? CHAR_FAR_POINTER : CHAR_NEAR_POINTER;
    if (base) {
        if (!AS_CLASS(base_type)->vtable) {
            DECLARE_VTABLE(base_type);
            AS_CLASS(base_type)->vtable->flags |= SYMF_USED;
        }
        value = DECAY_TO_POINTER(MAKE_SYMBOL_NODE(AS_CLASS(base_type)->vtable));
        value->left.expr->right.offset = VTABLE_SIZE(base_type);
        EMIT_INITIALIZER_VALUE(CONVERT_EXPR_TO_TYPE(value, pointer_type), 0);
    } else
        EMIT_INITIALIZER_VALUE(MAKE_INT_CONSTANT(pointer_type, 0), 0);
}

/* the tables of VTABLE_CLASSES */
static void near pascal EMIT_USED_VTABLES(void)
{
    while (VTABLE_CLASSES) {
        TYPE type;
        struct WaitingTable far *entry;
        SYMBOL symbol;
        register int segment;

        entry = VTABLE_CLASSES;
        VTABLE_CLASSES = entry->next;
        type = MEMBER_OWNER(entry->symbol);
        symbol = AS_CLASS(type)->vtable;
        segment = DATA_SEGMENT;
        if (AS_CLASS(type)->flags & STF_FAR_OBJECT) {
            if (!FAR_VTABLE_SEGMENT) {
                if (*VTABLE_SEGMENT_OPTION != '*' || *VTABLE_CLASS_OPTION != '*') {
                    char far *name;
                    char far *class_name;

                    name = COPY_TEXT(VTABLE_SEGMENT_OPTION);
                    RTL_STRUPR(name);
                    class_name = COPY_TEXT(VTABLE_CLASS_OPTION);
                    RTL_STRUPR(class_name);
                    FAR_VTABLE_SEGMENT = DEFINE_SEGMENT(2, name, 0, class_name);
                } else if (OPTION_OVERLAY_CODE)
                    FAR_VTABLE_SEGMENT = DEFINE_FAR_SEGMENT(0);
                else
                    FAR_VTABLE_SEGMENT = DEFAULT_CODE_SEGMENT;
            }
            segment = FAR_VTABLE_SEGMENT;
        }
        if (VTABLE_MODE == 3 && symbol->segment == -1) {
            segment = DEFINE_COMMON_SEGMENT(COMMON_SEGMENTS + FIRST_COMMON_SEGMENT, segment, 2, KEEP_TEXT(LINKER_NAME(symbol)));
            symbol->flags |= SYMF_COMMON;
            symbol->value = COMMON_SEGMENTS++;
        }
        symbol->segment = segment;
        SELECT_SEGMENT(segment);
        if (OPTION_ALIGN)
            ALIGN_SEGMENT(KIND_SIZES[TK_SHORT].align);
        PLACE_SYMBOL(symbol);
        NEAR_ADJUST_THUNKS = FAR_ADJUST_THUNKS = 0;
        if (AS_CLASS(type)->flags & STF_DISPATCHED)
            EMIT_DISPATCH_TABLE(type);
        IN_VIRTUAL_BASE = 0;
        EMIT_BASE_VTABLES(type, 0, 0, 0);
        if (AS_CLASS(type)->flags & STF_VIRTUAL_BASES) {
            IN_VIRTUAL_BASE = 1;
            EMIT_VIRTUAL_BASE_VTABLES(type);
        }
        if (NEAR_ADJUST_THUNKS)
            EMIT_ADJUST_THUNKS(type, NEAR_ADJUST_THUNKS, 0);
        if (FAR_ADJUST_THUNKS)
            EMIT_ADJUST_THUNKS(type, FAR_ADJUST_THUNKS, 1);
    }
}

/* FUNCTION is inline, or the compiler makes it, and something needs its code: a call that is not expanded, its address, a table */
void far pascal NEED_FUNCTION(SYMBOL function)
{
    unsigned far *flags;
    unsigned long body;
    struct NeededFunction far *entry;
    unsigned old_flags;

    if (READING_INLINE_BODY)
        return;
    if (function->storage == SC_MEMBER) {
        flags = &AS_MEMBER(function)->flags;
        body = AS_MEMBER(function)->more.body;
    } else {
        SYMBOL source = function;

        flags = &AS_FUNCTION(source)->flags;
        if (AS_FUNCTION(source)->flags & FNF_FROM_TEMPLATE)
            source = ((struct Expansion far *) AS_FUNCTION(source)->body)->template;
        body = AS_FUNCTION(source)->body;
    }
    old_flags = *flags;
    if (!(old_flags & FNF_INLINE) || old_flags & FNF_HAS_CODE)
        return;
    if (!body && !(old_flags & FNF_HIDDEN)) {          /* it has no body up to now */
        *flags &= ~FNF_INLINE;
        return;
    }
    *flags |= FNF_HAS_CODE;
    if (VTABLE_MODE == 3 && (!MODEL_FAR_CODE || function->flags & SYMF_FAR)) {
        int segment;
        int kind = DEFAULT_CODE_SEGMENT;

        if (function->flags & SYMF_FAR)
            kind |= FAR_CODE;
        segment = DEFINE_COMMON_SEGMENT(COMMON_SEGMENTS + FIRST_COMMON_SEGMENT, kind, 2, KEEP_TEXT(LINKER_NAME(function)));
        function->flags |= SYMF_COMMON;
        function->segment = segment;
        function->value = COMMON_SEGMENTS++;
    }
    entry = KEEP_ALLOC(sizeof(struct NeededFunction), KEEP_NEEDED_FUNCTION);
    entry->next = 0;
    entry->function = function;
    if (NEEDED_FUNCTIONS.last)
        NEEDED_FUNCTIONS.last->next = entry;
    else
        NEEDED_FUNCTIONS.first = entry;
    NEEDED_FUNCTIONS.last = entry;
}

/* the code of NEEDED_FUNCTIONS */
static void near pascal COMPILE_NEEDED_FUNCTIONS(void)
{
    char far *message_file = MESSAGE_FILE;
    int line = CURRENT_LINE;

    while (NEEDED_FUNCTIONS.first) {
        struct NeededFunction far *entry;
        SYMBOL function;
        unsigned long body;
        struct Expansion far *expansion;

        entry = NEEDED_FUNCTIONS.first;
        NEEDED_FUNCTIONS.first = entry->next;
        if (!NEEDED_FUNCTIONS.first)
            NEEDED_FUNCTIONS.last = NEEDED_FUNCTIONS.first;
        function = entry->function;
        RTL_MEMSET(&FUNCTION_STATE, 0, sizeof FUNCTION_STATE);
        if (function->segment == 0 || function->segment == -1)
            function->segment = DEFAULT_CODE_SEGMENT;
        expansion = 0;
        if (function->storage == SC_MEMBER && AS_MEMBER(function)->flags & FNF_HIDDEN)
            body = 0;
        else {
            if (function->storage == SC_MEMBER) {
                body = AS_MEMBER(function)->more.body;
                if (AS_MEMBER(function)->flags & FNF_ARGSUSED)
                    ARGSUSED_PENDING = 1;
            } else {
                SYMBOL source = function;

                if (AS_FUNCTION(source)->flags & FNF_FROM_TEMPLATE) {
                    expansion = (struct Expansion far *) AS_FUNCTION(source)->body;
                    source = expansion->template;
                }
                body = AS_FUNCTION(source)->body;
                if (AS_FUNCTION(function)->flags & FNF_ARGSUSED)
                    ARGSUSED_PENDING = 1;
            }
            REPLAY_TOKENS(BODY_STREAM, body);
            FUNCTION_STATE.file = DECLARATION_FILE;
            FUNCTION_STATE.line = DECLARATION_LINE;
            FUNCTION_STATE.position = DECLARATION_POSITION;
        }
        FUNCTION_SCOPE = ENTER_SCOPE(SCOPE_FUNCTION, CURRENT_SCOPE);
        ENTER_FUNCTION(1, function, function->type->more.params);
        if (expansion)
            DECLARE_TEMPLATE_NAMES(expansion, AS_FUNCTION(expansion->template)->templates);
        if (body)
            READ_FUNCTION_BODY();
        else {
            EXPR value = MAKE_BODY(function, 0);

            value = SIMPLIFY_EXPRESSION(value);
            MARK_USES(value);
            value = SIMPLIFY_HOOK(value);
            APPEND_BLOCK(NEW_RETURN_BLOCK(value, 0, 0, 0, 0));
            LEAVE_FUNCTION(1);
            SCRATCH_COUNT ? RESET_SCRATCH() : (void) 0;
        }
    }
    MESSAGE_FILE = message_file;
    MESSAGE_LINE = CURRENT_LINE = line;
}

/* begins a function of the compiler without arguments and result */
static SYMBOL near pascal BEGIN_STARTUP_FUNCTION(char near *name)
{
    SYMBOL function;

    CODE_SEGMENT = DEFAULT_CODE_SEGMENT;
    function = DECLARE_SYMBOL(NAME_OF(name), GLOBAL_SCOPE, 0, SC_STATIC, MAKE_FUNCTION_TYPE(BASIC_TYPES[TK_VOID], 0, 0, 0), CODE_SEGMENT,
                              SYMF_NAMELESS | SYMF_ADDRESSED | SYMF_IS_USED);
    if (MODEL_FAR_CODE)
        function->flags |= SYMF_FAR;
    AS_FUNCTION(function)->language = LINKAGE_CPP;
    TOKEN.file = 0;
    TOKEN.line = 0;
    FUNCTION_STATE.file = FUNCTION_STATE.line = 0;
    FUNCTION_STATE.position = 0;
    FUNCTION_SCOPE = ENTER_SCOPE(SCOPE_FUNCTION, CURRENT_SCOPE);
    ENTER_FUNCTION(1, function, 0);
    return function;
}

/* a copy of a parameter without its name and default value */
static struct Param far *near pascal COPY_PARAMETER(struct Param far *param)
{
    struct Param far *copy = KEEP_ALLOC(sizeof(struct Param), KEEP_PARAM);

    copy->wC = 0xFF;
    copy->wD = 0xFF;
    copy->next = 0;
    copy->type = param->type;
    copy->name = param->name;
    copy->qualifiers = param->qualifiers;
    return copy;
}

/* _vector_new_ and the others can only call a constructor without arguments. For one whose arguments have default values this gives
   another one that calls it; it is made only once */
SYMBOL far pascal MAKE_DEFAULT_CONSTRUCTOR(SYMBOL constructor)
{
    TYPE type;
    struct Param far *this_param;
    struct Param far *param;
    SYMBOL symbol;
    TYPE new_type;
    struct Param far *new_this;
    struct Param far *new_param;
    struct DefaultConstructor far *entry;

    for (entry = DEFAULT_CONSTRUCTORS; entry; entry = entry->next)
        if (entry->constructor == constructor)
            return entry->made;
    type = constructor->type;
    this_param = type->more.params;
    param = this_param->next;
    new_param = 0;
    if (param && param->qualifiers & PARAM_HIDDEN)
        new_param = COPY_PARAMETER(param);
    new_this = COPY_PARAMETER(this_param);
    new_this->next = new_param;
    new_type = NEW_FUNCTION_TYPE(type->target, new_this, type->mode, type->attributes);
    symbol = KEEP_ALLOC(sizeof(struct MemberSymbol), KEEP_SYMBOL);
    symbol->storage = SC_MEMBER;
    symbol->type = new_type;
    symbol->name = constructor->name;
    SYMBOL_SPACE(symbol) = 0;
    symbol->flags = SYMF_USED | SYMF_WARNED | constructor->flags & SYMF_FAR;
    symbol->segment = DEFAULT_CODE_SEGMENT;
    AS_MEMBER(symbol)->flags = 0;
    AS_MEMBER(symbol)->owner = AS_MEMBER(constructor)->owner;
    AS_MEMBER(symbol)->overloaded = 0;
    AS_MEMBER(symbol)->kind = FK_CONSTRUCTOR;
    entry = HEAP_ALLOC(sizeof(struct DefaultConstructor));
    entry->made = symbol;
    entry->constructor = constructor;
    entry->next = DEFAULT_CONSTRUCTORS;
    DEFAULT_CONSTRUCTORS = entry;
    return symbol;
}

/* the code of DEFAULT_CONSTRUCTORS */
static void near pascal COMPILE_DEFAULT_CONSTRUCTORS(void)
{
    while (DEFAULT_CONSTRUCTORS) {
        SYMBOL function = DEFAULT_CONSTRUCTORS->made;
        EXPR value;
        SYMBOL this_symbol;
        struct DefaultConstructor far *entry;

        RTL_MEMSET(&FUNCTION_STATE, 0, sizeof FUNCTION_STATE);
        function->flags |= SYMF_ASSIGNED;
        FUNCTION_STATE.file = TOKEN.file;
        FUNCTION_STATE.line = TOKEN.line;
        FUNCTION_STATE.position = 0;
        FUNCTION_SCOPE = ENTER_SCOPE(SCOPE_FUNCTION, CURRENT_SCOPE);
        ENTER_FUNCTION(1, function, function->type->more.params);
        this_symbol = FIND_LOCAL_SYMBOL(THIS_NAME, 0);
        value = MAKE_SYMBOL_NODE(this_symbol);
        value = ACCESS_MEMBER(value, 0, DEFAULT_CONSTRUCTORS->constructor);
        value = BUILD_CPP_CALL(value, 0);
        value = SIMPLIFY_EXPRESSION(value);
        MARK_USES(value);
        value = SIMPLIFY_HOOK(value);
        APPEND_BLOCK(NEW_RETURN_BLOCK(value, 0, 0, 0, 0));
        LEAVE_FUNCTION(1);
        SCRATCH_COUNT ? RESET_SCRATCH() : (void) 0;
        entry = DEFAULT_CONSTRUCTORS;
        DEFAULT_CONSTRUCTORS = entry->next;
        HEAP_FREE(entry);
    }
}

/* _STCON_ */
static void near pascal BUILD_STATIC_CONSTRUCTORS(void)
{
    if (FILE_INITIALIZERS.first) {
        ADD_STARTUP_FUNCTION(BEGIN_STARTUP_FUNCTION("_STCON_"), INIT_PRIORITY);
        FUNCTION_STATE.made_by_compiler = 1;
        do {
            struct FileInitializer far *entry;
            EXPR value;

            entry = FILE_INITIALIZERS.first;
            FILE_INITIALIZERS.first = entry->next;
            if (!FILE_INITIALIZERS.first)
                FILE_INITIALIZERS.last = FILE_INITIALIZERS.first;
            value = UNPACK_EXPR(entry->value);
            MARK_USES(value);
            value = DROP_UNUSED_VALUE(value);
            value = SIMPLIFY_HOOK(value);
            APPEND_BLOCK(NEW_EXPRESSION_BLOCK(value, 0, 0, 0, 0));
            HEAP_FREE(entry);
        } while (FILE_INITIALIZERS.first);
        if (FUNCTION_STATE.destructions)
            DESTROY_OBJECTS(FUNCTION_STATE.destructions, 0, 0);
        FUNCTION_STATE.made_by_compiler = 0;
        LEAVE_FUNCTION(1);
    }
}

/* _STDES_ */
static void near pascal BUILD_STATIC_DESTRUCTORS(void)
{
    if (FILE_DESTRUCTORS) {
        ADD_EXIT_FUNCTION(BEGIN_STARTUP_FUNCTION("_STDES_"), INIT_PRIORITY);
        FUNCTION_STATE.made_by_compiler = 1;
        do {
            struct Destruction far *list = FILE_DESTRUCTORS;

            FILE_DESTRUCTORS = 0;
            DESTROY_OBJECTS(list, 0, 0);
        } while (FILE_DESTRUCTORS);
        if (FUNCTION_STATE.destructions)
            DESTROY_OBJECTS(FUNCTION_STATE.destructions, 0, 0);
        FUNCTION_STATE.made_by_compiler = 0;
        LEAVE_FUNCTION(1);
    }
}

/* the code of THUNKS; they stay in the list, for the next pointer to the same function */
static void near pascal EMIT_VIRTUAL_THUNKS(void)
{
    struct Thunk far *thunk;
    SYMBOL symbol;

    for (thunk = THUNKS; thunk; thunk = thunk->next) {
        symbol = thunk->symbol;
        if (!(symbol->flags & SYMF_ASSIGNED)) {
            SELECT_SEGMENT(symbol->segment);
            symbol->type = BASIC_TYPES[TK_VOID];
            PLACE_SYMBOL(symbol);
            EMIT_VIRTUAL_CALL_THUNK(thunk->vtable_pointer, thunk->virtual_index - 1, thunk->this_offset, thunk->far_this, thunk->far_object, thunk->is_far);
            symbol->flags |= SYMF_ASSIGNED;
        }
    }
}

/* a pointer to a virtual function is the address of a function that finds the right one in the table of the object. Functions with
   the same place in the table share it */
SYMBOL far pascal MAKE_VIRTUAL_THUNK(SYMBOL function)
{
    TYPE type = AS_MEMBER(function)->owner;
    SYMBOL member;
    struct Thunk far *thunk;
    SYMBOL symbol;
    TYPE thunk_type;
    int this_offset;
    byte far_this;
    byte far_object;
    byte is_far;
    register int vtable_pointer;
    register int virtual_index;
    int flags;
    int segment;

    member = FIND_VTABLE_POINTER(type);
    vtable_pointer = member->value;
    virtual_index = AS_MEMBER(function)->virtual_index;
    this_offset = THIS_STACK_OFFSET(function);
    far_this = (AS_CLASS(type)->flags & STF_FAR_THIS) != 0;
    far_object = (AS_CLASS(type)->flags & STF_FAR_OBJECT) != 0;
    is_far = (function->flags & SYMF_FAR) != 0;
    for (thunk = THUNKS; thunk; thunk = thunk->next)
        if (thunk->vtable_pointer == vtable_pointer && thunk->virtual_index == virtual_index && thunk->this_offset == this_offset &&
            thunk->far_this == far_this && thunk->far_object == far_object && thunk->is_far == is_far)
            return thunk->symbol;
    if (is_far) {
        thunk_type = FAR_PURE_TYPE;
        flags = SYMF_FAR;
    } else {
        thunk_type = NEAR_PURE_TYPE;
        flags = SYMF_IN_NEAR_SEGMENT;
    }
    symbol = DECLARE_SYMBOL(THUNK_NAME, GLOBAL_SCOPE, 0, SC_STATIC, thunk_type, -1, SYMF_NAMELESS | SYMF_USED | SYMF_WARNED | flags);
    thunk = HEAP_ALLOC(sizeof(struct Thunk));
    thunk->vtable_pointer = vtable_pointer;
    thunk->virtual_index = virtual_index;
    thunk->this_offset = this_offset;
    thunk->far_this = far_this;
    thunk->far_object = far_object;
    thunk->is_far = is_far;
    thunk->symbol = symbol;
    thunk->next = THUNKS;
    THUNKS = thunk;
    segment = DEFAULT_CODE_SEGMENT;
    if (VTABLE_MODE == 3) {
        if (is_far)
            segment |= FAR_CODE;
        segment = DEFINE_COMMON_SEGMENT(COMMON_SEGMENTS++ + FIRST_COMMON_SEGMENT, segment, 2, KEEP_TEXT(LINKER_NAME(symbol)));
        symbol->flags |= SYMF_COMMON;
    }
    symbol->segment = segment;
    return symbol;
}

/* at the end of the source file */
void far pascal FINISH_CPP_FILE(void)
{
    if (!ERROR_COUNT) {
        CURRENT_FILE = -1;
        COMPILE_NEEDED_FUNCTIONS();
        EXPAND_WAITING_TEMPLATES();
        BUILD_STATIC_CONSTRUCTORS();
        BUILD_STATIC_DESTRUCTORS();
        FAR_VTABLE_SEGMENT = 0;
        do {
            SCRATCH_COUNT ? RESET_SCRATCH() : (void) 0;
            COMPILE_NEEDED_FUNCTIONS();
            COMPILE_DEFAULT_CONSTRUCTORS();
            EMIT_VIRTUAL_THUNKS();
            EMIT_USED_VTABLES();
            EXPAND_WAITING_TEMPLATES();
        } while (NEEDED_FUNCTIONS.first || VTABLE_CLASSES || DEFAULT_CONSTRUCTORS);
    }
}
