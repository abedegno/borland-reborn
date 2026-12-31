/* STRINGS.H: strings (STRINGS.C) and characters (TOOLS.C) */
#ifndef STRINGS_H
#define STRINGS_H

#include "TDWNAMES.H"

/* ---- strings (STRINGS.C) */
char * far pascal copyText(char *s);	/* a new block with the same text; 0 for 0 */
void far pascal assignString(char **to, char *s);	/* a copy of S takes the place of *TO, which is disposed of */
void * far pascal cloneBlock(void *from, unsigned size);	/* a new block with the same bytes */
void far pascal lowerCase(char *s);
int far pascal matchWithWildcard(char *pattern, char *s, int prefixWillDo);	/* * and ? as in names of files */
void far pascal nameLeft(char **at, char *start);	/* to the word before, not beyond START */
void far pascal nameRight(char **at);	/* to the next word */
char * far pascal passBlanks(char *s);
void far pascal shortenText(char *s, int width);	/* only the last WIDTH characters, the first of them "..." */
void far pascal toCapitals(char *s);
char * far findName(char *line, int *column);	/* a copy of the name at *COLUMN, or 0; *COLUMN becomes its start */
int far changeName(char *line, int column, int removed, char *with);	/* puts another name there; by how much the line grew */
long far numberOf(char *s);		/* -1 when it is no decimal number */
#ifdef BC30
char * far pascal copyWithLanguage(char *s);	/* a copy of an expression, with the language of now behind the final zero */
#endif

/* ---- characters (TOOLS.C) */
int far pascal isLetter(char c);
int far pascal isDigit(char c);
int far pascal isHexValue(char c);	/* C is 0 to 15, as hexValue() gives it */
int far pascal hexValue(char c);	/* of a digit; -1 when it is none */
int far upperCase(int c);
void far pascal printable(char *to, char *from, int n);	/* copies N characters, with blanks for zeros */
#ifndef SCRATCH_LATER
extern char scratch[];			/* TEXTS.C: 82 bytes for texts that are put together */
#endif

#endif
