/* target: ovr130 */
/* tprof: ovr118 */
/* tdw: seg005_14C2 */
/* td286: seg028 */
/* td286 bc30: seg029 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr127 */
/* tdw bc30: seg006_19F8 */
/* tprofw bc30: seg003_14B6 */
/* td bc30: ovr136 */
/* SAVEOPTS.C: "Save options" of the Options menu: a dialog that asks what to save, and the name of the file. CONFIG.C writes it */
#include "CONFIG.H"
#include "HINTTEXT.H"
#include "TEXTS.H"

#ifdef BC30
#define SAVE_TO_START	{ 0, 0, PASTE_ANY }
#else
#define SAVE_TO_START	{ 0 }
#endif
extern dialogItem saveItems[];
dialog saveDialog = { { 0, 0 }, { 35, 8 }, 1, 0, 0, 1, "Save Configuration", saveItems };
dialogItem saveItems[] = {
	{ DI_TEXT, { 1, 0 }, { 20, 3 }, DF_HIDDEN | DF_STOP | DF_GROUP },
	{ DI_CHECK, { 2, 1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Options", 'O', { 0 }, 46, HT_SAVE_OPTIONS },
	{ DI_CHECK, { 2, 2 }, { 0, 0 }, DF_STOP | DF_GROUP, "Layout", 'L', { 0 }, 47, HT_SAVE_LAYOUT },
	{ DI_CHECK, { 2, 3 }, { 0, 0 }, DF_STOP | DF_GROUP, "Macros", 'M', { 0 }, 48, HT_SAVE_MACROS },
	{ DI_INPUT, { 2, 5 }, { 18, 1 }, DF_STOP | DF_GROUP, "Save To", 'S', SAVE_TO_START, 50, HT_SAVE_NAME },
	{ DI_BUTTON, { 24, 1 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 24, 3 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 24, 6 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 49, HT_HELP },
	{ DI_END }
};

/* its items */
#define OPTIONS_BOX	1
#define LAYOUT_BOX	2
#define MACROS_BOX	3
#define INPUT_ITEM	4
#define OK_BUTTON	5

/* the handler of the dialog. It stays open when nothing is checked, or when the file could not be written */
int far saveDialogEvent(dialog *d, int item, int event)
{
	switch (event) {
	case DE_PREPARE:
		switchBoxOn(d, OPTIONS_BOX, 1);
		switchBoxOn(d, LAYOUT_BOX, 0);
		switchBoxOn(d, MACROS_BOX, 0);
		setInputString(d, INPUT_ITEM, configurationName(), 0);
		return 1;
	case DE_DONE:
		if (item == OK_BUTTON) {
			int what = 0;

			if (isChecked(d, OPTIONS_BOX))
				what |= SAVE_OPTIONS;
			if (isChecked(d, LAYOUT_BOX))
				what |= SAVE_LAYOUT;
			if (isChecked(d, MACROS_BOX))
				what |= SAVE_MACROS;
			if (what == 0)
				return GO_TO(OPTIONS_BOX);
			/* bug (read, not run): itemText() gives a copy already, which is not given back */
			if (!saveConfiguration(copyText(itemText(d, INPUT_ITEM)), what))
				return GO_TO(INPUT_ITEM);
		}
	}
	return 0;
}

int far askSaveConfiguration(void)
{
	return runDialogBox(&saveDialog, (dialogHandler)saveDialogEvent, 0);
}
