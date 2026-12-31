/* target: ovr131 */
/* tprof: ovr069 */
/* tdw: seg005_15B0 */
/* td286: seg029 */
/* td286 bc30: seg030 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr077 */
/* tdw bc30: seg006_1AEA */
/* tprofw bc30: seg008_0778 */
/* td bc30: ovr137 */
/* OPTIONS.C: the program's arguments, the source directories, the language of expressions, and names for two settings.
   Turbo Profiler has no language to choose; it has the setting "Accumulation" */
#include <dos.h>
#include "COMMANDS.H"
#include "ASK.H"
#include "SYMLOAD.H"
#include "EXPR.H"
#include "LOADPROG.H"
#include "CONFIG.H"
#include "HINTTEXT.H"
#include "TEXTS.H"

#ifndef PROFILER
#define HELP_CHOICES	BY_VERSION(156, 158)		/* numbers of help texts */
#define HELP_LANGUAGE	BY_VERSION(105, 108)

extern dialogItem languageItems[];

static char *integerFormats[] = { hexText, "Decimal", bothText };
static char *swappings[] = { "None", "Smart", "Always" };
static dialog languageDialog = { { 0, 0 }, { 34, 7 }, 1, 0, 0, 5, "Expression Language", languageItems };
dialogItem languageItems[] = {
	{ DI_TEXT, { 1, 0 }, { 20, 4 }, DF_HIDDEN | DF_STOP | DF_GROUP },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Source", 'S', { 0, 0 }, HELP_CHOICES, HT_CHOOSE_LANGUAGE },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, cText, 'C', { 0, 0 }, HELP_CHOICES, HT_CHOOSE_LANGUAGE },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, pascalText, 'P', { 0, 0 }, HELP_CHOICES, HT_CHOOSE_LANGUAGE },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, assemblerText, 'A', { 0, 0 }, HELP_CHOICES, HT_CHOOSE_LANGUAGE },
	{ DI_BUTTON, { 24, 1 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, BY_VERSION('k', 'K'), { 0, 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 24, 3 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0, 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 24, 5 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0, 0 }, HELP_LANGUAGE, HT_HELP },
	{ DI_END }
};
#define ITEM_CHOICES	1
#define ITEM_OK		5		/* counted like this in the handler, and from 1 in dialog.first */

/* the texts of two settings, made for a menu (inferred). Nothing here calls these two: "Display options" is a dialog */
char * far integerFormatSetting(void)
{
	return integerFormats[integerFormat];
}

char * far screenSwappingName(void)
{
	return swappings[(unsigned char)screenSwapping];
}
#else

int far toggleCollecting(void)		/* "Accumulation" */
{
	collectingOff = 1 - collectingOff;
	return 0;
}

char * far collectingSetting(void)
{
	return settingTexts[collectingOff];
}
#endif

/* add each of the directories in NAMES to those where the source is looked for. Blanks or semicolons stand between them */
void far pascal useSourceDirectories(char *names)
{
	char *p;

	for (p = names; *p; p++)
		if (*p == ';')
			*p = ' ';
	p = strtok(names, blankText);
	do {
		addSourceDirectory(p);
	} while ((p = strtok(0, blankText)) != 0);
}

/* "Path for source": the new directories take the place of the old ones */
int far askSourcePath(void)
{
	char *names;

#if defined(PROFILER) && defined(BC30)		/* match: the test is made with another register */
	if ((names = askMaybeEmpty(&headings[TITLE_SOURCE_PATH], sourcePath)) != 0) {
#else
	names = askMaybeEmpty(&headings[TITLE_SOURCE_PATH], sourcePath);
	if (names) {
#endif
		toCapitals(names);
		if (directoriesToSearch)
			disposeItems(directoriesToSearch);
		sourcePath[0] = 0;
		useSourceDirectories(names);
	}
	dispose(names);
	return 0;
}

#define LONGEST_ARGUMENTS 81		/* that are proposed */

/* "Arguments": what follows the first blank of the command line is the proposal, and the answer takes its place. The program gets
   them when it is loaded again */
void far askArguments(void)
{
	char line[128];
	char *arguments;
	char **command;
	char *p;

	command = commandLineAt();
	if (!hasProgramName())
		showMessage(&errors[NO_PROGRAM]);
	else {
		if ((p = strchr(*command, ' ')) != 0)
			p++;
		else
			p = noText;
		strcpy(line, p);
		line[LONGEST_ARGUMENTS] = 0;
#ifdef PROFILER		/* so the limit of 81 characters, which LINE has, does not count here */
		if ((arguments = askMaybeEmpty(&headings[TITLE_ARGUMENTS], p)) != 0) {
#else
		if ((arguments = askMaybeEmpty(&headings[TITLE_ARGUMENTS], line)) != 0) {
#endif
			p = *command;
			strcpy(line, p);
			if ((p = strchr(line, ' ')) != 0)
				p++;
			else {
				p = line;
				strcat(p, blankText);
				p = p + strlen(p);
			}
			strcpy(p, arguments);
			dispose(arguments);
			assignString(command, line);
#ifdef PROFILER
			if (hasProgramName() && askQuestion(&errors[RELOAD_NOW]) == 1)
#else
			if (askQuestion(&errors[RELOAD_NOW]) == 1)
#endif
				startAgain();
		}
	}
}

#ifndef PROFILER
/* there is no button for BASIC: only the four that the dialog has count */
int far buttonForChosenLanguage(void)
{
	return chosenLanguage == LANGUAGE_ASM ? 3 : (unsigned char)chosenLanguage;
}

/* the handler of the dialog "Expression Language" */
int far languageAnswer(dialog *d, int item, int event)
{
	switch (event) {
	case DE_PREPARE:
		d->first = (char)buttonForChosenLanguage() + 1;
		selectRadioButton(d, ITEM_CHOICES, buttonForChosenLanguage());
		return 1;
	case DE_DONE:
		if (item == ITEM_OK) {
			chosenLanguage = whichIsOn(d, ITEM_CHOICES);
			chosenLanguage = chosenLanguage == 3 ? LANGUAGE_ASM : chosenLanguage;
			followLanguage();
			programChanged();
		}
		break;
	}
	return 0;
}

int far selectExpressionLanguage(void)
{
	int answer;

	answer = runDialogBox(&languageDialog, (dialogHandler)languageAnswer, 0);
	updateScreen(1);
	return answer;
}
#endif
