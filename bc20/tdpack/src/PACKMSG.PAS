{ PACKMSG: TDPACK's messages and its help }

{$A+,B-,D-,E-,F-,G-,I+,L-,N-,O-,R-,S+,V-,X-}

unit PackMsg;

interface

const
  Title           : string[72] =
    'TDPACK Version 2.5 Copyright (c) 1988, 1991 Borland International, Inc.';
  NotAnExe        : string[23] = 'is not a valid EXE file';
  NoDebugInfo     : string[45] = 'does not contain Turbo Debugger debug records';
  VersionMismatch : string[16] = 'Version mismatch';
  ReadError       : string[23] = 'Error reading from file';
  WriteError      : string[21] = 'Error writing to file';
  SeekError       : string[34] = 'Seek error while reading from file';
  MayBeCorrupt    : string[37] = ^M^J'Warning: Output file may be corrupt';
  NoNames         : string[50] = 'No symbol names found. Debug header may be corrupt';
  NotFound        : string[9]  = 'not found';
  NothingToPack   : string[19] = 'No packing required';
  TooComplex      : string[44] = 'Stack overflow while evaluating complex type';
  Unpackable      : string[40] = 'Symbol table contains unpackable types';     { not used }

{ writes the help and ends the program }
procedure WriteHelp;

implementation

procedure WriteHelp;
begin
  WriteLn(^M^J'Syntax: TDPACK FileName'^M^J);
  WriteLn('TDPACK compresses the symbol information used by Turbo Debugger.'^M^J);
  WriteLn('  FileName specifies an .EXE or .TDS file containing the symbol');
  WriteLn('  information required by Turbo Debugger. If no extension is');
  WriteLn('  specified as part of FileName, TDPACK will look for');
  WriteLn('  FileName.EXE and FileName.TDS, in that order. If an extension');
  WriteLn('  of COM is specified, TDPACK will look for the corresponding TDS');
  WriteLn('  file.');
  WriteLn(^M^J'Examples:'^M^J);
  WriteLn('  TDPACK myprog');
  WriteLn('  TDPACK myprog.exe');
  WriteLn('  TDPACK myprog.tds');
  WriteLn('  TDPACK myprog.com');
  Halt(0);
end;

end.
