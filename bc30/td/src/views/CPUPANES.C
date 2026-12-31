/* td286 bc30: seg014 */
/* tdw bc30: seg049_0000 */
/* td bc30: ovr104 */
/* CPUPANES.C: the panes of the CPU window for the program's code, registers, flags, stack and data. The Registers and the Dump window
   have some of them, too. Up to 2.x this was a part of CPUWIN.C, which has the commands of the local menus and opens the windows */
#include "WINDOWS.H"
#include "SYMBOLS.H"
#include "PROGRAM.H"
#include "TEXTS.H"
#include "COMMANDS.H"
#include "ASSEMBLE.H"
#include "OVERLAYS.H"
#include "BREAKS.H"
#include "INSPECT.H"
#include "CPUPARTS.H"
#include "TOOLS.H"
#include "MOUSE.H"
#include "REMOTE.H"
#include "VECTORS.H"
#include "FILEVIEW.H"
#include "CLIPBRD.H"

/* match: called above their definitions. The far one has to be declared static, or Turbo C 2.01 calls it in another way */
static void near pascal followCursor(window *w, memoryPane *p);
static void near pascal drawMemoryLine(window *w, memoryPane *p, int line);
static int near pascal lastColumn(window *w, memoryPane *p, int height);
static void near pascal moveMemoryCursor(window *w, memoryPane *p, int row, int column, int lines, int widest, int isData);
static void near pascal remakePane(window *w, memoryPane *p);
static void near pascal dropSelection(window *w, cpuData *d, memoryPane *p);
static int near pascal byteAtColumn(int column, char display, char *character, char *digit, char columns);
#ifdef TD286
static void far pascal selectionChanged(window *w, cpuData *d, memoryPane *p);
#endif

#define SLOW_DELAY	4		/* ticks until a pane is scrolled for the first time when the mouse has left it */

/* the attribute of what is selected. The palettes without colours are the ones with windows that throw no shadow */
#define MARKED(w)	((w)->colours->flat ? (w)->colours->selectedText | (w)->colours->background2 \
				: (w)->colours->selectedText | (w)->colours->background)
#define PLAIN(w)	((w)->colours->text | (w)->colours->background)

/* by DA_ */
char itemWidths[8] = { 3, 5, 9, 22, 22, 22, 22, 22 };	/* columns that a value takes */
char itemTypes[8] = { TYPE_UCHAR, TYPE_UINT, TYPE_ULONG, TYPE_COMP, TYPE_FLOAT, TYPE_REAL48, TYPE_DOUBLE, TYPE_EXTENDED };
char lineBytes[8] = { 8, 8, 8, 8, 8, 6, 8, 10 };
char lineItems[8] = { 8, 4, 2, 1, 2, 1, 1, 1 };	/* values in lineBytes[] */

#define PLACE(r)	(int)&((struct regs *)0)->r
registerEntry registers86[13] = {
	{ axText, PLACE(eax) }, { bxText, PLACE(ebx) }, { cxText, PLACE(ecx) }, { dxText, PLACE(edx) }, { siText, PLACE(esi) },
	{ diText, PLACE(edi) }, { bpText, PLACE(ebp) }, { spText, PLACE(esp) }, { dsText, PLACE(ds) }, { esText, PLACE(es) },
	{ ssText, PLACE(ss) }, { csText, PLACE(cs) }, { ipText, PLACE(ip) }
};
registerEntry registers386[15] = {
	{ eaxText, PLACE(eax) }, { ebxText, PLACE(ebx) }, { ecxText, PLACE(ecx) }, { edxText, PLACE(edx) }, { esiText, PLACE(esi) },
	{ ediText, PLACE(edi) }, { ebpText, PLACE(ebp) }, { espText, PLACE(esp) }, { dsText, PLACE(ds) }, { esText, PLACE(es) },
	{ fsText, PLACE(fs) }, { gsText, PLACE(gs) }, { ssText, PLACE(ss) }, { csText, PLACE(cs) }, { ipText, PLACE(ip) }
};

/* which segment registers putPlace() looks at, and in which order; the last two only on a 386.
   bug (read, not run): the code pane has CS twice more there, where the others have FS and GS */
char stackOrder[6] = { SP_SS, SP_DS, SP_ES, SP_CS, SP_FS, SP_GS };
char codeOrder[6] = { SP_CS, SP_DS, SP_ES, SP_SS, SP_CS, SP_CS };
char dataOrder[6] = { SP_DS, SP_ES, SP_SS, SP_CS, SP_FS, SP_GS };

char flagLetters[8] = { 'c', 'z', 's', 'o', 'p', 'a', 'i', 'd' };
#define FLAG_AUXILIARY	0x10		/* DISASM.H has the others */
#define FLAG_INTERRUPTS	0x200
#define FLAG_DIRECTION	0x400
int flagMasks[8] = { FLAG_CARRY, FLAG_ZERO, FLAG_SIGN, FLAG_OVERFLOW, FLAG_PARITY, FLAG_AUXILIARY, FLAG_INTERRUPTS, FLAG_DIRECTION };

#ifndef TD286				/* match: the order of the variables */
static char lineOfPane[LINE_ROOM + 1];		/* a line, until it is copied to its place in the list */
static char skipLabel;				/* codeLine() has made a line with a name, so the next one is the instruction */
#else
static char skipLabel;				/* codeLine() has made a line with a name, so the next one is the instruction */
static char lineOfPane[LINE_ROOM + 1];		/* a line, until it is copied to its place in the list */
#endif

/* how many times lineBytes[] a line of the data pane has */
int far pascal dataHalves(window *w, char display)
{
	return insideWidth(w) > WIDE_DATA && display != DA_FLOAT ? 2 : 1;
}

void far showRegisters(window *w, int what)
{
	cpuData *d = CPU(w);

	selectPane(w, d->registersPane);
	showList(w, d->registers, what);
}

/* are the SIZE bytes that the pane shows other ones than the last time? Always, when that is not known */
int far memoryChanged(memoryPane *p, int size)
{
#ifndef TD286
	int differs = 1;
	int sum1, sum2;
#else
	int sum1, sum2;
	int differs = 1;
#endif

	if (size == 0)
		return 0;
	if (!p->changed && codeSums(&p->at, size, &sum1, &sum2)) {
		if (p->summed && p->sum1 == sum1 && p->sum2 == sum2)
			differs = 0;
		else {
			p->sum1 = sum1;
			p->sum2 = sum2;
		}
		p->summed = 1;
	} else
		p->summed = 0;
	return differs;
}

/* how far line N of the code pane is from the first one */
int far countBytesBefore(window *w, int n)
{
	int sum, i;
	unsigned char *p = CPU(w)->lengths;

	for (sum = i = 0; i < n; i++)
		sum += *p++;
	return sum;
}

/* make the lines of the code pane again */
void far dropCodeLines(cpuData *d)
{
	d->code.changed = 1;
	d->programLine = 0;
}

/* the show function of the panes with memory. Only the data pane has a cursor, the others a coloured line, and what the operand of its
   instruction has in memory stands in the frame above */
#ifndef TD286
static
#endif
void far redrawLinesOfMemory(window *w, memoryPane *p, int what)
{
	place at;
	int height;

	height = insideHeight(w);
	at.column = 0;
	followCursor(w, p);
	if (what == PS_DRAW) {
		if (p->changed && p->lines)
			prepareLineTexts(w, p, 0, height);
		for (at.row = 0; at.row < height; at.row++)
			drawMemoryLine(w, p, at.row);
		if (w != frontWindow || redraw)
			redraw = 1;
		else {
			showLines(w);
			markLine(w, PM_SHOW);
		}
	} else {
		cpuData *d;
		int isCurrent;
		int width;
		int widest;
		char text[LINE_ROOM];
		char isCode, isData;
		char colour;

		d = CPU(w);
		isCurrent = w == frontWindow;
		width = insideWidth(w);
		widest = lastColumn(w, p, height);
		isCode = p == &d->code;
		isData = &d->data == p;
		colour = p->selecting && !isData ? MARKED(w) : PLAIN(w);
		if (p->row >= height)
			p->row = height - 1;
		if (p->column > widest)
			p->column = widest;
		if (what == PS_ENTER && isCurrent) {
			if (isData)
				showCursor();
			else {
				hideCursor();
				colour = w->colours->selectedText | w->colours->background2;
			}
		} else if (isCode)
			colour = findColourOfLine(w, p->row);
		if (!isData) {
			colourLine(w, p->row, colour);
			showLine(w, p->row);
		}
		if (isCode && what == PS_ENTER) {
			address from;

			from = p->at;
			from.offset += countBytesBefore(w, p->row);
			disassemble(&from, text, LINE_ROOM - 1);
		}
		WHOLE(at) = FIRST(&w->inside);
		if (isCurrent) {
			place cursor;

			WHOLE(cursor) = FIRST(&w->inside);
			cursor.row += p->row;
			cursor.column += smaller(p->column, width - 1);
			placeCursor(&cursor);
			if (isCode) {
				int column;
				int frame;
				int length;
				int far *cells;
				place behind;

				column = strlen(w->title) + 6;
				frame = w->colours->frame | w->colours->background;
				length = strlen(contentValue);
				cells = (int far *)areaAt(w->image) + column;
				if (what != PS_LEAVE)
					width -= length;
				while (column++ <= width)
					*cells++ = CELL(frame, 0xCD);
				if (what == PS_ENTER) {
					behind.column = width;
					behind.row = -1;
					w->attribute = frame;
					putText(w, &behind, contentValue);
				}
				showLine(w, -1);
			}
		}
	}
}

void far showProgramCode(window *w, int what)
{
	cpuData *d = CPU(w);

	selectPane(w, CODE_PANE);
	if (what == PS_DRAW) {
		if (memoryChanged(&d->code, countBytesBefore(w, insideHeight(w))))
			dropCodeLines(d);
		showLineOfProgram(w);
	}
	redrawLinesOfMemory(w, &d->code, what);
}

void far showDumpInPane(window *w, int what)
{
	char columns;
	int bytes;
	cpuData *d = CPU(w);

	columns = dataHalves(w, d->display);
	bytes = lineBytes[d->display] * columns;
	selectPane(w, d->dataPane);
	if (what == PS_DRAW && memoryChanged(&d->data, bytes * insideHeight(w)))
		d->data.changed = 1;
	redrawLinesOfMemory(w, &d->data, what);
}

void far showStackRows(window *w, int what)
{
	cpuData *d = CPU(w);

	selectPane(w, STACK_PANE);
	if (what == PS_DRAW && memoryChanged(&d->stack, insideHeight(w) * 2))
		d->stack.changed = 1;
	redrawLinesOfMemory(w, &d->stack, what);
}

void far showFlagsOfCpu(window *w, int what)
{
	cpuData *d = CPU(w);

	selectPane(w, d->flagsPane);
	showList(w, d->flags, what);
}

#ifndef TD286
void far showSelectors(window *w, int what)
{
	cpuData *d = CPU(w);

	selectPane(w, SELECTORS_PANE);
	redrawLinesOfMemory(w, &d->selectors, what);
}
#endif

int far pressedInRegisters(window *w, int key)
{
	return listKey(w, CPU(w)->registers, key);
}

/* the key function of the panes with memory */
#ifndef TD286
static
#endif
int far obeyMemoryPaneKey(window *w, memoryPane *p, unsigned key)
{
	cpuData *d;
	int last, width;
	int answer;
	char column, row;
	long lines;
	int widest;

	d = CPU(w);
	last = insideHeight(w) - 1;
	width = insideWidth(w);
	answer = 1;
	column = p->column;
	row = p->row;
	lines = 0;
	widest = lastColumn(w, p, last + 1);
	if (key & K_MOUSE) {
		if (&d->data != p || (column = (key & 0x7FFF) >> 8) >= TEXT_COLUMN)
			row = key;
		else {
			column = p->column;
			answer = 0;
		}
	} else if (!moveByKey(key, &column, &row, &lines, last, width / 4))
		switch (key) {
		case K_HOME:
			column = TEXT_COLUMN;
			break;
		case K_END:
			column = widest;
			break;
		case K_CTRL_PGUP:
			p->at.offset = 0;
			remakePane(w, p);
			break;
		case K_CTRL_A:
		case K_CTRL_LEFT:
			p->at.offset -= 2;
		case K_CTRL_F:
		case K_CTRL_RIGHT:
			p->at.offset++;
			remakePane(w, p);
			break;
		case K_INS:
			if (p->selecting)
				p->selecting = 0;
			else
				p->selecting = 1;
			selectionChanged(w, d, p);
			break;
		case K_CLICK:
			{
#ifndef TD286
				mouseEvent *e;
				int where;
				place at;
				int now;
				int startColumn;
				int startRow;
				int slow;			/* the pointer has just left the pane */
#else
				int now;
				int startColumn, startRow;
				int slow;			/* the pointer has just left the pane */
				mouseEvent *e;
				int where;
				place at;
#endif

				e = lastMouseEvent();
				at = e->at;
#ifndef TD286
				if ((where = paneAt(w, &at, 0)) < 0)
					goto outside;
#else
				if ((where = paneAt(w, &at, 0)) < 0)
					return 0;
#endif
				at.row = where;
				at.column = where >> 8;
				if (&d->data == p && at.column < TEXT_COLUMN)
					return 0;
				if (p == &d->code && at.column < 2) {
					dropSelection(w, d, p);
					clickBreakpoint(w, &p->row);
					return 0;
				}
				startColumn = at.column;
				startRow = at.row;
				slow = 1;
				dropSelection(w, d, p);
				mouseSetsPlace = 1;
				for (;;) {
					if ((e = nextMouseEvent()) != 0) {
						at = e->at;
						if (isRelease(e))
							break;
						if ((now = paneAt(w, &at, 0)) >= 0) {
							slow = 1;
							at.row = now;
							at.column = now >> 8;
							if (e->changed & ME_MOVED) {
								if (!p->selecting) {
									p->selecting = 1;
									selectionChanged(w, d, p);
								}
								obeyMemoryPaneKey(w, p, now | K_MOUSE);
							}
						} else if ((now = keyAboveBelow(e, w)) != 0 || (now = keyLeftRight(e, w)) != 0) {
							obeyMemoryPaneKey(w, p, now);
							waitTicks(slow ? SLOW_DELAY : 1);
							slow = 0;
						}
					}
				}
				if (at.column == startColumn && at.row == startRow)
					dropSelection(w, d, p);
				mouseSetsPlace = 0;
#ifndef TD286
				return 0;
#endif
			}
#ifndef TD286
outside:
#endif
		default:
			return 0;
		}
	moveMemoryCursor(w, p, row, column, lines, widest, &d->data == p);
	return answer;
}

int far codePaneTakesKey(window *w, int key)
{
	return obeyMemoryPaneKey(w, &CPU(w)->code, key);
}

int far keyDump(window *w, int key)
{
	return obeyMemoryPaneKey(w, &CPU(w)->data, key);
}

int far stackGetsKey(window *w, int key)
{
	return obeyMemoryPaneKey(w, &CPU(w)->stack, key);
}

int far flagsTakesKey(window *w, int key)
{
	if (key == K_ENTER || (key & 0xFF) == ' ')
		return alterSelectedFlag(w);
	return listKey(w, CPU(w)->flags, key);
}

#ifndef TD286
/* for Enter there is no return value of its own: it is what examineSelector() leaves in AX */
int far selectorsTakeKey(window *w, int key)
{
	if (key == K_ENTER)
		examineSelector(w);
	else
		return obeyMemoryPaneKey(w, &CPU(w)->selectors, key);
}
#endif

int far scrollRegisterList(window *w, int what)
{
	if (what == PM_SHOW || what == PM_HIDE)
		what |= BA_DRAW_VERTICAL;	/* the list pane sees only the vertical bar */
	else if (what & PM_SIDEWAYS)
		return 0;
	return markCurrentItem(w, CPU(w)->registers, what, 0);
}

/* the scroll bars. The vertical one stands for the whole segment */
#ifndef TD286
static
#endif
int far trackMemoryBars(window *w, memoryPane *p, int what)
{
	cpuData *d;
	int key;
	int lineAt;
	int height, width;
	int columnAt;
	int first;
	int others;
	rectangle vertical, horizontal;
	place at;
	int widest;
	int lines, column;

	d = CPU(w);
	key = 1;
	first = 0;
	others = 0;
	widest = lastColumn(w, p, insideHeight(w));
	lines = 0;
	column = p->column;
	barAreas(w, &vertical, &horizontal);
#ifndef TD286
	lineAt = (height = heightOf(&vertical) - 2) > 1
#else
	height = heightOf(&vertical) - 2;
	lineAt = height > 1
#endif
		? (p->at.offset * (long)height + height / 2 - 1) / 0x10000L + 1
		: 0;
	if (&d->stack == p)
		columnAt = -1;
	else {
		width = widthOf(&horizontal) - 2;
		if (widest > TEXT_COLUMN + 1)
			columnAt = p->column == widest ? width
				: larger(0, width * (p->column - TEXT_COLUMN) / (widest - (TEXT_COLUMN - 1)) + 1);
		else
			columnAt = 0;
	}
	if ((what & PM_VALUE_U) > PM_LINE) {
		int to;

		if (what & PM_SIDEWAYS) {
			to = (what & PM_VALUE_U) - PM_LINE;
			p->column = (widest - (TEXT_COLUMN - 1)) * (to - 1) / width + TEXT_COLUMN;
		} else {
			to = what - PM_LINE;
			p->at.offset = (height / 2 + 0x10000L) * (to - 1) / height;
		}
		p->changed = 1;
		drawPane(w, w->pane);
		markLine(w, PM_SHOW);
	} else
		for (;;) {
			others = 0;
			key = useBars(w, what, &at, &vertical, &horizontal, lineAt, columnAt);
			if (first == 0 || key == first)
				switch (key) {
				case K_UP:
					lines--;
					break;
				case K_DOWN:
					lines++;
					break;
				case K_LEFT:
					column--;
					break;
				case K_RIGHT:
					column++;
					break;
				case K_PAGE_LEFT:
					column -= tabSize;
					break;
				case K_PAGE_RIGHT:
					column += tabSize;
					break;
				default:
					if (key)
						keyToPane(w, key);
					others = 1;
					break;
				}
			else
				others = 1;
			if (!others)
				moveMemoryCursor(w, p, p->row, column, lines, widest, &d->data == p);
			if (key == 0 && first == 0)
				break;
			if (!stillPressed(what, first))
				break;
			if (first == 0)
				first = key;
			lines = 0;
			column = p->column;
		}
	return 1;
}

int far selectInCode(window *w, int what)
{
	return trackMemoryBars(w, &CPU(w)->code, what);
}

int far placeDataCursor(window *w, int what)
{
	return trackMemoryBars(w, &CPU(w)->data, what);
}

int far selectInStack(window *w, int what)
{
	return trackMemoryBars(w, &CPU(w)->stack, what);
}

int far flagsPaneSelected(window *w, int what)
{
	if (what == PM_SHOW || what == PM_HIDE)
		what |= BA_DRAW_VERTICAL;	/* the list pane sees only the vertical bar */
	else if (what & PM_SIDEWAYS)
		return 0;
	return markCurrentItem(w, CPU(w)->flags, what, 0);
}

/* ---- the clipboard. The visitors of forSelectedLines() get a line of a list, and give 0 when there is no memory */
#ifdef TD286
static
#endif
int far copyRegister(int n, cpuData *d)
{
	clip *c;

	if ((c = newZeroed(sizeof(clip))) != 0) {
		c->kind = CK_REGISTER;
		c->of.line.number = n;
		c->of.line.wide = d->longRegisters;
		addToClipboard(c);
		return 1;
	}
	return 0;
}

void far clipOfCpuRegisters(window *w, int what)
{
	cpuData *d = CPU(w);

	if (what == PC_COPY)
		forSelectedLines(w, d->registers, (int (far *)(int, void *))copyRegister, d);
}

/* the user chooses a clip, and its bytes go to AT in the program */
static void near pascal pasteBytes(address *at, cpuData *d)
{
#ifndef TD286
	int n;
	char *bytes;
#else
	char *bytes;
	int n;
#endif

	if ((n = bytesToPaste(&bytes, 0, 0)) != 0) {
		writeBlock(bytes, at, n);
		dispose(bytes);
		d->data.segment = -1;
		programChanged();
	}
}

/* what the cursor of the data pane is on; the answer is that of byteAtColumn() for CHARACTER */
int far pascal selectedData(address *to, window *w)
{
	char display;
	char character, digit;
	int columns;
	cpuData *d = CPU(w);

	display = d->display;
	columns = dataHalves(w, display);
	*to = d->data.at;
	to->offset += lineBytes[display] * d->data.row * columns
		+ byteAtColumn(d->data.column, display, &character, &digit, columns);
	return character;
}

void far pascal drawCodePaneAgain(window *w)
{
	if (!(w->flags & WF_CHANGED)) {
		showProgramCode(w, PS_DRAW);
		showProgramCode(w, PS_ENTER);
	}
}

/* a selection has begun or ended in P */
#ifdef TD286
static
#endif
void far pascal selectionChanged(window *w, cpuData *d, memoryPane *p)
{
	if (&d->data == p) {
		if (p->selecting)
			selectedData(&p->anchor, w);
		showDumpInPane(w, PS_DRAW);
		showDumpInPane(w, PS_ENTER);
	} else if (&d->stack == p) {
		if (p->selecting)
			selectedWord(&p->anchor, d);
		showStackRows(w, PS_DRAW);
		showStackRows(w, PS_ENTER);
	} else if (p == &d->code) {
		if (p->selecting)
			instructionAddress(w, &p->anchor);
		drawCodePaneAgain(w);
#ifndef TD286
	} else if (&d->selectors == p) {
		if (p->selecting)
			p->anchor.segment = p->at.segment + d->selectors.row * 8;
		showSelectors(w, PS_DRAW);
		showSelectors(w, PS_ENTER);
#endif
	}
}

/* the selected instructions, or the one at the cursor; from a line without any, only the address. To paste overwrites the code */
void far clipOfCode(window *w, int what)
{
	address at;
	cpuData *d = CPU(w);
	clip *c;

	instructionAddress(w, &at);
	if (what == PC_COPY) {
		if ((c = newZeroed(sizeof(clip))) != 0) {
#ifndef TD286
			int count;
			int distance;
#else
			int distance;
			int count;
#endif

			count = d->lengths[d->code.row];
			if (d->code.selecting) {
				if (d->code.anchor.segment == at.segment) {
					distance = at.offset - d->code.anchor.offset;
					if (distance >= 0) {
						at = d->code.anchor;
						count += distance;
					} else
						count = disassemble(&d->code.anchor, 0, 0) - distance;
				}
				d->code.selecting = 0;
				selectionChanged(w, d, &d->code);
			}
			if (count) {
				c->kind = CK_CODE;
				c->of.memory.at = at;
				c->of.memory.count = count;
				c->of.memory.nameKind = NAME_ANY;
#ifndef TD286
				addToClipboard(c);
#endif
			} else {
				c->kind = CK_ADDRESS;
				c->of.place.at = at;
				c->of.place.nameKind = NAME_ANY;
#ifndef TD286
				addToClipboard(c);
			}
#else
			}
			addToClipboard(c);
#endif
		}
	} else if (what == PC_PASTE)
		pasteBytes(&at, d);
}

/* where the selection of the data pane begins, and how long it is */
void far pascal selectedBlock(window *w, address *at, int *size)
{
	cpuData *d = CPU(w);

	selectedData(at, w);
	if (d->data.anchor.segment == at->segment) {
		long distance;

		distance = (unsigned long)at->offset - (unsigned long)d->data.anchor.offset;
		if (distance >= 0) {
			*at = d->data.anchor;
			*size = distance;
		} else
			*size = -distance;
		*size += lineBytes[d->display] / lineItems[d->display];
	}
}

void far clipOfData(window *w, int what)
{
#ifndef TD286
	address at;
	cpuData *d = CPU(w);
	clip *c;
	int size;
#else
	int size;
	address at;
	clip *c;
	cpuData *d = CPU(w);
#endif

	selectedData(&at, w);
	if (what == PC_COPY) {
		if ((c = newZeroed(sizeof(clip))) != 0) {
			if (d->data.selecting) {
				selectedBlock(w, &at, &size);
				d->data.selecting = 0;
				selectionChanged(w, d, &d->data);
			} else
				size = typeSize(itemTypes[d->display]);
			if (size) {
				c->kind = CK_DATA;
				c->of.memory.at = at;
				c->of.memory.count = size;
				c->of.memory.nameKind = NAME_ANY;
				addToClipboard(c);
			} else
				dispose(c);
		}
	} else if (what == PC_PASTE)
		pasteBytes(&at, d);
}

void far clipOfStack(window *w, int what)
{
	address at;
	cpuData *d = CPU(w);
	clip *c;

	selectedWord(&at, d);
	if (what == PC_COPY) {
		if ((c = newZeroed(sizeof(clip))) != 0) {
#ifdef TD286
			int distance;
#endif
			int size;

			size = 2;
			if (d->stack.selecting) {
				if (d->stack.anchor.segment == at.segment) {
#ifndef TD286
					int distance;

#endif
					distance = at.offset - d->stack.anchor.offset;
					if (distance >= 0) {
						at = d->stack.anchor;
						size += distance;
					} else
						size -= distance;
				}
				d->stack.selecting = 0;
				selectionChanged(w, d, &d->stack);
			}
			if (size) {
				c->kind = CK_STACK;
				c->of.memory.at = at;
				c->of.memory.count = size;
				c->of.memory.nameKind = NAME_ANY;
				addToClipboard(c);
			} else
				dispose(c);
		}
	} else if (what == PC_PASTE)
		pasteBytes(&at, d);
}

#ifdef TD286
static
#endif
int far copyFlag(int n, void *context)
{
	clip *c;

	if ((c = newZeroed(sizeof(clip))) != 0) {
		c->kind = CK_FLAG;
		c->of.line.number = n;
		addToClipboard(c);
		return 1;
	}
	return 0;
}

void far clipOfFlags(window *w, int what)
{
	cpuData *d = CPU(w);

	if (what == PC_COPY)
		forSelectedLines(w, d->flags, copyFlag, 0);
}

#ifndef TD286
/* the selected selectors, or the one at the cursor, each as an address of its own */
void far clipOfSelectors(window *w, int what)
{
	cpuData *d = CPU(w);
	address at;
	clip *c;
	memoryPane *p;
	int n;

	if (what == PC_COPY) {
		n = 1;
		p = &d->selectors;
		if (p->selecting) {
			n = (p->cursor.segment - p->anchor.segment) >> 3;
			if (n <= 0) {
				n = -n;
				at.segment = p->cursor.segment;
			} else
				at.segment = p->anchor.segment;
			n++;
			p->selecting = 0;
			selectionChanged(w, d, p);
		} else
			at.segment = d->selectors.at.segment + d->selectors.row * 8;
		at.offset = 0;
		while (n--)
			if ((c = newZeroed(sizeof(clip))) != 0) {
				c->kind = CK_ADDRESS;
				c->of.place.at = at;
				c->of.place.nameKind = NAME_ANY;
				addToClipboard(c);
				at.segment += 8;
			} else
				break;
	}
}

int far trackSelectors(window *w, int what)
{
	return trackMemoryBars(w, &CPU(w)->selectors, what);
}
#endif

/* ---- the panes themselves */
static void far disposeMemoryPane(memoryPane *p)
{
	if (p) {
		dispose(p->wanted);
		disposeListAndItems(p->lines);
	}
}

/* of all three kinds of window */
void far disposeCpuPanes(window *w)
{
	cpuData *d;

	if (w && (d = CPU(w)) != 0) {
		disposeMemoryPane(&d->data);
		disposeMemoryPane(&d->code);
		disposeMemoryPane(&d->stack);
		dispose(d->registers);
		dispose(d->flags);
	}
}

/* the names of places in the code are new */
void far dropCpuTexts(void)
{
	window *w;

	if ((w = findKind(W_CPU)) != 0)
		dropCodeLines(CPU(w));
}

static void near pascal movePane(window *w, char from, char to)
{
	void *p;

	p = listItem(w->panes, from);
	removeRange(w->panes, from, 1, 0);
	insertItem(w->panes, p, to);
}

extern paneType registersKind, codeKind, dumpKind, stackKind, flagsKind;	/* CPUWIN.C */
#ifndef TD286
extern paneType selectorsKind;
#endif

/* the code is at the upper left, with the data below; at the right are registers and flags, with the stack below */
void far arrangeCpuPanes(window *w)
{
	place size;
	int width, height;
	cpuData *d = CPU(w);

	width = insideWidth(w);
	height = insideHeight(w);
	if (d) {
		d->code.changed = d->data.changed = d->stack.changed = 1;
		d->programLine = 0;
	}
	WHOLE(size) = width - 17;
	addPane(w, 1, &size, &registersKind);
	size.column = 0;
	size.row = smaller(cpuType >= CPU_386 ? 15 : 13, height - 3);
	addPane(w, 2, &size, &stackKind);
	size.row = larger(3, height * 3 / 4);
	addPane(w, 1, &size, &dumpKind);
	WHOLE(size) = width - 4;
	addPane(w, 2, &size, &flagsKind);
#ifndef TD286
	if (isWindows()) {
		size.column = 0;
		size.row = height * 3 / 4 - 2;
		size.row -= height / 10;
		addPane(w, 1, &size, &selectorsKind);
	}
#endif
	addPane(w, 0, 0, &codeKind);
	movePane(w, 5, 2);
}

/* the functions of the panes: memoryPane.scroll, .text and .colour */
void far stepStackPaneBy(window *w, int *lines)
{
	CPU(w)->stack.at.offset -= *lines * 2;
}

#ifndef TD286
static
#endif
void far putAddressInHex(char *to, address *at)
{
	hexWord(to, at->segment);
	to[4] = ':';
	hexWord(to + 5, at->offset);
}

/* AT with the name of the first segment register of ORDER that has its segment, or as a number. *TO goes on behind it */
#ifndef TD286
void far putPlace(to, at, order)			/* match: the old style, as with writeCodePlace() below */
register char **to;
address *at;
char *order;
{
	char *s;
	int i;
	segmentPrefix *p;
#else
static void far putPlace(register char **to, address *at, char *order)	/* match: register */
{
	char *s;
	segmentPrefix *p;
	int i;
#endif

	s = *to;
	for (i = 0; i < (cpuType >= CPU_386 ? 6 : 4); i++) {
		p = &segmentPrefixes[order[i]];
		if ((order[i] == SP_CS ? programCs : *p->segment) == at->segment) {
			sprintf(s, "  %s", p->text);
			hexWord(s + 5, at->offset);
			goto done;
		}
	}
	putAddressInHex(s, at);
done:
	*to += 9;
}

void far prepareStackWord(char *to, int line, window *w)
{
	address at, top;

	at = CPU(w)->stack.at;
	top.segment = programStack;
	top.offset = programSp;
	at.offset -= line * 2;
	putPlace(&to, &at, stackOrder);
	*to++ = compareAddresses(&at, &top) ? ' ' : lineArrow;
	hexWord(to, readWord(&at));
#ifndef TD286
	if (memoryMissing)
		strcpy(to, "????");
#endif
}

/* is AT between the ends of the selection, with both of them? */
static int far pascal isSelected(memoryPane *p, address *at)
{
	if (p->selecting) {
		int behindStart, behindEnd;

		behindStart = compareAddresses(&p->anchor, at);
		behindEnd = compareAddresses(at, &p->cursor);
		return behindStart == 0 || behindStart < 0 && behindEnd <= 0 || behindStart > 0 && behindEnd >= 0;
	}
	return 0;
}

int far colourOfStackLine(window *w, int line)
{
	address at;
	memoryPane *p = &CPU(w)->stack;

	at = p->at;
	at.offset -= line * 2;
	return (unsigned char)(isSelected(p, &at) ? MARKED(w) : PLAIN(w));
}

#ifndef TD286
int far colourOfSelector(window *w, int line)
{
	address at;
	memoryPane *p = &CPU(w)->selectors;

	at = p->at;
	at.segment += line * 8;
	return (unsigned char)(isSelected(p, &at) ? MARKED(w) : PLAIN(w));
}
#endif

/* a line of the code pane: the name or the line of the source, which has the length 0; the next line is the instruction */
void far codeLine(char *to, unsigned line, window *w)
{
	address at, named;
	char kind;
	char text[LINE_ROOM + 2];
	char *s;
	int found;
	sourcePlace from;
	cpuData *d = CPU(w);

	at = d->code.at;
	kind = 0;
	s = text;
	found = 0;
	at.offset += countBytesBefore(w, line);
	named.offset = at.offset;
	named.segment = d->codeSegment;
	if (!inStub(at.segment) && (kind = nameAddress(&named, s, NAME_ANY)) != 0)
		found = PLACE_OF(&named, &from);
	if (kind && (d->mixed == MIX_YES || kind != NAME_LINE) && (line <= 0 || d->lengths[line - 1]) && !skipLabel) {
		int n = strlen(s);

		if (d->mixed == MIX_YES && found > 0 && n < LINE_ROOM - 3) {
			s += strlen(s);
			*s++ = ':';
			*s++ = ' ';
			*s = 0;
			sourceLine(&from, s, LINE_ROOM - 1 - (s - text));
		}
		d->lengths[line] = 0;
		skipLabel = 1;
	} else {
		putPlace(&s, &at, codeOrder);
		if (compareAddresses(&at, &programCounter))
			*s++ = ' ';
		else {
			d->programLine = line + 1;
			*s++ = lineArrow;
		}
		memset(s, ' ', HEX_COLUMNS);
		{
			char asSource;
			int room;
			char *column = s;

			asSource = d->mixed == MIX_BOTH && found > 0;
			if (insideWidth(w) > WIDE_CODE)
				column += HEX_COLUMNS;
			room = LINE_ROOM - 1 - (column - text);
			named.offset += d->lengths[line] = disassemble(&at, asSource ? 0 : column, room);
			if (asSource) {
				sourcePlace next;

				*column = 0;
				if (PLACE_OF(&named, &next) > 0 || next.module != from.module)
					sourceLine(&from, column, LINE_ROOM - 1 - (column - text));
				if (*column)
					column[-1] = 4;
				else
					disassemble(&at, column, room);
			}
		}
		if (insideWidth(w) > WIDE_CODE) {
			int i;

			for (i = 0; d->lengths[line] > i && i < 7; i++) {
				hexByte(s, readByte(&at));
#ifndef TD286
				if (memoryMissing)
					strcpy(s, "??");
#endif
				at.offset++;
				s += 2;
			}
			*s = ' ';
			if (d->lengths[line] > i)
				*s = '+';
		}
		skipLabel = 0;
	}
	strcpy(to, text);
}

/* the place AT, and what is there: the instruction, or the line of the source; or BOTH */
#ifndef TD286				/* match: only a declaration in the old style makes these two registers */
void far pascal writeCodePlace(at, to, size, both)
register address *at;
register char *to;
int size, both;
#else
void far pascal writeCodePlace(register address *at, register char *to, int size, int both)	/* match: register */
#endif
{
	int found;
	sourcePlace from;
	address named;
	int n;

	named = *at;
	codeToStubSegment(&named);
	*to = 0;
	if (!nameAddress(&named, to, NAME_ANY))
		putAddressInHex(to, at);
	strcat(to, ": ");
#ifndef TD286
	found = PLACE_OF(&named, &from);
	if (found <= 0 || both) {
#else
	if ((found = PLACE_OF(&named, &from)) <= 0 || both) {
#endif
		n = strlen(to);
		disassemble(at, to + n, size - n);
	}
	if (found > 0) {
		if (both)
			strcat(to, " ;");
		n = strlen(to);
		sourceLine(&from, to + n, size - n - 1);
	}
}

/* backwards: instructions cannot be read from their ends. So this begins some way before, and goes on from there until an
   instruction ends where the pane begins; if none does, it begins one byte further away */
void far scrollCodePaneBy(window *w, int *lines)
{
	cpuData *d = CPU(w);

	if (*lines > 0) {
		if (*lines == 1 && d->lengths[0] == 0)
			(*lines)++;
		d->code.at.offset += countBytesBefore(w, *lines);
		movmem(d->lengths + *lines, d->lengths, MOST_LINES - *lines);
	} else if (*lines < 0) {
		int total;
		int distance;
		int wanted;
		int least;
		char lengths[MOST_LINES];
		char *p;

		wanted = *lines;
		least = smaller(100, (-wanted + 3) * (cpuType >= CPU_386 ? 12 : 6));
		p = lengths;
		for (distance = least; least + 7 > distance; distance++) {
			int count;
			int n;
			address at;

			count = 0;
			at = d->code.at;
			at.offset -= distance;
			total = 0;
			n = 0;
			while (least + 7 >= total) {
				total += *p = disassemble(&at, 0, 0);
				at.offset += *p;
				if (++p >= &lengths[MOST_LINES])
					p = lengths;
				count++;
				n++;
				if (d->code.at.offset == at.offset) {
					int sum;

					sum = 0;
					while (wanted++ < 0 && n-- != 0) {
						if (p == lengths) {
#ifndef TD286
							if (count >= MOST_LINES)
								p = &lengths[MOST_LINES];
							else
								break;
#else
							if (count < MOST_LINES)
								break;
							p = &lengths[MOST_LINES];
#endif
						}
						sum += *--p;
					}
					d->code.at.offset -= sum;
					if (*lines != -1)
						dropCodeLines(d);
					skipLabel = 0;
					{
						char kept;
						char text[LINE_ROOM];

						kept = d->lengths[0];
						codeLine(text, 0, w);
						d->lengths[0] = kept;
					}
					if (*lines == -1 && skipLabel)
						(*lines)--;
					movmem(d->lengths, d->lengths - *lines, *lines + MOST_LINES);
					goto done;
				}
			}
		}
		d->code.at.offset += *lines * 2;
		dropCodeLines(d);
	}
done:
	if (d->programLine) {
		int line;

		line = d->programLine -= *lines;
		clamp(&line, 0, insideHeight(w));
		d->programLine = line;
	}
}

/* bug (read, not run): AT gets the segment of an overlay's stub, for its breakpoints, but the ends of a selection have that of the
   code. So the selected lines of an overlay have no colour */
int far findColourOfLine(window *w, int line)
{
	cpuData *d = CPU(w);
	memoryPane *p = &d->code;
	address at;

	at = p->at;
	at.offset += countBytesBefore(w, line);
	at.segment = d->codeSegment;
	return (unsigned char)(breakpointAt(&at) ? w->colours->selectedText | w->colours->breakpointBackground
		: isSelected(p, &at) ? MARKED(w) : PLAIN(w));
}

void far scrollThroughDump(window *w, int *lines)
{
	cpuData *d = CPU(w);

	d->data.at.offset += dataHalves(w, d->display) * (*lines * lineBytes[d->display]);
}

void far prepareDumpLineText(char *to, int line, window *w)
{
#ifndef TD286
	address at;
	char buffer[20];
	char columns;
	int bytes, items, size;
	int i;
	cpuData *d = CPU(w);
	char *p;
	int got;
#else
	int got;		/* match: there is room for it, but no code that uses it. In TD.EXE 2.0 it counts the bytes that are there */
	address at;
	char buffer[20];
	char columns;
	int bytes, items, size;
	int i;
	cpuData *d = CPU(w);
	char *p;
#endif

	columns = dataHalves(w, d->display);
	bytes = lineBytes[d->display] * columns;
	items = lineItems[d->display] * columns;
	size = bytes / items;
	at = d->data.at;
	at.offset += line * bytes;
	putPlace(&to, &at, dataOrder);
	*to++ = ' ';
	readBlock(buffer, &at, bytes);
#ifndef TD286
	if (memoryMissing) {
		char *into;
		address from;

		got = 0;
		into = buffer;
		from = at;
		while (got < bytes) {
			*into++ = readByte(&from);
			if (memoryMissing)
				break;
			got++;
			from.offset++;
		}
		if (got == 0) {
			strcpy(to, "????");
			return;
		}
		items = got / size;
	}
#else
	(void)got;		/* match: the room is there only when something names the variable. What did is not known */
#endif
	p = buffer;
	for (i = 0; i < items; i++) {
		switch (d->display) {
		case DA_BYTES:
			hexByte(to, *p);
			to += 2;
			break;
		case DA_WORDS:
			hexWord(to, *(int *)p);
			to += 4;
			break;
		case DA_LONGS:
			sprintf(to, "%.8lX", *(long *)p);
			to += 8;
			break;
		case DA_EXTENDED:
			sprintf(to, "%27.17Lg", *(extended *)p);
			to += strlen(to);
			break;
		default:
			{
				struct {		/* match: passed to sprintf() as a structure */
					double value;
				} number;

				movmem(p, &number.value, size);
				numberToDoubleValue(&number.value, typeKind(itemTypes[d->display]));
				sprintf(to, "%21.12g", number);
				to += strlen(to);
			}
			break;
		}
		p += size;
		*to++ = ' ';
	}
	if (d->display == DA_BYTES)
		printable(to, buffer, bytes);
	else
		to[-1] = 0;
}

/* the lists of registers and flags: their context is the window. N counts from 1 */
int far countRegisters(window *w)
{
	return CPU(w)->longRegisters ? 15 : 13;
}

/* a register that has another value than before the program ran last is coloured; not without colours, for there it would look selected */
int far colourOfRegister(int n, window *w)
{
	int same;
	int wide = CPU(w)->longRegisters;
	registerEntry *r;

	n--;
	r = &registers386[n];
	if (wide && n < LONG_ONES)
		same = REGISTER_LONG(r) == OLD_REGISTER_LONG(r);
	else {
		if (!wide)
			r = &registers86[n];
		same = REGISTER_WORD(r) == OLD_REGISTER_WORD(r);
	}
	return (unsigned char)(same || w->colours->flat ? PLAIN(w) : w->colours->selectedText | w->colours->background);
}

/* for the clipboard. N is from 0 on here, and from 1 on in the next ones */
void * far registerPlace(int n)
{
	registerEntry *r = &registers386[n];

	return (char *)&regsOfDebuggee + r->place;
}

char * far registerNameAt(int n, char wide)
{
	registerEntry *r;

	if (wide)
		r = &registers386[n] - 1;
	else
		r = &registers86[n] - 1;
	return r->name;
}

char * far registerWithValue(int n, char wide)
{
	static char text[20];
	registerEntry *r;

	n--;
	r = &registers386[n];
#ifndef TD286
	if (wide != 0 && n < LONG_ONES) {
#else
	if (wide && n < LONG_ONES) {
#endif
		strcpy(text, r->name);
		text[3] = ' ';
		hexWord(text + 4, ((unsigned *)&REGISTER_LONG(r))[1]);
		hexWord(text + 8, REGISTER_LONG(r));
	} else {
#ifndef TD286
		if (wide == 0)
#else
		if (!wide)
#endif
			r = &registers86[n];
		sprintf(text, "  %s ", r->name);
		hexWord(text + 5, REGISTER_WORD(r));
	}
	return text;
}

char * far formatRegister(int n, window *w)
{
	return registerWithValue(n, CPU(w)->longRegisters);
}

int far countFlagsShown(void)
{
	return 8;
}

int far colourOfFlag(int n, window *w)
{
	int same;

	n--;
#ifndef TD286
	same = (FLAGS16 & flagMasks[n]) == (OLD_FLAGS16 & flagMasks[n]);
#else
	same = (flagMasks[n] & FLAGS16) == (flagMasks[n] & OLD_FLAGS16);
#endif
	return (unsigned char)(same || w->colours->flat ? PLAIN(w) : w->colours->selectedText | w->colours->background);
}

char * far flagText(int n)
{
	static char text[4];
	char *s = text;

	n--;
	*s++ = flagLetters[n];
	*s++ = '=';
	*s = '0';
	*s++ += FLAGS16 & flagMasks[n] ? 1 : 0;
	*s = 0;
	return text;
}

/* one line of the code pane anew. LINE may be -1 */
static void far pascal remakeCodeLine(int line, window *w)
{
	if (line >= 0) {
		cpuData *d;
		int old;

		d = CPU(w);
		old = w->pane;
		selectPane(w, CODE_PANE);
		codeLine(lineOfPane, line, w);
		selectPane(w, old);
		strcpy(d->code.lines->items[line], lineOfPane);
	}
}

void far cpuRegistersAreChanged(void)
{
	window *w;

	if ((w = findKind(W_CPU)) != 0) {
		remakeCodeLine(CPU(w)->programLine - 1, w);
		changeOfKind(w, W_CPU);
	}
}

/* SP becomes the last line of the stack pane. Higher addresses are above */
void far showStackAtPointer(window *w, unsigned sp)
{
	address at;
	int last;
	cpuData *d = CPU(w);

	selectPane(w, STACK_PANE);
	d->stack.row = last = insideHeight(w) - 1;
	at.segment = programStack;
	at.offset = sp + last * 2;
	if (compareAddresses(&d->stack.at, &at)) {
		d->stack.summed = 0;
		d->stack.at = at;
	}
}

void far showDataPaneAgain(window *w)
{
	cpuData *d = CPU(w);

	d->data.summed = 0;
	showDumpInPane(w, PS_DRAW);
	changePane(w, d->dataPane);
}

/* make COUNT lines anew, from FIRST on */
void far prepareLineTexts(window *w, memoryPane *p, int first, int count)
{
	int i;
	cpuData *d = CPU(w);

	skipLabel = 0;
	if (p->lines) {
		count = smaller(listCount(p->lines) - first, count);
		for (i = first; count + first > i; i++) {
			p->text(lineOfPane, i, w);
			strcpy(p->lines->items[i], lineOfPane);
		}
	}
	p->changed = 0;
	if (p == &d->code)
		memoryChanged(&d->code, countBytesBefore(w, insideHeight(w)));
	else if (&d->data == p) {
		char columns;
		int bytes;

		columns = dataHalves(w, d->display);
		bytes = lineBytes[d->display] * columns;
		memoryChanged(&d->data, bytes * insideHeight(w));
	} else if (&d->stack == p)
		memoryChanged(&d->stack, insideHeight(w) * 2);
}

/* the pane was scrolled BY lines: keep the texts that are still there, and make the others */
static void far shiftLines(window *w, memoryPane *p, int by)
{
	int height;

	height = insideHeight(w);
	if (p->changed)
		prepareLineTexts(w, p, 0, height);
	else if (by && p->lines) {
#ifndef TD286
		int i;
		int first;
		int n;
#else
		int first;
		int n;
		int i;
#endif

		first = by > 0 && by < height ? height - by : 0;
		for (n = smaller(abs(by), height), i = n; i < height; i++)
			if (by > 0)
				strcpy(p->lines->items[i - n], p->lines->items[i]);
			else
				strcpy(p->lines->items[height - 1 - i + n], p->lines->items[height - 1 - i]);
		prepareLineTexts(w, p, first, n);
	}
}

static void near pascal drawMemoryLine(window *w, memoryPane *p, int line)
{
	int width;
	place at;
	char colour;
	char *text;

	width = insideWidth(w);
	at.column = 0;
	at.row = line;
	if (!p->lines) {
		p->text(lineOfPane, line, w);
		text = lineOfPane;
	} else
		text = listItem(p->lines, line + 1);
	colour = p->colour ? p->colour(w, line) : w->colours->text | w->colours->background;
	w->attribute = colour;
	fillLine(w, line, ' ');
	if (text) {
		int skip;

		if (&CPU(w)->code == p)
			skip = p->column - TEXT_COLUMN;
		else
			skip = larger(0, p->column - width + 1);
		if (strlen(text) > skip)
			putText(w, &at, text + skip);
	}
}

/* which byte of a line of data is at COLUMN. CHARACTER is 0 on a value, -1 behind them, and above 0 the column in the
   characters behind the values of a line of bytes. DIGIT is the place in a byte or word, or -1 */
static int near pascal byteAtColumn(int column, char display, char *character, char *digit, char columns)
{
	int n;
	int width;

	*digit = -1;
	*character = 0;
	if ((n = column - TEXT_COLUMN) < 0)
		return 0;
	if ((width = lineItems[display] * itemWidths[display] * columns) <= n) {
		n -= width;
		if (display || lineBytes[display] * columns <= n)
			*character = -1;
		else {
			*character = n + 1;
			display = 0;
		}
	} else {
		if (display == DA_BYTES || display == DA_WORDS)
			*digit = n % itemWidths[display];
		n = n / itemWidths[display];
	}
	return n * lineBytes[display] / lineItems[display];
}

/* colour the selection of the data pane, in the values and in the characters behind them */
static void near pascal colourBlock(window *w, memoryPane *p)
{
	address start;
	cpuData *d;
	char display, character, digit;
	int columns, height, bytes;

	start = p->at;
	d = CPU(w);
	display = d->display;
	columns = dataHalves(w, display);
	height = insideHeight(w);
	bytes = lineBytes[display] * columns;
	if (p->anchor.segment == start.segment && start.offset + bytes * height > p->anchor.offset) {
		int items;
		int left;			/* the window's column on the screen */
		int size;
		int line;
		int marked, plain;
		rectangle area;
		unsigned other;
		unsigned from, at, to;		/* AT: of the line */

		items = lineItems[display] * columns;
		size = bytes / items;
		marked = (unsigned char)MARKED(w);
		plain = (unsigned char)PLAIN(w);
		area = w->inside;
		from = p->anchor.offset;
		at = start.offset;
		to = start.offset + lineBytes[display] * d->data.row * columns
			+ byteAtColumn(d->data.column, display, &character, &digit, columns);
		area.bottom = area.top;
		left = area.left;
		if (to < from) {
			other = to;
			to = from;
			from = other;
		}
		for (line = 0; line < height; line++, at += bytes) {
			colourLine(w, line, plain);
			if ((long)at + bytes > from && to >= at) {
				unsigned first, last;		/* items of this line */

				first = (from < at ? 0 : from - at) / size;
				if ((last = (to - at) / size) < 0xFFFF)
					last++;
#ifndef TD286
				area.left = left + first * itemWidths[display] + TEXT_COLUMN;
				area.right = left + (last > items ? items : last) * itemWidths[display] + TEXT_COLUMN - 1;
#else
				area.left = itemWidths[display] * first + left + TEXT_COLUMN;
				area.right = (last > items ? items : last) * itemWidths[display] + left + TEXT_COLUMN - 1;
#endif
				colourPart(areaAt(w->image), &w->frame, &area, marked);
				if (display == DA_BYTES) {
					int characters;

#ifndef TD286
					characters = left + items * itemWidths[display] + TEXT_COLUMN;
#else
					characters = itemWidths[display] * items + left + TEXT_COLUMN;
#endif
					area.left = characters + first;
					area.right = characters + (last > items ? items : last) - 1;
					colourPart(areaAt(w->image), &w->frame, &area, marked);
				}
			}
			area.bottom++;
			area.top++;
		}
		showLines(w);
	}
}

/* the last column that the cursor can go to */
static int near pascal lastColumn(window *w, memoryPane *p, int height)
{
	if (&CPU(w)->code != p) {
		if (p->lines) {
			if (p->changed && p->lines)
				prepareLineTexts(w, p, 0, height);
			return strlen(listItem(p->lines, p->row + 1)) - 1;
		}
		p->text(lineOfPane, p->row + 1, w);
		return strlen(lineOfPane) - 1;
	}
	return larger(0, LINE_ROOM - insideWidth(w)) + TEXT_COLUMN;
}

/* the cursor goes to ROW and COLUMN, and LINES further, and the pane is scrolled when it has to be */
static void near pascal moveMemoryCursor(window *w, memoryPane *p, int row, int column, int lines, int widest, int isData)
{
	cpuData *d;
	int last, right;

	d = CPU(w);
	last = insideHeight(w) - 1;
	right = insideWidth(w) - 1;
	if (p->row != row || lines) {
		redrawLinesOfMemory(w, p, PS_LEAVE);
		p->row = row;
	}
	if (column < TEXT_COLUMN || &d->stack == p)
		column = TEXT_COLUMN;
	else if (column > widest)
		column = widest;
	if (p->row < 0) {
		lines = p->row;
		p->row = 0;
	} else if (p->row > last) {
		lines = p->row - last;
		p->row = last;
	}
	if (lines || p->column != column) {
		char all;
		int anew;

		all = 0;
		anew = 0;
		if ((p == &d->code && p->column != column) || larger(0, column - right) != larger(0, p->column - right))
			all = 1;
		p->column = column;
		if (lines) {
			p->scroll(w, &lines);
			anew = p->changed;
			shiftLines(w, p, lines);
		}
		if (!p->selecting || isData) {
			if (abs(lines) == 1 && !all && !anew) {
				scrollLines(w, lines);
				drawMemoryLine(w, p, lines < 0 ? 0 : last);
				showLines(w);
			} else if (lines || all)
				redrawLinesOfMemory(w, p, PS_DRAW);
			markLine(w, PM_SHOW);
		}
	}
	if (p->selecting && !isData)
		redrawLinesOfMemory(w, p, PS_DRAW);
	redrawLinesOfMemory(w, p, PS_ENTER);
	if (p->selecting && isData)
		colourBlock(w, p);
}

/* the other end of a selection goes to the cursor */
static void near pascal followCursor(window *w, memoryPane *p)
{
	if (p->selecting) {
		cpuData *d = CPU(w);

		if (p == &d->code)
			instructionAddress(w, &p->cursor);
		else if (&d->data == p)
			selectedData(&p->cursor, w);
		else if (&d->stack == p)
			selectedWord(&p->cursor, d);
#ifndef TD286
		else
			p->cursor.segment = p->at.segment + d->selectors.row * 8;
#endif
	}
}

static void near pascal remakePane(window *w, memoryPane *p)
{
	p->changed = 1;
	redrawLinesOfMemory(w, p, PS_DRAW);
}

static void near pascal dropSelection(window *w, cpuData *d, memoryPane *p)
{
	if (p->selecting) {
		p->selecting = 0;
		selectionChanged(w, d, p);
	}
}

/* HOW: above 0: AT becomes the first line. 0: only the cursor goes there, if AT shows already. Below 0: the same, but it goes to
   the name in the line above, if there is one */
void far goToCode(window *w, address *at, char how)
{
	address to;
	cpuData *d = CPU(w);

	to = *at;
	instructionAddress(w, &d->previousCode);
	d->code.selecting = 0;
again:
	if (how > 0 || d->code.at.segment != to.segment || d->code.at.offset > to.offset
			|| d->code.at.offset + countBytesBefore(w, insideHeight(w) - 1) <= to.offset) {
		d->code.at = to;
		d->code.row = 0;
		dropCodeLines(d);
	} else {
		int i;

		for (i = 0; d->code.at.offset + countBytesBefore(w, i) < to.offset; i++)
			;
		if (how > 0 && d->code.at.offset + countBytesBefore(w, i) != to.offset) {
			how = 1;
			goto again;
		}
		while (how >= 0 && d->lengths[i] == 0)
			i++;
		d->code.row = i;
		if (!compareAddresses(at, &programCounter))
			remakeCodeLine(i, w);
	}
	d->code.column = TEXT_COLUMN;
	codeToStubSegment(&to);
	d->codeSegment = to.segment;
	if (d->code.changed) {
		int pane;

		pane = w->pane;
		selectPane(w, CODE_PANE);
		prepareLineTexts(w, &d->code, 0, insideHeight(w));
		selectPane(w, pane);
	}
	drawCodePaneAgain(w);
	if (d->code.row == 0 && !countBytesBefore(w, 1)) {
		showProgramCode(w, PS_LEAVE);
		d->code.row = 1;
		showProgramCode(w, PS_ENTER);
	}
}

int far pascal showCodeAt(window *w, address *at)
{
	selectPane(w, CODE_PANE);
	goToCode(w, at, 0);
	showProgramCode(w, PS_LEAVE);
	return 1;
}

/* which processor the program runs on */
void far pascal processorTitle(char *to)
{
	if (monitorRuns)
		strcpy(to, "VIRTUAL CPU 8086");
	else {
		static char *cpuNames[] = { "8086", "80186", "80286", "80386", text80486 };

		strcpy(to, linkOpen ? "REMOTE CPU " : "CPU ");
		strcat(to, cpuNames[cpuType]);
	}
}

void far pascal titleCpu(window *w)
{
	char title[82];

	processorTitle(title);
	setTitle(w, title);
}

/* all of the CPU window shows where the program stands */
int far pascal displayProgramInCpu(window *w)
{
	char old;
	int shown;
	cpuData *d = CPU(w);

	old = w->pane;
	titleCpu(w);
	showStackAtPointer(w, programSp);
	if (d->programLine) {
		selectPane(w, CODE_PANE);
		remakeCodeLine(d->programLine - 1, w);
	}
	shown = showCodeAt(w, &programCounter);
	if (w == frontWindow)
		changePane(w, old);
	else
		w->pane = old;
	return shown;
}

/* the program has changed */
void far refreshWholeCpu(window *w)
{
	cpuData *d = CPU(w);

	if (d->data.segment != programDs || d->code.segment != programCs) {
		d->data.segment = programDs;
		d->code.segment = programCs;
		dropCodeLines(d);
		d->data.changed = 1;
	}
	if (d->stack.segment != programStack) {
		d->stack.segment = programStack;
		d->stack.changed = 1;
	}
	if (d->es != programEs) {
		d->es = programEs;
		d->code.changed = 1;
	}
	changeOfKind(w, W_CPU);
}
