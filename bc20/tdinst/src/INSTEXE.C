/* target: seg006_0004 */
/* opts: -mm -O -d -Z */
/* INSTEXE.C: finds, reads and writes the settings in the .EXE file of the program. They are a part of the data of TOOLS.C, behind settingsMark */
#include <io.h>
#include <dos.h>
#include <fcntl.h>
#include "INSTALL.H"
#include "FILES.H"
#include "MEMORY.H"
#include "LISTS.H"
#include "TOOLS.H"
#define NEAR_MESSAGES
#include "MESSAGES.H"

#define PROGRAM_NAME	3		/* in the environment, behind the last string: a 0 and the number 1, and then the name */
#define BOTH_WAYS	(O_RDWR | O_BINARY)

#define BLOCK		0x1000		/* the file is searched in blocks of this size, from the last one on */
#define MARK_SIZE	9		/* of settingsMark, without the 0 */
#define MARK_SIGN	'&'		/* the byte that is looked for, and its place in the mark */
#define SIGN_AT		4
#define SETTINGS_BEHIND	10		/* bytes from the start of the mark to the settings */
#define EXE_SIGNATURE	0x5A4D		/* "MZ" */

void *memchr(void *from, int c, unsigned n);

extern char macroKeys[];
extern palette workingPalette;		/* INSTMENU.C: a copy of the palette in use */
#define SOURCE_PATH_SIZE 83		/* with the two bytes behind it, which nothing uses */
#define TEXT_SIZE	82
#define MACRO_KEYS_READ	256		/* bug: a half of the 256 keys, and writeSettings() leaves them out (read) */

static int exeFile = -1;
static int found = 0;
static char semicolon[] = ";";
static struct ftime fileTimeBefore;			/* it stays as it was */
static unsigned long settingsAt;
static char block[BLOCK];

/* The program is in the current directory, in that of the installer, or in one of the PATH */
static void near openExe(void)
{
	char *name;
	char far *environment;
	int length;
	char program[128];
	char pathName[80];
	char *directories;
	char *directory;

	if (!fileFound(exeName)) {
		environment = MK_FP(*(unsigned far *)MK_FP(_psp, 0x2C), 0);
		while ((length = farStrlen(environment)) != 0)
			environment += length + 1;
		environment += PROGRAM_NAME;
		farMemmove(program, environment, farStrlen(environment) + 1);
		if ((name = strrchr(program, '\\')) != 0) {
			strcpy(name + 1, exeName);
			absolutePath(program);
			exeFile = open(program, BOTH_WAYS);
		}
#ifdef BC30
		if (exeFile < 0) {
			directories = getenv("PATH");
			if (directories != 0 && *directories) {
				directory = strtok(directories, semicolon);
				do {
					strcpy(pathName, directory);
					pathAndName(pathName, exeName);
					if ((exeFile = open(pathName, BOTH_WAYS)) >= 0)
						break;
				} while ((directory = strtok(0, semicolon)) != 0);
			}
		}
#else
		if (exeFile < 0 && (directories = getenv("PATH")) != 0 && *directories) {
			directory = strtok(directories, semicolon);
			do {
				strcpy(pathName, directory);
				pathAndName(pathName, exeName);
				if ((exeFile = open(pathName, BOTH_WAYS)) >= 0)
					break;
			} while ((directory = strtok(0, semicolon)) != 0);
		}
#endif
	} else
		exeFile = open(exeName, BOTH_WAYS);
	getftime(exeFile, &fileTimeBefore);
}

void far findSettings(void)
{
	unsigned long position;
	unsigned header[3];		/* the signature, the bytes in the last page, the pages */
	unsigned long at;
	int blocks;			/* counts them; nothing uses it */
	char candidate[MARK_SIZE + 1];
	char *p;
	int offset;

	openExe();
	if (exeFile >= 0) {
		if (read(exeFile, header, sizeof(header)) != sizeof(header)) {
			exeFile = -1;
			return;
		}
		if (header[0] == EXE_SIGNATURE) {
			if (header[1])
				header[2]--;
			at = lseek(exeFile, 0, SEEK_END);
			blocks = 0;
			while (at > BLOCK && !found) {
				if (lseek(exeFile, at -= BLOCK, SEEK_SET) != -1 && read(exeFile, block, BLOCK) != -1)
					for (p = block; (p = memchr(p, MARK_SIGN, BLOCK - (p - block))) != 0 && !found; p++) {
						offset = p - block;
						position = at + offset - SIGN_AT;
						if (offset < SIGN_AT || offset > BLOCK - MARK_SIZE + SIGN_AT) {
							lseek(exeFile, position, SEEK_SET);
							read(exeFile, candidate, MARK_SIZE);
						} else
							memcpy(candidate, p - SIGN_AT, MARK_SIZE);
						if (memcmp(candidate, settingsMark, MARK_SIZE) == 0) {
							settingsAt = position + SETTINGS_BEHIND;
							found = 1;
						}
					}
				blocks++;
			}
		}
		if (!found)
			fatal("Incompatible exe file");
	}
}

void far readSettings(void)
{
	if (exeFile != -1) {
		lseek(exeFile, settingsAt, SEEK_SET);
		read(exeFile, &GENERAL_OPTIONS, sizeof(generalOptions));
		read(exeFile, &SWITCH_OPTIONS, sizeof(switchOptions));
		read(exeFile, &DISPLAY_OPTIONS, sizeof(displayOptions));
		read(exeFile, &HISTORY_OPTIONS, sizeof(historyOptions));
		read(exeFile, ownPalettes[PALETTE_MONO], sizeof(palette));
		read(exeFile, ownPalettes[PALETTE_GREY], sizeof(palette));
		read(exeFile, ownPalettes[PALETTE_COLOUR], sizeof(palette));
		read(exeFile, sourcePath, SOURCE_PATH_SIZE);
		read(exeFile, searchDirectory, TEXT_SIZE);
		read(exeFile, editor, TEXT_SIZE);
		read(exeFile, macroKeys, MACRO_KEYS_READ);
	} else if (kindOfPalette == PALETTE_MONO)
		movmem(ownPalettes[PALETTE_MONO], workingPalette, sizeof(palette));
	else if (kindOfPalette == PALETTE_COLOUR)
		movmem(ownPalettes[PALETTE_COLOUR], workingPalette, sizeof(palette));
	else if (kindOfPalette == PALETTE_GREY)
		movmem(ownPalettes[PALETTE_GREY], workingPalette, sizeof(palette));
}

int far writeSettings(void)
{
	if (exeFile <= 0) {
		showMessage(&messages[NO_EXE_FILE]);
		return 0;
	}
	movmem(workingPalette, colourSets, sizeof(palette));
	lseek(exeFile, settingsAt, SEEK_SET);
	write(exeFile, &GENERAL_OPTIONS, sizeof(generalOptions));
	write(exeFile, &SWITCH_OPTIONS, sizeof(switchOptions));
	write(exeFile, &DISPLAY_OPTIONS, sizeof(displayOptions));
	write(exeFile, &HISTORY_OPTIONS, sizeof(historyOptions));
	write(exeFile, ownPalettes[PALETTE_MONO], sizeof(palette));
	write(exeFile, ownPalettes[PALETTE_GREY], sizeof(palette));
	write(exeFile, ownPalettes[PALETTE_COLOUR], sizeof(palette));
	write(exeFile, sourcePath, SOURCE_PATH_SIZE);
	write(exeFile, searchDirectory, TEXT_SIZE);
	write(exeFile, editor, TEXT_SIZE);
	setftime(exeFile, &fileTimeBefore);
	rememberSettings();
	return 1;
}
