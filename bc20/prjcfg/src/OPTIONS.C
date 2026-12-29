/* OPTIONS.C: the functions that turn the options that are not just on or off into their
 * settings (OPTVARS.C) and back.
 *
 * Each cvt function works in the direction of fromProject. Reading a configuration file, arg
 * is the option as given, and the function returns where the setting's new value is.
 * Writing one, arg is the setting, and it returns the option, or "" when there is none to
 * write. Some options need two settings; the first one's function then leaves what it has
 * seen in one of the static variables below. */
/* opts: -ml -d */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "PRJCFG.H"

static int bang = 0;		/* the model is one for a DLL, written with a '!' */
static int ssds = 0;		/* the setting of -Fs: SSDS_... */
static int farData = 0;		/* -Ff was seen, so that its size is wanted */
static int cPlus = 0;		/* -P was seen */

/* -H, precompiled headers: -H- is 0 and any other 2, written as -H= and the project's name
 * with .SYM.
 * bug: the name is cut at its first '.', so that "..\X.PRJ" gives "-H=.SYM", and it is
 * copied to 16 bytes, which a project in a directory can overrun. Returns a local array;
 * see optionText(). */
char *cvtPrecomp(char *arg)
{
	char *dot;
	char *p = arg + 2;
	char name[16];
	char text[26];

	if (fromProject == 1) {
		switch (*arg) {
		case 2:
			strcpy(name, prjPath);
			if ((dot = strchr(name, '.')) == NULL)
				dot = name + strlen(name);
			strcpy(dot, ".SYM");
			sprintf(text, "-H=%s", name);
			return text;
		default:
			return "";
		}
	} else {
		static char values[] = "\0\1\2";

		switch (*p) {
		case '-':
			return &values[0];
		default:
			return &values[2];
		}
	}
}

/* The next five, up to cvtLinkAlign, write the linker options /v, /x, /o, /P and /A. They
 * are PRJ2MAK's: that program's table of options has them, and here nothing calls them. */
char *cvtLinkDebug(char *arg)
{
	switch (*arg) {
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

/* the map file: 0 /x, 1 nothing, 2 /m, 3 /s */
char *cvtLinkMap(char *arg)
{
	switch (*arg) {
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

/* what the linker makes */
char *cvtLinkOutput(char *arg)
{
	switch (*(int *)arg) {
	case (int)OUT_NONE:
		return "";
	case OUT_OVERLAID:
		return "/o";
	case OUT_WINDOWS:
		return "/Twe";
	case OUT_DLL:
		return "/Twd";
	default:
		return "";
	}
}

/* packing of code segments */
char *cvtLinkPack(char *arg)
{
	static char text[12];

	switch (*arg) {
	case 1:
		strcpy(text, "/P");
		return text;
	default:
		strcpy(text, "/P-");
		return text;
	}
}

/* -Ff, automatic far data. Its size is a setting of its own, cvtThresh's. */
char *cvtFarData(char *arg)
{
	char *p = arg;

	if (fromProject == 1) {
		switch (*p) {
		case 1:
			farData = 1;
			break;
		default:
			farData = 0;
			break;
		}
		return "";
	} else if (fromProject == 0) {
		static char values[] = "\0\1\2";

		p += 3;
		switch (*p) {
		case 0:
		case '=':
			return &values[1];
		case '-':
		default:
			return &values[0];
		}
	}
	return "";
}

/* the alignment of segments in a Windows program; 512 is the linker's default.
 * Returns a local array; see optionText(). */
char *cvtLinkAlign(char *arg)
{
	char *p = arg;
	char *q = arg;
	char text[16];
	static int align;

	if (fromProject == 1) {
		text[0] = 0;
		if (*(int *)p != DEFAULT_ALIGN)
			sprintf(text, "/A=%u", *(int *)p);
		return text;
	} else if (fromProject == 0) {
		if (q[2] == 0)
			align = DEFAULT_ALIGN;
		else
			align = atoi(q + 3);
		return (char *)&align;
	}
	return NULL;
}

/* The size from which data is far, in -Ff=size; arg is the digits when reading.
 * bug: text has 3 bytes, and "-Ff" alone takes 4. The rest falls in the arrays of the
 * functions after this, which do no harm. */
char *cvtThresh(char *arg)
{
	char *p = arg;
	static int thresh;
	static char text[3];

	if (fromProject == 1) {
		if (farData == 0)
			return "";
		else {
			if (*(int *)p != DEFAULT_THRESH)
				sprintf(text, "-Ff=%u", *(int *)p);
			else
				strcpy(text, "-Ff");
		}
		farData = 0;
		return text;
	} else if (fromProject == 0) {
		thresh = atoi(p);
		return (char *)&thresh;
	}
	return "";
}

/* -Fs, and what it has to do with the '!' of a DLL's model (cvtModel) */
char *cvtSSDS(char *arg)
{
	char *p = arg;
	char *q = arg;
	static char text[5];

	if (fromProject == 1) {
		switch (*(int *)p) {
		case SSDS_MODEL:
			ssds = SSDS_MODEL;
			bang = 0;
			return "";
		case SSDS_NEVER:
			ssds = SSDS_ALWAYS;
			bang = 1;
			return "";
		case SSDS_ALWAYS:
			ssds = SSDS_ALWAYS;
			bang = 0;
			strcpy(text, "-Fs");
			return text;
		default:
			ssds = SSDS_MODEL;
			return "";
		}
	} else {
		q += 3;
		switch (*q) {
		case '-':
			break;
		case SSDS_MODEL:
			ssds = SSDS_ALWAYS;
			break;
		}
		return (char *)&ssds;
	}
}

int fm;

/* -Fm, which is -Fc, -Ff and -Fs together (readConfig sets those); no bytes of the value
 * are kept */
char *cvtFm(char *arg)
{
	char *p = arg;

	if (fromProject == 0) {
		p = p + 3;
		if (*p == '-')
			fm = 0;
		else
			fm = 1;
		return (char *)&fm;
	} else if (fromProject == 1)
		return "";
	return NULL;
}

/* -r, register variables */
char *cvtRegVars(char *arg)
{
	char *p = arg + 2;

	if (fromProject == 0) {
		static char values[] = "\0\1\2";

		switch (*p) {
		case 0:
			return &values[1];
		case '-':
			return &values[0];
		case 'd':
			return &values[2];
		}
	} else {
		switch (*arg) {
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

/* -f, floating point */
char *cvtFloat(char *arg)
{
	char *p = arg + 2;

	if (fromProject == 0) {
		static char values[] = "\0\1\2\3";

		switch (*p) {
		case '-':
			return &values[0];
		case '8':
			return &values[2];
		case '2':
			return &values[3];
		default:
			return &values[1];
		}
	} else {
		switch (*arg) {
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

/* -A, which keywords there are */
char *cvtKeywords(char *arg)
{
	if (fromProject == 0) {
		static char values[] = "\0\1\2\3";

		switch (arg[2]) {
		case 0:
			return &values[1];
		case 'U':
			return &values[2];
		case 'K':
			return &values[3];
		default:
			return &values[0];
		}
	} else {
		switch (*arg) {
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

/* -V, C++ virtual tables.
 * bug: reading, this looks at the V itself and not at the letter after it, and so gives 0
 * for all four options. (OPTTABLE.C has another bug, which puts that 0 in section 11Dh.)
 * bug: writing, a setting of 0, -Vs, gives no option, though BCC's default is -V. */
char *cvtVTables(char *arg)
{
	char *p = arg;

	if (fromProject == 0) {
		static char values[] = "\0\1\2\3";

		p++;
		switch (*p) {
		case 0:
			return &values[3];
		case 's':
			return &values[0];
		case '0':
			return &values[1];
		case '1':
			return &values[2];
		default:
			return &values[0];
		}
	} else {
		switch (*arg) {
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

/* -1 and -2, the processor. bug: -2- comes out as -2. */
char *cvtCpu(char *arg)
{
	static char values[] = "\0\1\2";

	if (fromProject == 1) {
		switch (*arg) {
		case 1:
			return "-1";
		case 2:
			return "-2";
		default:
			return "";
		}
	} else {
		switch (arg[1]) {
		case '1':
			if (arg[2] == 0)
				return &values[1];
			else
				return &values[0];
		case '2':
			return &values[2];
		default:
			return &values[0];
		}
	}
}

/* -P, C++ for every file. cvtCppExt writes the option. */
char *cvtCPlus(char *arg)
{
	char *p = arg;
	static int values[] = { 0, 1 };

	if (fromProject == 1) {
		if (*p == 1)
			cPlus = 1;
	} else if (fromProject == 0) {
		cPlus = 1;
		switch (p[2]) {
		case '-':
			return (char *)&values[0];
		default:
			return (char *)&values[1];
		}
	}
	return "";
}

/* the extension after -P or -P-, that of a file given without one.
 * bug: when reading, an extension given with its '.' is not copied, and the setting becomes
 * "" (or the last one read). */
char *cvtCppExt(char *arg)
{
	char *p = arg;
	static char text[9];

	if (fromProject == 1) {
		text[0] = 0;
		if (cPlus)
			sprintf(text, "-P%s", p);
		else if (strcmp(p, ".CPP") != 0)
			sprintf(text, "-P-%s", p);
		return text;
	} else if (fromProject == 0) {
		if (*p != '.')
			sprintf(text, ".%s", p);
		return strupr(text);
	}
	return "";
}

/* -Y, overlays, and the Windows options, which share a setting. In a new project it is
 * CODE_NONE.
 * bug: reading, the case for -W alone is '0' and not 0, so "-W" gives 0, and "-W0" what -W
 * should. */
char *cvtOverlay(char *arg)
{
	char *p = arg;
	int *v = (int *)arg;
	int values[] = { 0, CODE_OVERLAY, CODE_WINDOWS, CODE_EXPORT, CODE_SMART, CODE_DLL, CODE_DLLEXPORT };
	static int value;

	if (fromProject == 0) {
		value = 0;
		if (strncmp(p, "-Y", 2) == 0) {
			if (p[2] == '-')
				value = values[0];
			else
				value = values[1];
		} else if (strncmp(p, "-W", 2) == 0) {
			switch (p[2]) {
			case '0':
				value = values[2];
				break;
			case '-':
				value = values[0];
				break;
			case 'E':
				switch (p[3]) {
				case 0:
					value = values[3];
					break;
				case '-':
					value = values[0];
					break;
				case 'D':
					switch (p[4]) {
					case 0:
						value = values[6];
						break;
					case '-':
						value = values[0];
						break;
					}
					break;
				}
				break;
			case 'D':
				switch (p[3]) {
				case 0:
					value = values[5];
					break;
				case '-':
					value = values[0];
					break;
				case 'E':
					switch (p[4]) {
					case 0:
						value = values[6];
						break;
					case '-':
						value = values[0];
						break;
					}
					break;
				}
				break;
			case 'S':
				switch (p[3]) {
				case 0:
					value = values[4];
					break;
				case '-':
					value = values[0];
					break;
				}
				break;
			}
		} else
			value = values[0];
		return (char *)&value;
	} else {
		if (*v == CODE_OVERLAY)
			return "-Y";
		else if (*v & CODE_WINDOWS)
			return "-W";
		else if (*v & CODE_EXPORT)
			return "-WE";
		else if (*v & CODE_SMART)
			return "-WS";
		else if (*v & CODE_DLL)
			return "-WD";
		else if (*v & CODE_DLLEXPORT)
			return "-WDE";
		else
			return "";
	}
}

/* Notes whether a setting is 1 for cvtModel's '!'. Nothing calls this. */
char *cvtBang(char *arg)
{
	if (*arg == 1)
		bang = 1;
	else
		bang = 0;
	return "";
}

/* -m, the memory model; -mt!, -ms! and -mm! are for a DLL, and set SEC_SSDS to 1 */
char *cvtModel(char *arg)
{
	if (fromProject == 0) {
		static char values[] = "\0\1\2\3\4\5";

		dllModel = 0;
		switch (arg[2]) {
		case 't':
			if (arg[3] == '!') {
				ssds = SSDS_NEVER;
				dllModel = 1;
				optSSDS = SSDS_NEVER;
			}
			return &values[0];
		case 's':
			if (arg[3] == '!') {
				ssds = SSDS_NEVER;
				dllModel = 1;
				optSSDS = SSDS_NEVER;
			}
			return &values[1];
		case 'm':
			if (arg[3] == '!') {
				ssds = SSDS_NEVER;
				dllModel = 1;
				optSSDS = SSDS_NEVER;
			}
			return &values[2];
		case 'c':
			return &values[3];
		case 'l':
			return &values[4];
		case 'h':
			return &values[5];
		default:
			return &values[1];
		}
	} else {
		static char letters[] = "tsmclh";
		static char text[] = "-m  ";

		if (*arg == 1 && bang == 0)
			return "";
		text[2] = letters[*arg];
		text[3] = bang ? '!' : 0;
		return text;
	}
}
