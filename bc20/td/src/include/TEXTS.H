/* TEXTS.H: texts that several files use. TEXTS.C has them in this order, from DGROUP 5700h on */
#ifndef TEXTS_H
#define TEXTS_H

/* messages (ERRTEXT.C, MSGTEXT.C), titles of windows, commands and buttons */
extern char cannotLoadText[];		/* 5702h: "Error loading program" */
extern char enterPassCountText[];	/* 5718h: "Enter breakpoint pass count" */
extern char blankText[];		/* 5734h: " " */
extern char noText[];			/* 5736h: "" */
extern char inspectText[];		/* 5737h: "Inspect" */
extern char globalText[];		/* 573Fh: "Global" */
extern char changeText[];		/* 5746h: "Change" */
extern char rangeText[];		/* 574Dh: "Range" */
extern char gotoText[];			/* 5753h: "Goto" */
extern char searchText[];		/* 5758h: "Search" */
extern char nextText[];			/* 575Fh: "Next" */
extern char originText[];		/* 5764h: "Origin" */
extern char editText[];			/* 576Bh: "Edit" */
extern char breakpointWord[];		/* 5770h: "Breakpoint" */
extern char breakpointsTitle[];		/* 577Bh: "Breakpoints" */
extern char messagesTitle[];		/* 5787h: "Windows messages" */
extern char removeText[];		/* 5798h: "Remove" */
extern char deleteAllText[];		/* 579Fh: "Delete\377all" */
extern char watchesTitle[];		/* 57AAh: "Watches" */
extern char watchText[];		/* 57B2h: "Watch" */
extern char moduleTitle[];		/* 57B8h: "Module" */
extern char variablesTitle[];		/* 57BFh: "Variables" */
extern char stackTitle[];		/* 57C9h: "Stack" */
extern char cpuTitle[];			/* 57CFh: "CPU" */
extern char dumpTitle[];		/* 57D3h: "Dump" */
extern char registersTitle[];		/* 57D8h: "Registers" */
extern char toggleText[];		/* 57E2h: "Toggle" */
extern char zeroText[];			/* 57E9h: "Zero" */
extern char hexText[];			/* 57EEh: "Hex" */
extern char logTitle[];			/* 57F2h: "Log" */
extern char previousText[];		/* 57F6h: "Previous" */
extern char bothText[];			/* 57FFh: "Both" */
extern char registerText[];		/* 5804h: "Register" */
extern char defaultConfiguration[];	/* 580Dh: "tdconfig.td" */
extern char helpFileName[];		/* 5819h: "tdhelp.tdh" */

/* keys */
extern char f1Text[];			/* 5824h: "F1" */
extern char f3Text[];			/* 5827h: "F3" */
extern char f4Text[];			/* 582Ah: "F4" */
extern char f5Text[];			/* 582Dh: "F5" */
extern char f6Text[];			/* 5830h: "F6" */
extern char f7Text[];			/* 5833h: "F7" */
extern char f8Text[];			/* 5836h: "F8" */
extern char f9Text[];			/* 5839h: "F9" */
extern char f10Text[];			/* 583Ch: "F10" */
extern char historyTitle[];		/* 5840h: "Execution history" */
extern char hierarchyTitle[];		/* 5852h: "Hierarchy" */
extern char showInheritedText[];	/* 585Ch: "Show inherited      " */
extern char virtualText[];		/* 5871h: "VIRTUAL " */
extern char modText[];			/* 587Ah: "mod" */
extern char notText[];			/* 587Eh: "not" */
extern char divText[];			/* 5882h: "div" */
extern char andText[];			/* 5886h: "and" */
extern char shlText[];			/* 588Ah: "shl" */
extern char shrText[];			/* 588Eh: "shr" */
extern char orText[];			/* 5892h: "or" */
extern char xorText[];			/* 5895h: "xor" */
extern char inText[];			/* 5899h: "in" */
extern char anyFile[];			/* 589Ch: "*.*" */
extern char helpTitle[];		/* 58A0h: "Help" */
extern char selectText[];		/* 58A5h: "Select" */
extern char moveText[];			/* 58ACh: "Move" */
extern char abortText[];		/* 58B1h: "Abort" */
extern char numericTitle[];		/* 58B7h: "Numeric processor" */
extern char dataText[];			/* 58C9h: "Data" */
extern char fileTitle[];		/* 58CEh: "File" */
extern char hardwareText[];		/* 58D3h: "Hardware" */
extern char mainMenuText[];		/* 58DCh: "Main menu" */
extern char escText[];			/* 58E6h: "Esc" */
extern char bkptText[];			/* 58EAh: "Bkpt" */
extern char runText[];			/* 58EFh: "Run" */
extern char traceText[];		/* 58F3h: "Trace" */
extern char stepText[];			/* 58F9h: "Step" */
extern char noMemoryText[];		/* 58FEh: "Not enough memory" */
extern char exitText[];			/* 5910h: "Type EXIT to return to Turbo Debugger..." */
extern char configurationText[];	/* 5939h: "Turbo Debugger configuration file\032" */

/* the registers, in the order of their numbers in an instruction */
extern char axText[];			/* 595Ch: "ax" */
extern char bxText[];			/* 595Fh: "bx" */
extern char cxText[];			/* 5962h: "cx" */
extern char dxText[];			/* 5965h: "dx" */
extern char siText[];			/* 5968h: "si" */
extern char diText[];			/* 596Bh: "di" */
extern char bpText[];			/* 596Eh: "bp" */
extern char spText[];			/* 5971h: "sp" */
extern char dsText[];			/* 5974h: "ds" */
extern char ssText[];			/* 5977h: "ss" */
extern char esText[];			/* 597Ah: "es" */
extern char csText[];			/* 597Dh: "cs" */
extern char fsText[];			/* 5980h: "fs" */
extern char gsText[];			/* 5983h: "gs" */
extern char alText[];			/* 5986h: "al" */
extern char clText[];			/* 5989h: "cl" */
extern char ipText[];			/* 598Ch: "ip" */
extern char *registerNames[];		/* 598Fh: "ax" to "di", and from 8 on "al" to "bh" */
extern char *segmentNames[];		/* 59B1h: es, cs, ss, ds, fs, gs */
extern char eaxText[];			/* 59BFh: "eax" */
extern char ebxText[];			/* 59C3h: "ebx" */
extern char ecxText[];			/* 59C7h: "ecx" */
extern char edxText[];			/* 59CBh: "edx" */
extern char esiText[];			/* 59CFh: "esi" */
extern char ediText[];			/* 59D3h: "edi" */
extern char ebpText[];			/* 59D7h: "ebp" */
extern char espText[];			/* 59DBh: "esp" */
extern char *longNames[];		/* 59DFh: "eax" to "edi" */
extern char noWord[];			/* 5A99h: "No" */
extern char yesWord[];			/* 5A9Ch: "Yes" */
extern char *noYesBothTexts[];		/* 5AA0h: "No", "Yes", "Both" */

/* types and signs of the languages */
extern char tbyteText[];		/* 5AA6h: "tbyte" */
extern char pwordText[];		/* 5AACh: "pword" */
extern char qwordText[];		/* 5AB2h: "qword" */
extern char dwordText[];		/* 5AB8h: "dword" */
extern char wordText[];			/* 5ABEh: "word" */
extern char byteText[];			/* 5AC3h: "byte" */
extern char shortintText[];		/* 5AC8h: "shortint" */
extern char integerText[];		/* 5AD1h: "integer" */
extern char longintText[];		/* 5AD9h: "longint" */
extern char realText[];			/* 5AE8h: "real" */
extern char compText[];			/* 5AEDh: "comp" */
extern char extendedText[];		/* 5AF2h: "extended" */
extern char voidText[];			/* 5AFBh: "void" */
extern char charText[];			/* 5B00h: "char" */
extern char intText[];			/* 5B05h: "int" */
extern char longText[];			/* 5B09h: "long" */
extern char enumText[];			/* 5B0Eh: "enum" */
extern char nearText[];			/* 5B13h: "near" */
extern char farWord[];			/* 5B18h: "far" */
extern char floatText[];		/* 5B1Ch: "float" */
extern char doubleText[];		/* 5B22h: "double" */
extern char booleanText[];		/* 5B29h: "boolean" */
extern char questionText[];		/* 5B31h: "?" */
extern char unequalText[];		/* 5B33h: "<>" */
extern char assignText[];		/* 5B36h: ":=" */
extern char notLessText[];		/* 5B39h: ">=" */
extern char notGreaterText[];		/* 5B3Ch: "<=" */
extern char caretText[];		/* 5B3Fh: "^" */
extern char lessText[];			/* 5B41h: "<" */
extern char greaterText[];		/* 5B43h: ">" */
extern char commaText[];		/* 5B47h: "," */
extern char colonText[];		/* 5B45h: ":" */
extern char openText[];			/* 5B49h: "(" */
extern char closeText[];		/* 5B4Bh: ")" */
extern char openIndex[];		/* 5B4Dh: "[" */
extern char closeIndex[];		/* 5B4Fh: "]" */
extern char slashText[];		/* 5B51h: "/" */
extern char equalsText[];		/* 5B53h: "=" */
extern char plusText[];			/* 5B55h: "+" */
extern char minusText[];		/* 5B57h: "-" */
extern char hashText[];			/* 5B59h: "#" */
extern char dotText[];			/* 5B5Bh: "." */
extern char starText[];			/* 5B5Dh: "*" */
extern char ptrWord[];			/* 5B5Fh: "ptr" */
extern char colonsText[];		/* 5B63h: "::" */
extern char stringText[];		/* 5B66h: "STRING" */
extern char sizeofText[];		/* 5B6Dh: "sizeof" */
extern char singleText[];		/* 5AE1h: "single" */
extern char cText[];			/* 5B74h: "C" */
extern char pascalText[];		/* 5B76h: "Pascal" */
extern char basicText[];		/* 5B7Dh: "Basic" */
extern char assemblerText[];		/* 5B83h: "Assembler" */
extern char cannotChangeText[];		/* 5B8Dh: "Cannot be changed" */
extern char configurationMask[];	/* 5B9Fh: "*.td" */
extern char configurationExtension[];	/* 5BA4h: "td" */
extern char cancelText[];		/* 5BA7h: "Cancel" */
extern char okText[];			/* 5BAEh: "OK" */
extern char twoDollarsText[];		/* 5BB1h: "$$" */
extern char dollarText[];		/* 5BB4h: "$" */
extern char percentText[];		/* 5BB6h: "%" */
extern char referenceText[];		/* 5BB8h: "&" */
extern char exclamationText[];		/* 5BBAh: "!" */
extern char atText[];			/* 5BBCh: "@" */
extern char nilText[];			/* 5BBEh: "nil" */
extern char questionMarks[];		/* 5BC2h: "????" */
extern char text80486[];		/* 5BC7h: "80486" */

#ifdef PROFILER
/* ---- texts that only Turbo Profiler has. The addresses are those in its DGROUP */
extern char statisticsMark[];		/* 16FEh: "Turbo Profiler statistics file\032": what a file .tfs begins with */
extern char areasFileText[];		/* 171Eh: "Turbo Profiler areas file\032": the same for .tfa */
extern char noCallersText[];		/* 1739h: "No caller information for this area" */
extern char noStatisticsText[];		/* 175Dh: "No statistics for this area" */
extern char allText[];			/* 17BAh: "All" */
extern char stopText[];			/* 17C7h: "Stop" */
extern char enableText[];		/* 17CCh: "Enable" */
extern char disableText[];		/* 17D3h: "Disable" */
extern char normalText[];		/* 17DBh: "Normal" */
extern char lineWord[];			/* 17E2h: "Line" */
extern char cannotOpenText[];		/* 182Eh: "Can't open file %s" */
extern char areasExtension[];		/* 18B5h: ".tfa" */
extern char statisticsExtension[];	/* 18BAh: ".tfs" */
extern char routinesTitle[];		/* 196Ch: "Routines" */
extern char profileTitle[];		/* 1975h: "Profile" */
extern char areasTitle[];		/* 197Dh: "Areas" */
extern char callersTitle[];		/* 1983h: "Callers" */
extern char overlaysTitle[];		/* 198Bh: "Overlays" */
extern char interruptsTitle[];		/* 1994h: "Interrupts" */
extern char filesTitle[];		/* 199Fh: "Files" */
extern char disassemblyTitle[];		/* 19ABh: "Disassembly" */
extern char profileWindowTitle[];	/* 19B7h: "Execution Profile" */
extern char profileText[];		/* 19C9h: "Profile", for the icon */
extern char *modeTexts[];		/* 19F6h: " Active", "Passive": by profileMode */
extern char *settingTexts[];		/* 19FAh: " Enabled", "Disabled" */
extern char *timingTexts[];		/* 1A06h: "Separate", "Combined": by TIMING_ */
extern char coverageText[];		/* 1B0Eh: "Coverage" */
#endif

#endif
