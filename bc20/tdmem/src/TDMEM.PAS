{ TDMEM: show the programs in memory, their sizes and the interrupts that they hook, and what
  expanded and extended memory there is }

{$A+,B-,D-,E-,F-,I+,L-,N-,O-,R-,S-,V-}
{$M 16384,0,655360}

program TDMEM;

uses
  Dos;

const
  Version   = '1.0';
  MaxBlocks = 100;

  { a memory control block: its first byte, and the places of its other fields }
  McbMore  = $4D;               { 'M': more blocks follow }
  McbLast  = $5A;               { 'Z' }
  McbOwner = 1;
  McbSize  = 3;

  { places in a program segment prefix }
  PspFileTable   = $18;
  PspEnvironment = $2C;
  PspCommandTail = $80;         { a length byte, then the text }
  PspFiles = 20;                { entries in the file table }
  DosPsp = 8;                   { the owner of the blocks of DOS itself }

  { places in WATCH's memory, from its PSP }
  WatchListSize = $104;
  WatchList     = $220;

  dosVersionNumber = $30;       { functions of INT 21h }
  dosListOfLists   = $52;
  emsPageCount     = $42;       { functions of INT 67h: free pages in BX, all pages in DX }
  emsHandlePages   = $4D;       { the pages of every handle }
  EmsPageSize      = 16384;

type
  String4  = string[4];
  String64 = string[64];

  { the two words of a far pointer }
  SegOfs = record
    Ofst, Segm : Word;
  end;

  { a block of memory, or all blocks of one program }
  Block = record
    Id    : Byte;           { 'M', or 'Z' for the last one }
    Mcb   : Word;           { segment of the memory control block }
    Psp   : Word;           { the program that owns it }
    Len   : Word;           { size in paragraphs }
    PspLen : Word;          { size of the block that has the PSP in it }
    Env   : Word;           { segment of the program's environment }
    Count : Word;           { number of blocks }
  end;
  BlockIndex = 0..MaxBlocks;
  BlockArray = array[BlockIndex] of Block;

const
  HookedTitle  : string[15] = 'hooked vectors';
  ChainedTitle : string[15] = 'chained vectors';
  Digits       : array[0..$F] of Char = '0123456789ABCDEF';
  UnknownOption : string[24] = 'Unknown command option: ';

var
  Blocks       : BlockArray;
  WatchBlock   : BlockIndex;          { the block of WATCH, or 0 }
  BlockCount   : BlockIndex;
  ReportedMem  : Boolean;             { the heading for memory beyond 1 MB is written }
  Unused       : Boolean;             { set to False and never read }
  Verbose      : Boolean;
  Watched      : Boolean;             { WATCH is in memory }

procedure Abort(Msg : string);
begin
  WriteLn(Msg);
  Halt(1);
end;

function StUpcase(S : String64) : String64;
var
  I : Byte;
begin
  for I := 1 to Length(S) do
    S[I] := UpCase(S[I]);
  StUpcase := S;
end;

{ fill Blocks and BlockCount from DOS's chain of memory control blocks }
procedure FindBlocks;
var
  Mcb, Next         : Word;
  GotFirst, GotLast : Boolean;
  Id                : Byte;

  function FirstMcb : Word;
  var
    Regs : Registers;
  begin
    Regs.AH := dosListOfLists;
    MsDos(Regs);
    FirstMcb := MemW[Regs.ES:Regs.BX-2];
  end;

  procedure StoreBlock(var McbSeg, NextSeg : Word; var GotFirst, GotLast : Boolean);
  var
    NextId   : Byte;
    OwnerPsp : Word;
    Size     : Word;
  begin
    Size := MemW[McbSeg:McbSize];
    NextSeg := McbSeg+Size+1;
    OwnerPsp := MemW[McbSeg:McbOwner];
    NextId := Mem[NextSeg:0];
    if GotLast or (NextId = McbLast) or (NextId = McbMore) then begin
      BlockCount := Succ(BlockCount);
      GotFirst := True;
      with Blocks[BlockCount] do begin
        Id := Mem[McbSeg:0];
        Mcb := McbSeg;
        Psp := OwnerPsp;
        Env := MemW[OwnerPsp:PspEnvironment];
        Len := Size;
        PspLen := 0;
        Count := 1;
      end;
    end;
  end;

begin
  Mcb := FirstMcb;
  GotFirst := False;
  GotLast := False;
  BlockCount := 0;
  repeat
    Id := Mem[Mcb:0];
    if Id = McbMore then begin
      StoreBlock(Mcb, Next, GotFirst, GotLast);
      if GotFirst then
        Mcb := Next
      else
        Mcb := Mcb+1;
    end
    else if GotFirst and (Id = McbLast) then begin
      GotLast := True;
      StoreBlock(Mcb, Next, GotFirst, GotLast);
    end
    else
      Abort('corrupted allocation chain or program error');
  until GotLast;
end;

{ the last block of a program, other than this one, that has the text at the offset }
function FindProgram(Id : string; IdOfs : Word) : Integer;
var
  B     : BlockIndex;
  Found : Boolean;

  function HasId(Psp : Word; Id : string; IdOfs : Word) : Boolean;
  var
    S : string;
  begin
    S[0] := Id[0];
    Move(Mem[Psp:IdOfs], S[1], Length(Id));
    HasId := S = Id;
  end;

begin
  B := BlockCount;
  Found := False;
  repeat
    if Blocks[B].Psp = PrefixSeg then
      B := Pred(B)
    else if HasId(Blocks[B].Psp, Id, IdOfs) then
      Found := True
    else
      B := Pred(B);
  until (B < 1) or Found;
  Watched := Found;
  FindProgram := B;
end;

{ empty the string if it has characters that are not text }
procedure CheckText(var S : String64);
var
  I    : Byte;
  Text : Boolean;
begin
  Text := True;
  for I := 1 to Length(S) do
    if (S[I] <> #0) and ((S[I] < ' ') or (S[I] > '}')) then
      Text := False;
  if not Text then
    S := '';
end;

function DosMajor : Byte;
var
  Regs : Registers;
begin
  Regs.AH := dosVersionNumber;
  MsDos(Regs);
  DosMajor := Regs.AL;
end;

procedure ShowMemory;
const
  { VectorChange.Kind }
  vcTaken    = 0;           { the program took the vector }
  vcDisabled = 1;           { the program is disabled }
  vcProgram  = $FF;         { the entries of a program start here }

type
  CharArray = array[0..32767] of Char;
  CharArrayPtr = ^CharArray;

  { an entry of WATCH's list of vectors }
  VectorChange = record
    Vector : Byte;
    Kind   : Byte;          { vcTaken and others }
    Psp    : Word;          { for vcProgram }
    Rest   : array[1..4] of Byte;
  end;

var
  Owner       : String64;
  CommandLine : String64;
  B           : BlockIndex;
  Width       : Byte;
  DosVer      : Byte;
  ShellPsp    : Word;
  WatchPsp    : Word;
  Vectors     : array[Byte] of LongInt;
  LineCount   : BlockIndex;
  Lines       : BlockArray;

  function HexB(B : Byte) : String4;
  begin
    HexB := Digits[B shr 4] + Digits[B and $F];
  end;

  function HexW(W : Word) : String4;
  begin
    HexW := HexB(Hi(W)) + HexB(Lo(W));
  end;

  { the program's name, which DOS 3 writes after the environment }
  function NameFromEnv(Env : Word) : String64;
  var
    P    : CharArrayPtr;
    I    : Word;
    Name : String64;

    { the place of S in the array, or 0 }
    function Search(S : String64; var A : CharArray) : Word;
    var
      First  : Char;
      Part   : String64;
      I, Max : Word;
      Found  : Boolean;
    begin
      I := 0;
      Max := 32768-Length(S);
      Part[0] := S[0];
      if Length(S) > 0 then begin
        First := S[1];
        { bug: Found has no value yet when First is not in the array }
        repeat
          while (A[I] <> First) and (I <= Max) do
            I := I+1;
          if A[I] = First then begin
            Move(A[I], Part[1], Length(S));
            Found := Part = S;
            if not Found then
              I := I+1;
          end;
        until Found or (I > Max);
        if not Found then
          I := 0;
      end;
      Search := I;
    end;

    procedure StripPath(var Name : String64);
    var
      Slash, Colon, Last : Byte;
    begin
      Slash := Pos('\', Name);
      Colon := Pos(':', Name);
      if Slash+Colon = 0 then
        Exit;
      if Slash <> 0 then begin
        Last := Length(Name);
        while (Last > 0) and (Name[Last] <> '\') do
          Last := Pred(Last);
      end
      else
        Last := Colon;
      Delete(Name, 1, Last);
    end;

    procedure StripExtension(var Name : String64);
    var
      Dot : Byte;
    begin
      Dot := Pos('.', Name);
      if Dot <> 0 then
        Delete(Name, Dot, 64);
    end;

  begin
    P := Ptr(Env, 0);
    I := Search(#0#0, P^);
    if I = 0 then
      NameFromEnv := ''
    else begin
      Name := '';
      I := I+4;
      repeat
        Name := Name + P^[I];
        I := I+1;
      until (Length(Name) > 63) or (P^[I] = #0);
      CheckText(Name);
      if Name = '' then
        NameFromEnv := 'N/A'
      else begin
        StripPath(Name);
        StripExtension(Name);
        if Name = '' then
          Name := 'N/A';
        NameFromEnv := StUpcase(Name);
      end;
    end;
  end;

  procedure ReadVectors;
  var
    V          : Byte;
    Interrupts : array[Byte] of Pointer absolute 0:0;

    { the address as a number from 0 to 10FFEFh }
    function Linear(P : Pointer) : LongInt;
    begin
      Linear := LongInt(SegOfs(P).Segm) shl 4 + SegOfs(P).Ofst;
    end;

  begin
    for V := 0 to 255 do
      Vectors[V] := Linear(Interrupts[V]);
  end;

  { write the vectors of a program, from column Left up to column Right }
  procedure WriteVectors(Start, Stop, Left, Right : Word);

    { the vectors that point between the two segments
      bug: one that points at the first byte after the program counts too }
    procedure WriteHooked(Start, Stop, Left, Right : Word);
    var
      V           : Byte;
      First, Last : LongInt;
      Column      : Word;
    begin
      First := LongInt(Start) shl 4;
      Last := LongInt(Stop) shl 4;
      Column := Left;
      for V := 0 to 255 do
        if (Vectors[V] >= First) and (Vectors[V] <= Last) then begin
          if Column+3 > Right then begin
            WriteLn;
            Write('':Left-1);
            Column := Left;
          end;
          Write(HexB(V), ' ');
          Column := Column+3;
        end;
    end;

    { the vectors that WATCH saw the program take }
    procedure WriteChained(Start, Left, Right : Word);
    var
      P         : ^VectorChange;
      I         : Word;
      ListSize  : Word;
      Column    : Word;
      ThisOne   : Boolean;
    begin
      ListSize := MemW[WatchPsp:WatchListSize];
      Column := Left;
      ThisOne := False;
      I := 0;
      while I < ListSize do begin
        P := Ptr(WatchPsp, I+WatchList);
        with P^ do
          case Kind of
            vcProgram :
              ThisOne := Start = Psp;
            vcTaken :
              if ThisOne then begin
                if Column >= Right then begin
                  Write(^M^J, '':Left-1);
                  Column := Left;
                end;
                Write(HexB(Vector), ' ');
                Column := Column+3;
              end;
            vcDisabled :
              if ThisOne then begin
                Write('disabled');
                Exit;
              end;
          end;
        I := I+SizeOf(VectorChange);
      end;
    end;

  begin
    if Start <> Stop then
      if Watched then
        WriteChained(Start, Left, Right)
      else
        WriteHooked(Start, Stop, Left, Right);
  end;

  procedure SortBlocks(var Blocks : BlockArray; Count : BlockIndex);
  var
    I, J : BlockIndex;
    Temp : Block;
  begin
    for I := 1 to Pred(Count) do
      for J := Count downto Succ(I) do
        if Blocks[J].Psp < Blocks[Pred(J)].Psp then begin
          Temp := Blocks[J];
          Blocks[J] := Blocks[Pred(J)];
          Blocks[Pred(J)] := Temp;
        end;
  end;

  { one line for each program }
  procedure MergeBlocks(var Blocks : BlockArray; BlockCount : BlockIndex;
                        var Lines : BlockArray; var LineCount : BlockIndex);
  var
    LastPsp : Word;
    B       : BlockIndex;
  begin
    LineCount := 0;
    LastPsp := 0;
    for B := 1 to BlockCount do begin
      if Blocks[B].Psp <> LastPsp then begin
        LineCount := Succ(LineCount);
        Lines[LineCount] := Blocks[B];
        LastPsp := Blocks[B].Psp;
        if LastPsp = PrefixSeg then
          Lines[LineCount].Len := 0;
      end
      else
        with Lines[LineCount] do begin
          Count := Count+1;
          Len := Len+Blocks[B].Len;
        end;
      if Blocks[B].Mcb+1 = Blocks[B].Psp then
        Lines[LineCount].PspLen := Blocks[B].Len;
    end;
  end;

  { one line for each block }
  procedure CopyBlocks(var Blocks : BlockArray; BlockCount : BlockIndex;
                       var Lines : BlockArray; var LineCount : BlockIndex);
  var
    B : BlockIndex;
  begin
    for B := 1 to BlockCount do begin
      Lines[B] := Blocks[B];
      with Lines[B] do begin
        Count := 1;
        if (Mcb+1 = Psp) and (Psp <> 0) then
          PspLen := Len
        else
          PspLen := 0;
      end;
    end;
    LineCount := BlockCount;
  end;

  { the number of open files, without the standard ones }
  function OpenFiles(Psp : Word) : Word;
  var
    N, I   : Word;
    Handle : Byte;
  begin
    N := 0;
    if (Psp <> DosPsp) and (CommandLine <> 'N/A') then
      for I := 0 to PspFiles-1 do begin
        Handle := Mem[Psp:I+PspFileTable];
        if not (Handle in [0, 1, 2, $FF]) then
          N := N+1;
      end;
    OpenFiles := N;
  end;

  function GetCommandLine(Psp : Word) : String64;
  var
    S, Whole : String64;
  begin
    if Psp <> DosPsp then begin
      Move(Mem[Psp:PspCommandTail], S, SizeOf(S));
      if S[0] > #64 then
        S[0] := #64;
      Whole := S;
      CheckText(S);
      if Whole <> S then
        S := 'N/A'
      else
        while (Length(S) > 0) and (S[1] = ' ') do
          Delete(S, 1, 1);
    end
    else
      S := '';
    GetCommandLine := S;
  end;

  { an earlier line of the same program, or 0 }
  function EarlierLine(B : BlockIndex; Psp : Word) : BlockIndex;
  var
    I     : BlockIndex;
    Found : Boolean;
  begin
    Found := False;
    I := Pred(B);
    while (I > 0) and not Found do begin
      Found := Lines[I].Psp = Psp;
      if not Found then
        I := Pred(I);
    end;
    EarlierLine := I;
  end;

  procedure WriteTitle;
  begin
    Write('TDMEM  Version ', Version, '  Copyright (c) 1991 Borland International');
    if Verbose then begin
      WriteLn('  (verbose)');
      WriteLn;
      Write(' PSP  MCB files bytes owner    command line  ');
      if Watched then
        WriteLn(ChainedTitle)
      else
        WriteLn(HookedTitle);
      WriteLn('---- ---- ----- ----- -------- ------------- -----------------------------');
    end
    else begin
      WriteLn;
      WriteLn;
      Write(' PSP  blks bytes owner    command line        ');
      if Watched then
        WriteLn(ChainedTitle)
      else
        WriteLn(HookedTitle);
      WriteLn('----- ---- ----- -------- ------------------- ------------------------------');
    end;
  end;

begin
  WriteTitle;
  ShellPsp := Blocks[2].Psp;
  if Watched then
    WatchPsp := Blocks[WatchBlock].Psp
  else
    ReadVectors;
  if Verbose then
    CopyBlocks(Blocks, BlockCount, Lines, LineCount)
  else begin
    SortBlocks(Blocks, BlockCount);
    MergeBlocks(Blocks, BlockCount, Lines, LineCount);
  end;
  DosVer := DosMajor;

  for B := 1 to LineCount do
    with Lines[B] do begin
      if B = LineCount then
        CommandLine := ''
      else
        CommandLine := GetCommandLine(Psp);
      Write(HexW(Psp), ' ');
      if Verbose then
        Write(HexW(Mcb), '  ', OpenFiles(Psp):2, '  ')
      else
        Write(Count:3, '  ');
      Write(LongInt(Len) shl 4:6, ' ');

      if Psp = PrefixSeg then
        Owner := 'free'
      else if Psp = ShellPsp then
        Owner := 'command'
      else if Psp = Lines[1].Psp then
        Owner := 'config'
      else if DosVer >= 3 then begin
        if Verbose then begin
          if Mcb+1 = Env then
            Owner := NameFromEnv(Env)
          else if EarlierLine(B, Psp) <> 0 then
            Owner := NameFromEnv(Lines[EarlierLine(B, Psp)].Env)
          else
            Owner := 'N/A';
        end
        else if Count > 1 then
          Owner := NameFromEnv(Env)
        else
          Owner := 'N/A';
      end
      else
        Owner := 'N/A';
      while Length(Owner) < 9 do
        Owner := Owner + ' ';
      Write(Owner);

      if Verbose then
        Width := 13
      else
        Width := 19;
      if Length(CommandLine) > Width-3 then
        CommandLine := Copy(CommandLine, 1, Width-3) + '...'
      else
        while Length(CommandLine) < Width do
          CommandLine := CommandLine + ' ';
      Write(CommandLine, ' ');

      if Verbose then
        WriteVectors(Psp, Psp+PspLen, 46, 75)
      else if Psp <> PrefixSeg then
        WriteVectors(Psp, Psp+PspLen, 47, 75);
      WriteLn;
    end;
end;

procedure ShowExpanded;
type
  { how many pages of 16 KB each handle has }
  PageMap = array[0..255] of record
    Handle, Pages : Word;
  end;

const
  EmsInt = $67;

var
  Regs    : Registers;
  Handles : Word;
  Map     : ^PageMap;
  Total   : Word;

  function EmsInstalled : Boolean;
  var
    F : file;
  begin
    Assign(F, 'EMMXXXX0');
    {$I-}
    Reset(F);
    {$I+}
    if IOResult = 0 then begin
      EmsInstalled := True;
      Close(F);
    end
    else
      EmsInstalled := False;
  end;

  function FreePages(var Total : Word) : Word;
  begin
    Regs.AH := emsPageCount;
    Intr(EmsInt, Regs);
    if Regs.AH <> 0 then begin
      WriteLn('EMS device not responding');
      FreePages := 0;
    end
    else begin
      FreePages := Regs.BX;
      Total := Regs.DX;
    end;
  end;

  procedure GetPageMap(var Map : PageMap; var Handles : Word);
  begin
    Regs.AH := emsHandlePages;
    Regs.ES := Seg(Map);
    Regs.DI := Ofs(Map);
    Regs.BX := 0;
    Intr(EmsInt, Regs);
    if Regs.AH <> 0 then begin
      WriteLn('EMS device not responding');
      Handles := 0;
    end
    else
      Handles := Regs.BX;
  end;

  procedure WritePageMap(Map : PageMap; Handles : Word);
  var
    I : Word;
  begin
    ReportedMem := True;
    WriteLn('block   bytes   (Expanded Memory)');
    WriteLn('-----   ------');
    if Handles > 0 then
      for I := 0 to Handles-1 do
        if Map[I].Pages <> 0 then
          WriteLn(I:5, '  ', LongInt(Map[I].Pages)*EmsPageSize:7);
  end;

begin
  if EmsInstalled then begin
    WriteLn;
    GetMem(Map, 2048);
    GetPageMap(Map^, Handles);
    WritePageMap(Map^, Handles);
    WriteLn(' free  ', LongInt(FreePages(Total))*EmsPageSize:7);
    WriteLn('total  ', LongInt(Total)*EmsPageSize:7);
  end;
end;

{ whether the BIOS can tell the size of extended memory
  bug: with DOS 5 the answer is always no }
function IsAT : Boolean;
var
  Model : Byte absolute $FFFF:$E;
begin
  IsAT := False;
  case DosMajor of
    3..4 :
      case Model of
        $FC, $F8 : IsAT := True;          { AT, PS/2 model 80 }
      end;
  end;
end;

{ bytes of extended memory }
function ExtendedSize : LongInt;
inline(
  $B4/$88/              { mov ah,88h }
  $CD/$15/              { int 15h: KB of extended memory }
  $B9/>1024/            { mov cx,1024 }
  $F7/$E1);             { mul cx }

procedure ShowExtended;
var
  Size : LongInt;
begin
  if IsAT then
    Size := ExtendedSize
  else
    Size := 0;
  if Size <> 0 then begin
    if ReportedMem then
      WriteLn('                (Extended Memory)')
    else begin
      ReportedMem := True;
      WriteLn;
      WriteLn('block   bytes   (Extended Memory)');
      WriteLn('-----   ------');
    end;
    WriteLn('total  ', Size:7);
  end;
end;

procedure GetOptions;
var
  Arg : string;
  I   : Word;

  procedure WriteHelp;
  begin
    WriteLn('TDMEM  Version ', Version, '  Copyright (c) 1990 Borland International');
    WriteLn;
    WriteLn('TDMEM produces a report showing what memory resident programs are installed,');
    WriteLn('how much memory each uses, and what interrupt vectors are taken over.');
    WriteLn;
    WriteLn('TDMEM accepts the following command line syntax:');
    WriteLn;
    WriteLn('  TDMEM [Options]');
    WriteLn;
    WriteLn('Options may be preceded by either / or -. Valid options are as follows:');
    WriteLn('     /V     verbose report.');
    WriteLn('     /?     write this help screen.');
    Halt(1);
  end;

begin
  Verbose := False;
  Unused := False;
  ReportedMem := False;
  I := 1;
  while I <= ParamCount do begin
    Arg := ParamStr(I);
    if Arg[1] = '?' then
      WriteHelp
    else if (Arg[1] = '-') or (Arg[1] = '/') then
      case Length(Arg) of
        1 :
          Abort('Missing command option following ' + Arg);
        2 :
          case UpCase(Arg[2]) of
            '?' : WriteHelp;
            'V' : Verbose := True;
          else
            Abort(UnknownOption + Arg);
          end;
      else
        Abort(UnknownOption + Arg);
      end
    else
      Abort(UnknownOption + Arg);
    I := I+1;
  end;
end;

begin
  GetOptions;
  FindBlocks;
  WatchBlock := FindProgram('TSR WATCHER', PspCommandTail+1);
  ShowMemory;
  ShowExpanded;
  ShowExtended;
end.
