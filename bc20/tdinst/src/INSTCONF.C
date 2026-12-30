/* target: seg020_0002 */
/* opts: -mm -O -d -Z */
/* INSTCONF.C: reads the configuration file: what CONFIG.C does in the debugger. INSTMENU.C writes it */
#include <io.h>
#include <fcntl.h>
#include <dos.h>
#include "INSTALL.H"
#include "FILES.H"
#include "MEMORY.H"
#include "KEYS.H"
#include "SCREEN.H"
#include "TOOLS.H"
#include "TEXTS.H"

extern int openedConfiguration;		/* INSTMENU.C: PALETTE_, or -1 */
extern palette workingPalette;		/* INSTMENU.C: a copy of the palette in use */

#define DOS_VERSION	0x30		/* a function of DOS */
#define PROGRAM_NAME	3		/* in the environment, behind the last string: a 0 and the number 1, and then the name */
#define ANY_READER	(O_RDONLY | O_BINARY)


char nameOfConfiguration[82];
char *layout;
int layoutSize;
#ifdef PROFILER
static char configurationExtension[] = "tf";
#else
static char configurationExtension[] = "td";
#endif

/* The installer cannot change the windows, but it writes the whole file anew: it keeps their records as they are */
static void near pascal readLayout(int file, int *failed, int *ended)
{
	int done = 0;
	long start;
	long end;
	unsigned id;
	int length;

	start = lseek(file, 0, SEEK_CUR);
#ifdef BC30
	for (;;) {			/* match: the test at the end has its own break */
#else
	do {
#endif
		if ((id = readHeader(file, &length)) == CR_LAYOUT_END)
			done = 1;
		else if (id == CR_END)
			*ended = 1;
		else if (id == CR_OPTIONS)
			*failed = 1;
		else if (!skipRecord(file, length))
			*failed = 1;
#ifdef BC30
		if (*failed || *ended || done)
			break;
	}
#else
	} while (!*failed && !*ended && !done);
#endif
	if (!*failed) {
		end = lseek(file, 0, SEEK_CUR);
		layoutSize = end - start;
		if ((layout = newZeroed(layoutSize)) != 0) {
			lseek(file, start, SEEK_SET);
			if (read(file, layout, layoutSize) != layoutSize) {
				dispose(layout);
				layout = 0;
			}
		}
	}
}

/* 0 when it went well. bug: before 3.0 the history was not among the records, so "Full history" got lost when the file was written (read) */
int far pascal readConfiguration(int file)
{
	int failed = 0;
	int ended = 0;

	sourcePath[0] = 0;
	if (file >= 0 && findMark(file)) {
#ifdef BC30
		for (;;) {		/* match: as in readLayout() */
#else
		do {
#endif
#ifdef BC30
			int id;
#else
			unsigned id;
#endif
			int length;
			char text[TEXT_LIMIT + 1];
			int taken;

			taken = 0;
			switch (id = readHeader(file, &length)) {
			case CR_COLOURS:
				readRecordFromFile(file, taken = smaller(length, sizeof(palette)), ownPalettes[PALETTE_MONO]);
				break;
			case CR_COLOURS1:
				readRecordFromFile(file, taken = smaller(length, sizeof(palette)), ownPalettes[PALETTE_GREY]);
				break;
			case CR_COLOURS2:
				readRecordFromFile(file, taken = smaller(length, sizeof(palette)), ownPalettes[PALETTE_COLOUR]);
				break;
			case CR_GENERAL:
				readRecordFromFile(file, taken = smaller(length, sizeof(generalOptions)), &GENERAL_OPTIONS);
				break;
			case CR_SWITCHES:
				readRecordFromFile(file, taken = smaller(length, sizeof(switchOptions)), &SWITCH_OPTIONS);
				break;
			case CR_DISPLAY:
				readRecordFromFile(file, taken = smaller(length, sizeof(displayOptions)), &DISPLAY_OPTIONS);
				break;
#ifdef BC30
			case CR_HISTORY:
				readRecordFromFile(file, taken = smaller(length, sizeof(historyOptions)), &HISTORY_OPTIONS);
				break;
#endif
			case CR_DIRECTORY:
			case CR_EDITOR:
			case CR_SEARCH_DIR:
				readRecordFromFile(file, taken = smaller(length, TEXT_LIMIT), text);
				text[taken] = 0;
				switch (id) {
				case CR_DIRECTORY:
					addSourceDirectory(text);
					break;
				case CR_EDITOR:
					setEditor(text);
					break;
				case CR_SEARCH_DIR:
					setSearchDirectory(text);
					break;
				}
				break;
			case CR_MACRO_KEYS:
				taken = readMacroKeys(file, length);
				break;
			case CR_MACROS:
				taken = readMacros(file, length);
#ifdef BC30
				if (0)		/* match: something that never happens left a jump here */
					break;
#endif
				break;
			case CR_LAYOUT:
				readLayout(file, &failed, &ended);
				break;
			case CR_END:
				ended = 1;
				break;
#ifdef BC30
			default:
				break;
#endif
			}
			if (!skipRecord(file, length - taken))
				failed = 1;
#ifdef BC30
			if (failed || ended)
				break;
		}
#else
		} while (!failed && !ended);
#endif
	} else
		failed = 1;
	return failed;
}

void far usePalette(int n)
{
	switch (n) {
	case PALETTE_MONO:
		colourSets = ownPalettes[PALETTE_MONO];
		break;
	case PALETTE_GREY:
		colourSets = ownPalettes[PALETTE_GREY];
		break;
	default:
		colourSets = ownPalettes[PALETTE_COLOUR];
		break;
	}
	movmem(colourSets, workingPalette, sizeof(palette));
	secondColours = colourSets;
}

/* COLOURS is only there because the debugger's function has it. The answer is always 1 */
int far pascal loadInitialSetup(int colours)
{
#ifdef BC30
	char *name;
	char far *environment;
	int length;
	char program[128];
#else
	char far *environment;
	char program[128];
	char *name;
	int length;
#endif

	if (nameOfConfiguration[0]) {
#ifdef BC30
		openedConfiguration = open(nameOfConfiguration, ANY_READER);
		if (openedConfiguration < 0) {
#else
		if ((openedConfiguration = open(nameOfConfiguration, ANY_READER)) < 0) {
#endif
			/* look in the directory that this program was started from */
			if ((char)bdos(DOS_VERSION, 0, 0) >= 3) {
				environment = MK_FP(*(unsigned far *)MK_FP(_psp, 0x2C), 0);
				while ((length = farStrlen(environment)) != 0)
					environment += length + 1;
				environment += PROGRAM_NAME;
				farMemmove(program, environment, farStrlen(environment) + 1);
				if ((name = strrchr(program, '\\')) != 0) {
					strcpy(name + 1, nameOfConfiguration);
					absolutePath(program);
					openedConfiguration = open(program, ANY_READER);
				}
			}
			if (openedConfiguration < 0) {
				readSettings();
				return 1;
			}
		}
		if (readConfiguration(openedConfiguration))
			fatal("Bad configuration file");
		close(openedConfiguration);
	} else
		strcpy(nameOfConfiguration, defaultConfiguration);
	return 1;
}

/* the option -c and "Save configuration file" */
void far pascal nameConfigurationFile(char *name)
{
	char whole[82];

	nameOfConfiguration[0] = 0;
	if (name) {
		strcpy(whole, name);
		if (!extensionIn(whole))
			addExt(whole, configurationExtension);
		strcpy(nameOfConfiguration, whole);
	} else {
		strcpy(nameOfConfiguration, defaultConfiguration);
#ifndef BC30
		(void)0;		/* match: without a statement here the compiler joins the two calls */
#endif
	}
}

/* nothing calls it */
void far haveConfigurationName(void)
{
	if (!nameOfConfiguration[0])
		strcpy(nameOfConfiguration, defaultConfiguration);
}
