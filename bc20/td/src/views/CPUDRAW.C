/* target: ovr100 */
/* tdw: seg037_195A */
/* td286: seg013 */
/* td286 bc30: seg013 */
/* opts: -mm -O -d -Y -Z */
/* CPUDRAW.C: the CPU window and the Dump windows, after the program has run or its memory has changed */
#include "CPUWIN.H"

void far redrawCpu(void)
{
	window *w;

	if ((w = findKind(W_CPU)) != 0)
		refreshWholeCpu(w);
}

/* for findWindow(), which goes on because of the 0 */
int far redrawIfDump(window *w)
{
	if (w->kind == W_DUMP)
		dumpFollowsDs(w);
	return 0;
}

void far redrawDumps(void)
{
	findWindow((windowTest)redrawIfDump, 0);
}
