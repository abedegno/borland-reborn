/* target: ovr178 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr179 */
/* FPUWIN.C: the Numeric Processor window: the registers of the 8087 or its emulator, its control bits and its status bits,
   each in a pane of its own. The functions of the panes are in an overlay of their own, ovr179. Some names
   are odd because they have to give the order of the stubs (doInStatusList, mostStatusLines) */
#include "B2.H"
#include "B3.H"
#include "D7.H"

/* what FSAVE writes. C1.H has the same variable as an array of bytes */
#define REGISTERS	8
typedef struct {
	int words[5];			/* the mantissa, from the low word up, and the exponent with the sign. match: extended of A2.H
					   has unsigned words, and setTag() needs signed ones */
} number80;
typedef struct {
	union {
		unsigned word;
		struct {
			unsigned masks : 6;
			unsigned unused : 2;
			unsigned precision : 2;
			unsigned rounding : 2;
			unsigned infinity : 1;
		} bits;
	} control;
	union {
		unsigned word;
		struct {
			unsigned exceptions : 8;
			unsigned codes : 3;		/* C0 to C2 */
			unsigned top : 3;		/* the register that is ST(0) */
			unsigned code3 : 1;
			unsigned busy : 1;
		} bits;
	} status;
	int tags;				/* TAG_ of each register, two bits; they are not counted from the top */
	unsigned instructionOffset;
	unsigned opcode : 12;			/* without the first five bits, which are the same in all */
	unsigned instructionHigh : 4;		/* bits 16 to 19 of the address */
	unsigned operandOffset;
	unsigned unused : 12;
	unsigned operandHigh : 4;
	number80 registers[REGISTERS];		/* from ST(0) on */
} fpuState;
extern fpuState savedFpu;		/* 9E40h: the program's */

extern char linkOpen;
extern char remoteHasFpu;			/* the remote machine's: 0 none, 1 an emulator, 2 an 8087 ... (inferred) */
extern char fpuPatched;			/* the state is that of a real coprocessor (or of an emulator that has put real instructions into
					   the program) */
extern int _8087;			/* 0 none, 1: 8087, 2: 287, 3: 387, 4: 486 */
extern char placesGiven;		/* the windows are being opened from a configuration */
extern message far errors[], far headings[];
#define NO_COPROCESSOR	34		/* errors */
#define ENTER_NEW_VALUE	25		/* headings */
#define TID_EXTENDED	0x10

int far hasFpu(void);			/* SWITCH.C */
int far pascal assignValueText(address *at, int type, char *text, int registerNumber, unsigned mask);	/* EXPRTEXT.C */
extern char toggleText[], zeroText[], changeText[];	/* shared texts */
extern char text80486[];				/* 5BC7h: "80486" */

/* the window's data: the lists of its three panes */
typedef struct {
	listPane *registers, *control, *status;
} fpuLists;
#define LISTS(w)	((fpuLists *)(w)->data)
#define REGISTERS_PANE	1
#define CONTROL_PANE	2
#define STATUS_PANE	3

int far clearRegister(window *w);
int far emptyRegister(window *w);
int far changeRegister(window *w);
int far toggleControlItem(window *w);
int far toggleStatusWord(window *w);

void far disposeLists(window *w);
void far addCoprocessorPanes(window *w);
int far pascal readStatusField(int n, int change);
int far pascal readControlField(int n, int change);
char * far registerLineText(int n, void far *context);
char * far describeStatusValue(int n, void far *context);
int far numberOfRegisterLines(void far *context);
char * far describeControlValue(int n, void far *context);
int far mostStatusLines(void far *context);
int far useRegistersKey(window *w, int key);
int far useControlPane(window *w, int key);
int far doInStatusList(window *w, int key);
int far mostControlLines(void far *context);
void far showRegister(window *w, int what);
void far showControl(window *w, int what);
void far showStatusPane(window *w, int what);
int far markRegister(window *w, int what);
int far markControl(window *w, int what);
int far markStatusBar(window *w, int what);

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

extern menuItem registerItems[], controlItems[], statusItems[];
menu registerMenu = { registerItems, 0, 0, 0, ML_BAR, 'C' - '@' };
menuItem registerItems[] = {
	{ zeroText, 'Z', clearRegister, 0, 0, 348, 0, 0, MI_CLOSES, 31 },
	{ emptyText, 'E', emptyRegister, 0, 0, 350, 0, 0, MI_CLOSES, 32 },
	{ changeText, 'C', changeRegister, 0, 0, 349, 0, 0, MI_CLOSES, 33 },
	{ 0 }
};
menu controlMenu = { controlItems, 0, 0, 0, ML_BAR, 0 };
menuItem controlItems[] = {
	{ toggleText, 'T', toggleControlItem, 0, 0, 351, 0, 0, MI_CLOSES, 34 },
	{ 0 }
};
menu statusMenu = { statusItems, 0, 0, 0, ML_BAR, 0 };
menuItem statusItems[] = {
	{ toggleText, 'T', toggleStatusWord, 0, 0, 352, 0, 0, MI_CLOSES, 35 },
	{ 0 }
};

char *coprocessorNames[] = { "Emulator", "8087", "80287", "80387", text80486 };

paneType controlPane = { showControl, useControlPane, 0, markControl, &controlMenu, 346 };
paneType statusPane = { showStatusPane, doInStatusList, 0, markStatusBar, &statusMenu, 347 };
paneType registersPane = { showRegister, useRegistersKey, 0, markRegister, &registerMenu, 345 };

/* the bit of each line, in both words; those with more than one bit have 0 */
unsigned lineBits[CONTROL_LINES] = { 1, 2, 4, 8, 0x10, 0x20, 0x80, 0, 0, 0x1000 };

/* the title: which coprocessor, and its last instruction */
void far showCoprocessorInstruction(register window *w)
{
	char text[70];
	register int kind;

	kind = linkOpen ? remoteHasFpu - 1 : fpuPatched ? _8087 : 0;
	sprintf(text, "%s IPTR=%c%.4X OPCODE=%.3X OPTR=%c%.4X", coprocessorNames[kind],
		hexDigit(savedFpu.instructionHigh), savedFpu.instructionOffset, savedFpu.opcode,
		hexDigit(savedFpu.operandHigh), savedFpu.operandOffset);
	setTitle(w, text);
}

char *tagNames[] = { "Valid", "Zero", "Spec.", emptyText };	/* by TAG_ */
place leastCoprocessor = { 55, 3 }, coprocessorSize = { 55, 11 };
windowType coprocessorWindow = { &leastCoprocessor, 4, WB_SINGLE, addCoprocessorPanes, disposeLists, W_COPROCESSOR,
	sizeof(fpuLists), 345 };

int far pascal openCoprocessorWindow(place *size)
{
	rectangle frame;
	place *wanted;
	register window *w;
	register fpuLists *l;

	if (!hasFpu()) {
		if (!placesGiven)
			showMessage(&errors[NO_COPROCESSOR]);
		return 0;
	}
	if (!showKind(W_COPROCESSOR)) {
		wanted = size ? size : &coprocessorSize;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &coprocessorWindow)) != 0) {
			l = w->data;
			l->registers = newFunctionPane(registerLineText, 0, numberOfRegisterLines, 0);
			l->control = newFunctionPane(describeControlValue, 0, mostControlLines, 0);
			l->status = newFunctionPane(describeStatusValue, 0, mostStatusLines, 0);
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
int far clearRegister(register window *w)
{
	int n;

	n = LISTS(w)->registers->line - 1;
	setmem(&savedFpu.registers[n], sizeof(number80), 0);
	setTag(n, TS_ZERO);
	showRegister(w, PS_DRAW);
	showRegister(w, PS_ENTER);
}

int far emptyRegister(register window *w)
{
	setTag(LISTS(w)->registers->line - 1, TS_EMPTY);
	showRegister(w, PS_DRAW);
	showRegister(w, PS_ENTER);
}

static list *typedNumbers;

int far changeRegister(register window *w)
{
	int done = 0;
	char *text;
	number80 number;
	address at;
	int n;

	if ((text = askText(&headings[ENTER_NEW_VALUE], &typedNumbers)) != 0) {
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

int far toggleControlItem(register window *w)
{
	readControlField(LISTS(w)->control->line - 1, 1);
	showControl(w, PS_DRAW);
	showControl(w, PS_ENTER);
}

int far toggleStatusWord(register window *w)
{
	readStatusField(LISTS(w)->status->line - 1, 1);
	showRegister(w, PS_DRAW);		/* another register may be the top */
	showStatusPane(w, PS_DRAW);
	showStatusPane(w, PS_ENTER);
}

int far pascal setTag(int n, register int what)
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

/* ---- the panes: list panes (LISTPANE.C) */
#pragma codeseg FPUPANES_TEXT

void far showRegister(register window *w, register int what)
{
	if (what == PS_DRAW)
		showCoprocessorInstruction(w);
	selectPane(w, REGISTERS_PANE);
	showList(w, LISTS(w)->registers, what);
}

void far showControl(register window *w, register int what)
{
	selectPane(w, CONTROL_PANE);
	showList(w, LISTS(w)->control, what);
}

void far showStatusPane(register window *w, register int what)
{
	selectPane(w, STATUS_PANE);
	showList(w, LISTS(w)->status, what);
}

int far useRegistersKey(register window *w, register int key)
{
	return listKey(w, LISTS(w)->registers, key);
}

/* Enter and the space bar change the bit */
int far useControlPane(register window *w, register int key)
{
	if (key == K_ENTER || (key & 0xFF) == ' ')
		return toggleControlItem(w);
	return listKey(w, LISTS(w)->control, key);
}

int far doInStatusList(register window *w, register int key)
{
	if (key == K_ENTER || (key & 0xFF) == ' ')
		return toggleStatusWord(w);
	return listKey(w, LISTS(w)->status, key);
}

int far markRegister(register window *w, register int what)
{
	return markList(w, LISTS(w)->registers, what, 0);
}

/* these two panes have no horizontal bar */
int far markControl(register window *w, register int what)
{
	if (what == PM_SHOW)
		what |= BA_DRAW_VERTICAL;
	else if (what & PM_SIDEWAYS)
		return 0;
	return markList(w, LISTS(w)->control, what, 0);
}

int far markStatusBar(register window *w, register int what)
{
	if (what == PM_SHOW)
		what |= BA_DRAW_VERTICAL;
	else if (what & PM_SIDEWAYS)
		return 0;
	return markList(w, LISTS(w)->status, what, 0);
}

/* the control bits and the status bits get 7 columns each, at the right */
void far addCoprocessorPanes(register window *w)
{
	place size;

	WHOLE(size) = insideWidth(w) - 14;
	addPane(w, 1, &size, &controlPane);
	size.column += 7;
	addPane(w, 2, &size, &statusPane);
	addPane(w, 0, 0, &registersPane);
}

/* the value of line N, from 0 on. With CHANGE it becomes the next one */
int far pascal readControlField(register int n, register int change)
{
	register char value;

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
	}
	return value;
}

/* the same for the status. When the top changes, the numbers go round, so that each stays in its register; the tags are not
   counted from the top */
int far pascal readStatusField(register int n, register int change)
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
	}
	return value;
}

#define NUMBER_WIDTH	27

/* "Valid ST(0) 1.5   3FFF C000 0000 0000 0000" */
char * far registerLineText(int n, void far *context)
{
	static char line[80];
	int i;
	char tag;
	number80 number;
	register char *at = line + 5;
	register int *word;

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

char * far describeControlValue(register int n, void far *context)
{
	static char text[7];
	char value;
	register char *at;

	value = readControlField(--n, 0);
	text[0] = ' ';
	strcpy(text + 3 - strlen(controlNames[n]), controlNames[n]);
	at = text + strlen(text);
	*at++ = '=';
	*at++ = hexDigit(value);
	*at = 0;
	return text;
}

char * far describeStatusValue(register int n, void far *context)
{
	static char text[7];
	char value;
	register char *at;

	value = readStatusField(--n, 0);
	text[0] = ' ';
	strcpy(text + 1, statusNames[n]);
	at = text + strlen(text);
	*at++ = '=';
	*at++ = hexDigit(value);
	*at = 0;
	return text;
}

int far numberOfRegisterLines(void far *context)
{
	return REGISTERS;
}

int far mostControlLines(void far *context)
{
	return CONTROL_LINES;
}

int far mostStatusLines(void far *context)
{
	return STATUS_LINES;
}

void far disposeLists(register window *w)
{
	register fpuLists *l;

	if (w && (l = w->data) != 0) {
		dispose(l->registers);
		dispose(l->control);
		dispose(l->status);
	}
}
