/* target: HPSTUBMV */
/* opts: -mm -G -O -Z -p -zCCODE2 -zACODE */
/* link: -zCCODE2 puts the heap's files into one code segment. */
/* The empty stub in front of HEAPMAIN.C's block moves. BCC.EXE has a stub at the same place
   (RH_SELF_CALL_BEFORE_MOVES, heap/HEAPMAIN.C), where it calls itself; CPP.EXE: CPP's is empty (55
   8B EC 5D C3: push bp, mov bp,sp, pop bp, ret). A file of its own, compiled by Borland C++ 2.0:
   the heap files around it are Turbo C 2.01 objects, and Turbo C 2.01 compiles an empty function
   to a bare ret, without the frame; BC 2.0 gives the frame (as RHCYCLE.C at). Nothing calls it. */
static void near pascal RH_SELF_CALL_BEFORE_MOVES(void)
{
}
