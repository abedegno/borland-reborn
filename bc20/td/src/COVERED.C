/* target: seg012 */
/* tprof: seg040 */
/* tdw: seg002_010C */
/* opts: -mm -O -d -Y -Z */
/* COVERED.C: areas of memory for the cells of the windows, and the message "Not enough memory". The areas lie in one block without
   gaps: when one is given back, those behind it move, so areaAt() has to be called each time. The block is in the far heap
   or in expanded memory (STARTUP.C) */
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
address blockAddress;
char savesInEms;
unsigned limitOfBlock;

#define AREAS		32
#define FREE		0xFFFF			/* in areas[]: there is no such area */
#define KEPT_FOR_BOXES	2048			/* bytes that only menus and dialog boxes may use */

unsigned areas[AREAS] = {		/* the offsets where they begin. Area 1 is areas[0] */
	FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE,
	FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE, FREE
};
int numberOfAreas;

/* Shows the message. It needs memory itself, so a block in reserve is given back for it */
void far outOfMemory(void)
{
	char oldRedraw = redraw;
	register int oldHelp = helpId;

	if (memoryMessageShows == 0 && resizing == 0 && programShown == 0) {
		redraw = 0;
		memoryMessageShows = 1;
		dispose(keptInReserve);
		closeMenu();
		showMessage(&messages[NOT_ENOUGH_MEMORY]);
		keptInReserve = newZeroed(RESERVE);
		memoryMessageShows = 0;
		redraw = oldRedraw;
		helpId = oldHelp;
#ifndef INSTALLER
		updateScreen(0);
#endif
	}
}

/* an area of SIZE bytes behind the others, or 0. While the message about memory shows, it gets the area that is kept for it */
static int near pascal newArea(register int size)
{
	register unsigned char n = 0;

	if (memoryMessageShows)
		return areaInReserve;
	if (numberOfAreas < AREAS && blockAddress.offset + (menusOpen || dialogDepth ? areaSize : areaSize - KEPT_FOR_BOXES) > limitOfBlock + size) {
		while (areas[n] != FREE)
			n++;
		numberOfAreas++;
		areas[n] = limitOfBlock;
		n++;
		limitOfBlock += size;
	}
	return n;
}

/* an area for CELLS cells, or 0. If there is no room, the window that "Undo close" could bring back is given up */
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

/* gives an area back and closes the gap */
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

/* where an area is now. In expanded memory all pages of the block are brought in first */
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
	return MK_FP(blockAddress.segment, areas[area - 1]);
}
