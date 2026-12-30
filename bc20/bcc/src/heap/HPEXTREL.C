/* target: CODE_2_RH3F7E */
/* opts: -mm -G -O -Z -p */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k */
/* Role: far-memory heap: RH_CALL_EXT_RELEASE releases the extended-memory bank through the
   overlay manager's OVR_RELEASE_EXT_MEMORY. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: at exit (SHUTDOWN_HEAP_BANKS) gives the extended-memory bank
   back through the overlay manager. */
extern void far pascal OVR_RELEASE_EXT_MEMORY(void);
/* Gives the extended-memory bank back through the overlay manager. */
void near pascal RH_CALL_EXT_RELEASE(void)
{
    OVR_RELEASE_EXT_MEMORY();
}
