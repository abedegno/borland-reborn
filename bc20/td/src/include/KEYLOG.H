/* KEYLOG.H: the keys that the program reads: the hook of INT 16h (KEYHOOK.C, seg017), and recording them and playing them back
   (KEYLOG.C, seg016) */
#ifndef KEYLOG_H
#define KEYLOG_H

#include "TD.H"

/* ---- the keyboard hook (KEYHOOK.C) */
void far keyboardHook(void);
extern char hookKeyboard;			/* the program's INT 16h goes through keyboardHook() */

/* ---- the keyboard hook (KEYHOOK.C) */
void far installKeyboardHook(void);		/* KEYHOOK.C */

/* ---- recording what the program reads from the keyboard, and playing it back (seg016) */
extern char recordsKeys;		/* keyboardHook() gives the program's keys to keyRead() */
extern char playsKeys;			/* keyboardHook() takes the program's keys from playKey() */
extern char inHook;			/* the debugger itself is at work: do nothing */
extern unsigned biosRequest;		/* AX when the program called INT 16h */
extern unsigned waitingAnswer;		/* and what the BIOS has answered */
int far keyRead(void);
int far playKey(void);
void far flushKeysIfNeeded(void);	/* writes the buffer to the file when it is nearly full */
void far fillKeysIfNeeded(void);	/* reads more when it is nearly empty */
void far handleKeyFiles(void);

/* ---- KEYLOG.C (seg016): the keys that the program has read. FILE.TDK has them; KEYHOOK.C calls keyRead() and playKey() */
void far startPlayback(void);
void far startRecording(void);
void far stopRecording(void);
void far closeKeyLog(void);
void far recordKey(int key);
int far playsBack(void);
void far recordAgain(void);			/* the playback stops here, and recording goes on */
void far logStop(address *at);
char far getStop(int n, address *at);		/* the n-th of the stops that were recorded: its PS_ */
int far keysAtStop(int n);
int far stopCount(void);
void far playUntil(int n);
void far forgetStops(void);
void far startKeyLog(void);

#endif
