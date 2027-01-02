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
