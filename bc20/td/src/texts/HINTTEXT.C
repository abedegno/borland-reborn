/* target: ovr104 */
/* tdw: seg024_1AA4 */
/* tdw data: seg046 */
/* tdw opts: -mm -2 -O -d -Z -v -zRHINTTEXT_DATA -zTHINTDATA -zS */
/* td286: seg089_0008 */
/* td286 part: 0008-22C1 */
/* td286 bc30: seg093_0008 */
/* td286 bc30 part: 0008-273D */
/* td286 opts: -zRHINTTEXT_TEXT -zTCODE -zS */
/* opts: -mm -O -d -Y -Z -zRHINTTEXT_TEXT -zAOVRCODE -zTOVRCODE -zS */
/* tdw bc30: seg031_0BA1 */
/* tdw bc30 data: seg121 seg123 */
/* tdw bc30 opts: -mm -2 -O -d -Z -v -zRHINTTEXT_DATA -zTHINTDATA -zS -zFHELPDATA */
/* td bc30: ovr108 */
/* HINTTEXT.C: the texts for the last line of the screen, which explain the selected item of a menu or a dialog.
   The switches put the initialised data into the segment of the code, and into no group, so that the texts are only in
   memory when the overlay is: -zR and -zT give the name and the class of the segment for data, and -zS without a name
   takes it out of DGROUP. Tables in the DGROUP would have cost 10 KB of it. An address of a text is then an offset in this
   segment. HINTTEXT.H has the numbers, HT_.
   Turbo Debugger for Windows has no overlays: its switches make a data segment of its own of them (segment 46 of the program),
   and hintText() loads DS with it. The names of that segment and of its class are ours; the class is one that the start-up module
   does not name, which puts the segment behind DGROUP */
#include <dos.h>
#include "MEMORY.H"
#include "HINTTEXT.H"
#include "TEXTS.H"

/* variables that the headers declare */
#ifdef BC30
#ifdef TDW
int far topicLengths[700];		/* HELP_TOPICS. The class that -zF gives makes it the last segment of the program; its name is ours */
#else
int topicLengths[700];
#endif
#else
int topicLengths[646];			/* HELP_TOPICS. HELP.H, which calls it far, is not read here: in Turbo Debugger for
						   Windows it lies in DGROUP, as a near variable does */
#endif

/* texts that are used more than once */
static char startEditor[] = "Start external editor or modify file directly";
static char cycleSettings[] = "Cycle through the available settings";
static char followWord[] = "Use word at cursor as new offset to display";
static char previousAddress[] = "Return to previous address displayed";
static char sourceOfContext[] = "Show the source code or instructions for the highlighted context";
static char openHierarchyWindow[] = "Open hierarchy window positioned to current object type";
static char toggleInherited[] = "Toggle whether inherited object members are shown";
static char inspectType[] = "Open a type inspector for the highlighted type";
static char addVariable[] = "Add variable under cursor to watches window";
static char inspectVariable[] = "Open an inspector for the highlighted variable";
static char changeVariable[] = "Change the value of the highlighted variable";
static char noText[] = "";

/* in the order of HT_ */
static char *hintTexts[] = {
	noText,										/* HT_NONE */
	"Set new value for variable",							/* HT_NEW_VALUE */
	"Evaluate expression",								/* HT_EVALUATE */
	"Enter new value",								/* HT_ENTER_VALUE */
	"Enter expression to evaluate",							/* HT_ENTER_EXPRESSION */
	"Result of evaluating expression",						/* HT_RESULT */
	"Pick a new directory",								/* HT_PICK_DIRECTORY */
	"Enter a file name",								/* HT_ENTER_FILE */
	"Pick a file name",								/* HT_PICK_FILE */
	"Open an inspector for variable under cursor",					/* HT_MODULE_INSPECT */
	addVariable,									/* HT_MODULE_WATCH */
	"Load a new module",								/* HT_MODULE_MODULE */
	"Load a new file in a multi-file module",					/* HT_MODULE_FILE */
	"Return to the position before the current position in a module",		/* HT_MODULE_PREVIOUS */
	"Display a line number in source file",						/* HT_MODULE_LINE */
	"Search for a text string",							/* HT_MODULE_SEARCH */
	"Search for next occurrence of a string",					/* HT_MODULE_NEXT */
	"Position to current program location",						/* HT_MODULE_ORIGIN */
	"Display a routine or code address",						/* HT_MODULE_GOTO */
	startEditor,									/* HT_MODULE_EDIT */
	"Display a line number or offset into file",					/* HT_FILE_GOTO */
	"Search for a text string or list of bytes",					/* HT_FILE_SEARCH */
	"Search for next occurrence of string or bytes",				/* HT_FILE_NEXT */
	"Toggle between hex or ASCII display",						/* HT_FILE_DISPLAY_AS */
	"Load a new file",								/* HT_FILE_FILE */
	startEditor,									/* HT_FILE_EDIT */
	"Specify disk file name to log to",						/* HT_LOG_OPEN */
	"Stop logging to a disk file",							/* HT_LOG_CLOSE */
	"Toggle logging enabled/disabled",						/* HT_LOG_LOGGING */
	"Add a comment to the end of the log",						/* HT_LOG_COMMENT */
	"Clear the log window",								/* HT_LOG_ERASE */
	"Zero the highlighted register",						/* HT_FPU_ZERO */
	"Set highlighted register to empty status",					/* HT_FPU_EMPTY */
	"Change the value of the highlighted register",					/* HT_FPU_CHANGE */
	cycleSettings,									/* HT_FPU_CONTROL */
	cycleSettings,									/* HT_FPU_STATUS */
	"Set starting array index and number of items to display",			/* HT_INSPECT_RANGE */
	"Change the value of the highlighted item",					/* HT_INSPECT_CHANGE */
	"Toggle whether methods are shown",						/* HT_INSPECT_METHODS */
	toggleInherited,								/* HT_INSPECT_INHERITED */
	openHierarchyWindow,								/* HT_INSPECT_HIERARCHY */
	"Open a new inspector for the highlighted item",				/* HT_INSPECT_INSPECT */
	"Replace inspector contents with highlighted item",				/* HT_INSPECT_DESCEND */
	"Specify a new data item to inspect",						/* HT_INSPECT_NEW */
	"Cast the inspected item to a new type",					/* HT_INSPECT_CAST */
	"Add a new variable or expression",						/* HT_WATCH_WATCH */
	"Edit the highlighted watch expression",					/* HT_WATCH_EDIT */
	"Remove the highlighted watch expression",					/* HT_WATCH_REMOVE */
	"Remove all watch expressions",							/* HT_WATCH_DELETE_ALL */
	"Open an inspector for the highlighted expression",				/* HT_WATCH_INSPECT */
	"Change the value of the highlighted data item",				/* HT_WATCH_CHANGE */
	"Enter address for breakpoint",							/* HT_BREAK_ADDRESS */
	"Set action performed when breakpoint encountered",				/* HT_BREAK_ACTION */
	"Set condition that causes breakpoint to occur",				/* HT_BREAK_CONDITION */
	"Enter expression to execute when breakpoint encountered",			/* HT_BREAK_EXECUTE */
	"Enter conditional expression to qualify breakpoint",				/* HT_BREAK_EXPRESSION */
	"Set pass count for highlighted breakpoint",					/* HT_BREAK_PASS_COUNT */
	"Set the hardware debugger conditions for breakpoint",				/* HT_BREAK_HARDWARE */
	"Set the conditions and actions for a breakpoint",				/* HT_BREAK_OPTIONS */
	"Set the conditions for a hardware breakpoint",					/* HT_HARDWARE_OPTIONS */
	"Set the type of bus cycle to match",						/* HT_HARDWARE_CYCLE */
	"Set the type of addresses to match",						/* HT_HARDWARE_ADDRESS_MATCH */
	"Set the type of data values to match",						/* HT_HARDWARE_DATA_MATCH */
	"Set the address or range of addresses that trigger hardware breakpoint",	/* HT_HARDWARE_ADDRESS */
	"Set the data value or range of values that trigger hardware breakpoint",	/* HT_HARDWARE_DATA */
	"Toggle whether this breakpoint is enabled/disabled",				/* HT_BREAK_DISABLED */
	"Add a new breakpoint",								/* HT_BREAK_ADD */
	"Add a new global breakpoint",							/* HT_BREAK_ADD_GLOBAL */
	"Remove the highlighted breakpoint",						/* HT_BREAK_REMOVE */
	"Remove all the breakpoints",							/* HT_BREAK_DELETE_ALL */
	"Look at source code or instructions for highlighted breakpoint",		/* HT_BREAK_INSPECT */
	"Increment the highlighted register",						/* HT_REGISTER_INCREMENT */
	"Decrement the highlighted register",						/* HT_REGISTER_DECREMENT */
	"Set the highlighted register to zero",						/* HT_REGISTER_ZERO */
	"Change the value of the highlighted register",					/* HT_REGISTER_CHANGE */
	"Toggle whether 32-bit registers are shown",					/* HT_REGISTER_32_BIT */
	"Input value from a byte I/O location",						/* HT_IO_IN_BYTE */
	"Output value to a byte I/O location",						/* HT_IO_OUT_BYTE */
	"Input value from a word I/O location",						/* HT_IO_READ_WORD */
	"Output value to a word I/O location",						/* HT_IO_WRITE_WORD */
	"Set new address for disassembly",						/* HT_CODE_GOTO */
	"Set to current program cs:ip location",					/* HT_CODE_ORIGIN */
	"Follow jump or call to destination",						/* HT_CODE_FOLLOW */
	"Show where current routine called from",					/* HT_CODE_CALLER */
	"Return to previous displayed address",						/* HT_CODE_PREVIOUS */
	"Search for a byte sequence or instruction",					/* HT_CODE_SEARCH */
	"Show source code for current location",					/* HT_CODE_VIEW_SOURCE */
	"Cycle through disassembly display modes",					/* HT_CODE_MIXED */
	"Set the cs:ip to the current location",					/* HT_CODE_NEW_CS_IP */
	"Assemble a new instruction at the current location",				/* HT_CODE_ASSEMBLE */
	"Read or write from/to I/O port",						/* HT_CODE_IO */
	"Clear a block of memory",							/* HT_BLOCK_CLEAR */
	"Copy a block of memory to a new address",					/* HT_BLOCK_MOVE */
	"Set a block of memory to a value",						/* HT_BLOCK_SET */
	"Read from a disk file to a memory block",					/* HT_BLOCK_READ */
	"Write from a memory block to a disk file",					/* HT_BLOCK_WRITE */
	"Display data as single bytes",							/* HT_AS_BYTES */
	"Display data as words",							/* HT_AS_WORDS */
	"Display data as double words",							/* HT_AS_LONGS */
	"Display data as composite numbers",						/* HT_AS_COMP */
	"Display data as single precision (4-byte) floating point",			/* HT_AS_FLOAT */
	"Display data in Turbo Pascal real format",					/* HT_AS_REAL */
	"Display data as double precision (8-byte) floating point",			/* HT_AS_DOUBLE */
	"Display data as long double precision (10-byte) floating point",		/* HT_AS_EXTENDED */
	"Set new address for data display",						/* HT_DATA_GOTO */
	"Search for a sequence of bytes",						/* HT_DATA_SEARCH */
	"Search for next instance of byte sequence",					/* HT_DATA_NEXT */
	"Change the byte(s) at the cursor location",					/* HT_DATA_CHANGE */
	"Use data at cursor as new address for code or data display",			/* HT_DATA_FOLLOW */
	previousAddress,								/* HT_DATA_PREVIOUS */
	"Set the data display format",							/* HT_DATA_DISPLAY_AS */
	"Manipulate a block of data",							/* HT_DATA_BLOCK */
	"Set a new stack display address",						/* HT_STACK_GOTO */
	"Show the stack at the current ss:sp",						/* HT_STACK_ORIGIN */
	followWord,									/* HT_STACK_FOLLOW */
	previousAddress,								/* HT_STACK_PREVIOUS */
	"Change the contents of the current stack word",				/* HT_STACK_CHANGE */
	"Toggle the state of the current CPU flag",					/* HT_FLAG_TOGGLE */
	sourceOfContext,								/* HT_CALLS_INSPECT */
	"Trace backwards to the highlighted context",					/* HT_HISTORY_REVERSE */
	"Toggle full backtrace mode",							/* HT_HISTORY_FULL */
	sourceOfContext,								/* HT_HISTORY_INSPECT */
	"Restore to highlighted state by replaying keystrokes",				/* HT_HISTORY_REPLAY */
	"Open an inspector for the currently highlighted item",				/* HT_OBJECT_INSPECT */
	openHierarchyWindow,								/* HT_OBJECT_HIERARCHY */
	toggleInherited,								/* HT_OBJECT_INHERITED */
	inspectType,									/* HT_CLASSES_INSPECT */
	"Switch to the tree display, positioning to the highlighted type",		/* HT_CLASSES_TREE */
	inspectType,									/* HT_TREE_INSPECT */
	"Toggle class parents display on or off",					/* HT_TREE_PARENTS */
	inspectType,									/* HT_PARENTS_INSPECT */
	"Show the source code or instructions for the highlighted routine",		/* HT_CALLS_SOURCE */
	"Show the local variables for the highlighted routine",				/* HT_CALLS_LOCALS */
	inspectVariable,								/* HT_GLOBALS_INSPECT */
	changeVariable,									/* HT_GLOBALS_CHANGE */
	inspectVariable,								/* HT_LOCALS_INSPECT */
	changeVariable,									/* HT_LOCALS_CHANGE */
	"Go to next window",								/* HT_WINDOW_NEXT */
	"Zoom or unzoom the current window",						/* HT_WINDOW_ZOOM */
	"Pick new current window from list",						/* HT_WINDOW_PICK */
	"Move to next pane in window",							/* HT_WINDOW_NEXT_PANE */
	"Move or change size of window",						/* HT_WINDOW_MOVE */
	"Remove current window",							/* HT_WINDOW_CLOSE */
	"Iconize or restore the current window",					/* HT_WINDOW_ICONIZE */
	"Restore last erased window",							/* HT_WINDOW_UNDO_CLOSE */
	"Copy current window to log",							/* HT_WINDOW_DUMP */
	"Restore standard window arrangement",						/* HT_DESKTOP_RESTORE */
	"Redisplay entire screen",							/* HT_DESKTOP_REPAINT */
	"Select the expression syntax",							/* HT_CHOOSE_LANGUAGE */
	"Create a new keystroke macro",							/* HT_MACRO_CREATE */
	"Stop recording a keystroke macro",						/* HT_MACRO_STOP */
	"Remove a keystroke macro",							/* HT_MACRO_REMOVE */
	"Remove all keystroke macros",							/* HT_MACRO_DELETE_ALL */
	"Set the number of screen lines",						/* HT_SCREEN_LINES */
	"Set the integer display format",						/* HT_INTEGER_FORMAT */
	"Set the display update mode",							/* HT_SCREEN_SWAPPING */
	"Set the tab column width",							/* HT_TAB_SIZE */
	"Save all configuration information",						/* HT_SAVE_OPTIONS */
	"Save window layout only",							/* HT_SAVE_LAYOUT */
	"Save keystroke macros only",							/* HT_SAVE_MACROS */
	"Set the expression language",							/* HT_OPTIONS_LANGUAGE */
	"Create or remove keystroke macros",						/* HT_OPTIONS_MACROS */
	"Set the appearance of the screen display",					/* HT_OPTIONS_DISPLAY */
	"Specify directories to search for source files",				/* HT_OPTIONS_PATH */
	"Set command line arguments for debugged program",				/* HT_RUN_ARGUMENTS */
	"Save the current configuration to disk",					/* HT_OPTIONS_SAVE */
	"Restore a configuration from disk",						/* HT_OPTIONS_RESTORE */
	"Toggle breakpoint at current location",					/* HT_BREAK_TOGGLE */
	"Set breakpoint at specified address",						/* HT_BREAK_AT */
	"Set breakpoint on changed memory area",					/* HT_BREAK_CHANGED */
	"Set breakpoint on expression becoming true",					/* HT_BREAK_TRUE */
	"Remove all breakpoints",							/* HT_BREAKPOINTS_DELETE_ALL */
	"Open inspector on specified variable or expression",				/* HT_DATA_INSPECT */
	"Evaluate and display value of expression",					/* HT_DATA_EVALUATE */
	"Add a new expression to watches window",					/* HT_DATA_WATCH */
	"Show value about to be returned from a routine",				/* HT_DATA_RETURN_VALUE */
	"Run program at full speed",							/* HT_RUN_RUN */
	"Reload program from disk",							/* HT_RUN_RESET */
	"Run to current location",							/* HT_RUN_TO_CURSOR */
	"Execute a single source line or instruction",					/* HT_RUN_TRACE */
	"Execute a source line or instruction, skipping calls",				/* HT_RUN_STEP */
	"Run to a specified location",							/* HT_RUN_EXECUTE_TO */
	"Run until current routine returns to its caller",				/* HT_RUN_UNTIL_RETURN */
	"Trace source lines or instructions continuously",				/* HT_RUN_ANIMATE */
	"Undo last traced instruction or source line",					/* HT_RUN_BACK */
	"Trace a single machine instruction",						/* HT_RUN_INSTRUCTION */
	"Load a new program to debug",							/* HT_FILE_OPEN */
	"Change to a new current directory",						/* HT_FILE_CHANGE_DIR */
	"Display information about program being debugged",				/* HT_FILE_GET_INFO */
	"Run the DOS command processor",						/* HT_FILE_DOS_SHELL */
	"Exit from Turbo Debugger",							/* HT_FILE_QUIT */
	"Make Turbo Debugger terminate and stay resident",				/* HT_FILE_RESIDENT */
	"Open another module window",							/* HT_ANOTHER_MODULE */
	"Open another dump window",							/* HT_ANOTHER_DUMP */
	"Open another file window",							/* HT_ANOTHER_FILE */
#ifdef BC30
	"Open a breakpoints window",							/* HT_VIEW_BREAKPOINTS */
#else
	"Open a breakpoint window",							/* HT_VIEW_BREAKPOINTS */
#endif
	"Open a stack window",								/* HT_VIEW_STACK */
	"Open a log window",								/* HT_VIEW_LOG */
	"Open a watches window",							/* HT_VIEW_WATCHES */
	"Open a variables window",							/* HT_VIEW_VARIABLES */
	"Open a module window",								/* HT_VIEW_MODULE */
	"Open a file window",								/* HT_VIEW_FILE */
	"Open a CPU window",								/* HT_VIEW_CPU */
	"Open a dump window",								/* HT_VIEW_DUMP */
	"Open a CPU registers window",							/* HT_VIEW_REGISTERS */
	"Open a numeric processor (80x87) window",					/* HT_VIEW_NUMERIC */
	"Open an execution history window",						/* HT_VIEW_HISTORY */
	"Open a class hierarchy window",						/* HT_VIEW_HIERARCHY */
	"Look at the screen of the program being debugged",				/* HT_USER_SCREEN */
	"Open a new instance of a window",						/* HT_VIEW_ANOTHER */
	"File oriented functions",							/* HT_MENU_FILE */
	"Open a new window",								/* HT_MENU_VIEW */
	"Run the program being debugged",						/* HT_MENU_RUN */
	"Set and clear breakpoints",							/* HT_MENU_BREAKPOINTS */
	"Evaluate, inspect and watch expressions",					/* HT_MENU_DATA */
	"Manipulate windows and their contents",					/* HT_MENU_WINDOW */
	"Set display, macro, configuration options",					/* HT_MENU_OPTIONS */
#if defined(BC30) && !defined(TD286)
	"Specify a new selector value to display",					/* HT_SELECTOR_VALUE */
	"Examine code or data in segment",						/* HT_SELECTOR_EXAMINE */
#endif
	"Load a new symbol table",							/* HT_FILE_SYMBOL_LOAD */
	"Specify a new segment base for a symbol table",				/* HT_FILE_RELOCATE */
	"Set code pane to near address at cursor",					/* HT_CODE_FROM_NEAR */
	"Set code pane to far address at cursor",					/* HT_CODE_FROM_FAR */
	"Set data pane to new offset at cursor",					/* HT_DATA_FROM_OFFSET */
	"Set data pane to new segment:offset at cursor",				/* HT_DATA_FROM_FAR */
	"Set data pane to segment:0 at cursor",						/* HT_DATA_FROM_SEGMENT */
	"System menu",									/* HT_MENU_SYSTEM */
	"Get information about Turbo Debugger",						/* HT_ABOUT */
	"Accept current settings and proceed",						/* HT_OK */
	"Cancel dialog box without changing settings",					/* HT_CANCEL */
#ifdef BC30
	"Confirm request and proceed",							/* HT_YES */
	"Deny request and proceed",							/* HT_NO */
#endif
	"Get help on this dialog",							/* HT_HELP */
	"Save configuration information to a file",					/* HT_SAVE_CONFIGURATION */
	"Enter file name for saved configuration",					/* HT_SAVE_NAME */
	"Pick an item from the list",							/* HT_PICK_ITEM */
	"Enter item prompted for in dialog title",					/* HT_ENTER_ITEM */
	"Go to the highlighted window",							/* HT_WINDOW_GO */
	"Get online help",								/* HT_MENU_HELP */
	"Show index for online help",							/* HT_HELP_INDEX */
	"Show previous online help screen",						/* HT_HELP_PREVIOUS */
	"How to use online help",							/* HT_HELP_ON_HELP */
	"Set a hardware breakpoint",							/* HT_BREAK_SET_HARDWARE */
	"Set what to show in this pane",						/* HT_PANE_CONTENTS */
	"Choose variable category to display",						/* HT_VARIABLE_CATEGORY */
	addVariable,									/* HT_GLOBALS_WATCH */
	addVariable,									/* HT_LOCALS_WATCH */
#if defined(BC30)
	"Display one of the Windows allocation information lists",			/* HT_HEAP_DISPLAY */
	"Open a Windows messages window",						/* HT_VIEW_MESSAGES */
#ifndef TD286				/* TD286.EXE knows nothing of Windows */
	"Select which allocation list to display",					/* HT_HEAP_LIST */
	"Set where to starting displaying heap",					/* HT_HEAP_START */
	"Enter starting global handle",							/* HT_HEAP_HANDLE */
	"Add a window procedure or handle to message watch list",			/* HT_MESSAGES_ADD_WINDOW */
	"Remove the highlighted window from the message watch list",			/* HT_MESSAGES_REMOVE_WINDOW */
	"Remove all windows from the message watch list",				/* HT_MESSAGES_DELETE_WINDOWS */
	"Erase the message log",							/* HT_MESSAGES_ERASE_LOG */
	"Add a message or class to log or break on",					/* HT_MESSAGES_ADD */
	"Choose action when message occurs",						/* HT_MESSAGES_ACTION */
	"Remove the highlighted message or class",					/* HT_MESSAGES_REMOVE */
	"Remove all messages and classes",						/* HT_MESSAGES_DELETE_ALL */
	"Enter identifier for class, window or handle",					/* HT_MESSAGES_IDENTIFIER */
	"Choose how to specify a window",						/* HT_MESSAGES_SPECIFY_BY */
	"Enter message name or number",							/* HT_MESSAGES_NAME */
	"Specify a class of messages",							/* HT_MESSAGES_CLASS */
	"Toggle logging to log window",							/* HT_MESSAGES_TO_LOG */
	"Pick a DLL or program to load symbols for",					/* HT_DLL_PICK */
	"Load symbols for highlighted DLL or program",					/* HT_DLL_LOAD */
	"Specify whether to debug DLL startup code",					/* HT_DLL_STARTUP */
	"Enter name of DLL not already loaded",						/* HT_DLL_NAME */
	"Add named DLL to list",							/* HT_DLL_ADD */
	"Choose whether to load symbols for DLL or program",				/* HT_DLL_SYMBOLS */
	"Pick a source module to load",							/* HT_PICK_MODULE */
	"Load the highlighted source module",						/* HT_MODULE_LOAD */
#endif
	"Open a clipboard window",							/* HT_VIEW_CLIPBOARD */
	"Copy and paste items",								/* HT_EDIT_COPY_PASTE */
	"Copy item",									/* HT_EDIT_COPY */
	"Paste item",									/* HT_EDIT_PASTE */
	"Inspect clipboard item",							/* HT_CLIP_INSPECT */
	"Delete item from clipboard",							/* HT_CLIP_REMOVE */
	"Clear clipboard",								/* HT_CLIP_DELETE_ALL */
	"Manipulate a group of breakpoints",						/* HT_BREAK_GROUP */
	"Add a condition expression",							/* HT_BREAK_ADD_CONDITION */
	"Delete a condition expression",						/* HT_BREAK_DELETE_CONDITION */
	"Set hardware breakpoint options",						/* HT_BREAK_HARDWARE_OPTIONS */
	"Add an action expression",							/* HT_BREAK_ADD_ACTION */
	"Delete an action expression",							/* HT_BREAK_DELETE_ACTION */
	"Set breakpoint group ID",							/* HT_BREAK_GROUP_ID */
	"Select a breakpoint condition and action",					/* HT_BREAK_CONDITIONS */
	"Change the highlighted condition or action",					/* HT_BREAK_CHANGE_CONDITIONS */
	"Add a new condition and action",						/* HT_BREAK_NEW_CONDITIONS */
	"Delete the highlighted condition and action",					/* HT_BREAK_DELETE_CONDITIONS */
	"Pick a module or class to add routines as a group",				/* HT_GROUP_MODULE_OR_CLASS */
	"Choose class or module list",							/* HT_GROUP_CLASS_OR_MODULE */
	"Pick a group",									/* HT_GROUP_PICK */
	"Add a new group",								/* HT_GROUP_ADD */
	"Delete the highlighted group",							/* HT_GROUP_DELETE */
	"Enable the highlighted group",							/* HT_GROUP_ENABLE */
	"Disable the highlighted group",						/* HT_GROUP_DISABLE */
	"Paste text from list and accept previous dialog",				/* HT_CLIP_PASTE_AND_ACCEPT */
	"Make highlighted clipboard item not dynamically updated",			/* HT_CLIP_FREEZE */
	"Paste text from clipboard",							/* HT_CLIP_PASTE */
	"Pick an item from the clipboard list",						/* HT_CLIP_PICK */
	"Select format to paste item",							/* HT_CLIP_FORMAT */
	"Choose and format item from clipboard",					/* HT_CLIP_CHOOSE_ITEM */
	"Put item in log"								/* HT_CLIP_PUT */
#elif !defined(TD286)				/* TD286.EXE knows nothing of Windows */
	"Display one of the Windows allocation information lists",			/* HT_HEAP_DISPLAY */
	"Select which allocation list to display",					/* HT_HEAP_LIST */
	"Set where to starting displaying heap",					/* HT_HEAP_START */
	"Enter starting global handle",							/* HT_HEAP_HANDLE */
	"Add a window procedure or handle to message watch list",			/* HT_MESSAGES_ADD_WINDOW */
	"Remove the highlighted window from the message watch list",			/* HT_MESSAGES_REMOVE_WINDOW */
	"Remove all windows from the message watch list",				/* HT_MESSAGES_DELETE_WINDOWS */
	"Erase the message log",							/* HT_MESSAGES_ERASE_LOG */
	"Add a message or class to log or break on",					/* HT_MESSAGES_ADD */
	"Choose action when message occurs",						/* HT_MESSAGES_ACTION */
	"Remove the highlighted message or class",					/* HT_MESSAGES_REMOVE */
	"Remove all messages and classes",						/* HT_MESSAGES_DELETE_ALL */
	"Open a Windows messages window",						/* HT_VIEW_MESSAGES */
	"Enter identifier for class, window or handle",					/* HT_MESSAGES_IDENTIFIER */
	"Choose how to specify a window",						/* HT_MESSAGES_SPECIFY_BY */
	"Enter message name or number",							/* HT_MESSAGES_NAME */
	"Specify a class of messages",							/* HT_MESSAGES_CLASS */
	"Toggle logging to log window",							/* HT_MESSAGES_TO_LOG */
	"Pick a DLL or program to load symbols for",					/* HT_DLL_PICK */
	"Load symbols for highlighted DLL or program",					/* HT_DLL_LOAD */
	"Specify whether to debug DLL startup code",					/* HT_DLL_STARTUP */
	"Enter name of DLL not already loaded",						/* HT_DLL_NAME */
	"Add named DLL to list",							/* HT_DLL_ADD */
	"Choose whether to load symbols for DLL or program",				/* HT_DLL_SYMBOLS */
	"Pick a source module to load",							/* HT_PICK_MODULE */
	"Load the highlighted source module"						/* HT_MODULE_LOAD */
#endif
};

/* TO needs room for a whole line. Nothing here uses the DS that _loadds sets (inferred: a rule for all files with such
   data) */
#if defined(TDW)
/* the texts have a segment of their own, and this pointer, which lies in it, tells which */
static char * far *tableAddress = hintTexts;
#define IN_THIS_SEGMENT(at)	MK_FP(FP_SEG(tableAddress), at)
#elif defined(TD286)
/* the texts are read through the other selector of the segment: that of a code segment allows no reading as data with ES (inferred), and
   without its bit 3 it is that of the same memory as data */
#define IN_THIS_SEGMENT(at)	MK_FP(_CS & ~8, at)
#else
#define IN_THIS_SEGMENT(at)	((void _seg *)_CS + (void near *)(at))
#endif

void LOADS_DS hintText(char far *to, int n)
{
	char * far *table = (char * far *)IN_THIS_SEGMENT(hintTexts);
	char far *text = (char far *)IN_THIS_SEGMENT(table[n]);
	int length;

	farMemmove(to, text, length = farStrlen(text));
	to[length] = 0;
}
