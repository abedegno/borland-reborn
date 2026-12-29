{ VIDEO: the cursor's shape and place, and parts of the screen that are saved and put back. }

{$A+,B-,D-,E-,F-,I-,L-,N-,O-,R-,S-,V-}

unit Video;

interface

uses
  Dos, FastWr, Globals;

type
  CursorAction = (caSave, caRestore, caHide, caBlock, caNormal);

procedure Cursor(Action : CursorAction; var State : CursorState);

{ find the video mode, and choose the colors for a monochrome screen }
procedure InitVideo;

{ the place for ReadScreen and WriteScreen }
procedure SetPlace(X, Y : Byte);

{ Count characters with their attributes }
procedure ReadScreen(var Buffer; Count : Byte);
procedure WriteScreen(var Buffer; Count : Byte);

procedure SaveWindow(var Buffer; X1, Y1, X2, Y2 : Integer);
procedure RestoreWindow(var Buffer; X1, Y1, X2, Y2 : Integer);

implementation

var
  Place : Word;                         { offset in the screen's memory }

procedure Cursor(Action : CursorAction; var State : CursorState);

  { the first and the last line of the cursor }
  procedure SetShape(First, Last : Word);
  var
    R     : Registers;
    Shape : record
      Last, First : Byte;
    end;
  begin
    Shape.First := First;
    Shape.Last := Last;
    R.AX := $0100;
    R.BX := 0;
    R.CX := Word(Shape);
    Intr($10, R);
  end;

  procedure GetShape(var First, Last : Word);
  var
    R : Registers;
  begin
    R.AX := $0300;
    R.BX := 0;
    Intr($10, R);
    First := R.CH;
    Last := R.CL;
  end;

begin
  case Action of
    caSave:
      with State do
        GetShape(X, Y);
    caRestore:
      with State do
        if (X <> $FFFF) and (Y <> $FFFF) then
          SetShape(X, Y);
    caHide:
      SetShape(32, 0);
    caBlock:
      SetShape(1, 32);
    caNormal:
      if VideoSegment = $B800 then
        SetShape(6, 7)
      else
        SetShape(11, 12);
  end;
end;

procedure InitVideo;
begin
  Regs.AX := $0F00;
  Intr($10, Regs);
  VideoMode := Regs.AL;
  IsColor := VideoMode <> 7;
  if IsColor then
    VideoSegment := $B800
  else
    VideoSegment := $B000;
  if VideoMode = 7 then begin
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
  Cursor(caNormal, FirstCursor);
  Cursor(caSave, FirstCursor);
end;

procedure SetPlace(X, Y : Byte);
begin
  Place := Pred(Y) * 160 + Pred(X) shl 1;
end;

procedure ReadScreen(var Buffer; Count : Byte);
begin
  MoveFromScreen(Mem[VideoSegment:Place], Buffer, Count);
end;

procedure WriteScreen(var Buffer; Count : Byte);
begin
  MoveToScreen(Buffer, Mem[VideoSegment:Place], Count);
end;

procedure SaveWindow(var Buffer; X1, Y1, X2, Y2 : Integer);
var
  Y, Width : Integer;
begin
  Width := X2 - X1 + 1;
  for Y := Y1 to Y2 do begin
    SetPlace(X1, Y);
    ReadScreen(Bytes(Buffer)[(Y-Y1) * (Width shl 1)], Width);
  end;
end;

procedure RestoreWindow(var Buffer; X1, Y1, X2, Y2 : Integer);
var
  Y, Width : Integer;
begin
  Width := X2 - X1 + 1;
  for Y := Y1 to Y2 do begin
    SetPlace(X1, Y);
    WriteScreen(Bytes(Buffer)[(Y-Y1) * (Width shl 1)], Width);
  end;
end;

end.
