{ BCINST: changes the settings of Borland C++'s IDE, in the program itself (BC.EXE, or BCX.OVY for protected
  mode) or in a configuration or project file.

        BCINST [/C | /B] [file]

  /C is for a color screen, /B for black and white. The file is BC.EXE without a name.

  With TC101 defined this is TCINST.EXE of Turbo C++ 1.01, for TC.EXE, and with TC100 as well that of 1.00. }

{$A+,B-,D-,E-,F-,I-,L-,N-,O-,R-,S-,V-}
{$M 16384,0,655360}

program BCInst;

uses
  Dos, Crt, FastWr, Globals, Video, Console, MenuWin, Input, Menus, KeyTable, Config, EditCmds, ModeMenu,
  ColorMnu, Screens;

const
{$IFNDEF TC101}
  { values of two options, Prolog/Epilog Code Generation and Output, by the kind of program: one bit for each
    kind, and the second option takes all bits of its kind }
  opWinAll        : Word = $0100;
  opWinExplicit   : Word = $0200;
  opWinSmart      : Word = $0400;
  opDLLAll        : Word = $0800;
  opDLLExplicit   : Word = $4000;
  opStandard      : Word = $8000;
  opOverlay       : Word = $0001;
  opWindowsEXE    : Word = $0700;
  opWindowsDLL    : Word = $4800;
{$ENDIF}

  OnText          : string[4] = 'On  ';
  OffText         : string[4] = 'Off ';

type
  { from an older form of the menus, it seems: nothing uses the table below, but the main program still fills
    in its pointers. The names are guesses }
  OldItem = record
    Unused1 : Word;
    Kind    : Word;                     { 1 has a procedure, 2 a variable }
    Unused2 : LongInt;
    Address : Pointer;
    Unused3 : LongInt;
  end;

const
  OldValue : Word = 1;
  OldItems : array[1..2] of OldItem = (
    (Unused1 : 0; Kind : 2; Unused2 : 0; Address : nil; Unused3 : 0),
    (Unused1 : 0; Kind : 1; Unused2 : 0; Address : nil; Unused3 : 0));

  { the options for the video mode in the order of the menu: default, color, black and white, LCD or
    composite, monochrome. bug: the third and the fourth are the same, so after LCD or composite was
    chosen the menu opens with the bar on black and white (only read, not run) }
  VideoModes : array[1..6] of Byte = ($FF, 3, 2, 2, 7, 0);

var
  MainMenu        : MenuPtr;
  SnowValues      : ValuePtr;
{$IFNDEF TC101}
  TwoOrOff        : ValuePtr;           { On is 2 }
{$ENDIF}
  Inverted        : ValuePtr;           { On is 0: the option switches something off }
  OnOrOff         : ValuePtr;
  MouseOption     : ConfigItemPtr;      { of the right mouse button }
  FirstMode       : Byte;               { the video mode at the start }
var
  IsConfigFile    : Boolean;            { the file is not a program }
var
  Key             : Byte;
  ColorOption     : ConfigItemPtr;
  SearchOption    : ConfigItemPtr;
  Unused          : string;
{$IFNDEF TC101}
  MenuTitle       : String80;
{$ENDIF}

  { in the BIOS: the model of the computer, and a place where Compaq writes its name }
  BiosModel       : Byte absolute $F000:$FFFE;
  BiosMaker       : array[1..6] of Char absolute $F000:$FFEA;

procedure StartUp;
var
  I       : Word;
  Arg     : Str128;
  Mode    : Byte;
  HasEGA  : Boolean;                    { or VGA }
  Compaq  : Boolean;
  R       : Registers;
{$IFNDEF TC101}
  Path    : PathStr;
  Name    : NameStr;
  Dir     : DirStr;
  Ext     : ExtStr;
{$ENDIF}

  procedure SetMonoColors;
  begin
    atKeys := $0F;
    atHeading := $07;
    atKeysLow := $0F;
    atKeysChanged := $07;
    atKeysBar := $70;
    atKeysBad := $01;
    atMessage := $0F;
    atMessageKey := $70;
    atError := $70;
    atMenuHot := atKeys;
    atMenuText := atHeading;
    atMenuBar := $70;
    atFrame := $07;
    atTitle := $0F;
  end;

  procedure SetColors;
  begin
    atMenuHot := $74;
    atMenuText := $70;
    atMenuBar := $0F;
    atFrame := $70;
    atTitle := $70;
    atMessage := $70;
    atMessageKey := $74;
    atError := $4F;
    atKeys := $17;
    atKeysLow := $17;
    atHeading := $70;
    atKeysChanged := $71;
    atKeysBar := $47;
    atKeysBad := $4F;
  end;

  procedure SetBlackAndWhite;
  begin
    atMenuHot := $0F;
    atMenuText := $07;
    atMenuBar := $70;
    atFrame := $07;
    atTitle := $0F;
    atMessage := $0F;
    atMessageKey := $70;
    atError := $70;
    atHeading := $07;
    atKeys := $0F;
    atKeysLow := $0F;
    atKeysChanged := $07;
    atKeysBar := $70;
    atKeysBad := $8F;
  end;

begin
  AskedMode := 0;
  HasEGA := False;
  Compaq := False;
  FillChar(BlankLine[1], 80, ' ');
  KeyScan := #0;
  LeadKey := #0;
  InitVideo;
  Mode := VideoMode;
  FirstMode := Mode;
  { a Compaq with its own display adapter has one color, but says that it has all }
  if (BiosModel = $2D) or (BiosModel = $9A) then
    Compaq := True;
  Move(BiosMaker, Arg[1], 6);
  Arg[0] := #6;
  if Arg = 'COMPAQ' then
    Compaq := True;
  R.AX := $1A00;                        { the kind of display: only a VGA answers }
  Intr($10, R);
  if R.AL = $1A then
    HasEGA := True;
  R.BL := $10;                          { the EGA's settings: BL changes }
  R.AX := $1200;
  Intr($10, R);
  if R.BL <> $10 then
    HasEGA := True;
  if (Compaq = True) and (HasEGA = False) then
    Mode := 2;
  for I := 1 to ParamCount do begin
    Arg := ParamStr(I);
    UpperCase(Arg);
    if Arg[1] = '/' then begin
      if (Length(Arg) > 1) and (Mode <> 7) then
        case Arg[2] of
          'C' : Mode := 3;
          'B' : Mode := 2;
          'F' : OptionF := True;
        end;
    end
    else
      ConfigName := Arg;
  end;
{$IFDEF TC101}
  CompleteName(ConfigName, nameTC, extExe, 79);
{$ELSE}
  Path := ConfigName;
  FSplit(Path, Dir, Name, Ext);
  if Name = 'BCX' then begin
    if Ext = '.EXE' then
      ConfigName := Dir + Name;
    CompleteName(ConfigName, nameBCX, extOvy, 79);
  end
  else
    CompleteName(ConfigName, nameBC, extExe, 79);
{$ENDIF}
  case Mode of
    0, 2 : begin
      Mode := 2;
      SetBlackAndWhite;
    end;
    7, 15 : begin
      Mode := 7;
      SetMonoColors;
    end;
  else
    Mode := 3;
    SetColors;
  end;
  TextMode(Mode);
  InitVideo;
  TextAttr := atScreen;
  ClrScr;
  TextAttr := atHeading;
end;

function MayQuit : Boolean;
begin
  MayQuit := Ask(' Quit without saving? (Y/N):', 'YN'#27) = 'Y';
end;

procedure Quit;
begin
  TextAttr := $07;
  TextMode(FirstMode);
  Window(1, 1, 80, 25);
  ClrScr;
  Halt;
end;

{$F+}

procedure AskToQuit;
begin
  if not OptionsChanged or MayQuit then
    Quit;
end;

procedure SaveInConfigFile;
begin
  ShowMessage(' Writing configuration to ' + ConfigName + '...', False);
  if WriteConfigFile(ConfigName) then
    MarkSaved
  else
    ShowMessage('Unable to write ' + ConfigName, True);
  if not IsProject then
    ShowMessage('The modifications may be overridden by .PRJ files', True);
end;

{ bug: No does not mean No. The changes are not written, but the message about other files comes all the
  same (only read, not run) }
procedure SaveInProgram;
begin
  if Ask(' Save changes to ' + ConfigName + '? (Y/N):', 'YN'#27) = 'Y' then begin
    ShowMessage(' Writing configuration to ' + ConfigName, False);
    ProcessProgram(False);
    MarkSaved;
  end;
  ShowMessage('The modifications may be overridden by .TC or .PRJ files', True);
end;

{ the default extension has a period in the option, and none in the menu }
procedure HidePeriod;
var
  P : ConfigItemPtr;
begin
  P := FindItem(323);
  if P <> nil then
    with P^ do begin
      Dec(Size);
      Inc(LongInt(Data));
      Inc(LongInt(Original));
    end;
end;

procedure ShowPeriod;
var
  P : ConfigItemPtr;
begin
  P := FindItem(323);
  if P <> nil then
    with P^ do begin
      Inc(Size);
      Dec(LongInt(Data));
      Dec(LongInt(Original));
      Data^[0] := Ord('.');
    end;
end;

procedure Save;
begin
  ShowPeriod;
  if MouseOption <> nil then
    Inc(MouseOption^.Size);
  if not OptionsChanged then
    ShowMessage('No changes made', True)
  else if IsConfigFile then
    SaveInConfigFile
  else
    SaveInProgram;
  HidePeriod;
  if MouseOption <> nil then
    Dec(MouseOption^.Size);
end;

procedure ChangeCommands;
var
  Ok : Boolean;
  P  : ConfigItemPtr;
begin
  P := FindItem(9);
  if P = nil then
    ShowMessage('No editor command table present', True)
  else begin
    Ok := UnpackTable(P^.Data^);
    if Ok then begin
      Ok := False;
      ModifyCommands(Ok);
      if Ok then begin
        Ok := PackTable(P^.Data^, P^.Size);
        if not Ok then begin
          ShowMessage('Editor command changes too complex', True);
          Move(P^.Original^, P^.Data^, P^.Size);
        end;
      end;
    end
    else
      ShowMessage('Cannot modify a TEMC produced command table', True);
  end;
end;

{$IFNDEF TC101}
{$F-}

function FileName(Path : string) : string;
var
  Dir, Name, Ext : string;
begin
  FSplit(Path, Dir, Name, Ext);
  FileName := Name + Ext;
end;

{$F+}
{$ENDIF}

{ the option holds three tables with the colors: for color, for monochrome, and for black and white. Gives the
  place of the one for the mode that the user has chosen }
function ColorOffset : Integer;
var
  P : ConfigItemPtr;
begin
  P := FindItem(415);
  case P^.Data^[0] of
    2 : ColorOffset := 2 * 241;
    3 : ColorOffset := 0;
    7 : ColorOffset := 241;
    $FF :
      case VideoMode of
        2 : ColorOffset := 2 * 241;
        3 : ColorOffset := 0;
        7 : ColorOffset := 241;
      end;
  end;
end;

{$F-}

begin
  StartUp;
  ShowMessage(' Reading configuration...', False);
  IsConfigFile := ReadConfigFile(ConfigName);
  if not IsConfigFile then
    ProcessProgram(True);
  HidePeriod;
  OldItems[1].Address := @OldValue;
{$IFNDEF TC101}
  MenuTitle := txInstalling + FileName(ConfigName);
{$ENDIF}
  OldItems[2].Address := @SaveInConfigFile;
  OnOrOff := NewValue(@OnText, 1, NewValue(@OffText, 0, nil));
{$IFNDEF TC101}
  TwoOrOff := NewValue(@OnText, 2, NewValue(@OffText, 0, nil));
{$ENDIF}
  Inverted := NewValue(@OffText, 1, NewValue(@OnText, 0, nil));
{$IFDEF TC100}
  SnowValues := NewValue(@txYesTheScreenWasSnowy2, 0,
    NewValue(@txNoAlwaysTurnOffSnow2, 1,
{$ELSE}
  SnowValues := NewValue(@txYesTheScreenWasSnowy2, 1,
    NewValue(@txNoAlwaysTurnOffSnow2, 0,
{$ENDIF}
    NewValue(@txMaybeAlwaysCheckThe2, 2, nil)));
  ColorOption := FindItem(11);
  SearchOption := FindItem(419);
  MouseOption := FindItem(417);
  { the option is a word, and the menu only changes its low byte }
  if MouseOption <> nil then
    Dec(MouseOption^.Size);
  MainMenu :=
{$IFDEF TC101}
    NewMenu(@txInstallationMenu, 20, 2, ProgramTitle + ' ' + VersionText,
{$ELSE}
    NewMenu(@MenuTitle, 20, 2, ProgramTitle + ' ' + VersionText,
{$ENDIF}
      NewSubMenu(@txSearch,
        NewMenu(@txSearch, 0, 0, 'Install default search settings',
          NewBits(@txDirection, SearchOption, 0, 1,
            NewValue(@txBackward, 1,
            NewValue(@txForward, 0, nil)),
          NewBits(@txScope, SearchOption, 1, 1,
            NewValue(@txGlobal, 0,
            NewValue(@txSelectedText, 1, nil)),
          NewBits(@txOrigin, SearchOption, 2, 1,
            NewValue(@txFromCursor, 0,
            NewValue(@txEntireScope, 1, nil)),
          NewBits(@txCaseSensitive, SearchOption, 3, 1, Inverted,
          NewBits(@txWholeWordsOnly, SearchOption, 5, 1, OnOrOff,
          NewBits(@txRegularExpression, SearchOption, 4, 1, OnOrOff,
          NewBits(@txPromptOnReplace, SearchOption, 13, 1, OnOrOff, nil)))))))),
      NewSubMenu(@txRun,
        NewMenu(@txRun, 0, 0, 'Selection option to install',
          NewText(@txArguments, FindItem(320), txArguments, False, nil)),
      NewSubMenu(@txOptions,
        NewMenu(@txOptions, 0, 0, 'Select option to install',
          NewChoice(@txFullMenus, FindItem(410), Inverted,
          NewSubMenu(@txCompiler,
            NewMenu(@txCompiler, 0, 0, 'Select compiler options to install',
              NewSubMenu(@txCodeGeneration,
                NewMenu(@txCodeGeneration, 0, 0, 'Installing code generation options',
{$IFDEF TC101}
                  NewChoice(@txOverlaySupport, FindItem(279), OnOrOff,
                  NewChoice(@txWordAlignment, FindItem(255), OnOrOff,
                  NewChoice(@txDuplicateStringsMerged, FindItem(278), OnOrOff,
{$IFDEF TC100}
                  NewChoice(@txUnsignedCharacters, FindItem(260), Inverted,
{$ELSE}
                  NewChoice(@txUnsignedCharacters, FindItem(260), OnOrOff,
{$ENDIF}
                  NewChoice(@txStandardStackFrame, FindItem(276), OnOrOff,
                  NewChoice(@txTestStackOverflow, FindItem(269), OnOrOff,
{$ENDIF}
                  NewList(@txModel, FindItem(252), txSelectOption,
                    NewValue(@txTiny, 0,
                    NewValue(@txSmall, 1,
                    NewValue(@txMedium, 2,
                    NewValue(@txCompact, 3,
                    NewValue(@txLarge, 4,
                    NewValue(@txHuge, 5, nil)))))),
{$IFNDEF TC101}
                  NewChoice(@txTreatEnumsAsInts, FindItem(287), OnOrOff,
                  NewChoice(@txWordAlignment, FindItem(255), OnOrOff,
                  NewChoice(@txDuplicateStringsMerged, FindItem(278), OnOrOff,
                  NewChoice(@txUnsignedCharacters, FindItem(260), OnOrOff,
                  NewChoice(@txPrecompiledHeaders, FindItem(290), TwoOrOff,
                  NewList(@txAssumeSSNotEqualDS, FindItem(281), txSelectOption,
                    NewValue(@txDefaultForMemoryModel, 0,
                    NewValue(@txNever, 1,
                    NewValue(@txAlways, 256, nil))),
{$ENDIF}
                  NewText(@txDefines, FindItem(307), txDefines, False,
                  NewSubMenu(@txMore,
{$IFDEF TC101}
                    NewMenu(@txMore, 0, 0, 'Select compiler options to install',
                      NewChoice(@txGenerateUnderbars, FindItem(284), OnOrOff,
                      NewChoice(@txLineNumbersDebugInfo, FindItem(271), OnOrOff,
                      NewChoice(@txDebugInfoInOBJs, FindItem(270), OnOrOff,
{$IFDEF TC100}
                      NewChoice(@txAssumeSSNotEqualDS, FindItem(281), OnOrOff,
                      NewChoice(@txTreatEnumsAsInts, FindItem(287), OnOrOff,
                      NewChoice(@txFastFloatingPoint, FindItem(257), OnOrOff,
{$ELSE}
                      NewChoice(@txTreatEnumsAsInts, FindItem(287), OnOrOff,
                      NewChoice(@txFastFloatingPoint, FindItem(257), OnOrOff,
                      NewChoice(@txAssumeSSNotEqualDS, FindItem(281), OnOrOff,
{$ENDIF}
{$ELSE}
                    NewMenu(@txAdvancedCodeGeneration, 0, 0, 'Select compiler options to install',
{$ENDIF}
                      NewList(@txFloatingPoint, FindItem(256), txSelectOption,
                        NewValue(@txNone, 0,
                        NewValue(@txEmulation, 1,
                        NewValue(@tx8087, 2,
                        NewValue(@tx80287, 3, nil)))),
                      NewList(@txInstructionSet, FindItem(253), txSelectOption,
                        NewValue(@tx8088, 0,
                        NewValue(@tx80186, 1,
                        NewValue(@tx80286, 2, nil))),
{$IFDEF TC101}
                      NewChoice(@txCallingConvention, FindItem(275),
                        NewValue(@txC, 0,
                        NewValue(@txPascal, 1, nil)), nil)))))))))), nil)))))))))),
{$ELSE}
                      NewChoice(@txGenerateUnderbars, FindItem(284), OnOrOff,
                      NewChoice(@txLineNumbersDebugInfo, FindItem(271), OnOrOff,
                      NewChoice(@txDebugInfoInOBJs, FindItem(270), OnOrOff,
                      NewChoice(@txFastFloatingPoint, FindItem(257), OnOrOff,
                      NewChoice(@txFastHugePointers, FindItem(280), OnOrOff,
                      NewChoice(@txGenerateCOMDEFs, FindItem(292), OnOrOff,
                      NewChoice(@txAutomaticFarData, FindItem(293), OnOrOff,
                      NewNumber(@txFarDataThreshold, FindItem(294), 1, 65535, 'far data threshold', nil))))))))))),
                          nil)))))))))),
              NewSubMenu(@txEntryExitCode,
                NewMenu(@txEntryExitCode, 0, 0, 'Entry/Exit Code Generation',
                  NewList(@txPrologEpilogCodeGeneration, FindItem(279), txSelectOption,
                    NewValue(@txDOSStandard, opStandard,
                    NewValue(@txDOSOverlay, opOverlay,
                    NewValue(@txWindowsExplicitFunctions, opWinExplicit,
                    NewValue(@txWindowsAllFunctions, opWinAll,
                    NewValue(@txWindowsSmartCallbacks, opWinSmart,
                    NewValue(@txWindowsDLLAllFunctions, opDLLAll,
                    NewValue(@txWindowsDLLExplicit, opDLLExplicit, nil))))))),
                  NewChoice(@txCallingConvention, FindItem(275),
                    NewValue(@txC, 0,
                    NewValue(@txPascal, 1, nil)),
                  NewChoice(@txStandardStackFrame, FindItem(276), OnOrOff,
                  NewChoice(@txTestStackOverflow, FindItem(269), OnOrOff, nil))))),
{$ENDIF}
              NewSubMenu(@txCppOptions,
{$IFDEF TC101}
                NewMenu(@txCppOptions, 0, 0, 'Selecte option to install',
{$ELSE}
                NewMenu(@txCppOptions, 0, 0, 'Select option to install',
{$ENDIF}
                  NewList(@txCppVirtualTables, FindItem(286), txSelectOption,
                    NewValue(@txSmart, 3,
                    NewValue(@txLocal, 0,
                    NewValue(@txExternal, 1,
                    NewValue(@txPublic, 2, nil)))),
                  NewChoice(@txUseCppCompiler, FindItem(299),
                    NewValue(@txCPPExtensionOnly, 0,
                    NewValue(@txCppAlways, 1, nil)),
{$IFDEF TC101}
                  NewChoice(@txOutOfLineInlineFunctions, FindItem(288), OnOrOff, nil)))),
{$ELSE}
                  NewChoice(@txOutOfLineInlineFunctions, FindItem(288), Inverted,
                  NewChoice(@txFarVirtualTablePointers, FindItem(291), Inverted, nil))))),
{$ENDIF}
              NewSubMenu(@txOptimizations,
                NewMenu(@txOptimizations, 0, 0, 'Installing optimization options',
                  NewChoice(@txRegisterOptimization, FindItem(274), OnOrOff,
                  NewChoice(@txJumpOptimization, FindItem(273), OnOrOff,
                  NewList(@txRegisterVariables, FindItem(277), txSelectOption,
                    NewValue(@txNone2, 0,
                    NewValue(@txRegisterKeyword, 2,
                    NewValue(@txAutomatic, 1, nil))),
                  NewChoice(@txOptimizeFor, FindItem(272),
                    NewValue(@txSpeed, 1,
                    NewValue(@txSize, 0, nil)), nil))))),
              NewSubMenu(@txSource,
                NewMenu(@txSource, 0, 0, 'Installing source options',
                  NewChoice(@txNestedComments, FindItem(261), OnOrOff,
                  NewList(@txKeywords, FindItem(259), txSelectOption,
{$IFDEF TC101}
                    NewValue(@txTurboCpp, 0,
{$ELSE}
                    NewValue(@txBorlandCpp, 0,
{$ENDIF}
                    NewValue(@txANSI, 1,
                    NewValue(@txUNIXV, 2,
                    NewValue(@txKernighanAndRitchie, 3, nil)))),
{$IFDEF TC101}
                  NewNumberText(@txIdentifierLength, FindItem(265), FindItem(304), 1, 32, 'identifier', nil)))),
{$ELSE}
                  NewNumber(@txIdentifierLength, FindItem(265), 1, 32, 'identifier', nil)))),
{$ENDIF}
              NewSubMenu(@txMessages,
                NewMenu(@txMessages, 0, 0, 'Installing warning options',
{$IFDEF TC101}
                  NewNumberText(@txErrorsStopAfter, FindItem(263), FindItem(305), 0, 255, 'error',
                  NewNumberText(@txWarningsStopAfter, FindItem(264), FindItem(306), 0, 255, 'warning',
{$ELSE}
                  NewNumber(@txErrorsStopAfter, FindItem(263), 0, 255, 'error',
                  NewNumber(@txWarningsStopAfter, FindItem(264), 0, 255, 'warning',
{$ENDIF}
                  NewChoice(@txDisplayWarnings, FindItem(262), OnOrOff,
                  NewSubMenu(@txPortability,
                    NewMenu(@txPortability, 0, 0, 'Toggle Warnings between "On" and "Off" by pressing ENTER',
                      NewChoice(@txNonPortablePointer, FindItem(642), OnOrOff,
                      NewChoice(@txNonPortablePointer2, FindItem(630), OnOrOff,
                      NewChoice(@txConstantOutOfRangeIn, FindItem(632), OnOrOff,
                      NewChoice(@txConstantIsLong, FindItem(629), OnOrOff,
                      NewChoice(@txConversionMayLose, FindItem(636), OnOrOff,
                      NewChoice(@txMixingPointersToSignedAnd, FindItem(646), OnOrOff, nil))))))),
                  NewSubMenu(@txANSIViolations,
                    NewMenu(@txANSIViolations, 0, 0, 'Toggle Warnings between "On" and "Off" by pressing ENTER',
                      NewChoice(@txVoidFunctionsMayNotReturnA, FindItem(644), OnOrOff,
                      NewChoice(@txBothReturnAndReturnOfA, FindItem(610), OnOrOff,
                      NewChoice(@txSuspiciousPointer, FindItem(640), OnOrOff,
                      NewChoice(@txUndefinedStructureIdent, FindItem(650), OnOrOff,
                      NewChoice(@txRedefinitionOfIdentIsNot, FindItem(633), OnOrOff,
                      NewChoice(@txHexadecimalValueMoreThan, FindItem(645), OnOrOff,
                      NewSubMenu(@txMore,
                        NewMenu(@txMore, 0, 0, 'Toggle Warnings between "On" and "Off" by pressing ENTER',
{$IFDEF TC101}
                          NewChoice(@txCaseBypassesInitialization, FindItem(649), OnOrOff,
                          NewChoice(@txGotoBypassesInitialization, FindItem(626), OnOrOff,
{$ENDIF}
                          NewChoice(@txUntypedBitFieldAssumed, FindItem(652), OnOrOff,
                          NewChoice(@txIdentDeclaredAsBoth, FindItem(651), OnOrOff,
                          NewChoice(@txDeclareIdentPriorToUseIn, FindItem(653), OnOrOff,
                          NewChoice(@txDivisionByZero, FindItem(648), OnOrOff,
                          NewChoice(@txInitializingIdentWithIdent, FindItem(603), OnOrOff,
{$IFDEF TC101}
                          NewChoice(@txThisInitializationIsOnly, FindItem(616), OnOrOff,
                          NewChoice(@txBitFieldsMustBe, FindItem(619), OnOrOff,
                          NewChoice(@txDeclarationDoesNotSpecify, FindItem(620), OnOrOff, nil))))))))))), nil)))))))),
{$ELSE}
                          NewChoice(@txThisInitializationIsOnly, FindItem(616), OnOrOff, nil))))))), nil)))))))),
{$ENDIF}
                  NewSubMenu(@txCppWarnings,
                    NewMenu(@txCppWarnings, 0, 0, 'Toggle Warnings between "On" and "Off" by pressing ENTER',
                      NewChoice(@txAssignmentToThisIsObsolete, FindItem(601), OnOrOff,
                      NewChoice(@txBaseInitializationWithoutA, FindItem(613), OnOrOff,
                      NewChoice(@txFunctionsContainingIdent, FindItem(612), OnOrOff,
                      NewChoice(@txFunctionIdentShouldHaveA, FindItem(602), OnOrOff,
                      NewChoice(@txIdentIsBothAStructureTag, FindItem(604), OnOrOff,
                      NewChoice(@txTemporaryUsedToInitialize, FindItem(605), OnOrOff,
                      NewChoice(@txTemporaryUsedForParameter, FindItem(609), OnOrOff,
                      NewChoice(@txTheConstantMemberIdentIs, FindItem(611), OnOrOff,
                      NewChoice(@txThisStyleOfFunction, FindItem(614), OnOrOff,
                      NewChoice(@txUseOfOverloadIsNow, FindItem(615), OnOrOff,
                      NewChoice(@txObsoleteSyntaxUseInstead, FindItem(617), OnOrOff,
                      NewChoice(@txAssigningIdentToIdent, FindItem(656), OnOrOff,
                      NewChoice(@txIdentHidesVirtualFunction, FindItem(657), OnOrOff,
                      NewChoice(@txNonConstFunctionIdent, FindItem(658), OnOrOff, nil))))))))))))))),
                  NewSubMenu(@txFrequentErrors,
                    NewMenu(@txFrequentErrors, 0, 0, 'Toggle Warnings between "On" and "Off" by pressing ENTER',
                      NewChoice(@txFunctionShouldReturnAValue, FindItem(635), OnOrOff,
                      NewChoice(@txUnreachableCode, FindItem(641), OnOrOff,
                      NewChoice(@txCodeHasNoEffect, FindItem(637), OnOrOff,
                      NewChoice(@txPossibleUseOfIdentBefore, FindItem(631), OnOrOff,
                      NewChoice(@txIdentIsAssignedAValueWhich, FindItem(638), OnOrOff,
                      NewChoice(@txParameterIdentIsNeverUsed, FindItem(623), OnOrOff,
                      NewChoice(@txPossiblyIncorrect, FindItem(634), OnOrOff,
                      NewSubMenu(@txMore,
                        NewMenu(@txMore, 0, 0, 'Toggle Warnings between "On" and "Off" by pressing ENTER',
                          NewChoice(@txSuperfluousAndWithFunction, FindItem(622), OnOrOff,
                          NewChoice(@txIdentDeclaredButNeverUsed, FindItem(647), OnOrOff,
                          NewChoice(@txAmbiguousOperatorsNeed, FindItem(621), OnOrOff,
                          NewChoice(@txStructurePassedByValue, FindItem(643), OnOrOff,
                          NewChoice(@txNoDeclarationForFunction, FindItem(654), OnOrOff,
                          NewChoice(@txCallToFunctionWithNo, FindItem(628), OnOrOff,
                          NewChoice(@txRestartingCompileUsing, FindItem(624), OnOrOff,
                          NewChoice(@txUnknownAssembler, FindItem(625), OnOrOff,
                          NewChoice(@txFunctionDefinitionCannotBe, FindItem(655), OnOrOff,
{$IFDEF TC101}
                          NewChoice(@txIllFormedPragma, FindItem(639), OnOrOff, nil))))))))))),
                              nil))))))))), nil)))))))),
{$ELSE}
                          NewChoice(@txIllFormedPragma, FindItem(639), OnOrOff,
                          NewChoice(@txArrayVariableIdentIsNear, FindItem(659), OnOrOff, nil)))))))))))),
                              nil))))))))), nil)))))))),
{$ENDIF}
              NewSubMenu(@txNames,
                NewMenu(@txNames, 0, 0, 'Installing names',
                  NewSubMenu(@txCodeNames,
                    NewMenu(@txCodeNames, 0, 0, 'Select CODE name to install',
                      NewText(@txSegmentName, FindItem(308), txSegmentName, True,
                      NewText(@txGroupName, FindItem(309), txGroupName, True,
                      NewText(@txClassName, FindItem(310), txClassName, True, nil)))),
                  NewSubMenu(@txDataNames,
                    NewMenu(@txDataNames, 0, 0, 'Select DATA name to install',
                      NewText(@txSegmentName, FindItem(311), txSegmentName, True,
                      NewText(@txGroupName, FindItem(312), txGroupName, True,
                      NewText(@txClassName, FindItem(313), txClassName, True, nil)))),
                  NewSubMenu(@txBSSNames,
                    NewMenu(@txBSSNames, 0, 0, 'Select BSS name to install',
                      NewText(@txSegmentName, FindItem(314), txSegmentName, True,
                      NewText(@txGroupName, FindItem(315), txGroupName, True,
{$IFDEF TC101}
                      NewText(@txClassName, FindItem(316), txClassName, True, nil)))), nil)))), nil))))))),
{$ELSE}
                      NewText(@txClassName, FindItem(316), txClassName, True, nil)))),
                  NewSubMenu(@txFarDataNames,
                    NewMenu(@txFarDataNames, 0, 0, 'Select FAR DATA name to install',
                      NewText(@txSegmentName, FindItem(317), txSegmentName, True,
                      NewText(@txGroupName, FindItem(318), txGroupName, True,
                      NewText(@txClassName, FindItem(319), txClassName, True, nil)))), nil))))), nil)))))))),
{$ENDIF}
          NewSubMenu(@txMake,
            NewMenu(@txMake, 0, 0, 'Installing make options',
              NewList(@txBreakMakeOn, FindItem(201), txSelectOption,
                NewValue(@txWarnings, 0,
                NewValue(@txErrors, 1,
                NewValue(@txFatalErrors, 2,
                NewValue(@txLink, 3, nil)))),
{$IFNDEF TC101}
              NewList(@txGenerateImportLibrary, FindItem(215), 'Generate Import Library',
                NewValue(@txNo, 0,
                NewValue(@txUseDLLFileExports, 1,
                NewValue(@txUseDEFFileExports, 2, nil))),
{$ENDIF}
{$IFDEF TC101}
              NewChoice(@txCheckAutoDependencies, FindItem(203), OnOrOff, nil))),
{$ELSE}
              NewChoice(@txCheckAutoDependencies, FindItem(203), OnOrOff, nil)))),
{$ENDIF}
          NewSubMenu(@txLinker,
            NewMenu(@txLinker, 0, 0, 'Installing linker options',
              NewList(@txMapFile, FindItem(241), txSelectOption,
                NewValue(@txOff, 0,
                NewValue(@txSegments, 1,
                NewValue(@txPublics, 2,
                NewValue(@txDetailed, 3, nil)))),
{$IFNDEF TC101}
              NewList(@txOutput, FindItem(246), txSelectOption,
                NewValue(@txStandardDOSEXE, opStandard,
                NewValue(@txOverlaidDOSEXE, opOverlay,
                NewValue(@txWindowsEXE, opWindowsEXE,
                NewValue(@txWindowsDLL, opWindowsDLL, nil)))),
{$ENDIF}
              NewChoice(@txInitializeSegments, FindItem(242), OnOrOff,
{$IFDEF TC101}
              NewChoice(@txDefaultLibraries, FindItem(243), OnOrOff,
{$ELSE}
              NewChoice(@txDefaultLibraries, FindItem(243), Inverted,
{$ENDIF}
              NewChoice(@txGraphicsLibrary, FindItem(206), OnOrOff,
              NewChoice(@txWarnDuplicateSymbols, FindItem(245), OnOrOff,
{$IFDEF TC100}
              { bug: 269 is the compiler's 'Test stack overflow'. The linker's option is 247 }
              NewChoice(@txNoStackWarning, FindItem(269), Inverted,
{$ELSE}
              NewChoice(@txNoStackWarning, FindItem(247), Inverted,
{$ENDIF}
              NewChoice(@txCaseSensitiveLink, FindItem(244), OnOrOff,
{$IFDEF TC101}
              NewChoice(@txOverlayEXE, FindItem(246), OnOrOff, nil))))))))),
{$ELSE}
              NewChoice(@txCaseSensitiveExports, FindItem(249), OnOrOff,
              { bug (seen by running): Inverted is wrong here. 1 packs, as in the IDE's Linker dialog and in TLINK,
                so this line shows Off when the segments are packed, and On when they are not }
              NewChoice(@txPackCodeSegments, FindItem(248), Inverted,
              NewNumber(@txCodePackSize, FindItem(250), 2, 65535, 'code packing',
              NewNumber(@txSegmentAligment, FindItem(1200), 2, 65535, 'segment alignment', nil))))))))))))),
{$ENDIF}
          NewSubMenu(@txDebugger,
            NewMenu(@txDebugger, 0, 0, 'Installing debugger options',
              NewList(@txSourceDebugging, FindItem(205), txSelectOption,
                NewValue(@txOn, 0,
                NewValue(@txStandalone, 1,
                NewValue(@txNone3, 2, nil))),
              NewList(@txDisplaySwapping, FindItem(204), txSelectOption,
                NewValue(@txNone4, 0,
                NewValue(@txSmart, 1,
                NewValue(@txAlways2, 2, nil))),
              NewNumber(@txProgramHeapKBytes, FindItem(214), 4, 640, 'program heap KBytes',
              NewSubMenu(@txInspectorOptions,
                NewMenu(@txInspectorOptions, 0, 0, txSelectOption,
                  NewChoice(@txShowInherited, FindItem(210), OnOrOff,
                  NewChoice(@txShowMethods, FindItem(211), OnOrOff,
                  NewList(@txShowIntegersAs, FindItem(212), txSelectOption,
                    NewValue(@txDecimal, 1,
                    NewValue(@txHex, 2,
                    NewValue(@txBoth, 3, nil))), nil)))), nil))))),
          NewSubMenu(@txDirectories,
            NewMenu(@txDirectories, 0, 0, 'Installing Directories',
              NewText(@txIncludeDirectories, FindItem(302), txIncludeDirectories, True,
              NewText(@txLibraryDirectories, FindItem(303), txLibraryDirectories, True,
              NewText(@txOutputDirectory, FindItem(301), txOutputDirectory, True, nil)))),
          NewSubMenu(@txEnvironment,
            NewMenu(@txEnvironment, 0, 0, 'Installing environment options',
              NewSubMenu(@txPreferences,
                NewMenu(@txPreferences, 0, 0, 'Change the editing environment settings.',
                  NewList(@txScreenSize, FindItem(407), txSelectOption,
                    NewValue(@tx25Lines, 25,
                    NewValue(@tx4350Lines, 43, nil)),
                  NewChoice(@txSaveOldMessages, FindItem(202), OnOrOff,
                  NewChoice(@txSourceTracking, FindItem(421),
                    NewValue(@txNewWindow, 0,
                    NewValue(@txCurrentWindow, 1, nil)),
                  NewSubMenu(@txAutoSave,
                    NewMenu(@txAutoSave, 0, 0, 'Change the editing environment settings.',
                      NewChoice(@txEditorFiles, FindItem(401), OnOrOff,
                      NewChoice(@txEnvironment2, FindItem(406), OnOrOff,
                      NewChoice(@txDesktop2, FindItem(418), OnOrOff,
                      NewChoice(@txProject, FindItem(420), OnOrOff, nil))))), nil))))),
              NewSubMenu(@txEditor,
                NewMenu(@txEditor, 0, 0, 'Change the editing environment settings.',
                  NewChoice(@txCreateBackupFiles, FindItem(402), OnOrOff,
                  NewBits(@txInsertMode, FindItem(416), 0, 1, Inverted,
                  NewBits(@txAutoindentMode, FindItem(416), 1, 1, OnOrOff,
                  NewBits(@txUseTabCharacter, FindItem(416), 2, 1, OnOrOff,
                  NewBits(@txOptimalFill, FindItem(416), 8, 1, OnOrOff,
                  NewBits(@txBackspaceUnindents, FindItem(416), 5, 1, OnOrOff,
                  NewBits(@txCursorThroughTabs, FindItem(416), 9, 1, OnOrOff,
{$IFNDEF TC101}
                  NewBits(@txGroupUndo, FindItem(416), 11, 1, OnOrOff,
                  NewBits(@txPersistentBlocks, FindItem(416), 4, 1, OnOrOff,
{$ENDIF}
{$IFDEF TC101}
                  NewNumberText(@txTabSize, FindItem(405), FindItem(412), 2, 16, 'Tab',
{$ELSE}
                  NewNumber(@txTabSize, FindItem(405), 2, 16, 'Tab',
{$ENDIF}
{$IFDEF TC101}
                  NewText(@txDefaultExtension, FindItem(323), txDefaultExtension, True, nil)))))))))),
{$ELSE}
                  NewText(@txDefaultExtension, FindItem(323), txDefaultExtension, True, nil)))))))))))),
{$ENDIF}
              NewSubMenu(@txMouse,
                NewMenu(@txMouse, 0, 0, 'Change the editing environment settings.',
                  NewList(@txMouseDoubleClick, FindItem(409), txSelectOption,
                    NewValue(@txFast, 1,
                    NewValue(@txMedium, 7,
                    NewValue(@txSlow, 20, nil))),
                  NewList(@txRightMouseButton, FindItem(417), txSelectOption,
                    NewValue(@txNothing, 255,
                    NewValue(@txTopicSearch, 135,
                    NewValue(@txGoToCursor, 153,
                    NewValue(@txBreakpoint, 157,
                    NewValue(@txInspect, 163,
                    NewValue(@txEvaluate, 155,
                    NewValue(@txAddWatch, 159, nil))))))),
{$IFDEF TC101}
                  NewChoice(@txReverseMouse, FindItem(408), OnOrOff, nil)))), nil)))),
{$ELSE}
                  NewChoice(@txReverseMouse, FindItem(408), OnOrOff, nil)))),
              NewSubMenu(@txDesktop,
                NewMenu(@txDesktop, 0, 0, 'Change the desktop environment settints.',
                  NewChoice(@txHistoryLists, FindItem(422), OnOrOff,
                  NewChoice(@txClipboard, FindItem(423), OnOrOff,
                  NewChoice(@txWatchExpressions, FindItem(424), OnOrOff,
                  NewChoice(@txBreakpoints, FindItem(425), OnOrOff, nil))))), nil))))),
{$ENDIF}
          NewSubMenu(@txSwapToMemory,
            NewMenu(@txSwapToMemory, 0, 0, 'Memory swapping options',
{$IFDEF TC101}
              NewChoice(@txUseEMSMemory, FindItem(207), OnOrOff,
              NewChoice(@txUseExtendedMemory, FindItem(208), Inverted, nil))),
                  nil))))))))),
{$ELSE}
              NewNumber(@txEMSMemoryPages, FindItem(207), 0, 65535, 'EMS page',
              NewNumber(@txExtendedMemoryStartAddress, FindItem(208), 0, 65535, 'start address for extended memory',
              NewNumber(@txExtendedMemorySizeInKbytes, FindItem(209), 0, 65535, 'extended memory', nil)))),
                  nil))))))))),
{$ENDIF}
      NewProc(@txEditorCommands, ChangeCommands, True, FindItem(9) <> nil,
      NewSubMenu(@txModeForDisplay,
        NewChoiceMenu(@txModeForDisplay, 0, 0, 'Installing display mode', FindItem(415), @VideoModes,
          NewSnow(@txDefault, FindItem(413), txWasThereSnowOnTheScreen, SnowValues,
          NewSnow(@txColor, FindItem(413), txWasThereSnowOnTheScreen, SnowValues,
          NewSnow(@txBlackAndWhite, FindItem(413), txWasThereSnowOnTheScreen, SnowValues,
          NewSnow(@txLCDOrComposite, FindItem(413), txWasThereSnowOnTheScreen, SnowValues,
          NewItem(@txMonochrome, nil)))))),
      NewSubMenu(@txAdjustColors,
{$IFDEF TC101}
        NewMenu(@txAdjustColors, 0, 0, 'Select new color set',
          { the only item }
          NewSubMenu(@txCustomizeColors, NewMenu(@txCustomizeColors, 2, 3, 'Customizing colors',
{$ELSE}
        NewMenu(@txAdjustColors, 2, 3, 'Select new color set',
{$ENDIF}
          NewSubMenu(@txMainMenu,
            NewColorMenu(@txMainMenu, 0, 0, 'Select main menu color to change', @MainPicture, ColorOption,
                ColorOffset,
              NewColor(@txNormalText, @MainPicture, 3,
              NewColor(@txFirstLetter, @MainPicture, 5,
              NewColor(@txSelectionBar, @MainPicture, 2,
              NewColor(@txSelectedLetter, @MainPicture, 6, nil))))),
          NewSubMenu(@txPullDownMenu,
            NewColorMenu(@txPullDownMenu, 0, 0, 'Select pull down menu color to change', @MainPicture, ColorOption,
                ColorOffset,
              NewColor(@txBorder, @MainPicture, 8,
              NewColor(@txNormalText, @MainPicture, 10,
              NewColor(@txFirstLetter, @MainPicture, 12,
              NewColor(@txSelectionBar, @MainPicture, 9,
              NewColor(@txSelectedLetter, @MainPicture, 13,
              NewColor(@txDisabledEntry, @MainPicture, 11,
{$IFDEF TC100}
              NewColor(@txDisabledSelected, @MainPicture, 0, nil)))))))),
{$ELSE}
              NewColor(@txDisabledSelected, @MainPicture, 7, nil)))))))),
{$ENDIF}
          NewSubMenu(@txPopUpMenus,
            NewColorMenu(@txPopUpMenus, 0, 0, 'Select pop-up menu color to change', @MainPicture, ColorOption,
                ColorOffset,
              NewColor(@txTitle, @MainPicture, 14,
              NewColor(@txBorder, @MainPicture, 15,
              NewColor(@txNormalText, @MainPicture, 17,
              NewColor(@txFirstLetter, @MainPicture, 19,
              NewColor(@txSelectionBar, @MainPicture, 16,
              NewColor(@txSelectedLetter, @MainPicture, 20,
              NewColor(@txDisabledEntry, @MainPicture, 18, nil)))))))),
          NewSubMenu(@txStatusLine,
            NewColorMenu(@txStatusLine, 0, 0, 'Select edit color to change', @MainPicture, ColorOption, ColorOffset,
              NewColor(@txNormalText, @MainPicture, 114,
              NewColor(@txFirstLetter, @MainPicture, 113, nil))),
          NewSubMenu(@txEditWindow,
            NewColorMenu(@txEditWindow, 0, 0, 'Select edit color to change', @EditPicture, ColorOption, ColorOffset,
              NewSubMenu(@txActiveBorder,
                NewMenu(@txActiveBorder, 0, 0, 'Select edit color to change',
                  NewColor(@txTitle, @EditPicture, 27,
                  NewColor(@txBorder, @EditPicture, 28,
                  NewColor(@txIcons, @EditPicture, 29,
                  NewColor(@txScrollBars, @EditPicture, 30,
                  NewColor(@txArrowHead, @EditPicture, 32,
                  NewColor(@txThumbTabs, @EditPicture, 31, nil))))))),
              NewSubMenu(@txInactiveBorder,
                NewMenu(@txInactiveBorder, 0, 0, 'Select edit color to change',
                  NewColor(@txTitle, @EditPicture, 21,
                  NewColor(@txBorder, @EditPicture, 22, nil))),
              NewSubMenu(@txText,
                NewMenu(@txText, 0, 0, 'Select edit color to change',
                  NewColor(@txNormalText, @EditPicture, 24,
                  NewColor(@txMarkedText, @EditPicture, 23,
                  NewColor(@txCPULine, @EditPicture, 33,
                  NewColor(@txBreak, @EditPicture, 34,
                  NewColor(@txErrorMessage, @EditPicture, 26,
                  NewColor(@txTrackingBar, @EditPicture, 55,
                  NewColor(@txTrackingCursor, @EditPicture, 56, nil)))))))), nil)))),
          NewSubMenu(@txOutputWindow,
            NewColorMenu(@txOutputWindow, 0, 0, 'Select output color to change', @OutputPicture, ColorOption,
                ColorOffset,
              NewSubMenu(@txActiveBorder,
                NewMenu(@txActiveBorder, 0, 0, 'Select output color to change',
                  NewColor(@txTitle, @OutputPicture, 42,
                  NewColor(@txBorder, @OutputPicture, 43,
                  NewColor(@txIcons, @OutputPicture, 44,
                  NewColor(@txScrollBars, @OutputPicture, 45,
                  NewColor(@txArrowHead, @OutputPicture, 47,
                  NewColor(@txThumbTabs, @OutputPicture, 46, nil))))))),
              NewSubMenu(@txInactiveBorder,
                NewMenu(@txInactiveBorder, 0, 0, 'Select output color to change',
                  NewColor(@txTitle, @OutputPicture, 36,
                  NewColor(@txBorder, @OutputPicture, 37, nil))), nil))),
          NewSubMenu(@txMessageWindow,
            NewColorMenu(@txMessageWindow, 0, 0, 'Select message color to change', @MessagePicture, ColorOption,
                ColorOffset,
              NewSubMenu(@txActiveBorder,
                NewMenu(@txActiveBorder, 0, 0, 'Select message color to change',
                  NewColor(@txTitle, @MessagePicture, 57,
                  NewColor(@txBorder, @MessagePicture, 58,
                  NewColor(@txIcons, @MessagePicture, 59,
                  NewColor(@txScrollBars, @MessagePicture, 60,
                  NewColor(@txArrowHead, @MessagePicture, 62,
                  NewColor(@txThumbTabs, @MessagePicture, 61, nil))))))),
              NewSubMenu(@txInactiveBorder,
                NewMenu(@txInactiveBorder, 0, 0, 'Select message color to change',
                  NewColor(@txTitle, @MessagePicture, 51,
                  NewColor(@txBorder, @MessagePicture, 52, nil))),
              NewSubMenu(@txText,
                NewMenu(@txText, 0, 0, 'Select message color to change',
                  NewColor(@txNormalMessage, @MessagePicture, 54,
                  NewColor(@txSelectedMessage, @MessagePicture, 53, nil))), nil)))),
          NewSubMenu(@txWatchWindow,
            NewColorMenu(@txWatchWindow, 0, 0, 'Select watch color to change', @WatchPicture, ColorOption,
                ColorOffset,
              NewSubMenu(@txActiveBorder,
                NewMenu(@txActiveBorder, 0, 0, 'Select watch color to change',
                  NewColor(@txTitle, @WatchPicture, 72,
                  NewColor(@txBorder, @WatchPicture, 73,
                  NewColor(@txIcons, @WatchPicture, 74,
                  NewColor(@txScrollBars, @WatchPicture, 75,
                  NewColor(@txArrowHead, @WatchPicture, 77,
                  NewColor(@txThumbTabs, @WatchPicture, 76, nil))))))),
              NewSubMenu(@txInactiveBorder,
                NewMenu(@txInactiveBorder, 0, 0, 'Select watch color to change',
                  NewColor(@txTitle, @WatchPicture, 66,
                  NewColor(@txBorder, @WatchPicture, 67, nil))),
              NewSubMenu(@txText,
                NewMenu(@txText, 0, 0, 'Select watch color to change',
                  NewColor(@txNormalWatch, @WatchPicture, 69,
                  NewColor(@txSelectedWatch, @WatchPicture, 68, nil))), nil)))),
          NewSubMenu(@txProjectWindow,
            NewColorMenu(@txProjectWindow, 0, 0, 'Select project color to change', @ProjectPicture, ColorOption,
                ColorOffset,
              NewSubMenu(@txActiveBorder,
                NewMenu(@txActiveBorder, 0, 0, 'Select project color to change',
                  NewColor(@txTitle, @ProjectPicture, 162,
                  NewColor(@txBorder, @ProjectPicture, 163,
                  NewColor(@txIcons, @ProjectPicture, 164,
                  NewColor(@txScrollBars, @ProjectPicture, 165,
                  NewColor(@txArrowHead, @ProjectPicture, 167,
                  NewColor(@txThumbTabs, @ProjectPicture, 166, nil))))))),
              NewSubMenu(@txInactiveBorder,
                NewMenu(@txInactiveBorder, 0, 0, 'Select project color to change',
                  NewColor(@txTitle, @ProjectPicture, 156,
                  NewColor(@txBorder, @ProjectPicture, 157, nil))),
              NewSubMenu(@txText,
                NewMenu(@txText, 0, 0, 'Select project color to change',
                  NewColor(@txNormalProject, @ProjectPicture, 159,
                  NewColor(@txSelectedProject, @ProjectPicture, 158, nil))), nil)))),
          NewSubMenu(@txInspectorWindow,
            NewColorMenu(@txInspectorWindow, 0, 0, 'Select inspector color to change', @InspectPicture,
                ColorOption, ColorOffset,
              NewSubMenu(@txActiveBorder,
                NewMenu(@txActiveBorder, 0, 0, 'Select inspector color to change',
                  NewColor(@txTitle, @InspectPicture, 177,
                  NewColor(@txBorder, @InspectPicture, 178,
                  NewColor(@txIcons, @InspectPicture, 179,
                  NewColor(@txScrollBars, @InspectPicture, 180,
                  NewColor(@txArrowHead, @InspectPicture, 182,
                  NewColor(@txThumbTabs, @InspectPicture, 181, nil))))))),
              NewSubMenu(@txInactiveBorder,
                NewMenu(@txInactiveBorder, 0, 0, 'Select inspector color to change',
                  NewColor(@txTitle, @InspectPicture, 171,
                  NewColor(@txBorder, @InspectPicture, 172, nil))),
              NewSubMenu(@txText,
                NewMenu(@txText, 0, 0, 'Select inspector color to change',
                  NewColor(@txNormalInspector, @InspectPicture, 174,
                  NewColor(@txSelectedInspector, @InspectPicture, 173, nil))), nil)))),
{$IFDEF TC101}
          NewSubMenu(@txHelp,
            NewColorMenu(@txHelp, 0, 0, 'Select help color to change', @HelpPicture, ColorOption,
                ColorOffset,
{$ELSE}
          NewSubMenu(@txHelpAndDesktop,
            NewColorMenu(@txHelpAndDesktop, 0, 0, 'Select help color to change', @HelpPicture, ColorOption,
                ColorOffset,
              NewColor(@txDesktop3, @HelpPicture, 116,
{$ENDIF}
              NewSubMenu(@txActiveBorder,
                NewMenu(@txActiveBorder, 0, 0, 'Select help color to change',
                  NewColor(@txTitle, @HelpPicture, 101,
                  NewColor(@txBorder, @HelpPicture, 102,
                  NewColor(@txIcons, @HelpPicture, 103,
                  NewColor(@txScrollBars, @HelpPicture, 104,
                  NewColor(@txArrowHead, @HelpPicture, 106,
                  NewColor(@txThumbTabs, @HelpPicture, 105, nil))))))),
              NewSubMenu(@txInactiveBorder,
                NewMenu(@txInactiveBorder, 0, 0, 'Select help color to change',
                  NewColor(@txTitle, @HelpPicture, 95,
                  NewColor(@txBorder, @HelpPicture, 96, nil))),
              NewSubMenu(@txText,
                NewMenu(@txText, 0, 0, 'Select help color to change',
                  NewSubMenu(@txNormalText,
                    NewMenu(@txNormalText, 0, 0, 'Select help color to change',
                      NewColor(@txText, @HelpPicture, 98,
                      NewColor(@txSelectedKeywords, @HelpPicture, 99,
                      NewColor(@txKeywords2, @HelpPicture, 97,
                      NewColor(@txTurboExample, @HelpPicture, 100, nil))))),
                  NewSubMenu(@txHighlightedText,
                    NewMenu(@txHighlightedText, 0, 0, 'Select help color to change',
                      NewColor(@txText, @HelpPicture, 108,
                      NewColor(@txSelectedKeywords, @HelpPicture, 109,
                      NewColor(@txKeywords2, @HelpPicture, 107,
{$IFDEF TC101}
                      NewColor(@txTurboExample, @HelpPicture, 110, nil))))), nil))), nil)))),
{$ELSE}
                      NewColor(@txTurboExample, @HelpPicture, 110, nil))))), nil))), nil))))),
{$ENDIF}
          NewSubMenu(@txModalHelp,
            NewColorMenu(@txModalHelp, 0, 0, 'Select modal help color to change', @ModalHelpPicture, ColorOption,
                ColorOffset,
              NewSubMenu(@txBorder,
                NewMenu(@txBorder, 0, 0, 'Select model help color to change',
                  NewColor(@txActiveBorder, @ModalHelpPicture, 88,
                  NewColor(@txInactiveBorder, @ModalMenuPicture, 82,
                  NewColor(@txScrollBars, @ModalHelpPicture, 90,
                  NewColor(@txArrowHead, @ModalHelpPicture, 92,
                  NewColor(@txThumbTabs, @ModalHelpPicture, 91, nil)))))),
              NewSubMenu(@txText,
                NewMenu(@txText, 0, 0, 'Select model help color to change',
                  NewColor(@txText, @ModalHelpPicture, 84,
                  NewColor(@txSelectedKeywords, @ModalHelpPicture, 85,
                  NewColor(@txKeywords2, @ModalHelpPicture, 83,
                  NewColor(@txTurboExample, @ModalHelpPicture, 86, nil))))), nil))),
          NewSubMenu(@txDialogBox,
            NewColorMenu(@txDialogBox, 0, 0, 'Select dialog box color to change', @DialogPicture, ColorOption,
                ColorOffset,
              NewSubMenu(@txFrame,
                NewMenu(@txFrame, 0, 0, 'Select dialog box fram color to change',
                  NewColor(@txBorder, @DialogPicture, 187,
{$IFDEF TC101}
                  NewColor(@txTitle, @DialogPicture, 186, nil))),
{$ELSE}
                  NewColor(@txTitle, @DialogPicture, 186,
                  NewColor(@txIcons, @DialogPicture, 194, nil)))),
{$ENDIF}
              NewSubMenu(@txTypeIns,
                NewMenu(@txTypeIns, 0, 0, 'Select dialog box type in color to change',
                  NewColor(@txDestruct, @DialogPicture, 222,
                  NewColor(@txNormal, @DialogPicture, 223, nil))),
              NewSubMenu(@txGroups,
                NewMenu(@txGroups, 0, 0, 'Select dialog box group color to change',
                  NewColor(@txSelected, @DialogPicture, 236,
                  NewColor(@txActiveButton, @DialogPicture, 238,
                  NewColor(@txDisabled, @DialogPicture, 240,
                  NewSubMenu(@txFirstLetters,
                    NewMenu(@txFirstLetters, 0, 0, 'Select dialog box group color to change',
                      NewColor(@txSelected, @DialogPicture, 237,
                      NewColor(@txActiveButton, @DialogPicture, 239, nil))), nil))))),
              NewSubMenu(@txMessages2,
                NewMenu(@txMessages2, 0, 0, 'Select dialog box message color to change',
                  NewColor(@txInformation, @DialogPicture, 210,
                  NewColor(@txNotification, @DialogPicture, 211,
                  NewColor(@txWarning, @DialogPicture, 212,
                  NewColor(@txErrors, @DialogPicture, 213, nil))))),
              NewSubMenu(@txButtons,
                NewMenu(@txButtons, 0, 0, 'Select dialog box button color to change',
                  NewColor(@txSelected, @DialogPicture, 214,
                  NewColor(@txDefault, @DialogPicture, 216,
                  NewColor(@txActiveButton, @DialogPicture, 218,
                  NewColor(@txDisabled, @DialogPicture, 220,
                  NewSubMenu(@txFirstLetters,
                    NewMenu(@txFirstLetters, 0, 0, 'Select dialog box button color to change',
                      NewColor(@txSelected, @DialogPicture, 215,
                      NewColor(@txDefault, @DialogPicture, 217,
                      NewColor(@txActiveButton, @DialogPicture, 219, nil)))), nil)))))),
              NewSubMenu(@txLists,
                NewMenu(@txLists, 0, 0, 'Select dialog box list color to change',
                  NewColor(@txNormalText, @DialogPicture, 232,
                  NewColor(@txDefault, @DialogPicture, 233,
                  NewColor(@txSelected, @DialogPicture, 234,
                  NewColor(@txDisabled, @DialogPicture, 235,
                  NewColor(@txScrollBars, @DialogPicture, 195,
                  NewColor(@txArrowHead, @DialogPicture, 197,
                  NewColor(@txThumbTabs, @DialogPicture, 196, nil)))))))),
              NewSubMenu(@txCheckBoxes,
                NewMenu(@txCheckBoxes, 0, 0, 'Select dialog box check box color to change',
                  NewColor(@txSelected, @DialogPicture, 207,
                  NewColor(@txActive, @DialogPicture, 205,
                  NewColor(@txDisabled, @DialogPicture, 209,
                  NewSubMenu(@txFirstLetters,
                    NewMenu(@txFirstLetters, 0, 0, 'Select dialog box check box color to change',
                      NewColor(@txSelected, @DialogPicture, 208,
                      NewColor(@txActive, @DialogPicture, 206, nil))), nil))))),
              NewSubMenu(@txLabels,
                NewMenu(@txLabels, 0, 0, 'Select dialog box label color to change',
                  NewColor(@txSelected, @DialogPicture, 201,
                  NewColor(@txActive, @DialogPicture, 203,
                  NewColor(@txDisabled, @DialogPicture, 209,
                  NewColor(@txNormalText, @DialogPicture, 189,
                  NewSubMenu(@txFirstLetters,
                    NewMenu(@txFirstLetters, 0, 0, 'Select dialog box label color to change',
                      NewColor(@txSelected, @DialogPicture, 202,
{$IFDEF TC101}
                      NewColor(@txActive, @DialogPicture, 204, nil))), nil)))))), nil))))))))), nil)))))))))))))), nil)),
{$ELSE}
                      NewColor(@txActive, @DialogPicture, 204, nil))), nil)))))), nil))))))))), nil)))))))))))))),
{$ENDIF}
      NewProc(@txSaveConfiguration, Save, True, True,
      NewProc(@txQuit, AskToQuit, False, True, nil)))))))));
  repeat
    Key := MainMenu^.Run(True);
  until not OptionsChanged or MayQuit;
  Quit;
end.
