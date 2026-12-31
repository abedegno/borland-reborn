/* td286l: 01D0 */
/* td286l part: 000C-028F */
/* td286l bc30: 01E2 */
/* td286l bc30 part: 000E-0291 */
/* td286l bc30 data: _BSS~168A */
/* td286l opts: -mm -O -Z -B -Tm5 */
/* td286l data: _BSS~1452 */
/* KEYSREAL.C: the last of Borland's modules of TD286L: the handler of INT 16h in real mode, which records the keys that the
   program reads, or gives it recorded ones. The handler is TD.EXE's of KEYHOOK.C. The functions before it are those of KEYLOG.C
   that it needs, changed: the buffer is in the block that the two halves share (realPart, PROTECT.H), and they never read or
   write the file with the keys, which only the debugger does while the program stands still. So at the end of the buffer
   nothing more is recorded, and nothing more is played back.
   Inferred: the name of the file, and that the handler came from the same source */
#include <dos.h>
#include "VECTORS.H"
#include "KEYLOG.H"
#include "PROTECT.H"

#define KEYS		256		/* in the buffer */

/* words of a recording that are no keys; KEYLOG.C writes them, too */
#define LOG_SHIFTS	-1		/* the state of the shift keys follows (SHIFT_STATE) */
#define LOG_END		-2
#define LOG_STOP	-3		/* the program has stopped: three words follow */

extern realPart shared;			/* the block; TD286L.C has it */
extern char inDebugger;			/* the debugger runs, and not the program; SWITREAL.C */

/* KEYLOG.H names these for the debugger, which reaches the block through a pointer */
#undef recordsKeys
#undef playsKeys
#undef inHook
#define recordsKeys	shared.recordsKeys
#define playsKeys	shared.playsKeys
#define inHook		shared.inHook
#define lastShifts	shared.lastShifts
#define keyPosition	shared.keyPosition
#define currentKey	(*(int **)&shared.currentKey)	/* the block is in DGROUP: here the offset is enough */
#define keysEnd		(shared.keys + KEYS)

/* the next word of the recording, or 0 when there is none. TAKE: go on behind it */
int far playWord(int take)
{
	int key;

	if (!playsKeys || keyPosition >= shared.playEnd || currentKey >= keysEnd)
		return 0;
	key = *currentKey;
	if (take) {
		keyPosition++;
		currentKey++;
	}
	return key;
}

/* the next key; passes over stops, and takes the state of the shift keys on the way */
static int near playNext(int take)
{
	int key = playWord(0);

	if (playsKeys != 0) {
		if (key == LOG_END)
			key = 0;
		else if (key == LOG_STOP) {
			keyPosition++;
			currentKey++;
			playWord(1);
			playWord(1);
			playWord(1);
			key = playNext(take);
		} else {
			if (take || key == LOG_SHIFTS) {
				keyPosition++;
				currentKey++;
			}
			if (key == LOG_SHIFTS) {
				lastShifts = playNext(1);
				key = playNext(take);
			}
		}
	}
	return key;
}

/* the program calls INT 16h, and is to get what the recording has */
int far playKey(void)
{
	inHook++;
	switch (callersAX >> 8) {	/* match: the answer stays in AX */
	case READ_KEY:
	case READ_KEY + ENHANCED:
		playNext(1);
		break;
	case PEEK_KEY:
	case PEEK_KEY + ENHANCED:
		playNext(0);
		break;
	default:				/* SHIFT_STATE */
		_AX = lastShifts;
	}
	inHook--;
}

/* one word more into the buffer */
void far recordKey(int key)
{
	if (recordsKeys != 0 && currentKey < keysEnd) {
		*currentKey++ = key;
		keyPosition++;
	}
}

/* the program has called INT 16h */
int far keyRead(void)
{
	char function = callersAX >> 8;

	inHook++;
	if (function == READ_KEY || function == READ_KEY + ENHANCED)
		recordKey(returnedAX);
	else if (function == SHIFT_STATE && returnedAX != lastShifts) {
		recordKey(LOG_SHIFTS);
		recordKey(returnedAX);
		lastShifts = returnedAX;
	}
	inHook--;
	return returnedAX;
}

#include "KEYHOOK.C"
