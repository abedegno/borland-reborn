/* opts: -ms -d */
/* PROJECT.C: reads the files and the Transfer menu of the project file, and builds the targets of
 * the makefile from them. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <dir.h>
#include "PRJFILE.H"
#include "PRJ2MAK.H"
#include "OPTIONS.H"

char cfgsig[] = "Turbo C Configuration File \x1a";	/* never used */
char msg_transfer[] = "Unable to read transfer table.";
char prjsig[] = "Turbo C Project File \x1a";
char prjsig2[] = "\x01\r\x12\x17\x01\x1a";
char tlink_name[] = "tlink";		/* never used */
char cc_macro[] = "$(CC) ";
int have_rc = 0;			/* a command line has $RC. Set, never used. */
char resname[80] = "";			/* the .RES file of the project */
char defname[80] = "";			/* the .DEF file of the project */

char *strings;				/* section 37h, once it was needed */
int strsize;
char depends[128];			/* the file names of the macro $DEP() */
char *cmdbuf;				/* build_targets() makes command lines here */
char outname[138];			/* for the macro $OUTNAME */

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
	PRJNODE *node;
	long start;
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
			node->options = xmalloc(128);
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
	PRJNODE *node;
	SECTION sect;
	PRJNODE *list = NULL;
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
	TRANS *trans;
	int i;
	TRANSFER *table;
	SECTION sect;
	int n;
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
					trans->options = xstrdup(table[i].options);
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

/* returns the program of the translator with that title, or "" */
char *find_program(TRANS *list, char *title)
{
	while (list && strcmp(list->title, title))
		list = list->next;
	if (list)
		return list->program;
	else
		return "";
}

/* returns the command line of the translator with that title, or "" */
char *find_options(TRANS *list, char *title)
{
	while (list && strcmp(list->title, title))
		list = list->next;
	if (list)
		return list->options;
	else
		return "";
}

/* returns the text at *textp with its Transfer macros replaced, for the file filename. It stops at
 * the end of the text or after a ")", and moves *textp there; a macro with an argument in
 * parentheses calls it for the argument. A macro that stands for text with macros in it puts
 * that text into the caller's buffer at *textp for a moment. Unknown macros are dropped.
 * bug: result is gone when the function returns; the callers copy it at once. */
char *expand(char **textp, char *filename)
{
	int n;
	char *end;
	char drive[MAXDRIVE];
	char name[MAXFILE];
	char ext[MAXEXT];
	char saved[128];
	char result[128] = "";
	char macro[128] = "";
	char **pp = textp;
	char dir[80];

	do {
		if (**pp == '$') {
			(*pp)++;
			n = 0;
			while (isalnum(**pp))
				macro[n++] = *(*pp)++;
			macro[n] = 0;
			if (stricmp(macro, "CONFIG") == 0)
				strcat(result, upper(cfgfname));
			if (stricmp(macro, "OUTNAME") == 0) {
				if (outname[0] != 0)
					strcat(result, upper(outname));
				else {
					strcpy(saved, *pp);
					if (objpath[0] != 0)
						sprintf(*pp, "%s\\$NAME($EDNAME).OBJ", upper(objpath));
					else
						strcpy(*pp, "$NAME($EDNAME).OBJ");
					strcat(result, expand(pp, filename));
					strcpy(*pp, saved);
				}
			} else if (stricmp(macro, "DEP") == 0) {
				/* the names go to build_targets(), and are taken out of the text */
				while (isspace(**pp))
					(*pp)++;
				while (**pp == '(')
					(*pp)++;
				strcpy(depends, *pp);
				end = depends;
				while (*end != ')')
					end++;
				strcpy(*pp, end + 1);
				*end = 0;
			} else if (stricmp(macro, "EDNAME") == 0)
				strcat(result, upper(filename));
			else if (stricmp(macro, "INC") == 0)
				strcat(result, upper(include_dirs));
			else if (stricmp(macro, "IMPLIB") == 0) {
				if (implib == IMPLIB_EXE)
					strcpy(*pp, "$DRIVE($EXENAME)$DIR($EXENAME)$NAME($EXENAME).LIB $EXENAME");
				else if (implib == IMPLIB_DEF)
					sprintf(*pp, "$DRIVE($EXENAME)$DIR($EXENAME)$NAME($EXENAME).LIB %s",
						upper(defname));
			} else if (stricmp(macro, "LIB") == 0)
				strcat(result, upper(lib_dirs));
			else if (stricmp(macro, "RC") == 0) {
				have_rc = 1;
				strcpy(saved, *pp);
				sprintf(*pp, "$SAVE CUR $NOSWAP $CAP MSG(RC2MSG) -R -I$INC -FO %s $EDNAME",
					resname);
				strcat(result, expand(pp, filename));
				strcpy(*pp, saved);
			} else if (stricmp(macro, "CAP") == 0) {
				/* the IDE's own macros: skipped with their argument */
				while (isspace(*++*pp))
					;
				while ((!ispunct(*++*pp) || **pp == '(' || **pp == ')') &&
				       !isspace(**pp) && **pp != 0)
					;
				while (isspace(*++*pp))
					;
			} else if (stricmp(macro, "SAVE") == 0) {
				while (isspace(*++*pp))
					;
				while ((!ispunct(*++*pp) || **pp == '(' || **pp == ')') &&
				       !isspace(**pp) && **pp != 0)
					;
				while (isspace(*++*pp))
					;
			} else if (stricmp(macro, "MEM") == 0) {
				while (*++*pp != ')' && **pp != 0)
					;
				while (isspace(*++*pp))
					;
			} else if (stricmp(macro, "NOSWAP") == 0) {
				while (isspace(*++*pp))
					;
			} else if (stricmp(macro, "TASM") == 0) {
				strcpy(saved, *pp);
				strcpy(*pp, "$EDNAME,$OUTNAME");
				strcat(result, expand(pp, filename));
				strcpy(*pp, saved);
			} else if (stricmp(macro, "PRJNAME") == 0)
				strcat(result, upper(prjfname));
			else if (stricmp(macro, "EXENAME") == 0)
				strcat(result, upper(exename));
			else if (stricmp(macro, "DRIVE") == 0) {
				while (**pp == '(')
					(*pp)++;
				strcpy(saved, expand(pp, filename));
				fnsplit(saved, drive, dir, name, ext);
				strcat(result, upper(drive));
			} else if (stricmp(macro, "DIR") == 0) {
				while (**pp == '(')
					(*pp)++;
				strcpy(saved, expand(pp, filename));
				fnsplit(saved, drive, dir, name, ext);
				strcat(result, upper(dir));
			} else if (stricmp(macro, "NAME") == 0) {
				while (**pp == '(')
					(*pp)++;
				strcpy(saved, expand(pp, filename));
				fnsplit(saved, drive, dir, name, ext);
				strcat(result, upper(name));
			} else if (stricmp(macro, "EXT") == 0) {
				while (**pp == '(')
					(*pp)++;
				strcpy(saved, expand(pp, filename));
				fnsplit(saved, drive, dir, name, ext);
				strcat(result, upper(ext));
			}
			if (**pp == ')') {
				(*pp)++;
				break;
			}
		} else
			strncat(result, (*pp)++, 1);
	} while (**pp != 0);
	return result;
}

/* returns the target of the project itself, whose deps are what is linked; after it (next) comes
 * a target for each file */
TARGET *build_targets(char *exename, PRJNODE *file, TRANS *transfers)
{
	TARGET *target;
	TARGET *first = NULL;
	TARGET *last = NULL;
	TARGET *prj;
	DEP *dep;
	DEP *lastlink = NULL;
	DEP *link;
	int use_cc;
	int use_tasm;
	int is_lib;
	char *s;
	char *p;
	TRANS *trans;
	char c;				/* set, never used */
	char buf[126];

	p = buf;
	cmdbuf = xmalloc(4096);
	*cmdbuf = 0;
	prj = xmalloc(sizeof(TARGET));
	/* bug: exename has the output directory before the name, and may be longer than this */
	prj->name = xmalloc(14);
	strcpy(prj->name, exename);
	prj->deps = NULL;
	prj->cmds = NULL;
	strlwr(objpath);
	while (file) {
		is_lib = 0;
		depends[0] = 0;
		*cmdbuf = 0;
		target = xmalloc(sizeof(TARGET));
		target->next = NULL;
		use_cc = use_tasm = 0;
		if (file->output == NULL) {
			file->output = xmalloc(1);
			*file->output = 0;
		}
		if (file->options == NULL) {
			file->options = xmalloc(1);
			*file->options = 0;
		}
		if (file->translator && *file->translator != 0) {
			for (trans = transfers; trans; trans = trans->next)
				if (stricmp(trans->title, file->translator) == 0)
					break;
			/* bug: without a Transfer menu the file gets no program, and its rule has
			 * the file name alone as the command */
			if (transfers) {
				if (trans == NULL)
					error("Translator '%s' not defined", file->translator);
				if (strcmp(trans->title, "~Turbo Assembler") == 0) {
					use_tasm = 1;
					strcpy(cmdbuf, "$(TASM) ");
					if (*file->output == 0 && objpath && *file->options == 0)
						file->options = xstrdup(trans->options);
				} else if (strcmp(trans->title, "R~esource Compiler") == 0) {
					if (*file->options == 0) {
						free(file->options);
						file->options = xstrdup(trans->options);
					}
					strcpy(cmdbuf, trans->program);
					strcat(cmdbuf, " ");
					if (*file->output == 0) {
						if (objpath[0] != 0)
							sprintf(buf, "%s\\%s", objpath,
								add_ext(file->name, ".res", 1, 0));
						else
							strcpy(buf, add_ext(file->name, ".res", 1, 0));
						free(file->output);
						file->output = xstrdup(buf);
					}
					strcpy(resname, file->output);
				} else if (strcmp(trans->title, "~Import Library") == 0) {
					/* bug: the IDE's title is "~Import Librarian", so this is
					 * not reached with the IDE's own menu */
					if (*file->options == 0)
						file->options = xstrdup(trans->options);
					strcpy(cmdbuf, trans->program);
					strcat(cmdbuf, " ");
					if (*file->output == 0) {
						free(file->output);
						file->output = xstrdup(add_ext(file->name, ".def", 1, 0));
					}
					strcpy(defname, file->output);
				} else {
					if (*file->options == 0)
						file->options = xstrdup(trans->options);
					strcpy(cmdbuf, trans->program);
					strcat(cmdbuf, " ");
				}
			}
		} else {
			use_cc = 1;
			strcpy(cmdbuf, cc_macro);
		}
		target->deps = NULL;
		if (*file->output != 0)
			target->name = xstrdup(file->output);
		else if (is_linked(file->name)) {
			target->name = xstrdup(file->name);
			if (strstr(file->name, ".def")) {
				if (*file->output == 0) {
					free(file->output);
					file->output = xstrdup(add_ext(file->name, ".def", 1, 0));
				}
				strcpy(defname, file->output);
			} else if (strstr(file->name, ".lib"))
				is_lib = 1;
		} else {
			if ((s = strrchr(file->name, '\\')) == NULL)
				s = file->name;
			else
				s++;
			target->name = add_ext(s, ".obj", 1, 0);
		}
		if (use_tasm && *file->options == 0)
			file->options = xstrdup(find_options(transfers, "~Turbo Assembler"));
		/* bug: a file for the compiler with options of its own gets a command with neither
		 * -c nor the name of the file */
		if (*file->options != 0) {
			strcpy(outname, file->output);
			strcpy(buf, file->options);
			p = buf;
			strcpy(buf, expand(&p, file->name));
			c = 0;
			free(file->options);
			file->options = xstrdup(buf);
			strcat(cmdbuf, file->options);
		} else {
			if (use_cc)
				strcat(cmdbuf, "-c ");
			strcat(cmdbuf, file->name);
		}
		/* the implicit rules make a source in the current directory with no options */
		if (use_cc && strchr(file->name, '\\') == NULL && !not_source(file->name) &&
		    *file->options == 0)
			target->cmds = NULL;
		else if (use_tasm && strchr(file->name, '\\') == NULL && !not_source(file->name) &&
			 *file->options == 0)
			target->cmds = NULL;
		else {
			target->cmds = xmalloc(sizeof(CMD));
			target->cmds->next = NULL;
			target->cmds->text = xstrdup(cmdbuf);
		}
		target->deps = xmalloc(sizeof(DEP));
		target->deps->next = NULL;
		target->deps->name = xstrdup(file->name);
		if (depends[0] != 0) {
			dep = target->deps;
			s = strtok(depends, " ");
			while (s) {
				dep->next = xmalloc(sizeof(DEP));
				dep = dep->next;
				dep->name = xstrdup(s);
				dep->next = NULL;
				s = strtok(NULL, " ");
			}
		}
		target->nolink = (file->flags & FILE_NOLINK) != 0;
		target->nodebug = (file->flags & FILE_NODEBUG) != 0;
		target->overlay = (file->flags & FILE_OVERLAY) != 0;
		any_nodebug = any_nodebug || target->nodebug;
		if (target->name) {
			if (first == NULL)
				first = target;
			if (last)
				last->next = target;
			last = target;
		}
		link = xmalloc(sizeof(DEP));
		link->name = xstrdup(target->name);
		link->nolink = target->nolink;
		link->nodebug = target->nodebug;
		link->overlay = target->overlay;
		if (is_lib)
			link->is_lib = 1;
		else
			link->is_lib = 0;
		link->next = NULL;
		if (prj->deps == NULL)
			prj->deps = link;
		if (lastlink)
			lastlink->next = link;
		lastlink = link;
		file = file->next;
	}
	prj->next = first;
	/* write_link() skips this command and writes one for TLINK */
	strcpy(cmdbuf, cc_macro);
	strcat(cmdbuf, "-e");
	strcat(cmdbuf, strlwr(prj->name));
	prj->cmds = xmalloc(sizeof(CMD));
	prj->cmds->next = NULL;
	prj->cmds->text = xstrdup(cmdbuf);
	free(cmdbuf);
	return prj;
}
