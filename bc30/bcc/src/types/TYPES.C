/* in BCC: 30 at 0000 */
/* in the IDE: 157 at 0000 */
/* TYPES.C: types: their records, whether they go together, and their sizes. CPP.EXE has the three parts as files of their own,
   and has no variables, so that it does not need the sizes of huge arrays. */
#include "TYPEREC.C"
#include "OPTIONS.H"

/* for BASES.C. The order in the program shows that they belong to this file */
int BASE_IS_PUBLIC, BASE_IS_VIRTUAL, FOUND_OFFSET, VIRTUAL_PLACE;

#include "COMPILER.H"

int far pascal POWER_OF_TWO(unsigned long number);   /* less than 0 when it is not a power of 2 */
int far pascal DEFINE_FAR_SEGMENT(unsigned size);

/* The size of an array. An element of a huge array may not cross the end of a segment: when its size is not a power of 2, the
   array begins with as many bytes as 64K leaves over, and padding says how many */
unsigned long far pascal ARRAY_SIZE(TYPE type, int _ss *padding)
{
    unsigned long size = 1;
    unsigned element;
    int rest;

    while (type->kind == TK_ARRAY) {
        size *= type->more.count;
        type = type->target;
    }
    element = TYPE_SIZE(type);
    size *= element;
    *padding = 0;
    if (size <= 0x10000)
        return size;
    if (POWER_OF_TWO(element) < 0) {
        rest = 0x10000 % element;
        if (size + rest > 0x20000)
            REPORT_ERROR(MSG_ARRAY_TOO_LARGE);
        size += rest;
        *padding = rest;
    }
    return size;
}

/* makes the segments for a huge array and returns the first */
int far pascal DEFINE_ARRAY_SEGMENTS(TYPE type)
{
    long size;
    int segment;

    size = ARRAY_SIZE(type, &segment);
    if (size < 0x10000)
        return DEFINE_FAR_SEGMENT(size);
    segment = DEFINE_FAR_SEGMENT(0);
    while (size > 0x10000) {
        DEFINE_FAR_SEGMENT(0);
        size -= 0x10000;
    }
    return segment;
}

#include "TYPECOMP.C"
#include "TYPESIZE.C"
