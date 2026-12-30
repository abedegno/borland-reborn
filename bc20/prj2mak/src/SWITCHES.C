/* opts: -ms -d */
/* SWITCHES.C: the functions of the table in SWTABLE.C. When writing is 1, each turns the value of
 * an option at s into the text of its switch ("" for none). When writing is 0, it turns the text
 * of the switch at s into the address of a value; PRJ2MAK never does that. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "PRJFILE.H"
#include "PRJ2MAK.H"
#include "OPTIONS.H"

int never_ds = 0;		/* not 0: -m gets a "!" */
int ss_is_ds = 0;		/* SSDS_...; SSDS_ALWAYS: the startup object is C0F?.OBJ */
int far_data = 0;		/* -Ff is on: write_config() writes it, with the threshold */
int cpp_always = 0;		/* -P is on: ext_switch() writes it, with the extension */

static char hdr_vals[] = "\0\1\2";
static char far_vals[] = "\0\1\2";
static char reg_vals[] = "\0\1\2";
static char float_vals[] = "\0\1\2\3";
static char ansi_vals[] = "\0\1\2\3";
static char virt_vals[] = "\0\1\2\3";
static char cpu_vals[] = "\0\1\2";
static int cpp_vals[] = { 0, 1 };

static char packcodestr[12];
static int segalign_num;
static int far_data_limit;
/* bug: too small for "-Ff=" and a number, which runs on into fs_switch and default_ext_buf. Both
 * are written before they are read, so it does no harm. */
static char far_data_switch[3];
static char fs_switch[5];
static char default_ext_buf[9];
static char codevalue[3];	/* used as an int */
static int fmvalue;

/* -H=name.SYM: the file of precompiled headers */
char *hdr_switch(char *s)
{
	char *dot;
	char *p = s + 2;
	char name[16];
	char buf[26];

	if (writing == 1) {
		switch (*s) {
		case 2:
			strcpy(name, prjfilename);
			if ((dot = strchr(name, '.')) == NULL)
				dot = name + strlen(name);
			strcpy(dot, ".SYM");
			sprintf(buf, "-H=%s", name);
			return buf;	/* bug: buf is gone; switch_text() copies it at once */
		default:
			return "";
		}
	} else {
		switch (*p) {
		case '-':
			return &hdr_vals[0];
		default:
			return &hdr_vals[2];
		}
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

/* what TLINK makes */
char *exe_switch(int *s)
{
	switch (*s) {
	case EXE_PLAIN:
		return "";
	case EXE_OVERLAID:
		return "/o";
	case EXE_WINDOWS:
		return "/Twe";
	case EXE_DLL:
		return "/Twd";
	default:
		return "";
	}
}

/* /P: pack code segments */
char *pack_switch(char *s)
{
	switch (*s) {
	case 1:
		strcpy(packcodestr, "/P");
		return packcodestr;
	default:
		strcpy(packcodestr, "/P-");
		return packcodestr;
	}
}

/* -Ff: automatic far data. The switch itself is thresh_switch()'s. */
char *fardata_switch(char *s)
{
	if (writing == 1) {
		switch (*s) {
		case 1:
			far_data = 1;
			break;
		default:
			far_data = 0;
			break;
		}
		return "";
	} else if (writing == 0) {
		s += 3;
		switch (*s) {
		case 0:
		case '=':
			return &far_vals[1];
		case '-':
		default:
			return &far_vals[0];
		}
	}
	return "";
}

/* /A=n: segment alignment */
char *align_switch(char *s)
{
	unsigned *value = (unsigned *)s;
	char *text = s;
	char buf[16];

	if (writing == 1) {
		buf[0] = 0;
		if (*value != DEF_ALIGN)
			sprintf(buf, "/A=%u", *value);
		return buf;		/* bug: gone, as in hdr_switch() */
	} else if (writing == 0) {
		if (text[2] == 0)
			segalign_num = DEF_ALIGN;
		else
			segalign_num = atol(text + 3);
		return (char *)&segalign_num;
	}
	return NULL;
}

/* -Ff, or -Ff=n when the threshold is not the default */
char *thresh_switch(char *s)
{
	if (writing == 1) {
		if (far_data == 0)
			return "";
		else if (*(int *)s != DEF_THRESHOLD)
			sprintf(far_data_switch, "-Ff=%u", *(int *)s);
		else
			strcpy(far_data_switch, "-Ff");
		far_data = 0;
		return far_data_switch;
	} else if (writing == 0) {
		far_data_limit = atol(s);
		return (char *)&far_data_limit;
	}
	return "";
}

/* -Fs: assume that SS equals DS */
char *ssds_switch(char *s)
{
	int *value = (int *)s;
	char *text = s;

	if (writing == 1) {
		switch (*value) {
		case SSDS_MODEL:
			ss_is_ds = SSDS_MODEL;
			never_ds = 0;
			return "";
		case SSDS_NEVER:
			ss_is_ds = SSDS_ALWAYS;
			never_ds = 1;
			return "";
		case SSDS_ALWAYS:
			ss_is_ds = SSDS_ALWAYS;
			never_ds = 0;
			strcpy(fs_switch, "-Fs");
			return fs_switch;
		default:
			ss_is_ds = SSDS_MODEL;
			return "";
		}
	} else {
		text += 3;
		switch (*text) {
		case '-':
			break;
		case SSDS_MODEL:
			ss_is_ds = SSDS_ALWAYS;
			break;
		}
		return (char *)&ss_is_ds;
	}
}

/* -Fm. PRJ2MAK writes nothing for it. */
char *fm_switch(char *s)
{
	if (writing == 0) {
		s = s + 3;
		if (*s == '-')
			fmvalue = 0;
		else
			fmvalue = 1;
		return (char *)&fmvalue;
	} else if (writing == 1)
		return "";
	return NULL;
}

/* -r: register variables */
char *reg_switch(char *s)
{
	char *p = s + 2;

	if (writing == 0) {
		switch (*p) {
		case 0:
			return &reg_vals[1];
		case '-':
			return &reg_vals[0];
		case 'd':
			return &reg_vals[2];
		}
	} else {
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
	return "";
}

/* -f: floating point */
char *float_switch(char *s)
{
	char *p = s + 2;

	if (writing == 0) {
		switch (*p) {
		case '-':
			return &float_vals[0];
		case '8':
			return &float_vals[2];
		case '2':
			return &float_vals[3];
		default:
			return &float_vals[1];
		}
	} else {
		switch (*s) {
		case 0:
			return "-f-";
		case 2:
			return "-f87";
		case 3:
			return "-f287";
		default:
			return "";
		}
	}
}

/* -A: keywords */
char *ansi_switch(char *s)
{
	if (writing == 0) {
		switch (s[2]) {
		case 0:
			return &ansi_vals[1];
		case 'U':
			return &ansi_vals[2];
		case 'K':
			return &ansi_vals[3];
		default:
			return &ansi_vals[0];
		}
	} else {
		switch (*s) {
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
}

/* -V: C++ virtual tables */
char *virt_switch(char *s)
{
	char *p = s;

	if (writing == 0) {
		switch (*++p) {		/* bug: this is the "V", never a value. Not reached. */
		case 0:
			return &virt_vals[3];
		case 's':
			return &virt_vals[0];
		case '0':
			return &virt_vals[1];
		case '1':
			return &virt_vals[2];
		default:
			return &virt_vals[0];
		}
	} else {
		switch (*s) {
		case 3:
			return "-V";
		case 0:
			return "";
		case 1:
			return "-V0";
		case 2:
			return "-V1";
		default:
			return "";
		}
	}
}

/* -1, -2: instruction set */
char *cpu_switch(char *s)
{
	if (writing == 1) {
		switch (*s) {
		case 1:
			return "-1";
		case 2:
			return "-2";
		default:
			return "";
		}
	} else {
		switch (s[1]) {
		case '1':
			if (s[2] == 0)
				return &cpu_vals[1];
			else
				return &cpu_vals[0];
		case '2':
			return &cpu_vals[2];
		default:
			return &cpu_vals[0];
		}
	}
}

/* -P: compile everything as C++. The switch itself is ext_switch()'s. */
char *cpp_switch(char *s)
{
	if (writing == 1) {
		if (*s == 1)
			cpp_always = 1;
	} else if (writing == 0) {
		cpp_always = 1;
		switch (s[2]) {
		case '-':
			return (char *)&cpp_vals[0];
		default:
			return (char *)&cpp_vals[1];
		}
	}
	return "";
}

/* -Pext or -P-ext: the extension of a name without one */
char *ext_switch(char *s)
{
	if (writing == 1) {
		default_ext_buf[0] = 0;
		if (cpp_always) {
			sprintf(default_ext_buf, "-P%s", s);
			cpp_always = 0;
		} else if (strcmp(s, ".CPP"))
			sprintf(default_ext_buf, "-P-%s", s);
		return default_ext_buf;
	} else if (writing == 0) {
		if (*s != '.')
			sprintf(default_ext_buf, ".%s", s);
		return strupr(default_ext_buf);
	}
	return "";
}

/* -Y, -W, -WE, -WS, -WD, -WDE: entry and exit code of functions */
char *code_switch(char *s)
{
	char *text = s;
	int *value = (int *)s;
	int vals[] = { 0, CODE_OVERLAY, CODE_WINDOWS, CODE_EXPORT, CODE_SMART, CODE_DLL, CODE_DLLEXPORT };

	if (writing == 0) {
		*(int *)codevalue = 0;
		if (strncmp(text, "-Y", 2) == 0) {
			if (text[2] == '-')
				*(int *)codevalue = vals[0];
			else
				*(int *)codevalue = vals[1];
		} else if (strncmp(text, "-W", 2) == 0) {
			switch (text[2]) {
			case '0':	/* bug: 0, the end of "-W", was meant. Not reached. */
				*(int *)codevalue = vals[2];
				break;
			case '-':
				*(int *)codevalue = vals[0];
				break;
			case 'E':
				switch (text[3]) {
				case 0:
					*(int *)codevalue = vals[3];
					break;
				case '-':
					*(int *)codevalue = vals[0];
					break;
				case 'D':
					switch (text[4]) {
					case 0:
						*(int *)codevalue = vals[6];
						break;
					case '-':
						*(int *)codevalue = vals[0];
						break;
					}
					break;
				}
				break;
			case 'D':
				switch (text[3]) {
				case 0:
					*(int *)codevalue = vals[5];
					break;
				case '-':
					*(int *)codevalue = vals[0];
					break;
				case 'E':
					switch (text[4]) {
					case 0:
						*(int *)codevalue = vals[6];
						break;
					case '-':
						*(int *)codevalue = vals[0];
						break;
					}
					break;
				}
				break;
			case 'S':
				switch (text[3]) {
				case 0:
					*(int *)codevalue = vals[4];
					break;
				case '-':
					*(int *)codevalue = vals[0];
					break;
				}
				break;
			}
		} else
			*(int *)codevalue = vals[0];
		return codevalue;
	} else {
		if (*value == CODE_OVERLAY)
			return "-Y";
		else if (*value & CODE_WINDOWS)
			return "-W";
		else if (*value & CODE_EXPORT)
			return "-WE";
		else if (*value & CODE_SMART)
			return "-WS";
		else if (*value & CODE_DLL)
			return "-WD";
		else if (*value & CODE_DLLEXPORT)
			return "-WDE";
		else
			return "";
	}
}

/* never called */
char *never_switch(char *s)
{
	if (*s == 1)
		never_ds = 1;
	else
		never_ds = 0;
	return "";
}

static char model_vals[] = "\0\1\2\3\4\5";
static char model_letters[] = "tsmclh";
static char model_text[] = "-m  ";

/* -m: memory model, with a "!" when SS never equals DS */
char *model_switch(char *s)
{
	if (writing == 0) {
		compopts.never_ds = 0;
		switch (s[2]) {
		case 't':
			if (s[3] == '!') {
				ss_is_ds = SSDS_NEVER;
				compopts.never_ds = 1;
				ss_ds = SSDS_NEVER;
			}
			return &model_vals[0];
		case 's':
			if (s[3] == '!') {
				ss_is_ds = SSDS_NEVER;
				compopts.never_ds = 1;
				ss_ds = SSDS_NEVER;
			}
			return &model_vals[1];
		case 'm':
			if (s[3] == '!') {
				ss_is_ds = SSDS_NEVER;
				compopts.never_ds = 1;
				ss_ds = SSDS_NEVER;
			}
			return &model_vals[2];
		case 'c':
			return &model_vals[3];
		case 'l':
			return &model_vals[4];
		case 'h':
			return &model_vals[5];
		default:
			return &model_vals[1];
		}
	} else {
		if (*s == 1 && never_ds == 0)
			return "";
		model_text[2] = model_letters[*s];
		model_text[3] = never_ds ? '!' : 0;
		return model_text;
	}
}
