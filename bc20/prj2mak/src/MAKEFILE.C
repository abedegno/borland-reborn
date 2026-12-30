/* opts: -ms -d */
/* MAKEFILE.C: writes the makefile, but for the part with the compiler's configuration file. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <dir.h>
#include "PRJFILE.H"
#include "PRJ2MAK.H"
#include "OPTIONS.H"

int have_exclude = 0;		/* some file is not linked */
int have_startup = 0;		/* the first file linked is a startup object, C0... */
int have_rtl = 0;		/* the project has a library named as the run-time library is */
int unused_word = 0;

char tasmname[82];
char tasmopts[80];		/* made, but nothing writes it */

/* writes the beginning of the makefile: the macros and the implicit rules */
void write_header(FILE *out, TRANS *transfers)
{
	char *p;

	strcpy(tasmname, find_program(transfers, "~Turbo Assembler"));
	if (!tasmname[0])
		strcpy(tasmname, "TASM");
	strcpy(tasmopts, find_options(transfers, "~Turbo Assembler"));
	if ((p = strstr(tasmopts, "$TASM")) != NULL)
		*p = 0;
	strcat(tasmopts, "{$< }");
	if (auto_depend != 0)
		if (fputs(".AUTODEPEND\n\n", out) == EOF)
			error(msg_diskfull);
	if (objpath && objpath[0] != 0)
		if (fprintf(out, "%s %s\n\n", head_path, strupr(objpath)) == EOF)
			error(msg_diskfull);
	if (fputs(head_translators, out) == EOF ||
	    fprintf(out, "CC = bcc +%s\n", cfgfilename) == EOF ||
	    fprintf(out, "TASM = %s\n", tasmname) == EOF ||
	    fprintf(out, "TLINK = tlink\n\n\n") == EOF)
		error(msg_diskfull);
	if (fputs(head_implicit, out) == EOF || fputs(implicit_rules, out) == EOF)
		error(msg_diskfull);
}

/* writes the macros with the files that are not linked, if any, and with those that are; returns
 * how many are linked */
static int write_lists(FILE *out, TARGET *prj)
{
	DEP *dep;
	char *p;
	DEP *list = prj->deps;
	int started = 0;
	int n = 0;
	char name[128];

	if (fputs(head_lists, out) == EOF)
		error(msg_diskfull);
	for (dep = list; dep; dep = dep->next) {
		if (dep->nolink != 0) {
			if (have_exclude == 0) {
				if (fprintf(out, "%s = ", "Link_Exclude") == EOF)
					error(msg_diskfull);
				have_exclude = 1;
			}
			strcpy(name, dep->name);
			fprintf(out, " \\\n  %s", strlwr(name));
		}
	}
	if (fprintf(out, "\n\n") == EOF)
		error(msg_diskfull);
	if (have_exclude) {
		if (fprintf(out, "%s = ", "Link_Include") == EOF)
			error(msg_diskfull);
	} else if (fprintf(out, "%s = ", "EXE_dependencies") == EOF)
		error(msg_diskfull);
	for (dep = list; dep; dep = dep->next) {
		if (dep->nolink == 0) {
			strcpy(name, dep->name);
			fprintf(out, " \\\n  %s", strlwr(name));
			if ((p = strrchr(name, '\\')) == NULL)
				p = name;
			else
				p++;
			if (started == 0) {
				have_startup = !strncmp(p, "c0", 2);
				started = 1;
			}
			/* bug: any library whose name begins so, such as CLIB.LIB, is taken for
			 * the run-time library, and no other is linked then */
			if (have_rtl == 0 && strstr(p, ".lib"))
				have_rtl = *p == 'c' && (p[1] == 's' || p[1] == 'm' || p[1] == 'c' ||
							 p[1] == 'l' || p[1] == 'h');
			n++;
		}
	}
	fprintf(out, "\n\n");
	return n;
}

/* writes the names of the list for TLINK's response file, with sep between them, and switches for
 * overlays and debug information before a name where they change; returns how many there are.
 * overlays and debug: the switches are wanted at all; no_overlay and no_debug: how they stand. */
static int write_names(FILE *out, LINK *list, char *sep, int *overlays, int *no_overlay,
		       int *debug, int *no_debug)
{
	DEP *dep;
	LINK *link = list;
	int started = 0;
	int n = 0;
	char name[128];
	char switches[80];

	switches[0] = 0;
	while (link) {
		dep = link->dep;
		switches[0] = 0;
		if (dep->nolink == 0) {
			if (*overlays) {
				if (dep->overlay != 0 && *no_overlay) {
					strcat(switches, "/o+");
					*no_overlay = 0;
				} else if (!dep->overlay && *no_overlay == 0) {
					strcat(switches, "/o-");
					*no_overlay = 1;
				}
			}
			if (*debug) {
				if (dep->nodebug != 0 && *no_debug == 0) {
					strcat(switches, "/v-");
					*no_debug = 1;
				} else if (!dep->nodebug && *no_debug) {
					strcat(switches, "/v+");
					*no_debug = 0;
				}
			}
			if (switches[0] != 0)
				strcat(switches, " ");
			if (started)
				fprintf(out, "%s\n", sep);
			strcpy(name, dep->name);
			if (have_startup && started == 0)
				fprintf(out, "%s%s", switches, name);
			else if (strstr(name, ".def"))
				fprintf(out, "%s%s", switches, strlwr(name));
			else if (strchr(name, '\\') == NULL && objpath && objpath[0] != 0)
				/* bug: libraries get the output directory too */
				fprintf(out, "%s%s\\%s", switches, strlwr(objpath), strlwr(name));
			else if (dep->is_lib != 0 && strchr(name, '\\') == NULL)
				fprintf(out, "%s%s", switches, name);
			else
				fprintf(out, "%s%s", switches, strlwr(name));
			started = 1;
			n++;
		}
		link = link->next;
	}
	return n;
}

#define LINK_OBJS	0
#define LINK_LIBS	1
#define LINK_DEFS	2

/* returns a list of the project's files of one kind that are linked */
static LINK *pick(TARGET *prj, int kind)
{
	LINK *link;
	DEP *dep;
	LINK *list = NULL;

	switch (kind) {
	case LINK_OBJS:
		for (dep = prj->deps; dep; dep = dep->next) {
			if (strstr(dep->name, ".lib") == NULL && strstr(dep->name, ".def") == NULL &&
			    strstr(dep->name, ".res") == NULL && dep->nolink == 0) {
				if (list == NULL) {
					link = malloc(sizeof(LINK));
					list = link;
					link->next = NULL;
				} else {
					link->next = malloc(sizeof(LINK));
					link = link->next;
					link->next = NULL;
				}
				link->dep = dep;
			}
		}
		break;
	case LINK_LIBS:
		for (dep = prj->deps; dep; dep = dep->next) {
			if (dep->nolink == 0 && strstr(dep->name, ".lib")) {
				if (list == NULL) {
					link = malloc(sizeof(LINK));
					list = link;
					link->next = NULL;
				} else {
					link->next = malloc(sizeof(LINK));
					link = link->next;
					link->next = NULL;
				}
				link->dep = dep;
			}
		}
		break;
	case LINK_DEFS:
		for (dep = prj->deps; dep; dep = dep->next) {
			if (dep->nolink == 0 && strstr(dep->name, ".def")) {
				if (list == NULL) {
					link = malloc(sizeof(LINK));
					list = link;
					link->next = NULL;
				} else {
					link->next = malloc(sizeof(LINK));
					link = link->next;
					link->next = NULL;
				}
				link->dep = dep;
			}
		}
		break;
	}
	return list;
}

/* writes TLINK's response file: objects, .EXE, .MAP, libraries, .DEF. The startup object and the
 * libraries of the run-time library are added when the project does not name them. */
static int write_response(FILE *out, TARGET *prj, char *linkopts, char *sep)
{
	int n;
	/* the letters of the memory models in the names of startup objects and libraries */
	char dllstart[] = "ssmclh";
	char exestart[] = "tsmclh";
	char *startup = exestart;
	char dlllibs[] = "cclclh";
	char exelibs[] = "ssmclh";
	char *libs = exelibs;
	int windows = exetype & EXE_ANYWIN;
	int dll = exetype & EXE_DLL;
	int overlaylib = exetype & EXE_OVERLAID;
	char drive[MAXDRIVE];
	char file[MAXFILE];
	int overlays = exetype & EXE_OVERLAID;
	int no_overlay = !overlays;
	int debug = debuginfo != 2 ? 1 : 0;
	int no_debug = !debug;
	LINK *list;
	char mathlib[80];
	char path[80];
	char name[14];
	char dir[80];
	char switches[80];

	switches[0] = 0;
	if (exetype & EXE_DLL) {
		startup = dllstart;
		libs = dlllibs;
	}
	if (have_startup == 0) {
		if (overlays && no_overlay == 0) {
			strcat(switches, "/o-");
			no_overlay = 1;
		}
		if (switches[0] != 0)
			strcat(switches, " ");
		fputs(switches, out);
		if (windows) {
			if (dll)
				sprintf(name, "c0d%c.obj", startup[compopts.model]);
			else
				sprintf(name, "c0w%c.obj", startup[compopts.model]);
		} else if (ss_is_ds == SSDS_ALWAYS)
			sprintf(name, "c0f%c.obj", startup[compopts.model]);
		else
			sprintf(name, "c0%c.obj", startup[compopts.model]);
		fprintf(out, "%s", name);
		fputs("+\n", out);
	}
	list = pick(prj, LINK_OBJS);
	write_names(out, list, sep, &overlays, &no_overlay, &debug, &no_debug);
	fputs("\n", out);
	fnsplit(exename, drive, dir, file, NULL);
	fnmerge(path, drive, dir, file, NULL);
	strlwr(path);
	if (fputs(path, out) == EOF)
		error(msg_diskfull);
	if (exetype & EXE_DLL)
		if (fputs(".dll", out) == EOF)
			error(msg_diskfull);
	if (strstr(linkopts, "/x") == NULL)
		fprintf(out, ",%s\n", path);
	else
		fputs("\n\t\t# no map file\n", out);
	list = pick(prj, LINK_LIBS);
	n = write_names(out, list, sep, &overlays, &no_overlay, &debug, &no_debug);
	if (overlaylib) {
		if (n)
			fputs("+\n", out);
		else
			n = 1;
		fputs("overlay.lib", out);
	}
	if (have_rtl == 0) {
		if (windows) {
			if (n)
				fputs("+\n", out);
			else
				n = 1;
			sprintf(name, "cwin%c.lib", libs[compopts.model]);
			fprintf(out, "%s", name);
			fprintf(out, "+\n%s", "import.lib");
		}
		sprintf(mathlib, "math%c.lib", libs[compopts.model]);
		switch (compopts.floatmode) {
		case 1:
			if (n)
				fputs("+\n", out);
			else
				n = 1;
			if (windows == 0)
				fprintf(out, "%s+\n", "emu.lib");
			fprintf(out, "%s", mathlib);
			break;
		case 2:
		case 3:
			if (n)
				fputs("+\n", out);
			else
				n = 1;
			if (windows == 0)
				fprintf(out, "%s+\n", "fp87.lib");
			fprintf(out, "%s", mathlib);
			break;
		default:
			break;
		}
		if (n)
			fputs("+\n", out);
		else
			n = 1;
		sprintf(name, "c%c.lib", libs[compopts.model]);
		fprintf(out, "%s", name);
		if (use_graphics) {
			if (n)
				fputs("+\n", out);
			else
				n = 1;
			fprintf(out, "%s", "graphics.lib");
		}
	}
	if (windows) {
		if (fputs("\n", out) == EOF)
			error(msg_diskfull);
		list = pick(prj, LINK_DEFS);
		write_names(out, list, "", &overlays, &no_overlay, &debug, &no_debug);
	}
	if (fputs("\n", out) == EOF)
		error(msg_diskfull);
	return 0;
}

/* writes the list macros and the rule that links the project */
void write_link(FILE *out, TARGET *prj, char *cfgname, char *switches, TRANS *transfers)
{
	CMD *cmd = prj->cmds;
	int many;			/* set, never used */
	TRANS *trans = transfers;
	char *s;

	many = write_lists(out, prj) > 3 ? 1 : 0;
	if (fputs(head_explicit, out) == EOF)
		error(msg_diskfull);
	fprintf(out, "%s: %s ", strlwr(prj->name), strlwr(cfgname));
	if (have_exclude)
		fprintf(out, "$(%s) $(%s)", "Link_Include", "Link_Exclude");
	else
		fprintf(out, "$(%s)", "EXE_dependencies");
	fprintf(out, "\n");
	fputs("  $(TLINK) ", out);
	fputs(switches, out);
	if (lib_dirs[0] != 0)
		fprintf(out, "/L%s", lib_dirs);
	fputs(" @&&|\n", out);
	write_response(out, prj, switches, "+");
	fprintf(out, "|\n");
	if (exetype & EXE_ANYWIN) {
		if (resname[0] != 0)
			fprintf(out, "  %s %s %s\n", find_program(trans, "R~esource Compiler"), resname,
				exename);
		else
			fprintf(out, "  %s %s\n", find_program(trans, "R~esource Compiler"), exename);
	}
	if (implib && (exetype & EXE_DLL)) {
		s = xmalloc(128);
		strcpy(s, xstrdup(find_options(trans, "~Import Librarian")));
		fprintf(out, "  %s %s", find_program(trans, "~Import Librarian"), expand(&s, exename));
	}
	cmd = cmd->next;
	if (cmd)
		while (cmd) {
			fprintf(out, "  %s\n", cmd->text);
			cmd = cmd->next;
		}
	if (fputs("\n\n", out) == EOF)
		error(msg_diskfull);
	if (fputs(head_files, out) == EOF)
		error(msg_diskfull);
}

/* writes the rule of one file, unless it is one that needs none */
void write_rule(FILE *out, TARGET *target)
{
	DEP *dep = target->deps;
	CMD *cmd = target->cmds;
	int col = 0;

	if (!is_linked(dep->name)) {
		fprintf(out, "%s: ", target->name);
		while (dep) {
			if ((col = strlen(dep->name) + col + 1) >= 78) {
				fprintf(out, "\\\n\t");
				col = strlen(dep->name) + 8;
			}
			fprintf(out, "%s ", dep->name);
			dep = dep->next;
		}
		fprintf(out, "\n");
		while (cmd) {
			fprintf(out, "\t%s\n", cmd->text);
			cmd = cmd->next;
		}
		fprintf(out, "\n");
		if (ferror(out))
			error(msg_diskfull);
	}
}
