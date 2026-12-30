/* opts: -ms -d */
/* TARGETS.C: builds the targets of the makefile from the files and the Transfer menu of the project. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <dir.h>
#include "PRJFILE.H"
#include "PRJ2MAK.H"
#include "OPTIONS.H"

char tlink_name[] = "tlink";		/* never used */
char cc_macro[] = "$(CC) ";
int have_rc = 0;			/* a command line has $RC. Set, never used. */
char resname[80] = "";			/* the .RES file of the project */
char defname[80] = "";			/* the .DEF file of the project */

char depends[128];			/* the file names of the macro $DEP() */
char *cmdbuf;				/* build_targets() makes command lines here */
char outname[138];			/* for the macro $OUTNAME */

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
				strcat(result, upper(cfgfilename));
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
				strcat(result, upper(prjfilename));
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
