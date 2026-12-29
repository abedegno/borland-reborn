/* target: RT2F09 */
/* opts: -mm -G -O -Z -p -zCCODE2 -zACODE */
/* link: -zCCODE2 puts the heap's files into one code segment. */
/* The same file as bcc's src/heap/RT2F09.C; its code is the same in both programs. */
/* Role: far-memory heap: far wrapper that resolves a heap handle word to its bank and node.
   Entry points: RESOLVE_HANDLE_FAR. */
/* Overview: far wrapper of RESOLVE_HANDLE (HPDISP.C) for code outside
   the heap's code segment (frame 0054h): resolves a heap handle word to its
   bank (returned) and node offset (stored through offset). */
extern unsigned int near pascal RESOLVE_HANDLE(unsigned int handle,unsigned int far *offset);
unsigned int far pascal _loadds RESOLVE_HANDLE_FAR(unsigned int handle,unsigned int far *offset)   /* Far entry to RESOLVE_HANDLE: returns a handle's bank and stores its node offset. */
{
    return RESOLVE_HANDLE(handle,offset);
}
