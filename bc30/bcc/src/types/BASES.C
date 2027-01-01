/* opts: -b- */
/* in BCC: 30 at 0D7B */
/* in the IDE: 157 at 0E24 */
/* BASES.C: how a class has another one as a base, and what a class means for the size and the end of its objects. */
#define BASES_C
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "MSG.H"
#include "TYPES.H"
#include "CLASSES.H"
#include "CPPTYPE.C"

extern int PROMOTED_KINDS[];            /* by kind: what a small integer becomes as an argument, or 0 */
struct TemplateParamType { int kind, debug_id; SYMBOL name; };

#define MSG_NOT_A_BASE  0x13B

/* in TYPES.C */
extern int BASE_IS_PUBLIC;              /* set by COUNT_BASES, as the next one: how the base was found */
extern int BASE_IS_VIRTUAL;
extern int FOUND_OFFSET;
extern int VIRTUAL_PLACE;               /* set by FIND_OFFSET: 1 + the offset of the pointer to a virtual base, or 0 */

/* how many different objects of the class BASE are in an object of DERIVED; 2 means two or more. IS_PUBLIC and IS_VIRTUAL: of the way to DERIVED. */
static unsigned near pascal COUNT_BASES(TYPE derived, TYPE base, int is_public, int is_virtual)
{
    unsigned count;
    int all_public, all_virtual;
    struct Base far *entry;
    TYPE type;
    int now_public, now_virtual;
    unsigned found;

    BASE_IS_PUBLIC = BASE_IS_VIRTUAL = 0;
    count = 0;
    all_public = all_virtual = 0;
    for (entry = AS_CLASS(derived)->bases; entry; entry = entry->next) {
        if (entry->flags & BASE_UNREACHABLE) continue;
        type = entry->type;
        now_public = (entry->flags & BASE_PUBLIC ? 1 : 0) & is_public;
        now_virtual = (entry->flags & BASE_VIRTUAL ? 1 : 0) | is_virtual;
        if (type != base) {
            found = COUNT_BASES(type, base, now_public, now_virtual);
            if (!found) continue;
            if (found >= 2) return found;
            now_public = BASE_IS_PUBLIC; now_virtual = BASE_IS_VIRTUAL;
        }
        if (count++) {
            if (!(all_virtual & now_virtual)) return count;
            count--;
        }
        all_public |= now_public; all_virtual |= now_virtual;
    }
    if (count) { BASE_IS_PUBLIC = all_public; BASE_IS_VIRTUAL = all_virtual; }
    return count;
}

int far pascal IS_DERIVED_FROM(TYPE derived, TYPE base, int public_only)
{
    register unsigned count;
    if (base->kind != TK_STRUCT || derived->kind != TK_STRUCT) return 0;
    if (base == derived) return 1;
    count = COUNT_BASES(derived, base, 1, 0);
    if (!count) return 0;
    if (public_only) {
        if (count > 1) return 0;
        if (BASE_IS_PUBLIC) return 1;
        return 0;
    }
    return 1;
}

int far pascal IS_ACCESSIBLE_BASE(TYPE derived, TYPE base)
{
    struct Base far *entry;
    if (base->kind != TK_STRUCT || derived->kind != TK_STRUCT) return 0;
    if (base == derived) return 1;
    if (COUNT_BASES(derived, base, 1, 0) != 1) return 0;
    if (BASE_IS_PUBLIC) return 1;
    if (LOOKUP_CLASS == base) return 1;
    if (IS_FRIEND_OF(base)) return 1;
    if (LOOKUP_CLASS == derived || IS_FRIEND_OF(derived))
        for (entry = AS_CLASS(derived)->bases; entry; entry = entry->next) {
            if (entry->flags & BASE_UNREACHABLE) continue;
            if (entry->type == base) return 1;
            if (COUNT_BASES(entry->type, base, 1, 0) == 1 && BASE_IS_PUBLIC) return 1;
        }
    return 0;
}

int far pascal IS_ONE_BASE(TYPE derived, TYPE base)
{
    return COUNT_BASES(derived, base, 0, 0) == 1 ? 1 : 0;
}

/* where BASE is in DERIVED, which begins at START; the result goes to VIRTUAL_PLACE and FOUND_OFFSET */
static int near pascal FIND_OFFSET(TYPE derived, TYPE base, int start, int direct_only)
{
    struct Base far *entry;
    TYPE type;
    int offset, is_virtual;
    for (entry = AS_CLASS(derived)->bases; entry; entry = entry->next) {
        offset = entry->offset + start;
        type = entry->type;
        is_virtual = entry->flags & BASE_VIRTUAL ? 1 : 0;
        if (direct_only && is_virtual) continue;
        if (type == base) {
            if (is_virtual) { VIRTUAL_PLACE = offset + 1; FOUND_OFFSET = 0; }
            else FOUND_OFFSET = offset;
            return 1;
        }
        if (is_virtual) {
            if (FIND_OFFSET(type, base, 0, 1)) {
                VIRTUAL_PLACE = offset + 1;
                return 1;
            }
        } else if (FIND_OFFSET(type, base, offset, direct_only)) return 1;
    }
    return 0;
}

int far pascal BASE_OFFSET(TYPE derived, TYPE base, int _ss *virtual_offset)
{
    if (derived == base) return 0;
    VIRTUAL_PLACE = 0;
    if (!FIND_OFFSET(derived, base, 0, 0)) {
        REPORT_ERROR(MSG_NOT_A_BASE, (char far *) SPELL_STRUCT(base), (char far *) SPELL_STRUCT(derived));
        return -1;
    }
    *virtual_offset = VIRTUAL_PLACE;
    return FOUND_OFFSET;
}

/* -- what the class of an object means for it -- */

int far pascal NEEDS_DESTRUCTOR(TYPE type)
{
    while (type->kind == TK_ARRAY) type = type->target;
    return type->kind == TK_STRUCT && AS_STRUCT(type)->flags & STF_DESTRUCTOR ? 1 : 0;
}

int far pascal SIZE_OF_VALUE(int kind, TYPE type)
{
    if (kind == TK_ENUM) kind = AS_ENUM(type)->base->kind;
    if (PROMOTED_KINDS[kind]) kind = PROMOTED_KINDS[kind];
    return kind == TK_STRUCT ? AS_STRUCT(type)->size : KIND_SIZES[kind].size;
}

TYPE far pascal MAKE_TEMPLATE_PARAM_TYPE(SYMBOL name)
{
    TYPE type;
    type = KEEP_ALLOC(RECORD_SIZES[TK_TEMPLATE_PARAM], KEEP_TYPE);
    type->kind = TK_TEMPLATE_PARAM;
    ((struct TemplateParamType far *) type)->name = name;
    return type;
}

/* six bytes for each function, and what stands before them */
int far pascal VTABLE_SIZE(TYPE type)
{
    int size = 0;

    if (!(AS_CLASS(type)->flags & STF_DISPATCHED)) return size;
    size += (int) (AS_CLASS(type)->dispatched_functions * 6);
    size += 2;
    size += 2;
    if (AS_CLASS(type)->flags & STF_FAR_OBJECT) size += 2;
    return size;
}
