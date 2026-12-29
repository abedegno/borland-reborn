/* STRINGS.H: strings (STRINGS.C) and characters (TOOLS.C) */
#ifndef STRINGS_H
#define STRINGS_H

/* ---- strings (STRINGS.C) */
char * far pascal copyText(char *s);
void far pascal assignString(char **to, char *s);
void * far pascal cloneBlock(void *from, unsigned size);
void far pascal lowerCase(char *s);
void far pascal toCapitals(char *s);
int far pascal matchWithWildcard(char *pattern, char *s, int prefixWillDo);
void far pascal nameLeft(char **at, char *start);
void far pascal nameRight(char **at);
char * far pascal passBlanks(char *s);
void far pascal shortenText(char *s, int width);
long far numberOf(char *s);
char * far findName(char *line, int *column);
int far changeName(char *line, int column, int removed, char *with);

/* ---- characters (TOOLS.C) */
int far pascal isLetter(char c);
int far pascal isDigit(char c);
int far pascal isHexValue(char c);
int far pascal hexValue(char c);
int far upperCase(int c);
void far pascal printable(char *to, char *from, int n);
extern char scratch[];			/* TEXTS.C: 82 bytes for texts that are put together */

#endif
