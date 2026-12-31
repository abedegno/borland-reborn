/* target: ovr122 */
/* tdw: seg040_0000 */
/* td286: seg058 */
/* td286 bc30: seg062 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr123 */
/* tdw bc30: seg052_0000 */
/* td bc30: ovr129 */
/* CPUWIN.C: the CPU window, with panes for the program's code, registers, flags, stack and data, and the Registers and the Dump
   window, which have some of these panes. The panes are in an overlay of their own; the other one has the commands of the
   local menus and opens the windows */
#include "WINDOWS.H"
#include "SYMBOLS.H"
#include "PROGRAM.H"
#include "TEXTS.H"
#include "HINTTEXT.H"
#include "COMMANDS.H"
#include "ASK.H"
#include "ASSEMBLE.H"
#include "HISTORY.H"
#include "OVERLAYS.H"
#include "REMOTE.H"
#include "BREAKS.H"
#include "INSPECT.H"
#include "CPUPARTS.H"
#include "MODWIN.H"
#include "TOOLS.H"
#ifdef BC30
#include "DIALOG.H"
#include "CLIPBRD.H"
#endif

/* messages in errors */
#define NO_SEARCH	BY_VERSION(22, 19)		/* "No previous search expression" */
#define NOT_FOUND	BY_VERSION(23, 20)		/* "Search expression not found" */
#define NOT_LOADED	BY_VERSION(27, 24)		/* "Overlay not loaded" */
/* and in headings */
#define ASK_STACK	2		/* "Enter address to position to" */
#define ASK_DATA	3
#define ASK_CODE	8
#define ASK_SEARCH_BYTES 4		/* "Enter search bytes" */
#define ASK_SEARCH_CODE	5		/* "Enter search instruction or bytes" */
#define ASK_NEW_BYTES	6		/* "Enter new data bytes" */
#define ASK_INSTRUCTION	7		/* "Enter instruction to assemble" */
#define ASK_REGISTER	9		/* "Enter new value" */
#if defined(BC30) && !defined(TD286)
#define ASK_SELECTOR	39		/* "Enter new selector" */
#endif

#ifndef BC30
/* Six functions that only this file uses are called above their definitions. In TD.EXE they are public: the two overlays of this
   file reach each other through their stubs. Turbo Debugger 286 has the file as one module and calls them with `push cs' and a near
   call, which Turbo C 2.01 makes for a function that it has not seen yet only when that was declared static */
#ifdef TD286
#define FOR_FILE	static
#else
#define FOR_FILE
#endif
FOR_FILE void far dropCodeLines(cpuData *d);
FOR_FILE int far countBytesBefore(window *w, int n);
FOR_FILE int far trackMemoryBars(window *w, memoryPane *p, int what);
FOR_FILE void far redrawLinesOfMemory(window *w, memoryPane *p, int what);
FOR_FILE int far obeyMemoryPaneKey(window *w, memoryPane *p, unsigned key);
FOR_FILE void far showLineOfProgram(window *w);
#else
#define FOR_FILE
#endif

char screenRows[3] = { 15, 29, 35 };	/* lines that the code pane can have on a screen of 25, 43 and more lines */
#ifndef BC30
char itemWidths[8] = { 3, 5, 9, 22, 22, 22, 22, 22 };	/* columns that a value takes */
#endif
char followText[] = "Follow";

#ifndef BC30
#define VALUE(r)	(unsigned *)&regsOfDebuggee.r
registerEntry registers86[13] = {
	{ axText, VALUE(eax) }, { bxText, VALUE(ebx) }, { cxText, VALUE(ecx) }, { dxText, VALUE(edx) }, { siText, VALUE(esi) },
	{ diText, VALUE(edi) }, { bpText, VALUE(ebp) }, { spText, VALUE(esp) }, { dsText, VALUE(ds) }, { esText, VALUE(es) },
	{ ssText, VALUE(ss) }, { csText, VALUE(cs) }, { ipText, VALUE(ip) }
};
registerEntry registers386[15] = {
	{ eaxText, VALUE(eax) }, { ebxText, VALUE(ebx) }, { ecxText, VALUE(ecx) }, { edxText, VALUE(edx) }, { esiText, VALUE(esi) },
	{ ediText, VALUE(edi) }, { ebpText, VALUE(ebp) }, { espText, VALUE(esp) }, { dsText, VALUE(ds) }, { esText, VALUE(es) },
	{ fsText, VALUE(fs) }, { gsText, VALUE(gs) }, { ssText, VALUE(ss) }, { csText, VALUE(cs) }, { ipText, VALUE(ip) }
};

#endif

/* by DA_ */
#ifdef BC30
#define itemTypes	typesToAssign	/* a table of this file; CPUPANES.C has another one, that is the same */
static
#endif
char itemTypes[8] = { TYPE_UCHAR, TYPE_UINT, TYPE_ULONG, TYPE_COMP, TYPE_FLOAT, TYPE_REAL48, TYPE_DOUBLE, TYPE_EXTENDED };
#ifndef BC30
char itemKinds[8] = { TID_UCHAR, TID_UINT, TID_ULONG, TID_SQUAD, TID_FLOAT, TID_REAL48, TID_DOUBLE, TID_EXTENDED };
#endif
char longByDefault = -1;		/* the last choice of "Registers 32-bit"; -1: none yet */
#ifndef BC30
char lineBytes[8] = { 8, 8, 8, 8, 8, 6, 8, 10 };	/* bytes in a line, or in half of a wide one */
#endif

extern menuItem MENU_FAR registersItems[], MENU_FAR portItems[], MENU_FAR blockItems[], MENU_FAR codeItems[], MENU_FAR formatItems[], MENU_FAR followItems[], MENU_FAR dumpItems[];
extern menuItem MENU_FAR stackItems[], MENU_FAR flagItems[];
#define CTRL(c)		((c) - '@')	/* menu.typed: a letter that is typed opens the item with this key */

menu MENU_FAR registersMenu = { registersItems, 0, 0, 0, 1, CTRL('C') };
menuItem MENU_FAR registersItems[] = {
	{ "Increment", 'I', DO(incrementRegister), BY_VERSION(252, 254), 0, 0, MI_CLOSES, HT_REGISTER_INCREMENT },
	{ "Decrement", 'D', DO(reduceRegisterByOne), BY_VERSION(253, 255), 0, 0, MI_CLOSES, HT_REGISTER_DECREMENT },
	{ zeroText, 'Z', DO(clearARegister), BY_VERSION(254, 256), 0, 0, MI_CLOSES, HT_REGISTER_ZERO },
	{ changeText, 'C', DO_ASKS(changeInRegister), BY_VERSION(255, 257), 0, 0, MI_CLOSES, HT_REGISTER_CHANGE },
	{ "Registers 32-bit  Off", 'R', (menuCommand)alter32Bits, registersSetting, 0, BY_VERSION(383, 394), 0, 0, MI_SETTING, HT_REGISTER_32_BIT },
	{ 0 }
};
menu MENU_FAR portMenu = { portItems };
menuItem MENU_FAR portItems[] = {
	{ "In byte", 'I', DO_ASKS(readBytePort), BY_VERSION(193, 195), 0, 0, MI_CLOSES, HT_IO_IN_BYTE },
	{ "Out byte", 'O', DO_ASKS(sendPortByte), BY_VERSION(194, 196), 0, 0, MI_CLOSES, HT_IO_OUT_BYTE },
	{ "Read word", 'R', DO_ASKS(inWord), BY_VERSION(195, 197), 0, 0, MI_CLOSES, HT_IO_READ_WORD },
	{ "Write word", 'W', DO_ASKS(sendPortWord), BY_VERSION(196, 198), 0, 0, MI_CLOSES, HT_IO_WRITE_WORD },
	{ 0 }
};
menu MENU_FAR blockMenu = { blockItems };
menuItem MENU_FAR blockItems[] = {
	{ "Clear", 'C', DO_ASKS(clearBlock), BY_VERSION(204, 206), 0, 0, MI_CLOSES, HT_BLOCK_CLEAR },
	{ "Move", 'M', DO_ASKS(moveMemoryBlock), BY_VERSION(205, 207), 0, 0, MI_CLOSES, HT_BLOCK_MOVE },
	{ "Set", 'S', DO_ASKS(fillMemoryBlock), BY_VERSION(206, 208), 0, 0, MI_CLOSES, HT_BLOCK_SET },
	{ "Read", 'R', DO_ASKS(loadBlock), BY_VERSION(207, 209), 0, 0, MI_CLOSES, HT_BLOCK_READ },
	{ "Write", 'W', DO_ASKS(storeToFile), BY_VERSION(208, 210), 0, 0, MI_CLOSES, HT_BLOCK_WRITE },
	{ 0 }
};
menu MENU_FAR codeMenu = { codeItems, 0, 0, 0, 1, CTRL('A') };
menuItem MENU_FAR codeItems[] = {
	{ gotoText, 'G', DO_ASKS(requestCode), BY_VERSION(184, 186), 0, 0, MI_CLOSES, HT_CODE_GOTO },
	{ originText, 'O', DO(cpuToOrigin), BY_VERSION(185, 187), 0, 0, MI_CLOSES, HT_CODE_ORIGIN },
	{ followText, 'F', DO(followToTargetOfJump), BY_VERSION(186, 188), 0, 0, MI_CLOSES, HT_CODE_FOLLOW },
	{ "Caller", 'C', DO(callerInCode), BY_VERSION(187, 189), 0, 0, MI_CLOSES, HT_CODE_CALLER },
	{ previousText, 'P', DO(moveToPreviousCode), BY_VERSION(188, 190), 0, 0, MI_CLOSES, HT_CODE_PREVIOUS },
	{ searchText, 'S', DO_ASKS(searchCode), BY_VERSION(189, 191), 0, 0, MI_CLOSES, HT_CODE_SEARCH },
	{ "View source", 'V', DO(showSourceOfCode), BY_VERSION(197, 199), 0, 0, MI_CLOSES, HT_CODE_VIEW_SOURCE },
	{ "Mixed       On", 'M', (menuCommand)alterMix, mixingSetting, 0, BY_VERSION(190, 192), 0, 1, MI_SETTING, HT_CODE_MIXED },
	{ "New cs:ip", 'N', DO(continueHere), BY_VERSION(366, 377), 0, 0, MI_CLOSES, HT_CODE_NEW_CS_IP },
	{ "Assemble", 'A', DO_ASKS(assembleOneLine), BY_VERSION(191, 193), 0, 0, MI_CLOSES, HT_CODE_ASSEMBLE },
	{ "I/O", 'I', OPEN_ARROW(portMenu), BY_VERSION(192, 194), 1, 0, BY_VERSION(MI_RUNS, MI_CLOSES), HT_CODE_IO },
	{ 0 }
};
menu MENU_FAR formatMenu = { formatItems };
menuItem MENU_FAR formatItems[] = {
	{ "Byte", 'B', DO(useByteFormat), BY_VERSION(209, 211), 0, 0, MI_CLOSES, HT_AS_BYTES },
	{ "Word", 'W', DO(showWords), BY_VERSION(210, 212), 0, 0, MI_CLOSES, HT_AS_WORDS },
	{ "Long", 'L', DO(putLongs), BY_VERSION(211, 213), 0, 0, MI_CLOSES, HT_AS_LONGS },
	{ "Comp", 'C', DO(putComp), BY_VERSION(212, 214), 0, 0, MI_CLOSES, HT_AS_COMP },
	{ "Float", 'F', DO(showAsFloat), BY_VERSION(213, 215), 0, 0, MI_CLOSES, HT_AS_FLOAT },
	{ "Real", 'R', DO(putReals), BY_VERSION(214, 216), 0, 0, MI_CLOSES, HT_AS_REAL },
	{ "Double", 'D', DO(putAsDoubles), BY_VERSION(215, 217), 0, 0, MI_CLOSES, HT_AS_DOUBLE },
	{ "Extended", 'E', DO(showDataAsExtended), BY_VERSION(216, 218), 0, 0, MI_CLOSES, HT_AS_EXTENDED },
	{ 0 }
};
menu MENU_FAR followMenu = { followItems };
menuItem MENU_FAR followItems[] = {
	{ "Near code", 'N', DO(jumpToNearTarget), BY_VERSION(575, 589), 0, 0, MI_CLOSES, HT_CODE_FROM_NEAR },
	{ "Far code", 'F', DO(jumpToFarTarget), BY_VERSION(576, 590), 0, 1, MI_CLOSES, HT_CODE_FROM_FAR },
	{ "Offset to data", 'O', DO(goToOffset), BY_VERSION(577, 591), 0, 0, MI_CLOSES, HT_DATA_FROM_OFFSET },
	{ "Segment:offset to data", 'S', DO(showFarPointerToData), BY_VERSION(578, 592), 0, 0, MI_CLOSES, HT_DATA_FROM_FAR },
	{ "Base segment:0 to data", 'B', DO(takeSegmentBase), BY_VERSION(579, 593), 0, 0, MI_CLOSES, HT_DATA_FROM_SEGMENT },
	{ 0 }
};
menu MENU_FAR dumpMenu = { dumpItems, 0, 0, 0, 1, CTRL('C') };
menuItem MENU_FAR dumpItems[] = {
	{ gotoText, 'G', DO_ASKS(chooseDataFrom), BY_VERSION(198, 200), 0, 0, MI_CLOSES, HT_DATA_GOTO },
	{ searchText, 'S', DO_ASKS(locateBytesInDump), BY_VERSION(199, 201), 0, 0, MI_CLOSES, HT_DATA_SEARCH },
	{ nextText, 'N', DO(nextInData), BY_VERSION(200, 202), 0, 0, MI_CLOSES, HT_DATA_NEXT },
	{ changeText, 'C', DO_ASKS(changeDump), BY_VERSION(217, 219), 0, 0, MI_CLOSES, HT_DATA_CHANGE },
	{ followText, 'F', OPEN_ARROW(followMenu), BY_VERSION(218, 220), 1, 0, MI_CLOSES, HT_DATA_FOLLOW },
	{ previousText, 'P', DO(oldDataShown), BY_VERSION(201, 203), 0, 1, MI_CLOSES, HT_DATA_PREVIOUS },
	{ "Display as", 'D', OPEN_ARROW(formatMenu), BY_VERSION(202, 204), 1, 0, MI_CLOSES, HT_DATA_DISPLAY_AS },
	{ "Block", 'B', OPEN_ARROW(blockMenu), BY_VERSION(203, 205), 1, 0, MI_CLOSES, HT_DATA_BLOCK },
	{ 0 }
};
menu MENU_FAR stackMenu = { stackItems, 0, 0, 0, 1, CTRL('C') };
menuItem MENU_FAR stackItems[] = {
	{ gotoText, 'G', DO_ASKS(askForStackAddress), BY_VERSION(219, 221), 0, 0, MI_CLOSES, HT_STACK_GOTO },
	{ originText, 'O', DO(stackOrigin), BY_VERSION(220, 222), 0, 0, MI_CLOSES, HT_STACK_ORIGIN },
	{ followText, 'F', DO(findStackPointedAt), BY_VERSION(221, 223), 0, 0, MI_CLOSES, HT_STACK_FOLLOW },
	{ previousText, 'P', DO(moveToPreviousStack), BY_VERSION(222, 224), 0, 0, MI_CLOSES, HT_STACK_PREVIOUS },
	{ changeText, 'C', DO_ASKS(modifyStackItem), BY_VERSION(223, 225), 0, 0, MI_CLOSES, HT_STACK_CHANGE },
	{ 0 }
};
menu MENU_FAR flagsMenu = { flagItems, 0, 0, 0, 1, 0 };
menuItem MENU_FAR flagItems[] = {
	{ toggleText, 'T', DO(alterSelectedFlag), BY_VERSION(370, 381), 0, 0, MI_CLOSES, HT_FLAG_TOGGLE },
	{ 0 }
};
#if defined(BC30) && !defined(TD286)
extern menuItem MENU_FAR selectorItems[];
menu MENU_FAR selectorMenu = { selectorItems, 0, 0, 0, 1, 0 };
menuItem MENU_FAR selectorItems[] = {
	{ "Selector", 'S', DO_ASKS(chooseSelector), 578, 0, 0, MI_CLOSES, HT_SELECTOR_VALUE },
	{ "Examine", 'E', DO(examineSelector), 580, 0, 0, MI_CLOSES, HT_SELECTOR_EXAMINE },
	{ 0 }
};
#endif
#define CPU_HELP	BY_VERSION(127, 130)
#define CODE_HELP	BY_VERSION(128, 131)
#define DATA_HELP	BY_VERSION(129, 132)
#define STACK_HELP	BY_VERSION(130, 133)
#define FLAGS_HELP	BY_VERSION(131, 134)
#ifdef BC30
paneType registersKind = { showRegisters, pressedInRegisters, clipOfCpuRegisters, scrollRegisterList, &registersMenu, 0, CPU_HELP };
paneType codeKind = { showProgramCode, codePaneTakesKey, clipOfCode, selectInCode, &codeMenu, 0, CODE_HELP };
paneType dumpKind = { showDumpInPane, keyDump, clipOfData, placeDataCursor, &dumpMenu, 0, DATA_HELP };
paneType stackKind = { showStackRows, stackGetsKey, clipOfStack, selectInStack, &stackMenu, 0, STACK_HELP };
paneType flagsKind = { showFlagsOfCpu, flagsTakesKey, clipOfFlags, flagsPaneSelected, &flagsMenu, 0, FLAGS_HELP };
#ifndef TD286
paneType selectorsKind = { showSelectors, selectorsTakeKey, clipOfSelectors, trackSelectors, &selectorMenu, 0, 577 };
#endif
#else
paneType registersKind = { showRegisters, pressedInRegisters, 0, scrollRegisterList, &registersMenu, CPU_HELP };
paneType codeKind = { showProgramCode, codePaneTakesKey, 0, selectInCode, &codeMenu, CODE_HELP };
paneType dumpKind = { showDumpInPane, keyDump, 0, placeDataCursor, &dumpMenu, DATA_HELP };
paneType stackKind = { showStackRows, stackGetsKey, 0, selectInStack, &stackMenu, STACK_HELP };
paneType flagsKind = { showFlagsOfCpu, flagsTakesKey, 0, flagsPaneSelected, &flagsMenu, FLAGS_HELP };
#endif

/* what was typed before in the boxes that ask for bytes or an instruction to look for in the code, an instruction to assemble, a
   register's value, bytes to look for in the data, an address in the code, the data and the stack, and new bytes for the data.
   The order of the names is fixed twice, by TD.EXE's compiler and by Turbo C 2.01; and TD.EXE of 3.0 has another one */
#if defined(BC30) && !defined(TD286)
static list *searchesForData;
static list *dataToStore;
static list *codePlaces;
static list *dataPlaces;
static list *stackTargets;
static list *registerHistory;
static list *newInstructions;
static list *searchCodeList;
#else
static list *searchCodeList;
static list *newInstructions;
static list *registerHistory;
static list *searchesForData;
static list *codePlaces;
static list *dataPlaces;
static list *stackTargets;
static list *dataToStore;
#endif
#ifndef BC30
static char skipLabel;				/* codeLine() has made a line with a name, so the next one is the instruction */
static char lineOfPane[LINE_ROOM + 1];			/* a line, until it is copied to its place in the list */
#endif

#if !defined(TDW) && !defined(BC30)
#pragma codeseg CPUPANES_TEXT
#endif

#ifndef BC30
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

int far pressedInRegisters(window *w, int key)
{
	return listKey(w, CPU(w)->registers, key);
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

int far scrollRegisterList(window *w, int what)
{
	if (what == PM_SHOW || what == PM_HIDE)
		what |= BA_DRAW_VERTICAL;	/* the list pane sees only the vertical bar */
	else if (what & PM_SIDEWAYS)
		return 0;
	return markCurrentItem(w, CPU(w)->registers, what, 0);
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

/* make the lines of the code pane again */
FOR_FILE void far dropCodeLines(cpuData *d)
{
	d->code.changed = 1;
	d->programLine = 0;
}

static void near pascal movePane(window *w, char from, char to)
{
	void *p;

	p = listItem(w->panes, from);
	removeRange(w->panes, from, 1, 0);
	insertItem(w->panes, p, to);
}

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
	addPane(w, 0, 0, &codeKind);
	movePane(w, 5, 2);
}

/* the functions of the panes: memoryPane.scroll, .text and .colour */
void far stepStackPaneBy(window *w, int *lines)
{
	CPU(w)->stack.at.offset -= *lines * 2;
}

void far putAddressInHex(char *to, address *at)
{
	hexWord(to, at->segment);
	to[4] = ':';
	hexWord(to + 5, at->offset);
}

/* AT with the name of the first segment register of ORDER that has its segment, or as a number. *TO goes on behind it */
static void far putPlace(register char **to, address *at, char *order)	/* match: register */
{
	char *s;
	segmentPrefix *p;
	int i;

	s = *to;
	for (i = 0; i < 4; i++) {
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

char stackOrder[4] = { SP_SS, SP_DS, SP_ES, SP_CS };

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
#ifndef TD286			/* Turbo Debugger 286 has neither the code nor the text for memory that is missing, here and below */
	if (memoryMissing)
		strcpy(to, "????");
#endif
}

/* how far line N of the code pane is from the first one */
FOR_FILE int far countBytesBefore(window *w, int n)
{
	int sum, i;
	unsigned char *p = CPU(w)->lengths;

	for (sum = i = 0; i < n; i++)
		sum += *p++;
	return sum;
}

char codeOrder[4] = { SP_CS, SP_DS, SP_ES, SP_SS };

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
void far pascal writeCodePlace(register address *at, register char *to, int size, int both)	/* match: register */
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
	if ((found = PLACE_OF(&named, &from)) <= 0 || both) {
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
							if (count < MOST_LINES)
								break;
							p = &lengths[MOST_LINES];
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

int far findColourOfLine(window *w, int line)
{
	address at;

	at = CPU(w)->code.at;
	at.offset += countBytesBefore(w, line);
	at.segment = CPU(w)->codeSegment;
	return (unsigned char)(breakpointAt(&at) ? w->colours->selectedText | w->colours->breakpointBackground
		: w->colours->text | w->colours->background);
}

void far scrollThroughDump(window *w, int *lines)
{
	cpuData *d = CPU(w);

	d->data.at.offset += dataHalves(w, d->display) * (*lines * lineBytes[d->display]);
}

char lineItems[8] = { 8, 4, 2, 1, 2, 1, 1, 1 };	/* values in lineBytes[] */
char dataOrder[4] = { SP_DS, SP_ES, SP_SS, SP_CS };

void far prepareDumpLineText(char *to, int line, window *w)
{
#ifdef TD286
	int got;		/* match: Turbo Debugger 286 has its room below the others, and no code that uses it */
#endif
	address at;
	char buffer[20];
	char columns;
	int bytes, items, size;
	int i;
#ifndef TD286
	int got;
#endif
	cpuData *d = CPU(w);
	char *p;

	columns = dataHalves(w, d->display);
	bytes = lineBytes[d->display] * columns;
	items = lineItems[d->display] * columns;
	size = bytes / items;
	at = d->data.at;
	at.offset += line * bytes;
	putPlace(&to, &at, dataOrder);
	*to++ = ' ';
	readBlock(buffer, &at, bytes);
#ifdef TD286
	(void)got;		/* match: the room is there only when something names the variable. What did is not known */
#else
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
				numberToDoubleValue(&number.value, itemKinds[d->display]);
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

/* the lists of registers and flags: their context is the cpuData. N counts from 1 */
int far countRegisters(cpuData *d)
{
	return d->longRegisters ? 15 : 13;
}

char * far formatRegister(int n, cpuData *d)
{
	static char text[20];
	registerEntry *r;

	n--;
	r = &registers386[n];
	if (d->longRegisters && n < LONG_ONES) {
		strcpy(text, r->name);
		text[3] = ' ';
		hexWord(text + 4, r->value[1]);
		hexWord(text + 8, *r->value);
	} else {
		if (d->longRegisters == 0)
			r = &registers86[n];
		sprintf(text, "  %s ", r->name);
		hexWord(text + 5, *r->value);
	}
	return text;
}

int far countFlagsShown(void)
{
	return 8;
}

char flagLetters[8] = { 'c', 'z', 's', 'o', 'p', 'a', 'i', 'd' };
#define FLAG_AUXILIARY	0x10		/* DISASM.H has the others */
#define FLAG_INTERRUPTS	0x200
#define FLAG_DIRECTION	0x400
int flagMasks[8] = { FLAG_CARRY, FLAG_ZERO, FLAG_SIGN, FLAG_OVERFLOW, FLAG_PARITY, FLAG_AUXILIARY, FLAG_INTERRUPTS, FLAG_DIRECTION };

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
#endif

#if !defined(TDW) && !defined(BC30)
#pragma codeseg
#endif

int far alterSelectedFlag(window *w)
{
	cpuData *d = CPU(w);
	int n;

	n = d->flags->line - 1;
	FLAGS16 ^= flagMasks[n];
	cpuRegistersAreChanged();
	changedKind(W_REGISTERS);
#ifdef BC30
	changedKind(W_CLIPBOARD);
#endif
	return 1;
}

#if !defined(TDW) && !defined(BC30)
#pragma codeseg CPUPANES_TEXT
#endif

#ifndef BC30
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
#endif

#if !defined(TDW) && !defined(BC30)
#pragma codeseg
#endif

#ifdef BC30
/* the line with the cursor keeps its address when the lines get another length */
static void far showDataAs(int display)
{
	int before, now;
	cpuData *d = CPU(frontWindow);

#ifndef TD286
	before = lineBytes[d->display] * dataHalves(frontWindow, d->display);
	d->display = display;
	if ((now = lineBytes[display] * dataHalves(frontWindow, display)) != before)
#else
	before = dataHalves(frontWindow, d->display) * lineBytes[d->display];
	d->display = display;
	now = dataHalves(frontWindow, display) * lineBytes[display];
	if (now != before)
#endif
		d->data.at.offset += d->data.row * (before - now);
	showDataPaneAgain(frontWindow);
}
#else
static void far showDataAs(int display)
{
	CPU(frontWindow)->display = display;
	showDataPaneAgain(frontWindow);
}
#endif

void far useByteFormat(void)
{
	showDataAs(DA_BYTES);
}

void far showWords(void)
{
	showDataAs(DA_WORDS);
}

void far putLongs(void)
{
	showDataAs(DA_LONGS);
}

void far putComp(void)
{
	showDataAs(DA_COMP);
}

void far showAsFloat(void)
{
	showDataAs(DA_FLOAT);
}

void far putReals(void)
{
	showDataAs(DA_REAL);
}

void far putAsDoubles(void)
{
	showDataAs(DA_DOUBLE);
}

void far showDataAsExtended(void)
{
	showDataAs(DA_EXTENDED);
}

#if !defined(TDW) && !defined(BC30)
#pragma codeseg CPUPANES_TEXT
#endif

#ifndef BC30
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
	if (&d->code == p)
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
		int first;
		int n;
		int i;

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
		return strlen(lineOfPane);
	}
	return larger(0, LINE_ROOM - insideWidth(w)) + TEXT_COLUMN;
}

/* the cursor goes to ROW and COLUMN, and LINES further, and the pane is scrolled when it has to be */
static void near pascal moveMemoryCursor(window *w, memoryPane *p, int row, int column, int lines, int widest)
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
		if ((&d->code == p && p->column != column) || larger(0, column - right) != larger(0, p->column - right))
			all = 1;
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

/* the scroll bars. The vertical one stands for the whole segment */
FOR_FILE int far trackMemoryBars(window *w, memoryPane *p, int what)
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
	height = heightOf(&vertical) - 2;
	lineAt = height > 1
		? (p->at.offset * (long)height + height / 2 - 1) / 0x10000L + 1
		: 0;
	if (&CPU(w)->stack == p)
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

/* the show function of the panes with memory. The code pane has no cursor, but a coloured line, and what the operand of its
   instruction has in memory stands in the frame above */
FOR_FILE void far redrawLinesOfMemory(window *w, memoryPane *p, int what)
{
	place at;
	int height;

	height = insideHeight(w);
	at.column = 0;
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
		char isCode, isStack;
		address from;
		char colour;

		d = CPU(w);
		isCurrent = w == frontWindow;
		width = insideWidth(w);
		widest = lastColumn(w, p, height);
		isCode = &d->code == p;
		isStack = &d->stack == p;
		colour = w->colours->text | w->colours->background;
		if (p->row >= height)
			p->row = height - 1;
		if (p->column > widest)
			p->column = widest;
		if (what == PS_ENTER && isCurrent) {
			if (!isCode && !isStack)
				showCursor();
			else {
				hideCursor();
				colour = w->colours->selectedText | w->colours->background2;
			}
		} else if (isCode)
			colour = findColourOfLine(w, p->row);
		colourLine(w, p->row, colour);
		showLine(w, p->row);
		from = p->at;
		from.offset += countBytesBefore(w, p->row);
		if (isCode && what == PS_ENTER)
			disassemble(&from, text, LINE_ROOM - 1);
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

static void near pascal remakePane(window *w, memoryPane *p)
{
	p->changed = 1;
	redrawLinesOfMemory(w, p, PS_DRAW);
}

/* the key function of the panes with memory */
FOR_FILE int far obeyMemoryPaneKey(window *w, memoryPane *p, unsigned key)
{
	cpuData *d;
	int last, width;
	char column, row;
	long lines;
	int widest;

	d = CPU(w);
	last = insideHeight(w) - 1;
	width = insideWidth(w);
	column = p->column;
	row = p->row;
	lines = 0;
	widest = lastColumn(w, p, last + 1);
	if (key & K_MOUSE) {
		if (&d->data != p || (column = (key & 0x7FFF) >> 8) >= TEXT_COLUMN)
			row = key;
		else
			column = p->column;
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
		case K_CLICK:
			if (&d->code == p) {
				place at;
				int where;

				at = lastMouseEvent()->at;
				if ((where = paneAt(w, &at, 0)) >= 0 && where >> 8 < 2) {
					clickBreakpoint(w, &p->row);
					return 1;
				}
			}
		default:
			return 0;
		}
	moveMemoryCursor(w, p, row, column, lines, widest);
	return 1;
}

#if !defined(TDW) && !defined(BC30)
#pragma codeseg
#endif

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
#endif

static void far redrawStack(window *w)
{
	CPU(w)->stack.summed = 0;
	showStackRows(w, PS_DRAW);
	changePane(w, STACK_PANE);
}

/* a line with an address: a clip can be pasted, and is entered at once */
#ifdef BC30
#define ASK_PLACE(title, history) editWithHistory(title, history, 0, PASTE_LOCATION | PASTE_ENTERS)
#else
#define ASK_PLACE(title, history) askText(title, history)
#endif

static void near sayNotLoaded(void)
{
	showMessage(&errors[NOT_LOADED]);
}

void far stackOrigin(window *w)
{
	cpuData *d = CPU(w);

	d->previousStack = d->stack.at.offset;
	showStackAtPointer(w, programSp);
	redrawStack(w);
}

void far askForStackAddress(window *w)
{
	char *text;
	address to;
	cpuData *d;

	text = ASK_PLACE(&headings[ASK_STACK], &stackTargets);
	if (text && evaluateAddress(text, &to, programStack)) {
		d = CPU(w);
		if (adjustSegment(&to.segment)) {
			d->previousStack = d->stack.at.offset;
			d->stack.row = 0;
			d->stack.column = TEXT_COLUMN;
			d->stack.at = to;
			redrawStack(w);
		} else
			sayNotLoaded();
	}
}

#ifndef BC30
static void near pascal selectedWord(address *to, cpuData *d)
#else
void far pascal selectedWord(address *to, cpuData *d)
#endif
{
	*to = d->stack.at;
	to->offset -= d->stack.row * 2;
}

void far findStackPointedAt(window *w)
{
	address at;
	cpuData *d = CPU(w);

	selectedWord(&at, d);
	d->previousStack = at.offset;
	d->stack.at.offset = readWord(&at);
	d->stack.row = 0;
	redrawStack(w);
}

void far moveToPreviousStack(window *w)
{
	unsigned old;
	cpuData *d = CPU(w);

	old = d->stack.at.offset;
	d->stack.at.offset = d->previousStack;
	d->previousStack = old;
	d->stack.row = 0;
	redrawStack(w);
}

void far modifyStackItem(window *w)
{
	address at;
	cpuData *d = CPU(w);

	selectedWord(&at, d);
	if (assignValueAt(&at, TYPE_UINT, 0, 0, 0)) {
		d->data.segment = -1;
		programChanged();
	}
}

/* what the cursor of the data pane is on; the answer is that of byteAtColumn() for CHARACTER */
#ifndef BC30
static int near pascal selectedData(address *to, window *w)
{
	char display;
	char character, digit;
	int columns;
	cpuData *d = CPU(w);

	display = d->display;
	columns = dataHalves(w, d->display);
	*to = d->data.at;
	to->offset += lineBytes[display] * d->data.row * columns
		+ byteAtColumn(d->data.column, display, &character, &digit, columns);
	return character;
}
#endif

/* bug (read, not run): moves four bytes too many. It does no harm: they come from the fields behind previousData, and go to
   the last entry, which is filled at once */
static void near pascal showData(window *w, address *at)
{
	cpuData *d = CPU(w);

	if (d->previousCount != KEPT_PLACES)
		d->previousCount++;
	else
		movmem(&d->previousData[1], &d->previousData[0], sizeof(d->previousData));
	selectedData(&d->previousData[d->previousCount - 1], w);
	d->data.at = *at;
	d->data.row = 0;
	d->data.column = TEXT_COLUMN;
	showDataPaneAgain(w);
}

void far chooseDataFrom(window *w)
{
	char *text;
#if defined(BC30) && !defined(TD286)
	cpuData *d;
	address to;
#else
	address to;
	cpuData *d;
#endif

	text = ASK_PLACE(&headings[ASK_DATA], &dataPlaces);
	if (text) {
		d = CPU(w);
		if (evaluateAddress(text, &to, d->data.at.segment)) {
			if (adjustSegment(&to.segment))
				showData(w, &to);
			else
				sayNotLoaded();
		}
	}
}

/* look for P->wanted from FROM on, or with NEXT behind it, up to the end of the segment. P goes there.
   bug (seen by running): after a part of it was found, it goes on behind the byte that did not fit: "aab" is not found in "aaab" */
static int near pascal findBytes(memoryPane *p, address *from, int next)
{
	char *s;
	int n;
	int found;

	s = p->wanted;
	n = 0;
	found = 0;
	if (!s)
		showMessage(&errors[NO_SEARCH]);
	else {
		if (next)
			from->offset++;
#if defined(BC30) && !defined(TD286)
		for (;;) {
#else
		do {
#endif
			if (readByte(from) == s[n])
				n++;
			else {
				n = 0;
				s = p->wanted;
			}
			from->offset++;
			if (p->wantedSize == n) {
				from->offset -= n;
				p->at = *from;
				found = 1;
				break;
			}
#if defined(BC30) && !defined(TD286)
			if (from->offset == 0)
				break;
		}
#else
		} while (from->offset);
#endif
		if (!found)
			showMessage(&errors[NOT_FOUND]);
	}
	return found;
}

int far locateBytesInDump(window *w)
{
	int n;
	cpuData *d = CPU(w);

	if ((n = askBytes(&d->data.wanted, &headings[ASK_SEARCH_BYTES], &searchesForData)) > 0) {
		address at;

		selectedData(&at, w);
		d->data.wantedSize = n;
		if (findBytes(&d->data, &at, 0)) {
			showData(w, &at);
			if (menusOpen)
				changeOfKind(w, W_EVERY);
			return 1;
		}
	}
	return 0;
}

void far nextInData(window *w)
{
#if defined(BC30) && !defined(TD286)
	cpuData *d = CPU(w);
	address at;
#else
	address at;
	cpuData *d = CPU(w);
#endif

	selectedData(&at, w);
	if (findBytes(&d->data, &at, 1))
		showData(w, &at);
}

void far changeDump(window *w)
{
	char display, character;
	char *bytes;
	int n;
	address at;
	cpuData *d = CPU(w);

	display = d->display;
	bytes = 0;
	character = selectedData(&at, w);
	if (character != -1) {
		if (display == DA_BYTES || character) {
			if ((n = askBytes(&bytes, &headings[ASK_NEW_BYTES], &dataToStore)) > 0) {
				writeBlock(bytes, &at, n);
				dispose(bytes);
				d->data.segment = -1;
				programChanged();
			}
		} else if (assignValueAt(&at, itemTypes[display], 0, 0, 0))
			programChanged();
	} else
		shortBeep();
}

#if !defined(TDW) && !defined(BC30)
#pragma codeseg CPUPANES_TEXT
#endif

#ifndef BC30
void far pascal drawCodePaneAgain(window *w)
{
	if (!(w->flags & WF_CHANGED)) {
		showProgramCode(w, PS_DRAW);
		showProgramCode(w, PS_ENTER);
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
#endif

#if !defined(TDW) && !defined(BC30)
#pragma codeseg
#endif

#define BY_OFFSET	0
#define BY_POINTER	1
#define BY_SEGMENT	2

static int near pascal followDataPointer(window *w, int how)
{
	address at, to;
	char character;
	cpuData *d = CPU(w);

	character = selectedData(&at, w);
	if (character != -1) {
		switch (how) {
		case BY_SEGMENT:
			to.offset = 0;
			to.segment = readWord(&at);
			break;
		case BY_POINTER:
			readBlock(&to, &at, sizeof(to));
			break;
		case BY_OFFSET:
			to.segment = d->data.at.segment;
			to.offset = readWord(&at);
		}
		showData(w, &to);
	} else
		shortBeep();
	return 0;
}

int far takeSegmentBase(window *w)
{
	return followDataPointer(w, BY_SEGMENT);
}

int far showFarPointerToData(window *w)
{
	return followDataPointer(w, BY_POINTER);
}

int far goToOffset(window *w)
{
	return followDataPointer(w, BY_OFFSET);
}

/* in the CPU window, which a Dump window opens for it */
static int near pascal followCodePointer(window *w, int isFar)
{
	cpuData *d;
	address at, to;
	char character;

	d = CPU(w);
	character = selectedData(&at, w);
	if (character != -1) {
		if (isFar)
			readBlock(&to, &at, sizeof(to));
		else {
			to.segment = d->code.at.segment;
			to.offset = readWord(&at);
		}
		if (w->kind == W_CPU) {
			changePane(w, CODE_PANE);
			goToCode(w, &to, 0);
		} else {
			window *cpu;

			revealCpuWindow();
			if ((cpu = findKind(W_CPU)) != 0) {
				if (!isFar)
					to.segment = CPU(cpu)->code.at.segment;
				showCodeAt(cpu, &to);
				showProgramCode(cpu, PS_ENTER);
			}
		}
	} else
		shortBeep();
	return 0;
}

int far jumpToNearTarget(window *w)
{
	return followCodePointer(w, 0);
}

int far jumpToFarTarget(window *w)
{
	return followCodePointer(w, 1);
}

void far oldDataShown(window *w)
{
	cpuData *d = CPU(w);

	if (d->previousCount) {
		d->data.at = d->previousData[--d->previousCount];
		d->data.column = TEXT_COLUMN;
		d->data.row = 0;
		showDataPaneAgain(w);
	} else
		shortBeep();
}

/* of the selected line of the code pane; 0 when that is not the current pane */
int far pascal instructionAddress(window *w, address *to)
{
	cpuData *d = CPU(w);

	if (w->pane != CODE_PANE)
		return 0;
	*to = d->code.at;
	to->offset += countBytesBefore(w, d->code.row);
	return 1;
}

int far searchCode(window *w)
{
	address at;
	char *text;
	char *bytes;
	int error;
	int found;
	cpuData *d = CPU(w);
	int n;

	found = 0;
	instructionAddress(w, &at);
	if ((text = askText(&headings[ASK_SEARCH_CODE], &searchCodeList)) != 0) {
		if ((n = assemble(&at, text, &error)) == 0) {
			n = textToBytes(text);
			bytes = text;
		} else
			bytes = assembledBytes;
		if (n) {
			dispose(d->code.wanted);
			if ((d->code.wanted = newZeroed(n)) != 0)
				movmem(bytes, d->code.wanted, n);
			else {
				outOfMemory();
				n = 0;
			}
			if (n) {
				d->code.wantedSize = n;
				if (findBytes(&d->code, &at, 0)) {
					d->code.row = 0;
					goToCode(w, &at, 1);
					if (menusOpen)
						changeOfKind(w, W_EVERY);
					found = 1;
				}
			}
		}
		dispose(text);
	}
	return found;
}

void far assembleOneLine(window *w)
{
	char *text;

#if defined(BC30) && !defined(TD286)
	text = askText(&headings[ASK_INSTRUCTION], &newInstructions);
	if (text) {
#else
	if ((text = askText(&headings[ASK_INSTRUCTION], &newInstructions)) != 0) {
#endif
		address at;
		int n;
		int error;

		instructionAddress(w, &at);
		if ((n = assemble(&at, text, &error)) != 0) {
			memoryPane *p;
			cpuData *d;

			d = CPU(w);
			p = &d->code;
			writeBlock(assembledBytes, &at, n);
			programIsLoaded();
#if defined(BC30) && !defined(TD286)
			if (d->code.row == insideHeight(w) - 1)
#else
			if (insideHeight(w) - 1 == d->code.row)
#endif
				goToCode(w, &at, 1);
			at.offset += n;
			{
				unsigned char line = d->code.row;

				if (d->lengths[line] == 0)
					line++;
				d->lengths[line] = n;
			}
			goToCode(w, &at, -1);
			dropCodeLines(d);
			prepareLineTexts(w, p, 0, insideHeight(w));
			programChanged();
		} else
			showMessage(&errors[error]);
		dispose(text);
	}
}

void far cpuToOrigin(window *w)
{
	goToCode(w, &programCounter, 1);
}

/* the arrow goes to the line with the program's place */
FOR_FILE void far showLineOfProgram(window *w)
{
	int i;
	int height;
	cpuData *d = CPU(w);
	char *s;

	i = 0;
	height = insideHeight(w);
#if defined(BC30) && !defined(TD286)
	s = listItem(d->code.lines, d->programLine);
	if (s)
#else
	if ((s = listItem(d->code.lines, d->programLine)) != 0)
#endif
		s[ARROW_PLACE] = ' ';
	d->programLine = 0;
	if (d->code.at.segment == programCs && d->code.at.offset <= programCounter.offset) {
		unsigned offset;

		for (offset = d->code.at.offset; offset < programCounter.offset && i < height; i++)
			offset += d->lengths[i];
		if (i < height && offset == programCounter.offset) {
			while (d->lengths[i] == 0)
				i++;
			d->programLine = i + 1;
#if defined(BC30) && !defined(TD286)
			s = listItem(d->code.lines, d->programLine);
			if (s)
#else
			if ((s = listItem(d->code.lines, d->programLine)) != 0)
#endif
				s[ARROW_PLACE] = lineArrow;
		}
	}
}

void far requestCode(window *w)
{
	address to;
	char *text;

	text = ASK_PLACE(&headings[ASK_CODE], &codePlaces);
	if (text && evaluateAddress(text, &to, CPU(w)->code.at.segment)) {
		if (adjustSegment(&to.segment))
			goToCode(w, &to, 1);
		else
			sayNotLoaded();
	}
}

void far moveToPreviousCode(window *w)
{
	cpuData *d;

	if ((d = CPU(w))->previousCode.segment || d->previousCode.offset)
		goToCode(w, &d->previousCode, 1);
}

/* the program goes on at the selected line */
void far continueHere(window *w)
{
	instructionAddress(w, &programCounter);
	programAt = programCounter;
	if (historyExists)
		clearHistory(1);
	codeToStubSegment(&programAt);
	PLACE_OF(&programAt, &programPlace);
	showBreakpoints();
}

void far followToTargetOfJump(window *w)
{
	address at;

	instructionAddress(w, &at);
	if (targetOf(&at))
		goToCode(w, &at, 1);
}

/* This finds the caller only at the first instruction of a function, where the return address is on the top of the stack.
   Elsewhere it does nothing */
void far callerInCode(window *w)
{
	address at;

	if (findCaller(&at, programSp, &programCounter))
		goToCode(w, &at, 1);
}

int far alterMix(void)
{
	cpuData *d = CPU(frontWindow);

	d->mixed = ++d->mixed % 3;
	if (menuWindow)
		toScreen(menuWindow->covered, &menuWindow->frame);
	dropCodeLines(d);
	uncover(menuWindow);
	drawCodePaneAgain(frontWindow);
	showNewWindow(menuWindow);
	return 0;
}

char * far mixingSetting(void)
{
	return noYesBothTexts[CPU(frontWindow)->mixed];
}

/* shows the source line of the instruction at the cursor in a Module window, or beeps */
int far showSourceOfCode(window *w)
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

static void near registersSet(void)
{
	programAt = programCounter;
	codeToStubSegment(&programAt);
	PLACE_OF(&programAt, &programPlace);
	cpuRegistersAreChanged();
	showBreakpoints();
	programChanged();
}

#ifdef BC30
#define PLACE_OF_REGISTER(table, i)	(unsigned *)((char *)&regsOfDebuggee + table[i].place)
#else
#define PLACE_OF_REGISTER(table, i)	table[i].value
#endif

/* N 0: it becomes 0 */
static void near pascal addToRegister(window *w, int n)
{
	int i;
	cpuData *d = CPU(w);
	long *l;

	l = (long *)PLACE_OF_REGISTER(registers386, i = d->registers->line - 1);
	if (d->longRegisters && i < LONG_ONES) {
		*l += n;
		if (n == 0)
			*l = 0;
	} else {
		unsigned *value;

		value = (unsigned *)l;
		if (d->longRegisters == 0)
			value = PLACE_OF_REGISTER(registers86, i);
		*value += n;
		if (n == 0)
			*value = 0;
	}
	registersSet();
}

void far incrementRegister(window *w)
{
	addToRegister(w, 1);
}

void far reduceRegisterByOne(window *w)
{
	addToRegister(w, -1);
}

void far clearARegister(window *w)
{
	addToRegister(w, 0);
}

int far changeInRegister(window *w)
{
	int i;
	unsigned typed[2];
	cpuData *d = CPU(w);
	unsigned *to;

	to = PLACE_OF_REGISTER(registers386, i = d->registers->line - 1);
	if (d->longRegisters == 0)
		to = PLACE_OF_REGISTER(registers86, i);
	if (readNumber(askText(&headings[ASK_REGISTER], &registerHistory), (unsigned long *)typed)) {
		*to = typed[0];
		if (d->longRegisters && i < LONG_ONES)
			to[1] = typed[1];
		registersSet();
		return 1;
	}
	return 0;
}

#if !defined(TDW) && !defined(BC30)
#pragma codeseg CPUPANES_TEXT
#endif

#ifndef BC30
int far pascal showCodeAt(window *w, address *at)
{
	selectPane(w, CODE_PANE);
	goToCode(w, at, 0);
	showProgramCode(w, PS_LEAVE);
	return 1;
}

void far pascal titleCpu(window *w)
{
	char title[82];

	if (monitorRuns)
		strcpy(title, "VIRTUAL CPU 8086");
	else {
		static char *cpuNames[] = { "8086", "80186", "80286", "80386", text80486 };

		strcpy(title, linkOpen ? "REMOTE CPU " : "CPU ");
		strcat(title, cpuNames[cpuType]);
	}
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
#endif

#if !defined(TDW) && !defined(BC30)
#pragma codeseg
#endif

/* the CPU window, open or new, goes to the program */
void far revealCpuWindow(void)
{
	window *w;
	int old;

	if (!showKind(W_CPU))
		showACpu(0);
	else {
		w = frontWindow;
#ifdef BC30
		if (w->flags & WF_ICON)
			toggleIcon(w);
#endif
		displayProgramInCpu(w);
		if (!(w->flags & WF_CHANGED)) {
			old = w->pane;
			showFlagsOfCpu(w, PS_DRAW);
			selectPane(w, old);
		}
	}
}

#if !defined(TDW) && !defined(BC30)
#pragma codeseg CPUPANES_TEXT
#endif

#ifndef BC30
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
#endif

#if !defined(TDW) && !defined(BC30)
#pragma codeseg
#endif

/* memory for N lines.
   bug (read, not run): only a failure at the last line gives 0. When there is no memory for the list or for an earlier line,
   this gives 1 */
static int near pascal newLines(memoryPane *p, int n, int size)
{
	if ((p->lines = newList(n)) != 0) {
		char *s;

		while (n-- && (s = newZeroed(size)) != 0)
			addItem(p->lines, s);
	}
	return n ? 1 : 0;
}

static int near pascal newCodeLines(window *w)
{
	cpuData *d;
	int height;
	int i;

	d = CPU(w);
	height = heightOf(&largestScreen);
	if (height == 25)
		i = 0;
	else if (height == 43)
		i = 1;
	else
		i = 2;
	if (enoughMemory(screenRows[i] * LINE_ROOM + 2048))
		return newLines(&d->code, screenRows[i], LINE_ROOM);
	return 0;
}

#if defined(BC30) && !defined(TD286)
/* ---- the pane with the selectors of a Windows program: each line has one, and what its descriptor says */
#define A_SELECTOR	8		/* from one selector to the next */
/* the rights as describeSelector() gives them */
#define SR_CODE		0x800
/* and the high byte of them */
#define DR_WRITABLE	2
#define DR_DOWN		4		/* the segment grows downwards */
#define DR_CODE		8
#define DR_PRESENT	0x80

list *selectorHistory = 0;
char *selectorKinds[] = { "Data", "Code" };
char *presenceTexts[] = { "Unloaded", "Loaded" };

static char * far askSelector(void)
{
	return askText(&headings[ASK_SELECTOR], &selectorHistory);
}

/* "Selector": the pane begins with another one. A number alone is taken as the selector, of an address its segment */
void far chooseSelector(window *w)
{
	char *text;
	address to;

	if ((text = askSelector()) != 0) {
		cpuData *d = CPU(w);

		if (evaluateAddress(text, &to, 0)) {
			if (to.segment == 0)
				d->selectors.at.segment = to.offset;
			else
				d->selectors.at = to;
			d->selectors.summed = 0;
			showSelectors(w, PS_DRAW);
			changePane(w, d->selectorsPane);
		}
	}
}

/* memoryPane.scroll and .text of the pane */
void far scrollSelectors(window *w, int *lines)
{
	CPU(w)->selectors.at.segment += *lines * A_SELECTOR;
}

/* "Examine": the segment is shown in the code or the data pane */
void far examineSelector(window *w)
{
	unsigned selector;
	unsigned rights, limit;
	address at;
	cpuData *d = CPU(w);

	selector = d->selectors.at.segment + d->selectors.row * A_SELECTOR;
	at.segment = selector;
	at.offset = 0;
	describeSelector(selector, &rights, &limit);
	if (rights & SR_CODE) {
		changePane(w, CODE_PANE);
		goToCode(w, &at, 0);
	} else {
		changePane(w, DATA_PANE);
		showData(w, &at);
	}
}

void far selectorLine(char *to, int line, window *w)
{
	cpuData *d = CPU(w);
	unsigned selector;
	unsigned rights, limit;

	selector = d->selectors.at.segment + line * A_SELECTOR;
	describeSelector(selector, &rights, &limit);
	limit++;
	rights >>= 8;
	if (rights == 0)
		sprintf(to, "%4.4X Invalid", selector);
	else {
		sprintf(to, "%4.4X %s %-8s %5lu bytes", selector, selectorKinds[rights & DR_CODE ? 1 : 0],
			presenceTexts[rights & DR_PRESENT ? 1 : 0], limit == 0 ? 0x10000L : (unsigned long)limit);
		if (!(rights & DR_CODE))
			sprintf(to + strlen(to), " %s, %s", rights & DR_WRITABLE ? "Read/Write" : "Read only",
				rights & DR_DOWN ? "Down" : "Up");
	}
}
#endif

place leastCpu = { 50, 6 }, cpuSize = { 63, 19 };
windowType cpuWindow = { &leastCpu, SET_CODE, WB_SINGLE, arrangeCpuPanes, disposeCpuPanes, W_CPU, sizeof(cpuData), CPU_HELP };
place leastDump = { 18, 2 }, dumpSize = { 45, 5 };
windowType dumpWindow = { &leastDump, SET_CODE, WB_SINGLE, arrangeDumpPane, disposeCpuPanes, W_DUMP, sizeof(cpuData), DATA_HELP };
place leastRegisters = { 17, 7 }, registersSize = { 17, 14 };
windowType registersWindow = { &leastRegisters, SET_CODE, WB_SINGLE, divideRegistersPanes, disposeCpuPanes, W_REGISTERS,
	sizeof(cpuData), CPU_HELP };

int far pascal makeCpuWindow(address *code, address *data, unsigned sp, int pane, place *size, int mixed)
{
	rectangle frame;
	place *wanted;
	window *w;
	cpuData *d;

	wanted = size ? size : &cpuSize;
#ifndef TD286			/* Turbo Debugger 286 knows no Windows programs */
#ifdef TDW
	if (!hasProgramName()) {
#else
	if (windowsProgram && linkOpen && !hasProgramName()) {
#endif
		if (!rectanglesGiven)
			showMessage(&errors[NO_PROGRAM]);
		return 0;
	}
#endif
	if (!showKind(W_CPU)) {
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &cpuWindow)) != 0) {
			d = CPU(w);
			if (newCodeLines(w)) {
				d->dataPane = DATA_PANE;
				d->registersPane = REGISTERS_PANE;
				d->flagsPane = FLAGS_PANE;
#if defined(BC30) && !defined(TD286)
				d->selectorsPane = SELECTORS_PANE;
#endif
				d->stack.segment = programStack;
				d->data.segment = data->segment;
				d->code.segment = code->segment;
				d->es = programEs;
#if defined(BC30) && !defined(TD286)
				d->selectors.segment = code->segment;
#endif
				d->mixed = mixed;
#ifdef BC30
				d->registers = newFunctionPane((lineText)formatRegister, (lineCounter)countRegisters, (lineColourer)colourOfRegister,
					(void far *)w);
				d->flags = newFunctionPane((lineText)flagText, (lineCounter)countFlagsShown, (lineColourer)colourOfFlag, (void far *)w);
#else
				d->registers = newFunctionPane((lineText)formatRegister, 0L, (lineCounter)countRegisters, (void far *)d);
				d->flags = newFunctionPane((lineText)flagText, 0L, (lineCounter)countFlagsShown, 0L);
#endif
				if (!d->registers || !d->flags)
					return noRoomForWindow(w);
				d->data.scroll = scrollThroughDump;
				d->data.text = prepareDumpLineText;
				d->code.scroll = scrollCodePaneBy;
				d->code.text = codeLine;
				d->code.colour = findColourOfLine;
				d->code.changed = d->data.changed = d->stack.changed = 1;
				d->code.at = *code;
				codeToStubSegment(code);
				d->codeSegment = code->segment;
				if (longByDefault == -1)
					longByDefault = 0;
				d->longRegisters = longByDefault;
				redraw = 1;
				d->stack.scroll = stepStackPaneBy;
				d->stack.text = prepareStackWord;
#ifdef BC30
				d->stack.colour = colourOfStackLine;
#endif
				d->stack.column = d->data.column = d->code.column = TEXT_COLUMN;
#if defined(BC30) && !defined(TD286)
				d->selectors.scroll = scrollSelectors;
				d->selectors.text = selectorLine;
				d->selectors.column = TEXT_COLUMN;
				d->selectors.colour = colourOfSelector;
#endif
				titleCpu(w);
				addWindow(w);
			} else
				return noRoomForWindow(w);
		}
	} else {
		w = frontWindow;
		d = CPU(w);
		d->code.at = *code;
		codeToStubSegment(code);
		d->codeSegment = code->segment;
		dropCodeLines(d);
		changeOfKind(w, W_CPU);
	}
	if (w) {
		d->data.at = *data;
		d->code.summed = d->data.summed = d->stack.summed = 0;
#if defined(BC30) && !defined(TD286)
		d->selectors.at = *data;
		d->selectors.summed = 0;
#endif
		showStackAtPointer(w, sp);
		changePane(w, pane);
		return 1;
	}
	return 0;
}

#ifndef BC30				/* DUMPWIN.C has it */
/* how source and instructions are mixed: MIX_ */
int far pascal howCpuMixes(window *w)
{
	return CPU(w)->mixed;
}
#endif

void far arrangeDumpPane(window *w)
{
	cpuData *d = CPU(w);

	if (d)
		d->data.changed = 1;
	addPane(w, 0, 0, &dumpKind);
}

int far pascal makeDumpWindow(address *data, place *size, char another)
{
	rectangle frame;
	place *wanted;
	window *w;
	cpuData *d;

	wanted = size ? size : &dumpSize;
	if ((w = findKind(W_DUMP)) == 0 || another) {
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &dumpWindow)) != 0) {
			d = CPU(w);
			d->dataPane = 1;
			d->data.scroll = scrollThroughDump;
			d->data.text = prepareDumpLineText;
			d->data.column = TEXT_COLUMN;
			d->data.changed = 1;
			redraw = 1;
			setCurrentTitle(w, dumpTitle);
			addWindow(w);
		}
	} else {
		d = CPU(w);
		bringToFront(w);
		changeOfKind(w, W_DUMP);
	}
	if (w) {
		d->data.at = *data;
		d->data.summed = 0;
		changePane(w, 1);
		return 1;
	}
	return 0;
}

#ifndef BC30				/* CPUDRAW.C has it */
/* of a Dump window, as text */
void far pascal dumpAddressAsText(window *w, char *to)
{
	address at;

	at = CPU(w)->data.at;
	if (at.segment == programDs) {
		strcpy(to, "ds:");
		hexWord(to + 3, at.offset);
	} else
		putAddressInHex(to, &at);
}
#endif

void far divideRegistersPanes(window *w)
{
	place size;

	WHOLE(size) = 12;
	addPane(w, 1, &size, &flagsKind);
	addPane(w, 0, 0, &registersKind);
}

int far pascal openRegistersAlone(place *size)
{
	rectangle frame;
	place *wanted;
	window *w;
	cpuData *d;

	if (!showKind(W_REGISTERS)) {
		registersSize.row = cpuType >= CPU_386 ? 16 : 14;
		wanted = size ? size : &registersSize;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &registersWindow)) != 0) {
			noZoom(w);
			d = CPU(w);
			d->registersPane = 1;
			d->flagsPane = 2;
#ifdef BC30
			d->registers = newFunctionPane((lineText)formatRegister, (lineCounter)countRegisters, (lineColourer)colourOfRegister,
				(void far *)w);
			d->flags = newFunctionPane((lineText)flagText, (lineCounter)countFlagsShown, (lineColourer)colourOfFlag, (void far *)w);
#else
			d->registers = newFunctionPane((lineText)formatRegister, 0L, (lineCounter)countRegisters, (void far *)d);
			d->flags = newFunctionPane((lineText)flagText, 0L, (lineCounter)countFlagsShown, 0L);
#endif
			if (!d->registers || !d->flags)
				return noRoomForWindow(w);
			if (longByDefault == -1)
				longByDefault = 0;
			d->longRegisters = longByDefault;
			redraw = 1;
			setCurrentTitle(w, "Regs");
			addWindow(w);
			changePane(w, 1);
		} else
			return 0;
	}
	return 1;
}

#ifdef BC30
/* for inspectClip(): LINE of PANE becomes the selected one, when W is a Registers or CPU window. It has to be the front window, too: the
   lists are taken from that.
   bug (read, not run): PANE 1 stands for the registers, as in the Registers window; in a CPU window, pane 1 is the code */
void far pascal selectRegisterLine(window *w, int pane, int line)
{
	if (w->kind == W_REGISTERS || w->kind == W_CPU) {
		cpuData *d = CPU(frontWindow);
		listPane *lines = pane == 1 ? d->registers : d->flags;

		changePane(w, pane);
		lines->top = lines->line = line;
		redraw = 1;
		changeOfKind(w, W_EVERY);
	}
}
#endif

int far alter32Bits(void)
{
	cpuData *d = CPU(frontWindow);

	if (cpuType >= CPU_386) {
		d->longRegisters = longByDefault = 1 - d->longRegisters;
		if (menuWindow)
			toScreen(menuWindow->covered, &menuWindow->frame);
		changeOfKind(frontWindow, W_EVERY);
		updateScreen(0);
	} else
		shortBeep();
	return BY_VERSION(0, 1);
}

char * far registersSetting(void)
{
	return noYesBothTexts[CPU(frontWindow)->longRegisters];
}

/* the current window shows the registers of a 386, if it shows registers at all */
#ifndef BC30				/* DUMPWIN.C has both */
void far set32BitRegisters(void)
{
	cpuData *d;

	if (frontWindow && (frontWindow->kind == W_CPU || frontWindow->kind == W_REGISTERS)) {
		d = CPU(frontWindow);
		if (cpuType >= CPU_386) {
			d->longRegisters = longByDefault = 1;
			changeOfKind(frontWindow, W_EVERY);
		}
	}
}

int far longRegistersOf(window *w)
{
	return CPU(w)->longRegisters;
}
#endif
