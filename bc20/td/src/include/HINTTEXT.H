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
#define HT_PROFILE_ALL			BY_VERSION(30, 31)	/* Show all accumulated statistics */
#define HT_PROFILE_ONE_MODULE		BY_VERSION(31, 32)	/* Show statistics for a single module */
#define HT_PROFILE_CURRENT		BY_VERSION(32, 33)	/* Remove statistics for highlighted area and rescale */
#define HT_PROFILE_STATISTICS		BY_VERSION(33, 34)	/* Set which statistics to display */
#define HT_PROFILE_SORT			BY_VERSION(34, 35)	/* Specify how statistics list is to be sorted */
#define HT_PROFILE_BY_COUNT		BY_VERSION(35, 36)	/* Sort by time or count */
#define HT_PROFILE_DISPLAY		BY_VERSION(36, 37)	/* Specify how statistics are going to be displayed */
#define HT_PROFILE_FILTER		BY_VERSION(37, 38)	/* Specify what subset of the complete statistics to display */
#define HT_AREAS_SORT			BY_VERSION(38, 39)	/* Select method of sorting statistics for display */
#define HT_PROFILE_REMOVE		BY_VERSION(39, 40)	/* Remove this area from subsequent collection runs */
#define HT_PROFILE_MODULE		BY_VERSION(40, 41)	/* Show source code for highlighted area */
#define HT_FILE_APPEND			BY_VERSION(41, 42)	/* Append to existing statistics print file */
#define HT_FILE_OVERWRITE		BY_VERSION(42, 43)	/* Overwrite contents of existing print file */
#define HT_FILE_CANCEL			BY_VERSION(43, 44)	/* Cancel print to file, leave original file intact */
#define HT_AREA_NO_CALLERS		BY_VERSION(44, 46)	/* Do not do any stack tracing for this area */
#define HT_AREA_ONE_CALLER		BY_VERSION(45, 47)	/* Keep track of caller to this routine */
#define HT_AREA_ALL_CALLERS		BY_VERSION(46, 48)	/* Keep track of all callers to this routine */
#define HT_AREA_TIMING			BY_VERSION(47, 49)	/* Set whether sub area times are added to this area */
#define HT_AREAS_BY_NAME		BY_VERSION(48, 50)	/* Sort areas alphabetically by name */
#define HT_AREAS_BY_ADDRESS		BY_VERSION(49, 51)	/* Sort areas by ascending address in program */
#define HT_AREAS_ADD			BY_VERSION(50, 52)	/* Add new areas */
#define HT_AREAS_REMOVE			BY_VERSION(51, 53)	/* Remove areas */
#define HT_AREAS_INSPECT		BY_VERSION(52, 54)	/* Show source code for highlighted routine */
#define HT_AREA_OPERATION		BY_VERSION(53, 55)	/* Specify what happens when this area is hit */
#define HT_AREAS_ALL			BY_VERSION(54, 56)	/* Add or delete all areas */
#define HT_AREAS_MODULE			BY_VERSION(55, 57)	/* Add or delete all areas in a module */
#define HT_AREAS_ROUTINE		BY_VERSION(56, 58)	/* Add or delete a routine */
#define HT_CHANGE_ALL			BY_VERSION(57, 62)	/* Add or remove all areas/routines */
#define HT_CHANGE_WITH_SOURCE		BY_VERSION(58, 63)	/* Add or remove all modules that have source code */
#define HT_CHANGE_IN_MODULE		BY_VERSION(59, 64)	/* Add or remove all routines in this module */
#define HT_CHANGE_EVERY_LINE		BY_VERSION(60, 65)	/* Add or remove all lines in this module */
#define HT_CHANGE_LINES_IN_ROUTINE	BY_VERSION(61, 66)	/* Add or remove all lines in the current routine */
#define HT_CHANGE_CURRENT_ROUTINE	BY_VERSION(62, 67)	/* Add or remove current routine */
#define HT_CHANGE_THIS_LINE		BY_VERSION(63, 68)	/* Add or remove area for current line cursor is on */
#define HT_MODULE_TIMING		BY_VERSION(64, 72)	/* Set whether clock ticks are counted for calls from this area */
#define HT_MODULE_LINE			BY_VERSION(65, 73)	/* Display a line number in source file */
#define HT_MODULE_SEARCH		BY_VERSION(66, 74)	/* Search for a text string */
#define HT_MODULE_NEXT			BY_VERSION(67, 75)	/* Search for next occurrence of a string */
#define HT_MODULE_ADD			BY_VERSION(68, 76)	/* Add one or more routines to areas list */
#define HT_MODULE_REMOVE		BY_VERSION(69, 77)	/* Remove one or more routines from areas list */
#define HT_MODULE_OPERATION		BY_VERSION(70, 78)	/* Specify what happens when this area is entered */
#define HT_MODULE_CALLERS		BY_VERSION(71, 79)	/* Specify whether stack calling info will be collected */
#define HT_MODULE_MODULE		BY_VERSION(72, 80)	/* Load a new module */
#define HT_MODULE_FILE			BY_VERSION(73, 81)	/* Load a new file in a multi-file module */
#define HT_MODULE_EDIT			BY_VERSION(74, 82)	/* Start external editor to modify the file */
#define HT_DISASSEMBLY_ORIGIN		BY_VERSION(75, 83)	/* Set to current program cs:ip location */
#define HT_DISASSEMBLY_GOTO		BY_VERSION(76, 84)	/* Set new address for disassembly */
#define HT_DISASSEMBLY_FOLLOW		BY_VERSION(77, 85)	/* Follow jump or call to destination */
#define HT_DISASSEMBLY_PREVIOUS		BY_VERSION(78, 86)	/* Return to previous displayed address */
#define HT_DISASSEMBLY_SOURCE		BY_VERSION(79, 87)	/* Show source code for current location */
#define HT_DISASSEMBLY_MIXED		BY_VERSION(80, 88)	/* Cycle through disassembly display modes */
#define HT_FILES_COLLECTION		BY_VERSION(81, 89)	/* Toggle collection of file activity */
#define HT_FILES_DETAIL			BY_VERSION(82, 90)	/* Toggle collected of detailed file activity information */
#define HT_FILES_WHEN_FULL		BY_VERSION(83, 91)	/* Select what to do when collection buffer is full */
#define HT_FILES_GRAPH			BY_VERSION(84, 92)	/* Show activity as a time-ordered histogram */
#define HT_FILES_PER_FILE		BY_VERSION(85, 93)	/* Show activity on a per-file basis */
#define HT_FILES_BY_START		BY_VERSION(86, 94)	/* Sort activity by time of file operation */
#define HT_FILES_BY_DURATION		BY_VERSION(87, 95)	/* Sort activity by duration of file operation */
#define HT_FILES_SORT			BY_VERSION(88, 96)	/* Specify how file activity information will be sorted */
#define HT_FILES_DISPLAY		BY_VERSION(89, 97)	/* Specify how file activity will be displayed */
#define HT_SCREEN_25_LINES		BY_VERSION(90, 98)	/* Set screen to 25 lines */
#define HT_SCREEN_43_LINES		BY_VERSION(91, 99)	/* Set screen to 43/50 lines */
#define HT_MACRO_CREATE			BY_VERSION(92, 100)	/* Create a new keystroke macro */
#define HT_MACRO_STOP			BY_VERSION(93, 101)	/* Stop recording a keystroke macro */
#define HT_MACRO_REMOVE			BY_VERSION(94, 102)	/* Remove a keystroke macro */
#define HT_MACRO_DELETE_ALL		BY_VERSION(95, 103)	/* Remove all keystroke macros */
#define HT_NAME_WIDTH			BY_VERSION(96, 104)	/* Specify number of characters to display from program variable names */
#define HT_SCREEN_SWAPPING		BY_VERSION(97, 105)	/* Set the display update mode */
#define HT_SCREEN_LINES			BY_VERSION(98, 106)	/* Set the number of screen lines */
#define HT_TAB_SIZE			BY_VERSION(99, 107)	/* Set the tab column width */
#define HT_SAVE_OPTIONS			BY_VERSION(100, 108)	/* Save all configuration information */
#define HT_SAVE_LAYOUT			BY_VERSION(101, 109)	/* Save window layout only */
#define HT_SAVE_MACROS			BY_VERSION(102, 110)	/* Save keystroke macros only */
#define HT_OPTIONS_MACROS		BY_VERSION(103, 111)	/* Create or remove keystroke macros */
#define HT_OPTIONS_DISPLAY		BY_VERSION(104, 112)	/* Set the appearance of the screen display */
#define HT_OPTIONS_PATH			BY_VERSION(105, 113)	/* Specify directories to search for source files */
#define HT_RUN_ARGUMENTS		BY_VERSION(106, 114)	/* Set command line arguments for profiled program */
#define HT_OPTIONS_SAVE			BY_VERSION(107, 115)	/* Save the current configuration to disk */
#define HT_OPTIONS_RESTORE		BY_VERSION(108, 116)	/* Restore a configuration from disk */
#define HT_VIEW_MODULE			BY_VERSION(109, 117)	/* Open a module window */
#define HT_VIEW_PROFILE			BY_VERSION(110, 118)	/* Open a statistics window */
#define HT_VIEW_CALLERS			BY_VERSION(111, 119)	/* Open a callers window */
#define HT_VIEW_OVERLAYS		BY_VERSION(112, 120)	/* Open an overlay window */
#define HT_VIEW_INTERRUPTS		BY_VERSION(113, 121)	/* Open an interrupt window */
#define HT_VIEW_FILES			BY_VERSION(114, 122)	/* Open a file activity window */
#define HT_VIEW_AREAS			BY_VERSION(115, 123)	/* Open an areas window */
#define HT_VIEW_ROUTINES		BY_VERSION(116, 124)	/* Open a routines window */
#define HT_VIEW_DISASSEMBLY		BY_VERSION(117, 125)	/* Open a disassembly window */
#define HT_USER_SCREEN			BY_VERSION(118, 126)	/* Look at the screen of the program being profiled */
#define HT_RUN_COUNT			BY_VERSION(119, 127)	/* Set program run count for cumulative statistics */
#define HT_CLOCK_SPEED			BY_VERSION(120, 128)	/* Set clock speed in ticks per second */
#define HT_MOST_AREAS			BY_VERSION(121, 129)	/* Set the maximum number of areas allowed */
#define HT_PROFILE_MODE			BY_VERSION(122, 131)	/* Set profiling mode to active/passive */
#define HT_COLLECT_CALLERS		BY_VERSION(123, 132)	/* Specify whether calling information will be collected */
#define HT_COLLECT_FILES		BY_VERSION(124, 133)	/* Specify whether file activity information will be collected */
#define HT_COLLECT_INTERRUPTS		BY_VERSION(125, 134)	/* Specify whether interrupt activity information will be collected */
#define HT_COLLECT_OVERLAYS		BY_VERSION(126, 135)	/* Specify whether overlay activity information will be collected */
#define HT_PROFILING_OPTIONS		BY_VERSION(127, 136)	/* Set the various profiling collection options */
#define HT_ACCUMULATION			BY_VERSION(128, 137)	/* Toggle whether statistics are being collected */
#define HT_DELETE_ALL			BY_VERSION(129, 138)	/* Clear all collected profiling statistics */
#define HT_STATISTICS_SAVE		BY_VERSION(130, 139)	/* Save the current profiling statistics to a disk file */
#define HT_STATISTICS_RESTORE		BY_VERSION(131, 140)	/* Restore the current profiling statistics from a disk file */
#define HT_PRINT_STATISTICS		BY_VERSION(132, 141)	/* Generate a statistics report for entire program */
#define HT_PRINT_MODULE			BY_VERSION(133, 142)	/* Generate a statistics report for a single module */
#define HT_PRINT_TO			BY_VERSION(134, 143)	/* Set options for printing a statistics report. The dialog uses 134 and the menu 135; the other way would fit the texts (bug (read, not run): read, not run) */
#define HT_PRINT_OPTIONS		BY_VERSION(135, 144)	/* Specify whether reports will go to the printer or a file */
#define HT_PRINT_GRAPHICS		BY_VERSION(136, 145)	/* Specify whether reports will use graphics character */
#define HT_PRINT_WIDTH			BY_VERSION(137, 146)	/* Specify the maximum number of columns in a report */
#define HT_PRINT_HEIGHT			BY_VERSION(138, 147)	/* Specify the number of lines in a report page */
#define HT_RUN_RUN			BY_VERSION(139, 148)	/* Run the program and collect performance statistics */
#define HT_RUN_RESET			BY_VERSION(140, 149)	/* Reload the program being profiled */
#define HT_FILE_OPEN			BY_VERSION(141, 150)	/* Load a new program to profile */
#define HT_FILE_CHANGE_DIR		BY_VERSION(142, 151)	/* Change to a new current directory */
#define HT_FILE_GET_INFO		BY_VERSION(143, 152)	/* Display information about program being profiled */
#define HT_FILE_DOS_SHELL		BY_VERSION(144, 153)	/* Run the DOS command processor */
#define HT_FILE_QUIT			BY_VERSION(145, 154)	/* Exit from Turbo Profiler */
#define HT_MENU_SYSTEM			BY_VERSION(146, 155)	/* System menu */
#define HT_ABOUT			BY_VERSION(147, 156)	/* Display the copyright message */
#define HT_WINDOW_PICK			BY_VERSION(148, 157)	/* Pick new current window from list */
#define HT_WINDOW_NEXT			BY_VERSION(149, 158)	/* Go to next window */
#define HT_WINDOW_ZOOM			BY_VERSION(150, 159)	/* Zoom or unzoom the current window */
#define HT_WINDOW_NEXT_PANE		BY_VERSION(151, 160)	/* Move to next pane in window */
#define HT_WINDOW_MOVE			BY_VERSION(152, 161)	/* Move or change size of window */
#define HT_WINDOW_ICONIZE		BY_VERSION(153, 162)	/* Iconize or restore the current window */
#define HT_WINDOW_CLOSE			BY_VERSION(154, 163)	/* Remove current window */
#define HT_WINDOW_UNDO_CLOSE		BY_VERSION(155, 164)	/* Restore last erased window */
#define HT_DESKTOP_RESTORE		BY_VERSION(156, 165)	/* Restore standard window arrangement */
#define HT_DESKTOP_REPAINT		BY_VERSION(157, 166)	/* Redisplay entire screen */
#define HT_MENU_FILE			BY_VERSION(158, 167)	/* File oriented functions */
#define HT_MENU_VIEW			BY_VERSION(159, 168)	/* Open a new window */
#define HT_MENU_RUN			BY_VERSION(160, 169)	/* Run the program being profiled */
#define HT_MENU_STATISTICS		BY_VERSION(161, 170)	/* Adjust collection of performance statistics */
#define HT_MENU_PRINT			BY_VERSION(162, 171)	/* Generate reports to a file or printer */
#define HT_MENU_WINDOW			BY_VERSION(163, 172)	/* Manipulate windows and their contents */
#define HT_MENU_OPTIONS			BY_VERSION(164, 173)	/* Set display, macro, configuration options */
#define HT_OK				BY_VERSION(165, 174)	/* Accept current settings and proceed */
#define HT_CANCEL			BY_VERSION(166, 175)	/* Cancel dialog box without changing settings */
#define HT_HELP				BY_VERSION(167, 178)	/* Get help on this dialog */
#define HT_INTERRUPTS_COLLECTION	BY_VERSION(168, 179)	/* Toggle whether statistics are collected for this interrupt */
#define HT_CALLERS_STACK		BY_VERSION(169, 180)	/* Set how much routine caller tracking to perform */
#define HT_CALLERS_AREAS		BY_VERSION(170, 181)	/* Set which routines to set caller tracking for */
#define HT_MODULE_GOTO			BY_VERSION(171, 182)	/* Display a routine or code address */
#define HT_FILES_KIND			BY_VERSION(172, 183)	/* Specify how file statistics will be displayed */
#define HT_AREA_CALLERS			BY_VERSION(173, 184)	/* Set how much stack calling information to gather */
#define HT_AREAS_OPTIONS		BY_VERSION(174, 185)	/* Set options controlling area behavior */
#define HT_SAVE_NAME			BY_VERSION(175, 186)	/* Enter file name for saved configuration */
#define HT_ENTER_ITEM			BY_VERSION(176, 187)	/* Enter item prompted for in dialog title */
#define HT_PICK_DIRECTORY		BY_VERSION(177, 188)	/* Pick a new directory */
#define HT_ENTER_FILE			BY_VERSION(178, 189)	/* Enter a file name */
#define HT_PICK_FILE			BY_VERSION(179, 190)	/* Pick a file name */
#define HT_PICK_ITEM			BY_VERSION(180, 191)	/* Pick an item from the list */
#define HT_MENU_HELP			BY_VERSION(181, 192)	/* Get online help */
#define HT_HELP_INDEX			BY_VERSION(182, 193)	/* Show index for online help */
#define HT_HELP_PREVIOUS		BY_VERSION(183, 194)	/* Show previous online help screen */
#define HT_HELP_ON_HELP			BY_VERSION(184, 195)	/* How to use online help */
#define HT_WINDOW_GO			BY_VERSION(185, 196)	/* Go to the highlighted window */
#define HT_VIEW_FILE			BY_VERSION(186, 197)	/* Open a file window */
#define HT_TEXT_LINE			BY_VERSION(187, 198)	/* Got to a line number in file */
#define HT_TEXT_SEARCH			BY_VERSION(188, 199)	/* Search for a text string */
#define HT_TEXT_NEXT			BY_VERSION(189, 200)	/* Search for next occurrence of string */
#define HT_TEXT_FILE			BY_VERSION(190, 201)	/* Load a new file */
#define HT_TEXT_EDIT			BY_VERSION(191, 202)	/* Start external editor to modify the file */
#define HT_VIEW_COVERAGE		BY_VERSION(192, 203)	/* Open a coverage window */
#define HT_COVERAGE_ALL			BY_VERSION(193, 204)	/* Do coverage analysis on all modules */
#define HT_COVERAGE_CLEAR		BY_VERSION(194, 205)	/* Clear coverage analysis spec list */
#define HT_COVERAGE_ADD			BY_VERSION(195, 206)	/* Add a module to the coverage analysis spec list */
#define HT_COVERAGE_REMOVE		BY_VERSION(196, 207)	/* Remove a module from the coverage analysis spec list */
#define HT_COVERAGE_DELETE_ITEM		BY_VERSION(197, 208)	/* Delete this item from the coverage analysis spec list */
#define HT_COVERAGE_INSPECT		BY_VERSION(198, 209)	/* View source code for this block */
#ifdef BC30
#define HT_PROFILE_MESSAGES		30	/* Specify whether to profile window messages or normal areas */
#define HT_AREA_WINDOW_PROCEDURE	45	/* Area is start of Window procedure */
#define HT_AREAS_DELETE_ALL		59	/* Delete all areas */
#define HT_AREAS_DELETE_MODULE		60	/* Delete all routines in a module */
#define HT_AREAS_DELETE_ONE		61	/* Delete this area */
#define HT_AREA_IS_WINDOW_PROCEDURE	69	/* Indicate that this area is a window procedure */
#define HT_AREA_MESSAGES		70	/* Set which window messages to collect statistics for */
#define HT_AREAS_MESSAGES		71	/* Set which window messages to collect statistics for */
#define HT_OPTIONS_WINDOW_PROCEDURES	130	/* Set the maximum number of window procedure areas */
#define HT_YES				176	/* Confirm request and proceed */
#define HT_NO				177	/* Deny request and proceed */
#define HT_MESSAGES_REMOVE		210	/* Select a message to remove */
#define HT_MESSAGES_NAME		211	/* Enter message name to profile */
#define HT_MESSAGES_DELETE		212	/* Delete highlighted message */
#define HT_MESSAGES_DELETE_ALL		213	/* Remove all messages */
#define HT_MESSAGES_ADD_ALL		214	/* Add all messages */
#define HT_MESSAGES_ADD			215	/* Add named message */
#define HT_MESSAGES_CLASS		216	/* Choose whether to profile a class of messages */
#define HT_MESSAGES_PICK		217	/* Choose which messages and classes to profile */
#define HT_CLIP_PASTE_AND_ACCEPT	218	/* Paste text from list and accept previous dialog */
#define HT_AREAS_OPERATION		219	/* Set operation to perform when area entered */
#define HT_DLL_PICK			220	/* Pick a DLL or program to load symbols for */
#define HT_DLL_LOAD			221	/* Load symbols for highlighted DLL or program */
#define HT_PICK_MODULE			222	/* Pick a source module to load */
#define HT_MODULE_LOAD			223	/* Load the highlighted source module */
#define HT_COVERAGE_MAXIMUM		224	/* Set the maximum coverage area count */
#define HT_COVERAGE_MODULE		225	/* Position module window to current area */
#define HT_COVERAGE_DISPLAY		226	/* Select method of displaying coverage areas */
#define HT_COVERAGE_POSITION		227	/* Position module window to current area */
#define HT_COVERAGE_WHICH		228	/* Choose which areas to display */
#define HT_COVERAGE_GROUPING		229	/* Choose summary grouping */
#define HT_COVERAGE_SORT		230	/* Choose sorting of coverage areas */
#define HT_COVERAGE_OPTIONS		231	/* Specify how coverage areas will be displayed */
#define HT_PRINT_FILE_NAME		232	/* Specify output file name for reports */
#endif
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
/* From here on 3.0 has the texts at other numbers, and TD286.EXE's table has none of those for Windows. A 0 stands for a text that is not there */
#if !defined(BC30)
#define BY_PROGRAM(before, in286, from30)	before
#elif defined(TD286)
#define BY_PROGRAM(before, in286, from30)	in286
#else
#define BY_PROGRAM(before, in286, from30)	from30
#endif
#define HT_SELECTOR_VALUE		BY_PROGRAM(0, 0, 217)	/* Specify a new selector value to display */
#define HT_SELECTOR_EXAMINE		BY_PROGRAM(0, 0, 218)	/* Examine code or data in segment */
#define HT_FILE_SYMBOL_LOAD		BY_PROGRAM(217, 217, 219)	/* Load a new symbol table */
#define HT_FILE_RELOCATE		BY_PROGRAM(218, 218, 220)	/* Specify a new segment base for a symbol table */
#define HT_CODE_FROM_NEAR		BY_PROGRAM(219, 219, 221)	/* Set code pane to near address at cursor */
#define HT_CODE_FROM_FAR		BY_PROGRAM(220, 220, 222)	/* Set code pane to far address at cursor */
#define HT_DATA_FROM_OFFSET		BY_PROGRAM(221, 221, 223)	/* Set data pane to new offset at cursor */
#define HT_DATA_FROM_FAR		BY_PROGRAM(222, 222, 224)	/* Set data pane to new segment:offset at cursor */
#define HT_DATA_FROM_SEGMENT		BY_PROGRAM(223, 223, 225)	/* Set data pane to segment:0 at cursor */
#define HT_MENU_SYSTEM			BY_PROGRAM(224, 224, 226)	/* System menu */
#define HT_ABOUT			BY_PROGRAM(225, 225, 227)	/* Get information about Turbo Debugger */
#define HT_OK				BY_PROGRAM(226, 226, 228)	/* Accept current settings and proceed */
#define HT_CANCEL			BY_PROGRAM(227, 227, 229)	/* Cancel dialog box without changing settings */
#define HT_YES				BY_PROGRAM(0, 228, 230)	/* Confirm request and proceed */
#define HT_NO				BY_PROGRAM(0, 229, 231)	/* Deny request and proceed */
#define HT_HELP				BY_PROGRAM(228, 230, 232)	/* Get help on this dialog */
#define HT_SAVE_CONFIGURATION		BY_PROGRAM(229, 231, 233)	/* Save configuration information to a file */
#define HT_SAVE_NAME			BY_PROGRAM(230, 232, 234)	/* Enter file name for saved configuration */
#define HT_PICK_ITEM			BY_PROGRAM(231, 233, 235)	/* Pick an item from the list */
#define HT_ENTER_ITEM			BY_PROGRAM(232, 234, 236)	/* Enter item prompted for in dialog title */
#define HT_WINDOW_GO			BY_PROGRAM(233, 235, 237)	/* Go to the highlighted window */
#define HT_MENU_HELP			BY_PROGRAM(234, 236, 238)	/* Get online help */
#define HT_HELP_INDEX			BY_PROGRAM(235, 237, 239)	/* Show index for online help */
#define HT_HELP_PREVIOUS		BY_PROGRAM(236, 238, 240)	/* Show previous online help screen */
#define HT_HELP_ON_HELP			BY_PROGRAM(237, 239, 241)	/* How to use online help */
#define HT_BREAK_SET_HARDWARE		BY_PROGRAM(238, 240, 242)	/* Set a hardware breakpoint */
#define HT_PANE_CONTENTS		BY_PROGRAM(239, 241, 243)	/* Set what to show in this pane */
#define HT_VARIABLE_CATEGORY		BY_PROGRAM(240, 242, 244)	/* Choose variable category to display */
#define HT_GLOBALS_WATCH		BY_PROGRAM(241, 243, 245)	/* Add variable under cursor to watches window */
#define HT_LOCALS_WATCH			BY_PROGRAM(242, 244, 246)	/* Add variable under cursor to watches window */
#define HT_HEAP_DISPLAY			BY_PROGRAM(243, 245, 247)	/* Display one of the Windows allocation information lists */
#define HT_HEAP_LIST			BY_PROGRAM(244, 0, 249)	/* Select which allocation list to display */
#define HT_HEAP_START			BY_PROGRAM(245, 0, 250)	/* Set where to starting displaying heap */
#define HT_HEAP_HANDLE			BY_PROGRAM(246, 0, 251)	/* Enter starting global handle */
#define HT_MESSAGES_ADD_WINDOW		BY_PROGRAM(247, 0, 252)	/* Add a window procedure or handle to message watch list */
#define HT_MESSAGES_REMOVE_WINDOW	BY_PROGRAM(248, 0, 253)	/* Remove the highlighted window from the message watch list */
#define HT_MESSAGES_DELETE_WINDOWS	BY_PROGRAM(249, 0, 254)	/* Remove all windows from the message watch list */
#define HT_MESSAGES_ERASE_LOG		BY_PROGRAM(250, 0, 255)	/* Erase the message log */
#define HT_MESSAGES_ADD			BY_PROGRAM(251, 0, 256)	/* Add a message or class to log or break on */
#define HT_MESSAGES_ACTION		BY_PROGRAM(252, 0, 257)	/* Choose action when message occurs */
#define HT_MESSAGES_REMOVE		BY_PROGRAM(253, 0, 258)	/* Remove the highlighted message or class */
#define HT_MESSAGES_DELETE_ALL		BY_PROGRAM(254, 0, 259)	/* Remove all messages and classes */
#define HT_VIEW_MESSAGES		BY_PROGRAM(255, 246, 248)	/* Open a Windows messages window */
#define HT_MESSAGES_IDENTIFIER		BY_PROGRAM(256, 0, 260)	/* Enter identifier for class, window or handle */
#define HT_MESSAGES_SPECIFY_BY		BY_PROGRAM(257, 0, 261)	/* Choose how to specify a window */
#define HT_MESSAGES_NAME		BY_PROGRAM(258, 0, 262)	/* Enter message name or number */
#define HT_MESSAGES_CLASS		BY_PROGRAM(259, 0, 263)	/* Specify a class of messages */
#define HT_MESSAGES_TO_LOG		BY_PROGRAM(260, 0, 264)	/* Toggle logging to log window */
#define HT_DLL_PICK			BY_PROGRAM(261, 0, 265)	/* Pick a DLL or program to load symbols for */
#define HT_DLL_LOAD			BY_PROGRAM(262, 0, 266)	/* Load symbols for highlighted DLL or program */
#define HT_DLL_STARTUP			BY_PROGRAM(263, 0, 267)	/* Specify whether to debug DLL startup code */
#define HT_DLL_NAME			BY_PROGRAM(264, 0, 268)	/* Enter name of DLL not already loaded */
#define HT_DLL_ADD			BY_PROGRAM(265, 0, 269)	/* Add named DLL to list */
#define HT_DLL_SYMBOLS			BY_PROGRAM(266, 0, 270)	/* Choose whether to load symbols for DLL or program */
#define HT_PICK_MODULE			BY_PROGRAM(267, 0, 271)	/* Pick a source module to load */
#define HT_MODULE_LOAD			BY_PROGRAM(268, 0, 272)	/* Load the highlighted source module */
#define HT_VIEW_CLIPBOARD		BY_PROGRAM(0, 247, 273)	/* Open a clipboard window */
#define HT_EDIT_COPY_PASTE		BY_PROGRAM(0, 248, 274)	/* Copy and paste items */
#define HT_EDIT_COPY			BY_PROGRAM(0, 249, 275)	/* Copy item */
#define HT_EDIT_PASTE			BY_PROGRAM(0, 250, 276)	/* Paste item */
#define HT_CLIP_INSPECT			BY_PROGRAM(0, 251, 277)	/* Inspect clipboard item */
#define HT_CLIP_REMOVE			BY_PROGRAM(0, 252, 278)	/* Delete item from clipboard */
#define HT_CLIP_DELETE_ALL		BY_PROGRAM(0, 253, 279)	/* Clear clipboard */
#define HT_BREAK_GROUP			BY_PROGRAM(0, 254, 280)	/* Manipulate a group of breakpoints */
#define HT_BREAK_ADD_CONDITION		BY_PROGRAM(0, 255, 281)	/* Add a condition expression */
#define HT_BREAK_DELETE_CONDITION	BY_PROGRAM(0, 256, 282)	/* Delete a condition expression */
#define HT_BREAK_HARDWARE_OPTIONS	BY_PROGRAM(0, 257, 283)	/* Set hardware breakpoint options */
#define HT_BREAK_ADD_ACTION		BY_PROGRAM(0, 258, 284)	/* Add an action expression */
#define HT_BREAK_DELETE_ACTION		BY_PROGRAM(0, 259, 285)	/* Delete an action expression */
#define HT_BREAK_GROUP_ID		BY_PROGRAM(0, 260, 286)	/* Set breakpoint group ID */
#define HT_BREAK_CONDITIONS		BY_PROGRAM(0, 261, 287)	/* Select a breakpoint condition and action */
#define HT_BREAK_CHANGE_CONDITIONS	BY_PROGRAM(0, 262, 288)	/* Change the highlighted condition or action */
#define HT_BREAK_NEW_CONDITIONS		BY_PROGRAM(0, 263, 289)	/* Add a new condition and action */
#define HT_BREAK_DELETE_CONDITIONS	BY_PROGRAM(0, 264, 290)	/* Delete the highlighted condition and action */
#define HT_GROUP_MODULE_OR_CLASS	BY_PROGRAM(0, 265, 291)	/* Pick a module or class to add routines as a group */
#define HT_GROUP_CLASS_OR_MODULE	BY_PROGRAM(0, 266, 292)	/* Choose class or module list */
#define HT_GROUP_PICK			BY_PROGRAM(0, 267, 293)	/* Pick a group */
#define HT_GROUP_ADD			BY_PROGRAM(0, 268, 294)	/* Add a new group */
#define HT_GROUP_DELETE			BY_PROGRAM(0, 269, 295)	/* Delete the highlighted group */
#define HT_GROUP_ENABLE			BY_PROGRAM(0, 270, 296)	/* Enable the highlighted group */
#define HT_GROUP_DISABLE		BY_PROGRAM(0, 271, 297)	/* Disable the highlighted group */
#define HT_CLIP_PASTE_AND_ACCEPT	BY_PROGRAM(0, 272, 298)	/* Paste text from list and accept previous dialog */
#define HT_CLIP_FREEZE			BY_PROGRAM(0, 273, 299)	/* Make highlighted clipboard item not dynamically updated */
#define HT_CLIP_PASTE			BY_PROGRAM(0, 274, 300)	/* Paste text from clipboard */
#define HT_CLIP_PICK			BY_PROGRAM(0, 275, 301)	/* Pick an item from the clipboard list */
#define HT_CLIP_FORMAT			BY_PROGRAM(0, 276, 302)	/* Select format to paste item */
#define HT_CLIP_CHOOSE_ITEM		BY_PROGRAM(0, 277, 303)	/* Choose and format item from clipboard */
#define HT_CLIP_PUT			BY_PROGRAM(0, 278, 304)	/* Put item in log */
#endif

#ifdef TD286
#define LOADS_DS	huge		/* Turbo C 2.01 has no _loadds */
#else
#define LOADS_DS	far _loadds
#endif
void LOADS_DS hintText(char far *to, int n);	/* copies one of them */

#endif
