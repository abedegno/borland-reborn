/* target: ovr130 */
/* tprof: ovr118 */
/* opts: -mm -O -d -Y -Z */
/* SAVEOPTS.C: "Save options" of the Options menu */
#include "CONFIG.H"

extern dialog saveDialog;		/* 4B64h */

/* its items */
#define OPTIONS_BOX	1
#define LAYOUT_BOX	2
#define MACROS_BOX	3
#define INPUT_ITEM	4
#define OK_BUTTON	5

int far saveDialogEvent(register dialog *d, int item, int event)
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
			register int what = 0;

			if (isChecked(d, OPTIONS_BOX))
				what |= SAVE_OPTIONS;
			if (isChecked(d, LAYOUT_BOX))
				what |= SAVE_LAYOUT;
			if (isChecked(d, MACROS_BOX))
				what |= SAVE_MACROS;
			if (what == 0)
				return OPTIONS_BOX + 1;
			/* bug: itemText() gives a copy already, which is not given back */
			if (!saveConfiguration(copyText(itemText(d, INPUT_ITEM)), what))
				return INPUT_ITEM + 1;
		}
	}
	return 0;
}

int far askSaveConfiguration(void)
{
	return runDialogBox(&saveDialog, (dialogHandler)saveDialogEvent, 0);
}
