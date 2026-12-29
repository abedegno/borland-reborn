/* target: seg005_0000 */
/* opts: -mm -O -d -Z */
/* COLOURS.C: "Customize" of the menu Colors: examples of the windows, a dialog and the menus, and a box to pick a colour from */
#include "INSTALL.H"
#include "MENUS.H"
#include "MOUSE.H"
#include "KEYS.H"
#include "SCREEN.H"
#define NEAR_MESSAGES
#include "MESSAGES.H"
#include "TEXTS.H"

#define abs(x)		__abs__(x)

/* an attribute from two fields of the colours that are being changed */
#define MIX(text, back)	(colours->text | colours->back)

#define ARROW_RIGHT	0xAF
#define ARROW_LEFT	0xAE

/* ---- the menus. Each command lets the user pick one colour. The menus for monochrome screens leave out the backgrounds */
#define PICKS(f)	DO(f), 0, 0, 0, MI_ASKS
#define PICKS_LINE(f)	DO(f), 0, 0, 1, MI_ASKS		/* with a line below */
#define SHOWS(f)	(menuCommand)(f), 0, MF_ARROW, 0, 0, 0, MI_ASKS
#define PATTERNS	(menuCommand)(void far *)&patternMenu, 0, MF_ARROW, 0, 1, 1, MI_RUNS

int far pickBackground(window *w);
int far pickSecondBackground(window *w);
int far pickBreakpointBackground(window *w);
int far pickText(window *w);
int far pickTitleText(window *w);
int far pickSourceText(window *w);
int far pickMarkedText(window *w);
int far pickFrame(window *w);
int far pickSelectedText(window *w);
int far pickDefaultText(window *w);
int far pickSymbol(window *w);
int far pickLetter(window *w);
int far pickBar(window *w);
int far pickFieldText(window *w);
int far pickInputBackground(window *w);
int far pickBarBackground(window *w);
int far pickButtonBackground(window *w);
int far customizeText(window *w);
int far customizeData(window *w);
int far customizeCode(window *w);
int far customizeOther(window *w);
int far customizeWindows(window *w);
int far customizeDialogs(window *w);
int far customizeMenus(window *w);
int far customizeScreen(window *w);
int far currentPattern(window *w);
int far useQuarterTone(window *w);
int far useHalfTone(window *w);
int far useBlank(window *w);
int far askPattern(window *w);

struct hints mainHints = { 0, altKeys, 0, 0 };

extern menuItem dataItems[], dataMonoItems[], codeItems[], codeMonoItems[], textItems[], textMonoItems[], dialogItems[],
	dialogMonoItems[], menuItems[], menuMonoItems[], kindItems[], patternItems[], screenItems[], screenMonoItems[], customItems[];

/* the two texts that Turbo Profiler has other words for */
#ifdef PROFILER
#define SECOND_BACKGROUND	"Active item background"
#else
#define SECOND_BACKGROUND	"Selected background"
#endif

static menu dataMenu = { dataItems };
menuItem dataItems[] = {
	{ "Window background", 'W', PICKS(pickBackground) },
	{ SECOND_BACKGROUND, 'S', PICKS_LINE(pickSecondBackground) },
	{ "Standard foreground", 't', PICKS(pickText) },
	{ "Active item foreground", 'A', PICKS(pickSelectedText) },
	{ "Selected foreground", 'e', PICKS(pickMarkedText) },
	{ "Current window border", 'C', PICKS(pickFrame) },
	{ "Button", 'u', PICKS(pickSymbol) },
	{ "Scroll bar", 'r', PICKS(pickBar) },
	{ 0 }
};
static menu dataMonoMenu = { dataMonoItems };
menuItem dataMonoItems[] = {
	{ "Standard text", 't', PICKS(pickText) },
	{ "Active item", 'A', PICKS(pickSelectedText) },
	{ "Selected text", 'e', PICKS(pickMarkedText) },
	{ "Current window border", 'C', PICKS(pickFrame) },
	{ "Button", 'u', PICKS(pickSymbol) },
	{ "Scroll bar", 'r', PICKS(pickBar) },
	{ 0 }
};
static menu codeMenu = { codeItems };
menuItem codeItems[] = {
	{ "Window background", 'W', PICKS(pickBackground) },
#ifdef PROFILER
	{ SECOND_BACKGROUND, 'S', PICKS_LINE(pickSecondBackground) },
#else
	{ "Selected text background", 'S', PICKS(pickSecondBackground) },
	{ "Breakpoint", 'B', PICKS_LINE(pickBreakpointBackground) },
#endif
	{ "Standard foreground", 't', PICKS(pickText) },
	{ "Active item foreground", 'A', PICKS(pickSelectedText) },
	{ "Selected text foreground", 'e', PICKS(pickMarkedText) },
	{ "Current window border", 'C', PICKS(pickFrame) },
	{ "Button", 'u', PICKS(pickSymbol) },
	{ "Scroll bar", 'r', PICKS(pickBar) },
	{ 0 }
};
static menu codeMonoMenu = { codeMonoItems };
menuItem codeMonoItems[] = {
	{ "Standard text", 't', PICKS(pickText) },
	{ "Active item", 'A', PICKS(pickSelectedText) },
	{ "Selected text", 'e', PICKS(pickMarkedText) },
	{ "Current window border", 'C', PICKS(pickFrame) },
	{ "Button", 'u', PICKS(pickSymbol) },
	{ "Scroll bar", 'r', PICKS(pickBar) },
	{ 0 }
};
static menu textMenu = { textItems };
menuItem textItems[] = {
	{ "Window background", 'W', PICKS(pickBackground) },
#ifdef PROFILER
	{ "Selected text background", 'S', PICKS_LINE(pickSecondBackground) },
#else
	{ "Selected text background", 'S', PICKS(pickSecondBackground) },
	{ "Breakpoint", 'B', PICKS_LINE(pickBreakpointBackground) },
#endif
	{ "Standard foreground", 't', PICKS(pickSourceText) },
	{ "Selected text foreground", 'e', PICKS(pickSelectedText) },
	{ "Current window border", 'C', PICKS(pickFrame) },
	{ "Non-current border", 'N', PICKS(pickText) },
	{ "Button", 'u', PICKS(pickSymbol) },
	{ "Scroll bar", 'r', PICKS(pickBar) },
	{ 0 }
};
static menu textMonoMenu = { textMonoItems };
menuItem textMonoItems[] = {
	{ "Standard text", 't', PICKS(pickSourceText) },
	{ "Selected text", 'e', PICKS(pickSelectedText) },
	{ "Current window border", 'C', PICKS(pickFrame) },
	{ "Non-current border", 'N', PICKS(pickText) },
	{ "Button", 'u', PICKS(pickSymbol) },
	{ "Scroll bar", 'r', PICKS(pickBar) },
	{ 0 }
};
static menu dialogMenu = { dialogItems };
menuItem dialogItems[] = {
	{ "Window background", 'W', PICKS(pickBackground) },
#ifdef PROFILER
	{ "List and group background", 'i', PICKS(pickBarBackground) },
#else
	{ "List and group background", 'p', PICKS(pickBarBackground) },
#endif
	{ "Text entry background", 'T', PICKS(pickInputBackground) },
	{ "Highlight background", 'g', PICKS(pickSecondBackground) },
	{ "Button background", 'u', PICKS_LINE(pickButtonBackground) },
	{ "Window border", 'o', PICKS(pickFrame) },
	{ "Standard text", 'S', PICKS(pickTitleText) },
	{ "Information text", 'I', PICKS(pickText) },
	{ "Active item", 'A', PICKS(pickSelectedText) },
	{ "Default item", 'D', PICKS(pickDefaultText) },
	{ "Current list item", 'C', PICKS(pickMarkedText) },
	{ "List item", 'L', PICKS(pickFieldText) },
	{ "Hot letter", 'H', PICKS(pickLetter) },
	{ "Scroll bar", 'r', PICKS(pickBar) },
	{ "Close button", 'e', PICKS(pickSymbol) },
	{ 0 }
};
static menu dialogMonoMenu = { dialogMonoItems };
menuItem dialogMonoItems[] = {
	{ "Standard text", 'S', PICKS(pickTitleText) },
	{ "Active item", 'A', PICKS(pickSelectedText) },
	{ "Default item", 'D', PICKS(pickDefaultText) },
	{ "Current list item", 'C', PICKS(pickMarkedText) },
	{ "List item", 'L', PICKS(pickFieldText) },
	{ "Hot letter", 'H', PICKS(pickLetter) },
#ifdef PROFILER
	{ "Scroll bar", 'B', PICKS(pickBar) },
#else
	{ "Scroll bar", 'r', PICKS(pickBar) },
#endif
	{ "Close button", 'e', PICKS(pickSymbol) },
	{ 0 }
};
static menu menuMenu = { menuItems };
menuItem menuItems[] = {
	{ "Menu background", 'M', PICKS(pickBackground) },
	{ "Standard item", 'S', PICKS(pickText) },
#ifdef PROFILER
	{ SECOND_BACKGROUND, 'c', PICKS(pickButtonBackground) },
	{ "Active item forground ", 'A', PICKS(pickMarkedText) },
#else
	{ "Active item background", 'c', PICKS(pickButtonBackground) },
	{ "Active item foreground", 'A', PICKS(pickMarkedText) },
#endif
	{ "Hot letter", 'H', PICKS_LINE(pickLetter) },
	{ "Status foreground", 't', PICKS(pickSelectedText) },
#ifdef PROFILER
	{ "Status background", 'a', PICKS(pickSecondBackground) },
#else
	{ "Status background", 'b', PICKS(pickSecondBackground) },
#endif
	{ 0 }
};
static menu menuMonoMenu = { menuMonoItems };
menuItem menuMonoItems[] = {
	{ "Standard item", 'S', PICKS(pickText) },
	{ "Active item", 'A', PICKS(pickMarkedText) },
	{ "Hot letter", 'H', PICKS_LINE(pickLetter) },
	{ "Status message", 't', PICKS(pickSelectedText) },
	{ 0 }
};

static menu kindMenu = { kindItems };
menuItem kindItems[] = {
	{ "Text", 'T', SHOWS(customizeText) },
#ifdef PROFILER
	{ "Statistics", 'S', SHOWS(customizeData) },
	{ "Disassembly", 'D', SHOWS(customizeCode) },
#else
	{ "Data", 'D', SHOWS(customizeData) },
	{ "Low level", 'L', SHOWS(customizeCode) },
	{ "Other", 'O', SHOWS(customizeOther) },
#endif
	{ 0 }
};

/* the character that fills the desktop */
menu patternMenu = { patternItems, currentPattern };
menuItem patternItems[] = {
	{ "Quarter tone \xB0", 'Q', PICKS(useQuarterTone) },
	{ "Half tone    \xB1", 'H', PICKS(useHalfTone) },
	{ "Blank", 'B', PICKS(useBlank) },
	{ "Character...", 'C', PICKS(askPattern) },
	{ 0 }
};
static menu screenMenu = { screenItems };
menuItem screenItems[] = {
	{ "Pattern for background", 'P', PATTERNS },
	{ "Pattern background", 'a', PICKS(pickBackground) },
	{ "Pattern foreground", 't', PICKS(pickText) },
	{ "Window move", 'W', PICKS(pickSymbol) },
	{ 0 }
};
static menu screenMonoMenu = { screenMonoItems };
menuItem screenMonoItems[] = {
	{ "Pattern for background", 'P', PATTERNS },
	{ "Pattern", 'P', PICKS(pickText) },
	{ "Window move", 'W', PICKS(pickSymbol) },
	{ 0 }
};
static menu customMenu = { customItems, 0, 0, 0, ML_PULLED };
menuItem customItems[] = {
	{ "Windows", 'W', SHOWS(customizeWindows) },
	{ "Dialogs", 'D', SHOWS(customizeDialogs) },
	{ "Menus", 'M', SHOWS(customizeMenus) },
	{ "Screen", 'S', SHOWS(customizeScreen) },
	{ 0 }
};

/* ---- the examples */
typedef void (far *drawing)(void);

static colourSet *colours;		/* the set that is being changed */
static window *frameExample;		/* as a window looks while it is moved */
char noMenuExample;			/* 1 while examples of windows show; nothing looks at it */
static window *lowerExample;		/* the two windows */
static drawing showExample;		/* draws the examples again after a change */
static window *menuExample;
static window *dialogSample;
static window *firstExample;

/* bug: ARRANGE is a function with a parameter, but no caller gives one, so nothing shows it */
window *openExample(char *title, char column, char row, void (far *arrange)(window *w), int width, int height, int kind,
	char set)
{
	rectangle r;
	static windowType type = { 0, 0, WB_SINGLE };
	window *w;

	r.left = column;
	r.top = row;
	r.right = column + width;
	r.bottom = row + abs(height) + 1;
	type.arrange = arrange;
	type.kind = kind;
	type.colours = set;
	w = buildWindow(&r, &type);
	if (height > 0 && title) {
		w->title = copyText(title);
		drawTitle(w, 0);
	}
	return w;
}

/* the attribute with its two colours exchanged, and always one that can be read. Nothing calls it */
static int near pascal reversed(int colour)
{
	int old = colour;

	colour = colour & 0x88 | colour << 4 & 0x70 | colour >> 4 & 7;
	if ((colour = (colour & 0x70) >> 4 == (colour & 7) ? colour & 0xF : colour) == old)
		colour |= 0x70;
	return colour;
}

static void near pascal frameExampleAs(window *w, int current)
{
	window *front = frontWindow;

	w->border = current ? WB_DOUBLE : WB_SINGLE;
	if (current)
		frontWindow = w;
	frameWindow(w);
	frontWindow = front;
	drawTitle(w, current);
	w->attribute = MIX(text, background);
	clearInside(w);
}

/* the lines that all kinds but Text have */
static void near showLinesOfData(void)
{
	place at = origin;

	frameExampleAs(lowerExample, 0);
	frameExampleAs(firstExample, 1);
	firstExample->attribute = MIX(text, background);
	putText(firstExample, &at, "Normal text");
	at.row++;
	firstExample->attribute = MIX(selectedText, background2);
	putText(firstExample, &at, "Active item");
	at = origin;
	lowerExample->attribute = MIX(text, background);
	putText(lowerExample, &at, "Normal text");
	at.row++;
	lowerExample->attribute = MIX(markedText, background);
	putText(lowerExample, &at, "Selected text");
}

void far showFirstExample(void)
{
	rectangle vertical, horizontal;
	place at;

	addCloseBox(firstExample);
	showWindow(firstExample);
	barAreas(firstExample, &vertical, &horizontal);
	useBars(firstExample, BA_DRAW, &at, &vertical, &horizontal, 1, 1);
}

void far showTextExample(void)
{
	place at = origin;

	frameExampleAs(firstExample, 1);
	frameExampleAs(lowerExample, 0);
	firstExample->attribute = MIX(sourceText, background);
	putText(firstExample, &at, "Normal text");
	at.row++;
	firstExample->attribute = MIX(selectedText, background2);
	putText(firstExample, &at, "Selected text");
#ifndef PROFILER
	at.row++;
	putText(firstExample, &at, "Breakpoint");
	colourLine(firstExample, at.row, MIX(selectedText, breakpointBackground));
#endif
	at = origin;
	lowerExample->attribute = MIX(sourceText, background);
	showFirstExample();
	showWindow(lowerExample);
}

void far showDataExample(void)
{
	showLinesOfData();
	showFirstExample();
	showWindow(lowerExample);
}

void far showCodeExample(void)
{
#ifndef PROFILER
	place at = origin;
#endif

	showLinesOfData();
#ifndef PROFILER
	at.row = 2;
	putText(firstExample, &at, "Breakpoint");
	colourLine(firstExample, at.row, MIX(selectedText, breakpointBackground));
#endif
	showFirstExample();
	showWindow(lowerExample);
}

#ifndef PROFILER
void far showOtherExample(void)
{
	showLinesOfData();
	showFirstExample();
	showWindow(lowerExample);
}
#endif

void far showLastLine(void)
{
	showHints(shiftKeys() & SHIFT_ALL);
	if (hintHeld == 2)
		pressHint(16, 1);
}

static void near pascal fillBox(window *w, rectangle *r, char colour)
{
	w->attribute = colour;
	placePane(w, r);
	clearInside(w);
}

/* the place of a button is counted from the window's frame here, not from its inside */
static void near pascal shadowUnder(window *w, rectangle *button)
{
	rectangle r = *button;

	LAST(&r) -= 0x101;
	FIRST(&r) -= 0x101;
	shadowButton(w, &r);
}

/* on a screen without colours, a button has brackets */
static void near pascal putBrackets(int width)
{
	if (colours->flat) {
		place at = origin;

		putCharacter(dialogSample, &at, '[');
		at.column = at.column + width;
		putCharacter(dialogSample, &at, ']');
	}
}

/* the scroll bar of a list or an input line. FIELD is the number of its background in colourSet */
static void near pascal drawListBar(rectangle *area, int field)
{
	rectangle bar;
	place at;
	int old = colours->background;

	colours->background = ((unsigned char *)colours)[field];
	placePane(dialogSample, area);
	barAreas(dialogSample, &bar, area);
	useBars(dialogSample, BA_DRAW_VERTICAL, &at, &bar, area, 1, 1);
	colours->background = old;
}

void far showMenuExample(void)
{
	place first = origin;
	place second = origin;
	place third = origin;

	frameExampleAs(menuExample, 0);
	second.row = 1;
	third.row = 2;
	putText(menuExample, &first, " Menu item 1");
	colourLine(menuExample, first.row, MIX(text, background));
	first.column = 1;
	menuExample->attribute = MIX(letterText, background);
	putCharacter(menuExample, &first, 'M');
	putText(menuExample, &second, " Menu item 2");
	colourLine(menuExample, second.row, MIX(text, background));
	menuExample->attribute = MIX(letterText, background);
	second.column = 2;
	putCharacter(menuExample, &second, 'e');
	putText(menuExample, &third, " Current menu item");
	colourLine(menuExample, third.row, MIX(markedText, buttonBackground));
	third.column = 1;
	menuExample->attribute = MIX(letterText, buttonBackground);
	putCharacter(menuExample, &third, 'C');
	showWindow(menuExample);
	showLastLine();
	drawState();
}

void far showDialogExample(void)
{
	place second = origin;
	place third = origin;
	place fourth = origin;
	rectangle r;
	rectangle inside;
	place arrow;

	inside = dialogSample->frame;
	dialogDepth = 1;
	FIRST(&inside) += 0x101;
	LAST(&inside) -= 0x101;
	dialogSample->inside = inside;
	frameExampleAs(dialogSample, 1);
	addCloseBox(dialogSample);
	second.row = 1;
	third.row = 2;
	fourth.row = 3;

	/* an input line with its history */
	r.left = 2;
	r.top = 1;
	r.right = 19;
	r.bottom = 2;
	placePane(dialogSample, &r);
	dialogSample->attribute = MIX(titleText, background);
	putText(dialogSample, &origin, "Box title");
	dialogSample->attribute = MIX(letterText, background);
	putCharacter(dialogSample, &origin, 'B');
	r.left = 2;
	r.top = 2;
	r.right = 19;
	r.bottom = 4;
	fillBox(dialogSample, &r, MIX(fieldText, inputBackground));
	putText(dialogSample, &second, " History item");
	dialogSample->attribute = MIX(selectedText, background2);
	putText(dialogSample, &origin, " Text entry");
	dialogSample->attribute = MIX(markedText, inputBackground);
	putText(dialogSample, &third, " Current item");
	if (colours->flat) {
		arrow = third;
		putCharacter(dialogSample, &arrow, ARROW_RIGHT);
		arrow.column = arrow.column + 13;
		putCharacter(dialogSample, &arrow, ARROW_LEFT);
	}

	/* a list */
	r.left = 22;
	r.right = 36;
	r.bottom = 9;
	fillBox(dialogSample, &r, MIX(fieldText, barBackground));
	putText(dialogSample, &origin, " List item 1");
	putText(dialogSample, &fourth, " List item 2");
	dialogSample->attribute = MIX(selectedText, background2);
	putText(dialogSample, &second, " Highlight");
	dialogSample->attribute = MIX(markedText, barBackground);
	putText(dialogSample, &third, " Current item");
	if (colours->flat) {
		arrow = third;
		putCharacter(dialogSample, &arrow, ARROW_RIGHT);
		arrow.column = arrow.column + 13;
		putCharacter(dialogSample, &arrow, ARROW_LEFT);
	}

	/* check boxes and radio buttons */
	r.left = 2;
	r.top = 6;
	r.right = 19;
	r.bottom = 9;
	fillBox(dialogSample, &r, MIX(titleText, barBackground));
	putText(dialogSample, &origin, " [ ] Check box");
	putText(dialogSample, &third, " ( ) Radio Button");
	dialogSample->attribute = MIX(selectedText, barBackground);
	putText(dialogSample, &second, " [ ] Current item");
	dialogSample->attribute = MIX(letterText, barBackground);
	second = origin;
	second.column = 5;
	putCharacter(dialogSample, &second, 'C');
	second.row++;
	putCharacter(dialogSample, &second, 'C');
	second.row++;
	putCharacter(dialogSample, &second, 'R');

	r.left = 2;
	r.right = 19;
	r.top = 11;
	r.bottom = 11;
	placePane(dialogSample, &r);
	dialogSample->attribute = MIX(text, background);
	putText(dialogSample, &origin, "Information text");

	/* three buttons */
	r.left = 2;
	r.right = 10;
	r.top = 13;
	r.bottom = 13;
	fillBox(dialogSample, &r, MIX(titleText, buttonBackground));
	putText(dialogSample, &origin, " Button");
	putBrackets(7);
	dialogSample->inside = inside;
	shadowUnder(dialogSample, &r);
	r.left = 13;
	r.right = 21;
	fillBox(dialogSample, &r, MIX(defaultText, buttonBackground));
	putText(dialogSample, &origin, " Default");
	putBrackets(8);
	dialogSample->inside = inside;
	shadowUnder(dialogSample, &r);
	r.left = 24;
	r.right = 32;
	fillBox(dialogSample, &r, MIX(selectedText, buttonBackground));
	putText(dialogSample, &origin, " Active");
	putBrackets(7);
	if (colours->flat) {
		arrow = origin;
		dialogSample->attribute = MIX(text, background);
		arrow.column--;
		putCharacter(dialogSample, &arrow, ARROW_RIGHT);
		arrow.column = arrow.column + 9;
		putCharacter(dialogSample, &arrow, ARROW_LEFT);
	}
	dialogSample->inside = inside;
	shadowUnder(dialogSample, &r);
	showWindow(dialogSample);

	r.left = 22;
	r.top = 2;
	r.right = 36;
	r.bottom = 9;
	drawListBar(&r, 11);
	r.left = 2;
	r.top = 2;
	r.right = 18;
	r.bottom = 4;
	drawListBar(&r, 10);
	dialogDepth = 0;
}

/* the frame of a window that is being moved is written to the screen itself, over a window without a kind */
void far showMovedFrame(void)
{
	rectangle part;
	rectangle r;
	unsigned char colour = MIX(symbol, background2);
	int *row, *column;
	static windowType type = { 0, 0, WB_SINGLE };

	r.left = r.right = 37;
	r.top = r.bottom = 15;
	r.bottom = r.bottom + 3;
	r.right = r.right + 40;
	if (frameExample == 0)
		frameExample = buildWindow(&r, &type);

	/* bug: both blocks are a byte too small for their 41 cells, and nothing checks that there was memory */
	fillWords(row = newZeroed(81), CELL(colour, 0xC4), 41);
	fillWords(column = newZeroed(81), CELL(colour, 0xB3), 41);
	FIRST(&part) = LAST(&part) = FIRST(&r);
	part.right = part.right + widthOf(&r) - 2;
	part.bottom = part.top;
	cellToScreen(CELL(colour, 0xDA), (place *)&part);
	part.left++;
	toScreen(row, &part);
	part.bottom = part.top = part.top + heightOf(&r) - 1;
	toScreen(row, &part);
	part.left--;
	cellToScreen(CELL(colour, 0xC0), (place *)&part);
	FIRST(&part) = LAST(&part) = FIRST(&r);
	part.top++;
	part.bottom = part.bottom + heightOf(&r) - 2;
	part.right = part.left;
	toScreen(column, &part);
	part.left = part.right = part.right + widthOf(&r) - 1;
	toScreen(column, &part);
	part.top--;
	cellToScreen(CELL(colour, 0xBF), (place *)&part);
	part.top = part.top + heightOf(&r) - 1;
	cellToScreen(CELL(colour, 0xD9), (place *)&part);
	dispose(row);
	dispose(column);
}

void far showScreenExample(void)
{
	showMovedFrame();
}

void far callDrawing(drawing draw)
{
	if (draw)
		(*draw)();
}

static char *titles[] = {
#ifdef PROFILER
	0, "Dialog box", "Text Window", "Statistics Window", "Disassembly Window", "Other Window"
#else
	0, "Dialog box", "Text Window", "Data Window", "Low Level Window", "Other Window"
#endif
};

void far openExamples(int kind)
{
	colours = &colourSets[kind];
	firstExample = openExample(titles[kind], 37, 2, 0, 40, 5, W_MODULE, kind);
	lowerExample = openExample("Another window", 37, 10, 0, 40, 5, W_MODULE, kind);
}

void far openDialogExample(void)
{
	colours = &colourSets[KIND_DIALOG];
	dialogSample = openExample(titles[KIND_DIALOG], 37, 2, 0, 40, 14, W_NONE, KIND_DIALOG);
	dialogSample->flags = dialogSample->flags | WF_CENTRED;
	showDialogExample();
}

void far openMenuExample(void)
{
	colours = &colourSets[KIND_MENU];
	menuExample = openExample("", 37, 2, 0, 20, 3, W_NONE, KIND_MENU);
	menuExample->flags = menuExample->flags | WF_CENTRED;
	showMenuExample();
}

/* a window with a kind leaves nothing behind it, so that the desktop has to be drawn there */
static void near pascal removeExample(window *w)
{
	fillBuffer(areaAt(w->image), &w->frame, CELLOF(colourSets[KIND_SCREEN].text | colourSets[KIND_SCREEN].background,
		desktopCharacter));
	showWindow(w);
	disposeWindow(w);
}

void far closeExamples(void)
{
	removeExample(firstExample);
	removeExample(lowerExample);
	showExample = 0;
	redraw = 0;
}

void far closeDialogExample(void)
{
	disposeWindow(dialogSample);
	showExample = 0;
}

void far closeMenuExample(void)
{
	disposeWindow(menuExample);
	showExample = 0;
}

void far closeFrameExample(void)
{
	disposeWindow(frameExample);
	frameExample = 0;
	showExample = 0;
}

int far customizeColours(void)
{
	int (far *command)();

	if ((command = pickItem(&customMenu, 0)) != 0)
		(*command)();
	return paletteStale;
}

int far customizeWindows(void)
{
	int answer = 0;
	int (far *command)();

	noMenuExample = 1;
	if ((command = pickItem(&kindMenu, 0)) != 0)
		answer = (*command)();
	noMenuExample = 0;
	return answer;
}
