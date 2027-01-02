/* COMPILER.H: functions and variables of the compiler (bcc/src, resident part) that the IDE uses, too, and for which no header there serves it */
#ifndef COMPILER_H
#define COMPILER_H

extern char near TOKEN_TEXT_BUFFER[];	/* also the place for a text that is put together or an error's message */
extern int DOS_CALL(void);		/* INT 21h with the registers as they are; gives AX */
extern void USER_BREAK(void);		/* ends the compile or the link after Ctrl-Break */
extern long ROOM_LEFT(void);		/* free memory in bytes */
extern int IN_EDITOR(char far *name);	/* 0, or -2 less the number of the editor window that has the file */

/* ---- the times of files */
extern long FILE_TIME(char far *name);
extern void SET_KNOWN_FILE_TIME(char *name, long time);

/* ---- the library (bcc/src/rtl) */
extern void cdecl C0_TERMINATE(int code);
extern char far * far pascal RTL_GETENV(char far *name);
extern char far * far pascal RTL_STRCHR(char far *text, int c);	/* not `char c', as its source has it: a word is pushed */
extern char far * far pascal RTL_STRNCPY(char far *to, char far *from, unsigned count);

extern void STRING_APPEND_N(char far *to, char far *from, unsigned size);

/* kinds of characters, as in <ctype.h> */
#ifdef BC30
#define CTYPE_BY_CHAR	CHAR_TYPES		/* INPUT.H of 3.0's compiler */
#endif
extern unsigned char CTYPE_BY_CHAR[];
#if defined(BC30) && __BORLANDC__ >= 0x400		/* compiled by 3.0 */
#define IS_BLANK(c)	(CTYPE_BY_CHAR[c] & 1)
#define IS_DIGIT(c)	(CTYPE_BY_CHAR[c] & 2)
#define IS_LOWER(c)	(CTYPE_BY_CHAR[c] & 8)
#define IS_LETTER(c)	(CTYPE_BY_CHAR[c] & 0xC)
#else
#define IS_BLANK(c)	(((signed char *)CTYPE_BY_CHAR)[c] & 1)
#define IS_DIGIT(c)	(((signed char *)CTYPE_BY_CHAR)[c] & 2)
#define IS_LOWER(c)	(((signed char *)CTYPE_BY_CHAR)[c] & 8)
#define IS_LETTER(c)	(((signed char *)CTYPE_BY_CHAR)[c] & 0xC)
#endif

#endif
