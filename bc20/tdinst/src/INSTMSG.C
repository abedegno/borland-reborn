/* data: DS:1F50 */
/* opts: -mm -O -d -Z */
/* INSTMSG.C: the messages of the installers. MESSAGES.H tells about the numbers that the shared files use, INSTALL.H has those of their own files.
   Those without a name were questions of an older installer, in the place of which there are dialogs now (inferred) */
#define NEAR_MESSAGES
#include "MESSAGES.H"

message messages[] = {
	{ "Not enough memory for selected operation", 0 },
	{ "Value must be between %d and %d", 0 },		/* VALUE_RANGE */
	{ "Configuration not saved. Quit?", 0 },		/* ASK_LEAVE */
#ifdef PROFILER
#ifdef BC30
	{ "Can't find Turbo Profiler EXE file, configuration not saved", 0 },		/* NO_EXE_FILE */
#else
	{ "Can't find TPROF.EXE, configuration not saved", 0 },		/* NO_EXE_FILE */
#endif
#else
	{ "Can't find Turbo Debugger EXE file, configuration not saved", 0 },		/* NO_EXE_FILE */
#endif
#ifdef BC30
	{ "Error saving configuration", 0 },		/* NOT_SAVED */
#endif
	{ "Press key for background character", 0 },		/* PRESS_PATTERN */
	{ "Enter tab column spacing", 0 },
	{ "Press key combination for program interrupt, ESC to cancel", 0 },		/* PRESS_INTERRUPT */
	{ "Enter number of command line history items", 0 },
	{ "Enter source directory list", 0 },
	{ "Enter the turbo directory", 0 },
	{ "Enter editor startup command line", 0 },
	{ "Enter new log list length", 0 },
	{ "Enter maximum height of tiled watch window", 0 },
	{ "Enter file to use for window layout", 0 },
	{ "Enter swap size in kbytes (0 to swap all)", 0 },
	{ "Enter configuration file name", 0 },		/* ENTER_FILE_NAME */
};
