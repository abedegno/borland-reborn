/* FILENAME.H: names of files, and texts in the data segment (FILENAME.C) */
#ifndef FILENAME_H
#define FILENAME_H

/* ---- texts */
extern void capitalsFar(char far *text);
extern void capitals(char *text);
#ifdef BC30
/* in the large model the library's own functions do for texts in the data segment, too */
#include "RTL.H"
#define textLength	STRING_LENGTH
#define copyText	STRING_COPY
#define joinText	STRING_APPEND
#define compareTexts	STRING_COMPARE
#define copyLetters	RTL_STRNCPY
#define RTL_STRCHR	findCharacter
extern char *copyLetters(char *to, char *from, unsigned count);	/* puts no 0 at the end of a longer text */
extern char *findCharacter(char *text, int c);
#else
extern int textLength(char *text);
extern char *copyText(char *to, char *from);
extern char *copyLetters(char *to, char *from, unsigned count);	/* puts no 0 at the end of a longer text */
extern char *joinText(char *to, char *more);
extern int compareTexts(char *a, char *b);			/* 0 when they are equal */
extern char *findCharacter(char *text, char c);
#endif
/* as sprintf(), with formats of its own; see formatText() in FILENAME.C. Returns the length */
extern int cdecl formatInto(char far *to, char far *format, ...);

/* ---- names of files */
#define PATH_SIZE	80		/* a name with drive and directory, and the 0 */
#define DRIVE_SIZE	4		/* "C:" */
#define DIRECTORY_SIZE	80
#define DOS_DIRECTORY	66		/* the longest directory of DOS, without the drive and with the 0 */
#define NAME_SIZE	9
#define EXTENSION_SIZE	5		/* with its dot */

/* what a name has: the result of splitPath(), splitName() and completeName() */
#define HAS_WILDCARD	0x01		/* '*' or '?' */
#define HAS_EXTENSION	0x02
#define HAS_NAME	0x04
#define HAS_DIRECTORY	0x08
#define HAS_DRIVE	0x10
#define IS_COMPLETE	0x20		/* completeName(): the directory exists */

/* the parts of the last name that splitName() took apart */
extern char pathDirectory[];
extern char pathName[];
extern char pathSuffix[];
extern char pathDrive[];

extern char slash;			/* '\\', or '/' when DOS takes that for switches; SWITCHAR.C */
extern char switchLetter;
extern int acceptAnyName;		/* no message for a name that DOS does not allow */
extern int acceptPorts;			/* only CON and NUL are refused as names of files */

extern int splitPath(char far *path, char *drive, char *directory, char *name, char *extension);
extern char isSlash(char c);
extern char *addSlash(char *path);
extern void joinInto(char far *path, char *drive, char *directory, char *name, char *extension);
extern void wholeDirectory(char *drive, char *directory, char *current);
extern int sameFile(char far *a, char far *b);
extern int completeName(char *path, char *directory, char *name, char *extension);
extern int splitName(char far *path);
extern void joinName(char far *path);
extern void fullPath(char *to, char *from);			/* with drive and directory from the root, without "." and ".." */
extern int findOnPath(char *name, char *path, int currentToo);

/* ---- texts on the screen of DOS; a byte 0xFF and the one after it are left out */
extern void writeCharacter(char c);				/* by the BIOS */
extern void writeText(char *text);
extern void printCharacter(char c);				/* by DOS */
extern void printText(char far *text);

/* ---- FSTRPBRK.C, FSTRNCMP.C, SWITCHAR.C */
extern char far *findAnyOf(char far *text, char far *characters);
extern int compareLetters(char far *a, char far *b, int n);	/* capitals are not the same as small letters */
extern void askSwitchLetter(void);				/* sets slash and switchLetter */

#endif
