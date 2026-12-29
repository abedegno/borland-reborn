/* DRVLINK.H: the declarations and record layouts of driver/DRVLINK.C. */
/* DRVLINK.H: the declarations and record layouts of driver/DRVLINK.C. */
#ifndef DRVLINK_H
#define DRVLINK_H
#include <dos.h>
#include <dir.h>
#include "DATA.H"
#include "OVL.H"
struct Argument { struct Argument far *next; char text[1]; };
struct search_entry { unsigned char reserved[2]; struct search_entry far *next; char far *directory; };
struct LineBuffer { struct LineBuffer far *next; char far *text; };
struct ModelLibraries { char near *startup; char near *runtime; char near *math; };
typedef int (near pascal *PathCallback)(char far *);
extern unsigned char OPTION_FLAGS;
extern unsigned int ERROR_COUNT;
extern char far *LINK_OUTPUT_NAME;
extern char near _CTYPE[];
extern int far pascal FNSPLIT(char far *,char far *,char far *,char far *,char far *);
extern unsigned int far pascal STRING_LENGTH(char far *);
extern char far * far pascal MALLOC(unsigned int);
extern char far * far pascal STRING_COPY(char far *,char far *);
extern char far * far pascal STRING_APPEND(char far *,char far *);
extern void far pascal SHUTDOWN_HEAP_BANKS(void);
extern int far pascal STRING_COMPARE_NOCASE(char far *,char far *);
extern int far pascal FINDFIRST(char far *,struct ffblk far *,int);
extern void far pascal FNMERGE(char far *,char far *,char far *,char far *,char far *);
extern int far pascal FINDNEXT(struct ffblk far *);
extern int far pascal TOLOWER(int);
extern char far * far pascal STRING_FIND_LAST_CHAR(char far *,int);
extern int far pascal DOS_CALL_AH(int,int,int);
extern int far pascal RTL_OPEN(char far *,unsigned int);
extern int far pascal RTL_CLOSE(unsigned int);
extern long far pascal RTL_LSEEK(unsigned int,long,unsigned int);
extern unsigned int far pascal RTL_READ(unsigned int,char far *,unsigned int);
extern void far pascal WRITE_STDOUT_STRING(char far *);
extern void far cdecl REPORT_ERROR(unsigned int,...);
extern void far cdecl RTL_DPRINTF(char far *,...);
static int near pascal PREPROCESS_ONE_FILE(char far *);
static char far * near pascal REPLACE_EXTENSION(char far *,char far *);
static void near pascal COMPILE_FILE_REPORT_ERRORS(char far *);
static int near pascal EXPAND_WILDCARDS(char far *,PathCallback);
static void near pascal STRIP_EXTENSION(char far *);
static unsigned int near pascal READ_RESPONSE_FILE(unsigned int,struct LineBuffer far * far *);
#endif
