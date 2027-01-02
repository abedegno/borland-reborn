/* in 3.0: 79 at 0000 */
/* opts in 3.0: -mm -zRHINTTEXT_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* HINTTEXT.C: the texts for the last line of the screen, in the order of the menus and dialogs that use them.
   match: with their typing errors */
#include "HINTS.H"

char hintNoText[] = "";

/* the menus */
char hintSystem[] = "System commands and Transfer programs";
char hintFileMenu[] = "File-management commands (Open, Save, Print, etc.)";
char hintEditMenu[] = "Editor operations, undo, and Clipboard access";
char hintSearchMenu[] = "Text and error search commands";
char hintRunMenu[] = "Execute or single-step through a program";
char hintCompileMenu[] = "Compile, Make, or Build a program";
char hintDebugMenu[] = "Inspect, evaluate, set breakpoints and watches";
char hintProjectMenu[] = "Project management commands: add, delete, view project files";
char hintOptionsMenu[] = "Set defaults for IDE, compiler, debugger; define Transfer programs";
char hintWindowMenu[] = "Open, arrange, and list windows";
char hintHelpMenu[] = "Access online Help";
char hintAbout[] = "Show version and copyright information";
char hintClearDesktop[] = "Close all windows on the desktop; clear history lists";
char hintRepaintDesktop[] = "Redraw the screen";
char hintTransferTo[] = "Transfer to this program";
char hintOpen[] = "Locate and open a file";
char hintNew[] = "Create a new file in a new Edit window";
char hintSave[] = "Save the file in the active Edit window";
char hintSaveAs[] = "Save the file in the active window under a new name";
char hintSaveAll[] = "Save all modified files";
char hintChangeDir[] = "Change the current working directory";
char hintPrint[] = "Print the contents of the active window";
char hintInformation[] = "Display compiler information";
char hintDosShell[] = "Temporarily exit to DOS";
char hintQuit[] = "Exit Borland C++ ";
char hintUndo[] = "Undo the previous editor action";
char hintRedo[] = "Redo the previously undone editor action";
char hintCut[] = "Remove the selected text and put it in the Clipboard";
char hintCopy[] = "Copy the selected text and put it in the Clipboard";
char hintPaste[] = "Insert selected text from the Clipboard at the cursor position";
char hintCopyExample[] = "Copy program example from the Help window into the Clipboard";
char hintShowClipboard[] = "Open the Clipboard window";
char hintClear[] = "Delete the selected text";
char hintFind[] = "Search for text";
char hintReplace[] = "Search for text and replace it with new text";
char hintSearchAgain[] = "Repeat the last Find or Replace operation";
char hintGoToLineNumber[] = "Move the cursor to a specific line number";
char hintPreviousError[] = "Move the cursor to the position of the previous message";
char hintNextError[] = "Move the cursor to the position of the next message";
char hintLocateFunction[] = "Search for a function declaration while debugging";
char hintRun[] = "Make and run the current program";
char hintProgramReset[] = "Restart the program from beginning";
char hintGoToCursor[] = "Run the program from the run bar to the cursor position";
char hintTraceInto[] = "Execute next statement; stop within the current function";
char hintStepOver[] = "Execute next statement; skip over the current function";
char hintArguments[] = "Set command-line arguments to be passed to program";
char hintCompileToObj[] = "Compile the file in the active Edit window";
char hintMakeExeFile[] = "Bring target up-to-date by compiling and linking, as necessary";
char hintLinkExeFile[] = "Link target without recompiling";
char hintBuildAll[] = "Rebuild all files";
char hintRemoveMessages[] = "Clear all messages from the Message window";
char hintInspect[] = "Open an Inspector window to examine values in a data element";
char hintEvaluateModify[] = "Evaluate a variable or expression and display the value";
char hintCallStack[] = "Show the functions the program called to reach this point";
char hintWatches[] = "Add, delete, and edit watches";
char hintToggleBreakpoint[] = "Set or clear an unconditional breakpoint at the cursor position";
char hintBreakpoints[] = "Set conditional breakpoints; view and edit breakpoints";
char hintAddWatch[] = "Insert a watch expression into the Watch window";
char hintDeleteWatch[] = "Remove the current watch expression from the Watch window";
char hintEditWatch[] = "Edit the current watch expression in the Watch window";
char hintRemoveAllWatches[] = "Delete all watch expressions from the Watch window";
char hintOpenProject[] = "Load a project file and its desktop";
char hintCloseProject[] = "Close the current project and reload the default project";
char hintAddItem[] = "Add an item to the project";
char hintDeleteItem[] = "Delete an item from the project";
char hintLocalOptions[] = "Set or view options for a project item";
char hintIncludeFiles[] = "View the include files for a project item";

/* Project|Add item */
char hintAdd[] = "Add file to project items";
char hintAddItemDone[] = "Close the dialog box";
char hintFullMenus[] = "Use or don't use full set of menu commands";	/* nothing uses it */

/* the menus */
char hintCompiler[] = "Set compiler defaults for code generation, error messages, and names";
char hintTransfer[] = "Create or change Transfer programs";
char hintMake[] = "Set make options";
char hintLinker[] = "Set linker settings and libraries to be linked";
char hintSettings[] = "Set linker options (map files, overlays, etc.)";
char hintLibraries[] = "Set libraries to be included in link";
char hintDebugger[] = "Set debugging options (display swapping, inspector options, etc.)";
char hintEnvironment[] = "Set environment, editor, mouse, and desktop preferences";
char hintDirectories[] = "Set paths for include files, libraries, and binary output files";
char hintSaveOptions[] = "Save all the options";
char hintCodeGeneration[] = "Specify how compiler prepares object code (memory models, etc.)";
char hintCppOptions[] = "Specify how C++ compiler prepares object code";
char hintAdvancedCOptions[] = "Specify settings for advanced C++ code generation items";
char hintOptimizations[] = "Specify compiler optimizations";
char hintSource[] = "Specify source code related options";
char hintMessages[] = "Specify how the IDE handles errors and warnings";
char hintNames[] = "Change the default segment, group, and class names";
char hintEntryExitCode[] = "Change the entry/exit code generated for functions";
char hintPreferences[] = "Specify environment settings";
char hintEditor[] = "Specify editor settings";
char hintMouse[] = "Specify mouse settings";
char hintDesktop[] = "Specify desktop settings";
char hintColors[] = "Set environment colors";
char hintStartup[] = "Specify environment startup settings";
char hintSizeMove[] = "Change the size or position of the active window";
char hintZoom[] = "Enlarge or restore the size of the active window";
char hintTile[] = "Tile windows on the desktop";
char hintCascade[] = "Cascade windows on the desktop";
char hintNext[] = "Make the next window active";
char hintClose[] = "Close the active window";
char hintMessage[] = "Open the Message window";
char hintOutput[] = "Open the Output window";
char hintWatch[] = "Open the Watch window";
char hintUserScreen[] = "Switch to the full-screen user output";
char hintRegister[] = "Open the Register window";
char hintProject[] = "Open the Project Manager window";
char hintProjectNotes[] = "Open the Project Manager Notebook window";
char hintList[] = "Show a complete list of windows";
char hintContents[] = "Show table of contents for online Help";
char hintIndex[] = "Show index for online Help";
char hintTopicSearch[] = "Display Help for the word at the cursor, or display the index";
char hintPreviousTopic[] = "Redisplay the last-viewed online Help screen";
char hintHelpOnHelp[] = "How to use online Help";
char hintActiveHelpFile[] = "Choose the Help file you want to use";

/* Options|Compiler|Code generation */
char hintOk[] = "Accept the settings in this dialog box";
char hintCancel[] = "Close the dialog box without making any changes";
char hintDialogHelp[] = "View a Help screen about this dialog box";

/* File|Open */
char hintFileName[] = "Enter directory path and file-name mask";
char hintFileList[] = "Type for incremental search: lower for files, upper for directories";
char hintOpenFileOpen[] = "Open the specified file into a new Edit window";
char hintOpenFileReplace[] = "Load the specified file into the active Edit window";

/* a message with Yes, No and Cancel */
char hintYes[] = "Acknowledge and accept conditions of the message";
char hintNo[] = "Acknowledge but reject the conditions of the message";

/* a message with Retry and Cancel */
char hintRetry[] = "Retry the failed operation";

/* a message with two buttons */
char hintEnter[] = "Acknowledge and accept conditions of the message";

/* the help window */
char hintCrossRef[] = "View additional information about selected item";
char hintPrevious[] = "Review previous Help topic";
char hintHelpWindowContents[] = "View Help table of contents";
char hintHelpWindowIndex[] = "View Help index";
char hintHelpPage[] = "Use cursor keys to navigate through Help topic";

/* asks for parameters of a transfer program ($PROMPT) */
char hintEnterProgramParameters[] = "Enter or edit command line to pass to Transfer item";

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
char hintNewText[] = "Enter new text that will replace matching text";
char hintPromptOnReplace[] = "Prompt before replacing text after every match";
char hintReplaceOk[] = "Find the first occurrence of the search text and replace it";
char hintReplaceChangeAll[] = "Find all occurrences of the search text and replace them";

/* the question at each text that Replace finds */
char hintReplaceAskChangeAll[] = "Replace all remaining occurrences of the search text";

/* Search|Go to line number */
char hintEnterNewLineNumber[] = "Enter Edit window line number to position cursor on";

/* Search|Locate function */
char hintFunctionName[] = "Enter name of function to locate";

/* Run|Arguments */
char hintProgramArguments[] = "Enter command-line arguments to be passed to your program";

/* Debug|Inspect */
char hintInspectObject[] = "Enter name of program object to inspect";

/* a new value in an inspector window */
char hintModifyNewValue[] = "Enter new value for inspected object";

/* a range of an array in an inspector window */
char hintStartingIndex[] = "Enter start of index range";
char hintCount[] = "Enter number of items to inspect";

/* Debug|Evaluate/modify */
char hintExpression[] = "Enter expression to evaluate";
char hintResult[] = "Examine result of expression";
char hintEvaluateNewValue[] = "Enter new value for expression";
char hintEvaluate[] = "Evaluate expression";
char hintModifyExpression[] = "Modify expression";

/* Debug|Call stack */
char hintCallStackList[] = "Use cursor keys to examine the Call Stack";
char hintWatchExpression[] = "Enter expression to add as watch";	/* nothing uses it */
char hintWatchNewExpression[] = "Enter new expression for watch";	/* nothing uses it */

/* Debug|Breakpoints */
char hintBreakpointList[] = "Use cursor keys to examine list of breakpoints";
char hintBreakpointsEdit[] = "Edit the currently selected breakpoint";
char hintBreakpointsDelete[] = "Delete the currently selected breakpoint";
char hintBreakpointsView[] = "Position cursor in source code at point of selected breakpoint";
char hintBreakAt[] = "Set breakpoint on a symbol";

/* its buttons Edit and, for a new one, New */
char hintCondition[] = "Enter expression that must be TRUE for breakpoint to take effect";
char hintPassCount[] = "Enter number of times BP conditions must be met before breaking";
char hintBreakFile[] = "Enter name of module to set breakpoint in";
char hintBreakLine[] = "Enter line number in module to set breakpoint on";
char hintBreakEditModify[] = "Modify the existing breakpoint";
char hintBreakEditNew[] = "Create a new breakpoint with the given characteristics";
char hintBreakSymbol[] = "Enter program symbol to set breakpoint on";

/* Project|Local options */
char hintCommandLineOptions[] = "Command-line parameters to pass to the item's translator";
char hintOutputPath[] = "The file generated by translating this item";
char hintProjectFileTranslatorsList[] = "Use cursor keys to examine available translators";
char hintItemOverlay[] = "Chooses whether this project item should be overlaid";
char hintItemNoDebugInfo[] = "Chooses whether debug information should be generated for this item";
char hintItemNoLink[] = "Chooses whether this item should be linked into the program";

/* Project|Include files */
char hintIncludeFilesList[] = "Use cursor keys to examine list of dependent (include) files";
char hintIncludesView[] = "Load the selected include file into an Edit window for viewing";
char hintOverlayCode[] = "Generate overlay safe code";	/* nothing uses it */

/* Options|Compiler|Code generation */
char hintWordAlignment[] = "Align noncharacter data at even addresses";
char hintMergeStrings[] = "Merge two strings when one matches another";
char hintUnsignedCharacters[] = "Treat all char declarations as if they were unsigned char type";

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
char hintCompileViaAssembler[] = "Compile the source module to assembly then assemble with TASM";
char hintGenerateAssemblerSource[] = "Generate an assembly language module from the source module";
char hintFloatNone[] = "Don't use floating-point numbers";
char hintFloatEmulation[] = "Detect and use coprocessor, otherwise emulate the 8087/80287";
char hintFloat8087[] = "Generate direct 8087 inline code";
char hintFloat80287[] = "Generate direct 80287 inline code";

/* Options|Compiler|Entry/Exit Code */
char hintCallC[] = "Use C calling convention by default";
char hintCallPascal[] = "Use Pascal calling convention by default";
char hintCallRegister[] = "Pass parameters using registers";
char hintCpu8086[] = "Generate code for the 8088/8086 instruction set only";
char hintCpu80186[] = "Use 80188/186 enhanced instructions";
char hintCpu80286[] = "Use 80286 enhanced instructions";
char hintGenerateUnderbars[] = "Add underscore character to start of global identifiers";
char hintLineNumbersDebugInfo[] = "Include line numbers in the object map file";
char hintDebugInfoInOBJs[] = "Include debugging information in object (.OBJ) files";
char hintBrowserInfo[] = "Include browsing information in object (.OBJ) files";

/* Options|Compiler|Code generation */
char hintTreatEnumsAsInts[] = "Treat enums as int - i.e. don't shorten to char when possible";
char hintFastFloatingPoint[] = "Generate code for fast floating-point operations";

/* Options|Compiler|Code generation */
char hintSsNeverDs[] = "Generate code that doesn't assume SS and DS are equal";
char hintSsAlwaysDs[] = "Generate code that assumes SS and DS are equal";
char hintSsByModel[] = "Memory model determines whether to assume SS and DS are equal";
char hintAutomaticFarData[] = "Place data objects exceeding the threshold in far data segments";
char hintGenerateCOMDEFs[] = "Generate COMDEFs for uninitialized global data";
char hintFastHugePointers[] = "Use fast huge pointer arithmetic";
char hintFarDataThreshold[] = "Automatic far data generation minimum size";

/* Options|Compiler|Code generation */
char hintPreCompiledHeaders[] = "Generate and use pre-compiled headers";

/* Options|Compiler|C++ options */
char hintVtablesSmart[] = "Let compiler choose placement of virtual tables";
char hintVtablesLocal[] = "Force virtual tables to be local";
char hintVtablesExternal[] = "Force virtual tables to be external";
char hintVtablesPublic[] = "Force virtual tables to be public";
char hintCppByExtension[] = "Use file extension to determine which compiler to use";
char hintCppAlways[] = "Always use the C++ compiler, regardless of file extension";
char hintMembersAllCases[] = "No member pointer restrictions";
char hintMembersMultiple[] = "Multiple inheritance with no virtual bases";
char hintMembersSingle[] = "Single inheritance class only (most efficient)";
char hintMembersSmallest[] = "Use smallest possible representation for class";
char hintTemplatesSmart[] = "Let compiler choose location of templates";
char hintTemplatesExternal[] = "Force templates to be external";
char hintTemplatesGlobal[] = "Force templates to be public";
char hintVirtualBaseNear[] = "Size of virtual base class object pointers is always near";
char hintVirtualBaseAsThis[] = "Size of virtual base class object pointers is dictated by model";
char hintOutLineInlineFunctions[] = "Force all functions to be generated 'out-of-line' (not inline)";
char hintDeepVirtualBases[] = "Support member ptrs in multi-level virtual base class constructs";
char hintPascalMembers[] = "Push 'THIS' pointer first to pascal member pointers";
char hintMemberPointerPrecision[] = "Always honor declared precision of member pointer (even in casts)";
char hintConstructorDisplacements[] = "Support constructor call from overridden virtual base class functs";
char hintFarVirtualTables[] = "Force virtual table pointers to be far";
char hintClassValuesByReference[] = "Class values passed using a reference to a temporary";
char hintVtablePointerAtEnd[] = "Virtual table pointer added following non-static data members";

/* Options|Compiler|Optimizations */
char hintRegisterOptimization[] = "Suppress redundant load operations";
char hintJumpOptimization[] = "Eliminate redundant jumps and optimize branches";
char hintRegistersNone[] = "Don't use register variables";
char hintRegistersKeyword[] = "Allocate register variables only when explicitly requested";
char hintRegistersAutomatic[] = "Let the compiler automatically determine when to use registers";
char hintForSize[] = "Optimize code to favor smaller size";
char hintForSpeed[] = "Optimize code to favor faster execution speed";
char hintSubexpressionsGlobal[] = "Optimize common subexpressions globally";
char hintSubexpressionsLocal[] = "Optimize common subexpressions in basic blocks";
char hintSubexpressionsNone[] = "Do not optimize common subexpressions";
char hintGlobalRegisterAllocation[] = "Use global register allocation strategy";
char hintInvariantCodeMotion[] = "Move invariant code portions from loops";
char hintInductionVariables[] = "Allow use of induction variables";
char hintDeadCodeElimination[] = "Eliminate unnecessary expressions and assignments";
char hintCopyPropagation[] = "Use copy propagation optimizations";
char hintAssumeNoPointerAliasing[] = "Assume no pointer aliasing";
char hintPressSmallestCode[] = "Set optimizations to generate smallest code";
char hintPressNoOptimizing[] = "Restore default optimizations";
char hintPressFastestCode[] = "Set optimizations for generation of fastest code";
char hintInlineIntrinsicFunctions[] = "Expand intrinsic functions inline";

/* Options|Compiler|Source */
char hintNestedComments[] = "Allow nested comments in Borland C source files";
char hintBorlandCpp[] = "Recognize extended Borland C keywords";
char hintAnsi[] = "Recognize only ANSI keywords (treat BC++ keywords as identifiers)";
char hintUnixV[] = "Recognize UNIX System V keywords";
char hintKernighanAndRitchie[] = "Recognize keywords from the original K & R definition of C";
char hintIdentifierLength[] = "Enter significant length of identifiers";

/* Options|Compiler|Messages */
char hintErrorsStopAfter[] = "Stop compiling after detecting a specified number of errors";
char hintWarningsStopAfter[] = "Stop compiling after detecting a specified number of warnings";
char hintDisplayMessages[] = "Configure error and warning display";
char hintWarningsSelected[] = "Display only selected warning messages";
char hintWarningsAll[] = "Display all warning messages";
char hintWarningsNone[] = "Suppress all warning messages";
char hintPortability[] = "Choose portability messages to display";
char hintAnsiViolations[] = "Choose ANSI-violation messages to display";
char hintCppWarnings[] = "Choose C++ warning messages to display";
char hintFrequentErrors[] = "Choose frequently encountered messages to display";

/* Portability Warnings */
char hintWarnRpt[] = "Source assigned a pointer to a non-pointer";
char hintWarnCpt[] = "Source compared a pointer and non-pointer";
char hintWarnRng[] = "Source compared a constant outside of allowed range";
char hintWarnCln[] = "A decimal constant > 32767 without L after it";
char hintWarnSig[] = "Conversion from long or unsigned long to int or unsigned int";
char hintWarnUcp[] = "Char pointer converted to unsigned char pointer, or vice versa";

/* ANSI Violations */
char hintWarnVrt[] = "Function declared as returning void but return value found";
char hintWarnRet[] = "Return statement disagrees with the earlier return statement";
char hintWarnSus[] = "Pointer conversion caused it to point to a different type";
char hintWarnStu[] = "The named structure was used but had no definition in source";
char hintWarnDup[] = "Source redefined the named macro using different text than before";
char hintWarnBig[] = "Constant or string literal is larger than 255";
char hintWarnBbf[] = "Bit fields may only be signed or unsigned int";
char hintWarnExt[] = "An identifier appeared in both an external and a static declaration";
char hintWarnDpu[] = "Declare structure prior to use in prototype to avoid scope problems";
char hintWarnZdi[] = "A divide or remainder expression had a literal zero as a divisor";
char hintWarnBei[] = "An enum variable is being initialized to a different type";
char hintInitializationIsOnlyPartiallyBracketed[] = "Optional braces have been omitted in structure initialization";
char hintBaseInitializationWithoutAClassNameIs[] = "A base class initialization list appeared without a base class name";
char hintWarnInl[] = "Functions containing certain constructs are not expanded inline";
char hintWarnLin[] = "References will be initialized with temporaries if types conflict";
char hintWarnLvc4[] = "References will be initialized with temporaries if types conflict";
char hintConstantMemberIdentIsNotInitialized[] = "A class contains a constant member that has no initialization";
char hintWarnOfp[] = "Old style function definitions are not legal under C++";
char hintWarnOvl[] = "The keyword 'overload' is no longer necessary";
char hintAssigningTypeToEnumeration[] = "Assigning an integer value to an enum type";
char hintFunction1HidesVirtualFunctionFunction2[] = "A virtual function is hidden due to override with differing types";
char hintWarnNcf[] = "A non-const member function was called for a const object";
char hintWarnNcfVolatile[] = "Only a volatile member function may be called for a volatile object";	/* nothing uses it */
char hintBaseClassIdentIsInaccessibleBecauseAlso[] = "A base class function name is hidden by another class";
char hintOverloadedPrefixOperatorUsedAsAPostfix[] = "An operator overloaded as a prefix operator is being used as postfix";
char hintArraySizeForDeleteIgnored[] = "The use of an array size on the delete operator is not used";
char hintUseQualifiedNameToAccessNestedType[] = "Typedef and tag names declared in classes exist only in class scope";

/* Frequent Errors */
char hintWarnRvl[] = "Current function should return a value but doesn't";
char hintWarnRch[] = "The code will never be executed";
char hintWarnEff[] = "Source uses an operator that has no effect";
char hintWarnDef[] = "Source used named variable before it was assigned a value";
char hintWarnAus[] = "Named variable is in an assignment but is not used in the function";
char hintWarnPar[] = "Named parameter is declared in function but never used there";
char hintWarnPia[] = "Assignment operator is main operator in a conditional expression";
char hintFrequentMore[] = "Choose less common messages to display";

/* its button More... */
char hintWarnAmp[] = "& operator is not needed with an array name or function name";
char hintWarnUse[] = "Source declared a variable name that was never used";
char hintWarnAmb[] = "Shift, bitwise, or relational operators used without parentheses";
char hintWarnStv[] = "& operator omitted from a structure when passing it as an argument";
char hintWarnNod[] = "Source called a function without first declaring it";
char hintWarnPro2[] = "Source called a function without first giving its prototype";
char hintWarnAsm[] = "The built-in assembler does not recognize the instruction used";
char hintWarnTypedefFunction[] = "Typedefs can't be used to define functions in C++";	/* nothing uses it */
char hintIllFormedPragma[] = "A pragma does not match one recognized by the compiler";
char hintConditionIsAlwaysTrueFalse[] = "The expression will always evaluate to the same value";
char hintWarnIas[] = "Variable size is larger than threshold, but detected too late";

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
char hintFarDataSegment[] = "Change the segment name for far data sections";
char hintFarDataGroup[] = "Change the group name for far data sections";
char hintFarDataClass[] = "Change the class name for far data sections";
char hintTransferEdit[] = "View and modify the description of the selected Transfer item";
char hintTransferDelete[] = "Delete the selected Transfer item";
char hintProgramTitlesList[] = "Use cursor keys to examine the list of Transfer items";

/* its buttons Edit and New */
char hintProgramTitle[] = "Enter title you want assigned to the Transfer item";
char hintProgramPath[] = "Enter the path and program name associated with this item";
char hintCommandLine[] = "Enter the parameterized command line to be passed to this item";
char hintHotKey[] = "Choose hot key to associate with this Transfer item";
char hintTransferEditNew[] = "Create a new Transfer item with the given characteristics";
char hintTransferEditModify[] = "Modify the existing Transfer item with the given characteristics";
char hintTranslator[] = "Check this box if Transfer item is a translator";

/* Options|Make */
char hintStopAtWarnings[] = "Stop a project-make on any warning message";
char hintStopAtErrors[] = "Stop a project-make on any error message";
char hintStopAtFatalErrors[] = "Stop a project-make on any fatal error message";
char hintAllSourcesProcessed[] = "Stop a project-make after attempting to compile all sources";
char hintStopCompiled[] = "Stop after project-make is complete";
char hintRunLinker[] = "Link project items into an EXE or DLL";
char hintRunLibrarian[] = "Put project items into a LIB";
char hintImportLibraryNone[] = "Don't generate an import library after the link";
char hintImportLibraryFromDll[] = "Generate an import library of exports in the DLL";
char hintImportLibraryFromDef[] = "Generate an import library of exports in the DEF file";
char hintCheckAutoDependencies[] = "Check dependencies for .OBJ files";

/* Options|Linker */
char hintMapOff[] = "Generate no map file";
char hintMapSegments[] = "Create map only of program segments, start address, and messages";
char hintMapPublics[] = "Add a list of public symbols to the map file for debugging";
char hintMapDetailed[] = "Add detailed segment map to the map file";
char hintInitializeSegments[] = "Output uninitialized trailing segments into .EXE file";
char hintDefaultLibraries[] = "Use default libraries";
char hintGraphicsLibrary[] = "Link GRAPHICS.LIB to use BGI graphics";
char hintTurboVision[] = "Include libraries to generate a Turbo Vision application";
char hintClassLibraryNone[] = "Do not link Container Class library";
char hintClassLibraryStatic[] = "Statically link Container Class library";
char hintClassLibraryDynamic[] = "Dynamically link Container Class library";
char hintObjectWindowsNone[] = "Do not link ObjectWindows library";
char hintObjectWindowsStatic[] = "Statically link ObjectWindows library";
char hintObjectWindowsDynamic[] = "Dynamically link ObjectWindows library";
char hintRunTimeNone[] = "Do not link standard run-time library";
char hintRunTimeStatic[] = "Statically link standard run-time library";
char hintRunTimeDynamic[] = "Dynamically link standard run-time library";
char hintWarnDuplicateSymbols[] = "Warn if a symbol appears in more than one library file";
char hintNoStackWarning[] = "Warn if the executable does not define a stack segment";
char hintCaseSensitiveLink[] = "Differentiate lowercase and uppercase letters in symbols";
char hintCaseSensitiveExports[] = "Differentiate lowercase and uppercase letters in DEF file symbols";
char hintPackCodeSegments[] = "Pack code segments";
char hintCompressDebugInfo[] = "Compress debug information";
char hintCodePackSize[] = "Pack code segments into blocks of this size";
char hintSegmentAlignment[] = "Segment alignment to be used, used by new executable format only";
char hintOutputDos[] = "Output is a standard DOS executable";
char hintOutputOverlaid[] = "Output is an overlaid DOS executable";
char hintOutputWindows[] = "Output is a Windows executable";
char hintOutputWindowsDll[] = "Output is a Windows dynamic link library (DLL)";
char hintLibrarian[] = "Set librarian options (list file, case sensitivity, etc.)";
char hintGenerateListFile[] = "Generate a library list file at time of library creation";
char hintCaseSensitiveLibrary[] = "Case can be used to distinguish symbols in library";
char hintPurgeCommentRecords[] = "Purge Borland comment records from modules added to library";
char hintCreateExtendedDictionary[] = "Generate an extended dictionary for the library";
char hintLibraryPageSize[] = "Indicate page size of records in the library";

/* Options|Debugger */
char hintDebugInfoOn[] = "Include debug info for both integrated debugger & Turbo Debugger";
char hintDebugInfoStandalone[] = "Include debug info for Turbo Debugger only";
char hintDebugInfoNone[] = "Place no debugging information in the .EXE file";
char hintSwapNone[] = "Don't let debugger change display windows when running a program";
char hintSwapSmart[] = "Swap display windows only if the code does screen output";
char hintSwapAlways[] = "Swap display windows every time a statement executes";
char hintShowInherited[] = "Show inheritance of an object";
char hintShowMethods[] = "Show methods of an object";
char hintShowDecimal[] = "Show numeric values in decimal";
char hintShowHex[] = "Show numeric values in hex";
char hintShowBoth[] = "Show numeric values in both decimal and hex";
char hintProgramHeapSize[] = "Specify your program's extra heap size in 16 byte paragraphs";

/* Options|Directories */
char hintIncludeDirectories[] = "The directories to search for your include (.H) files";
char hintLibraryDirectories[] = "The directories to search for your library (.LIB) files";
char hintOutputDirectory[] = "The output directory for your .OBJ, .EXE, and .MAP files";
char hintSourceDirectories[] = "The directories that store source for included .OBJ and .LIB files";

/* Options|Environment|Preferences */
char hint25Lines[] = "Display 25 lines by 80 columns";
char hint4350Lines[] = "Display 43 lines by 80 columns (EGA) or 50 lines by 80 columns (VGA)";
char hintEditorFiles[] = "Save modified editor files when you shell to DOS, run, or debug code";
char hintPreferencesEnvironment[] = "Save config file when you quit, shell to DOS, run, or debug code";
char hintPreferencesDesktop[] = "Save desktop when you quit, shell to DOS, run, or debug code";
char hintPreferencesProject[] = "Save project when you quit, shell to DOS, run, or debug code";
char hintNewWindow[] = "Open a new window to track messages";
char hintCurrentWindow[] = "Replace the contents of the current window when tracking messages";
char hintCommandSetCua[] = "Use CUA menus and hot-key selections";
char hintCommandSetAlternate[] = "Use Borland's alternate menus and hot-key selections";
char hintCommandSetNative[] = "DOS IDEs use alternate set, Windows IDEs use CUA set";
char hintSaveOldMessages[] = "Preserve messages before a compile or make";
char hintLongSearchDialog[] = "Show all options in Search dialog box";	/* nothing uses it */
char hintSearchWhileTyping[] = "Position cursor at text while search string is being entered";	/* nothing uses it */

/* a shorter form of it that no code uses */
char hintCreateBackupFiles[] = "Create a backup (.BAK) file whenever you save";

/* Options|Environment|Editor */
char hintInsertMode[] = "Characters typed are inserted into edit text";
char hintAutoindentMode[] = "Auto-indent to previous indentation level on each new line";
char hintUseTabCharacter[] = "Insert actual tab characters into file";
char hintOptimalFill[] = "Optimally replace consecutive spaces with tabs";
char hintBackspaceUnindents[] = "The Backspace key will unindent, based on previous starting columns";
char hintCursorThroughTabs[] = "Allow cursor to move through tabs one column at a time";
char hintGroupUndo[] = "Group similar editor actions into one Undo action";
char hintPersistentBlocks[] = "Selected text remains highlighted when cursor moves";
char hintOverwriteBlocks[] = "Inserting new text deletes (overwrites) selected text";

/* a shorter form of it that no code uses */
char hintTabSize[] = "Change the number of columns to use for tab width";

/* Options|Environment|Editor */
char hintDefaultExtension[] = "Use this file extension if you don't provide one";

/* Options|Environment|Mouse */
char hintRightNothing[] = "Right mouse button does nothing";
char hintRightTopicSearch[] = "Right mouse button invokes Help|Topic search";
char hintRightSearch[] = "Right mouse button invokes Search|Find...";
char hintRightSearchAgain[] = "Right mouse button invokes Search|Search again";
char hintRightReplace[] = "Right mouse button invokes Search|Replace...";
char hintRightGoToCursor[] = "Right mouse button invokes Run|Go to cursor";
char hintRightBreakpoint[] = "Right mouse button invokes Debug|Toggle breakpoint";
char hintRightInspect[] = "Right mouse button invokes Debug|Inspect...";
char hintRightEvaluate[] = "Right mouse button invokes Debug|Evaluate/modify...";
char hintRightAddWatch[] = "Right mouse button invokes Debug|Watches|Add watch...";
char hintMouseDoubleClickList[] = "Adjust the double-click speed of your mouse";
char hintReverseMouseButtons[] = "Make the active mouse button the rightmost one, not the leftmost";

/* Options|Environment|Desktop */
char hintHistoryLists[] = "Save all history lists";
char hintClipboard[] = "Save Clipboard contents";
char hintWatchExpressions[] = "Save all watch expressions";
char hintDesktopBreakpoints[] = "Save all breakpoints";
char hintOpenWindows[] = "Save state information for all open windows";
char hintClosedWindows[] = "Save state information for closed windows";
char hintColorGroup[] = "Chooses general color group to modify";
char hintColorItem[] = "Chooses specific item in color group to modify";
char hintForeground[] = "Sets the foreground color for selected item";
char hintBackground[] = "Sets the background color for selected item";
char hintSaveEntirePalette[] = "Preserve entire EGA color palette";
char hintDualMonitorMode[] = "Use second monitor for the environment";
char hintSnowChecking[] = "Perform snow checking during video output";
char hintVideoAuto[] = "Autodetect and use the currently active monitor";
char hintVideoBlackWhite[] = "Always use CGA/EGA/VGA/XGA in black and white mode";
char hintVideoColor[] = "Always use CGA/EGA/VGA/XGA in color mode";
char hintVideoMonochrome[] = "Always use monochrome mode";
char hintEmsMemory[] = "Amount of EMS memory to use";	/* nothing uses it */
char hintUseExtendedMemory[] = "Kilobytes of extended memory to use";
char hintUseEmsMemory[] = "Set number of 16K EMS pages to use as a swap device";
char hintSwapFileDrive[] = "Sets drive to use for swap file";

/* Options|Save */
char hintSaveOptionsEnvironment[] = "Save state of environment options";
char hintSaveOptionsDesktop[] = "Save state of desktop";
char hintSaveOptionsProject[] = "Save state of project";

/* Window|List */
char hintWindowsList[] = "Use cursor keys to examine windows in windows list box";
char hintWindowListDelete[] = "Remove the selected entry from the windows list box";

/* Options|Compiler|Entry/Exit Code */
char hintPrologDosStandard[] = "Generate standard DOS prolog/epilog code";
char hintPrologDosOverlay[] = "Generate DOS prolog/epilog code that can be overlaid";
char hintWindowsAllFunctionsExportable[] = "Generate standard Windows prolog/epilog code for all functions";
char hintWindowsExplicitFunctionsExported[] = "Generate Windows prolog/epilog code for explicitly exported functions";
char hintWindowsSmartCallbacks[] = "Generate Windows prolog/epilog code with smart callbacks";
char hintWindowsDllAllFunctions[] = "Generate Windows DLL prolog/epilog code for all functions";
char hintWindowsDllExplicitFunctions[] = "Generate Windows DLL prolog/epilog code for explicitly exported functions";
char hintEntryExitCode2[] = "Specify what kind of prolog/epilog code you are compiling for";	/* nothing uses it */
char hintApplicationDosStandard[] = "Generate a standard DOS executable file";
char hintApplicationDosOverlay[] = "Generate an overlaid DOS executable file";
char hintWindowsApp[] = "Generate a standard Windows executable file";
char hintGenerateDll[] = "Generate a Windows dynamic link library (DLL)";

/* the menus */
char hintApplication[] = "Specify properties of target file";
char hintDosExe[] = "Generate a DOS executable file";	/* nothing uses it */
char hintWindowsExe[] = "Generate a Windows executable file (EXE)";	/* nothing uses it */
char hintWindowsLibrary2[] = "Generate a Windows dynamic link library (DLL)";	/* nothing uses it */
char hintHelpFileIde[] = "Help on the IDE and C++ Language";	/* nothing uses it */
char hintHelpFileWindows[] = "Help on the IDE, C++ Language, and Windows API";
char hintHelpFileObjectWindows[] = "Help on the ObjectWindows API";
char hintHelpFileTurboVision[] = "Help on the Turbo Vision API";
