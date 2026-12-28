/* PRJTOCFG.C: writes the configuration file from the option sections of the project file. */
/* opts: -ml -d */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "PRJCFG.H"

/* Writes a line to the configuration file. */
void putLine(char *line)
{
	if (fputs(line, cfgStream) == EOF || fputs("\n", cfgStream) == EOF)
		error(msgDiskFull);
}

/* qsort's and bsearch's comparison of two OPTIONs, by id. */
int compareId(const void *a, const void *b)
{
	OPTION *p = (OPTION *)a;
	OPTION *q = (OPTION *)b;

	return p->id - q->id;
}

/* Sorts the first count options by id. */
void pascal sortById(int count)
{
	qsort(options, count, sizeof(OPTION), compareId);
}

/* Finds the option of a section among the first count options, or returns NULL. A section
 * with two options, such as SEC_CPU, gives either of them; both have the same function. */
static OPTION * near pascal findById(int id, int count)
{
	OPTION *found;
	OPTION key;

	key.id = id;
	found = bsearch(&key, options, count, sizeof(OPTION), compareId);
	return found;
}

/* The value an option of one letter stands for: for -m its own value, or 255 when that is
 * 0; for any other, 0. Nothing calls this. */
int letterValue(OPTION *o)
{
	char *p = o->opt;

	p++;
	switch (*p) {
	case 'z':
		break;
	case 'm':
		if (!o->value)
			return 255;
		else
			return o->value;
	}
	return 0;
}

/* Writes the option for the setting val, or "" when it is the compiler's default.
 * bug: returns its own local array. The caller copies it at once, but an interrupt in
 * between can overwrite the end of a long one. */
static char * near pascal optionText(OPTION *o, char *val)
{
	char *p = val;
	char text[128];

	text[0] = 0;
	switch (o->kind) {
	case K_STRING:
		if (strncmp(p, o->var, 4) != 0 && p != NULL && *p)
			sprintf(text, "%s%s", o->opt, p);
		break;
	case K_FUNC:
		strcpy(text, (*o->convert)(p));
		break;
	case K_FLAG:
		strcpy(text, flagArg(o, p));
		break;
	case K_NUMBER:
		switch (o->size) {
		case 1:
			if (*val != *(char *)o->var)
				sprintf(text, "%s%d", o->opt, *val);
			break;
		case 2:
			if (*(int *)val != *(int *)o->var)
				sprintf(text, "%s%d", o->opt, *(int *)val);
			break;
		}
		break;
	}
	return text;
}

/* Goes to the first section of the project file. */
void toSections(void)
{
	fseek(prjStream, PRJ_HEADER, SEEK_SET);
}

/* Reads the sections of SEC_OPTIONS and writes the option of each to the configuration
 * file. SEC_SSDS is looked for first, as -m needs it (OPTIONS.C). Returns 0.
 * bug: when there is no SEC_SSDS the loop has stopped at SEC_END, and nothing is written.
 * bug: line has 80 bytes, but the directories and definitions can have 127 and the option's
 * own letters, and a long one overwrites the variables and the return address: the program
 * hangs with a -I of 120 characters. A section of more than 1028 bytes overruns data in the
 * same way. */
int writeConfig(void)
{
	OPTION *o;
	SECHEAD head;
	SECTION sec = { 0 };
	long start;
	char line[80];
	char data[1028];
	int count;

	count = 0;
	while (options[++count].id != SEC_END)
		;
	sortById(count);
	toSections();
	fread(&head, sizeof(head), 1, prjStream);
	start = ftell(prjStream);
	do {
		fread(&sec, sizeof(SECHEAD), 1, prjStream);
		fread(data, sec.size, 1, prjStream);
	} while (sec.id != SEC_SSDS && sec.id != SEC_END);
	if (sec.id == SEC_SSDS) {
		o = findById(SEC_SSDS, count);
		strcpy(line, optionText(o, data));
	}
	fseek(prjStream, start, SEEK_SET);
	while (sec.id != SEC_END) {
		fread(&sec, sizeof(SECHEAD), 1, prjStream);
		fread(data, sec.size, 1, prjStream);
		if ((o = findById(sec.id, count)) != NULL) {
			strcpy(line, optionText(o, data));
			if (line != NULL && line[0])
				putLine(line);
		}
	}
	return 0;
}
