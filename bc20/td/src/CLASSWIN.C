/* target: ovr112 */
/* tdw: seg042_0000 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr113 */
/* CLASSWIN.C: the window for a class or, in Pascal, an object type: its data members above, its functions below. The
   functions of the panes are in an overlay of their own, ovr113 */
#include "HINTTEXT.H"
#include "COMMANDS.H"
#include "LISTPANE.H"
#include "CLASSES.H"
#include "VALUETXT.H"
#include "INSPECT.H"
#include "CLASSWIN.H"
#include "TEXTS.H"

typedef struct {
	int class;
	list *data;			/* classMembers */
	listPane *dataPane;
	list *functions;
	listPane *functionPane;
	unsigned char inherited;	/* the members of the parents are there, too */
	char unknown11;			/* nothing uses it */
} classInspector;
#define DATA_PANE	1
#define FUNCTION_PANE	2

int far inspectTheMemberClass(window *w);
int far showClassHierarchy(window *w);
int far toggleInheritedShown(void);
char * far inheritedSetting(void);
int far inspectFunction(window *w);
void far showDataList(window *w, int what);
int far dataKey(window *w, int key);
int far markInData(window *w, int what);
void far showFunctions(window *w, int what);
int far useFunctionsKey(window *w, int key);
int far markFunction(window *w, int what);
void far arrangeClassPanes(window *w);
void far freeClass(window *w);
char * far dataMemberLine(int n, window *w);
int far countData(window *w);
char * far functionLineText(int n, window *w);
int far numberFunctionLines(window *w);

extern menuItem memberItems[];
menu memberMenu = { memberItems, 0, 0, 0, ML_BAR, 0 };
menuItem memberItems[] = {
	{ inspectText, 'I', inspectTheMemberClass, 0, 0, 551, 0, 0, MI_CLOSES, HT_OBJECT_INSPECT },
	{ hierarchyTitle, 'H', showClassHierarchy, 0, 0, 552, 0, 0, MI_CLOSES, HT_OBJECT_HIERARCHY },
	{ showInheritedText, 'S', (menuCommand)toggleInheritedShown, inheritedSetting, 0, 553, 0, 0, MI_SETTING, HT_OBJECT_INHERITED },
	{ 0 }
};
#define DATA_HELP	549
#define FUNCTIONS_HELP	550
paneType dataMembersPane = { showDataList, dataKey, 0, markInData, &memberMenu, DATA_HELP };
paneType memberFunctionsPane = { showFunctions, useFunctionsKey, 0, markFunction, &memberMenu, FUNCTIONS_HELP };
place leastClassWindow = { 30, 6 };
windowType classWindow = { &leastClassWindow, 3, WB_SINGLE, arrangeClassPanes, freeClass, W_CLASS, sizeof(classInspector), DATA_HELP };

/* ---- the panes */
#ifndef TDW
#pragma codeseg CLASPANE_TEXT
#endif
/* the type and the name of a data member; before the name of an inherited one stands its class */
char * far dataMemberLine(int n, window *w)
{
	int bits;
	int type;
	register classMember *m;
	register classInspector *c = w->data;

	m = listItem(c->data, n);
	type = typeAndBitsOf(m->number, &bits);
	spelledName[0] = 0;
	if (m->class != c->class)
		startClassPrefix(m->class, spelledName);
	readableNameOfMemberInto(m->number, spelledName + strlen(spelledName));
	typeText(type, scratch, spelledName, 78);
	return scratch;
}

int far countData(register window *w)
{
	return listCount(((classInspector *)w->data)->data);
}

/* a line begins with words such as "virtual". In Pascal a constructor or destructor has no type besides them */
char * far functionLineText(int n, window *w)
{
	int bits;
	int used;
	int keywords;
	int type;
	register classMember *m;
	register classInspector *c = w->data;

	bits = 0;
	m = listItem(c->functions, n);
	spelledName[0] = scratch[0] = 0;
	if (m->class != c->class)
		startClassPrefix(m->class, spelledName);
	readableNameOfMemberInto(m->number, spelledName + strlen(spelledName));
	type = typeAndBitsOf(m->number, &bits);
	keywords = keywordsKind(scratch, bits, type);
	used = strlen(scratch);
	if (!keywords || language != LANGUAGE_PASCAL)
		typeText(type, scratch + used, spelledName, NAME_SIZE - used - 3);
	return scratch;
}

int far numberFunctionLines(register window *w)
{
	return listCount(((classInspector *)w->data)->functions);
}

void far showDataList(register window *w, int what)
{
	register classInspector *c = w->data;

	showInherited = c->inherited;
	selectPane(w, DATA_PANE);
	showList(w, c->dataPane, what);
	showInherited = 1;
}

/* a function, or a data member whose type is a class or a pointer to one: that class gets a window */
int far inspectTheMemberClass(register window *w)
{
	int type;
	int bits;
	classMember *m;
	classInspector *c;

	if (w->pane == FUNCTION_PANE)
		return inspectFunction(w);
	c = w->data;
	m = listItem(c->data, c->dataPane->line);
	if ((type = typeAndBitsOf(m->number, &bits)) != 0) {
		type = typePointerClass(type);
		if (typeKind(type) == TID_CLASS)
			return openClassInspector(classByType(type));
	}
	shortBeep();
	return 0;
}

int far dataKey(register window *w, int key)
{
	int result = 1;
	classInspector *c = w->data;

	showInherited = c->inherited;
	if (key == K_ESC)
		closeCurrent();
	else if (key == K_ENTER)
		inspectTheMemberClass(w);
	else {
		result = listKey(w, c->dataPane, key);
		selectPane(w, DATA_PANE);
	}
	showInherited = 1;
	return result;
}

int far markInData(register window *w, int what)
{
	int result;
	register classInspector *c = w->data;

	showInherited = c->inherited;
	result = markCurrentItem(w, c->dataPane, what, 0);
	showInherited = 1;
	return result;
}

void far showFunctions(register window *w, int what)
{
	register classInspector *c = w->data;

	showInherited = c->inherited;
	selectPane(w, FUNCTION_PANE);
	showList(w, c->functionPane, what);
	showInherited = 1;
}

int far useFunctionsKey(register window *w, int key)
{
	int result = 1;
	classInspector *c = w->data;

	showInherited = c->inherited;
	if (key == K_ESC)
		closeCurrent();
	else if (key == K_ENTER)
		inspectFunction(w);
	else {
		result = listKey(w, c->functionPane, key);
		selectPane(w, FUNCTION_PANE);
	}
	showInherited = 1;
	return result;
}

int far markFunction(register window *w, int what)
{
	int result;
	register classInspector *c = w->data;

	showInherited = c->inherited;
	result = markCurrentItem(w, c->functionPane, what, 0);
	showInherited = 1;
	return result;
}

void far arrangeClassPanes(register window *w)
{
	place size;

	size.column = 0;
	size.row = insideHeight(w) / 2;
	addPane(w, 1, &size, &memberFunctionsPane);
	addPane(w, 0, 0, &dataMembersPane);
}

void far freeClass(register window *w)
{
	register classInspector *c = w->data;

	if (w && c) {
		dispose(c->dataPane);
		disposeListAndItems(c->data);
		dispose(c->functionPane);
		disposeListAndItems(c->functions);
	}
}

/* ---- the window */
#ifndef TDW
#pragma codeseg
#endif
static void near pascal disposeMemberLists(register classInspector *c)
{
	disposeListAndItems(c->data);
	disposeListAndItems(c->functions);
	c->data = 0;
	c->functions = 0;
}

/* make both lists anew, with inherited members if showInherited */
static void near pascal collectMembers(register classInspector *c)
{
	c->data = newList(0);
	c->functions = newList(0);
	listClass(c->class, c->functions, c->data, 0);
}

/* open the window for CLASS. 0 when there is no memory */
int far pascal openClassInspector(int class)
{
	int opened = 0;
	int lines;
	rectangle frame;
	place size;
	char title[82];
	register classInspector *c;
	register window *w;

	classWindow.last.top = 0;
	strcpy(title, language == LANGUAGE_PASCAL ? "Object Type " : "Class ");
	classNameTo(class, title + strlen(title));
	lines = countAllWithParents(class, WANT_DATA);
	size.column = smaller(larger(strlen(title) + 16, 30), 79);
	size.row = larger(6, smaller(lines + 1, 5) * 2);
	placeAtCursor(&frame, &size);
	frame.top++;
	frame.bottom++;
	if ((w = buildWindow(&frame, &classWindow)) != 0) {
		c = w->data;
		c->class = class;
		c->inherited = 1;
		collectMembers(c);
		if ((c->dataPane = newFunctionPane((lineText)dataMemberLine, 0, (lineCounter)countData, w)) == 0)
			return noRoomForWindow(w);
		if ((c->functionPane = newFunctionPane((lineText)functionLineText, 0, (lineCounter)numberFunctionLines, w)) == 0)
			return noRoomForWindow(w);
		c->dataPane->top = c->dataPane->line = 1;
		redraw = 1;
		setCurrentTitle(w, title);
		addWindow(w);
		changePane(w, DATA_PANE);
		opened = 1;
	}
	return opened;
}

int far showClassHierarchy(register window *w)
{
	return openHierarchyWindow(0, ((classInspector *)w->data)->class);
}

/* open an Inspector window for the function that is selected */
int far inspectFunction(window *w)
{
	address at;
	int type;
	int bits;
	register classInspector *c = w->data;
	register classMember *m;

	m = listItem(c->functions, c->functionPane->line);
	startClassPrefix(c->class, scratch);
	readableNameOfMemberInto(m->number, scratch + strlen(scratch));
	if ((type = typeAndBitsOf(m->number, &bits)) != 0) {
		placeStaticMember(memberAt(m->number), &at);
		return showInspectorWindow(&at, type, scratch, AT_MEMORY, 0, 0);
	}
	shortBeep();
	return 0;
}

/* the command "Show inherited". showInherited has its other value only while a class window works */
int far toggleInheritedShown(void)
{
	register classInspector *c = frontWindow->data;

	showInherited = c->inherited = 1 - c->inherited;
	disposeMemberLists(c);
	collectMembers(c);
	showInherited = 1;
	redraw = 1;
	changeOfKind(frontWindow, W_CLASS);
	updateScreen(0);
	return 1;
}

char * far inheritedSetting(void)
{
	return noYesBothTexts[((classInspector *)frontWindow->data)->inherited];
}

void far closeClassWindows(void)
{
	register window *w;

	while ((w = findKind(W_CLASS)) != 0) {
		bringToFront(w);
		closeCurrent();
	}
}
