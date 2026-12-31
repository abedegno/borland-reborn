/* target: ovr099 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg051_1C4A */
/* td bc30: ovr102 */
/* DUMPWIN.C: opening the Dump and the Registers window. CPUWIN.C does the work. In Turbo Debugger for Windows it is a part
   of DUMPCMDS.C, which includes it: the order of the relocations shows one object */
#include "COMMANDS.H"
#include "CPUWIN.H"
#ifdef BC30
#include "CPUPARTS.H"
#endif

/* the first byte that shows */
int far pascal placeOfDump(window *w, address *to)
{
	*to = CPU(w)->data.at;
	return 1;
}

/* the program has changed */
void far dumpFollowsDs(window *w)
{
	cpuData *d = CPU(w);

	if (d->data.segment != programDs) {
		d->data.segment = programDs;
		d->data.changed = 1;
	}
	changeOfKind(w, W_DUMP);
}

void far openRegisters(void)
{
	openRegistersAlone(0);
}

/* what the selected line of W stands for, or else the program's data */
static void near pascal dumpFor(window *w, char another)
{
	address at;
	int type;

	if (!pointerOfData(w, &at, &type)) {
		at.segment = programDs;
		at.offset = 0;
	}
	makeDumpWindow(&at, 0, another);
}

void far dumpSelected(window *w)
{
	dumpFor(w, 0);
}

void far openAnotherDump(window *w)
{
	dumpFor(w, 1);
}

#ifdef BC30				/* before 3.0 CPUWIN.C had them */
extern char longByDefault;			/* CPUWIN.C */

/* the current window shows the registers of a 386, if it shows registers at all */
void far set32BitRegisters(void)
{
	cpuData *d;

	if (frontWindow && (frontWindow->kind == W_CPU || frontWindow->kind == W_REGISTERS)) {
		d = CPU(frontWindow);
		if (cpuType >= CPU_386) {
			d->longRegisters = longByDefault = 1;
			changeOfKind(frontWindow, W_EVERY);
		}
	}
}

int far longRegistersOf(window *w)
{
	return CPU(w)->longRegisters;
}

int far pascal howCpuMixes(window *w)
{
	return CPU(w)->mixed;
}
#endif
