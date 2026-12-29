/* target: seg012 */
/* tprof: seg040 */
/* opts: -mm -O -d -Y -Z */
/* COVERED.C: areas of memory for the contents of windows, in one block that is kept without gaps, and the message
   that memory is out. The block is in the far heap, or in expanded memory */
#include <dos.h>
#include "MESSAGES.H"
#include "COMMANDS.H"
#include "DIALOG.H"
#include "EMS.H"
#include "STARTUP.H"

/* variables that the headers declare */
unsigned areaSize;
void *keptInReserve;
unsigned char areaInReserve;
char memoryMessageShows, blockPages;
unsigned blockStart, blockSegment;
char savesInEms;
unsigned limitOfBlock;

#define AREAS		32
#define FREE		0xFFFF

unsigned areas[AREAS] = {		/* where each one begins; area 1 is the first */
	FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE,
	FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE
};
int numberOfAreas;

void far outOfMemory(void)
{
	char oldRedraw = redraw;
	register int oldHelp = helpNumber;

	if (memoryMessageShows == 0 && resizing == 0 && programShown == 0) {
		redraw = 0;
		memoryMessageShows = 1;
		dispose(keptInReserve);
		closeMenu();
		showMessage(&messages[NOT_ENOUGH_MEMORY]);
		keptInReserve = newZeroed(RESERVE);
		memoryMessageShows = 0;
		redraw = oldRedraw;
		helpNumber = oldHelp;
#ifndef INSTALLER
		updateScreen(0);
#endif
	}
}

/* an area of SIZE bytes at the end of the others, or 0. The last 2 KB are for menus and dialog boxes */
static int near pascal newArea(register int size)
{
	register unsigned char n = 0;

	if (memoryMessageShows)
		return areaInReserve;
	if (numberOfAreas < AREAS && blockStart + (menusOpen || dialogDepth ? areaSize : areaSize - 2048) > limitOfBlock + size) {
		while (areas[n] != FREE)
			n++;
		numberOfAreas++;
		areas[n] = limitOfBlock;
		n++;
		limitOfBlock += size;
	}
	return n;
}

/* an area for CELLS cells, or 0 */
unsigned char far pascal takeArea(register int cells)
{
	unsigned char area;

	cells *= 2;
	if (!(area = newArea(cells))) {
		forgetClosed();
		area = newArea(cells);
	}
	return area;
}

/* give an area back, and close the gap */
void far pascal freeArea(unsigned char area, register int cells)
{
	char far *p;
	register int i;

	if (area && area != areaInReserve) {
		cells *= 2;
		numberOfAreas--;
		area--;
		p = areaAt(area + 1);
		farMemmove(p, p + cells, limitOfBlock - areas[area] - cells);
		limitOfBlock -= cells;
		for (i = 0; i < AREAS; i++)
			if (areas[i] != FREE && areas[i] > areas[area])
				areas[i] -= cells;
		areas[area] = FREE;
	}
}

void far * far pascal areaAt(register unsigned char area)
{
#ifndef INSTALLER
	int i;

	if (savesInEms) {
		for (i = 0; i < blockPages; i++)
			mapPage(savedEms, i, i, blockPages);
		forgetSymbolPage();
	}
#endif
	return MK_FP(blockSegment, areas[area - 1]);
}
