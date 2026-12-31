/* KEYLOG.H: the keys that the program reads: the hook of INT 16h (KEYHOOK.C), and recording them and playing them back (KEYLOG.C) */
#ifndef KEYLOG_H
#define KEYLOG_H

#include "TDWNAMES.H"
#include "TD.H"

/* ---- the keyboard hook (KEYHOOK.C) */
void far keyboardHook(void);
void far installKeyboardHook(void);
void far handleKeyFiles(void);		/* reads or writes the file. dosHandler() calls it when DOS is free */
extern char hookKeyboard;			/* the program's INT 16h goes through keyboardHook() */

/* functions of INT 16h */
#define READ_KEY	0
#define PEEK_KEY	1
#define SHIFT_STATE	2
#define ENHANCED	0x10		/* added to these for keyboards with 101 keys */

/* ---- recording what the program reads from the keyboard, and playing it back (KEYLOG.C). The file is PROGRAM.TDK */
#ifdef TD286
#include "PROTECT.H"
#define recordsKeys	real->recordsKeys
#define playsKeys	real->playsKeys
#define inHook		real->inHook
#else
extern char recordsKeys;		/* keyboardHook() gives the program's keys to keyRead() */
extern char playsKeys;			/* keyboardHook() takes the program's keys from playKey() */
#ifdef BC30
#if !defined(TDW) || defined(PROFILER)	/* static in TDW.EXE */
extern int lastShifts;			/* match: an extern, and before inHook, for the order of the variables */
#endif
#endif
extern char inHook;			/* the debugger itself is at work: do nothing */
#endif
extern unsigned callersAX;		/* AX when the program called INT 16h */
extern unsigned returnedAX;		/* and what the BIOS has answered */
int far keyRead(void);			/* the program has got a key, or the state of the shift keys: record it */
int far playKey(void);			/* the answer to its call, from the recording */
void far flushKeysIfNeeded(void);	/* writes the buffer to the file when it is nearly full */
void far fillKeysIfNeeded(void);	/* reads more when it is nearly empty */
void far startPlayback(void);		/* from the start of the file to where it stands now */
void far startRecording(void);
void far stopRecording(void);
void far closeKeyLog(void);			/* when the debugger ends */
void far recordKey(int key);			/* one word more into the buffer */
int far playsBack(void);
void far recordAgain(void);			/* the playback stops here, and recording goes on */
void far logStop(address *at);			/* the program has stopped there */
char far getStop(int n, address *at);		/* the n-th of the stops that were recorded: its PS_ */
int far keysAtStop(int n);			/* its place in the recording, in words */
int far stopCount(void);
void far playUntil(int n);			/* play the recording back up to the n-th stop */
void far forgetStops(void);
void far startKeyLog(void);			/* when the debugger starts, if the option -k allows it */

#endif
