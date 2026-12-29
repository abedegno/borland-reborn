/* FILENAME.H: names of files, and texts in the data segment (0B03, FILENAME.C) */
#ifndef FILENAME_H
#define FILENAME_H

/* ---- texts */
extern void capitalsFar(char far *text);			/* 0B03:0003 */
extern void capitals(char *text);				/* 0B03:0026 */
extern unsigned textLength(char *text);				/* 0B03:0035 */
extern char *copyText(char *to, char *from);			/* 0B03:0045 */
extern char *copyLetters(char *to, char *from, unsigned count);	/* 0B03:0059: puts no 0 at the end of a longer text */
extern char *joinText(char *to, char *more);			/* 0B03:0070 */
extern int compareTexts(char *a, char *b);			/* 0B03:0084: 0 when they are equal */
extern char *findCharacter(char *text, char c);			/* 0B03:0098 */
/* as sprintf(), with formats of its own; see formatText() in FILENAME.C. Returns the length */
extern int cdecl formatInto(char far *to, char far *format, ...);	/* 0B03:0E1E */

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
extern char pathDirectory[];		/* DS:A008 */
extern char pathName[];			/* DS:A05C */
extern char pathSuffix[];		/* DS:A065 */
extern char pathDrive[];		/* DS:A06A */

extern char slash;			/* DS:298E: '\\', or '/' when DOS takes that for switches; SWITCHAR.C */
extern char switchLetter;		/* DS:A06E */
extern int acceptAnyName;		/* DS:2930: no message for a name that DOS does not allow */
extern int acceptPorts;			/* DS:2932: only CON and NUL are refused as names of files */

extern int splitPath(char far *path, char *drive, char *directory, char *name, char *extension);	/* 0B03:0158 */
extern char isSlash(char c);					/* 0B03:03E6 */
extern char *addSlash(char *path);				/* 0B03:0401 */
extern void joinInto(char far *path, char *drive, char *directory, char *name, char *extension);	/* 0B03:043C */
extern void wholeDirectory(char *drive, char *directory, char *current);	/* 0B03:04F9 */
extern int sameFile(char far *a, char far *b);			/* 0B03:0630 */
extern int completeName(char *path, char *directory, char *name, char *extension);	/* 0B03:0789 */
extern int splitName(char far *path);				/* 0B03:09D0 */
extern void joinName(char far *path);				/* 0B03:09F1 */
extern void fullPath(char *to, char *from);			/* 0B03:0A12: with drive and directory, in capitals */
extern int findOnPath(char *name, char *path, int currentToo);	/* 0B03:0EC1 */

/* ---- texts on the screen of DOS; a byte 0xFF and the one after it are left out */
extern void writeCharacter(char c);				/* 0B03:0939: by the BIOS */
extern void writeText(char *text);				/* 0B03:094C */
extern void printCharacter(char c);				/* 0B03:097E: by DOS */
extern void printText(char far *text);				/* 0B03:098F */

/* ---- FSTRPBRK.C (0D58), FSTRNCMP.C (0D54), SWITCHAR.C (0BFD) */
extern char far *findAnyOf(char far *text, char far *characters);	/* 0002 */
extern int compareLetters(char far *a, char far *b, int n);	/* 0007: capitals are not the same as small letters */
extern void askSwitchLetter(void);				/* 000D: sets slash and switchLetter */

#endif
