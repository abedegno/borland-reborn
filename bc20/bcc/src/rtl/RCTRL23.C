/* target: CODE_1_RCTRL23 */
/* opts: -mm -G -O -Z -p */
/* Role: run-time library. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: BCC's Ctrl-C handler and its emergency cleanup.  RMAIN13C
   installs the code at CTRL_C_HANDLER_ENTRY (this function, per the
   context-call line in RINIT.C) as the INT 23h vector, and RUN_PROGRAM (RDRV388.C)
   takes it out while TASM or TLINK runs.  RCTRL23 puts back the INT 18h
   and INT 1Bh vectors saved at startup, closes and deletes a half-written
   output file (DISCARD_OUTPUT_FILE, RFILEIO.C) and releases the EMS and
   extended memory banks (SHUTDOWN_HEAP_BANKS).  It then returns far with
   the carry flag set; DOS takes a far return with carry set from an
   INT 23h handler as "abort the program".  LINE_HOOK (RINIT.C) also calls
   it directly after a Ctrl-Break, and ignores the carry.  The context
   lines above are build directives naming the file whose static RVECSET
   this one calls (RVECSET.C).  No standard C function corresponds. */
#ifdef IDE
/* The IDE's version (038B:006B to 0144) only installs, restores and tests; the handlers are in
   RIRQ1B.C.  This also replaces the vector handling of RMAIN13C.C and REXIT09F.C. */
#pragma option -y
#include <dos.h>
extern void interrupt far CTRL_C_HANDLER(void);
extern void interrupt far CTRL_BREAK_HANDLER(void);
extern void interrupt (far * far pascal RTL_GETVECT(int))();        /* 0D2E:0009 */
extern void far pascal RTL_SETVECT(int,void interrupt (far *)());   /* 0D2E:001B */
extern char far * far STATUS_LINE_FOR_STATE(void);  /* 03FF:0288 (inferred) */
extern unsigned int far PEEK_KEY(void);     /* 03FF:0925 (inferred) */
extern unsigned int far READ_KEY(void);     /* 03FF:0960 (inferred) */
extern unsigned int CTRL_BREAK_SEEN;
extern unsigned char SAVED_BREAK_STATE;     /* DS:8EFC: DOS's BREAK setting before */
extern void interrupt (far *SAVED_INT1B_VECTOR)();
extern void interrupt (far *SAVED_INT23_VECTOR)();
extern char far *STATUS_LINE;               /* DS:2238 (inferred) */
extern int IDE_WORD_27E4;                   /* DS:27E4: not known */

/* Installs both handlers.  With set_break, also turns DOS's BREAK off. */
void far pascal INSTALL_BREAK_HANDLERS(int set_break)
{
    if(set_break) {
        _AX=0x3300;
        geninterrupt(0x21);
        SAVED_BREAK_STATE=_DL;
        CTRL_BREAK_SEEN=0;
        _AX=0x3301;
        _DL=0;
        geninterrupt(0x21);
    }
    SAVED_INT1B_VECTOR=RTL_GETVECT(0x1B);
    RTL_SETVECT(0x1B,CTRL_BREAK_HANDLER);
    SAVED_INT23_VECTOR=RTL_GETVECT(0x23);
    RTL_SETVECT(0x23,CTRL_C_HANDLER);
}

/* Puts the old INT 1Bh and 23h vectors back and, when set_break is not 0, DOS's old BREAK
   setting too. */
void far pascal RESTORE_BREAK_HANDLERS(int set_break)
{
    RTL_SETVECT(0x1B,SAVED_INT1B_VECTOR);
    RTL_SETVECT(0x23,SAVED_INT23_VECTOR);
    if(set_break) {
        _AX=0x3301;
        _DL=SAVED_BREAK_STATE;
        geninterrupt(0x21);
    }
}

/* 1 when the user has pressed Ctrl-C or Ctrl-Break, and forgets it then. */
int far CTRL_BREAK_PRESSED(void)
{
    STATUS_LINE=STATUS_LINE_FOR_STATE();
    IDE_WORD_27E4=11;
    if((PEEK_KEY()&0xFF)==3 || CTRL_BREAK_SEEN) {
        READ_KEY();
        CTRL_BREAK_SEEN=0;
        return 1;
    }
    return 0;
}
#else
/* context: RVECSET.C */
/* context-helper-entry: RVECSET */
/* context-call: 0x15 RVECSET RVECSET_BODY */
/* context-call: 0x25 RVECSET RVECSET_BODY */
/* Actual callback protocol: _loadds preserves DS and selects DGROUP for
   the C cleanup calls, and far-return with carry set. This is not IRET. */
typedef void far *RawAddress;
extern RawAddress SAVED_INT18_VECTOR;
extern RawAddress SAVED_INT1B_VECTOR;
extern void far pascal DISCARD_OUTPUT_FILE(void);
extern void far pascal SHUTDOWN_HEAP_BANKS(void);
static void far pascal _loadds RCTRL23(void)   /* Ctrl-C handler: restores vectors, discards the output file, releases heap banks and returns with carry set so DOS aborts. */
{
    RVECSET(0x18,SAVED_INT18_VECTOR);
    RVECSET(0x1B,SAVED_INT1B_VECTOR);
    DISCARD_OUTPUT_FILE();
    SHUTDOWN_HEAP_BANKS();
    asm stc;
}
#endif
