/* FILENAME.H: names of files (0B03) */
#ifndef FILENAME_H
#define FILENAME_H

extern void splitName(char *path, char *name, char *directory, char *extension);	/* 0B03:0789 */
extern void copyText(char *to, char *from);			/* 0B03:0045 */
extern char *findCharacter(char *text, char c);			/* 0B03:0098 */
extern int sameFile(char far *a, char far *b);			/* 0B03:0630 */
extern void fullPath(char *to, char *from);			/* 0B03:0A12: with drive and directory, in capitals */
extern void cdecl formatInto(char far *to, char far *format, ...);	/* 0B03:0E1E */

#endif
