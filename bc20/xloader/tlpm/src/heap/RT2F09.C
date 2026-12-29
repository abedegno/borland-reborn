/* target: TL_RT2F09 */
/* opts: -mm -G -O -Z -p -zCCODE2 */
/* Role: far-memory heap: far wrapper that resolves a heap handle word to its bank and node.
   Entry points: RESOLVE_HANDLE_FAR. */
/* Overview: far wrapper of RESOLVE_HANDLE (HPDISP.C) for code outside
   CODE_2: resolves a heap handle word to its bank (returned) and node offset
   (stored through offset). */
extern unsigned int near pascal RESOLVE_HANDLE(unsigned int handle,unsigned int far *offset);
unsigned int far pascal _loadds RESOLVE_HANDLE_FAR(unsigned int handle,unsigned int far *offset)
{
    return RESOLVE_HANDLE(handle,offset);
}
