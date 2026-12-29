/* target: RHCYCLE */
/* opts: -mm -G -O -Z -p -zCCODE2 -zACODE */
/* link: -zCCODE2 puts the heap's files into one code segment. */
/* The stub at the start of the first heap module. BCC.EXE has the same
   stub at the start of CODE_2 (heap/RHCYCLE.C), where it calls itself; CPP.EXE: CPP's is empty (55
   8B EC 5D C3: push bp, mov bp,sp, pop bp, ret), and every CPP heap module starts with one.
   Nothing calls it. */
static void near pascal RHCYCLE(void)
{
}
