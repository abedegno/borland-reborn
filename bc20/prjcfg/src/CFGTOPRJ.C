/* CFGTOPRJ.C: reads the options of the configuration file into the settings. */
/* opts: -ml -d */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include "PRJCFG.H"

static int notUsed = 0;

/* Reads the next option of f: skips to the character lead, and returns it with what
 * follows, up to white space. Returns "" at the end of the file.
 * bug: returns its own local array (see optionText()), and has no check for an option of 80
 * characters or more. */
static char * near pascal nextOption(FILE *f, char lead)
{
	int c;
	char *p;
	char text[80];

	p = text;
	c = 0;
	while ((char)(c = getc(f)) != lead && !feof(f))
		;
	if (feof(f))
		return "";
	*p = c;
	while ((c = getc(f)) != EOF && !isspace((char)c) && c != 0x1A)
		*++p = c;
	if (ferror(f))
		error(msgReadCfg);
	*++p = 0;
	return text;
}

/* Makes the name under which an option can be in the table: only the first letters of an
 * option that has text or a value after them; an option that is on or off turned round,
 * "-a-" for "-a" and "-a" for "-a-"; and a warning as it is. Except in -L, -I and -D, arg is
 * cut off at a ';'.
 * bug: name is the caller's 8 bytes. An option of 7 characters or more leaves it without a
 * zero byte, and one that starts with -w is copied whole, however long. */
void optionName(char *arg, char *name)
{
	char *p = arg;
	char *end;

	memset(name, 0, 4);
	if ((p = strchr(p, ';')) != NULL && arg[1] != 'L' && arg[1] != 'I' && arg[1] != 'D')
		*p = 0;
	switch (arg[1]) {
	case 'A':
	case 'D':
	case 'I':
	case 'L':
	case 'P':
	case 'V':
	case 'W':
	case 'm':
	case 'n':
	case 'r':
		strncpy(name, arg, 2);
		return;
	case 'F':
	case 'z':
		strncpy(name, arg, 3);
		return;
	case 'f':
		if (arg[2] != 'f') {
			strncpy(name, arg, 2);
			return;
		}
		break;
	case 'w':
		if (strlen(arg) > 4) {
			strcpy(name, arg);
			return;
		}
		break;
	default:
		break;
	}
	strncpy(name, arg, 7);
	end = name + strlen(name) - 1;
	if (*end == '-')
		*end = 0;
	else
		strcat(name, "-");
	return;			/* match: the code has this second jump to the end */
}

/* qsort's and bsearch's comparison of two OPTIONs, by the option's text. */
int compareName(const void *a, const void *b)
{
	OPTION *p = (OPTION *)a;
	OPTION *q = (OPTION *)b;

	return strcmp(p->opt, q->opt);
}

/* Sorts the first count options by their text. */
void sortByName(int count)
{
	qsort(options, count, sizeof(OPTION), compareName);
}

/* How many letters of an option come before its text or number; 0 for an option without. */
int nameLength(char *arg)
{
	switch (arg[1]) {
	case 'D':
	case 'I':
	case 'L':
	case 'g':
	case 'i':
	case 'j':
	case 'n':
		return 2;
	case 'F':
	case 'z':
		return 3;
	}
	return 0;
}

/* Finds an option among the first count options, or returns NULL.
 * bug: key.opt has 8 bytes, and an option without text is copied to it whole: a word of 50
 * letters after a '-' overwrites the return address, and the program hangs. */
OPTION *findByName(char *arg, int count)
{
	OPTION *found;
	OPTION key;
	int n;

	if ((n = nameLength(arg)) != 0) {
		strncpy(key.opt, arg, n);
		key.opt[n] = 0;
	} else
		strcpy(key.opt, arg);
	found = bsearch(&key, options, count, sizeof(OPTION), compareName);
	return found;
}

/* Sets the setting of o from the option arg.
 * bug: a number is stored as an int, but the settings of -i, -j and -g are one byte each,
 * one after the other: -j clears the number of -g, and -g that of -i. */
void setOption(OPTION *o, char *arg)
{
	char *var = o->var;
	char *val;
	int n;
	char *p;

	switch (o->kind) {
	case K_STRING:
		p = arg + strlen(o->opt);
		if (arg[1] == 'L' || arg[1] == 'I')
			strupr(p);
		strncpy(var, p, o->size);
		break;
	case K_FUNC:
		val = (*o->convert)(arg);
		memmove(var, val, o->size);
		break;
	case K_FLAG:
		val = flagArg(o, arg);
		memmove(var, val, o->size);
		break;
	case K_NUMBER:
		p = arg;
		while (!isdigit(*++p))
			;
		n = atoi(p);
		*(int *)var = n;
		break;
	}
}

/* Reads the configuration file and sets every option it has. Unknown options are passed
 * over. Returns 0.
 * bug: for -P with nothing after it, the search for the extension runs on past the end of
 * the option, into whatever the last ones left in line, and beyond. */
int readConfig(void)
{
	char name[8];
	OPTION *o;
	char *p;
	char line[80];
	int count;

	count = 0;
	while (options[++count].id != SEC_END)
		;
	sortByName(count);
	while (!feof(cfgStream)) {
		strcpy(line, nextOption(cfgStream, '-'));
		if (line[0] == 0)
			continue;
		optionName(line, name);
		if ((o = findByName(name, count)) == NULL)
			o = findByName(line, count);
		if (o == NULL)
			continue;
		setOption(o, line);
		if (o->id == SEC_FARDATA && (p = strchr(line, '=')) != NULL) {
			p++;
			strcpy(name, "thresh");
			o = findByName(name, count);
			setOption(o, p);
		} else if (o->id == SEC_FM) {
			strcpy(name, "-Ff");
			o = findByName(name, count);
			setOption(o, name);
			strcpy(name, "-Fc");
			o = findByName(name, count);
			setOption(o, name);
			strcpy(name, "-Fs");
			o = findByName(name, count);
			setOption(o, name);
		} else if (o->id == SEC_CPLUS) {
			strcpy(name, "defext");
			o = findByName(name, count);
			for (p = &line[2]; !isalpha(*p) && *p != '.'; p++)
				;
			setOption(o, p);
		}
	}
	return 0;
}
