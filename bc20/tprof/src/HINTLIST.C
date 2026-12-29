/* tprof: ovr101 */
/* opts: -mm -O -d -Y -Z -zRHINTLIST_TEXT -zAOVRCODE -zTOVRCODE -zS */
/* HINTLIST.C: the texts for the last line of the screen, which explain the selected item of a menu or a dialog. The function is that
   of Turbo Debugger's HINTTEXT.C, which explains the switches: they put the texts into the segment of the code. The list is
   Turbo Profiler's own. HINTTEXT.H has the numbers, HT_. The spelling is Borland's */
#include "MEMORY.H"
#include "HELP.H"
#include "HINTTEXT.H"

/* a variable that HELP.H declares */
int topicLengths[HELP_TOPICS];

/* texts that are used more than once */
static char noText[] = "";
static char showRoutineSource[] = "Show source code for highlighted routine";
static char showRoutineArea[] = "Open area window positioned to highlighted routine";
static char showRoutineStatistics[] = "Open statistics window positioned to highlighted routine";
static char showRoutineCallers[] = "Show callers of highlighted routine";
static char noStackTracing[] = "Do not do any stack tracing for this area";
static char oneCallerKept[] = "Keep track of caller to this routine";
static char allCallersKept[] = "Keep track of all callers to this routine";
static char startEditor[] = "Start external editor to modify the file";

/* in the order of HT_ */
static char *hintTexts[] = {
	noText,										/* HT_NONE */
	showRoutineSource,								/* HT_CALLS_MODULE */
	showRoutineArea,								/* HT_CALLER_AREAS */
	showRoutineSource,								/* HT_CALLER_MODULE */
	showRoutineStatistics,								/* HT_CALLER_PROFILE */
	"Sort in order encounted while program running",				/* HT_CALLS_BY_TIME */
	"Sort in order of call frequency",						/* HT_CALLS_BY_COUNT */
	"Open a different view of highlighted routine",					/* HT_CALLS_INSPECT */
	"Set sort order for routine list",						/* HT_CALLS_SORT */
	"Add a new interrupt to list of watched interrupts",				/* HT_INTERRUPTS_ADD */
	"Set whether interrupt subfunctions are tracked",				/* HT_INTERRUPTS_SUBFUNCTIONS */
	"Select an interrupt from built-in list",					/* HT_INTERRUPTS_PICK */
	"Remove an interrupt from list of watched interrupts",				/* HT_INTERRUPTS_REMOVE */
	"Remove all interrupts from list of watched interrupts",			/* HT_INTERRUPTS_DELETE_ALL */
	"Display only time spent in the interrupt",					/* HT_INTERRUPTS_TIME */
	"Display only number of times an interrupt has been called",			/* HT_INTERRUPTS_CALLS */
	"Display both time spent and number of times an interrupt called",		/* HT_INTERRUPTS_BOTH */
	"Display time-ordered list of interrupts",					/* HT_INTERRUPTS_EVENTS */
	"Specify how interrupt statistics are displayed",				/* HT_INTERRUPTS_DISPLAY */
	"Toggle between displaying overlay load counts or time history",		/* HT_OVERLAYS_DISPLAY */
	"Show source code for highlighted overlay",					/* HT_OVERLAYS_INSPECT */
	showRoutineArea,								/* HT_ROUTINES_AREAS */
	showRoutineCallers,								/* HT_ROUTINES_CALLERS */
	showRoutineSource,								/* HT_ROUTINES_MODULE */
	showRoutineStatistics,								/* HT_ROUTINES_PROFILE */
	"Set which module's local symbols to show",					/* HT_LOCALS_LOCAL_MODULE */
	showRoutineArea,								/* HT_LOCALS_AREAS */
	showRoutineCallers,								/* HT_LOCALS_CALLERS */
	showRoutineSource,								/* HT_LOCALS_MODULE */
	showRoutineStatistics,								/* HT_LOCALS_PROFILE */
	"Show all accumulated statistics",						/* HT_PROFILE_ALL */
	"Show statistics for a single module",						/* HT_PROFILE_ONE_MODULE */
	"Remove statistics for highlighted area and rescale",				/* HT_PROFILE_CURRENT */
	"Set which statistics to display",						/* HT_PROFILE_STATISTICS */
	"Specify how statistics list is to be sorted",					/* HT_PROFILE_SORT */
	"Sort by time or count",							/* HT_PROFILE_BY_COUNT */
	"Specify how statistics are going to be displayed",				/* HT_PROFILE_DISPLAY */
	"Specify what subset of the complete statistics to display",			/* HT_PROFILE_FILTER */
	"Select method of sorting statistics for display",				/* HT_AREAS_SORT */
	"Remove this area from subsequent collection runs",				/* HT_PROFILE_REMOVE */
	"Show source code for highlighted area",					/* HT_PROFILE_MODULE */
	"Append to existing statistics print file",					/* HT_FILE_APPEND */
	"Overwrite contents of existing print file",					/* HT_FILE_OVERWRITE */
	"Cancel print to file, leave original file intact",				/* HT_FILE_CANCEL */
	noStackTracing,									/* HT_AREA_NO_CALLERS */
	oneCallerKept,									/* HT_AREA_ONE_CALLER */
	allCallersKept,									/* HT_AREA_ALL_CALLERS */
	"Set whether sub area times are added to this area",				/* HT_AREA_TIMING */
	"Sort areas alphabetically by name",						/* HT_AREAS_BY_NAME */
	"Sort areas by ascending address in program",					/* HT_AREAS_BY_ADDRESS */
	"Add new areas",								/* HT_AREAS_ADD */
	"Remove areas",									/* HT_AREAS_REMOVE */
	showRoutineSource,								/* HT_AREAS_INSPECT */
	"Specify what happens when this area is hit",					/* HT_AREA_OPERATION */
	"Add or delete all areas",							/* HT_AREAS_ALL */
	"Add or delete all areas in a module",						/* HT_AREAS_MODULE */
	"Add or delete a routine",							/* HT_AREAS_ROUTINE */
	"Add or remove all areas/routines",						/* HT_CHANGE_ALL */
	"Add or remove all modules that have source code",				/* HT_CHANGE_WITH_SOURCE */
	"Add or remove all routines in this module",					/* HT_CHANGE_IN_MODULE */
	"Add or remove all lines in this module",					/* HT_CHANGE_EVERY_LINE */
	"Add or remove all lines in the current routine",				/* HT_CHANGE_LINES_IN_ROUTINE */
	"Add or remove current routine",						/* HT_CHANGE_CURRENT_ROUTINE */
	"Add or remove area for current line cursor is on",				/* HT_CHANGE_THIS_LINE */
	"Set whether clock ticks are counted for calls from this area",			/* HT_MODULE_TIMING */
	"Display a line number in source file",						/* HT_MODULE_LINE */
	"Search for a text string",							/* HT_MODULE_SEARCH */
	"Search for next occurrence of a string",					/* HT_MODULE_NEXT */
	"Add one or more routines to areas list",					/* HT_MODULE_ADD */
	"Remove one or more routines from areas list",					/* HT_MODULE_REMOVE */
	"Specify what happens when this area is entered",				/* HT_MODULE_OPERATION */
	"Specify whether stack calling info will be collected",				/* HT_MODULE_CALLERS */
	"Load a new module",								/* HT_MODULE_MODULE */
	"Load a new file in a multi-file module",					/* HT_MODULE_FILE */
	startEditor,									/* HT_MODULE_EDIT */
	"Set to current program cs:ip location",					/* HT_DISASSEMBLY_ORIGIN */
	"Set new address for disassembly",						/* HT_DISASSEMBLY_GOTO */
	"Follow jump or call to destination",						/* HT_DISASSEMBLY_FOLLOW */
	"Return to previous displayed address",						/* HT_DISASSEMBLY_PREVIOUS */
	"Show source code for current location",					/* HT_DISASSEMBLY_SOURCE */
	"Cycle through disassembly display modes",					/* HT_DISASSEMBLY_MIXED */
	"Toggle collection of file activity",						/* HT_FILES_COLLECTION */
	"Toggle collected of detailed file activity information",			/* HT_FILES_DETAIL */
	"Select what to do when collection buffer is full",				/* HT_FILES_WHEN_FULL */
	"Show activity as a time-ordered histogram",					/* HT_FILES_GRAPH */
	"Show activity on a per-file basis",						/* HT_FILES_PER_FILE */
	"Sort activity by time of file operation",					/* HT_FILES_BY_START */
	"Sort activity by duration of file operation",					/* HT_FILES_BY_DURATION */
	"Specify how file activity information will be sorted",				/* HT_FILES_SORT */
	"Specify how file activity will be displayed",					/* HT_FILES_DISPLAY */
	"Set screen to 25 lines",							/* HT_SCREEN_25_LINES */
	"Set screen to 43/50 lines",							/* HT_SCREEN_43_LINES */
	"Create a new keystroke macro",							/* HT_MACRO_CREATE */
	"Stop recording a keystroke macro",						/* HT_MACRO_STOP */
	"Remove a keystroke macro",							/* HT_MACRO_REMOVE */
	"Remove all keystroke macros",							/* HT_MACRO_DELETE_ALL */
	"Specify number of characters to display from program variable names",		/* HT_NAME_WIDTH */
	"Set the display update mode",							/* HT_SCREEN_SWAPPING */
	"Set the number of screen lines",						/* HT_SCREEN_LINES */
	"Set the tab column width",							/* HT_TAB_SIZE */
	"Save all configuration information",						/* HT_SAVE_OPTIONS */
	"Save window layout only",							/* HT_SAVE_LAYOUT */
	"Save keystroke macros only",							/* HT_SAVE_MACROS */
	"Create or remove keystroke macros",						/* HT_OPTIONS_MACROS */
	"Set the appearance of the screen display",					/* HT_OPTIONS_DISPLAY */
	"Specify directories to search for source files",				/* HT_OPTIONS_PATH */
	"Set command line arguments for profiled program",				/* HT_RUN_ARGUMENTS */
	"Save the current configuration to disk",					/* HT_OPTIONS_SAVE */
	"Restore a configuration from disk",						/* HT_OPTIONS_RESTORE */
	"Open a module window",								/* HT_VIEW_MODULE */
	"Open a statistics window",							/* HT_VIEW_PROFILE */
	"Open a callers window",							/* HT_VIEW_CALLERS */
	"Open an overlay window",							/* HT_VIEW_OVERLAYS */
	"Open an interrupt window",							/* HT_VIEW_INTERRUPTS */
	"Open a file activity window",							/* HT_VIEW_FILES */
	"Open an areas window",								/* HT_VIEW_AREAS */
	"Open a routines window",							/* HT_VIEW_ROUTINES */
	"Open a disassembly window",							/* HT_VIEW_DISASSEMBLY */
	"Look at the screen of the program being profiled",				/* HT_USER_SCREEN */
	"Set program run count for cumulative statistics",				/* HT_RUN_COUNT */
	"Set clock speed in ticks per second",						/* HT_CLOCK_SPEED */
	"Set the maximum number of areas allowed",					/* HT_MOST_AREAS */
	"Set profiling mode to active/passive",						/* HT_PROFILE_MODE */
	"Specify whether calling information will be collected",			/* HT_COLLECT_CALLERS */
	"Specify whether file activity information will be collected",			/* HT_COLLECT_FILES */
	"Specify whether interrupt activity information will be collected",		/* HT_COLLECT_INTERRUPTS */
	"Specify whether overlay activity information will be collected",		/* HT_COLLECT_OVERLAYS */
	"Set the various profiling collection options",					/* HT_PROFILING_OPTIONS */
	"Toggle whether statistics are being collected",				/* HT_ACCUMULATION */
	"Clear all collected profiling statistics",					/* HT_DELETE_ALL */
	"Save the current profiling statistics to a disk file",				/* HT_STATISTICS_SAVE */
	"Restore the current profiling statistics from a disk file",			/* HT_STATISTICS_RESTORE */
	"Generate a statistics report for entire program",				/* HT_PRINT_STATISTICS */
	"Generate a statistics report for a single module",				/* HT_PRINT_MODULE */
	"Set options for printing a statistics report",					/* HT_PRINT_TO */
	"Specify whether reports will go to the printer or a file",			/* HT_PRINT_OPTIONS */
	"Specify whether reports will use graphics character",				/* HT_PRINT_GRAPHICS */
	"Specify the maximum number of columns in a report",				/* HT_PRINT_WIDTH */
	"Specify the number of lines in a report page",					/* HT_PRINT_HEIGHT */
	"Run the program and collect performance statistics",				/* HT_RUN_RUN */
	"Reload the program being profiled",						/* HT_RUN_RESET */
	"Load a new program to profile",						/* HT_FILE_OPEN */
	"Change to a new current directory",						/* HT_FILE_CHANGE_DIR */
	"Display information about program being profiled",				/* HT_FILE_GET_INFO */
	"Run the DOS command processor",						/* HT_FILE_DOS_SHELL */
	"Exit from Turbo Profiler",							/* HT_FILE_QUIT */
	"System menu",									/* HT_MENU_SYSTEM */
	"Display the copyright message",						/* HT_ABOUT */
	"Pick new current window from list",						/* HT_WINDOW_PICK */
	"Go to next window",								/* HT_WINDOW_NEXT */
	"Zoom or unzoom the current window",						/* HT_WINDOW_ZOOM */
	"Move to next pane in window",							/* HT_WINDOW_NEXT_PANE */
	"Move or change size of window",						/* HT_WINDOW_MOVE */
	"Iconize or restore the current window",					/* HT_WINDOW_ICONIZE */
	"Remove current window",							/* HT_WINDOW_CLOSE */
	"Restore last erased window",							/* HT_WINDOW_UNDO_CLOSE */
	"Restore standard window arrangement",						/* HT_DESKTOP_RESTORE */
	"Redisplay entire screen",							/* HT_DESKTOP_REPAINT */
	"File oriented functions",							/* HT_MENU_FILE */
	"Open a new window",								/* HT_MENU_VIEW */
	"Run the program being profiled",						/* HT_MENU_RUN */
	"Adjust collection of performance statistics",					/* HT_MENU_STATISTICS */
	"Generate reports to a file or printer",					/* HT_MENU_PRINT */
	"Manipulate windows and their contents",					/* HT_MENU_WINDOW */
	"Set display, macro, configuration options",					/* HT_MENU_OPTIONS */
	"Accept current settings and proceed",						/* HT_OK */
	"Cancel dialog box without changing settings",					/* HT_CANCEL */
	"Get help on this dialog",							/* HT_HELP */
	"Toggle whether statistics are collected for this interrupt",			/* HT_INTERRUPTS_COLLECTION */
	"Set how much routine caller tracking to perform",				/* HT_CALLERS_STACK */
	"Set which routines to set caller tracking for",				/* HT_CALLERS_AREAS */
	"Display a routine or code address",						/* HT_MODULE_GOTO */
	"Specify how file statistics will be displayed",				/* HT_FILES_KIND */
	"Set how much stack calling information to gather",				/* HT_AREA_CALLERS */
	"Set options controlling area behavior",					/* HT_AREAS_OPTIONS */
	"Enter file name for saved configuration",					/* HT_SAVE_NAME */
	"Enter item prompted for in dialog title",					/* HT_ENTER_ITEM */
	"Pick a new directory",								/* HT_PICK_DIRECTORY */
	"Enter a file name",								/* HT_ENTER_FILE */
	"Pick a file name",								/* HT_PICK_FILE */
	"Pick an item from the list",							/* HT_PICK_ITEM */
	"Get online help",								/* HT_MENU_HELP */
	"Show index for online help",							/* HT_HELP_INDEX */
	"Show previous online help screen",						/* HT_HELP_PREVIOUS */
	"How to use online help",							/* HT_HELP_ON_HELP */
	"Go to the highlighted window",							/* HT_WINDOW_GO */
	"Open a file window",								/* HT_VIEW_FILE */
	"Got to a line number in file",							/* HT_TEXT_LINE */
	"Search for a text string",							/* HT_TEXT_SEARCH */
	"Search for next occurrence of string",						/* HT_TEXT_NEXT */
	"Load a new file",								/* HT_TEXT_FILE */
	startEditor,									/* HT_TEXT_EDIT */
	"Open a coverage window",							/* HT_VIEW_COVERAGE */
	"Do coverage analysis on all modules",						/* HT_COVERAGE_ALL */
	"Clear coverage analysis spec list",						/* HT_COVERAGE_CLEAR */
	"Add a module to the coverage analysis spec list",				/* HT_COVERAGE_ADD */
	"Remove a module from the coverage analysis spec list",				/* HT_COVERAGE_REMOVE */
	"Delete this item from the coverage analysis spec list",			/* HT_COVERAGE_DELETE_ITEM */
	"View source code for this block"						/* HT_COVERAGE_INSPECT */
};

/* TO needs room for a whole line. Nothing here uses the DS that _loadds sets (inferred: a rule for all files with such
   data) */
void far _loadds hintText(char far *to, register int n)
{
	char * far *table = (char * far *)((void _seg *)_CS + (void near *)hintTexts);
	char far *text = (char far *)((void _seg *)_CS + (void near *)table[n]);
	register int length;

	farMemmove(to, text, length = farStrlen(text));
	to[length] = 0;
}
