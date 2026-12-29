/* opts: -ms -O -Z -k- -y -d */
/* ASK.C: questions, fatal errors, DOS's critical errors, and the keyboard */
#include <string.h>
#include <stdlib.h>
#include <ctype.h>
#include <dos.h>
#include "INSTALL.H"
#include "WINMAN.H"
#include "MESSAGES.H"

int aborting = 0;		/* not 0: the user has chosen to abort; no more questions */
int hardguard = 0;		/* harderror() keeps errors to itself */
int hardrethrow = 0;		/* harderror() goes back to the last guarded() after the question */

static char *fatals[] = { fatal_none, fatal_memory, fatal_internal, fatal_window, fatal_subdirs };

/* the texts of DOS's critical errors 0 to 12, then: another, a disk's, a device's */
static char *harderrors[] = {
	hard_protected, hard_unit, hard_notready, hard_critical, hard_data, hard_critical, hard_seek, hard_media,
	hard_sector, hard_paper, hard_write, hard_read, hard_failure, hard_critical, hard_fat, hard_device
};
#define HARD_OTHER	13
#define HARD_FAT	14
#define HARD_DEVICE	15

#define NOKEY (-2)
static int pushedkey = NOKEY;	/* nextkey() gives this first */
static int keydepth = 0;	/* how many getkey()s are running */

char hardquestion[81];		/* ask()'s question, complete */
char errormessage[80];		/* harderror()'s */
char hardname[9];		/* the device that has the error */
void interrupt (*old24)();	/* DOS's handler of critical errors */

/* show a question in a window in the middle of the screen */
void askwindow(char *text)
{
	unsigned window;
	int width;

	width = strlen(text) + 2;
	window = wopen(40 - (width >> 1) - 1, 13, (width >> 1) + 41, 15, BORDER_SINGLE, askcolor[palette], askcolor[palette],
		CURSOR_OFF, 1);
	wgoto(2, 1);
	wputs(text);
	wshow(window);
}

/* ask a question, with name in the place of $, until one of the keys is pressed. okkeys: return.
   failkeys: go back to the last guarded(). abortkeys: the same, and give up the installation */
int ask(char *text, char *name, char *failkeys, char *okkeys, char *abortkeys)
{
	int j;
	char key;
	int i, n;

	if (aborting)
		rethrow();
	for (i = 0, n = 0; text[i]; i++)
		if (text[i] == '$')
			for (j = 0; name[j]; j++)
				hardquestion[n++] = name[j];
		else
			hardquestion[n++] = text[i];
	hardquestion[n] = 0;
	askwindow(hardquestion);
	while (keywaiting(KEYBOARD_STATUS))
		nextkey();
	do
		key = toupper(getkey());
	while (!strchr(abortkeys, key) && !strchr(okkeys, key) && !strchr(failkeys, key));
	wclose();
	if (strchr(failkeys, key))
		rethrow();
	if (strchr(abortkeys, key)) {
		aborting = 1;
		rethrow();
	}
	return 0;
}

/* close the windows, show an error, wait for Esc, and go back to main()'s setjmp() */
int fatal(int error)
{
	char wincode;
	char text[82];

	wincode = wtakeerror();
	wend(0);
	winit(text, 81, 11, borders, 6);
	strcpy(text, fatals[error]);
	strcat(text, presskey_esc);
	askwindow(text);
	while (keywaiting(KEYBOARD_STATUS))
		nextkey();
	while (getkey() != KEY_ESC)
		;
	wclose();
	aborting = 1;
	longjmp(quit, 1);
	return 1;
}

/* copy the name of a device driver, without the blanks after it */
void devicename(char *to, char far *from)
{
	int i;
	char c;

	for (i = 0; i < 8; i++) {
		c = *from++;
		if (c == ' ')
			break;
		*to++ = c;
	}
	*to = 0;
}

/* DOS's critical errors come here (harderr()). error, ax, bp and si are what DOS gives: ax has the drive and, in its
   highest bit, that the error is not a disk's; bp:si is the header of the driver. Returns what DOS shall do */
int harderror(int error, int ax, int bp, int si)
{
	char far *device;
	char *name;
	char *text;
	char *to;

	name = hardname;
	to = errormessage;
	if (ax & 0x8000) {
		_ES = bp;
		device = MK_FP(_ES, si);
		if (device[5] & 0x80) {	/* a character device; else it is a disk, and its FAT in memory is bad */
			devicename(hardname, device + 10);
			error = HARD_DEVICE;
		} else
			error = HARD_FAT;
	} else if (error < 0 || error > 12)
		error = HARD_OTHER;
	for (text = harderrors[error]; *text; text++)
		switch (*text) {
		case '@':
			*to++ = ax + 'A';
			break;
		case '$':
			while (*name)
				*to++ = *name++;
			break;
		default:
			*to++ = *text;
		}
	*to = 0;
	strcat(to, ask_abort_retry);
	if (hardguard)
		if (guarded())
			return 2;	/* the program that is running ends */
	ask(errormessage, 0, key_abort_esc, key_retry, 0);
	if (hardrethrow)
		rethrow();
	if (hardguard)
		unguard();
	hardresume(1);		/* try again */
	return 1;
}

/* from now on harderror() gets the critical errors */
void sethard(void)
{
	old24 = getvect(0x24);
	harderr(harderror);
}

/* undo sethard() */
void resethard(void)
{
	setvect(0x24, old24);
}

/* wait for a key; 0 is the first half of a key that has two */
int nextkey(void)
{
	int key;

	do {
		if (pushedkey != NOKEY) {
			key = pushedkey;
			pushedkey = NOKEY;
			break;
		}
		_AX = 0x700;		/* DOS: a key, without echo and without a look at Ctrl-C */
		geninterrupt(0x21);
		_AH ^= _AH;
		key = _AX;
		pushedkey = NOKEY;
	} while (key > 0x80);
	return key;
}

/* give a key back */
int pushkey(register int key)
{
	pushedkey = key;
	return key;
}

/* wait for a key; one that has two halves is the second + 80h. Ctrl-C asks whether to abort */
int getkey(void)
{
	int key;

	keydepth++;
	if ((key = nextkey()) == 0)
		key = nextkey() + 0x80;
	if (guarded()) {
		keydepth = 0;
		rethrow();
	}
	if (key == KEY_CTRLC && keydepth == 1)
		ask(ask_abort, 0, 0, key_no_esc, key_yes);
	unguard();
	keydepth--;
	return key;
}
