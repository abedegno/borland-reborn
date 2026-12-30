/* KEYS.C: the keys that the editor and the environment use themselves. The table is more than
 * TEMC needs, and scanLetters is not used at all, so the module was probably the environment's
 * own. */
/* opts: -mc -N -d -K -O -Z -G -y */
/* opts101: -mc -d -K -O -Z -G */
#include "CONFIG.H"

/* First the editor's keys, up to F3 (3D00h), where the environment's own begin; initActions()
 * skips the first part. The editor's commands here are numbers of
 * its own, not the codes of predefined[] in ACTIONS.C. The environment's are the CMD_ numbers; those
 * that no name in predefined[] has are left as numbers. The keys with a low byte of 0FFh are the ones the
 * environment's keyboard handler makes, as the BIOS has no code for them (bc20/xloader's
 * KEYS.ASM): 01FFh Ctrl-Ins, 02FFh Shift-Ins, 03FFh Ctrl-Del, 04FFh Shift-Del, 05FFh Alt-Space,
 * 06FFh to 09FFh Shift with Up, Left, Right and Down, 0AFFh to 0DFFh Shift with Home, End, PgUp
 * and PgDn. (0FFFFh is not one of them; what it stands for is not known.) */
#ifdef TC101
#define ED(command)	((command) - 1)	/* the editor of 1.01 has one command less, before all of these */
#else
#define ED(command)	(command)
#endif

HOTKEY keyTable[] = {
	{ 0x4800, ED(19) }, { 0x0005, ED(19) }, { 0x06FF, ED(23) }, { 0x5000, ED(20) },
	{ 0x0018, ED(20) }, { 0x09FF, ED(24) }, { 0x4B00, ED(21) }, { 0x0013, ED(21) },
	{ 0x07FF, ED(25) }, { 0x7300, ED(27) }, { 0x4D00, ED(22) }, { 0x0004, ED(22) },
	{ 0x08FF, ED(26) }, { 0x7400, ED(28) }, { 0x000D, ED(29) }, { 0x001B, ED(30) },
	{ 0x4700, ED(34) }, { 0x0001, ED(34) }, { 0x0AFF, ED(35) }, { 0x4F00, ED(36) },
	{ 0x0006, ED(36) }, { 0x0BFF, ED(37) }, { 0x4900, ED(38) }, { 0x0012, ED(38) },
	{ 0x0CFF, ED(39) }, { 0x5100, ED(40) }, { 0x0003, ED(40) }, { 0x0DFF, ED(41) },
	{ 0x8400, ED(44) }, { 0x7600, ED(45) }, { 0x0008, ED(33) }, { 0x5200, ED(31) },
	{ 0x0016, ED(31) }, { 0x5300, ED(32) }, { 0x0007, ED(32) }, { 0x0019, ED(59) },
	{ 0x000E, ED(60) }, { 0x5300, ED(32) }, { 0x0007, ED(32) }, { 0x0019, ED(59) },
	{ 0x000E, ED(60) }, { 0x2A00, ED(49) }, { 0x1D00, ED(50) }, { 0x3800, ED(51) },
	{ 0x4500, ED(46) }, { 0x4600, ED(48) }, { 0x3A00, ED(47) }, { 0x0009, ED(62) },
	{ 0x0F00, ED(63) }, { 0x3200, ED(77) }, { 0xC000, ED(66) }, { 0xC100, ED(67) },
	{ 0xC200, ED(68) }, { 0xC300, ED(69) }, { 0xC400, -122 }, { 0xC800, ED(71) },
	{ 0xCC00, -122 }, { 0xF200, ED(64) }, { 0xF100, ED(65) }, { 0xFFFF, ED(52) },
	{ 0x7700, ED(53) }, { 0x8400, ED(53) }, { 0x7500, ED(54) }, { 0x7600, ED(54) },
	{ 0x1700, ED(61) },

	/* the environment's */
	{ 0x3D00, CMD_OPEN_FILE },		/* F3 */
	{ 0x3C00, -113 },			/* F2 */
	{ 0x4000, CMD_NEXT_WINDOW },		/* F6 */
	{ 0x6D00, CMD_80 },			/* Alt-F6 */
	{ 0x3F00, CMD_ZOOM_WINDOW },		/* F5 */
	{ 0x4300, CMD_MAKE_PROJECT },		/* F9 */
	{ 0x7000, CMD_COMPILE_FILE },		/* Alt-F9 */
	{ 0x4400, CMD_MENU },			/* F10 */
	{ 0x6E00, CMD_PREV_ERROR },		/* Alt-F7 */
	{ 0x6F00, CMD_NEXT_ERROR },		/* Alt-F8 */
	{ 0x6600, CMD_RUN_PROGRAM },		/* Ctrl-F9 */
	{ 0x3E00, CMD_RUN_TO_HERE },		/* F4 */
	{ 0x5F00, CMD_RESET_PROGRAM },		/* Ctrl-F2 */
	{ 0x6000, CMD_VIEW_CALL_STACK },	/* Ctrl-F3 */
	{ 0x6B00, CMD_INSPECT },		/* Alt-F4 */
	{ 0x6100, CMD_MODIFY },			/* Ctrl-F4 */
	{ 0x4100, CMD_TRACE },			/* F7 */
	{ 0x4200, CMD_STEP },			/* F8 */
	{ 0x6400, CMD_ADD_WATCH },		/* Ctrl-F7 */
	{ 0x6500, CMD_SET_BREAKPOINT },		/* Ctrl-F8 */
	{ 0x3B00, CMD_HELP },			/* F1 */
	{ 0x6800, CMD_LAST_HELP },		/* Alt-F1 */
	{ 0x5E00, -122 },			/* Ctrl-F1 */
	{ 0x5400, -120 },			/* Shift-F1 */
	{ 0x6C00, CMD_VIEW_USER_SCREEN },	/* Alt-F5 */
	{ 0x6A00, CMD_CLOSE_WINDOW },		/* Alt-F3 */
	{ 0x7800, CMD_GOTO_WINDOW1 },		/* Alt-1 */
	{ 0x7900, CMD_GOTO_WINDOW2 },		/* Alt-2 */
	{ 0x7A00, CMD_GOTO_WINDOW3 },		/* Alt-3 */
	{ 0x7B00, CMD_GOTO_WINDOW4 },		/* Alt-4 */
	{ 0x7C00, CMD_GOTO_WINDOW5 },		/* Alt-5 */
	{ 0x7D00, CMD_GOTO_WINDOW6 },		/* Alt-6 */
	{ 0x7E00, CMD_GOTO_WINDOW7 },		/* Alt-7 */
	{ 0x7F00, CMD_GOTO_WINDOW8 },		/* Alt-8 */
	{ 0x8000, CMD_GOTO_WINDOW9 },		/* Alt-9 */
	{ 0x8100, CMD_WINDOW_LIST },		/* Alt-0 */
	{ 0x05FF, CMD_SYSTEM_MENU },		/* Alt-Space */
	{ 0x2100, CMD_FILE_MENU },		/* Alt-F */
	{ 0x1200, CMD_EDIT_MENU },		/* Alt-E */
	{ 0x1F00, CMD_SEARCH_MENU },		/* Alt-S */
	{ 0x1300, CMD_RUN_MENU },		/* Alt-R */
	{ 0x2E00, CMD_COMPILE_MENU },		/* Alt-C */
	{ 0x2000, CMD_DEBUG_MENU },		/* Alt-D */
	{ 0x1900, -66 },			/* Alt-P */
	{ 0x1800, CMD_OPTIONS_MENU },		/* Alt-O */
	{ 0x1100, CMD_WINDOW_MENU },		/* Alt-W */
	{ 0x2300, CMD_HELP_MENU },		/* Alt-H */
	{ 0x2D00, CMD_QUIT },			/* Alt-X */
	{ 0x04FF, CMD_CLIP_CUT },		/* Shift-Del */
	{ 0x02FF, CMD_CLIP_PASTE },		/* Shift-Ins */
	{ 0x01FF, CMD_CLIP_COPY },		/* Ctrl-Ins */
	{ 0x03FF, CMD_CLIP_CLEAR },		/* Ctrl-Del */
	{ 0x6200, -74 },			/* Ctrl-F5 */
	{ 0x5500, -56 },			/* Shift-F2 */
	{ 0x5600, -55 },			/* Shift-F3 */
	{ 0x5700, -54 },			/* Shift-F4 */
	{ 0x5800, -53 },			/* Shift-F5 */
	{ 0x5900, -52 },			/* Shift-F6 */
	{ 0x5A00, -51 },			/* Shift-F7 */
	{ 0x5B00, -50 },			/* Shift-F8 */
	{ 0x5C00, -49 },			/* Shift-F9 */
	{ 0x5D00, -48 },			/* Shift-F10 */
	{ 0x0000, -1 }				/* the end */
};

/* the table to search; it starts at F3 after initActions() */
HOTKEY *hotKeys = keyTable;

/* the letter on each key, by scan code; not used in TEMC */
char scanLetters[] =
	"\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0QWERTYUIOP\0\0\0\0ASDFGHJKL\0\0\0\0\0ZXCVBNM";
