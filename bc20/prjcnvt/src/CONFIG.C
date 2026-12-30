/* opts: -ms */
/* opts101: -ml */
/* CONFIG.C: the options: reads those of an old configuration file into the variables below. The
 * tables say which section holds which option, in the old file and in the new project file. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "PRJFILE.H"
#include "PRJCNVT.H"

/* The options, as the IDE keeps them. bug: they are not set to the IDE's defaults: an option that
 * the configuration file does not have is written as 0 or as an empty string. The meanings are
 * those PRJ2MAK gives the same options when it writes them as switches, and those of BCINST's menus. Of
 * cfg_item_320, which is option 321 of a project file, neither knows the meaning. (The
 * compiler sorts these variables by a key made from the name; the names were chosen among
 * the fitting ones so that each lands where the original has it, in 2.0 and 1.01.)
 * These two have the same options; only the unused room in three of the records grew. 3.0 also has new
 * optimizations among them, and its warnings in another order. */
#if defined(TC101)
#define ROOM(tc101, bc20, bc30)	(tc101)
#elif defined(BC30)
#define ROOM(tc101, bc20, bc30)	(bc30)
#else
#define ROOM(tc101, bc20, bc30)	(bc20)
#endif

char objpath[68];		/* -n: output directory */
char prog_arg[128];		/* the command line of a program that the IDE runs */
struct {
	char other0;
	char model;		/* memory model: 0 tiny, 1 small, 2 medium, 3 compact, 4 large, 5 huge */
	char cpu;		/* instruction set: 0 8086, 1 80186 (-1), 2 80286 (-2) */
	char other1;
	char align;		/* -a: word alignment */
	char floatmode;		/* floating point: 0 none (-f-), 1 emulation (-f), 2 8087 (-f87), 3 80287 (-f287) */
	char other2;
	char ansi;		/* keywords: 0 Borland C++, 1 ANSI (-A), 2 Unix (-AU), 3 K&R (-AK) */
	char uchars;		/* -K: unsigned characters */
	char nested;		/* -C: nested comments */
	char warn;		/* 0: no warnings (-w-) */
	char errstop;		/* -j: errors: stop after */
	char warnstop;		/* -g: warnings: stop after */
	char identlen;		/* -i: identifier length */
	char other3[3];
	char stackcheck;	/* -N: test stack overflow */
	char debug;		/* -v: source debugging */
	char linenumbers;	/* -y: line numbers */
	char fast;		/* -G: optimize for speed */
	char jumpopt;		/* -O: jump optimization */
#ifdef BC30
	char other6[12];	/* the new optimizations; a configuration file of Turbo C has none */
#endif
	char regopt;		/* -Z: register optimization */
	char pascalcall;	/* -p: Pascal calling convention */
	char stdframe;		/* standard stack frame; 0: -k- */
	char regvars;		/* register variables: 0 none (-r-), 1 automatic, 2 keyword only (-rd) */
	char mergestr;		/* -d: merge duplicate strings */
	char other4[3];
	char asmout;		/* -S: produce assembler source */
	char viaasm;		/* -B: compile through the assembler */
	char underbars;		/* generate underbars; 0: -u- */
	char other5[ROOM(86, 97, 116)];
} cfg_opts;
char data_seg_name[30];		/* -zR */
char data_group_name[30];	/* -zS */
char data_class_name[30];	/* -zT */
char userdefs[127];		/* -D: defines */
char projfilename[80];		/* the project file a configuration file names */
char include_dirs[128];		/* -I */
int break_make_on;		/* what ends Make: 0 warnings, 1 errors, 2 fatal errors, 3 before linking */
struct {			/* the options of TLINK */
	int other1;
	char map;		/* map file: 0 none (/x), 1 segments, 2 publics (/m), 3 detailed (/s) */
	char other2;
	char casesens;		/* /c: lower case significant */
	char initall;		/* /i: write uninitialized segments */
	char other3;
	char nodeflibs;		/* /n: ignore default libraries */
	char other4[ROOM(22, 34, 36)];
} cfg_linkeropts;
int use_graphics;		/* link GRAPHICS.LIB */
char bss_seg_name[30];		/* -zD */
char code_seg_name[30];		/* -zC */
char bss_group_name[30];	/* -zG */
char bss_class_name[30];	/* -zB */
int screenswap_mode;		/* when debugging, change to the program's screen: 0 never, 1 smart, 2 always */
char code_group_name[30];	/* -zP */
char code_class_name[30];	/* -zA */
struct {
	int other1;
	char other2;
	char on;
} warnings[ROOM(59, 60, 56)];			/* the compiler's warnings; prjoptions says which is which */
#ifdef BC30				/* 3.0 has them in another order, without -wasc */
#define W(before, bc30)	(bc30)
#else
#define W(before, bc30)	(before)
#endif
int debuginfo;			/* debug information of the .EXE: 2 none */
char libraries[128];		/* -L: library directories */
char cfg_item_320[68];
char ident_length[4];		/* identlen, errstop and warnstop, as they were typed */
char maxerrors[5];
char maxwarnings[5];
int auto_depend;		/* check the dependencies of objects */
int savemessages;		/* 1: Make keeps the old messages */

/* the options of a configuration file, in the order of their ids (bsearch()) */
OPTION cfgoptions[] = {
	{ 4, 1, &cfg_linkeropts.map },
	{ 5, 1, &cfg_linkeropts.initall },
	{ 6, 1, &cfg_linkeropts.nodeflibs },
	{ 8, 1, &cfg_opts.model },
	{ 13, 2, &break_make_on },
	{ 14, 2, &savemessages },
	{ 20, 2, &auto_depend },
	{ 21, 2, &screenswap_mode },
	{ 22, 2, &debuginfo },
	{ 23, 2, &cfg_opts.debug },	/* and linenumbers, which 215 sets too */
	{ 24, 2, &use_graphics },
	{ 101, 1, &warnings[W(21, 15)].on },	/* -wamp */
	{ 102, 1, &warnings[W(42, 37)].on },	/* -wrpt */
	{ 104, 1, &warnings[W(29, 45)].on },	/* -wcpt */
	{ 105, 1, &warnings[W(31, 10)].on },	/* -wrng */
	{ 107, 1, &warnings[W(28, 7)].on },	/* -wcln */
	{ 108, 1, &warnings[W(30, 49)].on },	/* -wdef */
	{ 109, 1, &warnings[W(38, 50)].on },	/* -waus */
	{ 110, 1, &warnings[W(47, 9)].on },	/* -wuse */
	{ 111, 1, &warnings[W(44, 51)].on },	/* -wvoi */
	{ 113, 1, &warnings[W(34, 30)].on },	/* -wrvl */
	{ 114, 1, &warnings[W(40, 46)].on },	/* -wsus */
	{ 115, 1, &warnings[W(35, 22)].on },	/* -wsig */
	{ 116, 1, &warnings[W(41, 38)].on },	/* -wrch */
	{ 117, 1, &warnings[W(37, 28)].on },	/* -weff */
	{ 118, 1, &warnings[W(22, 29)].on },	/* -wpar */
	{ 119, 1, &warnings[W(20, 0)].on },	/* -wamb */
	{ 120, 1, &warnings[W(33, 1)].on },	/* -wpia */
	{ 121, 1, &warnings[W(43, 44)].on },	/* -wstv */
	{ 122, 1, &warnings[W(50, 48)].on },	/* -wstu */
	{ 123, 1, &warnings[W(24, 2)].on },	/* -wasm */
	{ 124, 1, &warnings[W(32, 23)].on },	/* -wdup */
#ifndef BC30
	{ 125, 1, &warnings[23].on },	/* -wasc */
#endif
	{ 126, 1, &warnings[W(26, 5)].on },	/* PRJ2MAK has no switch for it */
	{ 128, 1, &warnings[W(46, 24)].on },	/* -wucp */
	{ 133, 1, &warnings[W(45, 17)].on },	/* -wbig */
	{ 200, 1, &cfg_opts.cpu },
	{ 201, 1, &cfg_opts.align },
	{ 202, 1, &cfg_opts.floatmode },
	{ 203, 1, &cfg_opts.ansi },
	{ 204, 1, &cfg_opts.uchars },
	{ 205, 1, &cfg_opts.nested },
	{ 206, 1, &cfg_linkeropts.casesens },
	{ 207, 1, &cfg_opts.warn },
	{ 208, 1, &cfg_opts.errstop },
	{ 209, 1, &cfg_opts.warnstop },
	{ 210, 1, &cfg_opts.identlen },
	{ 213, 1, &cfg_opts.stackcheck },
	{ 215, 1, &cfg_opts.linenumbers },
	{ 216, 1, &cfg_opts.fast },
	{ 217, 1, &cfg_opts.jumpopt },
	{ 218, 1, &cfg_opts.regopt },
	{ 219, 1, &cfg_opts.pascalcall },
	{ 220, 1, &cfg_opts.stdframe },
	{ 221, 1, &cfg_opts.regvars },
	{ 222, 1, &cfg_opts.mergestr },
	{ 223, 1, &cfg_opts.asmout },
	{ 225, 1, &cfg_opts.viaasm },
	{ 226, 1, &cfg_opts.underbars },
	{ 300, 68, objpath },
	{ 301, 128, include_dirs },
	{ 302, 128, libraries },
	{ 303, 80, projfilename },
	{ 304, 4, ident_length },
	{ 305, 5, maxerrors },
	{ 306, 5, maxwarnings },
	{ 307, 127, userdefs },
	{ 308, 30, code_seg_name },
	{ 309, 30, code_group_name },
	{ 310, 30, code_class_name },
	{ 311, 30, data_seg_name },
	{ 312, 30, data_group_name },
	{ 313, 30, data_class_name },
	{ 314, 30, bss_seg_name },
	{ 315, 30, bss_group_name },
	{ 316, 30, bss_class_name },
	{ 317, 128, prog_arg },
	{ 320, 68, cfg_item_320 },
};

/* the same options in a project file */
OPTION prjoptions[] = {
	{ 201, 2, &break_make_on },
	{ 202, 2, &savemessages },
	{ 203, 2, &auto_depend },
	{ 204, 2, &screenswap_mode },
	{ 205, 2, &debuginfo },
	{ 206, 2, &use_graphics },
	{ 241, 1, &cfg_linkeropts.map },
	{ 242, 1, &cfg_linkeropts.initall },
	{ 243, 1, &cfg_linkeropts.nodeflibs },
	{ 244, 1, &cfg_linkeropts.casesens },
	{ 252, 1, &cfg_opts.model },
	{ 253, 1, &cfg_opts.cpu },
	{ 255, 1, &cfg_opts.align },
	{ 256, 1, &cfg_opts.floatmode },
	{ 259, 1, &cfg_opts.ansi },
	{ 260, 1, &cfg_opts.uchars },
	{ 261, 1, &cfg_opts.nested },
	{ 262, 1, &cfg_opts.warn },
	{ 263, 1, &cfg_opts.errstop },
	{ 264, 1, &cfg_opts.warnstop },
	{ 265, 1, &cfg_opts.identlen },
	{ 269, 1, &cfg_opts.stackcheck },
	{ 271, 1, &cfg_opts.linenumbers },
	{ 272, 1, &cfg_opts.fast },
	{ 273, 1, &cfg_opts.jumpopt },
	{ 274, 1, &cfg_opts.regopt },
	{ 275, 1, &cfg_opts.pascalcall },
	{ 276, 1, &cfg_opts.stdframe },
	{ 277, 1, &cfg_opts.regvars },
	{ 278, 1, &cfg_opts.mergestr },
	{ 282, 1, &cfg_opts.asmout },
	{ 283, 1, &cfg_opts.viaasm },
	{ 284, 1, &cfg_opts.underbars },
	{ 301, 68, objpath },
	{ 302, 128, include_dirs },
	{ 303, 128, libraries },
	{ 304, 4, ident_length },
	{ 305, 5, maxerrors },
	{ 306, 5, maxwarnings },
	{ 307, 127, userdefs },
	{ 308, 30, code_seg_name },
	{ 309, 30, code_group_name },
	{ 310, 30, code_class_name },
	{ 311, 30, data_seg_name },
	{ 312, 30, data_group_name },
	{ 313, 30, data_class_name },
	{ 314, 30, bss_seg_name },
	{ 315, 30, bss_group_name },
	{ 316, 30, bss_class_name },
	{ 320, 128, prog_arg },
	{ 321, 68, cfg_item_320 },
	{ 621, 1, &warnings[W(20, 0)].on },	/* -wamb */
	{ 622, 1, &warnings[W(21, 15)].on },	/* -wamp */
	{ 623, 1, &warnings[W(22, 29)].on },	/* -wpar */
#ifndef BC30
	{ 624, 1, &warnings[23].on },	/* -wasc */
#endif
	{ 625, 1, &warnings[W(24, 2)].on },	/* -wasm */
	{ 627, 1, &warnings[W(26, 5)].on },	/* PRJ2MAK has no switch for it */
	{ 629, 1, &warnings[W(28, 7)].on },	/* -wcln */
	{ 630, 1, &warnings[W(29, 45)].on },	/* -wcpt */
	{ 631, 1, &warnings[W(30, 49)].on },	/* -wdef */
	{ 632, 1, &warnings[W(31, 10)].on },	/* -wrng */
	{ 633, 1, &warnings[W(32, 23)].on },	/* -wdup */
	{ 634, 1, &warnings[W(33, 1)].on },	/* -wpia */
	{ 635, 1, &warnings[W(34, 30)].on },	/* -wrvl */
	{ 636, 1, &warnings[W(35, 22)].on },	/* -wsig */
	{ 637, 1, &warnings[W(37, 28)].on },	/* -weff */
	{ 638, 1, &warnings[W(38, 50)].on },	/* -waus */
	{ 640, 1, &warnings[W(40, 46)].on },	/* -wsus */
	{ 641, 1, &warnings[W(41, 38)].on },	/* -wrch */
	{ 642, 1, &warnings[W(42, 37)].on },	/* -wrpt */
	{ 643, 1, &warnings[W(43, 44)].on },	/* -wstv */
	{ 644, 1, &warnings[W(44, 51)].on },	/* -wvoi */
	{ 645, 1, &warnings[W(45, 17)].on },	/* -wbig */
	{ 646, 1, &warnings[W(46, 24)].on },	/* -wucp */
	{ 647, 1, &warnings[W(47, 9)].on },	/* -wuse */
	{ 650, 1, &warnings[W(50, 48)].on },	/* -wstu */
	{ END_ID }
};

#ifndef TC101
static char prjsig[] = "Turbo C Project File \x1a";
static char prjsig2[] = "\x01\r\x12\x17\x01\x1a";
#endif
static char cfgsig[] = "Turbo C Configuration File \x1a";
static char cfgsig2[] = "\x01\r\x12\x17\x01\x1a";

#ifndef TC101
/* 1 when the file is a project file of Turbo C++ 1.0 or later */
int is_project(FILE *fp)
{
	int version;
	char buf[81];

	memset(buf, 0, sizeof buf);
	fread(buf, 1, sizeof prjsig, fp);
	if (strncmp(buf, prjsig, sizeof prjsig) == 0) {
		fread(buf, 1, sizeof prjsig2, fp);
		if (strcmp(buf, prjsig2) == 0) {
			fread(&version, 1, sizeof version, fp);
			if ((version & 0xFF00) == (PRJ_VERSION & 0xFF00))
				return 1;
		}
	}
	return 0;
}
#endif

/* 1 when the file is a configuration file whose version has the same high byte as version */
int is_config(FILE *fp, unsigned version)
{
	unsigned filever;
	char buf[128];

	fseek(fp, 0L, SEEK_SET);
	fread(buf, 1, sizeof cfgsig, fp);
	if (strcmp(buf, cfgsig) == 0) {
		fread(buf, 1, sizeof cfgsig2, fp);
		if (strcmp(buf, cfgsig2) == 0) {
			fread(&filever, 1, sizeof filever, fp);
			if ((filever & 0xFF00) == (version & 0xFF00))
				return 1;
		}
	}
	return 0;
}

/* bsearch() of cfgoptions by id */
static int cmp_id(const void *a, const void *b)
{
#ifdef TC101
	OPTION *key = (OPTION *)a;
	OPTION *opt = (OPTION *)b;

	return key->id - opt->id;
#else
	return *(int *)a - *(int *)b;
#endif
}

/* reads the options of a configuration file: those of cfgoptions into their variables, the
 * others are skipped */
void read_config(FILE *fp)
{
	SECTION sect;
	OPTION *opt;

	sect.id = 0;
	while (sect.id != END_ID) {
		fread(&sect, sizeof sect, 1, fp);
		opt = bsearch(&sect, cfgoptions, sizeof cfgoptions / sizeof cfgoptions[0],
				sizeof cfgoptions[0], cmp_id);
		if (opt)
			/* bug: the file's size is trusted, not checked against opt->size */
			fread(opt->data, sect.size, 1, fp);
		else
			fseek(fp, sect.size, SEEK_CUR);
	}
}
