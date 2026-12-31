/* target: seg016 */
/* tdw: seg041_0D30 */
/* td286: seg085 */
/* td286 bc30: seg089 */
/* td286 opts: -B -Tm5 -TjNOSMART */
/* opts: -mm -O -d -Y -Z -B -Tm5 */
/* tdw bc30: seg053_0FD0 */
/* tdw bc30 opts: -mm -2 -WS -O -d -Z -v -Fc -B -Tm5 */
/* td bc30: seg016 */
/* also at: 05FB 0686 0692 */
/* match: -B, though nothing here needs TASM: the relocations of TD.EXE are in the order that TASM gives them */
/* KEYLOG.C: keeps what the program reads from the keyboard in the file PROGRAM.TDK, so that a run can be repeated up to
   any place where the program has stopped. While it is repeated, the old recording is read from PROGRAM.TDK, and the
   new one goes to PROGRAM.TK2, which takes its name afterwards. KEYHOOK.C has the handler of interrupt 16h */
#include <dos.h>
#include <io.h>
#include <fcntl.h>
#include <sys\stat.h>
#include "PRIVATE.H"
#include "FILES.H"
#include "KEYLOG.H"
#include "RUN.H"
#include "SYMTAB.H"
#ifndef BC30
#include "REMOTE.H"
#endif
#include "HISTWIN.H"
#include "CONFIG.H"

/* variables that the headers declare */
#ifndef TD286			/* there the flags are in the block shared with real mode */
char inHook;
#endif

int rename(const char *from, const char *to);

/* a recording is a list of words: keys as the BIOS gives them, and these */
#define LOG_SHIFTS	-1		/* the state of the shift keys follows (SHIFT_STATE) */
#define LOG_END		-2
#define LOG_STOP	-3		/* the program has stopped: three words follow, its address and programState */

#define DOS_ACTIVE_FLAG	0x34		/* function of INT 21h: ES:BX is the address of the byte that tells whether DOS is at work */

#define KEYS		256		/* in the buffer */
#define STOPS		512

typedef struct {
	address at;			/* the segment without the one where the program was loaded */
	int keys;			/* keyPosition when it stopped */
	char state;
} keyStop;

char hookKeyboard = 0;
#ifndef TD286
char recordsKeys = 0;
char playsKeys = 0;
#endif
#ifndef TD286
static unsigned playEnd = -1;		/* keyPosition where the playback ends */
#endif
static char stopsWrap = 0;		/* there were more than STOPS: the oldest are written over */

#ifdef TD286
#define currentKey	real->currentKey	/* the handler of interrupt 16h is in the part that stays in real mode, and uses these */
#define keyMemory	real->keys
#define lastShifts	real->lastShifts
#define keyPosition	real->keyPosition
#define playEnd		real->playEnd
#else
ONLY_HERE int lastShifts;
static int far *keyMemory;
static int far *currentKey;			/* the next one in the buffer */
static unsigned keyPosition;		/* words recorded or played back */
#endif
static int keyLog;
static int oldLog;			/* PROGRAM.TDK while keyLog is PROGRAM.TK2; otherwise 0 */
static long partStart;		/* of the buffer, in the file */
static long fileEnd;
static keyStop far *stops;
static keyStop far *freeEntry;		/* where the next one goes */
static char *nameOfKeys;			/* PROGRAM.TDK */
static char *newKeyPath;			/* PROGRAM.TK2 */
char far *dosActive;

int far nextKey(void);

/* These calls of DOS can come while the program itself is in one. So the files are used with the PSP of the debugger, and the
   number of the program's function is kept over them */
#if defined(TDW) || defined(TD286)	/* these two leave the PSP as it is */
#define useOwnPsp(psp)
#define usePspAgain(psp)
#else
#ifdef BC30
#define useOwnPsp(psp)		psp = getPsp(); if (psp != ourPsp) setPsp(ourPsp)
#else
#define useOwnPsp(psp)		if ((psp = getPsp()) != ourPsp) setPsp(ourPsp)
#endif
#define usePspAgain(psp)	if (psp != ourPsp) setPsp(psp)
#endif
#if defined(TDW) && defined(BC30)	/* and this one the number of the function, too */
#define dosBusy()		0
#define setDosFunction(function)
#endif

/* fill the buffer from the file */
static void near readKeys(void)
{
	int n;
#if !defined(TDW) && !defined(TD286)
	register int psp;	/* match: register */
#endif
#if defined(BC30) && !defined(TD286)
#ifndef TDW
	int function = getDosFunction();
#endif
#else
	register int function = getDosFunction();	/* match: register */
#endif

	useOwnPsp(psp);
	*keyMemory = LOG_END;
	currentKey = keyMemory;
	partStart = lseek(keyLog, 0L, SEEK_CUR);
	n = smallerLong((long)(KEYS * sizeof(int)), fileEnd - partStart);
	farRead(keyLog, keyMemory, n);
	usePspAgain(psp);
	setDosFunction(function);
}

void far startPlayback(void)
{
	if (hookKeyboard != 0) {
		if (oldLog != 0) {
			close(keyLog);
			unlink(newKeyPath);
			dispose(newKeyPath);
			keyLog = oldLog;
			oldLog = 0;
		}
		fileEnd = lseek(keyLog, 0L, SEEK_CUR);
		lseek(keyLog, 0L, SEEK_SET);
		readKeys();
		freeEntry = stops;
		keyPosition = 0;
		lastShifts = 0;
		inHook = 0;
		playsKeys++;
	}
}

/* one word of the recording */
int far nextKey(void)
{
	int key;

	if (currentKey >= keyMemory + KEYS)
		readKeys();
	key = *currentKey;
	keyPosition++;
	currentKey++;
	return key;
}

/* fill stops[] from the old recording */
static void near readStops(void)
{
	int key, file;

	if (oldLog != 0) {
		file = keyLog;
		keyLog = oldLog;
		fileEnd = lseek(keyLog, 0L, SEEK_END);
		lseek(keyLog, 0L, SEEK_SET);
		readKeys();
		for (;;) {
			key = nextKey();
			if (key == LOG_END)
				break;
			if (key == LOG_STOP) {
				freeEntry->keys = keyPosition + 3;
				freeEntry->at.offset = nextKey();
				freeEntry->at.segment = nextKey();
				freeEntry->state = nextKey();
				if (++freeEntry >= stops + STOPS) {
					freeEntry = stops;
					stopsWrap = 1;
				}
			}
		}
		keyLog = file;
	}
}

/* record from now on. When there is a recording already, the new one goes to PROGRAM.TK2.
   bug (read, not run): open() gives -1, and not 0, when a file cannot be made */
void far startRecording(void)
{
	if (nameOfKeys == 0)
		if ((nameOfKeys = newNameWith("tdk")) == 0)
			hookKeyboard = 0;
	if (hookKeyboard != 0) {
		freeEntry = stops;
		if (fileFound(nameOfKeys) && (newKeyPath = newNameWith("tk2")) != 0) {
			oldLog = open(nameOfKeys, O_BINARY | O_RDWR);
			keyLog = open(newKeyPath, O_BINARY | O_CREAT | O_TRUNC | O_RDWR, S_IREAD | S_IWRITE);
			readStops();
		} else
			keyLog = open(nameOfKeys, O_BINARY | O_CREAT | O_TRUNC | O_RDWR, S_IREAD | S_IWRITE);
		if (keyLog != 0) {
			recordsKeys++;
			currentKey = keyMemory;
			keyPosition = 0;
			lastShifts = 0;
			inHook = 0;
		}
	}
}

static void near writeKeys(void)
{
#ifndef TDW
	int psp;
#endif
#if !defined(TDW) || !defined(BC30)
	int function;
#endif

	if (currentKey != keyMemory) {
#if !defined(TDW) || !defined(BC30)
		function = getDosFunction();
#endif
		useOwnPsp(psp);
		farWrite(keyLog, keyMemory, (currentKey - keyMemory) * sizeof(int));
		currentKey = keyMemory;
		usePspAgain(psp);
		setDosFunction(function);
	}
}

void far stopRecording(void)
{
	if (recordsKeys != 0) {
		recordKey(LOG_END);
		writeKeys();
		recordsKeys = 0;
	}
}

/* the new recording takes the place of the old one */
static void near replaceOld(void)
{
	close(oldLog);
	close(keyLog);
	unlink(nameOfKeys);
	rename(newKeyPath, nameOfKeys);
}

void far closeKeyLog(void)
{
	programState = PS_REPLAYED;
	logStop(&programCounter);
	stopRecording();
	if (oldLog != 0 && keyLog != 0)
		replaceOld();
}

void far recordKey(int key)
{
	if (recordsKeys != 0 && currentKey < keyMemory + KEYS) {
		*currentKey++ = key;
		keyPosition++;
	}
}

void far flushKeysIfNeeded(void)
{
	if (currentKey > keyMemory + KEYS / 2)
		writeKeys();
}

int far playsBack(void)
{
	return playsKeys;
}

/* what is recorded from now on is written over the rest of the file */
void far recordAgain(void)
{
#ifndef TDW
	int psp;
#endif

	useOwnPsp(psp);
	partStart = lseek(keyLog, partStart + (currentKey - keyMemory) * 2, SEEK_SET);
	playsKeys = 0;
	recordsKeys = 1;
	currentKey = keyMemory;
	usePspAgain(psp);
}

void far fillKeysIfNeeded(void)
{
	int read;
#ifndef TDW
	int psp;
#endif
#if !defined(TDW) || !defined(BC30)
	int function;
#endif

	if (currentKey < keyMemory + KEYS / 2)
		return;
#if !defined(TDW) || !defined(BC30)
	if (dosBusy()) {
		if (currentKey >= keyMemory + KEYS)	/* match: a test that decides nothing */
			return;
		return;
	}
#endif
	read = KEYS;
#if !defined(TDW) || !defined(BC30)
	function = getDosFunction();
#endif
	useOwnPsp(psp);
	if (lseek(keyLog, 0L, SEEK_CUR) == fileEnd)
		read = (fileEnd - partStart) / 2;
	lseek(keyLog, ((currentKey - keyMemory) - read) * 2, SEEK_CUR);
	usePspAgain(psp);
	setDosFunction(function);
	readKeys();
}

/* the next word of the recording, or 0 at its end, where recording begins again. TAKE: go on behind it */
int far playWord(int take)
{
	int key;

	if (!playsKeys)
		return 0;
	if (keyPosition >= playEnd) {
		if (!dosBusy()) {
			recordAgain();
			return 0;
		}
		return 0;
	}
	fillKeysIfNeeded();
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
		if (key == LOG_END) {
			if (!dosBusy())
				recordAgain();
			key = 0;
		} else if (key == LOG_STOP) {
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

int far peekPlayed(void)
{
	return playNext(0);
}

int far readPlayed(void)
{
	return playNext(1);
}

/* the program has stopped */
void far logStop(address *at)
{
	if (!reloadingPart) {
		if (recordsKeys != 0 && oldLog != 0) {
			freeEntry = stops;
			stopsWrap = 0;
			replaceOld();
			oldLog = 0;
			dispose(newKeyPath);
			keyLog = open(nameOfKeys, O_BINARY | O_RDWR);
		}
		if (freeEntry != 0) {
			freeEntry->at.offset = at->offset;
			freeEntry->at.segment = at->segment - loadSegment;
			freeEntry->keys = keyPosition + (playsKeys != 0 && *currentKey != LOG_STOP ? 0 : 4);
			freeEntry->state = programState;
			if (++freeEntry >= stops + STOPS) {
				freeEntry = stops;
				stopsWrap = 1;
			}
		}
		if (recordsKeys != 0) {
			recordKey(LOG_STOP);
			recordKey(at->offset);
			recordKey(at->segment - loadSegment);
			recordKey(programState);
		}
		updateHistoryCounts();
	}
}

/* the n-th, from 1; the oldest is the first */
static keyStop far * near pascal stopNumbered(int n)
{
	n--;
	if (stopsWrap != 0) {
		n += freeEntry - stops;
		n %= STOPS;
	}
	return &stops[n];
}

char far getStop(int n, address *at)
{
	keyStop far *s = stopNumbered(n);

	*at = s->at;
	at->segment += loadSegment;
	return s->state;
}

int far keysAtStop(int n)
{
	return stopNumbered(n)->keys;
}

int far stopCount(void)
{
	return stopsWrap != 0 ? STOPS : freeEntry - stops;
}

void far playUntil(int n)
{
	stopRecording();
	playEnd = keysAtStop(n);
	startPlayback();
}

void far forgetStops(void)
{
	stopsWrap = 0;
	freeEntry = stops;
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
	if (!dosBusy())
		flushKeysIfNeeded();
	inHook--;
	return returnedAX;
}

/* it calls INT 16h, and is to get what the recording has */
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
	return _AX;
}

void far startKeyLog(void)
{
#ifdef TD286
	playEnd = -1;
#else
	_AH = DOS_ACTIVE_FLAG;
	geninterrupt(0x21);
	FP_SEG(dosActive) = _ES;
	FP_OFF(dosActive) = _BX;
#endif
	if (
#if !defined(TDW) && !(defined(BC30) && !defined(INSTALLER))	/* these do not ask whether the program is on another machine */
	    !linkOpen &&
#endif
	    allowKeyLog != 0
#ifndef TD286				/* there the buffer is in the shared block */
	 && (keyMemory = farmalloc((unsigned long)(KEYS * sizeof(int)))) != 0
#endif
	 && (stops = farmalloc((unsigned long)(STOPS * sizeof(keyStop)))) != 0) {
		hookKeyboard++;
		installKeyboardHook();
	}
}
