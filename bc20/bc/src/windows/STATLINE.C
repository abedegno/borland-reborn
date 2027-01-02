/* target: ovr179 */
/* opts: -mm -p -Y -O -Z -d -y -zRSTATLINE_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* in 3.0: 97 at 0000 */
/* opts in 3.0: -mm -zRSTATLINE_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* STATLINE.C: what the last line of the screen shows. A click on an item is the same as its key */
#include "STATLINE.H"

char helpKey[] = " " KEY_ON "F1" KEY_OFF " Help ";
static char saveKey[] = " " KEY_ON "F2" KEY_OFF " Save ";
static char openKey[] = " " KEY_ON "F3" KEY_OFF " Open ";
static char compileKey[] = " " KEY_ON "Alt-F9" KEY_OFF " Compile ";
static char makeKey[] = " " KEY_ON "F9" KEY_OFF " Make ";
char menuKey[] = " " KEY_ON "F10" KEY_OFF " Menu";
static char addKey[] = " " KEY_ON "Ins" KEY_OFF " Add ";
static char deleteKey[] = " " KEY_ON "Del" KEY_OFF " Delete ";
static char traceKey[] = " " KEY_ON "F7" KEY_OFF " Trace ";
static char stepKey[] = " " KEY_ON "F8" KEY_OFF " Step ";
statusItem usualStatus[] = {		/* when nothing else is said */
	ITEM(helpKey, SK_HELP),
	ALTERNATE_ITEM(saveKey, SK_SAVE),
	ALTERNATE_ITEM(openKey, SK_OPEN),
	ITEM(compileKey, SK_COMPILE),
	ITEM(makeKey, SK_MAKE),
	ITEM(menuKey, SK_MENU),
	EMPTY_ITEM
};

static char lineText[] = "\xB3 ";
statusItem hintStatus[] = {		/* while a menu or dialog is open: setHint() puts the hint of the item into the third record */
	ITEM(helpKey, SK_HELP),
	ITEM(lineText, SK_NONE),
	EMPTY_ITEM,
	EMPTY_ITEM
};

static char prevMsgKey[] = " " KEY_ON "Alt-F7" KEY_OFF " Prev Msg ";
static char nextMsgKey[] = " " KEY_ON "Alt-F8" KEY_OFF " Next Msg ";
statusItem nextMessageStatus[] = {		/* while there are messages */
	ITEM(helpKey, SK_HELP),
	ITEM(nextMsgKey, SK_NEXT_MESSAGE),
	ITEM(prevMsgKey, SK_PREVIOUS_MESSAGE),
	ITEM(compileKey, SK_COMPILE),
	ITEM(makeKey, SK_MAKE),
	ITEM(menuKey, SK_MENU),
	EMPTY_ITEM
};

static char viewSourceKey[] = " " KEY_ON "Space" KEY_OFF " View source ";
static char editSourceKey[] = " " KEY_ON "\x11\xC4\xD9" KEY_OFF " Edit source ";
statusItem messageStatus[] = {		/* the Message window has the keyboard */
	ITEM(helpKey, SK_HELP),
	ITEM(viewSourceKey, SK_SPACE),
	ITEM(editSourceKey, SK_ENTER),
	ITEM(menuKey, SK_MENU),
	EMPTY_ITEM
};

#ifdef BC30
statusItem noSourceStatus[] = {		/* the same, but the message has no place in a source */
	ITEM(helpKey, SK_HELP),
	ITEM(menuKey, SK_MENU),
	EMPTY_ITEM
};
#endif

statusItem debugStatus[] = {		/* a program is loaded */
	ITEM(helpKey, SK_HELP),
	ITEM(traceKey, SK_TRACE),
	ITEM(stepKey, SK_STEP),
	ITEM(makeKey, SK_MAKE),
	ITEM(menuKey, SK_MENU),
	EMPTY_ITEM
};

static char helpOnHelpKey[] = " " KEY_ON "F1" KEY_OFF " Help on help ";
static char previousTopicKey[] = " " KEY_ON "Alt-F1" KEY_OFF " Previous topic ";
static char helpIndexKey[] = " " KEY_ON "Shift-F1" KEY_OFF " Help index ";
static char closeHelpKey[] = " " KEY_ON "Esc" KEY_OFF " Close help ";
statusItem helpStatus[] = {		/* the help window */
	ITEM(helpOnHelpKey, SK_HELP_ON_HELP),
	ITEM(previousTopicKey, SK_PREVIOUS_TOPIC),
	ITEM(helpIndexKey, SK_HELP_INDEX),
	ITEM(closeHelpKey, SK_CLOSE),
	EMPTY_ITEM
};

static char savingConfigurationFileText[] = " Saving Configuration File . . .";
statusItem savingConfigStatus[] = {
	ITEM(savingConfigurationFileText, SK_NONE),
	EMPTY_ITEM
};

static char loadingConfigurationFileText[] = " Loading Configuration File . . .";
statusItem loadingConfigStatus[] = {
	ITEM(loadingConfigurationFileText, SK_NONE),
	EMPTY_ITEM
};

static char savingDesktopFileText[] = " Saving Desktop File . . .";
statusItem savingDesktopStatus[] = {
	ITEM(savingDesktopFileText, SK_NONE),
	EMPTY_ITEM
};

static char loadingDesktopFileText[] = " Loading Desktop File . . .";
statusItem loadingDesktopStatus[] = {
	ITEM(loadingDesktopFileText, SK_NONE),
	EMPTY_ITEM
};

static char savingProjectFileText[] = " Saving Project File . . .";
statusItem savingProjectStatus[] = {
	ITEM(savingProjectFileText, SK_NONE),
	EMPTY_ITEM
};

static char loadingProjectFileText[] = " Loading Project File . . .";
statusItem loadingProjectStatus[] = {
	ITEM(loadingProjectFileText, SK_NONE),
	EMPTY_ITEM
};

#ifdef TC101
static char autoBuildInProgressText[] = " Auto build in progress ";
#else
static char autoBuildInProgressText[] = " Auto-build in progress ";
#endif
static char ctrlCKey[] = KEY_ON "Ctrl-C" KEY_OFF " ";
static char orText[] = "or ";
static char ctrlBreakKey[] = KEY_ON "Ctrl-Break" KEY_OFF " ";
static char toExitText[] = "to exit";
statusItem makingStatus[] = {		/* BC /m and BC /b */
	ITEM(autoBuildInProgressText, SK_NONE),
	ITEM(ctrlCKey, SK_BREAK),
	ITEM(orText, SK_NONE),
	ITEM(ctrlBreakKey, SK_BREAK),
	ITEM(toExitText, SK_NONE),
	EMPTY_ITEM
};

static char scrollText[] = " \x18\x19\x1B\x1A Scroll ";
statusItem scrollStatus[] = {		/* the Output window */
	ITEM(helpKey, SK_HELP),
	ITEM(scrollText, SK_NONE),
	EMPTY_ITEM
};

static char moveText[] = " \x18\x19\x1B\x1A Move ";
static char shiftResizeText[] = " Shift-\x18\x19\x1B\x1A Resize ";
static char doneKey[] = " " KEY_ON "\x11\xC4\xD9" KEY_OFF " Done ";
statusItem moveStatus[] = {		/* Window|Size/Move */
	ITEM(helpKey, SK_HELP),
	ITEM(moveText, SK_NONE),
	ITEM(shiftResizeText, SK_NONE),
	ITEM(doneKey, SK_ENTER),
	EMPTY_ITEM
};

static char dragTheTitleBarText[] = "\xB3 Drag the title bar to move window ";
statusItem dragTitleStatus[] = {		/* the mouse holds the title bar */
	ITEM(helpKey, SK_HELP),
	ITEM(dragTheTitleBarText, SK_NONE),
	EMPTY_ITEM
};

static char dragTheWindowCornerText[] = "\xB3 Drag the window corner to resize window ";
statusItem dragCornerStatus[] = {		/* the mouse holds the corner */
	ITEM(helpKey, SK_HELP),
	ITEM(dragTheWindowCornerText, SK_NONE),
	EMPTY_ITEM
};

static char editKey[] = " " KEY_ON "\x11\xC4\xD9" KEY_OFF " Edit ";
statusItem watchStatus[] = {		/* the Watch window */
	ITEM(helpKey, SK_HELP),
	ITEM(traceKey, SK_TRACE),
	ITEM(stepKey, SK_STEP),
	ITEM(editKey, SK_ENTER),
	ITEM(addKey, SK_INS),
	ITEM(deleteKey, SK_DEL),
	ITEM(menuKey, SK_MENU),
	EMPTY_ITEM
};

statusItem fileStatus[] = {		/* SAVEFILE.C puts "Loading" or "Saving" and the name of the file there */
	EMPTY_ITEM,
	EMPTY_ITEM
};

static char optionsKey[] = " " KEY_ON "^O" KEY_OFF " Options ";
static char includesKey[] = " " KEY_ON "Space" KEY_OFF " Includes ";
static char projectEditKey[] = " " KEY_ON "\x11\xC4\xD9" KEY_OFF " Edit ";
statusItem projectStatus[] = {		/* the Project window */
	ITEM(helpKey, SK_HELP),
	ITEM(addKey, SK_INS),
	ITEM(deleteKey, SK_DEL),
	ITEM(optionsKey, SK_CTRL_O),
	ITEM(includesKey, SK_SPACE),
	ITEM(projectEditKey, SK_ENTER),
	ITEM(menuKey, SK_MENU),
	EMPTY_ITEM
};

/* the line for the Inspector window is made from these */
char outOfScopeText[] = " Inspector is out of scope or program is terminated ";
char inspectKey[] = " " KEY_ON "\x11\xC4\xD9" KEY_OFF " Inspect ";
char modifyFieldKey[] = " " KEY_ON "Alt-M" KEY_OFF " Modify field ";
char setIndexRangeKey[] = " " KEY_ON "Alt-I" KEY_OFF " Set index range ";
char viewFunctionKey[] = " " KEY_ON "\x11\xC4\xD9" KEY_OFF " View function ";

#ifdef BC30
static char positionKey[] = " " KEY_ON "\x11\xC4\xD9" KEY_OFF " Position ";
static char cancelKey[] = " " KEY_ON "Esc" KEY_OFF " Cancel ";
static char searchText[] = " Search \x10\x11";
/* No code in BC.EXE uses this line. It was for a search inside a list while letters are typed (inferred) */
statusItem searchStatus[] = {
	ITEM(helpKey, SK_HELP),
	ITEM(positionKey, SK_ENTER),
	ITEM(cancelKey, SK_ESC),
	ITEM(lineText, SK_NONE),
	ITEM(searchText, SK_NONE),
	EMPTY_ITEM
};
#endif
