/* RTL.H: functions of the library. Their names are the ones in version 2.0. */
#ifndef RTL_H
#define RTL_H

unsigned far pascal STRING_LENGTH(char far *text);
char far *far pascal STRING_COPY(char far *to, char far *from);
int far pascal STRING_COMPARE_NOCASE(char far *a, char far *b);
int far pascal TOLOWER(int c);
#ifdef IDE
void far pascal RTL_ITOA(int number, char far *text, int base);
#define RTL_ITOA10(number, text) RTL_ITOA(number, text, 10)
#else
void far pascal RTL_ITOA10(int number, char far *text);
#endif
void far pascal RTL_SCAN_LDOUBLE(char far *text, void far *real);

extern int RTL_ERRNO;
#define ERR_TOO_MANY_FILES 4
int far pascal RTL_OPEN(char far *name, int mode);
int far pascal RTL_CLOSE(int handle);
int far pascal RTL_READ(int handle, void far *to, unsigned count);
long far pascal RTL_LSEEK(int handle, long position, int from);
#ifdef IDE
/* the files of the IDE, which can be texts of the editor. They get the segment through a pointer, as in version 2.0 */
int far pascal IDE_OPEN(unsigned far *segment, unsigned offset, int mode);
int far pascal IDE_READ(int handle, unsigned far *segment, unsigned offset, unsigned count);
#endif

int far pascal FNSPLIT(char far *path, char far *drive, char far *directory, char far *name, char far *extension);
#define HAS_EXTENSION   2               /* in the result */
void far pascal FNMERGE(char far *path, char far *drive, char far *directory, char far *name, char far *extension);
char far *far pascal STRING_APPEND(char far *to, char far *from);
char far *far pascal STRING_FIND_LAST_CHAR(char far *text, int c);
int far pascal DOS_CALL_AH(int function, int cx, int dx);  /* INT 21h */
#define DOS_INPUT_STATUS 0x0B
#define DOS_GET_VERSION 0x30

/* in CPPMAIN.C */
void far pascal EXIT(int status);
void far pascal WRITE_STDOUT_STRING(char far *text);

struct date { int da_year; byte da_day, da_mon; };
struct time { byte ti_min, ti_hour, ti_hund, ti_sec; };
#endif
