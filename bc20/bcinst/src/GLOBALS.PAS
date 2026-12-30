{ GLOBALS: the texts of the menus, the versions of the files, the colors, and the variables that several units
  share. Turbo Pascal keeps typed constants in the order of their declarations, used or not, so the
  constants that nothing uses are here as well. }

{$A+,B-,D-,E-,F-,I-,L-,N-,O-,R-,S-,V-}

unit Globals;

interface

uses
  Dos;

const
{$IFDEF TC101}
  MaxCommand  = 83;                     { 1.01 has Restore Line, but not Undo and Redo }
{$ELSE}
  MaxCommand  = 84;                     { the editor's commands are 0 to 84 }
{$ENDIF}
  MaxKeyBytes = 300;                    { the last byte of a list of keys }

  { keys as ReadKey gives them, after ReadCommand has put the cursor keys on WordStar's }
  kyCtrlC     = #3;
  kyEnter     = #13;
  kyEsc       = #27;
  kyUp        = ^E;
  kyDown      = ^X;
  kyLeft      = ^S;
  kyRight     = ^D;
  kyPgUp      = ^R;
  kyPgDn      = ^C;
  kyHome      = ^T;
  kyEnd       = ^B;
  kyF4        = 'v';

type
  CharSet  = set of Char;
  String80 = string[80];
  Str128   = string[128];

  { the shape of the cursor and its place }
  CursorState = record
    X, Y : Word;
  end;

  { the keys of all commands, one after the other: a byte with the length and the mode, then the keys }
  KeyList = array[0..MaxKeyBytes] of Char;

  { a character on the screen, and a line of them }
  ScreenCell = record
    Ch   : Char;
    Attr : Byte;
  end;
  LineBuffer = array[1..80] of ScreenCell;

  { an option in the file that is changed. CONFIG finds them; the rest of the program changes Data }
  Bytes      = array[0..65520] of Byte;
  BytesPtr   = ^Bytes;
  ConfigItem = record
    ID       : Word;                    { the numbers are those of the IDE }
    Size     : Word;
    Place    : LongInt;                 { in the file }
    Data     : BytesPtr;
    Original : BytesPtr;                { as it is in the file }
  end;
  ConfigItemPtr = ^ConfigItem;

const
  { a mark that a program can look for, and then the program's version and name }
  Mark        : array[1..6] of Char = '$*$*$*';
{$IFDEF TC101}
{$IFDEF TC100}
  MarkBuild   : Word = $1B01;
  MarkVersion : Word = $0200;
{$ELSE}
  MarkBuild   : Word = $0200;
  MarkVersion : Word = $0301;
{$ENDIF}
{$ELSE}
  MarkBuild   : Word = $2B00;
  MarkVersion : Word = $0200;
{$ENDIF}
  MarkName    : array[1..8] of Char = 'TCINST'#0#0;

{$IFDEF TC101}
  VersionText : string[5] = {$IFDEF TC100} '1.0' {$ELSE} '1.01' {$ENDIF};
  txInstallationMenu           : string[17] = 'Installation Menu';
{$ELSE}
  VersionText : string[5] = '2.0';

  { the main menu }
  txInstalling                 : string[17] = 'Installing ';
{$ENDIF}
  txEditor                     : string[6] = 'Editor';
{$IFNDEF TC101}
  txDesktop                    : string[7] = 'Desktop';
{$ENDIF}
  txSearch                     : string[6] = 'Search';
  txRun                        : string[3] = 'Run';
  txOptions                    : string[7] = 'Options';
  txEditorCommands             : string[15] = 'Editor Commands';
  txModeForDisplay             : string[16] = 'Mode For Display';
  txAdjustColors               : string[13] = 'Adjust Colors';
  txSaveConfiguration          : string[18] = 'Save Configuration';
  txQuit                       : string[9] = 'Quit';

  { where to save }
  txSaveToEXE                  : string[12] = 'Save to ~EXE';
  txSaveToConfigurationFile    : string[29] = 'Save to ~Configuration file';

  { Search }
  txDirection                  : string[20] = 'Direction           ';
  txScope                      : string[20] = 'Scope               ';
  txOrigin                     : string[20] = 'Origin              ';
  txCaseSensitive              : string[20] = 'Case sensitive      ';
  txWholeWordsOnly             : string[20] = 'Whole words only    ';
  txRegularExpression          : string[20] = 'Regular expression  ';
  txPromptOnReplace            : string[20] = 'Prompt on replace   ';
  txForward                    : string[8] = 'Forward ';
  txBackward                   : string[8] = 'Backward';
  txGlobal                     : string[14] = 'Global        ';
  txSelectedText               : string[14] = 'Selected text ';
  txFromCursor                 : string[13] = 'From cursor  ';
  txEntireScope                : string[13] = 'Entire scope ';

  { Options }
  txFullMenus                  : string[13] = 'Full menus   ';
  txCompiler                   : string[8] = 'Compiler';
  txMake                       : string[4] = 'Make';
  txLinker                     : string[6] = 'Linker';
  txDebugger                   : string[9] = 'De~bugger';
  txEnvironment                : string[15] = 'Environment';
  txDirectories                : string[11] = 'Directories';
  txSwapToMemory               : string[14] = 'Swap To Memory';
  txArguments                  : string[13] = 'Arguments    ';

  { Compiler }
  txCodeGeneration             : string[15] = 'Code Generation';
{$IFNDEF TC101}
  txEntryExitCode              : string[15] = 'Entry/Exit Code';
{$ENDIF}
  txCppOptions                 : string[21] = 'C++ Options';
  txMessages                   : string[8] = 'Messages';
  txNames                      : string[5] = 'Names';
  txOptimizations              : string[13] = 'Optimizations';
  txSource                     : string[6] = 'Source';

  { Code Generation }
{$IFDEF TC101}
  txOverlaySupport             : string[25] = 'Overlay support          ';
{$ELSE}
  txTreatEnumsAsInts           : string[26] = 'Treat ~enums as ints      ';
{$ENDIF}
  txWordAlignment              : string[25] = 'Word alignment           ';
{$IFDEF TC101}
  txDuplicateStringsMerged     : string[25] = 'Duplicate strings merged ';
{$ELSE}
  txDuplicateStringsMerged     : string[26] = 'Du~plicate strings merged ';
{$ENDIF}
  txUnsignedCharacters         : string[25] = 'Unsigned characters      ';
{$IFDEF TC101}
  txStandardStackFrame         : string[25] = 'Standard stack frame     ';
  txTestStackOverflow          : string[25] = 'Test stack overflow      ';
{$ENDIF}
  txDefines                    : string[25] = 'Defines                  ';
{$IFNDEF TC101}
  txPrecompiledHeaders         : string[26] = 'Prec~ompiled headers      ';
  txAssumeSSNotEqualDS         : string[25] = 'Assume SS not equal DS   ';
  txDefaultForMemoryModel      : string[26] = 'De~fault for memory model ';
  txNever                      : string[25] = 'Never                    ';
  txAlways                     : string[25] = 'Always                   ';
{$ENDIF}
  txModel                      : string[25] = 'Model                    ';
{$IFDEF TC101}
  txMore                       : string[4] = 'More';
{$ENDIF}
  txTiny                       : string[7] = 'Tiny   ';
  txSmall                      : string[7] = 'Small  ';
  txMedium                     : string[7] = 'Medium ';
  txCompact                    : string[7] = 'Compact';
  txLarge                      : string[7] = 'Large  ';
  txHuge                       : string[7] = 'Huge   ';

  { Advanced Code Generation }
{$IFNDEF TC101}
  txMore                       : string[4] = 'More';
  txAdvancedCodeGeneration     : string[24] = 'Advanced Code Generation';
{$ENDIF}
  txGenerateUnderbars          : string[25] = 'Generate underbars       ';
  txLineNumbersDebugInfo       : string[25] = 'Line numbers debug info  ';
  txDebugInfoInOBJs            : string[25] = 'Debug info in OBJs       ';
{$IFDEF TC101}
  txAssumeSSNotEqualDS         : string[25] = 'Assume SS not equal DS   ';
  txTreatEnumsAsInts           : string[25] = 'Treat enums as ints      ';
  txFastHugePointers           : string[26] = 'Fast ~huge pointers       ';
  txFastFloatingPoint          : string[26] = 'Fast ~floating point      ';
{$ELSE}
  txFastFloatingPoint          : string[25] = 'Fast floating point      ';
  txFastHugePointers           : string[26] = 'Fast huge po~inters       ';
  txGenerateCOMDEFs            : string[26] = 'Generate CO~MDEFs         ';
  txAutomaticFarData           : string[25] = 'Automatic far data       ';
  txFarDataThreshold           : string[26] = 'Far Data ~Threshold       ';
{$ENDIF}
  txFloatingPoint              : string[25] = 'Floating point           ';
{$IFDEF TC101}
  txInstructionSet             : string[25] = 'Instruction set          ';
  txCallingConvention          : string[25] = 'Calling convention       ';
{$ENDIF}
  txNone                       : string[9] = 'None     ';
  txEmulation                  : string[9] = 'Emulation';
  tx8087                       : string[9] = '8087     ';
{$IFDEF TC101}
  tx80287                      : string[9] = '80287    ';
  tx8088                       : string[9] = '8088/8086';
{$ELSE}
  tx80287                      : string[10] = '8028~7    ';
  txInstructionSet             : string[25] = 'Instruction set          ';
  tx8088                       : string[10] = '8088/808~6';
{$ENDIF}
  tx80186                      : string[10] = '80~186    ';
  tx80286                      : string[10] = '80~286    ';

  { Entry/Exit Code }
{$IFNDEF TC101}
  txPrologEpilogCodeGeneration : string[37] = 'Prolog/Epilog Code Generation      ';
  txCallingConvention          : string[37] = 'Calling convention                 ';
  txStandardStackFrame         : string[36] = 'Standard stack ~frame               ';
  txTestStackOverflow          : string[36] = 'Test stack o~verflow                ';
{$ENDIF}
  txC                          : string[6] = 'C     ';
  txPascal                     : string[6] = 'Pascal';
{$IFNDEF TC101}
  txDOSStandard                : string[44] = 'DOS ~standard                               ';
  txDOSOverlay                 : string[44] = 'DOS ~overlay                                ';
  txWindowsAllFunctions        : string[44] = 'Windows ~all functions exportable           ';
  txWindowsExplicitFunctions   : string[44] = 'Windows ~explicit functions exported        ';
  txWindowsSmartCallbacks      : string[44] = 'Windows s~mart callbacks                    ';
  txWindowsDLLAllFunctions     : string[44] = 'Windows ~DLL all functions exportable       ';
  txWindowsDLLExplicit         : string[44] = 'Windows DLL ~explicit functions exported    ';
{$ENDIF}

  { C++ Options }
  txCppVirtualTables           : string[30] = 'C++ Virtual tables            ';
  txUseCppCompiler             : string[30] = 'Use C++ compiler              ';
  txOutOfLineInlineFunctions   : string[30] = 'Out-of-line inline functions  ';
{$IFNDEF TC101}
  txFarVirtualTablePointers    : string[30] = 'Far virtual table pointers    ';
{$ENDIF}
  txSmart                      : string[8] = 'Smart   ';
  txLocal                      : string[8] = 'Local   ';
  txExternal                   : string[8] = 'External';
  txPublic                     : string[8] = 'Public  ';
{$IFDEF TC101}
  txCPPExtensionOnly           : string[18] = 'CPP extension only';
{$ELSE}
  txCPPExtensionOnly           : string[19] = 'CPP e~xtension only';
{$ENDIF}
  txCppAlways                  : string[18] = 'C++ always        ';

  { Optimizations }
  txRegisterOptimization       : string[25] = 'Register ~optimization   ';
  txJumpOptimization           : string[24] = 'Jump optimization       ';
  txRegisterVariables          : string[24] = 'Register variables      ';
  txOptimizeFor                : string[24] = 'Optimize for            ';
  txSize                       : string[5] = 'Size ';
  txSpeed                      : string[5] = 'Speed';
  txNone2                      : string[16] = 'None            ';
  txRegisterKeyword            : string[16] = 'Register keyword';
  txAutomatic                  : string[16] = 'Automatic       ';

  { Source }
  txNestedComments             : string[19] = 'Nested comments    ';
  txKeywords                   : string[19] = 'Keywords           ';
  txIdentifierLength           : string[19] = 'Identifier length  ';
{$IFDEF TC101}
{$IFDEF TC100}
  txTurboCpp                   : string[21] = 'Turbo C              ';
{$ELSE}
  txTurboCpp                   : string[21] = 'Turbo C++            ';
{$ENDIF}
{$ELSE}
  txBorlandCpp                 : string[21] = 'Borland C++          ';
{$ENDIF}
  txANSI                       : string[21] = 'ANSI                 ';
  txUNIXV                      : string[21] = 'UNIX V               ';
{$IFDEF TC101}
  txKernighanAndRitchie        : string[21] = 'Kernighan and Ritchie';
{$ELSE}
  txKernighanAndRitchie        : string[22] = 'Kernighan and ~Ritchie';
{$ENDIF}

  { Messages }
  txErrorsStopAfter            : string[21] = 'Errors  : stop after ';
  txWarningsStopAfter          : string[21] = 'Warnings: stop after ';
  txDisplayWarnings            : string[21] = 'Display warnings     ';
  txPortability                : string[11] = 'Portability';
  txANSIViolations             : string[15] = 'ANSI violations';
  txCppWarnings                : string[12] = 'C++ warnings';
  txFrequentErrors             : string[15] = 'Frequent errors';
  txLessCommonErrors           : string[18] = 'Less common errors';

  { Portability }
  txNonPortablePointer         : string[45] = 'Non-portable pointer conversion              ';
  txNonPortablePointer2        : string[46] = 'Non-portable pointer ~comparison              ';
  txConstantOutOfRangeIn       : string[46] = 'Constant out of ~range in comparison          ';
  txConstantIsLong             : string[46] = 'Constant is ~long                             ';
  txConversionMayLose          : string[46] = 'Conversion may lose ~significant digits       ';
  txMixingPointersToSignedAnd  : string[45] = 'Mixing pointers to signed and unsigned char  ';

  { ANSI violations }
  txVoidFunctionsMayNotReturnA : string[44] = 'Void functions may not return a value       ';
  txBothReturnAndReturnOfA     : string[44] = 'Both return and return of a value used      ';
  txSuspiciousPointer          : string[44] = 'Suspicious pointer conversion               ';
  txUndefinedStructureIdent    : string[44] = 'Undefined structure ''ident''                 ';
  txRedefinitionOfIdentIsNot   : string[44] = 'Redefinition of ''ident'' is not identical    ';
  txHexadecimalValueMoreThan   : string[44] = 'Hexadecimal value more than three digits    ';
{$IFDEF TC101}
  txCaseBypassesInitialization : string[55] = 'Case bypasses initialization of a local variable       ';
  txGotoBypassesInitialization : string[55] = 'Goto bypasses initialization of a local variable       ';
{$ENDIF}
  txUntypedBitFieldAssumed     : string[55] = 'Untyped bit field assumed signed int                   ';
  txIdentDeclaredAsBoth        : string[56] = '''ident'' declared as both e~xternal and static           ';
  txDeclareIdentPriorToUseIn   : string[55] = 'Declare ''ident'' prior to use in prototype              ';
  txDivisionByZero             : string[56] = 'Division by ~zero                                       ';
  txInitializingIdentWithIdent : string[55] = 'Initializing ''ident'' with ''ident''                      ';
  txThisInitializationIsOnly   : string[56] = 'This initialization is only ~partially bracketed        ';
{$IFDEF TC101}
  txBitFieldsMustBe            : string[55] = 'Bit fields must be signed or unsigned int              ';
  txDeclarationDoesNotSpecify  : string[56] = 'Declaration does not ~specify a tag or an identifier    ';
{$ENDIF}

  { C++ warnings }
  txAssignmentToThisIsObsolete : string[53] = 'Assignment to ''this'' is obsolete                     ';
  txBaseInitializationWithoutA : string[53] = 'Base initialization without a class name             ';
  txFunctionsContainingIdent   : string[54] = 'Functions containing ''ident'' are not e~xpanded inline ';
  txFunctionIdentShouldHaveA   : string[53] = 'Function ''ident'' should have a prototype             ';
  txIdentIsBothAStructureTag   : string[54] = '''ident'' is both a structure tag and a ~name           ';
  txTemporaryUsedToInitialize  : string[54] = 'Temporary used to ~initialize ''ident''                 ';
  txTemporaryUsedForParameter  : string[53] = 'Temporary used for parameter ''ident''                 ';
  txTheConstantMemberIdentIs   : string[54] = 'The constant ~member ''ident'' is not initialized       ';
  txThisStyleOfFunction        : string[54] = 'This ~style of function definition is now obsolete    ';
  txUseOfOverloadIsNow         : string[53] = 'Use of ''overload'' is now unnecessary and obsolete    ';
  txObsoleteSyntaxUseInstead   : string[53] = 'Obsolete syntax, use ''::'' instead                    ';
  txAssigningIdentToIdent      : string[53] = 'Assigning ''ident'' to ''ident''                         ';
  txIdentHidesVirtualFunction  : string[53] = '''ident'' hides virtual function ''ident''               ';
  txNonConstFunctionIdent      : string[53] = 'Non-const function ''ident'' called for const object   ';

  { Frequent errors }
  txFunctionShouldReturnAValue : string[50] = 'Function should return a value                    ';
  txUnreachableCode            : string[50] = 'Unreachable code                                  ';
  txCodeHasNoEffect            : string[50] = 'Code has no effect                                ';
  txPossibleUseOfIdentBefore   : string[50] = 'Possible use of ''ident'' before definition         ';
  txIdentIsAssignedAValueWhich : string[51] = '''~ident'' is assigned a value which is not used     ';
  txParameterIdentIsNeverUsed  : string[51] = 'Parameter ''ident'' is ~never used                   ';
  txPossiblyIncorrect          : string[51] = 'Possibly incorrect ~assignment                     ';

  { Less common errors }
  txSuperfluousAndWithFunction : string[56] = 'Superfluous & with function or array                    ';
  txIdentDeclaredButNeverUsed  : string[57] = '''ide~nt'' declared but never used                         ';
  txAmbiguousOperatorsNeed     : string[56] = 'Ambiguous operators need parentheses                    ';
  txStructurePassedByValue     : string[57] = 'Structure ~passed by value                               ';
  txNoDeclarationForFunction   : string[57] = 'No ~declaration for function ''ident''                     ';
  txCallToFunctionWithNo       : string[56] = 'Call to function with no prototype                      ';
  txRestartingCompileUsing     : string[56] = 'Restarting compile using assembly                       ';
  txUnknownAssembler           : string[56] = 'Unknown assembler instruction                           ';
  txFunctionDefinitionCannotBe : string[56] = 'Function definition cannot be a typedef''ed declaration  ';
  txIllFormedPragma            : string[56] = 'Ill formed pragma                                       ';
{$IFNDEF TC101}
  txArrayVariableIdentIsNear   : string[57] = 'Array ~variable ''ident'' is near                          ';
{$ENDIF}

  { Names }
  txCodeNames                  : string[10] = 'Code names';
  txDataNames                  : string[10] = 'Data names';
  txBSSNames                   : string[9] = 'BSS names';
{$IFNDEF TC101}
  txFarDataNames               : string[14] = 'Far Data Names';
{$ENDIF}
  txSegmentName                : string[16] = 'Segment name    ';
  txGroupName                  : string[16] = 'Group name      ';
  txClassName                  : string[16] = 'Class name      ';

  { Make }
  txBreakMakeOn                : string[25] = 'Break make on            ';
{$IFNDEF TC101}
  txGenerateImportLibrary      : string[25] = 'Generate Import Library  ';
{$ENDIF}
  txCheckAutoDependencies      : string[25] = 'Check auto-dependencies  ';
  txWarnings                   : string[12] = 'Warnings    ';
  txErrors                     : string[12] = 'Errors      ';
  txFatalErrors                : string[12] = 'Fatal errors';
  txLink                       : string[12] = 'Link        ';
{$IFNDEF TC101}
  txNo                         : string[21] = 'No                   ';
  txUseDLLFileExports          : string[21] = 'Use DLL file exports ';
  txUseDEFFileExports          : string[22] = 'Use ~DEF file exports ';
{$ENDIF}

  { Linker }
  txMapFile                    : string[24] = 'Map file                ';
  txInitializeSegments         : string[24] = 'Initialize segments     ';
{$IFDEF TC101}
  txDefaultLibraries           : string[24] = 'Default libraries       ';
{$ELSE}
  txDefaultLibraries           : string[25] = 'Default ~libraries       ';
{$ENDIF}
  txGraphicsLibrary            : string[24] = 'Graphics library        ';
  txWarnDuplicateSymbols       : string[24] = 'Warn duplicate symbols  ';
  txNoStackWarning             : string[25] = '"~No stack" warning      ';
  txCaseSensitiveLink          : string[24] = 'Case-sensitive link     ';
{$IFDEF TC101}
  txOverlayEXE                 : string[24] = 'Overlay EXE             ';
  txOff                        : string[8] = 'Off     ';
{$ELSE}
  txCaseSensitiveExports       : string[25] = 'Cas~e-sensitive exports  ';
  txPackCodeSegments           : string[25] = 'P~ack code segments      ';
  txCodePackSize               : string[25] = 'Code Pack Si~ze          ';
  txSegmentAligment            : string[25] = 'Seg~ment Aligment        ';
  txOutput                     : string[24] = 'Output                  ';
  txOff                        : string[9] = 'O~ff     ';
{$ENDIF}
  txSegments                   : string[8] = 'Segments';
  txPublics                    : string[8] = 'Publics ';
  txDetailed                   : string[8] = 'Detailed';
{$IFNDEF TC101}
  txStandardDOSEXE             : string[18] = 'S~tandard DOS EXE ';
  txOverlaidDOSEXE             : string[18] = 'O~verlaid DOS EXE ';
  txWindowsEXE                 : string[18] = 'Windows E~XE      ';
  txWindowsDLL                 : string[18] = 'Wind~ows DLL      ';
{$ENDIF}

  { Debugger }
  txSourceDebugging            : string[21] = 'Source debugging     ';
  txDisplaySwapping            : string[21] = 'Display swapping     ';
  txProgramHeapKBytes          : string[21] = 'Program heap KBytes  ';
  txInspectorOptions           : string[17] = 'Inspector Options';
  txOn                         : string[10] = 'On        ';
  txStandalone                 : string[10] = 'Standalone';
  txNone3                      : string[10] = 'None      ';
  txNone4                      : string[6] = 'None  ';
  txAlways2                    : string[6] = 'Always';
  txShowInherited              : string[18] = 'Show inherited    ';
  txShowMethods                : string[19] = 'Show ~methods      ';
  txShowIntegersAs             : string[19] = 'Show ~integers as  ';
  txDecimal                    : string[8] = 'Decimal ';
  txHex                        : string[8] = 'Hex     ';
  txBoth                       : string[8] = 'Both    ';

  { Directories }
  txIncludeDirectories         : string[23] = 'Include directories    ';
  txLibraryDirectories         : string[23] = 'Library directories    ';
  txOutputDirectory            : string[23] = 'Output directory       ';

  { Environment }
  txPreferences                : string[13] = 'Preferences';
  txMouse                      : string[5] = 'Mouse';

  { Preferences and memory }
  txScreenSize                 : string[21] = 'Screen size          ';
{$IFDEF TC101}
  txUseEMSMemory               : string[22] = 'Use ~EMS memory       ';
  txUseExtendedMemory          : string[22] = 'Use E~xtended memory  ';
{$ELSE}
  txEMSMemoryPages             : string[40] = 'E~MS memory pages                       ';
  txExtendedMemoryStartAddress : string[40] = 'Extended memory start address in Kbytes ';
  txExtendedMemorySizeInKbytes : string[40] = 'E~xtended memory size in Kbytes         ';
{$ENDIF}
  txSaveOldMessages            : string[22] = 'Save old ~messages    ';
  txSourceTracking             : string[22] = 'Source ~tracking      ';
  txAutoSave                   : string[9] = 'Auto save';
  tx25Lines                    : string[11] = '25 lines   ';
  tx4350Lines                  : string[11] = '43/50 lines';
  txNewWindow                  : string[15] = 'New window     ';
  txCurrentWindow              : string[15] = 'Current window ';
  txEditorFiles                : string[14] = 'Editor files  ';
  txEnvironment2               : string[14] = 'Environment   ';
  txDesktop2                   : string[14] = 'Desktop       ';
  txProject                    : string[14] = 'Project       ';
{$IFNDEF TC101}
  txHistoryLists               : string[20] = 'History lists       ';
  txClipboard                  : string[20] = 'Clipboard           ';
  txWatchExpressions           : string[20] = 'Watch expressions   ';
  txBreakpoints                : string[20] = 'Breakpoints         ';
{$ENDIF}

  { Editor }
  txTabSize                    : string[22] = 'Tab size              ';
  txEditAutoSave               : string[22] = 'Edit auto save        ';
  txCreateBackupFiles          : string[22] = 'Create backup files   ';
  txInsertMode                 : string[22] = 'Insert mode           ';
  txAutoindentMode             : string[22] = 'Autoindent mode       ';
  txUseTabCharacter            : string[22] = 'Use tab character     ';
  txOptimalFill                : string[22] = 'Optimal fill          ';
  txBackspaceUnindents         : string[22] = 'Backspace unindents   ';
  txCursorThroughTabs          : string[22] = 'Cursor through tabs   ';
{$IFNDEF TC101}
  txGroupUndo                  : string[22] = 'Group Undo            ';
  txPersistentBlocks           : string[22] = 'Persistent blocks     ';
{$ENDIF}
  txDefaultExtension           : string[22] = 'Default extension     ';

  { Mouse }
  txMouseDoubleClick           : string[21] = 'Mouse double click   ';
  txRightMouseButton           : string[21] = 'Right mouse button   ';
  txReverseMouse               : string[21] = 'Reverse mouse        ';
  txFast                       : string[7] = 'Fast   ';
  txSlow                       : string[7] = 'Slow   ';
  txNothing                    : string[12] = 'Nothing     ';
  txTopicSearch                : string[12] = 'Topic search';
  txGoToCursor                 : string[12] = 'Go to cursor';
  txBreakpoint                 : string[12] = 'Breakpoint  ';
  txInspect                    : string[12] = 'Inspect     ';
  txEvaluate                   : string[12] = 'Evaluate    ';
  txAddWatch                   : string[12] = 'Add watch   ';

  { Mode For Display }
  txDefault                    : string[7] = 'Default';
  txColor                      : string[5] = 'Color';
  txBlackAndWhite              : string[15] = 'Black and white';
  txLCDOrComposite             : string[16] = 'LCD or composite';
  txMonochrome                 : string[10] = 'Monochrome';
  txYesTheScreenWasSnowy       : string[27] = 'Yes, the screen was "snowy"';
  txNoAlwaysTurnOffSnow        : string[34] = 'No, always turn off snow detection';
  txMaybeAlwaysCheckThe        : string[32] = 'Maybe, always check the hardware';

  { Adjust Colors }
  txCustomizeColors            : string[16] = 'Customize Colors';
  txDefaultColorSet            : string[17] = 'Default color set';
  txTurquoiseColorSet          : string[19] = 'Turquoise color set';
  txVersion1XColorSet          : string[21] = 'Version 1.x color set';
  txMainMenu                   : string[9] = 'Main Menu';
  txPullDownMenu               : string[14] = 'Pull-down Menu';
  txPopUpMenus                 : string[13] = 'Pop-~up Menus';
  txStatusLine                 : string[11] = 'Status Line';
  txEditWindow                 : string[11] = 'Edit Window';
  txOutputWindow               : string[13] = 'Output Window';
  txMessageWindow              : string[14] = 'Message Window';
  txWatchWindow                : string[12] = 'Watch Window';
  txProjectWindow              : string[15] = 'Pro~ject Window';
  txInspectorWindow            : string[16] = 'Inspector Window';
{$IFDEF TC101}
  txHelp                       : string[4] = 'Help';
{$ELSE}
  txHelpAndDesktop             : string[16] = 'Help and Desktop';
{$ENDIF}
  txModalHelp                  : string[11] = 'Moda~l Help';
  txDialogBox                  : string[10] = 'Dialog Box';

  { the colors of each window }
  txNormalText                 : string[11] = 'Normal Text';
  txFirstLetter                : string[12] = 'First letter';
  txSelectionBar               : string[13] = 'Selection bar';
  txSelectedLetter             : string[15] = 'Selected letter';
  txBorder                     : string[6] = 'Border';
  txDisabledEntry              : string[14] = 'Disabled entry';
  txDisabledSelected           : string[17] = 'Disabled selected';
  txTitle                      : string[5] = 'Title';
  txText                       : string[4] = 'Text';
  txActiveBorder               : string[13] = 'Active Border';
  txInactiveBorder             : string[15] = 'Inactive Border';
  txIcons                      : string[5] = 'Icons';
  txScrollBars                 : string[11] = 'Scroll bars';
  txThumbTabs                  : string[10] = 'Thumb tabs';
  txArrowHead                  : string[10] = 'Arrow head';
  txMarkedText                 : string[11] = 'Marked text';
  txCPULine                    : string[8] = 'CPU line';
  txBreak                      : string[5] = 'Break';
  txErrorMessage               : string[13] = 'Error message';
  txTrackingBar                : string[12] = 'Tracking bar';
  txTrackingCursor             : string[15] = 'Tracking cursor';
  txNormalMessage              : string[14] = 'Normal message';
  txSelectedMessage            : string[16] = 'Selected message';
  txMessageTrackingBar         : string[20] = 'Message tracking bar';
  txPositionPointer            : string[16] = 'Position pointer';
  txNormalWatch                : string[12] = 'Normal watch';
  txSelectedWatch              : string[14] = 'Selected watch';
  txNormalProject              : string[14] = 'Normal project';
  txSelectedProject            : string[16] = 'Selected project';
  txNormalInspector            : string[16] = 'Normal inspector';
  txSelectedInspector          : string[18] = 'Selected inspector';
  txKeywords2                  : string[8] = 'Keywords';
  txSelectedKeywords           : string[17] = 'Selected keywords';
  txTurboExample               : string[13] = 'Turbo example';
  txHighlightedText            : string[16] = 'Highlighted Text';
  txActive                     : string[6] = 'Active';
  txActiveButton               : string[13] = 'Active Button';
  txFrame                      : string[5] = 'Frame';
  txTypeIns                    : string[8] = 'Type Ins';
  txGroups                     : string[6] = 'Groups';
  txMessages2                  : string[8] = 'Messages';
  txButtons                    : string[7] = 'Buttons';
  txLists                      : string[5] = 'Lists';
  txCheckBoxes                 : string[11] = 'Check Boxes';
  txLabels                     : string[6] = 'Labels';
{$IFNDEF TC101}
  txDesktop3                   : string[7] = 'Desktop';
{$ENDIF}
  txBackground                 : string[10] = 'Background';
  txDestruct                   : string[8] = 'Destruct';
  txNormal                     : string[6] = 'Normal';
  txSelected                   : string[8] = 'Selected';
  txDisabled                   : string[8] = 'Disabled';
  txFirstLetters               : string[13] = 'First Letters';
  txInformation                : string[11] = 'Information';
  txNotification               : string[12] = 'Notification';
  txWarning                    : string[7] = 'Warning';
  txSelectOption               : string[13] = 'Select Option';

  { the test for snow }
  txWasThereSnowOnTheScreen    : string[29] = 'Was there snow on the screen?';
  txYesTheScreenWasSnowy2      : string[27] = 'Yes, the screen was "snowy"';
  txMaybeAlwaysCheckThe2       : string[32] = 'Maybe, always check the hardware';
  txNoAlwaysTurnOffSnow2       : string[37] = 'No, always turn off snow detection';

{$IFDEF TC101}
  ProgramTitle : string[30] = 'Turbo C++ Installation Program';
{$ELSE}
  ProgramTitle : string[32] = 'Borland C++ Installation Program';
{$ENDIF}

  { the file that is changed; the command line can name another one }
{$IFDEF TC101}
  ConfigName  : Str128 = 'TC.EXE';
{$ELSE}
  ConfigName  : Str128 = 'BC.EXE';
{$ENDIF}

  { what the files start with }
  ConfigMark  : string[29] = 'Turbo C Configuration File '^Z#0;
  ProjectMark : string[23] = 'Turbo C Project File '^Z#0;
  SectionMark : string[7] = #1#13#18#23#1^Z#0;

  { the versions that fit this program }
{$IFDEF TC101}
  TableVersion   : Word = $0800;
  ConfigVersion  : Word = $0A00;
  ProjectVersion : Word = $0700;

  extExe      : string[4] = '.EXE';
  nameTC      : string[2] = 'TC';
{$ELSE}
  TableVersion   : Word = $0900;
  ConfigVersion  : Word = $0B00;
  ProjectVersion : Word = $0701;

  extExe      : string[4] = '.EXE';
  nameBC      : string[2] = 'BC';
  extOvy      : string[4] = '.OVY';
  nameBCX     : string[3] = 'BCX';
{$ENDIF}

  txSigned    : string[8] = 'Signed  ';
  txUnsigned  : string[8] = 'Unsigned';
  txByte      : string[4] = 'Byte';
  txWord      : string[4] = 'Word';

  { keys that end the input of a field, and those that go into it }
  EndKeys     : CharSet = [kyEnter, kyEsc];
  TextKeys    : CharSet = [' '..#175];
  { keys that leave a menu as they are; none }
  LeaveKeys   : CharSet = [];

  OptionF     : Boolean = False;        { /F was given; nothing reads it }

  { characters of a frame: corners, lines, and joints, which nothing uses }
  Frame : record
    TopLeft, TopRight, BottomLeft, BottomRight   : Char;
    Horizontal, Vertical                         : Char;
    JointLeft, JointRight, JointTop, JointBottom : Char;
  end = (
    TopLeft    : #218;  TopRight    : #191;  BottomLeft : #192;  BottomRight : #217;
    Horizontal : #196;  Vertical    : #179;
    JointLeft  : #195;  JointRight  : #180;  JointTop   : #194;  JointBottom : #193);

  { the cursor when the program started }
  FirstCursor : CursorState = (X : $FFFF; Y : $FFFF);

  { the colors of this program; SetColors in the main program sets those for the screen it finds }
  atScreen      : Byte = $07;           { around the menus }
  atMenuHot     : Byte = $1B;           { the letter that selects }
  atMenuText    : Byte = $1E;
  atMenuBar     : Byte = $5E;
  atFrame       : Byte = $17;
  atTitle       : Byte = $1F;
  atMessage     : Byte = $1E;           { the last line }
  atMessageKey  : Byte = $1B;
  atError       : Byte = $4F;
  atHeading     : Byte = $0F;           { from here on, the editor's commands }
  atKeys        : Byte = $0B;
  atKeysLow     : Byte = $07;           { nothing uses it }
  atKeysChanged : Byte = $0F;
  atKeysBar     : Byte = $47;
  atKeysBad     : Byte = $4F;           { a command in conflict with another }

{ The compiler puts the first variable after each var at an even address. The original's addresses show the
  three parts }
var
  Unused1       : Str128;               { nothing uses the variables with this name }
  KeysDone      : Boolean;              { the editor's commands can be left }
  AskedMode     : Byte;
var
  LeadKey       : Char;                 { the first of two characters, for a key without one }
  LastKey       : Char;                 { how the last input ended }
  KeyScan       : Char;                 { the second byte of a key that is still to be read }
var
  IsColor       : Boolean;
  VideoSegment  : Word;
  VideoMode     : Byte;
  Regs          : Registers;
  MessageLine   : LineBuffer;           { what the message was written over }
  BlankLine     : String80;
  Unused2       : array[1..48] of Byte;
  ConfigFile    : file;
  Unused3       : Word;
  SecondKeys    : KeyList;              { the editor's keys: each command has two }
  FirstKeys     : KeyList;

implementation

end.
