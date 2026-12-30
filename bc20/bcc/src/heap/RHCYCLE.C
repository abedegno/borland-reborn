/* target: CODE_2_RHCYCLE */
/* opts: -mm -G -O -Z -p */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k */
/* Role: far-memory heap: a stub that only calls itself (nothing calls it). Map of all
   sources: docs/SOURCE-MAP.md. */
/* Overview: RHCYCLE only calls itself; nothing is known to call it (like the
   RH_SELF_CALL_* stubs, probably a placeholder kept from Borland's source). */
static void near pascal RHCYCLE(void)
{
#ifndef TC101      /* empty in 1.01 */
    RHCYCLE();
#endif
}
