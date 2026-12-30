/* opts: -ml */
/* MAKEFILE.C of PRJ2MAK 1.0: writes the makefile, but for the part with the compiler's
 * configuration file. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <io.h>
#include <dir.h>
#include "PRJFILE.H"
#include "PRJ2MAK.H"
#include "OPTIONS.H"

int have_exclude = 0;		/* some file is not linked */
int have_startup = 0;		/* the first file linked is a startup object, C0... */
int have_rtl = 0;		/* the project has a library named as the run-time library is */

/* the libraries and startup objects that were not found: finish_makefile() writes their messages
 * at the top of the makefile */
static CMD *warned = NULL;
static CMD *last_warned;
char unused8[8];		/* never used; the original has 8 bytes here */

/* never used */
char head_nodebug[] =
	"#\tProject file specifies \"Exclude Debug Information\" on specific\n"
	"#\tfiles.  This is not supported by prj2mak. The makefile will include\n"
	"#\tdebug info for all files.\n\n";
char head_translators[] = "#\t\t*Translator Definitions*\n";
char head_implicit[] = "#\t\t*Implicit Rules*\n";
char head_files[] = "#\t\t*Individual File Dependencies*\n";
char head_path[] = ".PATH.obj =";
char implicit_rules[] =
	".c.obj:\n"
	"  $(CC) -c {$< }\n\n"
	".cpp.obj:\n"
	"  $(CC) -c {$< }\n\n"
	".asm.obj:\n"
	"  $(TASM) {$< }\n\n\n";
char head_lists[] = "#\t\t*List Macros*\n";
char head_explicit[] = "#\t\t*Explicit Rules*\n";

/* returns the program of the translator with that title, or "" */
static char *find_program(TRANS *list, char *title)
{
	while (list && strcmp(list->title, title))
		list = list->next;
	if (list)
		return list->program;
	else
		return "";
}

/* writes the beginning of the makefile: the macros and the implicit rules */
void write_header(FILE *out, TRANS *transfers)
{
	if (auto_depend != 0)
		if (fputs(".AUTODEPEND\n\n", out) == EOF)
			error(msg_diskfull);
	if (objpath && objpath[0] != 0)
		if (fprintf(out, "%s %s\n\n", head_path, objpath) == EOF)
			error(msg_diskfull);
	if (fputs(head_translators, out) == EOF ||
	    fprintf(out, "CC = tcc +%s\n", cfgfilename) == EOF ||
	    fprintf(out, "TASM = %s\n", find_program(transfers, "~Turbo Assembler")) == EOF ||
	    fprintf(out, "TLINK = tlink\n\n\n") == EOF)
		error(msg_diskfull);
	if (fputs(head_implicit, out) == EOF || fputs(implicit_rules, out) == EOF)
		error(msg_diskfull);
}

/* writes the macros with the files that are not linked, if any, and with those that are; returns
 * how many are linked */
static int write_lists(FILE *out, TARGET *prj)
{
	DEP *list = prj->deps;
	DEP *dep;
	char *p;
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
			/* bug: the letter of the memory model is the second one, not the third:
			 * CS.LIB is not taken for the run-time library, and is linked twice */
			if (have_rtl == 0 && strstr(p, ".lib"))
				have_rtl = *p == 'c' && (p[2] == 's' || p[2] == 'm' || p[2] == 'c' ||
							 p[2] == 'l' || p[2] == 'h');
			n++;
		}
	}
	fprintf(out, "\n\n");
	return n;
}

/* keeps a message for a library that was not found, and prints it */
static void add_warning(FILE *out, char *name)
{
	char text[80];

	if (warned == NULL) {
		if ((warned = malloc(sizeof(CMD))) == NULL)
			error(msg_memory);
		last_warned = warned;
		last_warned->next = NULL;
		fprintf(stderr, "Warning:\n");
	} else {
		if ((last_warned->next = malloc(sizeof(CMD))) == NULL)
			error(msg_memory);
		last_warned = last_warned->next;
	}
	last_warned->next = NULL;
	sprintf(text, "Not found in the library path : %s\n", name);
	last_warned->text = xstrdup(text);
	fputs("  ", stderr);
	fputs(text, stderr);
}

/* adds a letter to a -Y switch, which it begins when there is none */
static void add_overlay_switch(char *switches, char *s)
{
	if (*switches != '-')
		strcpy(switches, "-Y");
	strcat(switches, s);
}

/* writes the names of the project's files with the extension ext for TLINK's response file, with sep
 * between them, and switches for overlays and debug information before a name where they change;
 * returns how many there are. overlays and debug: the switches are wanted at all; no_overlay and
 * no_debug: how they stand. */
static int write_names(FILE *out, TARGET *prj, char *sep, char *ext, int *overlays, int *no_overlay,
		       int *debug, int *no_debug)
{
	DEP *list = prj->deps;
	DEP *dep;
	char missing;
	char name[128];
	char switches[80];
	int started = 0;
	int n = 0;

	switches[0] = 0;
	for (dep = list; dep; dep = dep->next) {
		if (strstr(dep->name, ext)) {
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
				if (have_startup && started == 0) {
					fprintf(out, "%s%s", switches, find_file(lib_dirs, name, &missing));
					if (missing)
						add_warning(out, name);
				} else if (strchr(name, '\\') == NULL && objpath && objpath[0] != 0)
					/* bug: libraries get the output directory too */
					fprintf(out, "%s%s\\%s", switches, strlwr(objpath), strlwr(name));
				else if (dep->is_lib != 0 && strchr(name, '\\') == NULL) {
					fprintf(out, "%s%s", switches, find_file(lib_dirs, name, &missing));
					if (missing)
						add_warning(out, name);
				} else
					fprintf(out, "%s%s", switches, strlwr(name));
				started = 1;
				n++;
			}
		}
	}
	return n;
}

/* writes TLINK's response file: objects, .EXE, .MAP, libraries. The startup object and the
 * libraries of the run-time library are added when the project does not name them. */
static int write_response(FILE *out, TARGET *prj, char *linkopts, char *sep)
{
	/* the letters of the memory models in the names of startup objects and libraries */
	char startup[] = "tsmclh";
	char libs[] = "ssmclh";
	char file[MAXFILE];
	int overlays = exetype & EXE_OVERLAID;
	int no_overlay = !overlays;
	int debug = debuginfo != 2 ? 1 : 0;
	int no_debug = !debug;
	char missing;
	char mathlib[80];
	char name[14];
	char switches[80];

	switches[0] = 0;
	if (have_startup == 0) {
		if (overlays && no_overlay == 0) {
			strcat(switches, "/o-");
			no_overlay = 1;
		}
		if (switches[0] != 0)
			strcat(switches, " ");
		fputs(switches, out);
		sprintf(name, "c0%c.obj", startup[compopts.model]);
		fprintf(out, "%s", find_file(lib_dirs, name, &missing));
		if (missing)
			add_warning(out, name);
		fputs("+\n", out);
	}
	write_names(out, prj, sep, ".obj", &overlays, &no_overlay, &debug, &no_debug);
	fputs("\n", out);
	fnsplit(prjfilename, NULL, NULL, file, NULL);
	strlwr(file);
	if (fputs(file, out) == EOF)
		error(msg_diskfull);
	if (strstr(linkopts, "/x") == NULL)
		fprintf(out, ",%s\n", file);
	else
		fputs(",\n", out);
	if (write_names(out, prj, sep, ".lib", &overlays, &no_overlay, &debug, &no_debug))
		fputs("+\n", out);
	if (use_graphics) {
		fprintf(out, "%s", find_file(lib_dirs, "graphics.lib", &missing));
		if (missing)
			add_warning(out, "graphics.lib");
		fputs("+\n", out);
	}
	sprintf(mathlib, "math%c.lib", libs[compopts.model]);
	switch (compopts.floatmode) {
	case 1:
		fprintf(out, "%s", find_file(lib_dirs, "emu.lib", &missing));
		if (missing)
			add_warning(out, "emu.lib");
		fputs("+\n", out);
		fprintf(out, "%s", find_file(lib_dirs, mathlib, &missing));
		if (missing)
			add_warning(out, mathlib);
		fputs("+\n", out);
		break;
	case 2:
	case 3:
		fprintf(out, "%s", find_file(lib_dirs, "fp87.lib", &missing));
		if (missing)
			add_warning(out, "fp87.lib");
		fputs("+\n", out);
		fprintf(out, "%s", find_file(lib_dirs, mathlib, &missing));
		if (missing)
			add_warning(out, mathlib);
		fputs("+\n", out);
		break;
	default:
		break;
	}
	if (have_rtl == 0) {
		sprintf(name, "c%c.lib", libs[compopts.model]);
		fprintf(out, "%s", find_file(lib_dirs, name, &missing));
		if (missing)
			add_warning(out, name);
	}
	if (fputs("\n", out) == EOF)
		error(msg_diskfull);
	return 0;
}

/* never called: writes the files that are linked with switches of TCC for the overlays; returns 1
 * when a file has no debug information */
static int write_tcc_names(FILE *out, TARGET *prj, char *sep)
{
	DEP *list = prj->deps;
	DEP *dep;
	int any = 0;
	int no_overlay = 0;
	int overlays = exetype & EXE_OVERLAID;
	int debug = debuginfo != 2 ? 1 : 0;
	char name[128];
	char switches[80];

	switches[0] = 0;
	for (dep = list; dep; dep = dep->next) {
		if (dep->nolink == 0) {
			if (overlays) {
				if (dep->overlay != 0 && no_overlay) {
					add_overlay_switch(switches, "o");
					no_overlay = 0;
				} else if (!dep->overlay && no_overlay == 0) {
					add_overlay_switch(switches, "o-");
					no_overlay = 1;
				}
			}
			if (debug)
				if (dep->nodebug != 0)
					any = 1;
			if (switches[0] != 0)
				strcat(switches, " ");
			strcpy(name, dep->name);
			fprintf(out, "%s%s%s\n", switches, strlwr(name), sep);
			switches[0] = 0;
		}
	}
	return any;
}

/* writes the list macros and the rule that links the project */
void write_link(FILE *out, TARGET *prj, char *cfgname, char *switches)
{
	CMD *cmd = prj->cmds;
	int many;			/* set, never used */

	many = write_lists(out, prj) > 3 ? 1 : 0;
	if (fputs(head_explicit, out) == EOF)
		error(msg_diskfull);
	fprintf(out, "%s: %s ", strlwr(prj->name), strlwr(cfgname));
	if (have_exclude)
		fprintf(out, "$(%s) $(%s)", "Link_Include", "Link_Exclude");
	else
		fprintf(out, "$(%s)", "EXE_dependencies");
	fprintf(out, "\n");
	fprintf(out, "  $(TLINK) ", out);	/* the second out is not used */
	fputs(switches, out);
	fputs(" @&&|\n", out);
	write_response(out, prj, switches, "+");
	fprintf(out, "|\n");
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

/* when libraries were not found, puts their messages at the top of the makefile, as commands that
 * print them: writes them to a new file and has COMMAND.COM copy the makefile behind them. The
 * makefile is open again at the end. */
void finish_makefile(FILE *out)
{
	char tempname[80];
	char command[128];

	if (warned != NULL) {
		fclose(makfp);
		strcpy(tempname, mktemp("MAKXXXXXXXX"));
		if (rename(makfilename, tempname))
			error(msg_diskfull);
		if ((makfp = fopen(makfilename, "w")) == NULL) {
			perror(makfilename);
			return;
		}
		fputs("Warning:\n  @echo WARNING - prj2mak\n", makfp);
		for (last_warned = warned; last_warned; last_warned = last_warned->next)
			fprintf(makfp, "  @echo %s", last_warned->text);
		fputs("  @echo Please correct the path of these elements in the makefile,\n", makfp);
		fputs("  @echo and delete this warning section\n", makfp);
		fputs("\n", makfp);
		fclose(makfp);
		sprintf(command, "copy %s+%s/b > NUL", makfilename, tempname);
		system(command);
		unlink(tempname);
		if (access(makfilename, 0))
			error(msg_diskfull);
		if ((makfp = fopen(makfilename, "a")) == NULL) {
			perror(makfilename);
			return;
		}
	}
}
