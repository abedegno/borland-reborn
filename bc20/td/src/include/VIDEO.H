/* VIDEO.H: the state of the video adapter: what is saved and restored when the screens change (VIDEO.C, ADAPTER.C, SCRNINIT.C,
   IDADAPT.ASM; VIDDATA.C has the variables) */
#ifndef VIDEO_H
#define VIDEO_H

#include "SCREEN.H"

/* ---- what the BIOS, and a look at the adapter, say of a screen. */
typedef struct {
	unsigned adapter;		/* VA_: the one in use */
	unsigned display;		/* VD_ */
	unsigned otherAdapter;		/* the same of a second adapter, or 0 */
	unsigned otherDisplay;
	int equipment;			/* 0040:0010 */
	/* 30 bytes from 0040:0049 on */
	unsigned char mode;
	int columns;
	int pageSize;
	unsigned pageStart;
	place cursors[8];		/* for each page */
	int cursorShape;
	unsigned char page;
	int port;			/* the CRT controller's index register */
	char modeRegister;
	char palette;
	/* 12 bytes from 0040:0084 on */
	char lastRow;
	int characterHeight;
	unsigned char egaInfo;		/* 0040:0087 */
	unsigned char egaSwitches;	/* 0040:0088, and so on: these three only go back to where they came from */
	unsigned char vgaFlags;
	unsigned char displayIndex;	/* which displays there are: INT 10h, AX = 1A00h */
	char others[5];			/* 0040:008B: the diskettes' */
	/* found out by seg030 */
	unsigned segment;		/* of the screen's memory */
	unsigned char realMode;		/* the mode, but some modes of EGA cards have a number of their own; NO_CLEAR */
	unsigned char rows;
	int shape;			/* the cursor's */
	unsigned scanLines;
	unsigned char colours;		/* 0: a monochrome adapter; 1: a mode without colours; 2: colours */
	unsigned char displayCode;	/* the computer: PC_ */
	char snow;			/* a CGA that shows snow unless one waits for the retrace */
	int far *cells;			/* where the screen is kept while it is not shown */
} videoState;
#define VA_MDA		1
#define VA_CGA		2
#define VA_EGA		4
#define VA_MCGA		8
#define VA_VGA		0x10
#define VA_SPECIAL	0x20		/* VA_ATI */
#define VD_MONO		1
#define NO_CLEAR	0x80		/* in realMode: the BIOS is to leave the screen's memory as it is */
#define MONO_MODE	7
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

extern unsigned char egaPlanes;	/* PS_: how plane 2 of the adapter's memory is read */
extern videoState screenOfProgram, ourScreen;		/* the program's screen and the debugger's */
extern videoState firstVideo;		/* the screen as it was when the debugger started */

/* ---- VIDEO.C (seg029): saves and restores the state of the adapter */
void far dropPalettes(void);
void far keepEgaPalette(void);
void far pascal videoToOwn(int save);
void far videoToProgram(void);
void far clearOnShell(void);
int far sameAdapter(void);
void far resetProgramScreen(void);
void far pascal usePage(videoState *v);	/* SCREENS.C */
void far pascal setBiosData(videoState *v);
void far pascal readVideo(videoState *v);
void far pascal changeMode(videoState *from, videoState *to);
int far pascal switchVideo(videoState *from, videoState *to);
void far pascal restoreVideo(videoState *v);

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

/* ---- the colours of the two screens */
#define PALETTE		17		/* bytes: the 16 registers and the colour of the border */

/* the table that 0040:00A8 points to. When it has the address of a palette, the BIOS writes there what it sets */
typedef struct {
	void far *parameters;
	char far *palette;
	void far *others[6];
} saveTable;
/* where the colours of both screens are kept; which member is used depends on the adapter */
typedef union {
	struct {
		unsigned char program, own;	/* the palette register */
	} cga;
	struct {
		saveTable table;		/* a copy of the BIOS's, with palette in it */
		char palette[256];
		char program[PALETTE], own[PALETTE];
		saveTable far *oldTable;
	} ega;
	struct {
		char program[COLOUR_BYTES], own[COLOUR_BYTES];
	} vga;
} keptColours;
extern int coloursKept;			/* 94D6h: VA_ of the adapters whose colours are kept */
extern keptColours far *kept;		/* 38A2h */
extern saveTable far * far *biosSaveTable;	/* 3896h: 0040:00A8 */
extern int keepsFont;			/* 38A6h */
extern unsigned char allowSnow;		/* 2D28h */

/* ---- offsets in the BIOS's data, from 0040:0000. VIDEO.C has more */
#define BD_EQUIPMENT	0x10		/* offsets in the BIOS's data */
#define BD_PALETTE	0x66

/* ---- the rest of VIDDATA.C */
extern char herculesTiming[];		/* the 6845's registers 0 to 15 for the graphics of a Hercules */
extern char far * far *timings;		/* interrupt 1Dh: the BIOS's tables of the 6845's registers */
extern unsigned char modes[];		/* the video modes that the configuration can choose, by chosenMode */
extern char pagesOff;			/* SCRNINIT.C clears it, and nothing uses it */

#endif
