/* target: ovr184 */
/* opts: -mm -p -Y -O -Z -d -y */
/* long texts in linked blocks, as the output of a program that the Transfer menu starts */
#include <dos.h>
#include "RTL.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "TEXTLIST.H"

#define NO_HANDLE	(-1)
#define LARGEST_BLOCK	32000
#define HEADER		((int)sizeof(struct textBlock))
#define BLOCK(handle)	((struct textBlock far *)handleAddress(handle))

int allocTextBlock(int size)
{
    int block;
    struct textBlock far *p;

    if ((block = allocHandle(size + HEADER)) == NO_HANDLE) return 0;
    p = BLOCK(block);
    p->end = HEADER;
    p->start = HEADER;
    p->next = 0;
    return block;
}

int appendOutputList(int *list, unsigned far *pool, unsigned size)
{
    int block = *list;

    if (!block) {
        if ((*list = block = allocTextBlock(size)) == 0) return 0;
    } else {
        int other;

        while (BLOCK(block)->next) {
            other = block;
            block = BLOCK(block)->next;
            unlockHandle(other);
        }
        if (BLOCK(block)->end + size > LARGEST_BLOCK) {
            if ((other = allocTextBlock(size)) == 0) return 0;
            BLOCK(block)->next = other;
            block = other;
        }
    }
    if (resizeHandle(block, BLOCK(block)->end + size)) return 0;
    RTL_MEMMOVE(ADDRESS(FP_SEG(BLOCK(block)), (unsigned)BLOCK(block)->end), ADDRESS(*pool, 0), size);
    BLOCK(block)->end += size;
    unlockHandle(block);
    return size;
}

/* what is taken leaves the list. The only callers are takeOutput(), with the offset 0, and this function itself for the rest from
   the next block. A slip of the original: that call passes PART, not OFFSET + PART. The two are the same for the second block, but
   text from a third one is put too low, over that of the second. (Read in the code, not tried in the running program) */
int takeOutputAt(int *list, unsigned far *to, unsigned size, unsigned offset)
{
    struct textBlock far *p;
    int old;
    int block, part;

    if (!list) return 0;
    block = *list;
    while (block && (p = BLOCK(block))->end <= HEADER) {
        old = block;
        block = p->next;
        freeHandle(old);
    }
    *list = block;
    if (!block) return 0;
    part = p->end - sizeof(struct textBlock);
    part = size > part ? part : size;
    RTL_MEMMOVE(ADDRESS(*to, offset), ADDRESS(FP_SEG(p), (unsigned)p->start), part);
    if (((p = BLOCK(block))->end -= part) <= HEADER) {
        old = block;
        block = p->next;
        freeHandle(old);
        *list = block;
    } else {
        p->start += part;
        unlockHandle(block);
    }
    size -= part;
    if (size) return part + takeOutputAt(list, to, size, part);
    return part;
}

int takeOutput(int *list, unsigned far *to, unsigned size)
{
    return takeOutputAt(list, to, size, 0);
}

void clearOutputList(int *list)
{
    int block, next;

    if (list) {
        block = *list;
        while (block) {
            next = BLOCK(block)->next;
            freeHandle(block);
            block = next;
        }
        *list = 0;
    }
}

char far *detachFirstBlock(int *list)
{
    int block;

    if (list) {
        block = *list;
        *list = BLOCK(block)->next;
        unlockHandle(block);
        return MK_FP(block, HEADER);
    }
    return 0;
}

char far *extendOutputList(int *list, int size)
{
    int block, other;

    if (!list) return 0;
    block = *list;
    if (!block) {
        if ((*list = block = allocTextBlock(size)) == 0) return 0;
    } else {
        while ((other = BLOCK(block)->next) != 0) {
            unlockHandle(block);
            block = other;
        }
        other = block;
        if ((block = allocTextBlock(size)) == 0) return 0;
        BLOCK(other)->next = block;
    }
    BLOCK(block)->end += size;
    return ADDRESS((unsigned)block, (unsigned)BLOCK(block)->start);
}
