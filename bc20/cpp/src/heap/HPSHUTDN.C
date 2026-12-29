/* target: HPSHUTDN */
/* opts: -mm -G -O -Z -p -r- -zCCODE2 -zACODE */
/* link: -zCCODE2 puts the heap's files into one code segment. */
/* The same file as bcc's src/heap/HPSHUTDN.C; with "CPP.EXE:" at the differences. */
/* Role: far-memory heap: at exit releases the EMS and extended-memory banks. */
/* Overview: far entry called before CPP exits (CPPMAIN.C, and the error
   exits in CONFIG.C and DRVLINK.C): frees the EMS pages (bank 2) and the
   extended memory (bank 3) of the banks that were set up.  BCC.EXE's version
   also closes and deletes its swap files and shuts the overlay manager
   down.  The results of both calls are ignored. */
#include "DATA.H"
extern void near pascal RELEASE_EMS_BANK(void);
extern void near pascal RH_CALL_EXT_RELEASE(void);

/* CPP.EXE: CPP has no swap-file banks and no overlay
   manager, so there is no DISCARD_SWAP_BANK and no OVR_SHUTDOWN; EMS is
   bank 2 (HEAP_DESCRIPTOR_SEGMENTS[2], DS:037Ch) and extended memory bank 3
   (DS:037Eh), as in CPP's EMSINIT.C and EXTINIT.C. */
/* link: SHUTDOWN_HEAP_BANKS is not static here: other files call it (CPP.EXE has no overlay stubs to reach a static). */
void far pascal _loadds SHUTDOWN_HEAP_BANKS(void)
{
    if(HEAP_DESCRIPTOR_SEGMENTS[2])
        RELEASE_EMS_BANK();
    if(HEAP_DESCRIPTOR_SEGMENTS[3])
        RH_CALL_EXT_RELEASE();
}
