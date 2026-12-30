/* target: ovr179 */
/* opts: -mm -p -Y -O -Z -d -y -zRSTATLINE_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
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
	{ helpKey, SK_HELP },
	{ saveKey, SK_SAVE },
	{ openKey, SK_OPEN },
	{ compileKey, SK_COMPILE },
	{ makeKey, SK_MAKE },
	{ menuKey, SK_MENU },
	EMPTY_ITEM
};

static char lineText[] = "\xB3 ";
statusItem hintStatus[] = {		/* while a menu or dialog is open: setHint() puts the hint of the item into the third record */
	{ helpKey, SK_HELP },
	{ lineText, SK_NONE },
	EMPTY_ITEM,
	EMPTY_ITEM
};

static char prevMsgKey[] = " " KEY_ON "Alt-F7" KEY_OFF " Prev Msg ";
static char nextMsgKey[] = " " KEY_ON "Alt-F8" KEY_OFF " Next Msg ";
statusItem nextMessageStatus[] = {		/* while there are messages */
	{ helpKey, SK_HELP },
	{ nextMsgKey, SK_NEXT_MESSAGE },
	{ prevMsgKey, SK_PREVIOUS_MESSAGE },
	{ compileKey, SK_COMPILE },
	{ makeKey, SK_MAKE },
	{ menuKey, SK_MENU },
	EMPTY_ITEM
};

static char viewSourceKey[] = " " KEY_ON "Space" KEY_OFF " View source ";
static char editSourceKey[] = " " KEY_ON "\x11\xC4\xD9" KEY_OFF " Edit source ";
statusItem messageStatus[] = {		/* the Message window has the keyboard */
	{ helpKey, SK_HELP },
	{ viewSourceKey, SK_SPACE },
	{ editSourceKey, SK_ENTER },
	{ menuKey, SK_MENU },
	EMPTY_ITEM
};

statusItem debugStatus[] = {		/* a program is loaded */
	{ helpKey, SK_HELP },
	{ traceKey, SK_TRACE },
	{ stepKey, SK_STEP },
	{ makeKey, SK_MAKE },
	{ menuKey, SK_MENU },
	EMPTY_ITEM
};

static char helpOnHelpKey[] = " " KEY_ON "F1" KEY_OFF " Help on help ";
static char previousTopicKey[] = " " KEY_ON "Alt-F1" KEY_OFF " Previous topic ";
static char helpIndexKey[] = " " KEY_ON "Shift-F1" KEY_OFF " Help index ";
static char closeHelpKey[] = " " KEY_ON "Esc" KEY_OFF " Close help ";
statusItem helpStatus[] = {		/* the help window */
	{ helpOnHelpKey, SK_HELP_ON_HELP },
	{ previousTopicKey, SK_PREVIOUS_TOPIC },
	{ helpIndexKey, SK_HELP_INDEX },
	{ closeHelpKey, SK_CLOSE },
	EMPTY_ITEM
};

static char savingConfigurationFileText[] = " Saving Configuration File . . .";
statusItem savingConfigStatus[] = {
	{ savingConfigurationFileText, SK_NONE },
	EMPTY_ITEM
};

static char loadingConfigurationFileText[] = " Loading Configuration File . . .";
statusItem loadingConfigStatus[] = {
	{ loadingConfigurationFileText, SK_NONE },
	EMPTY_ITEM
};

static char savingDesktopFileText[] = " Saving Desktop File . . .";
statusItem savingDesktopStatus[] = {
	{ savingDesktopFileText, SK_NONE },
	EMPTY_ITEM
};

static char loadingDesktopFileText[] = " Loading Desktop File . . .";
statusItem loadingDesktopStatus[] = {
	{ loadingDesktopFileText, SK_NONE },
	EMPTY_ITEM
};

static char savingProjectFileText[] = " Saving Project File . . .";
statusItem savingProjectStatus[] = {
	{ savingProjectFileText, SK_NONE },
	EMPTY_ITEM
};

static char loadingProjectFileText[] = " Loading Project File . . .";
statusItem loadingProjectStatus[] = {
	{ loadingProjectFileText, SK_NONE },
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
	{ autoBuildInProgressText, SK_NONE },
	{ ctrlCKey, SK_BREAK },
	{ orText, SK_NONE },
	{ ctrlBreakKey, SK_BREAK },
	{ toExitText, SK_NONE },
	EMPTY_ITEM
};

static char scrollText[] = " \x18\x19\x1B\x1A Scroll ";
statusItem scrollStatus[] = {		/* the Output window */
	{ helpKey, SK_HELP },
	{ scrollText, SK_NONE },
	EMPTY_ITEM
};

static char moveText[] = " \x18\x19\x1B\x1A Move ";
static char shiftResizeText[] = " Shift-\x18\x19\x1B\x1A Resize ";
static char doneKey[] = " " KEY_ON "\x11\xC4\xD9" KEY_OFF " Done ";
statusItem moveStatus[] = {		/* Window|Size/Move */
	{ helpKey, SK_HELP },
	{ moveText, SK_NONE },
	{ shiftResizeText, SK_NONE },
	{ doneKey, SK_ENTER },
	EMPTY_ITEM
};

static char dragTheTitleBarText[] = "\xB3 Drag the title bar to move window ";
statusItem dragTitleStatus[] = {		/* the mouse holds the title bar */
	{ helpKey, SK_HELP },
	{ dragTheTitleBarText, SK_NONE },
	EMPTY_ITEM
};

static char dragTheWindowCornerText[] = "\xB3 Drag the window corner to resize window ";
statusItem dragCornerStatus[] = {		/* the mouse holds the corner */
	{ helpKey, SK_HELP },
	{ dragTheWindowCornerText, SK_NONE },
	EMPTY_ITEM
};

static char editKey[] = " " KEY_ON "\x11\xC4\xD9" KEY_OFF " Edit ";
statusItem watchStatus[] = {		/* the Watch window */
	{ helpKey, SK_HELP },
	{ traceKey, SK_TRACE },
	{ stepKey, SK_STEP },
	{ editKey, SK_ENTER },
	{ addKey, SK_INS },
	{ deleteKey, SK_DEL },
	{ menuKey, SK_MENU },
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
	{ helpKey, SK_HELP },
	{ addKey, SK_INS },
	{ deleteKey, SK_DEL },
	{ optionsKey, SK_CTRL_O },
	{ includesKey, SK_SPACE },
	{ projectEditKey, SK_ENTER },
	{ menuKey, SK_MENU },
	EMPTY_ITEM
};

/* the line for the Inspector window is made from these */
char outOfScopeText[] = " Inspector is out of scope or program is terminated ";
char inspectKey[] = " " KEY_ON "\x11\xC4\xD9" KEY_OFF " Inspect ";
char modifyFieldKey[] = " " KEY_ON "Alt-M" KEY_OFF " Modify field ";
char setIndexRangeKey[] = " " KEY_ON "Alt-I" KEY_OFF " Set index range ";
char viewFunctionKey[] = " " KEY_ON "\x11\xC4\xD9" KEY_OFF " View function ";
