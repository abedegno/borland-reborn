/* target: seg031 */
/* tprof: seg016 */
/* tdw: seg016_12A4 */
/* td286: seg054 */
/* opts: -mm -O -d -Y -Z */
/* RECTS.C: rectangles, and drawing in a buffer that has the cells of a rectangle of the screen. SCREEN.H says how the places in it are
   counted */
#include "SCREEN.H"

void far pascal fillBuffer(int far *buffer, register rectangle *area, register int cell)
{
	farFillWords(buffer, cell, cellsOf(area));
}

void far pascal fillPart(int far *buffer, register rectangle *area, register rectangle *part, int cell)
{
	int row, width, line, left, first, last;

	width = widthOf(part);
	line = widthOf(area);
	left = part->left - area->left;
	first = part->top - area->top;
	last = part->bottom - area->top;
	for (row = first; row <= last; row++)
		farFillWords(buffer + row * line + left, cell, width);
}

/* changes only the colour of the cells */
void far pascal colourPart(int far *buffer, register rectangle *area, register rectangle *part, int colour)
{
	int row, width;

	width = widthOf(part);
	for (row = part->top; part->bottom >= row; row++) {
		char far *p;
		int n;

		n = width;
		p = (char far *)(buffer + (row - area->top) * widthOf(area) + (part->left - area->left)) + 1;
		while (n--) {
			*p = colour;
			p += 2;
		}
	}
}

/* FROM has the cells of PART only */
void far pascal copyPart(int far *buffer, register rectangle *area, int far *from, register rectangle *part)
{
	int row, width, line, left, first, last;

	width = widthOf(part);
	line = widthOf(area);
	left = part->left - area->left;
	first = part->top - area->top;
	last = part->bottom - area->top;
	for (row = first; row <= last; row++, from += width)
		farMemmove(buffer + row * line + left, from, width * sizeof(int));
}

int far pascal widthOf(register rectangle *r)
{
	return r->right - r->left + 1;
}

int far pascal heightOf(register rectangle *r)
{
	return r->bottom - r->top + 1;
}

/* how many cells it has */
int far pascal cellsOf(register rectangle *r)
{
	return widthOf(r) * heightOf(r);
}

/* N cells downwards. AT is measured from the corner of AREA, here and in the next three */
void far pascal putColumn(int far *buffer, rectangle *area, register place *at, int cell, int n)
{
	int width;

	width = widthOf(area);
	buffer += at->column + at->row * width;
	while (n--) {
		*buffer = cell;
		buffer += width;
	}
}

void far pascal putRow(int far *buffer, rectangle *area, register place *at, int cell, register int n)
{
	buffer += at->column + at->row * widthOf(area);
	while (n--) {
		*buffer = cell;
		buffer++;
	}
}

void far pascal putCell(int far *buffer, rectangle *area, register place *at, register int cell)
{
	buffer[at->column + at->row * widthOf(area)] = cell;
}

int far pascal getCell(int far *buffer, register rectangle *area, register place *at)
{
	return buffer[at->column + at->row * widthOf(area)];
}

/* a box along the edges of AREA */
void far pascal drawBox(int far *buffer, register rectangle *area, register boxCells *cells)
{
	int width, height;
	place at;

	width = widthOf(area);
	height = heightOf(area);
	WHOLE(at) = 0;
	putCell(buffer, area, &at, cells->topLeft);
	at.column++;
	putRow(buffer, area, &at, cells->top, width - 2);
	at.column = width - 1;
	putCell(buffer, area, &at, cells->topRight);
	at.row++;
	putColumn(buffer, area, &at, cells->right, height - 2);
	at.row = height - 1;
	putCell(buffer, area, &at, cells->bottomRight);
	at.column = 1;
	putRow(buffer, area, &at, cells->bottom, width - 2);
	at.column = 0;
	putCell(buffer, area, &at, cells->bottomLeft);
	at.row = 1;
	putColumn(buffer, area, &at, cells->left, height - 2);
}

/* moves R so that it lies between the menu and the last line, and not beyond the right edge */
void far pascal keepInside(register rectangle *r)
{
	int over;
	rectangle screen;

	windowsArea(&screen);
	if (r->top < screen.top) {
		r->bottom += screen.top - r->top;
		r->top = screen.top;
	}
	if ((over = (unsigned char)r->right - screen.right) > 0) {
		r->left -= over;
		r->right -= over;
	}
	if ((over = r->bottom - screen.bottom) > 0) {
		r->top -= over;
		r->bottom -= over;
	}
}

/* TO becomes R, but measured from ORIGIN; and the reverse */
void far pascal subtractPlace(register rectangle *to, register rectangle *r, register place *origin)
{
	FIRST(to) = FIRST(r) - WHOLE(*origin);
	LAST(to) = LAST(r) - WHOLE(*origin);
}

void far pascal addPlace(register rectangle *to, register rectangle *r, register place *origin)
{
	FIRST(to) = FIRST(r) + WHOLE(*origin);
	LAST(to) = LAST(r) + WHOLE(*origin);
}

/* moves P into R, and gives back how far it was moved, as a place */
int far pascal limitPlace(register place *p, register rectangle *r)
{
	place moved;

	moved = *p;
	if (p->column < r->left)
		p->column = r->left;
	else if (p->column > r->right)
		p->column = r->right;
	if (p->row < r->top)
		p->row = r->top;
	else if (p->row > r->bottom)
		p->row = r->bottom;
	return WHOLE(moved) = WHOLE(*p) - WHOLE(moved);
}

/* moves R, whose size stays, so that it begins at TO */
void far pascal moveRectangle(register rectangle *r, register place *to)
{
	LAST(r) += WHOLE(*to) - FIRST(r);
	FIRST(r) = WHOLE(*to);
}

int far pascal isInside(register rectangle *r, register place *p)
{
	return r->left <= p->column && p->column <= r->right && r->top <= p->row && p->row <= r->bottom;
}

/* R becomes a rectangle around WIDTH columns and HEIGHT rows, in the middle of the screen */
void far pascal centreRectangle(register rectangle *r, int width, int height)
{
	int margin;

	windowsArea(r);
	margin = (r->right - r->left - 1 - width) / 2;
	r->right = (r->left += margin) + width + 1;
	margin = (r->bottom - r->top - 1 - height) / 2;
	r->bottom = (r->top += margin) + height + 1;
}

/* R begins where the cursor is */
void far pascal placeAtCursor(register rectangle *r, register place *size)
{
	getPlace((place *)r);
	LAST(r) = FIRST(r) + WHOLE(*size);
}
