/* VIDEO.H: the state of the video adapter: what is saved and restored when the screens change (VIDEO.C, ADAPTER.C, SCRNINIT.C,
   IDADAPT.ASM) */
#ifndef VIDEO_H
#define VIDEO_H

#include "SCREEN.H"

/* ---- what the BIOS, and a look at the adapter, say of a screen. */
typedef struct {
	unsigned adapter;		/* VA_: the one in use */
	unsigned monitor;		/* VD_ */
	unsigned otherAdapter;		/* the same of a second adapter, or 0 */
	unsigned otherMonitor;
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
	unsigned char modeRegister;
	char palette;
	/* 12 bytes from 0040:0084 on */
	char lastRow;
	int characterHeight;
	unsigned char egaInfo;		/* 0040:0087 */
	unsigned char egaSwitches;	/* 0040:0088, and so on: these three only go back to where they came from */
	unsigned char vgaFlags;
	unsigned char displayIndex;	/* which monitors there are, a number of the BIOS */
	char others[5];			/* 0040:008B: the diskettes' */
	/* found out by IDADAPT.ASM */
	unsigned segment;		/* of the screen's memory */
	unsigned char realMode;		/* the mode, but some modes of EGA cards have a number of their own; and NO_CLEAR */
	unsigned char rows;
	int shape;			/* the cursor's */
	unsigned scanLines;
	unsigned char colours;		/* 0: a monochrome adapter; 1: a mode without colours; 2: colours */
	unsigned char computer;		/* PC_ */
	char snow;			/* a CGA that shows snow unless one waits for the retrace */
	int far *cells;			/* where the screen is kept while it is not shown */
} videoState;

/* the adapters */
#define VA_MDA		1
#define VA_CGA		2
#define VA_EGA		4
#define VA_MCGA		8
#define VA_VGA		0x10
#define VA_ATI		0x20		/* an EGA whose ROM has ATI's mark */
#define VA_HERCULES	0x40
#define VA_HERCPLUS	0x80
#define VA_INCOLOR	0x100
#define VA_VIDEO7	0x200		/* has its own functions 6Fxxh in INT 10h */
#define VA_NEWER	(VA_EGA | VA_MCGA | VA_VGA)

/* the monitors */
#define VD_MONO		1
#define VD_COLOUR	2
#define VD_EGA		4
#define VD_ANALOG	8		/* VD_ANALOG | VD_MONO is black and white */
#define VD_VGA		0x10

/* the computers. IDADAPT.ASM knows more of them */
#define PC_JUNIOR	4
#define PC_COMPAQ	0x10

/* realMode */
#define GREY_MODE	2		/* text in 80 columns without colours, */
#define COLOUR_MODE	3		/* with colours, */
#define MONO_MODE	7		/* and on an MDA */
#define MODE_HERCULES	15		/* 720 x 348: with a Hercules, its own graphics */
#define M_ANOTHER	0x40		/* only the BIOS can set such a mode */
#define NO_CLEAR	0x80		/* the BIOS is to leave the screen's memory as it is */

/* the monitor in BD_EQUIPMENT of the BIOS's data */
#define EQ_DISPLAY	0x30
#define EQ_COLOUR80	0x20
#define EQ_MONO		0x30

/* cursorShape and shape: the first and the last line of the cursor */
#define SMALL_CURSOR	0x507		/* in characters of 8 lines */
#define COLOUR_CURSOR	0x607
#define MONO_CURSOR	0xB0C

/* ---- the video BIOS: its interrupt, and the functions that are used here, for AH */
#define VIDEO		0x10
#define VB_SET_MODE	0
#define VB_SET_SHAPE	1		/* of the cursor */
#define VB_SET_CURSOR	2
#define VB_GET_CURSOR	3		/* its place in DX and its shape in CX */
#define VB_SHOW_PAGE	5
#define VB_SET_COLOUR	0xB		/* on a CGA: BH is 0 for the background or the border, and 1 for the colours of mode 4 */
#define VB_FONT		0x11
#define VB_ALTERNATE	0x12
/* the same with a number in AL, for AX */
#define VB_CLEAR	0x600		/* CX and DX are the corners, BH is the attribute */
#define VB_SET_PALETTE	0x1002		/* all registers and the border, from ES:DX */
#define VIDEO7_SET_MODE	0x6F05		/* of an adapter with VA_VIDEO7: BL is the mode */

void far pascal identifyVideo(videoState far *v);	/* IDADAPT.ASM */

/* the names of these two have to fit the order of the variables in both programs, TD.EXE and TD286.EXE */
#define screenOfProgram	stateUser
#define ourScreen	displayOfTd
extern videoState screenOfProgram, ourScreen;		/* the program's screen and the debugger's */
extern videoState firstVideo;		/* the screen as it was when the debugger started */

/* ---- VIDEO.C: saves and restores the state of the adapter */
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

/* Graphics modes overwrite plane 2 of the adapter's memory, which has the shapes of the characters in text modes. It is saved */
extern unsigned char egaPlanes;		/* PS_ */
#define PS_64K		1		/* an EGA with 64 KB in a mode of 350 lines. Nothing looks at it */
#define PS_ODD_EVEN	2		/* bytes of plane 2 have to be taken in twos */
#define PS_FONT_SAVED	4
#define PS_ALL		7
extern char far *savedPlane;		/* 8 KB of plane 2 */
extern int keepsFont;			/* 0: there is no memory for it, or no need */

/* ---- pointers to the BIOS's variables and to interrupt 1Dh */
extern unsigned char far *biosData;		/* 0040:0000 */
extern unsigned char far *biosModeControl;	/* 0040:0065 */
extern unsigned char far *biosEgaInfo;		/* 0040:0087 */
extern unsigned char far *biosEquipment;	/* 0040:0010 */

/* ---- the adapter's registers (ADAPTER.C) */
void far int10(void);
#if defined(TDW) || defined(TD286)
void far realInt10(void);		/* IDADAPT.ASM: the BIOS's own, in real mode. In TDW, SI is the segment for ES */
extern unsigned planeSegment;		/* the selector of the adapter's graphics memory */
#endif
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
extern int coloursKept;			/* VA_ of the adapters whose colours are kept */
extern keptColours far *kept;		/* or 0 */
extern saveTable far * far *biosSaveTable;	/* 0040:00A8 */
/* the table that the BIOS uses now */
#ifdef TD286
#define SELECTED(p)	MK_FP(selectorInProgram(FP_SEG(p)), FP_OFF(p))	/* p is an address of real mode */
#define egaSaveTable	((saveTable far *)SELECTED(*(saveTable far * far *)SELECTED(biosSaveTable)))
#else
#define egaSaveTable	(*biosSaveTable)
#endif
extern unsigned char allowSnow;		/* do not wait for the retrace of a CGA */

/* ---- offsets in the BIOS's data, from 0040:0000 */
#define BD_EQUIPMENT	0x10
#define BD_MODE		0x49		/* and what follows: 30 bytes */
#define BD_PALETTE	0x66
#define BD_LAST_ROW	0x84		/* and what follows: 12 bytes */

/* ---- variables */
extern char herculesTiming[];		/* the 6845's registers 0 to 15 for the graphics of a Hercules */
extern char far * far *timings;		/* interrupt 1Dh: the BIOS's tables of the 6845's registers */
extern unsigned char modes[];		/* the video modes that the configuration can choose, by chosenMode less 1 */
extern char pagesOff;			/* SCRNINIT.C clears it, and nothing looks at it */

#endif
