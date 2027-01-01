/* target: ovr187 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 61 at 0000 */
/* HELPCMD.C: the help window: the commands that open it or change its page, and what other files want of it.  The help file is open
   only while a command runs; the page stays in memory */
#include "HELPPAGE.H"
#include "RTL.H"
#include "IDEWIN.H"
#include "SCREEN.H"
#include "KEYS.H"
#include "EDITOR.H"
#include "HELPFILE.H"
#include "HANDLES.H"
#include "CATCH.H"
#include "ENABLE.H"
#include "MENUS.H"
#include "IDEMAIN.H"
#include "EDBUFFER.H"
#include "IDETEXT.H"

#define MARKED_COLOURS	12		/* in the colours of the window: four for the marked block */

struct helpPage helpPage = { 0 };		/* that of the help window */
unsigned helpHistory = NO_HANDLE;

static int isHelpActive(void)
{
	return activeWindow != NO_WINDOW && OF(activeWindow, kind) == &windowKinds[HELP_WINDOW];
}

/* takes size and colours of the help window into helpPage */
static void fitPage(void)
{
	struct window near *window;
	char far *colours;

	window = topOfKind(HELP_WINDOW);
	helpPage.window = window;
	helpPage.width = windowWidth(window);
	helpPage.height = windowLines(window);
	colours = farAddress(OF(window, kind)->colours);
	RTL_MEMMOVE(helpPage.colours, colours + SELECTED_COLOUR, HELP_COLOURS);
	RTL_MEMMOVE(helpPage.colours + HELP_COLOURS, colours + MARKED_COLOURS, HELP_COLOURS);
}

int chooseHelp(int command)
{
	int result = -1, search = 0, oldMode = noMemoryMode;

	if (!openHelpFile(0)) {
		struct window near *window;

		window = topOfKind(HELP_WINDOW);
		if (window != NO_WINDOW) {
			closeAndQuiet(window, 0);
			command = DONE;		/* it was perhaps to be RESULT: nothing reads COMMAND after this */
		}
	} else {
		noMemoryMode = 1;
		if (CATCH_ERROR()) {
			catchDepth--;
			noMemoryMode = oldMode;
			helpPage.flags = 0;
			if (isHelpActive()) closeAndQuiet(activeWindow, 0);
		} else {
			if (helpHistory == NO_HANDLE) helpHistory = allocHistory(HISTORY_SIZE);
			switch (command) {
			case HELP_AGAIN:
				readHelpPage(&helpPage, helpHistory);
				break;
			case HELP_ACTIVE:
				if (!(helpPage.flags & HP_LOADED)) goToTopic(&helpPage, helpHistory, CONTENTS_TOPIC);
				break;
			case HELP_BY_NUMBER:
				goToTopic(&helpPage, helpHistory, helpNumber);
				break;
			case HELP_PREVIOUS:
				if (isHelpActive()) {
					previousTopic(&helpPage, helpHistory);
					break;
				}
				if (helpPage.flags & HP_LOADED) break;
				goToTopic(&helpPage, helpHistory, CONTENTS_TOPIC);
				break;
			case HELP_INDEX:
				goToTopic(&helpPage, helpHistory, INDEX_TOPIC);
				break;
			case HELP_ON_WORD: {
				unsigned topic;

				topic = 0;
#ifdef TC101
				if (OF(activeWindow, kind) == &windowKinds[EDITOR_WINDOW]) {
#else
				if (activeWindow != NO_WINDOW && OF(activeWindow, kind) == &windowKinds[EDITOR_WINDOW]) {
#endif
					wordInText(EDITED_WINDOW, helpWord, helpWordLetters, sizeof(helpWord));
					if ((topic = findInIndex(helpWord)) == 0) {
						topic = INDEX_TOPIC;
						search = 1;
					}
				} else if (isHelpActive() && helpPage.flags & HP_LOADED) {
					pickWord(&helpPage, helpWord, sizeof(helpWord) - 1);
					if ((topic = findInIndex(helpWord)) == 0) {
						topic = INDEX_TOPIC;
						search = 1;
					}
				} else
					topic = INDEX_TOPIC;
				goToTopic(&helpPage, helpHistory, topic);
				break;
			}
			case HELP_CONTENTS:
				goToTopic(&helpPage, helpHistory, CONTENTS_TOPIC);
				break;
			case HELP_ABOUT_HELP:
				goToTopic(&helpPage, helpHistory, HELP_ON_HELP);
				break;
			default:
				goto done;
			}
			if (kindIsOpen(HELP_WINDOW)) putWindowOnTop(topOfKind(HELP_WINDOW));
			else {
				makeNewWindow(HELP_WINDOW);
				showPage(1);
			}
			fitPage();
			if (command != HELP_AGAIN) {
				statusText = helpStatus;
				result = useHelp(&helpPage, helpHistory, 0, -1, search);
				enableCommands(1L << CB_COPY_EXAMPLE, !helpPage.hasExample);
				enableCommands(1L << CB_COPY, helpPage.markTop == helpPage.markBottom && helpPage.markLeft == helpPage.markRight);
			} else
				drawHelpText(&helpPage);
done:
			catchDepth--;
			noMemoryMode = oldMode;
		}
		closeHelpFile();
	}
	return result;
}

void drawHelp(struct window near *window)
{
	int oldMode = noMemoryMode;

	noMemoryMode = 1;
	if (!CATCH_ERROR() && helpPage.flags & HP_LOADED) {
		fitPage();
		drawHelpText(&helpPage);
	}
	catchDepth--;
	noMemoryMode = oldMode;
}

void copyHelpText(void)
{
	int oldMode = noMemoryMode;

	noMemoryMode = 1;
	if (!CATCH_ERROR() && helpPage.flags & HP_LOADED) {
		fitPage();
		copyMarkedText(&helpPage);
	}
	catchDepth--;
	noMemoryMode = oldMode;
}

void copyHelpExample(void)
{
	int oldMode = noMemoryMode;

	noMemoryMode = 1;
	if (!CATCH_ERROR() && helpPage.flags & HP_LOADED && helpPage.hasExample) {
		fitPage();
		copyExample(&helpPage);
	}
	catchDepth--;
	noMemoryMode = oldMode;
}

/* what the desktop file keeps of the help window; 0 is nothing */
int helpPlace(char far **at, int *size)
{
	int loaded = 0, oldMode = noMemoryMode;

	noMemoryMode = 1;
	if (CATCH_ERROR()) loaded = 0;
	else if ((loaded = helpPage.flags & HP_LOADED) != 0) {
		noteWidth(&helpPage);
		*at = (char far *)&helpPage.at;
		*size = sizeof(struct helpPlace);
	}
	catchDepth--;
	noMemoryMode = oldMode;
	return loaded;
}

void reopenHelp(char far *at, int size)
{
	int oldMode = noMemoryMode;

	noMemoryMode = 1;
	if (!CATCH_ERROR() && size == sizeof(struct helpPlace)) {
		if (helpPage.flags & HP_LOADED) freePage(&helpPage);
		RTL_MEMMOVE(&helpPage.at, farAddress(at), sizeof(struct helpPlace));
		chooseHelp(HELP_AGAIN);
	}
	catchDepth--;
	noMemoryMode = oldMode;
}
