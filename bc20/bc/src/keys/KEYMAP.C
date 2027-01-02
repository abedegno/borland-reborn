/* target: seg020 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 16 at 010A */
/* KEYMAP.C: what the keys mean to the menus and windows. A key is what the BIOS gives, the scan code in the high byte, or
   what MOUSEINT.ASM makes of the mouse */
#include "KEYS.H"

#define SCAN(key)	((unsigned char)((key) >> 8))
/* the right button of the mouse, as MOUSEINT.ASM has it */
#ifdef BC30
#define RIGHT_DOWN	CODE(0xE5)
#define RIGHT_TWICE	CODE(0xE7)
#else
#define RIGHT_DOWN	CODE(0xC4)
#define RIGHT_TWICE	CODE(0xCC)
#endif

/* scan codes */
#define SCAN_ESC	1
#define SCAN_BACKSPACE	14
#define SCAN_TAB	15
#define SCAN_ENTER	28
#define SCAN_M		50		/* the last letter in altLetters */
#define ALT_1		120		/* the BIOS has codes of its own for Alt+1 to Alt+0 */
#define ALT_0		129

/* the meaning of KEY, or -1 */
int far keyOf(int key)
{
	register struct keyMeaning *p = keyMap;

	do {
		if (!(p->key & 0xFF00)) {
			if ((key & 0xFF) == p->key) break;
		} else if (p->key == key) break;
		p++;
	} while (p->key);
	if (p->meaning == GIVEN_MEANING) return givenMeaning;
	if (p->meaning == GIVEN_COMMAND) return givenCommand;
	return p->meaning;
}

/* the letter or digit that was typed with Alt, or 0 */
int far altCharacter(unsigned key)
{
	register int c = 0;

	if (!(unsigned char)key && (key /= 256) > 0) {
		if (key <= SCAN_M)
			c = altLetters[key];
		else if (key >= ALT_1 && key <= ALT_0) {
			c = key - (ALT_1 - '1');
			if (c > '9') c = '0';
		}
	}
	return c;
}

/* the letter that was typed with Ctrl, or 0. Some keys give such a character without Ctrl */
int far ctrlCharacter(unsigned key)
{
	register int c = 0;

	switch (SCAN(key)) {
		case SCAN_ESC:
		case SCAN_BACKSPACE:
		case SCAN_TAB:
		case SCAN_ENTER:
			break;
		default:
			if ((unsigned char)key && (unsigned char)key < ' ') c = (unsigned char)key | 0x40;
	}
	return c;
}

/* what the right button of the mouse does: the user can choose it */
int far rightButton(void)
{
	register struct keyMeaning *p = keyMap;

	do
		if (p->key == RIGHT_DOWN || p->key == RIGHT_TWICE) break;
	while ((++p)->key);
	return p->meaning;
}

void far setRightButton(int meaning)
{
	register struct keyMeaning *p = keyMap;

	do
		if (p->key == RIGHT_DOWN || p->key == RIGHT_TWICE) p->meaning = meaning;
	while ((++p)->key);
}

#ifdef BC30
/* ---- keys for the editor of 3.0: a key of Windows with bits for Shift, Ctrl and Alt */
#define EDITOR_KEY	0x36B0
#define WITH_SHIFT	0x80
#define WITH_CTRL	0x100
#define WITH_ALT	0x200
/* the shifts, as the BIOS has them */
#define SHIFT_KEYS	3
#define CTRL_KEY	4
#define ALT_KEY		8

#define IDE_KEY		0xFF	/* the character of a key that MOUSEINT.ASM made: the other byte is a number from 1 */
#define GREY_KEY	0xE0	/* the character of the arrows and so on of a big keyboard */

/* what stands for KEY in the editor's tables (KEYLISTS.INC), or 0; SHIFTS is the state of the shift keys */
int far editorKeyOf(int key, int shifts)
{
	int code = 0;
	int scan = (unsigned char)((unsigned)key >> 8);
	int character = (unsigned char)key;
	int shift = SHIFT_KEYS & shifts;
	int ctrl = CTRL_KEY & shifts;
	int alt = ALT_KEY & shifts;

	if (character == IDE_KEY) {
		scan = ideKeys[scan - 1];
		code = windowsKeys[scan];
	} else if (!character || alt || shift && ctrl)
		code = windowsKeys[scan];
	else switch (scan) {
		case 0x0E:		/* Backspace, Tab and the grey *, - and + */
		case 0x0F:
		case 0x37:
		case 0x4A:
		case 0x4E:
			code = windowsKeys[scan];
			break;
		case 0x47: case 0x48: case 0x49:	/* the number keys */
		case 0x4B: case 0x4C: case 0x4D:
		case 0x4F: case 0x50: case 0x51:
		case 0x52: case 0x53:
			if (!(SHIFT_KEYS & shifts) && character && character != GREY_KEY) return character;
			code = windowsKeys[scan];
			break;
		default:
			return character;
	}
	if (code)
		return code + (SHIFT_KEYS & shifts ? WITH_SHIFT : 0) + (CTRL_KEY & shifts ? WITH_CTRL : 0) + (ALT_KEY & shifts ? WITH_ALT : 0) + EDITOR_KEY;
	return 0;
}
#endif
