/* target: ovr112_FILETIME */
/* opts: -mm -G -O -Z -p */
/* opts101ide: -mm -O -Z -p */
/* in 3.0: 13 at 0000 */
/* Role: run-time library: returns a file's DOS date and time stamp through findfirst, or 0;
   used by precompiled headers and object output. Entry points: FILE_TIME. Map of all
   sources: docs/SOURCE-MAP.md. */
/* Overview: one small helper.  FILE_TIME looks the file up with FINDFIRST
   (RFFIND.C, DOS findfirst) and returns the DOS time and date words of the
   ffblk as one long: ff_ftime in the low word and ff_fdate, which follows
   it in struct ffblk, in the high word.  0 means the file was not found.
   The object writer (output/OMFWRITE.C) and the assembler text writer
   (output/ASMTEXT.C) record the stamp of files they name; DRVLINK uses
   a nonzero result as an existence test.  It is like Turbo C's getftime,
   but takes a path instead of an open handle. */

#ifdef IDE
/* In the IDE a file may be open in an editor window.  Then the time its text was last
   changed counts, not the disk's.  -1 means no such file, or an empty one. */
#pragma option -y
#include <dos.h>
#include <io.h>
#include <dir.h>
extern void far pascal GET_DTA(void far * far *);
extern void far pascal SET_DTA(void far *);
extern int far pascal FIND_FILE(char far *,char next,int attrib);  /* DOS 4Eh, or 4Fh when next is 1 */
#ifdef BC30
#define OPEN_FILE openDosFile          /* the compiler has an OPEN_FILE of its own */
#endif
extern int far pascal OPEN_FILE(char far *,int mode);
extern void far pascal CLOSE_FILE(int);
extern void far DOS_CALL(void);                                  /* int 21h, watched for critical errors */
#ifdef BC30
#define WINDOW_FILE_NAME whichFile
#define EDITOR_FILE_TIME editorFileTime
#define SET_EDITOR_FILE_TIME setTextTime
#define IN_EDITOR inEditor
#define CURRENT_FILE_TIME timeNow
#define HEAP_MODE_SET_BIT13 loadBlock
#endif
extern int far pascal IN_EDITOR(char far *);
extern long far pascal EDITOR_FILE_TIME(char far *);
extern void far pascal SET_EDITOR_FILE_TIME(char far *,long);
#ifdef BC30
extern int far pascal isPresent(unsigned int);
extern char far * far pascal WINDOW_FILE_NAME(void far *);
#else
extern char near * far pascal WINDOW_FILE_NAME(void far *);
#endif
extern struct EditWindow far * far pascal farAddress(void far *);   /* the address of a pointer whose segment is a handle */
extern void far pascal HEAP_MODE_SET_BIT13(void far *);
extern void far pascal RTL_GETDATE(struct date far *);
extern void far pascal RTL_GETTIME(struct time far *);
extern void far *EDITED_WINDOW;         /* inferred */
/* What is used here of a window's record and of the segment that holds a text. */
struct EditWindow { char other[0x18]; unsigned int far *text; };
#ifdef BC30
struct EditText { char other[0x9A]; unsigned char changed; };
#else
struct EditText { char other[0x98]; unsigned char changed; };    /* bit 0: changed since it was saved (inferred) */
#endif

/* The file's time on the disk; -1 when there is no such file or it is empty. */
long far pascal DISK_FILE_TIME(char far *path)
{
    int status;
    void far *saved;
    struct ffblk info;
    GET_DTA(&saved);
    SET_DTA(&info);
    status=FIND_FILE(path,0,0);
    SET_DTA(saved);
    if(status!=0)
        return -1L;
    return info.ff_fsize!=0 ? ((long)info.ff_fdate<<16)+(unsigned int)info.ff_ftime : -1L;
}

/* The time of the text in the editor when the file is open there, else the disk's. */
long far pascal FILE_TIME(char far *path)
{
    if(IN_EDITOR(path))
        return EDITOR_FILE_TIME(path);
    return DISK_FILE_TIME(path);
}

/* Sets a file's time on the disk. */
void far pascal SET_FILE_TIME(char *path,long stamp)
{
    int date;
    int time;
    int handle;
    date=stamp>>16;
    time=stamp&0xFFFF;
    if((handle=OPEN_FILE(path,0))>0) {
        _CX=time;
        _DX=date;
        _AX=0x5701;
        _BX=handle;
        DOS_CALL();
        CLOSE_FILE(handle);
    }
}

/* The same, but not for a stamp that means "no time". */
void far pascal SET_KNOWN_FILE_TIME(char *path,long stamp)
{
    if(stamp!=-1L && stamp!=0L)
        SET_FILE_TIME(path,stamp);
}

/* The present date and time in the form of a file's time. */
static long far CURRENT_FILE_TIME(void)
{
    struct time now;
    struct date today;
    struct ftime stamp;
    RTL_GETDATE(&today);
    RTL_GETTIME(&now);
    stamp.ft_year=today.da_year-1980;
    stamp.ft_month=today.da_mon;
    stamp.ft_day=today.da_day;
    stamp.ft_hour=now.ti_hour;
    stamp.ft_min=now.ti_min;
    stamp.ft_tsec=now.ti_sec>>1;
    return *(long *)&stamp;
}

#ifdef BC30
#pragma option -1                       /* match: this function alone ends with LEAVE */
#endif
/* Keeps the time of the text in the current window: now when it was changed (in 1.01 always), else the disk's. */
void far UPDATE_EDITOR_FILE_TIME(void)
{
#ifdef TC101
    SET_EDITOR_FILE_TIME(WINDOW_FILE_NAME(EDITED_WINDOW),CURRENT_FILE_TIME());
#else
    unsigned int far *text;
    long stamp;
    text=farAddress(EDITED_WINDOW)->text;
#ifdef BC30
    if(!isPresent(*text))
#else
    if(*text<=0x1000)                   /* not in conventional memory: load it (inferred) */
#endif
        HEAP_MODE_SET_BIT13(text);
    if(((struct EditText _seg *)*text)->changed&1)
        stamp=CURRENT_FILE_TIME();
    else
        stamp=DISK_FILE_TIME(WINDOW_FILE_NAME(EDITED_WINDOW));
    SET_EDITOR_FILE_TIME(WINDOW_FILE_NAME(EDITED_WINDOW),stamp);
#endif
}
#else
#include <dir.h>
#include "RTL.H"

/* Returns a file's DOS time and date as one long, or 0 when not found. */
long far pascal FILE_TIME(char far *path)
{
    struct ffblk info;
    if (FINDFIRST(path, &info, 0) == 0)
        return *(long *)&info.ff_ftime;
    return 0L;
}
#endif
