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

#define AREAS		32
#define FREE		0xFFFF

unsigned areas[AREAS] = {		/* where each one begins; area 1 is the first */
	FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE,
	FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE
};
int areaCount;

void far outOfMemory(void)
{
	char oldRedraw = redraw;
	register int oldHelp = helpNumber;

	if (outOfMemoryShows == 0 && resizing == 0 && programShown == 0) {
		redraw = 0;
		outOfMemoryShows = 1;
		dispose(reserve);
		closeMenu();
		showMessage(&messages[NOT_ENOUGH_MEMORY]);
		reserve = newZeroed(RESERVE);
		outOfMemoryShows = 0;
		redraw = oldRedraw;
		helpNumber = oldHelp;
		updateScreen(0);
	}
}

/* an area of SIZE bytes at the end of the others, or 0. The last 2 KB are for menus and dialog boxes */
static int near pascal newArea(register int size)
{
	register unsigned char n = 0;

	if (outOfMemoryShows)
		return spareArea;
	if (areaCount < AREAS && blockStart + (menusOpen || dialogDepth ? blockSize : blockSize - 2048) > blockEnd + size) {
		while (areas[n] != FREE)
			n++;
		areaCount++;
		areas[n] = blockEnd;
		n++;
		blockEnd += size;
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

	if (area && area != spareArea) {
		cells *= 2;
		areaCount--;
		area--;
		p = areaAt(area + 1);
		farMemmove(p, p + cells, blockEnd - areas[area] - cells);
		blockEnd -= cells;
		for (i = 0; i < AREAS; i++)
			if (areas[i] != FREE && areas[i] > areas[area])
				areas[i] -= cells;
		areas[area] = FREE;
	}
}

void far * far pascal areaAt(unsigned char area)
{
	int i;

	if (savedAreasInEms) {
		for (i = 0; i < blockPages; i++)
			mapPage(savedEms, i, i, blockPages);
		forgetSymbolPage();
	}
	return MK_FP(blockSegment, areas[area - 1]);
}
