/* _VIDEO.H: the text screen and its window */
#ifndef ___VIDEO_H
#define ___VIDEO_H

/* The state of the text window. The fields as far as screenwidth are those of conio.h's struct
   text_info. */
typedef struct {
    unsigned char windowx1, windowy1;   /* the window's corners, counted from 0 */
    unsigned char windowx2, windowy2;
    unsigned char attribute;            /* the colour of new text */
    unsigned char normattr;             /* the colour at the start of the program */
    unsigned char currmode;             /* the BIOS video mode */
    unsigned char screenheight, screenwidth;
    unsigned char graphicsmode;         /* 1: not a text mode */
    unsigned char snow;                 /* 1: a CGA, to be written in the retrace only */
    unsigned displayofs, displayseg;    /* the address of the video memory */
} VIDEOREC;

/* match: in the huge model, where each module has a data segment of its own, a variable that was
   declared extern is reached through its segment even in the module that defines it. The
   library's CRTINIT does not do that, so it defines __IN_CRTINIT. */
#ifndef __IN_CRTINIT
extern VIDEOREC _video;
#endif

void near _crtinit(unsigned char newmode);      /* sets the video mode and fills in _video */
void near _VideoInt(void);              /* interrupt 10h; registers in and out */
unsigned near _wherexy(void);           /* the cursor's row (high byte) and column, from 0 */

/* writes n characters of s in the window, and gives the last one */
int pascal near __cputn(const void *s, unsigned n, void *unused);

/* scrolls a box, its corners counted from 0; lines 0 clears it */
#define SCROLL_UP   6                   /* func: the BIOS's functions */
#define SCROLL_DOWN 7
void pascal near __scroll(unsigned char func, unsigned char left, unsigned char top,
                          unsigned char right, unsigned char bottom, unsigned char lines);

/* These count columns and rows from 1. A cell is a character and its attribute. */
int pascal near __validatexy(int left, int top, int right, int bottom);         /* is the box on the screen? */
void far *pascal near __vptr(int x, int y);     /* the address of a cell in video memory */
void pascal near __screenio(void far *dst, void far *src, int n);       /* copies n cells to, from or on the screen */
void pascal near __vram(void far *dst, void far *src, int n);   /* the same, never through the BIOS */

/* near entries of getche and ungetch */
int near _Ngetche(void);
int near _Nungetch(int c);

#endif
