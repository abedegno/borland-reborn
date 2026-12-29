/* target: seg020 */
/* opts: -mm -p -Y -O -Z -d -y */
/* KEYMAP.C: what the keys mean to the menus and windows. A key is what the BIOS gives, the scan code in the high byte, or
   what MOUSEINT.ASM makes of the mouse */
#include "KEYS.H"

#define SCAN(key)	((unsigned char)((key) >> 8))
#define RIGHT_DOWN	0xC400
#define RIGHT_TWICE	0xCC00

extern struct keyMeaning {
	unsigned key;		/* with 0 in the high byte: any key with this character. 0 ends the table */
	int meaning;
} *keyMap;				/* DS:255E */
extern char altLetters[];		/* DS:2560: by the scan code, 0 is none */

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
		if (key <= 50)
			c = altLetters[key];
		else if (key >= 120 && key <= 129) {	/* Alt+1 to Alt+0 */
			c = key - (120 - '1');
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
		case 1:		/* Esc */
		case 14:	/* Backspace */
		case 15:	/* Tab */
		case 28:	/* Enter */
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
