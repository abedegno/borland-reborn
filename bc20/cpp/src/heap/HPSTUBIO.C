/* target: HPSTUBIO */
/* compiler: TC201 */
/* opts: -mm -G -O -Z -p -zCCODE2 */
/* link: -zCCODE2 puts the heap's files into one code segment. */
/* Two empty functions, a bare ret and a bare retf. Turbo C 2.01 compiles an empty function to just
   that (Borland C++ 2.0 would give it a push bp / mov bp,sp frame, as in the stub before it,
   HPSTUBOV.C). BCC.EXE has its stub RH_SELF_CALL_BEFORE_DOS_IO (heap/HPSTUBIO.C, a self-calling
   stub) at this place, followed by the heap's DOS file I/O, which CPP.EXE does not have; so the
   near one takes BCC's name. Nothing in CPP.EXE calls either; the far one has no counterpart in
   BCC.EXE; its name is descriptive. The overlay library's data has their offsets in three words
   (the near one's, then the far one's twice: bc20/tlink/src/data/OVRDATA.ASM). */
void near pascal RH_SELF_CALL_BEFORE_DOS_IO(void)
{
}
/* Empty far function with no caller (a bare retf). */
void far pascal RH_EMPTY_FAR_STUB(void)
{
}
