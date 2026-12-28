/* _CLIB3.H: internal functions, variables and assembler macros for the C library modules
   that are compiled through the assembler (shard clib3). */
#ifndef __CLIB3_H
#define __CLIB3_H

/* sets errno from a DOS error (or from a negated errno value); always returns -1 */
int pascal near __IOerror(int dosErr);

/* what open and creat leave in _exitopen, so that exit closes the files */
void _xclose(void);
extern void (*_exitopen)(void);

extern unsigned _notUmask;      /* the file mode bits that umask lets through */
extern long _StartTime;         /* the tick count when the program started */
extern unsigned __brklvl;       /* the end of the near heap */

/* seconds since 1970 of a DOS date and time */
long pascal near __DOStimeToU(unsigned date, unsigned time);
/* whether daylight saving time applies; with month 0, yday counts from 1 January */
int pascal near __isDST(unsigned hour, unsigned yday, unsigned month, unsigned year);
extern unsigned _monthDay[];    /* days in the year before each month */

/* the state of the text window functions */
typedef struct {
    unsigned char windowx1, windowy1, windowx2, windowy2;       /* counted from 0 */
    unsigned char attribute, normattr;
    unsigned char currmode;
    unsigned char screenheight, screenwidth;
    unsigned char graphicsmode;         /* no text on the screen */
    unsigned char snow;                 /* wait for retrace when writing to it */
    unsigned displayofs, displayseg;    /* the video memory */
} VIDEOREC;
void near _VideoInt(void);              /* interrupt 10h; registers in and out */
void near _c0crtinit(void);
void near _crtinit(unsigned char newmode);

/* the large data models' __brk and __sbrk */
int near _brk(void *addr);
void *near _sbrk(long incr);

/* Data pointers are far in the compact, large and huge models. In inline assembler
   LES_ and LDS_ load a pointer argument into ES:reg or DS:reg (or just reg in the
   small data models), ES_ is the segment override for data reached through ES, SS_ the one
   for data on the stack while DS may be another segment, and
   PUSH_DS/POP_DS keep DS over an LDS_. LDATA tells which case applies. */
#if defined(__COMPACT__) || defined(__LARGE__) || defined(__HUGE__)
#define LDATA 1
#define LES_ les
#define LDS_ lds
#define ES_ es:
#define SS_ ss:
#define PUSH_DS asm push ds;
#define POP_DS asm pop ds;
#else
#define LDATA 0
#define LES_ mov
#define LDS_ mov
#define ES_
#define SS_
#define PUSH_DS
#define POP_DS
#endif

#if defined(__MEDIUM__) || defined(__LARGE__) || defined(__HUGE__)
#define LPROG 1
#else
#define LPROG 0
#endif

/* as PUSH_DS and POP_DS, where every model may change DS: a huge model function saves and
   restores it without being asked */
#ifdef __HUGE__
#define KEEP_DS
#define RESTORE_DS
#else
#define KEEP_DS asm push ds;
#define RESTORE_DS asm pop ds;
#endif

/* NEAR_ENTRY gives the far function that follows it a second entry, name, for near calls
   from its own segment: it puts CS under the return address. With near code it is only
   another name. The lines are the ones a compiled module has around its code. */
#if LPROG
#define NEAR_ENTRY(name) \
    asm _TEXT segment byte public 'CODE'; \
    asm assume cs:_TEXT; \
    asm public name; \
    asm name proc near; \
    asm pop ax; \
    asm push cs; \
    asm push ax; \
    asm name endp; \
    asm _TEXT ends;
#else
#define NEAR_ENTRY(name) \
    asm _TEXT segment byte public 'CODE'; \
    asm assume cs:_TEXT; \
    asm public name; \
    asm name label near; \
    asm _TEXT ends;
#endif

/* offsets in union REGS and struct SREGS, whose members have names that the assembler
   takes for registers */
#define X_AX 0
#define X_BX 2
#define X_CX 4
#define X_DX 6
#define X_SI 8
#define X_DI 10
#define X_CFLAG 12
#define X_FLAGS 14
#define S_ES 0
#define S_DS 6

#endif
