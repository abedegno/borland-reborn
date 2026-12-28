/* _CLIB4.H: what the assembler-built C library modules OPENA to ZAPCTLZ share */

/* LDATA: 1 when a plain data pointer is far (compact, large and huge models) */
#if defined(__COMPACT__) || defined(__LARGE__) || defined(__HUGE__)
#define LDATA	1
#else
#define LDATA	0
#endif

/* LCODE: 1 when a plain function pointer is far (medium, large and huge models) */
#if defined(__MEDIUM__) || defined(__LARGE__) || defined(__HUGE__)
#define LCODE	1
#else
#define LCODE	0
#endif

/* for inline asm: load a data pointer into a register, with its segment when it has one */
#if LDATA
#define LDS_	lds
#define LES_	les
#define ES_	es:		/* the segment of what LES_ loaded */
#else
#define LDS_	mov
#define LES_	mov
#define ES_
#endif

/* around LDS_ and a DOS call */
#if LDATA
#define PUSH_DS	asm push ds
#define POP_DS	asm pop ds
#else
#define PUSH_DS
#define POP_DS
#endif

/* the same where the source lets a huge model function, which saves DS on entry, do without */
#if LDATA && !defined(__HUGE__)
#define SAVES_DS	1
#define SAVE_DS		asm push ds
#define RESTORE_DS	asm pop ds
#else
#define SAVES_DS	0
#define SAVE_DS
#define RESTORE_DS
#endif

extern int pascal near __IOerror(int code);	/* sets errno from a DOS error code (or minus an errno value); returns -1 */

extern unsigned _openfd[];	/* the open flags of each handle (O_RDONLY ... of fcntl.h) */

extern long pascal near __DOStimeToU(unsigned date, unsigned time);	/* a DOS date and time as time() has it */

extern unsigned _envSize;	/* the size of the array environ points to, in bytes */

/* the screen, as conio.h's functions know it */
typedef struct {
	unsigned char	windowx1, windowy1, windowx2, windowy2;
	unsigned char	attribute, normattr;
	unsigned char	currmode;
	unsigned char	screenheight, screenwidth;
	unsigned char	graphicsmode;
	unsigned char	snow;		/* 1: a CGA, to be written in the retrace only */
	unsigned	offset, segment;	/* of the screen's memory */
} VIDEOREC;
extern VIDEOREC _video;
