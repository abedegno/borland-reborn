/* target: ovr122 */
/* opts: -mm -p -Y -O -Z -d -y -zRHINTTEXT_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* HINTTEXT.C: the texts for the last line of the screen, in the order of the menus and dialogs that use them.
   match: with their typing errors */
#include "HINTS.H"

char hintNoText[] = "";

/* the menus */
char hintSystem[] = "System commands and transfer programs";
char hintFileMenu[] = "File-management commands (Open, New, Save, etc.)";
char hintEditMenu[] = "Cut-and-paste editing commands";
char hintSearchMenu[] = "Text and error search commands";
char hintRunMenu[] = "Execute or single-step through a program";
char hintCompileMenu[] = "Compile or link programs";
char hintDebugMenu[] = "Inspect, evaluate, set breakpoints and watches";
char hintProjectMenu[] = "Project management commands: add, delete, view project files";
char hintOptionsMenu[] = "Set defaults for IDE, compiler, debugger; define transfer programs";
char hintWindowMenu[] = "Open, arrange, and list windows";
char hintHelpMenu[] = "Get online help";
char hintAbout[] = "Show version and copyright information";
char hintClearDesktop[] = "Close all windows on the desktop, clear history lists";
char hintRepaintDesktop[] = "Redraw the screen";
char hintTransferTo[] = "Transfer to this program";
char hintOpen[] = "Locate and open a file";
char hintNew[] = "Create a new file in a new Edit window";
char hintSave[] = "Save the file in the active window";
char hintSaveAs[] = "Save the current file under a different name, directory, or drive";
char hintSaveAll[] = "Save all modified files";
char hintChangeDir[] = "Choose a new default directory";
#ifdef TC101
char hintPrint[] = "Print the file in the active window";
#else
char hintPrint[] = "Print the contents of the active window";
#endif
char hintGetInfo[] = "Show status information";
char hintDosShell[] = "Temporarily exit to DOS";
#ifdef TC101
char hintQuit[] = "Exit Turbo C++ ";
char hintRestoreLine[] = "Cancel edits to the last modified line";
#else
char hintQuit[] = "Exit Borland C++ ";
char hintUndo[] = "Undo last editor action";
char hintRedo[] = "Redo last editor action";
#endif
char hintCut[] = "Remove the selected text and put it in the Clipboard";
char hintCopy[] = "Copy the selected text and put it in the Clipboard";
char hintPaste[] = "Insert selected text from the Clipboard at the cursor position";
char hintCopyExample[] = "Copy program example from the Help window into the Clipboard";
char hintShowClipboard[] = "Open the Clipboard window";
char hintClear[] = "Remove the selected text but do not put it in the Clipboard";
char hintFind[] = "Search for text";
char hintReplace[] = "Search for text and replace it with new text";
char hintSearchAgain[] = "Repeat the last Find or Replace command";
char hintGoToLineNumber[] = "Move cursor to a specific line number";
char hintPreviousError[] = "Move the cursor to the position of the previous error";
char hintNextError[] = "Move the cursor to the position of the next error";
char hintLocateFunction[] = "Search for a function declaration while debugging";
char hintRun[] = "Run the current program";
char hintProgramReset[] = "Halt debugging session and release memory";
char hintGoToCursor[] = "Run program from the run bar to the cursor position";
char hintTraceInto[] = "Execute next statement, stopping within the current function";
char hintStepOver[] = "Execute next statement, skipping over the current function";
char hintArguments[] = "Set command-line arguments to be passed to program";
char hintCompileToObj[] = "Compile source file to target file";
char hintMakeExeFile[] = "Bring .EXE file up-to-date by compiling and linking";
char hintLinkExeFile[] = "Link .OBJ and .LIB files without performing a Make";
char hintBuildAll[] = "Rebuild all files";
char hintRemoveMessages[] = "Clear all messages from the Message window";
char hintInspect[] = "Opens an Inspector window to examine values in a data element";
char hintEvaluateModify[] = "Evaluate a variable or expression and display the value";
char hintCallStack[] = "Show the functions the program called to reach this point";
char hintWatches[] = "Add, delete, and edit watches";
char hintToggleBreakpoint[] = "Set or clear an unconditional breakpoint at the cursor position";
char hintBreakpoints[] = "Set conditional breakpoints, view and edit breakpoints";
char hintAddWatch[] = "Insert a watch expression into the Watch window";
char hintDeleteWatch[] = "Remove the current watch expression from the Watch window";
char hintEditWatch[] = "Edit the current watch expression in the Watch window";
char hintRemoveAllWatches[] = "Delete all watch expressions from the Watch window";
char hintOpenProject[] = "Load a project file and its desktop";
char hintCloseProject[] = "Close the current project and reload the default project";
char hintAddItem[] = "Add an item to the project";
char hintDeleteItem[] = "Delete an item from the project";
char hintLocalOptions[] = "Set or view file-by-file override options for project item";
char hintIncludeFiles[] = "View include files for project item";

/* Project|Add item */
#ifndef TC101
char hintAdd[] = "Add file to project items";
char hintAddItemDone[] = "Close the dialog box";
#endif
char hintFullMenus[] = "Use or don't use full set of menu commands";	/* 2.0 does not use it */

/* the menus */
char hintCompiler[] = "Set compiler defaults for code generation, error messages, and names";
char hintTransfer[] = "Create or change Transfer programs";
char hintMake[] = "Set make options";
char hintLinker[] = "Set linker options (e.g. map files, overlays)";
char hintDebugger[] = "Set debugging options (e.g. display swapping, inspector options)";
#ifdef TC101
char hintEnvironment[] = "Set environment, editor, and mouse preferences";
#else
char hintEnvironment[] = "Set environment, editor, mouse, and desktop preferences";
#endif
char hintDirectories[] = "Set paths for include files, libraries, and binary output files";
char hintSaveOptions[] = "Save all the settings you've made in the Options menu";
char hintLoadOptions[] = "Load file already created with the Save Options command";	/* nothing uses it */
char hintCodeGeneration[] = "Specify how compiler prepares object code (memory models, etc.)";
char hintCppOptions[] = "Specify how C++ compiler prepares object code";
char hintOptimizations[] = "Specify what optimizations compiler should perform";
char hintSource[] = "Specify source code related options";
#ifdef TC101
char hintMessages[] = "Specify how IDE handles errors";
#else
char hintMessages[] = "Specify how the IDE handles errors";
#endif
char hintNames[] = "Change the default segment, group, and class names";
#ifndef TC101
char hintEntryExitCode[] = "Change the entry/exit code generated for functions";
#endif
char hintPreferences[] = "Specify environment settings";
char hintEditor[] = "Specify editor settings";
char hintMouse[] = "Specify mouse settings";
#ifndef TC101
char hintDesktop[] = "Specify desktop settings";
#endif
char hintSizeMove[] = "Change the size or position of the active window";
char hintZoom[] = "Enlarge or restore the size of the active window";
char hintTile[] = "Arrange windows on desktop by tiling";
char hintCascade[] = "Arrange windows on desktop by cascading";
char hintNext[] = "Make the next window active";
char hintClose[] = "Close the active window";
char hintMessage[] = "Open the Message window";
char hintOutput[] = "Open the Output window";
char hintWatch[] = "Open the Watch window";
char hintUserScreen[] = "Switch to the full-screen user output";
char hintRegister[] = "Open the Register window";
char hintProject[] = "Open the Project Manager window";
char hintProjectNotes[] = "Open the Project Manager Note Book window";
char hintList[] = "Show a list of all open windows";
char hintContents[] = "Show table of contents for online Help";
char hintIndex[] = "Show index for online Help";
char hintTopicSearch[] = "Display help on the word at the cursor, or display the index";
char hintPreviousTopic[] = "Redisplay the last-viewed online Help screen";
char hintHelpOnHelp[] = "How to use online Help";

/* Options|Compiler|Code generation */
char hintOk[] = "Accept the settings in this dialog box";
char hintCancel[] = "Close the dialog box without making any changes";
#ifdef TC101
char hintDialogHelp[] = "View a help screen on this dialog box";
#else
char hintDialogHelp[] = "View a help screen about this dialog box";
#endif

/* File|Open */
char hintFileName[] = "Enter directory path and file mask";
char hintFileList[] = "Type for incremental search: lower for files, upper for directories";
char hintOpenFileOpen[] = "Open the specified file into a new editor window";
char hintOpenFileReplace[] = "Load the specified file into the active editor window";

/* a message with Yes, No and Cancel */
char hintYes[] = "Acknowledge and accept conditions of the message";
char hintNo[] = "Acknowledge but reject the conditions of the message";

/* a message with Retry and Cancel */
char hintRetry[] = "Retry the failed operation";

/* a message with two buttons */
char hintEnter[] = "Acknowledge and accept conditions of the message";

/* the help window */
char hintCrossRef[] = "View additional information about selected item";
char hintPrevious[] = "Review previous help topic";
char hintHelpWindowContents[] = "View help system table of contents";
char hintHelpWindowIndex[] = "View help system index table";
char hintHelpPage[] = "Use cursor keys to navigate through help topic";	/* nothing uses it */

/* asks for parameters of a transfer program ($PROMPT) */
char hintEnterProgramParameters[] = "Enter or edit command line to pass to transfer item";

/* File|Change dir */
char hintDirectoryName[] = "Enter drive and/or directory path";
char hintDirectoryTreeList[] = "Use cursor keys to navigate through directory tree";
char hintChdir[] = "Change to the specified directory";
char hintRevert[] = "Return to the original directory";

/* Search|Find */
char hintTextToFind[] = "Enter literal text or regular expression to search for";
char hintCaseSensitive[] = "Case of letters is significant during search";
char hintWholeWordsOnly[] = "Consider only whole words during search";
char hintRegularExpression[] = "Interpret search text as a regular expression";
char hintForward[] = "Search forward from origin";
char hintBackward[] = "Search backward from origin";
char hintGlobal[] = "Search from origin to the end of the edit buffer";
char hintSelectedText[] = "Search current selected block of edit buffer";
char hintFromCursor[] = "Start search from current cursor position";
char hintEntireScope[] = "Start search at beginning of scope";

/* Search|Replace */
char hintNewText[] = "Enter text to replace matching text with";
char hintPromptOnReplace[] = "Prompt before replacing text after every match";
char hintReplaceOk[] = "Find the first occurrence of the search text and replace it";
char hintReplaceChangeAll[] = "Find all occurrences of the search text and replace them";

/* the question at each text that Replace finds */
#ifndef TC101
char hintReplaceAskChangeAll[] = "Replace all remaining occurrences of the search text";
#endif

/* Search|Go to line number */
char hintEnterNewLineNumber[] = "Enter edit buffer line number to position cursor on";

/* Search|Locate function */
char hintFunctionName[] = "Enter name of function to locate";

/* Run|Arguments */
char hintProgramArguments[] = "Enter command line arguments to be passed to your program";

/* Debug|Inspect */
char hintInspectObject[] = "Enter name of program object to inspect";

/* a new value in an inspector window */
char hintModifyNewValue[] = "Enter new value for inspected object";

/* a range of an array in an inspector window */
char hintStartingIndex[] = "Enter start of index range";
char hintCount[] = "Enter number of items to inspect";

/* Debug|Evaluate/modify */
char hintExpression[] = "Enter expression to evaluate";
char hintResult[] = "Examine Result of expression";
char hintEvaluateNewValue[] = "Enter new value for expression";
char hintEvaluate[] = "Evaluate expression";
char hintModifyExpression[] = "Modify expression";

/* Debug|Call stack */
char hintCallStackList[] = "Use cursor keys to examine the Call Stack";
char hintWatchExpression[] = "Enter expression to add as watch";
char hintWatchNewExpression[] = "Enter new expression for watch";

/* Debug|Breakpoints */
char hintBreakpointList[] = "Use cursor keys to examine list of breakpoints";
char hintBreakpointsEdit[] = "Edit the currently selected breakpoint";
char hintBreakpointsDelete[] = "Delete the currently selected breakpoint";
char hintBreakpointsView[] = "Position cursor in source code at point of selected breakpoint";
char hintBreakAt[] = "Set breakpoint on a symbol";

/* its buttons Edit and, for a new one, New */
char hintCondition[] = "Enter expression which must be TRUE for breakpoint to take effect";
char hintPassCount[] = "Enter number of times BP conditions must be met before breaking";
char hintBreakFile[] = "Enter name of module to set breakpoint in";
char hintBreakLine[] = "Enter line number in module to set breakpoint on";
char hintBreakEditModify[] = "Modify the existing breakpoint";
char hintBreakEditNew[] = "Create a new breakpoint with the given characteristics";

/* its button At: a breakpoint at a function */
char hintBreakSymbol[] = "Enter program symbol to set breakpoint on";

/* Project|Local options */
char hintCommandLineOptions[] = "Command line parameters to pass to the item's translator";
char hintOutputPath[] = "The file generated by translating this item";
char hintProjectFileTranslatorsList[] = "Use cursor keys to examine available translators";
char hintItemOverlay[] = "Select whether this project item should be overlaid";
char hintItemNoDebugInfo[] = "Select whether debug information should be generated for this item";
char hintItemNoLink[] = "Select whether this item should be linked into the program";

/* Project|Include files */
char hintIncludeFilesList[] = "Use cursor keys to examine list of dependent (include) files";
char hintIncludesView[] = "Load the selected include file into an editor window for viewing";
char hintOverlayCode[] = "Generate overlay safe code";	/* 2.0 does not use it */

/* Options|Compiler|Code generation */
char hintWordAlignment[] = "Align noncharacter data at even addresses";
char hintMergeStrings[] = "Merge two strings when one matches another";
#ifdef TC101
char hintUnsignedCharacters[] = "Treat all char declarations as if they were signed char type";
#else
char hintUnsignedCharacters[] = "Treat all char declarations as if they were unsigned char type";
#endif

/* Options|Compiler|Entry/Exit Code */
char hintStandardStackFrame[] = "Generate a standard function entry and exit code";
char hintTestStackOverflow[] = "Check for a stack overflow at run time";

/* Options|Compiler|Code generation */
char hintModelTiny[] = "Use smallest memory model (64K available for code + data)";
char hintModelSmall[] = "Use small memory model (64K for code, 64K for static data)";
char hintModelMedium[] = "Use medium memory model (1Mb for code, 64K for static data)";
char hintModelCompact[] = "Use compact memory model (64K for code, 1Mb for static data)";
char hintModelLarge[] = "Use large memory model (1Mb for code, 1Mb for static data)";
char hintModelHuge[] = "Use largest memory model (1Mb for code, static data > 64K)";
char hintDefines[] = "Pass macro definitions to the preprocessor";
char hintCodeGenMore[] = "View further code generation options";

/* its button More...: Advanced Code Generation */
char hintFloatNone[] = "Don't use floating-point numbers";
char hintFloatEmulation[] = "Detect and use coprocessor, otherwise emulate the 8087/80287";
char hintFloat8087[] = "Generate direct 8087 inline code";
char hintFloat80287[] = "Generate direct 80287 inline code";

/* Options|Compiler|Entry/Exit Code */
char hintCallC[] = "Use C calling convention by default";
char hintCallPascal[] = "Use Pascal calling convention by default";

/* its button More...: Advanced Code Generation */
char hintCpu8086[] = "Generate code for the 8088/8086 instruction set only";
char hintCpu80186[] = "Use 80188/186 enhanced instructions";
char hintCpu80286[] = "Use 80286 enhanced instructions";
char hintGenerateUnderbars[] = "Add underscore character to start of global identifiers";
char hintLineNumbersDebugInfo[] = "Include line numbers in the object map file";
char hintDebugInfoInOBJs[] = "Include debugging information in object (.OBJ) files";

/* Options|Compiler|Code generation */
char hintTreatEnumsAsInts[] = "Treat enums as int - i.e. don't shorten to char when possible";

/* its button More...: Advanced Code Generation */
char hintFastFloatingPoint[] = "Generate code for fast floating point operations";

/* Options|Compiler|Code generation */
char hintSsNeverDs[] = "Generate code which doesn't assume that SS and DS are equal";
#ifndef TC101
char hintSsAlwaysDs[] = "Generate code which assumes that SS and DS are equal";
char hintSsByModel[] = "Memory model determines whether to assume SS and DS are equal";
#endif

#ifndef TC101
/* its button More...: Advanced Code Generation */
char hintAutomaticFarData[] = "Place data objects exceeding the threshold in far data segments";
char hintGenerateCOMDEFs[] = "Generate COMDEFs for uninitialized global data";
char hintFastHugePointers[] = "Use fast huge pointer arithmetic";
char hintFarDataThreshold[] = "Automatic far data generation minimum size";

/* Options|Compiler|Code generation */
char hintPreCompiledHeaders[] = "Generate and use pre-compiled headers";
#endif

/* Options|Compiler|C++ options */
#ifdef TC101
char hintVtablesSmart[] = "Let compiler choose placement of Virtual Tables";
char hintVtablesLocal[] = "Force Virtual Tables to be local";
char hintVtablesExternal[] = "Force Virtual Tables to be external";
char hintVtablesPublic[] = "Force Virtual Tables to be public";
#else
char hintVtablesSmart[] = "Let compiler choose placement of virtual tables";
char hintVtablesLocal[] = "Force virtual tables to be local";
char hintVtablesExternal[] = "Force virtual tables to be external";
char hintVtablesPublic[] = "Force virtual tables to be public";
#endif
char hintCppByExtension[] = "Use file extension to determine which compiler to use";
char hintCppAlways[] = "Always use the C++ compiler, regardless of file extension";
char hintOutLineInlineFunctions[] = "Force all functions to be generated 'out-of-line' (not inline)";
#ifndef TC101
char hintFarVirtualTables[] = "Force virtual table pointers to be far";
#endif

/* Options|Compiler|Optimizations */
char hintRegisterOptimization[] = "Suppress redundant load operations";
char hintJumpOptimization[] = "Eliminate redundant jumps and reorganize loops";
char hintRegistersNone[] = "Don't use register variables";
char hintRegistersKeyword[] = "Only allocate register variables when explicitly requested";
char hintRegistersAutomatic[] = "Let the compiler automatically determine when to use registers";
char hintForSize[] = "Optimize code to favor smaller size";
char hintForSpeed[] = "Optimize code to favor fast execution speed";

/* Options|Compiler|Source */
#ifdef TC101
char hintNestedComments[] = "Allow nested comments in Turbo C source files";
char hintBorlandCpp[] = "Recognize extended Turbo C keywords";
char hintAnsi[] = "Recognize only ANSI keywords (treat TC keywords as identifiers)";
#else
char hintNestedComments[] = "Allow nested comments in Borland C source files";
char hintBorlandCpp[] = "Recognize extended Borland C keywords";
char hintAnsi[] = "Recognize only ANSI keywords (treat BC++ keywords as identifiers)";
#endif
char hintUnixV[] = "Recognize UNIX System V keywords";
char hintKernighanAndRitchie[] = "Recognize keywords from the original K & R definition of C";
char hintIdentifierLength[] = "Enter significant length of indentifiers";

/* Options|Compiler|Messages */
char hintErrorsStopAfter[] = "Stop compiling after detecting a specified number of errors";
char hintWarningsStopAfter[] = "Stop compiling after detecting a specified number of warnings";
char hintDisplayWarnings[] = "Display or suppress warning messages";
char hintPortability[] = "Select portability messages to display";
char hintAnsiViolations[] = "Select ANSI-violation messages to display";
char hintCppWarnings[] = "Select C++ warning messages to display";
char hintFrequentErrors[] = "Select common messages to display";

/* Portability Warnings */
char hintWarnRpt[] = "Source assigned a pointer to a non-pointer";
char hintWarnCpt[] = "Source compared a pointer and non-pointer";
char hintWarnRng[] = "Source compared a constant outside of allowed range";
char hintWarnCln[] = "A decimal constant > 32767 without L after it";
char hintWarnSig[] = "Conversion from long or unsigned long to int or unsigned int";
char hintWarnUcp[] = "char pointer converted to unsigned char pointer, or vice versa";

/* ANSI Violations */
char hintWarnVrt[] = "Function declared as returning void but return value found";
char hintWarnRet[] = "return statement disagrees the earlier return statement";
char hintWarnSus[] = "Pointer conversion caused it to point to a different type";
char hintWarnStu[] = "The named structure was used but had no definition in source";
char hintWarnDup[] = "Source redefined the named macro using different text than before";
char hintWarnBig[] = "Constant or string literal is larger than 255";
char hintAnsiMore[] = "Select more ANSI-violation messages to display";

/* its button More... */
char hintWarnBcs[] = "Select or disable this warning";
char hintWarnBgt[] = "Select or disable this warning";
char hintWarnBfs[] = "Select or disable this warning";
char hintWarnExt[] = "Select or disable this warning";
char hintWarnDpu[] = "Select or disable this warning";
char hintWarnZdi[] = "Select or disable this warning";
char hintWarnBei[] = "Select or disable this warning";
char hintWarnPin[] = "Select or disable this warning";
#ifdef TC101
char hintWarnBbf[] = "Select or disable this warning";
char hintWarnDcl[] = "Select or disable this warning";
#endif

/* C++ Warnings */
char hintWarnAtt[] = "Select or disable this warning";
char hintWarnObi[] = "Select or disable this warning";
char hintWarnInl[] = "Select or disable this warning";
char hintWarnBdf[] = "Select or disable this warning";
char hintWarnScp[] = "Select or disable this warning";
char hintWarnLin[] = "Select or disable this warning";
char hintWarnLvc4[] = "Select or disable this warning";
char hintWarnNci[] = "Select or disable this warning";
char hintWarnOfp[] = "Select or disable this warning";
char hintWarnOvl[] = "Select or disable this warning";
char hintWarnOmf[] = "Select or disable this warning";
char hintWarnEas[] = "Select or disable this warning";
char hintWarnHid[] = "Select or disable this warning";
char hintWarnNcf[] = "Select or disable this warning";

/* Frequent Errors */
char hintWarnRvl[] = "Current function should return a value but doesn't";
char hintWarnRch[] = "Source has a loop with no end";
char hintWarnEff[] = "Source uses an operator that has no effect";
char hintWarnDef[] = "Source used named variable before it was assigned a value";
char hintWarnAus[] = "Named variable is in an assignment but is not used in the function";
char hintWarnPar[] = "Named parameter is declared in function but never used there";
char hintWarnPia[] = "Assignment operator is main operator in a conditional expression";
char hintFrequentMore[] = "Select less-common messages to display";

/* its button More... */
char hintWarnAmp[] = "& operator is not needed with an array name or function name";
char hintWarnUse[] = "Source declared a variable name that was never used";
char hintWarnAmb[] = "Shift, bitwise, or relational operators used without parentheses";
char hintWarnStv[] = "& operator left off from a structure when passing it as an argument";
char hintWarnNod[] = "Source called a function without first declaring it";
char hintWarnPro2[] = "Source called a function without first giving a prototype for it";
char hintWarnAsc[] = "Select or disable this warning";
char hintWarnAsm[] = "Select or disable this warning";
char hintWarnFdt[] = "Select or disable this warning";
char hintWarnIll[] = "Select or disable this warning";
#ifndef TC101
char hintWarnIas[] = "Variable size is larger than threshold, but detected too late";
#endif

/* Options|Compiler|Names */
char hintCodeSegment[] = "Change the segment name for code sections";
char hintCodeGroup[] = "Change the group name for code sections";
char hintCodeClass[] = "Change the class name for code sections";
char hintDataSegment[] = "Change the segment name for data sections";
char hintDataGroup[] = "Change the group name for data sections";
char hintDataClass[] = "Change the class name for data sections";
char hintBssSegment[] = "Change the segment name for BSS sections";
char hintBssGroup[] = "Change the group name for BSS sections";
char hintBssClass[] = "Change the class name for BSS sections";
#ifndef TC101
char hintFarDataSegment[] = "Change the segment name for far data sections";
char hintFarDataGroup[] = "Change the group name for far data sections";
char hintFarDataClass[] = "Change the class name for far data sections";
#endif

/* Options|Transfer: the list of programs */
char hintTransferEdit[] = "View and modify the description of the selected transfer item";
char hintTransferDelete[] = "Delete the selected transfer item";
char hintProgramTitlesList[] = "Use cursor keys to examine list of transfer items";

/* its buttons Edit and New */
char hintProgramTitle[] = "Enter title you wish to assigned to transfer item";
char hintProgramPath[] = "Enter the path and program name associated with this item";
char hintCommandLine[] = "Enter the parameterized command line to be passed to this item";
char hintHotKey[] = "Select hot key to associate with this transfer item";
char hintTransferEditNew[] = "Create a new transfer item with the given characteristics";
char hintTransferEditModify[] = "Modify the existing transfer item with the given characteristics";
char hintTranslator[] = "Check this box if transfer item is a translator";

/* Options|Make */
char hintStopAtWarnings[] = "Stop a project-make on any warning message";
char hintStopAtErrors[] = "Stop a project-make on any error message";
char hintStopAtFatalErrors[] = "Stop a project-make on any fatal error message";
char hintStopAtLinkErrors[] = "Stop a project-make on any linking error";
#ifndef TC101
char hintImportLibraryNone[] = "Don't generate an import library after the link";
char hintImportLibraryFromDll[] = "Generate an import library of exports in the DLL";
char hintImportLibraryFromDef[] = "Generate an import library of exports in the DEF file";
#endif
char hintCheckAutoDependencies[] = "Check dependencies for .OBJ files";

/* Options|Linker */
char hintMapOff[] = "Generate no map file";
char hintMapSegments[] = "Create map only of program segments, start address, and messages";
char hintMapPublics[] = "Add a list of public symbols to the map file for debugging";
char hintMapDetailed[] = "Add detailed segment map to the map file";
char hintInitializeSegments[] = "Output uninitialized trailing segments into .EXE file";
char hintDefaultLibraries[] = "Use default libraries";
char hintGraphicsLibrary[] = "Link GRAPHICS.LIB to use BGI graphics";
char hintWarnDuplicateSymbols[] = "Warn if a symbol appears in more than one library file";
char hintNoStackWarning[] = "Warn if no stack segment defined in any object files or libraries";
char hintCaseSensitiveLink[] = "Differentiate lowercase and uppercase letters in symbols";
#ifdef TC101
char hintOverlayExe[] = "Build overlayable executable";
#else
char hintCaseSensitiveExports[] = "Differentiate lowercase and uppercase letters in DEF file symbols";
char hintPackCodeSegments[] = "Pack code segments";
char hintCodePackSize[] = "Pack code segments into blocks of this size";
char hintSegmentAlignment[] = "Segment alignment to be used for NewExe images";
char hintOutputDos[] = "Output is a standard DOS executable";
char hintOutputOverlaid[] = "Output is an overlaid DOS executable";
char hintOutputWindows[] = "Output is a Windows executable";
char hintOutputWindowsDll[] = "Output is a Windows dynamic link library";
#endif

/* Options|Debugger */
char hintDebugInfoOn[] = "Include debug info for both integrated debugger & Turbo Debugger";
char hintDebugInfoStandalone[] = "Include debug info for Turbo Debugger only";
char hintDebugInfoNone[] = "Place no debugging information in the .EXE file";
char hintSwapNone[] = "Don't let degugger change display windows when running a program";
char hintSwapSmart[] = "Swap screens only if the code does screen output";
char hintSwapAlways[] = "Swap screens every time a statement executes";
char hintShowInherited[] = "Show inheritence of an object";
char hintShowMethods[] = "Show methods of an object";
char hintShowDecimal[] = "Show numeric values in decimal";
char hintShowHex[] = "Show numeric values in hex";
char hintShowBoth[] = "Show numeric values in both decimal and hex";
char hintProgramHeapSize[] = "Specify user program's heap size in 16 byte paragraphs";

/* Options|Directories */
char hintIncludeDirectories[] = "The directories that contain your standard include files";
char hintLibraryDirectories[] = "The directories of object files (C0?.OBJ) and library files (.LIB)";
char hintOutputDirectory[] = "The directory that stores your .OBJ, .EXE, and .MAP files";

/* Options|Environment|Preferences */
char hint25Lines[] = "Use a display of 25 lines by 80 columns";
char hint4350Lines[] = "Display 43 lines by 80 columns (EGA) or 50 lines by 80 columns (VGA)";
char hintEditorFiles[] = "Save modified editor files when you DOS shell, run or debug your code";
char hintPreferencesEnvironment[] = "Save config file when you quit, DOS shell, run or debug your code";
char hintPreferencesDesktop[] = "Save desktop when you quit, DOS shell, run or debug your code";
char hintPreferencesProject[] = "Save project when you quit, DOS shell, run or debug your code";
char hintNewWindow[] = "Open a new window to track messages";
char hintCurrentWindow[] = "Replace the contents of the current window when tracking messages";
char hintSaveOldMessages[] = "Preserve messages before a compile or make";

/* a shorter form of it that no code uses */
char hintCreateBackupFiles[] = "Create a backup (.BAK) file whenever you save";

/* Options|Environment|Editor */
char hintInsertMode[] = "Start in the insert mode by default";
char hintAutoindentMode[] = "Turn auto-indentation on by default";
char hintUseTabCharacter[] = "Insert actual tab characters into file";
char hintOptimalFill[] = "Optimally replace consecutive spaces with tabs";
char hintBackspaceUnindents[] = "Backspace uninidents based on previous starting columns";
char hintCursorThroughTabs[] = "Allow cursor to move through tabs one column at a time";
#ifndef TC101
char hintGroupUndo[] = "Group similar editor actions into one undo action";
char hintPersistentBlocks[] = "Selected text remains highlighted when cursor moves";
#endif

/* a shorter form of it that no code uses */
char hintTabSize[] = "Change the number of columns to use for tab width";

/* Options|Environment|Editor */
char hintDefaultExtension[] = "The default file extension to use when none is specified";

/* Options|Environment|Mouse */
char hintRightNothing[] = "Right mouse button does nothing";
char hintRightTopicSearch[] = "Selects index search for words in editor or help";
char hintRightGoToCursor[] = "Selects run or user program to indicated line";
char hintRightBreakpoint[] = "Selects enable/disable or breakpoints";
char hintRightInspect[] = "Selects inspecting of program objects";
char hintRightEvaluate[] = "Calls up evaluation dialog";
char hintRightAddWatch[] = "Selects adding expression watches";
char hintMouseDoubleClickList[] = "Adjust the double-click speed of your mouse";
char hintReverseMouseButtons[] = "Make the active mouse button the rightmost one, not the leftmost";

#ifndef TC101
/* Options|Environment|Desktop */
char hintHistoryLists[] = "Save all history lists";
char hintClipboard[] = "Save the contents of the clipboard";
char hintWatchExpressions[] = "Save all watch expressions";
char hintDesktopBreakpoints[] = "Save all breakpoints";
#endif

/* Options|Save */
char hintSaveOptionsEnvironment[] = "Save state of environment options";
char hintSaveOptionsDesktop[] = "Save state of desktop";
char hintSaveOptionsProject[] = "Save state of project";

/* Window|List */
char hintWindowsList[] = "Use cursor keys to examine windows in window list";
char hintWindowListDelete[] = "Remove the selected entry from the window list";

#ifndef TC101
/* Options|Compiler|Entry/Exit Code */
char hintPrologDosStandard[] = "Generate standard DOS prolog/epilog code";
char hintPrologDosOverlay[] = "Generate overlayable DOS prolog/epilog code";
char hintWindowsAllFunctionsExportable[] = "Generate standard Windows prolog/epilog code for all functions";
char hintWindowsExplicitFunctionsExported[] = "Generate Windows prolog/epilog code for explicitly exported functions";
char hintWindowsSmartCallbacks[] = "Generate Windows prolog/epilog code with smart callbacks";
char hintWindowsDllAllFunctions[] = "Generate Windows DLL prolog/epilog code for all functions";
char hintWindowsDllExplicitFunctions[] = "Generate Windows DLL prolog/epilog code for explicitly exported functions";
char hintEntryExitCode2[] = "Specify what kind of prolog/epilog code you are compiling for";	/* nothing uses it */

/* Options|Application: one button sets all that such a program needs */
char hintApplicationDosStandard[] = "Generate a standard DOS executable file";
char hintApplicationDosOverlay[] = "Generate an overlaid DOS executable file";
char hintWindowsApp[] = "Generate a standard Windows executable file";
char hintWindowsDll[] = "Generate a Windows dynamic link library";

/* the menus */
char hintApplication[] = "Specify what kind of executable file you are compiling for";
char hintDosExe[] = "Generate a DOS executable file";	/* nothing uses it */
char hintWindowsExe[] = "Generate a Windows executable file (EXE)";	/* nothing uses it */
char hintWindowsLibrary[] = "Generate a Windows dynamic link library (DLL)";	/* nothing uses it */
#endif
