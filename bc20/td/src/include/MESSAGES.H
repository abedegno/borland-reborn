/* MESSAGES.H: the messages: their tables (ERRTEXT.C, MSGTEXT.C), the numbers that have a name, and the boxes that show them (MSGBOX.C
   and YESNO.C) */
#ifndef MESSAGES_H
#define MESSAGES_H

#include "TDWNAMES.H"
#include "TD.H"

/* ---- the tables. Each message has a text and a help */
#ifdef NEAR_MESSAGES
extern message messages[];		/* the table of TDINST and TFINST, in ../../tdinst/src/INSTTEXT.C, with numbers of its own */
#define VALUE_RANGE		1
#else
/* bug (read, not run): in the installers this is their table, too, but CELLMEM.C and SCREENS.C use it with the numbers below. It has only 16
   messages, so NOT_ENOUGH_MEMORY and MODE_SWITCHED point into the texts behind it (read) */
extern message TEXT_FAR messages[];
#define VALUE_RANGE		BY_VERSION(32, 31)
#endif
extern message TEXT_FAR errors[];
extern message TEXT_FAR headings[];
extern message TEXT_FAR listTitles[];

/* ---- MSGBOX.C and YESNO.C. FORMAT and what follows are as for printf() */
void far showMessage(message TEXT_FAR *m, ...);
void far showWithoutBeep(message TEXT_FAR *m, ...);
int far askForKey(message TEXT_FAR *m, ...);		/* shows it until a key is pressed; the key, or 0 for Esc and buttons */
int far askQuestion(message TEXT_FAR *m, ...);	/* 1 for Yes */
void far pascal outOfRange(int least, int most, int help);	/* "Value must be between %d and %d" */
extern char asksForKey;					/* the message box waits for a key */
extern char boxShows;			/* the kind of the box that shows: BOX_, 0 for none */
#define BOX_PROMPT	1		/* inferred */
#define BOX_MESSAGE	2

/* ---- numbers in messages */
#define NO_HELP_FILE		4
#define NOT_ENOUGH_MEMORY	16
#define TOO_MANY_FILES		17
#define FILE_NOT_FOUND		18			/* messages: "Path or file not found" */
#define MAY_OVERWRITE		19			/* "Overwrite %s?" */
#define MODE_SWITCHED		20	/* "Video mode switched while flipping pages" */
#define BAD_CONFIGURATION	BY_VERSION(30, 29)	/* "Bad configuration file name" */
#define NO_WINDOWS_PROGRAM	BY_VERSION(33, 32)	/* messages: "You are not debugging a Windows program" */
#ifdef TDW
#define SYSREQ_DANGER		33	/* the one above is not there */
#else
#define SYSREQ_DANGER		34	/* "Ctrl-Alt-Sysreq interrupt, system crash possible, continue?" */
#endif
#define NO_PROGRAM_TO_RUN BY_VERSION(29, 28)		/* "No program loaded" */
#ifdef PROFILER
#define RELOAD_NOW	28
#else
#define RELOAD_NOW	BY_VERSION(40, 36)		/* "Reload program so arguments take effect?" */
#endif

/* ---- numbers in errors. EXPR.H has those of expressions, ERROR_, and ASSEMBLE.H those of instructions */
#define BAD_PASS_COUNT		BY_VERSION(21, 18)	/* "Invalid passcount entered" */
#define NO_SUCH_PATH		BY_VERSION(38, 34)	/* "Path not found" */
#define NOT_IN_MEMORY		BY_VERSION(44, 40)	/* "Operand must be memory location" */
#define NO_HARDWARE_DEBUGGING	BY_VERSION(81, 78)	/* "No hardware debugging available" */
#define NO_MORE_HARDWARE	BY_VERSION(82, 79)	/* "Can't set any more hardware breakpoints" */
#define NOT_IN_HARDWARE		BY_VERSION(83, 80)	/* "Can't set that sort of hardware breakpoint" */
#define NOT_A_GLOBAL_ONE	BY_VERSION(84, 81)	/* "Can't set hardware condition on this breakpoint" */
#define NOT_CHANGED	BY_VERSION(36, 32)		/* errors: "Cannot be changed" */
#define WHILE_RESIDENT	BY_VERSION(87, 84)		/* errors: "Can't do this when Turbo Debugger is resident" */
#ifdef PROFILER
#define NO_PROGRAM	14
#else
#define NO_PROGRAM	BY_VERSION(33, 31)	/* errors: "No program loaded" */
#endif
#define NO_PROGRAM_HERE	BY_VERSION(35, 31)	/* the same text, but another help */
#define NOT_RESIDENT		BY_VERSION(86, 83)	/* errors: "Can't go resident until user program terminates" */

/* ---- numbers in headings */
#ifdef PROFILER
#define TITLE_ARGUMENTS	8
#define TITLE_SOURCE_PATH BY_VERSION(16, 17)
#else
#define TITLE_ARGUMENTS	BY_VERSION(33, 32)		/* headings: "Enter command line arguments" */
#define TITLE_SOURCE_PATH BY_VERSION(34, 33)		/* "Enter source directory path" */
#endif
#define ENTER_RANGE	BY_VERSION(38, 37)
#define PICK_SYMBOL	BY_VERSION(40, 38)

/* ---- numbers in listTitles */
#define PICK_A_WINDOW	5
#define PICK_NAME	7		/* a name that completes what was typed */
#define PICK_MEMBER	8
#ifdef BC30
#define PICK_ADDRESS	10		/* of several with the same name or line */
#endif

#endif
