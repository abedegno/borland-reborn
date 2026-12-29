/* target: seg016 */
/* opts: -mm -O -d -Y -Z */
/* also at: 05FB 0686 0692 */
/* KEYLOG.C: keeps what the program reads from the keyboard in the file PROGRAM.TDK, so that a run can be repeated up to
   any place where the program has stopped. While it is repeated, the old recording is read from PROGRAM.TDK, and the
   new one goes to PROGRAM.TK2, which takes its name afterwards. KEYHOOK.C has the handler of interrupt 16h */
#include <dos.h>
#include <io.h>
#include <fcntl.h>
#include <sys\stat.h>
#include "TD.H"
#include "E1.H"
#include "A3.H"
#include "C2.H"
#include "C1.H"

void far *farmalloc(unsigned long n);
int rename(char *from, char *to);

/* a recording is a list of words: keys as the BIOS gives them, and these */
#define LOG_SHIFTS	-1		/* the state of the shift keys follows (function 2 of INT 16h) */
#define LOG_END		-2
#define LOG_STOP	-3		/* the program has stopped: three words follow, its address and programState */

#define KEYS		256		/* in the buffer */
#define STOPS		512

typedef struct {
	address at;			/* the segment without the one where the program was loaded */
	unsigned keys;			/* keysDone when it stopped */
	char state;
} stop;

char hookKeyboard = 0;
char recordsKeys = 0;
char playsKeys = 0;
static unsigned playEnd = -1;		/* keysDone where the playback ends */
static char stopsWrap = 0;		/* there were more than STOPS: the oldest are written over */

extern stop far *stopAt;		/* 89F8h: where the next one goes */
extern stop far *stops;
extern char far *dosBusyFlag;		/* 8A00h: DOS's own */
extern int oldFile;			/* 8A04h: PROGRAM.TDK while keyFile is PROGRAM.TK2; otherwise 0 */
extern int keyFile;
extern long fileSize;			/* 8A08h */
extern int far *keyAt;			/* 8A0Ch: the next one in the buffer */
extern int far *keyBuffer;
extern long bufferPosition;		/* 8A14h: of the buffer, in the file */
extern int lastShifts;			/* 8A1Ah */
extern char *newName;			/* 8A1Ch: PROGRAM.TK2 */
extern unsigned keysDone;		/* 8A1Eh: words recorded or played back */
extern char *keyName;			/* 8A20h: PROGRAM.TDK */
extern char allowKeyLog;		/* 2D3Fh: the option -k */

int far nextKey(void);

static void near readKeys(void)
{
	register int psp;
	register int function = getDosFunction();
	int n;

	if ((psp = getPsp()) != ownPsp)
		setPsp(ownPsp);
	*keyBuffer = LOG_END;
	keyAt = keyBuffer;
	bufferPosition = lseek(keyFile, 0L, SEEK_CUR);
	n = smallerLong((long)(KEYS * sizeof(int)), fileSize - bufferPosition);
	farRead(keyFile, keyBuffer, n);
	if (psp != ownPsp)
		setPsp(psp);
	setDosFunction(function);
}

void far startPlayback(void)
{
	if (hookKeyboard != 0) {
		if (oldFile != 0) {
			close(keyFile);
			unlink(newName);
			dispose(newName);
			keyFile = oldFile;
			oldFile = 0;
		}
		fileSize = lseek(keyFile, 0L, SEEK_CUR);
		lseek(keyFile, 0L, SEEK_SET);
		readKeys();
		stopAt = stops;
		keysDone = 0;
		lastShifts = 0;
		inKeyHook = 0;
		playsKeys++;
	}
}

int far nextKey(void)
{
	register int key;

	if (keyBuffer + KEYS <= keyAt)
		readKeys();
	key = *keyAt;
	keysDone++;
	keyAt++;
	return key;
}

/* finds the stops of the old recording */
static void near readStops(void)
{
	register int key, file;

	if (oldFile != 0) {
		file = keyFile;
		keyFile = oldFile;
		fileSize = lseek(keyFile, 0L, SEEK_END);
		lseek(keyFile, 0L, SEEK_SET);
		readKeys();
		for (;;) {
			key = nextKey();
			if (key == LOG_END)
				break;
			if (key == LOG_STOP) {
				stopAt->keys = keysDone + 3;
				stopAt->at.offset = nextKey();
				stopAt->at.segment = nextKey();
				stopAt->state = nextKey();
				if (++stopAt >= stops + STOPS) {
					stopAt = stops;
					stopsWrap = 1;
				}
			}
		}
		keyFile = file;
	}
}

/* bug: open() gives -1, and not 0, when a file cannot be made */
void far startRecording(void)
{
	if (keyName == 0)
		if ((keyName = newNameWith("tdk")) == 0)
			hookKeyboard = 0;
	if (hookKeyboard != 0) {
		stopAt = stops;
		if (fileFound(keyName) && (newName = newNameWith("tk2")) != 0) {
			oldFile = open(keyName, O_BINARY | O_RDWR);
			keyFile = open(newName, O_BINARY | O_CREAT | O_TRUNC | O_RDWR, S_IREAD | S_IWRITE);
			readStops();
		} else
			keyFile = open(keyName, O_BINARY | O_CREAT | O_TRUNC | O_RDWR, S_IREAD | S_IWRITE);
		if (keyFile != 0) {
			recordsKeys++;
			keyAt = keyBuffer;
			keysDone = 0;
			lastShifts = 0;
			inKeyHook = 0;
		}
	}
}

static void near writeKeys(void)
{
	register int psp;
	register int function;

	if (keyAt != keyBuffer) {
		function = getDosFunction();
		if ((psp = getPsp()) != ownPsp)
			setPsp(ownPsp);
		farWrite(keyFile, keyBuffer, (keyAt - keyBuffer) * sizeof(int));
		keyAt = keyBuffer;
		if (psp != ownPsp)
			setPsp(psp);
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
	unlink(keyName);
	rename(newName, keyName);
}

void far closeKeyLog(void)
{
	programState = PS_REPLAYED;
	logStop(&programCounter);
	stopRecording();
	if (oldFile != 0 && keyFile != 0)
		replaceOld();
}

void far recordKey(register int key)
{
	if (recordsKeys != 0 && keyBuffer + KEYS > keyAt) {
		*keyAt++ = key;
		keysDone++;
	}
}

void far flushKeysIfNeeded(void)
{
	if (keyBuffer + KEYS / 2 < keyAt)
		writeKeys();
}

int far playsBack(void)
{
	return playsKeys;
}

void far recordAgain(void)
{
	register int psp;

	if ((psp = getPsp()) != ownPsp)
		setPsp(ownPsp);
	bufferPosition = lseek(keyFile, bufferPosition + (keyAt - keyBuffer) * 2, SEEK_SET);
	playsKeys = 0;
	recordsKeys = 1;
	keyAt = keyBuffer;
	if (psp != ownPsp)
		setPsp(psp);
}

void far fillKeysIfNeeded(void)
{
	register int read;
	register int psp;
	int function;

	if (keyBuffer + KEYS / 2 > keyAt)
		return;
	if (dosBusy()) {
		if (keyBuffer + KEYS <= keyAt)	/* match: a test that decides nothing */
			return;
		return;
	}
	read = KEYS;
	function = getDosFunction();
	if ((psp = getPsp()) != ownPsp)
		setPsp(ownPsp);
	if (lseek(keyFile, 0L, SEEK_CUR) == fileSize)
		read = (fileSize - bufferPosition) / 2;
	lseek(keyFile, ((keyAt - keyBuffer) - read) * 2, SEEK_CUR);
	if (psp != ownPsp)
		setPsp(psp);
	setDosFunction(function);
	readKeys();
}

int far playWord(register int take)
{
	register int key;

	if (!playsKeys)
		return 0;
	if (keysDone >= playEnd) {
		if (!dosBusy()) {
			recordAgain();
			return 0;
		}
		return 0;
	}
	fillKeysIfNeeded();
	key = *keyAt;
	if (take) {
		keysDone++;
		keyAt++;
	}
	return key;
}

/* the next key; passes over stops, and takes the state of the shift keys on the way */
static int near playNext(register int take)
{
	register int key = playWord(0);

	if (playsKeys != 0) {
		if (key == LOG_END) {
			if (!dosBusy())
				recordAgain();
			key = 0;
		} else if (key == LOG_STOP) {
			keysDone++;
			keyAt++;
			playWord(1);
			playWord(1);
			playWord(1);
			key = playNext(take);
		} else {
			if (take || key == LOG_SHIFTS) {
				keysDone++;
				keyAt++;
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
void far logStop(register address *at)
{
	if (!reloadStage) {
		if (recordsKeys != 0 && oldFile != 0) {
			stopAt = stops;
			stopsWrap = 0;
			replaceOld();
			oldFile = 0;
			dispose(newName);
			keyFile = open(keyName, O_BINARY | O_RDWR);
		}
		if (stopAt != 0) {
			stopAt->at.offset = at->offset;
			stopAt->at.segment = at->segment - loadSegment;
			stopAt->keys = keysDone + (playsKeys != 0 && *keyAt != LOG_STOP ? 0 : 4);
			stopAt->state = programState;
			if (++stopAt >= stops + STOPS) {
				stopAt = stops;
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
static stop far * near pascal stopNumbered(register int n)
{
	n--;
	if (stopsWrap != 0) {
		n += stopAt - stops;
		n %= STOPS;
	}
	return &stops[n];
}

char far getStop(register int n, register address *at)
{
	stop far *s = stopNumbered(n);

	*at = s->at;
	at->segment += loadSegment;
	return s->state;
}

int far keysAtStop(register int n)
{
	return stopNumbered(n)->keys;
}

int far stopCount(void)
{
	return stopsWrap != 0 ? STOPS : stopAt - stops;
}

void far playUntil(register int n)
{
	stopRecording();
	playEnd = keysAtStop(n);
	startPlayback();
}

void far forgetStops(void)
{
	stopsWrap = 0;
	stopAt = stops;
}

/* the program has called INT 16h */
int far keyRead(void)
{
	char function = keyFunction >> 8;

	inKeyHook++;
	if (function == 0 || function == 0x10)
		recordKey(keyAnswer);
	else if (function == 2 && keyAnswer != lastShifts) {
		recordKey(LOG_SHIFTS);
		recordKey(keyAnswer);
		lastShifts = keyAnswer;
	}
	if (!dosBusy())
		flushKeysIfNeeded();
	inKeyHook--;
	return keyAnswer;
}

/* it calls INT 16h, and is to get a key of the recording */
int far playKey(void)
{
	inKeyHook++;
	switch (keyFunction >> 8) {	/* match: the answer stays in AX */
	case 0:
	case 0x10:
		playNext(1);
		break;
	case 1:
	case 0x11:
		playNext(0);
		break;
	default:
		_AX = lastShifts;
	}
	inKeyHook--;
	return _AX;
}

void far startKeyLog(void)
{
	_AH = 0x34;
	geninterrupt(0x21);
	FP_SEG(dosBusyFlag) = _ES;
	FP_OFF(dosBusyFlag) = _BX;
	if (!linkOpen && allowKeyLog != 0
	 && (keyBuffer = farmalloc((unsigned long)(KEYS * sizeof(int)))) != 0
	 && (stops = farmalloc((unsigned long)(STOPS * sizeof(stop)))) != 0) {
		hookKeyboard++;
		installKeyboardHook();
	}
}
