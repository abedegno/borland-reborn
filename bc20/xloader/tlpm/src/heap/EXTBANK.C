/* target: TL_EXTBANK */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: INIT_EXT_BANK, an empty stand-in for the extended-memory
   bank. Entry point: INIT_EXT_BANK. */
/* Overview: TLINKX has no extended-memory bank.  TLINK's real-mode EXTBANK.C
   (tlink/src/heap) has the bank's transfer hooks (EXT_READ_NODE,
   EXT_WRITE_NODE, EXT_MOVE_NODE), its EXT_FIND_FREE_NODE and an
   INIT_EXT_BANK that claims memory through the overlay manager; BCCX.OVY's
   protected-mode heap has no such file.  In TLINKX the file holds only
   INIT_EXT_BANK, which keeps TLINK's far pascal _loadds interface (base,
   size) for INIT_EMS_EXT_BANKS but sets nothing up: it assigns each
   argument to itself, the period way of silencing "parameter is never
   used", and returns 0 (no bytes used), so the bank is never made. */
#include <dos.h>

/* Returns the bytes used: always 0. */
long far pascal _loadds INIT_EXT_BANK(unsigned long base,unsigned long size)
{
    base=base;      /* self-assignments: the original silences the unused-parameter warnings */
    size=size;
    return 0;
}
