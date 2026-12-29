/* target: ovr110 */
/* tdw: seg041_16A2 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr111 */
/* HIERWIN.C: the Hierarchy window: all classes by name, the tree of them, and below the tree the parents of the class that
   is selected there. The last pane is there only when a class has several parents, because the tree shows them otherwise.
   The functions of the panes are in an overlay of their own, ovr111 */
#include "MESSAGES.H"
#include "HINTTEXT.H"
#include "COMMANDS.H"
#include "LISTPANE.H"
#include "PROGRAM.H"
#include "CLASSES.H"
#include "INSPECT.H"
#include "CLASSWIN.H"
#include "TEXTS.H"

#define NO_CLASSES	85		/* a number in errors: "Program has no objects or classes" */

typedef struct {
	listPane *classes;
	listPane *tree;
	listPane *parents;
	int module;			/* whose classes these are */
	char parentsHidden;
	int unknown9;			/* nothing uses it */
} hierarchy;
#define CLASS_PANE	1
#define TREE_PANE	2
#define PARENT_PANE	3

int far inspectListedClass(window *w);
int far goToClassInTree(window *w);
int far openTreeClass(window *w);
int far openParentLine(window *w);
int far hideOrShowParents(void);
char * far parentsSettingText(void);
void far arrangeHierarchy(window *w);
void far pascal refreshParentPane(window *w);
void far showClassList(window *w, int what);
int far classesKey(window *w, int key);
int far selectClass(window *w, int what);
void far showTheTreeLines(window *w, int what);
int far treeKeyIn(window *w, int key);
int far markTreeLine(window *w, int what);
void far showParentsPane(window *w, int what);
int far parentsKey(window *w, int key);
int far selectParent(window *w, int what);
void far hierarchyClosed(window *w);
char * far nameLineText(int n);
char * far treeLine(int n);
int far countTree(void);
char * far parentsLineText(int n);
int far linesOfParentPane(void);
void far pascal goToTreeLine(window *w, int line);

char treeText[TREE_LINE];
char ancestorText[TREE_LINE];

extern menuItem classListItems[], treeItems[], treeAndParentsItems[], parentItems[];
menu classListMenu = { classListItems, 0, 0, 0, ML_BAR, 0 };
menuItem classListItems[] = {
	{ inspectText, 'I', inspectListedClass, 0, 0, 539, 0, 0, MI_CLOSES, HT_CLASSES_INSPECT },
	{ "Tree", 'T', goToClassInTree, 0, 0, 540, 0, 0, MI_CLOSES, HT_CLASSES_TREE },
	{ 0 }
};
menu treeMenu = { treeItems, 0, 0, 0, ML_BAR, 0 };
menuItem treeItems[] = {
	{ inspectText, 'I', openTreeClass, 0, 0, 541, 0, 0, MI_CLOSES, HT_TREE_INSPECT },
	{ 0 }
};
menu treeAndParentsMenu = { treeAndParentsItems, 0, 0, 0, ML_BAR, 0 };
menuItem treeAndParentsItems[] = {
	{ inspectText, 'I', openTreeClass, 0, 0, 541, 0, 0, MI_CLOSES, HT_TREE_INSPECT },
	{ "Parents     ", 'P', (menuCommand)hideOrShowParents, parentsSettingText, 0, 542, 0, 0, MI_SETTING, HT_TREE_PARENTS },
	{ 0 }
};
menu parentMenu = { parentItems, 0, 0, 0, ML_BAR, 0 };
menuItem parentItems[] = {
	{ inspectText, 'I', openParentLine, 0, 0, 543, 0, 0, MI_CLOSES, HT_PARENTS_INSPECT },
	{ 0 }
};
char *hierarchyTitles[] = { "Class Hierarchy", "Object Hierarchy" };
#define CLASSES_HELP	544
#define TREE_HELP	545
#define PARENTS_HELP	546
paneType classPane = { showClassList, classesKey, 0, selectClass, &classListMenu, CLASSES_HELP };
paneType treePane = { showTheTreeLines, treeKeyIn, 0, markTreeLine, &treeMenu, TREE_HELP };
paneType parentPane = { showParentsPane, parentsKey, 0, selectParent, &parentMenu, PARENTS_HELP };
place leastHierarchy = { 30, 4 }, hierarchySize = { 55, 14 };
windowType hierarchyWindow = { &leastHierarchy, 3, WB_SINGLE, arrangeHierarchy, hierarchyClosed, W_HIERARCHY, sizeof(hierarchy) };

/* ---- the panes */
#ifndef TDW
#pragma codeseg HIERPANE_TEXT
#endif
void far showClassList(register window *w, int what)
{
	hierarchy *h = w->data;

	selectPane(w, CLASS_PANE);
	showListAndCursor(w, h->classes, what);
}

int far classesKey(register window *w, int key)
{
	hierarchy *h = w->data;

	if (key == K_ENTER) {
		inspectListedClass(w);
		return 1;
	}
	return findSortedLine(w, h->classes, key);
}

int far selectClass(register window *w, register int what)
{
	return markCurrentItem(w, ((hierarchy *)w->data)->classes, what, 0);
}

void far showTheTreeLines(register window *w, int what)
{
	hierarchy *h = w->data;

	selectPane(w, TREE_PANE);
	showList(w, h->tree, what);
}

/* the tree becomes the current pane */
void far pascal goToTreeLine(register window *w, int line)
{
	register hierarchy *h = w->data;

	h->tree->line = line;
	h->tree->top = 1;
	changePane(w, TREE_PANE);
	showTheTreeLines(w, PS_DRAW);
	listKey(w, h->tree, K_END);	/* moves the pane sideways as far as the name of the class */
	refreshParentPane(w);
}

int far treeKeyIn(register window *w, int key)
{
	hierarchy *h = w->data;
	register int result = 1;

	switch (key) {
	case K_ENTER:
		openTreeClass(w);
		break;
	default:
		result = listKey(w, h->tree, key);
		refreshParentPane(w);
	}
	return result;
}

int far markTreeLine(register window *w, register int what)
{
	return markCurrentItem(w, ((hierarchy *)w->data)->tree, what, 0);
}

int far parentsKey(register window *w, int key)
{
	hierarchy *h = w->data;
	int result = 1;

	switch (key) {
	case K_ENTER:
		openParentLine(w);
		break;
	default:
		result = listKey(w, h->parents, key);
	}
	return result;
}

int far selectParent(register window *w, register int what)
{
	return markCurrentItem(w, ((hierarchy *)w->data)->parents, what, 0);
}

void far showParentsPane(register window *w, int what)
{
	hierarchy *h = w->data;

	selectPane(w, PARENT_PANE);
	showList(w, h->parents, what);
}

/* bug (read, not run): openHierarchyWindow() calls it with 0 when there is no memory, and W->data is read before the test */
void far hierarchyClosed(register window *w)
{
	register hierarchy *h = w->data;

	if (w && h) {
		dispose(h->classes);
		dispose(h->tree);
		dispose(h->parents);
	}
	forgetClassTree();
}

char * far nameLineText(register int n)
{
	classNameTo(classFromList(n), scratch);
	return scratch;
}

char * far treeLine(register int n)
{
	classLineText(n, treeText);
	return treeText;
}

int far countTree(void)
{
	return heightInLines();
}

char * far parentsLineText(register int n)
{
	parentLineText(n, ancestorText);
	return ancestorText;
}

int far linesOfParentPane(void)
{
	return numberOfParentLines();
}

/* ---- the window */
#ifndef TDW
#pragma codeseg
#endif
/* the third pane shows the parents of the class that is selected in the tree */
void far pascal refreshParentPane(register window *w)
{
	register hierarchy *h = w->data;

	if (multipleParents && !h->parentsHidden) {
		listParentsOfClass(classLineText(h->tree->line, 0));
		selectFirst(h->parents);
		showParentsPane(w, PS_DRAW);
		selectPane(w, TREE_PANE);
	}
}

void far arrangeHierarchy(register window *w)
{
	place size;
	register hierarchy *h = w->data;

	WHOLE(size) = (insideWidth(w) - 30) / 4 + 8;
	addPane(w, 1, &size, &treePane);
	if (multipleParents)
		treePane.localMenu = &treeAndParentsMenu;
	else
		treePane.localMenu = &treeMenu;
	if (multipleParents && !h->parentsHidden) {
		WHOLE(size) = (insideHeight(w) * 2 / 3 - 1) << 8;
		addPane(w, 2, &size, &parentPane);
	}
	addPane(w, 0, 0, &classPane);
}

/* the parameters and the result are described in CLASSWIN.H */
int far pascal openHierarchyWindow(place *size, int class)
{
	int module = 0;
	address at;
	int made;
	rectangle frame;
	place *wanted;
	int count;
	register window *w;
	register hierarchy *h;

	if (!hasProgramName())
		showMessage(&errors[NO_PROGRAM]);
	else if (!debugExtra.classes)
		showMessage(&errors[NO_CLASSES]);
	else {
		if (scopeOfNames(&at))
			module = moduleNumberOfCode(&at);
		if (!module)
			module = programPlace.module;
		if (!showKind(W_HIERARCHY)) {
			if ((made = makeClassTree(module)) == 1) {
				count = countAllClasses();
				if (size)
					wanted = size;
				else
					wanted = &hierarchySize;
				wanted->row = larger(7, smaller(wanted->row, count + (multipleParents ? 0 : larger(3, count / 2) + 1) + 1));
				placeAtCursor(&frame, wanted);
				if ((w = buildWindow(&frame, &hierarchyWindow)) != 0) {
					h = w->data;
					h = w->data;		/* match: it is loaded twice */
					if ((h->classes = newFunctionPane((lineText)nameLineText, 0, (lineCounter)countAllClasses, w)) == 0)
						return noRoomForWindow(w);
					if ((h->tree = newFunctionPane((lineText)treeLine, 0, (lineCounter)countTree, w)) == 0)
						return noRoomForWindow(w);
					if ((h->parents = newFunctionPane((lineText)parentsLineText, 0, (lineCounter)linesOfParentPane, w)) == 0)
						return noRoomForWindow(w);
					h->module = module;
					redraw = 1;
					setCurrentTitle(w, hierarchyTitles[language == LANGUAGE_PASCAL]);
					addWindow(w);
					refreshParentPane(w);
				} else {
					hierarchyClosed(0);
					return 0;
				}
			}
		} else {
			made = makeClassTree(module);
			redraw = 1;
			changeOfKind(frontWindow, W_HIERARCHY);
		}
		if (!made)
			outOfMemory();
		else if (class && (class = treeLineOfClass(class)) != 0)
			goToTreeLine(frontWindow, class);
		return made;
	}
	return 0;
}

int far inspectListedClass(window *w)
{
	hierarchy *h = w->data;
	register int class;

	if ((class = classFromList(h->classes->line)) != 0)
		openClassInspector(class);
	return 0;
}

/* the command "Tree": select the class of the first pane in the tree */
int far goToClassInTree(register window *w)
{
	register int n;
	hierarchy *h = w->data;

	if ((n = classFromList(h->classes->line)) != 0 && (n = treeLineOfClass(n)) != 0)
		goToTreeLine(w, n);
	return 0;
}

int far openTreeClass(window *w)
{
	hierarchy *h = w->data;
	register int class;

	if ((class = classLineText(h->tree->line, 0)) != 0)
		openClassInspector(class);
	return 0;
}

int far openParentLine(register window *w)
{
	int class;
	register hierarchy *h = w->data;

	if ((class = parentOfParentLine(h->parents->line)) != 0)
		openClassInspector(class);
	return 0;
}

/* show the classes of the module where the program stands now.
   bug (read, not run): when the memory is not enough for the new tree, the window becomes empty without a message */
void far refreshTheHierarchy(void)
{
	register window *w;
	register int several;

	if ((w = findKind(W_HIERARCHY)) != 0) {
		several = multipleParents;
		forgetClassTree();
		makeClassTree(programPlace.module);
		if (multipleParents != several)
			joinPanes(w);
		changeOfKind(w, W_HIERARCHY);
	}
}

/* the command "Parents": the third pane goes or comes back */
int far hideOrShowParents(void)
{
	register hierarchy *h = frontWindow->data;

	h->parentsHidden = 1 - h->parentsHidden;
	bringToFront(frontWindow);
	changeOfKind(frontWindow, W_HIERARCHY);
	refreshParentPane(frontWindow);
	updateScreen(0);
	return 1;
}

char * far parentsSettingText(void)
{
	return noYesBothTexts[!((hierarchy *)frontWindow->data)->parentsHidden];
}
