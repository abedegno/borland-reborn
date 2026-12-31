/* KEYS.H: keys and macros (KEYS.C) */
#ifndef KEYS_H
#define KEYS_H

#include "TD.H"

/* ---- keys: the BIOS's scan code and character; ordinary characters without their scan code.
   Alt and a letter: 110h for Q to 132h for M, in the order of the keyboard; Alt and a digit: 178h to 181h */

#define K_CTRL_A	1
#define K_CTRL_C	3
#define K_CTRL_D	4
#define K_CTRL_E	5
#define K_CTRL_F	6
#define K_CTRL_G	7
#define K_CTRL_H	8
#define K_CTRL_L	0xC
#define K_CTRL_N	0xE
#define K_CTRL_R	0x12
#define K_CTRL_S	0x13
#define K_CTRL_X	0x18
#define K_CTRL_Y	0x19
#define K_ESC		0x1B
#define K_SHIFT_TAB	0x10F
#define K_ALT_Q		0x110
#define K_ALT_I		0x117
#define K_ALT_O		0x118
#define K_ALT_D		0x120
#define K_ALT_F		0x121
#define K_ALT_H		0x123
#define K_ALT_X		0x12D
#define K_ALT_M		0x132
#define K_F1		0x13B
#define K_F2		0x13C
#define K_F3		0x13D
#define K_F4		0x13E
#define K_F5		0x13F
#define K_F6		0x140
#define K_F7		0x141
#define K_F8		0x142
#define K_F9		0x143
#define K_F10		0x144
#define K_HOME		0x147
#define K_UP		0x148
#define K_PGUP		0x149
#define K_LEFT		0x14B
#define K_RIGHT		0x14D
#define K_END		0x14F
#define K_DOWN		0x150
#define K_PGDN		0x151
#define K_INS		0x152
#define K_DEL		0x153
#define K_SHIFT_F1	0x154
#ifdef BC30
#define K_SHIFT_F3	0x156
#define K_SHIFT_F4	0x157
#define K_CTRL_F1	0x15E
#endif
#define K_SHIFT_F6	0x159
#define K_CTRL_F2	0x15F
#define K_CTRL_F4	0x161
#define K_CTRL_F5	0x162
#define K_CTRL_F7	0x164
#define K_CTRL_F8	0x165
#define K_CTRL_F9	0x166
#define K_CTRL_F10	0x167
#define K_ALT_F1	0x168
#define K_ALT_F2	0x169
#define K_ALT_F3	0x16A
#define K_ALT_F4	0x16B
#define K_ALT_F5	0x16C
#define K_ALT_F6	0x16D
#define K_ALT_F7	0x16E
#define K_ALT_F8	0x16F
#define K_ALT_F9	0x170
#define K_ALT_F10	0x171
#define K_CTRL_LEFT	0x173
#define K_CTRL_RIGHT	0x174
#define K_CTRL_END	0x175
#define K_CTRL_PGDN	0x176
#define K_CTRL_HOME	0x177
#define K_ALT_1		0x178
#define K_ALT_9		0x180
#define K_ALT_0		0x181
#define K_ALT_MINUS	0x182
#define K_ALT_EQUALS	0x183
#define K_CTRL_PGUP	0x184
#define K_BACKSPACE	0xE08
#define K_TAB		0xF09
#define K_ENTER		0x1C0D
#define K_SPACE		0x3920
#define K_SHIFT_HOME	0x4737
#define K_SHIFT_UP	0x4838
#define K_SHIFT_PGUP	0x4939
#define K_SHIFT_LEFT	0x4B34
#define K_SHIFT_RIGHT	0x4D36
#define K_SHIFT_END	0x4F31
#define K_SHIFT_DOWN	0x5032
#define K_SHIFT_PGDN	0x5133

/* made up by the debugger */
#define K_MENU		0x200		/* the menus are wanted, or a key was a command */
#define K_ALT_BLANK	0x2000		/* by ownCode() */
#ifdef BC30
#define K_PASTE		0x2001		/* HK_PASTE in a dialog */
#define K_COPY		0x2002		/* HK_COPY: nothing for the installers */
#endif
#define K_CLICK		0x4000		/* the mouse was pressed and released on one place */
#define K_RIGHT_CLICK	0x4001		/* the same with a button other than the left one */
#define K_DOUBLE_CLICK	0x4002
#define K_PAGE_RIGHT	0x4003		/* the mouse has pressed a scroll bar */
#define K_PAGE_LEFT	0x4004
#define K_NONE		0x7FFF		/* the key was dealt with */
#define K_MOUSE		0x8000		/* the mouse is in the pane: the line is in the low byte, the column above it */

#ifdef BC30
/* the hot keys: from 3.0 on a command has a number, and hotKeys[] in KEYS.C says which key it has. The names tell what the keys do
   in Turbo Debugger */
#define HK_HELP		1
#define HK_LAST_HELP	2
#define HK_HELP_INDEX	3
#ifdef PROFILER
#define HK_AREA		4
#define HK_AREA_OPTIONS	5
#define HK_RESET	6
#define HK_MODULE	7
#define HK_ZOOM		8
#define HK_NEXT_WINDOW	9
#define HK_RUN		10
#define HK_CLOSE	11
#define HK_USER_SCREEN	12
#define HK_UNDO_CLOSE	13
#define HK_MOVE_RESIZE	14
#define HK_MENU_LINE	15
#define HK_LOCAL_MENU	16
#define HK_NEXT_PANE	17
#define HK_LEAVE	18
#define HK_CREATE_MACRO	19
#define HK_STOP_RECORDING 20
#define HK_ALT_BLANK	21
#define HK_COPY		22		/* these two have no key here */
#define HK_PASTE	23
#define HK_WINDOW0	24		/* Alt and a digit: a table of its own, up to 33 for Alt-9 */
#else
#define HK_BREAKPOINT	4
#define HK_BREAKPOINT_AT 5
#define HK_RESET	6
#define HK_MODULE	7
#define HK_HERE		8
#define HK_ZOOM		9
#define HK_NEXT_WINDOW	10
#define HK_TRACE	11
#define HK_STEP		12
#define HK_RUN		13
#define HK_CLOSE	14
#define HK_BACK		15
#define HK_USER_SCREEN	16
#define HK_UNDO_CLOSE	17
#define HK_TRACE_INSTRUCTION 18
#define HK_UNTIL_RETURN	19
#define HK_EXECUTE_TO	20
#define HK_EVALUATE	21
#define HK_MOVE_RESIZE	22
#define HK_ADD_WATCH	23
#define HK_MENU_LINE	24
#define HK_LOCAL_MENU	25
#define HK_NEXT_PANE	26
#define HK_LEAVE	27
#define HK_CREATE_MACRO	28
#define HK_STOP_RECORDING 29
#define HK_ALT_BLANK	30
#define HK_COPY		31
#define HK_PASTE	32
#define HK_WINDOW0	33		/* the same, up to 42 */
#endif
#endif

#define HAS_CHARACTER(key)	(((key) & 0xFF00) != 0x100)	/* not for F1, an arrow, or Alt and a letter; the character is the low byte */

/* the BIOS's shift flags */
#define SHIFT_SHIFT	3
#define SHIFT_CTRL	4
#define SHIFT_ALT	8
#define SHIFT_ALL	(SHIFT_SHIFT | SHIFT_CTRL | SHIFT_ALT)

/* ---- KEYS.C */
/* The debugger waits with keyWaits(), which does all that goes on meanwhile and gives the keys that work everywhere to
   their commands; readKey() then takes the key. Macros put their keys between these and the BIOS */
int far pascal altCharacter(int key);		/* the letter or digit that was pressed together with Alt, or 0 */
#ifdef BC30
extern int hotKeys[];			/* the key of each HK_ */
int far sizeOfHotKeys(void);		/* bytes */
int far hotKeyOf(int number);		/* the key of the command HK_NUMBER, or 0 */
char * far keyName(unsigned key);	/* as the menus show it: "Ctrl-F2". The text is good until the next call */
char * far hotKeyName(int number);	/* the name of the key of HK_NUMBER */
void far findHotKey(int key);		/* hotKey becomes the number of KEY, or 0 */
#endif
void far askLeave(void);
int far pascal readMacros(int file, int size);	/* 1 when they were read */
int far pascal readMacroKeys(int file, int size);
int far pascal writeMacros(int file);
int far fetchKey(void);			/* waits; from waitingKey, a macro, or the BIOS */
int far takeKey(void);			/* the same, and does what macros need: records the key, or runs its macro */
int far createMacro(void);		/* commands of the Options menu */
int far stopRecordingMacro(void);
int far deleteMacro(void);
int far deleteAllMacros(void);
int far peekKey(void);			/* the next key stays where it is; or 0 */
int far shiftKeys(void);		/* the BIOS's flags, SHIFT_ among them */
int far pascal ownCode(int key);	/* the BIOS's key as a K_ */

#ifdef BC30
#ifdef TD286
#define hotKey pressedHotKey		/* its name there has to fit the order of the variables */
#endif
extern int hotKey;			/* HK_ */
#endif
extern char macroState;			/* MACRO_ */
#define MACRO_NONE	0
#define MACRO_ASKS	1		/* the next key gets the new macro */
#define MACRO_RECORDS	2
#define MACRO_PLAYS	3
#define MACRO_DELETES	4		/* the next key loses its macro */

int far keyWaits(void);			/* does not wait: the next key, K_MENU, or 0 */
int far readKey(void);			/* waits, and takes the key; or K_MENU */
int far pascal isDeleteKey(int key);	/* Del or Ctrl-Y */
extern int waitingKey;			/* a key that comes before the others, or 0 */
int far biosKey(int function);		/* the BIOS's INT 16h (FARMEM.C) */
#define GET_KEY		0
#define KEY_WAITS	1
#define GET_SHIFTS	2

#endif
