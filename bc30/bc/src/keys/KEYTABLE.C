/* in 3.0: 76 at 1AA2 */
/* KEYTABLE.C: what each key means to the menus and windows; KEYMAP.C has the functions. 3.0 has a table for each of its two command sets. A file
   without code */
#include "KEYS.H"
#include "EDITOR.H"
#include "TRANSFER.H"
#include "MAINLOOP.H"
#include "DEBUGGER.H"

/* a key to which the BIOS gives no code; KEYBOARD.ASM does */
#define NEW_KEY(number)	((number) << 8 | 0xFF)
#define CTRL(letter)	((letter) & 0x1F)

/* The first row that fits a key counts. Both tables have some rows twice, as in 2.0 */
struct keyMeaning alternateMeanings[] = {
	{ CODE(0x48), LINE_UP },	/* Up */
	{ CTRL('E'), LINE_UP },
	{ NEW_KEY(6), MARK_UP },	/* Shift+Up */
	{ CODE(0x50), LINE_DOWN },	/* Down */
	{ CTRL('X'), LINE_DOWN },
	{ NEW_KEY(9), MARK_DOWN },	/* Shift+Down */
	{ CODE(0x4B), COLUMN_LEFT },	/* Left */
	{ CTRL('S'), COLUMN_LEFT },
	{ NEW_KEY(7), MARK_LEFT },	/* Shift+Left */
	{ CODE(0x73), WORD_LEFT },	/* Ctrl+Left */
	{ CODE(0x4D), COLUMN_RIGHT },	/* Right */
	{ CTRL('D'), COLUMN_RIGHT },
	{ NEW_KEY(8), MARK_RIGHT },	/* Shift+Right */
	{ CODE(0x74), WORD_RIGHT },	/* Ctrl+Right */
	{ '\r', ENTER },	/* Enter */
	{ 27, ESCAPE },	/* Esc */
	{ CODE(0x47), LEFT_END },	/* Home */
	{ CTRL('A'), LEFT_END },
	{ NEW_KEY(10), MARK_LEFT_END },	/* Shift+Home */
	{ CODE(0x4F), RIGHT_END },	/* End */
	{ CTRL('F'), RIGHT_END },
	{ NEW_KEY(11), MARK_RIGHT_END },	/* Shift+End */
	{ CODE(0x49), PAGE_UP },	/* PgUp */
	{ CTRL('R'), PAGE_UP },
	{ NEW_KEY(12), MARK_PAGE_UP },	/* Shift+PgUp */
	{ CODE(0x51), PAGE_DOWN },	/* PgDn */
	{ CTRL('C'), PAGE_DOWN },
	{ NEW_KEY(13), MARK_PAGE_DOWN },	/* Shift+PgDn */
	{ CODE(0x84), FIRST_LINE },	/* Ctrl+PgUp */
	{ CODE(0x76), LAST_LINE },	/* Ctrl+PgDn */
	{ '\b', BACKSPACE },	/* Backspace */
	{ CODE(0x52), SK_INS },	/* Ins */
	{ CTRL('V'), SK_INS },
	{ CODE(0x53), SK_DEL },	/* Del */
	{ CTRL('G'), SK_DEL },
	{ CTRL('Y'), CTRL_Y },
	{ CTRL('N'), CTRL_N },
	{ CODE(0x53), SK_DEL },	/* Del */
	{ CTRL('G'), SK_DEL },
	{ CTRL('Y'), CTRL_Y },
	{ CTRL('N'), CTRL_N },
	{ CODE(0x2A), SHIFT_KEY },	/* left Shift */
	{ CODE(0x1D), CTRL_KEY },	/* Ctrl */
	{ CODE(0x38), SK_MENU },	/* Alt */
	{ CODE(0x45), NUM_LOCK },	/* Num Lock */
	{ CODE(0x46), SCROLL_LOCK },	/* Scroll Lock */
	{ CODE(0x3A), CAPS_LOCK },	/* Caps Lock */
	{ '\t', TAB_KEY },	/* Tab */
	{ CODE(0x0F), BACK_TAB },	/* Shift+Tab */
	{ CODE(0x32), ALT_M },	/* Alt+M */
	{ CODE(0x26) | CTRL('L'), SEARCH_NEXT },	/* Ctrl+L */
	{ NEW_KEY(14), UNDO_KEY },	/* Alt+Backspace (inferred) */
	{ NEW_KEY(15), REDO_KEY },	/* Shift+Alt+Backspace (inferred) */
	{ CODE(0xE0), MOUSE_MOVED },	/* mouse: moved */
	{ CODE(0xE1), MOUSE_DOWN },	/* mouse: left button down */
	{ CODE(0xE2), MOUSE_UP },	/* left button up */
	{ CODE(0xE3), MOUSE_TWICE },	/* left button down twice */
	{ CODE(0xE5), SK_HELP_ON_WORD },	/* right button down */
	{ CODE(0xE6), RIGHT_UP },	/* right button up */
	{ CODE(0xE7), SK_HELP_ON_WORD },	/* right button down twice */
	{ KEY_MEANING, GIVEN_MEANING },
	{ KEY_COMMAND, GIVEN_COMMAND },
	{ 0xFFFF, SK_BREAK },	/* what the handler of Ctrl+Break puts into the queue */
	{ CODE(0x77), SCREEN_TOP },	/* Ctrl+Home */
	{ CODE(0x84), SCREEN_TOP },	/* Ctrl+PgUp */
	{ CODE(0x75), SCREEN_BOTTOM },	/* Ctrl+End */
	{ CODE(0x76), SCREEN_BOTTOM },	/* Ctrl+PgDn */
	{ CODE(0x17), ALT_I },	/* Alt+I */
	{ CODE(0x3D), SK_OPEN },	/* F3 */
	{ CODE(0x3C), SK_SAVE },	/* F2 */
	{ CODE(0x40), ORDER_NEXT_WINDOW },	/* F6 */
	{ CODE(0x6D), ORDER_NOTHING },	/* Alt+F6 */
	{ CODE(0x3F), ORDER_ZOOM },	/* F5 */
	{ CODE(0x43), SK_MAKE },	/* F9 */
	{ CODE(0x70), SK_COMPILE },	/* Alt+F9 */
	{ CODE(0x44), SK_MENU },	/* F10 */
	{ CODE(0x6E), SK_PREVIOUS_MESSAGE },	/* Alt+F7 */
	{ CODE(0x6F), SK_NEXT_MESSAGE },	/* Alt+F8 */
	{ CODE(0x66), GO_RUN },	/* Ctrl+F9 */
	{ CODE(0x3E), GO_TO_CURSOR },	/* F4 */
	{ CODE(0x5F), ORDER_RESET },	/* Ctrl+F2 */
	{ CODE(0x60), ORDER_CALL_STACK },	/* Ctrl+F3 */
	{ CODE(0x6B), ORDER_INSPECT },	/* Alt+F4 */
	{ CODE(0x61), ORDER_EVALUATE },	/* Ctrl+F4 */
	{ CODE(0x41), SK_TRACE },	/* F7 */
	{ CODE(0x42), SK_STEP },	/* F8 */
	{ CODE(0x64), ORDER_ADD_WATCH },	/* Ctrl+F7 */
	{ CODE(0x65), ORDER_TOGGLE_BREAKPOINT },	/* Ctrl+F8 */
	{ CODE(0x3B), SK_HELP },	/* F1 */
	{ CODE(0x68), SK_PREVIOUS_TOPIC },	/* Alt+F1 */
	{ CODE(0x5E), SK_HELP_ON_WORD },	/* Ctrl+F1 */
	{ CODE(0x54), SK_HELP_INDEX },	/* Shift+F1 */
	{ CODE(0x6C), ORDER_USER_SCREEN },	/* Alt+F5 */
	{ CODE(0x6A), SK_CLOSE },	/* Alt+F3 */
	{ CODE(0x78), ORDER_WINDOW_1 },	/* Alt+1 */
	{ CODE(0x79), ORDER_WINDOW_1 + 1 },	/* Alt+2 */
	{ CODE(0x7A), ORDER_WINDOW_1 + 2 },	/* Alt+3 */
	{ CODE(0x7B), ORDER_WINDOW_1 + 3 },	/* Alt+4 */
	{ CODE(0x7C), ORDER_WINDOW_1 + 4 },	/* Alt+5 */
	{ CODE(0x7D), ORDER_WINDOW_1 + 5 },	/* Alt+6 */
	{ CODE(0x7E), ORDER_WINDOW_1 + 6 },	/* Alt+7 */
	{ CODE(0x7F), ORDER_WINDOW_1 + 7 },	/* Alt+8 */
	{ CODE(0x80), ORDER_WINDOW_1 + 8 },	/* Alt+9 */
	{ CODE(0x81), ORDER_WINDOW_LIST },	/* Alt+0 */
	{ NEW_KEY(5), ORDER_MENU + BAR_SYSTEM },	/* Alt+Space */
	{ CODE(0x21), ORDER_MENU + BAR_FILE },	/* Alt+F */
	{ CODE(0x12), ORDER_MENU + BAR_EDIT },	/* Alt+E */
	{ CODE(0x1F), ORDER_MENU + BAR_SEARCH },	/* Alt+S */
	{ CODE(0x13), ORDER_MENU + BAR_RUN },	/* Alt+R */
	{ CODE(0x2E), ORDER_MENU + BAR_COMPILE },	/* Alt+C */
	{ CODE(0x20), ORDER_MENU + BAR_DEBUG },	/* Alt+D */
	{ CODE(0x19), ORDER_MENU + BAR_PROJECT },	/* Alt+P */
	{ CODE(0x18), ORDER_MENU + BAR_OPTIONS },	/* Alt+O */
	{ CODE(0x11), ORDER_MENU + BAR_WINDOW },	/* Alt+W */
	{ CODE(0x23), ORDER_MENU + BAR_HELP },	/* Alt+H */
	{ CODE(0x2D), ORDER_QUIT },	/* Alt+X */
	{ NEW_KEY(4), ORDER_CUT },	/* Shift+Del */
	{ NEW_KEY(2), ORDER_PASTE },	/* Shift+Ins */
	{ NEW_KEY(1), ORDER_COPY },	/* Ctrl+Ins */
	{ NEW_KEY(3), ORDER_CLEAR },	/* Ctrl+Del */
	{ CODE(0x62), ORDER_SIZE_MOVE },	/* Ctrl+F5 */
	{ CODE(0x55), SHIFT_F2 },	/* Shift+F2 */
	{ CODE(0x56), SHIFT_F3 },	/* Shift+F3 */
	{ CODE(0x57), SHIFT_F4 },	/* Shift+F4 */
	{ CODE(0x58), SHIFT_F5 },	/* Shift+F5 */
	{ CODE(0x59), SHIFT_F6 },	/* Shift+F6 */
	{ CODE(0x5A), SHIFT_F7 },	/* Shift+F7 */
	{ CODE(0x5B), SHIFT_F8 },	/* Shift+F8 */
	{ CODE(0x5C), SHIFT_F9 },	/* Shift+F9 */
	{ CODE(0x5D), SHIFT_F10 },	/* Shift+F10 */
	{ 0, NO_MEANING }	/* any other key */
};

/* CUA, the keys of Windows */
struct keyMeaning cuaMeanings[] = {
	{ CODE(0x48), LINE_UP },	/* Up */
	{ CTRL('E'), LINE_UP },
	{ NEW_KEY(6), MARK_UP },	/* Shift+Up */
	{ CODE(0x50), LINE_DOWN },	/* Down */
	{ CTRL('X'), LINE_DOWN },
	{ NEW_KEY(9), MARK_DOWN },	/* Shift+Down */
	{ CODE(0x4B), COLUMN_LEFT },	/* Left */
	{ CTRL('S'), COLUMN_LEFT },
	{ NEW_KEY(7), MARK_LEFT },	/* Shift+Left */
	{ CODE(0x73), WORD_LEFT },	/* Ctrl+Left */
	{ CODE(0x4D), COLUMN_RIGHT },	/* Right */
	{ CTRL('D'), COLUMN_RIGHT },
	{ NEW_KEY(8), MARK_RIGHT },	/* Shift+Right */
	{ CODE(0x74), WORD_RIGHT },	/* Ctrl+Right */
	{ '\r', ENTER },	/* Enter */
	{ 27, ESCAPE },	/* Esc */
	{ CODE(0x47), LEFT_END },	/* Home */
	{ CTRL('A'), LEFT_END },
	{ NEW_KEY(10), MARK_LEFT_END },	/* Shift+Home */
	{ CODE(0x4F), RIGHT_END },	/* End */
	{ CTRL('F'), RIGHT_END },
	{ NEW_KEY(11), MARK_RIGHT_END },	/* Shift+End */
	{ CODE(0x49), PAGE_UP },	/* PgUp */
	{ CTRL('R'), PAGE_UP },
	{ NEW_KEY(12), MARK_PAGE_UP },	/* Shift+PgUp */
	{ CODE(0x51), PAGE_DOWN },	/* PgDn */
	{ CTRL('C'), PAGE_DOWN },
	{ NEW_KEY(13), MARK_PAGE_DOWN },	/* Shift+PgDn */
	{ CODE(0x84), FIRST_LINE },	/* Ctrl+PgUp */
	{ CODE(0x76), LAST_LINE },	/* Ctrl+PgDn */
	{ '\b', BACKSPACE },	/* Backspace */
	{ CODE(0x52), SK_INS },	/* Ins */
	{ CTRL('V'), SK_INS },
	{ CODE(0x53), SK_DEL },	/* Del */
	{ CTRL('G'), SK_DEL },
	{ CTRL('Y'), CTRL_Y },
	{ CTRL('N'), CTRL_N },
	{ CODE(0x53), SK_DEL },	/* Del */
	{ CTRL('G'), SK_DEL },
	{ CTRL('Y'), CTRL_Y },
	{ CTRL('N'), CTRL_N },
	{ CODE(0x2A), SHIFT_KEY },	/* left Shift */
	{ CODE(0x1D), CTRL_KEY },	/* Ctrl */
	{ CODE(0x38), SK_MENU },	/* Alt */
	{ CODE(0x45), NUM_LOCK },	/* Num Lock */
	{ CODE(0x46), SCROLL_LOCK },	/* Scroll Lock */
	{ CODE(0x3A), CAPS_LOCK },	/* Caps Lock */
	{ '\t', TAB_KEY },	/* Tab */
	{ CODE(0x0F), BACK_TAB },	/* Shift+Tab */
	{ CODE(0x32), ALT_M },	/* Alt+M */
	{ CODE(0x3D), SEARCH_NEXT },	/* F3 */
	{ NEW_KEY(14), UNDO_KEY },	/* Alt+Backspace (inferred) */
	{ NEW_KEY(15), REDO_KEY },	/* Shift+Alt+Backspace (inferred) */
	{ CODE(0xE0), MOUSE_MOVED },	/* mouse: moved */
	{ CODE(0xE1), MOUSE_DOWN },	/* mouse: left button down */
	{ CODE(0xE2), MOUSE_UP },	/* left button up */
	{ CODE(0xE3), MOUSE_TWICE },	/* left button down twice */
	{ CODE(0xE5), SK_HELP_ON_WORD },	/* right button down */
	{ CODE(0xE6), RIGHT_UP },	/* right button up */
	{ CODE(0xE7), SK_HELP_ON_WORD },	/* right button down twice */
	{ KEY_MEANING, GIVEN_MEANING },
	{ KEY_COMMAND, GIVEN_COMMAND },
	{ 0xFFFF, SK_BREAK },	/* what the handler of Ctrl+Break puts into the queue */
	{ CODE(0x77), SCREEN_TOP },	/* Ctrl+Home */
	{ CODE(0x84), SCREEN_TOP },	/* Ctrl+PgUp */
	{ CODE(0x75), SCREEN_BOTTOM },	/* Ctrl+End */
	{ CODE(0x76), SCREEN_BOTTOM },	/* Ctrl+PgDn */
	{ CODE(0x17), ALT_I },	/* Alt+I */
	{ CODE(0x63), ORDER_NEXT_WINDOW },	/* Ctrl+F6 */
	{ CODE(0x43), SK_MAKE },	/* F9 */
	{ CODE(0x70), SK_COMPILE },	/* Alt+F9 */
	{ CODE(0x44), SK_MENU },	/* F10 */
	{ CODE(0x6E), SK_PREVIOUS_MESSAGE },	/* Alt+F7 */
	{ CODE(0x6F), SK_NEXT_MESSAGE },	/* Alt+F8 */
	{ CODE(0x66), GO_RUN },	/* Ctrl+F9 */
	{ CODE(0x5F), ORDER_RESET },	/* Ctrl+F2 */
	{ CODE(0x6C), ORDER_INSPECT },	/* Alt+F5 */
	{ CODE(0x41), SK_TRACE },	/* F7 */
	{ CODE(0x42), SK_STEP },	/* F8 */
	{ CODE(0x62), ORDER_ADD_WATCH },	/* Ctrl+F5 */
	{ CODE(0x3F), ORDER_TOGGLE_BREAKPOINT },	/* F5 */
	{ CODE(0x3B), SK_HELP },	/* F1 */
	{ CODE(0x68), SK_PREVIOUS_TOPIC },	/* Alt+F1 */
	{ CODE(0x5E), SK_HELP_ON_WORD },	/* Ctrl+F1 */
	{ CODE(0x54), SK_HELP_INDEX },	/* Shift+F1 */
	{ CODE(0x57), ORDER_CASCADE },	/* Shift+F4 */
	{ CODE(0x58), ORDER_TILE },	/* Shift+F5 */
	{ CODE(0x61), SK_CLOSE },	/* Ctrl+F4 */
	{ CODE(0x78), ORDER_WINDOW_1 },	/* Alt+1 */
	{ CODE(0x79), ORDER_WINDOW_1 + 1 },	/* Alt+2 */
	{ CODE(0x7A), ORDER_WINDOW_1 + 2 },	/* Alt+3 */
	{ CODE(0x7B), ORDER_WINDOW_1 + 3 },	/* Alt+4 */
	{ CODE(0x7C), ORDER_WINDOW_1 + 4 },	/* Alt+5 */
	{ CODE(0x7D), ORDER_WINDOW_1 + 5 },	/* Alt+6 */
	{ CODE(0x7E), ORDER_WINDOW_1 + 6 },	/* Alt+7 */
	{ CODE(0x7F), ORDER_WINDOW_1 + 7 },	/* Alt+8 */
	{ CODE(0x80), ORDER_WINDOW_1 + 8 },	/* Alt+9 */
	{ CODE(0x81), ORDER_WINDOW_LIST },	/* Alt+0 */
	{ NEW_KEY(5), ORDER_MENU + BAR_SYSTEM },	/* Alt+Space */
	{ CODE(0x21), ORDER_MENU + BAR_FILE },	/* Alt+F */
	{ CODE(0x12), ORDER_MENU + BAR_EDIT },	/* Alt+E */
	{ CODE(0x1F), ORDER_MENU + BAR_SEARCH },	/* Alt+S */
	{ CODE(0x13), ORDER_MENU + BAR_RUN },	/* Alt+R */
	{ CODE(0x2E), ORDER_MENU + BAR_COMPILE },	/* Alt+C */
	{ CODE(0x20), ORDER_MENU + BAR_DEBUG },	/* Alt+D */
	{ CODE(0x19), ORDER_MENU + BAR_PROJECT },	/* Alt+P */
	{ CODE(0x18), ORDER_MENU + BAR_OPTIONS },	/* Alt+O */
	{ CODE(0x11), ORDER_MENU + BAR_WINDOW },	/* Alt+W */
	{ CODE(0x23), ORDER_MENU + BAR_HELP },	/* Alt+H */
	{ CODE(0x6B), ORDER_QUIT },	/* Alt+F4 */
	{ NEW_KEY(4), ORDER_CUT },	/* Shift+Del */
	{ NEW_KEY(2), ORDER_PASTE },	/* Shift+Ins */
	{ NEW_KEY(1), ORDER_COPY },	/* Ctrl+Ins */
	{ NEW_KEY(3), ORDER_CLEAR },	/* Ctrl+Del */
	{ CODE(0x62), ORDER_SIZE_MOVE },	/* Ctrl+F5 */
	{ NEW_KEY(17), SHIFT_F2 },	/* Ctrl+F2 */
	{ NEW_KEY(18), SHIFT_F3 },	/* Ctrl+F3 */
	{ NEW_KEY(19), SHIFT_F4 },	/* Ctrl+F4 */
	{ NEW_KEY(20), SHIFT_F5 },	/* Ctrl+F5 */
	{ NEW_KEY(21), SHIFT_F6 },	/* Ctrl+F6 */
	{ NEW_KEY(22), SHIFT_F7 },	/* Ctrl+F7 */
	{ NEW_KEY(23), SHIFT_F8 },	/* Ctrl+F8 */
	{ NEW_KEY(24), SHIFT_F9 },	/* Ctrl+F9 */
	{ NEW_KEY(25), SHIFT_F10 },	/* Ctrl+F10 */
	{ 0, NO_MEANING }	/* any other key */
};
struct keyMeaning *keyMap = alternateMeanings;

/* the letter of a key that is typed with Alt, by its scan code; 0 is none */
char altLetters[] = {
	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
	'Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P', 0, 0, 0, 0,
	'A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', 0, 0, 0, 0, 0,
	'Z', 'X', 'C', 'V', 'B', 'N', 'M'
};

/* the scan codes of the keys with NEW_KEY(1), (2) and so on */
char ideKeys[] = {
	0x52, 0x52, 0x53, 0x53, 0x39, 0x48, 0x4B, 0x4D, 0x50, 0x47, 0x4F, 0x49, 0x51, 0x0E, 0x0E, 0x3B,
	0x3C, 0x3D, 0x3E, 0x3F, 0x40, 0x41, 0x42, 0x43, 0x44
};
/* the number that Windows has for a key, by scan code; behind the keys themselves come the codes that the BIOS has for them with Shift, Ctrl and
   Alt */
char windowsKeys[] = {
	0x00, 0x1B, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x30, 0x6D, 0x6B, 0x08, 0x09,
	0x51, 0x57, 0x45, 0x52, 0x54, 0x59, 0x55, 0x49, 0x4F, 0x50, 0x5B, 0x5D, 0x0D, 0x00, 0x41, 0x53,
	0x44, 0x46, 0x47, 0x48, 0x4A, 0x4B, 0x4C, 0x00, 0x00, 0x00, 0x00, 0x6C, 0x5A, 0x58, 0x43, 0x56,
	0x42, 0x4E, 0x4D, 0x6C, 0x6E, 0x6F, 0x00, 0x6A, 0x00, 0x20, 0x00, 0x70, 0x71, 0x72, 0x73, 0x74,
	0x75, 0x76, 0x77, 0x78, 0x79, 0x00, 0x00, 0x24, 0x26, 0x21, 0x6D, 0x25, 0x29, 0x27, 0x6B, 0x23,
	0x28, 0x22, 0x2D, 0x2E, 0x70, 0x71, 0x72, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x79, 0x70, 0x71,
	0x72, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x79, 0x70, 0x71, 0x72, 0x73, 0x74, 0x75, 0x76, 0x77,
	0x78, 0x79, 0x2A, 0x25, 0x27, 0x23, 0x22, 0x24, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38,
	0x39, 0x30, 0x00, 0x00, 0x21, 0x7A, 0x7B, 0x7A, 0x7B, 0x7A, 0x7B, 0x7A, 0x7B, 0x26, 0x6D, 0x29,
	0x6B, 0x28, 0x2D, 0x2E, 0x09, 0x00, 0x00, 0x24, 0x26, 0x21, 0x00, 0x25, 0x29, 0x27, 0x00, 0x23,
	0x28, 0x22, 0x2D, 0x2E, 0x00, 0x09
};
