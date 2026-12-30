/* opts: -ml */
/* SWITCHES.C of PRJ2MAK 1.0: turns the options into the text of their switches. Each function gets
 * the address of an option's value; "" stands for no switch. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "PRJFILE.H"
#include "PRJ2MAK.H"
#include "OPTIONS.H"

int never_ds = 0;		/* not 0: -m gets a "!" */
static char model_text[] = "-m  ";

char text[256];			/* what switch_text() returns */
char value[256];

/* SS never equals DS: no switch of its own, but a "!" after the memory model.
 * bug: the value is not looked at, but only options other than the default come here. */
char *ssds_switch(char *s)
{
	never_ds = 1;
	return "";
}

/* -m: the memory model */
char *model_switch(char *s)
{
	char letters[6] = "tsmclh";

	model_text[2] = letters[*s];
	model_text[3] = never_ds ? '!' : 0;
	return model_text;
}

/* the instruction set */
char *cpu_switch(char *s)
{
	switch (*s) {
	case 0:
		return "";
	case 1:
		return "-1";
	case 2:
		return "-2";
	default:
		return "";
	}
}

/* register variables */
char *reg_switch(char *s)
{
	switch (*s) {
	case 0:
		return "-r-";
	case 1:
		return "";
	case 2:
		return "-rd";
	default:
		return "";
	}
}

/* the keywords */
char *ansi_switch(char *s)
{
	switch (*s) {
	case 0:
		return "";
	case 1:
		return "-A";
	case 2:
		return "-AU";
	case 3:
		return "-AK";
	default:
		return "";
	}
}

/* floating point */
char *float_switch(char *s)
{
	switch (*s) {
	case 0:
		return "-f-";
	case 1:
		return "";
	case 2:
		return "-f87";
	case 3:
		return "-f287";
	default:
		return "";
	}
}

/* overlay support, for the compiler. bug: reads two bytes of an option that has one */
char *code_switch(int *s)
{
	switch (*s) {
	case 0:
		return "";
	case 1:
		return "-Y+";
	default:
		return "";
	}
}

/* overlays, for the linker. bug: the same */
char *exe_switch(int *s)
{
	switch (*s) {
	case 0:
		return "";
	case EXE_OVERLAID:
		return "/o";
	default:
		return "";
	}
}

/* the .MAP file */
char *map_switch(char *s)
{
	switch (*s) {
	case 0:
		return "/x";
	case 1:
		return "";
	case 2:
		return "/m";
	case 3:
		return "/s";
	default:
		return "";
	}
}

/* -hname.SYM. Never called: options[] does not have the option */
char *hdr_switch(char *s)
{
	char *dot;
	char name[16];
	char buf[26];

	strcpy(name, prjfilename);
	if ((dot = strchr(name, '.')) == NULL)
		dot = name + strlen(name);
	strcpy(dot, ".SYM");
	sprintf(buf, "-h%s", name);
	return buf;		/* bug: buf is gone; switch_text() copies it at once */
}

/* the C++ virtual tables */
char *virt_switch(char *s)
{
	switch (*s) {
	case 3:
		return "-V";
	case 0:
		return "-Vs";
	case 1:
		return "-V0";
	case 2:
		return "-V1";
	default:
		return "-V";
	}
}

/* /v: debug information in the .EXE */
char *debug_switch(char *s)
{
	switch (*s) {
	case 0:
		return "/v";
	case 1:
		return "/v";
	case 2:
		return "";
	default:
		return "/v";
	}
}

/* sorted by id, for bsearch() */
SWITCH switches[] = {
	{ 205, SW_CONVERT, debug_switch },
	{ 241, SW_CONVERT, map_switch },
	{ 242, SW_FLAG, "/i" },
	{ 243, SW_FLAG, "/n" },
	{ 244, SW_FLAG, "/c" },
	{ 245, SW_FLAG, "/d" },
	{ 246, SW_CONVERT, exe_switch },
	{ 251, SW_FLAG, "-v" },
	{ 252, SW_CONVERT, model_switch },
	{ 253, SW_CONVERT, cpu_switch },
	{ 254, SW_FLAG, "-F" },
	{ 255, SW_FLAG, "-a" },
	{ 256, SW_CONVERT, float_switch },
	{ 257, SW_FLAG, "-ff-" },
	{ 259, SW_CONVERT, ansi_switch },
	{ 260, SW_FLAG, "-K" },
	{ 261, SW_FLAG, "-C" },
	{ 262, SW_FLAG, "-w-" },
	{ 269, SW_FLAG, "-N" },
	{ 270, SW_FLAG, "-v" },
	{ 271, SW_FLAG, "-y" },
	{ 272, SW_FLAG, "-G" },
	{ 273, SW_FLAG, "-O" },
	{ 274, SW_FLAG, "-Z" },
	{ 275, SW_FLAG, "-p" },
	{ 276, SW_FLAG, "-k-" },
	{ 277, SW_CONVERT, reg_switch },
	{ 278, SW_FLAG, "-d" },
	{ 279, SW_CONVERT, code_switch },
	{ 280, SW_FLAG, "-h" },
	{ 281, SW_CONVERT, ssds_switch },
	{ 282, SW_FLAG, "-S" },
	{ 283, SW_FLAG, "-B" },
	{ 284, SW_FLAG, "-u-" },
	{ 286, SW_CONVERT, virt_switch },
	{ 287, SW_FLAG, "-b" },
	{ 288, SW_FLAG, "-vi-" },
	{ 290, SW_CONVERT, hdr_switch },
	{ 299, SW_FLAG, "-P" },
	{ 301, SW_STRING, "-n%s" },
	{ 302, SW_STRING, "-I%s" },
	{ 303, SW_STRING, "-L%s" },
	{ 304, SW_STRING, "-i%s" },
	{ 305, SW_STRING, "-j%s" },
	{ 306, SW_STRING, "-g%s" },
	{ 307, SW_STRING, "-D%s" },
	{ 308, SW_STRING, "-zC%s" },
	{ 309, SW_STRING, "-zP%s" },
	{ 310, SW_STRING, "-zA%s" },
	{ 311, SW_STRING, "-zR%s" },
	{ 312, SW_STRING, "-zS%s" },
	{ 313, SW_STRING, "-zT%s" },
	{ 314, SW_STRING, "-zD%s" },
	{ 315, SW_STRING, "-zG%s" },
	{ 316, SW_STRING, "-zB%s" },
	{ 601, SW_FLAG, "-w-att" },
	{ 602, SW_FLAG, "-w-bdf" },
	{ 603, SW_FLAG, "-w-bei" },
	{ 604, SW_FLAG, "-w-scp" },
	{ 605, SW_FLAG, "-w-lin" },
	{ 609, SW_FLAG, "-w-lvc" },
	{ 610, SW_FLAG, "-w-ret" },
	{ 611, SW_FLAG, "-w-nci" },
	{ 612, SW_FLAG, "-w-inl" },
	{ 613, SW_FLAG, "-w-obi" },
	{ 614, SW_FLAG, "-w-ofp" },
	{ 615, SW_FLAG, "-w-ovl" },
	{ 616, SW_FLAG, "-wpin" },
	{ 617, SW_FLAG, "-w-omf" },
	{ 619, SW_FLAG, "-wbbf" },
	{ 620, SW_FLAG, "-w-dcl" },
	{ 621, SW_FLAG, "-wamb" },
	{ 622, SW_FLAG, "-wamp" },
	{ 623, SW_FLAG, "-w-par" },
	{ 624, SW_FLAG, "-w-asc" },
	{ 625, SW_FLAG, "-wasm" },
	{ 626, SW_FLAG, "-w-bgt" },
	{ 628, SW_FLAG, "-wpro" },
	{ 629, SW_FLAG, "-wcln" },
	{ 630, SW_FLAG, "-w-cpt" },
	{ 631, SW_FLAG, "-wdef" },
	{ 632, SW_FLAG, "-w-rng" },
	{ 633, SW_FLAG, "-w-dup" },
	{ 634, SW_FLAG, "-w-pia" },
	{ 635, SW_FLAG, "-w-rvl" },
	{ 636, SW_FLAG, "-wsig" },
	{ 637, SW_FLAG, "-w-eff" },
	{ 638, SW_FLAG, "-w-aus" },
	{ 639, SW_FLAG, "-w-ill" },
	{ 640, SW_FLAG, "-w-sus" },
	{ 641, SW_FLAG, "-w-rch" },
	{ 642, SW_FLAG, "-w-rpt" },
	{ 643, SW_FLAG, "-wstv" },
	{ 644, SW_FLAG, "-w-voi" },
	{ 645, SW_FLAG, "-w-big" },
	{ 646, SW_FLAG, "-wucp" },
	{ 647, SW_FLAG, "-wuse" },
	{ 648, SW_FLAG, "-w-zdi" },
	{ 649, SW_FLAG, "-w-bgt" },
	{ 650, SW_FLAG, "-w-stu" },
	{ 651, SW_FLAG, "-w-ext" },
	{ 652, SW_FLAG, "-w-bfs" },
	{ 653, SW_FLAG, "-w-dpu" },
	{ 654, SW_FLAG, "-wnod" },
	{ 655, SW_FLAG, "-w-fdt" },
	{ 656, SW_FLAG, "-w-eas" },
	{ 657, SW_FLAG, "-w-hid" },
	{ 658, SW_FLAG, "-w-ncf" },
};

static int cmp_switch(const void *a, const void *b)
{
	const SWITCH *x = a, *y = b;

	return x->id - y->id;
}

/* returns the switch that gives option id the value at data, "" when none is needed, or NULL
 * when the option has no switch */
char *switch_text(int id, void *data)
{
	SWITCH *sw;
	SWITCH key;

	key.id = id;
	sw = bsearch(&key, switches, sizeof switches / sizeof switches[0], sizeof switches[0], cmp_switch);
	if (sw == NULL)
		return NULL;
	switch (sw->kind) {
	case SW_FLAG:
		sprintf(text, "%s", sw->text);
		return text;
	case SW_STRING:
		sprintf(value, sw->text, data);
		sprintf(text, "%s", value);
		return text;
	case SW_CONVERT:
		strcpy(value, (*(char *(*)())sw->text)(data));
		sprintf(text, "%s", value);
		return text;
	case SW_NUMBER:
		sprintf(value, sw->text, *(char *)data);
		sprintf(text, "%s", value);
		return text;
	default:
		error("Internal error");
		return NULL;
	}
}
