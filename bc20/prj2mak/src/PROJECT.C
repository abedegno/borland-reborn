/* opts: -ms -d */
/* opts101: -ml */
/* PROJECT.C: reads the files and the Transfer menu of the project file. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "PRJFILE.H"
#include "PRJ2MAK.H"

char cfgsig[] = "Turbo C Configuration File \x1a";	/* never used */
char msg_transfer[] = "Unable to read transfer table.";
char prjsig[] = "Turbo C Project File \x1a";
char prjsig2[] = "\x01\r\x12\x17\x01\x1a";

char *strings;				/* section 37h, once it was needed */
int strsize;

/* returns string n of section 37h, or NULL when n is 0. next is the place in the file of a
 * section before it. The file stays where it was. */
static char *get_string(int n, FILE *fp, long next)
{
	int off;
	long pos;
	SECTION sect;

	if (n == 0)
		return NULL;
	if (strings == NULL) {
		pos = ftell(fp);
		fseek(fp, next, SEEK_SET);
		sect.size = 0;
		do {
			fseek(fp, sect.size, SEEK_CUR);
			if (fread(&sect, sizeof sect, 1, fp) != 1)
				break;
		} while (sect.id != SECT_STRINGS);
		strings = xmalloc(strsize = sect.size);
		fread(strings, strsize, 1, fp);
		fseek(fp, pos, SEEK_SET);
	}
	off = ((int *)strings)[n];
	return strings + off;
}

/* reads the section of files, which has size bytes, into a list. The file stays where it was. */
static PRJNODE *read_files(FILE *fp, int size)
{
#ifdef TC101
	long start;
	PRJNODE *node;
#else
	PRJNODE *node;
	long start;
#endif
	PRJNODE *first = NULL;
	PRJNODE *last = NULL;
	char *options;
	char *output;
	char *translator;
	FILEREC rec;

	start = ftell(fp);
	fread(&rec, sizeof rec, 1, fp);
	while (!(rec.flags & FILE_LAST)) {
		node = xmalloc(sizeof(PRJNODE));
		node->next = NULL;
		node->flags = rec.flags;
		node->name = xmalloc(strlen(rec.name) + 1);
		strcpy(node->name, strlwr(rec.name));
		options = get_string(rec.strings[0], fp, start + size);
		output = get_string(rec.strings[2], fp, start + size);
		translator = get_string(rec.strings[1], fp, start + size);
		if (options) {
#ifdef TC101
			node->options = xmalloc(strlen(options) + 1);
#else
			node->options = xmalloc(128);
#endif
			strcpy(node->options, options);
		} else
			node->options = NULL;
		if (strlwr(output)) {
			node->output = xmalloc(strlen(output) + 1);
			strcpy(node->output, output);
		} else
			node->output = NULL;
		if (translator) {
			node->translator = xmalloc(strlen(translator) + 1);
			strcpy(node->translator, translator);
		} else
			node->translator = NULL;
		if (first == NULL)
			first = node;
		if (last)
			last->next = node;
		last = node;
		fread(&rec, sizeof rec, 1, fp);
	}
	fseek(fp, start, SEEK_SET);
	return first;
}

/* returns the list of the project's files */
PRJNODE *read_project(FILE *fp)
{
#ifndef TC101
	PRJNODE *node;
#endif
	SECTION sect;
	PRJNODE *list = NULL;
#ifdef TC101
	PRJNODE *node;
#endif
	PRJNODE *old;

	fread(&sect, 1, sizeof sect, fp);
	while (sect.id != END_ID) {
		if (sect.id == SECT_FILES)
			list = read_files(fp, sect.size);
		if (sect.id == SECT_OPTIONS) {
			if ((node = read_project(fp)) != NULL) {
				old = list;
				list = node;
				while (node->next)
					node = node->next;
				node->next = old;
			}
		} else
			fseek(fp, sect.size, SEEK_CUR);
		fread(&sect, 1, sizeof sect, fp);
	}
	return list;
}

/* returns a list of the translators in the project's Transfer menu */
TRANS *read_transfers(FILE *fp)
{
#ifdef TC101
	TRANSFER *table;
	SECTION sect;
	TRANS *trans;
	int i;
	int n;
#else
	TRANS *trans;
	int i;
	TRANSFER *table;
	SECTION sect;
	int n;
#endif
	TRANS *list = NULL;

	fread(&sect, 1, sizeof sect, fp);
	while (sect.id != END_ID) {
		if (sect.id == SECT_TRANSFER) {
			table = xmalloc(sect.size);
			if (fread(table, sect.size, 1, fp) != 1)
				error(msg_transfer);
			n = sect.size / sizeof(TRANSFER);
			for (i = 0; i < n - 1; i++) {
				if (table[i].flags & TRANS_TRANSLATOR) {
					trans = xmalloc(sizeof(TRANS));
					trans->title = xstrdup(table[i].title);
#ifndef TC101
					trans->options = xstrdup(table[i].options);
#endif
					trans->program = xstrdup(table[i].program);
					trans->next = list;
					list = trans;
				}
			}
			free(table);
			return list;
		}
		fseek(fp, sect.size, SEEK_CUR);
		fread(&sect, 1, sizeof sect, fp);
	}
	return NULL;
}

/* 1 when the file is a project file, which is then read up to its first section */
int is_project(FILE *fp)
{
	int version;
	char buf[81];

	fread(buf, 1, sizeof prjsig, fp);
	if (strcmp(buf, prjsig) == 0) {
		fread(buf, 1, sizeof prjsig2, fp);
		if (strcmp(buf, prjsig2) == 0) {
			fread(&version, 1, sizeof version, fp);
			if ((version & 0xFF00) == PRJ_VERSION)
				return 1;
		}
	}
	return 0;
}
