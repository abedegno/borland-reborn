/* target: TL_HPSTUBIO */
/* opts: -mm -G -O -Z -p -1 */
/* Role: far-memory heap: RH_SELF_CALL_BEFORE_DOS_IO, an uncalled stub that only calls
   itself, probably a placeholder kept from Borland's source. Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: a function that only calls itself; nothing calls it. */
static void near pascal RH_SELF_CALL_BEFORE_DOS_IO(void)
{
    RH_SELF_CALL_BEFORE_DOS_IO();
}
