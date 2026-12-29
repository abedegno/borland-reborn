{ FASTWR: write to the screen's memory directly. The routines are in FASTWR.ASM. }

{$A+,B-,D-,E-,F-,I-,L-,N-,O-,R-,S-,V-}

unit FastWr;

interface

var
  BaseOfScreen   : Word;                { segment of the screen's memory }
  WaitForRetrace : Boolean;             { the adapter is a CGA, which can show snow }

{ Row and Col count from 1 }
procedure FastWrite(St : string; Row, Col, Attr : Word);

{ write without changing the attributes }
procedure PlainWrite(St : string; Row, Col : Word);

{ change the attributes of Number characters }
procedure ChangeAttribute(Number : Word; Row, Col, Attr : Word);

{ Length is in words }
procedure MoveFromScreen(var Source, Dest; Length : Word);
procedure MoveToScreen(var Source, Dest; Length : Word);

function EgaInstalled : Boolean;
function CurrentVideoMode : Byte;

implementation

{$L FASTWR}
procedure FastWrite(St : string; Row, Col, Attr : Word); external;
procedure PlainWrite(St : string; Row, Col : Word); external;
procedure ChangeAttribute(Number : Word; Row, Col, Attr : Word); external;
procedure MoveFromScreen(var Source, Dest; Length : Word); external;
procedure MoveToScreen(var Source, Dest; Length : Word); external;
function EgaInstalled : Boolean; external;
function CurrentVideoMode : Byte; external;

begin
  if CurrentVideoMode = 7 then
    BaseOfScreen := $B000
  else
    BaseOfScreen := $B800;
  WaitForRetrace := (BaseOfScreen = $B800) and not EgaInstalled;
end.
