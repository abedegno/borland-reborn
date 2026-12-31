/* target: ovr160 */
/* tprof: ovr114 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr123 */
/* td bc30: ovr167 */
/* MEMINFO.C: who has how much memory, for "Get info" */
#include <dos.h>
#include "GETINFO.H"
#include "HWBREAK.H"
#include "TOOLS.H"

#define DOS_VERSION	0x30		/* a function of DOS */
#define KEYBOARD_IRQ	9		/* interrupts */
#define DOS_CALL	0x21
#define MONITOR_LARGEST	0x1E		/* function of TD386: the largest free block */
#define KB(paragraphs)	((paragraphs) >> 6)	/* 64 of 16 bytes */
#define EMS_PAGE	16		/* KB */

void far pascal getMemoryInfo(memoryInfo *to)
{
	unsigned largest, end;

	end = *(unsigned far *)MK_FP(_psp, PSP_END);
	if (monitorRuns) {
		_BX = MONITOR_LARGEST;
		geninterrupt(MONITOR);
		largest = _AX;
	} else
		largest = largestDosBlock();
	to->dos = KB(_psp);
	if (!monitorRuns) {
		to->debugger = KB(FP_SEG(startOfHeap) - _psp);
#ifdef PROFILER
		if (programPsp == 0)
			to->symbols = 0;
		else
			to->symbols = KB(programPsp - FP_SEG(startOfHeap));
#else
		to->symbols = KB(programPsp - FP_SEG(startOfHeap));
#endif
	} else
		to->debugger = to->symbols = 0;
#ifdef PROFILER
	if (programPsp == 0)
		to->program = 0;
	else
		to->program = programState == PS_ENDED ? 0 : KB(end - programPsp - largest);
#else
	to->program = isResident ? KB((unsigned)wordAt(programPsp, PSP_END) - programPsp)
		: programState == PS_ENDED ? 0 : KB(end - programPsp - largest);
#endif
	to->available = KB(largest);
	to->hasEms = emsSegment != 0;
	if (to->hasEms) {
		to->emsDos = usedEms * EMS_PAGE;
		to->emsDebugger = ownPages * EMS_PAGE;
		to->emsDos -= overlayPages * EMS_PAGE;
		to->emsDebugger += overlayPages * EMS_PAGE;
		to->emsProgram = (emsPagesInUse() - (usedEms + ownPages)) * EMS_PAGE;
		if (td386HandlesEmsPages)
			to->emsProgram += ownPages * EMS_PAGE;
		to->emsAvailable = emsPagesFree() * EMS_PAGE;
	}
	to->dosVersion = bdos(DOS_VERSION, 0, 0);
#ifndef PROFILER
	to->hardware = hasHardware;
#endif
	{
		int n;
		char *changed;

		changed = to->vectorChanged;
		for (n = 0; n < VECTORS; n++)
			/* 1 to 3 are compared with the debugger's own, the others with those from before it */
			*changed++ = (!monitorRuns && n == DOS_CALL ? (handler)dosHandler
				: !monitorRuns && n == KEYBOARD_IRQ ? (handler)keyboardHandler
				: debuggerVectors[n >= 1 && n <= 3 ? OWN : EARLIEST][n]) != programVectors[n]
				&& FP_SEG(programVectors[n]) >= programPsp;
	}
}
