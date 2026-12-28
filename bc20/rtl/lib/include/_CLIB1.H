/* _CLIB1.H: library internals that Borland's own headers do not declare,
   for the C library modules ACCESS to INSLINE */
#ifndef __CLIB1_H
#define __CLIB1_H

/* the text window and the video mode, kept by the CRTINIT module */
typedef struct {
    unsigned char windowx1, windowy1;       /* the window, counted from 0 */
    unsigned char windowx2, windowy2;
    unsigned char attribute;                /* colour of new text */
    unsigned char normattr;                 /* colour at the start of the program */
    unsigned char currmode;                 /* BIOS video mode */
    unsigned char screenheight, screenwidth;
    unsigned char graphicsmode;             /* not a text mode */
    unsigned char needcgasync;              /* CGA: write in retrace only */
    void far *displayptr;                   /* video memory */
} VIDEOREC;
extern VIDEOREC _video;

/* console and screen */
unsigned cdecl near _wherexy(void);         /* cursor: row in the high byte, column in the low */
void cdecl near _VideoInt(void);            /* int 10h; arguments and results in registers */
void pascal near __scroll(char dir, char x1, char y1, char x2, char y2, char lines);
                                            /* dir: 6 up, 7 down; lines 0 clears the box */
int pascal near __validatexy(int x1, int y1, int x2, int y2);   /* is the box on the screen? */
void far * pascal near __vptr(int x, int y);                    /* a cell in video memory */
void pascal near __vram(void far *cell, void far *source, int count);
void pascal near __screenio(void far *to, void far *from, int count);   /* copy cells */

/* writers: put n characters of s in a stream (or on the console), give the number written */
int pascal near __cputn(const void *s, unsigned n, void *stream);
int pascal near __fputn(const void *s, unsigned n, void *stream);

/* the cores of the printf and scanf families */
int pascal near __vprinter(int pascal near (*writer)(const void *s, unsigned n, void *stream),
                           void *stream, const char *format, void _ss *args);
int cdecl near _scanner(int near (*get)(void *stream), void near (*unget)(int c, void *stream),
                        void *stream, const char *format, void *args);
int near _Nfgetc(void *stream);             /* near versions of fgetc, ungetc, getche, ungetch */
void near _Nungetc(int c, void *stream);
int near _Ngetche(void *stream);
void near _Nungetch(int c, void *stream);

/* processes */
int cdecl near _exec(char *path, char *command, char *environment);
int cdecl near _LoadProg(int cdecl near (*loader)(char *path, char *command, char *environment),
                         char *path, char **args, char **environment, int usepath);

/* errors, files, exit */
int pascal near __IOerror(int doserror);    /* set errno from a DOS error; gives -1 */
char * pascal near __MKNAME(char *name, unsigned number);       /* a temporary file's name */
void cdecl near _exitclean(int status);     /* flush, close, restore vectors and leave */
extern void (*_exitbuf)(void);              /* what exit calls when these parts are linked in: */
extern void (*_exitfopen)(void);            /* buffers, streams, handles */
extern void (*_exitopen)(void);
void _xfclose(void);                        /* closes every stream at exit */

/* time */
int pascal near __ISDST(int hour, int day, int month, int year);    /* daylight saving time? */

/* the far heap */
extern void huge *_heapbase;                /* first byte after the program */
extern void huge *_brklvl;                  /* end of the heap in use */
extern void huge *_heaptop;                 /* end of the program's memory */

#endif
