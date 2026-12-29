/* target: ovr167 */
/* tprof: seg036 */
/* tdw: seg034_05F6 */
/* td286: seg006 */
/* opts: -mm -O -d -Y -Z */
/* STRINGS.C: strings on the heap, and the words of a line */
#include "SYMBOLS.H"
#include "TEXTS.H"

#if !defined(PROFILER) && !defined(INSTALLER) && !defined(TD286)
char enterConditionText[] = "Enter expression for conditional breakpoint";	/* for ERRTEXT.C */
#endif

#define LINEWIDTH	80		/* the longest name, and the longest line that changeName() changes */

/* *TO becomes a copy of S; its old string is disposed of */
void far pascal assignString(register char **to, register char *s)
{
	dispose(*to);
	*to = copyText(s);
}

/* a copy of S on the heap */
char * far pascal copyText(register char *s)
{
	register char *copy;

	if (s) {
		copy = newBlock(strlen(s) + 1);
		if (copy)
			strcpy(copy, s);
		return copy;
	}
	return 0;
}

/* the same for any block */
void * far pascal cloneBlock(void *from, register unsigned size)
{
	register void *copy;

	copy = newBlock(size);
	if (copy)
		movmem(from, copy, size);
	return copy;
}

void far pascal lowerCase(register char *s)
{
	for (; *s; s++)
		if (*s >= 'A' && *s <= 'Z')
			*s += 'a' - 'A';
}

void far pascal toCapitals(register char *s)
{
	for (; *s; s++)
		if (*s >= 'a' && *s <= 'z')
			*s += 'A' - 'a';
}

/* does S fit PATTERN, with its '*', '?' and '\' before a character that stands for itself?
   With PREFIXWILLDO the pattern may end before S does; behind a '*' it always may */
int far pascal matchWithWildcard(register char *pattern, register char *s, int prefixWillDo)
{
	if (strcmp(pattern, starText) == 0)
		return 1;
	do {
		if (*pattern == 0 && prefixWillDo)
			return 1;
		if (*pattern == '\\')
			pattern++;
		else if (*pattern == '*') {
			do {
				if (matchWithWildcard(pattern + 1, s, 1))
					return 1;
			} while (*s++);
			return 0;
		} else if (*pattern == '?' && *s)
			continue;
		if (*pattern != *s)
			return 0;
	} while (*pattern++ && *s++);
	return 1;
}

/* move *AT to the start of the word before it, not beyond START */
void far pascal nameLeft(register char **at, char *start)
{
	register char *p = *at;

	while (p > start && !isNameCharacter(p[-1]))
		p--;
	while (p > start && isNameCharacter(p[-1]))
		p--;
	*at = p;
}

/* move *AT behind this word, to the next one */
void far pascal nameRight(register char **at)
{
	register char *p = *at;

	while (*p && isNameCharacter(*p))
		p++;
	while (*p && !isNameCharacter(*p))
		p++;
	*at = p;
}

/* the first character of S that is no blank */
char * far pascal passBlanks(register char *s)
{
	while (*s && *s == ' ')
		s++;
	return s;
}

/* keep the last WIDTH characters, and begin them with "..." when some were lost */
void far pascal shortenText(register char *s, register int width)
{
	int length;

	length = strlen(s);
	if (length > width) {
		movmem(s + length - width, s, width);
		setmem(s, 3, '.');
		s[width] = 0;
	}
}

/* the number that S says in decimal digits; -1 when there is anything else in it */
long far numberOf(register char *s)
{
	long n;
	char c;

	n = atol(s);
	while ((c = *s++) != 0)
		if (c < '0' || c > '9')
			return -1;
	return n;
}

#ifndef INSTALLER
/* the start of the name at COLUMN of LINE, or of the one that ends before it */
static char * near pascal startOfName(register char *line, int column)
{
	register char *p;

	p = line + column;
	if (*p == 0)
		p--;
	if (isNameCharacter(*p) || isNameStart(*p)) {
		while (p >= line)
			if (isNameCharacter(*p))
				p--;
			else {
				if (isNameStart(*p))
					p--;
				break;
			}
		p++;
	}
	return p;
}

/* a copy of the name at *COLUMN, which is moved to its start; or 0 */
#ifdef TD286
#undef register			/* match: here Turbo C 2.01 needs the keyword (README.md, `register') */
char * far findName(char *line, int *column)
{
	int n, length;
	register char *p, *to;
#define register
#else
char * far findName(char *line, register int *column)
{
	int length;
	register char *p;
	char *to;
	int n;
#endif

	length = strlen(line);
	if (*column == length)
		--*column;
	if (*column < length) {
		p = startOfName(line, *column);
		*column = p - line;
		if (isNameStart(*p)) {
			for (to = scratch, n = 1; isNameCharacter(*to = *p) && n < LINEWIDTH; to++, p++, n++)
				;
			*to = 0;
			return copyText(scratch);
		}
	}
	return 0;
}

/* put WITH in place of the first REMOVED characters of the name at COLUMN; by how much the line grew.
   bug (read, not run): memcpy copies upwards, so when the line grows its rest is overwritten before it is moved */
int far changeName(char *line, int column, int removed, char *with)
{
	register char *p;
	register int length;

	p = startOfName(line, column);
	length = strlen(with);
	memcpy(p + length, p + removed, line + LINEWIDTH + 1 - (p + length));
	line[LINEWIDTH] = 0;
	memcpy(p, with, length);
	return length - removed;
}
#endif
