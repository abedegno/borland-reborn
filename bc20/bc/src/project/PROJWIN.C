/* target: ovr170 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 41 at 0000 */
/* opts in 3.0: -y */
/* PROJWIN.C: the project window: the list of the project's files, the keys in it, and the commands of the Project menu for these files with
   their dialogs, which are in PROJDLG.C and FILEDLG.C.

   A line of the window is a file, by its number from 1 on; the functions of PROJITEM.C count from 0. One more line behind the last file
   is empty: the bar can stand there, and Add item puts the new file in its place.

   nthShownItem() leaves the hidden files out, but the commands take the line as the number of the file: with a hidden file above it that would be
   another one (only read; nothing is known that sets ITEM_HIDDEN).

   The records of the dialogs are in overlays, so each use of one goes through farAddress(). An address holds only until the next call that
   loads an overlay or takes memory. */
#include <dos.h>
#include "VERSION.H"
#include "RTL.H"
#include "HEAPPOOL.H"
#include "HANDLES.H"
#include "FILENAME.H"
#include "FILES.H"
#include "IDETEXT.H"
#include "IDEWIN.H"
#include "SCREEN.H"
#include "KEYS.H"
#include "HELPNUMS.H"
#include "LISTKEY.H"
#include "MENUS.H"
#include "ENABLE.H"
#include "IDEMAIN.H"
#include "EDITOR.H"
#include "SAVEDWIN.H"
#include "SHORTNAM.H"
#include "PROJDATE.H"
#include "PROJECT.H"
#include "TRANSFER.H"
#include "NOTICE.H"
#include "TEXTS.H"
#include "DIALOG.H"
#include "DIALOGS.H"
#include "FILEBOX.H"
#include "DLGVARS.H"
#include "DLGFUNCS.H"
#include "MENUCMDS.H"
#include "PROJWIN.H"
#include "SCRCOLRS.H"
#include "EDBUFFER.H"
#include "BUILD.H"
#include "PROJFILE.H"
#include "MAINLOOP.H"

#define MOST_FILES	130
#ifdef BC30
#define TEXT_WIDTH	78
#else
#define TEXT_WIDTH	77		/* of the longest line, projectHeading */
#endif
#define SLIDER_RANGE	0x100		/* of the lower scroll bar */
#define BIT(n)		(1L << (n))
#ifdef BC30
#define COMMANDS_FOR_ITEM	(BIT(CB_DELETE_ITEM) | BIT(CB_INCLUDES) | BIT(CB_COMPILE))
#endif

#define NAME_IN_TITLE	(projectTitleStart + 9)
extern control far *theControl;			/* the one that gets the keys, in the dialog that runs */

int firstShown = 1;				/* the file on the first line of the window */

int addingAnotherFile;				/* the dialog Add item was closed only to take a file, and opens again as it was: */
int fileListOffset, filesListLine;		/* its list of files */
char overlayItem;				/* the boxes of the local options */
int windowHasKeys;				/* visitProject() is at work */
int itemTranslatorNumber;			/* line in the list of translators, 0 is the compiler */
char itemExcludeFromLink;
char itemExcludeDebugInfo;
char projectTitle[24];				/* match: PROJWIN.H declares it far, so BCC loads its segment each time */
int includesList;				/* place of the list that the dialog Include files shows */
int projectWidth;
button far *usualButton;			/* in Add item: the one that Enter presses */
#ifndef TC101
int usualOutput;				/* the output path in the dialog is the one that the IDE would take itself */
#endif
int projectLeftColumn;				/* the characters scrolled out on the left */
int projectCurrentLine;				/* the line with the bar */
int chosenInclude;				/* line in the dialog Include files, or -1 */
#ifdef BC30
static char far addPattern[PATH_SIZE];		/* the pattern of the dialog Add item, with its directory */
#endif

/* the title of the window: its fixed start and the name of the project */
static void near makeTitle(void)
{
	struct window near *window;

	if ((window = topOfKind(PROJECT_WINDOW)) != NO_WINDOW) {
		splitName(projectName);
		STRING_APPEND(STRING_COPY(NAME_IN_TITLE, pathName), " ");
		STRING_COPY(projectTitle, projectTitleStart);
		padTitle(window, projectTitle);
	}
	else *projectTitle = 0;
}

#ifdef BC30
#define WIDTH_UNKNOWN	"%-4s"			/* of the last column */
#else
#define WIDTH_UNKNOWN	"%-8s"
#endif

/* LINE is a line of the window, from 0 on */
static void near drawItem(REGISTER_20 int line, int colour, REGISTER_20 int *leftColumn)
{
#ifdef TC101
	int length, shown;
	char name[PATH_SIZE];
	char text[80];
	struct projectFile file;
#else
	int length, shown;
	char name[84];
	char directory[70];
	char text[80];
	struct projectFile file;
#endif

	shown = *leftColumn;
	if (nthShownItem(&file, line + firstShown - 1) != -1) {
		STRING_COPY(name, file.name);
		splitName(name);
#ifdef TC101
		STRING_APPEND(STRING_COPY(name, pathName), pathSuffix);
		if ((length = STRING_LENGTH(pathDirectory)) != 0) pathDirectory[length - 1] = 0;
		else *(int *)pathDirectory = '.';
		if (file.codeSize != UNKNOWN)
			formatInto(text, " %-13s %-35s%8u%8lu%8lu", (char far *)name, (char far *)pathDirectory, file.lines, file.codeSize, file.dataSize);
		else formatInto(text, " %-13s %-39s%-8s%-8s%-8s", (char far *)name, (char far *)pathDirectory,
			(char far *)notKnown, (char far *)notKnown, (char far *)notKnown);
#else
		STRING_APPEND(STRING_COPY(directory, pathDrive), pathDirectory);
		STRING_APPEND(STRING_COPY(name, pathName), pathSuffix);
		if ((length = STRING_LENGTH(directory)) != 0) (directory - 1)[length] = 0;	/* match: listInclude() has it as directory[length - 1] */
		else *(int *)directory = '.';
		if (file.codeSize != UNKNOWN)
			formatInto(text, " %-13s %-35s%8u%8lu%8lu", (char far *)name, (char far *)directory, file.lines, file.codeSize, file.dataSize);
		else formatInto(text, " %-13s %-39s%-8s%-8s" WIDTH_UNKNOWN, (char far *)name, (char far *)directory,
			(char far *)notKnown, (char far *)notKnown, (char far *)notKnown);
#endif
	}
	else text[0] = 0;
	windowColours = windowKinds[PROJECT_WINDOW].colours;
	paintEntryLine(text, line + 2, colour, projectWidth, &shown);
}

#define LINES_IN(from, to)	((int)(OF(to, place.bottom) - OF(from, place.top)) - 2)
#ifdef BC30
#define COLUMNS_IN(from, to)	((int)(OF(to, place.right) - OF(from, place.left)) - 1)

/* moves the lines of the files by one; the heading stays */
static void scrollItems(int down)
{
	unsigned page;
	int lines;
	register struct window near *window;

	window = topOfKind(PROJECT_WINDOW);
	page = usePage(PAGE_OF(window));
	lines = OF(window, place.bottom) - OF(window, place.top) - 1;
	rollPart(2, lines, down);
	usePage(page);
}
#else
#define COLUMNS_IN(from, to)	((int)(OF(to, place.right) - OF(from, place.left)) - 2)
#endif

/* draws the window, and brings the line with the bar into it */
void showItemsList(REGISTER_20 struct window near *window)
{
	unsigned strips[4];
	int lines, count, last;
	unsigned page;
	int column;
	register int first;

	makeTitle();
	page = usePage(PAGE_OF(window));
	hideSides(window, 15, strips);
#ifdef BC30
	if (!frameMoving) {
#else
	if (windowHasKeys) {
#endif
		setTitle(OF(window, kind)->title, window == activeWindow ? projectColours[ACTIVE_TITLE] : projectColours[TITLE_COLOUR]);
		if (window == activeWindow) drawFrameIcons();
	}
#ifdef BC30
	lines = LINES_IN(window, window);
	projectWidth = COLUMNS_IN(window, window);
	count = countOfFiles() + 1;
#endif
	windowColours = windowKinds[PROJECT_WINDOW].colours;
	column = projectLeftColumn;
	paintEntryLine(projectHeading, 1, PLAIN, projectWidth, &column);
#ifndef BC30
	lines = LINES_IN(window, window);
	count = countOfFiles() + 1;
#endif
	if (projectCurrentLine > count) projectCurrentLine = count;
	if (projectCurrentLine < 1) projectCurrentLine = 1;
	if (projectCurrentLine < firstShown) firstShown = projectCurrentLine;
	else if (firstShown < 1) firstShown = 1;
	if ((first = projectCurrentLine - lines + 1) > firstShown) firstShown = first;
	if (lines >= count) firstShown = 1;
	else {
		last = count - lines + 1;
		if (last < firstShown) firstShown = last;
	}
	for (first = 0; first < lines; first++)
		drawItem(first, first + firstShown == projectCurrentLine ? windowHasKeys ? SELECTED_ACTIVE : SELECTED : PLAIN, &projectLeftColumn);
	uncoverSides(strips);
	usePage(page);
}

/* after a change of the project: draws the window, or closes it when there is no project any more */
void showProjectAgain(void)
{
	register struct window near *window;

	if ((window = topOfKind(PROJECT_WINDOW)) != NO_WINDOW)
		if (defaultProject) endOneWindow(window);
		else showItemsList(window);
}

/* ---- Project|Project notes */

/* gives the notes an editor window when they have none. In 3.0 the editor goes on when they have one */
int commandNotes(void)
{
	unsigned page;
#ifdef BC30
	int i;
	register struct window near *window;
#endif

	EDITED_WINDOW = projectNotes;
	if (EDITOR_RECORD(projectNotes)->page == HAS_NO_WINDOW) {
		makeInactive(activeWindow);
		specialText = SAVED_NOTES;
		page = putOnScreen(addWindow(EDITOR_WINDOW));
		EDITOR_RECORD(projectNotes)->page = page;
		showKeptState(projectNotes);
		specialText = 0;
		showLastWindow();
		OF(activeWindow, editor) = EDITED_WINDOW;
		redrawUppermost(projectNotes);
	}
#ifdef BC30
	else
		for (i = 0, window = 0; i < windowCount; i++, window++)
			if (OF(window, editor) == projectNotes) return OF(window, kind)->part;
#endif
	return DONE;
}

/* ---- Project|Local options: for the file with the bar */
#define FAR(type, record)	((type far *)farAddress(&(record)))

#ifdef TC101
/* fills the dialog from the file, and takes the new options, translator and flags from it */
int commandOptionsOfItem(void)
{
	struct projectFile file;
	char usual[200];
	int number;

	if (countOfFiles() - 1 >= projectCurrentLine - 1) {
		loadItemByNumber(&file, projectCurrentLine - 1);
		FAR(caption, itemNameTitle)->text = file.name;
		FAR(caption, itemNameTitle)->width = STRING_LENGTH(file.name) + 1;
		if (file.output[0] == 0) {
			splitName(file.name);
			outputName(file.output, pathName, objectExtension);
		}
		overlayItem = (file.flags & ITEM_OVERLAY) != 0;
		itemExcludeFromLink = (file.flags & NOT_LINKED) != 0;
		itemExcludeDebugInfo = (file.flags & NO_DEBUG_INFO) != 0;

		FAR(inputField, outputPathField)->text = file.output;
		FAR(inputField, outputPathField)->size = sizeof(file.output) - 1;
		FAR(inputField, commandLineOptionsField)->text = file.options;
		FAR(inputField, commandLineOptionsField)->size = sizeof(file.options) - 1;

		FAR(listBox, projectFileTranslatorsList)->pane.count = howManyTranslators() + 1;
		if ((number = numberByTitle(file.translator)) != NOT_THERE) {
			FAR(listBox, projectFileTranslatorsList)->pane.current = number + 2;
			if (!(file.flags & OWN_OPTIONS)) copyTranslatorsOptions(number, file.options);
		}
		else FAR(listBox, projectFileTranslatorsList)->pane.current = 1;

		if (showDialog(&localOptionsDialog) != ANSWER_LEFT) {
			if (itemTranslatorNumber > 0) {
				copyTranslatorsTitle(itemTranslatorNumber - 1, file.translator);
				copyTranslatorsOptions(itemTranslatorNumber - 1, usual);
				if (STRING_COMPARE(file.options, usual)) file.flags |= OWN_OPTIONS;
				else {
					file.options[0] = 0;
					file.flags &= ~OWN_OPTIONS;
				}
			}
			else {
				file.translator[0] = 0;
				file.output[0] = 0;
				if (file.options[0]) file.flags |= OWN_OPTIONS;
			}
			if (overlayItem) file.flags |= ITEM_OVERLAY;
			else file.flags &= ~ITEM_OVERLAY;
			if (itemExcludeFromLink) file.flags |= NOT_LINKED;
			else file.flags &= ~NOT_LINKED;
			if (itemExcludeDebugInfo) file.flags |= NO_DEBUG_INFO;
			else file.flags &= ~NO_DEBUG_INFO;
			updateItem(&file, projectCurrentLine - 1, SET_TEXTS | SET_FLAGS);
		}
	}
	return DONE;
}
#else
/* fills the dialog from the file, and takes the new options, translator, output and flags from it. A file that nothing is made of (.DEF, .OBJ,
   .LIB, .RES) has the options, the translators and the output path grey */
int commandOptionsOfItem(void)
{
	inputField far *field;
#ifdef BC30
	unsigned count;
#endif
	struct projectFile file;
	char usual[200];
	register int notMade, number;

#ifdef BC30
	if ((count = countOfFiles()) == 0 || projectCurrentLine > count) return DONE;
	{
#else
	if (countOfFiles() - 1 >= projectCurrentLine - 1) {
#endif
		loadItemByNumber(&file, projectCurrentLine - 1);
		splitName(file.name);
		if (!compareTexts(pathSuffix, definitionExtension) || !compareTexts(pathSuffix, objectExtension)
			|| !compareTexts(pathSuffix, libraryExtension) || !compareTexts(pathSuffix, compiledResourceExtension)) notMade = 1;
		else notMade = 0;
		FAR(caption, itemNameTitle)->text = file.name;
		FAR(caption, itemNameTitle)->width = STRING_LENGTH(file.name) + 1;
		overlayItem = (file.flags & ITEM_OVERLAY) != 0;
		itemExcludeFromLink = (file.flags & NOT_LINKED) != 0;
		itemExcludeDebugInfo = (file.flags & NO_DEBUG_INFO) != 0;

		field = farAddress(&commandLineOptionsField);
		field->text = file.options;
		field->size = sizeof(file.options) - 1;
		if (notMade) field->head.state = CS_GREY;
		else field->head.state = 0;

		FAR(listBox, projectFileTranslatorsList)->pane.count = howManyTranslators() + 1;
		if ((number = numberByTitle(file.translator)) != NOT_THERE) {
			FAR(listBox, projectFileTranslatorsList)->pane.current = number + 2;
			if (!(file.flags & OWN_OPTIONS)) copyTranslatorsOptions(number, file.options);
		}
		else FAR(listBox, projectFileTranslatorsList)->pane.current = 1;
		if (notMade) FAR(listBox, projectFileTranslatorsList)->pane.state = CS_GREY;
		else FAR(listBox, projectFileTranslatorsList)->pane.state = 0;

		if (notMade) {
			field = farAddress(&outputPathField);
			field->text = file.name;
			field->size = STRING_LENGTH(file.name);
			field->head.state = CS_GREY;
		}
		else {
			usualOutput = file.output[0] == 0;
			if (usualOutput)
				if (STRING_COMPARE(file.translator, "R~esource Compiler")) outputName(file.output, pathName, objectExtension);
				else outputName(file.output, pathName, compiledResourceExtension);
			field = farAddress(&outputPathField);
			field->text = file.output;
			field->size = sizeof(file.output) - 1;
			field->head.state = 0;
		}

		if (showDialog(&localOptionsDialog) != ANSWER_LEFT) {
			if (usualOutput) file.output[0] = 0;
			if (itemTranslatorNumber > 0) {
				copyTranslatorsTitle(itemTranslatorNumber - 1, file.translator);
				copyTranslatorsOptions(itemTranslatorNumber - 1, usual);
				if (STRING_COMPARE(file.options, usual)) file.flags |= OWN_OPTIONS;
				else {
					file.options[0] = 0;
					file.flags &= ~OWN_OPTIONS;
				}
			}
			else {
				file.translator[0] = 0;
				if (file.options[0]) file.flags |= OWN_OPTIONS;
			}
			if (overlayItem) file.flags |= ITEM_OVERLAY;
			else file.flags &= ~ITEM_OVERLAY;
			if (itemExcludeFromLink) file.flags |= NOT_LINKED;
			else file.flags &= ~NOT_LINKED;
			if (itemExcludeDebugInfo) file.flags |= NO_DEBUG_INFO;
			else file.flags &= ~NO_DEBUG_INFO;
			updateItem(&file, projectCurrentLine - 1, SET_TEXTS | SET_FLAGS);
		}
	}
	return DONE;
}
#endif

/* draws FIELD of this dialog while the keys belong to LIST of it */
#define DRAW_FIELD(field) \
	usePage(PAGE_OF(FAR(dialog, localOptionsDialog)->record)); \
	window = activeWindow; \
	activeWindow = FAR(dialog, localOptionsDialog)->record; \
	displayInputField(&(field), CD_NORMAL); \
	activeWindow = window; \
	usePage(PAGE_OF(((listBox far *)farAddress(list))->pane.record))

/* The user has gone from translator OLD to CHOSEN: the field with the options gets those of CHOSEN, but options that the user has typed stay.
   0 is the compiler */
void switchOptionsShown(void far *list, register int chosen, REGISTER_20 int old)
{
	char far *options;
	struct window near *window;
	char usual[200];

	options = FAR(inputField, commandLineOptionsField)->text;
	if (old || *options == 0) {
		if (!old && chosen) copyTranslatorsOptions(chosen - 1, options);
		else {
			copyTranslatorsOptions(old - 1, usual);
			if (!STRING_COMPARE(options, usual))
				if (chosen) copyTranslatorsOptions(chosen - 1, options);
				else *options = 0;
		}
		DRAW_FIELD(commandLineOptionsField);
	}
}

#ifndef TC101
/* the name of the file with .OBJ, or .RES when it goes through the resource compiler */
static void near usualOutputName(register char *to)
{
	char *extension;
	char title[40];
	register int line;

	line = FAR(listBox, projectFileTranslatorsList)->pane.current;
	if (line > 1) {
		copyTranslatorsTitle(line - 2, title);
		extension = compareTexts(title, "R~esource Compiler") ? objectExtension : compiledResourceExtension;
	}
	else extension = objectExtension;
	STRING_COPY(to, FAR(caption, itemNameTitle)->text);
	splitName(to);
	outputName(to, pathName, extension);
}

/* puts the usual name into the field Output path and draws it */
static void near showUsualOutput(void far *list)
{
	struct window near *window;
	char name[PATH_SIZE];

	usualOutputName(name);
	STRING_COPY(FAR(inputField, outputPathField)->text, name);
	DRAW_FIELD(outputPathField);
}
#endif

/* draws a line of the list of translators; line 1 is the compiler. When the bar comes to the line, the options and the usual output follow it */
void drawProjectTranslators(void far *list, register int line, REGISTER_20 int event)
{
	int old;
	char title[40];

	if (event & (CD_ACTIVE | CD_SECOND)) {
		old = itemTranslatorNumber;
		itemTranslatorNumber = line - 1;
		switchOptionsShown(list, itemTranslatorNumber, old);
#ifndef TC101
		if (usualOutput) showUsualOutput(list);
#endif
	}
	if (line - 1 == 0) STRING_COPY(title, OVR_ENSURE_IMAGE_LOADED(compilerTitle));
	else copyTranslatorsTitle(line - 2, title);
	displayListText(list, title, line, event);
}

#ifndef TC101
/* when the user leaves the field Output path: it must have a name and an extension. An empty field gets the usual name */
int checkOutput(void far *field, register int key, int event)
{
	char name[PATH_SIZE], usual[PATH_SIZE];

	if (event & CD_END) {
		STRING_COPY(name, ((inputField far *)farAddress(field))->text);
		usualOutputName(usual);
		if (name[0]) {
			usualOutput = compareTexts(usual, name) == 0;
			if (!usualOutput) {
				splitName(name);
				if (pathName[0] == 0 || pathSuffix[0] == 0) {
					showFatal(illegalFileName, name);
					return 0;
				}
			}
		}
		else {
			usualOutput = 1;
			STRING_COPY(FAR(inputField, outputPathField)->text, usual);
		}
	}
	return key;
}
#endif

/* ---- Project|Add item */

/* puts a file into the project, before the line with the bar; NAME then has the name of what is made of it. 0: the project is full.
   3.0 leaves NAME as it is and gives 1 always */
#ifdef BC30
static int near addFile(char *from)
{
	long now;
	struct projectFile file;
	char name[PATH_SIZE];

	STRING_COPY(name, from);
#else
static int near addFile(REGISTER_20 char *name)
{
	long now;
	struct projectFile file;

	if (countOfFiles() > MOST_FILES) {
#ifdef TC101
		showFatal("Can't add any more files to project", 0L);
#else
		showFatal(projectFull, 0L);
#endif
		return 0;
	}
#endif
	RTL_MEMSET(&file, 0, sizeof(file));
	file.codeSize = UNKNOWN;
	file.dataSize = UNKNOWN;
	file.lines = 0;
	STRING_COPY(file.name, name);
	newWindowState(&file.window);
	splitName(name);
#ifdef TC101
	outputName(name, pathName, objectExtension);
#else
	if (!STRING_COMPARE(pathSuffix, libraryExtension) || !STRING_COMPARE(pathSuffix, objectExtension)
	 || !STRING_COMPARE(pathSuffix, definitionExtension) || !STRING_COMPARE(pathSuffix, compiledResourceExtension)) fullPath(name, name);
	else if (!STRING_COMPARE(pathSuffix, assemblerExtension)) {
		outputName(name, pathName, objectExtension);
		STRING_COPY(file.translator, "~Turbo Assembler");
	}
	else if (!STRING_COMPARE(pathSuffix, resourceExtension)) {
		outputName(name, pathName, compiledResourceExtension);
		STRING_COPY(file.translator, "R~esource Compiler");
		file.flags |= NOT_LINKED;
	}
	else outputName(name, pathName, objectExtension);
#endif
	readObjectFile(name, &file.dependencies);
	updateItem(&file, projectCurrentLine - 1 >= 0 ? projectCurrentLine - 1 : (projectCurrentLine = fileListSize() + 1),
		SET_TEXTS | SET_FLAGS | SET_DEPENDENCIES);
	now = timeNow();
	((projectDate far *)farAddress(&projectChanged))->when = now;
	return 1;
}

/* ---- Project|Include files */

/* A line without a name would show what DIRECTORY has by chance, but the list asks only for lines that have one (read, not run) */
void listInclude(void far *list, REGISTER_20 int line, int event)
{
#ifdef TC101
	char text[80], name[PATH_SIZE];
#else
	char text[80], directory[70], name[PATH_SIZE];
#endif
	register int length;

	text[0] = 0;
	if (includesList > 0) {
		length = nthFileOfList(includesList, line, name);
		if (event & (CD_ACTIVE | CD_SECOND)) chosenInclude = length > 0 ? line : -1;
		if (name[0]) {
			splitName(name);
#ifdef TC101
			STRING_APPEND(STRING_COPY(name, pathName), pathSuffix);
			if ((length = STRING_LENGTH(pathDirectory)) != 0) pathDirectory[length - 1] = 0;
			else {
				pathDirectory[0] = '.';
				pathDirectory[1] = 0;
			}
		}
		formatInto(text, "%-21s %-20s", (char far *)name, (char far *)pathDirectory, 0, 0, 0);	/* the format has no use for the zeros */
#else
			STRING_APPEND(STRING_COPY(directory, pathDrive), pathDirectory);
			STRING_APPEND(STRING_COPY(name, pathName), pathSuffix);
			if ((length = STRING_LENGTH(directory)) != 0) directory[length - 1] = 0;
			else {
				directory[0] = '.';
				directory[1] = 0;
			}
		}
		formatInto(text, "%-20s%-22s", (char far *)name, (char far *)directory, 0, 0, 0);	/* the format has no use for the zeros */
#endif
	}
	displayListText(list, text, line, event);
}

/* ---- Window|Project */

/* brings the project window to the front, or opens it */
int commandProjectItems(void)
{
	if (kindIsOpen(PROJECT_WINDOW)) putWindowOnTop(topOfKind(PROJECT_WINDOW));
	else {
		projectCurrentLine = firstShown = 1;
		projectLeftColumn = 0;
		makeNewWindow(PROJECT_WINDOW);
		showPage(1);
	}
	return DONE;
}

/* ---- the dialog Add item */

/* what the dialog begins with: the name or pattern that was typed last, or all files with the usual extension. In 3.0 gives 1 when the typed
   one has a drive or a directory */
#ifdef BC30
static int near firstPattern(char *to)
{
	if (FAR(inputField, addItemNameField)->historyTexts) {
		fetchHistoryItem(to, &addItemNameField, blockSize(FAR(inputField, addItemNameField)->historyStarts) / sizeof(int) - 1);
		if (splitName(to) & (HAS_DRIVE | HAS_DIRECTORY)) return 1;
	}
	else {
		formatInto(to, "*%s", (char far *)dottedExtension);
		return _AX = 0;		/* match: a plain 0 is joined with the one below */
	}
	return 0;
}
#else
static void near firstPattern(REGISTER_20 char *to)
{
	if (FAR(inputField, addItemNameField)->historyTexts)
		fetchHistoryItem(to, &addItemNameField, blockSize(FAR(inputField, addItemNameField)->historyStarts) / sizeof(int) - 1);
	else formatInto(to, "*%s", (char far *)dottedExtension);
}
#endif

/* the dialog has a control that draws nothing: with this function it takes back what pressedAddButton() has kept */
void startAddDialog(void far *control, int event)
{
	listBox far *list;
	dialog far *box;

	if (addingAnotherFile) {
		box = farAddress(&addItemDialog);
		theControl = box->keptControl;
		currentIndex = box->keptIndex;
		box->marked = usualButton;
		list = farAddress(&filesList);
		list->pane.top = fileListOffset;
		list->pane.current = filesListLine;
	}
	addingAnotherFile = 0;
}

/* the button Add: keeps where the dialog is and which control and line of the list have the keys, for startAddDialog(), and closes the
   dialog with the file as OK does */
int pressedAddButton(void)
{
	listBox far *list;
	dialog far *box;
	register struct window near *window;

	box = farAddress(&addItemDialog);
	window = box->record;
	box->window.place.left = OF(window, place.left);
	box->window.place.top = OF(window, place.top);
	box->window.place.right = OF(window, place.right);
	box->window.place.bottom = OF(window, place.bottom);
	box->keptControl = theControl;
	box->keptIndex = currentIndex;
	usualButton = box->marked;
	addingAnotherFile = 1;
	list = farAddress(&filesList);
	fileListOffset = list->pane.top;
	filesListLine = list->pane.current;
	return pressedOkWithFile();
}

/* when the dialog closes for good, the next one is in the middle of the screen again */
int leaveAddItem(register int answer)
{
	dialog far *box;

	if (answer == ANSWER_LEFT || answer == -1) {		/* match: two tests of the same number; perhaps Cancel and Esc had names of their own */
		box = farAddress(&addItemDialog);
		box->window.place.left = CENTRED;
		box->window.place.top = CENTRED;
		addingAnotherFile = 0;
	}
	return answer;
}

/* the dialog opens again after each file that it has given, until the user leaves it or the project is full */
#ifdef BC30
int commandAddItem(void)
{
	register struct window near *window;
	int lines, ownDirectory, before, after;
	register int answer;
	char name[PATH_SIZE];

	answer = ANSWER_OK;
	STRING_COPY(name, addPattern);
	do {
		STRING_COPY(addPattern, name);
		ownDirectory = firstPattern(name);
		splitName(addPattern);
		if (ownDirectory) pathDrive[0] = pathDirectory[0] = 0;
		joinInto(addPattern, pathDrive, pathDirectory, "*", dottedExtension);
		if (answer == ANSWER_OK) {
			if ((answer = runFileDialog(name, name, addPattern, &addItemDialog)) == ANSWER_OK) {
				before = countOfFiles();
				if (!addFile(name)) break;
				after = countOfFiles();
				if (before != after) {
					projectCurrentLine++;
					window = topOfKind(PROJECT_WINDOW);
					lines = LINES_IN(window, window);
					projectWidth = COLUMNS_IN(window, window);
					if (firstShown + lines <= projectCurrentLine) firstShown = projectCurrentLine - lines + 1;
					showItemsList(topOfKind(PROJECT_WINDOW));
					changeSliderDown(activeWindow, partAt(1, after, projectCurrentLine));
				}
			}
		}
	} while (answer == ANSWER_OK);
	return DONE;
}
#else
int commandAddItem(void)
{
	REGISTER_20 struct window near *window;
	int before;
	register int lines;
	REGISTER_101 int after;
	char name[PATH_SIZE];

	while ((firstPattern(name), runFileDialog(name, name, dottedExtension, &addItemDialog)) == ANSWER_OK) {
		before = countOfFiles();
		if (!addFile(name)) break;
		after = countOfFiles();
		if (before != after) {
			projectCurrentLine++;
			window = topOfKind(PROJECT_WINDOW);
			lines = LINES_IN(window, window);
			if (firstShown + lines <= projectCurrentLine) firstShown = projectCurrentLine - lines + 1;
			showItemsList(topOfKind(PROJECT_WINDOW));
			changeSliderDown(activeWindow, partAt(1, after, projectCurrentLine));
		}
	}
	return DONE;
}
#endif

/* ---- Project|Delete item: the file with the bar */
int commandDeleteItem(void)
{
	int count;

	if ((count = countOfFiles()) != 0 && projectCurrentLine - 1 <= count) takeOutAFile(projectCurrentLine - 1);
	showItemsList(topOfKind(PROJECT_WINDOW));
	return DONE;
}

/* the files that file ITEM includes; the one that the user chooses goes into an editor window. Gives its answer, or DONE */
static int near showIncludesOf(REGISTER_20 int item)
{
	REGISTER_101 int count;
	struct projectFile file;
	char name[PATH_SIZE];

#ifdef TC101
	if (item == -1) showFatal("No include file information available", 0L);
#elif defined(BC30)
	if (item == -1 || nthShownItem(&file, item) == -1 || (includesList = file.dependencies) == 0) showFatal(noIncludeInformation, 0L);
	else if ((count = countListFiles(includesList) - 1) == 0) showFatal(noIncludeFiles, 0L);
	else {
		FAR(listBox, includeFilesList)->pane.count = count;
		FAR(caption, sourceNameTitle)->text = file.name;
		FAR(caption, sourceNameTitle)->width = STRING_LENGTH(file.name) + 1;
		if (showDialog(&includesDialog) == ANSWER_OK) {
			nthFileOfList(includesList, chosenInclude, name);
			return openEditor(name, 1);
		}
	}
	return DONE;
}
#else
	if (item == -1) showFatal(noIncludeInformation, 0L);
#endif
#ifndef BC30
	else if (nthShownItem(&file, item) != -1) {
		includesList = file.dependencies;
		if (includesList) {
#ifdef TC101
			count = countListFiles(includesList) - 1;
			FAR(listBox, includeFilesList)->pane.count = count;
			FAR(caption, sourceNameTitle)->text = file.name;
			FAR(caption, sourceNameTitle)->width = STRING_LENGTH(file.name) + 1;
			if (showDialog(&includesDialog) == ANSWER_OK) {
				nthFileOfList(includesList, chosenInclude, name);
				return openEditor(name, 1);
			}
#else
			if ((count = countListFiles(includesList) - 1) == 0) showFatal(noIncludeFiles, 0L);
			else {
				FAR(listBox, includeFilesList)->pane.count = count;
				FAR(caption, sourceNameTitle)->text = file.name;
				FAR(caption, sourceNameTitle)->width = STRING_LENGTH(file.name) + 1;
				if (showDialog(&includesDialog) == ANSWER_OK) {
					nthFileOfList(includesList, chosenInclude, name);
					return openEditor(name, 1);
				}
			}
#endif
		}
	}
	return DONE;
}
#endif

/* for the file in the current editor window, or for the one with the bar */
int commandShowIncludes(void)
{
	return showIncludesOf(OF(activeWindow, editor) ? ITEM_NUMBER(whichFile(OF(activeWindow, editor))) : projectCurrentLine - 1);
}

#ifdef BC30
/* for the command Compile: the name of the file with the bar, or "" */
char *fileWithBar(void)
{
	struct projectFile file;

	if (projectCurrentLine && nthShownItem(&file, projectCurrentLine - 1) != -1) STRING_COPY(itemFile, file.name);
	else itemFile[0] = 0;
	return itemFile;
}
#endif

/* ---- the window has the keyboard until the user leaves it. Gives the key that did it, or PART_EDITOR: a file was opened in an editor window */
#define DRAW_BAR(colour)	drawItem(projectCurrentLine - firstShown, colour, &projectLeftColumn)

int visitProject(void)
{
	register int key;
#ifdef BC30
	int first, lines, count, moved;
	register int oldLine;
#else
	REGISTER_20 int first;
	int lines, count;
	REGISTER_101 int oldLine;
#endif
	int oldFirst, oldLeft;
	struct projectFile file;
	char name[PATH_SIZE];

	first = 1;
	lines = LINES_IN(activeWindow, topOfKind(PROJECT_WINDOW));
	projectWidth = COLUMNS_IN(activeWindow, topOfKind(PROJECT_WINDOW));
again:
	DRAW_BAR(SELECTED_ACTIVE);
	for (;;) {
		windowHasKeys = 1;
		oldLine = projectCurrentLine;
		oldFirst = firstShown;
		oldLeft = projectLeftColumn;
		statusText = projectStatus;
		refreshStatus(-1);
#ifdef BC30
		count = countOfFiles();
		enableCommands(COMMANDS_FOR_ITEM, projectCurrentLine > count ? 1 : 0);
		helpNumber = HC_PROJECT_WINDOW;
#else
		enableCommands(BIT(CB_DELETE_ITEM) | BIT(CB_INCLUDES), countOfFiles() < projectCurrentLine ? 1 : 0);
		helpNumber = HC_PROJECT_WINDOW;
		count = countOfFiles();
#endif
		if ((key = listKey(count + 1, lines, projectWidth, &projectLeftColumn, &projectCurrentLine, &firstShown, SLIDER_RANGE, 1, 1, first)) >= SK_NONE) {
			first = 0;
			if (key == SK_INS) {
				int left;

				commandAddItem();
				DRAW_BAR(SELECTED_ACTIVE);
				enableCommands(BIT(CB_MAKE), !(left = countOfFiles()));
				enableCommands(BIT(CB_RUN), !left);
				continue;
			}
			if (key == SK_DEL) {
				int left;		/* match: each block has its own */

				commandDeleteItem();
				DRAW_BAR(SELECTED_ACTIVE);
				enableCommands(BIT(CB_MAKE), !(left = countOfFiles()));
				enableCommands(BIT(CB_RUN), !left);
				continue;
			}
			if (key == SK_CTRL_O || key == SK_NONE && (char)lastKey->key == 'O' - '@') {
				commandOptionsOfItem();
				continue;
			}
			if (key == SK_SPACE || key == SK_NONE && (char)lastKey->key == ' ') {
				DRAW_BAR(SELECTED);
				if ((key = commandShowIncludes()) != PART_EDITOR) goto again;
				break;
			}
			first = 0;			/* match: a second time */
			if (oldFirst != firstShown || oldLeft != projectLeftColumn) {
				if ((unsigned)(projectWidth + projectLeftColumn) >= TEXT_WIDTH) projectLeftColumn = TEXT_WIDTH - projectWidth;
#ifdef BC30
				moved = oldFirst - firstShown;
				if (moved == 1 || moved == -1) {
					scrollItems(oldFirst > firstShown ? 1 : 0);
					drawItem(oldLine - firstShown, PLAIN, &projectLeftColumn);
				}
				else
#endif
				showItemsList(topOfKind(PROJECT_WINDOW));
				DRAW_BAR(SELECTED_ACTIVE);
				changeAcrossSlider(activeWindow, partAt(0, SLIDER_RANGE, projectLeftColumn));
			}
			else if (oldLine != projectCurrentLine) {
				if (projectCurrentLine >= firstShown) {
					drawItem(oldLine - firstShown, PLAIN, &projectLeftColumn);
					DRAW_BAR(SELECTED_ACTIVE);
				}
				else projectCurrentLine = oldLine;
			}
			if (key != SK_ENTER) continue;
			if (nthShownItem(&file, projectCurrentLine - 1) == -1) continue;
			STRING_COPY(name, file.name);
			DRAW_BAR(SELECTED);
			key = openEditor(name, 1);
		}
		else DRAW_BAR(count > 0 ? SELECTED : PLAIN);
		break;
	}
	windowHasKeys = 0;
	return key;
}
