/* target: CODE_2_RH3CDD */
/* opts: -mm -G -O -Z -p */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k */
/* Role: far-memory heap: RELEASE_EMS_BANK frees the EMS bank's handle. Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: at exit (SHUTDOWN_HEAP_BANKS) frees the EMS bank's pages
   through the overlay manager's FREE_EMS_HANDLE. */
extern void far pascal FREE_EMS_HANDLE(void);
/* Frees the EMS bank's pages through the overlay manager. */
void near pascal RELEASE_EMS_BANK(void)
{
    FREE_EMS_HANDLE();
}
