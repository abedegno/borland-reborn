/* target: TL_HPSHUTDN */
/* opts: -mm -G -O -Z -p -r- -zCCODE2 */
/* Role: far-memory heap: at exit releases the one bank that needs it. */
/* Overview: far entry called before TLINKX exits: if bank 3 was set up,
   RELEASE_EMS_BANK frees it (in TLINKX that routine is a far call into the
   protected-mode host, PM_0F8B8).  TLINK.EXE's real-mode version tested two
   banks (EMS bank [2] -> RELEASE_EMS_BANK, extended bank [3] ->
   RH_CALL_EXT_RELEASE); TLINKX's tests only HEAP_DESCRIPTOR_SEGMENTS[3]
   (DS:039C, the array being at DS:0396) and makes one call.  BCCX.OVY has no
   counterpart file.  No -1 code shows in the 22 bytes. */
#include "DATA.H"
extern void near pascal RELEASE_EMS_BANK(void);

void far pascal _loadds SHUTDOWN_HEAP_BANKS(void)
{
    if(HEAP_DESCRIPTOR_SEGMENTS[3])
        RELEASE_EMS_BANK();
}
