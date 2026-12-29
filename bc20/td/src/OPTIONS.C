/* target: ovr131 */
/* tprof: ovr069 */
/* opts: -mm -O -d -Y -Z */
/* OPTIONS.C: the program's arguments, the source directories, the language of expressions, and names for two settings.
   Turbo Profiler has no language to choose; it has the setting "Accumulation" */
#include <dos.h>
#include "COMMANDS.H"
#include "ASK.H"
#include "SYMLOAD.H"
#include "EXPR.H"
#include "LOADPROG.H"
#include "CONFIG.H"
#include "TEXTS.H"

#ifndef PROFILER
extern dialogItem languageItems[];

static char *integerFormats[] = { hexText, "Decimal", bothText };
static char *swappings[] = { "None", "Smart", "Always" };
static dialog languageDialog = { { 0, 0 }, { 34, 7 }, 1, 0, 0, 5, "Expression Language", languageItems };
dialogItem languageItems[] = {
	{ DI_TEXT, { 1, 0 }, { 20, 4 }, 0x4C },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0xC, "Source", 'S', { 0, 0 }, 156, 148 },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, cText, 'C', { 0, 0 }, 156, 148 },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, pascalText, 'P', { 0, 0 }, 156, 148 },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, assemblerText, 'A', { 0, 0 }, 156, 148 },
	{ DI_BUTTON, { 24, 1 }, { 6, 0 }, 0x1E, okText, 'k', { 0, 0 }, 33, 226 },
	{ DI_BUTTON, { 24, 3 }, { 0, 0 }, 0x2C, cancelText, 0, { 0, 0 }, 34, 227 },
	{ DI_BUTTON, { 24, 5 }, { 6, 0 }, 0x80C, helpTitle, 0, { 0, 0 }, 105, 228 },
	{ DI_END }
};
#define ITEM_CHOICES	1
#define ITEM_OK		5		/* counted like this in the handler, and from 1 in dialog.first */

char * far integerFormatSetting(void)
{
	return integerFormats[integerFormat];
}

char * far screenSwappingName(void)
{
	return swappings[(unsigned char)screenSwapping];
}
#else
extern unsigned char collectingOff;
extern char *settingTexts[];		/* "Enabled", "Disabled" */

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

void far pascal useSourceDirectories(register char *names)
{
	register char *p;

	for (p = names; *p; p++)
		if (*p == ';')
			*p = ' ';
	p = strtok(names, blankText);
	do {
		addSourceDirectory(p);
	} while ((p = strtok(0, blankText)) != 0);
}

int far askSourcePath(void)
{
	register char *names;

	if ((names = askMaybeEmpty(&headings[TITLE_SOURCE_PATH], sourcePath)) != 0) {
		toCapitals(names);
		if (directoriesToSearch)
			disposeItems(directoriesToSearch);
		sourcePath[0] = 0;
		useSourceDirectories(names);
	}
	dispose(names);
	return 0;
}

void far askArguments(void)
{
	char *arguments;
	char line[128];
	register char **command;
	register char *p;

	command = commandLineAt();
	if (!hasProgramName())
		showMessage(&errors[NO_PROGRAM]);
	else {
		if ((p = strchr(*command, ' ')) != 0)
			p++;
		else
			p = noText;
		strcpy(line, p);
		line[81] = 0;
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

int far languageAnswer(register dialog *d, int item, register int event)
{
	switch (event) {
	case DE_PREPARE:
		d->first = (char)buttonForChosenLanguage() + 1;
		selectRadioButton(d, ITEM_CHOICES, buttonForChosenLanguage());
		return 1;
	case DE_DONE:
		if (item == ITEM_OK) {
			chosenLanguage = (chosenLanguage = whichIsOn(d, ITEM_CHOICES)) == 3 ? LANGUAGE_ASM : chosenLanguage;
			followLanguage();
			programChanged();
		}
	}
	return 0;
}

int far selectExpressionLanguage(void)
{
	register int answer;

	answer = runDialogBox(&languageDialog, (dialogHandler)languageAnswer, 0);
	updateScreen(1);
	return answer;
}
#endif
