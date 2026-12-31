/* HINTTEXT.H: the numbers of the texts for the last line of the screen (HINTTEXT.C) */
#ifndef HINTTEXT_H
#define HINTTEXT_H

#ifdef PROFILER
/* ---- Turbo Profiler has a table of its own (HINTLIST.C). LOCALS_ is the right pane of the Routines window, TEXT_ the File
   window, CHANGE_ the menus "Add areas" and "Remove areas" of the Module window. No recovered source uses 192 to 198, about coverage */
#define HT_NONE				0	/* no text */
#define HT_CALLS_MODULE			1	/* Show source code for highlighted routine */
#define HT_CALLER_AREAS			2	/* Open area window positioned to highlighted routine */
#define HT_CALLER_MODULE		3	/* Show source code for highlighted routine */
#define HT_CALLER_PROFILE		4	/* Open statistics window positioned to highlighted routine */
#define HT_CALLS_BY_TIME		5	/* Sort in order encounted while program running */
#define HT_CALLS_BY_COUNT		6	/* Sort in order of call frequency */
#define HT_CALLS_INSPECT		7	/* Open a different view of highlighted routine */
#define HT_CALLS_SORT			8	/* Set sort order for routine list */
#define HT_INTERRUPTS_ADD		9	/* Add a new interrupt to list of watched interrupts */
#define HT_INTERRUPTS_SUBFUNCTIONS	10	/* Set whether interrupt subfunctions are tracked */
#define HT_INTERRUPTS_PICK		11	/* Select an interrupt from built-in list */
#define HT_INTERRUPTS_REMOVE		12	/* Remove an interrupt from list of watched interrupts */
#define HT_INTERRUPTS_DELETE_ALL	13	/* Remove all interrupts from list of watched interrupts */
#define HT_INTERRUPTS_TIME		14	/* Display only time spent in the interrupt */
#define HT_INTERRUPTS_CALLS		15	/* Display only number of times an interrupt has been called */
#define HT_INTERRUPTS_BOTH		16	/* Display both time spent and number of times an interrupt called */
#define HT_INTERRUPTS_EVENTS		17	/* Display time-ordered list of interrupts */
#define HT_INTERRUPTS_DISPLAY		18	/* Specify how interrupt statistics are displayed */
#define HT_OVERLAYS_DISPLAY		19	/* Toggle between displaying overlay load counts or time history */
#define HT_OVERLAYS_INSPECT		20	/* Show source code for highlighted overlay */
#define HT_ROUTINES_AREAS		21	/* Open area window positioned to highlighted routine */
#define HT_ROUTINES_CALLERS		22	/* Show callers of highlighted routine */
#define HT_ROUTINES_MODULE		23	/* Show source code for highlighted routine */
#define HT_ROUTINES_PROFILE		24	/* Open statistics window positioned to highlighted routine */
#define HT_LOCALS_LOCAL_MODULE		25	/* Set which module's local symbols to show */
#define HT_LOCALS_AREAS			26	/* Open area window positioned to highlighted routine */
#define HT_LOCALS_CALLERS		27	/* Show callers of highlighted routine */
#define HT_LOCALS_MODULE		28	/* Show source code for highlighted routine */
#define HT_LOCALS_PROFILE		29	/* Open statistics window positioned to highlighted routine */
#define HT_PROFILE_ALL			30	/* Show all accumulated statistics */
#define HT_PROFILE_ONE_MODULE		31	/* Show statistics for a single module */
#define HT_PROFILE_CURRENT		32	/* Remove statistics for highlighted area and rescale */
#define HT_PROFILE_STATISTICS		33	/* Set which statistics to display */
#define HT_PROFILE_SORT			34	/* Specify how statistics list is to be sorted */
#define HT_PROFILE_BY_COUNT		35	/* Sort by time or count */
#define HT_PROFILE_DISPLAY		36	/* Specify how statistics are going to be displayed */
#define HT_PROFILE_FILTER		37	/* Specify what subset of the complete statistics to display */
#define HT_AREAS_SORT			38	/* Select method of sorting statistics for display */
#define HT_PROFILE_REMOVE		39	/* Remove this area from subsequent collection runs */
#define HT_PROFILE_MODULE		40	/* Show source code for highlighted area */
#define HT_FILE_APPEND			41	/* Append to existing statistics print file */
#define HT_FILE_OVERWRITE		42	/* Overwrite contents of existing print file */
#define HT_FILE_CANCEL			43	/* Cancel print to file, leave original file intact */
#define HT_AREA_NO_CALLERS		44	/* Do not do any stack tracing for this area */
#define HT_AREA_ONE_CALLER		45	/* Keep track of caller to this routine */
#define HT_AREA_ALL_CALLERS		46	/* Keep track of all callers to this routine */
#define HT_AREA_TIMING			47	/* Set whether sub area times are added to this area */
#define HT_AREAS_BY_NAME		48	/* Sort areas alphabetically by name */
#define HT_AREAS_BY_ADDRESS		49	/* Sort areas by ascending address in program */
#define HT_AREAS_ADD			50	/* Add new areas */
#define HT_AREAS_REMOVE			51	/* Remove areas */
#define HT_AREAS_INSPECT		52	/* Show source code for highlighted routine */
#define HT_AREA_OPERATION		53	/* Specify what happens when this area is hit */
#define HT_AREAS_ALL			54	/* Add or delete all areas */
#define HT_AREAS_MODULE			55	/* Add or delete all areas in a module */
#define HT_AREAS_ROUTINE		56	/* Add or delete a routine */
#define HT_CHANGE_ALL			57	/* Add or remove all areas/routines */
#define HT_CHANGE_WITH_SOURCE		58	/* Add or remove all modules that have source code */
#define HT_CHANGE_IN_MODULE		59	/* Add or remove all routines in this module */
#define HT_CHANGE_EVERY_LINE		60	/* Add or remove all lines in this module */
#define HT_CHANGE_LINES_IN_ROUTINE	61	/* Add or remove all lines in the current routine */
#define HT_CHANGE_CURRENT_ROUTINE	62	/* Add or remove current routine */
#define HT_CHANGE_THIS_LINE		63	/* Add or remove area for current line cursor is on */
#define HT_MODULE_TIMING		64	/* Set whether clock ticks are counted for calls from this area */
#define HT_MODULE_LINE			65	/* Display a line number in source file */
#define HT_MODULE_SEARCH		66	/* Search for a text string */
#define HT_MODULE_NEXT			67	/* Search for next occurrence of a string */
#define HT_MODULE_ADD			68	/* Add one or more routines to areas list */
#define HT_MODULE_REMOVE		69	/* Remove one or more routines from areas list */
#define HT_MODULE_OPERATION		70	/* Specify what happens when this area is entered */
#define HT_MODULE_CALLERS		71	/* Specify whether stack calling info will be collected */
#define HT_MODULE_MODULE		72	/* Load a new module */
#define HT_MODULE_FILE			73	/* Load a new file in a multi-file module */
#define HT_MODULE_EDIT			74	/* Start external editor to modify the file */
#define HT_DISASSEMBLY_ORIGIN		75	/* Set to current program cs:ip location */
#define HT_DISASSEMBLY_GOTO		76	/* Set new address for disassembly */
#define HT_DISASSEMBLY_FOLLOW		77	/* Follow jump or call to destination */
#define HT_DISASSEMBLY_PREVIOUS		78	/* Return to previous displayed address */
#define HT_DISASSEMBLY_SOURCE		79	/* Show source code for current location */
#define HT_DISASSEMBLY_MIXED		80	/* Cycle through disassembly display modes */
#define HT_FILES_COLLECTION		81	/* Toggle collection of file activity */
#define HT_FILES_DETAIL			82	/* Toggle collected of detailed file activity information */
#define HT_FILES_WHEN_FULL		83	/* Select what to do when collection buffer is full */
#define HT_FILES_GRAPH			84	/* Show activity as a time-ordered histogram */
#define HT_FILES_PER_FILE		85	/* Show activity on a per-file basis */
#define HT_FILES_BY_START		86	/* Sort activity by time of file operation */
#define HT_FILES_BY_DURATION		87	/* Sort activity by duration of file operation */
#define HT_FILES_SORT			88	/* Specify how file activity information will be sorted */
#define HT_FILES_DISPLAY		89	/* Specify how file activity will be displayed */
#define HT_SCREEN_25_LINES		90	/* Set screen to 25 lines */
#define HT_SCREEN_43_LINES		91	/* Set screen to 43/50 lines */
#define HT_MACRO_CREATE			92	/* Create a new keystroke macro */
#define HT_MACRO_STOP			93	/* Stop recording a keystroke macro */
#define HT_MACRO_REMOVE			94	/* Remove a keystroke macro */
#define HT_MACRO_DELETE_ALL		95	/* Remove all keystroke macros */
#define HT_NAME_WIDTH			96	/* Specify number of characters to display from program variable names */
#define HT_SCREEN_SWAPPING		97	/* Set the display update mode */
#define HT_SCREEN_LINES			98	/* Set the number of screen lines */
#define HT_TAB_SIZE			99	/* Set the tab column width */
#define HT_SAVE_OPTIONS			100	/* Save all configuration information */
#define HT_SAVE_LAYOUT			101	/* Save window layout only */
#define HT_SAVE_MACROS			102	/* Save keystroke macros only */
#define HT_OPTIONS_MACROS		103	/* Create or remove keystroke macros */
#define HT_OPTIONS_DISPLAY		104	/* Set the appearance of the screen display */
#define HT_OPTIONS_PATH			105	/* Specify directories to search for source files */
#define HT_RUN_ARGUMENTS		106	/* Set command line arguments for profiled program */
#define HT_OPTIONS_SAVE			107	/* Save the current configuration to disk */
#define HT_OPTIONS_RESTORE		108	/* Restore a configuration from disk */
#define HT_VIEW_MODULE			109	/* Open a module window */
#define HT_VIEW_PROFILE			110	/* Open a statistics window */
#define HT_VIEW_CALLERS			111	/* Open a callers window */
#define HT_VIEW_OVERLAYS		112	/* Open an overlay window */
#define HT_VIEW_INTERRUPTS		113	/* Open an interrupt window */
#define HT_VIEW_FILES			114	/* Open a file activity window */
#define HT_VIEW_AREAS			115	/* Open an areas window */
#define HT_VIEW_ROUTINES		116	/* Open a routines window */
#define HT_VIEW_DISASSEMBLY		117	/* Open a disassembly window */
#define HT_USER_SCREEN			118	/* Look at the screen of the program being profiled */
#define HT_RUN_COUNT			119	/* Set program run count for cumulative statistics */
#define HT_CLOCK_SPEED			120	/* Set clock speed in ticks per second */
#define HT_MOST_AREAS			121	/* Set the maximum number of areas allowed */
#define HT_PROFILE_MODE			122	/* Set profiling mode to active/passive */
#define HT_COLLECT_CALLERS		123	/* Specify whether calling information will be collected */
#define HT_COLLECT_FILES		124	/* Specify whether file activity information will be collected */
#define HT_COLLECT_INTERRUPTS		125	/* Specify whether interrupt activity information will be collected */
#define HT_COLLECT_OVERLAYS		126	/* Specify whether overlay activity information will be collected */
#define HT_PROFILING_OPTIONS		127	/* Set the various profiling collection options */
#define HT_ACCUMULATION			128	/* Toggle whether statistics are being collected */
#define HT_DELETE_ALL			129	/* Clear all collected profiling statistics */
#define HT_STATISTICS_SAVE		130	/* Save the current profiling statistics to a disk file */
#define HT_STATISTICS_RESTORE		131	/* Restore the current profiling statistics from a disk file */
#define HT_PRINT_STATISTICS		132	/* Generate a statistics report for entire program */
#define HT_PRINT_MODULE			133	/* Generate a statistics report for a single module */
#define HT_PRINT_TO			134	/* Set options for printing a statistics report. The dialog uses 134 and the menu 135; the other way would fit the texts (bug (read, not run): read, not run) */
#define HT_PRINT_OPTIONS		135	/* Specify whether reports will go to the printer or a file */
#define HT_PRINT_GRAPHICS		136	/* Specify whether reports will use graphics character */
#define HT_PRINT_WIDTH			137	/* Specify the maximum number of columns in a report */
#define HT_PRINT_HEIGHT			138	/* Specify the number of lines in a report page */
#define HT_RUN_RUN			139	/* Run the program and collect performance statistics */
#define HT_RUN_RESET			140	/* Reload the program being profiled */
#define HT_FILE_OPEN			141	/* Load a new program to profile */
#define HT_FILE_CHANGE_DIR		142	/* Change to a new current directory */
#define HT_FILE_GET_INFO		143	/* Display information about program being profiled */
#define HT_FILE_DOS_SHELL		144	/* Run the DOS command processor */
#define HT_FILE_QUIT			145	/* Exit from Turbo Profiler */
#define HT_MENU_SYSTEM			146	/* System menu */
#define HT_ABOUT			147	/* Display the copyright message */
#define HT_WINDOW_PICK			148	/* Pick new current window from list */
#define HT_WINDOW_NEXT			149	/* Go to next window */
#define HT_WINDOW_ZOOM			150	/* Zoom or unzoom the current window */
#define HT_WINDOW_NEXT_PANE		151	/* Move to next pane in window */
#define HT_WINDOW_MOVE			152	/* Move or change size of window */
#define HT_WINDOW_ICONIZE		153	/* Iconize or restore the current window */
#define HT_WINDOW_CLOSE			154	/* Remove current window */
#define HT_WINDOW_UNDO_CLOSE		155	/* Restore last erased window */
#define HT_DESKTOP_RESTORE		156	/* Restore standard window arrangement */
#define HT_DESKTOP_REPAINT		157	/* Redisplay entire screen */
#define HT_MENU_FILE			158	/* File oriented functions */
#define HT_MENU_VIEW			159	/* Open a new window */
#define HT_MENU_RUN			160	/* Run the program being profiled */
#define HT_MENU_STATISTICS		161	/* Adjust collection of performance statistics */
#define HT_MENU_PRINT			162	/* Generate reports to a file or printer */
#define HT_MENU_WINDOW			163	/* Manipulate windows and their contents */
#define HT_MENU_OPTIONS			164	/* Set display, macro, configuration options */
#define HT_OK				165	/* Accept current settings and proceed */
#define HT_CANCEL			166	/* Cancel dialog box without changing settings */
#define HT_HELP				167	/* Get help on this dialog */
#define HT_INTERRUPTS_COLLECTION	168	/* Toggle whether statistics are collected for this interrupt */
#define HT_CALLERS_STACK		169	/* Set how much routine caller tracking to perform */
#define HT_CALLERS_AREAS		170	/* Set which routines to set caller tracking for */
#define HT_MODULE_GOTO			171	/* Display a routine or code address */
#define HT_FILES_KIND			172	/* Specify how file statistics will be displayed */
#define HT_AREA_CALLERS			173	/* Set how much stack calling information to gather */
#define HT_AREAS_OPTIONS		174	/* Set options controlling area behavior */
#define HT_SAVE_NAME			175	/* Enter file name for saved configuration */
#define HT_ENTER_ITEM			176	/* Enter item prompted for in dialog title */
#define HT_PICK_DIRECTORY		177	/* Pick a new directory */
#define HT_ENTER_FILE			178	/* Enter a file name */
#define HT_PICK_FILE			179	/* Pick a file name */
#define HT_PICK_ITEM			180	/* Pick an item from the list */
#define HT_MENU_HELP			181	/* Get online help */
#define HT_HELP_INDEX			182	/* Show index for online help */
#define HT_HELP_PREVIOUS		183	/* Show previous online help screen */
#define HT_HELP_ON_HELP			184	/* How to use online help */
#define HT_WINDOW_GO			185	/* Go to the highlighted window */
#define HT_VIEW_FILE			186	/* Open a file window */
#define HT_TEXT_LINE			187	/* Got to a line number in file */
#define HT_TEXT_SEARCH			188	/* Search for a text string */
#define HT_TEXT_NEXT			189	/* Search for next occurrence of string */
#define HT_TEXT_FILE			190	/* Load a new file */
#define HT_TEXT_EDIT			191	/* Start external editor to modify the file */
#define HT_VIEW_COVERAGE		192	/* Open a coverage window */
#define HT_COVERAGE_ALL			193	/* Do coverage analysis on all modules */
#define HT_COVERAGE_CLEAR		194	/* Clear coverage analysis spec list */
#define HT_COVERAGE_ADD			195	/* Add a module to the coverage analysis spec list */
#define HT_COVERAGE_REMOVE		196	/* Remove a module from the coverage analysis spec list */
#define HT_COVERAGE_DELETE_ITEM		197	/* Delete this item from the coverage analysis spec list */
#define HT_COVERAGE_INSPECT		198	/* View source code for this block */
#else
/* ---- the texts for the last line of the screen that explain a menu item, a dialog's item or a pane (HINTTEXT.C).
   menuItem.line and dialogItem.line are numbers of these. The same text can have several numbers */
#define HT_NONE				0	/* no text */
#define HT_NEW_VALUE			1	/* Set new value for variable */
#define HT_EVALUATE			2	/* Evaluate expression */
#define HT_ENTER_VALUE			3	/* Enter new value */
#define HT_ENTER_EXPRESSION		4	/* Enter expression to evaluate */
#define HT_RESULT			5	/* Result of evaluating expression */
#define HT_PICK_DIRECTORY		6	/* Pick a new directory */
#define HT_ENTER_FILE			7	/* Enter a file name */
#define HT_PICK_FILE			8	/* Pick a file name */
#define HT_MODULE_INSPECT		9	/* Open an inspector for variable under cursor */
#define HT_MODULE_WATCH			10	/* Add variable under cursor to watches window */
#define HT_MODULE_MODULE		11	/* Load a new module */
#define HT_MODULE_FILE			12	/* Load a new file in a multi-file module */
#define HT_MODULE_PREVIOUS		13	/* Return to the position before the current position in a module */
#define HT_MODULE_LINE			14	/* Display a line number in source file */
#define HT_MODULE_SEARCH		15	/* Search for a text string */
#define HT_MODULE_NEXT			16	/* Search for next occurrence of a string */
#define HT_MODULE_ORIGIN		17	/* Position to current program location */
#define HT_MODULE_GOTO			18	/* Display a routine or code address */
#define HT_MODULE_EDIT			19	/* Start external editor or modify file directly */
#define HT_FILE_GOTO			20	/* Display a line number or offset into file */
#define HT_FILE_SEARCH			21	/* Search for a text string or list of bytes */
#define HT_FILE_NEXT			22	/* Search for next occurrence of string or bytes */
#define HT_FILE_DISPLAY_AS		23	/* Toggle between hex or ASCII display */
#define HT_FILE_FILE			24	/* Load a new file */
#define HT_FILE_EDIT			25	/* Start external editor or modify file directly */
#define HT_LOG_OPEN			26	/* Specify disk file name to log to */
#define HT_LOG_CLOSE			27	/* Stop logging to a disk file */
#define HT_LOG_LOGGING			28	/* Toggle logging enabled/disabled */
#define HT_LOG_COMMENT			29	/* Add a comment to the end of the log */
#define HT_LOG_ERASE			30	/* Clear the log window */
#define HT_FPU_ZERO			31	/* Zero the highlighted register */
#define HT_FPU_EMPTY			32	/* Set highlighted register to empty status */
#define HT_FPU_CHANGE			33	/* Change the value of the highlighted register */
#define HT_FPU_CONTROL			34	/* Cycle through the available settings */
#define HT_FPU_STATUS			35	/* Cycle through the available settings */
#define HT_INSPECT_RANGE		36	/* Set starting array index and number of items to display */
#define HT_INSPECT_CHANGE		37	/* Change the value of the highlighted item */
#define HT_INSPECT_METHODS		38	/* Toggle whether methods are shown */
#define HT_INSPECT_INHERITED		39	/* Toggle whether inherited object members are shown */
#define HT_INSPECT_HIERARCHY		40	/* Open hierarchy window positioned to current object type */
#define HT_INSPECT_INSPECT		41	/* Open a new inspector for the highlighted item */
#define HT_INSPECT_DESCEND		42	/* Replace inspector contents with highlighted item */
#define HT_INSPECT_NEW			43	/* Specify a new data item to inspect */
#define HT_INSPECT_CAST			44	/* Cast the inspected item to a new type */
#define HT_WATCH_WATCH			45	/* Add a new variable or expression */
#define HT_WATCH_EDIT			46	/* Edit the highlighted watch expression */
#define HT_WATCH_REMOVE			47	/* Remove the highlighted watch expression */
#define HT_WATCH_DELETE_ALL		48	/* Remove all watch expressions */
#define HT_WATCH_INSPECT		49	/* Open an inspector for the highlighted expression */
#define HT_WATCH_CHANGE			50	/* Change the value of the highlighted data item */
#define HT_BREAK_ADDRESS		51	/* Enter address for breakpoint */
#define HT_BREAK_ACTION			52	/* Set action performed when breakpoint encountered */
#define HT_BREAK_CONDITION		53	/* Set condition that causes breakpoint to occur */
#define HT_BREAK_EXECUTE		54	/* Enter expression to execute when breakpoint encountered */
#define HT_BREAK_EXPRESSION		55	/* Enter conditional expression to qualify breakpoint */
#define HT_BREAK_PASS_COUNT		56	/* Set pass count for highlighted breakpoint */
#define HT_BREAK_HARDWARE		57	/* Set the hardware debugger conditions for breakpoint */
#define HT_BREAK_OPTIONS		58	/* Set the conditions and actions for a breakpoint */
#define HT_HARDWARE_OPTIONS		59	/* Set the conditions for a hardware breakpoint */
#define HT_HARDWARE_CYCLE		60	/* Set the type of bus cycle to match */
#define HT_HARDWARE_ADDRESS_MATCH	61	/* Set the type of addresses to match */
#define HT_HARDWARE_DATA_MATCH		62	/* Set the type of data values to match */
#define HT_HARDWARE_ADDRESS		63	/* Set the address or range of addresses that trigger hardware breakpoint */
#define HT_HARDWARE_DATA		64	/* Set the data value or range of values that trigger hardware breakpoint */
#define HT_BREAK_DISABLED		65	/* Toggle whether this breakpoint is enabled/disabled */
#define HT_BREAK_ADD			66	/* Add a new breakpoint */
#define HT_BREAK_ADD_GLOBAL		67	/* Add a new global breakpoint */
#define HT_BREAK_REMOVE			68	/* Remove the highlighted breakpoint */
#define HT_BREAK_DELETE_ALL		69	/* Remove all the breakpoints */
#define HT_BREAK_INSPECT		70	/* Look at source code or instructions for highlighted breakpoint */
#define HT_REGISTER_INCREMENT		71	/* Increment the highlighted register */
#define HT_REGISTER_DECREMENT		72	/* Decrement the highlighted register */
#define HT_REGISTER_ZERO		73	/* Set the highlighted register to zero */
#define HT_REGISTER_CHANGE		74	/* Change the value of the highlighted register */
#define HT_REGISTER_32_BIT		75	/* Toggle whether 32-bit registers are shown */
#define HT_IO_IN_BYTE			76	/* Input value from a byte I/O location */
#define HT_IO_OUT_BYTE			77	/* Output value to a byte I/O location */
#define HT_IO_READ_WORD			78	/* Input value from a word I/O location */
#define HT_IO_WRITE_WORD		79	/* Output value to a word I/O location */
#define HT_CODE_GOTO			80	/* Set new address for disassembly */
#define HT_CODE_ORIGIN			81	/* Set to current program cs:ip location */
#define HT_CODE_FOLLOW			82	/* Follow jump or call to destination */
#define HT_CODE_CALLER			83	/* Show where current routine called from */
#define HT_CODE_PREVIOUS		84	/* Return to previous displayed address */
#define HT_CODE_SEARCH			85	/* Search for a byte sequence or instruction */
#define HT_CODE_VIEW_SOURCE		86	/* Show source code for current location */
#define HT_CODE_MIXED			87	/* Cycle through disassembly display modes */
#define HT_CODE_NEW_CS_IP		88	/* Set the cs:ip to the current location */
#define HT_CODE_ASSEMBLE		89	/* Assemble a new instruction at the current location */
#define HT_CODE_IO			90	/* Read or write from/to I/O port */
#define HT_BLOCK_CLEAR			91	/* Clear a block of memory */
#define HT_BLOCK_MOVE			92	/* Copy a block of memory to a new address */
#define HT_BLOCK_SET			93	/* Set a block of memory to a value */
#define HT_BLOCK_READ			94	/* Read from a disk file to a memory block */
#define HT_BLOCK_WRITE			95	/* Write from a memory block to a disk file */
#define HT_AS_BYTES			96	/* Display data as single bytes */
#define HT_AS_WORDS			97	/* Display data as words */
#define HT_AS_LONGS			98	/* Display data as double words */
#define HT_AS_COMP			99	/* Display data as composite numbers */
#define HT_AS_FLOAT			100	/* Display data as single precision (4-byte) floating point */
#define HT_AS_REAL			101	/* Display data in Turbo Pascal real format */
#define HT_AS_DOUBLE			102	/* Display data as double precision (8-byte) floating point */
#define HT_AS_EXTENDED			103	/* Display data as long double precision (10-byte) floating point */
#define HT_DATA_GOTO			104	/* Set new address for data display */
#define HT_DATA_SEARCH			105	/* Search for a sequence of bytes */
#define HT_DATA_NEXT			106	/* Search for next instance of byte sequence */
#define HT_DATA_CHANGE			107	/* Change the byte(s) at the cursor location */
#define HT_DATA_FOLLOW			108	/* Use data at cursor as new address for code or data display */
#define HT_DATA_PREVIOUS		109	/* Return to previous address displayed */
#define HT_DATA_DISPLAY_AS		110	/* Set the data display format */
#define HT_DATA_BLOCK			111	/* Manipulate a block of data */
#define HT_STACK_GOTO			112	/* Set a new stack display address */
#define HT_STACK_ORIGIN			113	/* Show the stack at the current ss:sp */
#define HT_STACK_FOLLOW			114	/* Use word at cursor as new offset to display */
#define HT_STACK_PREVIOUS		115	/* Return to previous address displayed */
#define HT_STACK_CHANGE			116	/* Change the contents of the current stack word */
#define HT_FLAG_TOGGLE			117	/* Toggle the state of the current CPU flag */
#define HT_CALLS_INSPECT		118	/* Show the source code or instructions for the highlighted context */
#define HT_HISTORY_REVERSE		119	/* Trace backwards to the highlighted context */
#define HT_HISTORY_FULL			120	/* Toggle full backtrace mode */
#define HT_HISTORY_INSPECT		121	/* Show the source code or instructions for the highlighted context */
#define HT_HISTORY_REPLAY		122	/* Restore to highlighted state by replaying keystrokes */
#define HT_OBJECT_INSPECT		123	/* Open an inspector for the currently highlighted item */
#define HT_OBJECT_HIERARCHY		124	/* Open hierarchy window positioned to current object type */
#define HT_OBJECT_INHERITED		125	/* Toggle whether inherited object members are shown */
#define HT_CLASSES_INSPECT		126	/* Open a type inspector for the highlighted type */
#define HT_CLASSES_TREE			127	/* Switch to the tree display, positioning to the highlighted type */
#define HT_TREE_INSPECT			128	/* Open a type inspector for the highlighted type */
#define HT_TREE_PARENTS			129	/* Toggle class parents display on or off */
#define HT_PARENTS_INSPECT		130	/* Open a type inspector for the highlighted type */
#define HT_CALLS_SOURCE			131	/* Show the source code or instructions for the highlighted routine */
#define HT_CALLS_LOCALS			132	/* Show the local variables for the highlighted routine */
#define HT_GLOBALS_INSPECT		133	/* Open an inspector for the highlighted variable */
#define HT_GLOBALS_CHANGE		134	/* Change the value of the highlighted variable */
#define HT_LOCALS_INSPECT		135	/* Open an inspector for the highlighted variable */
#define HT_LOCALS_CHANGE		136	/* Change the value of the highlighted variable */
#define HT_WINDOW_NEXT			137	/* Go to next window */
#define HT_WINDOW_ZOOM			138	/* Zoom or unzoom the current window */
#define HT_WINDOW_PICK			139	/* Pick new current window from list */
#define HT_WINDOW_NEXT_PANE		140	/* Move to next pane in window */
#define HT_WINDOW_MOVE			141	/* Move or change size of window */
#define HT_WINDOW_CLOSE			142	/* Remove current window */
#define HT_WINDOW_ICONIZE		143	/* Iconize or restore the current window */
#define HT_WINDOW_UNDO_CLOSE		144	/* Restore last erased window */
#define HT_WINDOW_DUMP			145	/* Copy current window to log */
#define HT_DESKTOP_RESTORE		146	/* Restore standard window arrangement */
#define HT_DESKTOP_REPAINT		147	/* Redisplay entire screen */
#define HT_CHOOSE_LANGUAGE		148	/* Select the expression syntax */
#define HT_MACRO_CREATE			149	/* Create a new keystroke macro */
#define HT_MACRO_STOP			150	/* Stop recording a keystroke macro */
#define HT_MACRO_REMOVE			151	/* Remove a keystroke macro */
#define HT_MACRO_DELETE_ALL		152	/* Remove all keystroke macros */
#define HT_SCREEN_LINES			153	/* Set the number of screen lines */
#define HT_INTEGER_FORMAT		154	/* Set the integer display format */
#define HT_SCREEN_SWAPPING		155	/* Set the display update mode */
#define HT_TAB_SIZE			156	/* Set the tab column width */
#define HT_SAVE_OPTIONS			157	/* Save all configuration information */
#define HT_SAVE_LAYOUT			158	/* Save window layout only */
#define HT_SAVE_MACROS			159	/* Save keystroke macros only */
#define HT_OPTIONS_LANGUAGE		160	/* Set the expression language */
#define HT_OPTIONS_MACROS		161	/* Create or remove keystroke macros */
#define HT_OPTIONS_DISPLAY		162	/* Set the appearance of the screen display */
#define HT_OPTIONS_PATH			163	/* Specify directories to search for source files */
#define HT_RUN_ARGUMENTS		164	/* Set command line arguments for debugged program */
#define HT_OPTIONS_SAVE			165	/* Save the current configuration to disk */
#define HT_OPTIONS_RESTORE		166	/* Restore a configuration from disk */
#define HT_BREAK_TOGGLE			167	/* Toggle breakpoint at current location */
#define HT_BREAK_AT			168	/* Set breakpoint at specified address */
#define HT_BREAK_CHANGED		169	/* Set breakpoint on changed memory area */
#define HT_BREAK_TRUE			170	/* Set breakpoint on expression becoming true */
#define HT_BREAKPOINTS_DELETE_ALL	171	/* Remove all breakpoints */
#define HT_DATA_INSPECT			172	/* Open inspector on specified variable or expression */
#define HT_DATA_EVALUATE		173	/* Evaluate and display value of expression */
#define HT_DATA_WATCH			174	/* Add a new expression to watches window */
#define HT_DATA_RETURN_VALUE		175	/* Show value about to be returned from a routine */
#define HT_RUN_RUN			176	/* Run program at full speed */
#define HT_RUN_RESET			177	/* Reload program from disk */
#define HT_RUN_TO_CURSOR		178	/* Run to current location */
#define HT_RUN_TRACE			179	/* Execute a single source line or instruction */
#define HT_RUN_STEP			180	/* Execute a source line or instruction, skipping calls */
#define HT_RUN_EXECUTE_TO		181	/* Run to a specified location */
#define HT_RUN_UNTIL_RETURN		182	/* Run until current routine returns to its caller */
#define HT_RUN_ANIMATE			183	/* Trace source lines or instructions continuously */
#define HT_RUN_BACK			184	/* Undo last traced instruction or source line */
#define HT_RUN_INSTRUCTION		185	/* Trace a single machine instruction */
#define HT_FILE_OPEN			186	/* Load a new program to debug */
#define HT_FILE_CHANGE_DIR		187	/* Change to a new current directory */
#define HT_FILE_GET_INFO		188	/* Display information about program being debugged */
#define HT_FILE_DOS_SHELL		189	/* Run the DOS command processor */
#define HT_FILE_QUIT			190	/* Exit from Turbo Debugger */
#define HT_FILE_RESIDENT		191	/* Make Turbo Debugger terminate and stay resident */
#define HT_ANOTHER_MODULE		192	/* Open another module window */
#define HT_ANOTHER_DUMP			193	/* Open another dump window */
#define HT_ANOTHER_FILE			194	/* Open another file window */
#define HT_VIEW_BREAKPOINTS		195	/* Open a breakpoint window */
#define HT_VIEW_STACK			196	/* Open a stack window */
#define HT_VIEW_LOG			197	/* Open a log window */
#define HT_VIEW_WATCHES			198	/* Open a watches window */
#define HT_VIEW_VARIABLES		199	/* Open a variables window */
#define HT_VIEW_MODULE			200	/* Open a module window */
#define HT_VIEW_FILE			201	/* Open a file window */
#define HT_VIEW_CPU			202	/* Open a CPU window */
#define HT_VIEW_DUMP			203	/* Open a dump window */
#define HT_VIEW_REGISTERS		204	/* Open a CPU registers window */
#define HT_VIEW_NUMERIC			205	/* Open a numeric processor (80x87) window */
#define HT_VIEW_HISTORY			206	/* Open an execution history window */
#define HT_VIEW_HIERARCHY		207	/* Open a class hierarchy window */
#define HT_USER_SCREEN			208	/* Look at the screen of the program being debugged */
#define HT_VIEW_ANOTHER			209	/* Open a new instance of a window */
#define HT_MENU_FILE			210	/* File oriented functions */
#define HT_MENU_VIEW			211	/* Open a new window */
#define HT_MENU_RUN			212	/* Run the program being debugged */
#define HT_MENU_BREAKPOINTS		213	/* Set and clear breakpoints */
#define HT_MENU_DATA			214	/* Evaluate, inspect and watch expressions */
#define HT_MENU_WINDOW			215	/* Manipulate windows and their contents */
#define HT_MENU_OPTIONS			216	/* Set display, macro, configuration options */
#define HT_FILE_SYMBOL_LOAD		217	/* Load a new symbol table */
#define HT_FILE_RELOCATE		218	/* Specify a new segment base for a symbol table */
#define HT_CODE_FROM_NEAR		219	/* Set code pane to near address at cursor */
#define HT_CODE_FROM_FAR		220	/* Set code pane to far address at cursor */
#define HT_DATA_FROM_OFFSET		221	/* Set data pane to new offset at cursor */
#define HT_DATA_FROM_FAR		222	/* Set data pane to new segment:offset at cursor */
#define HT_DATA_FROM_SEGMENT		223	/* Set data pane to segment:0 at cursor */
#define HT_MENU_SYSTEM			224	/* System menu */
#define HT_ABOUT			225	/* Get information about Turbo Debugger */
#define HT_OK				226	/* Accept current settings and proceed */
#define HT_CANCEL			227	/* Cancel dialog box without changing settings */
#define HT_HELP				BY_VERSION(228, 230)	/* Get help on this dialog */
#define HT_SAVE_CONFIGURATION		BY_VERSION(229, 231)	/* Save configuration information to a file */
#define HT_SAVE_NAME			BY_VERSION(230, 232)	/* Enter file name for saved configuration */
#define HT_PICK_ITEM			BY_VERSION(231, 233)	/* Pick an item from the list */
#define HT_ENTER_ITEM			BY_VERSION(232, 234)	/* Enter item prompted for in dialog title */
#define HT_WINDOW_GO			BY_VERSION(233, 235)	/* Go to the highlighted window */
#define HT_MENU_HELP			BY_VERSION(234, 236)	/* Get online help */
#define HT_HELP_INDEX			BY_VERSION(235, 237)	/* Show index for online help */
#define HT_HELP_PREVIOUS		BY_VERSION(236, 238)	/* Show previous online help screen */
#define HT_HELP_ON_HELP			BY_VERSION(237, 239)	/* How to use online help */
#define HT_BREAK_SET_HARDWARE		BY_VERSION(238, 240)	/* Set a hardware breakpoint */
#define HT_PANE_CONTENTS		BY_VERSION(239, 241)	/* Set what to show in this pane */
#define HT_VARIABLE_CATEGORY		BY_VERSION(240, 242)	/* Choose variable category to display */
#define HT_GLOBALS_WATCH		BY_VERSION(241, 243)	/* Add variable under cursor to watches window */
#define HT_LOCALS_WATCH			BY_VERSION(242, 244)	/* Add variable under cursor to watches window */
#define HT_HEAP_DISPLAY			243	/* Display one of the Windows allocation information lists */
#define HT_HEAP_LIST			244	/* Select which allocation list to display */
#define HT_HEAP_START			245	/* Set where to starting displaying heap */
#define HT_HEAP_HANDLE			246	/* Enter starting global handle */
#define HT_MESSAGES_ADD_WINDOW		247	/* Add a window procedure or handle to message watch list */
#define HT_MESSAGES_REMOVE_WINDOW	248	/* Remove the highlighted window from the message watch list */
#define HT_MESSAGES_DELETE_WINDOWS	249	/* Remove all windows from the message watch list */
#define HT_MESSAGES_ERASE_LOG		250	/* Erase the message log */
#define HT_MESSAGES_ADD			251	/* Add a message or class to log or break on */
#define HT_MESSAGES_ACTION		252	/* Choose action when message occurs */
#define HT_MESSAGES_REMOVE		253	/* Remove the highlighted message or class */
#define HT_MESSAGES_DELETE_ALL		254	/* Remove all messages and classes */
#define HT_VIEW_MESSAGES		255	/* Open a Windows messages window */
#define HT_MESSAGES_IDENTIFIER		256	/* Enter identifier for class, window or handle */
#define HT_MESSAGES_SPECIFY_BY		257	/* Choose how to specify a window */
#define HT_MESSAGES_NAME		258	/* Enter message name or number */
#define HT_MESSAGES_CLASS		259	/* Specify a class of messages */
#define HT_MESSAGES_TO_LOG		260	/* Toggle logging to log window */
#define HT_DLL_PICK			261	/* Pick a DLL or program to load symbols for */
#define HT_DLL_LOAD			262	/* Load symbols for highlighted DLL or program */
#define HT_DLL_STARTUP			263	/* Specify whether to debug DLL startup code */
#define HT_DLL_NAME			264	/* Enter name of DLL not already loaded */
#define HT_DLL_ADD			265	/* Add named DLL to list */
#define HT_DLL_SYMBOLS			266	/* Choose whether to load symbols for DLL or program */
#define HT_PICK_MODULE			267	/* Pick a source module to load */
#define HT_MODULE_LOAD			268	/* Load the highlighted source module */
#endif

#ifdef TD286
#define LOADS_DS	huge		/* Turbo C 2.01 has no _loadds */
#else
#define LOADS_DS	far _loadds
#endif
void LOADS_DS hintText(char far *to, int n);	/* copies one of them */

#ifdef BC30
/* 3.0's tables have new texts, two of them for the buttons Yes and No. TD286.EXE's is known whole; the others' only as far as the installers use the numbers */
#ifdef TD286
#undef HT_HEAP_DISPLAY
#undef HT_VIEW_MESSAGES
#else
#undef HT_OK
#undef HT_CANCEL
#undef HT_HELP
#undef HT_ENTER_ITEM
#endif
#if defined(PROFILER)
#define HT_OK				174
#define HT_CANCEL			175
#define HT_YES				176	/* Confirm request and proceed */
#define HT_NO				177	/* Deny request and proceed */
#define HT_HELP				178
#define HT_ENTER_ITEM			187
#elif defined(TD286)
#define HT_YES				228	/* Confirm request and proceed */
#define HT_NO				229	/* Deny request and proceed */
#define HT_HEAP_DISPLAY			245	/* Display one of the Windows allocation information lists */
#define HT_VIEW_MESSAGES		246	/* Open a Windows messages window */
#define HT_VIEW_CLIPBOARD		247	/* Open a clipboard window */
#define HT_EDIT_COPY_PASTE		248	/* Copy and paste items */
#define HT_EDIT_COPY			249	/* Copy item */
#define HT_EDIT_PASTE			250	/* Paste item */
#define HT_CLIP_INSPECT			251	/* Inspect clipboard item */
#define HT_CLIP_REMOVE			252	/* Delete item from clipboard */
#define HT_CLIP_DELETE_ALL		253	/* Clear clipboard */
#define HT_BREAK_GROUP			254	/* Manipulate a group of breakpoints */
#define HT_BREAK_ADD_CONDITION		255	/* Add a condition expression */
#define HT_BREAK_DELETE_CONDITION	256	/* Delete a condition expression */
#define HT_BREAK_HARDWARE_OPTIONS	257	/* Set hardware breakpoint options */
#define HT_BREAK_ADD_ACTION		258	/* Add an action expression */
#define HT_BREAK_DELETE_ACTION		259	/* Delete an action expression */
#define HT_BREAK_GROUP_ID		260	/* Set breakpoint group ID */
#define HT_BREAK_CONDITIONS		261	/* Select a breakpoint condition and action */
#define HT_BREAK_CHANGE_CONDITIONS	262	/* Change the highlighted condition or action */
#define HT_BREAK_NEW_CONDITIONS		263	/* Add a new condition and action */
#define HT_BREAK_DELETE_CONDITIONS	264	/* Delete the highlighted condition and action */
#define HT_GROUP_MODULE_OR_CLASS	265	/* Pick a module or class to add routines as a group */
#define HT_GROUP_CLASS_OR_MODULE	266	/* Choose class or module list */
#define HT_GROUP_PICK			267	/* Pick a group */
#define HT_GROUP_ADD			268	/* Add a new group */
#define HT_GROUP_DELETE			269	/* Delete the highlighted group */
#define HT_GROUP_ENABLE			270	/* Enable the highlighted group */
#define HT_GROUP_DISABLE		271	/* Disable the highlighted group */
#define HT_CLIP_PASTE_AND_ACCEPT	272	/* Paste text from list and accept previous dialog */
#define HT_CLIP_FREEZE			273	/* Make highlighted clipboard item not dynamically updated */
#define HT_CLIP_PASTE			274	/* Paste text from clipboard */
#define HT_CLIP_PICK			275	/* Pick an item from the clipboard list */
#define HT_CLIP_FORMAT			276	/* Select format to paste item */
#define HT_CLIP_CHOOSE_ITEM		277	/* Choose and format item from clipboard */
#define HT_CLIP_PUT			278	/* Put item in log */
#else
#define HT_OK				228
#define HT_CANCEL			229
#define HT_YES				230	/* Confirm request and proceed */
#define HT_NO				231	/* Deny request and proceed */
#define HT_HELP				232
#define HT_ENTER_ITEM			236
#endif
#endif

#endif
