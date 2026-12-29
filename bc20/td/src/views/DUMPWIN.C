/* target: ovr099 */
/* tdw: seg039_1ABC */
/* opts: -mm -O -d -Y -Z */
/* DUMPWIN.C: opening the Dump and the Registers window. CPUWIN.C does the work */
#include "COMMANDS.H"
#include "CPUWIN.H"

/* the first byte that shows */
int far pascal placeOfDump(register window *w, register address *to)
{
	*to = CPU(w)->data.at;
	return 1;
}

/* the program has changed */
void far dumpFollowsDs(window *w)
{
	register cpuData *d = CPU(w);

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
static void near pascal dumpFor(register window *w, char another)
{
	address at;
	int type;

	if (!pointerOfData(w, &at, &type)) {
		at.segment = programDs;
		at.offset = 0;
	}
	makeDumpWindow(&at, 0, another);
}

void far dumpSelected(register window *w)
{
	dumpFor(w, 0);
}

void far openAnotherDump(register window *w)
{
	dumpFor(w, 1);
}
