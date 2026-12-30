/* opts: -ml */
/* TARGETS.C of PRJ2MAK 1.0: builds the targets of the makefile from the files of the project. */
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

char *cmdbuf;				/* build_targets() makes command lines here */

/* returns the text at *textp with its Transfer macros replaced, for the file filename. It stops at
 * the end of the text or after a ")", and moves *textp there; a macro with an argument in
 * parentheses calls it for the argument. Unknown macros are dropped.
 * bug: result is gone when the function returns. */
char *expand(char **textp, char *filename)
{
	char **pp;
	char drive[MAXDRIVE];
	char name[MAXFILE];
	char ext[MAXEXT];
	char saved[128];
	char result[128] = "";
	char macro[128] = "";
	char dir[80];
	int n;

	pp = textp;
	do {
		if (**pp == '$') {
			(*pp)++;
			n = 0;
			while (isalnum(**pp))
				macro[n++] = *(*pp)++;
			macro[n] = 0;
			if (strcmp(macro, "CONFIG") == 0)
				strcat(result, cfgfilename);
			else if (strcmp(macro, "EDNAME") == 0)
				strcat(result, filename);
			else if (strcmp(macro, "TASM") == 0)
				;
			else if (strcmp(macro, "PRJNAME") == 0)
				strcat(result, prjfilename);
			else if (strcmp(macro, "EXENAME") == 0)
				strcat(result, exename);
			else if (strcmp(macro, "DRIVE") == 0) {
				while (**pp == '(')
					(*pp)++;
				strcpy(saved, expand(pp, filename));
				fnsplit(saved, drive, dir, name, ext);
				strcat(result, drive);
			} else if (strcmp(macro, "DIR") == 0) {
				while (**pp == '(')
					(*pp)++;
				strcpy(saved, expand(pp, filename));
				fnsplit(saved, drive, dir, name, ext);
				strcat(result, dir);
			} else if (strcmp(macro, "NAME") == 0) {
				while (**pp == '(')
					(*pp)++;
				strcpy(saved, expand(pp, filename));
				fnsplit(saved, drive, dir, name, ext);
				strcat(result, name);
			} else if (strcmp(macro, "EXT") == 0) {
				while (**pp == '(')
					(*pp)++;
				strcpy(saved, expand(pp, filename));
				fnsplit(saved, drive, dir, name, ext);
				strcat(result, ext);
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
	TARGET *first = NULL;
	TARGET *last = NULL;
	TARGET *target;
	TARGET *prj;
	DEP *lastlink = NULL;
	DEP *link;
	char *s;
	char missing;			/* find_file() did not find it. Not looked at here. */
	TRANS *trans;
	int use_cc;
	int is_lib;

	cmdbuf = xmalloc(4096);
	*cmdbuf = 0;
	prj = xmalloc(sizeof(TARGET));
	prj->name = xmalloc(14);
	s = strrchr(exename, '\\');
	strcpy(prj->name, ++s);
	prj->deps = NULL;
	prj->cmds = NULL;
	while (file) {
		target = xmalloc(sizeof(TARGET));
		target->next = NULL;
		use_cc = 0;
		if (file->translator && *file->translator != 0) {
			for (trans = transfers; trans; trans = trans->next)
				if (stricmp(trans->title, file->translator) == 0)
					break;
			/* bug: without a Transfer menu the file's rule keeps the command of the
			 * file before it, with this one's name after it */
			if (transfers) {
				if (trans == NULL)
					error("Translator '%s' not defined", file->translator);
				if (strcmp(trans->title, "~Turbo Assembler") == 0)
					sprintf(cmdbuf, "$(TASM) ");
				else
					sprintf(cmdbuf, "%s ", trans->program);
			}
		} else {
			use_cc = 1;
			strcpy(cmdbuf, cc_macro);
			strcat(cmdbuf, "-c ");
		}
		if (file->options && *file->options != 0 && (file->flags & FILE_OPTIONS)) {
			file->options = expand(&file->options, file->name);
			strcat(cmdbuf, file->options);
			strcat(cmdbuf, " ");
		}
		strcat(cmdbuf, file->name);
		target->deps = NULL;
		/* bug: is_lib stays as the file before had it when there is an output name */
		if (file->output && *file->output != 0)
			target->name = xstrdup(file->output);
		else if (is_linked(file->name)) {
			target->name = xstrdup(find_file(lib_dirs, file->name, &missing));
			is_lib = 1;
		} else {
			if ((s = strrchr(file->name, '\\')) == NULL)
				s = file->name;
			else
				s++;
			target->name = add_ext(s, ".obj", 1, 0);
			is_lib = 0;
		}
		/* the implicit rules make a source in the current directory */
		if (use_cc && strchr(file->name, '\\') == NULL && !not_source(file->name))
			target->cmds = NULL;
		else {
			target->cmds = xmalloc(sizeof(CMD));
			target->cmds->next = NULL;
			target->cmds->text = xstrdup(cmdbuf);
		}
		target->deps = xmalloc(sizeof(DEP));
		target->deps->next = NULL;
		target->deps->name = xstrdup(file->name);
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
