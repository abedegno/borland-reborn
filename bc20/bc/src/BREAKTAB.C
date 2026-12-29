/* target: ovr136_0000 */
/* part: 0000-0054 */
/* opts: -mm -p -Y -O -Z -d -y */
/* breakpoints: the table is made when it is first needed. Begin of ovr136 */
#include <dos.h>
#include "RTL.H"
#include "HANDLES.H"
#include "EDITOR.H"
#include "BREAKS.H"

#define TABLE_SIZE (BREAKPOINTS * sizeof(struct breakpoint) + 2)

void makeTable(void)
{
    if (!breakpoints) {
        breakpoints = MK_FP(allocCleared(TABLE_SIZE), 0);
        RTL_MEMSET(farAddress(breakpoints), 0, TABLE_SIZE - 2);
        *(int far *)farAddress((char far *)breakpoints + TABLE_SIZE - 2) = -1;
    }
}
