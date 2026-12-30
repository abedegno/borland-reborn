{ EDITCMDS: the screen that changes the keys of the editor's commands. Each command has two sequences of
  keys, the primary and the secondary one. }

{$A+,B-,D-,E-,F-,I-,L-,N-,O-,R-,S-,V-}

unit EditCmds;

interface

uses
  Dos, Crt, FastWr, Globals, Video, Console, MenuWin, Config, KeyTable;

{ Changed is set to True if the user has changed anything; it is never set to False }
procedure ModifyCommands(var Changed : Boolean);

{ take the table that the IDE comes with }
procedure SetDefaultTable;

{ the keys as the editor wants them, made from FirstKeys and SecondKeys }
var
  CommandTable : EditorTable;

implementation

const
  { the mode of a sequence in the byte with its length. KEYTABLE of 1.01 only knows flWordStar, so there
    'Ignore case' is stored but the IDE's table does not get it }
{$IFDEF TC101}
  flIgnoreCase = $40;
  flWordStar   = $C0;
{$ELSE}
  flIgnoreCase = $80;
  flWordStar   = $40;
{$ENDIF}

  { how a sequence is matched: as typed, without regard to case, or as WordStar does, where Ctrl-K B and
    Ctrl-K Ctrl-B are the same }
  mdVerbatim   = 0;
  mdIgnoreCase = 1;
  mdWordStar   = 2;

type
  KeyString = string[6];

  Sequence = record
    Changed  : Boolean;
    Conflict : Boolean;                 { with another command }
    Keys     : KeyString;
    Mode     : ShortInt;
  end;

  CommandKeys = record
    Second, First : Sequence;
  end;
  CommandList = array[0..MaxCommand] of CommandKeys;

const
  ModeMarks : array[0..3] of Char = #249#254'*'#0;
  KeyMode   : ShortInt = mdWordStar;    { for the next sequence that is typed }

  { BC 2.0 also stores Backspace and the grey keys as a zero and their scan code (see TypeSequence). In 1.01 these
    codes only come from the BIOS, for the same keys with Alt }
{$IFDEF TC101}
  nmBksp      = 'AltBks';
  nmAltBksp   = '?';
  nmGreyStar  = '?';
  nmGreyMinus = 'AltMin';
  nmGreyPlus  = 'AltPls';
{$ELSE}
  nmBksp      = 'Bks';
  nmAltBksp   = 'AltBks';
  nmGreyStar  = 'Grey*';
  nmGreyMinus = 'Grey-';
  nmGreyPlus  = 'Grey+';
{$ENDIF}

  ExtendedKeys : array[Char] of string[8] = (
    '?', 'Alt[', '?', 'Ctrl2', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', nmBksp, 'ShiftTab', 'AltQ', 'AltW',
    'AltE', 'AltR', 'AltT', 'AltY', 'AltU', 'AltI', 'AltO', 'AltP', 'Alt[', nmAltBksp, 'AltEnter', '?', 'AltA',
    'AltS', 'AltD', 'AltF', 'AltG', 'AltH', 'AltJ', 'AltK', 'AltL', 'Alt;', 'Alt''', 'Alt`', '?', '?', 'AltZ',
    'AltX', 'AltC', 'AltV', 'AltB', 'AltN', 'AltM', 'Alt,', 'Alt.', '?', '?', nmGreyStar, '?', '?', '?', 'F1', 'F2',
    'F3', 'F4', 'F5', 'F6', 'F7', 'F8', 'F9', 'F10', '?', '?', 'Home', 'Up', 'PgUp', nmGreyMinus, 'Lft', 'Ctr',
    'Rgt', nmGreyPlus, 'End', 'Dn', 'PgDn', 'Ins', 'Del', 'ShiftF1', 'ShiftF2', 'ShiftF3', 'ShiftF4', 'ShiftF5',
    'ShiftF6', 'ShiftF7', 'ShiftF8', 'ShiftF9', 'ShiftF10', 'CtrlF1', 'CtrlF2', 'CtrlF3', 'CtrlF4', 'CtrlF5',
    'CtrlF6', 'CtrlF7', 'CtrlF8', 'CtrlF9', 'CtrlF10', 'AltF1', 'AltF2', 'AltF3', 'AltF4', 'AltF5', 'AltF6', 'AltF7',
    'AltF8', 'AltF9', 'AltF10', 'CtrlPrt', 'CtrlLft', 'CtrlRgt', 'CtrlEnd', 'CtrlPgDn', 'CtrlHome', 'Alt1', 'Alt2',
    'Alt3', 'Alt4', 'Alt5', 'Alt6', 'Alt7', 'Alt8', 'Alt9', 'Alt0', 'Alt-', 'Alt=', 'CtrlPgUp', 'F11', 'F12',
    'ShiftF11', 'ShiftF12', 'CtrlF11', 'CtrlF12', 'AltF11', 'AltF12', 'CtrlUp', 'CtrlMin', 'CtrlCtr', 'CtrlPls',
    'CtrlDn', 'CtrlIns', 'CtrlDel', 'CtrlTab', '?', '?', 'AltHome', 'AltUp', 'AltPgUp', '?', 'AltLft', 'AltCtr',
    'AltRgt', '?', 'AltEnd', 'AltDn', 'AltPgDn', 'AltIns', 'AltDel', '?', 'AltTab', '?', '?', '?', '?', '?', '?',
    '?', '?', '?', '?', '?', 'Ctrl=', 'Ctrl''', 'Ctrl`', 'Ctrl,', 'Ctrl/', '?', '?', 'Ctrl0', 'Ctrl1', 'Ctrl;',
    'Ctrl3', 'Ctrl4', 'Ctrl5', 'Ctrl.', 'Ctrl7', 'Ctrl8', 'Ctrl9', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?',
    '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?',
    '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?', '?',
    '?', '?', '?', '?', '?', '?', '?', '?');

  { those without a name are not shown }
  CommandNames : array[0..MaxCommand] of string[21] = (
    'Cursor Left', 'Cursor Right', 'Word Left', 'Word Right', 'Cursor Up', 'Cursor Down', 'Scroll Up',
    'Scroll Down', 'Page Up', 'Page Down', 'Left of Line', 'Right of Line', 'Top of Screen', 'Bottom of Screen',
    'Top of File', 'Bottom of File', '', '', '', '', 'Move to Block Begin', 'Move to Block End',
    'Move to Previous Pos',{$IFNDEF TC101} 'Undo Command', 'Redo Command',{$ENDIF}
    'Move to Marker 0', 'Move to Marker 1', 'Move to Marker 2', 'Move to Marker 3',
    'Move to Marker 4', 'Move to Marker 5', 'Move to Marker 6', 'Move to Marker 7',
    'Move to Marker 8', 'Move to Marker 9', 'Toggle Insert', 'Insert Line', 'Delete Line',
    'Delete to End of Line', 'Delete Word', 'Delete Char', 'Delete Char Left', 'Set Block Begin', 'Set Block End',
    'Mark Word', 'Mark Line', 'Hide Block', 'Set Marker 0', 'Set Marker 1', 'Set Marker 2', 'Set Marker 3',
    'Set Marker 4', 'Set Marker 5', 'Set Marker 6', 'Set Marker 7', 'Set Marker 8', 'Set Marker 9', 'Copy Block',
    'Move Block', 'Delete Block', 'Read Block', 'Write Block', '', 'Print Block', 'Exit Editor', 'Tab',
    'Toggle Autoindent', 'Toggle Tabs', '', '', '', '',{$IFDEF TC101} 'Restore Line',{$ENDIF}
    'Find String', 'Find and Replace', 'Search Again', 'Insert Control Char', 'Save file',
    'Match pair', 'Match pair backward', '', 'Toggle optimal fill',
    'Toggle unindent', 'Block indent', 'Block unindent', 'Cursor through tabs');

procedure DefaultTable; external;
{$L DEFTABLE.OBJ}

procedure ModifyCommands(var Changed : Boolean);
var
  Stored      : Boolean;
  Option      : ConfigItemPtr;          { set, but nothing uses it }
  KeysChanged : Boolean;
  Reload      : Boolean;
  Commands    : CommandList;

  function KeyName(Scan : Char) : Str128;
  begin
    KeyName := '<' + ExtendedKeys[Scan] + '>';
  end;

  function SequenceText(Keys : KeyString) : Str128;
  var
    I : Integer;
    C : Char;
    S : Str128;
  begin
    I := 1;
    S := '';
    while Length(Keys) >= I do begin
      C := Keys[I];
      if (C = LeadKey) and (Length(Keys) > I) then begin
        Inc(I);
        S := S + KeyName(Keys[I]);
      end
      else
        case C of
          #0: S := S + '<Null>';
          #31: S := S + '<Ctrl->';
          #1..#30: S := S + '<Ctrl' + Chr(Ord(C) + 64) + '>';
          #127: S := S + '<CtrlBkSp>';
          else S := S + C;
        end;
      Inc(I);
    end;
    SequenceText := S;
  end;

  { the key as it is stored in this mode }
  function ConvertKey(C : Char; Mode : ShortInt) : Char;
  begin
    if Mode <> mdVerbatim then begin
      if (C >= 'a') and (C <= '~') then
        C := Chr(Ord(C) - 32);
      if Mode = mdWordStar then
        if (C >= 'A') and (C <= '_') then
          C := Chr(Ord(C) - 64);
    end;
    ConvertKey := C;
  end;

  { all but the first key }
  procedure ConvertSequence(var Keys : KeyString; Mode : ShortInt; var Converted : KeyString);
  var
    I, Len : Integer;
    C      : Char;
  begin
    Converted[0] := #0;
    if Mode = mdVerbatim then
      Converted := Keys
    else begin
      I := 1;
      Len := Length(Keys);
      Converted[0] := Keys[0];
      while I <= Len do begin
        C := Keys[I];
        if C = #0 then begin
          Converted[I] := C;
          Inc(I);
          if I <= Len then
            Converted[I] := Keys[I];
        end
        else begin
          if I > 1 then
            C := ConvertKey(C, Mode);
          Converted[I] := C;
        end;
        Inc(I);
      end;
    end;
  end;

  procedure ShowHeading;
  begin
    Window(1, 1, 80, 3);
    TextAttr := atMenuText;
    ClrEol;
    Window(1, 1, 80, 25);
    CenterText(1, atHeading, 'Install Editor');
    FastWrite('Command name            Primary                     Secondary                   ', 2, 1, atKeys);
    FastWrite(#196#196#196#196#196#196#196#196#196#196#196#196'            '#196#196#196#196#196#196#196 +
      '                     '#196#196#196#196#196#196#196#196#196'                   ', 3, 1, atKeys);
  end;

  { the IDE keeps F1, Alt-F1 and Shift-F10 for itself. For all other keys, ask }
  function MayUse(Keys : KeyString) : Boolean;
  var
    Answer : Char;
    Attr   : Byte;
  begin
    MayUse := True;
    if (Pos(#0';', Keys) > 0) or (Pos(#0'h', Keys) > 0) or (Pos(#0']', Keys) > 0) then
      ShowMessage(SequenceText(Keys) + ' can not be overridden', True)
    else begin
      Attr := atMessage;
      atMessage := atError;
      Answer := Ask(SequenceText(Keys) + ' is a built-in hot key, override it in the Editor' + '? (Y/N) ',
        'YN'#27#3);
      if Answer = 'Y' then
        MayUse := False;
      atMessage := Attr;
    end;
  end;

  { a key from the BIOS. For the second half of a key without a character, Second gives what KeyScan still
    has }
  procedure ReadRawKey(var C : Char; Second : Boolean);
  var
    Key    : record
      Ch, Scan : Char;
    end;
    Unused : string[2];
  begin
    if not Second or (KeyScan = #0) then begin
      Inline(
        $30/$E4/                        {  xor  ah,ah       }
        $CD/$16/                        {  int  16h         }
        $89/$46/<Key);                  {  mov  [bp+Key],ax }
      KeyScan := Key.Scan;
      C := Key.Ch;
      Unused[0] := #2;
      Unused[1] := C;
      Unused[2] := KeyScan;
    end
    else
      C := KeyScan;
  end;

  procedure UnpackKeys(var SecondList, FirstList : KeyList; var Commands : CommandList);
  var
    AtSecond, AtFirst : Integer;
    Len               : Integer;
    N                 : ShortInt;
  begin
    AtSecond := 0;
    AtFirst := 0;
    for N := 0 to MaxCommand do
      with Commands[N] do begin
        with Second do begin
          Len := Ord(SecondList[AtSecond]);
          case Len and $C0 of
            flWordStar: Mode := mdWordStar;
            flIgnoreCase: Mode := mdIgnoreCase;
            else Mode := mdVerbatim;
          end;
          Len := Len and not $C0 + 1;
          Move(SecondList[AtSecond], Keys, Len);
          Keys[0] := Chr(Len - 1);
          if Keys = #255 then
            Keys[0] := #0;
          AtSecond := AtSecond + Len;
        end;
        with First do begin
          Len := Ord(FirstList[AtFirst]);
          case Len and $C0 of
            flWordStar: Mode := mdWordStar;
            flIgnoreCase: Mode := mdIgnoreCase;
            else Mode := mdVerbatim;
          end;
          Len := Len and not $C0 + 1;
          Move(FirstList[AtFirst], Keys, Len);
          Keys[0] := Chr(Len - 1);
          if Keys = #255 then
            Keys[0] := #0;
          AtFirst := AtFirst + Len;
        end;
      end;
  end;

  { show the keys from X1 to X2 with the mark of the mode before them, and put the cursor behind them.
    HasLetter should leave out the mark for sequences that are the same in all modes, but it starts as True
    and so changes nothing }
  procedure ShowSequence(Attr, Y, X1, X2 : Integer; Keys : KeyString; Mode : ShortInt; Always : Boolean);
  var
    S         : Str128;
    I         : Integer;
    C         : Char;
    HasLetter : Boolean;
  begin
    I := Length(Keys);
    FastWrite('  ', Y, X1 - 2, Attr);
    HasLetter := True;
    if I > 1 then
      for I := 2 to I do begin
        C := UpCase(Keys[I]);
        HasLetter := HasLetter or (C >= 'A') and (C <= 'Z') or (C >= ^A) and (C <= ^Z);
      end;
    if HasLetter or Always then
      FastWrite(ModeMarks[Mode], Y, X1 - 2, Attr);
    I := X2 - X1 + 1;
    S := Copy(SequenceText(Keys), 1, I);
    FastWrite(PadRight(S, I), Y, X1, Attr);
    GotoXY(Length(S) + X1, Y);
  end;

  procedure ShowCommand(N : ShortInt; Y : Integer);
  var
    Unused1, Unused2 : Integer;
    Attr             : Integer;
  begin
    with Commands[N] do begin
      ClearLine(1, Y, atKeys);
      FastWrite(CommandNames[N], Y, 1, atKeys);
      Attr := atKeys;
      with First do begin
        if Conflict then
          Attr := atKeysBad
        else if Changed then
          Attr := atKeysChanged;
        ShowSequence(Attr, Y, 25, 50, Keys, Mode, False);
      end;
      Attr := atKeys;
      with Second do begin
        if Conflict then
          Attr := atKeysBad
        else if Changed then
          Attr := atKeysChanged;
        ShowSequence(Attr, Y, 53, 78, Keys, Mode, False);
      end;
    end;
  end;

  { the last line of the screen; with Next, take the next mode first }
  procedure ShowModes(Next : Boolean);
  var
    Attr  : Integer;
    Count : Integer;
  begin
    Attr := TextAttr;
    TextAttr := atMenuText;
    if Next then
      if KeyMode > 0 then
        Dec(KeyMode)
      else
        KeyMode := mdWordStar;
    GotoXY(1, 25);
    ClrEol;
    WriteHot('F4-Key modes:', 2, 1, atMenuHot, 2, 25);
    if KeyMode = mdWordStar then
      Count := 17
    else
      Count := 0;
    WriteHot('(*)-WordStar-like', Count, 1, atMenuHot, WhereX + 2, 25);
    if KeyMode = mdIgnoreCase then
      Count := 15
    else
      Count := 0;
    WriteHot('('#254')-Ignore case', Count, 1, atMenuHot, WhereX + 2, 25);
    if KeyMode = mdVerbatim then
      Count := 12
    else
      Count := 0;
    WriteHot('('#249')-Verbatim', Count, 1, atMenuHot, WhereX + 2, 25);
    TextAttr := Attr;
  end;

  { let the user type a sequence, shown on line Line, and show it at X1, Y at the end. Gives True if it is a
    new one }
  function TypeSequence(Y, X1, X2 : Byte; Unused1 : Boolean; var Command : Sequence; var Unused2 : Boolean;
    Line : Byte) : Boolean;
  var
    Refused : Boolean;
    Done    : Boolean;
    Literal : Boolean;                  { after a `, the next key has no special meaning }
    C, Scan : Char;
    Typed   : Boolean;                  { the first key replaces the old sequence }
    Old     : KeyString;
    OldMode : ShortInt;
    Attr    : Integer;
    S       : Str128;
    HotKey  : string[2];
  begin
    Unused2 := False;
    Typed := False;
    HotKey[0] := #2;
    HotKey[1] := #0;
    Attr := atHeading;
    with Command do begin
      Old := Keys;
      OldMode := Mode;
      Done := False;
      repeat
        Mode := KeyMode;
        ShowSequence(atTitle, Line, 16, 76, Keys, Mode, True);
        ReadRawKey(C, False);
        if C = '`' then begin
          ReadRawKey(C, False);
          Literal := True;
        end
        else
          Literal := False;
        case C of
          #0:
            begin
              ReadRawKey(Scan, True);
              if not Literal then
                case Scan of
                  '=': Keys[0] := #0;   { F3 }
                  '<':                  { F2 }
                    begin
                      Keys := Old;
                      Mode := OldMode;
                    end;
                  '>': ShowModes(True); { F4 }
                  else Literal := True;
                end;
              if Literal = True then begin
                HotKey[2] := Scan;
                Refused := False;
                { match: the test is always False, so MayUse is never called }
                if Refused = True then
                  Refused := MayUse(HotKey);
                if not Refused then begin
                  if not Typed then
                    Keys[0] := #0;
                  if Length(Keys) < 5 then
                    Keys := Keys + #0 + Scan;
                end;
              end;
            end;
          #13, #8, #27:
            begin
              { the keys Enter, Backspace and Esc, or Ctrl-M, Ctrl-H and Ctrl-[ }
              ReadRawKey(Scan, True);
              case Scan of
                #28:
                  begin
                    ConvertSequence(Keys, Mode, S);
                    if (Keys <> S) and (Mode <> mdVerbatim) then begin
                      case Mode of
                        mdIgnoreCase:
                          S := 'Lower-case letters not allowed in "Ignore case" mode';
                        mdWordStar:
                          S := 'Letters not allowed in "WordStar-like" mode. Use control chars';
                      end;
                      ShowMessage(S, True);
                    end
                    else
                      Done := True;
                  end;
                #14:
{$IFNDEF TC101}
                  if Literal then begin
                    Keys := Keys + #0;
                    Keys := Keys + #14;
                  end
                  else
{$ENDIF}
                  if Length(Keys) > 0 then begin
                    Delete(Keys, Length(Keys), 1);
                    if (Length(Keys) > 0) and (Keys[Length(Keys)] = #0) then
                      Delete(Keys, Length(Keys), 1);
                  end;
                #1:
                  begin
                    Keys := Old;
                    Mode := OldMode;
                    Done := True;
                  end;
                else begin
                  if not Typed then
                    Keys[0] := #0;
                  Keys := Keys + C;
                end;
              end;
            end;
          else begin
            if not Typed then
              Keys[0] := #0;
            if Length(Keys) < 6 then
{$IFDEF TC101}
            begin
              case KeyMode of
                mdVerbatim: ;
                mdIgnoreCase, mdWordStar:
                  C := ConvertKey(C, KeyMode);
              end;
              if (C > #31) and (C <> #127) and (Length(Keys) = 0) then
                ShowMessage('First character in command cannot be alphanumeric', True)
              else
                Keys := Keys + C;
            end;
{$ELSE}
              case KeyMode of
                mdVerbatim:
                  if (C > #31) and (C <> #127) and (KeyScan <> #53) and (KeyScan <> #55) and
                     (KeyScan <> #74) and (KeyScan <> #78) and (KeyScan <> #14) and (Length(Keys) = 0) then
                    ShowMessage('First character in command cannot be alphanumeric', True)
                  else if KeyScan in [#14, #53, #55, #74, #78] then begin
                    { Backspace and the grey keys / * - + }
                    Keys := Keys + #0;
                    Keys := Keys + KeyScan;
                  end
                  else
                    Keys := Keys + C;
                mdIgnoreCase, mdWordStar:
                  begin
                    C := ConvertKey(C, KeyMode);
                    if (C > #31) and (C <> #127) and (Length(Keys) = 0) then
                      ShowMessage('First character in command cannot be alphanumeric', True)
                    else
                      Keys := Keys + C;
                  end;
              end;
{$ENDIF}
          end;
        end;
        Typed := True;
      until Done;
      ShowSequence(atKeysBar, Y, X1, X2, Keys, Mode, False);
      TypeSequence := (Keys <> Old) or (Mode <> OldMode);
    end;
  end;

  { the line above the last: 0 for the list, 1 while a sequence is typed }
  procedure ShowKeyHelp(Which : Byte);
  var
    Attr : Integer;
  begin
    Attr := TextAttr;
    TextAttr := atMenuText;
    GotoXY(1, 24);
    ClrEol;
    case Which of
      0:
        begin
          WriteHot(#27#24#25#26'-select', 4, 1, atMenuHot, 2, 24);
          WriteHot('PgUp-', 4, 1, atMenuHot, WhereX + 2, 24);
          WriteHot('PgDn-page', 4, 1, atMenuHot, WhereX, 24);
          WriteHot(#17#217'-modify', 2, 1, atMenuHot, WhereX + 2, 24);
          WriteHot('R-restore factory defaults', 1, 1, atMenuHot, WhereX + 2, 24);
          WriteHot('ESC-exit', 3, 1, atMenuHot, WhereX + 2, 24);
        end;
      1:
        begin
          WriteHot(#27'-backspace', 1, 1, atMenuHot, 2, 24);
          WriteHot(#17#217'-accept', 2, 1, atMenuHot, WhereX + 2, 24);
          WriteHot('ESC-abandon changes', 3, 1, atMenuHot, WhereX + 2, 24);
          WriteHot('F2-restore', 2, 1, atMenuHot, WhereX + 2, 24);
          WriteHot('F3-clear', 2, 1, atMenuHot, WhereX + 2, 24);
        end;
    end;
    ShowModes(False);
    TextAttr := Attr;
  end;

  procedure ModifySequence(Y, X1, X2, N : Byte; var Command : Sequence);
  var
    Unused : Boolean;
    Attr   : Integer;
    Line   : Byte;
    Behind : Pointer;
    Size   : Integer;
  begin
    ShowKeyHelp(1);
    if Y > 12 then
      Line := 6
    else
      Line := 20;
    Size := 396;
    Allocate(Behind, Size, True);
    SaveWindow(Behind^, 13, Line - 1, 77, Line + 1);
    with Command do begin
      DrawFrame(14, Line, 63, 1, CommandNames[N], atTitle, atTitle);
      ShowSequence(atKeysBar, Y, X1, X2, Keys, Mode, True);
      Changed := TypeSequence(Y, X1, X2, True, Command, Unused, Line) or Changed;
      RestoreWindow(Behind^, 13, Line - 1, 77, Line + 1);
      FreeMem(Behind, Size);
      Attr := atKeys;
      if Changed then begin
        KeysChanged := True;
        Conflict := False;
        Attr := atKeysChanged;
      end
      else if Conflict then
        Attr := atKeysBad;
      ShowSequence(Attr, Y, X1, X2, Keys, Mode, False);
    end;
    ShowKeyHelp(0);
  end;

  { the commands from Top on, in lines 4 to 22 }
  procedure ShowPage(Top : ShortInt);
  var
    Y : Integer;
    N : ShortInt;
  begin
    Y := 4;
    N := Top;
    while (Y <= 22) and (N <= MaxCommand) do begin
      if Length(CommandNames[N]) <> 0 then begin
        ShowCommand(N, Y);
        Inc(Y);
      end;
      Inc(N);
    end;
  end;

  { let the user change commands until Esc, or R, which sets Restore }
  procedure ChooseCommands(var Restore : Boolean);
  var
    Column  : ShortInt;                 { 1 for the secondary keys }
    Done    : Boolean;
    OldTop  : ShortInt;
    Top     : ShortInt;
    N       : ShortInt;
    I       : Integer;
    Y       : Integer;
    Unused  : array[1..5] of Integer;
    X1, X2  : array[0..1] of Integer;
    Key     : Char;
    State   : CursorState;
    BarOn   : Boolean;

    procedure PrevCommand(var N : ShortInt);
    begin
      repeat
        Dec(N);
      until Length(CommandNames[N]) <> 0;
    end;

    procedure NextCommand(var N : ShortInt);
    begin
      repeat
        Inc(N);
      until Length(CommandNames[N]) <> 0;
    end;

  begin
    ShowKeyHelp(0);
    CenterText(23, atHeading,
      #196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196 +
      #196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196 +
      #196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196 +
      #196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196#196);
    Top := 0;
    N := 0;
    Y := 4;
    Column := 1;
    X1[1] := 53;
    X1[0] := 25;
    X2[1] := 78;
    X2[0] := 50;
    ShowPage(Top);
    Cursor(caSave, State);
    Cursor(caHide, State);
    Done := False;
    BarOn := False;
    repeat
      GotoXY(X1[Column], Y);
      if not BarOn then begin
        ShowBar(True, X1[Column], Y, X2[Column] - X1[Column] + 1, atMenuBar);
        BarOn := True;
      end;
      Key := ReadCommand([^B, ^C, ^D, ^E, ^M, ^R, ^S, ^T, ^W, ^X, ^Z, #27, 'R', kyF4]);
      { the bar stays when there is nowhere to go }
      if (Key = kyEnter) or (Key = kyEsc) or (Key = kyF4) or (Key = 'R') or
         (N > 0) and (N < MaxCommand) or
         (N = 0) and (Key <> kyPgUp) and (Key <> kyUp) and (Key <> ^W) and (Key <> kyHome) or
         (N = MaxCommand) and (Key <> kyPgDn) and (Key <> kyDown) and (Key <> ^Z) and (Key <> kyEnd) then begin
        ShowBar(False, X1[Column], Y, X2[Column] - X1[Column] + 1, atMenuBar);
        BarOn := False;
      end;
      case Key of
        'R':
          begin
            Done := True;
            Restore := True;
          end;
        kyEsc:
          Done := True;
        kyEnter:
          begin
            Cursor(caNormal, State);
            if Column <> 0 then
              ModifySequence(Y, 53, 78, N, Commands[N].Second)
            else
              ModifySequence(Y, 25, 50, N, Commands[N].First);
            Cursor(caHide, State);
          end;
        kyF4:
          ShowModes(True);
        kyLeft, kyRight:
          Column := Ord(Column = 0);
        kyUp, ^W:
          if N <> 0 then begin
            PrevCommand(N);
            if Y = 4 then begin
              Top := N;
              Window(1, 4, 80, 22);
              InsLine;
              Window(1, 1, 80, 25);
              GotoXY(1, 4);
              ShowCommand(N, 4);
            end
            else
              Dec(Y);
          end;
        kyDown, ^Z:
          if N < MaxCommand then begin
            NextCommand(N);
            if Y >= 22 then begin
              Window(1, 4, 80, 22);
              DelLine;
              Window(1, 1, 80, 25);
              GotoXY(1, 22);
              ShowCommand(N, 22);
              NextCommand(Top);
            end
            else
              Inc(Y);
          end;
        kyPgUp:
          if N <> 0 then begin
            OldTop := Top;
            I := 4;
            while (N <> 0) and (I < 22) do begin
              PrevCommand(N);
              Dec(Y);
              if Y < 4 then begin
                Top := N;
                Y := 4;
              end;
              Inc(I);
            end;
            if Top <> OldTop then
              ShowPage(Top);
          end;
        kyPgDn:
          if N < MaxCommand then begin
            I := 4;
            OldTop := Top;
            while (N < MaxCommand) and (I < 22) do begin
              NextCommand(N);
              Inc(Y);
              if Y > 22 then begin
                NextCommand(Top);
                Y := 22;
              end;
              Inc(I);
            end;
            if Top <> OldTop then
              ShowPage(Top);
          end;
        kyHome:
          if N <> 0 then begin
            N := 0;
            Top := 0;
            Y := 4;
            ShowPage(Top);
          end;
        kyEnd:
          if N < MaxCommand then begin
            Y := 4;
            N := MaxCommand;
            while Y < 22 do begin
              PrevCommand(N);
              Inc(Y);
            end;
            Top := N;
            ShowPage(Top);
            N := MaxCommand;
          end;
      end;
    until Done;
    Cursor(caRestore, State);
  end;

  { mark the commands whose keys are the same, or the start of another's }
  function NoConflicts(var Commands : CommandList) : Boolean;
  var
    N       : ShortInt;
    Found   : Boolean;
    Unused  : array[1..3] of Byte;
    Mode    : ShortInt;
    Same    : Boolean;
    Line    : LineBuffer;
    InModes : array[0..2] of KeyString;

    { Keys as they are in the given mode and those after it }
    procedure ConvertToAll(var Keys : KeyString; Mode : ShortInt);
    begin
      for Mode := Mode to 2 do
        if Mode = mdVerbatim then
          InModes[Mode] := Keys
        else
          ConvertSequence(Keys, Mode, InModes[Mode]);
    end;

    { look at command N, if its mode is this one. Which: 0 primary with primary, 1 secondary with secondary,
      2 primary with secondary, which 1.01 does not do }
    function FindConflicts(Which : Byte; N, InMode : ShortInt) : Boolean;
    var
      M          : ShortInt;
      Keys1      : KeyString;
      Keys2      : KeyString;
      Mode1      : ShortInt;
      Mode2      : ShortInt;
      Conflict1  : Boolean;
      Changed1   : Boolean;
      Len1, Len2 : Integer;
    begin
      case Which of
        0{$IFNDEF TC101}, 2{$ENDIF}:
          with Commands[N].First do begin
            Keys1 := Keys;
            Mode1 := Mode;
            Conflict1 := Conflict;
            Changed1 := Changed;
            Len1 := Length(Keys1);
          end;
        1:
          with Commands[N].Second do begin
            Keys1 := Keys;
            Mode1 := Mode;
            Conflict1 := Conflict;
            Changed1 := Changed;
            Len1 := Length(Keys1);
          end;
      end;
      FindConflicts := False;
      if (Mode1 = InMode) and not Conflict1 and (Len1 > 0) then begin
        ConvertToAll(Keys1, Mode1);
        for M := 0 to MaxCommand do
          if (N <> M){$IFNDEF TC101} or (Which = 2){$ENDIF} then begin
            case Which of
              0:
                with Commands[M].First do begin
                  Keys2 := Keys;
                  Mode2 := Mode;
                  Len2 := Length(Keys2);
                end;
              1{$IFNDEF TC101}, 2{$ENDIF}:
                with Commands[M].Second do begin
                  Keys2 := Keys;
                  Mode2 := Mode;
                  Len2 := Length(Keys2);
                end;
            end;
            if (Mode2 >= Mode1) and (Len2 > 0) then begin
              if Length(InModes[Mode2]) <= Len2 then
                Same := Pos(InModes[Mode2], Keys2) = 1
              else
                Same := Pos(Keys2, InModes[Mode2]) = 1;
              if Same then begin
                FindConflicts := True;
                case Which of
                  0:
                    begin
                      Commands[N].First.Conflict := True;
                      Commands[M].First.Conflict := True;
                    end;
                  1:
                    begin
                      Commands[N].Second.Conflict := True;
                      Commands[M].Second.Conflict := True;
                    end;
{$IFNDEF TC101}
                  2:
                    begin
                      Commands[N].First.Conflict := True;
                      Commands[M].Second.Conflict := True;
                    end;
{$ENDIF}
                end;
              end;
            end;
          end;
      end;
    end;

  begin
    SaveWindow(Line, 1, 25, 80, 25);
    ShowMessage('Checking for conflicts....', False);
    for N := 0 to MaxCommand do
      with Commands[N] do begin
        First.Conflict := False;
        Second.Conflict := False;
      end;
    { bug: after the first conflict, Found keeps the rest from being looked for, so the user may correct one
      and get the next (only read, not run) }
    Found := False;
    for Mode := 0 to 2 do
      for N := 0 to MaxCommand do
        Found := Found or FindConflicts(0, N, Mode);
    for Mode := 0 to 2 do
      for N := 0 to MaxCommand do
        Found := Found or FindConflicts(1, N, Mode);
{$IFNDEF TC101}
    for Mode := 0 to 2 do
      for N := 0 to MaxCommand do
        Found := Found or FindConflicts(2, N, Mode);
{$ENDIF}
    if Found then
      ShowMessage('Command conflicts need to be corrected', True);
    RestoreWindow(Line, 1, 25, 80, 25);
    NoConflicts := not Found;
  end;

  function PackKeys(var Commands : CommandList; var SecondList, FirstList : KeyList) : Boolean;
  var
    Len               : Integer;
    Next              : Integer;
    AtSecond, AtFirst : Integer;
    N                 : ShortInt;
  begin
    FillChar(SecondList, MaxKeyBytes, 0);
    FillChar(FirstList, MaxKeyBytes, 0);
    AtSecond := 0;
    AtFirst := 0;
    for N := 0 to MaxCommand do
      with Commands[N] do begin
        with Second do begin
          if Length(Keys) = 0 then
            Keys := #255;
          Len := Length(Keys);
          case Mode of
            mdVerbatim: ;
            mdIgnoreCase: Keys[0] := Chr(Len or flIgnoreCase);
            mdWordStar: Keys[0] := Chr(Len or flWordStar);
          end;
          Next := AtSecond + Len + 1;
          if Next <= MaxKeyBytes then
            Move(Keys, SecondList[AtSecond], Len + 1)
          else begin
            ShowMessage('Command keys exceed available space', True);
            PackKeys := False;
            Exit;
          end;
          AtSecond := Next;
        end;
        with First do begin
          if Length(Keys) = 0 then
            Keys := #255;
          Len := Length(Keys);
          case Mode of
            mdVerbatim: ;
            mdIgnoreCase: Keys[0] := Chr(Len or flIgnoreCase);
            mdWordStar: Keys[0] := Chr(Len or flWordStar);
          end;
          Next := AtFirst + Len + 1;
          if Next <= MaxKeyBytes then
            Move(Keys, FirstList[AtFirst], Len + 1)
          else begin
            ShowMessage('Command keys exceed available space', True);
            PackKeys := False;
            Exit;
          end;
          AtFirst := Next;
        end;
      end;
    PackKeys := True;
  end;

begin
  KeysChanged := False;
  Reload := True;
  TextAttr := atScreen;
  Window(1, 1, 80, 25);
  ClrScr;
  KeysDone := False;
  repeat
    if Reload then begin
      FillChar(Commands, SizeOf(Commands), 0);
      UnpackKeys(SecondKeys, FirstKeys, Commands);
      ShowMessage('', False);
      ShowHeading;
      TextAttr := atKeys;
      GotoXY(1, 3);
      Reload := False;
    end;
    ChooseCommands(Reload);
    TextAttr := atKeys;
    if Reload then begin
      Option := FindItem(9);
      SetDefaultTable;
      Stored := UnpackTable(CommandTable);
      KeysChanged := True;
    end
    else if KeysChanged then begin
      if NoConflicts(Commands) then
        KeysDone := PackKeys(Commands, SecondKeys, FirstKeys);
    end
    else
      KeysDone := True;
  until KeysDone;
  TextAttr := atScreen;
  ClrScr;
  Changed := Changed or KeysChanged;
end;

procedure SetDefaultTable;
begin
  Move(Mem[CSeg:Ofs(DefaultTable)], CommandTable, SizeOf(CommandTable));
end;

end.
