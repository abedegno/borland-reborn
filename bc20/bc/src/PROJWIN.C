/* target: ovr170 */
/* opts: -mm -p -Y -O -Z -d -y */
/* PROJWIN.C: the project window: the list of the project's files, the keys in it, and the commands of the Project menu for these files with
   their dialogs, which are in PROJDLG.C and FILEDLG.C.

   A line of the window is a file, by its number from 1 on; the functions of PROJITEM.C count from 0. One more line behind the last file
   is empty: the bar can stand there, and Add item puts the new file in its place.

   nthShownItem() leaves the hidden files out, but the commands take the line as the number of the file: with a hidden file above it that would be
   another one (only read; nothing is known that sets ITEM_HIDDEN).

   The records of the dialogs are in overlays, so each use of one goes through farAddress(). An address holds only until the next call that
   loads an overlay or takes memory. */
#include <dos.h>
#include "RTL.H"
#include "HEAPPOOL.H"
#include "HANDLES.H"
#include "FILENAME.H"
#include "FILES.H"
#include "IDETEXT.H"
#include "IDEWIN.H"
#include "SCREEN.H"
#include "KEYS.H"
#include "LISTKEY.H"
#include "MENUS.H"
#include "COMMANDS.H"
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
#include "PROJWIN.H"

/* the colour of a line */
#define PLAIN		0
#define SELECTED	1
#define SELECTED_ACTIVE	2		/* the window has the keyboard */

#define MOST_FILES	130
#define TEXT_WIDTH	77		/* of the longest line, projectHeading */
#define SLIDER_RANGE	0x100		/* of the lower scroll bar */
#define HC_IN_PROJECT	14		/* the page of the help */
#define BIT(n)		(1L << (n))

extern char projectHeading[];			/* DS:0C44: over the columns */
extern char projectTitleStart[];		/* DS:0C8F: "Project: ", and room for a name of 12 letters */
#define NAME_IN_TITLE	(projectTitleStart + 9)
extern char notKnown[];				/* DS:0CA7: " n/a" */
extern char assemblerExtension[];		/* DS:0CDF: ".ASM" */
extern char dottedExtension[];			/* DS:220E: the point, and defaultExtension */
extern char projectColours[];			/* DS:148E */
extern control far *theControl;			/* DS:9274: the one that gets the keys, in the dialog that runs */

extern long timeNow(void);					/* 118C:0103: as DOS has it for a file */
extern void outputName(char *to, char *name, char *extension);	/* 0074:01DC */
extern int openEditor(char *name, int newWindow);		/* 1219:0760 */
extern void paintNotes(windowHandle window);			/* 11F4:2A0D */

int firstShown = 1;				/* the file on the first line of the window */

int addingAnotherItem;				/* the dialog Add item was closed only to take a file, and opens again as it was: */
int filesListTop, filesListLine;		/* its list of files */
char overlayItem;				/* the boxes of the local options */
int windowHasKeys;				/* visitProject() is at work */
int itemTranslatorNumber;			/* line in the list of translators, 0 is the compiler */
char itemExcludeFromLink;
char itemExcludeDebugInfo;
char projectTitle[24];				/* match: PROJWIN.H declares it far, so BCC loads its segment each time */
int includesList;				/* place of the list that the dialog Include files shows */
int projectWidth;
button far *usualButton;			/* in Add item: the one that Enter presses */
int usualOutput;				/* the output path in the dialog is the one that the IDE would take itself */
int projectLeftColumn;				/* the characters scrolled out on the left */
int projectCurrentLine;				/* the line with the bar */
int chosenInclude;				/* line in the dialog Include files, or -1 */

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

/* LINE is a line of the window, from 0 on */
static void near drawItem(register int line, int colour, register int *leftColumn)
{
	int length, shown;
	char name[84];
	char directory[70];
	char text[80];
	struct projectFile file;

	shown = *leftColumn;
	if (nthShownItem(&file, line + firstShown - 1) != -1) {
		STRING_COPY(name, file.name);
		splitName(name);
		STRING_APPEND(STRING_COPY(directory, pathDrive), pathDirectory);
		STRING_APPEND(STRING_COPY(name, pathName), pathSuffix);
		if ((length = STRING_LENGTH(directory)) != 0) (directory - 1)[length] = 0;	/* match: listInclude() has it as directory[length - 1] */
		else *(int *)directory = '.';
		if (file.codeSize != UNKNOWN)
			formatInto(text, " %-13s %-35s%8u%8lu%8lu", (char far *)name, (char far *)directory, file.lines, file.codeSize, file.dataSize);
		else formatInto(text, " %-13s %-39s%-8s%-8s%-8s", (char far *)name, (char far *)directory,
			(char far *)notKnown, (char far *)notKnown, (char far *)notKnown);
	}
	else text[0] = 0;
	lineColours = windowKinds[PROJECT_WINDOW].colours;
	paintEntryLine(text, line + 2, colour, projectWidth, &shown);
}

#define LINES_IN(from, to)	((int)(OF(to, place.bottom) - OF(from, place.top)) - 2)
#define COLUMNS_IN(from, to)	((int)(OF(to, place.right) - OF(from, place.left)) - 2)

/* draws the window, and brings the line with the bar into it */
void showItemsList(register struct window near *window)
{
	unsigned strips[4];
	int lines, count, last;
	unsigned page;
	int column;
	register int first;

	makeTitle();
	page = usePage(PAGE_OF(window));
	hideSides(window, 15, strips);
	if (windowHasKeys) {
		setTitle(OF(window, kind)->title, window == activeWindow ? projectColours[ACTIVE_TITLE] : projectColours[TITLE_COLOUR]);
		if (window == activeWindow) drawFrameIcons();
	}
	lineColours = windowKinds[PROJECT_WINDOW].colours;
	column = projectLeftColumn;
	paintEntryLine(projectHeading, 1, PLAIN, projectWidth, &column);
	lines = LINES_IN(window, window);
	count = countOfFiles() + 1;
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
		if (withoutProject) endOneWindow(window);
		else showItemsList(window);
}

/* ---- Project|Project notes */
#define NOT_SHOWN	0xFFFE		/* page of an editor without a window */

int commandNotes(void)
{
	unsigned page;

	EDITED_WINDOW = notesEditor;
	if (EDITOR_RECORD(notesEditor)->page == NOT_SHOWN) {
		makeInactive(activeWindow);
		specialText = SAVED_NOTES;
		page = putOnScreen(addWindow(EDITOR_WINDOW));
		EDITOR_RECORD(notesEditor)->page = page;
		showKeptState(notesEditor);
		specialText = 0;
		showLastWindow();
		OF(activeWindow, editor) = EDITED_WINDOW;
		paintNotes(notesEditor);
	}
	return DONE;
}

/* ---- Project|Local options: for the file with the bar */
#define FAR(type, record)	((type far *)farAddress(&(record)))

int commandOptionsOfItem(void)
{
	inputField far *field;
	struct projectFile file;
	char usual[200];
	register int notMade, number;

	if (countOfFiles() - 1 >= projectCurrentLine - 1) {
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
			if (!(file.flags & OWN_OPTIONS)) addTransferOptions(number, file.options);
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
				if (COMPARE_NAME(file.translator, "R~esource Compiler")) outputName(file.output, pathName, objectExtension);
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
				addTransferOptions(itemTranslatorNumber - 1, usual);
				if (COMPARE_NAME(file.options, usual)) file.flags |= OWN_OPTIONS;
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
void switchOptionsShown(void far *list, register int chosen, register int old)
{
	char far *options;
	struct window near *window;
	char usual[200];

	options = FAR(inputField, commandLineOptionsField)->text;
	if (old || *options == 0) {
		if (!old && chosen) addTransferOptions(chosen - 1, options);
		else {
			addTransferOptions(old - 1, usual);
			if (!COMPARE_NAME(options, usual))
				if (chosen) addTransferOptions(chosen - 1, options);
				else *options = 0;
		}
		DRAW_FIELD(commandLineOptionsField);
	}
}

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

static void near showUsualOutput(void far *list)
{
	struct window near *window;
	char name[80];

	usualOutputName(name);
	STRING_COPY(FAR(inputField, outputPathField)->text, name);
	DRAW_FIELD(outputPathField);
}

void drawProjectTranslators(void far *list, register int line, register int event)
{
	int old;
	char title[40];

	if (event & (CD_ACTIVE | CD_SECOND)) {
		old = itemTranslatorNumber;
		itemTranslatorNumber = line - 1;
		switchOptionsShown(list, itemTranslatorNumber, old);
		if (usualOutput) showUsualOutput(list);
	}
	if (line - 1 == 0) STRING_COPY(title, OVR_ENSURE_IMAGE_LOADED(compilerTitle));
	else copyTranslatorsTitle(line - 2, title);
	displayListText(list, title, line, event);
}

/* when the user leaves the field Output path: it must have a name and an extension. An empty field gets the usual name */
int checkOutput(void far *field, register int key, int event)
{
	char name[80], usual[80];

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

/* ---- Project|Add item */

/* puts a file into the project, before the line with the bar; NAME then has the name of what is made of it. 0: the project is full */
static int near addFile(register char *name)
{
	long now;
	struct projectFile file;

	if (countOfFiles() > MOST_FILES) {
		showFatal(projectFull, 0L);
		return 0;
	}
	RTL_MEMSET(&file, 0, sizeof(file));
	file.codeSize = UNKNOWN;
	file.dataSize = UNKNOWN;
	file.lines = 0;
	STRING_COPY(file.name, name);
	newWindowState(&file.window);
	splitName(name);
	if (!COMPARE_NAME(pathSuffix, libraryExtension) || !COMPARE_NAME(pathSuffix, objectExtension)
	 || !COMPARE_NAME(pathSuffix, definitionExtension) || !COMPARE_NAME(pathSuffix, compiledResourceExtension)) fullPath(name, name);
	else if (!COMPARE_NAME(pathSuffix, assemblerExtension)) {
		outputName(name, pathName, objectExtension);
		STRING_COPY(file.translator, "~Turbo Assembler");
	}
	else if (!COMPARE_NAME(pathSuffix, resourceExtension)) {
		outputName(name, pathName, compiledResourceExtension);
		STRING_COPY(file.translator, "R~esource Compiler");
		file.flags |= NOT_LINKED;
	}
	else outputName(name, pathName, objectExtension);
	readObjectFile(name, &file.dependencies);
	updateItem(&file, projectCurrentLine - 1 >= 0 ? projectCurrentLine - 1 : (projectCurrentLine = fileListSize() + 1),
		SET_TEXTS | SET_FLAGS | SET_DEPENDENCIES);
	now = timeNow();
	((projectDate far *)farAddress(&projectChanged))->when = now;
	return 1;
}

/* ---- Project|Include files */

/* bug: a line without a name shows what DIRECTORY has by chance (only read) */
void listInclude(void far *list, register int line, int event)
{
	char text[80], directory[70], name[80];
	register int length;

	text[0] = 0;
	if (includesList > 0) {
		length = nthFileOfList(includesList, line, name);
		if (event & (CD_ACTIVE | CD_SECOND)) chosenInclude = length > 0 ? line : -1;
		if (name[0]) {
			splitName(name);
			STRING_APPEND(STRING_COPY(directory, pathDrive), pathDirectory);
			STRING_APPEND(STRING_COPY(name, pathName), pathSuffix);
			if ((length = STRING_LENGTH(directory)) != 0) directory[length - 1] = 0;
			else {
				directory[0] = '.';
				directory[1] = 0;
			}
		}
		formatInto(text, "%-20s%-22s", (char far *)name, (char far *)directory, 0, 0, 0);	/* the format has no use for the zeros */
	}
	displayListText(list, text, line, event);
}

/* ---- Window|Project */
int commandProjectItems(void)
{
	if (kindIsOpen(PROJECT_WINDOW)) raiseNewWindow(topOfKind(PROJECT_WINDOW));
	else {
		projectCurrentLine = firstShown = 1;
		projectLeftColumn = 0;
		makeNewWindow(PROJECT_WINDOW);
		showPage(1);
	}
	return DONE;
}

/* ---- the dialog Add item */

/* what the dialog begins with: the name or pattern that was typed last, or all files with the usual extension */
static void near firstPattern(register char *to)
{
	if (FAR(inputField, addItemNameField)->historyTexts)
		fetchHistoryItem(to, &addItemNameField, blockSize(FAR(inputField, addItemNameField)->historyStarts) / sizeof(int) - 1);
	else formatInto(to, "*%s", (char far *)dottedExtension);
}

/* the dialog has a control that draws nothing: with this function it takes back what pressedAddButton() has kept */
void startAddDialog(void far *control, int event)
{
	listBox far *list;
	dialog far *box;

	if (addingAnotherItem) {
		box = farAddress(&addItemDialog);
		theControl = box->keptControl;
		currentIndex = box->keptIndex;
		box->marked = usualButton;
		list = farAddress(&filesList);
		list->pane.top = filesListTop;
		list->pane.current = filesListLine;
	}
	addingAnotherItem = 0;
}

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
	addingAnotherItem = 1;
	list = farAddress(&filesList);
	filesListTop = list->pane.top;
	filesListLine = list->pane.current;
	return pressedOkWithFile();
}

int leaveAddItem(register int answer)
{
	dialog far *box;

	if (answer == ANSWER_LEFT || answer == -1) {		/* match: two tests of the same number; perhaps Cancel and Esc had names of their own */
		box = farAddress(&addItemDialog);
		box->window.place.left = CENTRED;
		box->window.place.top = CENTRED;
		addingAnotherItem = 0;
	}
	return answer;
}

int commandAddItem(void)
{
	int before, after;
	char name[80];
	register struct window near *window;
	register int lines;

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

int commandDeleteItem(void)
{
	int count;

	if ((count = countOfFiles()) != 0 && projectCurrentLine - 1 <= count) takeOutAFile(projectCurrentLine - 1);
	showItemsList(topOfKind(PROJECT_WINDOW));
	return DONE;
}

/* the files that file ITEM includes; the one that the user chooses goes into an editor window. Gives its answer, or DONE */
static int near showIncludesOf(register int item)
{
	int count;
	struct projectFile file;
	char name[80];

	if (item == -1) showFatal(noIncludeInformation, 0L);
	else if (nthShownItem(&file, item) != -1) {
		includesList = file.dependencies;
		if (includesList) {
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
		}
	}
	return DONE;
}

/* for the file in the current editor window, or for the one with the bar */
int commandShowIncludes(void)
{
	return showIncludesOf(OF(activeWindow, editor) ? seekItem(WINDOW_FILE_NAME(OF(activeWindow, editor)), 0L) : projectCurrentLine - 1);
}

/* ---- the window has the keyboard until the user leaves it. Gives the key that did it, or 1: a file was opened in an editor window */
#define DRAW_BAR(colour)	drawItem(projectCurrentLine - firstShown, colour, &projectLeftColumn)

int visitProject(void)
{
	int lines, count, oldLine, oldFirst, oldLeft;
	struct projectFile file;
	char name[80];
	register int key, first;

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
		enableCommands(BIT(CB_DELETE_ITEM) | BIT(CB_INCLUDES), countOfFiles() < projectCurrentLine ? 1 : 0);
		helpNumber = HC_IN_PROJECT;
		count = countOfFiles();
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
				if ((key = commandShowIncludes()) != 1) goto again;
				break;
			}
			first = 0;			/* match: a second time */
			if (oldFirst != firstShown || oldLeft != projectLeftColumn) {
				if ((unsigned)(projectWidth + projectLeftColumn) >= TEXT_WIDTH) projectLeftColumn = TEXT_WIDTH - projectWidth;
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
