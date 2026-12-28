{ TDDEV: show the device drivers in memory, their sizes and the interrupts that they hook }

{$A+,B-,D-,E-,F-,I+,L-,N-,O-,R-,S-,V-}
{$M 16384,0,655360}

program TDDEV;

uses
  Dos;

const
  Version    = '1.0';
  MaxDevices = 100;

type
  { the two words of a far pointer }
  SegOfs = record
    Ofst, Segm : Word;
  end;

  CharName = array[1..8] of Char;

  { the header at the start of every device driver }
  DeviceHeader = record
    NextOfs, NextSeg : Word;
    Attributes       : Word;           { bit 15 is set for a character device }
    StrategyOfs      : Word;
    InterruptOfs     : Word;
    Name             : CharName;       { of a block device: the number of units, in Name[1] }
  end;
  DeviceHeaderPtr = ^DeviceHeader;

  DeviceRec = record
    Start  : Pointer;
    Header : DeviceHeader;
  end;

  { an unopened file control block. After opening a device, DOS 2 keeps the address of the
    device's header in it. }
  FileControlBlock = record
    Drive     : Byte;
    Name      : CharName;
    Ext       : array[1..3] of Char;
    Block     : Word;
    RecSize   : Word;
    Size      : LongInt;
    Date      : Word;
    Time      : Word;
    Unknown   : Byte;
    DeviceOfs : Word;
    DeviceSeg : Word;
    Rest      : array[1..8] of Byte;
  end;

  { a table of open files }
  SftPtr = ^SftRec;
  SftRec = record
    Next : SftPtr;
  end;

  { DOS's list of lists, with the word before it }
  DosListPtr = ^DosListRec;
  DosListRec = record
    FirstMcb : Word;
    FirstDpb : Pointer;
    FirstSft : SftPtr;
  end;

  { a memory control block }
  McbPtr = ^McbRec;
  McbRec = record
    Id    : Char;
    Owner : Word;
    Size  : Word;
  end;

const
  Digits  : array[0..$F] of Char = '0123456789ABCDEF';
  Plural  : array[Boolean] of string[1] = ('', 's');
  NulName : CharName = 'NUL     ';

var
  Fcb         : FileControlBlock;
  Regs        : Registers;
  Device      : DeviceHeaderPtr;
  DeviceSeg   : Word;
  DeviceOfs   : Word;
  DeviceCount : Word;
  Devices     : array[1..MaxDevices] of DeviceRec;
  RawReport   : Boolean;
  Pivot       : DeviceRec;
  Temp        : DeviceRec;

procedure Abort(Msg : string);
begin
  WriteLn(Msg);
  Halt(1);
end;

function HexB(B : Byte) : string;
begin
  HexB[0] := #2;
  HexB[1] := Digits[B shr 4];
  HexB[2] := Digits[B and $F];
end;

function HexW(W : Word) : string;
begin
  HexW[0] := #4;
  HexW[1] := Digits[Hi(W) shr 4];
  HexW[2] := Digits[Hi(W) and $F];
  HexW[3] := Digits[Lo(W) shr 4];
  HexW[4] := Digits[Lo(W) and $F];
end;

function HexPtr(P : Pointer) : string;
begin
  HexPtr := HexW(SegOfs(P).Segm) + ':' + HexW(SegOfs(P).Ofst);
end;

{ the offset of the header of NUL in the segment. NUL is the first device driver, and it is
  in the data of DOS itself. }
function FindNulDevice(Segm : Word) : Word;
var
  O : Word;
begin
  for O := 0 to $FFFE do
    if (MemW[Segm:O] = $554E) and (Mem[Segm:O+2] = $4C) and     { 'NU', 'L' }
       (MemW[Segm:O-6] and $801F = $8004) then begin            { the attributes of NUL }
      FindNulDevice := O-10;
      Exit;
    end;
  Abort('Cannot find NUL device driver');
end;

{ the address as a number from 0 to 10FFEFh }
function Linear(P : Pointer) : LongInt;
begin
  Linear := LongInt(SegOfs(P).Segm) shl 4 + SegOfs(P).Ofst;
end;

function Below(X, Y : DeviceRec) : Boolean;
begin
  Below := Linear(X.Start) < Linear(Y.Start);
end;

{ sort Devices[L..R] by address }
procedure Sort(L, R : Word);
var
  I, J : Word;
begin
  I := L;
  J := R;
  Pivot := Devices[(L+R) shr 1];
  repeat
    while Below(Devices[I], Pivot) do
      Inc(I);
    while Below(Pivot, Devices[J]) do
      Dec(J);
    if I <= J then begin
      Temp := Devices[J];
      Devices[J] := Devices[I];
      Devices[I] := Temp;
      Inc(I);
      Dec(J);
    end;
  until I > J;
  if L < J then
    Sort(L, J);
  if I < R then
    Sort(I, R);
end;

procedure WriteHelp;
begin
  WriteLn;
  WriteLn('TDDEV produces a report showing the device drivers loaded into the system as');
  WriteLn('well as how much memory each uses, and what interrupt vectors are taken over.');
  WriteLn;
  WriteLn('TDDEV accepts the following command line syntax:');
  WriteLn;
  WriteLn('  TDDEV [Options]');
  WriteLn;
  WriteLn('Options may be preceded by either / or -. Valid options are as follows:');
  WriteLn('     /R     raw, unsorted report.');
  WriteLn('     /?     write help screen.');
  Halt(1);
end;

procedure GetOptions;
var
  Arg : string[127];
  I   : Integer;
begin
  RawReport := False;
  I := 1;
  while I <= ParamCount do begin
    Arg := ParamStr(I);
    if (Length(Arg) = 2) and ((Arg[1] = '/') or (Arg[1] = '-')) then
      case UpCase(Arg[2]) of
        'R' : RawReport := True;
        '?' : WriteHelp;
      end;
    Inc(I);
  end;
end;

function DeviceName(Header : DeviceHeader) : string;
var
  Units : string[3];
begin
  if Header.Attributes and $8000 <> 0 then
    DeviceName := Header.Name
  else begin
    Str(Ord(Header.Name[1]), Units);
    DeviceName := Units + ' Block Unit' + Plural[Header.Name[1] <> #1];
  end;
end;

{ Every header as it is, in the order of the chain.
  bug: the two entry points are in the segment of the header, but this writes DeviceSeg, the segment
  of NUL, for every driver. }
procedure WriteRaw;
var
  I : Word;
begin
  WriteLn;
  WriteLn(' Starting      Next             Strategy   Interrupt   Device');
  WriteLn(' Address     Hdr Addr   Attr   Entry Pnt   Entry Pnt   Name');
  WriteLn('---------   ---------   ----   ---------   ---------   --------');
  for I := 1 to DeviceCount do
    with Devices[I], Header do
      WriteLn(HexPtr(Start), '   ',
              HexW(NextSeg), ':', HexW(NextOfs), '   ',
              HexW(Attributes), '   ',
              HexW(DeviceSeg), ':', HexW(StrategyOfs), '   ',
              HexW(DeviceSeg), ':', HexW(InterruptOfs), '   ',
              DeviceName(Header));
end;

function DosList : DosListPtr;
var
  Regs : Registers;
begin
  with Regs do begin
    AH := $52;
    MsDos(Regs);
    Dec(BX, 2);
    DosList := Ptr(ES, BX);
  end;
end;

{ the program that owns the second block of memory, after the one with the device drivers:
  COMMAND.COM }
function FirstProgram(List : DosListPtr) : Pointer;
var
  Mcb : McbPtr;
begin
  Mcb := Ptr(List^.FirstMcb, 0);
  Mcb := Ptr(SegOfs(Mcb).Segm + Mcb^.Size + 1, 0);
  FirstProgram := Ptr(Mcb^.Owner, 0);
end;

{ bug: Vector is a number from 0 to 10FFEFh and not a pointer. The test for an IRET (CFh) at the
  address of the vector reads the right byte only in the first 64 KB of memory. }
procedure WriteDevice(Start : Pointer; Name : string; First, Last : LongInt; Vectors : Boolean);
var
  Size   : LongInt;
  Vector : LongInt;
  V      : Byte;
  Count  : Byte;
  Unused : LongInt;
begin
  Size := Last-First;
  Vectors := Vectors and (Size <> 0);
  Write(HexPtr(Start), '   ');
  if Size <> 0 then
    Write(Size:6)
  else
    Write('     -');
  if Vectors then
    while Length(Name) < 14 do
      Name := Name + ' ';
  Write('   ', Name);
  if Vectors then begin
    Count := 0;
    for V := 0 to $80 do begin
      Vector := Linear(Pointer(MemL[0:4*V]));
      if (Vector >= First) and (Vector < Last) and
         (Byte(Pointer(Vector)^) <> $CF) then begin
        if Count >= 12 then begin
          WriteLn;
          Write('                                   ');
          Count := 0;
        end;
        Inc(Count);
        Write(' ', HexB(V));
      end;
    end;
  end;
  WriteLn;
end;

{ bug: NUL is always found in segment 0, so its line starts at address 0. It counts the interrupt
  table and the BIOS data, and every vector that is 0000:0000. }
procedure WriteSorted;
var
  I           : Word;
  DriverStart : Pointer;
  Shell       : Pointer;
  List        : DosListPtr;
  Buffers     : Pointer;
  First, Last : LongInt;
  NulSeen     : Boolean;
begin
  List := DosList;
  DriverStart := Ptr(SegOfs(Devices[1].Start).Segm, 0);
  Buffers := List^.FirstSft^.Next;
  Shell := FirstProgram(List);

  WriteLn;
  WriteLn(' Address     Bytes   Name           Hooked vectors');
  WriteLn('---------   ------   -------------- --------------');
  NulSeen := False;
  for I := 1 to DeviceCount-1 do begin
    if NulSeen then begin
      First := Linear(Devices[I].Start);
      Last := Linear(Devices[I+1].Start);
    end
    else if DeviceName(Devices[I].Header) = NulName then begin
      NulSeen := True;
      First := Linear(DriverStart);
      Last := Linear(Devices[I+1].Start);
    end
    else begin
      First := 0;
      Last := 0;
    end;
    if Last > Linear(Buffers) then begin
      WriteLn('Detected device drivers patched in after CONFIG.SYS');
      Exit;
    end;
    with Devices[I] do
      WriteDevice(Start, DeviceName(Header), First, Last, True);
  end;
  with Devices[DeviceCount] do begin
    First := Linear(Start);
    Last := Linear(Buffers);
    WriteDevice(Start, DeviceName(Header), First, Last, True);
  end;
  First := Linear(Buffers);
  Last := Linear(Shell);
  WriteDevice(Buffers, 'DOS buffers', First, Last, False);
end;

begin
  WriteLn('TDDEV  Version ', Version, '  Copyright (c) 1990 Borland International');
  GetOptions;

  FillChar(Fcb, SizeOf(Fcb), 0);
  Fcb.Name := 'NUL     ';
  Fcb.Ext := '   ';
  Regs.AX := $0F00;
  Regs.DX := Ofs(Fcb);
  Regs.DS := Seg(Fcb);
  MsDos(Regs);
  if Regs.AL <> 0 then
    Abort('Error opening the NUL device');
  if Lo(DosVersion) > 2 then begin
    DeviceSeg := 0;
    DeviceOfs := FindNulDevice(DeviceSeg);
  end
  else begin
    DeviceOfs := Word(Pointer(@Fcb.DeviceOfs)^);
    DeviceSeg := Word(Pointer(@Fcb.DeviceSeg)^);
  end;

  Device := Ptr(DeviceSeg, DeviceOfs);
  DeviceCount := 0;
  while SegOfs(Device).Ofst <> $FFFF do begin
    if DeviceCount < MaxDevices then begin
      Inc(DeviceCount);
      with Devices[DeviceCount] do begin
        Start := Device;
        Header := Device^;
      end;
    end;
    with Device^ do
      Device := Ptr(NextSeg, NextOfs);
  end;

  if RawReport then
    WriteRaw
  else begin
    Sort(1, DeviceCount);
    WriteSorted;
  end;
end.
