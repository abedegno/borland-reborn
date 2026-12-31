/* target: ovr110 */
/* tdw: seg041_16A2 */
/* td286: seg107 */
/* td286 bc30: seg114 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr111 */
/* td bc30: ovr114 ovr115 */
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

#define NO_CLASSES	BY_VERSION(85, 82)		/* a number in errors: "Program has no objects or classes" */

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

/* TD286 calls four functions as static ones; in the overlays of the other programs they have entries in the stub */
#ifdef TD286
#define LOCAL		static
#else
#define LOCAL
#endif

LOCAL int far inspectListedClass(window *w);
int far goToClassInTree(window *w);
LOCAL int far openTreeClass(window *w);
LOCAL int far openParentLine(window *w);
int far hideOrShowParents(void);
char * far parentsSettingText(void);
void far arrangeHierarchy(window *w);
LOCAL void far pascal refreshParentPane(window *w);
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
void far pascal goToTreeLine(window *w, int line);

#ifdef BC30
#define NEW_LINES(text, count, w)	newFunctionPane((lineText)text, (lineCounter)count, 0, w)
#else
#define NEW_LINES(text, count, w)	newFunctionPane((lineText)text, 0, (lineCounter)count, w)
#endif

static char treeText[TREE_LINE];
static char ancestorText[TREE_LINE];

extern menuItem MENU_FAR classListItems[], MENU_FAR treeItems[], MENU_FAR treeAndParentsItems[], MENU_FAR parentItems[];
menu MENU_FAR classListMenu = { classListItems, 0, 0, 0, ML_BAR, 0 };
menuItem MENU_FAR classListItems[] = {
	{ inspectText, 'I', inspectListedClass, 0, 0, BY_VERSION(539, 549), 0, 0, MI_CLOSES, HT_CLASSES_INSPECT },
	{ "Tree", 'T', goToClassInTree, 0, 0, BY_VERSION(540, 550), 0, 0, MI_CLOSES, HT_CLASSES_TREE },
	{ 0 }
};
menu MENU_FAR treeMenu = { treeItems, 0, 0, 0, ML_BAR, 0 };
menuItem MENU_FAR treeItems[] = {
	{ inspectText, 'I', openTreeClass, 0, 0, BY_VERSION(541, 551), 0, 0, MI_CLOSES, HT_TREE_INSPECT },
	{ 0 }
};
menu MENU_FAR treeAndParentsMenu = { treeAndParentsItems, 0, 0, 0, ML_BAR, 0 };
menuItem MENU_FAR treeAndParentsItems[] = {
	{ inspectText, 'I', openTreeClass, 0, 0, BY_VERSION(541, 551), 0, 0, MI_CLOSES, HT_TREE_INSPECT },
	{ "Parents     ", 'P', (menuCommand)hideOrShowParents, parentsSettingText, 0, BY_VERSION(542, 552), 0, 0, MI_SETTING, HT_TREE_PARENTS },
	{ 0 }
};
menu MENU_FAR parentMenu = { parentItems, 0, 0, 0, ML_BAR, 0 };
menuItem MENU_FAR parentItems[] = {
	{ inspectText, 'I', openParentLine, 0, 0, BY_VERSION(543, 553), 0, 0, MI_CLOSES, HT_PARENTS_INSPECT },
	{ 0 }
};
char *hierarchyTitles[] = { "Class Hierarchy", "Object Hierarchy" };
#define CLASSES_HELP	BY_VERSION(544, 554)
#define TREE_HELP	BY_VERSION(545, 555)
#define PARENTS_HELP	BY_VERSION(546, 556)
paneType classPane = { showClassList, classesKey, 0, selectClass, &classListMenu, CLICK_AND_HELP(0, CLASSES_HELP) };
paneType treePane = { showTheTreeLines, treeKeyIn, 0, markTreeLine, &treeMenu, CLICK_AND_HELP(0, TREE_HELP) };
paneType parentPane = { showParentsPane, parentsKey, 0, selectParent, &parentMenu, CLICK_AND_HELP(0, PARENTS_HELP) };
place leastHierarchy = { 30, 4 }, hierarchySize = { 55, 14 };
windowType hierarchyWindow = { &leastHierarchy, 3, WB_SINGLE, arrangeHierarchy, hierarchyClosed, W_HIERARCHY, sizeof(hierarchy) };

/* ---- the panes */
#ifndef TDW
#pragma codeseg HIERPANE_TEXT
#endif
void far showClassList(window *w, int what)
{
	hierarchy *h = w->data;

	selectPane(w, CLASS_PANE);
	showListAndCursor(w, h->classes, what);
}

int far classesKey(window *w, int key)
{
	hierarchy *h = w->data;

	if (key == K_ENTER) {
		inspectListedClass(w);
		return 1;
	}
	return findSortedLine(w, h->classes, key);
}

int far selectClass(window *w, int what)
{
	return markCurrentItem(w, ((hierarchy *)w->data)->classes, what, 0);
}

void far showTheTreeLines(window *w, int what)
{
	hierarchy *h = w->data;

	selectPane(w, TREE_PANE);
	showList(w, h->tree, what);
}

/* the tree becomes the current pane */
void far pascal goToTreeLine(window *w, int line)
{
	hierarchy *h = w->data;

	h->tree->line = line;
	h->tree->top = 1;
	changePane(w, TREE_PANE);
	showTheTreeLines(w, PS_DRAW);
	listKey(w, h->tree, K_END);	/* moves the pane sideways as far as the name of the class */
	refreshParentPane(w);
}

int far treeKeyIn(window *w, int key)
{
	hierarchy *h = w->data;
	int result = 1;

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

int far markTreeLine(window *w, int what)
{
	return markCurrentItem(w, ((hierarchy *)w->data)->tree, what, 0);
}

int far parentsKey(window *w, int key)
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

int far selectParent(window *w, int what)
{
	return markCurrentItem(w, ((hierarchy *)w->data)->parents, what, 0);
}

void far showParentsPane(window *w, int what)
{
	hierarchy *h = w->data;

	selectPane(w, PARENT_PANE);
	showList(w, h->parents, what);
}

/* bug (read, not run): openHierarchyWindow() calls it with 0 when there is no memory, and W->data is read before the test */
void far hierarchyClosed(window *w)
{
	hierarchy *h = w->data;

	if (w && h) {
		dispose(h->classes);
		dispose(h->tree);
		dispose(h->parents);
	}
	forgetClassTree();
}

char * far nameLineText(int n)
{
	classNameTo(classFromList(n), scratch);
	return scratch;
}

char * far treeLine(int n)
{
	classLineText(n, treeText);
	return treeText;
}

int far countTree(void)
{
	return heightInLines();
}

char * far parentsLineText(int n)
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
LOCAL void far pascal refreshParentPane(window *w)
{
	hierarchy *h = w->data;

	if (multipleParents && !h->parentsHidden) {
		listParentsOfClass(classLineText(h->tree->line, 0));
		selectFirst(h->parents);
		showParentsPane(w, PS_DRAW);
		selectPane(w, TREE_PANE);
	}
}

void far arrangeHierarchy(window *w)
{
	place size;
	hierarchy *h = w->data;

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
	window *w;

	if (!hasProgramName())
		showMessage(&errors[NO_PROGRAM]);
	else if (!debugExtra.classes)
		showMessage(&errors[NO_CLASSES]);
	else {
		int made;
		hierarchy *h;

		if (scopeOfNames(&at))
			module = moduleNumberOfCode(&at);
		if (!module)
			module = programPlace.module;
		if (!showKind(W_HIERARCHY)) {
			rectangle frame;
			place *wanted;

			if ((made = makeClassTree(module)) == 1) {
				int count;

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
					if ((h->classes = NEW_LINES(nameLineText, countAllClasses, w)) == 0)
						return noRoomForWindow(w);
					if ((h->tree = NEW_LINES(treeLine, countTree, w)) == 0)
						return noRoomForWindow(w);
					if ((h->parents = NEW_LINES(parentsLineText, linesOfParentPane, w)) == 0)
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
#ifdef BC30
			redraw = 1;
#endif
			made = makeClassTree(module);
#ifndef BC30
			redraw = 1;
#endif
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

LOCAL int far inspectListedClass(window *w)
{
	hierarchy *h = w->data;
	int class;

	class = classFromList(h->classes->line);
	if (class)
		openClassInspector(class);
	return 0;
}

/* the command "Tree": select the class of the first pane in the tree */
int far goToClassInTree(window *w)
{
	int n;
	hierarchy *h = w->data;

	n = classFromList(h->classes->line);
	if (n) {
		n = treeLineOfClass(n);
		if (n)
			goToTreeLine(w, n);
	}
	return 0;
}

LOCAL int far openTreeClass(window *w)
{
	hierarchy *h = w->data;
	int class;

	class = classLineText(h->tree->line, 0);
	if (class)
		openClassInspector(class);
	return 0;
}

LOCAL int far openParentLine(window *w)
{
	hierarchy *h = w->data;
	int class;

	if ((class = parentOfParentLine(h->parents->line)) != 0)
		openClassInspector(class);
	return 0;
}

#ifdef BC30
/* show the classes of the module where the program stands now, and their parents.
   bug (read, not run): h is what the current window has, not this one. When another kind of window is the current one, its data are
   taken for a hierarchy */
void far refreshTheHierarchy(void)
{
	window *w;

	if ((w = findKind(W_HIERARCHY)) != 0) {
		hierarchy *h = frontWindow->data;
		int several = multipleParents;

		makeClassTree(programPlace.module);
		if (multipleParents != several) {
			joinPanes(w);
			setCurrentTitle(w, hierarchyTitles[language == LANGUAGE_PASCAL]);
		}
		changeOfKind(w, W_HIERARCHY);
		if (!h->parentsHidden)
			listParentsOfClass(classLineText(h->tree->line, 0));
	}
}
#else
/* show the classes of the module where the program stands now.
   bug (read, not run): when the memory is not enough for the new tree, the window becomes empty without a message */
void far refreshTheHierarchy(void)
{
	window *w;
	int several;

	if ((w = findKind(W_HIERARCHY)) != 0) {
		several = multipleParents;
		forgetClassTree();
		makeClassTree(programPlace.module);
		if (multipleParents != several)
			joinPanes(w);
		changeOfKind(w, W_HIERARCHY);
	}
}
#endif

/* the command "Parents": the third pane goes or comes back */
int far hideOrShowParents(void)
{
	hierarchy *h = frontWindow->data;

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
