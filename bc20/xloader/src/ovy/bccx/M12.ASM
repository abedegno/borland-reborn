	.286p
	locals
C0E080	group	Y0E080
C0E0B0	group	Y0E0B0
C0E0F0	group	Y0E0F0
C0E120	group	Y0E120
C0E1B0	group	Y0E1B0
C0E220	group	Y0E220
C0E250	group	Y0E250
C0E290	group	Y0E290
C13F40	group	Y13F40
C170F0	group	Y170F0
C17100	group	Y17100

Y0E080	segment byte public 'CODE'
	assume	cs:C0E080
	db	0	;@0E080
ADD_JUMP_ASM:	int	3Fh	;@0E081
	dw	81h	;@0E083
	db	0
DEFINE_LABEL_ASM:	int	3Fh	;@0E086
	dw	72h	;@0E088
	db	0
EMIT_SWITCH_TABLE_LOAD_ASM:	int	3Fh	;@0E08B
	dw	4EDh	;@0E08D
	db	0
EMIT_ASM_HEADER_FAR:	int	3Fh	;@0E090
	dw	270h	;@0E092
	db	0
EMIT_PUSH_RETURN_ADDRESS_ASM:	int	3Fh	;@0E095
	dw	602h	;@0E097
	db	0
EMIT_THIS_ADJUST_THUNK_ASM:	int	3Fh	;@0E09A
	dw	96h	;@0E09C
	db	0
	int	3Fh	;@0E09F
	dw	61Eh	;@0E0A1
	db	0
	db	0Ch dup (0)	;@0E0A4
Y0E080	ends

Y0E0B0	segment byte public 'CODE'
	assume	cs:C0E0B0
	db	0CDh, 3Fh, 0, 0, 0C0h, 0Bh, 6, 0, 3Eh, 6, 7Ch, 0, 0Dh, 0, 0, 0	;@0E0B0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
EMIT_PROC_ENDP:	int	3Fh	;@0E0D0
	dw	341h	;@0E0D2
	db	0
EMIT_SIGNED_DECIMAL:	int	3Fh	;@0E0D5
	dw	5E3h	;@0E0D7
	db	0
ALIGN_ASM_DATA_EVEN:	int	3Fh	;@0E0DA
	dw	1B9h	;@0E0DC
	db	0
EMIT_DB_DATA:	int	3Fh	;@0E0DF
	dw	1E2h	;@0E0E1
	db	0
EMIT_DECIMAL:	int	3Fh	;@0E0E4
	dw	608h	;@0E0E6
	db	0
EMIT_PROC_OR_LABEL:	int	3Fh	;@0E0E9
	dw	24Ah	;@0E0EB
	db	0
EMIT_PROC_BEGIN:	int	3Fh	;@0E0EE
Y0E0B0	ends

Y0E0F0	segment byte public 'CODE'
	assume	cs:C0E0F0
	db	0, 0, 0	;@0E0F0
EMIT_LOCAL_LABEL:	int	3Fh	;@0E0F3
	dw	46Eh	;@0E0F5
	db	0
ADD_JUMP_18_NEXT_FRAGMENT:	int	3Fh	;@0E0F8
	dw	4A3h	;@0E0FA
	db	0
	int	3Fh	;@0E0FD
	dw	358h	;@0E0FF
	db	0
	int	3Fh	;@0E102
	dw	12Dh	;@0E104
	db	0
	int	3Fh	;@0E107
	dw	3E3h	;@0E109
	db	0
EMIT_ASM_LINE_MARK:	int	3Fh	;@0E10C
	dw	4CAh	;@0E10E
	db	0
	db	0Fh dup (0)	;@0E111
Y0E0F0	ends

Y0E120	segment byte public 'CODE'
	assume	cs:C0E120
	db	0CDh, 3Fh, 0, 0, 90h, 12h, 6, 0, 0C7h, 7, 62h, 0, 2, 0, 0, 0, 0	;@0E120
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
CHECK_EMIT_ARGUMENTS:	int	3Fh	;@0E140
	dw	73Dh	;@0E142
	db	0
GENERATE_INTRINSIC_CALL_STUB:	int	3Fh	;@0E145
	dw	0F2h	;@0E147
	db	0
	db	0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0C0h, 1Ah, 6, 0, 0C0h, 2, 28h	;@0E14A
	db	0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
EMIT_SEGMENT_PREFIX:	int	3Fh	;@0E170
	dw	1F0h	;@0E172
	db	0
ASM_COLON_LABEL_STUB:	int	3Fh	;@0E175
	dw	15Eh	;@0E177
	db	0
ASM_FLUSH_KIND2_STUB:	int	3Fh	;@0E17A
	dw	1E7h	;@0E17C
	db	0
EMIT_ASM_BYTE:	int	3Fh	;@0E17F
	dw	167h	;@0E181
	db	0
EMIT_ASM_FIXUP_OPERAND:	int	3Fh	;@0E184
	dw	192h	;@0E186
	db	0
	int	3Fh	;@0E189
	dw	0	;@0E18B
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@0E18E
	db	0, 0, 0, 0, 0, 6Ah, 8Eh, 0, 0, 0, 0, 0, 0
Y0E120	ends

Y0E1B0	segment byte public 'CODE'
	assume	cs:C0E1B0
	db	'Borland C++  Version 2.0 Copyright (c) 1991 Borlan', 'd International'	;@0E1B0
	db	0Dh, 0Ah, 0, 0Dh, 0Ah, 9, 'Available memory %ld', 0Dh, 0Ah, 0
	db	'Syntax is: BCC [ o'
Y0E1B0	ends

Y0E220	segment byte public 'CODE'
	assume	cs:C0E220
	db	'ptions ] file[s]     * = default; -x- = turn swi'	;@0E220
Y0E220	ends

Y0E250	segment byte public 'CODE'
	assume	cs:C0E250
	db	'tch x off', 0Dh, 0Ah, '  -1      80186/286 Instructions    -2      80286 '	;@0E250
	db	'Pro'
Y0E250	ends

Y0E290	segment byte public 'CODE'
	assume	cs:C0E290
	db	'tected Mode Inst.', 0Dh, 0Ah, '  -Ax     Disable extensions        -B      Compil'	;@0E290
	db	'e via assembly', 0Dh, 0Ah, '  -C      Allow nested comments     -Dxxx   Define'
	db	' macro', 0Dh, 0Ah, '  -Exxx   Alternate Assembler name  -G      Genera'
	db	'te for speed', 0Dh, 0Ah, '  -Hxxx   Use pre-compiled headers  -Ixxx   Includ'
	db	'e files directory', 0Dh, 0Ah, '  -K      Default char is unsigned  -Lxxx   Librar'
	db	'ies directory', 0Dh, 0Ah, '  -M      Generate link map         -N      Check '
	db	'stack overflow', 0Dh, 0Ah, '  -O      Optimize jumps            -P      Force '
	db	'C++ compile', 0Dh, 0Ah, '  -Qxxx   Memory usage control      -S      Produc'
	db	'e assembly output', 0Dh, 0Ah, '  -Txxx   Set assembler option      -Uxxx   Undefi'
	db	'ne macro', 0Dh, 0Ah, '  -Vx     Virtual table control     -Wxxx   Create'
	db	' Windows application', 0Dh, 0Ah, '  -X      Suppress autodep. output  -Yx     Overla'
	db	'y control', 0Dh, 0Ah, '  -Z      Optimize register usage   -a      Genera'
	db	'te word alignment', 0Dh, 0Ah, '  -b    * Treat enums as integers   -c      Compil'
	db	'e only', 0Dh, 0Ah, '  -d      Merge duplicate strings   -exxx   Execut'
	db	'able file name', 0Dh, 0Ah, '  -fxx    Floating point options    -gN     Stop a'
	db	'fter N warnings', 0Dh, 0Ah, '  -iN     Max. identifier length    -jN     Stop a'
	db	'fter N errors', 0Dh, 0Ah, '  -k      Standard stack frame      -lx     Set li'
	db	'nker option', 0Dh, 0Ah, '  -mx     Set Memory Model          -nxxx   Output'
	db	' file directory', 0Dh, 0Ah, '  -oxxx   Object file name          -p      Pascal'
	db	' calls', 0Dh, 0Ah, '  -r    * Register variables        -u    * Unders'
	db	'cores on externs', 0Dh, 0Ah, '  -v      Source level debugging    -wxxx   Warnin'
	db	'g control', 0Dh, 0Ah, '  -y      Produce line number info  -zxxx   Set se'
	db	'gment names', 0, '.asm', 0, '.obj', 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, '$*$*$*', 0, 1, 0, 6, 'YOM', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0BFh, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 1, 0, 0, 0, 0, 0, 0, 'friend', 0, 'virtual', 0, 'C++', 0, 43h
	db	0, 0, 0, 0, 0, 0, 0, 0, 'pointer', 0, 'static variables', 0, 'friend'
	db	0, 'virtual', 0, 'Goto', 0, 49h, 66h, 0, 'Switch', 0, 'While'
	db	0, 'Do-while', 0, 'For', 0, 4, 4, 4, 4, 4, 4, 4, 4, 2, 0, 2, 0
	db	0, 0, 0, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 8, 8, 8, 8
	db	8, 8, 0, 0, 0, 0, 8, 8, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 4, 0, 0
	db	1, 0, 4, 4, 0, 0, 0, 0, 0, 1, 1, 1, 0, 1, 0, 0, 1, 1, 5, 0, 4
	db	0, 2, 50h, 1Dh, 0, 18h, 10h, 1Ch, 0, 18h, 0, 7, 0, 2, 0, 3, 0
	db	14h, 40h, 19h, 0, 0, 0, 1Ch, 0, 1Ch, 0, 1Ch, 0, 1Ch, 0, 1Ch, 0
	db	1Ch, 0, 1Ch, 0, 1Ch, 0, 1Ch, 0, 1Ch, 0, 1Ch, 40h, 1Dh, 40h, 1Dh
	db	50h, 1Dh, 0, 1Ch, 0, 1Ch, 50h, 1Dh, 0, 1Ch, 0, 1Ch, 0, 1Ch, 0
	db	1Ch, 0, 18h, 0, 1Bh, 0, 1Ch, 0, 1Ch, 0, 1Ch, 0, 1Ch, 0, 1Ch, 0
	db	1Ch, 0, 1Ch, 0, 1Ch, 40h, 1Dh, 60h, 1Dh, 40h, 19h, 40h, 1Dh, 40h
	db	1Dh, 0, 18h, 0, 1Ch, 58h, 19h, 40h, 19h, 40h, 19h, 40h, 19h, 9
	db	12h, 9, 12h, 9, 12h, 9, 12h, 9, 12h, 0Eh, 1Ah, 0Eh, 1Ah, 0Eh, 1Ah
	db	0Eh, 1Ah, 0Eh, 1Ah, 0Eh, 1Ah, 0Eh, 1Ah, 0Eh, 1Ah, 0Ah, 1Ah, 0Ah
	db	1Ah, 0Ah, 1Ah, 0Eh, 1Ah, 10h, 30h, 10h, 30h, 10h, 30h, 0, 30h
	db	0Ah, 1Ah, 0Ah, 1Ah, 10h, 30h, 10h, 30h, 10h, 30h, 10h, 30h, 10h
	db	30h, 10h, 30h, 10h, 30h, 10h, 30h, 10h, 30h, 10h, 30h, 10h, 30h
	db	80h, 3, 80h, 3, 0, 3, 0, 3, 80h, 3, 80h, 3, 80h, 3, 80h, 3, 0
	db	7, 0, 3, 0, 3, 0, 3, 0, 1, 0, 0, 40h, 19h, 0, 4, 40h, 19h, 0Ah
	db	1Ah, 40h, 1Dh, 9, 12h, 9, 12h, 40h, 1Dh, 50h, 19h, 9, 12h, 20h
	db	0, 20h, 0, 20h, 0, 40h, 19h, 9, 12h, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	'att', 1, 'bbf', 0, 'bdf', 1, 'bei', 1, 'scp', 1, 'lin', 1, 'lvc'
	db	1, 'lvc', 1, 'lvc', 1, 'lvc', 1, 'ret', 1, 'nci', 1, 'inl', 1
	db	'obi', 1, 'ofp', 1, 'ovl', 1, 'pin', 0, 'omf', 1, 'pad', 0, 'dcl'
	db	1, 'amb', 0, 'amp', 0, 'par', 1, 'asc', 1, 'asm', 0, 'bgt', 1
	db	'pro', 0, 'pro', 0, 'cln', 0, 'cpt', 1, 'def', 0, 'rng', 1, 'dup'
	db	1, 'pia', 1, 'rvl', 1, 'sig', 0, 'nod', 0, 'eff', 1, 'aus', 1
	db	'ill', 1, 'sus', 1, 'rch', 1, 'rpt', 1, 'stv', 0, 'vrt', 1, 'big'
	db	1, 'ucp', 0, 'use', 0, 'zdi', 1, 'bcs', 1, 'stu', 1, 'ext', 1
	db	'bfs', 1, 'dpu', 1, 'fdt', 1, 'eas', 1, 'hid', 1, 'ncf', 1, 'ncf'
	db	1, 'ias', 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 80h, 0FFh, 3Fh, 0, 0, 0, 0, 0, 0, 0, 80h, 0FFh, 0BFh
	db	1, 21h, 1, 21h, 1, 21h, 1, 21h, 2, 2, 2, 0, 0Ch, 18h, 0Ch, 0Ch
	db	0, 0, 40h, 40h, 1, 0, 0, 82h, 0, 0, 0, 1, 0, 0, 0, 2, 0, 0, 0
	db	3, 0, 0, 0, 4, 0, 0, 0, 5, 0, 0, 0, 6, 0, 0, 0, 7, 0, 0, 0, 8
	db	0, 0, 0, 9, 0, 0, 0, 0Bh, 0, 0, 0, 0Ch, 0, 0, 0, 0Dh, 0, 0, 0
	db	0Eh, 0, 0, 0, 0Fh, 0, 0, 0, 10h, 0, 0, 0, 11h, 0, 0, 0, 12h, 0
	db	0, 0, 13h, 0, 0, 0, 14h, 0, 0, 0, 15h, 0, 0, 0, 16h, 0, 0, 0, 17h
	db	0, 0, 0, 18h, 0, 0, 0, 19h, 0, 0, 0, 1Ah, 0, 0, 0, 1Bh, 0, 0, 0
	db	1Ch, 0, 0, 0, 1Dh, 0, 0, 0, 1Eh, 0, 0, 0, 1Fh, 0, 0, 0, 20h, 0
	db	0, 0, 21h, 0, 0, 0, 22h, 0, 0, 0, 23h, 0, 0, 0, 24h, 0, 0, 0, 25h
	db	0, 0, 0, 26h, 0, 0, 0, 27h, 0, 0, 0, 28h, 0, 0, 0, 29h, 0, 0, 0
	db	2Ah, 0, 0, 0, 2Bh, 0, 0, 0, 2Ch, 0, 0, 0, 2Dh, 0, 0, 0, 2Eh, 0
	db	0, 0, 2Fh, 0, 0, 0, 30h, 0, 0, 0, 35h, 0, 0, 0, 36h, 0, 0, 0, 37h
	db	0, 0, 0, 38h, 0, 0, 0, 39h, 0, 0, 0, 3Ah, 0, 0, 0, 3Bh, 0, 0, 0
	db	3Ch, 0, 0, 0, 3Dh, 0, 0, 0, 3Eh, 0, 0, 0, 3Fh, 0, 0, 0, 40h, 0
	db	0, 0, 41h, 0, 0, 0, 42h, 0, 0, 0, 43h, 0, 0, 0, 44h, 0, 0, 0, 45h
	db	0, 0, 0, 46h, 0, 0, 0, 47h, 0, 0, 0, 48h, 0, 0, 0, 49h, 0, 0, 0
	db	4Ah, 0, 0, 0, 4Bh, 0, 0, 0, 4Ch, 0, 0, 0, 4Dh, 0, 0, 0, 4Eh, 0
	db	0, 0, 4Fh, 0, 0, 0, 50h, 0, 0, 0, 51h, 0, 0, 0, 52h, 0, 0, 0, 53h
	db	0, 0, 0, 54h, 0, 0, 0, 55h, 0, 0, 0, 56h, 0, 0, 0, 58h, 0, 0, 0
	db	59h, 0, 0, 0, 5Ah, 0, 0, 0, 5Bh, 0, 0, 0, 5Ch, 0, 0, 0, 5Dh, 0
	db	0, 0, 5Eh, 0, 0, 0, 5Fh, 0, 0, 0, 60h, 0, 0, 0, 61h, 0, 0, 0, 62h
	db	0, 0, 0, 63h, 0, 0, 0, 64h, 0, 0, 0, 65h, 0, 0, 0, 66h, 0, 0, 0
	db	67h, 0, 0, 0, 68h, 0, 0, 0, 69h, 0, 0, 0, 6Ah, 0, 0, 0, 6Bh, 0
	db	0, 0, 6Ch, 0, 0, 0, 6Dh, 0, 0, 0, 6Eh, 0, 0, 0, 6Fh, 0, 0, 0, 70h
	db	0, 0, 0, 71h, 0, 0, 0, 72h, 0, 0, 0, 73h, 0, 0B4h, 0Bh, 87h, 0Bh
	db	0, 2, 8, 4, 0Ah, 4, 0Ah, 6, 0Ch, 0Eh, 0Fh, 10h, 1, 3Fh, 0Ch, 49h
	db	0Ch, 4Eh, 0Ch, 5Ch, 0Ch, 62h, 0Ch, 71h, 0Ch, 75h, 0Ch, 82h, 0Ch
	db	87h, 0Ch, 95h, 0Ch, 9Bh, 0Ch, 0A2h, 0Ch, 0AEh, 0Ch, 0B3h, 0Ch
	db	0B8h, 0Ch, 0BDh, 0Ch, 0C1h, 0Ch, 0C6h, 0Ch, 0CEh, 0Ch, 0E2h, 0Ch
	db	0EAh, 0Ch, 0F1h, 0Ch, 82h, '123111', 9, 16h, 17h, 18h, 19h, 1Ah
	db	1Eh, 1Fh, 1Bh, 1Ch, 1Dh, 0Bh, 0Ch, 0Dh, 0Eh, 0Fh, 10h, 14h, 15h
	db	11h, 12h, 13h, 24h, 25h, 27h, '&)(', 82h, 82h, ' !#"', 82h, 8
	db	82h, 82h, 82h, 17h, 2Bh, 2Ah, 18h, 1Bh, 82h, 82h, 82h, 82h, 82h
	db	82h, 82h, 3, '/d0f-.l', 1Bh, 'i,k', 82h, 5, 82h, 16h, 'undefined'
	db	0, 'char', 0, 'unsigned char', 0, 'short', 0, 'unsigned short'
	db	0, 'int', 0, 'unsigned int', 0, 'long', 0, 'unsigned long', 0
	db	'float', 0, 'double', 0, 'long double', 0, 'void', 0, 'near', 0
	db	'_seg', 0, 'far', 0, 'huge', 0, 'array [', 0, 'function returning'
	db	9, 0, 'struct ', 0, 'union ', 0, 'enum ', 0, '__emit__', 0, 73h
	db	40h, 0, 'main', 0, '_setargv__', 0, '__setargv__', 0, '_setenvp__'
	db	0, '__setenvp__', 0, 'new', 0, '_vector_new_', 0, '_vector_vnew_'
	db	0, 'delete', 0, '_vector_delete_', 0, '_vector_apply_', 0, '_vector_vapply_'
	db	0, '_fpure_error_', 0, '_npure_error_', 0, 'far_func', 0, 'near_func'
	db	0, 'delta', 0, 'vindex', 0, 'offset', 0, 'pad', 0, 0, 0, '_STCON_'
	db	0, '_STDES_', 0, '$vsf', 0, '$vsn', 0, 4Ah, 0Eh, 87h, 0Bh, 4Ch
	db	0Eh, 87h, 0Bh, 4Fh, 0Eh, 87h, 0Bh, 52h, 0Eh, 87h, 0Bh, 54h, 0Eh
	db	87h, 0Bh, 57h, 0Eh, 87h, 0Bh, 59h, 0Eh, 87h, 0Bh, 5Ch, 0Eh, 87h
	db	0Bh, 5Eh, 0Eh, 87h, 0Bh, 61h, 0Eh, 87h, 0Bh, 63h, 0Eh, 87h, 0Bh
	db	65h, 0Eh, 87h, 0Bh, 67h, 0Eh, 87h, 0Bh, 4Ah, 0Eh, 87h, 0Bh, 69h
	db	0Eh, 87h, 0Bh, 4Ah, 0Eh, 87h, 0Bh, 6Ch, 0Eh, 87h, 0Bh, 4Ah, 0Eh
	db	87h, 0Bh, 4Ah, 0Eh, 87h, 0Bh, 4Ah, 0Eh, 87h, 0Bh, 4Ah, 0Eh, 87h
	db	0Bh, 4Ah, 0Eh, 87h, 0Bh, 6Fh, 0Eh, 87h, 0Bh, 3Fh, 0, 7Ah, 63h
	db	0, 75h, 63h, 0, 73h, 0, 75h, 73h, 0, 69h, 0, 75h, 69h, 0, 6Ch
	db	0, 75h, 6Ch, 0, 66h, 0, 64h, 0, 67h, 0, 76h, 0, 75h, 72h, 0, 75h
	db	70h, 0, '0123456789abcdefghijklmnopqrstuvwxyz', 0, 'add', 0, 'sub'
	db	0, 'mul', 0, 'div', 0, 'mod', 0, 'xor', 0, 'and', 0, 'cmp', 0
	db	'asg', 0, 'lss', 0, 'gtr', 0, 'rplu', 0, 'rmin', 0, 'rmul', 0
	db	'rdiv', 0, 'rmod', 0, 'rxor', 0, 'rand', 0, 'ror', 0, 'lsh', 0
	db	'rsh', 0, 'rlsh', 0, 'rrsh', 0, 'eql', 0, 'neq', 0, 'leq', 0, 'geq'
	db	0, 'land', 0, 'lor', 0, 'call', 0, 'subs', 0, 'new', 0, 'dele'
	db	0, 'arow', 0, 'coma', 0, 'arwm', 0, 'ind', 0, 'adr', 0, 'not'
	db	0, 'inc', 0, 'dec', 0, 'ctr', 0, 'dtr', 0, 'zyxwvutsrqponmlkjihgfedcba0123456789ABCDEFGHIJKLMN'
	db	'OPQRSTUVWXYZ_', 0, 'local destructors', 0, 'Array bounds', 0
	db	0, 'a member function', 0, 'friend', 0, 'virtual', 0, 'Operator []'
	db	0, 'Operator', 9, 5Bh, 5Dh, 0, 0, 'reference', 0, 0, 0, 'static'
	db	0, 0, 20h, 0, 3Fh, 7, 20h, 0, 5Fh, 7, 43h, 0, 5Fh, 7, 34h, 0, 5Fh
	db	7, 25h, 0, 5Fh, 7, 25h, 0, 3Fh, 7, 48h, 0, 0AFh, 3, 3Eh, 0, 5Fh
	db	7, 2Fh, 0, 9Fh, 5, 75h, 0, 0AFh, 3, 70h, 0, 0AFh, 3, 3Eh, 0, 0BFh
	db	7, 2Ah, 0, 8Fh, 5, 2Ah, 0, 3Fh, 4, 20h, 0, 1Fh, 5, 2Ah, 0, 5Fh
	db	7, 25h, 0, 1Fh, 5, 20h, 0, 2Fh, 7, 20h, 0, 0AFh, 3, 7Ah, 0, 0AFh
	db	3, 61h, 0, 0AFh, 3, 25h, 0, 8Fh, 5, 6Bh, 0, 0AFh, 3, 43h, 0, 0AFh
	db	3, 2Ah, 0, 0BFh, 7, 25h, 0, 0BFh, 7, 20h, 0, 0BFh, 7, 2Ah, 0, 0AFh
	db	3, 2Ah, 0, 3Fh, 7, 20h, 0, 4Fh, 7, 20h, 0, 9Fh, 5, 25h, 0, 9Fh
	db	5, 39h, 0, 5Fh, 7, 2Fh, 0, 5Fh, 7, 34h, 0, 0AFh, 3, 52h, 0, 0AFh
	db	3, 66h, 0, 0AFh, 3, 7Fh, 0, 0AFh, 3, 2Fh, 0, 0AFh, 3, 84h, 0, 0AFh
	db	3, 3Eh, 0, 0AFh, 3, 89h, 0, 0AFh, 3, 25h, 0, 0AFh, 3, 98h, 0, 0AFh
	db	3, 57h, 0, 0AFh, 3, 39h, 0, 0AFh, 3, 93h, 0, 0AFh, 3, 8Eh, 0, 0AFh
	db	3, 5Ch, 0, 0AFh, 3, 3Ah, 0, '*** %d errors in Compile ***', 0Ah
	db	0, 'Fatal', 0, ' in function %s', 0, 'Warning', 0, 'Error', 0
	db	0, 0, ' %s', 0, ' %ld', 0, 3Ah, 20h, 0, 0Ah, 0, 0, 0, 0, 0, 2Ah
	db	11h, 87h, 0Bh, 30h, 11h, 87h, 0Bh, 36h, 11h, 87h, 0Bh, 3Ch, 11h
	db	87h, 0Bh, ' _es ', 0, ' _cs ', 0, ' _ss ', 0, ' _ds ', 0, 'void'
	db	0, '...', 0, 'const ', 0, 'volatile ', 0, 'enum ', 0, 'enum', 0
	db	' far ', 0, ' near ', 0, 3Ah, 3Ah, 0, ' pascal', 0, 2Ah, 29h, 0
	db	' const ', 0, ' volatile ', 0, 'struct', 0, 'union', 0, 'operator '
	db	0, 28h, 29h, 0, ' const', 0, ' volatile', 0, 'operator=', 0, 'an integral type'
	db	0, 'a pointer type', 0, 'a scalar type', 0, 'an arithmetic type'
	db	0, 'a simple type', 0, 'C++', 0, 43h, 0, 'Pascal', 0, 'type conversion'
	db	0, 7Eh, 4, 78h, 6, 'x~~~(~~&&&&&&&&&&&', 12h, 12h, 10h, 10h, 10h
	db	1Ah, 1Eh, 1Ch, 14h, 14h, '$*" ', 18h, 18h, 16h, 16h, 16h, 16h
	db	7Eh, 7Eh, 0Ah, 0Ah, 0Ah, 6, 6, '~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~'
	db	0Ah, 0Eh, 7Eh, 0Eh, 7Eh, 7Eh, 0Ah, 7Eh, 7Eh, 0Ah, '~~~~~~~~~~~~~~~~~~~~~~'
	db	7Fh, 7Ch, 1, 7Ah, 1, 7Fh, 7Fh, 7Fh, 28h, 7Fh, 7Fh, 27h, 27h, 27h
	db	27h, 27h, 27h, 27h, 27h, 27h, 27h, 27h, 12h, 12h, 10h, 10h, 10h
	db	1Ah, 1Eh, 1Ch, 14h, 14h, '+*" ', 18h, 18h, 16h, 16h, 16h, 16h
	db	0Bh, 0Bh, 0Bh, 0Bh, 0Bh, 6, 6, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh
	db	7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh
	db	7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh
	db	7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 5, 5, 0Bh, 0Bh, 0Bh, 0Bh, 1
	db	7Ah, 0Bh, 7Fh, 0Bh, 0Eh, 7Fh, 0Eh, 7Fh, 7Fh, 0Bh, 7Fh, 7Fh, 0Ah
	db	7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh, 7Fh
	db	7Fh, 7Fh, 7Fh, 7Fh, '~~~~', 7Fh, '~||||~~~|~~|||||||||||', 0Ah
	db	0Ah, 0Ah, 7Ch, 7Ch, 0Ah, '||||||||||||||', 0Ah, 0Ah, 0Ah, 0Ah
	db	0Ah, '||~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~||', 0Ah, 0Ah
	db	0Ah, 0Ah, '|||~~|~|~~', 0Ah, 7Eh, 7Eh, 0Ah, '~~~~~~~~~~~~~~~~~~~~~~Subscripting'
	db	0, 'friend', 0, 'virtual', 0, 0, 0, 36h, 0, 3Ah, 0, 47h, 0, 0
	db	2Ah, 7, 0, 12h, 13h, 14h, 15h, 16h, 17h, 1Ah, 1Bh, 1Ch, 18h, 19h
	db	8, 9, 0Ah, 0Bh, 0Ch, 0Fh, 10h, 11h, 0Dh, 0Eh, '%&(', 27h, 1Dh
	db	1Eh, 20h, 1Fh, '"!0/D?@;=', 1, 2, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 46h, 0, 0, 0, 0, 3Ch, 0
	db	3Eh, 0, 0, 43h, 0, 45h, 41h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 49h, 66h, 0, 0, 'a standard conversion'
	db	0, 1Eh, 0, 1Dh, 0, 22h, 0, 21h, 0, 20h, 0, 1Fh, 0, 2Ah, 0, 4Fh
	db	6, 20h, 0, 4Fh, 6, 66h, 0, 4Fh, 6, 3Eh, 0, 4Fh, 6, 6Bh, 0, 4Fh
	db	6, 43h, 0, 4Fh, 6, 5Ch, 0, 4Fh, 6, 39h, 0, 4Fh, 6, 70h, 0, 4Fh
	db	6, 48h, 0, 4Fh, 6, 2Fh, 0, 4Fh, 6, 25h, 0, 4Fh, 6, 34h, 0, 4Fh
	db	6, 57h, 0, 4Fh, 6, 4Dh, 0, 4Fh, 6, 65h, 2, 0AFh, 0, 50h, 4, 0AFh
	db	0, 31h, 2, 0AFh, 0, 4Bh, 2, 0AFh, 0, 52h, 0, 4Fh, 6, 0Fh, 8, 8
	db	8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 0Eh, 0Eh, 0Eh, 0Eh, 10h, 0Eh, 8
	db	8, 8, 0Ch, 0Ch, 8, 8, 0, 0, 17h, 17h, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch
	db	0Ch, 12h, 12h, 0Ah, 0Ah, 0Eh, 18h, 10h, 18h, 0Ch, 0Ch, 0, 0, '$*$*$*'
	db	0Ch, 88h, 0Ah, 3, 'BORLANDC', 0, '.cpp', 0, 1, 0, 1Eh, 1Dh, 2
	db	0, 1Fh, 1Dh, 3, 0, 21h, 1Dh, 4, 0, 22h, 1Dh, 5, 0, 24h, 1Dh, 6
	db	0, 26h, 1Dh, 7, 0, 28h, 1Dh, 8, 0, 2Ah, 1Dh, 9, 0, 2Ch, 1Dh, 0Bh
	db	0, 30h, 1Dh, 0Ch, 0, 32h, 1Dh, 0Dh, 0, 35h, 1Dh, 0Eh, 0, 38h, 1Dh
	db	0Fh, 0, 3Bh, 1Dh, 10h, 0, 3Eh, 1Dh, 11h, 0, 41h, 1Dh, 12h, 0, 44h
	db	1Dh, 13h, 0, 47h, 1Dh, 14h, 0, 4Ah, 1Dh, 15h, 0, 4Eh, 1Dh, 16h
	db	0, 52h, 1Dh, 17h, 0, 54h, 1Dh, 18h, 0, 56h, 1Dh, 19h, 0, 58h, 1Dh
	db	1Ah, 0, 5Ah, 1Dh, 1Bh, 0, 5Ch, 1Dh, 1Ch, 0, 5Eh, 1Dh, 1Dh, 0, 60h
	db	1Dh, 1Eh, 0, 62h, 1Dh, 1Fh, 0, 65h, 1Dh, 20h, 0, 68h, 1Dh, 21h
	db	0, 6Ah, 1Dh, 22h, 0, 6Ch, 1Dh, 23h, 0, 6Fh, 1Dh, 24h, 0, 72h, 1Dh
	db	25h, 0, 75h, 1Dh, 26h, 0, 63h, 1Dh, 27h, 0, 66h, 1Dh, 28h, 0, 4Bh
	db	1Dh, 29h, 0, 4Fh, 1Dh, 2Ah, 0, 78h, 1Dh, 2Bh, 0, 7Ah, 1Dh, 2Dh
	db	0, 7Ch, 1Dh, 2Eh, 0, 7Fh, 1Dh, 2Fh, 0, 2Eh, 1Dh, 30h, 0, 82h, 1Dh
	db	64h, 0, 85h, 1Dh, 66h, 0, 88h, 1Dh, 67h, 0, 8Ch, 1Dh, 68h, 0, 8Fh
	db	1Dh, 69h, 0, 95h, 1Dh, 6Ah, 0, 9Ch, 1Dh, 6Bh, 0, 0A3h, 1Dh, 6Ch
	db	0, 0AAh, 1Dh, 6Dh, 0, 0AEh, 1Dh, 6Eh, 0, 0B7h, 1Dh, 6Fh, 0, 0C0h
	db	1Dh, 70h, 0, 0C8h, 1Dh, 71h, 0, 0D2h, 1Dh, 72h, 0, 0D9h, 1Dh, 73h
	db	0, 0DEh, 1Dh, 51h, 0, 0E6h, 1Dh, 52h, 0, 0EAh, 1Dh, 53h, 0, 0EEh
	db	1Dh, 55h, 0, 0F2h, 1Dh, 54h, 0, 0F7h, 1Dh, 57h, 0, 0FBh, 1Dh, 57h
	db	0, 0FFh, 1Dh, 48h, 0, 4, 1Eh, 48h, 0, 0Ah, 1Eh, 4Eh, 0, 11h, 1Eh
	db	50h, 0, 19h, 1Eh, 50h, 0, 1Dh, 1Eh, 56h, 0, 22h, 1Eh, 56h, 0, 27h
	db	1Eh, 46h, 0, 2Dh, 1Eh, 46h, 0, 37h, 1Eh, 4Ch, 0, 42h, 1Eh, 4Fh
	db	0, 4Ah, 1Eh, 4Fh, 0, 4Fh, 1Eh, 47h, 0, 55h, 1Eh, 47h, 0, 5Ch, 1Eh
	db	4Dh, 0, 64h, 1Eh, 4Ah, 0, 6Eh, 1Eh, 3Eh, 0, 74h, 1Eh, 4Bh, 0, 7Bh
	db	1Eh, 44h, 0, 84h, 1Eh, 45h, 0, 89h, 1Eh, 39h, 0, 8Eh, 1Eh, 60h
	db	0, 93h, 1Eh, 63h, 0, 99h, 1Eh, 3Ah, 0, 9Eh, 1Eh, 61h, 0, 0A3h
	db	1Eh, 62h, 0, 0ACh, 1Eh, 5Dh, 0, 0B4h, 1Eh, 41h, 0, 0B7h, 1Eh, 5Ah
	db	0, 0BEh, 1Eh, 36h, 0, 0C3h, 1Eh, 40h, 0, 0CAh, 1Eh, 5Bh, 0, 0D0h
	db	1Eh, 58h, 0, 0D4h, 1Eh, 59h, 0, 0D9h, 1Eh, 3Ch, 0, 0DCh, 1Eh, 3Fh
	db	0, 0E0h, 1Eh, 38h, 0, 0E5h, 1Eh, 5Fh, 0, 0EEh, 1Eh, 3Bh, 0, 0F5h
	db	1Eh, 2Ch, 0, 0FBh, 1Eh, 35h, 0, 2, 1Fh, 42h, 0, 9, 1Fh, 5Eh, 0
	db	10h, 1Fh, 37h, 0, 17h, 1Fh, 43h, 0, 1Fh, 1Fh, 3Dh, 0, 25h, 1Fh
	db	5Ch, 0, 2Eh, 1Fh, 12h, 16h, 87h, 0Bh, 16h, 0, 6Ah, 16h, 87h, 0Bh
	db	3, 0, 76h, 16h, 87h, 0Bh, 2, 0, 7Eh, 16h, 87h, 0Bh, 1Bh, 0, 1Eh
	db	15h, 87h, 0Bh, 31h, 0, 0E2h, 15h, 87h, 0Bh, 0Ch, 0, 0, 1, 0, 0
	db	0, 1, 1, 0, 0, 0, 1, 19h, 64h, 20h, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0
	db	56h, 1Dh, 87h, 0Bh, 56h, 1Dh, 87h, 0Bh, 56h, 1Dh, 87h, 0Bh, 56h
	db	1Dh, 87h, 0Bh, 56h, 1Dh, 87h, 0Bh, 56h, 1Dh, 87h, 0Bh, 56h, 1Dh
	db	87h, 0Bh, 56h, 1Dh, 87h, 0Bh, 56h, 1Dh, 87h, 0Bh, 56h, 1Dh, 87h
	db	0Bh, 56h, 1Dh, 87h, 0Bh, 56h, 1Dh, 87h, 0Bh, 20h, 1Dh, 87h, 0Bh
	db	0, 0, 0, 0, 20h, 1Dh, 87h, 0Bh, 20h, 1Dh, 87h, 0Bh, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 3, 1, 0, 0, 0, 0, 0, 0, 0, 0FFh, 0FFh, 0FFh, 0FFh
	db	0, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0FFh, 7Fh, 41h, 2, 67h, 5
	db	96h, 1Ah, 0, 0, 66h, 2, 67h, 5, 0D6h, 1Ah, 0, 0, 6Dh, 1, 67h, 5
	db	4Eh, 1Bh, 0, 0, 72h, 2, 67h, 5, 0B6h, 1Bh, 0, 0, 7Ah, 2, 67h, 5
	db	0E6h, 1Bh, 0, 0, 31h, 2, 9Ch, 3, 10h, 17h, 0, 0, 32h, 2, 81h, 5
	db	10h, 17h, 2, 0, 43h, 2, 9Ch, 3, 17h, 17h, 0, 0, 47h, 2, 9Ch, 3
	db	22h, 17h, 0, 0, 4Bh, 2, 9Ch, 3, 16h, 17h, 0, 0, 4Eh, 2, 9Ch, 3
	db	1Fh, 17h, 0, 0, 4Fh, 2, 67h, 5, 16h, 1Bh, 0, 0, 5Ah, 2, 9Ch, 3
	db	24h, 17h, 0, 0, 61h, 2, 9Ch, 3, 12h, 17h, 0, 0, 62h, 2, 9Ch, 3
	db	84h, 17h, 0, 0, 64h, 2, 9Ch, 3, 28h, 17h, 0, 0, 6Bh, 2, 9Ch, 3
	db	26h, 17h, 0, 0, 70h, 2, 67h, 5, 4Eh, 1Ah, 0, 0, 75h, 1, 9Ch, 3
	db	36h, 17h, 0, 0, 76h, 2, 67h, 5, 7Eh, 1Ch, 0, 0, 79h, 2, 9Ch, 3
	db	21h, 17h, 0, 0, 6Eh, 1, 0A6h, 5, 6Ah, 17h, 0, 0, 6Fh, 1, 0A6h
	db	5, 6Eh, 17h, 0, 0, 67h, 2, 0F3h, 5, 1Ah, 17h, 0FFh, 0, 69h, 1
	db	0F3h, 5, 1Bh, 17h, 20h, 0, 6Ah, 2, 0F3h, 5, 19h, 17h, 0FFh, 0
	db	77h, 2, 51h, 4, 0, 0, 0, 0, 59h, 1, 81h, 5, 0F0h, 84h, 0, 0, 59h
	db	1, 81h, 5, 96h, 17h, 0, 0, 59h, 1, 67h, 5, 66h, 1Ah, 0, 0, 42h
	db	0, 9Ch, 3, 35h, 17h, 0, 0, 53h, 0, 9Ch, 3, 34h, 17h, 0, 0, 79h
	db	0, 9Ch, 3, 0EFh, 24h, 0, 0, 45h, 0, 0A6h, 5, 0DCh, 24h, 0, 0, 4Dh
	db	0, 9Ch, 3, 1Dh, 17h, 1, 0, 4Dh, 0, 9Ch, 3, 0F0h, 24h, 0, 0, 4Dh
	db	0, 15h, 4, 0FBh, 24h, 0, 0, 63h, 0, 9Ch, 3, 1Ch, 17h, 0, 0, 65h
	db	0, 0A6h, 5, 7Eh, 17h, 0, 0, 44h, 0, 29h, 9, 0, 0, 0, 0, 49h, 0
	db	0FDh, 9, 0, 0, 0, 0, 4Ch, 0, 21h, 0Ah, 0, 0, 0, 0, 55h, 0, 0E6h
	db	9, 0, 0, 0, 0, 6Ch, 0, 0C4h, 7, 0, 0, 0, 0, 54h, 0, 9Bh, 6, 0
	db	0, 0, 0, 68h, 2, 9Ch, 3, 32h, 17h, 0, 0, 50h, 0, 3Dh, 7, 0, 0
	db	0, 0, 58h, 0, 9Ch, 3, 1Eh, 17h, 0, 0, 56h, 0, 67h, 5, 4Eh, 1Ch
	db	0, 0, 48h, 0, 67h, 5, 0CEh, 1Ch, 0, 0, 51h, 0, 67h, 5, 0FEh, 1Ch
	db	0, 0, 57h, 1, 81h, 5, 29h, 17h, 0, 0, 57h, 1, 81h, 5, 0F0h, 84h
	db	1, 0, 57h, 1, 67h, 5, 16h, 1Ah, 0, 0, 46h, 0, 67h, 5, 0B6h, 19h
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2Dh, 0, 81h, 5, 9Bh, 17h, 0, 0, 0
	db	0, 81h, 5, 9Bh, 17h, 1, 0, 3Dh, 0, 47h, 6, 9Ch, 17h, 0FFh, 0FFh
	db	0, 0, 0, 0, 0, 0, 0, 0, 2Dh, 0, 81h, 5, 99h, 17h, 0, 0, 2Dh, 0
	db	81h, 5, 9Ah, 17h, 0, 0, 2Dh, 0, 81h, 5, 9Bh, 17h, 0, 0, 0, 0, 81h
	db	5, 99h, 17h, 1, 0, 0, 0, 81h, 5, 9Ah, 17h, 1, 0, 0, 0, 81h, 5
	db	9Bh, 17h, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 63h, 0, 9Ch, 3, 99h, 17h
	db	0, 0, 73h, 0, 9Ch, 3, 9Ah, 17h, 0, 0, 66h, 0, 81h, 5, 9Bh, 17h
	db	1, 0, 66h, 0, 67h, 5, 5Eh, 19h, 0, 0, 6Dh, 0, 67h, 5, 7Eh, 19h
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 81h, 5, 96h, 17h, 2, 0, 45h
	db	2, 81h, 5, 96h, 17h, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 81h, 5
	db	96h, 17h, 3, 0, 44h, 2, 81h, 5, 96h, 17h, 5, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 2, 81h, 5, 96h, 17h, 1, 0, 2Dh, 2, 81h, 5, 96h, 17h
	db	0, 0, 2Dh, 2, 81h, 5, 0F0h, 84h, 0, 0, 53h, 2, 81h, 5, 96h, 17h
	db	4, 0, 44h, 2, 67h, 5, 0E6h, 19h, 0, 0, 45h, 2, 67h, 5, 0FEh, 19h
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 81h, 5, 25h, 17h, 1, 0, 2Dh
	db	2, 81h, 5, 25h, 17h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 81h, 5
	db	29h, 17h, 1, 0, 2Dh, 1, 81h, 5, 29h, 17h, 0, 0, 66h, 1, 81h, 5
	db	29h, 17h, 1, 0, 6Eh, 1, 81h, 5, 29h, 17h, 2, 0, 6Fh, 1, 9Ch, 3
	db	94h, 17h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 81h, 5, 15h, 17h
	db	1, 0, 2Bh, 2, 81h, 5, 15h, 17h, 1, 0, 4Bh, 2, 81h, 5, 15h, 17h
	db	3, 0, 54h, 2, 81h, 5, 15h, 17h, 0, 0, 55h, 2, 81h, 5, 15h, 17h
	db	2, 0, 2Dh, 2, 81h, 5, 15h, 17h, 0, 0, 2Eh, 2, 38h, 5, 15h, 17h
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 81h, 5, 13h, 17h, 1, 0, 2Bh
	db	1, 81h, 5, 13h, 17h, 1, 0, 32h, 1, 81h, 5, 13h, 17h, 3, 0, 38h
	db	1, 81h, 5, 13h, 17h, 2, 0, 2Dh, 1, 81h, 5, 13h, 17h, 0, 0, 2Eh
	db	1, 38h, 5, 13h, 17h, 0, 0, 66h, 2, 9Ch, 3, 14h, 17h, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 2, 81h, 5, 23h, 17h, 1, 0, 30h, 2, 81h, 5
	db	23h, 17h, 0, 0, 31h, 2, 81h, 5, 23h, 17h, 1, 0, 32h, 2, 81h, 5
	db	23h, 17h, 2, 0, 2Dh, 2, 81h, 5, 23h, 17h, 0, 0, 2Eh, 2, 38h, 5
	db	23h, 17h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 63h, 1, 81h, 5, 0Fh, 17h
	db	3, 0, 68h, 1, 81h, 5, 0Fh, 17h, 5, 0, 6Ch, 1, 81h, 5, 0Fh, 17h
	db	4, 0, 6Dh, 1, 81h, 5, 0Fh, 17h, 2, 0, 73h, 1, 81h, 5, 0Fh, 17h
	db	1, 0, 74h, 1, 81h, 5, 0Fh, 17h, 0, 0, 6Dh, 1, 67h, 5, 9Eh, 1Bh
	db	0, 0, 73h, 1, 67h, 5, 9Eh, 1Bh, 0, 0, 74h, 1, 67h, 5, 9Eh, 1Bh
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 9Ah, 5, 0, 0, 0, 0, 21h, 1
	db	9Ch, 3, 33h, 17h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 64h, 2, 81h, 5
	db	27h, 17h, 2, 0, 2Dh, 2, 81h, 5, 27h, 17h, 0, 0, 2Bh, 2, 81h, 5
	db	27h, 17h, 1, 0, 0, 2, 81h, 5, 27h, 17h, 1, 0, 2Eh, 2, 38h, 5, 27h
	db	17h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 44h, 1, 0A6h, 5, 52h, 17h, 0
	db	0, 47h, 1, 0A6h, 5, 56h, 17h, 0, 0, 42h, 1, 0A6h, 5, 5Ah, 17h
	db	0, 0, 43h, 1, 0A6h, 5, 3Ah, 17h, 0, 0, 50h, 1, 0A6h, 5, 3Eh, 17h
	db	0, 0, 41h, 1, 0A6h, 5, 42h, 17h, 0, 0, 52h, 1, 0A6h, 5, 46h, 17h
	db	0, 0, 53h, 1, 0A6h, 5, 4Ah, 17h, 0, 0, 54h, 1, 0A6h, 5, 4Eh, 17h
	db	0, 0, 45h, 2, 0A6h, 5, 5Eh, 17h, 0, 0, 48h, 2, 0A6h, 5, 62h, 17h
	db	0, 0, 46h, 2, 0A6h, 5, 66h, 17h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 81h, 5, 83h, 17h, 3, 0, 30h, 0, 81h, 5, 83h, 17h, 1, 0, 31h
	db	0, 81h, 5, 83h, 17h, 2, 0, 73h, 0, 81h, 5, 83h, 17h, 0, 0, 66h
	db	0, 9Ch, 3, 98h, 17h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 81h, 5
	db	20h, 17h, 1, 0, 2Dh, 2, 81h, 5, 20h, 17h, 0, 0, 2Eh, 2, 38h, 5
	db	20h, 17h, 0, 0, 0, 2, 81h, 5, 95h, 17h, 0, 0, 2Dh, 2, 81h, 5, 95h
	db	17h, 1, 0, 2Eh, 2, 38h, 5, 95h, 17h, 0, 0, 69h, 2, 9Ch, 3, 95h
	db	17h, 0, 0, 2Dh, 0, 81h, 5, 0F9h, 24h, 0, 0, 0, 0, 81h, 5, 0F9h
	db	24h, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2Dh, 0, 81h, 5, 85h, 17h, 0
	db	0, 75h, 0, 81h, 5, 85h, 17h, 4, 0, 3Dh, 0, 81h, 5, 85h, 17h, 2
	db	0, 3Dh, 0, 0A6h, 5, 86h, 17h, 0, 0, 0, 0, 81h, 5, 85h, 17h, 2
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 65h, 0, 11h, 0Fh, 0, 0, 0, 0, 78h, 0
	db	9Fh, 0Fh, 0, 0, 0, 0, 73h, 0, 9Ch, 3, 97h, 17h, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 28h, 29h, 0, 5Bh, 5Dh, 0, 7Bh, 0, 7Dh, 0, 3Bh, 0
	db	2Ch, 0, '...', 0, 3Dh, 0, 2Bh, 3Dh, 0, 2Dh, 3Dh, 0, 2Ah, 3Dh, 0
	db	2Fh, 3Dh, 0, 25h, 3Dh, 0, 26h, 3Dh, 0, 7Ch, 3Dh, 0, 5Eh, 3Dh, 0
	db	'<<=', 0, '>>=', 0, 2Bh, 0, 2Dh, 0, 2Ah, 0, 2Fh, 0, 25h, 0, 26h
	db	0, 7Ch, 0, 5Eh, 0, 3Ch, 3Ch, 0, 3Eh, 3Eh, 0, 3Fh, 0, 3Ah, 0, 7Ch
	db	7Ch, 0, 26h, 26h, 0, 3Dh, 3Dh, 0, 21h, 3Dh, 0, 21h, 0, 7Eh, 0
	db	2Bh, 2Bh, 0, 2Dh, 2Dh, 0, 2Dh, 3Eh, 0, 2Eh, 2Ah, 0, '->*', 0, 3Ah
	db	3Ah, 0, 'class', 0, 'delete', 0, 'friend', 0, 'inline', 0, 'new'
	db	0, 'operator', 0, 'overload', 0, 'private', 0, 'protected', 0
	db	'public', 0, 'this', 0, 'virtual', 0, '_cs', 0, '_ds', 0, '_es'
	db	0, '_seg', 0, '_ss', 0, 'asm', 0, '_asm', 0, 'cdecl', 0, '_cdecl'
	db	0, '_export', 0, 'far', 0, '_far', 0, 'huge', 0, '_huge', 0, 'interrupt'
	db	0, '_interrupt', 0, '_loadds', 0, 'near', 0, '_near', 0, 'pascal'
	db	0, '_pascal', 0, '_saveregs', 0, 'const', 0, 'signed', 0, 'volatile'
	db	0, 'enum', 0, 'void', 0, 'auto', 0, 'break', 0, 'case', 0, 'char'
	db	0, 'continue', 0, 'default', 0, 64h, 6Fh, 0, 'double', 0, 'else'
	db	0, 'extern', 0, 'float', 0, 'for', 0, 'goto', 0, 69h, 66h, 0, 'int'
	db	0, 'long', 0, 'register', 0, 'return', 0, 'short', 0, 'sizeof'
	db	0, 'static', 0, 'struct', 0, 'switch', 0, 'typedef', 0, 'union'
	db	0, 'unsigned', 0, 'while', 0, '.cpp', 0, 5Ch, 0, 0, 34h, 0, 0AFh
	db	6, 0A4h, 1Fh, 0Bh, 54h, 6, 0ABh, 1Fh, 0Ch, 0BBh, 6, 0B1h, 1Fh
	db	1, 9Ah, 7, 0B9h, 1Fh, 2, 7Ah, 9, 0C0h, 1Fh, 3, 0D1h, 0Bh, 0C6h
	db	1Fh, 7, 60h, 0Ch, 0C9h, 1Fh, 4, 2Ah, 0Dh, 0CFh, 1Fh, 5, 3Dh, 0Dh
	db	0D6h, 1Fh, 8, 4Fh, 0Dh, 0DBh, 1Fh, 0Ah, 0A1h, 0Dh, 0E0h, 1Fh, 6
	db	4, 0Eh, 0E6h, 1Fh, 9, 37h, 0Eh, 3Ah, 1, 18h, 20h, 14h, 2, 1Dh
	db	20h, 62h, 3, '$ s', 3, '- =', 3, '4 O', 3, '< C', 4, 'A T', 4
	db	4Ah, 20h, 0B0h, 4, 53h, 20h, 0, 0, 0, 0, 'pragma', 0, 'error'
	db	0, 'include', 0, 'define', 0, 'undef', 0, 69h, 66h, 0, 'ifdef'
	db	0, 'ifndef', 0, 'else', 0, 'elif', 0, 'endif', 0, 'line', 0, 'missing function identifier'
	db	0, 'pragma directive', 0, 'warn', 0, 'inline', 0, 'saveregs', 0
	db	'option', 0, 'startup', 0, 'exit', 0, 'argsused', 0, 'noretval'
	db	0, 'codeseg', 0, 0, 52h, 0, 0AFh, 6, 'JanFebMarAprMayJunJulAugSepOctNovDec'
	db	1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 4, 4, 4, 4, 10h, 10h, 10h, 10h, 10h, '            @@@@'
	db	0A0h, 0A0h, 80h, 80h, 80h, 0C0h, 0C0h, 80h, 80h, 80h, 80h, 80h
	db	0C0h, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 2, 4, 2, 3, 20h, 2
	db	10h, 10h, 2, 20h, 10h, 10h, 10h, 10h, 4, 10h, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 2Ah, 1Ah, 1Bh, 18h, 16h, 19h, 1Dh, 1Ch
	db	0Bh, 25h, 10h, 11h, 0Eh, 0Ch, 0Fh, 13h, 12h, 24h, 0, 0, 23h, 0
	db	2Dh, 0, 0, 22h, 24h, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh
	db	0EEh, 0EEh, 0F7h, 0ECh, 0F7h, 0F7h, 0ECh, 0EEh, 0EEh, 0EEh, 0EEh
	db	0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0E7h, 0EEh, 0EEh
	db	0EEh, 0EEh, 0EEh, 0F7h, 0, 0F4h, 0EEh, 0EEh, 0FFh, 0FEh, 0F2h
	db	1, 2, 0FDh, 0FCh, 8, 0F1h, 0F0h, 0FBh, 0F5h, 0F5h, 0F5h, 0F5h
	db	0F5h, 0F5h, 0F5h, 0F5h, 0F5h, 0F5h, 0DEh, 7, 0EFh, 0F8h, 0EDh
	db	20h, 0EEh, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h
	db	0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h
	db	0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 3, 0EAh, 4, 0FAh, 0F6h, 0EEh
	db	0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h
	db	0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h
	db	0F6h, 0F6h, 0F6h, 0F6h, 5, 0F9h, 6, 2Bh, 0EEh, 0EEh, 0EEh, 0EEh
	db	0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh
	db	0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh
	db	0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh
	db	0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh
	db	0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh
	db	0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh
	db	0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh
	db	0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh
	db	0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh
	db	0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh
	db	0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0EEh, 0F7h
	db	0EEh, 0EEh, 0EEh, 0EEh, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0DFh, 0ECh, 0DFh, 0DFh, 0ECh, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E7h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0DFh, 0E6h, 0E1h, 0E3h, 0E6h, 0E6h, 0E6h, 0E1h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E2h, 0F5h, 0F5h, 0F5h
	db	0F5h, 0F5h, 0F5h, 0F5h, 0F5h, 0F5h, 0F5h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h
	db	0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h
	db	0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0E6h, 0E4h, 0E6h, 0E6h
	db	0F6h, 0E6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h
	db	0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h
	db	0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0ECh, 0E6h, 0E6h, 0ECh, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	8, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E5h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E5h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E2h
	db	0F5h, 0F5h, 0F5h, 0F5h, 0F5h, 0F5h, 0F5h, 0F5h, 0F5h, 0F5h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h
	db	0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h
	db	0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0F6h, 0E6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h
	db	0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h
	db	0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0E6h
	db	0E6h, 0E6h, 0E6h, 0E6h, 0E6h, 0F7h, 0E6h, 0E6h, 0E6h, 0E6h, 0
	db	0, 0, 0, 0, 0, 0, 80h, 0FFh, 7Fh, 'STDC__', 0, 'cplusplus', 0
	db	'FILE__', 0, 'LINE__', 0, 'DATE__', 0, 'TIME__', 0, 'defined'
	db	0, 0Ah, 1Ah, 0Ah, 0, 22h, 0, '   ;', 9, 0Dh, 0Ah, 0, '   ;', 9
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, '6%>%E%O%>%E%W%_%f%p%x%', 7Fh, 25h
	db	89h, 25h, 91h, 25h, 98h, 25h, 0A2h, 25h, 0AAh, 25h, 0B1h, 25h
	db	0BBh, 25h, 0C4h, 25h, 0CDh, 25h, 0D6h, 25h, 0DFh, 25h, 0E8h, 25h
	db	0F1h, '%>%E%', 0FAh, '%>%E%', 3, '&_%f%', 0Ch, '&x%', 7Fh, 25h
	db	15h, 26h, 91h, 25h, 98h, 25h, 1Eh, 26h, 0AAh, 25h, 0B1h, 25h, 27h
	db	26h, 27h, '&1&;&E&O&Y&', 87h, 0Bh, 62h, 26h, 87h, 0Bh, 0, 0, 1
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '``````TC2.0'
	db	0, 0, 0, 3, 3, 4, 3, 4, 5, 'c0t.obj', 0, 'cs.lib', 0, 'maths.lib'
	db	0, 'c0s.obj', 0, 'c0m.obj', 0, 'cm.lib', 0, 'mathm.lib', 0, 'c0c.obj'
	db	0, 'cc.lib', 0, 'mathc.lib', 0, 'c0l.obj', 0, 'cl.lib', 0, 'mathl.lib'
	db	0, 'c0h.obj', 0, 'ch.lib', 0, 'mathh.lib', 0, 'c0ft.obj', 0, 'c0fs.obj'
	db	0, 'c0fm.obj', 0, 'c0fc.obj', 0, 'c0fl.obj', 0, 'c0fh.obj', 0
	db	'c0@t.obj', 0, 'c0@s.obj', 0, 'c0@m.obj', 0, 'c0@c.obj', 0, 'c0@l.obj'
	db	0, 'c0@h.obj', 0, 'cwins.lib', 0, 'cwinm.lib', 0, 'cwinc.lib'
	db	0, 'cwinl.lib', 0, 'cwinh.lib', 0, 'tasm.exe', 0, 'turboc.cfg'
	db	0, 3Ah, 0Dh, 0Ah, 0, '.asm', 0, '.cpp', 0, 2Fh, 6Fh, 0, '/D__TINY__ '
	db	0, '/D__SMALL__ ', 0, '/D__MEDIUM__ ', 0, '/D__COMPACT__ ', 0
	db	'/D__LARGE__ ', 0, '/D__HUGE__ ', 0, '/D__PASCAL__ ', 0, '/D__FASTCALL__ '
	db	0, '/D__CDECL__ ', 0, 2Fh, 65h, 0, 2Fh, 72h, 0, '/zi', 0, '/ml'
	db	0, 20h, 2Fh, 0, 20h, 2Ch, 0, '  ;', 0, 2Bh, 0Dh, 0Ah, 0, 'turboc.$ln'
	db	0, '/o-', 0, '/v+', 0, '/v-', 0, '.dll', 0, 2Fh, 79h, 0, '/Twd'
	db	0, 2Fh, 54h, 0, '/o-+', 0Dh, 0Ah, 0, 'OVERLAY.LIB', 0, 'IMPORT.LIB'
	db	0, 'EMU.LIB', 0, 'FP87.LIB', 0, '.def', 0, 'tlink.exe', 0, ' @turboc.$ln'
	db	0, 0, 0, 5, 0, 5, 0, 5, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 72h, 28h, 87h, 0Bh, 0, 0, 7Bh, 28h, 87h, 0Bh, 0
	db	0, 85h, 28h, 87h, 0Bh, 0, 1, 90h, 28h, 87h, 0Bh, 1, 0, 9Ch, 28h
	db	87h, 0Bh, 1, 1, 0A6h, 28h, 87h, 0Bh, 1, 1, 0AFh, 28h, 0, 0, 6
	db	0, 0, 0B3h, 28h, 2, 0, 6, 2, 6, 0B7h, 28h, 4, 0, 6, 3, 2, 0BBh
	db	28h, 6, 0, 6, 1, 4, 0BFh, 28h, 8, 0, 6, 6, 0Ah, 0C3h, 28h, 9, 0
	db	6, 7, 0Ch, 0C7h, 28h, 0Ah, 0, 6, 5, 8, 0CBh, 28h, 0Bh, 0, 6, 4
	db	18h, 0CFh, 28h, 0Ch, 0, 6, 10h, 10h, 0D3h, 28h, 0Dh, 0, 6, 13h
	db	0Eh, 0D7h, 28h, 0Eh, 0, 6, 11h, 14h, 0DBh, 28h, 0Fh, 0, 6, 12h
	db	1Ah, 0DFh, 28h, 0, 0, 2, 8, 0, 0E3h, 28h, 4, 0, 2, 0Bh, 2, 0E7h
	db	28h, 6, 0, 2, 9, 4, 0EBh, 28h, 2, 0, 2, 0Ah, 6, 0EFh, 28h, 1, 0
	db	2, 0Ch, 1, 0F3h, 28h, 5, 0, 2, 0Fh, 3, 0F7h, 28h, 7, 0, 2, 0Dh
	db	5, 0FBh, 28h, 3, 0, 2, 0Eh, 7, 0FFh, 28h, 0FFh, 0FFh, 6, 0, 16h
	db	0, 0, 0, 0, 0, 0, 0, '__TINY__', 0, '__SMALL__', 0, '__MEDIUM__'
	db	0, '__COMPACT__', 0, '__LARGE__', 0, '__HUGE__', 0, '_AX', 0, '_DX'
	db	0, '_BX', 0, '_CX', 0, '_SI', 0, '_DI', 0, '_BP', 0, '_SP', 0
	db	'_ES', 0, '_DS', 0, '_CS', 0, '_SS', 0, '_AL', 0, '_BL', 0, '_CL'
	db	0, '_DL', 0, '_AH', 0, '_BH', 0, '_CH', 0, '_DH', 0, '_FLAGS'
	db	0, '_TEXT', 0, 'CODE', 0, '_data', 0, 'dgroup', 0, '_bss', 0, 'FAR_DATA'
	db	0, '_text', 0, 31h, 0FBh, 0, '__MULTI_THREAD__', 0, '__SINGLE_THREAD__'
	db	0, '__DLL__', 0, '__OS2__', 0, '__MSDOS__', 0, '_Windows', 0, '__TURBOC__'
	db	0, '0x0297', 0FBh, 0, '__BORLANDC__', 0, '0x0200', 0FBh, 0, '__TCPLUSPLUS__'
	db	0, '__BCPLUSPLUS__', 0, '__OVERLAY__', 0, '__PASCAL__', 0, '__FASTCALL__'
	db	0, '__CDECL__', 0, '_FAR', 0, '_INIT_', 0, 'INITDATA', 0, '_EXIT_'
	db	0, 'EXITDATA', 0, 0FFh, 0FFh, 0Fh, 0, 'TCDEF.SYM', 0, 'command line'
	db	0, 'configuration file', 0, 59h, 6Fh, 0, 'Yo-', 0, 76h, 0, 76h
	db	2Dh, 0, 76h, 69h, 0, 'vi-', 0, 0, 9, '?debug', 9, 43h, 20h, 0
	db	2Bh, 0Dh, 0Ah, 9, '?debug', 9, 43h, 20h, 0, 0Dh, 0Ah, 0, 9, 'extrn'
	db	9, 0, 'near', 0, 9, 'publicdll', 9, 0, 9, 'public', 9, 0, 9, 'equ'
	db	9, 's@+', 0, 9, 'equ', 9, 0, 9, '?debug', 9, 46h, 20h, 0, 30h
	db	35h, 0, 30h, 31h, 0, 64h, 40h, 0, 62h, 40h, 0, 77h, 2Bh, 0, 0
	db	0, 0, '__turboFloat', 0, 0, 0A6h, 2Eh, 7Ah, 0, 0A8h, 2Eh, 74h
	db	0, 0ACh, 2Eh, 74h, 0, 0B0h, 2Eh, 74h, 0, 0B4h, 2Eh, 74h, 0, 0B8h
	db	2Eh, 74h, 0, 0BCh, 2Eh, 74h, 0, 0C0h, 2Eh, 7Ah, 0, 0C3h, 2Eh, 7Ah
	db	0, 0C6h, 2Eh, 74h, 0, 0CAh, 2Eh, 74h, 0, 0CFh, 2Eh, 7Ah, 0, 0D2h
	db	2Eh, 7Ah, 0, 0D5h, 2Eh, 7Ah, 0, 0D8h, 2Eh, 74h, 0, 0DEh, 2Eh, 7Ah
	db	0, 0E1h, 2Eh, 7Ah, 0, 0E4h, 2Eh, 75h, 0, 0E9h, 2Eh, 74h, 0, 0EDh
	db	2Eh, 7Ah, 0, 0F0h, 2Eh, 7Ah, 0, 0F3h, 2Eh, 74h, 0, 0F7h, 2Eh, 74h
	db	0, 0FBh, 2Eh, 74h, 0, 0FFh, 2Eh, 74h, 0, 3, 2Fh, 74h, 0, 7, 2Fh
	db	77h, 0, 0Ch, 2Fh, 77h, 0, 12h, 2Fh, 77h, 0, 18h, 2Fh, 7Ah, 0, 1Bh
	db	2Fh, 74h, 0, 1Fh, 2Fh, 7Ah, 0, '"/t', 0, '&/t', 0, '*/t', 0, 0BDh
	db	2Eh, 74h, 0, '-/t', 0, '1/z', 0, '4/z', 0, '7/t', 0, ';/z', 0
	db	'>/z', 0, 'A/t', 0, 'D/y', 0, 'J/z', 0, 'M/t', 0, 'S/z', 0, 'V/t'
	db	0, '\/t', 0, 'b/t', 0, 'g/t', 0, 'l/t', 0, 'r/~', 0, 'v/t', 0
	db	'{/t', 0, 81h, 2Fh, 74h, 0, 86h, 2Fh, 74h, 0, 8Ch, 2Fh, 74h, 0
	db	91h, 2Fh, 74h, 0, 97h, 2Fh, 74h, 0, 9Eh, 2Fh, 74h, 0, 0A6h, 2Fh
	db	74h, 0, 0ACh, 2Fh, 74h, 0, 0B1h, 2Fh, 74h, 0, 0B7h, 2Fh, 74h, 0
	db	0BDh, 2Fh, 74h, 0, 0C4h, 2Fh, 74h, 0, 0C9h, 2Fh, 74h, 0, 0CFh
	db	2Fh, 74h, 0, 0D5h, 2Fh, 74h, 0, 0DBh, 2Fh, 74h, 0, 0E2h, 2Fh, 74h
	db	0, 0E8h, 2Fh, 74h, 0, 0EFh, 2Fh, 74h, 0, 0F4h, 2Fh, 74h, 0, 0FAh
	db	2Fh, 74h, 0, 2, 30h, 74h, 0, 8, 30h, 74h, 0, 0Dh, 30h, 74h, 0
	db	13h, 30h, 74h, 0, 19h, 30h, 74h, 0, ' 0t', 0, '$0t', 0, ')0t'
	db	0, '/0t', 0, '60t', 0, '=0t', 0, 'D0t', 0, 'K0t', 0, 'R0t', 0
	db	'X0t', 0, ']0t', 0, 'b0t', 0, 'h0t', 0, 'o0t', 0, 'v0t', 0, '|0t'
	db	0, 83h, 30h, 74h, 0, 88h, 30h, 74h, 0, 8Fh, 30h, 74h, 0, 96h, 30h
	db	74h, 0, 9Eh, 30h, 74h, 0, 0A5h, 30h, 74h, 0, 0ACh, 30h, 74h, 0
	db	0B2h, 30h, 74h, 0, 0B8h, 30h, 74h, 0, 0C0h, 30h, 74h, 0, 0C7h
	db	30h, 74h, 0, 0CDh, 30h, 74h, 0, 0D4h, 30h, 74h, 0, 0DAh, 30h, 74h
	db	0, 0DEh, 30h, 74h, 0, 0E4h, 30h, 74h, 0, 0EBh, 30h, 74h, 0, 0F0h
	db	30h, 74h, 0, 0F6h, 30h, 74h, 0, 0FBh, 30h, 74h, 0, 1, 31h, 74h
	db	0, 7, 31h, 74h, 0, 0Eh, 31h, 74h, 0, 13h, 31h, 74h, 0, 19h, 31h
	db	74h, 0, 1Eh, 31h, 74h, 0, '#1t', 0, '+1t', 0, '11t', 0, '91t'
	db	0, 0E3h, 2Fh, 74h, 0, 0F5h, 2Fh, 74h, 0, '=1t', 0, '@1t', 0, 'D1w'
	db	0, 'H1w', 0, 'M1w', 0, 0BCh, 30h, 74h, 0, 'R1t', 0, 'W1t', 0, '\1x'
	db	5, '_1x', 9, 'c1x', 4, 'f1x', 8, 'j1x', 0Ch, 'm1x', 16h, 'r1x'
	db	0Ah, 'u1x', 3, 'x1x', 7, '|1x', 2, 7Fh, 31h, 78h, 6, 83h, 31h
	db	78h, 1, 87h, 31h, 78h, 8, 8Bh, 31h, 78h, 4, 90h, 31h, 78h, 9, 94h
	db	31h, 78h, 5, 99h, 31h, 78h, 0Dh, 9Dh, 31h, 78h, 0Bh, 0A1h, 31h
	db	78h, 6, 0A5h, 31h, 78h, 2, 0AAh, 31h, 78h, 7, 0AEh, 31h, 78h, 3
	db	0B3h, 31h, 78h, 0Fh, 0B7h, 31h, 78h, 13h, 0BBh, 31h, 78h, 11h
	db	0BFh, 31h, 78h, 0Bh, 0C3h, 31h, 78h, 0Eh, 0C6h, 31h, 78h, 12h
	db	0C9h, 31h, 78h, 12h, 0CDh, 31h, 78h, 13h, 0D1h, 31h, 78h, 10h
	db	0D4h, 31h, 78h, 0Ah, 0D7h, 31h, 74h, 0, 0DCh, 31h, 74h, 0, 0E0h
	db	31h, 74h, 0, 0E4h, 31h, 74h, 0, 0E8h, 31h, 74h, 0, 0EEh, 31h, 74h
	db	0, 0F2h, 31h, 7Dh, 0, 0F7h, 31h, 77h, 0, 0FCh, 31h, 77h, 0, 2
	db	32h, 77h, 0, 8, 32h, 78h, 17h, 0Dh, 32h, 78h, 14h, 13h, 32h, 78h
	db	15h, 1Ah, 32h, 78h, 15h, '!2x', 14h, 27h, 32h, 74h, 0, '+2t', 0
	db	'/2w', 0, '42w', 0, ':2w', 0, 0F6h, 2Fh, 74h, 0, 40h, 32h, 7Fh
	db	0, 'E2t', 0, 84h, 30h, 74h, 0, 'I2t', 0, 0C4h, 30h, 74h, 0, 'M2t'
	db	0, 'Q2w', 0, 'V2w', 0, '\2w', 0, 'b2t', 0, 'f2t', 0, 'k2t', 0
	db	70h, 32h, 81h, 0, 't2t', 0, 'y2t', 0, 7Fh, 32h, 74h, 0, 85h, 32h
	db	74h, 0, 89h, 32h, 74h, 0, 8Dh, 32h, 76h, 0, 91h, 32h, 76h, 0, 96h
	db	32h, 76h, 0, 9Ch, 32h, 76h, 0, 0A2h, 32h, 76h, 0, 'X1t', 0, 0A7h
	db	32h, 74h, 0, 0ABh, 32h, 74h, 0, 0AFh, 32h, 74h, 0, 0B4h, 32h, 74h
	db	0, 0B8h, 32h, 74h, 0, 0BCh, 32h, 74h, 0, 0C0h, 32h, 77h, 0, 0C5h
	db	32h, 77h, 0, 0CBh, 32h, 77h, 0, 0D1h, 32h, 74h, 0, 0D5h, 32h, 80h
	db	0, 0DBh, 32h, 74h, 0, 0A9h, 2Fh, 7Ah, 0, 0DFh, 32h, 74h, 0, 0E4h
	db	32h, 7Ah, 0, 0E7h, 32h, 7Ah, 0, 0EAh, 32h, 74h, 0, 0EEh, 32h, 74h
	db	0, 0F2h, 32h, 74h, 0, 0F6h, 32h, 77h, 0, 0FBh, 32h, 77h, 0, 1
	db	33h, 77h, 0, 15h, 30h, 74h, 0, 7, 33h, 74h, 0, 0Ch, 33h, 74h, 0
	db	11h, 33h, 74h, 0, 14h, 31h, 74h, 0, 'E/y', 0, 16h, 33h, 74h, 0
	db	1Bh, 33h, 74h, 0, ' 3t', 0, 20h, 0, 6Fh, 7, 24h, 0, 'aaa', 0, 'aad'
	db	0, 'aam', 0, 'aas', 0, 'adc', 0, 'add', 0, 61h, 68h, 0, 61h, 6Ch
	db	0, 'and', 0, 'arpl', 0, 61h, 78h, 0, 62h, 68h, 0, 62h, 6Ch, 0
	db	'bound', 0, 62h, 70h, 0, 62h, 78h, 0, 'call', 0, 'cbw', 0, 63h
	db	68h, 0, 63h, 6Ch, 0, 'clc', 0, 'cld', 0, 'cli', 0, 'cmc', 0, 'cmp'
	db	0, 'cmps', 0, 'cmpsb', 0, 'cmpsw', 0, 63h, 73h, 0, 'cwd', 0, 63h
	db	78h, 0, 'daa', 0, 'das', 0, 64h, 62h, 0, 'dec', 0, 64h, 68h, 0
	db	64h, 69h, 0, 'div', 0, 64h, 6Ch, 0, 64h, 73h, 0, 64h, 77h, 0, 'dword'
	db	0, 64h, 78h, 0, 'enter', 0, 65h, 73h, 0, 'extrn', 0, 'f2xm1', 0
	db	'fabs', 0, 'fadd', 0, 'faddp', 0, 'far', 0, 'fbld', 0, 'fbstp'
	db	0, 'fchs', 0, 'fclex', 0, 'fcom', 0, 'fcomp', 0, 'fcompp', 0, 'fdecstp'
	db	0, 'fdisi', 0, 'fdiv', 0, 'fdivp', 0, 'fdivr', 0, 'fdivrp', 0
	db	'feni', 0, 'ffree', 0, 'fiadd', 0, 'ficom', 0, 'ficomp', 0, 'fidiv'
	db	0, 'fidivr', 0, 'fild', 0, 'fimul', 0, 'fincstp', 0, 'finit', 0
	db	'fist', 0, 'fistp', 0, 'fisub', 0, 'fisubr', 0, 'fld', 0, 'fld1'
	db	0, 'fldcw', 0, 'fldenv', 0, 'fldl2e', 0, 'fldl2t', 0, 'fldlg2'
	db	0, 'fldln2', 0, 'fldpi', 0, 'fldz', 0, 'fmul', 0, 'fmulp', 0, 'fnclex'
	db	0, 'fndisi', 0, 'fneni', 0, 'fninit', 0, 'fnop', 0, 'fnsave', 0
	db	'fnstcw', 0, 'fnstenv', 0, 'fnstsw', 0, 'fpatan', 0, 'fprem', 0
	db	'fptan', 0, 'frndint', 0, 'frstor', 0, 'fsave', 0, 'fscale', 0
	db	'fsqrt', 0, 'fst', 0, 'fstcw', 0, 'fstenv', 0, 'fstp', 0, 'fstsw'
	db	0, 'fsub', 0, 'fsubp', 0, 'fsubr', 0, 'fsubrp', 0, 'ftst', 0, 'fwait'
	db	0, 'fxam', 0, 'fxch', 0, 'fxtract', 0, 'fyl2x', 0, 'fyl2xp1', 0
	db	'hlt', 0, 69h, 6Eh, 0, 'inc', 0, 'ins', 0, 'insb', 0, 'insw', 0
	db	'into', 0, 'iret', 0, 6Ah, 61h, 0, 'jae', 0, 6Ah, 62h, 0, 'jbe'
	db	0, 6Ah, 63h, 0, 'jcxz', 0, 6Ah, 65h, 0, 6Ah, 67h, 0, 'jge', 0
	db	6Ah, 6Ch, 0, 'jle', 0, 'jmp', 0, 'jna', 0, 'jnae', 0, 'jnb', 0
	db	'jnbe', 0, 'jnc', 0, 'jne', 0, 'jng', 0, 'jnge', 0, 'jnl', 0, 'jnle'
	db	0, 'jno', 0, 'jnp', 0, 'jns', 0, 'jnz', 0, 6Ah, 6Fh, 0, 6Ah, 70h
	db	0, 'jpe', 0, 'jpo', 0, 6Ah, 73h, 0, 6Ah, 7Ah, 0, 'lahf', 0, 'lar'
	db	0, 'lds', 0, 'lea', 0, 'leave', 0, 'les', 0, 'lock', 0, 'lods'
	db	0, 'lodsb', 0, 'lodsw', 0, 'loop', 0, 'loope', 0, 'loopne', 0
	db	'loopnz', 0, 'loopz', 0, 'lsl', 0, 'mov', 0, 'movs', 0, 'movsb'
	db	0, 'movsw', 0, 'near', 0, 'neg', 0, 'not', 0, 'out', 0, 'outs'
	db	0, 'outsb', 0, 'outsw', 0, 'pop', 0, 'popa', 0, 'popf', 0, 'ptr'
	db	0, 'push', 0, 'pusha', 0, 'pushf', 0, 'rcl', 0, 'rcr', 0, 'rep'
	db	0, 'repe', 0, 'repne', 0, 'repnz', 0, 'repz', 0, 'rol', 0, 'ror'
	db	0, 'sahf', 0, 'sal', 0, 'sar', 0, 'sbb', 0, 'scas', 0, 'scasb'
	db	0, 'scasw', 0, 'shl', 0, 'short', 0, 'shr', 0, 'smsw', 0, 73h
	db	70h, 0, 73h, 73h, 0, 'stc', 0, 'std', 0, 'sti', 0, 'stos', 0, 'stosb'
	db	0, 'stosw', 0, 'test', 0, 'verr', 0, 'verw', 0, 'xchg', 0, 'xlat'
	db	0, 'xor', 0, 0Dh, 0Ah, 0, 0, 'operator new', 0, 'operator delete'
	db	0, 0, 'friend', 0, 'virtual', 0, 'Operator', 9, 5Bh, 5Dh, 0, 'Dynamic dispatch constant'
	db	0, 'static member', 0, 'non-inline function', 0, 'static', 0, 0
	db	0, 'NzVz,f', 0A6h, 64h, 0DEh, 65h, 0ACh, 88h, 0C4h, 88h, 0B6h
	db	'eZa', 0C0h, 7Ah, 0FEh, 'eFz', 0B8h, 'z$f', 6, 66h, 0CEh, 'eDf'
	db	0B2h, 83h, 4Ch, 66h, 0EEh, 60h, 0C2h, 64h, 0C2h, 65h, 0ACh, 66h
	db	0D0h, 'dba', 0CCh, 88h, 0AAh, 83h, 62h, 84h, 'jzrzzz', 82h, 7Ah
	db	8Ah, 7Ah, 92h, 7Ah, 9Ah, 7Ah, 0A2h, 7Ah, 0, 88h, 0Fh, 17h, 33h
	db	17h, 36h, 17h, 1Bh, 17h, 96h, 17h, 12h, 17h, 25h, 17h, 84h, 17h
	db	16h, 17h, 83h, 17h, 0BCh, 64h, 80h, 34h, 4Fh, 0Eh, 87h, 34h, 17h
	db	10h, 8Fh, 34h, 5, 12h, 96h, 34h, 64h, 12h, 99h, 34h, 77h, 12h
	db	9Fh, 34h, 8Ah, 12h, 0A6h, 34h, 6Dh, 11h, 0ABh, 34h, 6Dh, 11h, 0B0h
	db	34h, 9Dh, 12h, 'Loaded pre-compiled headers.', 0Ah, 0, 23h, 0
	db	20h, 0, 'hdrfile', 0, 'hdrstop', 0, 'pragma ', 0, 'extern', 0
	db	'extern ', 0, 'extern "', 0, 22h, 0Dh, 0Ah, 0, 'pragma', 0, 'include'
	db	0, 'define', 0, 69h, 66h, 0, 'ifdef', 0, 'ifndef', 0, 'else', 0
	db	'elif', 0, 'endif', 0, '#include <', 0, 3Eh, 0, '#include "', 0
	db	'#define ', 0, '#if ', 0, '#ifdef ', 0, '#ifndef ', 0, '#endif '
	db	0, '" {', 0, 7Dh, 0, 'C++', 0, 43h, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 1, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0Dh, 0Dh, 0Eh, 0Eh
	db	0Eh, 9, 7, 8, 0Ch, 0Ch, 3, 0, 5, 6, 0Ah, 0Ah, 0Bh, 0Bh, 0Bh, 0Bh
	db	0, 0, 0, 0, 0, 0, 0, 0, 2Ah, 0, 0, 12h, 13h, 14h, 15h, 16h, 17h
	db	1Ah, 1Bh, 1Ch, 18h, 19h, 8, 9, 0Ah, 0Bh, 0Ch, 0Fh, 10h, 11h, 0Dh
	db	0Eh, '%&(', 27h, 1Dh, 1Eh, 20h, 1Fh, 22h, 21h, 0, 1, 2, 2, 2, 1
	db	1, 1, 1, 1, 1, 1, 1, 1, 1, 90h, 21h, 90h, 20h, 10h, 20h, 10h, 20h
	db	0, 20h, 6, 20h, 6, 20h, 0, 0, 0, 0, 0, 0, 0D1h, 81h, 91h, 80h
	db	91h, 80h, 11h, 80h, 11h, 80h, 1, 80h, 3, 80h, 3, 80h, 1, 80h, 1
	db	80h, 1, 80h, 98h, 1, 98h, 1, 98h, 1, 98h, 1, 98h, 1, 98h, 1, 90h
	db	80h, 90h, 80h, 0F0h, 1, 0F0h, 1, 90h, 1, 90h, 1, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 10h, 20h, 0, 20h, 90h, 1, 80h, 1, 0D0h, 1, 0, 0
	db	10h, 10h, 10h, 20h, 80h, 0, 80h, 80h, 80h, 80h, 40h, 40h, 0, 2Fh
	db	0, 2Fh, 0, 2Fh, 0, 14h, 0, 13h, 0, 13h, 0, 13h, 0, 13h, 0, 13h
	db	0, 13h, 0, 54h, 0, 54h, 0, 'Subscripting', 0, 'Array bounds', 0
	db	13h, 14h, '_stklen', 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0
	db	0, 1, 1, 1, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1
	db	49h, 66h, 0, 'For', 0, 'Do-while', 0, 'While', 0, 'Switch', 0
	db	'Break', 0, 'Continue', 0, 'Return', 0, 'Goto', 0, 0, 25h, 0, 0AFh
	db	0Ah, 52h, 0, 6Fh, 8, 4Dh, 0, 6Fh, 8, 2Ah, 0, 6Fh, 8, 57h, 0, 6Fh
	db	8, 2Ah, 0, 0AFh, 0Ah, 8Eh, 0, 4Fh, 8, 48h, 0, 6Fh, 8, 20h, 0, 0BFh
	db	0Ah, 57h, 0, 9Fh, 8, 4Dh, 0, 9Fh, 8, 25h, 0, 0AFh, 8, 25h, 0, 0FFh
	db	7, 48h, 0, 9Fh, 8, 25h, 0, 2Fh, 8, 5Ch, 0, 6Fh, 8, 20h, 0, 2Fh
	db	8, 6Bh, 0, 9Fh, 8, 61h, 0, 9Fh, 8, 34h, 0, 1Fh, 8, 43h, 0, 9Fh
	db	8, 2Ah, 0, 0FFh, 7, 52h, 0, 9Fh, 8, 7Ah, 0, 9Fh, 8, 39h, 0, 0AFh
	db	8, 34h, 0, 0AFh, 8, 2Fh, 0, 0AFh, 8, 5Ch, 0, 4Fh, 8, 20h, 0, 0AFh
	db	0Ah, 20h, 0, 0AFh, 8, 25h, 0, 0BFh, 0Ah, 2Ah, 0, 0BFh, 0Ah, 2Fh
	db	0, 6Fh, 8, 66h, 0, 6Fh, 8, 75h, 0, 4Fh, 8, 20h, 0, 4Fh, 8, 39h
	db	0, 4Fh, 8, 43h, 0, 4Fh, 8, 61h, 0, 4Fh, 8, 48h, 0, 4Fh, 8, 6Bh
	db	0, 4Fh, 8, 4Dh, 0, 4Fh, 8, 57h, 0, 4Fh, 8, 43h, 0, 1Fh, 8, 34h
	db	0, 9Fh, 8, 70h, 0, 4Fh, 8, 5Ch, 0, 9Fh, 8, 52h, 0, 4Fh, 8, 2Fh
	db	0, 4Fh, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0
	db	0, 0, 2, 8, 0, 0, 0, 0, 0, 0, 0, 0, 3, 4, 0, 0, 0, 0, 0, 0, 0
	db	0, 4, 0Ah, 0, 0, 0, 0, 0, 0, 0, 0, 5, 4, 0, 0, 0, 0, 0, 0, 0, 0
	db	6, 0Ah, 0, 0, 0, 0, 0, 0, 0, 0, 7, 6, 0, 0, 0, 0, 0, 0, 0, 0, 8
	db	0Ch, 0, 0, 0, 0, 0, 0, 0, 0, 9, 0Eh, 0, 0, 0, 0, 0, 0, 0, 0, 0Ah
	db	0Fh, 0, 0, 0, 0, 0, 0, 0, 0, 0Bh, 10h, 0, 0, 0, 0, 0, 0, 0, 0
	db	0Ch, 1, 0, 0, 0, 0, 0, 0, 0, 0, 73h, 40h, 0, 'main', 0, 'static'
	db	0, '_setargv__', 0, '__setargv__', 0, '_setenvp__', 0, '__setenvp__'
	db	0, 0, 0, 0, 0, 0, 16h, 38h, 1Dh, 38h, 1Dh, '8$8', 0, 0, 0, 0, 29h
	db	38h, 0, 0, 0, 0, 0, 0, 0, 0, '18extern', 0, 'static', 0, 'auto'
	db	0, 'typedef', 0, 'register', 0, 9, '?debug', 9, 43h, 20h, 0, 2Bh
	db	0Dh, 0Ah, 9, '?debug', 9, 43h, 20h, 0, 0Dh, 0Ah, 0, 9, 'extrn'
	db	9, 0, 'near', 0, 9, 'publicdll', 9, 0, 9, 'public', 9, 0, 9, 'equ'
	db	9, 's@+', 0, 9, 'equ', 9, 0, 30h, 31h, 0, 9, '?debug', 9, 46h
	db	20h, 0, 64h, 40h, 0, 62h, 40h, 0, 0, '__turboFloat', 0, 0, 0, 1
	db	3, 0, 1, 1, 1, 1, 30h, 30h, 0, 0, 0, 10h, 0, '000', 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20h, 30h, 0, 0, 10h
	db	20h, 0, 0, 0, 30h, 30h, 0, 0, 0, 0, 0, 2, 0, 0, 0, 3, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 40h, 0C0h, 0C0h, 0C0h, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 80h, 0C0h, 0, 0, 40h, 80h
	db	0, 0, 0, 0C0h, 0C0h, 0, 0, 0, 0, 0, 2, 0, 3Ah, 0, 0FFh, 0FFh, 1Eh
	db	0, 1Dh, 0, 22h, 0, 21h, 0, 20h, 0, 1Fh, 0, 1Dh, 0, 1Eh, 0, 20h
	db	0, 1Fh, 0, 22h, 0, 21h, 0, 1, 0, 7, 6, 9, 8, 3, 2, 5, 4, 0Bh, 0Ah
	db	0Dh, 0Ch, 0Fh, 0Eh, 11h, 10h, 13h, 12h, 0, 0, 0, 0, 1, 1, 1, 1
	db	2, 1, 1, 1, 3, 3, 2, 2, 4, 3, 2, 2, 3, 3, 2, 2, 4, 3, 2, 2, 7
	db	7, 2, 4, 8, 7, 2, 4, 9, 9, 2, 4, 0Ah, 0Ah, 2, 8, 0Bh, 0Bh, 2, 0Ah
	db	0Ch, 0Ch, 1, 0, 0Dh, 3, 2, 2, 0Eh, 3, 2, 2, 0Fh, 7, 2, 4, 10h
	db	7, 2, 4, 11h, 11h, 1, 0, 12h, 12h, 1, 0, 13h, 13h, 2, 0, 14h, 14h
	db	2, 0, 15h, 3, 2, 2, 80h, 0FFh, 0FFh, 0FFh, 7Fh, 0, 0, 0, 0, 0
	db	0, 0, 0FFh, 0, 0, 0, 0, 80h, 0FFh, 0FFh, 0FFh, 7Fh, 0, 0, 0, 0
	db	0, 0, 0FFh, 0FFh, 0, 0, 0, 80h, 0FFh, 0FFh, 0FFh, 7Fh, 0, 0, 0
	db	0, 0, 0, 0FFh, 0FFh, 0, 0, 1, 0, 0, 80h, 0FFh, 0FFh, 0FFh, 7Fh
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 2, 2, 2, 2, 2, 2, 3, 3, 2, 2, 2, 33h, 2, 2, 3, 3, 2, 2, 5, 5
	db	0, 6, 6, 6, 6, 6, 6, 7, 7, '3333', 6, 6, 7, 7, '3333', 0, '33333333'
	db	8, 8, 8, '333333333', 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4
	db	4, 4, 4, 4, 4, 4, 4, 0, 2, 2, 2, 2, 2, 2, 3, 3, 2, 2, 2, 33h, 2
	db	2, 3, 3, 2, 33h, 9, 9, 0, 2, 2, 2, 2, 2, 2, 3, 3, 2, 2, 2, 33h
	db	2, 2, 3, 3, 33h, 33h, 9, 9, '333333333333333333333', 0, 0Ah, 0Ah
	db	0Ah, 0Ah, 0Ah, 0Ah, 0Bh, 0Bh, 0Ch, 0Ch, 0Ch, 33h, 0Ah, 33h, 0Eh
	db	0Fh, '3333', 0, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 10h, 10h, 0Ch, 0Ch
	db	0Ch, 33h, 0Ah, 33h, 0Eh, 0Fh, '3333', 0, 33h, 33h, 11h, 11h, 11h
	db	11h, 12h, 12h, 0Ch, 0Ch, 0Ch, '333333333', 0, 33h, 33h, 13h, 14h
	db	13h, 14h, 33h, 33h, 0Ch, 0Ch, 0Ch, '333333333', 0, 33h, 33h, 13h
	db	15h, 13h, 15h, '33333333333333', 0, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah
	db	16h, 16h, '333333333333', 0, 17h, 0Ah, 17h, 0Ah, 17h, 0Ah, 16h
	db	16h, '333333333333', 0, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 18h, 18h
	db	'333333333333', 0, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 18h, 18h, '333333333333'
	db	0, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 18h, 18h, '333333333333', 0, 19h
	db	19h, 19h, 19h, 19h, 19h, 1Ah, 1Ah, 1Bh, 1Bh, 1Bh, 33h, 19h, 19h
	db	1Ah, 1Ah, '3333', 0, 19h, 19h, 19h, 19h, 19h, 19h, 1Ch, 1Ch, 0Dh
	db	0Dh, 0Dh, 33h, 19h, 33h, 1Eh, 1Fh, '3333', 0, 19h, 19h, 19h, 19h
	db	19h, 19h, 20h, 20h, 0Dh, 0Dh, 0Dh, 33h, 19h, 33h, 1Eh, 1Fh, '3333'
	db	0, '!!""""33', 0Dh, 0Dh, 0Dh, '333333333', 0, '#%333333', 0Dh
	db	0Dh, 0Dh, '333333333', 0, '$&333333333333333333', 0, 19h, 19h
	db	19h, 19h, 19h, 19h, '33333333333333', 0, 27h, 19h, 27h, 19h, 27h
	db	19h, '33333333333333', 0, 19h, 19h, 19h, 19h, 19h, 19h, 1Dh, 1Dh
	db	'333333333333', 0, 19h, 19h, 19h, 19h, 19h, 19h, 1Dh, 1Dh, '333333333333'
	db	0, 19h, 19h, 19h, 19h, 19h, 19h, 1Dh, 1Dh, '33333333333333333333333333333333333333333333333333'
	db	'33333333333333333333333333333333333333333333333333', '33333333333333333333333333333333333333333333333333'
	db	'33333333333333333333333333333333333333333333333333', '33333333333333333333333333333333333333333333333333'
	db	'33333333333333((((((((((((((((((((()))))))))))))))', '))))))333333333333333333333'
	db	0, '33*3*3+3333333333333', 0, '33333333333333,33333', 0, '------..///333333333'
	db	0, '------00333333333333', 0, '11111133333333333333333333333333333333333333333333'
	db	'333333333333', 0, '33333333333333333333', 0, '33333333333333332333'
	db	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
	db	'333333333333333333333', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 1, 1, 3, 3, 3, 3, 4, 4, 5, 5, 5, 1, 3, 3, 4, 4
	db	0, 1, 1, 6, 6, 6, 6, 7, 7, 8, 8, 8, 1, 6, 6, 7, 7, 0, 1, 1, 1
	db	1, 1, 1, 0Ah, 0Ah, 0Bh, 0Bh, 0Bh, 1, 1, 1, 0Ah, 0Ah, 0, 1, 1, 1
	db	1, 1, 1, 0Dh, 0Dh, 0Eh, 0Eh, 0Eh, 1, 1, 1, 0Dh, 0Dh, 0, 1, 1, 1
	db	1, 1, 1, 0Ah, 0Ah, 0Bh, 0Bh, 0Bh, 1, 1, 1, 0Ah, 0Ah, 0, 1, 1, 1
	db	1, 1, 1, 0Dh, 0Dh, 0Eh, 0Eh, 0Eh, 1, 1, 1, 0Dh, 0Dh, 0, 0Fh, 0Fh
	db	9, 9, 9, 9, 1, 1, 11h, 11h, 11h, 1, 9, 10h, 1, 1, 0, 0Fh, 0Fh
	db	9, 9, 9, 9, 1, 1, 12h, 12h, 12h, 1, 9, 10h, 1, 1, 0, 16h, 16h
	db	16h, 16h, 16h, 16h, 18h, 18h, 1, 1, 1, 1, 16h, 17h, 18h, 18h, 0
	db	16h, 16h, 16h, 16h, 16h, 16h, 18h, 18h, 2, 1, 1, 1, 16h, 17h, 18h
	db	18h, 0, 16h, 16h, 16h, 16h, 16h, 16h, 18h, 18h, 2, 2, 1, 1, 16h
	db	17h, 18h, 18h, 19h, 19h, 19h, 19h, 19h, 19h, 19h, 19h, 19h, 19h
	db	19h, 19h, 19h, 19h, 19h, 19h, 19h, 0, 1, 1, 1, 1, 1, 1, 13h, 13h
	db	14h, 14h, 14h, 1, 1, 1, 13h, 13h, 0, 1, 1, 1, 1, 1, 1, 15h, 15h
	db	0Ch, 0Ch, 0Ch, 1, 1, 1, 15h, 15h, 0, 0Fh, 0Fh, 9, 9, 9, 9, 1, 1
	db	12h, 12h, 12h, 1, 9, 10h, 1, 1, 0, 0Fh, 0Fh, 9, 9, 9, 9, 1, 1
	db	12h, 12h, 12h, 1, 9, 10h, 1, 1, '__AHSHIFT', 0, 'padd@', 0, 'psub@'
	db	0, 'psba@', 0, 'pada@', 0, 'psbh@', 0, 'psbp@', 0, 'scopy@', 0
	db	'ftol@', 0, 0, 6Ch, 50h, 1, 0, 20h, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 1, 4, 0, 0, 0, 10h, 0, 10h, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 1, 4, 0, 0, 0, 10h, 0, 10h, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 8, 0, 3, 0, 2, 0, 0, 0, 10h, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 8, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	8, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20h, 0
	db	4, 0, 1, 0, 0, 0, 0Ch, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20h, 0, 4
	db	0, 2, 0, 0, 0, 10h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 1
	db	0, 0, 0, 0Ch, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 2, 0, 0
	db	0, 0Ah, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 3, 0, 0, 0, 0Ah
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9, 0, 0, 0, 2, 0, 0, 0, 0Ah, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 9, 0, 0, 0, 2, 0, 0, 0, 0Ah, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 2, 0, 0, 0, 10h, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0Ch, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 1, 0, 0, 0, 2, 0, 0, 0, 10h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	1, 0, 0, 0, 2, 0, 0, 0, 10h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0
	db	0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0
	db	5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0, 6, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 1, 2, 0Eh, 15h
	db	0Ch, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 2, 2, 0Eh, 15h
	db	10h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 2, 2, 0Eh, 15h
	db	10h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 3, 0, 4, 2, 0Eh, 15h
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 3, 0, 5, 2, 0Eh, 15h, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 3, 0, 6, 2, 0Eh, 15h, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 2, 2, 0Eh, 15h, 10h, 0
	db	0, 0, 0, 0, 0, 0, 70h, 50h, 0FEh, 0, 41h, 3, 0, 1, 1, 0Ch, 0Ch
	db	0Ch, 0, 0, 0, 0, 0, 4, 0, 70h, 50h, 0FEh, 0, 0C1h, 3, 0, 2, 2
	db	0Ah, 0Ah, 0Ah, 0, 0, 0, 1, 0, 5, 0, 70h, 50h, 0FEh, 10h, 41h, 3
	db	0, 1, 1, 0Ch, 0Ch, 0Ch, 0, 0, 0, 0, 0, 4, 0, 70h, 50h, 0FEh, 10h
	db	0C1h, 3, 0, 2, 2, 0Ah, 0Ah, 0Ah, 0, 0, 0, 1, 0, 5, 0, 74h, 50h
	db	3, 12h, 0, 3, 0, 4, 4, 0, 0, 0, 0, 0DEh, 0C1h, 0D8h, 0C0h, 0D8h
	db	0, 74h, 50h, 3, 12h, 0, 3, 0, 5, 5, 0, 0, 0, 0, 0DEh, 0C1h, 0D8h
	db	0C0h, 0DCh, 0, 74h, 50h, 3, 12h, 0, 3, 0, 6, 6, 0, 0, 0, 0, 0DEh
	db	0C1h, 0D8h, 0C0h, 0DCh, 0, 79h, 50h, 0FEh, 10h, 41h, 3, 0, 1, 1
	db	0Ch, 0Ch, 0Ch, 0, 0, 0, 10h, 0, 14h, 0, 79h, 50h, 0FEh, 10h, 0C1h
	db	3, 0, 2, 2, 0Ah, 0Ah, 0Ah, 0, 0, 0, 11h, 0, 15h, 0, 7Dh, 50h, 0FEh
	db	0, 41h, 3, 0, 1, 1, 0Ch, 0Ch, 0Ch, 0, 0, 0, 28h, 0, 2Ch, 0, 7Dh
	db	50h, 0FEh, 0, 0C1h, 3, 0, 2, 2, 0Ah, 0Ah, 0Ah, 0, 0, 0, 29h, 0
	db	2Dh, 0, 7Dh, 50h, 0FEh, 0, 41h, 3, 0, 1, 1, 0Ch, 0Ch, 0Ch, 0, 0
	db	0, 28h, 0, 2Ch, 0, 7Dh, 50h, 0FEh, 0, 0C1h, 3, 0, 2, 2, 0Ah, 0Ah
	db	0Ah, 0, 0, 0, 29h, 0, 2Dh, 0, 81h, 50h, 3, 2, 0, 3, 0, 4, 4, 0
	db	0, 0, 0, 0DEh, 0E9h, 0D8h, 0E0h, 0D8h, 20h, 81h, 50h, 3, 2, 0
	db	3, 0, 5, 5, 0, 0, 0, 0, 0DEh, 0E9h, 0D8h, 0E0h, 0DCh, 20h, 81h
	db	50h, 3, 2, 0, 3, 0, 6, 6, 0, 0, 0, 0, 0DEh, 0E9h, 0D8h, 0E0h, 0DCh
	db	20h, 86h, 50h, 3, 2, 0, 3, 0, 4, 4, 0, 0, 0, 0, 0DEh, 0E1h, 0D8h
	db	0E8h, 0D8h, 28h, 86h, 50h, 3, 2, 0, 3, 0, 5, 5, 0, 0, 0, 0, 0DEh
	db	0E1h, 0D8h, 0E8h, 0DCh, 28h, 86h, 50h, 3, 2, 0, 3, 0, 6, 6, 0
	db	0, 0, 0, 0DEh, 0E1h, 0D8h, 0E8h, 0DCh, 28h, 8Ch, 50h, 0FEh, 0
	db	41h, 3, 0, 1, 1, 0Ch, 0Ch, 0Ch, 0, 0, 0, 18h, 0, 1Ch, 0, 8Ch, 50h
	db	0FEh, 0, 0C1h, 3, 0, 2, 2, 0Ah, 0Ah, 0Ah, 0, 0, 0, 19h, 0, 1Dh
	db	0, 90h, 50h, 2, 10h, 0, 3, 0, 1, 1, 1, 1Bh, 1, 0, 0F6h, 0, 28h
	db	0, 0, 0, 90h, 50h, 2, 10h, 0, 3, 0, 2, 2, 9, 19h, 9, 1, 0, 0, 28h
	db	0, 0, 0, 95h, 50h, 3, 12h, 0, 3, 0, 4, 4, 0, 0, 0, 0, 0DEh, 0C9h
	db	0D8h, 0C8h, 0D8h, 8, 95h, 50h, 3, 12h, 0, 3, 0, 5, 5, 0, 0, 0
	db	0, 0DEh, 0C9h, 0D8h, 0C8h, 0DCh, 8, 95h, 50h, 3, 12h, 0, 3, 0
	db	6, 6, 0, 0, 0, 0, 0DEh, 0C9h, 0D8h, 0C8h, 0DCh, 8, 9Ah, 50h, 2
	db	0, 0, 3, 0, 1, 1, 9, 1Ch, 1, 0, 0F6h, 0, 38h, 0, 0, 0, 9Ah, 50h
	db	2, 0, 0, 3, 0, 2, 2, 9, 1Ah, 9, 1, 0F7h, 0, 38h, 0, 0, 0, 9Fh
	db	50h, 3, 2, 0, 3, 0, 4, 4, 0, 0, 0, 0, 0DEh, 0F9h, 0D8h, 0F0h, 0D8h
	db	30h, 9Fh, 50h, 3, 2, 0, 3, 0, 5, 5, 0, 0, 0, 0, 0DEh, 0F9h, 0D8h
	db	0F0h, 0DCh, 30h, 9Fh, 50h, 3, 2, 0, 3, 0, 6, 6, 0, 0, 0, 0, 0DEh
	db	0F9h, 0D8h, 0F0h, 0DCh, 30h, 0A4h, 50h, 3, 2, 0, 3, 0, 4, 4, 0
	db	0, 0, 0, 0DEh, 0F1h, 0D8h, 0F8h, 0D8h, 38h, 0A4h, 50h, 3, 2, 0
	db	3, 0, 5, 5, 0, 0, 0, 0, 0DEh, 0F1h, 0D8h, 0F8h, 0DCh, 38h, 0A4h
	db	50h, 3, 2, 0, 3, 0, 6, 6, 0, 0, 0, 0, 0DEh, 0F1h, 0D8h, 0F8h, 0DCh
	db	38h, 9Bh, 50h, 2, 0, 0, 3, 0, 1, 1, 9, 1Ch, 9, 1, 0F6h, 0, 30h
	db	0, 0, 0, 9Bh, 50h, 2, 0, 0, 3, 0, 2, 2, 9, 1Ah, 9, 1, 0F7h, 0
	db	30h, 0, 0, 0, 9Bh, 50h, 2, 0, 0, 3, 0, 1, 1, 9, 1Ch, 1, 1, 0F6h
	db	0, 30h, 0, 0, 0, 9Bh, 50h, 2, 0, 0, 3, 0, 2, 2, 9, 1Ah, 0Bh, 2
	db	0F7h, 0, 30h, 0, 0, 0, 9Ah, 50h, 2, 0, 0, 3, 0, 1, 1, 9, 1Ch, 1
	db	0, 0F6h, 0, 38h, 0, 0, 0, 9Ah, 50h, 2, 0, 0, 3, 0, 2, 2, 9, 1Ah
	db	0Bh, 2, 0F7h, 0, 38h, 0, 0, 0, 0AAh, 50h, 0FEh, 0, 1, 3, 0, 1
	db	1, 1Eh, 7, 0Ch, 0, 0, 0, 0, 0, 20h, 0, 0AAh, 50h, 0FEh, 0, 1, 3
	db	0, 2, 2, 1Dh, 7, 0Ah, 0, 0, 0, 1, 0, 20h, 0, 0AEh, 50h, 0FEh, 0
	db	1, 3, 0, 1, 1, 1Eh, 7, 0Ch, 0, 0, 0, 0, 0, 28h, 0, 0AEh, 50h, 0FEh
	db	0, 1, 3, 0, 2, 2, 1Dh, 7, 0Ah, 0, 0, 0, 1, 0, 28h, 0, 0B2h, 50h
	db	0FEh, 0, 1, 3, 0, 1, 1, 1Eh, 7, 0Ch, 0, 0, 0, 0, 0, 38h, 0, 0B2h
	db	50h, 0FEh, 0, 1, 3, 0, 2, 2, 1Dh, 7, 0Ah, 0, 0, 0, 1, 0, 38h, 0
	db	0B6h, 50h, 0FEh, 10h, 41h, 3, 0, 1, 1, 0Ch, 0Ch, 0Ch, 0, 0, 0
	db	20h, 0, 24h, 0, 0B6h, 50h, 0FEh, 10h, 41h, 3, 0, 2, 2, 0Ah, 0Ah
	db	0Ah, 0, 0, 0, 21h, 0, 25h, 0, 0BAh, 50h, 0FEh, 10h, 41h, 3, 0
	db	1, 1, 0Ch, 0Ch, 0Ch, 0, 0, 0, 8, 0, 0Ch, 0, 0BAh, 50h, 0FEh, 10h
	db	41h, 3, 0, 2, 2, 0Ah, 0Ah, 0Ah, 0, 0, 0, 9, 0, 0Dh, 0, 0BDh, 50h
	db	0FEh, 10h, 41h, 3, 0, 1, 1, 0Ch, 0Ch, 0Ch, 0, 0, 0, 30h, 0, 34h
	db	0, 0BDh, 50h, 0FEh, 10h, 41h, 3, 0, 2, 2, 0Ah, 0Ah, 0Ah, 0, 0
	db	0, 31h, 0, 35h, 0, 0C1h, 50h, 2, 0, 1, 3, 0, 1, 1, 0Ch, 0, 0Ch
	db	0, 0F6h, 0, 18h, 0, 0, 0, 0C1h, 50h, 2, 0, 1, 3, 0, 2, 2, 0Ah
	db	0, 0Ah, 0, 0F7h, 0, 18h, 0, 0, 0, 0C5h, 50h, 3, 2, 0, 3, 0, 6
	db	6, 0, 0, 0, 0, 0D9h, 0E0h, 0, 0, 0, 0, 0CAh, 50h, 0FEh, 0, 1, 3
	db	0, 1, 1, 0Ch, 0, 0Ch, 0, 0F6h, 0, 10h, 0, 0, 0, 0CAh, 50h, 0FEh
	db	0, 1, 3, 0, 2, 2, 0Ah, 0, 0Ah, 0, 0F7h, 0, 10h, 0, 0, 0, 0CEh
	db	50h, 0FEh, 0, 1, 3, 0, 2, 2, 1Dh, 7, 0Ah, 0, 0, 0, 1, 0, 18h, 0
	db	0D2h, 50h, 0FEh, 0, 1, 3, 0, 2, 2, 1Dh, 7, 0Ah, 0, 0, 0, 1, 0
	db	10h, 0, 0D6h, 50h, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0DCh, 50h, 0FFh, 0, 1, 3, 0, 1, 1, 0Ch, 0, 0Ch, 0, 0, 0
	db	0, 0, 0, 0, 0DCh, 50h, 0FFh, 0, 1, 3, 0, 2, 2, 0Ah, 0, 0Ah, 0
	db	0, 0, 0, 0, 0, 0, 0E0h, 50h, 0FFh, 0, 1, 3, 0, 1, 1, 0Ch, 0, 0Ch
	db	0, 0, 0, 0, 0, 0, 0, 0E0h, 50h, 0FFh, 0, 1, 3, 0, 2, 2, 0Ah, 0
	db	0Ah, 0, 0, 0, 0, 0, 0, 0, 0E4h, 50h, 3, 2, 0, 3, 0, 4, 2, 0, 0
	db	0, 0, 0, 0, 0, 0, 0DFh, 0, 0E4h, 50h, 3, 2, 0, 3, 0, 5, 2, 0, 0
	db	0, 0, 0, 0, 0, 0, 0DBh, 0, 0E4h, 50h, 3, 2, 0, 3, 0, 6, 5, 0, 0
	db	0, 0, 0, 0, 0, 0, 0DFh, 28h, 0E9h, 50h, 3, 6, 0, 3, 0, 2, 4, 0
	db	0, 0, 0, 0, 0, 0, 0, 0DFh, 18h, 0E9h, 50h, 3, 6, 0, 3, 0, 3, 5
	db	0, 0, 0, 0, 0, 0, 0, 0, 0DBh, 18h, 0E9h, 50h, 3, 6, 0, 3, 0, 5
	db	6, 0, 0, 0, 0, 0, 0, 0, 0, 0DFh, 38h, 0EFh, 50h, 3, 6, 0, 3, 0
	db	2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0DFh, 10h, 0EFh, 50h, 3, 6, 0, 3
	db	0, 3, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0DBh, 18h, 0EFh, 50h, 3, 6, 0
	db	3, 0, 5, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0F4h, 50h, 3, 2, 0, 0
	db	0, 4, 4, 0, 0, 0, 0, 0, 0, 0D9h, 0C0h, 0D9h, 0, 0F4h, 50h, 3, 2
	db	0, 0, 0, 5, 5, 0, 0, 0, 0, 0, 0, 0D9h, 0C0h, 0DDh, 0, 0F4h, 50h
	db	3, 2, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0D9h, 0C0h, 0DBh, 28h, 0F8h
	db	50h, 3, 6, 0, 3, 0, 4, 4, 0, 0, 0, 0, 0, 0, 0DDh, 0D0h, 0D9h, 10h
	db	0F8h, 50h, 3, 6, 0, 3, 0, 5, 5, 0, 0, 0, 0, 0, 0, 0DDh, 0D0h, 0DDh
	db	10h, 0FCh, 50h, 3, 6, 0, 3, 0, 4, 4, 0, 0, 0, 0, 0, 0, 0DDh, 0D8h
	db	0D9h, 18h, 0FCh, 50h, 3, 6, 0, 3, 0, 5, 5, 0, 0, 0, 0, 0, 0, 0DDh
	db	0D8h, 0DDh, 18h, 0FCh, 50h, 3, 6, 0, 3, 0, 6, 6, 0, 0, 0, 0, 0
	db	0, 0DDh, 0D8h, 0DBh, 38h, 0, 0, 0, 0, 0, 3, 0, 0, 0, 9, 0, 9, 1
	db	0, 0, 0, 0, 0, 0, 1, 51h, 2, 0, 40h, 0, 0, 2, 2, 0Bh, 1, 0, 0
	db	0, 0, 0, 0, 0, 0, 1, 51h, 2, 0, 40h, 0, 0, 2, 2, 0Bh, 9, 0, 0
	db	0, 0, 0, 0, 0, 0, 5, 51h, 2, 0, 40h, 0, 0, 2, 2, 1, 0Bh, 1, 0
	db	0, 0, 0, 0, 0, 0, 5, 51h, 2, 0, 40h, 0, 0, 2, 2, 9, 0Bh, 9, 0
	db	0, 0, 0, 0, 0, 0, 8, 51h, 2, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0Ch, 51h, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0Ah, 0, 9Ch, 0
	db	0, 0, 0, 0, 12h, 51h, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0Ah, 0, 9Dh, 0
	db	0, 0, 0, 0, 17h, 51h, 2, 0, 4, 4, 0, 2, 2, 0Ah, 0, 9, 0, 0FFh
	db	0, 10h, 0, 0, 0, 17h, 51h, 2, 0, 4, 4, 0, 2, 2, 10h, 10h, 9, 0
	db	0FFh, 0, 18h, 0, 0, 0, 17h, 51h, 1, 9, 4, 4, 0, 2, 0, 0, 0, 9
	db	0, 0, 0, 0, 0, 0, 0, 17h, 51h, 3, 9, 4, 4, 0, 2, 0, 0, 0, 9, 0
	db	0, 0, 0, 0, 0, 0, 1Ch, 51h, 2, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 1Fh, 51h, 1, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 1Ch, 51h, 2, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 1Ch, 51h, 2, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	22h, 51h, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0C9h, 0, 0, 0, 0, 0
	db	28h, 51h, 0FFh, 0, 0, 0, 0, 2, 2, 0, 0, 10h, 0, 0, 0, 0, 0, 0
	db	0, 2Ch, 51h, 0FEh, 40h, 40h, 4, 0, 1, 1, 0Ch, 0Ch, 0, 0, 0, 0
	db	38h, 0, 3Ch, 0, 2Ch, 51h, 0FEh, 40h, 0C0h, 4, 0, 2, 2, 0Ah, 0Ah
	db	0, 0, 0, 0, 39h, 0, 3Dh, 0, 30h, 51h, 3, 2, 0, 4, 0, 4, 4, 0, 0
	db	0, 0, 0DEh, 0D9h, 0D8h, 0D8h, 0D8h, 18h, 30h, 51h, 3, 2, 0, 4
	db	0, 5, 5, 0, 0, 0, 0, 0DEh, 0D9h, 0D8h, 0D8h, 0DCh, 18h, 30h, 51h
	db	3, 2, 0, 4, 0, 6, 6, 0, 0, 0, 0, 0DEh, 0D9h, 0D8h, 0D8h, 0DCh
	db	18h, 36h, 51h, 0FEh, 40h, 40h, 4, 0, 1, 1, 0Ch, 0Ch, 0, 0, 0, 0
	db	84h, 0, 0A8h, 0, 36h, 51h, 0FEh, 40h, 40h, 4, 0, 2, 2, 0Ah, 0Ah
	db	0, 0, 0, 0, 85h, 0, 0A9h, 0, 3Bh, 51h, 3, 2, 0, 4, 0, 4, 4, 0
	db	0, 0, 0, 0D9h, 0E4h, 0, 0, 0, 0, 3Bh, 51h, 3, 2, 0, 4, 0, 5, 5
	db	0, 0, 0, 0, 0D9h, 0E4h, 0, 0, 0, 0, 3Bh, 51h, 3, 2, 0, 4, 0, 6
	db	6, 0, 0, 0, 0, 0D9h, 0E4h, 0, 0, 0, 0, 40h, 51h, 3, 2, 0, 0, 0
	db	4, 0, 0, 0, 0, 0, 0D9h, 0EEh, 0, 0, 0, 0, 45h, 51h, 3, 2, 0, 0
	db	0, 4, 0, 0, 0, 0, 0, 0D9h, 0E8h, 0, 0, 0, 0, 0F4h, 50h, 3, 2, 0
	db	0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0D9h, 0C0h, 0, 0, 4Ah, 51h, 3, 2
	db	0, 0, 0, 6, 6, 0, 0, 0, 0, 0DDh, 0C0h, 0, 0, 0, 0, 50h, 51h, 3
	db	2, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0D9h, 0F6h, 0, 0, 0, 0, 57h, 51h
	db	3, 2, 0, 3, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0DFh, 0E0h, 0DDh, '8]Q'
	db	2, 2, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0DDh, 0D8h, 0, 0, 0, 0, 6Bh, 51h
	db	2, 2, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0D9h, 0C9h, 0, 0, 0, 0, 79h, 51h
	db	4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0C8h, 0, 0, 0, 0, 0, 7Fh, 51h
	db	0FFh, 40h, 40h, 0, 0, 0, 1, 0Ch, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7Fh
	db	51h, 0FFh, 40h, 40h, 0, 0, 0, 2, 0Ah, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	84h, 51h, 2, 0, 0, 3, 0, 2, 2, 0, 0, 0Ah, 0, 8Dh, 0, 0, 0, 0, 0
	db	88h, 51h, 2, 0, 0, 0, 0, 2, 3, 0, 0, 0, 0, 0C4h, 0, 0, 0, 0, 0
	db	8Ch, 51h, 0FEh, 0, 40h, 3, 0, 1, 1, 0Ch, 0Ch, 0Ch, 0, 0, 0, 0
	db	0, 0, 0, 8Ch, 51h, 0FEh, 0, 40h, 3, 0, 2, 2, 0Ah, 0Ah, 10h, 0
	db	0, 0, 0, 0, 0, 0, 8Ch, 51h, 0FEh, 0, 41h, 3, 0, 2, 2, 10h, 10h
	db	10h, 0, 0, 0, 0, 0, 0, 0, 90h, 51h, 0FEh, 0, 0, 3, 0, 2, 2, 0Ah
	db	0Ah, 0Ah, 0, 0, 0, 85h, 0, 0, 0, 8Ch, 51h, 0FEh, 4, 40h, 3, 0
	db	1, 1, 0Ch, 0Ch, 0Ch, 0, 0, 0, 0, 0, 0, 0, 8Ch, 51h, 0FEh, 4, 40h
	db	3, 0, 2, 2, 10h, 10h, 10h, 0, 0, 0, 0, 0, 0, 0, 8Ch, 51h, 0FEh
	db	4, 40h, 3, 0, 3, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8Ch, 51h, 0FEh
	db	4, 0, 3, 0, 4, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8Ch, 51h, 0FEh
	db	4, 0, 3, 0, 5, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8Ch, 51h, 0FEh
	db	4, 0, 3, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 95h, 51h, 1, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CAh, 0, 0CBh, 0, 95h, 51h, 1
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0C2h, 0, 0C3h, 0, 99h, 51h
	db	1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CFh, 0, 0, 0, 0, 0, 1Ch, 51h
	db	2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 71h, 50h, 4
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9Eh, 51h, 1, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0FAh, 0, 0, 0, 0, 0, 0A2h, 51h, 1, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0FBh, 0, 0, 0, 0, 0, 0A6h, 51h, 1, 0
	db	0, 0, 0, 0, 0, 0, 0, 9, 0, 9Fh, 0, 0, 0, 0, 0, 0ABh, 51h, 1, 0
	db	0, 0, 0, 0, 0, 2, 0, 9, 0, 9Eh, 0, 0, 0, 0, 0, 8Ch, 51h, 1, 0
	db	1, 3, 0, 2, 1, 0Ch, 0, 1Fh, 0, 98h, 0, 0, 0, 0, 0, 0B0h, 51h, 1
	db	0, 1, 3, 0, 2, 1, 1, 0, 9, 0, 98h, 0, 0, 0, 0, 0, 0B4h, 51h, 1
	db	0, 1, 3, 0, 3, 2, 9, 0, 9, 1, 99h, 0, 0, 0, 0, 0, 0, 0, 0, 8, 0
	db	4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 4, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
	db	0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 20h, 4, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 2, 0, 4, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 20h, 4, 0, 0, 2, 9, 0Bh, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 20h, 4, 0, 0, 2, 0Dh, 0Fh, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 20h, 4, 0, 0, 2, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 20h, 4, 0, 0, 2, 0Bh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	20h, 4, 0, 0, 2, 0Fh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20h
	db	4, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20h, 4, 0
	db	0, 1, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20h, 4, 0, 0, 1
	db	5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20h, 4, 0, 0, 1, 7, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20h, 4, 0, 0, 2, 0Dh, 15h
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20h, 4, 0, 0, 2, 11h, 15h
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20h, 4, 0, 0, 2, 12h, 15h
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20h, 4, 0, 0, 2, 12h, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20h, 4, 0, 2, 0, 0, 0, 9, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 20h, 4, 0, 2, 0, 0, 0, 0Bh, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 20h, 4, 0, 2, 0, 0, 0, 0Fh, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 20h, 4, 0, 2, 0, 0, 0, 0Dh, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 20h, 4, 0, 2, 0, 0, 0, 12h, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 20h, 4, 0, 2, 0, 0, 0, 15h, 0, 0, 0, 0, 0, 0, 0
	db	0B8h, 51h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0F3h, 0, 0, 0, 0, 0
	db	0BCh, 51h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0F3h, 0, 0, 0, 0, 0
	db	0C1h, 51h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0F2h, 0, 0, 0, 0, 0
	db	0C7h, 51h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0AEh, 0, 0, 0, 0, 0
	db	0CDh, 51h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0A4h, 0, 0, 0, 0, 0
	db	0D3h, 51h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0A5h, 0, 0, 0, 0, 0
	db	0D9h, 51h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0A6h, 0, 0, 0, 0, 0
	db	0DFh, 51h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0AAh, 0, 0, 0, 0, 0
	db	0E5h, 51h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0ABh, 0, 0, 0, 0, 0
	db	0EBh, 51h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0FDh, 0, 0, 0, 0, 0
	db	0EFh, 51h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0FCh, 0, 0, 0, 0, 0
	db	0F3h, 51h, 0FEh, 0, 1, 3, 0, 2, 2, 1Dh, 7, 0Ah, 0, 0, 0, 1, 0
	db	0, 0, 0F7h, 51h, 0FEh, 0, 1, 3, 0, 2, 2, 1Dh, 7, 0Ah, 0, 0, 0
	db	1, 0, 8, 0, 0FBh, 51h, 3, 2, 0, 3, 0, 6, 6, 0, 0, 0, 0, 0D9h, 0E1h
	db	0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 4, 0, 8, 0, 10h, 0, 20h, 0, 40h
	db	0, 80h, 0, 1, 0, 55h, 7, 4, 0, 0FFh, 0, 10h, 0, 10h, 3, 40h, 0
	db	55h, 0FFh, 0, 1, 0, 2, 0, 4, 0, 8, 0, 10h, 0, 20h, 0, 40h, 0, 80h
	db	54h, 7, 50h, 7, 0FCh, 0, 0F0h, 0, 15h, 7, 3Fh, 0, 55h, 0, 0, 3
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1
	db	1, 1, 1, 1, 1, 1, 0, 0, 1, 0, 1, 1, 0, 0, 4, 0, 1, 0, 55h, 10h
	db	1, 0, 10h, 0, 0, 0Fh, 9, 0, 0, 0Fh, 0Fh, 0Fh, 1Eh, 27h, '16BDFJLN'
	db	9Bh, 1Eh, 27h, '16BDFJLN', 0, 0, 0, 0, 0, 0, 1Eh, 27h, 0, 0, 0
	db	0, 0, 0, 0, 27h, 1Eh, 50h, 53h, 0, 15h, 0, 0, 0, 0, 0, 0, 0, 0
	db	1, 1, 1, 1, 2, 2, 3, 4, 5, 1, 1, 1, 2, 2, 0, 1, 1, 1, 1, 0, 0
	db	0, 1, 1, 1, 1, 1, 1, 2, 3, 4, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 'nop'
	db	0, 'add', 0, 'fadd', 0, 'adc', 0, 'sub', 0, 'fsub', 0, 'fsubr'
	db	0, 'sbb', 0, 'imul', 0, 'fmul', 0, 'idiv', 0, 'fdiv', 0, 'fdivr'
	db	0, 'shl', 0, 'shr', 0, 'sar', 0, 'and', 0, 6Fh, 72h, 0, 'xor'
	db	0, 'neg', 0, 'fchs', 0, 'not', 0, 'rcr', 0, 'rcl', 0, 'fwait'
	db	0, 'inc', 0, 'dec', 0, 'fild', 0, 'fistp', 0, 'fist', 0, 'fld'
	db	0, 'fst', 0, 'fstp', 0, 'out', 0, 69h, 6Eh, 0, 'int', 0, 'pushf'
	db	0, 'popf', 0, 'call', 0, 64h, 77h, 0, 64h, 62h, 0, 'leave', 0
	db	'pop', 0, 'cmp', 0, 'fcomp', 0, 'test', 0, 'ftst', 0, 'fldz', 0
	db	'fld1', 0, 'ffree', 0, 'fdecsp', 0, 'fstsw', 0, 'fstp    st(0)'
	db	0, 'fxch    st(1)', 0, 'enter', 0, 'push', 0, 'lea', 0, 'les'
	db	0, 'mov', 0, 'xchg', 0, 'ret', 0, 'iret', 0, 'cli', 0, 'sti', 0
	db	'lahf', 0, 'sahf', 0, 'cbw', 0, 'cwd', 0, 'rep', 0, 'repz', 0
	db	'repnz', 0, 'scasb', 0, 'movsb', 0, 'movsw', 0, 'cmpsb', 0, 'stosb'
	db	0, 'stosw', 0, 'std', 0, 'cld', 0, 'rol', 0, 'ror', 0, 'fabs'
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 1, 1, 1, 1, 1, 1, 2, 2, 1, 1, 1, 1, 1, 1, 2, 2, 2, 1, 1, 1
	db	1, 1, 1, 2, 2, 2, 2, 5, 5, 1, 1, 1, 1, 2, 2, 5, 5, 2, 1, 1, 1
	db	2, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5
	db	5, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1
	db	1, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1
	db	1, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 0ABh, 52h, 0ABh, 52h
	db	0B2h, 52h, 0B8h, 52h, 0BFh, 52h, 0C5h, 52h, 0CCh, 52h, 0CCh, 52h
	db	0D3h, 52h, 0DAh, 52h, 0Ah, 0Bh, 5, 4, 9, 8, 0Ah, 0Bh, 3, 2, 7
	db	6, 'lxmul@', 0, 'ldiv@', 0, 'ludiv@', 0, 'lmod@', 0, 'lumod@'
	db	0, 'lxlsh@', 0, 'lxrsh@', 0, 'lxursh@', 0, 'pcmp@', 0, '_TEXT'
	db	0, '_stklen', 0, '__brklvl', 0, 'overflow@', 0, 'spush@', 0, 'scopy@'
	db	0, 4Eh, 5Fh, 0, 46h, 5Fh, 0, '__AHSHIFT', 0, 'pdea@', 0, 'pina@'
	db	0, 0, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0, 0, 0
	db	0FFh, 0FFh, 0FFh, 5, 4, 0FFh, 0FFh, 9, 8, 0Ah, 0Bh, 0FFh, 0FFh
	db	0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
	db	0, 'ZSlxmul@', 0, 0, 'N_CHKSTK@', 0, 'F_CHKSTK@', 0, 0, 10h, 10h
	db	3, 0, 3, 40h, 0, 0AAh, 0, 55h, 0, 0, 0, 0, 0, 0FFh, 0FFh, 0, 0
	db	0D0h, 53h, 0D4h, 53h, 0D7h, 53h, 0DAh, 53h, 0DDh, 53h, 0E0h, 53h
	db	0E4h, 53h, 0E8h, 53h, 0ECh, 53h, 0F0h, 53h, 0F3h, 53h, 0F7h, 53h
	db	0FAh, 53h, 0FEh, 53h, 1, 54h, 5, 54h, 8, 54h, 0Ch, 54h, 0Fh, 54h
	db	13h, 54h, 19h, 'T T%T', 0, 0EBh, 7Ch, 7Fh, 'rw~}vsturspqxyz{'
	db	0E1h, 0E0h, 0E3h, 0E2h, 'jmp', 0, 6Ah, 6Ch, 0, 6Ah, 67h, 0, 6Ah
	db	62h, 0, 6Ah, 61h, 0, 'jle', 0, 'jge', 0, 'jbe', 0, 'jae', 0, 6Ah
	db	65h, 0, 'jne', 0, 6Ah, 63h, 0, 'jnc', 0, 6Ah, 6Fh, 0, 'jno', 0
	db	6Ah, 73h, 0, 'jns', 0, 6Ah, 70h, 0, 'jnp', 0, 'loopz', 0, 'loopnz'
	db	0, 'jcxz', 0, 'loop', 0, 3Ah, 0Dh, 0Ah, 0, 9, '?debug', 9, 4Ch
	db	20h, 0, 64h, 77h, 9, 0, 'short ', 0, 'near ptr ', 0, 'far ptr '
	db	0, 9, 40h, 40h, 0, 9, 'jmp', 9, 0, '[bp', 0, 0, 1, 0, 0, 0, 7
	db	0, 6, 0, 9, 0, 8, 0, 3, 0, 2, 0, 5, 0, 4, 0, 0Bh, 0, 0Ah, 0, 0Dh
	db	0, 0Ch, 0, 0Fh, 0, 0Eh, 0, 11h, 0, 10h, 0, 13h, 0, 12h, 0, 43h
	db	0, 1Fh, 9, 34h, 0, 2Fh, 9, 2Ah, 0, 2Fh, 9, 39h, 0, 2Fh, 9, 48h
	db	0, 2Fh, 9, 2Fh, 0, 2Fh, 9, 43h, 0, 2Fh, 9, 4Dh, 0, 2Fh, 9, 20h
	db	0, 1Fh, 9, 52h, 0, 2Fh, 9, 57h, 0, 0FFh, 8, 39h, 0, 0AFh, 9, 34h
	db	0, 0AFh, 9, 52h, 0, 0FFh, 8, 57h, 0, 1Fh, 9, 2Fh, 0, 0FFh, 8, 34h
	db	0, 0FFh, 8, 3Eh, 0, 2Fh, 9, 48h, 0, 0AFh, 9, 2Ah, 0, 0FFh, 8, 4Dh
	db	0, 0FFh, 8, 39h, 0, 0FFh, 8, 3Eh, 0, 0FFh, 8, 43h, 0, 0FFh, 8
	db	0, 4, 2, 6, 3, 7, 1, 5, 6, 7, 5, 4, '.obj', 0, 'DGROUP@', 0, 'FIARQQ'
	db	0, 'FJARQQ', 0, 'FIERQQ', 0, 'FISRQQ', 0, 'FJSRQQ', 0, 'FICRQQ'
	db	0, 'FJCRQQ', 0, 'FIDRQQ', 0, 'FIWRQQ', 0, 0C4h, 0C4h, 0, 0C8h
	db	0, 0C4h, 84h, 0CCh, 0CCh, 0C8h, 0C8h, 0C4h, 0, 0, 0, 0, 0C4h, 'TC86 Borland Turbo C++ 2.0'
	db	0, 7Fh, 0, 4Fh, 0Bh, 39h, 0, 5Fh, 0Bh, 2Ah, 0, 5Fh, 0Bh, 3Eh, 0
	db	5Fh, 0Bh, 52h, 0, 5Fh, 0Bh, 2Fh, 0, 5Fh, 0Bh, 4Dh, 0, 5Fh, 0Bh
	db	57h, 0, 5Fh, 0Bh, 48h, 0, 4Fh, 0Bh, 5Ch, 0, 5Fh, 0Bh, 2Ah, 0, 4Fh
	db	0Bh, 57h, 0, 4Fh, 0Bh, 52h, 0, 4Fh, 0Bh, 25h, 0, 4Fh, 0Bh, 20h
	db	0, 5Fh, 0Bh, 66h, 0, 4Fh, 0Bh, 61h, 0, 4Fh, 0Bh, 48h, 0, 5Fh, 0Bh
	db	43h, 0, 5Fh, 0Bh, 5Ch, 0, 4Fh, 0Bh, 20h, 0, 4Fh, 0Bh, 6Bh, 0, 4Fh
	db	0Bh, 75h, 0, 4Fh, 0Bh, 7Ah, 0, 4Fh, 0Bh, 0, 1, 5, 7, 9, 0Ah, 0Bh
	db	9, '?debug', 9, 42h, 0Dh, 0Ah, 0, 9, '?debug', 9, 45h, 0Dh, 0Ah
	db	0, 9, 'mov', 9, 'bx,sp', 0Dh, 0Ah, 0, 9, 'add', 9, 'ss:[bx+', 0
	db	5Dh, 2Ch, 0, 0Dh, 0Ah, 9, 'jmp', 9, 'far ptr ', 0, 0Dh, 0Ah, 9
	db	'jmp', 9, 'near ptr ', 0, '.asm', 0, 9, '.286', 0Dh, 0Ah, 0, 9
	db	'.287', 0Dh, 0Ah, 0, 9, '.286p', 0Dh, 0Ah, 0, 9, 'ifndef', 9, '??version'
	db	0Dh, 0Ah, '?debug', 9, 'macro', 0Dh, 0Ah, 9, 'endm', 0Dh, 0Ah
	db	'publicdll macro', 9, 'name', 0Dh, 0Ah, 9, 'public', 9, 'name'
	db	0Dh, 0Ah, 9, 'endm', 0Dh, 0Ah, '$comm', 9, 'macro', 9, 'name,dist,size,count'
	db	0Dh, 0Ah, 9, 'comm', 9, 'dist name:BYTE:count*size', 0Dh, 0Ah
	db	9, 'endm', 0Dh, 0Ah, 9, 'else', 0Dh, 0Ah, '$comm', 9, 'macro'
	db	9, 'name,dist,size,count', 0Dh, 0Ah, 9, 'comm', 9, 'dist name[size]:BYTE:count'
	db	0Dh, 0Ah, 9, 'endm', 0Dh, 0Ah, 9, 'endif', 0Dh, 0Ah, 9, '?debug'
	db	9, 'S "', 0, 22h, 0Dh, 0Ah, 0, 9, 'group', 9, 0, 9, 'assume', 9
	db	'cs:', 0, ',ds:', 0, 64h, 40h, 9, 'label', 9, 'byte', 0Dh, 0Ah
	db	'd@w', 9, 'label', 9, 'word', 0Dh, 0Ah, 0, 62h, 40h, 9, 'label'
	db	9, 'byte', 0Dh, 0Ah, 'b@w', 9, 'label', 9, 'word', 0Dh, 0Ah, 0
	db	9, '?debug', 9, 'C E9', 0Dh, 0Ah, 0, 73h, 40h, 9, 'label', 9, 'byte'
	db	0Dh, 0Ah, 0, 9, 64h, 62h, 9, 0, 9, 'extrn', 9, 'DGROUP@:word'
	db	0Dh, 0Ah, 0, 9, 'extrn', 9, '__turboFloat:word', 0Dh, 0Ah, 0, 9
	db	'end', 0Dh, 0Ah, 1Ah, 0, 9, 'jmp', 9, 'word ptr cs:@', 0, 40h
	db	43h, 0, '[bx]', 0Dh, 0Ah, 0, 9, 'mov', 9, 'bx,offset ', 0, 9, 'mov'
	db	9, 0, ',cs:DGROUP@', 0Dh, 0Ah, 0, 9, 'jmp', 9, 'word ptr cs:[bx+'
	db	0, 9, 'mov', 9, 'cx,offset $+7', 0Dh, 0Ah, 9, 'push', 9, 63h, 78h
	db	0Dh, 0Ah, 0, 9, 'push', 9, 'offset $+6', 0Dh, 0Ah, 0, 9, '?debug'
	db	9, 43h, 20h, 0, 2Bh, 0Dh, 0Ah, 9, '?debug', 9, 43h, 20h, 0, 'push'
	db	9, 63h, 73h, 0Dh, 0Ah, 9, 'call', 9, 0, 64h, 62h, 9, '0cbh', 0Dh
	db	0Ah, 0, 'FCOMPP', 0Dh, 0Ah, 0, 50h, 9, 'st(', 0, '),st( 0 )', 0Dh
	db	0Ah, 0, 'st(0),st(', 0, 2Ch, 30h, 0Dh, 0Ah, 0, 'ax,ax,', 0, 29h
	db	0, 'seg ', 0, 'byte', 0, 'qword', 0, 'dword', 0, 'tbyte', 0, 'far'
	db	0, 'near', 0, 9, 'comm', 9, 0, 'far ', 0, 'near ', 0, 9, '$comm'
	db	9, 0, 'far,', 0, 'near,', 0, 0, 0FFh, 0FFh, 9Ah, 59h, 87h, 0Bh
	db	9Ah, 59h, 87h, 0Bh, 9Fh, 59h, 87h, 0Bh, 9Fh, 59h, 87h, 0Bh, 9Fh
	db	59h, 87h, 0Bh, 9Fh, 59h, 87h, 0Bh, 9Fh, 59h, 87h, 0Bh, 9Fh, 59h
	db	87h, 0Bh, 0A4h, 59h, 87h, 0Bh, 0AAh, 59h, 87h, 0Bh, 0AAh, 59h
	db	87h, 0Bh, 9Fh, 59h, 87h, 0Bh, 9Fh, 59h, 87h, 0Bh, 9Fh, 59h, 87h
	db	0Bh, 0A4h, 59h, 87h, 0Bh, 0A4h, 59h, 87h, 0Bh, 0, 0, 0, 0, 0B0h
	db	59h, 87h, 0Bh, 9Fh, 59h, 87h, 0Bh, 9Fh, 59h, 87h, 0Bh, 9Fh, 59h
	db	87h, 0Bh, 'byte', 0, 'word', 0, 'dword', 0, 'qword', 0, 'far'
	db	0, 9, 'segment ', 0, 'para', 0, ' public ', 0, 0Dh, 0Ah, 0, 9
	db	'segment', 9, 'virtual', 0Dh, 0Ah, 0, 9, 64h, 62h, 9, 0, ' dup (0)'
	db	0Dh, 0Ah, 0, ' dup (?)', 0Dh, 0Ah, 0, 9, 'assume', 9, 'cs:', 0
	db	9, 'proc', 9, 0, 'near', 0, 9, 'label', 9, 0, 9, 'endp', 0Dh, 0Ah
	db	0, 9, 64h, 77h, 9, 0, 9, 64h, 64h, 9, 0, 40h, 43h, 0, 9, 'label'
	db	9, 'word', 0Dh, 0Ah, 0, 9, 'ends', 0Dh, 0Ah, 0, 98h, 5Ah, 0Ch
	db	0, 1, 0, 5, 0, 0, 0, 0A0h, 5Ah, 5, 0, 1, 0, 5, 0, 0, 0, 0A8h, 5Ah
	db	0Ch, 0, 2, 0, 5, 2, 0, 0, 0B5h, 5Ah, 2, 0, 1, 0, 5, 0, 0, 0, 0C1h
	db	5Ah, 0Ch, 0, 2, 0, 5, 6, 0, 0, 0CEh, 5Ah, 6, 0, 1, 0, 5, 0, 0
	db	0, 0DAh, 5Ah, 0Ch, 0, 0FFh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, '__int__', 0, '__abs__', 0, '__outportb__', 0, '__inportb__'
	db	0, '__outportw__', 0, '__inportw__', 0, '__emit__', 0, 0, 'FIARQQ'
	db	0, 'FJARQQ', 0, 'FIERQQ', 0, 'FISRQQ', 0, 'FJSRQQ', 0, 'FICRQQ'
	db	0, 'FJCRQQ', 0, 'FIDRQQ', 0, 1, 0, 0, 0, 0Ah, 0, 0, 0, 64h, 0
	db	0, 0, 0E8h, 3, 0, 0, 10h, 27h, 0, 0, 0A0h, 86h, 1, 0, 40h, 42h
	db	0Fh, 0, 80h, 96h, 98h, 0, 0, 0, 0, 0, 0, 20h, 0BCh, 0BEh, 19h
	db	40h, 0, 0, 0, 4, 0BFh, 0C9h, 1Bh, 8Eh, 34h, 40h, 9Eh, 0B5h, 70h
	db	2Bh, 0A8h, 0ADh, 0C5h, 9Dh, 69h, 40h, 0D5h, 0A6h, 0CFh, 0FFh, 49h
	db	1Fh, 78h, 0C2h, 0D3h, 40h, 0E0h, 8Ch, 0E9h, 80h, 0C9h, 47h, 0BAh
	db	93h, 0A8h, 41h, 8Eh, 0DEh, 0F9h, 9Dh, 0FBh, 0EBh, 7Eh, 0AAh, 51h
	db	43h, 0C7h, 91h, 0Eh, 0A6h, 0AEh, 0A0h, 19h, 0E3h, 0A3h, 46h, 17h
	db	0Ch, 75h, 81h, 86h, 75h, 76h, 0C9h, 48h, 4Dh, 0E5h, 5Dh, 3Dh, 0C5h
	db	5Dh, 3Bh, 8Bh, 9Eh, 92h, 5Ah, 9Bh, 97h, 20h, 8Ah, 2, 52h, 60h
	db	0C4h, 25h, 75h, 0, '         !!                     ', 1, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 0, 0, 0, 0, 0, 0, 0, 14h, 14h, 14h, 14h, 14h, 14h, 4, 4
	db	4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 0, 0, 0
	db	0, 0, 0, 18h, 18h, 18h, 18h, 18h, 18h, 8, 8, 8, 8, 8, 8, 8, 8
	db	8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 0, 0, 0, 0, 20h, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '2147483648'
	db	0, 0, 'PATH', 0, 2Fh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0
Y0E290	ends

Y13F40	segment byte public 'CODE'
	assume	cs:C13F40
	db	31B0h dup (0)	;@13F40
Y13F40	ends

Y170F0	segment byte public 'CODE'
	assume	cs:C170F0
	db	10h dup (0)	;@170F0
Y170F0	ends

Y17100	segment byte public 'CODE'
	assume	cs:C17100
	db	10A0h dup (0)	;@17100
Y17100	ends

G181A0	segment byte public 'CODE'
	db	'FBOV', 0B0h, 1Dh, 6, 0, 30h, 0C6h, 0, 0, 0BCh, 0, 0, 0	;@181A0
G181A0	ends
	end
