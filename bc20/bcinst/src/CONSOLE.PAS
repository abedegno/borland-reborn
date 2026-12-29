{ CONSOLE: keys, messages in the last line of the screen, and input of a line or a number. }

{$A+,B-,D-,E-,F-,I-,L-,N-,O-,R-,S-,V-}

unit Console;

interface

uses
  Dos, Crt, FastWr, Globals, Video;

procedure UpperCase(var S : Str128);

function IntToStr(I : Integer) : Str128;

procedure Beep;

{ show Msg in the last line and end the program }
procedure Fatal(Msg : Str128);

{ wait for one of Keys. The cursor keys come as WordStar's control characters (GLOBALS) }
function ReadCommand(Keys : CharSet) : Char;

{ the same for a menu: any key, and Alt-X as 'Q' }
function ReadMenuKey : Char;

{ ask for one of the characters in Keys; with a Prompt in the last line if there is one }
function Ask(Prompt, Keys : Str128) : Char;

{ a message in the last line. With Wait it stays until Esc or Ctrl-C }
procedure ShowMessage(Msg : Str128; Wait : Boolean);

{ blank a line of the screen from X on }
procedure ClearLine(X, Y, Attr : Integer);

procedure CenterText(Y, Attr : Byte; S : Str128);

{ S with blanks up to Len characters }
function PadRight(S : Str128; Len : Byte) : Str128;

{ a number from Min to Max. Changed is left alone when the number stays the same }
procedure InputNumber(var Value : LongInt; Min, Max : LongInt; Title : string; var Changed : Boolean);

{ GetMem that can fail: then P is nil, or with MustHave the program ends }
procedure Allocate(var P : Pointer; Size : Integer; MustHave : Boolean);

{ delete S from At on }
procedure DeleteToEnd(var S : Str128; var At : Byte);

{ let the user change S, at most MaxLen characters, in a field of Width characters. EndKey is the last key,
  Enter or Esc }
procedure EditField(var S : Str128; X, Y, MaxLen, Width : Integer; Upper : Boolean; var EndKey : Char);

implementation

procedure UpperCase(var S : Str128);
var
  I : Byte;
begin
  for I := 1 to Length(S) do
    S[I] := UpCase(S[I]);
end;

function IntToStr(I : Integer) : Str128;
var
  S : Str128;
begin
  Str(I, S);
  IntToStr := S;
end;

procedure Beep;
begin
  Sound(220);
  Delay(50);
  NoSound;
end;

procedure Fatal(Msg : Str128);
begin
  TextAttr := atScreen;
  Window(1, 1, 80, 25);
  GotoXY(1, 25);
  Write(Msg);
  ClrEol;
  Cursor(caRestore, FirstCursor);
  Halt(1);
end;

function ReadCommand(Keys : CharSet) : Char;
var
  C : Char;
begin
  repeat
    C := ReadKey;
    if C = #0 then begin
      C := ReadKey;
      case C of
        #62: C := kyF4;
        #75: C := kyLeft;
        #77: C := kyRight;
        #72: C := kyUp;
        #80: C := kyDown;
        #71: C := kyHome;
        #73: C := kyPgUp;
        #81: C := kyPgDn;
        #79: C := kyEnd;
        else C := #0;
      end;
    end
    else
      C := UpCase(C);
  until C in Keys;
  ReadCommand := C;
end;

function ReadMenuKey : Char;
var
  C : Char;
begin
  C := ReadKey;
  if C = #0 then begin
    C := ReadKey;
    case C of
      #72: C := kyUp;
      #80: C := kyDown;
      #75: C := kyLeft;
      #77: C := kyRight;
      #45: C := 'Q';
      else C := #0;
    end;
  end
  else
    C := UpCase(C);
  ReadMenuKey := C;
end;

function Ask(Prompt, Keys : Str128) : Char;
var
  C     : Char;
  X, Y  : Integer;
  Attr  : Byte;
  State : CursorState;
  Line  : LineBuffer;
begin
  X := WhereX;
  Y := WhereY;
  Attr := TextAttr;
  Cursor(caSave, State);
  if Length(Prompt) <> 0 then begin
    SetPlace(1, 25);
    ReadScreen(Line, 80);
    Window(1, 1, 80, 25);
    TextAttr := atMessage;
    Cursor(caNormal, State);
    GotoXY(1, 25);
    Write(Copy(Prompt, 1, 78));
    ClrEol;
  end;
  repeat
    C := ReadKey;
    if C = #0 then begin
      C := ReadKey;
      C := #255;
    end
    else
      C := UpCase(C);
  until Pos(C, Keys) <> 0;
  Ask := C;
  if Length(Prompt) <> 0 then begin
    Cursor(caRestore, State);
    WriteScreen(Line, 80);
    GotoXY(X, Y);
    TextAttr := Attr;
  end;
end;

procedure ShowMessage(Msg : Str128; Wait : Boolean);
var
  C     : Char;
  X, Y  : Integer;
  Attr  : Byte;
  State : CursorState;
begin
  X := WhereX;
  Y := WhereY;
  Attr := TextAttr;
  SetPlace(1, 25);
  ReadScreen(MessageLine, 80);
  if Length(Msg) = 0 then
    TextAttr := atScreen
  else if Wait then
    TextAttr := atError
  else
    TextAttr := atMessage;
  Window(1, 1, 80, 25);
  GotoXY(1, 25);
  Write(Copy(Msg, 1, 79));
  ClrEol;
  if Wait and (Length(Msg) <> 0) then begin
    Cursor(caSave, State);
    Cursor(caHide, State);
    Write('.  Press <ESC>');
    C := Ask('', #27#3);
    WriteScreen(MessageLine, 80);
    Cursor(caRestore, State);
  end;
  GotoXY(X, Y);
  TextAttr := Attr;
end;

procedure ClearLine(X, Y, Attr : Integer);
begin
  BlankLine[0] := Chr(81 - X);
  FastWrite(BlankLine, Y, X, Attr);
end;

procedure CenterText(Y, Attr : Byte; S : Str128);
begin
  ClearLine(1, Y, Attr);
  FastWrite(S, Y, 41 - Length(S) shr 1, Attr);
end;

function PadRight(S : Str128; Len : Byte) : Str128;
begin
  while Length(S) < Len do
    S := S + ' ';
  PadRight := S;
end;

procedure InputNumber(var Value : LongInt; Min, Max : LongInt; Title : string; var Changed : Boolean);
var
  State : CursorState;
  X, Y  : Integer;
  Attr  : Integer;
  Code  : Integer;
  S     : Str128;
  Line  : LineBuffer;
  Key   : Char;
  N     : LongInt;
begin
  Window(1, 1, 80, 25);
  SaveWindow(Line, 1, 25, 80, 25);
  Cursor(caNormal, State);
  Attr := TextAttr;
  TextAttr := atMenuText;
  ClearLine(1, 25, TextAttr);
  GotoXY(1, 25);
  Write('Specify new ', Title, ' size:  [', Min, '..', Max, ']   ');
  X := WhereX;
  Y := WhereY;
  Str(Value, S);
  TextAttr := atMessage;
  repeat
    EditField(S, X, Y, 6, 7, True, Key);
    N := 0;
    Val(S, N, Code);
    if (Code <> 0) or (N < Min) or (N > Max) then begin
      Beep;
      Code := 1;
    end;
  until (Key = kyEsc) or (Code = 0) and (Key = kyEnter);
  if Key = kyEnter then begin
    Changed := Changed or (Value <> N);
    Value := N;
  end;
  RestoreWindow(Line, 1, 25, 80, 25);
  TextAttr := Attr;
  Cursor(caHide, State);
  Key := #0;
end;

procedure Allocate(var P : Pointer; Size : Integer; MustHave : Boolean);
var
  Room : Real;
begin
  Room := MaxAvail;
  { as in Turbo Pascal 3, where MaxAvail counted paragraphs and went negative; now it is never below 0 }
  if Room < 0 then
    Room := (32769.0 + Room + 32767.0) * 16.0;
  if Size > Room then begin
    if MustHave then
      Fatal('Not enough memory');
    P := nil;
  end
  else
    GetMem(P, Size);
end;

procedure DeleteToEnd(var S : Str128; var At : Byte);
var
  Count : Byte;
begin
  Count := Length(Copy(S, At, 255));
  if Count = 0 then
    Exit;
  Delete(S, At, Count);
end;

procedure EditField(var S : Str128; X, Y, MaxLen, Width : Integer; Upper : Boolean; var EndKey : Char);
var
  State   : CursorState;
  Old     : Str128;
  Shown   : Str128;
  At      : Byte;
  First   : Boolean;                    { a character replaces the old text }
  Unused  : Integer;
  Start   : Integer;                    { the first character in the field }
  Room    : Integer;

  { a key of two characters comes as the second one with the high bit }
  function GetKey : Char;
  var
    C : Char;
  begin
    C := ReadKey;
    if C = #0 then begin
      C := ReadKey;
      C := Chr(Ord(C) or $80);
    end
    else if Upper then
      C := UpCase(C);
    GetKey := C;
  end;

  procedure InsertChar(C : Char; var At : Byte; var S : Str128);
  begin
    Insert(C, S, At);
    Inc(At);
  end;

  procedure DeleteChar(var At : Byte; var S : Str128);
  begin
    Delete(S, At, 1);
  end;

  procedure Clear(var At : Byte; var S : Str128);
  begin
    At := 1;
    DeleteToEnd(S, At);
  end;

  procedure Undo(Old : Str128; var New : Str128; var At : Byte);
  var
    Longer : Integer;
  begin
    if Old = New then
      Exit;
    Longer := Length(S) - Length(Old);
    New := Old;
    At := Succ(Length(S));
  end;

begin
  Old := S;
  if Length(S) > 0 then
    At := Succ(Length(S))
  else
    At := 1;
  First := True;
  Room := Width - 1;
  Cursor(caSave, State);
  Cursor(caNormal, State);
  repeat
    GotoXY(X, Y);
    Start := 1;
    if Length(S) <> 0 then begin
      if At > Room then
        Start := At - Room;
      Shown := Copy(S, Start, Room + 1);
      Write(Shown);
    end;
    if Length(S) < Room then
      Write(' ' : Width - Length(S))
    else if At > Length(S) then
      Write(' ');
    GotoXY(At + X - Start, Y);
    EndKey := GetKey;
    case EndKey of
      kyEsc:
        S := Old;
      #8:
        if (Length(S) > 0) and (Pred(At) > 0) then begin
          Dec(At);
          DeleteChar(At, S);
        end;
      #7, #211:                         { Ctrl-G and Del }
        if (Length(S) > 0) and (At <= Length(S)) then
          DeleteChar(At, S);
      ^S, #203:
        if At > 1 then
          Dec(At);
      ^D, #205:
        if (At <= Length(S)) and (Length(S) > 0) then
          Inc(At);
      ^X, ^U, ^Y:
        Clear(At, S);
      #199, ^A:                         { Home }
        At := 1;
      #207, ^F:                         { End }
        At := Succ(Length(S));
      ^T:
        if At <= Length(S) then
          DeleteToEnd(S, At);
      ^R:
        Undo(Old, S, At);
      ' '..#175:
        if EndKey in TextKeys then begin
          if First then
            Clear(At, S);
          if Length(S) < MaxLen then
            InsertChar(EndKey, At, S);
        end;
      else ;
    end;
    First := False;
  until EndKey in EndKeys;
  Cursor(caRestore, State);
end;

end.
