/* tprof: ovr085 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr094 */
/* tprofw bc30: seg038_0000 */
/* CODEWIN.C: the CPU window. It is what is left of CPUWIN.C of Turbo Debugger: one pane, which shows the program's code.
   New is the mark in front of a line where an area begins, and that a click on a line makes an area there or takes it
   away */
#include "ADDRTEXT.H"
#include "AREALIST.H"
#include "AREAS.H"
#include "ASK.H"
#define IN_CODEWIN		/* match: the functions get their stubs in the order of the first declarations */
#include "CODEWIN.H"
#include "CONFIG.H"
#include "COMMANDS.H"
#ifdef BC30
#include "COVERAGE.H"
#endif
#include "DISASM.H"
#include "FILEVIEW.H"
#include "HINTTEXT.H"
#include "KEYS.H"
#include "MENUS.H"
#include "MODWIN.H"
#include "MOUSE.H"
#include "OVERLAYS.H"
#include "REMOTE.H"
#include "ROUTINES.H"
#include "SCREEN.H"
#include "TEXTS.H"
#include "TOOLS.H"
#include "VECTORS.H"

#define CODE_PANE	1

#define CPU_386		3		/* cpuType */

/* columns of a line */
#define AREA_COLUMNS	2		/* the mark of an area comes first */
#define TEXT_COLUMN	12		/* what follows the address begins here */
#define ARROW_PLACE	9		/* behind the area's columns: the arrow at the program's place */
#define HEX_COLUMNS	15		/* the bytes of an instruction, when there is room for them */
#define WIDE_CODE	40		/* a pane wider than this has it */
#define LINE_ROOM	80
#define SOURCE_MARK	4		/* MIX_BOTH: a diamond, before a line of the source that stands for its instruction */

#define NOT_LOADED	41		/* errors: "Overlay not loaded" */
#define ASK_CODE	BY_VERSION(21, 22)	/* headings: "Enter code label to position to" */

/* a pane that shows memory: as in Turbo Debugger, but ROW is an int. Lines and columns are counted from 0 */
typedef struct {
	void (far *scroll)(window *w, int *lines);	/* moves the pane's address; sets LINES to what it could do */
	void (far *text)(char *to, unsigned line, window *w);
	int (far *colour)(window *w, int line);		/* or 0: as the window's text. Nothing sets it here */
	int row;			/* the cursor's line */
	int column;			/* the cursor's column, with those out of sight at the left */
	address at;			/* the first line that shows */
	char *wanted;			/* what was searched for last: not used here */
	int wantedSize;
	list *lines;			/* the texts of the lines, or 0 when there was no memory for them */
	char changed;			/* they have to be made again */
	char summed;			/* the sums are those of the bytes that show */
	int sum1, sum2;			/* codeSums() */
	unsigned segment;		/* the program's CS when the pane was made */
} codePane;

/* what the window keeps */
#ifdef BC30
#define BLOCK_MARK	'='		/* coverage: an instruction where a block begins that was not reached yet */
#endif

#define MOST_LINES	46		/* instructions that the lengths are kept of */
typedef struct {
	codePane code;
	unsigned char lengths[MOST_LINES];	/* of the instructions that show; 0: a line with a name or a line of the source */
	char programLine;		/* the line with the program's place, counted from 1; or 0 */
	char mixed;			/* MIX_: lines of the source in the pane */
	address previousCode;		/* for "Previous" */
	unsigned codeSegment;		/* of code.at; for an overlay the segment of its stub */
} codeData;
#define CODE(w)		((codeData *)(w)->data)

void far redrawLinesOfMemory(window *w, codePane *p, int what);
int far trackMemoryBars(window *w, codePane *p, int what);
int far obeyMemoryPaneKey(window *w, codePane *p, unsigned key);
void far showLineOfProgram(window *w);
void far dropCodeLines(codeData *d);
int far countBytesBefore(window *w, int n);
void far getCodePlace(window *w);
void far cpuToOrigin(window *w);
void far moveToPreviousCode(window *w);
void far followToTargetOfJump(window *w);
int far showSourceHere(window *w);
int far toggleMixedCode(void);
char * far mixingSetting(void);
int far shownBytesDiffer(codePane *p, int size);
void far showProgramCode(window *w, int what);
int far codePaneGetsKey(window *w, int key);
int far selectInCode(window *w, int what);
void far disposeCpuPanes(window *w);
void far arrangeCpuPanes(window *w);
void far codeLine(char *to, unsigned line, window *w);
void far scrollCodePaneBy(window *w, int *lines);

char screenRows[3] = { 21, 39, 46 };	/* lines that the pane can have on a screen of 25, 43 and more lines */
char followText[] = "Follow";

extern menuItem MENU_FAR codeItems[];
#define CTRL(c)		((c) - '@')	/* menu.typed: a letter that is typed opens the item with this key */
/* in 2.0 the letter is left from the "Assemble" of Turbo Debugger, which this menu does not have */
menu MENU_FAR codeMenu = { codeItems, 0, 0, 0, 1, BY_VERSION(CTRL('A'), CTRL('G')) };
menuItem MENU_FAR codeItems[] = {
	{ gotoText, 'G', DO_ASKS(getCodePlace), BY_VERSION(332, 338), 0, 0, MI_CLOSES, HT_DISASSEMBLY_GOTO },
	{ originText, 'O', DO(cpuToOrigin), BY_VERSION(337, 343), 0, 0, MI_CLOSES, HT_DISASSEMBLY_ORIGIN },
	{ followText, 'F', DO(followToTargetOfJump), BY_VERSION(333, 339), 0, 0, MI_CLOSES, HT_DISASSEMBLY_FOLLOW },
	{ previousText, 'P', DO(moveToPreviousCode), BY_VERSION(334, 340), 0, 0, MI_CLOSES, HT_DISASSEMBLY_PREVIOUS },
	{ "View source", 'V', DO(showSourceHere), BY_VERSION(335, 341), 0, 0, MI_CLOSES, HT_DISASSEMBLY_SOURCE },
	{ "Mixed       On", 'M', (menuCommand)toggleMixedCode, mixingSetting, 0, BY_VERSION(336, 342), 0, 0, MI_SETTING, HT_DISASSEMBLY_MIXED },
	{ 0 }
};
#define CODE_HELP	BY_VERSION(338, 344)
paneType codeKind = { showProgramCode, codePaneGetsKey, 0, selectInCode, &codeMenu, CLICK_AND_HELP(0, CODE_HELP) };

char lineOfPane[LINE_ROOM + 1];			/* a line, until it is copied to its place in the list */
list *codePlaces;			/* what was typed in the box of "Goto" */
char nameOnLineAbove;			/* codeLine() has made a line with a name, so the next one is the instruction */

/* are the SIZE bytes that the pane shows other ones than the last time? Always, when that is not known.
   memoryChanged() of Turbo Debugger's CPUWIN.C */
int far shownBytesDiffer(codePane *p, int size)
{
	int sum1, sum2;
	int differs = 1;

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

void far showProgramCode(window *w, int what)
{
	codeData *d = CODE(w);

	selectPane(w, CODE_PANE);
	if (what == PS_DRAW) {
		if (shownBytesDiffer(&d->code, countBytesBefore(w, insideHeight(w))))
			dropCodeLines(d);
		showLineOfProgram(w);
	}
	redrawLinesOfMemory(w, &d->code, what);
}

int far codePaneGetsKey(window *w, int key)
{
#ifdef BC30
	int answer = 1;

	if (key == K_ENTER)
		showSourceHere(w);
	else
		answer = obeyMemoryPaneKey(w, &CODE(w)->code, key);
	return answer;
#else
	return obeyMemoryPaneKey(w, &CODE(w)->code, key);
#endif
}

int far selectInCode(window *w, int what)
{
	return trackMemoryBars(w, &CODE(w)->code, what);
}

static void far disposeMemoryPane(codePane *p)
{
	if (p) {
		dispose(p->wanted);
		disposeListAndItems(p->lines);
	}
}

void far disposeCpuPanes(window *w)
{
	codeData *d;

	if (w && (d = CODE(w)) != 0)
		disposeMemoryPane(&d->code);
}

/* make the lines of the pane again */
void far dropCodeLines(codeData *d)
{
	d->code.changed = 1;
	d->programLine = 0;
}

void far arrangeCpuPanes(window *w)
{
	codeData *d = CODE(w);

	if (d)
		dropCodeLines(d);
	addPane(w, 0, 0, &codeKind);
}

static void far putAddressInHex(char *to, address *at)
{
	hexWord(to, at->segment);
	to[4] = ':';
	hexWord(to + 5, at->offset);
}

/* how far line N is from the first one */
int far countBytesBefore(window *w, int n)
{
	unsigned char *p = CODE(w)->lengths;
	int sum, i;

	for (sum = i = 0; i < n; i++)
		sum += *p++;
	return sum;
}

/* a line: the name or the line of the source, which has the length 0; the next line is the instruction.
   bug (read, not run): whether the name is asked for a second time, with room for the mark of the area before it, depends on
   adjustSegment() of a variable that has no value yet, instead of at.segment. When that gives 0, the mark or two spaces are
   written over the first two letters of the name */
void far codeLine(char *to, unsigned line, window *w)
{
	address at, named;
	char kind;
	char *s;
	int found;
	unsigned loaded;
	sourcePlace from;
	char text[LINE_ROOM];
	codeData *d = CODE(w);

	at = d->code.at;
	kind = 0;
	s = text;
	found = 0;
	at.offset += countBytesBefore(w, line);
	named.offset = at.offset;
	named.segment = d->codeSegment;
	if (!inStub(at.segment) && (kind = nameAddress(&named, s, NAME_ANY)) != 0)
		found = PLACE_OF(&named, &from);
	if (!inStub(at.segment)) {
		if (adjustSegment(&loaded))
			kind = nameAddress(&named, s + AREA_COLUMNS, NAME_ANY);
		found = PLACE_OF(&named, &from);
	}
	*s++ = ' ';
	*s++ = ' ';
	if (kind && (d->mixed == MIX_YES || kind != NAME_LINE) && (line <= 0 || d->lengths[line - 1]) && !nameOnLineAbove) {
		int n = strlen(s);

		if (d->mixed == MIX_YES && found > 0 && n < LINE_ROOM - 3) {
			s += strlen(s);
			*s++ = ':';
			*s++ = ' ';
			*s = 0;
			sourceLine(&from, s, LINE_ROOM - 1 - (s - text));
		}
		d->lengths[line] = 0;
		nameOnLineAbove = 1;
	} else {
#ifdef BC30
		if (profileMode == MODE_COVERAGE) {
			if (placeOfModule(moduleNumberOfCode(&named)) && hasUnreachedBlock(&named, 1)) {
				s[-2] = BLOCK_MARK;
				s[-1] = AREA_ARROW;
			}
		} else
#endif
		{
			area far *a;

			if ((a = findArea(&named)) != 0) {
				markOfArea(a);
				s[-2] = areaCharacter;
				s[-1] = AREA_ARROW;
			}
		}
		if (at.segment == programCs) {
			strcpy(s, "  cs:");
			hexWord(s + 5, at.offset);
			s += 9;
			if (at.offset == programCounter.offset) {
				d->programLine = line + 1;
				*s++ = lineArrow;
			} else
				*s++ = ' ';
		} else {
			putAddressInHex(s, &at);
			s += 9;
			*s++ = ' ';
		}
		memset(s, ' ', HEX_COLUMNS);
		{
			char *column = s;
			char asSource;
			int room;
			sourcePlace next;

			asSource = d->mixed == MIX_BOTH && found > 0;
			if (insideWidth(w) > WIDE_CODE)
				column += HEX_COLUMNS;
			room = LINE_ROOM - 1 - (column - text);
			named.offset += d->lengths[line] = disassemble(&at, asSource ? 0 : column, room);
			if (asSource) {
				*column = 0;
				if (PLACE_OF(&named, &next) > 0 || next.module != from.module)
					sourceLine(&from, column, LINE_ROOM - 1 - (column - text));
				if (*column)
					column[-1] = SOURCE_MARK;
				else
					disassemble(&at, column, room);
			}
		}
		if (insideWidth(w) > WIDE_CODE) {
			int i;

			for (i = 0; d->lengths[line] > i && i < HEX_COLUMNS / 2; i++) {
				hexByte(s, readByte(&at));
				at.offset++;
				s += 2;
			}
			*s = ' ';
			if (d->lengths[line] > i)
				*s = '+';
		}
		nameOnLineAbove = 0;
	}
	strcpy(to, text);
}

/* the scroll function of the pane. Backwards: instructions cannot be read from their ends. So this begins some way before,
   and goes on from there until an instruction ends where the pane begins; if none does, it begins one byte further away.
   bug (read, not run): 12 bytes for an instruction only with a 386, but not with a 486; Turbo Debugger has >= */
void far scrollCodePaneBy(window *w, int *lines)
{
	int total;
	int distance;
	int wanted;
	int least;
	char *p;
	int count;
	int n;
	address at;
	int sum;
	char kept;
	char lengths[MOST_LINES];
	char text[LINE_ROOM];
	codeData *d = CODE(w);

	if (*lines > 0) {
		if (*lines == 1 && d->lengths[0] == 0)
			(*lines)++;
		d->code.at.offset += countBytesBefore(w, *lines);
		movmem(d->lengths + *lines, d->lengths, MOST_LINES - *lines);
	} else if (*lines < 0) {
		wanted = *lines;
		least = smaller(100, (-wanted + 3) * (cpuType == CPU_386 ? 12 : 6));
		p = lengths;
		for (distance = least; least + 7 > distance; distance++) {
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
					sum = 0;
					while (wanted++ < 0 && n-- != 0) {
						if (p == lengths) {
#ifdef BC30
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
					nameOnLineAbove = 0;
					kept = d->lengths[0];
					codeLine(text, 0, w);
					d->lengths[0] = kept;
					if (*lines == -1 && nameOnLineAbove)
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
		total = d->programLine -= *lines;
		clamp(&total, 0, insideHeight(w));
		d->programLine = total;
	}
}

/* one line of the pane anew. LINE may be -1 */
static void near pascal remakeCodeLine(int line, window *w)
{
	codeData *d;
	int old;

	if (line >= 0) {
		d = CODE(w);
		old = w->pane;
		codeLine(lineOfPane, line, w);
		selectPane(w, old);
		strcpy(d->code.lines->items[line], lineOfPane);
	}
}

/* make COUNT lines anew, from FIRST on */
static void far prepareLineTexts(window *w, codePane *p, int first, int count)
{
	int i;

	nameOnLineAbove = 0;
	if (p->lines) {
		count = smaller(listCount(p->lines) - first, count);
		for (i = first; count + first > i; i++) {
			p->text(lineOfPane, i, w);
			strcpy(p->lines->items[i], lineOfPane);
		}
	}
	p->changed = 0;
}

/* the pane was scrolled BY lines: keep the texts that are still there, and make the others */
static void far shiftLines(window *w, codePane *p, int by)
{
	int height;
	int i;
	int first;
	int n;

	height = insideHeight(w);
	if (p->changed)
		prepareLineTexts(w, p, 0, height);
	else if (by && p->lines) {
		first = by > 0 && by < height ? height - by : 0;
		for (i = n = smaller(abs(by), height); i < height; i++)
			if (by > 0)
				strcpy(p->lines->items[i - n], p->lines->items[i]);
			else
				strcpy(p->lines->items[height - 1 - i + n], p->lines->items[height - 1 - i]);
		prepareLineTexts(w, p, first, n);
	}
}

static void near pascal drawMemoryLine(window *w, codePane *p, int line)
{
	place at;
	char colour;
	char *text;
	int skip;

	at.column = 0;
	at.row = line;
	if (!p->lines) {
		p->text(lineOfPane, line, w);
		text = lineOfPane;
	} else
		text = listItem(p->lines, line + 1);
	w->attribute = colour = p->colour ? p->colour(w, line) : w->colours->text | w->colours->background;
	fillLine(w, line, ' ');
	if (text) {
		skip = p->column - TEXT_COLUMN;
		if (strlen(text) > skip)
			putText(w, &at, text + skip);
	}
}

/* the last column that the cursor can go to */
static int near pascal lastColumn(window *w, codePane *p, int height)
{
	return larger(0, LINE_ROOM - insideWidth(w)) + TEXT_COLUMN;
}

/* the cursor goes to ROW and COLUMN, and LINES further, and the pane is scrolled when it has to be */
static void near pascal moveMemoryCursor(window *w, codePane *p, int row, int column, int lines, int widest)
{
	int last;
	char all;
	int anew;

	last = insideHeight(w) - 1;
	if (p->row != row || lines) {
		redrawLinesOfMemory(w, p, PS_LEAVE);
		p->row = row;
	}
	if (column < TEXT_COLUMN)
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
		all = p->column != column;
		anew = 0;
		p->column = column;
		if (lines) {
			p->scroll(w, &lines);
			anew = p->changed;
			shiftLines(w, p, lines);
		}
		if (abs(lines) == 1 && !all && !anew) {
			scrollLines(w, lines);
			drawMemoryLine(w, p, lines < 0 ? 0 : last);
			showLines(w);
		} else if (lines || all)
			redrawLinesOfMemory(w, p, PS_DRAW);
		markLine(w, PM_SHOW);
	}
	redrawLinesOfMemory(w, p, PS_ENTER);
}

/* the scroll bars. The vertical one stands for the whole segment. For the horizontal one Turbo Debugger has (to - 1) */
int far trackMemoryBars(window *w, codePane *p, int what)
{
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

	key = 1;
	first = 0;
	others = 0;
	widest = lastColumn(w, p, insideHeight(w));
	lines = 0;
	column = p->column;
	barAreas(w, &vertical, &horizontal);
#ifdef BC30
	lineAt = (height = heightOf(&vertical) - 2) > 1
#else
	height = heightOf(&vertical) - 2;
	lineAt = height > 1
#endif
		? (p->at.offset * (long)height + height / 2 - 1) / 0x10000L + 1
		: 0;
	if (widest > TEXT_COLUMN + 1)
		columnAt = larger(0, (width = widthOf(&horizontal) - 2) * (p->column - TEXT_COLUMN) / (widest - (TEXT_COLUMN - 1)) + 1);
	else
		columnAt = 0;
	if ((what & PM_VALUE_U) > PM_LINE) {
		int to;

		if (what & PM_SIDEWAYS) {
			to = (what & PM_VALUE_U) - PM_LINE;
			p->column = (widest - (TEXT_COLUMN - 1)) * to / width + TEXT_COLUMN;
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
				default:
					if (key)
						keyToPane(w, key);
					others = 1;
				}
			else
				others = 1;
			if (!others)
				moveMemoryCursor(w, p, p->row, column, lines, widest);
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

/* the show function of the pane. It has no cursor, but a coloured line */
void far redrawLinesOfMemory(window *w, codePane *p, int what)
{
	place at;
	int height;
	int width;
	int widest;
	address from;
	char colour;
	place cursor;
	char text[LINE_ROOM];

	height = insideHeight(w);
	at.column = 0;
	if (what == PS_DRAW) {
		if (p->changed && p->lines)
			prepareLineTexts(w, p, 0, height);
		for (at.row = 0; at.row < height; at.row++)
			drawMemoryLine(w, p, at.row);
		showWindow(w);
	} else {
		width = insideWidth(w);
		widest = lastColumn(w, p, height);
		colour = w->colours->text | w->colours->background;
		if (p->row >= height)
			p->row = height - 1;
		if (p->column > widest)
			p->column = widest;
		if (what == PS_ENTER && w == frontWindow) {
			hideCursor();
			colour = w->colours->selectedText | w->colours->background2;
		}
		colourLine(w, p->row, colour);
		showLine(w, p->row);
		from = p->at;
		from.offset += countBytesBefore(w, p->row);
		disassemble(&from, text, LINE_ROOM - 1);	/* in Turbo Debugger for contentValue; here nothing uses it */
		WHOLE(at) = FIRST(&w->inside);
		if (w == frontWindow) {
			WHOLE(cursor) = FIRST(&w->inside);
			cursor.row += p->row;
			cursor.column += smaller(p->column, width - 1);
			placeCursor(&cursor);
		}
	}
}

static void near pascal remakePane(window *w, codePane *p)
{
	p->changed = 1;
	redrawLinesOfMemory(w, p, PS_DRAW);
}

/* the key function of the pane */
int far obeyMemoryPaneKey(window *w, codePane *p, unsigned key)
{
	codeData *d;
	int last, width;
	char column, row;
	long lines;
	int widest;

	d = CODE(w);
	last = insideHeight(w) - 1;
	width = insideWidth(w);
	column = p->column;
	row = p->row;
	lines = 0;
	widest = lastColumn(w, p, last + 1);
	if (key & K_MOUSE)
		row = key;
	else if (!moveByKey(key, &column, &row, &lines, last, width / 4))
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
		case K_CLICK:
			if (p == &d->code) {
				int where;
				place at;

				at = lastMouseEvent()->at;
				if ((where = paneAt(w, &at, 0)) >= 0 && where >> 8 < 2) {
					waitForRelease();
					toggleAnAreaAtThisLine();
					break;
				}
			}
		default:
			return 0;
		}
	moveMemoryCursor(w, p, row, column, lines, widest);
	return 1;
}

static void near sayNotLoaded(void)
{
	showMessage(&errors[NOT_LOADED]);
}

static void near pascal drawCodePaneAgain(window *w)
{
	if (!(w->flags & WF_CHANGED)) {
		showProgramCode(w, PS_DRAW);
		showProgramCode(w, PS_ENTER);
	}
}

/* of the selected line */
int far pascal instructionAddress(window *w, address *to)
{
	codeData *d = CODE(w);

	*to = d->code.at;
	to->offset += countBytesBefore(w, d->code.row);
	return 1;
}

/* HOW 0: only the cursor goes there, if AT shows already. Otherwise AT becomes the first line */
static void far goToCode(window *w, address *at, char how)
{
	address to;
	int i;
	codeData *d = CODE(w);

	to = *at;
	instructionAddress(w, &d->previousCode);
again:
	if (how || d->code.at.segment != to.segment || d->code.at.offset > to.offset
			|| d->code.at.offset + countBytesBefore(w, insideHeight(w) - 1) <= to.offset) {
		d->code.at = to;
		d->code.row = 0;
		dropCodeLines(d);
	} else {
		for (i = 0; d->code.at.offset + countBytesBefore(w, i) < to.offset; i++)
			;
		if (d->code.at.offset + countBytesBefore(w, i) != to.offset) {
			how = 1;
			goto again;
		}
		while (d->lengths[i] == 0)
			i++;
		d->code.row = i;
		if (!compareAddresses(at, &programCounter))
			remakeCodeLine(i, w);
	}
	d->code.column = TEXT_COLUMN;
	codeToStubSegment(&to);
	d->codeSegment = to.segment;
	if (d->code.changed) {
		i = w->pane;
		prepareLineTexts(w, &d->code, 0, insideHeight(w));
		selectPane(w, i);
	}
	drawCodePaneAgain(w);
	if (d->code.row == 0 && !countBytesBefore(w, 1)) {
		showProgramCode(w, PS_LEAVE);
		d->code.row = 1;
		showProgramCode(w, PS_ENTER);
	}
}

/* the arrow goes to the line with the program's place */
void far showLineOfProgram(window *w)
{
	int i;
	int height;
	unsigned offset;
	codeData *d = CODE(w);
	char *s;

	i = 0;
	height = insideHeight(w);
	if ((s = listItem(d->code.lines, d->programLine)) != 0) {
		s += AREA_COLUMNS;
		s[ARROW_PLACE] = ' ';
	}
	d->programLine = 0;
	if (d->code.at.segment == programCs && d->code.at.offset <= programCounter.offset) {
		for (offset = d->code.at.offset; offset < programCounter.offset && i < height; i++)
			offset += d->lengths[i];
		if (i < height && offset == programCounter.offset) {
			while (d->lengths[i] == 0)
				i++;
			d->programLine = i + 1;
			s = listItem(d->code.lines, d->programLine);
			if (s)
				s[AREA_COLUMNS + ARROW_PLACE] = lineArrow;
		}
	}
}

/* bug (seen by running): evaluateLocation() gives 0 for a wrong text, not -1. So after its message this goes on with the
   address that was there before: the first line of the pane, which becomes the selected one */
void far getCodePlace(window *w)
{
#ifdef BC30
	char *text;
	codeData *d;
	address to;
	int module;

	text = askText(&headings[ASK_CODE], &codePlaces);
	if (text) {
#else
	char *text;
	address to;
	int module;
	codeData *d;

	if ((text = askText(&headings[ASK_CODE], &codePlaces)) != 0) {
#endif
		d = CODE(w);
		to = d->code.at;
		module = moduleNumberOfCode(&to);
		if (evaluateLocation(text, module, &to, 1) != -1) {
			if (adjustSegment(&to.segment))
				goToCode(w, &to, 1);
			else
				sayNotLoaded();
		}
	}
}

void far cpuToOrigin(window *w)
{
	goToCode(w, &programCounter, 0);
}

void far moveToPreviousCode(window *w)
{
	codeData *d;

	if ((d = CODE(w))->previousCode.segment || d->previousCode.offset)
		goToCode(w, &d->previousCode, 1);
}

void far followToTargetOfJump(window *w)
{
	address at;

	instructionAddress(w, &at);
	if (targetOf(&at))
		goToCode(w, &at, 1);
}

int far toggleMixedCode(void)
{
	codeData *d = CODE(frontWindow);

	d->mixed = ++d->mixed % 3;
	if (menuWindow)
		toScreen(menuWindow->covered, &menuWindow->frame);
	dropCodeLines(d);
	drawCodePaneAgain(frontWindow);
	showNewWindow(menuWindow);
	return 0;
}

char * far mixingSetting(void)
{
	return noYesBothTexts[CODE(frontWindow)->mixed];
}

/* shows the source line of the instruction at the cursor in a Module window, or beeps. showSourceOfCode() of Turbo
   Debugger's CPUWIN.C */
int far showSourceHere(window *w)
{
	sourcePlace from;
	address at;

	instructionAddress(w, &at);
	codeToStubSegment(&at);
	if (PLACE_OF(&at, &from))
		return showSourceAt(&from, 0);
	shortBeep();
	return 0;
}

int far pascal showCodeAt(window *w, address *at)
{
	goToCode(w, at, 0);
	showProgramCode(w, PS_LEAVE);
	return 1;
}

static void near pascal titleCpu(window *w)
{
	char title[82];

	if (monitorRuns)
		strcpy(title, "VIRTUAL CPU 8086");
	else {
		static char *cpuNames[] = { "8086", "80186", "80286", "80386", "80486" };

		strcpy(title, linkOpen ? "REMOTE CPU " : "CPU ");
		strcat(title, cpuNames[cpuType]);
	}
	setTitle(w, title);
}

int far pascal displayProgramInCpu(window *w)
{
	int shown;
	codeData *d = CODE(w);

	titleCpu(w);
	if (d->programLine)
		remakeCodeLine(d->programLine - 1, w);
	shown = showCodeAt(w, &programCounter);
	return shown;
}

void far revealCpuWindow(void)
{
	if (!showKind(W_CPU))
		showACpu(0);
	else
		displayProgramInCpu(frontWindow);
}

void far followProgram(int always)
{
	window *w;
	codeData *d;

	if ((w = findKind(W_CPU)) != 0) {
		d = CODE(w);
		if (always || d->code.segment != programCs) {
			d->code.segment = programCs;
			dropCodeLines(d);
		}
		changeOfKind(w, W_CPU);
	}
}

void far dropCpuTexts(void)
{
	window *w;

	if ((w = findKind(W_CPU)) != 0)
		dropCodeLines(CODE(w));
}

/* memory for N lines.
   bug (read, not run): only a failure at the last line gives 0. When there is no memory for the list or for an earlier line,
   this gives 1 */
static int near pascal newLines(codePane *p, int n, int size)
{
	char *s;

	if ((p->lines = newList(n)) != 0)
		while (n-- && (s = newZeroed(size)) != 0)
			addItem(p->lines, s);
	return n ? 1 : 0;
}

static int near pascal newCodeLines(window *w)
{
	codeData *d;
	int height;
	int i;

	d = CODE(w);
	height = heightOf(&largestScreen);
	if (height == 25)		/* the lines of the usual screen; 43 are an EGA's, 50 a VGA's */
		i = 0;
	else if (height == 43)
		i = 1;
	else
		i = 2;
	if (enoughMemory(screenRows[i] * LINE_ROOM + 2048))
		return newLines(&d->code, screenRows[i], LINE_ROOM);
	return 0;
}

place leastCpu = { 40, 6 }, cpuSize = { 60, 13 };
windowType cpuWindow = { &leastCpu, SET_CODE, WB_SINGLE, arrangeCpuPanes, disposeCpuPanes, W_CPU, sizeof(codeData), CODE_HELP };

int far pascal makeCpuWindow(address *code, place *size, int mixed)
{
	rectangle frame;
	place *wanted;
	window *w;
	codeData *d;

	if (!hasProgramName()) {
		showMessage(&errors[NO_PROGRAM]);
		return 0;
	}
	wanted = size ? size : &cpuSize;
	if (!showKind(W_CPU)) {
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &cpuWindow)) != 0) {
			d = CODE(w);
			if (newCodeLines(w)) {
				d->code.segment = code->segment;
				d->mixed = mixed;
				d->code.scroll = scrollCodePaneBy;
				d->code.text = codeLine;
				d->code.changed = 1;
				d->code.at = *code;
				codeToStubSegment(code);
				d->codeSegment = code->segment;
				redraw = 1;
				d->code.column = TEXT_COLUMN;
				titleCpu(w);
				addWindow(w);
			} else
				return noRoomForWindow(w);
		}
	} else {
		w = frontWindow;
		d = CODE(w);
		d->code.at = *code;
		codeToStubSegment(code);
		d->codeSegment = code->segment;
		dropCodeLines(d);
		changeOfKind(w, W_CPU);
	}
	if (w) {
		d->code.summed = 0;
		changePane(w, CODE_PANE);
		return 1;
	}
	return 0;
}

/* how source and instructions are mixed: MIX_ */
int far pascal howCpuIsMixed(window *w)
{
	return CODE(w)->mixed;
}

void far moveCpuWindowTo(address *at)
{
	window *w;

	if ((w = findKind(W_CPU)) != 0) {
		changeOfKind(w, W_CPU);
		goToCode(w, at, 0);
	}
}
