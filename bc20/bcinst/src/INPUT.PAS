{ INPUT: a window to type a text into, and the names of files. }

{$A+,B-,D-,E-,F-,I-,L-,N-,O-,R-,S-,V-}

unit Input;

interface

uses
  Dos, Crt, FastWr, Globals, Video, Console, MenuWin;

{ let the user change S, a text that ends with a zero, in a window on line Y. LastKey says how it ended.
  Changed becomes True with Enter }
procedure InputText(var S : string; Title : string; MaxLen, Y : Integer; Upper : Boolean;
  var Changed : Boolean);

{ complete the name of a file: DefName after a directory or in place of nothing, and DefExt when there is no
  extension }
procedure CompleteName(var Name : Str128; DefName, DefExt : Str128; MaxLen : Integer);

implementation

procedure InputText(var S : string; Title : string; MaxLen, Y : Integer; Upper : Boolean;
  var Changed : Boolean);
var
  Text   : Str128;
  X      : Integer;
  State  : CursorState;
  Line   : LineBuffer;
  Unused : array[1..3] of Integer;
  Behind : Pointer;
  Size   : Integer;
begin
  S[0] := Chr(MaxLen + 1);
  S[0] := Chr(Pos(#0, S) - 1);
  Text := S;
  SaveWindow(Line, 1, 25, 80, 25);
  ShowMessage('', False);
  Cursor(caSave, State);
  Cursor(caNormal, State);
  TextAttr := atMessage;
  ClearLine(1, 25, atMessage);
  WriteHot(#17#217'-accept edit', 2, 1, atMessageKey, 28, 25);
  WriteHot('ESC-exit', 3, 1, atMessageKey, WhereX + 3, 25);
  TextAttr := atMessage;
  X := 15;
  if X < 1 then
    X := 3;
  Size := 384;
  Allocate(Behind, Size, True);
  SaveWindow(Behind^, X-2, Y-1, X+60+2, Y+1);
  DrawFrame(X-1, Y, 62, 1, Title, atTitle, atTitle);
  Window(X-1, Y, X-1+60+2-1, Y);
  ClrScr;
  Window(1, 1, 80, 25);
  EditField(Text, X, Y, MaxLen, 60, Upper, LastKey);
  RestoreWindow(Behind^, X-2, Y-1, X+60+2, Y+1);
  FreeMem(Behind, Size);
  Cursor(caRestore, State);
  if LastKey = kyEnter then begin
    Changed := True;
    FillChar(S, 256, 0);
    S := Text;
  end;
  RestoreWindow(Line, 1, 25, 80, 25);
  TextAttr := atScreen;
end;

procedure CompleteName(var Name : Str128; DefName, DefExt : Str128; MaxLen : Integer);
var
  Dot : Integer;
  I   : Integer;
  C   : Char;
begin
  if (Length(Name) = 0) or (Name[Length(Name)] = ':') or (Name[Length(Name)] = '\') then
    Name := Name + DefName + DefExt
  else begin
    I := 0;
    Dot := 0;
    while I < 4 do begin
      if Name[Length(Name) - I] = '.' then begin
        Dot := Length(Name) - I;
        I := 5;
      end;
      Inc(I);
    end;
    if Dot <> 0 then
      if Length(DefName) = 0 then
        Name := DefName
      else if Length(Name) <> Dot then begin
        C := Name[Dot + 1];
        if (C = '\') or (C = '/') then begin
          if Length(Name) = Dot + 1 then
            Name := Name + DefName;
          Dot := 0;
        end;
      end
      else if (Dot = 1) or (Dot > 1) and (Name[Dot - 1] = '.') then begin
        Name := Name + '\' + DefName;
        Dot := 0;
      end;
    if (Dot = 0) and (Length(Name) + 4 <= MaxLen) then
      Name := Name + DefExt;
  end;
end;

end.
