/* target: ovr160 */
/* opts: -mm -O -d -Y -Z */
/* MEMINFO.C: who has how much memory, for "Get info" */
#include <dos.h>
#include "B5.H"
#include "E1.H"
#include "A3.H"
#include "A4.H"
#include "C1.H"
#include "C3.H"

#define MONITOR_LARGEST	0x1E		/* function of TD386: the largest free block */
#define PSP_END		2
#define KB(paragraphs)	((paragraphs) >> 6)

void far pascal getMemoryInfo(register memoryInfo *to)
{
	unsigned largest, end;
	register int n;

	end = *(unsigned far *)MK_FP(_psp, PSP_END);
	if (monitorRuns) {
		_BX = MONITOR_LARGEST;
		geninterrupt(MONITOR);
		largest = _AX;
	} else
		largest = largestDosBlock();
	to->dos = KB(_psp);
	if (!monitorRuns) {
		to->debugger = KB(FP_SEG(heapStart) - _psp);
		to->symbols = KB(programPsp - FP_SEG(heapStart));
	} else
		to->debugger = to->symbols = 0;
	to->program = isResident ? KB((unsigned)wordAt(programPsp, PSP_END) - programPsp)
		: programState == PS_ENDED ? 0 : KB(end - programPsp - largest);
	to->available = KB(largest);
	to->hasEms = emsSegment != 0;
	if (to->hasEms) {
		to->emsDos = firstEms * 16;
		to->emsDebugger = emsUsed * 16;
		to->emsDos -= overlayPages * 16;
		to->emsDebugger += overlayPages * 16;
		to->emsProgram = (emsPagesInUse() - (firstEms + emsUsed)) * 16;
		if (monitorMapsEms)
			to->emsProgram += emsUsed * 16;
		to->emsAvailable = emsPagesFree() * 16;
	}
	to->dosVersion = bdos(0x30, 0, 0);
	to->hardware = hasHardware;
	{
		register char *changed;

		changed = to->vectorChanged;
		for (n = 0; n < VECTORS; n++)
			/* 1 to 3 are compared with ownVectors, the table that follows startVectors */
			*changed++ = (!monitorRuns && n == 0x21 ? (handler)dosHandler
				: !monitorRuns && n == 9 ? (handler)keyboardHandler
				: ((handler (*)[VECTORS])startVectors)[n >= 1 && n <= 3][n]) != programVectors[n]
				&& FP_SEG(programVectors[n]) >= programPsp;
	}
}
