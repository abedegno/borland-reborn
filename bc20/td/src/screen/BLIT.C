/* target: seg014 */
/* tprof: seg028 */
/* tdw: seg023_1412 */
/* tdw opts: -mm -2 -WS -O -d -Z -v -Fc -B -Tm2 */
/* td286: seg083 */
/* td286 bc30: seg087 */
/* td286 opts: -Tm2 */
/* opts: -mm -O -d -Y -Z -Tm2 */
/* opts30: -mm -O -Z -d -B -Tm2 */
/* tprof bc30: seg033 */
/* tdw bc30: seg029_0000 */
/* tprofw bc30: seg025_0000 */
/* td bc30: seg014 */
/* BLIT.C: copies a rectangle between a buffer and the screen's memory. On a CGA that shows snow each cell waits for
   the retrace.
   match: -Tm2 makes TASM pass twice, or there is a nop behind the forward jumps. DGROUP: before a variable is only for
   tools/check.py, which sees the segment by it; the bytes are the same without it */
#include "MOUSE.H"

#define CGA_STATUS	0x3DA		/* the port, and its bits */
#define RETRACE		1		/* of a line */
#define VERTICAL	8		/* of the whole screen: there is time for more than one cell */

#ifdef TDW
#define DRAWING	drawingPointer	/* MOUSE.C copies cells for the pointer itself */
#else
#define DRAWING	0
#endif

/* The mouse pointer has to be off while the cells below it change. The two functions that copy hide it, and it is shown again
   here, when the debugger waits or toScreen() is done */
void far showMouseAgain(void)
{
	if (mouseHidden && !DRAWING) {
		showPointer();
		mouseHidden = 0;
	}
}

/* CELLS has the cells of R only */
void far pascal toScreen(int far *cells, rectangle *r)
{
	int row, width, skip;

	width = widthOf(r);
	if (!mouseHidden && !DRAWING) {
		mouseHidden++;
		hidePointer();
	}
	asm push	es
	asm push	si
	asm push	di
	asm mov	es, DGROUP:screenSegment
	asm xor	di, di
	skip = (r->top * COLUMNS + r->left) * 2;
	asm add	di, skip
	skip = (COLUMNS - width) * 2;
	for (row = r->top; r->bottom >= row; row++, cells += width) {
		asm mov	cx, width
		asm cld
		asm cmp	DGROUP:waitRetrace, 0
		asm je	fast
		asm push	ds
		asm lds	si, cells
		asm mov	dx, CGA_STATUS
		asm cli
next:
		asm lodsw
		asm mov	bx, ax
wait:
		asm in	al, dx
		asm test	al, VERTICAL
		asm jne	store
		asm test	al, RETRACE
		asm jne	wait
start:
		asm in	al, dx
		asm test	al, RETRACE
		asm je	start
store:
		asm mov	ax, bx
		asm stosw
		asm loop	next
		asm sti
		asm jmp	short done
fast:
		asm push	ds
		asm lds	si, cells
		asm rep	movsw
done:
		asm pop	ds
		asm add	di, skip
	}
	asm pop	di
	asm pop	si
	asm pop	es
	showMouseAgain();
}

/* the mouse pointer stays hidden, because most callers write to the screen next */
void far pascal fromScreen(int far *cells, rectangle *r)
{
	int segment, skip, row, width;

	width = widthOf(r);
	if (!mouseHidden && !DRAWING) {
		mouseHidden++;
		hidePointer();
	}
	asm push	es
	asm push	si
	asm push	di
	asm les	di, cells
	skip = 0;
	segment = screenSegment;
	skip += (r->top * COLUMNS + r->left) * 2;
	asm mov	si, skip
	skip = (COLUMNS - width) * 2;
	asm mov	bx, segment
	for (row = r->top; r->bottom >= row; row++) {
		asm mov	cx, width
		asm cld
		asm cmp	DGROUP:waitRetrace, 0
		asm je	fast
		asm push	ds
		asm mov	ds, segment
		asm mov	dx, CGA_STATUS
		asm cli
wait:
		asm in	al, dx
		asm test	al, VERTICAL
		asm jne	store
		asm test	al, RETRACE
		asm jne	wait
start:
		asm in	al, dx
		asm test	al, RETRACE
		asm je	start
store:
		asm movsw
		asm loop	wait
		asm sti
		asm jmp	short done
fast:
		asm push	ds
		asm mov	ds, segment
		asm rep	movsw
done:
		asm pop	ds
		asm add	si, skip
	}
	asm pop	di
	asm pop	si
	asm pop	es
}
