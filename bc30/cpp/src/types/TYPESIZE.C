/* segment: 6 at 0F68 */
/* in BCC: in TYPES.C */
/* in the IDE: 157 at 0A47 */
/* TYPESIZE.C: the sizes of types, and what fits in them */
#include "TREES.H"
#include "CPP.H"
#include "TYPES.H"
#ifdef BCC
#include "COMPILER.H"
#endif

unsigned long far pascal TYPE_SIZE(TYPE type)
{
    unsigned long count;
    unsigned size;
    int kind;

    if (type == 0)
        return 1;
    count = 1;
    kind = type->kind;
    while (kind == TK_ARRAY) {
        count *= type->more.count;
        type = type->target;
        kind = type->kind;
    }
    switch (kind) {
    case TK_STRUCT:
        size = AS_STRUCT(type)->size;
        if (size == 0)
#ifdef BCC
            REPORT_ERROR(MSG_UNDEFINED_STRUCT, CPLUSPLUS ? (char far *) SPELL_STRUCT(type) : AS_STRUCT(type)->tag->name->text);
#else
            REPORT_SYMBOL_ERROR(MSG_UNDEFINED_STRUCT, AS_STRUCT(type)->tag);
#endif
        break;
    case TK_MEMBER_PTR:
        size = MEMBER_PTR_SIZE(type);
        break;
    case TK_ENUM:
        kind = AS_ENUM(type)->base->kind;
        /* fall through */
    default:
        size = KIND_SIZES[kind].size;
    }
    if (count == 1)
        return size;
    return count * size;
}

/* the same for a type that is not an array; a struct that is not defined gets a size, so that this is reported once */
int far pascal OBJECT_SIZE(TYPE type)
{
    int kind = type->kind;

    if (kind == TK_STRUCT) {
        int size = AS_STRUCT(type)->size;

        if (size == 0) {
#ifdef BCC
            REPORT_ERROR(MSG_UNDEFINED_STRUCT, CPLUSPLUS ? (char far *) SPELL_STRUCT(type) : (char far *) SPELL_STRUCT(type));
#else
            REPORT_SYMBOL_ERROR(MSG_UNDEFINED_STRUCT, AS_STRUCT(type)->tag);
#endif
            size = AS_STRUCT(type)->size = 1;
        }
        return size;
    }
    if (kind == TK_MEMBER_PTR)
        return MEMBER_PTR_SIZE(type);
    if (kind == TK_ENUM)
        kind = AS_ENUM(type)->base->kind;
    return KIND_SIZES[kind].size;
}

#ifdef BCC
/* the alignment of a variable. For a huge array it is the number of bytes to put before it, so that no element crosses the end of
   a segment */
int far pascal TYPE_ALIGNMENT(TYPE type)
{
    int padding;

    if (type->kind == TK_ARRAY && type->attributes & TA_HUGE_ARRAY) {
        ARRAY_SIZE(type, &padding);
        return padding;
    }
    while (type->kind == TK_ARRAY)
        type = type->target;
    if (type->kind == TK_ENUM)
        type = AS_ENUM(type)->base;
    return KIND_SIZES[type->kind].align;
}

/* whether a function returns a value of this type in memory: a struct, unless it fits in AL, AX or DX:AX */
int far pascal RETURNED_IN_MEMORY(TYPE type)
{
    register unsigned size;

    if (type->kind == TK_MEMBER_PTR)
        size = MEMBER_PTR_SIZE(type);
    else {
        if (type->kind != TK_STRUCT)
            return 0;
        if (AS_STRUCT(type)->flags & 0x20)
            return 1;
        size = AS_STRUCT(type)->size;
    }
    return size > 4 || size == 3;
}
#endif

/* the number as a variable of this kind would hold it */
long far pascal TRUNCATE_CONSTANT(long number, int kind)
{
    switch (kind) {
    case TK_CHAR:
        number &= KIND_RANGE(TK_UCHAR).maximum;
        if (number & ((KIND_RANGE(TK_UCHAR).maximum + 1) >> 1))
            number |= ~KIND_RANGE(TK_UCHAR).maximum;
        break;
    case TK_UCHAR:
        number &= KIND_RANGE(TK_UCHAR).maximum;
        break;
    case TK_SHORT:
        number &= KIND_RANGE(TK_USHORT).maximum;
        if (number & ((KIND_RANGE(TK_USHORT).maximum + 1) >> 1))
            number |= ~KIND_RANGE(TK_USHORT).maximum;
        break;
    case TK_USHORT:
        number &= KIND_RANGE(TK_USHORT).maximum;
        break;
    case TK_INT:
        number &= KIND_RANGE(TK_UINT).maximum;
        if (number & ((KIND_RANGE(TK_UINT).maximum + 1) >> 1))
            number |= ~KIND_RANGE(TK_UINT).maximum;
        break;
    case TK_UINT:
        number &= KIND_RANGE(TK_UINT).maximum;
    }
    return number;
}

/* whether a struct has a variable with one of these flags: for 1, one that is const */
int far pascal HAS_MEMBER_WITH(TYPE type, int flags)
{
    SYMBOL member;

    for (member = AS_STRUCT(type)->members; member; member = member->next)
        if (member->flags & flags) {
            if (CPLUSPLUS) {
                if (member->storage != SC_MEMBER)
                    continue;
                if (member->type->kind == TK_FUNCTION || (member->more_flags & 8))
                    continue;
            }
            return 1;
        }
    return 0;
}
