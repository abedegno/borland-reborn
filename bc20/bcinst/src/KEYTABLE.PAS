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
  MaxTableSize = 1021;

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
  { the commands that a parameter follows }
  WithParam : set of 0..95 = [2, 3, 54..57];

  { the macros of the commands. The numbers of the editor's commands and their names are those of TEMC }
  mcCharLeft          : array[1..2] of ShortInt = (18, 1);              { CursorLeft }
  mcCharRight         : array[1..2] of ShortInt = (17, 1);              { CursorRight }
  mcNextChar          : array[1..2] of ShortInt = (19, 1);              { CursorCharRight }
  mcPreviousChar      : array[1..2] of ShortInt = (20, 1);              { CursorCharLeft }
  mcCursorRight       : array[1..2] of ShortInt = (84, 1);              { CursorSwitchedRight }
  mcCursorLeft        : array[1..2] of ShortInt = (85, 1);              { CursorSwitchedLeft }
  mcCursorUp          : array[1..2] of ShortInt = (21, 1);              { CursorUp }
  mcCursorDown        : array[1..2] of ShortInt = (22, 1);              { CursorDown }
  mcScrollDown        : array[1..3] of ShortInt = (25, 61, 1);          { ScrollScreenUp, FixCursorPos }
  mcScrollUp          : array[1..3] of ShortInt = (26, 61, 1);          { ScrollScreenDown, FixCursorPos }
  mcPageUp            : array[1..4] of ShortInt = (62, 86, 61, 1);      { FixScreenPos, PageUp, FixCursorPos }
  mcPageDown          : array[1..4] of ShortInt = (62, 87, 61, 1);      { FixScreenPos, PageDown, FixCursorPos }
  mcWordLeft          : array[1..2] of ShortInt = (23, 1);              { WordLeft }
  mcWordRight         : array[1..2] of ShortInt = (24, 1);              { WordRight }
  mcDeleteCharLeft    : array[1..2] of ShortInt = (41, 1);              { BackspaceDelete }
  mcDeleteChar        : array[1..2] of ShortInt = (40, 1);              { DeleteChar }
  mcDeleteLine        : array[1..3] of ShortInt = (37, 29, 1);          { DeleteLine, LeftOfLine }
  mcDeleteToEndOfLine : array[1..2] of ShortInt = (38, 1);              { DeleteToEOL }
  mcDeleteWord        : array[1..2] of ShortInt = (39, 1);              { DeleteWord }
  mcLeftOfLine        : array[1..2] of ShortInt = (29, 1);              { LeftOfLine }
  mcRightOfLine       : array[1..2] of ShortInt = (30, 1);              { RightOfLine }
  mcTopOfScreen       : array[1..3] of ShortInt = (51, 31, 1);          { SetPrevPos, TopOfScreen }
  mcBottomOfScreen    : array[1..3] of ShortInt = (51, 32, 1);          { SetPrevPos, BottomOfScreen }
  mcTopOfFile         : array[1..3] of ShortInt = (51, 33, 1);          { SetPrevPos, HomeCursor }
  mcBottomOfFile      : array[1..3] of ShortInt = (51, 34, 1);          { SetPrevPos, EndCursor }
  mcBreakLine         : array[1..4] of ShortInt = (30, 57, 13, 1);      { RightOfLine, LiteralChar 13 }
  mcSetBlockBegin     : array[1..4] of ShortInt = (78, 42, 44, 1);      { HideBlock, SetBlockBeg, HighlightBlock }
  mcSetBlockEnd       : array[1..4] of ShortInt = (78, 43, 44, 1);      { HideBlock, SetBlockEnd, HighlightBlock }
  { HideBlock, SetTempPos, RightOfLine, CursorCharRight, SetBlockEnd, CursorCharLeft, LeftOfLine, SetBlockBeg,
    HighlightBlock, MoveToTempPos }
  mcMarkLine          : array[1..11] of ShortInt = (78, 65, 30, 19, 43, 20, 29, 42, 44, 66, 1);
  { HideBlock, SetTempPos, CursorRight, WordLeft, RightOfWord, SetBlockEnd, WordLeft, SetBlockBeg,
    HighlightBlock, MoveToTempPos }
  mcMarkWord          : array[1..11] of ShortInt = (78, 65, 17, 23, 75, 43, 23, 42, 44, 66, 1);
  { SetPrevPos, MoveToBlockBeg, CenterFixScreenPos }
  mcMoveToBlockBegin  : array[1..4] of ShortInt = (51, 46, 63, 1);
  { SetPrevPos, MoveToBlockEnd, CenterFixScreenPos }
  mcMoveToBlockEnd    : array[1..4] of ShortInt = (51, 47, 63, 1);
  mcMoveToPreviousPos : array[1..3] of ShortInt = (52, 63, 1);          { SwapPrevPos, CenterFixScreenPos }
  mcUndoCommand       : array[1..2] of ShortInt = (91, 1);              { UnDo }
  mcRedoCommand       : array[1..2] of ShortInt = (92, 1);              { ReDo }
  mcHideBlock         : array[1..2] of ShortInt = (45, 1);              { ToggleHideBlock }
  { CopyBlock, HighlightBlock, CenterFixScreenPos }
  mcCopyBlock         : array[1..4] of ShortInt = (48, 44, 63, 1);
  { MoveBlock, HighlightBlock, CenterFixScreenPos }
  mcMoveBlock         : array[1..4] of ShortInt = (49, 44, 63, 1);
  { DeleteBlock, CenterFixScreenPos, HideBlock }
  mcDeleteBlock       : array[1..4] of ShortInt = (50, 63, 78, 1);
  mcBlockIndent       : array[1..2] of ShortInt = (69, 1);              { IndentBlock }
  mcBlockUnindent     : array[1..2] of ShortInt = (70, 1);              { OutdentBlock }
  mcInsertLine        : array[1..4] of ShortInt = (57, 13, 20, 1);      { LiteralChar 13, CursorCharLeft }
  mcTab               : array[1..2] of ShortInt = (83, 1);              { SmartTab }
  mcSetMarker0        : array[1..3] of ShortInt = (55, 0, 1);           { SetMark 0 }
  mcSetMarker1        : array[1..3] of ShortInt = (55, 1, 1);           { SetMark 1 }
  mcSetMarker2        : array[1..3] of ShortInt = (55, 2, 1);           { SetMark 2 }
  mcSetMarker3        : array[1..3] of ShortInt = (55, 3, 1);           { SetMark 3 }
  mcSetMarker4        : array[1..3] of ShortInt = (55, 4, 1);           { SetMark 4 }
  mcSetMarker5        : array[1..3] of ShortInt = (55, 5, 1);           { SetMark 5 }
  mcSetMarker6        : array[1..3] of ShortInt = (55, 6, 1);           { SetMark 6 }
  mcSetMarker7        : array[1..3] of ShortInt = (55, 7, 1);           { SetMark 7 }
  mcSetMarker8        : array[1..3] of ShortInt = (55, 8, 1);           { SetMark 8 }
  mcSetMarker9        : array[1..3] of ShortInt = (55, 9, 1);           { SetMark 9 }
  mcMoveToMarker0     : array[1..4] of ShortInt = (54, 0, 63, 1);       { MoveToMark 0, CenterFixScreenPos }
  mcMoveToMarker1     : array[1..4] of ShortInt = (54, 1, 63, 1);       { MoveToMark 1, CenterFixScreenPos }
  mcMoveToMarker2     : array[1..4] of ShortInt = (54, 2, 63, 1);       { MoveToMark 2, CenterFixScreenPos }
  mcMoveToMarker3     : array[1..4] of ShortInt = (54, 3, 63, 1);       { MoveToMark 3, CenterFixScreenPos }
  mcMoveToMarker4     : array[1..4] of ShortInt = (54, 4, 63, 1);       { MoveToMark 4, CenterFixScreenPos }
  mcMoveToMarker5     : array[1..4] of ShortInt = (54, 5, 63, 1);       { MoveToMark 5, CenterFixScreenPos }
  mcMoveToMarker6     : array[1..4] of ShortInt = (54, 6, 63, 1);       { MoveToMark 6, CenterFixScreenPos }
  mcMoveToMarker7     : array[1..4] of ShortInt = (54, 7, 63, 1);       { MoveToMark 7, CenterFixScreenPos }
  mcMoveToMarker8     : array[1..4] of ShortInt = (54, 8, 63, 1);       { MoveToMark 8, CenterFixScreenPos }
  mcMoveToMarker9     : array[1..4] of ShortInt = (54, 9, 63, 1);       { MoveToMark 9, CenterFixScreenPos }
  mcMatchPair         : array[1..2] of ShortInt = (76, 1);              { MatchPairForward }
  mcMatchPairBackward : array[1..2] of ShortInt = (77, 1);              { MatchPairBackward }
  mcInsertControlChar : array[1..2] of ShortInt = (57, 1);              { LiteralChar }
  mcExitEditor        : array[1..4] of ShortInt = (3, 1, 0, 1);         { leave the editor with 1, Exit }
  mcWriteBlock        : array[1..4] of ShortInt = (3, 2, 0, 1);         { leave the editor with 2, WriteBlock }
  mcReadBlock         : array[1..4] of ShortInt = (3, 3, 0, 1);         { leave the editor with 3, ReadBlock }
  mcFindString        : array[1..4] of ShortInt = (3, 4, 0, 1);         { leave the editor with 4, GetFindString }
  mcSearchAgain       : array[1..4] of ShortInt = (3, 5, 0, 1);         { leave the editor with 5, RepeatSearch }
  mcFindAndReplace    : array[1..4] of ShortInt = (3, 6, 0, 1);         { leave the editor with 6, Replace }
  mcWordHelp          : array[1..4] of ShortInt = (3, 9, 0, 1);         { leave the editor with 9, WordHelp }
  mcReturn10          : array[1..4] of ShortInt = (3, 10, 0, 1);        { leave the editor with 10 }
  mcPrintBlock        : array[1..4] of ShortInt = (3, 11, 0, 1);        { leave the editor with 11, PrintBlock }
  mcToggleInsert      : array[1..2] of ShortInt = (35, 1);              { ToggleInsert }
  mcToggleAutoindent  : array[1..2] of ShortInt = (71, 1);              { ToggleAutoIndent }
  mcToggleUnindent    : array[1..2] of ShortInt = (73, 1);              { ToggleAutoOutdent }
  mcToggleOptimalFill : array[1..2] of ShortInt = (82, 1);              { ToggleOptimalFillMode }
  mcToggleTabs        : array[1..2] of ShortInt = (80, 1);              { ToggleTabbingMode }
  mcCursorThroughTabs : array[1..2] of ShortInt = (89, 1);              { ToggleCursorThroughTabMode }
  mcSaveFile          : array[1..4] of ShortInt = (3, 18, 0, 1);        { leave the editor with 18, SaveFile }
  mcReturn19          : array[1..4] of ShortInt = (3, 19, 0, 1);        { leave the editor with 19 }
  mcNone              : array[1..1] of ShortInt = (1);

  { the sets of a new table; in these, character 0 is the top bit of the first byte }
  WordSet : array[1..32] of Byte = (
    $00, $00, $00, $00, $00, $00, $FF, $C0, $7F, $FF, $FF, $E1, $7F, $FF, $FF, $E0,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00);
  KeySet : array[1..32] of Byte = (
    $FF, $FB, $FF, $FF, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $01,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $01);

var
  Commands   : array[0..MaxCommand] of CommandRec;
  Macros     : array[0..100] of MacroPtr;       { of each command }
  Tables     : array[0..100] of NodePtr;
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
  for I := 0 to 100 do
    Tables[I] := nil;
  for I := 1 to 2 do begin
    At := 0;
    if List = @SecondKeys then
      List := @FirstKeys
    else
      List := @SecondKeys;
    for N := 0 to MaxCommand do begin
      Len := Ord(List^[At]);
      if Len and $40 = $40 then
        Modifier := 1
      else if Len and $80 = $80 then
        Modifier := 2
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
          case FirstMode of
            1: Len := Len or $40;
            2: Len := Len or $80;
          end;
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
          case SecondMode of
            1: Len := Len or $40;
            2: Len := Len or $80;
          end;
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
  Macros[Next(Count)] := @mcUndoCommand;
  Macros[Next(Count)] := @mcRedoCommand;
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
