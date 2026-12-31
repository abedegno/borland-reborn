/* target: ovr178 */
/* td286: seg062 */
/* td286 bc30: seg066 */
/* tdw: seg017_0A6A */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr179 */
/* tdw bc30: seg020_0000 */
/* td bc30: ovr188 ovr189 */
/* FPUWIN.C: the Numeric Processor window: the registers of the 8087 or its emulator, its control bits and its status bits,
   each in a pane of its own. The functions of the panes are in an overlay of their own.
   match: some names are odd because they have to give the order of the stubs (doInStatusList, mostStatusLines) */
#include "ASK.H"
#include "RUN.H"
#include "EXPR.H"
#include "REMOTE.H"
#include "FPUWIN.H"
#include "TOOLS.H"
#include "TEXTS.H"
#include "HINTTEXT.H"
#ifdef TD286
#include "PROTECT.H"
#endif
#ifdef BC30
#include "CLIPBRD.H"
#endif

/* variables that the headers declare */
fpuState savedFpu;
char patchedFpu;

#define NO_COPROCESSOR	BY_VERSION(34, 30)		/* errors */
#define ENTER_NEW_VALUE	25		/* headings */

/* the window's data: the lists of its three panes */
typedef struct {
	listPane *registers, *control, *status;
} fpuLists;
#define LISTS(w)	((fpuLists *)(w)->data)
#define REGISTERS_PANE	1
#define CONTROL_PANE	2
#define STATUS_PANE	3

#ifdef BC30				/* match: the order of the overlays' entries */
int far clearRegister(window *w);
int far changeRegister(window *w);
int far emptyRegister(window *w);
int far toggleControlItem(window *w);
int far toggleStatusWord(window *w);

void far showRegister(window *w, int what);
void far showControl(window *w, int what);
void far showStatusPane(window *w, int what);
int far useRegistersKey(window *w, int key);
int far useControlPane(window *w, int key);
int far doInStatusList(window *w, int key);
int far markRegister(window *w, int what);
int far markControl(window *w, int what);
int far markStatusBar(window *w, int what);
int far copyRegisterLine(int n, void *context);
void far clipOfRegisters(window *w, int what);
int far copyControlLine(int n, void *context);
void far clipOfControl(window *w, int what);
int far copyStatusLine(int n, void *context);
void far clipOfStatus(window *w, int what);
void far addCoprocessorPanes(window *w);
int far pascal readControlField(int n, int change);
int far pascal readStatusField(int n, int change);
int far numberOfRegisterLines(void);
int far mostControlLines(void);
int far mostStatusLines(void);
void far disposeLists(window *w);
#else
int far clearRegister(window *w);
int far emptyRegister(window *w);
int far changeRegister(window *w);
int far toggleControlItem(window *w);
int far toggleStatusWord(window *w);

void far disposeLists(window *w);
void far addCoprocessorPanes(window *w);
int far pascal readStatusField(int n, int change);
int far pascal readControlField(int n, int change);
int far useRegistersKey(window *w, int key);
int far useControlPane(window *w, int key);
int far doInStatusList(window *w, int key);
void far showRegister(window *w, int what);
void far showControl(window *w, int what);
void far showStatusPane(window *w, int what);
int far markRegister(window *w, int what);
int far markControl(window *w, int what);
int far markStatusBar(window *w, int what);
#endif

/* the lines of the two panes with bits */
#define CONTROL_LINES	10
#define PRECISION_LINE	7
#define ROUNDING_LINE	8
#define STATUS_LINES	9
#define CODES_LINE	7
#define TOP_LINE	8
char *controlNames[CONTROL_LINES] = { "im", "dm", "zm", "om", "um", "pm", "iem", "pc", "rc", "ic" };
char *statusNames[STATUS_LINES] = { "ie", "de", "ze", "oe", "ue", "pe", "ir", "cc", "st" };

char emptyText[] = "Empty";

extern menuItem MENU_FAR registerItems[], MENU_FAR controlItems[], MENU_FAR statusItems[];
menu MENU_FAR registerMenu = { registerItems, 0, 0, 0, ML_FIRST, 'C' - '@' };
menuItem MENU_FAR registerItems[] = {
	{ zeroText, 'Z', clearRegister, 0, 0, BY_VERSION(348, 359), 0, 0, MI_CLOSES, HT_FPU_ZERO },
	{ emptyText, 'E', emptyRegister, 0, 0, BY_VERSION(350, 361), 0, 0, MI_CLOSES, HT_FPU_EMPTY },
	{ changeText, 'C', changeRegister, 0, BY_VERSION(0, MF_ASKS), BY_VERSION(349, 360), 0, 0, MI_CLOSES, HT_FPU_CHANGE },
	{ 0 }
};
menu MENU_FAR controlMenu = { controlItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR controlItems[] = {
	{ toggleText, 'T', toggleControlItem, 0, 0, BY_VERSION(351, 362), 0, 0, MI_CLOSES, HT_FPU_CONTROL },
	{ 0 }
};
menu MENU_FAR statusMenu = { statusItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR statusItems[] = {
	{ toggleText, 'T', toggleStatusWord, 0, 0, BY_VERSION(352, 363), 0, 0, MI_CLOSES, HT_FPU_STATUS },
	{ 0 }
};

char *coprocessorNames[] = { "Emulator", "8087", "80287", "80387", text80486 };

#define COPROCESSOR_HELP BY_VERSION(345, 356)
#define CONTROL_HELP	BY_VERSION(346, 357)
#define STATUS_HELP	BY_VERSION(347, 358)
#ifdef BC30
/* bug (read, not run): the two functions for the bar have changed places. So each of the panes with bits shows, and is moved by, the
   bar of the other one's list */
paneType controlPane = { showControl, useControlPane, clipOfControl, markStatusBar, &controlMenu, 0, CONTROL_HELP };
paneType statusPane = { showStatusPane, doInStatusList, clipOfStatus, markControl, &statusMenu, 0, STATUS_HELP };
paneType registersPane = { showRegister, useRegistersKey, clipOfRegisters, markRegister, &registerMenu, 0, COPROCESSOR_HELP };
#else
paneType controlPane = { showControl, useControlPane, 0, markControl, &controlMenu, CONTROL_HELP };
paneType statusPane = { showStatusPane, doInStatusList, 0, markStatusBar, &statusMenu, STATUS_HELP };
paneType registersPane = { showRegister, useRegistersKey, 0, markRegister, &registerMenu, COPROCESSOR_HELP };
#endif

/* the bit of each line, in both words; those with more than one bit have 0 */
unsigned lineBits[CONTROL_LINES] = { 1, 2, 4, 8, 0x10, 0x20, 0x80, 0, 0, 0x1000 };

/* a number for coprocessorNames */
#if defined(TD286)				/* the part in real mode has looked */
#define KIND_OF_FPU	(realFpuType() - 1)
#elif defined(TDW)				/* no other machine */
#define KIND_OF_FPU	(patchedFpu ? _8087 : 0)
#else
#define KIND_OF_FPU	(linkOpen ? remoteHasFpu - 1 : patchedFpu ? _8087 : 0)
#endif

/* the title: which coprocessor, and its last instruction */
void far showCoprocessorInstruction(window *w)
{
	char text[70];
	int kind;

	kind = KIND_OF_FPU;
	sprintf(text, "%s IPTR=%c%.4X OPCODE=%.3X OPTR=%c%.4X", coprocessorNames[kind],
		hexDigit(savedFpu.instructionHigh), savedFpu.instructionOffset, savedFpu.opcode,
		hexDigit(savedFpu.operandHigh), savedFpu.operandOffset);
	setTitle(w, text);
}

char *tagNames[] = { "Valid", "Zero", "Spec.", emptyText };	/* by TAG_ */
place leastCoprocessor = { 55, 3 }, coprocessorSize = { 55, 11 };
windowType coprocessorWindow = { &leastCoprocessor, SET_CODE, WB_SINGLE, addCoprocessorPanes, disposeLists, W_COPROCESSOR,
	sizeof(fpuLists), COPROCESSOR_HELP };

/* ---- the panes: list panes (LISTPANE.C) */
#ifndef TDW
#pragma codeseg FPUPANES_TEXT
#endif
void far showRegister(window *w, int what)
{
	if (what == PS_DRAW)
		showCoprocessorInstruction(w);
	selectPane(w, REGISTERS_PANE);
	showList(w, LISTS(w)->registers, what);
}

void far showControl(window *w, int what)
{
	selectPane(w, CONTROL_PANE);
	showList(w, LISTS(w)->control, what);
}

void far showStatusPane(window *w, int what)
{
	selectPane(w, STATUS_PANE);
	showList(w, LISTS(w)->status, what);
}

int far useRegistersKey(window *w, int key)
{
	return listKey(w, LISTS(w)->registers, key);
}

/* Enter and the space bar change the bit */
int far useControlPane(window *w, int key)
{
	if (key == K_ENTER || (key & 0xFF) == ' ')
		return toggleControlItem(w);
	return listKey(w, LISTS(w)->control, key);
}

int far doInStatusList(window *w, int key)
{
	if (key == K_ENTER || (key & 0xFF) == ' ')
		return toggleStatusWord(w);
	return listKey(w, LISTS(w)->status, key);
}

int far markRegister(window *w, int what)
{
	return markCurrentItem(w, LISTS(w)->registers, what, 0);
}

/* these two panes have no horizontal bar */
int far markControl(window *w, int what)
{
	if (what == PM_SHOW)
		what |= BA_DRAW_VERTICAL;
	else if (what & PM_SIDEWAYS)
		return 0;
	return markCurrentItem(w, LISTS(w)->control, what, 0);
}

int far markStatusBar(window *w, int what)
{
	if (what == PM_SHOW)
		what |= BA_DRAW_VERTICAL;
	else if (what & PM_SIDEWAYS)
		return 0;
	return markCurrentItem(w, LISTS(w)->status, what, 0);
}

#ifdef BC30
/* the visitors of forSelectedLines(): line N goes to the clipboard. 0 when there is no memory */
int far copyRegisterLine(int n, void *context)
{
	clip *c;

	if ((c = newZeroed(sizeof(clip))) != 0) {
		c->kind = CK_COPROCESSOR;
		c->of.line.number = n;
		addToClipboard(c);
		return 1;
	}
	return 0;
}

void far clipOfRegisters(window *w, int what)
{
	fpuLists *l = LISTS(w);

	if (what == PC_COPY)
		forSelectedLines(w, l->registers, copyRegisterLine, 0);
}

int far copyControlLine(int n, void *context)
{
	clip *c;

	if ((c = newZeroed(sizeof(clip))) != 0) {
		c->kind = CK_CONTROL;
		c->of.line.number = n;
		addToClipboard(c);
		return 1;
	}
	return 0;
}

void far clipOfControl(window *w, int what)
{
	fpuLists *l = LISTS(w);

	if (what == PC_COPY)
		forSelectedLines(w, l->control, copyControlLine, 0);
}

int far copyStatusLine(int n, void *context)
{
	clip *c;

	if ((c = newZeroed(sizeof(clip))) != 0) {
		c->kind = CK_STATUS;
		c->of.line.number = n;
		addToClipboard(c);
		return 1;
	}
	return 0;
}

void far clipOfStatus(window *w, int what)
{
	fpuLists *l = LISTS(w);

	if (what == PC_COPY)
		forSelectedLines(w, l->status, copyStatusLine, 0);
}
#endif

/* the control bits and the status bits get 7 columns each, at the right */
void far addCoprocessorPanes(window *w)
{
	place size;

	WHOLE(size) = insideWidth(w) - 14;
	addPane(w, 1, &size, &controlPane);
	size.column += 7;
	addPane(w, 2, &size, &statusPane);
	addPane(w, 0, 0, &registersPane);
}

/* the value of line N, from 0 on. With CHANGE it becomes the next one */
int far pascal readControlField(int n, int change)
{
	char value;

	switch (n) {
	case PRECISION_LINE:
		value = savedFpu.control.bits.precision;
		if (change) {
			if (++value == 4)
				value = 0;
			savedFpu.control.bits.precision = value;
		}
		break;
	case ROUNDING_LINE:
		value = savedFpu.control.bits.rounding;
		if (change) {
			if (++value == 4)
				value = 0;
			savedFpu.control.bits.rounding = value;
		}
		break;
	default:
		value = savedFpu.control.word & lineBits[n] ? 1 : 0;
		if (change)
			savedFpu.control.word ^= lineBits[n];
#ifndef TD286
		break;
#endif
	}
	return value;
}

/* the same for the status. When the top changes, the numbers go round, so that each stays in its register; the tags are not
   counted from the top */
int far pascal readStatusField(int n, int change)
{
	char value;

	switch (n) {
	case CODES_LINE:
		value = savedFpu.status.bits.codes | savedFpu.status.bits.code3 << 3;
		if (change) {
			if (++value == 16)
				value = 0;
			savedFpu.status.bits.codes = value;
			savedFpu.status.bits.code3 = value >> 3;
		}
		break;
	case TOP_LINE:
		value = savedFpu.status.bits.top;
		if (change) {
			number80 first;

			first = savedFpu.registers[0];
			if (++value == REGISTERS)
				value = 0;
			savedFpu.status.bits.top = value;
			movmem(&savedFpu.registers[1], &savedFpu.registers[0], sizeof(number80) * (REGISTERS - 1));
			savedFpu.registers[REGISTERS - 1] = first;
		}
		break;
	default:
		value = savedFpu.status.word & lineBits[n] ? 1 : 0;
		if (change)
			savedFpu.status.word ^= lineBits[n];
#ifndef TD286
		break;
#endif
	}
	return value;
}

#define NUMBER_WIDTH	27

/* "Valid ST(0) 1.5   3FFF C000 0000 0000 0000" */
char * far registerLineText(int n)
{
	static char line[80];
	int i;
	char *at = line + 5;
	int *word;
	char tag;

	setmem(line, 69, ' ');
	n--;
	tag = setTag(n, TS_READ);
	strcpy(line + 5 - strlen(tagNames[tag]), tagNames[tag]);
	*at++ = ' ';
	strcpy(at, "ST(");
	at += 3;
	*at++ = n + '0';
	*at++ = ')';
	*at++ = ' ';
	if (tag != TAG_EMPTY) {
		number80 number;

		number = savedFpu.registers[n];
		sprintf(at, "%-27.17Lg", number);
	} else
		setmem(at, NUMBER_WIDTH, ' ');
	at += NUMBER_WIDTH;
	word = &savedFpu.registers[n].words[4];
	for (i = 0; i < 5; i++, word--) {
		*at++ = ' ';
		hexWord(at, *word);
		at += 4;
	}
	*at = 0;
	return line;
}

char * far describeControlValue(int n)
{
	static char text[7];
	char value;
	char *at;

	value = readControlField(--n, 0);
	text[0] = ' ';
	strcpy(text + 3 - strlen(controlNames[n]), controlNames[n]);
	at = text + strlen(text);
	*at++ = '=';
	*at++ = hexDigit(value);
	*at = 0;
	return text;
}

char * far describeStatusValue(int n)
{
	static char text[7];
	char value;
	char *at;

	value = readStatusField(--n, 0);
	text[0] = ' ';
	strcpy(text + 1, statusNames[n]);
	at = text + strlen(text);
	*at++ = '=';
	*at++ = hexDigit(value);
	*at = 0;
	return text;
}

int far numberOfRegisterLines(void)
{
	return REGISTERS;
}

int far mostControlLines(void)
{
	return CONTROL_LINES;
}

int far mostStatusLines(void)
{
	return STATUS_LINES;
}

void far disposeLists(window *w)
{
	fpuLists *l;

	if (w && (l = w->data) != 0) {
		dispose(l->registers);
		dispose(l->control);
		dispose(l->status);
	}
}

/* ---- the window */
#ifndef TDW
#pragma codeseg
#endif
int far pascal openCoprocessorWindow(place *size)
{
	rectangle frame;
	place *wanted;
	window *w;
	fpuLists *l;

	if (!hasFpu()) {
		if (!rectanglesGiven)
			showMessage(&errors[NO_COPROCESSOR]);
		return 0;
	}
	if (!showKind(W_COPROCESSOR)) {
		wanted = size ? size : &coprocessorSize;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &coprocessorWindow)) != 0) {
			l = w->data;
#ifdef BC30
			l->registers = newFunctionPane((lineText)registerLineText, (lineCounter)numberOfRegisterLines, 0, 0);
			l->control = newFunctionPane((lineText)describeControlValue, (lineCounter)mostControlLines, 0, 0);
			l->status = newFunctionPane((lineText)describeStatusValue, (lineCounter)mostStatusLines, 0, 0);
#else
			l->registers = newFunctionPane((lineText)registerLineText, 0, (lineCounter)numberOfRegisterLines, 0);
			l->control = newFunctionPane((lineText)describeControlValue, 0, (lineCounter)mostControlLines, 0);
			l->status = newFunctionPane((lineText)describeStatusValue, 0, (lineCounter)mostStatusLines, 0);
#endif
			if (!l->registers || !l->control || !l->status)
				return noRoomForWindow(w);
			redraw = 1;
			addWindow(w);
			changePane(w, REGISTERS_PANE);
		} else
			return 0;
	}
	return 1;
}

/* ---- the commands of the local menus.
   match: four of them have no return statement, and give back whatever is in AX */
int far clearRegister(window *w)
{
	int n;

	n = LISTS(w)->registers->line - 1;
	setmem(&savedFpu.registers[n], sizeof(number80), 0);
	setTag(n, TS_ZERO);
	showRegister(w, PS_DRAW);
	showRegister(w, PS_ENTER);
#ifdef BC30
	programChanged();
#endif
}

int far emptyRegister(window *w)
{
	setTag(LISTS(w)->registers->line - 1, TS_EMPTY);
	showRegister(w, PS_DRAW);
	showRegister(w, PS_ENTER);
#ifdef BC30
	programChanged();
#endif
}

int far changeRegister(window *w)
{
	static list *typedNumbers;
	int done = 0;
	char *text;
#if defined(BC30) && !defined(TD286)
	int kind;

	kind = KIND_OF_FPU;
	if (isWindows() && kind == 0) {		/* the emulator of Windows has the numbers somewhere else */
		showMessage(&errors[NOT_CHANGED]);
		return 0;
	}
#endif

	text = askText(&headings[ENTER_NEW_VALUE], &typedNumbers);
	if (text) {
#if defined(BC30) && !defined(TD286)		/* match: the order on the stack */
		int n;
#endif
		number80 number;
		address at;
#if !defined(BC30) || defined(TD286)
		int n;
#endif

		n = LISTS(w)->registers->line - 1;
		at.segment = _SS;
		at.offset = (unsigned)&number;
		if (assignValueText(&at, TID_EXTENDED, text, n + 1, 0)) {
			movmem(&number, &savedFpu.registers[n], sizeof(number80));
			setTag(n, TS_VALID);
			showRegister(w, PS_DRAW);
			showRegister(w, PS_ENTER);
			done = 1;
		}
	}
	dispose(text);
	return done;
}

int far toggleControlItem(window *w)
{
	readControlField(LISTS(w)->control->line - 1, 1);
	showControl(w, PS_DRAW);
	showControl(w, PS_ENTER);
#ifdef BC30
	changedKind(W_CLIPBOARD);
#endif
}

int far toggleStatusWord(window *w)
{
	readStatusField(LISTS(w)->status->line - 1, 1);
	showRegister(w, PS_DRAW);		/* another register may be the top */
	showStatusPane(w, PS_DRAW);
	showStatusPane(w, PS_ENTER);
#ifdef BC30
	changedKind(W_CLIPBOARD);
#endif
}

int far pascal setTag(int n, int what)
{
	char tag = 0;

	if (what == TS_VALID && !(savedFpu.registers[n].words[0] | savedFpu.registers[n].words[1] | savedFpu.registers[n].words[2]
	| savedFpu.registers[n].words[3] | savedFpu.registers[n].words[4]))
		what = TS_ZERO;
	n += savedFpu.status.bits.top;
	n &= REGISTERS - 1;
	if (what == TS_READ)
		tag = savedFpu.tags >> (n << 1) & 3;
	else
		savedFpu.tags = savedFpu.tags & ~(3 << (n << 1)) | (what - 1 & 3) << (n << 1);
	return tag;
}

#ifdef BC30
/* for inspectClip(): LINE of PANE becomes the selected one, when W is a Numeric Processor window. It has to be the front window, too:
   the lists are taken from that */
void far pascal selectCoprocessorLine(window *w, int pane, int line)
{
	fpuLists *l;
	listPane *lines;

	if (w->kind == W_COPROCESSOR) {
		l = LISTS(frontWindow);
		switch (pane) {
		case REGISTERS_PANE:
			lines = l->registers;
			break;
		case CONTROL_PANE:
			lines = l->control;
			break;
		case STATUS_PANE:
			lines = l->status;
			break;
		}
		changePane(w, pane);
		lines->top = lines->line = line;
		redraw = 1;
		changeOfKind(w, W_EVERY);
	}
}
#endif
