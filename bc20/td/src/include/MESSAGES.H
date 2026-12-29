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
#define VALUE_RANGE		32
#endif
extern message TEXT_FAR errors[];
extern message TEXT_FAR headings[];
extern message TEXT_FAR listTitles[];

/* ---- MSGBOX.C and YESNO.C. FORMAT and what follows are as for printf() */
int far askForKey(message TEXT_FAR *m, ...);		/* shows it until a key is pressed; the key, or 0 for Esc and buttons */
void far pascal outOfRange(int least, int most, int help);	/* "Value must be between %d and %d" */
void far showWithoutBeep(message TEXT_FAR *m, ...);
int far askQuestion(message TEXT_FAR *m, ...);	/* 1 for Yes */
void far showMessage(message TEXT_FAR *m, ...);
extern char asksForKey;					/* the message box waits for a key */
extern char errorBoxRuns;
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
#define BAD_CONFIGURATION	30	/* "Bad configuration file name" */
#define NO_WINDOWS_PROGRAM	33	/* messages: "You are not debugging a Windows program" */
#ifdef TDW
#define SYSREQ_DANGER		33	/* the one above is not there */
#else
#define SYSREQ_DANGER		34	/* "Ctrl-Alt-Sysreq interrupt, system crash possible, continue?" */
#endif
#define NO_PROGRAM_TO_RUN 29		/* "No program loaded" */
#ifdef PROFILER
#define RELOAD_NOW	28
#else
#define RELOAD_NOW	40		/* "Reload program so arguments take effect?" */
#endif

/* ---- numbers in errors. EXPR.H has those of expressions, ERROR_, and ASSEMBLE.H those of instructions */
#define BAD_PASS_COUNT		21	/* "Invalid passcount entered" */
#define NO_SUCH_PATH		38	/* "Path not found" */
#define NOT_IN_MEMORY		44	/* "Operand must be memory location" */
#define NO_HARDWARE_DEBUGGING	81	/* "No hardware debugging available" */
#define NO_MORE_HARDWARE	82	/* "Can't set any more hardware breakpoints" */
#define NOT_IN_HARDWARE		83	/* "Can't set that sort of hardware breakpoint" */
#define NOT_A_GLOBAL_ONE	84	/* "Can't set hardware condition on this breakpoint" */
#define NOT_CHANGED	36		/* errors: "Cannot be changed" */
#define WHILE_RESIDENT	87		/* errors: "Can't do this when Turbo Debugger is resident" */
#ifdef PROFILER
#define NO_PROGRAM	14
#else
#define NO_PROGRAM	33		/* errors: "No program loaded" */
#endif
#define NO_PROGRAM_HERE	35	/* the same text, but another help */
#define NOT_RESIDENT		86	/* errors: "Can't go resident until user program terminates" */

/* ---- numbers in headings */
#ifdef PROFILER
#define TITLE_ARGUMENTS	8
#define TITLE_SOURCE_PATH 16
#else
#define TITLE_ARGUMENTS	33		/* headings: "Enter command line arguments" */
#define TITLE_SOURCE_PATH 34		/* "Enter source directory path" */
#endif
#define ENTER_RANGE	38
#define PICK_SYMBOL	40

/* ---- numbers in listTitles */
#define PICK_A_WINDOW	5
#define PICK_NAME	7		/* a name that completes what was typed */
#define PICK_MEMBER	8

#endif
