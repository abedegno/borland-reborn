/* opts: -ms -d */
/* opts101: -ml */
/* CONFIG.C: reads the options of the project file, and writes them as switches. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "PRJFILE.H"
#include "PRJ2MAK.H"
#include "OPTIONS.H"

#ifdef TC101
static char head_config[] = "#\t\t*Compiler Configuration File*\n";
#endif
char unused_star[3] = "*";	/* never used */
char auto_depend = 1;		/* the project checks the dependencies of objects */

#ifdef TC101
LINKOPTS linkopts;

/* the compiler's warnings. The table of options says which is which. */
WARNING warnings[58] = {
	{ 0, 0, 1 }, { 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 },
	{ 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 },
	{ 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 0 }, { 0, 0, 1 },
	{ 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, 1 },
	{ 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 1 },
	{ 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 0 },
	{ 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 },
	{ 0, 0, 1 }, { 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 0 }, { 0, 0, 0 },
	{ 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 },
	{ 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }
};
#else
char text[256];			/* what switch_text() returns */
char value[256];
#endif

/* for qsort() and bsearch(), by the number of the option */
static int cmp_option(const void *a, const void *b)
{
	const OPTION *x = a, *y = b;

	return x->id - y->id;
}

/* reads the options of the project into their variables; returns a list of those that differ
 * from the defaults, which the variables had */
OPTNODE *read_options(FILE *fp)
{
	char *buf;
	unsigned bufsize = 20;
	SECTION sect;
	OPTNODE *last = NULL;
	OPTNODE *first = NULL;
#ifdef TC101
	OPTNODE *node;
	OPTION *opt;
	int differs;
	int n = -1;
#else
	int differs;
	int n = -1;
	OPTION *opt;
	OPTNODE *node;
#endif

	linkopts.map = 1;
#ifndef TC101
	linkopts.other1 = 3;
	linkopts.pack = 1;
	linkopts.packsize = 0x2000;
	linkopts.align = DEF_ALIGN;
#endif
	buf = xmalloc(bufsize);
	while (options[++n].id != END_ID)
		;
	qsort(options, n, sizeof options[0], cmp_option);
	fread(&sect, 1, sizeof sect, fp);
	while (sect.id != END_ID) {
		opt = bsearch(&sect, options, n, sizeof options[0], cmp_option);
		if (opt) {
			if (bufsize < sect.size) {
				buf = realloc(buf, sect.size);
				bufsize = sect.size;
			}
			fread(buf, 1, sect.size, fp);
			if (opt->id >= OPT_TEXTS && opt->id < OPT_TEXTS_END)
				differs = strcmp(buf, opt->data);
			else
				differs = memcmp(buf, opt->data, opt->size);
			if (differs) {
				node = xmalloc(sizeof(OPTNODE));
				node->opt = opt;
				memcpy(opt->data, buf, sect.size);
				opt->data = xmalloc(sect.size);
				memcpy(opt->data, buf, sect.size);
				node->next = NULL;
				if (first == NULL)
					first = node;
				if (last)
					last->next = node;
				last = node;
			}
		} else if (sect.id == SECT_OPTIONS) {
			node = read_options(fp);
			if (first == NULL)
				first = node;
			if (last)
				last->next = node;
			/* bug: node is NULL when every option there has its default. The loop
			 * then reads the int at DS:2, which is 0, and last becomes NULL. */
			while (node->next)
				node = node->next;
			last = node;
		} else
			fseek(fp, sect.size, SEEK_CUR);
		fread(&sect, 1, sizeof sect, fp);
	}
	auto_depend = opt_autodepend;
	return first;
}

/* frees the list, but not the values */
void free_options(OPTNODE *list)
{
	OPTNODE *next;

	while (list) {
		next = list->next;
		free(list);
		list = next;
	}
}

#ifndef TC101
static char *switch_text(int id, void *data);
#endif

#ifdef TC101
/* returns the linker's switches for the options of the list, in one string.
 * bug: buf is gone when the function returns; main() copies it at once */
char *linker_switches(OPTNODE *list)
{
	OPTNODE *node;
	char *s;
	char buf[16];

	buf[0] = 0;
	if (list != NULL) {
		node = list;
		while (node) {
			if (node->opt->id >= OPT_LINKER && node->opt->id < OPT_COMPILER ||
			    node->opt->id == OPT_DEBUGINFO) {
				s = switch_text(node->opt->id, node->opt->data);
				if (s)
					strcat(buf, s);
			}
			node = node->next;
		}
	}
	return buf;
}
#else
/* returns the linker's switches for the options of the list, in one string.
 * bug: buf is gone when the function returns; main() copies it at once, and only its last few
 * bytes are overwritten by then */
char *linker_switches(OPTNODE *list)
{
	char buf[150];
	OPTNODE *node;
	char *s;

	buf[0] = 0;
	if (list != NULL) {
		node = list;
		while (node) {
			if (node->opt->id >= OPT_LINKER && node->opt->id < OPT_COMPILER ||
			    node->opt->id == OPT_DEBUGINFO ||
			    node->opt->id == OPT_SEGALIGN) {
				s = switch_text(node->opt->id, node->opt->data);
				if (s) {
					if (node->opt->id == OPT_PACKSIZE) {
						if (strstr(buf, "/P-") == NULL) {
							strcat(buf, "/P=");
							strcat(buf, s);
						}
					} else
						strcat(buf, s);
				}
			}
			node = node->next;
		}
	}
	return buf;
}

/* the same for the table of switches */
static int cmp_switch(const void *a, const void *b)
{
	const SWITCH *x = a, *y = b;

	return x->id - y->id;
}

/* sorts the table of switches by id, for bsearch(); returns how many there are */
int sort_switches(SWITCH *table)
{
	int i;

	for (i = 0; table[i].id != END_ID; i++)
		;
	/* the function for the other table; an id comes first in both */
	qsort(table, i, sizeof table[0], cmp_option);
	return i;
}

/* returns the switch that gives option id the value at data, "" when none is needed, or NULL
 * when the option has no switch. An option with two switches (253, 279) has two entries of one
 * function, so either will do. */
static char *switch_text(int id, void *data)
{
	SWITCH key;
	SWITCH *sw;

	key.id = id;
	sw = bsearch(&key, switches, switch_count, sizeof switches[0], cmp_switch);
	if (sw == NULL)
		return NULL;
	switch (sw->kind) {
	case SW_FLAG:
		sprintf(text, "%s", sw->text);
		return text;
	case SW_STRING:
		sprintf(text, "%s%s", sw->text, data);
		return text;
	case SW_CONVERT:
		strcpy(value, (*sw->convert)(data));
		sprintf(text, "%s", value);
		return text;
	case SW_NUMBER:
		if (sw->size == 1)
			sprintf(text, "%s%d", sw->text, *(char *)data);
		else
			sprintf(text, "%s%u", sw->text, *(int *)data);
		return text;
	default:
		error("Internal error");
		return NULL;
	}
}
#endif

/* writes the rule that makes the configuration file from the options of the list */
void write_config(FILE *out, OPTNODE *list, char *cfgname, char *makname)
{
	OPTNODE *node = list;
	char *s;

	if (fputs(head_config, out) == EOF)
		error(msg_diskfull);
	while (node) {
		if (node->opt->id == OPT_SSDS)
			/* for what it sets: a "!" after -m. bug in 2.0: -Fs itself is never
			 * written, and write_response(), which would link C0F?.OBJ, has
			 * run already. */
			s = switch_text(node->opt->id, node->opt->data);
		else if (node->opt->id == OPT_AUTODEPEND)
			auto_depend = *(char *)node->opt->data;
		node = node->next;
	}
	fprintf(out, "%s: %s\n", strlwr(cfgname), strlwr(makname));
	fprintf(out, "  copy &&|\n");
	node = list;
	while (node) {
		/* the linker's options are not for this file, nor the warnings after -w- */
		if ((node->opt->id < OPT_LINKER || node->opt->id >= OPT_COMPILER) &&
		    node->opt->id != OPT_DEBUGINFO &&
#ifndef TC101
		    node->opt->id != OPT_SEGALIGN &&
#endif
		    (node->opt->id >= OPT_WARNINGS && node->opt->id < OPT_WARNINGS_END && !compopts.warn) != 1) {
			s = switch_text(node->opt->id, node->opt->data);
#ifdef TC101
			if (s && node->opt->id != OPT_SSDS)
#else
			if (s && *s && node->opt->id != OPT_SSDS)
#endif
				fprintf(out, "%s\n", s);
		}
		node = node->next;
	}
#ifndef TC101
	if (far_data) {
		s = switch_text(OPT_THRESHOLD, &compopts.threshold);
		fprintf(out, "%s\n", s);
	}
	if (cpp_always) {
		s = switch_text(OPT_DEFEXT, defext);
		if (s && *s)
			fprintf(out, "%s\n", s);
	}
#endif
	fprintf(out, "| %s\n\n\n", strlwr(cfgname));
	free_options(list);
}
