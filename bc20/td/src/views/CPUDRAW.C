/* target: ovr100 */
/* tdw: seg037_195A */
/* td286: seg013 */
/* td286 bc30: seg013 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg048_040A */
/* td bc30: ovr103 */
/* CPUDRAW.C: the CPU window and the Dump windows, after the program has run or its memory has changed */
#include "CPUWIN.H"
#ifdef BC30
#include "TOOLS.H"
#endif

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

#ifdef BC30
/* of a Dump window, as text */
void far pascal dumpAddressAsText(window *w, char *to)
{
	address at;

	at = CPU(w)->data.at;
	if (at.segment == programDs) {
		strcpy(to, "ds:");
		to += 3;
	} else {
		hexWord(to, at.segment);
		to[4] = ':';
		to += 5;
	}
	hexWord(to, at.offset);
}
#endif
