/* td286 bc30: seg053 */
/* tdw bc30: seg052_17FC */
/* td bc30: ovr100 */
/* GROUPDLG.C: the dialog for the groups of breakpoints, and the one where a module or a class is chosen whose functions all get a
   breakpoint */
#include "DIALOG.H"
#include "SYMBOLS.H"
#include "SYMTAB.H"
#include "CLASSWIN.H"
#include "BREAKS.H"
#include "COMMANDS.H"
#include "BRKGROUP.H"
#include "PROGRAM.H"
#include "HINTTEXT.H"
#include "TEXTS.H"

/* ---- "Add group" */

extern dialogItem addItems[];
dialog addGroupDialog = { { 0, 0 }, { 36, 10 }, 1, 0, 1, 0, "Add group", addItems };
dialogItem addItems[] = {
	{ DI_LIST, { 2, 0 }, { 20, 5 }, DF_STOP | DF_GROUP, "Module/Class", 'o', { 0 }, 665, HT_GROUP_MODULE_OR_CLASS },
	{ DI_TEXT, { 1, 6 }, { 22, 2 }, BOX, "" },
#define ITEM_MODULES	2
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Modules", 'M', { 0 }, 666, HT_GROUP_CLASS_OR_MODULE },
#define ITEM_CLASSES	3
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Classes", 'C', { 0 }, 666, HT_GROUP_CLASS_OR_MODULE },
#define ITEM_ADD	4
	{ DI_BUTTON, { 26, 1 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'K', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 26, 4 }, { 6, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 26, 7 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 667, HT_HELP },
	{ DI_END }
};

/* the list, item 0, shows other lines from now on */
static void near pascal setSource(dialog *d, listSource *s)
{
	dialogItem *i = d->items;
	itemState *state = STATEOF(i);

	dispose(state->lines);
	i->of.choice.source = s;
	state->lines = newFunctionPane(i->of.choice.source->text, i->of.choice.source->count, i->of.choice.source->colour,
		i->of.choice.source->context);
	refreshItem(d, 0);
}

int far addGroupHandler(dialog *d, int item, int event, listSource *s)
{
	switch (event) {
	case DE_PREPARE:
		{
			dialogItem *i = d->items;

			i->of.choice.flags = FIND_SORTED;
			i->of.choice.source = s;
		}
		selectRadioButton(d, ITEM_MODULES, 0);
		if (debugExtra.classes == 0)
			setItemOff(d, ITEM_CLASSES);
		break;
	case DE_CHANGED:
		switch (item) {
		case ITEM_MODULES:
			s->text = (lineText)moduleNameNumber;
			s->count = (lineCounter)sourceModules;
			setSource(d, s);
			break;
		case ITEM_CLASSES:
			s->text = (lineText)nameLineText;
			s->count = (lineCounter)countAllClasses;
			setSource(d, s);
			break;
		}
		break;
	case DE_DONE:
		if (item == ITEM_ADD) {
			int n = chosenNumber(d, 0);

			if (whichIsOn(d, ITEM_MODULES) == 0)
				breakInModule(sourceModule(n));
			else
				breakInClass(classFromList(n));
		}
		break;
	case DE_PRESSED:
	case DE_CLOSED:
		break;
	}
	return 0;
}

/* the classes are those that the module can see where the program stands; the tree of the Hierarchy window is made again behind that */
static int far addGroup(void)
{
	listSource source;
	int treeModule;

	source.text = (lineText)moduleNameNumber;
	source.count = (lineCounter)sourceModules;
	source.colour = 0;
	source.context = 0;
	source.key = 0;
	treeModule = forgetClassTree();
	makeClassTree(programPlace.module);
	runDialogBox(&addGroupDialog, (dialogHandler)addGroupHandler, &source);
	if (treeModule)
		makeClassTree(treeModule);
	else
		forgetClassTree();
	return 0;
}

/* ---- the groups */

extern dialogItem groupItems[];
dialog groupsDialog = { { 0, 0 }, { 61, 9 }, 1, 0, 1, 0, "Edit breakpoint groups", groupItems };
#define GROUP_WIDTH	45
dialogItem groupItems[] = {
	{ DI_LIST, { 2, 0 }, { GROUP_WIDTH, 5 }, DF_STOP | DF_GROUP, "Groups", 'G', { 0 }, 668, HT_GROUP_PICK },
#define ITEM_NEW	1
	{ DI_BUTTON, { 2, 7 }, { 0, 0 }, DF_STOP | DF_GROUP, "Add...", 'A', { 0 }, 669, HT_GROUP_ADD },
#define ITEM_DELETE	2
	{ DI_BUTTON, { 13, 7 }, { 0, 0 }, DF_STOP | DF_GROUP, "Delete", 'D', { 0 }, 670, HT_GROUP_DELETE },
#define ITEM_ENABLE	3
	{ DI_BUTTON, { 24, 7 }, { 0, 0 }, DF_STOP | DF_GROUP, "Enable", 'E', { 0 }, 671, HT_GROUP_ENABLE },
#define ITEM_DISABLE	4
	{ DI_BUTTON, { 35, 7 }, { 0, 0 }, DF_STOP | DF_GROUP, "Disable", 'i', { 0 }, 672, HT_GROUP_DISABLE },
	{ DI_BUTTON, { 51, 1 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'K', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 51, 4 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 566, HT_HELP },
	{ DI_END }
};

#define GROUPS_OF(source)	(*(list **)&(source)->context)	/* breakGroup; the list is a near one */

/* the number of the group in line N, or 0 */
static int near pascal groupInLine(int n, list *groups)
{
	breakGroup *g = listItem(groups, n);

	return g ? g->number : 0;
}

int far groupsHandler(dialog *d, int item, int event, listSource *s, int key)
{
	int n;

	switch (event) {
	case DE_PREPARE: {
		dialogItem *i = d->items;

		i->of.choice.flags = FIND_NOTHING;
		i->of.choice.source = s;
		break;
	}
	case DE_PRESSED:
		n = chosenNumber(d, 0);
		switch (item) {
		case ITEM_NEW:
			addGroup();
			disposeGroups(GROUPS_OF(s));
			GROUPS_OF(s) = groupsOfBreakpoints();
			refreshItem(d, 0);
			showBreakpoints();
			changeOfKind(frontWindow, W_BREAKPOINTS);
			updateScreen(0);
			break;
		case ITEM_DELETE:
			clearGroup(groupInLine(n, GROUPS_OF(s)));
			disposeGroups(GROUPS_OF(s));
			GROUPS_OF(s) = groupsOfBreakpoints();
			refreshItem(d, 0);
			showBreakpoints();
			updateScreen(0);
			break;
		case ITEM_ENABLE:
			enableGroup(groupInLine(n, GROUPS_OF(s)));
			showBreakpoints();
			updateScreen(0);
			break;
		case ITEM_DISABLE:
			disableGroup(groupInLine(n, GROUPS_OF(s)));
			showBreakpoints();
			updateScreen(0);
			break;
		}
		return GO_TO(key);
	default:
		break;
	case DE_CLOSED:
		changeOfKind(frontWindow, W_BREAKPOINTS);
	}
	return 0;
}

int far countGroups(list *groups)
{
	return listCount(groups);
}

/* puts the breakpoint with that number behind the text in spelledName. 0 when the line is full: it ends with "..." then */
int far addMember(int number)
{
	char text[82];

	breakpointText(text, breakpointNumbered(number));
	if (strlen(spelledName) < GROUP_WIDTH - 6) {
		int length;

		strcat(spelledName, blankText);
		strncat(spelledName, text, GROUP_WIDTH - (length = strlen(spelledName)) - 3);
		if (length + strlen(text) == strlen(spelledName))
			return 1;
	}
	strcat(spelledName, "...");
	return 0;
}

/* a line of the list: the number of the group, and its breakpoints */
char * far groupLine(int n, list *groups)
{
	breakGroup *g = listItem(groups, n);

	if (g) {
		sprintf(spelledName, "%d", g->number);
		forEach(g->members, (visitor)addMember, 0);
	} else
		spelledName[0] = 0;
	return spelledName;
}

void far askGroups(void)
{
	listSource source;
	list *groups = groupsOfBreakpoints();

	source.text = (lineText)groupLine;
	source.count = (lineCounter)countGroups;
	source.colour = 0;
	source.context = groups;
	source.key = 0;
	runDialogBox(&groupsDialog, (dialogHandler)groupsHandler, &source);
	disposeGroups(GROUPS_OF(&source));
}
