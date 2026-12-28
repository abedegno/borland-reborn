/* DEFTOKEN.H: the tokens of a .DEF file, as yacc numbers them. A single character ('@', '=',
 * '.') is its own token. The scanner is in DEFLEX.C, the grammar in DEFPARSE.C. */

#define NAMEWORD	257		/* a name without quotes */
#define ANYWORD		258		/* the same; the scanner never gives it */
#define STRING		259		/* 'text' */
#define NUMBER		260
#define ATTRIBUTE	261		/* PRELOAD, MOVEABLE, SHARED and the other such words */
#define CODE		262
#define DATA		263
#define DESCRIPTION	264
#define EXPORTS		265
#define HEAPSIZE	266
#define IMPORTS		267
#define LIBRARY		268
#define NAME		269
#define OLD		270
#define PROTMODE	271
#define SEGMENTS	272
#define STACKSIZE	273
#define STUB		274
#define REALMODE	275
#define OS2		276
#define WINDOWS		277
#define DOS4		278
#define INITGLOBAL	279
#define INITINSTANCE	280
#define WINDOWAPI	281
#define WINDOWCOMPAT	282
#define NOTWINDOWCOMPAT	283
#define RESIDENTNAME	284
#define NODATA		285
#define CLASS		286
#define EXETYPE		287
#define RESIDENT	288		/* scanned, but not in the grammar */
