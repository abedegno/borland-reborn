{ TCTOUR.EXE: starts the guided tour of Turbo C++. It checks that the tour's files are there and
  that there is enough memory, and runs TCTOUR.OVL, which is the player of the tour. }
{$M 4096,0,0}           { no heap: the memory is for the player }
{$S-,I-}
program TcTour;

uses Dos;

const
  FileCount = 7;
  { these two are only here to be seen in the file }
  Version: string[5] = '0.01a';
  Copyright: string[49] = 'Copyright (c) 1990 by Borland International, Inc.';
  ParagraphsNeeded: Word = $5C80;       { 370 KB }
  Player: string[12] = 'TCTOUR.OVL';
  PlayerParameters: string[1] = '';
  { bug: TCTOUR1.CBT and TCTOUR3.CBT, which are on the disk too, are not looked for }
  Files: array [1..FileCount] of string[12] = (
    'TCTOUR.OVL',
    'TCTOUR0.CBT',
    'TCTOUR2.CBT',
    'TCTOUR_U.CBT',
    'TCTOUR_S.CBT',
    'TCTOUR_P.CBT',
    'TCTOUR_M.CBT');

{ match: the original has room for 4 bytes of variables here, and no code that uses them. What they were is
  not known. Turbo Pascal leaves such variables out, so the compilation with version 5.5, which gives the
  data (tools/build.py), has a statement that names them. }
var
  Unknown: LongInt;

{ shows a message and ends the program }
procedure Fail(Message: string);
begin
  WriteLn;
  WriteLn(Message);
  Halt(1);
end;

function NumberText(Number: LongInt): string;
var
  Text: string[6];
begin
  Str(Number, Text);
  NumberText := Text;
end;

function FileExists(Name: string): Boolean;
var
  Found: SearchRec;
begin
  FindFirst(Name, Archive, Found);
  FileExists := DosError = 0;
end;

procedure CheckFiles;
var
  I: Integer;
begin
  for I := 1 to FileCount do
    if not FileExists(Files[I]) then
      Fail('Cannot find system file (' + Files[I] + ')');
end;

procedure CheckMemory;
var
  Paragraphs: Word;
begin
  { asks DOS for 640 KB, which it never has; it answers with the size of the largest free block }
  inline(
    $B4/$48/                            { mov  ah, 48h           }
    $C7/$46/<Paragraphs/$00/$A0/        { mov  Paragraphs, A000h }
    $8B/$5E/<Paragraphs/                { mov  bx, Paragraphs    }
    $CD/$21/                            { int  21h               }
    $73/$03/                            { jnc  +3                }
    $89/$5E/<Paragraphs);               { mov  Paragraphs, bx    }
  if ParagraphsNeeded > Paragraphs then
    Fail('Not enough memory (' + NumberText(LongInt(Paragraphs) * 16) + ' avail)');
end;

procedure RunPlayer;
var
  ExitCode: Integer;
begin
  SwapVectors;
  Exec(Player, PlayerParameters);
  SwapVectors;
  if DosError <> 0 then Fail('Could not load ' + Player);
  ExitCode := DosExitCode;
  if ExitCode <> 0 then
    Fail('Abnormal program termination (' + NumberText(ExitCode) + ')');
end;

begin
{$IFDEF VER55}
  Unknown := 0;
{$ENDIF}
  CheckFiles;
  CheckMemory;
  RunPlayer;
end.
