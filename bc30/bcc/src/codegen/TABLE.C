/* in BCC: 48 at 11C1 */
/* in the IDE: 132 at 1D7B */
/* opts in the IDE: -K -b- */
/* TABLE.C: segments that grow, for records of one size. Records that are given back are in a list and used again. */
#include "CODE.H"

/* a record that was given back, or a new one; its offset */
unsigned far pascal TABLE_NEW(struct Table far *table, unsigned size)
{
    register unsigned record;

    if (table->free) {
        record = table->free;
        table->free = *(unsigned far *) MK_FP(table->segment, record);
        return record;
    }
    return TABLE_EXTEND(table, size);
}

/* gives a record back */
void far pascal TABLE_FREE(struct Table far *table, register unsigned record)
{
    *(unsigned far *) MK_FP(table->segment, record) = table->free;
    table->free = record;
}

/* a new record at the end */
unsigned far pascal TABLE_EXTEND(struct Table far *table, register unsigned size)
{
    unsigned record;
    register unsigned new_size;

    record = table->used;
    if ((long) table->used + size >= 0xFFFFL)
        REPORT_FATAL(MSG_TABLE_LIMIT);
    size += table->used;
    if (table->size < size) {
        new_size = table->size;
        if (new_size < 0x100)
            new_size = 0x100;
        while (new_size < size)
            if (new_size <= 0x2000)
                new_size <<= 1;
            else {
                new_size += 0x2000;
                if (_FLAGS & 1) {       /* the carry: more than 64 KB */
                    new_size = 0xFFFF;
                    break;
                }
            }
        SETBLOCKSIZE(table, new_size);
        table->size = new_size;
    }
    table->used = size;
    return record;
}

/* gives back what is not used, but for SPARE bytes */
void far pascal TABLE_TRIM(struct Table far *table, unsigned spare)
{
    unsigned end;

    end = table->used + spare;
    if (table->size > end) {
        table->size = end;
        SETBLOCKSIZE(table, end);
    }
}

/* the optimizer writes its records itself and says here how many bytes they take; more room comes in steps of 256 bytes */
void far pascal TABLE_SET_USED(struct Table far *table, register unsigned used)
{
    if (table->size < used) {
        register unsigned new_size = (used + 0xFF) & 0xFF00;

        if (!new_size)                  /* more than 64 KB */
            new_size -= 2;
        SETBLOCKSIZE(table, new_size);
        table->size = new_size;
    }
    table->used = used;
}
