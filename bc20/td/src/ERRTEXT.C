/* data: seg191-seg304 */
/* opts: -mm -O -d -Y -Z */
/* ERRTEXT.C: the error messages, and the titles of the boxes that ask for something. Each text is a far variable, so it gets a
   segment of its own and takes no room in DGROUP. Code names a message by its number in errors[] or headings[]. */
/* a text, and the number of its topic in the help file */
typedef struct {
	char far *text;
	int help;
} message;

/* MSGTEXT.C has these, because its tables use them as well */
/* `far' belongs to one name only: with it in front of the list the linker would look for the others in DGROUP */
extern char far pickSymbolName[], far noPreviousSearch[], far searchNotFound[], far noProgramLoaded[],
	far enterSearchBytes[];

/* near texts, which other files use too */
extern char cannotChangeText[];		/* "Cannot be changed" */
extern char enterConditionText[];	/* "Enter expression for conditional breakpoint" */

/* those that the tables have more than once, or not in this order */
char far enterAddressAndCount[] = "Enter memory address, count";
char far videoModeNotAvailable[] = "Video mode not available";
char far unexpectedEndOfLine[] = "Unexpected end of line";
char far extraInput[] = "Extra input after expression";
char far closingBracketExpected[] = "']' expected";
char far invalidOperandS[] = "Invalid operand(s)";
char far invalidCombination[] = "Invalid operator/data combination";
char far enterAddressToGoTo[] = "Enter address to position to";

/* errors */
char far invalidInstructionMnemonic[] = "Invalid instruction mnemonic";
char far invalidSeparator[] = "Invalid operand separator";
char far notWithThisOperator[] = "Register cannot be used with this operator";
char far sameRegisterTwice[] = "Can't use same register twice";
char far badAddressRegister[] = "Invalid register in address expression";
char far registerOrDisplacementExpected[] = "Register or displacement expected";
char far badAddressRegisters[] = "Invalid register combination in address expression";
char far invalidFarDataAddress[] = "Invalid FARDATA address";
char far moreThanOneOverride[] = "Can't have more than one segment override";
char far invalidRegister[] = "Invalid register";
char far invalidSymbolInOperand[] = "Invalid symbol in operand";
char far onlyOneOperandSizeAllowed[] = "Only one operand size allowed";
char far unknownOperandSize[] = "Operand size unknown";
char far immediateOutOfRange[] = "Immediate operand out of range";
char far destinationTooFar[] = "Destination too far away";
char far invalidInstruction[] = "Invalid instruction";
char far cannotBreakAtAddress[] = "Can't set a breakpoint at this address";
char far invalidPassCount[] = "Invalid passcount entered";
char far errorReadingBlock[] = "Error reading block into memory";
char far errorWritingBlock[] = "Error writing block to disk";
char far countTooLarge[] = "Count value too large";
char far overlayNotLoaded[] = "Overlay not loaded";
char far errorOpeningFile[] = "Error opening file %s";
char far errorWritingLogFile[] = "Error writing log file %s";
char far alreadyLogging[] = "Already logging to a file";
char far sourceFileNotFound[] = "Source file %s not found";
char far noLineNumbers[] = "No modules have line number information";
char far noCoprocessorFound[] = "No coprocessor or emulator installed";
char far errorWritingFile[] = "Error writing to file";
char far pathNotFound[] = "Path not found";
char far reloadForArguments[] = "Reload program so arguments take effect?";
char far unterminatedString[] = "Unterminated string";
char far invalidCharacterConstant[] = "Invalid character constant";
char far unknownCharacter[] = "Unknown character";
char far operandMustBeInMemory[] = "Operand must be memory location";
char far expressionTooComplex[] = "Expression too complex";
char far symbolNotFound[] = "Symbol not found";
char far noTypeForSymbol[] = "No type information for this symbol";
char far keywordNotSymbol[] = "Keyword not a symbol";
char far closingParenthesisExpected[] = "')' expected";
char far unknownSymbol[] = "Unknown symbol";
char far invalidArgumentList[] = "Invalid argument list";
char far notAFunctionName[] = "Not a function name";
char far invalidFunctionParameters[] = "Invalid function parameter(s)";
char far leftSideNotARecord[] = "Left side not a record, structure or union";
char far notARecordMember[] = "Not a record, structure or union member";
char far unknownRecordName[] = "Unknown record, structure or union name";
char far invalidTypeCast[] = "Invalid type cast";
char far colonExpected[] = "':' expected";
char far syntaxErrorText[] = "Syntax error";
char far divideByZero[] = "Divide by zero";
char far inactiveScope[] = "Cannot access an inactive scope";
char far initializationNotComplete[] = "Initialization not complete";
char far ambiguousSymbolName[] = "Ambiguous symbol name";
char far valueOutOfRange[] = "Value out of range";
char far sideEffectsNotPermitted[] = "Expression with side effects not permitted";
char far illegalCall[] = "Illegal procedure or function call";
char far constructorsNotCallable[] = "Constructors and destructors cannot be called";
char far invalidFormatString[] = "Invalid format string";
char far invalidValueEntered[] = "Invalid value entered";
char far noHardwareDebugging[] = "No hardware debugging available";
char far noMoreHardwareBreakpoints[] = "Can't set any more hardware breakpoints";
char far notAHardwareBreakpoint[] = "Can't set that sort of hardware breakpoint";
char far noConditionInHardware[] = "Can't set hardware condition on this breakpoint";
char far noClassesInProgram[] = "Program has no objects or classes";
char far cannotGoResidentYet[] = "Can't go resident until user program terminates";
char far notWhenDebuggerResident[] = "Can't do this when Turbo Debugger is resident";
char far notWhenProgramResident[] = "Can't do this when user program is resident";
char far invalidWindowHandle[] = "Invalid window handle";
char far dllAlreadyInList[] = "DLL already in list";
char far dllNotLoaded[] = "DLL not loaded";

/* titles */
char far enterSearchInstruction[] = "Enter search instruction or bytes";
char far enterNewData[] = "Enter new data bytes";
char far enterInstruction[] = "Enter instruction to assemble";
char far enterNewValue[] = "Enter new value";
char far enterPortNumber[] = "Enter port number";
char far enterPortAndValue[] = "Enter port number, value to output";
char far enterSourceAndDestination[] = "Enter source address, destination, count";
char far enterFillRange[] = "Enter address, count, byte value";
char far enterReadFileName[] = "Enter read file name";
char far enterWriteFileName[] = "Enter write file name";
char far enterFileToView[] = "Enter name of file to view";
char far enterLogFileName[] = "Enter log file name";
char far enterLogComment[] = "Enter comment to add to end of log";
char far pickModuleTitle[] = "Pick a module";
char far pickSourceTitle[] = "Pick a source file";
char far enterCoprocessorValue[] = "Enter new coprocessor register value";
char far enterProgramName[] = "Enter program name to load";
char far enterVariableToInspect[] = "Enter variable to inspect";
char far enterTypeCast[] = "Enter type cast";
char far enterWatchExpression[] = "Enter expression to watch";
char far editWatchExpression[] = "Edit watch expression";
char far enterNewDirectory[] = "Enter new directory";
char far enterExpressionToEvaluate[] = "Enter expression to evaluate";
char far enterArguments[] = "Enter command line arguments";
char far enterSourcePath[] = "Enter source directory path";
char far enterTabSpacing[] = "Enter tab column spacing";
char far enterAddressToRunTo[] = "Enter code address to execute to";
char far enterAnimateDelay[] = "Enter animate delay (10ths of sec)";
char far enterInspectRange[] = "Enter inspect start index, range";
char far enterMemoryAddress[] = "Enter memory address";
char far enterRelocationSegment[] = "Enter new relocation segment value";
char far enterSymbolTableName[] = "Enter symbol table name";
char far enterDllName[] = "Enter DLL name to debug startup code";

message far errors[] = {
	/*  0 */ { invalidOperandS, 318 },
	/*  1 */ { invalidInstructionMnemonic, 319 },
	/*  2 */ { extraInput, 320 },
	/*  3 */ { invalidSeparator, 321 },
	/*  4 */ { notWithThisOperator, 322 },
	/*  5 */ { sameRegisterTwice, 323 },
	/*  6 */ { badAddressRegister, 331 },
	/*  7 */ { registerOrDisplacementExpected, 324 },
	/*  8 */ { badAddressRegisters, 325 },
	/*  9 */ { closingBracketExpected, 326 },
	/* 10 */ { invalidFarDataAddress, 327 },
	/* 11 */ { moreThanOneOverride, 328 },
	/* 12 */ { unexpectedEndOfLine, 329 },
	/* 13 */ { invalidRegister, 330 },
	/* 14 */ { invalidSymbolInOperand, 332 },
	/* 15 */ { onlyOneOperandSizeAllowed, 333 },
	/* 16 */ { unknownOperandSize, 334 },
	/* 17 */ { immediateOutOfRange, 335 },
	/* 18 */ { destinationTooFar, 336 },
	/* 19 */ { invalidInstruction, 337 },
	/* 20 */ { cannotBreakAtAddress, 353 },
	/* 21 */ { invalidPassCount, 162 },
	/* 22 */ { noPreviousSearch, 145 },
	/* 23 */ { searchNotFound, 146 },
	/* 24 */ { errorReadingBlock, 269 },
	/* 25 */ { errorWritingBlock, 270 },
	/* 26 */ { countTooLarge, 271 },
	/* 27 */ { overlayNotLoaded, 272 },
	/* 28 */ { errorOpeningFile, 148 },
	/* 29 */ { errorWritingLogFile, 343 },
	/* 30 */ { alreadyLogging, 344 },
	/* 31 */ { sourceFileNotFound, 317 },
	/* 32 */ { noLineNumbers, 384 },
	/* 33 */ { noProgramLoaded, 149 },
	/* 34 */ { noCoprocessorFound, 365 },
	/* 35 */ { noProgramLoaded, 151 },
	/* 36 */ { cannotChangeText, 153 },
	/* 37 */ { errorWritingFile, 385 },
	/* 38 */ { pathNotFound, 377 },
	/* 39 */ { videoModeNotAvailable, 310 },
	/* 40 */ { reloadForArguments, 314 },
	/* 41 */ { unterminatedString, 275 },
	/* 42 */ { invalidCharacterConstant, 279 },
	/* 43 */ { unknownCharacter, 280 },
	/* 44 */ { operandMustBeInMemory, 281 },
	/* 45 */ { expressionTooComplex, 356 },
	/* 46 */ { symbolNotFound, 371 },
	/* 47 */ { noTypeForSymbol, 298 },
	/* 48 */ { unexpectedEndOfLine, 296 },
	/* 49 */ { keywordNotSymbol, 358 },
	/* 50 */ { closingParenthesisExpected, 299 },
	/* 51 */ { unknownSymbol, 297 },
	/* 52 */ { invalidArgumentList, 289 },
	/* 53 */ { notAFunctionName, 290 },
	/* 54 */ { invalidFunctionParameters, 291 },
	/* 55 */ { invalidCombination, 292 },
	/* 56 */ { closingBracketExpected, 300 },
	/* 57 */ { leftSideNotARecord, 301 },
	/* 58 */ { notARecordMember, 302 },
	/* 59 */ { unknownRecordName, 293 },
	/* 60 */ { invalidTypeCast, 294 },
	/* 61 */ { colonExpected, 276 },
	/* 62 */ { extraInput, 277 },
	/* 63 */ { syntaxErrorText, 278 },
	/* 64 */ { invalidCombination, 282 },
	/* 65 */ { invalidCombination, 283 },
	/* 66 */ { invalidCombination, 284 },
	/* 67 */ { invalidCombination, 285 },
	/* 68 */ { invalidCombination, 286 },
	/* 69 */ { invalidCombination, 287 },
	/* 70 */ { divideByZero, 288 },
	/* 71 */ { invalidOperandS, 295 },
	/* 72 */ { inactiveScope, 363 },
	/* 73 */ { initializationNotComplete, 308 },
	/* 74 */ { ambiguousSymbolName, 309 },
	/* 75 */ { valueOutOfRange, 304 },
	/* 76 */ { sideEffectsNotPermitted, 306 },
	/* 77 */ { illegalCall, 305 },
	/* 78 */ { constructorsNotCallable, 554 },
	/* 79 */ { invalidFormatString, 307 },
	/* 80 */ { invalidValueEntered, 338 },
	/* 81 */ { noHardwareDebugging, 503 },
	/* 82 */ { noMoreHardwareBreakpoints, 504 },
	/* 83 */ { notAHardwareBreakpoint, 506 },
	/* 84 */ { noConditionInHardware, 507 },
	/* 85 */ { noClassesInProgram, 547 },
	/* 86 */ { cannotGoResidentYet, 568 },
	/* 87 */ { notWhenDebuggerResident, 567 },
	/* 88 */ { notWhenProgramResident, 574 },
	/* 89 */ { invalidWindowHandle, 625 },
	/* 90 */ { dllAlreadyInList, 633 },
	/* 91 */ { dllNotLoaded, 641 }
};

message far headings[] = {
	/*  0 */ { enterAddressAndCount, 341 },
	/*  1 */ { enterConditionText, 160 },
	/*  2 */ { enterAddressToGoTo, 258 },
	/*  3 */ { enterAddressToGoTo, 257 },
	/*  4 */ { enterSearchBytes, 142 },
	/*  5 */ { enterSearchInstruction, 141 },
	/*  6 */ { enterNewData, 364 },
	/*  7 */ { enterInstruction, 143 },
	/*  8 */ { enterAddressToGoTo, 144 },
	/*  9 */ { enterNewValue, 256 },
	/* 10 */ { enterPortNumber, 259 },
	/* 11 */ { enterPortAndValue, 260 },
	/* 12 */ { enterAddressAndCount, 262 },
	/* 13 */ { enterSourceAndDestination, 263 },
	/* 14 */ { enterFillRange, 264 },
	/* 15 */ { enterAddressAndCount, 265 },
	/* 16 */ { enterAddressAndCount, 266 },
	/* 17 */ { enterReadFileName, 267 },
	/* 18 */ { enterWriteFileName, 268 },
	/* 19 */ { enterFileToView, 17 },
	/* 20 */ { enterLogFileName, 342 },
	/* 21 */ { enterLogComment, 379 },
	/* 22 */ { enterAddressToGoTo, 374 },
	/* 23 */ { pickModuleTitle, 372 },
	/* 24 */ { pickSourceTitle, 311 },
	/* 25 */ { enterCoprocessorValue, 368 },
	/* 26 */ { enterProgramName, 150 },
	/* 27 */ { enterVariableToInspect, 154 },
	/* 28 */ { enterTypeCast, 155 },
	/* 29 */ { enterWatchExpression, 164 },
	/* 30 */ { editWatchExpression, 165 },
	/* 31 */ { enterNewDirectory, 376 },
	/* 32 */ { enterExpressionToEvaluate, 166 },
	/* 33 */ { enterArguments, 312 },
	/* 34 */ { enterSourcePath, 313 },
	/* 35 */ { enterTabSpacing, 114 },
	/* 36 */ { enterAddressToRunTo, 273 },
	/* 37 */ { enterAnimateDelay, 274 },
	/* 38 */ { enterInspectRange, 339 },
	/* 39 */ { enterMemoryAddress, 505 },
	/* 40 */ { pickSymbolName, 565 },
	/* 41 */ { enterRelocationSegment, 571 },
	/* 42 */ { enterSymbolTableName, 572 },
	/* 43 */ { enterDllName, 632 }
};
