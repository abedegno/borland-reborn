/* in 3.0: 12 at 00FF */
/* CONFIG.C: a first look at the configuration file. In 3.0 the dialog Options|Environment|Startup has what before only the switches of the
   command line had: how much memory the IDE takes, where it swaps, and its screen. main() needs that before the part of the IDE that reads
   the whole file (PROJFILE.C) can run, so there is this small copy of it, which takes these options only and says nothing of errors */
#include "RTL.H"
#include "FILENAME.H"
#include "FILES.H"
#include "IDEMAIN.H"
#include "PROJFILE.H"
#include "STARTDLG.H"
#include "VERSION.H"

#define MARK_SIZE	7
/* the options of the dialog are the first ones of the list: 413, 415, 426, 427, 3020, 209 and 207 */
extern struct option environmentOptions[];
#define STARTUP_END	428		/* an option without data behind them */
#define AUTO_SAVE	401		/* the one after it. When it is the first in the file, the file has none of them there */


extern char fileMark[];
extern int configVersion;
extern char configTitle[];

static char configurationName[PATH_SIZE];

static struct option *near findOption(int id, struct option *option)
{
	for (; option->id != STARTUP_END; option++)
		if (option->id == id) return option;
	return 0;
}

/* is it another kind of file? */
static int near checkTitle(int file, char *title, int version)
{
	int found;
	char text[82];

	readFile(file, text, STRING_LENGTH(title) + 1);
	if (STRING_COMPARE(text, title) == 0) {
		readFile(file, text, MARK_SIZE);
		if (STRING_COMPARE(text, fileMark) == 0) {
			readFile(file, &found, sizeof(int));
			if ((found & 0xFF00) == (version & 0xFF00)) {
				if ((found & 0xFF) == (version & 0xFF)) return 0;
				return 1;
			}
		}
	}
	return 1;
}

/* Returns how many options there were. The heads of the sections and those of the options in them have the same form, and it reads one after
   the other: the first is that of the section IDE_OPTIONS, which the list does not have, and the next that of its first option */
static int near readOptions(register int file, struct option *list)
{
	struct option *option;
	struct { int id; unsigned size; } head;
	int count, heads;
	char *data;
	register unsigned size;

	count = 0;
	heads = 0;
	if (list == 0) return 0;
	if (checkTitle(file, configTitle, configVersion)) return 0;
	for (;;) {
		readFile(file, &head, sizeof head);
		if (heads == 1 && head.id == AUTO_SAVE) break;
		heads++;
		if (head.id == STARTUP_END) break;
		if ((option = findOption(head.id, list)) != 0) {
			RTL_MEMSET(data = option->data, 0, size = option->size);
			if (head.size < size) size = head.size;
			readFile(file, data, size);
			count++;
		}
	}
	return count;
}

/* returns 0 when there is no such file */
int readConfiguration(void)
{
	int file;

	if (fileExists("TCCONFIG.TC")) fullPath(configurationName, "TCCONFIG.TC");
	else STRING_APPEND(STRING_COPY(configurationName, systemPath), "TCCONFIG.TC");
	if (!fileExists(configurationName)) return 0;
	file = openDosFile(configurationName, 0);
	readOptions(file, environmentOptions);
	CLOSE_FILE(file);
	useStartupOptions();
	return 1;
}

/* The overlay manager's question for the stub of the caller's segment. 0: the caller is resident. 3.0 has no overlays of that kind. */
int far OVR_SEGMENT_TO_STUB(void)
{
	return 0;
}
