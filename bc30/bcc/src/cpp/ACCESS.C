/* in BCC: 43 at 0000 */
/* in the IDE: 172 at 0000 */
/* ACCESS.C: friends, looking for a member in a class and its bases, the list of the virtual bases, and whether private: and protected:
   allow the use of a member. */
#define ACCESS_C
#include "TREES.H"
#include "CPP.H"
#include "MEMORY.H"
#include "TOKEN.H"
#include "CLASSES.H"

int LOOKUP_FAILED;                      /* looking for a name ended with an error, which has been reported */
struct FriendFunction far *FRIEND_FUNCTIONS;
static SYMBOL FIRST_FOUND, SECOND_FOUND;        /* set with LOOKUP_FAILED: the two members with the name */
static struct VirtualBase far *VIRTUAL_BASES, far *LAST_VIRTUAL_BASE;   /* the list that is being made */
static int HAS_HIDDEN;
static SYMBOL WANTED_MEMBER;            /* for FIND_ACCESS: the member, its class, and the access that it has there */
static TYPE WANTED_CLASS;
static int WANTED_ACCESS;

#define VTABLE_POINTER_NAME KEYWORDS[TOK_VIRTUAL]       /* no name of a program can be the same */

/* the member that points to the table of the virtual functions, which is in the class or in the first base that has one */
SYMBOL far pascal FIND_VTABLE_POINTER(TYPE type)
{
    SYMBOL symbol;
    for (;;) {
        symbol = FIND_MEMBER(VTABLE_POINTER_NAME, type);
        if (symbol) return symbol;
        type = AS_CLASS(type)->bases->type;
    }
}

void far pascal ADD_FRIEND_FUNCTION(TYPE type, SYMBOL function)
{
    struct ClassList far *entry;
    struct FriendFunction far *friend_function;
    entry = KEEP_ALLOC(sizeof(struct ClassList), KEEP_CLASS_LIST);
    entry->type = type;
    for (friend_function = FRIEND_FUNCTIONS; friend_function; friend_function = friend_function->next)
        if (friend_function->function == function) {
            entry->next = friend_function->classes;
            friend_function->classes = entry;
            goto known;
        }
    friend_function = KEEP_ALLOC(sizeof(struct FriendFunction), KEEP_FRIEND_FUNCTION);
    friend_function->function = function;
    friend_function->classes = entry;
    friend_function->next = FRIEND_FUNCTIONS;
    FRIEND_FUNCTIONS = friend_function;
known:
    if (function == FUNCTION_STATE.symbol) FRIEND_CLASSES = entry;
}

void far pascal ADD_FRIEND_CLASS(TYPE type, TYPE its_friend)
{
    struct ClassList far *entry;
    entry = KEEP_ALLOC(sizeof(struct ClassList), KEEP_CLASS_LIST);
    entry->type = its_friend;
    entry->next = AS_CLASS(type)->friends;
    AS_CLASS(type)->friends = entry;
}

/* whether the function that is being read, its class, or a class that is being read is a friend of TYPE */
int far pascal IS_FRIEND_OF(TYPE type)
{
    struct ClassList far *entry;
    TYPE reading;
    SCOPE scope;
    for (entry = FRIEND_CLASSES; entry; entry = entry->next)
        if (entry->type == type) return 1;
    if (LOOKUP_CLASS)
        for (entry = AS_CLASS(type)->friends; entry; entry = entry->next)
            if (entry->type == LOOKUP_CLASS) return 1;
    if (READING_MEMBERS) {
        reading = CLASS_BEING_DEFINED;
        if (reading == LOOKUP_CLASS) return 0;
        for (;;) {
            for (entry = AS_CLASS(type)->friends; entry; entry = entry->next)
                if (entry->type == reading) return 1;
            scope = AS_CLASS(reading)->scope->outer;
            if (!scope || scope->kind != SCOPE_CLASS) break;
            reading = scope->type;
        }
    }
    return 0;
}

SYMBOL far pascal FIND_CONVERSION(TYPE result, TYPE type)
{
    SYMBOL function;
    for (function = FIND_MEMBER(CONVERSION_NAME, type); function; function = AS_MEMBER(function)->overloaded)
        if (function->type->target == result) break;
    return function;
}

/* a name that is only known inside its class: as the arguments of its template */
SYMBOL far pascal IF_INSIDE_CLASS(SYMBOL symbol)
{
    SCOPE scope;
    TYPE type;
    type = AS_MEMBER(symbol)->owner;
    for (scope = CURRENT_SCOPE; scope; scope = scope->outer)
        if (scope->kind == SCOPE_CLASS && scope->type == type) return symbol;
    for (scope = LOOKUP_SCOPE; scope; scope = scope->outer)
        if (scope->kind == SCOPE_CLASS && scope->type == type) return symbol;
    return 0;
}

/* A member of TYPE or of one of its bases. *VIRTUAL_BASE: the virtual base through which it is reached, or 0. When two different ones
   are found and neither hides the other, LOOKUP_FAILED is set. */
static SYMBOL near pascal FIND_IN_CLASS(NAME name, TYPE type, byte space, register TYPE _ss *virtual_base)
{
    struct Base far *entry;
    SCOPE scope;
    SYMBOL found;
    TYPE found_base;
    SYMBOL other;
    TYPE other_base;
    TYPE derived, base;
    int number;
    *virtual_base = 0;
    scope = AS_CLASS(type)->scope;
    if (!scope) return 0;
    number = scope->names.number;
    for (found = name->symbols; found; found = NEXT_IN_SCOPE(found)) {
        if (found->scope_number != number) continue;
        if (SYMBOL_SPACE(found) == space || SYMBOL_SPACE(found) == SPACE_TAG && space == 0) {
            if (found->storage != SC_MEMBER && AS_MEMBER(found)->flags & FNF_TEMPLATE_NAME) found = IF_INSIDE_CLASS(found);
            return found;
        }
    }
    for (entry = AS_CLASS(type)->bases; entry; entry = entry->next) {
        if (entry->flags & BASE_UNREACHABLE) continue;
        other = FIND_IN_CLASS(name, entry->type, space, &other_base);
        if (!other) {
            if (!LOOKUP_FAILED) continue;
            return other;
        }
        if (!other_base && entry->flags & BASE_VIRTUAL) other_base = entry->type;
        if (!found) {
            found = other;
            found_base = other_base;
            continue;
        }
        if (found_base == other_base) {
            if (found_base && found == other) continue;
            goto ambiguous;
        }
        if (found_base) {
            derived = AS_MEMBER(other)->owner;
            base = AS_MEMBER(found)->owner;
            if (derived != base && IS_DERIVED_FROM(derived, base, 0)) {
                found = other;
                found_base = other_base;
                continue;
            }
        }
        else {
            derived = AS_MEMBER(found)->owner;
            base = AS_MEMBER(other)->owner;
            if (derived != base && IS_DERIVED_FROM(derived, base, 0)) continue;
        }
    ambiguous:
        LOOKUP_FAILED = 1;
        FIRST_FOUND = found;
        SECOND_FOUND = other;
        return found;
    }
    *virtual_base = found_base;
    return found;
}

SYMBOL far pascal FIND_CLASS_MEMBER(NAME name, byte space, TYPE type, int report)
{
    SYMBOL symbol;
    TYPE virtual_base;
    virtual_base = 0;
    LOOKUP_FAILED = 0;
    symbol = FIND_IN_CLASS(name, type, space, &virtual_base);
    if (LOOKUP_FAILED) {
        if (report) REPORT_ERROR(MSG_MEMBER_AMBIGUOUS, (char far *) SPELL_QUALIFIED(FIRST_FOUND), (char far *) SPELL_QUALIFIED(SECOND_FOUND));
    }
    else if (symbol && symbol->storage != SC_MEMBER) CHECK_ACCESS(symbol, LOOKUP_CLASS);
    return symbol;
}

/* adds those of TYPE, first those of its bases; IN_BASE: TYPE is a base of the class whose list is made */
static void near pascal ADD_VIRTUAL_BASES(TYPE type, int in_base)
{
    struct Base far *base;
    TYPE base_type;
    struct VirtualBase far *entry;
    int is_virtual;
    for (base = AS_CLASS(type)->bases; base; base = base->next) {
        base_type = base->type;
        is_virtual = base->flags & BASE_VIRTUAL ? 1 : 0;
        if (AS_CLASS(base_type)->flags & STF_VIRTUAL_BASES) ADD_VIRTUAL_BASES(base_type, is_virtual | in_base);
        if (!is_virtual) continue;
        for (entry = VIRTUAL_BASES; entry; entry = entry->next)
            if (entry->type == base_type) {
                if (!in_base) entry->flags &= ~VBF_DIRECT;
                entry->flags |= base->flags & VBF_HIDDEN;
                goto next;
            }
        entry = KEEP_ALLOC(sizeof(struct VirtualBase), KEEP_BASE);
        if (VIRTUAL_BASES) LAST_VIRTUAL_BASE->next = entry;
        else VIRTUAL_BASES = entry;
        LAST_VIRTUAL_BASE = entry;
        entry->next = 0;
        entry->type = base_type;
        entry->flags = 0;
        if (in_base) entry->flags |= VBF_DIRECT;
    next:;
    }
}

/* makes the list of a class, with the places */
void far pascal LIST_VIRTUAL_BASES(TYPE type)
{
    struct VirtualBase far *entry;
    register unsigned offset;
    VIRTUAL_BASES = LAST_VIRTUAL_BASE = 0;
    ADD_VIRTUAL_BASES(type, 0);
    for (offset = 0, entry = VIRTUAL_BASES; entry; offset += AS_CLASS(entry->type)->own_size, entry = entry->next) {
        if (entry->flags & VBF_HIDDEN) offset += 2;
        entry->offset = offset;
    }
    AS_CLASS(type)->virtual_bases = VIRTUAL_BASES;
}

/* DEPTH: how far TYPE is from the class whose list is VIRTUAL_BASES */
static void near pascal MARK_HIDDEN_MEMBERS(TYPE type, int depth)
{
    struct VirtualBase far *base;
    TYPE base_type;
    struct VirtualBase far *entry;
    for (base = AS_CLASS(type)->virtual_bases; base; base = base->next) {
        base_type = base->type;
        if (base->flags & VBF_HIDDEN) {
            for (entry = VIRTUAL_BASES; entry->type != base_type; entry = entry->next)
                ;
            entry->flags |= VBF_HIDDEN;
            HAS_HIDDEN |= depth;
        }
    }
    for (base = (struct VirtualBase far *) AS_CLASS(type)->bases; base; base = base->next) {
        base_type = base->type;
        if (AS_CLASS(base_type)->flags & STF_VIRTUAL_BASES) MARK_HIDDEN_MEMBERS(base_type, depth + 1);
    }
}

int far pascal HAS_HIDDEN_MEMBERS(TYPE type)
{
    VIRTUAL_BASES = AS_CLASS(type)->virtual_bases;
    HAS_HIDDEN = 0;
    MARK_HIDDEN_MEMBERS(type, 0);
    return HAS_HIDDEN ? 1 : 0;
}

int far pascal VIRTUAL_BASE_OFFSET(struct VirtualBase far *entry, TYPE base)
{
    for (;;) {
        if (entry->type == base) return entry->offset;
        entry = entry->next;
    }
}

/* gives all records of a list back; nothing calls it */
void far pascal FREE_BASE_LIST(struct Base far *entry)
{
    struct Base far *first;
    do {
        first = entry;
        entry = entry->next;
        HEAP_FREE(first);
    } while (entry);
}

int far pascal HAS_SEVERAL_BASES(TYPE type)
{
    struct Base far *base;
    for (;;) {
        base = AS_CLASS(type)->bases;
        if (!base) return 0;
        if (base->next || base->flags & BASE_VIRTUAL) return 1;
        type = base->type;
    }
}

/* the best access that the wanted member has in TYPE, over all ways to its class */
static int near pascal FIND_ACCESS(TYPE type)
{
    struct Base far *base;
    struct SymbolList far *published;
    int best, access;
    if (WANTED_CLASS == type || !type) return WANTED_ACCESS;
    if (!IS_DERIVED_FROM(type, WANTED_CLASS, 0)) return 0;
    if (AS_CLASS(type)->published) {
        published = AS_CLASS(type)->published;
        do {
            if (published->symbol == WANTED_MEMBER) return WANTED_ACCESS;
            published = published->next;
        } while (published);
    }
    for (base = AS_CLASS(type)->bases, best = 0; base; base = base->next) {
        if (base->flags & BASE_UNREACHABLE) continue;
        access = FIND_ACCESS(base->type);
        if (access < ACCESS_PROTECTED) continue;
        if (!((int) base->flags & BASE_PUBLIC)) {
            if (base->flags & BASE_PRIVATE) {
                if (access >= ACCESS_PROTECTED) access = ACCESS_PRIVATE;
            }
            else if (access > ACCESS_PROTECTED) access = ACCESS_PROTECTED;
        }
        if (access > best) {
            best = access;
            if (best >= ACCESS_PUBLIC) break;
        }
    }
    return best;
}

/* USED_IN: the class of the object, or 0. A message when it is not allowed. */
int far pascal CHECK_ACCESS(SYMBOL member, TYPE used_in)
{
    TYPE owner;
    struct ClassList far *entry;
    TYPE type;
    SCOPE scope;
    register int access;
    if (member->storage == SC_MEMBER && AS_MEMBER(member)->flags & FNF_HIDDEN) return 1;
    if (member->storage == SC_TAG && member->type->kind == TK_STRUCT) return 1;
    access = AS_MEMBER(member)->flags & ACCESS_BITS;
    owner = AS_MEMBER(member)->owner;
again:
    if (owner == used_in && access == ACCESS_PUBLIC) return 1;
    WANTED_MEMBER = member;
    WANTED_CLASS = owner;
    WANTED_ACCESS = access;
    if (used_in) {
        if (IS_DERIVED_FROM(used_in, owner, 0)) access = FIND_ACCESS(used_in);
        else used_in = 0;
    }
    if (access == ACCESS_PUBLIC) return 1;
    if (IS_FRIEND_OF(owner) && (!used_in || IS_DERIVED_FROM(used_in, owner, 0))) return 1;
    if (used_in && IS_FRIEND_OF(used_in) && access) return 1;
    if (LOOKUP_CLASS) {
        if ((LOOKUP_CLASS == owner || LOOKUP_CLASS == used_in) && access) return 1;
        if (IS_DERIVED_FROM(LOOKUP_CLASS, owner, 0) && (!used_in || IS_DERIVED_FROM(LOOKUP_CLASS, used_in, 0))) {
            if (access > ACCESS_PROTECTED) return 1;
            if (access == ACCESS_PROTECTED && (!used_in || used_in == LOOKUP_CLASS)) return 1;
        }
    }
    if (READING_MEMBERS && access) {
        type = CLASS_BEING_DEFINED;
        if (type == used_in || type == owner) return 1;
        for (;;) {
            if (AS_CLASS(type)->tag == member) return 1;
            if ((type == used_in || type == owner) && member->storage == SC_TAG) return 1;
            scope = AS_CLASS(type)->scope->outer;
            if (!scope || scope->kind != SCOPE_CLASS) break;
            type = scope->type;
        }
        if (CLASS_BEING_DEFINED == used_in && IS_DERIVED_FROM(CLASS_BEING_DEFINED, owner, 0) && access >= ACCESS_PROTECTED) return 1;
    }
    for (entry = FRIEND_CLASSES; entry; entry = entry->next) {
        type = entry->type;
        if (type == used_in) continue;
        if (used_in && !IS_DERIVED_FROM(used_in, type, 1)) continue;
        if (IS_DERIVED_FROM(type, owner, 0)) return 1;
    }
    if (!used_in && READING_MEMBERS) {
        used_in = CLASS_BEING_DEFINED;
        if (IS_DERIVED_FROM(used_in, owner, 0)) goto again;
    }
    if (member->name == DESTRUCTOR_NAME) REPORT_ERROR(MSG_DESTRUCTOR_NOT_ACCESSIBLE, (char far *) SPELL_STRUCT(owner));
    else REPORT_ERROR(MSG_NOT_ACCESSIBLE, (char far *) SPELL_SYMBOL(member));
    return 0;
}
