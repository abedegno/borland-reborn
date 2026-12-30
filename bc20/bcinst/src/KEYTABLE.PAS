{ KEYTABLE: the table of the editor's keys, as the IDE uses it and as the program TEMC makes it. Here it is
  taken apart into two lists with the keys of each command (FirstKeys and SecondKeys in GLOBALS), and made
  from them again.

  The table holds
        a word          where the pairs are
        32 bytes        a set of the characters of a word
        32 bytes        a set of the keys
        DirEntry's      where each table of keys is, and how many keys it has
        KeyEntry's      the keys of table 0, of table 1, and so on
        the macros      what the keys do: numbers of the editor's commands, up to a 1
        the pairs       the characters that go together, five bytes each
  after a word with its size. Table 0 has the first keys, table 1 those without a character. For a key that
  others follow, the macro 2, n, 1 leads to table n. }

{$A+,B-,D-,E-,F-,I-,L-,N-,O-,R-,S-,V-}

unit KeyTable;

interface

uses
  Dos, Crt, FastWr, Globals, Video, Console;

const
  MaxTableSize = {$IFDEF TC100} 1001 {$ELSE} 1021 {$ENDIF};

type
  EditorTable = array[1..MaxTableSize] of Byte;

{ make the table from the lists. Gives False if it does not fit into Size bytes }
function PackTable(var Table; Size : Word) : Boolean;

{ make the lists from the table. Gives False if it has a macro that is not one of the commands }
function UnpackTable(var Table) : Boolean;

implementation

type
  WordPtr   = ^Word;
  KeyPrefix = string[8];

  Macro    = array[1..11] of ShortInt;
  MacroPtr = ^Macro;

  DirEntry = record
    Offset, Count : Word;
  end;

  KeyEntry = record
    Key      : Char;
    Modifier : Byte;                    { of a key after the first: 1 Ctrl-K B and Ctrl-K Ctrl-B are the
                                          same, 2 without regard to case }
    Macro    : Word;                    { its offset }
  end;

  { brackets and such }
  Pair = record
    Kind        : Byte;                 { 2 for the end }
    Open, Close : array[1..2] of Char;
  end;
  PairList = array[0..100] of Pair;

  NodePtr = ^Node;
  Node = record
    Key      : Byte;
    Modifier : Byte;
    Macro    : MacroPtr;
    Next     : NodePtr;
  end;

  CommandRec = record
    HasFirst   : Boolean;
    First      : string[8];
    FirstMode  : Byte;
    HasSecond  : Boolean;
    Second     : string[8];
    SecondMode : Byte;
  end;

const
{$IFDEF TC101}
  MaxTable = 10;
{$ELSE}
  MaxTable = 100;
{$ENDIF}

  { the commands of the editor. The numbers and names are those of TEMC. The editor of 1.01 has RestoreLine as
    number 42, so all later ones are one higher there }
{$IFDEF TC101}
  RestoreLine = 42;
  Up = 1;
{$ELSE}
  Up = 0;
{$ENDIF}
  CursorRight                = 17;
  CursorLeft                 = 18;
  CursorCharRight            = 19;
  CursorCharLeft             = 20;
  CursorUp                   = 21;
  CursorDown                 = 22;
  WordLeft                   = 23;
  WordRight                  = 24;
  ScrollScreenUp             = 25;
  ScrollScreenDown           = 26;
  LeftOfLine                 = 29;
  RightOfLine                = 30;
  TopOfScreen                = 31;
  BottomOfScreen             = 32;
  HomeCursor                 = 33;
  EndCursor                  = 34;
  ToggleInsert               = 35;
  DeleteLine                 = 37;
  DeleteToEOL                = 38;
  DeleteWord                 = 39;
  DeleteChar                 = 40;
  BackspaceDelete            = 41;
  SetBlockBeg                = 42 + Up;
  SetBlockEnd                = 43 + Up;
  HighlightBlock             = 44 + Up;
  ToggleHideBlock            = 45 + Up;
  MoveToBlockBeg             = 46 + Up;
  MoveToBlockEnd             = 47 + Up;
  CopyBlock                  = 48 + Up;
  MoveBlock                  = 49 + Up;
  DeleteBlock                = 50 + Up;
  SetPrevPos                 = 51 + Up;
  SwapPrevPos                = 52 + Up;
  MoveToMark                 = 54 + Up;
  SetMark                    = 55 + Up;
  InsertText                 = 56 + Up;
  LiteralChar                = 57 + Up;
  FixCursorPos               = 61 + Up;
  FixScreenPos               = 62 + Up;
  CenterFixScreenPos         = 63 + Up;
  SetTempPos                 = 65 + Up;
  MoveToTempPos              = 66 + Up;
  IndentBlock                = 69 + Up;
  OutdentBlock               = 70 + Up;
  ToggleAutoIndent           = 71 + Up;
  ToggleAutoOutdent          = 73 + Up;
  RightOfWord                = 75 + Up;
  MatchPairForward           = 76 + Up;
  MatchPairBackward          = 77 + Up;
  HideBlock                  = 78 + Up;
  ToggleTabbingMode          = 80 + Up;
  ToggleOptimalFillMode      = 82 + Up;
  SmartTab                   = 83 + Up;
  CursorSwitchedRight        = 84 + Up;
  CursorSwitchedLeft         = 85 + Up;
  PageUp                     = 86 + Up;
  PageDown                   = 87 + Up;
  ToggleCursorThroughTabMode = 89 + Up;
{$IFNDEF TC101}
  UnDo = 91;
  ReDo = 92;
{$ENDIF}

  { not commands: the end of a macro; read another key, and look it up in the table with this number; and leave
    the editor with this word, a command of the IDE }
  opEnd    = 1;
  opTable  = 2;
  opReturn = 3;

  { the commands that a parameter follows }
{$IFDEF TC100}
  WithParam : set of 0..95 = [opTable, opReturn, MoveToMark..InsertText];
{$ELSE}
  WithParam : set of 0..95 = [opTable, opReturn, MoveToMark..LiteralChar];
{$ENDIF}

  { the macros of the commands }
  mcCharLeft          : array[1..2] of ShortInt = (CursorLeft, opEnd);
  mcCharRight         : array[1..2] of ShortInt = (CursorRight, opEnd);
  mcNextChar          : array[1..2] of ShortInt = (CursorCharRight, opEnd);
  mcPreviousChar      : array[1..2] of ShortInt = (CursorCharLeft, opEnd);
  mcCursorRight       : array[1..2] of ShortInt = (CursorSwitchedRight, opEnd);
  mcCursorLeft        : array[1..2] of ShortInt = (CursorSwitchedLeft, opEnd);
  mcCursorUp          : array[1..2] of ShortInt = (CursorUp, opEnd);
  mcCursorDown        : array[1..2] of ShortInt = (CursorDown, opEnd);
  mcScrollDown        : array[1..3] of ShortInt = (ScrollScreenUp, FixCursorPos, opEnd);
  mcScrollUp          : array[1..3] of ShortInt = (ScrollScreenDown, FixCursorPos, opEnd);
  mcPageUp            : array[1..4] of ShortInt = (FixScreenPos, PageUp, FixCursorPos, opEnd);
  mcPageDown          : array[1..4] of ShortInt = (FixScreenPos, PageDown, FixCursorPos, opEnd);
  mcWordLeft          : array[1..2] of ShortInt = (WordLeft, opEnd);
  mcWordRight         : array[1..2] of ShortInt = (WordRight, opEnd);
  mcDeleteCharLeft    : array[1..2] of ShortInt = (BackspaceDelete, opEnd);
  mcDeleteChar        : array[1..2] of ShortInt = (DeleteChar, opEnd);
  mcDeleteLine        : array[1..3] of ShortInt = (DeleteLine, LeftOfLine, opEnd);
  mcDeleteToEndOfLine : array[1..2] of ShortInt = (DeleteToEOL, opEnd);
  mcDeleteWord        : array[1..2] of ShortInt = (DeleteWord, opEnd);
{$IFDEF TC101}
  mcRestoreLine       : array[1..2] of ShortInt = (RestoreLine, opEnd);
{$ENDIF}
  mcLeftOfLine        : array[1..2] of ShortInt = (LeftOfLine, opEnd);
  mcRightOfLine       : array[1..2] of ShortInt = (RightOfLine, opEnd);
  mcTopOfScreen       : array[1..3] of ShortInt = (SetPrevPos, TopOfScreen, opEnd);
  mcBottomOfScreen    : array[1..3] of ShortInt = (SetPrevPos, BottomOfScreen, opEnd);
  mcTopOfFile         : array[1..3] of ShortInt = (SetPrevPos, HomeCursor, opEnd);
  mcBottomOfFile      : array[1..3] of ShortInt = (SetPrevPos, EndCursor, opEnd);
  mcBreakLine         : array[1..4] of ShortInt = (RightOfLine, LiteralChar, 13, opEnd);
  mcSetBlockBegin     : array[1..4] of ShortInt = (HideBlock, SetBlockBeg, HighlightBlock, opEnd);
  mcSetBlockEnd       : array[1..4] of ShortInt = (HideBlock, SetBlockEnd, HighlightBlock, opEnd);
  mcMarkLine          : array[1..11] of ShortInt = (
    HideBlock, SetTempPos, RightOfLine, CursorCharRight, SetBlockEnd, CursorCharLeft, LeftOfLine, SetBlockBeg,
    HighlightBlock, MoveToTempPos, opEnd);
  mcMarkWord          : array[1..11] of ShortInt = (
    HideBlock, SetTempPos, CursorRight, WordLeft, RightOfWord, SetBlockEnd, WordLeft, SetBlockBeg,
    HighlightBlock, MoveToTempPos, opEnd);
  mcMoveToBlockBegin  : array[1..4] of ShortInt = (SetPrevPos, MoveToBlockBeg, CenterFixScreenPos, opEnd);
  mcMoveToBlockEnd    : array[1..4] of ShortInt = (SetPrevPos, MoveToBlockEnd, CenterFixScreenPos, opEnd);
  mcMoveToPreviousPos : array[1..3] of ShortInt = (SwapPrevPos, CenterFixScreenPos, opEnd);
{$IFNDEF TC101}
  mcUndoCommand       : array[1..2] of ShortInt = (UnDo, opEnd);
  mcRedoCommand       : array[1..2] of ShortInt = (ReDo, opEnd);
{$ENDIF}
  mcHideBlock         : array[1..2] of ShortInt = (ToggleHideBlock, opEnd);
  mcCopyBlock         : array[1..4] of ShortInt = (CopyBlock, HighlightBlock, CenterFixScreenPos, opEnd);
  mcMoveBlock         : array[1..4] of ShortInt = (MoveBlock, HighlightBlock, CenterFixScreenPos, opEnd);
  mcDeleteBlock       : array[1..4] of ShortInt = (DeleteBlock, CenterFixScreenPos, HideBlock, opEnd);
  mcBlockIndent       : array[1..2] of ShortInt = (IndentBlock, opEnd);
  mcBlockUnindent     : array[1..2] of ShortInt = (OutdentBlock, opEnd);
  mcInsertLine        : array[1..4] of ShortInt = (LiteralChar, 13, CursorCharLeft, opEnd);
  mcTab               : array[1..2] of ShortInt = (SmartTab, opEnd);
  mcSetMarker0        : array[1..3] of ShortInt = (SetMark, 0, opEnd);
  mcSetMarker1        : array[1..3] of ShortInt = (SetMark, 1, opEnd);
  mcSetMarker2        : array[1..3] of ShortInt = (SetMark, 2, opEnd);
  mcSetMarker3        : array[1..3] of ShortInt = (SetMark, 3, opEnd);
  mcSetMarker4        : array[1..3] of ShortInt = (SetMark, 4, opEnd);
  mcSetMarker5        : array[1..3] of ShortInt = (SetMark, 5, opEnd);
  mcSetMarker6        : array[1..3] of ShortInt = (SetMark, 6, opEnd);
  mcSetMarker7        : array[1..3] of ShortInt = (SetMark, 7, opEnd);
  mcSetMarker8        : array[1..3] of ShortInt = (SetMark, 8, opEnd);
  mcSetMarker9        : array[1..3] of ShortInt = (SetMark, 9, opEnd);
  mcMoveToMarker0     : array[1..4] of ShortInt = (MoveToMark, 0, CenterFixScreenPos, opEnd);
  mcMoveToMarker1     : array[1..4] of ShortInt = (MoveToMark, 1, CenterFixScreenPos, opEnd);
  mcMoveToMarker2     : array[1..4] of ShortInt = (MoveToMark, 2, CenterFixScreenPos, opEnd);
  mcMoveToMarker3     : array[1..4] of ShortInt = (MoveToMark, 3, CenterFixScreenPos, opEnd);
  mcMoveToMarker4     : array[1..4] of ShortInt = (MoveToMark, 4, CenterFixScreenPos, opEnd);
  mcMoveToMarker5     : array[1..4] of ShortInt = (MoveToMark, 5, CenterFixScreenPos, opEnd);
  mcMoveToMarker6     : array[1..4] of ShortInt = (MoveToMark, 6, CenterFixScreenPos, opEnd);
  mcMoveToMarker7     : array[1..4] of ShortInt = (MoveToMark, 7, CenterFixScreenPos, opEnd);
  mcMoveToMarker8     : array[1..4] of ShortInt = (MoveToMark, 8, CenterFixScreenPos, opEnd);
  mcMoveToMarker9     : array[1..4] of ShortInt = (MoveToMark, 9, CenterFixScreenPos, opEnd);
  mcMatchPair         : array[1..2] of ShortInt = (MatchPairForward, opEnd);
  mcMatchPairBackward : array[1..2] of ShortInt = (MatchPairBackward, opEnd);
  mcInsertControlChar : array[1..2] of ShortInt = (LiteralChar, opEnd);
  mcExitEditor        : array[1..4] of ShortInt = (opReturn, 1, 0, opEnd);        { Exit }
  mcWriteBlock        : array[1..4] of ShortInt = (opReturn, 2, 0, opEnd);        { WriteBlock }
  mcReadBlock         : array[1..4] of ShortInt = (opReturn, 3, 0, opEnd);        { ReadBlock }
  mcFindString        : array[1..4] of ShortInt = (opReturn, 4, 0, opEnd);        { GetFindString }
  mcSearchAgain       : array[1..4] of ShortInt = (opReturn, 5, 0, opEnd);        { RepeatSearch }
  mcFindAndReplace    : array[1..4] of ShortInt = (opReturn, 6, 0, opEnd);        { Replace }
  mcWordHelp          : array[1..4] of ShortInt = (opReturn, 9, 0, opEnd);        { WordHelp }
  mcReturn10          : array[1..4] of ShortInt = (opReturn, 10, 0, opEnd);       { not known }
  mcPrintBlock        : array[1..4] of ShortInt = (opReturn, 11, 0, opEnd);       { PrintBlock }
  mcToggleInsert      : array[1..2] of ShortInt = (ToggleInsert, opEnd);
  mcToggleAutoindent  : array[1..2] of ShortInt = (ToggleAutoIndent, opEnd);
  mcToggleUnindent    : array[1..2] of ShortInt = (ToggleAutoOutdent, opEnd);
  mcToggleOptimalFill : array[1..2] of ShortInt = (ToggleOptimalFillMode, opEnd);
  mcToggleTabs        : array[1..2] of ShortInt = (ToggleTabbingMode, opEnd);
  mcCursorThroughTabs : array[1..2] of ShortInt = (ToggleCursorThroughTabMode, opEnd);
  mcSaveFile          : array[1..4] of ShortInt = (opReturn, 18, 0, opEnd);       { SaveFile }
{$IFNDEF TC101}
  mcReturn19          : array[1..4] of ShortInt = (opReturn, 19, 0, opEnd);       { not known }
{$ENDIF}
  mcNone              : array[1..1] of ShortInt = (opEnd);

  { the sets of a new table; in these, character 0 is the top bit of the first byte }
  WordSet : array[1..32] of Byte = (
    $00, $00, $00, $00, $00, $00, $FF, $C0, $7F, $FF, $FF, $E1, $7F, $FF, $FF, $E0,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00);
  KeySet : array[1..32] of Byte = (
{$IFDEF TC100}
    $FF, $BB, $FF, $FF, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00,
{$ELSE}
    $FF, $FB, $FF, $FF, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $01,
{$ENDIF}
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $01);

var
  Commands   : array[0..MaxCommand] of CommandRec;
  Macros     : array[0..100] of MacroPtr;       { of each command }
  Tables     : array[0..MaxTable] of NodePtr;
  TableCount : Integer;
  LastMacro  : Word;
  Pairs      : Pointer;
  PairsSize  : Integer;
  Count      : Word;

function PackTable(var Table; Size : Word) : Boolean;
var
  N          : Integer;
  I          : Integer;
  Current    : Integer;                 { the table where the next key goes }
  At         : Integer;
  J          : Integer;                 { in a sequence, and then in Table }
  KeyCount   : Integer;
  Offset     : Integer;
  MacroAt    : Integer;
  PairsAt    : Integer;
  Key        : Integer;
  Place      : Integer;
  FirstMacro : Integer;
  P, Old     : NodePtr;
  Len        : Byte;
  Modifier   : Byte;
  List       : ^KeyList;
  Fits       : Boolean;

  procedure Put(var Data; Count : Integer);
  begin
    if J + Count < Size then begin
      Move(Data, Bytes(Table)[J], Count);
      J := J + Count;
    end
    else
      Fits := False;
  end;

  { add a macro, if it is not yet there, and give its offset; 0 if there is no room }
  function PutMacro(var M : MacroPtr) : Integer;
  var
    K       : Integer;
    IsParam : Boolean;
    Start   : Integer;
    Len     : Integer;
  begin
    K := 1;
    PutMacro := MacroAt;
    Start := MacroAt;
    IsParam := False;
    while (M^[K] <> 1) or IsParam do begin
      if MacroAt < Size then begin
        Bytes(Table)[MacroAt] := M^[K];
        Inc(MacroAt);
      end
      else
        Fits := False;
      if MacroAt > MaxTableSize then begin
        PutMacro := 0;
        Exit;
      end;
      IsParam := not IsParam and (M^[K] in WithParam);
      Inc(K);
    end;
    if MacroAt < Size then begin
      Bytes(Table)[MacroAt] := 1;
      Inc(MacroAt);
    end
    else
      Fits := False;
    if not Fits then
      Exit;
    if Start = FirstMacro then
      Exit;
    Len := K;
    K := FirstMacro;
    repeat
      I := 0;
      while (Bytes(Table)[K + I] = Bytes(Table)[Start + I]) and (I < Len) do
        Inc(I);
      if I = Len then begin
        MacroAt := Start;
        PutMacro := K;
        Exit;
      end;
      Inc(K);
    until K >= Start;
  end;

begin
  List := nil;
  KeyCount := 0;
  TableCount := 2;
  Fits := True;
  for I := 0 to MaxTable do
    Tables[I] := nil;
  for I := 1 to 2 do begin
    At := 0;
    if List = @SecondKeys then
      List := @FirstKeys
    else
      List := @SecondKeys;
    for N := 0 to MaxCommand do begin
      Len := Ord(List^[At]);
{$IFDEF TC101}
      { a sequence is as typed, or not: 1.01 does not tell the modes of EDITCMDS apart }
      if Len and $C0 = $C0 then
        Modifier := 1
{$ELSE}
      if Len and $40 = $40 then
        Modifier := 1
      else if Len and $80 = $80 then
        Modifier := 2
{$ENDIF}
      else
        Modifier := 0;
      Len := Len and $3F;
      J := 1;
      Current := 0;
      repeat
        Key := Ord(List^[At + J]);
        { follow the tables as far as they have the sequence already }
        P := Tables[Current];
        while (P <> nil) and (Key <> $FF) and (Len > J) do begin
          while (P <> nil) and (P^.Key <> Key) do
            P := P^.Next;
          if P <> nil then begin
            Current := P^.Macro^[2];
            P := Tables[Current];
            Inc(J);
            Key := Ord(List^[At + J]);
          end;
        end;
        P := nil;
        if Len > J then begin
          New(P);
          New(P^.Macro);
          P^.Key := Key;
          if (J = 1) or (Current = 1) then
            P^.Modifier := 0
          else
            P^.Modifier := Modifier;
          P^.Macro^[1] := 2;
          P^.Macro^[3] := 1;
          P^.Next := Tables[Current];
          Tables[Current] := P;
          Inc(J);
          Inc(KeyCount);
          if Key = 0 then
            Current := 1
          else begin
            Current := TableCount;
            Inc(TableCount);
          end;
          P^.Macro^[2] := Current;
        end;
      until (P = nil) or (Key = $FF);
      if (Key <> $FF) and (Macros[N] <> @mcNone) then begin
        New(P);
        if (J = 1) or (Current = 1) then
          P^.Modifier := 0
        else
          P^.Modifier := Modifier;
        P^.Key := Key;
        P^.Macro := Macros[N];
        P^.Next := Tables[Current];
        Tables[Current] := P;
        Inc(KeyCount);
      end;
      At := Len + At + 1;
    end;
  end;
  J := 4;
  Put(WordSet, SizeOf(WordSet));
  Put(KeySet, SizeOf(KeySet));
  Offset := TableCount shl 2 + J;
  for N := 0 to TableCount - 1 do begin
    I := 0;
    P := Tables[N];
    while P <> nil do begin
      if P^.Key <> 0 then
        Inc(I);
      P := P^.Next;
    end;
    Put(Offset, 2);
    Put(I, 2);
    Offset := I shl 2 + Offset;
  end;
  MacroAt := KeyCount shl 2 + J;
  FirstMacro := MacroAt;
  for N := 0 to TableCount - 1 do begin
    P := Tables[N];
    while P <> nil do begin
      if P^.Key <> 0 then begin
        Put(P^.Key, 1);
        Put(P^.Modifier, 1);
        Place := PutMacro(P^.Macro);
        if Place = 0 then begin
          PackTable := False;
          Exit;
        end;
        Put(Place, 2);
      end;
      Old := P;
      P := P^.Next;
      Dispose(Old);
    end;
  end;
  J := MacroAt;
  PairsAt := J;
  Put(Pairs^, PairsSize);
  FreeMem(Pairs, PairsSize);
  MacroAt := J;
  J := 0;
  Put(MacroAt, 2);
  Put(PairsAt, 2);
  PackTable := Fits;
end;

procedure ClearCommands;
var
  I : Integer;
begin
  for I := 0 to MaxCommand do
    with Commands[I] do begin
      HasFirst := False;
      HasSecond := False;
      First[0] := #0;
      Second[0] := #0;
    end;
end;

function UnpackTable(var Table) : Boolean;
var
  Unused : array[1..3] of Integer;
  Known  : Boolean;

  { keep the pairs for PackTable }
  procedure LoadPairs;
  var
    P : ^PairList;
    I : Word;
  begin
    P := @Bytes(Table)[WordPtr(@Bytes(Table)[2])^];
    I := 0;
    while P^[I].Kind and 2 = 0 do
      Inc(I);
    Inc(I);
    PairsSize := I * SizeOf(Pair);
    Allocate(Pairs, PairsSize, True);
    Move(P^, Pairs^, PairsSize);
  end;

  procedure Get(var Data; Offset, Count : Integer);
  begin
    Move(Bytes(Table)[Offset], Data, Count);
  end;

  { the number of the command with this macro, or $FFFF }
  function FindMacro(var M : Macro) : Word;
  var
    N : Word;

    function SameMacro(A, B : MacroPtr) : Boolean;
    var
      I       : Integer;
      IsParam : Boolean;
    begin
      I := 1;
      IsParam := False;
      while (A^[I] = B^[I]) and (IsParam or (A^[I] <> 1)) do begin
        IsParam := not IsParam and (A^[I] in WithParam);
        Inc(I);
      end;
      SameMacro := not IsParam and (A^[I] = B^[I]);
    end;

  begin
    N := 0;
    while (N <= LastMacro) and not SameMacro(@M, Macros[N]) do
      Inc(N);
    if N > LastMacro then
      FindMacro := $FFFF
    else
      FindMacro := N;
  end;

  { enter the keys of a table. Prefix is the keys that lead to it, and Modifier is 0 for the first of them }
  procedure ReadKeys(Index : Integer; Prefix : KeyPrefix; Modifier : Byte);
  var
    Unused1 : array[1..5] of Integer;
    I       : Word;
    M       : Macro;
    Command : Word;
    Unused2 : Integer;
    Entry   : KeyEntry;
    At      : Word;
    Mode    : Byte;                     { bug: not set for the third key of a sequence whose second
                                          has a modifier (only read, not run) }
    Dir     : DirEntry;
  begin
    Get(Dir, Index shl 2 + 68, SizeOf(Dir));
    At := Dir.Offset;
    for I := 1 to Dir.Count do begin
      Get(Entry, At, SizeOf(Entry));
      Get(M, Entry.Macro, SizeOf(M));
      Command := FindMacro(M);
      if Modifier = 0 then
        Mode := Entry.Modifier;
      if Command = $FFFF then
        if M[1] = 2 then begin
          ReadKeys(M[2], Prefix + Entry.Key, Mode);
          if not Known then
            Exit;
        end
        else begin
          Known := False;
          Exit;
        end
      else
        with Commands[Command] do
          if not HasFirst then begin
            HasFirst := True;
            First := Prefix + Entry.Key;
            FirstMode := Mode;
          end
          else begin
            { of three sequences or more, the last is kept }
            HasSecond := True;
            Second := Prefix + Entry.Key;
            SecondMode := Mode;
          end;
      At := At + SizeOf(Entry);
    end;
  end;

  { a sequence of one key #255 stands for none }
  procedure StoreLists;
  var
    I        : Integer;
    AtFirst  : Integer;
    AtSecond : Integer;
    Unused   : Integer;
    Len      : Byte;
  begin
    AtFirst := 0;
    AtSecond := 0;
    for I := 0 to MaxCommand do begin
      with Commands[I] do
        if HasFirst then begin
          Len := Length(First);
{$IFDEF TC101}
          if FirstMode <> 0 then
            Len := Len or $C0;
{$ELSE}
          case FirstMode of
            1: Len := Len or $40;
            2: Len := Len or $80;
          end;
{$ENDIF}
          FirstKeys[AtFirst] := Chr(Len);
          Move(First[1], FirstKeys[AtFirst + 1], Length(First));
          AtFirst := Length(First) + AtFirst + 1;
        end
        else begin
          FirstKeys[AtFirst] := #1;
          FirstKeys[AtFirst + 1] := #255;
          AtFirst := AtFirst + 2;
        end;
      with Commands[I] do
        if HasSecond then begin
          Len := Length(Second);
{$IFDEF TC101}
          if SecondMode <> 0 then
            Len := Len or $C0;
{$ELSE}
          case SecondMode of
            1: Len := Len or $40;
            2: Len := Len or $80;
          end;
{$ENDIF}
          SecondKeys[AtSecond] := Chr(Len);
          Move(Second[1], SecondKeys[AtSecond + 1], Length(Second));
          AtSecond := Length(Second) + AtSecond + 1;
        end
        else begin
          SecondKeys[AtSecond] := #1;
          SecondKeys[AtSecond + 1] := #255;
          AtSecond := AtSecond + 2;
        end;
    end;
  end;

begin
  Known := True;
  ClearCommands;
  LoadPairs;
  ReadKeys(0, '', 0);
  if Known then
    ReadKeys(1, #0, 0);
  if Known then
    StoreLists;
  UnpackTable := Known;
end;

function Next(var N : Word) : Word;
begin
  Inc(N);
  Next := N;
end;

begin
  { in the order of CommandNames in EDITCMDS }
  Count := $FFFF;
  Macros[Next(Count)] := @mcCursorLeft;
  Macros[Next(Count)] := @mcCursorRight;
  Macros[Next(Count)] := @mcWordLeft;
  Macros[Next(Count)] := @mcWordRight;
  Macros[Next(Count)] := @mcCursorUp;
  Macros[Next(Count)] := @mcCursorDown;
  Macros[Next(Count)] := @mcScrollUp;
  Macros[Next(Count)] := @mcScrollDown;
  Macros[Next(Count)] := @mcPageUp;
  Macros[Next(Count)] := @mcPageDown;
  Macros[Next(Count)] := @mcLeftOfLine;
  Macros[Next(Count)] := @mcRightOfLine;
  Macros[Next(Count)] := @mcTopOfScreen;
  Macros[Next(Count)] := @mcBottomOfScreen;
  Macros[Next(Count)] := @mcTopOfFile;
  Macros[Next(Count)] := @mcBottomOfFile;
  Macros[Next(Count)] := @mcBreakLine;
  Macros[Next(Count)] := @mcNone;
  Macros[Next(Count)] := @mcNone;
  Macros[Next(Count)] := @mcNone;
  Macros[Next(Count)] := @mcMoveToBlockBegin;
  Macros[Next(Count)] := @mcMoveToBlockEnd;
  Macros[Next(Count)] := @mcMoveToPreviousPos;
{$IFNDEF TC101}
  Macros[Next(Count)] := @mcUndoCommand;
  Macros[Next(Count)] := @mcRedoCommand;
{$ENDIF}
  Macros[Next(Count)] := @mcMoveToMarker0;
  Macros[Next(Count)] := @mcMoveToMarker1;
  Macros[Next(Count)] := @mcMoveToMarker2;
  Macros[Next(Count)] := @mcMoveToMarker3;
  Macros[Next(Count)] := @mcMoveToMarker4;
  Macros[Next(Count)] := @mcMoveToMarker5;
  Macros[Next(Count)] := @mcMoveToMarker6;
  Macros[Next(Count)] := @mcMoveToMarker7;
  Macros[Next(Count)] := @mcMoveToMarker8;
  Macros[Next(Count)] := @mcMoveToMarker9;
  Macros[Next(Count)] := @mcToggleInsert;
  Macros[Next(Count)] := @mcInsertLine;
  Macros[Next(Count)] := @mcDeleteLine;
  Macros[Next(Count)] := @mcDeleteToEndOfLine;
  Macros[Next(Count)] := @mcDeleteWord;
  Macros[Next(Count)] := @mcDeleteChar;
  Macros[Next(Count)] := @mcDeleteCharLeft;
  Macros[Next(Count)] := @mcSetBlockBegin;
  Macros[Next(Count)] := @mcSetBlockEnd;
  Macros[Next(Count)] := @mcMarkWord;
  Macros[Next(Count)] := @mcMarkLine;
  Macros[Next(Count)] := @mcHideBlock;
  Macros[Next(Count)] := @mcSetMarker0;
  Macros[Next(Count)] := @mcSetMarker1;
  Macros[Next(Count)] := @mcSetMarker2;
  Macros[Next(Count)] := @mcSetMarker3;
  Macros[Next(Count)] := @mcSetMarker4;
  Macros[Next(Count)] := @mcSetMarker5;
  Macros[Next(Count)] := @mcSetMarker6;
  Macros[Next(Count)] := @mcSetMarker7;
  Macros[Next(Count)] := @mcSetMarker8;
  Macros[Next(Count)] := @mcSetMarker9;
  Macros[Next(Count)] := @mcCopyBlock;
  Macros[Next(Count)] := @mcMoveBlock;
  Macros[Next(Count)] := @mcDeleteBlock;
  Macros[Next(Count)] := @mcReadBlock;
  Macros[Next(Count)] := @mcWriteBlock;
  Macros[Next(Count)] := @mcNone;
  Macros[Next(Count)] := @mcPrintBlock;
  Macros[Next(Count)] := @mcExitEditor;
  Macros[Next(Count)] := @mcTab;
  Macros[Next(Count)] := @mcToggleAutoindent;
  Macros[Next(Count)] := @mcToggleTabs;
  Macros[Next(Count)] := @mcNone;
  Macros[Next(Count)] := @mcNone;
  Macros[Next(Count)] := @mcNone;
  Macros[Next(Count)] := @mcNone;
{$IFDEF TC101}
  Macros[Next(Count)] := @mcRestoreLine;
{$ENDIF}
  Macros[Next(Count)] := @mcFindString;
  Macros[Next(Count)] := @mcFindAndReplace;
  Macros[Next(Count)] := @mcSearchAgain;
  Macros[Next(Count)] := @mcInsertControlChar;
  Macros[Next(Count)] := @mcSaveFile;
  Macros[Next(Count)] := @mcMatchPair;
  Macros[Next(Count)] := @mcMatchPairBackward;
  Macros[Next(Count)] := @mcWordHelp;
  Macros[Next(Count)] := @mcToggleOptimalFill;
  Macros[Next(Count)] := @mcToggleUnindent;
  Macros[Next(Count)] := @mcBlockIndent;
  Macros[Next(Count)] := @mcBlockUnindent;
  Macros[Next(Count)] := @mcCursorThroughTabs;
  LastMacro := Count;
  ClearCommands;
end.
