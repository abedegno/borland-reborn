/* A3.H: package A3: far memory, interrupt vectors, the services of TD386, the keyboard hook and the video adapters.
   Include it after TD.H or B5.H */
#ifndef A3_H
#define A3_H
#include "B1.H"

/* ---- far memory and files (FARMEM.C) */
int far pascal farStrcmp(char far *a, char far *b);
int far pascal farStrlen(char far *s);
int far pascal farMemcmp(void far *a, void far *b, int n);
void far pascal farStrcpy(char far *to, char far *from);
void far pascal farMemmove(void far *to, void far *from, unsigned n);
void far pascal fillWords(void *to, int value, unsigned n);
void far pascal farFillWords(void far *to, int value, unsigned n);
void far pascal farMemset(void far *to, char value, unsigned n);
int far pascal farRead(int file, void far *to, long n);
int far pascal farWrite(int file, void far *from, long n);
int far biosKey(int function);
void far failDosCall(int unused);
void far closeOverlays(void);
void far openOverlays(void);
int far pascal codeSums(address *from, int length, int *sum5, int *sum3);

/* ---- the services of TD386, the monitor that runs the debugger and the program on a 386 in virtual 8086 mode:
   INT 0FFh with the number in BX. Without it monitorRuns is 0 */
extern char monitorRuns;
#define MONITOR		0xFF

/* ---- the keyboard hook (KEYHOOK.C) */
void far keyboardHook(void);
extern char hookKeyboard;			/* the program's INT 16h goes through keyboardHook() */

/* ---- the overlay manager (seg002) */
void far overlayFileClose(void);
void far overlayFileOpen(void);

/* ---- seg021 */
int far askRetry(int ax);		/* "Drive not ready": 1 to try again */

/* ---- the program's memory (seg040) */
void far pascal readBlock(void *to, address *from, int n);

/* ---- video adapters. B1.H has the state of a screen (videoState), VA_MDA to VA_VGA and VD_MONO; IDADAPT.ASM has the
   same structure */
#define VA_ATI		VA_SPECIAL	/* its ROM has ATI's mark */
#define VA_HERCULES	0x40
#define VA_HERCPLUS	0x80
#define VA_INCOLOR	0x100
#define VA_VIDEO7	0x200		/* has its own functions 6Fxxh in INT 10h */
#define VA_NEWER	(VA_EGA | VA_MCGA | VA_VGA)

#define VD_COLOUR	2
#define VD_EGA		4
#define VD_ANALOG	8		/* VD_ANALOG | VD_MONO is black and white */
#define VD_VGA		0x10

/* the computer, in videoState's displayCode */
#define PC_JUNIOR	4
#define PC_COMPAQ	0x10

#define M_ANOTHER	0x40		/* in realMode: only the BIOS can set it */
#define MODE_HERCULES	15		/* 720 x 348: with a Hercules, its own graphics */

void far pascal identifyVideo(videoState far *v);	/* IDADAPT.ASM */

extern unsigned char planeState;	/* PS_: how plane 2 of the adapter's memory is read */
#define PS_ODD_EVEN	2		/* bytes of plane 2 have to be taken in twos */
#define PS_FONT_SAVED	4
extern char far *savedPlane;		/* 8 Kbytes of plane 2, which has the characters' shapes in text modes */

/* ---- pointers to the BIOS's variables and to interrupt 1Dh */
extern unsigned char far *biosData;		/* 0040:0000 */
extern unsigned char far *biosModeControl;	/* 0040:0065 */
extern unsigned char far *biosEgaInfo;		/* 0040:0087 */

/* ---- the adapter's registers (ADAPTER.C) */
void far int10(void);
void far pascal screenOff(videoState *v);
void far pascal screenOn(videoState *v);
void far savePlane(void);
void far restorePlane(void);
void far pascal setVideo7Mode(unsigned char mode);
void far pascal setMode(videoState *from, videoState *to);
void far pascal readColours(char far *to);
void far pascal writeColours(char far *from);
#define COLOUR_BYTES	(256 * 3 + 17)

/* ---- interrupt vectors (VECTORS.C). The debugger, the program and DOS at the start each have a table of 0 to 33h */
typedef void interrupt (far *handler)();
#define VECTORS		52
extern handler startVectors[];
extern handler ownVectors[];
extern handler programVectors[];

/* DOS.H declares getvect() and setvect(), which are this file's and not the library's */
void far pascal setMonitorVector(int number, handler to);
void far pascal setVector(int number, handler to);
void far installVectors(void);
void far restoreStartVectors(void);
void far useOwnVectors(void);
void far useProgramVectors(void);
void far saveProgramVectors(void);
void far resetProgramVectors(void);
handler far programVector(unsigned number);

/* ---- the keyboard hook (KEYHOOK.C) */
void far hookProgramKeyboard(void);

/* ---- where the program's interrupts end up (seg041) */
void interrupt far divideHandler();
void interrupt far stepHandler();
void interrupt far nmiHandler();
void interrupt far breakpointHandler();
void interrupt far keyboardHandler();
void interrupt far dosHandler();
void interrupt far hardwareStopHandler();
extern handler far realDos;			/* INT 21h before dosHandler(), in seg041 itself */

/* ---- the driver TDHDEBUG for a hardware debugger (ovr085) */
void far pascal openHardwareDebugger(long whenItStops);

/* ---- recording what the program reads from the keyboard, and playing it back (seg016) */
extern char recordsKeys;		/* keyboardHook() gives the program's keys to keyRead() */
extern char playsKeys;			/* keyboardHook() takes the program's keys from playKey() */
extern char inKeyHook;			/* the debugger itself is at work: do nothing */
extern unsigned keyFunction;		/* AX when the program called INT 16h */
extern unsigned keyAnswer;		/* and what the BIOS has answered */
int far keyRead(void);
int far playKey(void);
void far flushKeysIfNeeded(void);	/* writes the buffer to the file when it is nearly full */
void far fillKeysIfNeeded(void);	/* reads more when it is nearly empty */
#endif
