/* in 3.0: 94 at 0000 */
/* opts in 3.0: -mm -zRCOLRDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* COLRDLG.C: the dialog of Options|Environment|Colors; PICKCOLR.C has its functions */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "PICKCOLR.H"
#include "DIALOGS.H"

/* ---- Options|Environment|Colors */
static char foregroundText[] = "~Foreground";
static caption foregroundTitle = { 1, 0, 0, foregroundText };
static listBox foregroundPaletteList = { { PALETTE_SHAPE(48, 2, 12, 4, 2),
	HC_FOREGROUND, hintForeground, showColourGroup, &foregroundTitle }, 0 };
ownControl foregroundPalette = { hitsPalette, letterPalette, runPalette, paintPalette, &foregroundPaletteList };
static char backgroundText[] = "~Background";
static caption backgroundTitle = { 1, 0, 0, backgroundText };
static listBox backgroundPaletteList = { { PALETTE_SHAPE(48, 9, 12, 2, 1),
	HC_BACKGROUND, hintBackground, 0, &backgroundTitle }, 0 };
ownControl backgroundPalette = { hitsPalette, letterPalette, runPalette, paintPalette, &backgroundPaletteList };
static char itemColorText[] = "Item Color";
caption itemColourTitle = { 48, 14, 59, itemColorText };
static char colourWindowTitle[] = " Colors ";
static button colourOk = { { 28, 19, 0, HC_OK, hintOk }, okText, pressedOk };
static button colourCancel = { { 40, 19, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button colourHelp = { { 52, 19, 0, HC_COLORS_HELP, hintDialogHelp }, helpText, pressHelp };
static char groupText[] = "~Group             ";
static caption colourGroupTitle = { 1, 0, 0, groupText };
static char itemText[] = "~Item                 ";
static caption itemTitle = { 1, 0, 0, itemText };
listBox colourGroupList = { { LIST_SHAPE(3, 2, 18, 14, WF_LIST),
	HC_COLOR_GROUP, hintColorGroup, showColourGroup, &colourGroupTitle }, 0 };
listBox colourItemList = { { LIST_SHAPE(24, 2, 21, 14, WF_LIST),
	HC_COLOR_ITEM, hintColorItem, showColourItem, &itemTitle }, 0 };
static control colourControls[] = {
	{ CK_LIST, &colourGroupList },
	{ CK_LIST, &colourItemList },
	{ CK_OWN, &foregroundPalette },
	{ CK_OWN, &backgroundPalette },
	{ CK_BUTTON, &colourOk },
	{ CK_BUTTON, &colourCancel },
	{ CK_BUTTON, &colourHelp },
	{ CK_TEXT, &itemColourTitle }
};
dialog colourDialog = { DIALOG_SHAPE(colourWindowTitle, 62, 20),
	&colourOk, 8, colourControls };
