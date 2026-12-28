{ QSORT: quicksort of anything that can be reached by a number }

{$A+,B-,D-,E-,F-,G-,I-,L-,N-,O-,R-,S+,V-,X-}

unit QSort;

interface

type
  SwapProc  = procedure(I, J : Word);
  PivotProc = procedure(Index : Word);
  LessFunc  = function(Index : Word; PivotFirst : Boolean) : Boolean;

var
  { the caller's routines }
  Swap     : SwapProc;
  SetPivot : PivotProc;                 { remembers an element }
  Less     : LessFunc;                  { element < pivot, or pivot < element if PivotFirst }

{ Sorts the elements Left to Right.
  bug: the numbers are signed, so more than 32,767 elements stay as they are. }
procedure Sort(Left, Right : Integer);

implementation

procedure Sort(Left, Right : Integer);
var
  I, J : Integer;
begin
  I := Left;
  J := Right;
  SetPivot((Left + Right) shr 1);
  repeat
    while Less(I, False) do
      Inc(I);
    while Less(J, True) do
      Dec(J);
    if I <= J then begin
      Swap(I, J);
      Inc(I);
      Dec(J);
    end;
  until I > J;
  if Left < J then
    Sort(Left, J);
  if I < Right then
    Sort(I, Right);
end;

end.
