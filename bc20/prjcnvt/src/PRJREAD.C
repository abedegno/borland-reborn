/* opts: -ms */
/* opts101: -ml */
/* PRJREAD.C: reads an old project file, which is text, into a list of names. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include "PRJFILE.H"
#include "PRJCNVT.H"

#define CTRL_Z	0x1A		/* the end of a text file */

/* the next character of the project file, or EOF; anything but printable characters and white
 * space ends the program */
static int get_char(FILE *fp)
{
	int c;

	c = getc(fp);
	if (((c < ' ' || c > '~') && !isspace(c) && c != '\r') != 0) {	/* match: the != 0 */
		if (c == CTRL_Z || c == EOF)
			return EOF;
		else
			error(msg_badprj);
	}
	return c;
}

/* skips white space; returns the character after it, which stays unread */
static int skip_space(FILE *fp)
{
	int c;

	while ((c = get_char(fp)) != EOF && isspace(c))
		;
	if (c != EOF)
		ungetc(c, fp);
	return c;
}

/* reads a file name, up to white space or a parenthesis; .C is added when it has no extension */
static char *read_name(FILE *fp)
{
	int c;
	char buf[80];		/* bug: nothing stops a longer name */
	int i;
	char *p;

	i = 0;
	while (!isspace(c = get_char(fp)) && c != EOF && c != ')' && c != '(')
		buf[i++] = c;
	ungetc(c, fp);
	buf[i] = 0;
	p = xmalloc(strlen(buf) + 1);
	strcpy(p, buf);
	strupr(p);
	return add_ext(p, ".C", 0);
}

/* reads file names, each with an optional list in parentheses, up to a ")" or the end.
 * bug: a ")" without a "(" ends the project there, without a message. */
DEP *read_list(FILE *fp)
{
	DEP *first = NULL;
	DEP *last = NULL;
	int c;
	DEP *dep = NULL;

	while ((c = skip_space(fp)) != EOF && c != ')') {
		dep = xmalloc(sizeof(DEP));
		if (first == NULL)
			first = dep;
		if (last)
			last->next = dep;
		dep->next = NULL;
		last = dep;
		dep->name = read_name(fp);
		c = skip_space(fp);
		if ((c = get_char(fp)) == '(')
			dep->depends = read_list(fp);
		else {
			dep->depends = NULL;
			ungetc(c, fp);
		}
	}
	get_char(fp);			/* the ")" */
	return first;
}

/* frees a list. Never called. */
void free_list(DEP *list)
{
	DEP *dep;

	while (list) {
		if (list->depends)
			free_list(list->depends);
		dep = list;
		list = list->next;
		free(dep);
	}
}
