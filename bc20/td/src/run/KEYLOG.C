/* target: seg016 */
/* tdw: seg041_0D30 */
/* opts: -mm -O -d -Y -Z -B -Tm5 */
/* also at: 05FB 0686 0692 */
/* match: -B, though nothing here needs TASM: the relocations of TD.EXE are in the order that TASM gives them */
/* KEYLOG.C: keeps what the program reads from the keyboard in the file PROGRAM.TDK, so that a run can be repeated up to
   any place where the program has stopped. While it is repeated, the old recording is read from PROGRAM.TDK, and the
   new one goes to PROGRAM.TK2, which takes its name afterwards. KEYHOOK.C has the handler of interrupt 16h */
#include <dos.h>
#include <io.h>
#include <fcntl.h>
#include <sys\stat.h>
#include "FILES.H"
#include "KEYLOG.H"
#include "RUN.H"
#include "SYMTAB.H"
#include "REMOTE.H"
#include "HISTWIN.H"
#include "CONFIG.H"

/* variables that the headers declare */
char far *dosActive;
char inHook;
unsigned biosRequest, waitingAnswer;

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
	unsigned keys;			/* keyPosition when it stopped */
	char state;
} keyStop;

char hookKeyboard = 0;
char recordsKeys = 0;
char playsKeys = 0;
static unsigned playEnd = -1;		/* keyPosition where the playback ends */
static char stopsWrap = 0;		/* there were more than STOPS: the oldest are written over */

keyStop far *nextStopEntry;		/* where the next one goes */
keyStop far *stops;
int oldFile;			/* PROGRAM.TDK while keyFile is PROGRAM.TK2; otherwise 0 */
int keyFile;
long fileEnd;
int far *currentKey;			/* the next one in the buffer */
int far *keyMemory;
long partStart;		/* of the buffer, in the file */
int lastShifts;
char *newFileName;			/* PROGRAM.TK2 */
unsigned keyPosition;		/* words recorded or played back */
char *fileOfKeys;			/* PROGRAM.TDK */

int far nextKey(void);

/* These calls of DOS can come while the program itself is in one. So the files are used with the PSP of the debugger, and the
   number of the program's function is kept over them */
#ifdef TDW				/* Turbo Debugger for Windows leaves the PSP as it is */
#define useOwnPsp(psp)
#define usePspAgain(psp)
#else
#define useOwnPsp(psp)		if ((psp = getPsp()) != ourPsp) setPsp(ourPsp)
#define usePspAgain(psp)	if (psp != ourPsp) setPsp(psp)
#endif

/* fill the buffer from the file */
static void near readKeys(void)
{
#ifndef TDW
	register int psp;	/* match: register */
#endif
	register int function = getDosFunction();	/* match: register */
	int n;

	useOwnPsp(psp);
	*keyMemory = LOG_END;
	currentKey = keyMemory;
	partStart = lseek(keyFile, 0L, SEEK_CUR);
	n = smallerLong((long)(KEYS * sizeof(int)), fileEnd - partStart);
	farRead(keyFile, keyMemory, n);
	usePspAgain(psp);
	setDosFunction(function);
}

void far startPlayback(void)
{
	if (hookKeyboard != 0) {
		if (oldFile != 0) {
			close(keyFile);
			unlink(newFileName);
			dispose(newFileName);
			keyFile = oldFile;
			oldFile = 0;
		}
		fileEnd = lseek(keyFile, 0L, SEEK_CUR);
		lseek(keyFile, 0L, SEEK_SET);
		readKeys();
		nextStopEntry = stops;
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

	if (keyMemory + KEYS <= currentKey)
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

	if (oldFile != 0) {
		file = keyFile;
		keyFile = oldFile;
		fileEnd = lseek(keyFile, 0L, SEEK_END);
		lseek(keyFile, 0L, SEEK_SET);
		readKeys();
		for (;;) {
			key = nextKey();
			if (key == LOG_END)
				break;
			if (key == LOG_STOP) {
				nextStopEntry->keys = keyPosition + 3;
				nextStopEntry->at.offset = nextKey();
				nextStopEntry->at.segment = nextKey();
				nextStopEntry->state = nextKey();
				if (++nextStopEntry >= stops + STOPS) {
					nextStopEntry = stops;
					stopsWrap = 1;
				}
			}
		}
		keyFile = file;
	}
}

/* record from now on. When there is a recording already, the new one goes to PROGRAM.TK2.
   bug (read, not run): open() gives -1, and not 0, when a file cannot be made */
void far startRecording(void)
{
	if (fileOfKeys == 0)
		if ((fileOfKeys = newNameWith("tdk")) == 0)
			hookKeyboard = 0;
	if (hookKeyboard != 0) {
		nextStopEntry = stops;
		if (fileFound(fileOfKeys) && (newFileName = newNameWith("tk2")) != 0) {
			oldFile = open(fileOfKeys, O_BINARY | O_RDWR);
			keyFile = open(newFileName, O_BINARY | O_CREAT | O_TRUNC | O_RDWR, S_IREAD | S_IWRITE);
			readStops();
		} else
			keyFile = open(fileOfKeys, O_BINARY | O_CREAT | O_TRUNC | O_RDWR, S_IREAD | S_IWRITE);
		if (keyFile != 0) {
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
	int function;

	if (currentKey != keyMemory) {
		function = getDosFunction();
		useOwnPsp(psp);
		farWrite(keyFile, keyMemory, (currentKey - keyMemory) * sizeof(int));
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
	close(oldFile);
	close(keyFile);
	unlink(fileOfKeys);
	rename(newFileName, fileOfKeys);
}

void far closeKeyLog(void)
{
	programState = PS_REPLAYED;
	logStop(&programCounter);
	stopRecording();
	if (oldFile != 0 && keyFile != 0)
		replaceOld();
}

void far recordKey(int key)
{
	if (recordsKeys != 0 && keyMemory + KEYS > currentKey) {
		*currentKey++ = key;
		keyPosition++;
	}
}

void far flushKeysIfNeeded(void)
{
	if (keyMemory + KEYS / 2 < currentKey)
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
	partStart = lseek(keyFile, partStart + (currentKey - keyMemory) * 2, SEEK_SET);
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
	int function;

	if (keyMemory + KEYS / 2 > currentKey)
		return;
	if (dosBusy()) {
		if (keyMemory + KEYS <= currentKey)	/* match: a test that decides nothing */
			return;
		return;
	}
	read = KEYS;
	function = getDosFunction();
	useOwnPsp(psp);
	if (lseek(keyFile, 0L, SEEK_CUR) == fileEnd)
		read = (fileEnd - partStart) / 2;
	lseek(keyFile, ((currentKey - keyMemory) - read) * 2, SEEK_CUR);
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
		if (recordsKeys != 0 && oldFile != 0) {
			nextStopEntry = stops;
			stopsWrap = 0;
			replaceOld();
			oldFile = 0;
			dispose(newFileName);
			keyFile = open(fileOfKeys, O_BINARY | O_RDWR);
		}
		if (nextStopEntry != 0) {
			nextStopEntry->at.offset = at->offset;
			nextStopEntry->at.segment = at->segment - loadSegment;
			nextStopEntry->keys = keyPosition + (playsKeys != 0 && *currentKey != LOG_STOP ? 0 : 4);
			nextStopEntry->state = programState;
			if (++nextStopEntry >= stops + STOPS) {
				nextStopEntry = stops;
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
		n += nextStopEntry - stops;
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
	return stopsWrap != 0 ? STOPS : nextStopEntry - stops;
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
	nextStopEntry = stops;
}

/* the program has called INT 16h */
int far keyRead(void)
{
	char function = biosRequest >> 8;

	inHook++;
	if (function == READ_KEY || function == READ_KEY + ENHANCED)
		recordKey(waitingAnswer);
	else if (function == SHIFT_STATE && waitingAnswer != lastShifts) {
		recordKey(LOG_SHIFTS);
		recordKey(waitingAnswer);
		lastShifts = waitingAnswer;
	}
	if (!dosBusy())
		flushKeysIfNeeded();
	inHook--;
	return waitingAnswer;
}

/* it calls INT 16h, and is to get what the recording has */
int far playKey(void)
{
	inHook++;
	switch (biosRequest >> 8) {	/* match: the answer stays in AX */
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
	_AH = DOS_ACTIVE_FLAG;
	geninterrupt(0x21);
	FP_SEG(dosActive) = _ES;
	FP_OFF(dosActive) = _BX;
	if (
#ifndef TDW				/* Turbo Debugger for Windows does not ask whether the program is on another machine */
	    !linkOpen &&
#endif
	    allowKeyLog != 0
	 && (keyMemory = farmalloc((unsigned long)(KEYS * sizeof(int)))) != 0
	 && (stops = farmalloc((unsigned long)(STOPS * sizeof(keyStop)))) != 0) {
		hookKeyboard++;
		installKeyboardHook();
	}
}
