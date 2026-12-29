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
	int columns;			/* 52 */
	int pageSize;
	unsigned pageStart;		/* 56 */
	unsigned cursors[8];		/* 58: for each page, the row in the high byte */
	int cursorShape;		/* 68 */
	unsigned char page;		/* 6A */
	int port;			/* 6B: the CRT controller's index register */
	char modeRegister;		/* 6D */
	char palette;			/* 6E */
	char notUsed[0x1D];
	char lastRow;			/* 8C: 0040:0084 */
	int characterHeight;
	unsigned char egaInfo;		/* 8F: 0040:0087 */
	char more[8];
	/* found out by 15DA */
	unsigned segment;		/* 98: of the screen's memory */
	unsigned char realMode;		/* 9A: the mode, but some modes of EGA cards have a number of their own; and NO_CLEAR */
	unsigned char rows;		/* 9B */
	int shape;			/* 9C: the cursor's */
	unsigned scanLines;		/* 9E */
	unsigned char colours;		/* A0: 0: a monochrome adapter; 1: a mode without colours; 2: colours */
	unsigned char computer;		/* A1: PC_ */
	char snow;			/* A2: a CGA that shows snow unless one waits for the retrace */
	unsigned char mouse;		/* A3: how many buttons the mouse has, or 0 */
} videoState;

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

extern videoState startScreen;		/* DS:A39C: when the IDE started */
extern videoState userScreen;		/* DS:A440: the user program's */
extern videoState ideScreen;		/* DS:A4E4 */

extern void VIDEO_CALL(void);		/* 02C3:0091: INT 10h; keeps SI, DI and BP */
extern void getScreenState(videoState far *to);	/* 15DA:0000: TO may have a handle for its segment */

#endif
