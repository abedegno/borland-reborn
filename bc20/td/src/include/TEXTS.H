/* TEXTS.H: texts that several files use. TEXTS.C has them in this order */
#ifndef TEXTS_H
#define TEXTS_H

/* messages (ERRTEXT.C, MSGTEXT.C), titles of windows, commands and buttons */
extern char cannotLoadText[];		/* "Error loading program" */
extern char enterPassCountText[];	/* "Enter breakpoint pass count" */
extern char blankText[];		/* " " */
extern char noText[];			/* "" */
extern char inspectText[];		/* "Inspect" */
extern char globalText[];		/* "Global" */
extern char changeText[];		/* "Change" */
extern char rangeText[];		/* "Range" */
extern char gotoText[];			/* "Goto" */
extern char searchText[];		/* "Search" */
extern char nextText[];			/* "Next" */
extern char originText[];		/* "Origin" */
extern char editText[];			/* "Edit" */
#ifdef BC30
extern char breakText[];			/* "Break" */
#endif
extern char breakpointWord[];		/* "Breakpoint" */
extern char breakpointsTitle[];		/* "Breakpoints" */
extern char messagesTitle[];		/* "Windows messages" */
extern char removeText[];		/* "Remove" */
extern char deleteAllText[];		/* "Delete\377all" */
extern char watchesTitle[];		/* "Watches" */
extern char watchText[];		/* "Watch" */
extern char moduleTitle[];		/* "Module" */
extern char variablesTitle[];		/* "Variables" */
extern char stackTitle[];		/* "Stack" */
extern char cpuTitle[];			/* "CPU" */
extern char dumpTitle[];		/* "Dump" */
extern char registersTitle[];		/* "Registers" */
extern char toggleText[];		/* "Toggle" */
extern char zeroText[];			/* "Zero" */
extern char hexText[];			/* "Hex" */
extern char logTitle[];			/* "Log" */
extern char previousText[];		/* "Previous" */
extern char bothText[];			/* "Both" */
extern char registerText[];		/* "Register" */
extern char defaultConfiguration[];	/* "tdconfig.td" */
extern char helpFileName[];		/* "tdhelp.tdh" */

/* keys */
extern char f1Text[];			/* "F1" */
extern char f3Text[];			/* "F3" */
extern char f4Text[];			/* "F4" */
extern char f5Text[];			/* "F5" */
extern char f6Text[];			/* "F6" */
extern char f7Text[];			/* "F7" */
extern char f8Text[];			/* "F8" */
extern char f9Text[];			/* "F9" */
extern char f10Text[];			/* "F10" */
extern char historyTitle[];		/* "Execution history" */
extern char hierarchyTitle[];		/* "Hierarchy" */
extern char showInheritedText[];	/* "Show inherited      " */
extern char virtualText[];		/* "VIRTUAL " */
extern char modText[];			/* "mod" */
extern char notText[];			/* "not" */
extern char divText[];			/* "div" */
extern char andText[];			/* "and" */
extern char shlText[];			/* "shl" */
extern char shrText[];			/* "shr" */
extern char orText[];			/* "or" */
extern char xorText[];			/* "xor" */
extern char inText[];			/* "in" */
extern char anyFile[];			/* "*.*" */
extern char helpTitle[];		/* "Help" */
extern char selectText[];		/* "Select" */
extern char moveText[];			/* "Move" */
extern char abortText[];		/* "Abort" */
extern char numericTitle[];		/* "Numeric processor" */
extern char dataText[];			/* "Data" */
extern char fileTitle[];		/* "File" */
extern char hardwareText[];		/* "Hardware" */
extern char mainMenuText[];		/* "Main menu" */
extern char escText[];			/* "Esc" */
extern char bkptText[];			/* "Bkpt" */
extern char runText[];			/* "Run" */
extern char traceText[];		/* "Trace" */
extern char stepText[];			/* "Step" */
extern char noMemoryText[];		/* "Not enough memory" */
extern char exitText[];			/* "Type EXIT to return to Turbo Debugger..." */
extern char configurationText[];	/* "Turbo Debugger configuration file\032" */

/* the registers, in the order of their numbers in an instruction */
extern char axText[];			/* "ax" */
extern char bxText[];			/* "bx" */
extern char cxText[];			/* "cx" */
extern char dxText[];			/* "dx" */
extern char siText[];			/* "si" */
extern char diText[];			/* "di" */
extern char bpText[];			/* "bp" */
extern char spText[];			/* "sp" */
extern char dsText[];			/* "ds" */
extern char ssText[];			/* "ss" */
extern char esText[];			/* "es" */
extern char csText[];			/* "cs" */
extern char fsText[];			/* "fs" */
extern char gsText[];			/* "gs" */
extern char alText[];			/* "al" */
extern char clText[];			/* "cl" */
extern char ipText[];			/* "ip" */
extern char *registerNames[];		/* "ax" to "di", and from 8 on "al" to "bh" */
extern char *segmentNames[];		/* es, cs, ss, ds, fs, gs */
extern char eaxText[];			/* "eax" */
extern char ebxText[];			/* "ebx" */
extern char ecxText[];			/* "ecx" */
extern char edxText[];			/* "edx" */
extern char esiText[];			/* "esi" */
extern char ediText[];			/* "edi" */
extern char ebpText[];			/* "ebp" */
extern char espText[];			/* "esp" */
extern char *longNames[];		/* "eax" to "edi" */
extern char noWord[];			/* "No" */
extern char yesWord[];			/* "Yes" */
extern char *noYesBothTexts[];		/* "No", "Yes", "Both" */

/* types and signs of the languages */
extern char tbyteText[];		/* "tbyte" */
extern char pwordText[];		/* "pword" */
extern char qwordText[];		/* "qword" */
extern char dwordText[];		/* "dword" */
extern char wordText[];			/* "word" */
extern char byteText[];			/* "byte" */
extern char shortintText[];		/* "shortint" */
extern char integerText[];		/* "integer" */
extern char longintText[];		/* "longint" */
extern char realText[];			/* "real" */
extern char compText[];			/* "comp" */
extern char extendedText[];		/* "extended" */
extern char voidText[];			/* "void" */
extern char charText[];			/* "char" */
extern char intText[];			/* "int" */
extern char longText[];			/* "long" */
extern char enumText[];			/* "enum" */
extern char nearText[];			/* "near" */
extern char farWord[];			/* "far" */
extern char floatText[];		/* "float" */
extern char doubleText[];		/* "double" */
extern char booleanText[];		/* "boolean" */
extern char questionText[];		/* "?" */
extern char unequalText[];		/* "<>" */
extern char assignText[];		/* ":=" */
extern char notLessText[];		/* ">=" */
extern char notGreaterText[];		/* "<=" */
extern char caretText[];		/* "^" */
extern char lessText[];			/* "<" */
extern char greaterText[];		/* ">" */
extern char commaText[];		/* "," */
extern char colonText[];		/* ":" */
extern char openText[];			/* "(" */
extern char closeText[];		/* ")" */
extern char openIndex[];		/* "[" */
extern char closeIndex[];		/* "]" */
extern char slashText[];		/* "/" */
extern char equalsText[];		/* "=" */
extern char plusText[];			/* "+" */
extern char minusText[];		/* "-" */
extern char hashText[];			/* "#" */
extern char dotText[];			/* "." */
extern char starText[];			/* "*" */
extern char ptrWord[];			/* "ptr" */
extern char colonsText[];		/* "::" */
extern char stringText[];		/* "STRING" */
extern char sizeofText[];		/* "sizeof" */
extern char singleText[];		/* "single" */
extern char cText[];			/* "C" */
extern char pascalText[];		/* "Pascal" */
extern char basicText[];		/* "Basic" */
extern char assemblerText[];		/* "Assembler" */
extern char cannotChangeText[];		/* "Cannot be changed" */
extern char configurationMask[];	/* "*.td" */
extern char configurationExtension[];	/* "td" */
extern char cancelText[];		/* "Cancel" */
extern char okText[];			/* "OK" */
extern char twoDollarsText[];		/* "$$" */
extern char dollarText[];		/* "$" */
extern char percentText[];		/* "%" */
extern char referenceText[];		/* "&" */
extern char exclamationText[];		/* "!" */
extern char atText[];			/* "@" */
extern char nilText[];			/* "nil" */
extern char questionMarks[];		/* "????" */
extern char text80486[];		/* "80486" */
#ifdef BC30
extern char clipboardText[];		/* "Clipboard" */
extern char pasteWord[];		/* "Paste" */
extern char sizeMoveText[];		/* "Size/move" */
#endif

#ifdef PROFILER
/* ---- texts that only Turbo Profiler has */
extern char statisticsMark[];		/* "Turbo Profiler statistics file\032": what a file .tfs begins with */
extern char areasFileText[];		/* "Turbo Profiler areas file\032": the same for .tfa */
extern char noCallersText[];		/* "No caller information for this area" */
extern char noStatisticsText[];		/* "No statistics for this area" */
extern char allText[];			/* "All" */
extern char stopText[];			/* "Stop" */
extern char enableText[];		/* "Enable" */
extern char disableText[];		/* "Disable" */
extern char normalText[];		/* "Normal" */
extern char lineWord[];			/* "Line" */
extern char cannotOpenText[];		/* "Can't open file %s" */
extern char areasExtension[];		/* ".tfa" */
extern char statisticsExtension[];	/* ".tfs" */
extern char routinesTitle[];		/* "Routines" */
extern char profileTitle[];		/* "Profile" */
extern char areasTitle[];		/* "Areas" */
extern char callersTitle[];		/* "Callers" */
extern char overlaysTitle[];		/* "Overlays" */
extern char interruptsTitle[];		/* "Interrupts" */
extern char filesTitle[];		/* "Files" */
extern char disassemblyTitle[];		/* "Disassembly" */
extern char profileWindowTitle[];	/* "Execution Profile" */
extern char profileText[];		/* "Profile", for the icon */
extern char *modeTexts[];		/* " Active", "Passive": by profileMode */
extern char *settingTexts[];		/* " Enabled", "Disabled" */
extern char *timingTexts[];		/* "Separate", "Combined": by TIMING_ */
extern char coverageText[];		/* "Coverage" */
#endif

#endif
