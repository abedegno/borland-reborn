/* target: CODE_2_RH2D67 */
/* opts: -mm -G -O -Z -p -r- */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k -r- */
/* Role: far-memory heap: at exit releases the swap, EMS and extended-memory banks and shuts
   the overlay manager down. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: far entry called before BCC exits (at the end of main in
   RMAIN13C.C, and on the error exits of RDRV388.C and DRVLINK.C): closes and
   deletes the swap files (banks 1 and 2), frees the EMS pages (bank 3) and
   extended memory (bank 4) of the banks that were set up, then shuts the
   overlay manager down. */
#include "DATA.H"
#ifdef TC101
#define HEAP_ENTRY huge pascal          /* Turbo C 2.0 has no _loadds; its huge functions load DS too */
#else
#define HEAP_ENTRY far pascal _loadds
#endif
extern void near pascal DISCARD_SWAP_BANK(unsigned int bank);
extern void near pascal RELEASE_EMS_BANK(void);
extern void near pascal RH_CALL_EXT_RELEASE(void);
extern void far pascal OVR_SHUTDOWN(void);
/* Releases the swap, EMS and extended-memory banks at exit and shuts the overlay manager down. */
void HEAP_ENTRY SHUTDOWN_HEAP_BANKS(void)
{
    if(HEAP_DESCRIPTOR_SEGMENTS[1])
        DISCARD_SWAP_BANK(1);
    if(HEAP_DESCRIPTOR_SEGMENTS[2])
        DISCARD_SWAP_BANK(2);
    if(HEAP_DESCRIPTOR_SEGMENTS[3])
        RELEASE_EMS_BANK();
    if(HEAP_DESCRIPTOR_SEGMENTS[4])
        RH_CALL_EXT_RELEASE();
    OVR_SHUTDOWN();
}
