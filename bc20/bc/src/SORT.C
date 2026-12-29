/* target: seg049 */
/* opts: -mm -p -Y -O -Z -d -y */
/* a shell sort of an array of records of one size. The array may be in a handle of the heap */
#include "RTL.H"
#include "HANDLES.H"
#include "SORT.H"

static char far *sortedArray;
static int bytesEach;

static char far *record(int number)
{
    return (char far *)farAddress(sortedArray) + number * bytesEach;
}

void sortRecords(int count, void far *records, int size, int (*compare)(void far *a, void far *b))
{
    int i;
    char *kept;
    int room;
    int gap, at;

    room = size + 1 & ~1;
    bytesEach = size;
    sortedArray = records;
    _SP -= room;			/* one record on the stack */
    kept = (char *)_SP;
    gap = 1;
    while (gap <= count) gap = gap * 3 + 1;
    for (gap /= 3; gap > 0; gap /= 3) {
        for (i = gap; i < count; i++) {
            RTL_MEMMOVE(kept, record(i), size);
            for (at = i - gap; at >= 0; at -= gap) {
                if (compare(sortedArray + at * size, kept) <= 0) break;
                RTL_MEMMOVE(record(at + gap), record(at), size);
            }
            RTL_MEMMOVE(record(at + gap), kept, size);
        }
    }
    _SP += room;
}
