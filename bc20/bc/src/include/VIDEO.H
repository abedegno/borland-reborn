/* VIDEO.H: the state of the video adapter, which is saved and set again when the screens change (0C25, VIDEO.C; 053C, ADAPTER.C;
   15DA). It is an older form of the debugger's record (td/src/include/VIDEO.H) */
#ifndef VIDEO_H
#define VIDEO_H

typedef struct {
	unsigned adapter;		/* 00: VA_: the one in use */
	unsigned monitor;		/* 02: VD_ */
	unsigned otherAdapter;		/* 04: the same of a second adapter, or 0 */
	unsigned otherMonitor;
	/* 08: 90h bytes from 0040:0000 on, the BIOS's data */
	int ports[8];
	int equipment;			/* 18: 0040:0010 */
	char others[0x37];
	unsigned char mode;		/* 51: 0040:0049 */
	unsigned columns;		/* 52 */
	int pageSize;
	unsigned pageStart;		/* 56 */
	unsigned cursors[8];		/* 58: for each page, the row in the high byte */
	int cursorShape;		/* 68 */
	unsigned char page;		/* 6A */
	int port;			/* 6B: the CRT controller's index register */
	char modeRegister;		/* 6D */
	char palette;			/* 6E */
	char notUsed[0x1D];
	unsigned char lastRow;		/* 8C: 0040:0084 */
	int characterHeight;
	unsigned char egaInfo;		/* 8F: 0040:0087 */
	char more[8];
	/* found out by 15DA */
	unsigned segment;		/* 98: of the screen's memory */
	unsigned char realMode;		/* 9A: the mode, but some modes of EGA cards have a number of their own; and NO_CLEAR */
	unsigned char rows;		/* 9B */
	int shape;			/* 9C: the cursor's */
	unsigned scanLines;		/* 9E */
	unsigned char colours;		/* A0: which of the three tables of colours fits */
	unsigned char computer;		/* A1: PC_ */
	char snow;			/* A2: a CGA that shows snow unless one waits for the retrace */
	unsigned char mouse;		/* A3: how many buttons the mouse has, or 0 */
} videoState;

/* colours */
#define NO_COLOURS	0		/* a monochrome adapter */
#define ALL_COLOURS	1
#define GREY_COLOURS	2		/* an adapter with colours, but the mode or the screen shows none */

/* the adapters */
#define VA_MDA		1
#define VA_CGA		2
#define VA_EGA		4
#define VA_MCGA		8
#define VA_VGA		0x10
#define VA_ATI		0x20		/* an EGA whose ROM has ATI's mark */
#define VA_HERCULES	0x40
#define VA_VIDEO7	0x200		/* has its own functions 6Fxxh in INT 10h */
#define VA_NEWER	(VA_EGA | VA_MCGA | VA_VGA)
#define VA_ANY		0x1F

#define PC_JUNIOR	4		/* computer */

/* realMode */
#define GREY_MODE	2		/* text in 80 columns without colours, */
#define COLOUR_MODE	3		/* with colours, */
#define MONO_MODE	7		/* and on an MDA */
#define MODE_HERCULES	15		/* 720 x 348: with a Hercules, its own graphics */
#define NO_CLEAR	0x80		/* the BIOS is to leave the screen's memory as it is */
#define MODE_BITS	0x7F		/* the rest of it */

/* the video BIOS: the functions that are used here, for AH */
#define VB_SET_MODE	0
#define VB_SET_SHAPE	1		/* of the cursor */
#define VB_SET_CURSOR	2
#define VB_SHOW_PAGE	5
#define VB_SET_COLOUR	0xB		/* on a CGA: BH is 0 for the background or the border, and 1 for the colours of mode 4 */
#define VB_FONT		0x11
#define VB_ALTERNATE	0x12
/* the same with a number in AL, for AX */
#define VB_CLEAR	0x600		/* CX and DX are the corners, BH is the attribute */
#define VB_SET_PALETTE	0x1002		/* all registers and the border, from ES:DX */
#define VIDEO7_SET_MODE	0x6F05		/* of an adapter with VA_VIDEO7: BL is the mode */

/* offsets in the BIOS's data, from 0040:0000 */
#define BD_EQUIPMENT	0x10
#define BD_MODE		0x49		/* and what follows: 30 bytes */
#define BD_PALETTE	0x66
#define BD_LAST_ROW	0x84		/* and what follows: 12 bytes */

extern videoState originalScreen;		/* DS:A39C: when the IDE started */
extern videoState userScreen;		/* DS:A440: the user program's */
extern videoState ideScreen;		/* DS:A4E4 */

extern void VIDEO_CALL(void);		/* 02C3:0091: INT 10h; keeps SI, DI and BP */
extern void getScreenState(videoState far *to);	/* 15DA:0000: TO may have a handle for its segment */

/* ---- ADAPTER.C (053C) */
extern void screenOff(videoState *v);	/* 0005: of an MDA or CGA */
extern void screenOn(videoState *v);	/* 004D */
extern void savePlane(void);		/* 00DB: the font, to savedPlane */
extern void restorePlane(void);		/* 0159 */
extern void setMode(videoState *from, videoState *to);	/* 01C9 */
extern void readPalette(char far *to);		/* 0286: 17 bytes */
extern void writePalette(char far *from);	/* 02C3 */
#define PALETTE		17		/* bytes: the 16 registers and the colour of the border */

/* ---- 0F0B: in protected mode, a selector for a segment of real mode; in real mode only the segment */
extern unsigned selectorOf(unsigned segment, unsigned size);	/* 0004 */
extern void freeSelector(unsigned selector);	/* 0036 */

/* Graphics modes overwrite plane 2 of the adapter's memory, which has the shapes of the characters in text modes. It is saved */
extern unsigned char egaPlanes;		/* DS:A398: PS_ */
#define PS_64K		1		/* an EGA with 64 KB in a mode of 350 lines. Nothing looks at it */
#define PS_ODD_EVEN	2		/* bytes of plane 2 have to be taken in twos */
#define PS_FONT_SAVED	4
#define PS_ALL		7
extern unsigned savedPlane;		/* DS:2AA8: handle of 8 KB */

/* ---- addresses in the BIOS's data, and of interrupt 1Dh */
extern char far * far *timings;			/* DS:2A8E: 0000:0074: the BIOS's tables of the 6845's registers */
extern unsigned char far *biosData;		/* DS:2A92: 0040:0000 */
extern unsigned char far *biosEquipment;	/* DS:2A96: 0040:0010 */
extern unsigned char far *biosModeControl;	/* DS:2A9A: 0040:0065 */
extern unsigned char far *biosEgaInfo;		/* DS:2A9E: 0040:0087 */

/* ---- VIDEO.C (0C25) */
#define SCREEN_COLUMNS	80
#define USUAL_ROWS	25
#define EGA_ROWS	43		/* with small letters */
#define VGA_ROWS	50
extern int userShown;			/* DS:2AB4: the user program's screen is the one that shows */
extern int userScreenLost;		/* DS:2AB6: its mode may be wrong: repairUserScreen() is needed */
extern int restorePalette;		/* DS:2AB0 */
extern videoState *shownState;		/* DS:2AB8 */
extern void restorePage(videoState *v);		/* 0004 */
extern void setBiosData(videoState *v);		/* 004D */
extern void changeMode(videoState *from, videoState *to);	/* 009F */
extern void switchVideo(videoState *to);	/* 014A */
extern int takeScreenRoom(void);		/* 01AE: 0 is not enough memory */
extern void dropPalettes(void);			/* 0454: at the end of the IDE */
extern void clearHiddenCells(void);		/* 0602 */
extern void clearIdeScreen(void);		/* 0695 */
extern void showIdeScreen(void);		/* 0787 */
extern void repairUserScreen(void);		/* 07EB */
extern void showUserScreen(void);		/* 086D */
extern void endIdeScreen(void);			/* 08C1 */
extern void startIdeScreen(int always);		/* 090D */
extern void setRows(unsigned char rows);	/* 0976 */
extern void useLargeLetters(void);		/* 0999: 25 lines */
extern void useSmallLetters(void);		/* 09A5: 43 or 50 lines */
extern void resetIdeScreen(int always);		/* 09CA */
extern int sameAdapter(void);			/* 09DC */
extern void openStatusLine(void);		/* 09F1 */
extern void drawDesktop(void);			/* 0A12 */

extern void waitForRetrace(char how);		/* 15DA:001F: against snow on a CGA: 0 no, 1 yes, 2 as the adapter needs it */

/* ---- FILLWORD.C */
extern void fillWords(void far *to, int value, int count);	/* 0BFC:0008 */

#endif
