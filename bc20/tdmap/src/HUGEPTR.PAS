{ HUGEPTR: pointers to blocks of more than 64 KB, and the memory after the heap }

{$A+,B-,D-,E-,F-,G-,I-,L-,N-,O-,R-,S-,V-,X-}

unit HugePtr;

interface

var
  HeapLeft : LongInt;           { bytes from HeapPtr to HeapTop }
  HeapTop  : Pointer;

{ the address as a number from 0 to 10FFEFh }
function PtrToLong(P : Pointer) : LongInt;

{ the pointer to that address with an offset below 16 }
function LongToPtr(L : LongInt) : Pointer;

{ the distance between two pointers }
function PtrDiff(P1, P2 : Pointer) : LongInt;

{ Mark and Release for blocks of GetHuge }
procedure MarkHuge(var P : Pointer);
procedure ReleaseHuge(P : Pointer);

{ a block of any size at the end of the heap; nil if there is not enough memory }
procedure GetHuge(var P : Pointer; Size : LongInt);

implementation

type
  SegOfs = record
    Ofst, Segm : Word;
  end;

{ bug: this is Turbo Pascal 5.5's rule for FreePtr, where an offset of 0 means 64 KB. Turbo Pascal
  6.0 has no FreePtr, and the offset of HeapEnd is always 0. So the result is 64 KB after the end
  of the program's memory. }
function EndOfHeap : Pointer;
begin
  if SegOfs(HeapEnd).Ofst = 0 then
    EndOfHeap := Ptr(SegOfs(HeapEnd).Segm + $1000, 0)
  else
    EndOfHeap := Ptr(SegOfs(HeapEnd).Ofst shr 4 + SegOfs(HeapEnd).Segm, 0);
end;

function PtrToLong(P : Pointer) : LongInt;
begin
  PtrToLong := LongInt(SegOfs(P).Segm) shl 4 + SegOfs(P).Ofst;
end;

function LongToPtr(L : LongInt) : Pointer;
begin
  LongToPtr := Ptr(L shr 4, L and $F);
end;

function PtrDiff(P1, P2 : Pointer) : LongInt;
begin
  PtrDiff := Abs(PtrToLong(P1) - PtrToLong(P2));
end;

procedure SetHeapLeft;
begin
  HeapLeft := PtrDiff(HeapTop, HeapPtr);
end;

procedure MarkHuge(var P : Pointer);
begin
  P := HeapPtr;
end;

procedure ReleaseHuge(P : Pointer);
begin
  HeapPtr := P;
  SetHeapLeft;
end;

procedure GetHuge(var P : Pointer; Size : LongInt);
begin
  if Size > HeapLeft then
    P := nil
  else begin
    P := HeapPtr;
    HeapPtr := LongToPtr(PtrToLong(HeapPtr) + Size);
    Dec(HeapLeft, Size);
  end;
end;

begin
  HeapTop := EndOfHeap;
  SetHeapLeft;
end.
