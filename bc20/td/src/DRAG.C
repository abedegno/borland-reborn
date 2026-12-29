/* target: ovr169 */
/* tprof: ovr120 */
/* opts: -mm -O -d -Y -Z */
/* DRAG.C: moves or sizes a window by an outline, with the keys or the mouse */
#include "MOUSE.H"
#include "MENUS.H"
#include "TEXTS.H"

/* variables that the headers declare */
char dragging;
char unusedText[8];			/* nothing was found that uses it */

int *rowCells;	/* 9DC8h: the cells of a horizontal line as wide as the screen */
int *downCells;		/* 9DCAh: and of a vertical one */
int *coveredCells;	/* 9DCCh: what the outline covers */

/* ---- the last line of the screen: with the keys, and with the mouse */
hint moveKeys[] = {
	{ f1Text, helpTitle, K_F1 },
	{ "\030\031\033\032", moveText },
	{ "\021\304\331", "Done", K_ENTER },
	{ "Shift arrows", "Resize" },
	{ escText, abortText, K_ESC },
	{ 0 }
};
hint moveShiftKeys[] = {
	{ "Shift: \031\032", "Expand window" },
	{ "\030\033", "Contract window" },
	{ 0 }
};
struct hints dragHints = { moveKeys, altKeys, 0, moveShiftKeys };

hint sizeKeys[] = {
	{ f1Text, helpTitle, K_F1 },
	{ "\030\031\033\032", moveText },
	{ "\021\304\331", "Done", K_ENTER },
	{ escText, abortText, K_ESC },
	{ 0 }
};
struct hints sizeHints = { sizeKeys, altKeys };

/* an outline with its first corner at AT */
static void near pascal drawOutline(int width, int height, register place *at)
{
	rectangle r;
	unsigned char colour;

	colour = colourSets->symbol | colourSets->background2;
	FIRST(&r) = LAST(&r) = WHOLE(*at);
	r.right = width + r.right - 2;
	cellToScreen(CELLOF(colour, topLeftCorner), (place *)&r);
	r.left++;
	toScreen(rowCells, &r);
	r.bottom = r.top = height + r.top - 1;
	toScreen(rowCells, &r);
	r.left--;
	cellToScreen(CELLOF(colour, bottomLeftCorner), (place *)&r);
	FIRST(&r) = LAST(&r) = WHOLE(*at);
	r.top++;
	r.bottom = height + r.bottom - 2;
	toScreen(downCells, &r);
	r.left = r.right = width + r.right - 1;
	toScreen(downCells, &r);
	r.top--;
	cellToScreen(CELLOF(colour, topRightCorner), (place *)&r);
	r.top = height + r.top - 1;
	cellToScreen(CELLOF(colour, bottomRightCorner), (place *)&r);
}

/* change FRAME until Enter, Esc or the release of the button; 1 when the change is to be made. The arrows move it.
   With Shift they move only the last corner, which makes it larger or smaller; so does the mouse when "dragging"
   is DR_KEYS */
static int near pascal dragFrame(register rectangle *frame, place *least, char shadowed)
{
	unsigned char colour;
	hintTable hints;
	rectangle area;			/* where the last corner may be */
	int cursor;
	char buttons, before;
	char pressed;			/* the mouse began it */
	place mouse;
	int moved;
	mouseEvent *e;
	register place *corner;

	colour = colourSets->symbol | colourSets->background2;
	cursor = hideCursor();
	windowsArea(&area);
	if (shadowed)
		LAST(&area) -= 0x102;
	coveredCells = newZeroed((widthOf(&area) + heightOf(&area)) * 2 * sizeof(int));
	rowCells = newZeroed(area.right * sizeof(int));
	downCells = newZeroed(area.bottom * sizeof(int));
	if (downCells == 0 || rowCells == 0 || coveredCells == 0) {
		dispose(rowCells);
		dispose(downCells);
		dispose(coveredCells);
		outOfMemory();
		return 0;
	}
	fillWords(rowCells, CELLOF(colour, horizontalLine), area.right);
	fillWords(downCells, CELLOF(colour, verticalLine), area.bottom);
	corner = (place *)&frame->right;
	FIRST(&area) = FIRST(frame) + WHOLE(*least);
	hints = dragging == DR_KEYS ? setHints(&dragHints) : setHints(&sizeHints);
	e = lastMouseEvent();
	pressed = e->buttons & MB_LEFT;
	mouse = e->at;
	buttons = before = e->buttons;
	for (;;) {
		rectangle *old;
		place by;
		int key;
		int known;
		place wanted, corrected;

		old = frame;
		key = 0;
		known = 1;
		WHOLE(by) = 0;
		moved = limitPlace(corner, &area);
		if (pressed && (e->buttons & MB_LEFT)) {
			WHOLE(mouse) += moved;
			if (moved)
				moveMouse(&mouse);
		}
		borderToScreen(coveredCells, frame, (place *)old, 1);
		drawOutline(widthOf(frame), heightOf(frame), (place *)old);
		while (key == 0) {
			if ((e = nextMouseEvent()) != 0) {
				if (!pressed && (e->buttons & MB_LEFT))
					key = K_ENTER;
				else if ((e->buttons & MB_LEFT) && (e->changed & MB_LEFT)) {
					by.column = e->at.column - mouse.column;
					by.row = e->at.row - mouse.row;
					mouse = e->at;
					key = K_MOUSE;
				}
				buttons = e->buttons;
			}
			if ((before & MB_LEFT) && !buttons)
				key = K_ENTER;
			else if (keyWaits()) {
				key = readKey();
				if (pressed)
					key = 0;
			}
			before = buttons;
		}
		borderToScreen(coveredCells, frame, (place *)old, 0);
		if (menuPressed())
			key = K_MENU;
		switch (key) {
		case K_DOWN:
		case K_CTRL_X:
			by.row = 1;
			break;
		case K_LEFT:
		case K_CTRL_S:
			by.column = -1;
			break;
		case K_RIGHT:
		case K_CTRL_D:
			by.column = 1;
			break;
		case K_TAB:
			by.column = smaller(8, area.right - corner->column);
			break;
		case K_SHIFT_TAB:
			by.column = -smaller(frame->left, 8);
			break;
		case K_UP:
		case K_CTRL_E:
			by.row = -1;
			break;
		case K_HOME:
			by.column = -frame->left;
			break;
		case K_END:
			by.column = area.right - corner->column;
			break;
		case K_PGUP:
			by.row = 1 - frame->top;
			break;
		case K_PGDN:
			by.row = area.bottom - corner->row;
			break;
		case K_ESC:
		case K_ENTER:
		case K_MENU:
			dispose(rowCells);
			dispose(downCells);
			dispose(coveredCells);
			setHints(hints);
			setCursorShown(cursor);
			if (key == K_ENTER)
				return 1;
			return 0;
		default:
			if (dragging == DR_KEYS) {
				switch (key) {
				case K_SHIFT_LEFT:
					corner->column--;
					break;
				case K_SHIFT_RIGHT:
					corner->column++;
					break;
				case K_SHIFT_UP:
					corner->row--;
					break;
				case K_SHIFT_DOWN:
					corner->row++;
					break;
				case K_SHIFT_HOME:
					corner->column = area.left;
					break;
				case K_SHIFT_END:
					corner->column = area.right;
					break;
				case K_SHIFT_PGUP:
					corner->row = area.top;
					break;
				case K_SHIFT_PGDN:
					corner->row = area.bottom;
					break;
				default:
					known = 0;
					break;
				}
			} else
				known = 0;
			if (known == 0)
				errorBeep();
			break;
		case K_MOUSE:
			break;
		}
		if (key == K_MOUSE && dragging == DR_KEYS && pressed) {
			corner->column += by.column;
			corner->row += by.row;
			continue;
		}
		wanted = by;
		if (frame->right + by.column > area.right)
			by.column = area.right - frame->right;
		if (frame->left + by.column < 0)
			by.column = -frame->left;
		if (frame->bottom + by.row > area.bottom)
			by.row = area.bottom - frame->bottom;
		if (frame->top + by.row < 1)
			by.row = 1 - frame->top;
		if (pressed && (buttons & MB_LEFT)) {
			corrected.column = by.column - wanted.column;
			corrected.row = by.row - wanted.row;
			mouse.column += corrected.column;
			mouse.row += corrected.row;
			if (WHOLE(corrected))
				moveMouse(&mouse);
		}
		frame->right += by.column;
		frame->bottom += by.row;
		frame->left += by.column;
		frame->top += by.row;
		area.left += by.column;
		area.top += by.row;
	}
}

/* move or size a window: TO becomes its new frame, FRAME is the old one. No smaller than LEAST; HELP is the help
   text for the time. 0 when it was given up */
int far pascal dragWindow(register rectangle *to, register rectangle *frame, place *least, int help, char hasShadow)
{
	*to = *frame;
	helpNumber = help;
	return dragFrame(to, least, hasShadow);
}
