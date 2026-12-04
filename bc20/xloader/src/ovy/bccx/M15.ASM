	.286p
	locals
	public	L10418
	public	L1044C
	public	L104AE
	public	L104FF
	public	L10507
	public	L10957
	public	L15C90
	public	L15CBE
	public	L179A7
	public	L179E9
	public	L181B0
	public	L1CAA2

Y0E290	segment para public 'CODE'
	assume	cs:Y0E290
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
	db	0
SWAP_GROW_FILE_ALLOWED:	add	word ptr [bx+si], ax	;@0E8AB
	add	byte ptr [bx+si], al	;@0E8AD
	add	byte ptr [bx+si], al	;@0E8AF
	add	byte ptr [bp+72h], ah	;@0E8B1
	db	69h, 65h, 6Eh, 64h, 0	; imul sp, word ptr [di+6Eh], 64h	;@0E8B4
	db	76h, 69h	; jbe @@4	;@0E8B9
	db	72h, 74h	; jb @@5+1	;@0E8BB
	db	75h, 61h	; jne @@3	;@0E8BD
	insb	;@0E8BF
	add	byte ptr [bp+di+2Bh], al	;@0E8C0
	sub	ax, word ptr [bx+si]	;@0E8C3
	inc	bx	;@0E8C5
	add	byte ptr [bx+si], al	;@0E8C6
	add	byte ptr [bx+si], al	;@0E8C8
	add	byte ptr [bx+si], al	;@0E8CA
	add	byte ptr [bx+si], al	;@0E8CC
	db	70h, 6Fh	; jo @@6+1	;@0E8CE
	imul	bp, word ptr [bp+74h], 7265h	;@0E8D0
	add	byte ptr [bp+di+74h], dh	;@0E8D5
	popa	;@0E8D8
	db	74h, 69h	; je @@8	;@0E8D9
	arpl	word ptr [bx+si], sp	;@0E8DB
	db	76h, 61h	; jbe @@7	;@0E8DD
	db	72h, 69h	; jb @@9	;@0E8DF
	popa	;@0E8E1
	bound	bp, dword ptr [si+65h]	;@0E8E2
	jae	@@1	;@0E8E5
@@1:	db	66h, 72h, 69h	; jb @@10+1	;@0E8E7
	db	65h, 6Eh	; outs dx, byte ptr gs:[si]	;@0E8EA
	db	64h, 0, 76h, 69h	; add byte ptr [bp+69h], dh	;@0E8EC
	db	72h, 74h	; jb @@12	;@0E8F0
	db	75h, 61h	; jne @@11+1	;@0E8F2
	insb	;@0E8F4
	add	byte ptr [bx+6Fh], al	;@0E8F5
	db	74h, 6Fh	; je @@13	;@0E8F8
	add	byte ptr [bx+di+66h], cl	;@0E8FA
	add	byte ptr [bp+di+77h], dl	;@0E8FD
	db	69h, 74h, 63h, 68h, 0	; imul si, word ptr [si+63h], 68h	;@0E900
	db	57h	; push di	;@0E905
	push	6C69h	;@0E906
	db	65h, 0, 44h, 6Fh	; add byte ptr [si+6Fh], al	;@0E909
	db	2Dh, 77h, 68h	; sub ax, 6877h	;@0E90D
	imul	bp, word ptr [si+65h], 4600h	;@0E910
	outsw	;@0E915
	jb	@@2	;@0E916
@@2:	add	al, 4	;@0E918
	add	al, 4	;@0E91A
	add	al, 4	;@0E91C
	add	al, 4	;@0E91E
@@3:	add	al, byte ptr [bx+si]	;@0E920
	add	al, byte ptr [bx+si]	;@0E922
@@4:	add	byte ptr [bx+si], al	;@0E924
	add	byte ptr [bp+si], al	;@0E926
	add	al, byte ptr [bp+si]	;@0E928
	add	word ptr [bx+di], ax	;@0E92A
	add	word ptr [bx+di], ax	;@0E92C
	add	word ptr [bx+di], ax	;@0E92E
@@5:	add	word ptr [bx+di], ax	;@0E930
	add	word ptr [bx+di], ax	;@0E932
	add	word ptr [bx+si], cx	;@0E934
	or	byte ptr [bx+si], cl	;@0E936
	or	byte ptr [bx+si], cl	;@0E938
	or	byte ptr [bx+si], al	;@0E93A
	add	byte ptr [bx+si], al	;@0E93C
@@6:	add	byte ptr [bx+si], cl	;@0E93E
@@7:	or	byte ptr [bx+si], al	;@0E940
	add	byte ptr [bx+si], al	;@0E942
@@8:	add	byte ptr [bx+si], al	;@0E944
	add	byte ptr [bx+si], al	;@0E946
	or	byte ptr [bx+si], al	;@0E948
@@9:	add	byte ptr [si], al	;@0E94A
	add	byte ptr [bx+si], al	;@0E94C
	add	word ptr [bx+si], ax	;@0E94E
	add	al, 4	;@0E950
@@10:	add	byte ptr [bx+si], al	;@0E952
@@11:	add	byte ptr [bx+si], al	;@0E954
	add	byte ptr [bx+di], al	;@0E956
	add	word ptr [bx+di], ax	;@0E958
	add	byte ptr [bx+di], al	;@0E95A
	add	byte ptr [bx+si], al	;@0E95C
	add	word ptr [bx+di], ax	;@0E95E
	add	ax, 400h	;@0E960
	add	byte ptr [bp+si], al	;@0E963
	push	ax	;@0E965
@@12:	sbb	ax, 1800h	;@0E966
@@13:	adc	byte ptr [si], bl	;@0E969
	add	byte ptr [bx+si], bl	;@0E96B
	add	byte ptr [bx], al	;@0E96D
	add	byte ptr [bp+si], al	;@0E96F
	add	byte ptr [bp+di], al	;@0E971
	add	byte ptr [si], dl	;@0E973
	inc	ax	;@0E975
	sbb	word ptr [bx+si], ax	;@0E976
	add	byte ptr [bx+si], al	;@0E978
	sbb	al, 0	;@0E97A
	sbb	al, 0	;@0E97C
	sbb	al, 0	;@0E97E
	sbb	al, 0	;@0E980
	sbb	al, 0	;@0E982
	sbb	al, 0	;@0E984
	sbb	al, 0	;@0E986
	sbb	al, 0	;@0E988
	sbb	al, 0	;@0E98A
	sbb	al, 0	;@0E98C
	sbb	al, 40h	;@0E98E
	sbb	ax, 1D40h	;@0E990
	push	ax	;@0E993
	sbb	ax, 1C00h	;@0E994
	add	byte ptr [si], bl	;@0E997
	push	ax	;@0E999
	sbb	ax, 1C00h	;@0E99A
	add	byte ptr [si], bl	;@0E99D
	add	byte ptr [si], bl	;@0E99F
	add	byte ptr [si], bl	;@0E9A1
	add	byte ptr [bx+si], bl	;@0E9A3
	add	byte ptr [bp+di], bl	;@0E9A5
	add	byte ptr [si], bl	;@0E9A7
	add	byte ptr [si], bl	;@0E9A9
	add	byte ptr [si], bl	;@0E9AB
	add	byte ptr [si], bl	;@0E9AD
	add	byte ptr [si], bl	;@0E9AF
	add	byte ptr [si], bl	;@0E9B1
	add	byte ptr [si], bl	;@0E9B3
	add	byte ptr [si], bl	;@0E9B5
	inc	ax	;@0E9B7
	sbb	ax, 1D60h	;@0E9B8
	inc	ax	;@0E9BB
	sbb	word ptr [bx+si+1Dh], ax	;@0E9BC
	inc	ax	;@0E9BF
	sbb	ax, 1800h	;@0E9C0
	add	byte ptr [si], bl	;@0E9C3
	pop	ax	;@0E9C5
	sbb	word ptr [bx+si+19h], ax	;@0E9C6
	inc	ax	;@0E9C9
	sbb	word ptr [bx+si+19h], ax	;@0E9CA
	or	word ptr [bp+si], dx	;@0E9CD
	or	word ptr [bp+si], dx	;@0E9CF
	or	word ptr [bp+si], dx	;@0E9D1
	or	word ptr [bp+si], dx	;@0E9D3
	or	word ptr [bp+si], dx	;@0E9D5
	push	cs	;@0E9D7
	sbb	cl, byte ptr ds:[0E1Ah]	;@0E9D8
	sbb	cl, byte ptr ds:[0E1Ah]	;@0E9DC
	sbb	cl, byte ptr ds:[0E1Ah]	;@0E9E0
	sbb	cl, byte ptr ds:[0A1Ah]	;@0E9E4
	sbb	cl, byte ptr [bp+si]	;@0E9E8
	sbb	cl, byte ptr [bp+si]	;@0E9EA
	sbb	cl, byte ptr ds:[101Ah]	;@0E9EC
	xor	byte ptr [bx+si], dl	;@0E9F0
	xor	byte ptr [bx+si], dl	;@0E9F2
	xor	byte ptr [bx+si], al	;@0E9F4
	xor	byte ptr [bp+si], cl	;@0E9F6
	sbb	cl, byte ptr [bp+si]	;@0E9F8
	sbb	dl, byte ptr [bx+si]	;@0E9FA
	xor	byte ptr [bx+si], dl	;@0E9FC
	xor	byte ptr [bx+si], dl	;@0E9FE
	xor	byte ptr [bx+si], dl	;@0EA00
	xor	byte ptr [bx+si], dl	;@0EA02
	xor	byte ptr [bx+si], dl	;@0EA04
	xor	byte ptr [bx+si], dl	;@0EA06
	xor	byte ptr [bx+si], dl	;@0EA08
	xor	byte ptr [bx+si], dl	;@0EA0A
	xor	byte ptr [bx+si], dl	;@0EA0C
	xor	byte ptr [bx+si], dl	;@0EA0E
	xor	byte ptr [bx+si-7FFDh], al	;@0EA10
	add	ax, word ptr [bx+si]	;@0EA14
	add	ax, word ptr [bx+si]	;@0EA16
	add	ax, word ptr [bx+si-7FFDh]	;@0EA18
	add	ax, word ptr [bx+si-7FFDh]	;@0EA1C
	add	ax, word ptr [bx+si]	;@0EA20
	pop	es	;@0EA22
	add	byte ptr [bp+di], al	;@0EA23
	add	byte ptr [bp+di], al	;@0EA25
	add	byte ptr [bp+di], al	;@0EA27
	add	byte ptr [bx+di], al	;@0EA29
	add	byte ptr [bx+si], al	;@0EA2B
	inc	ax	;@0EA2D
	sbb	word ptr [bx+si], ax	;@0EA2E
	add	al, 40h	;@0EA30
	sbb	word ptr [bp+si], cx	;@0EA32
	sbb	al, byte ptr [bx+si+1Dh]	;@0EA34
	or	word ptr [bp+si], dx	;@0EA37
	or	word ptr [bp+si], dx	;@0EA39
	inc	ax	;@0EA3B
	sbb	ax, 1950h	;@0EA3C
	or	word ptr [bp+si], dx	;@0EA3F
	and	byte ptr [bx+si], al	;@0EA41
	and	byte ptr [bx+si], al	;@0EA43
	and	byte ptr [bx+si], al	;@0EA45
	inc	ax	;@0EA47
	sbb	word ptr [bx+di], cx	;@0EA48
	adc	al, byte ptr [bx+si]	;@0EA4A
	add	byte ptr [bx+si], al	;@0EA4C
	add	byte ptr [bx+si], al	;@0EA4E
	add	byte ptr [bx+si], al	;@0EA50
	add	byte ptr [bx+si], al	;@0EA52
	add	byte ptr [bx+si], al	;@0EA54
	add	byte ptr [bx+si], al	;@0EA56
	add	byte ptr [bx+si], al	;@0EA58
	add	byte ptr [bx+si], al	;@0EA5A
	add	byte ptr [bx+si], al	;@0EA5C
	add	byte ptr [bx+si], al	;@0EA5E
	add	byte ptr [bx+si], al	;@0EA60
	add	byte ptr [bx+si], al	;@0EA62
	add	byte ptr [bx+si], al	;@0EA64
	add	byte ptr [bx+si], al	;@0EA66
	add	byte ptr [bx+di+74h], ah	;@0EA68
	je	@@14+1	;@0EA6B
@@14:	bound	sp, dword ptr [bp+si+66h]	;@0EA6D
	add	byte ptr [bp+si+64h], ah	;@0EA70
	db	66h, 1, 62h, 65h	; add dword ptr [bp+si+65h], esp	;@0EA73
	imul	ax, word ptr [bx+di], 6373h	;@0EA77
	jo	@@15	;@0EA7B
	insb	;@0EA7D
@@15:	imul	bp, word ptr [bp+1], 766Ch	;@0EA7E
	arpl	word ptr [bx+di], ax	;@0EA83
	insb	;@0EA85
	db	76h, 63h	; jbe @@22+4	;@0EA86
	add	word ptr [si+76h], bp	;@0EA88
	arpl	word ptr [bx+di], ax	;@0EA8B
	insb	;@0EA8D
	db	76h, 63h	; jbe @@23	;@0EA8E
	add	word ptr [bp+si+65h], si	;@0EA90
	je	@@16	;@0EA93
	outsb	;@0EA95
@@16:	arpl	word ptr [bx+di+1], bp	;@0EA96
	imul	bp, word ptr [bp+6Ch], 6F01h	;@0EA99
	bound	bp, dword ptr [bx+di+1]	;@0EA9E
	outsw	;@0EAA1
	db	66h, 70h, 1	; jo @@17	;@0EAA2
	db	6Fh	; outsw	;@0EAA5
@@17:	db	76h, 6Ch	; jbe @@25	;@0EAA6
	add	word ptr [bx+si+69h], si	;@0EAA8
	outsb	;@0EAAB
	add	byte ptr [bx+6Dh], ch	;@0EAAC
	db	66h, 1, 70h, 61h	; add dword ptr [bx+si+61h], esi	;@0EAAF
	db	64h, 0, 64h, 63h	; add byte ptr [si+63h], ah	;@0EAB3
	db	6Ch	; insb	;@0EAB7
	add	word ptr [bx+di+6Dh], sp	;@0EAB8
	bound	ax, dword ptr [bx+si]	;@0EABB
	popa	;@0EABD
	insw	;@0EABE
	jo	@@18	;@0EABF
@@18:	db	70h, 61h	; jo @@28+1	;@0EAC1
	jb	@@19	;@0EAC3
	popa	;@0EAC5
@@19:	db	73h, 63h	; jae @@30	;@0EAC6
	add	word ptr [bx+di+73h], sp	;@0EAC8
	insw	;@0EACB
	add	byte ptr [bp+si+67h], ah	;@0EACC
	je	@@20+1	;@0EACF
@@20:	db	70h, 72h	; jo @@34	;@0EAD1
	outsw	;@0EAD3
	add	byte ptr [bx+si+72h], dh	;@0EAD4
	outsw	;@0EAD7
	add	byte ptr [bp+di+6Ch], ah	;@0EAD8
	outsb	;@0EADB
	add	byte ptr [bp+di+70h], ah	;@0EADC
	je	@@21+1	;@0EADF
@@21:	db	64h, 65h, 66h, 0, 72h, 6Eh	; add byte ptr [bp+si+6Eh], dh	;@0EAE1
@@22:	db	67h, 1, 64h, 75h, 70h	; add word ptr [ebp+esi+70h], sp	;@0EAE7
	add	word ptr [bx+si+69h], si	;@0EAEC
	popa	;@0EAEF
	add	word ptr [bp+si+76h], si	;@0EAF0
@@23:	insb	;@0EAF3
	add	word ptr [bp+di+69h], si	;@0EAF4
	db	67h, 0, 6Eh, 6Fh	; add byte ptr [esi+6Fh], ch	;@0EAF7
	db	64h, 0, 65h, 66h	; add byte ptr [di+66h], ah	;@0EAFB
	db	66h, 1, 61h, 75h	; add dword ptr [bx+di+75h], esp	;@0EAFF
	jae	@@24+1	;@0EB03
@@24:	imul	bp, word ptr [si+6Ch], 7301h	;@0EB05
	db	75h, 73h	; jne @@37	;@0EB0A
	add	word ptr [bp+si+63h], si	;@0EB0C
	push	7201h	;@0EB0F
	db	70h, 74h	; jo @@38+1	;@0EB12
@@25:	add	word ptr [bp+di+74h], si	;@0EB14
	jbe	@@26	;@0EB17
@@26:	db	76h, 72h	; jbe @@39	;@0EB19
	je	@@27+1	;@0EB1B
@@27:	bound	bp, dword ptr [bx+di+67h]	;@0EB1D
	add	word ptr [di+63h], si	;@0EB20
@@28:	jo	@@29	;@0EB23
@@29:	db	75h, 73h	; jne @@40+1	;@0EB25
	db	65h, 0, 7Ah, 64h	; add byte ptr [bp+si+64h], bh	;@0EB27
@@30:	db	69h, 1, 62h, 63h	; imul ax, word ptr [bx+di], 6362h	;@0EB2B
	jae	@@31+1	;@0EB2F
@@31:	db	73h, 74h	; jae @@41	;@0EB31
	jne	@@32+1	;@0EB33
@@32:	db	65h, 78h, 74h	; js @@42+3	;@0EB35
	db	1, 62h, 66h	; add word ptr [bp+si+66h], sp	;@0EB38
	jae	@@33+1	;@0EB3B
@@33:	db	64h, 70h, 75h	; jo @@43	;@0EB3D
	db	1, 66h, 64h	; add word ptr [bp+64h], sp	;@0EB40
	je	@@34+1	;@0EB43
@@34:	db	65h, 61h	; popa	;@0EB45
	db	73h, 1	; jae @@35+1	;@0EB47
@@35:	push	6469h	;@0EB49
	add	word ptr [bp+63h], bp	;@0EB4C
	db	66h, 1, 6Eh, 63h	; add dword ptr [bp+63h], ebp	;@0EB4F
	db	66h, 1, 69h, 61h	; add dword ptr [bx+di+61h], ebp	;@0EB53
	jae	@@36+1	;@0EB57
@@36:	add	byte ptr [bx+si], al	;@0EB59
	add	byte ptr [bx+si], al	;@0EB5B
	add	byte ptr [bx+si], al	;@0EB5D
	add	byte ptr [bx+si], al	;@0EB5F
	add	byte ptr [bx+si], al	;@0EB61
	add	byte ptr [bx+si], al	;@0EB63
	add	byte ptr [bx+si], al	;@0EB65
	add	byte ptr [bx+si], al	;@0EB67
	add	byte ptr [bx+si], al	;@0EB69
	add	byte ptr [bx+si], al	;@0EB6B
	add	byte ptr [bx+si+3FFFh], al	;@0EB6D
	add	byte ptr [bx+si], al	;@0EB71
	add	byte ptr [bx+si], al	;@0EB73
	add	byte ptr [bx+si], al	;@0EB75
	add	byte ptr [bx+si-4001h], al	;@0EB77
	add	word ptr [bx+di], sp	;@0EB7B
	add	word ptr [bx+di], sp	;@0EB7D
@@37:	add	word ptr [bx+di], sp	;@0EB7F
	add	word ptr [bx+di], sp	;@0EB81
	add	al, byte ptr [bp+si]	;@0EB83
	add	al, byte ptr [bx+si]	;@0EB85
@@38:	or	al, 18h	;@0EB87
	or	al, 0Ch	;@0EB89
	add	byte ptr [bx+si], al	;@0EB8B
@@39:	inc	ax	;@0EB8D
	inc	ax	;@0EB8E
	add	word ptr [bx+si], ax	;@0EB8F
	db	0, 82h, 0, 0	; add byte ptr [bp+si], al	;@0EB91
	db	0, 1	; add byte ptr [bx+di], al	;@0EB95
	add	byte ptr [bx+si], al	;@0EB97
@@40:	add	byte ptr [bp+si], al	;@0EB99
	add	byte ptr [bx+si], al	;@0EB9B
	add	byte ptr [bp+di], al	;@0EB9D
	add	byte ptr [bx+si], al	;@0EB9F
	add	byte ptr [si], al	;@0EBA1
	add	byte ptr [bx+si], al	;@0EBA3
	add	byte ptr [di], al	;@0EBA5
@@41:	add	byte ptr [bx+si], al	;@0EBA7
@@42:	add	byte ptr ds:[0], al	;@0EBA9
	add	byte ptr [bx], al	;@0EBAD
	add	byte ptr [bx+si], al	;@0EBAF
	add	byte ptr [bx+si], cl	;@0EBB1
	add	byte ptr [bx+si], al	;@0EBB3
@@43:	add	byte ptr [bx+di], cl	;@0EBB5
	add	byte ptr [bx+si], al	;@0EBB7
	add	byte ptr [bp+di], cl	;@0EBB9
	add	byte ptr [bx+si], al	;@0EBBB
	add	byte ptr [si], cl	;@0EBBD
	add	byte ptr [bx+si], al	;@0EBBF
	add	byte ptr [di], cl	;@0EBC1
	add	byte ptr [bx+si], al	;@0EBC3
	add	byte ptr ds:[0], cl	;@0EBC5
	add	byte ptr [bx], cl	;@0EBC9
	add	byte ptr [bx+si], al	;@0EBCB
	add	byte ptr [bx+si], dl	;@0EBCD
	add	byte ptr [bx+si], al	;@0EBCF
	add	byte ptr [bx+di], dl	;@0EBD1
	add	byte ptr [bx+si], al	;@0EBD3
	add	byte ptr [bp+si], dl	;@0EBD5
	add	byte ptr [bx+si], al	;@0EBD7
	add	byte ptr [bp+di], dl	;@0EBD9
	add	byte ptr [bx+si], al	;@0EBDB
	add	byte ptr [si], dl	;@0EBDD
	add	byte ptr [bx+si], al	;@0EBDF
	add	byte ptr [di], dl	;@0EBE1
	add	byte ptr [bx+si], al	;@0EBE3
	add	byte ptr ds:[0], dl	;@0EBE5
	add	byte ptr [bx], dl	;@0EBE9
	add	byte ptr [bx+si], al	;@0EBEB
	add	byte ptr [bx+si], bl	;@0EBED
	add	byte ptr [bx+si], al	;@0EBEF
	add	byte ptr [bx+di], bl	;@0EBF1
	add	byte ptr [bx+si], al	;@0EBF3
	add	byte ptr [bp+si], bl	;@0EBF5
	add	byte ptr [bx+si], al	;@0EBF7
	add	byte ptr [bp+di], bl	;@0EBF9
	add	byte ptr [bx+si], al	;@0EBFB
	add	byte ptr [si], bl	;@0EBFD
	add	byte ptr [bx+si], al	;@0EBFF
	add	byte ptr [di], bl	;@0EC01
	add	byte ptr [bx+si], al	;@0EC03
	add	byte ptr ds:[0], bl	;@0EC05
	add	byte ptr [bx], bl	;@0EC09
	add	byte ptr [bx+si], al	;@0EC0B
	add	byte ptr [bx+si], ah	;@0EC0D
	add	byte ptr [bx+si], al	;@0EC0F
	add	byte ptr [bx+di], ah	;@0EC11
	add	byte ptr [bx+si], al	;@0EC13
	add	byte ptr [bp+si], ah	;@0EC15
	add	byte ptr [bx+si], al	;@0EC17
	add	byte ptr [bp+di], ah	;@0EC19
	add	byte ptr [bx+si], al	;@0EC1B
	add	byte ptr [si], ah	;@0EC1D
	add	byte ptr [bx+si], al	;@0EC1F
	add	byte ptr [di], ah	;@0EC21
	add	byte ptr [bx+si], al	;@0EC23
	add	byte ptr ds:[0], ah	;@0EC25
	add	byte ptr [bx], ah	;@0EC29
	add	byte ptr [bx+si], al	;@0EC2B
	add	byte ptr [bx+si], ch	;@0EC2D
	add	byte ptr [bx+si], al	;@0EC2F
	add	byte ptr [bx+di], ch	;@0EC31
	add	byte ptr [bx+si], al	;@0EC33
	add	byte ptr [bp+si], ch	;@0EC35
	add	byte ptr [bx+si], al	;@0EC37
	add	byte ptr [bp+di], ch	;@0EC39
	add	byte ptr [bx+si], al	;@0EC3B
	add	byte ptr [si], ch	;@0EC3D
	add	byte ptr [bx+si], al	;@0EC3F
	add	byte ptr [di], ch	;@0EC41
	add	byte ptr [bx+si], al	;@0EC43
	add	byte ptr ds:[0], ch	;@0EC45
	add	byte ptr [bx], ch	;@0EC49
	add	byte ptr [bx+si], al	;@0EC4B
	add	byte ptr [bx+si], dh	;@0EC4D
	add	byte ptr [bx+si], al	;@0EC4F
	add	byte ptr [di], dh	;@0EC51
	add	byte ptr [bx+si], al	;@0EC53
	add	byte ptr ds:[0], dh	;@0EC55
	add	byte ptr [bx], dh	;@0EC59
	add	byte ptr [bx+si], al	;@0EC5B
	add	byte ptr [bx+si], bh	;@0EC5D
	add	byte ptr [bx+si], al	;@0EC5F
	add	byte ptr [bx+di], bh	;@0EC61
	add	byte ptr [bx+si], al	;@0EC63
	add	byte ptr [bp+si], bh	;@0EC65
	add	byte ptr [bx+si], al	;@0EC67
	add	byte ptr [bp+di], bh	;@0EC69
	add	byte ptr [bx+si], al	;@0EC6B
	add	byte ptr [si], bh	;@0EC6D
	add	byte ptr [bx+si], al	;@0EC6F
	add	byte ptr [di], bh	;@0EC71
	add	byte ptr [bx+si], al	;@0EC73
	add	byte ptr ds:[0], bh	;@0EC75
	add	byte ptr [bx], bh	;@0EC79
	add	byte ptr [bx+si], al	;@0EC7B
	db	0, 40h, 0	; add byte ptr [bx+si], al	;@0EC7D
	db	0, 0	; add byte ptr [bx+si], al	;@0EC80
	inc	cx	;@0EC82
	add	byte ptr [bx+si], al	;@0EC83
	db	0, 42h, 0	; add byte ptr [bp+si], al	;@0EC85
	db	0, 0	; add byte ptr [bx+si], al	;@0EC88
	inc	bx	;@0EC8A
	add	byte ptr [bx+si], al	;@0EC8B
	db	0, 44h, 0	; add byte ptr [si], al	;@0EC8D
	db	0, 0	; add byte ptr [bx+si], al	;@0EC90
	inc	bp	;@0EC92
	add	byte ptr [bx+si], al	;@0EC93
	add	byte ptr [bp], al	;@0EC95
	add	byte ptr [bx+si], al	;@0EC98
	inc	di	;@0EC9A
	add	byte ptr [bx+si], al	;@0EC9B
	db	0, 48h, 0	; add byte ptr [bx+si], cl	;@0EC9D
	db	0, 0	; add byte ptr [bx+si], al	;@0ECA0
	dec	cx	;@0ECA2
	add	byte ptr [bx+si], al	;@0ECA3
	db	0, 4Ah, 0	; add byte ptr [bp+si], cl	;@0ECA5
	db	0, 0	; add byte ptr [bx+si], al	;@0ECA8
	dec	bx	;@0ECAA
	add	byte ptr [bx+si], al	;@0ECAB
	db	0, 4Ch, 0	; add byte ptr [si], cl	;@0ECAD
	db	0, 0	; add byte ptr [bx+si], al	;@0ECB0
	dec	bp	;@0ECB2
	add	byte ptr [bx+si], al	;@0ECB3
	add	byte ptr [bp], cl	;@0ECB5
	add	byte ptr [bx+si], al	;@0ECB8
	dec	di	;@0ECBA
	add	byte ptr [bx+si], al	;@0ECBB
	db	0, 50h, 0	; add byte ptr [bx+si], dl	;@0ECBD
	db	0, 0	; add byte ptr [bx+si], al	;@0ECC0
	push	cx	;@0ECC2
	add	byte ptr [bx+si], al	;@0ECC3
	db	0, 52h, 0	; add byte ptr [bp+si], dl	;@0ECC5
	db	0, 0	; add byte ptr [bx+si], al	;@0ECC8
	push	bx	;@0ECCA
	add	byte ptr [bx+si], al	;@0ECCB
	db	0, 54h, 0	; add byte ptr [si], dl	;@0ECCD
	db	0, 0	; add byte ptr [bx+si], al	;@0ECD0
	push	bp	;@0ECD2
	add	byte ptr [bx+si], al	;@0ECD3
	add	byte ptr [bp], dl	;@0ECD5
	add	byte ptr [bx+si], al	;@0ECD8
	pop	ax	;@0ECDA
	add	byte ptr [bx+si], al	;@0ECDB
	db	0, 59h, 0	; add byte ptr [bx+di], bl	;@0ECDD
	db	0, 0	; add byte ptr [bx+si], al	;@0ECE0
	pop	dx	;@0ECE2
	add	byte ptr [bx+si], al	;@0ECE3
	db	0, 5Bh, 0	; add byte ptr [bp+di], bl	;@0ECE5
	db	0, 0	; add byte ptr [bx+si], al	;@0ECE8
	pop	sp	;@0ECEA
	add	byte ptr [bx+si], al	;@0ECEB
	db	0, 5Dh, 0	; add byte ptr [di], bl	;@0ECED
	db	0, 0	; add byte ptr [bx+si], al	;@0ECF0
	pop	si	;@0ECF2
	add	byte ptr [bx+si], al	;@0ECF3
	db	0, 5Fh, 0	; add byte ptr [bx], bl	;@0ECF5
	db	0, 0	; add byte ptr [bx+si], al	;@0ECF8
	pusha	;@0ECFA
	add	byte ptr [bx+si], al	;@0ECFB
	db	0, 61h, 0	; add byte ptr [bx+di], ah	;@0ECFD
	db	0, 0	; add byte ptr [bx+si], al	;@0ED00
	bound	ax, dword ptr [bx+si]	;@0ED02
	add	byte ptr [bx+si], al	;@0ED04
	arpl	word ptr [bx+si], ax	;@0ED06
	add	byte ptr [bx+si], al	;@0ED08
	db	64h, 0, 0	; add byte ptr [bx+si], al	;@0ED0A
	db	0, 65h, 0	; add byte ptr [di], ah	;@0ED0D
	add	byte ptr [bx+si], al	;@0ED10
	db	66h, 0, 0	; add byte ptr [bx+si], al	;@0ED12
	db	0, 67h, 0	; add byte ptr [bx], ah	;@0ED15
	add	byte ptr [bx+si], al	;@0ED18
	db	68h, 0, 0	; push 0	;@0ED1A
	db	0, 69h, 0	; add byte ptr [bx+di], ch	;@0ED1D
	add	byte ptr [bx+si], al	;@0ED20
	push	0	;@0ED22
	add	byte ptr [bx+si], al	;@0ED24
	imul	ax, word ptr [bx+si], 0	;@0ED26
	db	0, 6Ch, 0	; add byte ptr [si], ch	;@0ED29
	db	0, 0	; add byte ptr [bx+si], al	;@0ED2C
	insw	;@0ED2E
	add	byte ptr [bx+si], al	;@0ED2F
	add	byte ptr [bp], ch	;@0ED31
	add	byte ptr [bx+si], al	;@0ED34
	outsw	;@0ED36
	add	byte ptr [bx+si], al	;@0ED37
	db	0, 70h, 0	; add byte ptr [bx+si], dh	;@0ED39
	db	0, 0	; add byte ptr [bx+si], al	;@0ED3C
	jno	@@44	;@0ED3E
@@44:	add	byte ptr [bx+si], al	;@0ED40
	jb	@@45	;@0ED42
@@45:	add	byte ptr [bx+si], al	;@0ED44
	jae	@@46	;@0ED46
@@46:	mov	ah, 0Bh	;@0ED48
	xchg	word ptr [bp+di], cx	;@0ED4A
	add	byte ptr [bp+si], al	;@0ED4C
	or	byte ptr [si], al	;@0ED4E
	or	al, byte ptr [si]	;@0ED50
	or	al, byte ptr ds:[0E0Ch]	;@0ED52
	db	0Fh, 10h, 1	; movups xmm0, [bx+di]	;@0ED56
	aas	;@0ED59
	or	al, 49h	;@0ED5A
	or	al, 4Eh	;@0ED5C
	or	al, 5Ch	;@0ED5E
	or	al, 62h	;@0ED60
	or	al, 71h	;@0ED62
	or	al, 75h	;@0ED64
	or	al, 82h	;@0ED66
	or	al, 87h	;@0ED68
	or	al, 95h	;@0ED6A
	or	al, 9Bh	;@0ED6C
	or	al, 0A2h	;@0ED6E
	or	al, 0AEh	;@0ED70
	or	al, 0B3h	;@0ED72
	or	al, 0B8h	;@0ED74
	or	al, 0BDh	;@0ED76
	or	al, 0C1h	;@0ED78
	or	al, 0C6h	;@0ED7A
	or	al, 0CEh	;@0ED7C
	or	al, 0E2h	;@0ED7E
	or	al, 0EAh	;@0ED80
	or	al, 0F1h	;@0ED82
	or	al, 82h	;@0ED84
	xor	word ptr [bp+si], si	;@0ED86
	xor	si, word ptr [bx+di]	;@0ED88
	xor	word ptr [bx+di], si	;@0ED8A
	or	word ptr ds:[1817h], dx	;@0ED8C
	sbb	word ptr [bp+si], bx	;@0ED90
	push	ds	;@0ED92
	pop	ds	;@0ED93
	sbb	bx, word ptr [si]	;@0ED94
	sbb	ax, 0C0Bh	;@0ED96
	or	ax, 0F0Eh	;@0ED99
	adc	byte ptr [si], dl	;@0ED9C
	adc	ax, 1211h	;@0ED9E
	adc	sp, word ptr [si]	;@0EDA1
	and	ax, 2627h	;@0EDA3
	sub	word ptr [bx+si], bp	;@0EDA6
	db	82h, 82h, 20h, 21h, 23h	; add byte ptr [bp+si+2120h], 23h	;@0EDA8
	and	al, byte ptr [bp+si-7DF8h]	;@0EDAD
	db	82h, 82h, 17h, 2Bh, 2Ah	; add byte ptr [bp+si+2B17h], 2Ah	;@0EDB1
	sbb	byte ptr [bp+di], bl	;@0EDB6
	db	82h, 82h, 82h, 82h, 82h	; add byte ptr [bp+si-7D7Eh], 82h	;@0EDB8
	db	82h, 82h, 3, 2Fh, 64h	; add byte ptr [bp+si+2F03h], 64h	;@0EDBD
	xor	byte ptr [bp+2Dh], ah	;@0EDC2
	db	2Eh, 6Ch	; insb	;@0EDC5
	db	1Bh, 69h, 2Ch	; sbb bp, word ptr [bx+di+2Ch]	;@0EDC7
	imul	ax, word ptr [bp+si-7DFBh], 16h	;@0EDCA
	db	75h, 6Eh	; jne @@52+2	;@0EDCF
	db	64h, 65h, 66h, 69h, 6Eh, 65h, 64h, 0, 63h, 68h	; imul ebp, dword ptr [bp+65h], 68630064h	;@0EDD1
	popa	;@0EDDB
	jb	@@47	;@0EDDC
@@47:	db	75h, 6Eh	; jne @@54+3	;@0EDDE
	db	73h, 69h	; jae @@54	;@0EDE0
	db	67h, 6Eh	; outsb	;@0EDE2
	db	65h, 64h, 20h, 63h, 68h	; and byte ptr [bp+di+68h], ah	;@0EDE4
	popa	;@0EDE9
	jb	@@48	;@0EDEA
@@48:	db	73h, 68h	; jae @@56+2	;@0EDEC
	outsw	;@0EDEE
	db	72h, 74h	; jb @@58	;@0EDEF
	add	byte ptr [di+6Eh], dh	;@0EDF1
	db	73h, 69h	; jae @@57+2	;@0EDF4
	db	67h, 6Eh	; outsb	;@0EDF6
	db	65h, 64h, 20h, 73h, 68h	; and byte ptr [bp+di+68h], dh	;@0EDF8
	outsw	;@0EDFD
	db	72h, 74h	; jb @@60	;@0EDFE
	add	byte ptr [bx+di+6Eh], ch	;@0EE00
	je	@@49	;@0EE03
@@49:	db	75h, 6Eh	; jne @@60+1	;@0EE05
	db	73h, 69h	; jae @@59	;@0EE07
	db	67h, 6Eh	; outsb	;@0EE09
	db	65h, 64h, 20h, 69h, 6Eh	; and byte ptr [bx+di+6Eh], ch	;@0EE0B
	je	@@50	;@0EE10
@@50:	insb	;@0EE12
	outsw	;@0EE13
	outsb	;@0EE14
	db	67h, 0, 75h, 6Eh	; add byte ptr [ebp+6Eh], dh	;@0EE15
	db	73h, 69h	; jae @@62+1	;@0EE19
	db	67h, 6Eh	; outsb	;@0EE1B
	db	65h, 64h, 20h, 6Ch, 6Fh	; and byte ptr [si+6Fh], ch	;@0EE1D
	outsb	;@0EE22
	db	67h, 0, 66h, 6Ch	; add byte ptr [esi+6Ch], ah	;@0EE23
	outsw	;@0EE27
	popa	;@0EE28
	je	@@51	;@0EE29
@@51:	db	64h, 6Fh	; outs dx, word ptr fs:[si]	;@0EE2B
	db	75h, 62h	; jne @@63+1	;@0EE2D
	insb	;@0EE2F
	db	65h, 0, 6Ch, 6Fh	; add byte ptr [si+6Fh], ch	;@0EE30
	db	6Eh	; outsb	;@0EE34
	db	67h, 20h, 64h, 6Fh, 75h	; and byte ptr [edi+ebp+75h], ah	;@0EE35
	bound	bp, dword ptr [si+65h]	;@0EE3A
@@52:	add	byte ptr [bp+6Fh], dh	;@0EE3D
	db	69h, 64h, 0, 6Eh, 65h	; imul sp, word ptr [si], 656Eh	;@0EE40
	db	61h	; popa	;@0EE45
	jb	@@53	;@0EE46
@@53:	pop	di	;@0EE48
	db	73h, 65h	; jae @@64+2	;@0EE49
@@54:	db	67h, 0, 66h, 61h	; add byte ptr [esi+61h], ah	;@0EE4B
	jb	@@55	;@0EE4F
@@55:	push	6775h	;@0EE51
@@56:	db	65h, 0, 61h, 72h	; add byte ptr [bx+di+72h], ah	;@0EE54
	db	72h, 61h	; jb @@65+2	;@0EE58
	db	79h, 20h	; jns @@61	;@0EE5A
	pop	bx	;@0EE5C
@@57:	add	byte ptr [bp+75h], ah	;@0EE5D
	outsb	;@0EE60
	arpl	word ptr [si+69h], si	;@0EE61
	outsw	;@0EE64
@@58:	outsb	;@0EE65
	and	byte ptr [bp+si+65h], dh	;@0EE66
	db	74h, 75h	; je @@69+1	;@0EE69
	db	72h, 6Eh	; jb @@68+2	;@0EE6B
	db	69h, 6Eh, 67h, 9, 0	; imul bp, word ptr [bp+67h], 9	;@0EE6D
@@59:	db	73h, 74h	; jae @@70	;@0EE72
@@60:	db	72h, 75h	; jb @@71	;@0EE74
	arpl	word ptr [si+20h], si	;@0EE76
	add	byte ptr [di+6Eh], dh	;@0EE79
@@61:	db	69h, 6Fh, 6Eh, 20h, 0	; imul bp, word ptr [bx+6Eh], 20h	;@0EE7C
	db	65h, 6Eh	; outs dx, byte ptr gs:[si]	;@0EE81
@@62:	db	75h, 6Dh	; jne @@72	;@0EE83
	and	byte ptr [bx+si], al	;@0EE85
	pop	di	;@0EE87
	pop	di	;@0EE88
	db	65h, 6Dh	; insw	;@0EE89
	db	69h, 74h, 5Fh, 5Fh, 0	; imul si, word ptr [si+5Fh], 5Fh	;@0EE8B
@@63:	db	73h, 40h	; jae @@67	;@0EE90
	add	byte ptr [di+61h], ch	;@0EE92
	imul	bp, word ptr [bp], 735Fh	;@0EE95
	db	65h, 74h, 61h	; je @@73	;@0EE9A
	db	72h, 67h	; jb @@74+1	;@0EE9D
	db	76h, 5Fh	; jbe @@73+2	;@0EE9F
	pop	di	;@0EEA1
	add	byte ptr [bx+5Fh], bl	;@0EEA2
	db	73h, 65h	; jae @@75+2	;@0EEA5
	db	74h, 61h	; je @@75	;@0EEA7
	db	72h, 67h	; jb @@76+1	;@0EEA9
	db	76h, 5Fh	; jbe @@75+2	;@0EEAB
	pop	di	;@0EEAD
@@64:	add	byte ptr [bx+73h], bl	;@0EEAE
	db	65h, 74h, 65h	; je @@77+1	;@0EEB1
	db	6Eh	; outsb	;@0EEB4
	db	76h, 70h	; jbe @@80+1	;@0EEB5
	pop	di	;@0EEB7
	pop	di	;@0EEB8
@@65:	add	byte ptr [bx+5Fh], bl	;@0EEB9
	db	73h, 65h	; jae @@78+1	;@0EEBC
	db	74h, 65h	; je @@79	;@0EEBE
	outsb	;@0EEC0
	db	76h, 70h	; jbe @@82	;@0EEC1
	pop	di	;@0EEC3
	pop	di	;@0EEC4
	add	byte ptr [bp+65h], ch	;@0EEC5
	ja	@@66	;@0EEC8
@@66:	pop	di	;@0EECA
	db	76h, 65h	; jbe @@81+2	;@0EECB
	arpl	word ptr [si+6Fh], si	;@0EECD
	db	72h, 5Fh	; jb @@81+1	;@0EED0
@@67:	outsb	;@0EED2
	db	65h, 77h, 5Fh	; ja @@83+1	;@0EED3
	db	0, 5Fh, 76h	; add byte ptr [bx+76h], bl	;@0EED6
@@68:	db	65h, 63h, 74h, 6Fh	; arpl word ptr [si+6Fh], si	;@0EED9
	db	72h, 5Fh	; jb @@84	;@0EEDD
@@69:	db	76h, 6Eh	; jbe @@86	;@0EEDF
	db	65h, 77h, 5Fh	; ja @@85	;@0EEE1
	db	0, 64h, 65h	; add byte ptr [si+65h], ah	;@0EEE4
	insb	;@0EEE7
@@70:	db	65h, 74h, 65h	; je @@86+1	;@0EEE8
@@71:	db	0, 5Fh, 76h	; add byte ptr [bx+76h], bl	;@0EEEB
	db	65h, 63h, 74h, 6Fh	; arpl word ptr [si+6Fh], si	;@0EEEE
@@72:	db	72h, 5Fh	; jb @@87	;@0EEF2
	db	64h, 65h, 6Ch	; insb	;@0EEF4
	db	65h, 74h, 65h	; je @@89+1	;@0EEF7
	pop	di	;@0EEFA
	add	byte ptr [bx+76h], bl	;@0EEFB
@@73:	db	65h, 63h, 74h, 6Fh	; arpl word ptr [si+6Fh], si	;@0EEFE
	db	72h, 5Fh	; jb @@90	;@0EF02
	popa	;@0EF04
@@74:	db	70h, 70h	; jo @@94	;@0EF05
	insb	;@0EF07
	db	79h, 5Fh	; jns @@91	;@0EF08
@@75:	add	byte ptr [bx+76h], bl	;@0EF0A
	db	65h, 63h, 74h, 6Fh	; arpl word ptr [si+6Fh], si	;@0EF0D
@@76:	db	72h, 5Fh	; jb @@92	;@0EF11
	db	76h, 61h	; jbe @@93+1	;@0EF13
	db	70h, 70h	; jo @@96	;@0EF15
	insb	;@0EF17
@@77:	db	79h, 5Fh	; jns @@94+2	;@0EF18
	add	byte ptr [bx+66h], bl	;@0EF1A
	db	70h, 75h	; jo @@97	;@0EF1D
	db	72h, 65h	; jb @@95	;@0EF1F
	pop	di	;@0EF21
@@78:	db	65h, 72h, 72h	; jb @@98	;@0EF22
@@79:	db	6Fh	; outsw	;@0EF25
@@80:	db	72h, 5Fh	; jb @@96	;@0EF26
	add	byte ptr [bx+6Eh], bl	;@0EF28
	db	70h, 75h	; jo @@100	;@0EF2B
	db	72h, 65h	; jb @@97	;@0EF2D
	pop	di	;@0EF2F
@@81:	db	65h, 72h, 72h	; jb @@101+1	;@0EF30
@@82:	db	6Fh	; outsw	;@0EF33
@@83:	db	72h, 5Fh	; jb @@97+1	;@0EF34
	add	byte ptr [bp+61h], ah	;@0EF36
	db	72h, 5Fh	; jb @@99	;@0EF39
	db	66h, 75h, 6Eh	; jne @@102	;@0EF3B
@@84:	db	63h, 0	; arpl word ptr [bx+si], ax	;@0EF3E
	outsb	;@0EF40
	db	65h, 61h	; popa	;@0EF41
@@85:	db	72h, 5Fh	; jb @@101	;@0EF43
	db	66h, 75h, 6Eh	; jne @@104	;@0EF45
	db	63h, 0	; arpl word ptr [bx+si], ax	;@0EF48
	db	64h, 65h, 6Ch	; insb	;@0EF4A
	db	74h, 61h	; je @@103	;@0EF4D
@@86:	add	byte ptr [bp+69h], dh	;@0EF4F
	outsb	;@0EF52
@@87:	db	64h, 65h, 78h, 0	; js @@88	;@0EF53
@@88:	db	6Fh	; outsw	;@0EF57
	db	66h, 66h, 73h, 65h	; jae @@105+1	;@0EF58
	db	74h, 0	; je @@89	;@0EF5C
@@89:	db	70h, 61h	; jo @@105+1	;@0EF5E
	db	64h, 0, 0	; add byte ptr [bx+si], al	;@0EF60
@@90:	db	0, 5Fh, 53h	; add byte ptr [bx+53h], bl	;@0EF63
	push	sp	;@0EF66
	inc	bx	;@0EF67
	dec	di	;@0EF68
@@91:	dec	si	;@0EF69
	pop	di	;@0EF6A
	add	byte ptr [bx+53h], bl	;@0EF6B
	push	sp	;@0EF6E
	inc	sp	;@0EF6F
	inc	bp	;@0EF70
	push	bx	;@0EF71
@@92:	pop	di	;@0EF72
	add	byte ptr [si], ah	;@0EF73
@@93:	db	76h, 73h	; jbe @@106+1	;@0EF75
@@94:	db	66h, 0, 24h	; add byte ptr [si], ah	;@0EF77
	db	76h, 73h	; jbe @@107+1	;@0EF7A
	outsb	;@0EF7C
	add	byte ptr [bp+si+0Eh], cl	;@0EF7D
	xchg	word ptr [bp+di], cx	;@0EF80
	dec	sp	;@0EF82
	push	cs	;@0EF83
	xchg	word ptr [bp+di], cx	;@0EF84
@@95:	dec	di	;@0EF86
@@96:	push	cs	;@0EF87
	xchg	word ptr [bp+di], cx	;@0EF88
	push	dx	;@0EF8A
	push	cs	;@0EF8B
	xchg	word ptr [bp+di], cx	;@0EF8C
	push	sp	;@0EF8E
	push	cs	;@0EF8F
	xchg	word ptr [bp+di], cx	;@0EF90
	push	di	;@0EF92
	push	cs	;@0EF93
@@97:	xchg	word ptr [bp+di], cx	;@0EF94
	pop	cx	;@0EF96
@@98:	push	cs	;@0EF97
	xchg	word ptr [bp+di], cx	;@0EF98
@@99:	pop	sp	;@0EF9A
	push	cs	;@0EF9B
	xchg	word ptr [bp+di], cx	;@0EF9C
	pop	si	;@0EF9E
	push	cs	;@0EF9F
	xchg	word ptr [bp+di], cx	;@0EFA0
@@100:	popa	;@0EFA2
	push	cs	;@0EFA3
@@101:	xchg	word ptr [bp+di], cx	;@0EFA4
	arpl	word ptr ds:[0B87h], cx	;@0EFA6
	db	65h, 0Eh	; push cs	;@0EFAA
@@102:	db	87h, 0Bh	; xchg word ptr [bp+di], cx	;@0EFAC
	db	67h, 0Eh	; push cs	;@0EFAE
@@103:	db	87h, 0Bh	; xchg word ptr [bp+di], cx	;@0EFB0
	dec	dx	;@0EFB2
	push	cs	;@0EFB3
	xchg	word ptr [bp+di], cx	;@0EFB4
@@104:	imul	cx, word ptr ds:[0B87h], 0E4Ah	;@0EFB6
	xchg	word ptr [bp+di], cx	;@0EFBC
	insb	;@0EFBE
	push	cs	;@0EFBF
@@105:	xchg	word ptr [bp+di], cx	;@0EFC0
	dec	dx	;@0EFC2
	push	cs	;@0EFC3
	xchg	word ptr [bp+di], cx	;@0EFC4
	dec	dx	;@0EFC6
	push	cs	;@0EFC7
	xchg	word ptr [bp+di], cx	;@0EFC8
	dec	dx	;@0EFCA
	push	cs	;@0EFCB
	xchg	word ptr [bp+di], cx	;@0EFCC
	dec	dx	;@0EFCE
	push	cs	;@0EFCF
	xchg	word ptr [bp+di], cx	;@0EFD0
	dec	dx	;@0EFD2
	push	cs	;@0EFD3
	xchg	word ptr [bp+di], cx	;@0EFD4
	outsw	;@0EFD6
	push	cs	;@0EFD7
	xchg	word ptr [bp+di], cx	;@0EFD8
	aas	;@0EFDA
	add	byte ptr [bp+si+63h], bh	;@0EFDB
	add	byte ptr [di+63h], dh	;@0EFDE
	db	0, 73h, 0	; add byte ptr [bp+di], dh	;@0EFE1
	db	75h, 73h	; jne @@116+2	;@0EFE4
	db	0, 69h, 0	; add byte ptr [bx+di], ch	;@0EFE6
@@106:	db	75h, 69h	; jne @@114+1	;@0EFE9
	db	0, 6Ch, 0	; add byte ptr [si], ch	;@0EFEB
@@107:	db	75h, 6Ch	; jne @@117	;@0EFEE
	add	byte ptr [bp], ah	;@0EFF0
	db	64h, 0, 67h, 0	; add byte ptr [bx], ah	;@0EFF3
	db	76h, 0	; jbe @@108	;@0EFF7
@@108:	db	75h, 72h	; jne @@118+1	;@0EFF9
	add	byte ptr [di+70h], dh	;@0EFFB
	add	byte ptr [bx+si], dh	;@0EFFE
	xor	word ptr [bp+si], si	;@0F000
	xor	si, word ptr [si]	;@0F002
	xor	ax, 3736h	;@0F004
	cmp	byte ptr [bx+di], bh	;@0F007
	popa	;@0F009
	bound	sp, dword ptr [bp+di+64h]	;@0F00A
	db	65h, 66h, 67h, 68h, 69h, 6Ah, 6Bh, 6Ch	; push 6C6B6A69h	;@0F00D
	insw	;@0F015
	outsb	;@0F016
	outsw	;@0F017
	db	70h, 71h	; jo @@121	;@0F018
	db	72h, 73h	; jb @@122	;@0F01A
	db	74h, 75h	; je @@124+1	;@0F01C
	db	76h, 77h	; jbe @@125+2	;@0F01E
	db	78h, 79h	; js @@127	;@0F020
	jp	@@109	;@0F022
@@109:	popa	;@0F024
	db	64h, 64h, 0, 73h, 75h	; add byte ptr [bp+di+75h], dh	;@0F025
	db	62h, 0	; bound ax, dword ptr [bx+si]	;@0F02A
	insw	;@0F02C
	db	75h, 6Ch	; jne @@127	;@0F02D
	add	byte ptr [si+69h], ah	;@0F02F
	jbe	@@110	;@0F032
@@110:	insw	;@0F034
	outsw	;@0F035
	db	64h, 0, 78h, 6Fh	; add byte ptr [bx+si+6Fh], bh	;@0F036
	db	72h, 0	; jb @@111	;@0F03A
@@111:	popa	;@0F03C
	outsb	;@0F03D
	db	64h, 0, 63h, 6Dh	; add byte ptr [bp+di+6Dh], ah	;@0F03E
	db	70h, 0	; jo @@112	;@0F042
@@112:	popa	;@0F044
	db	73h, 67h	; jae @@129+1	;@0F045
	add	byte ptr [si+73h], ch	;@0F047
	jae	@@113	;@0F04A
@@113:	db	67h, 74h, 72h	; je @@132	;@0F04C
	db	0, 72h, 70h	; add byte ptr [bp+si+70h], dh	;@0F04F
	insb	;@0F052
@@114:	jne	@@115	;@0F053
@@115:	db	72h, 6Dh	; jb @@133+1	;@0F055
@@116:	imul	bp, word ptr [bp], 6D72h	;@0F057
@@117:	db	75h, 6Ch	; jne @@134	;@0F05C
	add	byte ptr [bp+si+64h], dh	;@0F05E
	imul	si, word ptr [bp], 6D72h	;@0F061
	outsw	;@0F066
	db	64h, 0, 72h, 78h	; add byte ptr [bp+si+78h], dh	;@0F067
	db	6Fh	; outsw	;@0F06B
@@118:	jb	@@119	;@0F06C
@@119:	db	72h, 61h	; jb @@136+1	;@0F06E
	outsb	;@0F070
	db	64h, 0, 72h, 6Fh	; add byte ptr [bp+si+6Fh], dh	;@0F071
	db	72h, 0	; jb @@120	;@0F075
@@120:	insb	;@0F077
	db	73h, 68h	; jae @@138	;@0F078
	add	byte ptr [bp+si+73h], dh	;@0F07A
	push	7200h	;@0F07D
	insb	;@0F080
	db	73h, 68h	; jae @@139+1	;@0F081
	add	byte ptr [bp+si+72h], dh	;@0F083
	db	73h, 68h	; jae @@140+1	;@0F086
	add	byte ptr [di+71h], ah	;@0F088
@@121:	insb	;@0F08B
	add	byte ptr [bp+65h], ch	;@0F08C
@@122:	jno	@@123	;@0F08F
@@123:	insb	;@0F091
@@124:	db	65h, 71h, 0	; jno @@125	;@0F092
@@125:	db	67h, 65h, 71h, 0	; jno @@126	;@0F095
@@126:	insb	;@0F099
	popa	;@0F09A
@@127:	outsb	;@0F09B
	db	64h, 0, 6Ch, 6Fh	; add byte ptr [si+6Fh], ch	;@0F09C
	db	72h, 0	; jb @@128	;@0F0A0
@@128:	arpl	word ptr [bx+di+6Ch], sp	;@0F0A2
	insb	;@0F0A5
	add	byte ptr [bp+di+75h], dh	;@0F0A6
	db	62h, 73h, 0	; bound si, dword ptr [bp+di]	;@0F0A9
	db	6Eh	; outsb	;@0F0AC
@@129:	db	65h, 77h, 0	; ja @@130	;@0F0AD
@@130:	db	64h, 65h, 6Ch	; insb	;@0F0B0
	db	65h, 0, 61h, 72h	; add byte ptr [bx+di+72h], ah	;@0F0B3
	db	6Fh	; outsw	;@0F0B7
	ja	@@131	;@0F0B8
@@131:	arpl	word ptr [bx+6Dh], bp	;@0F0BA
	popa	;@0F0BD
	add	byte ptr [bx+di+72h], ah	;@0F0BE
@@132:	db	77h, 6Dh	; ja @@141+1	;@0F0C1
@@133:	add	byte ptr [bx+di+6Eh], ch	;@0F0C3
	db	64h, 0, 61h, 64h	; add byte ptr [bx+di+64h], ah	;@0F0C6
@@134:	db	72h, 0	; jb @@135	;@0F0CA
@@135:	outsb	;@0F0CC
	outsw	;@0F0CD
	je	@@136	;@0F0CE
@@136:	imul	bp, word ptr [bp+63h], 6400h	;@0F0D0
	db	65h, 63h, 0	; arpl word ptr [bx+si], ax	;@0F0D5
	db	63h, 74h, 72h	; arpl word ptr [si+72h], si	;@0F0D8
	add	byte ptr [si+74h], ah	;@0F0DB
	jb	@@137	;@0F0DE
@@137:	db	7Ah, 79h	; jp @@144	;@0F0E0
@@138:	db	78h, 77h	; js @@144	;@0F0E2
	db	76h, 75h	; jbe @@144	;@0F0E4
	db	74h, 73h	; je @@144	;@0F0E6
	db	72h, 71h	; jb @@144	;@0F0E8
@@139:	db	70h, 6Fh	; jo @@144	;@0F0EA
	outsb	;@0F0EC
	insw	;@0F0ED
	insb	;@0F0EE
@@140:	imul	bp, word ptr [bp+si+69h], 68h	;@0F0EF
	db	67h, 66h, 65h, 64h, 63h, 62h, 61h	; arpl word ptr [edx+61h], sp	;@0F0F3
	xor	byte ptr [bx+di], dh	;@0F0FA
	xor	dh, byte ptr [bp+di]	;@0F0FC
	xor	al, 35h	;@0F0FE
	db	36h, 37h	; aaa	;@0F100
	db	38h, 39h	; cmp byte ptr [bx+di], bh	;@0F102
	inc	cx	;@0F104
	inc	dx	;@0F105
	inc	bx	;@0F106
	inc	sp	;@0F107
	inc	bp	;@0F108
	inc	si	;@0F109
	inc	di	;@0F10A
	dec	ax	;@0F10B
	dec	cx	;@0F10C
	dec	dx	;@0F10D
	dec	bx	;@0F10E
	dec	sp	;@0F10F
	dec	bp	;@0F110
	dec	si	;@0F111
	dec	di	;@0F112
	push	ax	;@0F113
	push	cx	;@0F114
	push	dx	;@0F115
	push	bx	;@0F116
	push	sp	;@0F117
	push	bp	;@0F118
	push	si	;@0F119
	push	di	;@0F11A
	pop	ax	;@0F11B
	pop	cx	;@0F11C
	pop	dx	;@0F11D
	pop	di	;@0F11E
	add	byte ptr [si+6Fh], ch	;@0F11F
	arpl	word ptr [bx+di+6Ch], sp	;@0F122
	and	byte ptr [si+65h], ah	;@0F125
	db	73h, 74h	; jae @@148	;@0F128
	db	72h, 75h	; jb @@149	;@0F12A
	arpl	word ptr [si+6Fh], si	;@0F12C
@@141:	db	72h, 73h	; jb @@150+2	;@0F12F
	add	byte ptr [bx+di+72h], al	;@0F131
	db	72h, 61h	; jb @@147	;@0F134
	db	79h, 20h	; jns @@143+4	;@0F136
	bound	bp, dword ptr [bx+75h]	;@0F138
	outsb	;@0F13B
	db	64h, 73h, 0	; jae @@142	;@0F13C
@@142:	db	0, 61h, 20h	; add byte ptr [bx+di+20h], ah	;@0F13F
	insw	;@0F142
	db	65h, 6Dh	; insw	;@0F143
	db	62h, 65h, 72h	; bound sp, dword ptr [di+72h]	;@0F145
	and	byte ptr [bp+75h], ah	;@0F148
	outsb	;@0F14B
	arpl	word ptr [si+69h], si	;@0F14C
	outsw	;@0F14F
	outsb	;@0F150
	add	byte ptr [bp+72h], ah	;@0F151
@@143:	db	69h, 65h, 6Eh, 64h, 0	; imul sp, word ptr [di+6Eh], 64h	;@0F154
	db	76h, 69h	; jbe @@152+1	;@0F159
@@144:	db	72h, 74h	; jb @@154	;@0F15B
	db	75h, 61h	; jne @@151+1	;@0F15D
	insb	;@0F15F
	add	byte ptr [bx+70h], cl	;@0F160
	db	65h, 72h, 61h	; jb @@153	;@0F163
	db	74h, 6Fh	; je @@155+1	;@0F166
	db	72h, 20h	; jb @@146+1	;@0F168
	pop	bx	;@0F16A
	pop	bp	;@0F16B
	add	byte ptr [bx+70h], cl	;@0F16C
	db	65h, 72h, 61h	; jb @@154+2	;@0F16F
	db	74h, 6Fh	; je @@157	;@0F172
	jb	@@145+3	;@0F174
	pop	bx	;@0F176
	pop	bp	;@0F177
	add	byte ptr [bx+si], al	;@0F178
	db	72h, 65h	; jb @@156	;@0F17A
@@145:	db	66h, 65h, 72h, 65h	; jb @@157+2	;@0F17C
	db	6Eh	; outsb	;@0F180
	db	63h, 65h, 0	; arpl word ptr [di], sp	;@0F181
	db	0, 0	; add byte ptr [bx+si], al	;@0F184
	db	73h, 74h	; jae @@159+1	;@0F186
	popa	;@0F188
@@146:	db	74h, 69h	; je @@158+1	;@0F189
	arpl	word ptr [bx+si], ax	;@0F18B
	add	byte ptr [bx+si], ah	;@0F18D
	add	byte ptr [bx], bh	;@0F18F
	pop	es	;@0F191
	and	byte ptr [bx+si], al	;@0F192
	pop	di	;@0F194
	pop	es	;@0F195
	inc	bx	;@0F196
@@147:	add	byte ptr [bx+7], bl	;@0F197
	xor	al, 0	;@0F19A
	pop	di	;@0F19C
	pop	es	;@0F19D
@@148:	and	ax, 5F00h	;@0F19E
@@149:	pop	es	;@0F1A1
@@150:	and	ax, 3F00h	;@0F1A2
	pop	es	;@0F1A5
	dec	ax	;@0F1A6
	add	byte ptr [bx+3E03h], ch	;@0F1A7
	add	byte ptr [bx+7], bl	;@0F1AB
	das	;@0F1AE
	add	byte ptr [bx+7505h], bl	;@0F1AF
	add	byte ptr [bx+7003h], ch	;@0F1B3
	add	byte ptr [bx+3E03h], ch	;@0F1B7
	add	byte ptr [bx+2A07h], bh	;@0F1BB
@@151:	add	byte ptr [bx+2A05h], cl	;@0F1BF
@@152:	add	byte ptr [bx], bh	;@0F1C3
	add	al, 20h	;@0F1C5
@@153:	add	byte ptr [bx], bl	;@0F1C7
	add	ax, 2Ah	;@0F1C9
	pop	di	;@0F1CC
	pop	es	;@0F1CD
	and	ax, 1F00h	;@0F1CE
@@154:	add	ax, 20h	;@0F1D1
	das	;@0F1D4
	pop	es	;@0F1D5
@@155:	and	byte ptr [bx+si], al	;@0F1D6
	scasw	;@0F1D8
	db	3, 7Ah, 0	; add di, word ptr [bp+si]	;@0F1D9
	db	0AFh	; scasw	;@0F1DC
	db	3, 61h, 0	; add sp, word ptr [bx+di]	;@0F1DD
	db	0AFh	; scasw	;@0F1E0
@@156:	add	sp, word ptr [di]	;@0F1E1
@@157:	add	byte ptr [bx+6B05h], cl	;@0F1E3
	add	byte ptr [bx+4303h], ch	;@0F1E7
	add	byte ptr [bx+2A03h], ch	;@0F1EB
	add	byte ptr [bx+2507h], bh	;@0F1EF
@@158:	add	byte ptr [bx+2007h], bh	;@0F1F3
	add	byte ptr [bx+2A07h], bh	;@0F1F7
@@159:	add	byte ptr [bx+2A03h], ch	;@0F1FB
	add	byte ptr [bx], bh	;@0F1FF
	pop	es	;@0F201
	and	byte ptr [bx+si], al	;@0F202
	dec	di	;@0F204
	pop	es	;@0F205
	and	byte ptr [bx+si], al	;@0F206
	lahf	;@0F208
	add	ax, 25h	;@0F209
	lahf	;@0F20C
	add	ax, 39h	;@0F20D
	pop	di	;@0F210
	pop	es	;@0F211
	das	;@0F212
	add	byte ptr [bx+7], bl	;@0F213
	xor	al, 0	;@0F216
	scasw	;@0F218
	db	3, 52h, 0	; add dx, word ptr [bp+si]	;@0F219
	db	0AFh	; scasw	;@0F21C
	add	sp, word ptr [bp]	;@0F21D
	scasw	;@0F220
	db	3, 7Fh, 0	; add di, word ptr [bx]	;@0F221
	db	0AFh	; scasw	;@0F224
	add	bp, word ptr [bx]	;@0F225
	add	byte ptr [bx-7BFDh], ch	;@0F227
	add	byte ptr [bx+3E03h], ch	;@0F22B
	add	byte ptr [bx-76FDh], ch	;@0F22F
	add	byte ptr [bx+2503h], ch	;@0F233
	add	byte ptr [bx-67FDh], ch	;@0F237
	add	byte ptr [bx+5703h], ch	;@0F23B
	add	byte ptr [bx+3903h], ch	;@0F23F
	add	byte ptr [bx-6CFDh], ch	;@0F243
	add	byte ptr [bx-71FDh], ch	;@0F247
	add	byte ptr [bx+5C03h], ch	;@0F24B
	add	byte ptr [bx+3A03h], ch	;@0F24F
	add	byte ptr [bp+si], ch	;@0F253
	sub	ch, byte ptr [bp+si]	;@0F255
	and	byte ptr [di], ah	;@0F257
	db	64h, 20h, 65h, 72h	; and byte ptr [di+72h], ah	;@0F259
	db	72h, 6Fh	; jb @@163+2	;@0F25D
	db	72h, 73h	; jb @@165	;@0F25F
	and	byte ptr [bx+di+6Eh], ch	;@0F261
	and	byte ptr [bp+di+6Fh], al	;@0F264
	insw	;@0F267
	db	70h, 69h	; jo @@164+2	;@0F268
	insb	;@0F26A
	db	65h, 20h, 2Ah	; and byte ptr [bp+si], ch	;@0F26B
	db	2Ah, 2Ah	; sub ch, byte ptr [bp+si]	;@0F26E
	or	al, byte ptr [bx+si]	;@0F270
	inc	si	;@0F272
	popa	;@0F273
	db	74h, 61h	; je @@165+3	;@0F274
	insb	;@0F276
	add	byte ptr [bx+si], ah	;@0F277
	imul	bp, word ptr [bp+20h], 7566h	;@0F279
	outsb	;@0F27E
	arpl	word ptr [si+69h], si	;@0F27F
	outsw	;@0F282
	outsb	;@0F283
	and	byte ptr [di], ah	;@0F284
	jae	@@160	;@0F286
@@160:	push	di	;@0F288
	popa	;@0F289
	db	72h, 6Eh	; jb @@168	;@0F28A
	imul	bp, word ptr [bp+67h], 4500h	;@0F28C
	db	72h, 72h	; jb @@169	;@0F291
	outsw	;@0F293
	jb	@@161	;@0F294
@@161:	add	byte ptr [bx+si], al	;@0F296
	and	byte ptr [di], ah	;@0F298
	jae	@@162	;@0F29A
@@162:	and	byte ptr [di], ah	;@0F29C
	insb	;@0F29E
	db	64h, 0, 3Ah	; add byte ptr [bp+si], bh	;@0F29F
	db	20h, 0	; and byte ptr [bx+si], al	;@0F2A2
	or	al, byte ptr [bx+si]	;@0F2A4
	add	byte ptr [bx+si], al	;@0F2A6
	add	byte ptr [bx+si], al	;@0F2A8
	sub	dl, byte ptr [bx+di]	;@0F2AA
	xchg	word ptr [bp+di], cx	;@0F2AC
	xor	byte ptr [bx+di], dl	;@0F2AE
	xchg	word ptr [bp+di], cx	;@0F2B0
	adc	word ptr ss:[bx+3C0Bh], ax	;@0F2B2
	adc	word ptr [bx+200Bh], ax	;@0F2B7
	pop	di	;@0F2BB
	db	65h, 73h, 20h	; jae @@166+1	;@0F2BC
	db	0, 20h	; add byte ptr [bx+si], ah	;@0F2BF
	pop	di	;@0F2C1
	arpl	word ptr [bp+di+20h], si	;@0F2C2
	add	byte ptr [bx+si], ah	;@0F2C5
	pop	di	;@0F2C7
	db	73h, 73h	; jae @@172	;@0F2C8
	and	byte ptr [bx+si], al	;@0F2CA
@@163:	and	byte ptr [bx+64h], bl	;@0F2CC
	db	73h, 20h	; jae @@167+1	;@0F2CF
@@164:	add	byte ptr [bp+6Fh], dh	;@0F2D1
@@165:	db	69h, 64h, 0, 2Eh, 2Eh	; imul sp, word ptr [si], 2E2Eh	;@0F2D4
	db	2Eh, 0, 63h, 6Fh	; add byte ptr cs:[bp+di+6Fh], ah	;@0F2D9
	outsb	;@0F2DD
@@166:	db	73h, 74h	; jae @@174+2	;@0F2DE
	and	byte ptr [bx+si], al	;@0F2E0
	db	76h, 6Fh	; jbe @@174+1	;@0F2E2
	insb	;@0F2E4
	popa	;@0F2E5
	db	74h, 69h	; je @@173+3	;@0F2E6
	insb	;@0F2E8
	db	65h, 20h, 0	; and byte ptr [bx+si], al	;@0F2E9
	db	65h, 6Eh	; outs dx, byte ptr gs:[si]	;@0F2EC
	db	75h, 6Dh	; jne @@176+1	;@0F2EE
@@167:	and	byte ptr [bx+si], al	;@0F2F0
	db	65h, 6Eh	; outs dx, byte ptr gs:[si]	;@0F2F2
	db	75h, 6Dh	; jne @@177+2	;@0F2F4
	add	byte ptr [bx+si], ah	;@0F2F6
	db	66h, 61h	; popal	;@0F2F8
@@168:	db	72h, 20h	; jb @@170+2	;@0F2FA
	add	byte ptr [bx+si], ah	;@0F2FC
	outsb	;@0F2FE
	db	65h, 61h	; popa	;@0F2FF
	db	72h, 20h	; jb @@171+1	;@0F301
	add	byte ptr [bp+si], bh	;@0F303
@@169:	cmp	al, byte ptr [bx+si]	;@0F305
	and	byte ptr [bx+si+61h], dh	;@0F307
	db	73h, 63h	; jae @@178	;@0F30A
	popa	;@0F30C
	insb	;@0F30D
	add	byte ptr [bp+si], ch	;@0F30E
	sub	word ptr [bx+si], ax	;@0F310
	and	byte ptr [bp+di+6Fh], ah	;@0F312
	outsb	;@0F315
	db	73h, 74h	; jae @@179+2	;@0F316
	and	byte ptr [bx+si], al	;@0F318
@@170:	and	byte ptr [bp+6Fh], dh	;@0F31A
	insb	;@0F31D
	popa	;@0F31E
	db	74h, 69h	; je @@179	;@0F31F
	insb	;@0F321
@@171:	db	65h, 20h, 0	; and byte ptr [bx+si], al	;@0F322
	db	73h, 74h	; jae @@182+1	;@0F325
	db	72h, 75h	; jb @@183+1	;@0F327
	db	63h, 74h, 0	; arpl word ptr [si], si	;@0F329
	db	75h, 6Eh	; jne @@182+2	;@0F32C
	imul	bp, word ptr [bx+6Eh], 6F00h	;@0F32E
	db	70h, 65h	; jo @@182	;@0F333
	db	72h, 61h	; jb @@181	;@0F335
	db	74h, 6Fh	; je @@185	;@0F337
	db	72h, 20h	; jb @@175+2	;@0F339
	add	byte ptr [bx+si], ch	;@0F33B
@@172:	sub	word ptr [bx+si], ax	;@0F33D
	and	byte ptr [bp+di+6Fh], ah	;@0F33F
	outsb	;@0F342
	db	73h, 74h	; jae @@187+1	;@0F343
	add	byte ptr [bx+si], ah	;@0F345
	db	76h, 6Fh	; jbe @@187	;@0F347
	insb	;@0F349
	popa	;@0F34A
	db	74h, 69h	; je @@186+1	;@0F34B
	insb	;@0F34D
@@173:	db	65h, 0, 6Fh, 70h	; add byte ptr [bx+70h], ch	;@0F34E
@@174:	db	65h, 72h, 61h	; jb @@186+1	;@0F352
	db	74h, 6Fh	; je @@188+4	;@0F355
	db	72h, 3Dh	; jb @@180	;@0F357
@@175:	add	byte ptr [bx+di+6Eh], ah	;@0F359
@@176:	and	byte ptr [bx+di+6Eh], ch	;@0F35C
	db	74h, 65h	; je @@188+4	;@0F35F
@@177:	db	67h, 72h, 61h	; jb @@188+3	;@0F361
	db	6Ch	; insb	;@0F364
	and	byte ptr [si+79h], dh	;@0F365
	db	70h, 65h	; jo @@189+1	;@0F368
	add	byte ptr [bx+di+20h], ah	;@0F36A
	db	70h, 6Fh	; jo @@190	;@0F36D
@@178:	imul	bp, word ptr [bp+74h], 7265h	;@0F36F
	and	byte ptr [si+79h], dh	;@0F374
	db	70h, 65h	; jo @@190	;@0F377
	add	byte ptr [bx+di+20h], ah	;@0F379
	db	73h, 63h	; jae @@191+1	;@0F37C
	popa	;@0F37E
	insb	;@0F37F
	popa	;@0F380
	jb	@@184+1	;@0F381
	db	74h, 79h	; je @@194	;@0F383
	db	70h, 65h	; jo @@192+1	;@0F385
	add	byte ptr [bx+di+6Eh], ah	;@0F387
@@179:	and	byte ptr [bx+di+72h], ah	;@0F38A
	imul	si, word ptr [si+68h], 656Dh	;@0F38D
	db	74h, 69h	; je @@193+1	;@0F392
	arpl	word ptr [bx+si], sp	;@0F394
@@180:	db	74h, 79h	; je @@198+1	;@0F396
@@181:	db	70h, 65h	; jo @@194+1	;@0F398
@@182:	add	byte ptr [bx+di+20h], ah	;@0F39A
@@183:	db	73h, 69h	; jae @@195	;@0F39D
	insw	;@0F39F
	db	70h, 6Ch	; jo @@197	;@0F3A0
@@184:	db	65h, 20h, 74h, 79h	; and byte ptr [si+79h], dh	;@0F3A2
	db	70h, 65h	; jo @@196+1	;@0F3A6
@@185:	add	byte ptr [bp+di+2Bh], al	;@0F3A8
	sub	ax, word ptr [bx+si]	;@0F3AB
	inc	bx	;@0F3AD
	add	byte ptr [bx+si+61h], dl	;@0F3AE
	db	73h, 63h	; jae @@199	;@0F3B1
	popa	;@0F3B3
	insb	;@0F3B4
@@186:	add	byte ptr [si+79h], dh	;@0F3B5
@@187:	db	70h, 65h	; jo @@200+1	;@0F3B8
	and	byte ptr [bp+di+6Fh], ah	;@0F3BA
	outsb	;@0F3BD
	db	76h, 65h	; jbe @@201+1	;@0F3BE
	db	72h, 73h	; jb @@203	;@0F3C0
@@188:	imul	bp, word ptr [bx+6Eh], 7E00h	;@0F3C2
	add	al, 78h	;@0F3C7
	push	es	;@0F3C9
	db	78h, 7Eh	; js @@205+1	;@0F3CA
	db	7Eh, 7Eh	; jle @@206+1	;@0F3CC
@@189:	sub	byte ptr [bp+7Eh], bh	;@0F3CE
	db	26h, 26h, 26h, 26h, 26h, 26h, 26h, 26h, 26h, 26h, 26h, 12h, 12h	; adc dl, byte ptr es:[bp+si]	;@0F3D1
@@190:	db	10h, 10h	; adc byte ptr [bx+si], dl	;@0F3DE
@@191:	adc	byte ptr [bp+si], bl	;@0F3E0
	push	ds	;@0F3E2
	sbb	al, 14h	;@0F3E3
	adc	al, 24h	;@0F3E5
	sub	ah, byte ptr [bp+si]	;@0F3E7
	and	byte ptr [bx+si], bl	;@0F3E9
@@192:	sbb	byte ptr ds:[1616h], dl	;@0F3EB
	push	ss	;@0F3EF
	jle	@@207+2	;@0F3F0
	or	cl, byte ptr [bp+si]	;@0F3F2
	or	al, byte ptr ds:[7E06h]	;@0F3F4
	jle	@@208+1	;@0F3F8
	jle	@@208+3	;@0F3FA
@@193:	jle	@@209+1	;@0F3FC
@@194:	jle	@@210+1	;@0F3FE
	jle	@@211+1	;@0F400
	jle	@@212+1	;@0F402
	jle	@@213+1	;@0F404
	jle	@@214+1	;@0F406
@@195:	jle	@@215+1	;@0F408
	jle	@@216+1	;@0F40A
@@196:	jle	@@217+1	;@0F40C
@@197:	jle	@@218+1	;@0F40E
@@198:	jle	@@219+1	;@0F410
	jle	@@220+1	;@0F412
	jle	@@221+1	;@0F414
@@199:	jle	@@222+1	;@0F416
	jle	@@223+1	;@0F418
	jle	@@224+1	;@0F41A
	jle	@@225+1	;@0F41C
@@200:	jle	@@226+1	;@0F41E
	jle	@@227+1	;@0F420
	jle	@@228+1	;@0F422
@@201:	jle	@@229+1	;@0F424
	jle	@@230	;@0F426
	jle	@@202+2	;@0F428
	push	cs	;@0F42A
	jle	@@204	;@0F42B
	jle	@@232	;@0F42D
	or	bh, byte ptr [bp+7Eh]	;@0F42F
@@202:	or	bh, byte ptr [bp+7Eh]	;@0F432
@@203:	jle	@@233	;@0F435
	jle	@@233+2	;@0F437
	jle	@@234+1	;@0F439
@@204:	jle	@@235+1	;@0F43B
	jle	@@236+1	;@0F43D
	jle	@@237+1	;@0F43F
	jle	@@238+1	;@0F441
	jle	@@239+1	;@0F443
	jle	@@240+1	;@0F445
	jle	@@241+1	;@0F447
@@205:	jg	@@241+1	;@0F449
@@206:	add	word ptr [bp+si+1], di	;@0F44B
	jg	@@242+1	;@0F44E
	jg	@@208+3	;@0F450
	jg	@@243+1	;@0F452
	daa	;@0F454
	daa	;@0F455
	daa	;@0F456
	daa	;@0F457
	daa	;@0F458
	daa	;@0F459
	daa	;@0F45A
	daa	;@0F45B
	daa	;@0F45C
	daa	;@0F45D
	daa	;@0F45E
	adc	dl, byte ptr [bp+si]	;@0F45F
	adc	byte ptr [bx+si], dl	;@0F461
	adc	byte ptr [bp+si], bl	;@0F463
	push	ds	;@0F465
	sbb	al, 14h	;@0F466
	adc	al, 2Bh	;@0F468
	sub	ah, byte ptr [bp+si]	;@0F46A
	and	byte ptr [bx+si], bl	;@0F46C
@@207:	sbb	byte ptr ds:[1616h], dl	;@0F46E
	push	ss	;@0F472
	or	cx, word ptr [bp+di]	;@0F473
	or	cx, word ptr [bp+di]	;@0F475
@@208:	or	ax, word ptr ds:[7F06h]	;@0F477
@@209:	jg	@@244+2	;@0F47B
@@210:	jg	@@245+1	;@0F47D
@@211:	jg	@@246+1	;@0F47F
@@212:	jg	@@247+1	;@0F481
@@213:	jg	@@248+1	;@0F483
@@214:	jg	@@249+1	;@0F485
@@215:	jg	@@250+1	;@0F487
@@216:	jg	@@251+1	;@0F489
@@217:	jg	@@252+1	;@0F48B
@@218:	jg	@@253+1	;@0F48D
@@219:	jg	@@254+1	;@0F48F
@@220:	jg	@@255+1	;@0F491
@@221:	jg	@@256+1	;@0F493
@@222:	jg	@@257+1	;@0F495
@@223:	jg	@@258+1	;@0F497
@@224:	jg	@@259+1	;@0F499
@@225:	jg	@@260+1	;@0F49B
@@226:	jg	@@261+1	;@0F49D
@@227:	jg	@@262+1	;@0F49F
@@228:	jg	@@231	;@0F4A1
@@229:	add	ax, 0B0Bh	;@0F4A3
@@230:	or	cx, word ptr [bp+di]	;@0F4A6
@@231:	add	word ptr [bp+si+0Bh], di	;@0F4A8
	jg	@@234	;@0F4AB
@@232:	push	cs	;@0F4AD
	jg	@@237	;@0F4AE
	jg	@@263	;@0F4B0
	or	di, word ptr [bx+7Fh]	;@0F4B2
@@233:	or	bh, byte ptr [bx+7Fh]	;@0F4B5
@@234:	jg	@@264+1	;@0F4B8
@@235:	jg	@@265	;@0F4BA
@@236:	jg	@@266	;@0F4BC
@@237:	jg	@@267	;@0F4BE
@@238:	jg	@@268	;@0F4C0
@@239:	jg	@@269	;@0F4C2
@@240:	jg	@@270	;@0F4C4
@@241:	jg	@@270+1	;@0F4C6
	jle	@@271+1	;@0F4C8
	jle	@@273	;@0F4CA
	jle	@@272+1	;@0F4CC
@@242:	jl	@@273+1	;@0F4CE
	jl	@@274	;@0F4D0
@@243:	jle	@@275	;@0F4D2
	jl	@@276	;@0F4D4
	jle	@@276	;@0F4D6
	jl	@@277	;@0F4D8
	jl	@@278	;@0F4DA
	jl	@@278+2	;@0F4DC
	jl	@@278+4	;@0F4DE
	jl	@@279+1	;@0F4E0
	or	cl, byte ptr [bp+si]	;@0F4E2
	or	bh, byte ptr [si+7Ch]	;@0F4E4
	or	bh, byte ptr [si+7Ch]	;@0F4E7
	db	7Ch, 7Ch	; jl @@280+1	;@0F4EA
	db	7Ch, 7Ch	; jl @@281	;@0F4EC
	db	7Ch, 7Ch	; jl @@282	;@0F4EE
	db	7Ch, 7Ch	; jl @@282+2	;@0F4F0
	db	7Ch, 7Ch	; jl @@283	;@0F4F2
	db	7Ch, 7Ch	; jl @@283+2	;@0F4F4
	or	cl, byte ptr [bp+si]	;@0F4F6
	or	cl, byte ptr [bp+si]	;@0F4F8
@@244:	or	bh, byte ptr [si+7Ch]	;@0F4FA
@@245:	db	7Eh, 7Eh	; jle @@284	;@0F4FD
@@246:	db	7Eh, 7Eh	; jle @@285	;@0F4FF
@@247:	db	7Eh, 7Eh	; jle @@286	;@0F501
@@248:	db	7Eh, 7Eh	; jle @@287	;@0F503
@@249:	db	7Eh, 7Eh	; jle @@288	;@0F505
@@250:	db	7Eh, 7Eh	; jle @@289	;@0F507
@@251:	db	7Eh, 7Eh	; jle @@289+2	;@0F509
@@252:	db	7Eh, 7Eh	; jle @@290+1	;@0F50B
@@253:	db	7Eh, 7Eh	; jle @@291	;@0F50D
@@254:	db	7Eh, 7Eh	; jle @@291+2	;@0F50F
@@255:	db	7Eh, 7Eh	; jle @@292+1	;@0F511
@@256:	db	7Eh, 7Eh	; jle @@293	;@0F513
@@257:	db	7Eh, 7Eh	; jle @@294+1	;@0F515
@@258:	db	7Eh, 7Eh	; jle @@295+1	;@0F517
@@259:	db	7Eh, 7Eh	; jle @@296	;@0F519
@@260:	db	7Eh, 7Eh	; jle @@297	;@0F51B
@@261:	db	7Eh, 7Eh	; jle @@298	;@0F51D
@@262:	db	7Eh, 7Eh	; jle @@299	;@0F51F
	db	7Eh, 7Eh	; jle @@300	;@0F521
	db	7Eh, 7Eh	; jle @@301	;@0F523
	db	7Ch, 7Ch	; jl @@301	;@0F525
	or	cl, byte ptr [bp+si]	;@0F527
	or	cl, byte ptr [bp+si]	;@0F529
	db	7Ch, 7Ch	; jl @@302	;@0F52B
	db	7Ch, 7Eh	; jl @@303	;@0F52D
	db	7Eh, 7Ch	; jle @@303	;@0F52F
@@263:	db	7Eh, 7Ch	; jle @@304	;@0F531
	db	7Eh, 7Eh	; jle @@305	;@0F533
	or	bh, byte ptr [bp+7Eh]	;@0F535
@@264:	or	bh, byte ptr [bp+7Eh]	;@0F538
@@265:	db	7Eh, 7Eh	; jle @@307	;@0F53B
@@266:	db	7Eh, 7Eh	; jle @@308	;@0F53D
@@267:	db	7Eh, 7Eh	; jle @@309	;@0F53F
@@268:	db	7Eh, 7Eh	; jle @@310	;@0F541
@@269:	db	7Eh, 7Eh	; jle @@311	;@0F543
@@270:	db	7Eh, 7Eh	; jle @@312	;@0F545
@@271:	db	7Eh, 7Eh	; jle @@313	;@0F547
@@272:	db	7Eh, 7Eh	; jle @@314	;@0F549
@@273:	db	7Eh, 7Eh	; jle @@315	;@0F54B
	db	7Eh, 7Eh	; jle @@316+1	;@0F54D
	push	bx	;@0F54F
@@274:	db	75h, 62h	; jne @@305+1	;@0F550
@@275:	db	73h, 63h	; jae @@306	;@0F552
@@276:	db	72h, 69h	; jb @@309	;@0F554
@@277:	db	70h, 74h	; jo @@316	;@0F556
@@278:	imul	bp, word ptr [bp+67h], 6600h	;@0F558
@@279:	db	72h, 69h	; jb @@313+1	;@0F55D
	db	65h, 6Eh	; outs dx, byte ptr gs:[si]	;@0F55F
	db	64h, 0, 76h, 69h	; add byte ptr [bp+69h], dh	;@0F561
	db	72h, 74h	; jb @@317	;@0F565
@@280:	db	75h, 61h	; jne @@314+1	;@0F567
	insb	;@0F569
@@281:	add	byte ptr [bx+si], al	;@0F56A
@@282:	add	byte ptr ds:[3A00h], dh	;@0F56C
@@283:	db	0, 47h, 0	; add byte ptr [bx], al	;@0F570
	db	0, 2Ah	; add byte ptr [bp+si], ch	;@0F573
	pop	es	;@0F575
	add	byte ptr [bp+si], dl	;@0F576
	adc	dx, word ptr [si]	;@0F578
	adc	ax, 1716h	;@0F57A
@@284:	sbb	bl, byte ptr [bp+di]	;@0F57D
@@285:	sbb	al, 18h	;@0F57F
@@286:	sbb	word ptr [bx+si], cx	;@0F581
@@287:	or	word ptr [bp+si], cx	;@0F583
@@288:	or	cx, word ptr [si]	;@0F585
@@289:	db	0Fh, 10h, 11h	; movups xmm2, [bx+di]	;@0F587
@@290:	or	ax, 250Eh	;@0F58A
@@291:	sub	byte ptr es:[bx], ah	;@0F58D
@@292:	sbb	ax, 201Eh	;@0F590
@@293:	pop	ds	;@0F593
@@294:	and	ah, byte ptr [bx+di]	;@0F594
@@295:	xor	byte ptr [bx], ch	;@0F596
	inc	sp	;@0F598
@@296:	aas	;@0F599
	inc	ax	;@0F59A
@@297:	cmp	di, word ptr [di]	;@0F59B
@@298:	add	word ptr [bp+si], ax	;@0F59D
@@299:	add	ax, word ptr [bx+si]	;@0F59F
@@300:	add	byte ptr [bx+si], al	;@0F5A1
@@301:	add	byte ptr [bx+si], al	;@0F5A3
	add	byte ptr [bx+si], al	;@0F5A5
	add	byte ptr [bx+si], al	;@0F5A7
@@302:	add	byte ptr [bx+si], al	;@0F5A9
	add	byte ptr [bx+si], al	;@0F5AB
@@303:	add	byte ptr [bx+si], al	;@0F5AD
@@304:	add	byte ptr [bx+si], al	;@0F5AF
	add	byte ptr [bx+si], al	;@0F5B1
@@305:	add	byte ptr [bx+si], al	;@0F5B3
	add	byte ptr [bx+si], al	;@0F5B5
@@306:	add	byte ptr [bx+si], al	;@0F5B7
	add	byte ptr [bx+si], al	;@0F5B9
@@307:	add	byte ptr [bx+si], al	;@0F5BB
@@308:	add	byte ptr [bx+si], al	;@0F5BD
@@309:	add	byte ptr [bx+si], al	;@0F5BF
@@310:	add	byte ptr [bx+si], al	;@0F5C1
@@311:	add	byte ptr [bx+si], al	;@0F5C3
@@312:	add	byte ptr [bx+si], al	;@0F5C5
@@313:	add	byte ptr [bx+si], al	;@0F5C7
@@314:	add	byte ptr [bx+si], al	;@0F5C9
@@315:	inc	si	;@0F5CB
@@316:	add	byte ptr [bx+si], al	;@0F5CC
	add	byte ptr [bx+si], al	;@0F5CE
	cmp	al, 0	;@0F5D0
	db	3Eh, 0, 0	; add byte ptr ds:[bx+si], al	;@0F5D2
	db	43h	; inc bx	;@0F5D5
	add	byte ptr [di+41h], al	;@0F5D6
	add	byte ptr [bx+si], al	;@0F5D9
@@317:	add	byte ptr [bx+si], al	;@0F5DB
	add	byte ptr [bx+si], al	;@0F5DD
	add	byte ptr [bx+si], al	;@0F5DF
	add	byte ptr [bx+si], al	;@0F5E1
	add	byte ptr [bx+si], al	;@0F5E3
	add	byte ptr [bx+si], al	;@0F5E5
	add	byte ptr [bx+si], al	;@0F5E7
	add	byte ptr [bx+si], al	;@0F5E9
	add	byte ptr [bx+si], al	;@0F5EB
	add	byte ptr [bx+si], al	;@0F5ED
	add	byte ptr [bx+di+66h], cl	;@0F5EF
	add	byte ptr [bx+si], al	;@0F5F2
	popa	;@0F5F4
	and	byte ptr [bp+di+74h], dh	;@0F5F5
	popa	;@0F5F8
	outsb	;@0F5F9
	db	64h, 61h	; popa	;@0F5FA
	db	72h, 64h	; jb @@319+3	;@0F5FC
	and	byte ptr [bp+di+6Fh], ah	;@0F5FE
	outsb	;@0F601
	db	76h, 65h	; jbe @@320+1	;@0F602
	db	72h, 73h	; jb @@321+2	;@0F604
	imul	bp, word ptr [bx+6Eh], 1E00h	;@0F606
	add	byte ptr [di], bl	;@0F60B
	add	byte ptr [bp+si], ah	;@0F60D
	add	byte ptr [bx+di], ah	;@0F60F
	add	byte ptr [bx+si], ah	;@0F611
	add	byte ptr [bx], bl	;@0F613
	add	byte ptr [bp+si], ch	;@0F615
	add	byte ptr [bx+6], cl	;@0F617
	and	byte ptr [bx+si], al	;@0F61A
	dec	di	;@0F61C
	push	es	;@0F61D
	db	66h, 0, 4Fh, 6	; add byte ptr [bx+6], cl	;@0F61E
	db	3Eh, 0, 4Fh, 6	; add byte ptr ds:[bx+6], cl	;@0F622
	imul	ax, word ptr [bx+si], 4Fh	;@0F626
	push	es	;@0F629
	inc	bx	;@0F62A
	add	byte ptr [bx+6], cl	;@0F62B
	pop	sp	;@0F62E
	add	byte ptr [bx+6], cl	;@0F62F
	cmp	word ptr [bx+si], ax	;@0F632
	dec	di	;@0F634
	push	es	;@0F635
	jo	@@318	;@0F636
@@318:	dec	di	;@0F638
	push	es	;@0F639
	dec	ax	;@0F63A
	add	byte ptr [bx+6], cl	;@0F63B
	das	;@0F63E
	add	byte ptr [bx+6], cl	;@0F63F
	and	ax, 4F00h	;@0F642
	push	es	;@0F645
	xor	al, 0	;@0F646
	dec	di	;@0F648
	push	es	;@0F649
	push	di	;@0F64A
	add	byte ptr [bx+6], cl	;@0F64B
	dec	bp	;@0F64E
	add	byte ptr [bx+6], cl	;@0F64F
	db	65h, 2, 0AFh, 0, 50h	; add ch, byte ptr [bx+5000h]	;@0F652
	db	4, 0AFh	; add al, 0AFh	;@0F657
	add	byte ptr [bx+di], dh	;@0F659
	add	ch, byte ptr [bx+4B00h]	;@0F65B
@@319:	add	ch, byte ptr [bx+5200h]	;@0F65F
	add	byte ptr [bx+6], cl	;@0F663
	db	0Fh, 8	; invd	;@0F666
@@320:	or	byte ptr [bx+si], cl	;@0F668
	or	byte ptr [bx+si], cl	;@0F66A
	or	byte ptr [bx+si], cl	;@0F66C
	or	byte ptr [bx+si], cl	;@0F66E
	or	byte ptr [bx+si], cl	;@0F670
	or	byte ptr ds:[0E0Eh], cl	;@0F672
	push	cs	;@0F676
@@321:	adc	byte ptr ds:[808h], cl	;@0F677
	or	byte ptr [si], cl	;@0F67B
	or	al, 8	;@0F67D
	or	byte ptr [bx+si], al	;@0F67F
	add	byte ptr [bx], dl	;@0F681
	pop	ss	;@0F683
	or	al, 0Ch	;@0F684
	or	al, 0Ch	;@0F686
	or	al, 0Ch	;@0F688
	adc	dl, byte ptr [bp+si]	;@0F68A
	or	cl, byte ptr [bp+si]	;@0F68C
	push	cs	;@0F68E
	sbb	byte ptr [bx+si], dl	;@0F68F
	sbb	byte ptr [si], cl	;@0F691
	or	al, 0	;@0F693
	add	byte ptr [si], ah	;@0F695
	sub	ah, byte ptr [si]	;@0F697
	sub	ah, byte ptr [si]	;@0F699
	sub	cl, byte ptr [si]	;@0F69B
	mov	byte ptr [bp+si], cl	;@0F69D
	add	ax, word ptr [bp+si+4Fh]	;@0F69F
	push	dx	;@0F6A2
	dec	sp	;@0F6A3
	inc	cx	;@0F6A4
	dec	si	;@0F6A5
	inc	sp	;@0F6A6
	inc	bx	;@0F6A7
	add	byte ptr ds:[7063h], ch	;@0F6A8
	jo	@@322	;@0F6AC
@@322:	add	word ptr [bx+si], ax	;@0F6AE
	push	ds	;@0F6B0
	sbb	ax, 2	;@0F6B1
	pop	ds	;@0F6B4
	sbb	ax, 3	;@0F6B5
	and	word ptr [di], bx	;@0F6B8
	add	al, 0	;@0F6BA
	and	bl, byte ptr [di]	;@0F6BC
	add	ax, 2400h	;@0F6BE
	sbb	ax, 6	;@0F6C1
	db	26h, 1Dh, 7, 0	; sbb ax, 7	;@0F6C4
	db	28h, 1Dh	; sub byte ptr [di], bl	;@0F6C8
	or	byte ptr [bx+si], al	;@0F6CA
	sub	bl, byte ptr [di]	;@0F6CC
	or	word ptr [bx+si], ax	;@0F6CE
	sub	al, 1Dh	;@0F6D0
	or	ax, word ptr [bx+si]	;@0F6D2
	xor	byte ptr [di], bl	;@0F6D4
	or	al, 0	;@0F6D6
	xor	bl, byte ptr [di]	;@0F6D8
	or	ax, 3500h	;@0F6DA
	sbb	ax, 0Eh	;@0F6DD
	cmp	byte ptr [di], bl	;@0F6E0
	db	0Fh, 0, 3Bh, 1Dh, 10h, 0, 3Eh, 1Dh, 11h, 0, 41h, 1Dh, 12h, 0, 44h	;@0F6E2
	db	1Dh, 13h, 0, 47h, 1Dh, 14h, 0, 4Ah, 1Dh, 15h, 0, 4Eh, 1Dh, 16h
	db	0, 52h, 1Dh, 17h, 0, 54h, 1Dh, 18h, 0, 56h, 1Dh, 19h, 0, 58h, 1Dh
	db	1Ah, 0, 5Ah, 1Dh, 1Bh, 0, 5Ch, 1Dh, 1Ch, 0, 5Eh, 1Dh, 1Dh, 0, 60h
	db	1Dh, 1Eh, 0, 62h, 1Dh, 1Fh, 0, 65h, 1Dh, 20h, 0, 68h, 1Dh, 21h
	db	0, 6Ah, 1Dh, 22h, 0, 6Ch, 1Dh, 23h, 0, 6Fh, 1Dh, 24h, 0, 72h, 1Dh
	db	25h, 0, 75h, 1Dh, 26h, 0, 63h, 1Dh, 27h, 0, 66h, 1Dh, 28h, 0, 4Bh
	db	1Dh, 29h, 0, 4Fh, 1Dh, 2Ah, 0, 78h, 1Dh, 2Bh, 0, 7Ah, 1Dh, 2Dh
	db	0, 7Ch, 1Dh, 2Eh, 0, 7Fh, 1Dh, 2Fh, 0, 2Eh, 1Dh
L0F762:	xor	byte ptr [bx+si], al	;@0F762
	db	82h, 1Dh, 64h	; sbb byte ptr [di], 64h	;@0F764
	add	byte ptr [di+661Dh], al	;@0F767
	add	byte ptr [bx+si+671Dh], cl	;@0F76B
	add	byte ptr [si+681Dh], cl	;@0F76F
	add	byte ptr [bx+691Dh], cl	;@0F773
	add	byte ptr [di+6A1Dh], dl	;@0F777
	add	byte ptr [si+6B1Dh], bl	;@0F77B
	add	byte ptr [bp+di+6C1Dh], ah	;@0F77F
	add	byte ptr [bp+si+6D1Dh], ch	;@0F783
	add	byte ptr [bp+6E1Dh], ch	;@0F787
	add	byte ptr [bx+6F1Dh], dh	;@0F78B
	db	0, 0C0h	; add al, al	;@0F78F
	sbb	ax, 70h	;@0F791
	enter	711Dh, 0	;@0F794
	rcr	byte ptr [di], cl	;@0F798
	jb	@@1	;@0F79A
@@1:	fstp	dword ptr [di]	;@0F79C
	jae	@@2	;@0F79E
@@2:	ficomp	word ptr [di]	;@0F7A0
	push	cx	;@0F7A2
	db	0, 0E6h	; add dh, ah	;@0F7A3
	sbb	ax, 52h	;@0F7A5
	db	0EAh, 1Dh, 53h, 0, 0EEh	; ljmp 0xee00:0x531d	;@0F7A8
	db	1Dh, 55h, 0, 0F2h, 1Dh, 54h, 0, 0F7h, 1Dh, 57h, 0, 0FBh, 1Dh, 57h	;@0F7AD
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
	db	0F6h, 0E6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h, 0F6h
L10418:	div	dh	;@10418
	div	dh	;@1041A
	div	dh	;@1041C
	div	dh	;@1041E
	div	dh	;@10420
	div	dh	;@10422
	div	dh	;@10424
	div	dh	;@10426
	div	dh	;@10428
	div	dh	;@1042A
	out	0E6h, al	;@1042C
	out	0E6h, al	;@1042E
	out	0E6h, al	;@10430
	out	0E6h, al	;@10432
	out	0E6h, al	;@10434
	out	0E6h, al	;@10436
	out	0E6h, al	;@10438
	out	0E6h, al	;@1043A
	out	0E6h, al	;@1043C
	out	0E6h, al	;@1043E
	out	0E6h, al	;@10440
	out	0E6h, al	;@10442
	out	0E6h, al	;@10444
	out	0E6h, al	;@10446
	out	0E6h, al	;@10448
	out	0E6h, al	;@1044A
L1044C:	out	0E6h, al	;@1044C
	out	0E6h, al	;@1044E
	out	0E6h, al	;@10450
	out	0E6h, al	;@10452
	out	0E6h, al	;@10454
	out	0E6h, al	;@10456
	out	0E6h, al	;@10458
	out	0E6h, al	;@1045A
	out	0E6h, al	;@1045C
	out	0E6h, al	;@1045E
	out	0E6h, al	;@10460
	out	0E6h, al	;@10462
	out	0E6h, al	;@10464
	out	0E6h, al	;@10466
	out	0E6h, al	;@10468
	out	0E6h, al	;@1046A
	out	0E6h, al	;@1046C
	out	0E6h, al	;@1046E
	out	0E6h, al	;@10470
	out	0E6h, al	;@10472
	out	0E6h, al	;@10474
	out	0E6h, al	;@10476
	out	0E6h, al	;@10478
	out	0E6h, al	;@1047A
	out	0E6h, al	;@1047C
	out	0E6h, al	;@1047E
	out	0E6h, al	;@10480
	out	0E6h, al	;@10482
	out	0E6h, al	;@10484
	out	0E6h, al	;@10486
	out	0E6h, al	;@10488
	out	0E6h, al	;@1048A
	out	0E6h, al	;@1048C
	out	0E6h, al	;@1048E
	out	0E6h, al	;@10490
	out	0E6h, al	;@10492
	out	0E6h, al	;@10494
	out	0E6h, al	;@10496
	out	0E6h, al	;@10498
	out	0E6h, al	;@1049A
	out	0E6h, al	;@1049C
	out	0E6h, al	;@1049E
	out	0E6h, al	;@104A0
	out	0E6h, al	;@104A2
	out	0E6h, al	;@104A4
	out	0E6h, al	;@104A6
	out	0E6h, al	;@104A8
	out	0E6h, al	;@104AA
	out	0E6h, al	;@104AC
L104AE:	out	0E6h, al	;@104AE
	out	0E6h, al	;@104B0
	out	0E6h, al	;@104B2
	out	0E6h, al	;@104B4
	out	0E6h, al	;@104B6
	out	0E6h, al	;@104B8
	out	0ECh, al	;@104BA
	out	0E6h, al	;@104BC
	in	al, dx	;@104BE
	out	0E6h, al	;@104BF
	out	0E6h, al	;@104C1
	out	0E6h, al	;@104C3
	out	0E6h, al	;@104C5
	out	0E6h, al	;@104C7
	out	0E6h, al	;@104C9
	db	8, 0E6h	; or dh, ah	;@104CB
	out	0E6h, al	;@104CD
	out	0E6h, al	;@104CF
	out	0E6h, al	;@104D1
	in	ax, 0E6h	;@104D3
	out	0E6h, al	;@104D5
	out	0E5h, al	;@104D7
	out	0E6h, al	;@104D9
	out	0E6h, al	;@104DB
	out	0E6h, al	;@104DD
	out	0E2h, al	;@104DF
	cmc	;@104E1
	cmc	;@104E2
	cmc	;@104E3
	cmc	;@104E4
	cmc	;@104E5
	cmc	;@104E6
	cmc	;@104E7
	cmc	;@104E8
	cmc	;@104E9
	cmc	;@104EA
	out	0E6h, al	;@104EB
	out	0E6h, al	;@104ED
	out	0E6h, al	;@104EF
	out	0F6h, al	;@104F1
	div	dh	;@104F3
	div	dh	;@104F5
	div	dh	;@104F7
	div	dh	;@104F9
	div	dh	;@104FB
	div	dh	;@104FD
L104FF:	div	dh	;@104FF
	div	dh	;@10501
	div	dh	;@10503
	div	dh	;@10505
L10507:	div	dh	;@10507
	div	dh	;@10509
	mul	dh	;@1050B
	out	0E6h, al	;@1050D
	out	0F6h, al	;@1050F
	out	0F6h, al	;@10511
	div	dh	;@10513
	div	dh	;@10515
	div	dh	;@10517
	div	dh	;@10519
	div	dh	;@1051B
	div	dh	;@1051D
	div	dh	;@1051F
	div	dh	;@10521
	div	dh	;@10523
	div	dh	;@10525
	div	dh	;@10527
	div	dh	;@10529
	mul	dh	;@1052B
	out	0E6h, al	;@1052D
	out	0E6h, al	;@1052F
	out	0E6h, al	;@10531
	out	0E6h, al	;@10533
	out	0E6h, al	;@10535
	out	0E6h, al	;@10537
	out	0E6h, al	;@10539
	out	0E6h, al	;@1053B
	out	0E6h, al	;@1053D
	out	0E6h, al	;@1053F
	out	0E6h, al	;@10541
	out	0E6h, al	;@10543
	out	0E6h, al	;@10545
	out	0E6h, al	;@10547
	out	0E6h, al	;@10549
	out	0E6h, al	;@1054B
	out	0E6h, al	;@1054D
	out	0E6h, al	;@1054F
	out	0E6h, al	;@10551
	out	0E6h, al	;@10553
	out	0E6h, al	;@10555
	out	0E6h, al	;@10557
	out	0E6h, al	;@10559
	out	0E6h, al	;@1055B
	out	0E6h, al	;@1055D
	out	0E6h, al	;@1055F
	out	0E6h, al	;@10561
	out	0E6h, al	;@10563
	out	0E6h, al	;@10565
	out	0E6h, al	;@10567
	out	0E6h, al	;@10569
	out	0E6h, al	;@1056B
	out	0E6h, al	;@1056D
	out	0E6h, al	;@1056F
	out	0E6h, al	;@10571
	out	0E6h, al	;@10573
	out	0E6h, al	;@10575
	out	0E6h, al	;@10577
	out	0E6h, al	;@10579
	out	0E6h, al	;@1057B
	out	0E6h, al	;@1057D
	out	0E6h, al	;@1057F
	out	0E6h, al	;@10581
	out	0E6h, al	;@10583
	out	0E6h, al	;@10585
	out	0E6h, al	;@10587
	out	0E6h, al	;@10589
	out	0E6h, al	;@1058B
	out	0E6h, al	;@1058D
	out	0E6h, al	;@1058F
	out	0E6h, al	;@10591
	out	0E6h, al	;@10593
	out	0E6h, al	;@10595
	out	0E6h, al	;@10597
	out	0E6h, al	;@10599
	out	0E6h, al	;@1059B
	out	0E6h, al	;@1059D
	out	0E6h, al	;@1059F
	out	0E6h, al	;@105A1
	out	0E6h, al	;@105A3
	out	0E6h, al	;@105A5
	out	0E6h, al	;@105A7
	out	0E6h, al	;@105A9
	out	0F7h, al	;@105AB
	out	0E6h, al	;@105AD
	out	0E6h, al	;@105AF
	add	byte ptr [bx+si], al	;@105B1
	add	byte ptr [bx+si], al	;@105B3
	add	byte ptr [bx+si], al	;@105B5
	add	byte ptr [bx+si+7FFFh], al	;@105B7
	push	bx	;@105BB
	push	sp	;@105BC
	inc	sp	;@105BD
	inc	bx	;@105BE
	pop	di	;@105BF
	pop	di	;@105C0
	add	byte ptr [bp+di+70h], ah	;@105C1
	insb	;@105C4
	db	75h, 73h	; jne @@2	;@105C5
	db	70h, 6Ch	; jo @@1+2	;@105C7
	db	75h, 73h	; jne @@3+1	;@105C9
	add	byte ptr [bp+49h], al	;@105CB
	dec	sp	;@105CE
	inc	bp	;@105CF
	pop	di	;@105D0
	pop	di	;@105D1
	add	byte ptr [si+49h], cl	;@105D2
	dec	si	;@105D5
	inc	bp	;@105D6
	pop	di	;@105D7
	pop	di	;@105D8
	add	byte ptr [si+41h], al	;@105D9
	push	sp	;@105DC
	inc	bp	;@105DD
	pop	di	;@105DE
	pop	di	;@105DF
	add	byte ptr [si+49h], dl	;@105E0
	dec	bp	;@105E3
	inc	bp	;@105E4
	pop	di	;@105E5
	pop	di	;@105E6
	add	byte ptr [si+65h], ah	;@105E7
	db	66h, 69h, 6Eh, 65h, 64h, 0, 0Ah, 1Ah	; imul ebp, dword ptr [bp+65h], 1A0A0064h	;@105EA
	or	al, byte ptr [bx+si]	;@105F2
	and	al, byte ptr [bx+si]	;@105F4
	and	byte ptr [bx+si], ah	;@105F6
	and	byte ptr [bp+di], bh	;@105F8
	or	word ptr [di], cx	;@105FA
	or	al, byte ptr [bx+si]	;@105FC
	and	byte ptr [bx+si], ah	;@105FE
	and	byte ptr [bp+di], bh	;@10600
	or	word ptr [bx+si], ax	;@10602
	add	byte ptr [bx+si], al	;@10604
	add	byte ptr [bx+si], al	;@10606
	add	byte ptr [bx+si], al	;@10608
	add	byte ptr [bx+si], al	;@1060A
	db	36h, 25h, 3Eh, 25h	; and ax, 253Eh	;@1060C
	db	45h	; inc bp	;@10610
	and	ax, 254Fh	;@10611
	db	3Eh, 25h, 45h, 25h	; and ax, 2545h	;@10614
	db	57h	; push di	;@10618
	and	ax, 255Fh	;@10619
	db	66h, 25h, 70h, 25h, 78h, 25h	; and eax, 25782570h	;@1061C
	db	7Fh, 25h	; jg @@4+1	;@10622
	mov	word ptr [di], sp	;@10624
	xchg	ax, cx	;@10626
	and	ax, 2598h	;@10627
	mov	byte ptr ds:[0AA25h], al	;@1062A
	and	ax, 25B1h	;@1062D
	mov	bx, 0C425h	;@10630
@@1:	and	ax, 25CDh	;@10633
	db	0D6h	; salc	;@10636
	and	ax, 25DFh	;@10637
@@2:	call	L0F762	;@1063A
@@3:	and	ax, 253Eh	;@1063D
	inc	bp	;@10640
	and	ax, 25FAh	;@10641
	db	3Eh, 25h, 45h, 25h	; and ax, 2545h	;@10644
@@4:	db	3, 26h, 5Fh, 25h	; add sp, word ptr ds:[255Fh]	;@10648
	db	66h, 25h, 0Ch, 26h, 78h, 25h	; and eax, 2578260Ch	;@1064C
	db	7Fh, 25h	; jg @@5+1	;@10652
	adc	ax, 9126h	;@10654
	and	ax, 2598h	;@10657
	push	ds	;@1065A
	db	26h, 0AAh	; stosb	;@1065B
	db	25h, 0B1h, 25h	; and ax, 25B1h	;@1065D
	daa	;@10660
	db	26h, 27h	; daa	;@10661
	db	26h, 31h, 26h, 3Bh, 26h	; xor word ptr es:[263Bh], sp	;@10663
	inc	bp	;@10668
	db	26h, 4Fh	; dec di	;@10669
	db	26h, 59h	; pop cx	;@1066B
	xchg	word ptr es:[bp+di], cx	;@1066D
	bound	sp, dword ptr ds:[0B87h]	;@10670
	add	byte ptr [bx+si], al	;@10674
	add	word ptr [bx+si], ax	;@10676
@@5:	add	byte ptr [bx+si], al	;@10678
	add	byte ptr [bx+si], al	;@1067A
	add	byte ptr [bx+si], al	;@1067C
	add	byte ptr [bx+si], al	;@1067E
	add	byte ptr [bx+si], al	;@10680
	add	byte ptr [bx+si], al	;@10682
	add	byte ptr [bx+si], al	;@10684
	add	byte ptr [bx+si], al	;@10686
	add	byte ptr [bx+si], al	;@10688
	add	byte ptr [bx+di], al	;@1068A
	add	byte ptr [bx+si], al	;@1068C
	add	byte ptr [bx+si], al	;@1068E
	add	byte ptr [bx+si], al	;@10690
	add	byte ptr [bx+si], al	;@10692
	add	byte ptr [bx+si], al	;@10694
	add	byte ptr [bx+si], al	;@10696
	add	byte ptr [bx+si], al	;@10698
	add	byte ptr [bx+si], al	;@1069A
	add	byte ptr [bx+si], al	;@1069C
	add	byte ptr [bx+si], al	;@1069E
	add	byte ptr [bx+si], al	;@106A0
	add	byte ptr [bx+si], al	;@106A2
	add	byte ptr [bx+si], al	;@106A4
	add	byte ptr [bx+si], al	;@106A6
	add	byte ptr [bx+si], al	;@106A8
	add	byte ptr [bx+si], al	;@106AA
	add	byte ptr [bx+si], al	;@106AC
	add	byte ptr [bx+si], al	;@106AE
	add	byte ptr [bx+si], al	;@106B0
	pusha	;@106B2
	pusha	;@106B3
	pusha	;@106B4
	pusha	;@106B5
	pusha	;@106B6
	pusha	;@106B7
	push	sp	;@106B8
	inc	bx	;@106B9
	xor	ch, byte ptr ds:[30h]	;@106BA
	add	byte ptr [bx+si], al	;@106BE
	add	ax, word ptr [bp+di]	;@106C0
	add	al, 3	;@106C2
	add	al, 5	;@106C4
	arpl	word ptr [bx+si], si	;@106C6
	db	74h, 2Eh	; je @@6	;@106C8
	outsw	;@106CA
	db	62h, 6Ah, 0	; bound bp, dword ptr [bp+si]	;@106CB
	db	63h, 73h, 2Eh	; arpl word ptr [bp+di+2Eh], si	;@106CE
	insb	;@106D1
	db	69h, 62h, 0, 6Dh, 61h	; imul sp, word ptr [bp+si], 616Dh	;@106D2
	db	74h, 68h	; je @@9+3	;@106D7
	db	73h, 2Eh	; jae @@7+1	;@106D9
	insb	;@106DB
	db	69h, 62h, 0, 63h, 30h	; imul sp, word ptr [bp+si], 3063h	;@106DC
	db	73h, 2Eh	; jae @@8	;@106E1
	outsw	;@106E3
	db	62h, 6Ah, 0	; bound bp, dword ptr [bp+si]	;@106E4
	db	63h, 30h	; arpl word ptr [bx+si], si	;@106E7
	insw	;@106E9
	outs	dx, word ptr cs:[si]	;@106EA
	db	62h, 6Ah, 0	; bound bp, dword ptr [bp+si]	;@106EC
	db	63h, 6Dh, 2Eh	; arpl word ptr [di+2Eh], bp	;@106EF
	insb	;@106F2
	db	69h, 62h, 0, 6Dh, 61h	; imul sp, word ptr [bp+si], 616Dh	;@106F3
@@6:	db	74h, 68h	; je @@10+1	;@106F8
	insw	;@106FA
	db	2Eh, 6Ch	; insb	;@106FB
	db	69h, 62h, 0, 63h, 30h	; imul sp, word ptr [bp+si], 3063h	;@106FD
	arpl	word ptr ds:[626Fh], bp	;@10702
	push	0	;@10706
@@7:	arpl	word ptr [bp+di+2Eh], sp	;@10708
	insb	;@1070B
	db	69h, 62h, 0, 6Dh, 61h	; imul sp, word ptr [bp+si], 616Dh	;@1070C
@@8:	db	74h, 68h	; je @@11+1	;@10711
	arpl	word ptr ds:[696Ch], bp	;@10713
	bound	ax, dword ptr [bx+si]	;@10717
	arpl	word ptr [bx+si], si	;@10719
	insb	;@1071B
	outs	dx, word ptr cs:[si]	;@1071C
	db	62h, 6Ah, 0	; bound bp, dword ptr [bp+si]	;@1071E
	db	63h, 6Ch, 2Eh	; arpl word ptr [si+2Eh], bp	;@10721
	insb	;@10724
	db	69h, 62h, 0, 6Dh, 61h	; imul sp, word ptr [bp+si], 616Dh	;@10725
	db	74h, 68h	; je @@13+1	;@1072A
	insb	;@1072C
	db	2Eh, 6Ch	; insb	;@1072D
	db	69h, 62h, 0, 63h, 30h	; imul sp, word ptr [bp+si], 3063h	;@1072F
	push	6F2Eh	;@10734
	db	62h, 6Ah, 0	; bound bp, dword ptr [bp+si]	;@10737
	db	63h, 68h, 2Eh	; arpl word ptr [bx+si+2Eh], bp	;@1073A
	insb	;@1073D
@@9:	db	69h, 62h, 0, 6Dh, 61h	; imul sp, word ptr [bp+si], 616Dh	;@1073E
	db	74h, 68h	; je @@14+2	;@10743
	push	6C2Eh	;@10745
	db	69h, 62h, 0, 63h, 30h	; imul sp, word ptr [bp+si], 3063h	;@10748
	db	66h, 74h, 2Eh	; je @@11+4	;@1074D
	outsw	;@10750
	db	62h, 6Ah, 0	; bound bp, dword ptr [bp+si]	;@10751
	db	63h, 30h	; arpl word ptr [bx+si], si	;@10754
	db	66h, 73h, 2Eh	; jae @@12	;@10756
	db	6Fh	; outsw	;@10759
	db	62h, 6Ah, 0	; bound bp, dword ptr [bp+si]	;@1075A
	db	63h, 30h	; arpl word ptr [bx+si], si	;@1075D
	db	66h, 6Dh	; insd	;@1075F
@@10:	outs	dx, word ptr cs:[si]	;@10761
	db	62h, 6Ah, 0	; bound bp, dword ptr [bp+si]	;@10763
	db	63h, 30h	; arpl word ptr [bx+si], si	;@10766
	db	66h, 63h, 2Eh, 6Fh, 62h	; arpl word ptr ds:[626Fh], bp	;@10768
	db	6Ah, 0	; push 0	;@1076D
	arpl	word ptr [bx+si], si	;@1076F
	db	66h, 6Ch	; insb	;@10771
	db	2Eh, 6Fh	; outs dx, word ptr cs:[si]	;@10773
	db	62h, 6Ah, 0	; bound bp, dword ptr [bp+si]	;@10775
	db	63h, 30h	; arpl word ptr [bx+si], si	;@10778
@@11:	db	66h, 68h, 2Eh, 6Fh, 62h, 6Ah	; push 6A626F2Eh	;@1077A
	add	byte ptr [bp+di+30h], ah	;@10780
	inc	ax	;@10783
	db	74h, 2Eh	; je @@15	;@10784
	outsw	;@10786
@@12:	db	62h, 6Ah, 0	; bound bp, dword ptr [bp+si]	;@10787
	db	63h, 30h	; arpl word ptr [bx+si], si	;@1078A
	inc	ax	;@1078C
	db	73h, 2Eh	; jae @@16	;@1078D
	outsw	;@1078F
	db	62h, 6Ah, 0	; bound bp, dword ptr [bp+si]	;@10790
@@13:	db	63h, 30h	; arpl word ptr [bx+si], si	;@10793
	inc	ax	;@10795
	insw	;@10796
	outs	dx, word ptr cs:[si]	;@10797
	db	62h, 6Ah, 0	; bound bp, dword ptr [bp+si]	;@10799
	db	63h, 30h	; arpl word ptr [bx+si], si	;@1079C
	inc	ax	;@1079E
	arpl	word ptr ds:[626Fh], bp	;@1079F
	push	0	;@107A3
	arpl	word ptr [bx+si], si	;@107A5
	inc	ax	;@107A7
	insb	;@107A8
	outs	dx, word ptr cs:[si]	;@107A9
@@14:	db	62h, 6Ah, 0	; bound bp, dword ptr [bp+si]	;@107AB
	db	63h, 30h	; arpl word ptr [bx+si], si	;@107AE
	inc	ax	;@107B0
	push	6F2Eh	;@107B1
@@15:	db	62h, 6Ah, 0	; bound bp, dword ptr [bp+si]	;@107B4
	db	63h, 77h, 69h	; arpl word ptr [bx+69h], si	;@107B7
	outsb	;@107BA
	db	73h, 2Eh	; jae @@17	;@107BB
@@16:	insb	;@107BD
	db	69h, 62h, 0, 63h, 77h	; imul sp, word ptr [bp+si], 7763h	;@107BE
	db	69h, 6Eh, 6Dh, 2Eh, 6Ch	; imul bp, word ptr [bp+6Dh], 6C2Eh	;@107C3
	db	69h, 62h, 0, 63h, 77h	; imul sp, word ptr [bp+si], 7763h	;@107C8
	db	69h, 6Eh, 63h, 2Eh, 6Ch	; imul bp, word ptr [bp+63h], 6C2Eh	;@107CD
	db	69h, 62h, 0, 63h, 77h	; imul sp, word ptr [bp+si], 7763h	;@107D2
	db	69h, 6Eh, 6Ch, 2Eh, 6Ch	; imul bp, word ptr [bp+6Ch], 6C2Eh	;@107D7
	db	69h, 62h, 0, 63h, 77h	; imul sp, word ptr [bp+si], 7763h	;@107DC
	db	69h, 6Eh, 68h, 2Eh, 6Ch	; imul bp, word ptr [bp+68h], 6C2Eh	;@107E1
	db	69h, 62h, 0, 74h, 61h	; imul sp, word ptr [bp+si], 6174h	;@107E6
@@17:	db	73h, 6Dh	; jae @@21	;@107EB
	db	2Eh, 65h, 78h, 65h	; js @@19	;@107ED
	db	0, 74h, 75h	; add byte ptr [si+75h], dh	;@107F1
	db	72h, 62h	; jb @@20	;@107F4
	outsw	;@107F6
	arpl	word ptr ds:[6663h], bp	;@107F7
	db	67h, 0, 3Ah	; add byte ptr [edx], bh	;@107FB
	or	ax, 0Ah	;@107FE
	db	2Eh, 61h	; popa	;@10801
	db	73h, 6Dh	; jae @@22	;@10803
	add	byte ptr ds:[7063h], ch	;@10805
	jo	@@18	;@10809
@@18:	das	;@1080B
	outsw	;@1080C
	add	byte ptr [bx], ch	;@1080D
	inc	sp	;@1080F
	pop	di	;@10810
	pop	di	;@10811
	push	sp	;@10812
	dec	cx	;@10813
	dec	si	;@10814
	pop	cx	;@10815
	pop	di	;@10816
	pop	di	;@10817
	and	byte ptr [bx+si], al	;@10818
	das	;@1081A
	inc	sp	;@1081B
	pop	di	;@1081C
	pop	di	;@1081D
	push	bx	;@1081E
	dec	bp	;@1081F
	inc	cx	;@10820
	dec	sp	;@10821
	dec	sp	;@10822
	pop	di	;@10823
	pop	di	;@10824
	and	byte ptr [bx+si], al	;@10825
	das	;@10827
	inc	sp	;@10828
	pop	di	;@10829
	pop	di	;@1082A
	dec	bp	;@1082B
	inc	bp	;@1082C
	inc	sp	;@1082D
	dec	cx	;@1082E
	push	bp	;@1082F
	dec	bp	;@10830
	pop	di	;@10831
	pop	di	;@10832
	and	byte ptr [bx+si], al	;@10833
	das	;@10835
	inc	sp	;@10836
	pop	di	;@10837
	pop	di	;@10838
	inc	bx	;@10839
	dec	di	;@1083A
	dec	bp	;@1083B
	push	ax	;@1083C
	inc	cx	;@1083D
	inc	bx	;@1083E
	push	sp	;@1083F
	pop	di	;@10840
	pop	di	;@10841
	and	byte ptr [bx+si], al	;@10842
	das	;@10844
	inc	sp	;@10845
	pop	di	;@10846
	pop	di	;@10847
	dec	sp	;@10848
	inc	cx	;@10849
	push	dx	;@1084A
	inc	di	;@1084B
	inc	bp	;@1084C
	pop	di	;@1084D
	pop	di	;@1084E
	and	byte ptr [bx+si], al	;@1084F
	das	;@10851
	inc	sp	;@10852
	pop	di	;@10853
	pop	di	;@10854
	dec	ax	;@10855
@@19:	push	bp	;@10856
	inc	di	;@10857
@@20:	inc	bp	;@10858
	pop	di	;@10859
@@21:	pop	di	;@1085A
	and	byte ptr [bx+si], al	;@1085B
	das	;@1085D
	inc	sp	;@1085E
	pop	di	;@1085F
	pop	di	;@10860
	push	ax	;@10861
	inc	cx	;@10862
	push	bx	;@10863
	inc	bx	;@10864
	inc	cx	;@10865
	dec	sp	;@10866
	pop	di	;@10867
	pop	di	;@10868
	and	byte ptr [bx+si], al	;@10869
	das	;@1086B
	inc	sp	;@1086C
	pop	di	;@1086D
	pop	di	;@1086E
	inc	si	;@1086F
	inc	cx	;@10870
	push	bx	;@10871
@@22:	push	sp	;@10872
	inc	bx	;@10873
	inc	cx	;@10874
	dec	sp	;@10875
	dec	sp	;@10876
	pop	di	;@10877
	pop	di	;@10878
	and	byte ptr [bx+si], al	;@10879
	das	;@1087B
	inc	sp	;@1087C
	pop	di	;@1087D
	pop	di	;@1087E
	inc	bx	;@1087F
	inc	sp	;@10880
	inc	bp	;@10881
	inc	bx	;@10882
	dec	sp	;@10883
	pop	di	;@10884
	pop	di	;@10885
	and	byte ptr [bx+si], al	;@10886
	das	;@10888
	db	65h, 0, 2Fh	; add byte ptr [bx], ch	;@10889
	db	72h, 0	; jb @@23	;@1088C
@@23:	das	;@1088E
	db	7Ah, 69h	; jp @@27+1	;@1088F
	add	byte ptr [bx], ch	;@10891
	insw	;@10893
	insb	;@10894
	add	byte ptr [bx+si], ah	;@10895
	das	;@10897
	add	byte ptr [bx+si], ah	;@10898
	sub	al, 0	;@1089A
	and	byte ptr [bx+si], ah	;@1089C
	cmp	ax, word ptr [bx+si]	;@1089E
	sub	cx, word ptr [di]	;@108A0
	or	al, byte ptr [bx+si]	;@108A2
	db	74h, 75h	; je @@29	;@108A4
	db	72h, 62h	; jb @@28	;@108A6
	outsw	;@108A8
	arpl	word ptr ds:[6C24h], bp	;@108A9
	outsb	;@108AD
	add	byte ptr [bx], ch	;@108AE
	outsw	;@108B0
	sub	ax, 2F00h	;@108B1
	db	76h, 2Bh	; jbe @@25	;@108B4
	add	byte ptr [bx], ch	;@108B6
	db	76h, 2Dh	; jbe @@26	;@108B8
	add	byte ptr ds:[6C64h], ch	;@108BA
	insb	;@108BE
	add	byte ptr [bx], ch	;@108BF
	jns	@@24	;@108C1
@@24:	das	;@108C3
	push	sp	;@108C4
	db	77h, 64h	; ja @@30	;@108C5
	add	byte ptr [bx], ch	;@108C7
	push	sp	;@108C9
	add	byte ptr [bx], ch	;@108CA
	outsw	;@108CC
	sub	ax, 0D2Bh	;@108CD
	or	al, byte ptr [bx+si]	;@108D0
	dec	di	;@108D2
	push	si	;@108D3
	inc	bp	;@108D4
	push	dx	;@108D5
	dec	sp	;@108D6
	inc	cx	;@108D7
	pop	cx	;@108D8
	db	2Eh, 4Ch	; dec sp	;@108D9
	db	49h	; dec cx	;@108DB
	inc	dx	;@108DC
	add	byte ptr [bx+di+4Dh], cl	;@108DD
	push	ax	;@108E0
@@25:	dec	di	;@108E1
	push	dx	;@108E2
	push	sp	;@108E3
	db	2Eh, 4Ch	; dec sp	;@108E4
	db	49h	; dec cx	;@108E6
@@26:	inc	dx	;@108E7
	add	byte ptr [di+4Dh], al	;@108E8
	push	bp	;@108EB
	db	2Eh, 4Ch	; dec sp	;@108EC
	db	49h	; dec cx	;@108EE
	inc	dx	;@108EF
	add	byte ptr [bp+50h], al	;@108F0
	cmp	byte ptr [bx], dh	;@108F3
	db	2Eh, 4Ch	; dec sp	;@108F5
	db	49h	; dec cx	;@108F7
	inc	dx	;@108F8
@@27:	add	byte ptr ds:[6564h], ch	;@108F9
	db	66h, 0, 74h, 6Ch	; add byte ptr [si+6Ch], dh	;@108FD
	db	69h, 6Eh, 6Bh, 2Eh, 65h	; imul bp, word ptr [bp+6Bh], 652Eh	;@10901
	db	78h, 65h	; js L1096B+2	;@10906
	add	byte ptr [bx+si], ah	;@10908
@@28:	inc	ax	;@1090A
	db	74h, 75h	; je L10980+2	;@1090B
	db	72h, 62h	; jb L10971	;@1090D
	outsw	;@1090F
	arpl	word ptr ds:[6C24h], bp	;@10910
	outsb	;@10914
	add	byte ptr [bx+si], al	;@10915
	add	byte ptr [di], al	;@10917
	add	byte ptr [di], al	;@10919
@@29:	add	byte ptr [di], al	;@1091B
	add	byte ptr ds:[0], al	;@1091D
	add	byte ptr [bx+si], al	;@10921
	add	byte ptr [bx+si], al	;@10923
	add	byte ptr [bx+si], al	;@10925
	add	byte ptr [bx+si], al	;@10927
	add	byte ptr [bx+si], al	;@10929
@@30:	add	byte ptr [bx+si], al	;@1092B
	add	byte ptr [di], al	;@1092D
	add	byte ptr [bx+si], al	;@1092F
	add	byte ptr [bx+si], al	;@10931
	add	byte ptr [bx+si], al	;@10933
	add	byte ptr [bx+si], al	;@10935
	add	byte ptr [bx+si], al	;@10937
	add	byte ptr [bx+si], al	;@10939
	add	byte ptr [bx+si], al	;@1093B
	add	byte ptr [bx+si], al	;@1093D
	add	byte ptr [bx+si], al	;@1093F
	add	byte ptr [bx+si], al	;@10941
	add	byte ptr [bp+si+28h], dh	;@10943
	xchg	word ptr [bp+di], cx	;@10946
	add	byte ptr [bx+si], al	;@10948
	db	7Bh, 28h	; jnp L10974	;@1094A
	xchg	word ptr [bp+di], cx	;@1094C
	add	byte ptr [bx+si], al	;@1094E
	test	word ptr [bx+si], bp	;@10950
	xchg	word ptr [bp+di], cx	;@10952
	add	byte ptr [bx+di], al	;@10954
	nop	;@10956
L10957:	sub	byte ptr [bx+10Bh], al	;@10957
	add	byte ptr [si-78D8h], bl	;@1095B
	or	ax, word ptr [bx+di]	;@1095F
	add	word ptr [bp-78D8h], sp	;@10961
	or	ax, word ptr [bx+di]	;@10965
	db	1, 0AFh, 28h, 0	; add word ptr [bx+28h], bp	;@10967
L1096B:	db	0, 6, 0, 0	; add byte ptr ds:[0], al	;@1096B
	mov	bl, 28h	;@1096F
L10971:	add	al, byte ptr [bx+si]	;@10971
	push	es	;@10973
L10974:	add	al, byte ptr ds:[28B7h]	;@10974
	add	al, 0	;@10978
	push	es	;@1097A
	add	ax, word ptr [bp+si]	;@1097B
	mov	bx, 628h	;@1097D
L10980:	add	byte ptr ds:[401h], al	;@10980
	mov	di, 828h	;@10984
	add	byte ptr ds:[0A06h], al	;@10987
	ret	;@1098B
	db	28h, 9, 0, 6, 7, 0Ch, 0C7h, 28h, 0Ah, 0, 6, 5, 8, 0CBh, 28h, 0Bh	;@1098C
	db	0, 6, 4, 18h, 0CFh, 28h, 0Ch, 0, 6, 10h, 10h, 0D3h, 28h, 0Dh, 0
	db	6, 13h, 0Eh, 0D7h, 28h, 0Eh, 0, 6, 11h, 14h, 0DBh, 28h, 0Fh, 0
	db	6, 12h, 1Ah, 0DFh, 28h, 0, 0, 2, 8, 0, 0E3h, 28h, 4, 0, 2, 0Bh
	db	2, 0E7h, 28h, 6, 0, 2, 9, 4, 0EBh, 28h, 2, 0, 2, 0Ah, 6, 0EFh
	db	28h, 1, 0, 2, 0Ch, 1, 0F3h, 28h, 5, 0, 2, 0Fh, 3, 0F7h, 28h, 7
	db	0, 2, 0Dh, 5, 0FBh, 28h, 3, 0, 2, 0Eh, 7, 0FFh, 28h, 0FFh, 0FFh
	db	6, 0, 16h, 0, 0, 0, 0, 0, 0, 0, '__TINY__', 0, '__SMALL__', 0
	db	'__MEDIUM__', 0, '__COMPACT__', 0, '__LARGE__', 0, '__HUGE__'
	db	0, '_AX', 0, '_DX', 0, '_BX', 0, '_CX', 0, '_SI', 0, '_DI', 0
	db	'_BP', 0, '_SP', 0, '_ES', 0, '_DS', 0, '_CS', 0, '_SS', 0, '_AL'
	db	0, '_BL', 0, '_CL', 0, '_DL', 0, '_AH', 0, '_BH', 0, '_CH', 0
	db	'_DH', 0, '_FLAGS', 0, '_TEXT', 0, 'CODE', 0, '_data', 0, 'dgroup'
	db	0, '_bss', 0, 'FAR_DATA', 0, '_text', 0, 31h, 0FBh, 0, '__MULTI_THREAD__'
	db	0, '__SINGLE_THREAD__', 0, '__DLL__', 0, '__OS2__', 0, '__MSDOS__'
	db	0, '_Windows', 0, '__TURBOC__', 0, '0x0297', 0FBh, 0, '__BORLANDC__'
	db	0, '0x0200', 0FBh, 0, '__TCPLUSPLUS__', 0, '__BCPLUSPLUS__', 0
	db	'__OVERLAY__', 0, '__PASCAL__', 0, '__FASTCALL__', 0, '__CDECL__'
	db	0, '_FAR', 0, '_INIT_', 0, 'INITDATA', 0, '_EXIT_', 0, 'EXITDATA'
	db	0, 0FFh, 0FFh, 0Fh, 0, 'TCDEF.SYM', 0, 'command line', 0, 'configuration file'
	db	0, 59h, 6Fh, 0, 'Yo-', 0, 76h, 0, 76h, 2Dh, 0, 76h, 69h, 0, 'vi-'
	db	0, 0, 9, '?debug', 9, 43h, 20h, 0, 2Bh, 0Dh, 0Ah, 9, '?debug'
	db	9, 43h, 20h, 0, 0Dh, 0Ah, 0, 9, 'extrn', 9, 0, 'near', 0, 9, 'publicdll'
	db	9, 0, 9, 'public', 9, 0, 9, 'equ', 9, 's@+', 0, 9, 'equ', 9, 0
	db	9, '?debug', 9, 46h, 20h, 0, 30h, 35h, 0, 30h, 31h, 0, 64h, 40h
	db	0, 62h, 40h, 0, 77h, 2Bh, 0, 0, 0, 0, '__turboFloat', 0, 0, 0A6h
	db	2Eh, 7Ah, 0, 0A8h, 2Eh, 74h, 0, 0ACh, 2Eh, 74h, 0, 0B0h, 2Eh, 74h
	db	0, 0B4h, 2Eh, 74h, 0, 0B8h, 2Eh, 74h, 0, 0BCh, 2Eh, 74h, 0, 0C0h
	db	2Eh, 7Ah, 0, 0C3h, 2Eh, 7Ah, 0, 0C6h, 2Eh, 74h, 0, 0CAh, 2Eh, 74h
	db	0, 0CFh, 2Eh, 7Ah, 0, 0D2h, 2Eh, 7Ah, 0, 0D5h, 2Eh, 7Ah, 0, 0D8h
	db	2Eh, 74h, 0, 0DEh, 2Eh, 7Ah, 0, 0E1h, 2Eh, 7Ah, 0, 0E4h, 2Eh, 75h
	db	0, 0E9h, 2Eh, 74h, 0, 0EDh, 2Eh, 7Ah, 0, 0F0h, 2Eh, 7Ah, 0, 0F3h
	db	2Eh, 74h, 0, 0F7h, 2Eh, 74h, 0, 0FBh, 2Eh, 74h, 0, 0FFh, 2Eh, 74h
	db	0, 3, 2Fh, 74h, 0, 7, 2Fh, 77h, 0, 0Ch, 2Fh, 77h, 0, 12h, 2Fh
	db	77h, 0, 18h, 2Fh, 7Ah, 0, 1Bh, 2Fh, 74h, 0, 1Fh, 2Fh, 7Ah, 0, '"/t'
	db	0, '&/t', 0, '*/t', 0, 0BDh, 2Eh, 74h, 0, '-/t', 0, '1/z', 0, '4/z'
	db	0, '7/t', 0, ';/z', 0, '>/z', 0, 'A/t', 0, 'D/y', 0, 'J/z', 0
	db	'M/t', 0, 'S/z', 0, 'V/t', 0, '\/t', 0, 'b/t', 0, 'g/t', 0, 'l/t'
	db	0, 'r/~', 0, 'v/t', 0, '{/t', 0, 81h, 2Fh, 74h, 0, 86h, 2Fh, 74h
	db	0, 8Ch, 2Fh, 74h, 0, 91h, 2Fh, 74h, 0, 97h, 2Fh, 74h, 0, 9Eh, 2Fh
	db	74h, 0, 0A6h, 2Fh, 74h, 0, 0ACh, 2Fh, 74h, 0, 0B1h, 2Fh, 74h, 0
	db	0B7h, 2Fh, 74h, 0, 0BDh, 2Fh, 74h, 0, 0C4h, 2Fh, 74h, 0, 0C9h
	db	2Fh, 74h, 0, 0CFh, 2Fh, 74h, 0, 0D5h, 2Fh, 74h, 0, 0DBh, 2Fh, 74h
	db	0, 0E2h, 2Fh, 74h, 0, 0E8h, 2Fh, 74h, 0, 0EFh, 2Fh, 74h, 0, 0F4h
	db	2Fh, 74h, 0, 0FAh, 2Fh, 74h, 0, 2, 30h, 74h, 0, 8, 30h, 74h, 0
	db	0Dh, 30h, 74h, 0, 13h, 30h, 74h, 0, 19h, 30h, 74h, 0, ' 0t', 0
	db	'$0t', 0, ')0t', 0, '/0t', 0, '60t', 0, '=0t', 0, 'D0t', 0, 'K0t'
	db	0, 'R0t', 0, 'X0t', 0, ']0t', 0, 'b0t', 0, 'h0t', 0, 'o0t', 0
	db	'v0t', 0, '|0t', 0, 83h, 30h, 74h, 0, 88h, 30h, 74h, 0, 8Fh, 30h
	db	74h, 0, 96h, 30h, 74h, 0, 9Eh, 30h, 74h, 0, 0A5h, 30h, 74h, 0
	db	0ACh, 30h, 74h, 0, 0B2h, 30h, 74h, 0, 0B8h, 30h, 74h, 0, 0C0h
	db	30h, 74h, 0, 0C7h, 30h, 74h, 0, 0CDh, 30h, 74h, 0, 0D4h, 30h, 74h
	db	0, 0DAh, 30h, 74h, 0, 0DEh, 30h, 74h, 0, 0E4h, 30h, 74h, 0, 0EBh
	db	30h, 74h, 0, 0F0h, 30h, 74h, 0, 0F6h, 30h, 74h, 0, 0FBh, 30h, 74h
	db	0, 1, 31h, 74h, 0, 7, 31h, 74h, 0, 0Eh, 31h, 74h, 0, 13h, 31h
	db	74h, 0, 19h, 31h, 74h, 0, 1Eh, 31h, 74h, 0, '#1t', 0, '+1t', 0
	db	'11t', 0, '91t', 0, 0E3h, 2Fh, 74h, 0, 0F5h, 2Fh, 74h, 0, '=1t'
	db	0, '@1t', 0, 'D1w', 0, 'H1w', 0, 'M1w', 0, 0BCh, 30h, 74h, 0, 'R1t'
	db	0, 'W1t', 0, '\1x', 5, '_1x', 9, 'c1x', 4, 'f1x', 8, 'j1x', 0Ch
	db	'm1x', 16h, 'r1x', 0Ah, 'u1x', 3, 'x1x', 7, '|1x', 2, 7Fh, 31h
	db	78h, 6, 83h, 31h, 78h, 1, 87h, 31h, 78h, 8, 8Bh, 31h, 78h, 4, 90h
	db	31h, 78h, 9, 94h, 31h, 78h, 5, 99h, 31h, 78h, 0Dh, 9Dh, 31h, 78h
	db	0Bh, 0A1h, 31h, 78h, 6, 0A5h, 31h, 78h, 2, 0AAh, 31h, 78h, 7, 0AEh
	db	31h, 78h, 3, 0B3h, 31h, 78h, 0Fh, 0B7h, 31h, 78h, 13h, 0BBh, 31h
	db	78h, 11h, 0BFh, 31h, 78h, 0Bh, 0C3h, 31h, 78h, 0Eh, 0C6h, 31h
	db	78h, 12h, 0C9h, 31h, 78h, 12h, 0CDh, 31h, 78h, 13h, 0D1h, 31h
	db	78h, 10h, 0D4h, 31h, 78h, 0Ah, 0D7h, 31h, 74h, 0, 0DCh, 31h, 74h
	db	0, 0E0h, 31h, 74h, 0, 0E4h, 31h, 74h, 0, 0E8h, 31h, 74h, 0, 0EEh
	db	31h, 74h, 0, 0F2h, 31h, 7Dh, 0, 0F7h, 31h, 77h, 0, 0FCh, 31h, 77h
	db	0, 2, 32h, 77h, 0, 8, 32h, 78h, 17h, 0Dh, 32h, 78h, 14h, 13h, 32h
	db	78h, 15h, 1Ah, 32h, 78h, 15h, '!2x', 14h, 27h, 32h, 74h, 0, '+2t'
	db	0, '/2w', 0, '42w', 0, ':2w', 0, 0F6h, 2Fh, 74h, 0, 40h, 32h, 7Fh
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

Y13F40	segment para public 'CODE'
	assume	cs:Y13F40
	db	1D50h dup (0)	;@13F40
L15C90:	add	byte ptr [bx+si], al	;@15C90
	add	byte ptr [bx+si], al	;@15C92
	add	byte ptr [bx+si], al	;@15C94
	add	byte ptr [bx+si], al	;@15C96
	add	byte ptr [bx+si], al	;@15C98
	add	byte ptr [bx+si], al	;@15C9A
	add	byte ptr [bx+si], al	;@15C9C
	add	byte ptr [bx+si], al	;@15C9E
	add	byte ptr [bx+si], al	;@15CA0
	add	byte ptr [bx+si], al	;@15CA2
	add	byte ptr [bx+si], al	;@15CA4
	add	byte ptr [bx+si], al	;@15CA6
	add	byte ptr [bx+si], al	;@15CA8
	add	byte ptr [bx+si], al	;@15CAA
	add	byte ptr [bx+si], al	;@15CAC
	add	byte ptr [bx+si], al	;@15CAE
	add	byte ptr [bx+si], al	;@15CB0
	add	byte ptr [bx+si], al	;@15CB2
	add	byte ptr [bx+si], al	;@15CB4
	add	byte ptr [bx+si], al	;@15CB6
	add	byte ptr [bx+si], al	;@15CB8
	add	byte ptr [bx+si], al	;@15CBA
	add	byte ptr [bx+si], al	;@15CBC
L15CBE:	add	byte ptr [bx+si], al	;@15CBE
	add	byte ptr [bx+si], al	;@15CC0
	add	byte ptr [bx+si], al	;@15CC2
	add	byte ptr [bx+si], al	;@15CC4
	add	byte ptr [bx+si], al	;@15CC6
	add	byte ptr [bx+si], al	;@15CC8
	add	byte ptr [bx+si], al	;@15CCA
	add	byte ptr [bx+si], al	;@15CCC
	add	byte ptr [bx+si], al	;@15CCE
	add	byte ptr [bx+si], al	;@15CD0
	add	byte ptr [bx+si], al	;@15CD2
	add	byte ptr [bx+si], al	;@15CD4
	add	byte ptr [bx+si], al	;@15CD6
	add	byte ptr [bx+si], al	;@15CD8
	add	byte ptr [bx+si], al	;@15CDA
	add	byte ptr [bx+si], al	;@15CDC
	add	byte ptr [bx+si], al	;@15CDE
	add	byte ptr [bx+si], al	;@15CE0
	add	byte ptr [bx+si], al	;@15CE2
	add	byte ptr [bx+si], al	;@15CE4
	add	byte ptr [bx+si], al	;@15CE6
	add	byte ptr [bx+si], al	;@15CE8
	add	byte ptr [bx+si], al	;@15CEA
	add	byte ptr [bx+si], al	;@15CEC
	add	byte ptr [bx+si], al	;@15CEE
	add	byte ptr [bx+si], al	;@15CF0
	add	byte ptr [bx+si], al	;@15CF2
	add	byte ptr [bx+si], al	;@15CF4
	add	byte ptr [bx+si], al	;@15CF6
	add	byte ptr [bx+si], al	;@15CF8
	add	byte ptr [bx+si], al	;@15CFA
	add	byte ptr [bx+si], al	;@15CFC
	add	byte ptr [bx+si], al	;@15CFE
	add	byte ptr [bx+si], al	;@15D00
	add	byte ptr [bx+si], al	;@15D02
	add	byte ptr [bx+si], al	;@15D04
	add	byte ptr [bx+si], al	;@15D06
	add	byte ptr [bx+si], al	;@15D08
	add	byte ptr [bx+si], al	;@15D0A
	add	byte ptr [bx+si], al	;@15D0C
	add	byte ptr [bx+si], al	;@15D0E
	add	byte ptr [bx+si], al	;@15D10
	add	byte ptr [bx+si], al	;@15D12
	add	byte ptr [bx+si], al	;@15D14
	add	byte ptr [bx+si], al	;@15D16
	add	byte ptr [bx+si], al	;@15D18
	add	byte ptr [bx+si], al	;@15D1A
	add	byte ptr [bx+si], al	;@15D1C
	add	byte ptr [bx+si], al	;@15D1E
	add	byte ptr [bx+si], al	;@15D20
	add	byte ptr [bx+si], al	;@15D22
	add	byte ptr [bx+si], al	;@15D24
	add	byte ptr [bx+si], al	;@15D26
	add	byte ptr [bx+si], al	;@15D28
	add	byte ptr [bx+si], al	;@15D2A
	add	byte ptr [bx+si], al	;@15D2C
	add	byte ptr [bx+si], al	;@15D2E
	add	byte ptr [bx+si], al	;@15D30
	add	byte ptr [bx+si], al	;@15D32
	add	byte ptr [bx+si], al	;@15D34
	add	byte ptr [bx+si], al	;@15D36
	add	byte ptr [bx+si], al	;@15D38
	add	byte ptr [bx+si], al	;@15D3A
	add	byte ptr [bx+si], al	;@15D3C
	add	byte ptr [bx+si], al	;@15D3E
	add	byte ptr [bx+si], al	;@15D40
	add	byte ptr [bx+si], al	;@15D42
	add	byte ptr [bx+si], al	;@15D44
	add	byte ptr [bx+si], al	;@15D46
	add	byte ptr [bx+si], al	;@15D48
	add	byte ptr [bx+si], al	;@15D4A
	add	byte ptr [bx+si], al	;@15D4C
	add	byte ptr [bx+si], al	;@15D4E
	add	byte ptr [bx+si], al	;@15D50
	add	byte ptr [bx+si], al	;@15D52
	add	byte ptr [bx+si], al	;@15D54
	add	byte ptr [bx+si], al	;@15D56
	add	byte ptr [bx+si], al	;@15D58
	add	byte ptr [bx+si], al	;@15D5A
	add	byte ptr [bx+si], al	;@15D5C
	add	byte ptr [bx+si], al	;@15D5E
	add	byte ptr [bx+si], al	;@15D60
	add	byte ptr [bx+si], al	;@15D62
	add	byte ptr [bx+si], al	;@15D64
	add	byte ptr [bx+si], al	;@15D66
	add	byte ptr [bx+si], al	;@15D68
	add	byte ptr [bx+si], al	;@15D6A
	add	byte ptr [bx+si], al	;@15D6C
	add	byte ptr [bx+si], al	;@15D6E
	add	byte ptr [bx+si], al	;@15D70
	add	byte ptr [bx+si], al	;@15D72
	add	byte ptr [bx+si], al	;@15D74
	add	byte ptr [bx+si], al	;@15D76
	add	byte ptr [bx+si], al	;@15D78
	add	byte ptr [bx+si], al	;@15D7A
	add	byte ptr [bx+si], al	;@15D7C
	add	byte ptr [bx+si], al	;@15D7E
	add	byte ptr [bx+si], al	;@15D80
	add	byte ptr [bx+si], al	;@15D82
	add	byte ptr [bx+si], al	;@15D84
	add	byte ptr [bx+si], al	;@15D86
	add	byte ptr [bx+si], al	;@15D88
	add	byte ptr [bx+si], al	;@15D8A
	add	byte ptr [bx+si], al	;@15D8C
	add	byte ptr [bx+si], al	;@15D8E
	add	byte ptr [bx+si], al	;@15D90
	add	byte ptr [bx+si], al	;@15D92
	add	byte ptr [bx+si], al	;@15D94
	add	byte ptr [bx+si], al	;@15D96
	add	byte ptr [bx+si], al	;@15D98
	add	byte ptr [bx+si], al	;@15D9A
	add	byte ptr [bx+si], al	;@15D9C
	add	byte ptr [bx+si], al	;@15D9E
	add	byte ptr [bx+si], al	;@15DA0
	add	byte ptr [bx+si], al	;@15DA2
	add	byte ptr [bx+si], al	;@15DA4
	add	byte ptr [bx+si], al	;@15DA6
	add	byte ptr [bx+si], al	;@15DA8
	add	byte ptr [bx+si], al	;@15DAA
	add	byte ptr [bx+si], al	;@15DAC
	add	byte ptr [bx+si], al	;@15DAE
	add	byte ptr [bx+si], al	;@15DB0
	add	byte ptr [bx+si], al	;@15DB2
	add	byte ptr [bx+si], al	;@15DB4
	add	byte ptr [bx+si], al	;@15DB6
	add	byte ptr [bx+si], al	;@15DB8
	add	byte ptr [bx+si], al	;@15DBA
	add	byte ptr [bx+si], al	;@15DBC
	add	byte ptr [bx+si], al	;@15DBE
	add	byte ptr [bx+si], al	;@15DC0
	add	byte ptr [bx+si], al	;@15DC2
	add	byte ptr [bx+si], al	;@15DC4
	add	byte ptr [bx+si], al	;@15DC6
	add	byte ptr [bx+si], al	;@15DC8
	add	byte ptr [bx+si], al	;@15DCA
	add	byte ptr [bx+si], al	;@15DCC
	add	byte ptr [bx+si], al	;@15DCE
	add	byte ptr [bx+si], al	;@15DD0
	add	byte ptr [bx+si], al	;@15DD2
	add	byte ptr [bx+si], al	;@15DD4
	add	byte ptr [bx+si], al	;@15DD6
	add	byte ptr [bx+si], al	;@15DD8
	add	byte ptr [bx+si], al	;@15DDA
	add	byte ptr [bx+si], al	;@15DDC
	add	byte ptr [bx+si], al	;@15DDE
	add	byte ptr [bx+si], al	;@15DE0
	add	byte ptr [bx+si], al	;@15DE2
	add	byte ptr [bx+si], al	;@15DE4
	add	byte ptr [bx+si], al	;@15DE6
	add	byte ptr [bx+si], al	;@15DE8
	add	byte ptr [bx+si], al	;@15DEA
	add	byte ptr [bx+si], al	;@15DEC
	add	byte ptr [bx+si], al	;@15DEE
	add	byte ptr [bx+si], al	;@15DF0
	add	byte ptr [bx+si], al	;@15DF2
	add	byte ptr [bx+si], al	;@15DF4
	add	byte ptr [bx+si], al	;@15DF6
	add	byte ptr [bx+si], al	;@15DF8
	add	byte ptr [bx+si], al	;@15DFA
	add	byte ptr [bx+si], al	;@15DFC
	add	byte ptr [bx+si], al	;@15DFE
	add	byte ptr [bx+si], al	;@15E00
	add	byte ptr [bx+si], al	;@15E02
	add	byte ptr [bx+si], al	;@15E04
	add	byte ptr [bx+si], al	;@15E06
	add	byte ptr [bx+si], al	;@15E08
	add	byte ptr [bx+si], al	;@15E0A
	add	byte ptr [bx+si], al	;@15E0C
	add	byte ptr [bx+si], al	;@15E0E
	add	byte ptr [bx+si], al	;@15E10
	add	byte ptr [bx+si], al	;@15E12
	add	byte ptr [bx+si], al	;@15E14
	add	byte ptr [bx+si], al	;@15E16
	add	byte ptr [bx+si], al	;@15E18
	add	byte ptr [bx+si], al	;@15E1A
	add	byte ptr [bx+si], al	;@15E1C
	add	byte ptr [bx+si], al	;@15E1E
	add	byte ptr [bx+si], al	;@15E20
	add	byte ptr [bx+si], al	;@15E22
	add	byte ptr [bx+si], al	;@15E24
	add	byte ptr [bx+si], al	;@15E26
	add	byte ptr [bx+si], al	;@15E28
	add	byte ptr [bx+si], al	;@15E2A
	add	byte ptr [bx+si], al	;@15E2C
	add	byte ptr [bx+si], al	;@15E2E
	add	byte ptr [bx+si], al	;@15E30
	add	byte ptr [bx+si], al	;@15E32
	add	byte ptr [bx+si], al	;@15E34
	add	byte ptr [bx+si], al	;@15E36
	add	byte ptr [bx+si], al	;@15E38
	add	byte ptr [bx+si], al	;@15E3A
	add	byte ptr [bx+si], al	;@15E3C
	add	byte ptr [bx+si], al	;@15E3E
	add	byte ptr [bx+si], al	;@15E40
	add	byte ptr [bx+si], al	;@15E42
	add	byte ptr [bx+si], al	;@15E44
	add	byte ptr [bx+si], al	;@15E46
	add	byte ptr [bx+si], al	;@15E48
	add	byte ptr [bx+si], al	;@15E4A
	add	byte ptr [bx+si], al	;@15E4C
	add	byte ptr [bx+si], al	;@15E4E
	add	byte ptr [bx+si], al	;@15E50
	add	byte ptr [bx+si], al	;@15E52
	add	byte ptr [bx+si], al	;@15E54
	add	byte ptr [bx+si], al	;@15E56
	add	byte ptr [bx+si], al	;@15E58
	add	byte ptr [bx+si], al	;@15E5A
	add	byte ptr [bx+si], al	;@15E5C
	add	byte ptr [bx+si], al	;@15E5E
	add	byte ptr [bx+si], al	;@15E60
	add	byte ptr [bx+si], al	;@15E62
	add	byte ptr [bx+si], al	;@15E64
	add	byte ptr [bx+si], al	;@15E66
	add	byte ptr [bx+si], al	;@15E68
	add	byte ptr [bx+si], al	;@15E6A
	add	byte ptr [bx+si], al	;@15E6C
	add	byte ptr [bx+si], al	;@15E6E
	add	byte ptr [bx+si], al	;@15E70
	add	byte ptr [bx+si], al	;@15E72
	add	byte ptr [bx+si], al	;@15E74
	add	byte ptr [bx+si], al	;@15E76
	add	byte ptr [bx+si], al	;@15E78
	add	byte ptr [bx+si], al	;@15E7A
	add	byte ptr [bx+si], al	;@15E7C
	add	byte ptr [bx+si], al	;@15E7E
	add	byte ptr [bx+si], al	;@15E80
	add	byte ptr [bx+si], al	;@15E82
	add	byte ptr [bx+si], al	;@15E84
	add	byte ptr [bx+si], al	;@15E86
	add	byte ptr [bx+si], al	;@15E88
	add	byte ptr [bx+si], al	;@15E8A
	add	byte ptr [bx+si], al	;@15E8C
	add	byte ptr [bx+si], al	;@15E8E
	add	byte ptr [bx+si], al	;@15E90
	add	byte ptr [bx+si], al	;@15E92
	add	byte ptr [bx+si], al	;@15E94
	add	byte ptr [bx+si], al	;@15E96
	add	byte ptr [bx+si], al	;@15E98
	add	byte ptr [bx+si], al	;@15E9A
	add	byte ptr [bx+si], al	;@15E9C
	add	byte ptr [bx+si], al	;@15E9E
	add	byte ptr [bx+si], al	;@15EA0
	add	byte ptr [bx+si], al	;@15EA2
	add	byte ptr [bx+si], al	;@15EA4
	add	byte ptr [bx+si], al	;@15EA6
	add	byte ptr [bx+si], al	;@15EA8
	add	byte ptr [bx+si], al	;@15EAA
	add	byte ptr [bx+si], al	;@15EAC
	add	byte ptr [bx+si], al	;@15EAE
	add	byte ptr [bx+si], al	;@15EB0
	add	byte ptr [bx+si], al	;@15EB2
	add	byte ptr [bx+si], al	;@15EB4
	add	byte ptr [bx+si], al	;@15EB6
	add	byte ptr [bx+si], al	;@15EB8
	add	byte ptr [bx+si], al	;@15EBA
	add	byte ptr [bx+si], al	;@15EBC
	add	byte ptr [bx+si], al	;@15EBE
	add	byte ptr [bx+si], al	;@15EC0
	add	byte ptr [bx+si], al	;@15EC2
	add	byte ptr [bx+si], al	;@15EC4
	add	byte ptr [bx+si], al	;@15EC6
	add	byte ptr [bx+si], al	;@15EC8
	add	byte ptr [bx+si], al	;@15ECA
	add	byte ptr [bx+si], al	;@15ECC
	add	byte ptr [bx+si], al	;@15ECE
	add	byte ptr [bx+si], al	;@15ED0
	add	byte ptr [bx+si], al	;@15ED2
	add	byte ptr [bx+si], al	;@15ED4
	add	byte ptr [bx+si], al	;@15ED6
	add	byte ptr [bx+si], al	;@15ED8
	add	byte ptr [bx+si], al	;@15EDA
	add	byte ptr [bx+si], al	;@15EDC
	add	byte ptr [bx+si], al	;@15EDE
	add	byte ptr [bx+si], al	;@15EE0
	add	byte ptr [bx+si], al	;@15EE2
	add	byte ptr [bx+si], al	;@15EE4
	add	byte ptr [bx+si], al	;@15EE6
	add	byte ptr [bx+si], al	;@15EE8
	add	byte ptr [bx+si], al	;@15EEA
	add	byte ptr [bx+si], al	;@15EEC
	add	byte ptr [bx+si], al	;@15EEE
	add	byte ptr [bx+si], al	;@15EF0
	add	byte ptr [bx+si], al	;@15EF2
	add	byte ptr [bx+si], al	;@15EF4
	add	byte ptr [bx+si], al	;@15EF6
	add	byte ptr [bx+si], al	;@15EF8
	add	byte ptr [bx+si], al	;@15EFA
	add	byte ptr [bx+si], al	;@15EFC
	add	byte ptr [bx+si], al	;@15EFE
	add	byte ptr [bx+si], al	;@15F00
	add	byte ptr [bx+si], al	;@15F02
	add	byte ptr [bx+si], al	;@15F04
	add	byte ptr [bx+si], al	;@15F06
	add	byte ptr [bx+si], al	;@15F08
	add	byte ptr [bx+si], al	;@15F0A
	add	byte ptr [bx+si], al	;@15F0C
	add	byte ptr [bx+si], al	;@15F0E
	add	byte ptr [bx+si], al	;@15F10
	add	byte ptr [bx+si], al	;@15F12
	add	byte ptr [bx+si], al	;@15F14
	add	byte ptr [bx+si], al	;@15F16
	add	byte ptr [bx+si], al	;@15F18
	add	byte ptr [bx+si], al	;@15F1A
	add	byte ptr [bx+si], al	;@15F1C
	add	byte ptr [bx+si], al	;@15F1E
	add	byte ptr [bx+si], al	;@15F20
	add	byte ptr [bx+si], al	;@15F22
	add	byte ptr [bx+si], al	;@15F24
	add	byte ptr [bx+si], al	;@15F26
	add	byte ptr [bx+si], al	;@15F28
	add	byte ptr [bx+si], al	;@15F2A
	add	byte ptr [bx+si], al	;@15F2C
	add	byte ptr [bx+si], al	;@15F2E
	add	byte ptr [bx+si], al	;@15F30
	add	byte ptr [bx+si], al	;@15F32
	add	byte ptr [bx+si], al	;@15F34
	add	byte ptr [bx+si], al	;@15F36
	add	byte ptr [bx+si], al	;@15F38
	add	byte ptr [bx+si], al	;@15F3A
	add	byte ptr [bx+si], al	;@15F3C
	add	byte ptr [bx+si], al	;@15F3E
	add	byte ptr [bx+si], al	;@15F40
	add	byte ptr [bx+si], al	;@15F42
	add	byte ptr [bx+si], al	;@15F44
	add	byte ptr [bx+si], al	;@15F46
	add	byte ptr [bx+si], al	;@15F48
	add	byte ptr [bx+si], al	;@15F4A
	add	byte ptr [bx+si], al	;@15F4C
	add	byte ptr [bx+si], al	;@15F4E
	add	byte ptr [bx+si], al	;@15F50
	add	byte ptr [bx+si], al	;@15F52
	add	byte ptr [bx+si], al	;@15F54
	add	byte ptr [bx+si], al	;@15F56
	add	byte ptr [bx+si], al	;@15F58
	add	byte ptr [bx+si], al	;@15F5A
	add	byte ptr [bx+si], al	;@15F5C
	add	byte ptr [bx+si], al	;@15F5E
	add	byte ptr [bx+si], al	;@15F60
	add	byte ptr [bx+si], al	;@15F62
	add	byte ptr [bx+si], al	;@15F64
	add	byte ptr [bx+si], al	;@15F66
	add	byte ptr [bx+si], al	;@15F68
	add	byte ptr [bx+si], al	;@15F6A
	add	byte ptr [bx+si], al	;@15F6C
	add	byte ptr [bx+si], al	;@15F6E
	add	byte ptr [bx+si], al	;@15F70
	add	byte ptr [bx+si], al	;@15F72
	add	byte ptr [bx+si], al	;@15F74
	add	byte ptr [bx+si], al	;@15F76
	add	byte ptr [bx+si], al	;@15F78
	add	byte ptr [bx+si], al	;@15F7A
	add	byte ptr [bx+si], al	;@15F7C
	add	byte ptr [bx+si], al	;@15F7E
	add	byte ptr [bx+si], al	;@15F80
	add	byte ptr [bx+si], al	;@15F82
	add	byte ptr [bx+si], al	;@15F84
	add	byte ptr [bx+si], al	;@15F86
	add	byte ptr [bx+si], al	;@15F88
	add	byte ptr [bx+si], al	;@15F8A
	add	byte ptr [bx+si], al	;@15F8C
	add	byte ptr [bx+si], al	;@15F8E
	add	byte ptr [bx+si], al	;@15F90
	add	byte ptr [bx+si], al	;@15F92
	add	byte ptr [bx+si], al	;@15F94
	add	byte ptr [bx+si], al	;@15F96
	add	byte ptr [bx+si], al	;@15F98
	add	byte ptr [bx+si], al	;@15F9A
	add	byte ptr [bx+si], al	;@15F9C
	add	byte ptr [bx+si], al	;@15F9E
	add	byte ptr [bx+si], al	;@15FA0
	add	byte ptr [bx+si], al	;@15FA2
	add	byte ptr [bx+si], al	;@15FA4
	add	byte ptr [bx+si], al	;@15FA6
	add	byte ptr [bx+si], al	;@15FA8
	add	byte ptr [bx+si], al	;@15FAA
	add	byte ptr [bx+si], al	;@15FAC
	add	byte ptr [bx+si], al	;@15FAE
	add	byte ptr [bx+si], al	;@15FB0
	add	byte ptr [bx+si], al	;@15FB2
	add	byte ptr [bx+si], al	;@15FB4
	add	byte ptr [bx+si], al	;@15FB6
	add	byte ptr [bx+si], al	;@15FB8
	add	byte ptr [bx+si], al	;@15FBA
	add	byte ptr [bx+si], al	;@15FBC
	add	byte ptr [bx+si], al	;@15FBE
	add	byte ptr [bx+si], al	;@15FC0
	add	byte ptr [bx+si], al	;@15FC2
	add	byte ptr [bx+si], al	;@15FC4
	add	byte ptr [bx+si], al	;@15FC6
	add	byte ptr [bx+si], al	;@15FC8
	add	byte ptr [bx+si], al	;@15FCA
	add	byte ptr [bx+si], al	;@15FCC
	add	byte ptr [bx+si], al	;@15FCE
	add	byte ptr [bx+si], al	;@15FD0
	add	byte ptr [bx+si], al	;@15FD2
	add	byte ptr [bx+si], al	;@15FD4
	add	byte ptr [bx+si], al	;@15FD6
	add	byte ptr [bx+si], al	;@15FD8
	add	byte ptr [bx+si], al	;@15FDA
	add	byte ptr [bx+si], al	;@15FDC
	add	byte ptr [bx+si], al	;@15FDE
	add	byte ptr [bx+si], al	;@15FE0
	add	byte ptr [bx+si], al	;@15FE2
	add	byte ptr [bx+si], al	;@15FE4
	add	byte ptr [bx+si], al	;@15FE6
	add	byte ptr [bx+si], al	;@15FE8
	add	byte ptr [bx+si], al	;@15FEA
	add	byte ptr [bx+si], al	;@15FEC
	add	byte ptr [bx+si], al	;@15FEE
	add	byte ptr [bx+si], al	;@15FF0
	add	byte ptr [bx+si], al	;@15FF2
	add	byte ptr [bx+si], al	;@15FF4
	add	byte ptr [bx+si], al	;@15FF6
	add	byte ptr [bx+si], al	;@15FF8
	add	byte ptr [bx+si], al	;@15FFA
	add	byte ptr [bx+si], al	;@15FFC
	add	byte ptr [bx+si], al	;@15FFE
	add	byte ptr [bx+si], al	;@16000
	add	byte ptr [bx+si], al	;@16002
	add	byte ptr [bx+si], al	;@16004
	add	byte ptr [bx+si], al	;@16006
	add	byte ptr [bx+si], al	;@16008
	add	byte ptr [bx+si], al	;@1600A
	add	byte ptr [bx+si], al	;@1600C
	add	byte ptr [bx+si], al	;@1600E
	add	byte ptr [bx+si], al	;@16010
	add	byte ptr [bx+si], al	;@16012
	add	byte ptr [bx+si], al	;@16014
	add	byte ptr [bx+si], al	;@16016
	add	byte ptr [bx+si], al	;@16018
	add	byte ptr [bx+si], al	;@1601A
	add	byte ptr [bx+si], al	;@1601C
	add	byte ptr [bx+si], al	;@1601E
	add	byte ptr [bx+si], al	;@16020
	add	byte ptr [bx+si], al	;@16022
	add	byte ptr [bx+si], al	;@16024
	add	byte ptr [bx+si], al	;@16026
	add	byte ptr [bx+si], al	;@16028
	add	byte ptr [bx+si], al	;@1602A
	add	byte ptr [bx+si], al	;@1602C
	add	byte ptr [bx+si], al	;@1602E
	add	byte ptr [bx+si], al	;@16030
	add	byte ptr [bx+si], al	;@16032
	add	byte ptr [bx+si], al	;@16034
	add	byte ptr [bx+si], al	;@16036
	add	byte ptr [bx+si], al	;@16038
	add	byte ptr [bx+si], al	;@1603A
	add	byte ptr [bx+si], al	;@1603C
	add	byte ptr [bx+si], al	;@1603E
	add	byte ptr [bx+si], al	;@16040
	add	byte ptr [bx+si], al	;@16042
	add	byte ptr [bx+si], al	;@16044
	add	byte ptr [bx+si], al	;@16046
	add	byte ptr [bx+si], al	;@16048
	add	byte ptr [bx+si], al	;@1604A
	add	byte ptr [bx+si], al	;@1604C
	add	byte ptr [bx+si], al	;@1604E
	add	byte ptr [bx+si], al	;@16050
	add	byte ptr [bx+si], al	;@16052
	add	byte ptr [bx+si], al	;@16054
	add	byte ptr [bx+si], al	;@16056
	add	byte ptr [bx+si], al	;@16058
	add	byte ptr [bx+si], al	;@1605A
	add	byte ptr [bx+si], al	;@1605C
	add	byte ptr [bx+si], al	;@1605E
	add	byte ptr [bx+si], al	;@16060
	add	byte ptr [bx+si], al	;@16062
	add	byte ptr [bx+si], al	;@16064
	add	byte ptr [bx+si], al	;@16066
	add	byte ptr [bx+si], al	;@16068
	add	byte ptr [bx+si], al	;@1606A
	add	byte ptr [bx+si], al	;@1606C
	add	byte ptr [bx+si], al	;@1606E
	add	byte ptr [bx+si], al	;@16070
	add	byte ptr [bx+si], al	;@16072
	add	byte ptr [bx+si], al	;@16074
	add	byte ptr [bx+si], al	;@16076
	add	byte ptr [bx+si], al	;@16078
	add	byte ptr [bx+si], al	;@1607A
	add	byte ptr [bx+si], al	;@1607C
	add	byte ptr [bx+si], al	;@1607E
	add	byte ptr [bx+si], al	;@16080
	add	byte ptr [bx+si], al	;@16082
	add	byte ptr [bx+si], al	;@16084
	add	byte ptr [bx+si], al	;@16086
	add	byte ptr [bx+si], al	;@16088
	add	byte ptr [bx+si], al	;@1608A
	add	byte ptr [bx+si], al	;@1608C
	add	byte ptr [bx+si], al	;@1608E
	add	byte ptr [bx+si], al	;@16090
	add	byte ptr [bx+si], al	;@16092
	add	byte ptr [bx+si], al	;@16094
	add	byte ptr [bx+si], al	;@16096
	add	byte ptr [bx+si], al	;@16098
	add	byte ptr [bx+si], al	;@1609A
	add	byte ptr [bx+si], al	;@1609C
	add	byte ptr [bx+si], al	;@1609E
	add	byte ptr [bx+si], al	;@160A0
	add	byte ptr [bx+si], al	;@160A2
	add	byte ptr [bx+si], al	;@160A4
	add	byte ptr [bx+si], al	;@160A6
	add	byte ptr [bx+si], al	;@160A8
	add	byte ptr [bx+si], al	;@160AA
	add	byte ptr [bx+si], al	;@160AC
	add	byte ptr [bx+si], al	;@160AE
	add	byte ptr [bx+si], al	;@160B0
	add	byte ptr [bx+si], al	;@160B2
	add	byte ptr [bx+si], al	;@160B4
	add	byte ptr [bx+si], al	;@160B6
	add	byte ptr [bx+si], al	;@160B8
	add	byte ptr [bx+si], al	;@160BA
	add	byte ptr [bx+si], al	;@160BC
	add	byte ptr [bx+si], al	;@160BE
	add	byte ptr [bx+si], al	;@160C0
	add	byte ptr [bx+si], al	;@160C2
	add	byte ptr [bx+si], al	;@160C4
	add	byte ptr [bx+si], al	;@160C6
	add	byte ptr [bx+si], al	;@160C8
	add	byte ptr [bx+si], al	;@160CA
	add	byte ptr [bx+si], al	;@160CC
	add	byte ptr [bx+si], al	;@160CE
	add	byte ptr [bx+si], al	;@160D0
	add	byte ptr [bx+si], al	;@160D2
	add	byte ptr [bx+si], al	;@160D4
	add	byte ptr [bx+si], al	;@160D6
	add	byte ptr [bx+si], al	;@160D8
	add	byte ptr [bx+si], al	;@160DA
	add	byte ptr [bx+si], al	;@160DC
	add	byte ptr [bx+si], al	;@160DE
	add	byte ptr [bx+si], al	;@160E0
	add	byte ptr [bx+si], al	;@160E2
	add	byte ptr [bx+si], al	;@160E4
	add	byte ptr [bx+si], al	;@160E6
	add	byte ptr [bx+si], al	;@160E8
	add	byte ptr [bx+si], al	;@160EA
	add	byte ptr [bx+si], al	;@160EC
	add	byte ptr [bx+si], al	;@160EE
	add	byte ptr [bx+si], al	;@160F0
	add	byte ptr [bx+si], al	;@160F2
	add	byte ptr [bx+si], al	;@160F4
	add	byte ptr [bx+si], al	;@160F6
	add	byte ptr [bx+si], al	;@160F8
	add	byte ptr [bx+si], al	;@160FA
	add	byte ptr [bx+si], al	;@160FC
	add	byte ptr [bx+si], al	;@160FE
	add	byte ptr [bx+si], al	;@16100
	add	byte ptr [bx+si], al	;@16102
	add	byte ptr [bx+si], al	;@16104
	add	byte ptr [bx+si], al	;@16106
	add	byte ptr [bx+si], al	;@16108
	add	byte ptr [bx+si], al	;@1610A
	add	byte ptr [bx+si], al	;@1610C
	add	byte ptr [bx+si], al	;@1610E
	add	byte ptr [bx+si], al	;@16110
	add	byte ptr [bx+si], al	;@16112
	add	byte ptr [bx+si], al	;@16114
	add	byte ptr [bx+si], al	;@16116
	add	byte ptr [bx+si], al	;@16118
	add	byte ptr [bx+si], al	;@1611A
	add	byte ptr [bx+si], al	;@1611C
	add	byte ptr [bx+si], al	;@1611E
	add	byte ptr [bx+si], al	;@16120
	add	byte ptr [bx+si], al	;@16122
	add	byte ptr [bx+si], al	;@16124
	add	byte ptr [bx+si], al	;@16126
	add	byte ptr [bx+si], al	;@16128
	add	byte ptr [bx+si], al	;@1612A
	add	byte ptr [bx+si], al	;@1612C
	add	byte ptr [bx+si], al	;@1612E
	add	byte ptr [bx+si], al	;@16130
	add	byte ptr [bx+si], al	;@16132
	add	byte ptr [bx+si], al	;@16134
	add	byte ptr [bx+si], al	;@16136
	add	byte ptr [bx+si], al	;@16138
	add	byte ptr [bx+si], al	;@1613A
	add	byte ptr [bx+si], al	;@1613C
	add	byte ptr [bx+si], al	;@1613E
	add	byte ptr [bx+si], al	;@16140
	add	byte ptr [bx+si], al	;@16142
	add	byte ptr [bx+si], al	;@16144
	add	byte ptr [bx+si], al	;@16146
	add	byte ptr [bx+si], al	;@16148
	add	byte ptr [bx+si], al	;@1614A
	add	byte ptr [bx+si], al	;@1614C
	add	byte ptr [bx+si], al	;@1614E
	add	byte ptr [bx+si], al	;@16150
	add	byte ptr [bx+si], al	;@16152
	add	byte ptr [bx+si], al	;@16154
	add	byte ptr [bx+si], al	;@16156
	add	byte ptr [bx+si], al	;@16158
	add	byte ptr [bx+si], al	;@1615A
	add	byte ptr [bx+si], al	;@1615C
	add	byte ptr [bx+si], al	;@1615E
	add	byte ptr [bx+si], al	;@16160
	add	byte ptr [bx+si], al	;@16162
	add	byte ptr [bx+si], al	;@16164
	add	byte ptr [bx+si], al	;@16166
	add	byte ptr [bx+si], al	;@16168
	add	byte ptr [bx+si], al	;@1616A
	add	byte ptr [bx+si], al	;@1616C
	add	byte ptr [bx+si], al	;@1616E
	add	byte ptr [bx+si], al	;@16170
	add	byte ptr [bx+si], al	;@16172
	add	byte ptr [bx+si], al	;@16174
	add	byte ptr [bx+si], al	;@16176
	add	byte ptr [bx+si], al	;@16178
	add	byte ptr [bx+si], al	;@1617A
	add	byte ptr [bx+si], al	;@1617C
	add	byte ptr [bx+si], al	;@1617E
	add	byte ptr [bx+si], al	;@16180
	add	byte ptr [bx+si], al	;@16182
	add	byte ptr [bx+si], al	;@16184
	add	byte ptr [bx+si], al	;@16186
	add	byte ptr [bx+si], al	;@16188
	add	byte ptr [bx+si], al	;@1618A
	add	byte ptr [bx+si], al	;@1618C
	add	byte ptr [bx+si], al	;@1618E
	add	byte ptr [bx+si], al	;@16190
	add	byte ptr [bx+si], al	;@16192
	add	byte ptr [bx+si], al	;@16194
	add	byte ptr [bx+si], al	;@16196
	add	byte ptr [bx+si], al	;@16198
	add	byte ptr [bx+si], al	;@1619A
	add	byte ptr [bx+si], al	;@1619C
	add	byte ptr [bx+si], al	;@1619E
	add	byte ptr [bx+si], al	;@161A0
	add	byte ptr [bx+si], al	;@161A2
	add	byte ptr [bx+si], al	;@161A4
	add	byte ptr [bx+si], al	;@161A6
	add	byte ptr [bx+si], al	;@161A8
	add	byte ptr [bx+si], al	;@161AA
	add	byte ptr [bx+si], al	;@161AC
	add	byte ptr [bx+si], al	;@161AE
	add	byte ptr [bx+si], al	;@161B0
	add	byte ptr [bx+si], al	;@161B2
	add	byte ptr [bx+si], al	;@161B4
	add	byte ptr [bx+si], al	;@161B6
	add	byte ptr [bx+si], al	;@161B8
	add	byte ptr [bx+si], al	;@161BA
	add	byte ptr [bx+si], al	;@161BC
	add	byte ptr [bx+si], al	;@161BE
	add	byte ptr [bx+si], al	;@161C0
	add	byte ptr [bx+si], al	;@161C2
	add	byte ptr [bx+si], al	;@161C4
	add	byte ptr [bx+si], al	;@161C6
	add	byte ptr [bx+si], al	;@161C8
	add	byte ptr [bx+si], al	;@161CA
	add	byte ptr [bx+si], al	;@161CC
	add	byte ptr [bx+si], al	;@161CE
	add	byte ptr [bx+si], al	;@161D0
	add	byte ptr [bx+si], al	;@161D2
	add	byte ptr [bx+si], al	;@161D4
	add	byte ptr [bx+si], al	;@161D6
	add	byte ptr [bx+si], al	;@161D8
	add	byte ptr [bx+si], al	;@161DA
	add	byte ptr [bx+si], al	;@161DC
	add	byte ptr [bx+si], al	;@161DE
	add	byte ptr [bx+si], al	;@161E0
	add	byte ptr [bx+si], al	;@161E2
	add	byte ptr [bx+si], al	;@161E4
	add	byte ptr [bx+si], al	;@161E6
	add	byte ptr [bx+si], al	;@161E8
	add	byte ptr [bx+si], al	;@161EA
	add	byte ptr [bx+si], al	;@161EC
	add	byte ptr [bx+si], al	;@161EE
	add	byte ptr [bx+si], al	;@161F0
	add	byte ptr [bx+si], al	;@161F2
	add	byte ptr [bx+si], al	;@161F4
	add	byte ptr [bx+si], al	;@161F6
	add	byte ptr [bx+si], al	;@161F8
	add	byte ptr [bx+si], al	;@161FA
	add	byte ptr [bx+si], al	;@161FC
	add	byte ptr [bx+si], al	;@161FE
	add	byte ptr [bx+si], al	;@16200
	add	byte ptr [bx+si], al	;@16202
	add	byte ptr [bx+si], al	;@16204
	add	byte ptr [bx+si], al	;@16206
	add	byte ptr [bx+si], al	;@16208
	add	byte ptr [bx+si], al	;@1620A
	add	byte ptr [bx+si], al	;@1620C
	add	byte ptr [bx+si], al	;@1620E
	add	byte ptr [bx+si], al	;@16210
	add	byte ptr [bx+si], al	;@16212
	add	byte ptr [bx+si], al	;@16214
	add	byte ptr [bx+si], al	;@16216
	add	byte ptr [bx+si], al	;@16218
	add	byte ptr [bx+si], al	;@1621A
	add	byte ptr [bx+si], al	;@1621C
	add	byte ptr [bx+si], al	;@1621E
	add	byte ptr [bx+si], al	;@16220
	add	byte ptr [bx+si], al	;@16222
	add	byte ptr [bx+si], al	;@16224
	add	byte ptr [bx+si], al	;@16226
	add	byte ptr [bx+si], al	;@16228
	add	byte ptr [bx+si], al	;@1622A
	add	byte ptr [bx+si], al	;@1622C
	add	byte ptr [bx+si], al	;@1622E
	add	byte ptr [bx+si], al	;@16230
	add	byte ptr [bx+si], al	;@16232
	add	byte ptr [bx+si], al	;@16234
	add	byte ptr [bx+si], al	;@16236
	add	byte ptr [bx+si], al	;@16238
	add	byte ptr [bx+si], al	;@1623A
	add	byte ptr [bx+si], al	;@1623C
	add	byte ptr [bx+si], al	;@1623E
	add	byte ptr [bx+si], al	;@16240
	add	byte ptr [bx+si], al	;@16242
	add	byte ptr [bx+si], al	;@16244
	add	byte ptr [bx+si], al	;@16246
	add	byte ptr [bx+si], al	;@16248
	add	byte ptr [bx+si], al	;@1624A
	add	byte ptr [bx+si], al	;@1624C
	add	byte ptr [bx+si], al	;@1624E
	add	byte ptr [bx+si], al	;@16250
	add	byte ptr [bx+si], al	;@16252
	add	byte ptr [bx+si], al	;@16254
	add	byte ptr [bx+si], al	;@16256
	add	byte ptr [bx+si], al	;@16258
	add	byte ptr [bx+si], al	;@1625A
	add	byte ptr [bx+si], al	;@1625C
	add	byte ptr [bx+si], al	;@1625E
	add	byte ptr [bx+si], al	;@16260
	add	byte ptr [bx+si], al	;@16262
	add	byte ptr [bx+si], al	;@16264
	add	byte ptr [bx+si], al	;@16266
	add	byte ptr [bx+si], al	;@16268
	add	byte ptr [bx+si], al	;@1626A
	add	byte ptr [bx+si], al	;@1626C
	add	byte ptr [bx+si], al	;@1626E
	add	byte ptr [bx+si], al	;@16270
	add	byte ptr [bx+si], al	;@16272
	add	byte ptr [bx+si], al	;@16274
	add	byte ptr [bx+si], al	;@16276
	add	byte ptr [bx+si], al	;@16278
	add	byte ptr [bx+si], al	;@1627A
	add	byte ptr [bx+si], al	;@1627C
	add	byte ptr [bx+si], al	;@1627E
	add	byte ptr [bx+si], al	;@16280
	add	byte ptr [bx+si], al	;@16282
	add	byte ptr [bx+si], al	;@16284
	add	byte ptr [bx+si], al	;@16286
	add	byte ptr [bx+si], al	;@16288
	add	byte ptr [bx+si], al	;@1628A
	add	byte ptr [bx+si], al	;@1628C
	add	byte ptr [bx+si], al	;@1628E
	add	byte ptr [bx+si], al	;@16290
	add	byte ptr [bx+si], al	;@16292
	add	byte ptr [bx+si], al	;@16294
	add	byte ptr [bx+si], al	;@16296
	add	byte ptr [bx+si], al	;@16298
	add	byte ptr [bx+si], al	;@1629A
	add	byte ptr [bx+si], al	;@1629C
	add	byte ptr [bx+si], al	;@1629E
	add	byte ptr [bx+si], al	;@162A0
	add	byte ptr [bx+si], al	;@162A2
	add	byte ptr [bx+si], al	;@162A4
	add	byte ptr [bx+si], al	;@162A6
	add	byte ptr [bx+si], al	;@162A8
	add	byte ptr [bx+si], al	;@162AA
	add	byte ptr [bx+si], al	;@162AC
	add	byte ptr [bx+si], al	;@162AE
	add	byte ptr [bx+si], al	;@162B0
	add	byte ptr [bx+si], al	;@162B2
	add	byte ptr [bx+si], al	;@162B4
	add	byte ptr [bx+si], al	;@162B6
	add	byte ptr [bx+si], al	;@162B8
	add	byte ptr [bx+si], al	;@162BA
	add	byte ptr [bx+si], al	;@162BC
	add	byte ptr [bx+si], al	;@162BE
	add	byte ptr [bx+si], al	;@162C0
	add	byte ptr [bx+si], al	;@162C2
	add	byte ptr [bx+si], al	;@162C4
	add	byte ptr [bx+si], al	;@162C6
	add	byte ptr [bx+si], al	;@162C8
	add	byte ptr [bx+si], al	;@162CA
	add	byte ptr [bx+si], al	;@162CC
	add	byte ptr [bx+si], al	;@162CE
	add	byte ptr [bx+si], al	;@162D0
	add	byte ptr [bx+si], al	;@162D2
	add	byte ptr [bx+si], al	;@162D4
	add	byte ptr [bx+si], al	;@162D6
	add	byte ptr [bx+si], al	;@162D8
	add	byte ptr [bx+si], al	;@162DA
	add	byte ptr [bx+si], al	;@162DC
	add	byte ptr [bx+si], al	;@162DE
	add	byte ptr [bx+si], al	;@162E0
	add	byte ptr [bx+si], al	;@162E2
	add	byte ptr [bx+si], al	;@162E4
	add	byte ptr [bx+si], al	;@162E6
	add	byte ptr [bx+si], al	;@162E8
	add	byte ptr [bx+si], al	;@162EA
	add	byte ptr [bx+si], al	;@162EC
	add	byte ptr [bx+si], al	;@162EE
	add	byte ptr [bx+si], al	;@162F0
	add	byte ptr [bx+si], al	;@162F2
	add	byte ptr [bx+si], al	;@162F4
	add	byte ptr [bx+si], al	;@162F6
	add	byte ptr [bx+si], al	;@162F8
	add	byte ptr [bx+si], al	;@162FA
	add	byte ptr [bx+si], al	;@162FC
	add	byte ptr [bx+si], al	;@162FE
	add	byte ptr [bx+si], al	;@16300
	add	byte ptr [bx+si], al	;@16302
	add	byte ptr [bx+si], al	;@16304
	add	byte ptr [bx+si], al	;@16306
	add	byte ptr [bx+si], al	;@16308
	add	byte ptr [bx+si], al	;@1630A
	add	byte ptr [bx+si], al	;@1630C
	add	byte ptr [bx+si], al	;@1630E
	add	byte ptr [bx+si], al	;@16310
	add	byte ptr [bx+si], al	;@16312
	add	byte ptr [bx+si], al	;@16314
	add	byte ptr [bx+si], al	;@16316
	add	byte ptr [bx+si], al	;@16318
	add	byte ptr [bx+si], al	;@1631A
	add	byte ptr [bx+si], al	;@1631C
	add	byte ptr [bx+si], al	;@1631E
	add	byte ptr [bx+si], al	;@16320
	add	byte ptr [bx+si], al	;@16322
	add	byte ptr [bx+si], al	;@16324
	add	byte ptr [bx+si], al	;@16326
	add	byte ptr [bx+si], al	;@16328
	add	byte ptr [bx+si], al	;@1632A
	add	byte ptr [bx+si], al	;@1632C
	add	byte ptr [bx+si], al	;@1632E
	add	byte ptr [bx+si], al	;@16330
	add	byte ptr [bx+si], al	;@16332
	add	byte ptr [bx+si], al	;@16334
	add	byte ptr [bx+si], al	;@16336
	add	byte ptr [bx+si], al	;@16338
	add	byte ptr [bx+si], al	;@1633A
	add	byte ptr [bx+si], al	;@1633C
	add	byte ptr [bx+si], al	;@1633E
	add	byte ptr [bx+si], al	;@16340
	add	byte ptr [bx+si], al	;@16342
	add	byte ptr [bx+si], al	;@16344
	add	byte ptr [bx+si], al	;@16346
	add	byte ptr [bx+si], al	;@16348
	add	byte ptr [bx+si], al	;@1634A
	add	byte ptr [bx+si], al	;@1634C
	add	byte ptr [bx+si], al	;@1634E
	add	byte ptr [bx+si], al	;@16350
	add	byte ptr [bx+si], al	;@16352
	add	byte ptr [bx+si], al	;@16354
	add	byte ptr [bx+si], al	;@16356
	add	byte ptr [bx+si], al	;@16358
	add	byte ptr [bx+si], al	;@1635A
	add	byte ptr [bx+si], al	;@1635C
	add	byte ptr [bx+si], al	;@1635E
	add	byte ptr [bx+si], al	;@16360
	add	byte ptr [bx+si], al	;@16362
	add	byte ptr [bx+si], al	;@16364
	add	byte ptr [bx+si], al	;@16366
	add	byte ptr [bx+si], al	;@16368
	add	byte ptr [bx+si], al	;@1636A
	add	byte ptr [bx+si], al	;@1636C
	add	byte ptr [bx+si], al	;@1636E
	add	byte ptr [bx+si], al	;@16370
	add	byte ptr [bx+si], al	;@16372
	add	byte ptr [bx+si], al	;@16374
	add	byte ptr [bx+si], al	;@16376
	add	byte ptr [bx+si], al	;@16378
	add	byte ptr [bx+si], al	;@1637A
	add	byte ptr [bx+si], al	;@1637C
	add	byte ptr [bx+si], al	;@1637E
	add	byte ptr [bx+si], al	;@16380
	add	byte ptr [bx+si], al	;@16382
	add	byte ptr [bx+si], al	;@16384
	add	byte ptr [bx+si], al	;@16386
	add	byte ptr [bx+si], al	;@16388
	add	byte ptr [bx+si], al	;@1638A
	add	byte ptr [bx+si], al	;@1638C
	add	byte ptr [bx+si], al	;@1638E
	add	byte ptr [bx+si], al	;@16390
	add	byte ptr [bx+si], al	;@16392
	add	byte ptr [bx+si], al	;@16394
	add	byte ptr [bx+si], al	;@16396
	add	byte ptr [bx+si], al	;@16398
	add	byte ptr [bx+si], al	;@1639A
	add	byte ptr [bx+si], al	;@1639C
	add	byte ptr [bx+si], al	;@1639E
	add	byte ptr [bx+si], al	;@163A0
	add	byte ptr [bx+si], al	;@163A2
	add	byte ptr [bx+si], al	;@163A4
	add	byte ptr [bx+si], al	;@163A6
	add	byte ptr [bx+si], al	;@163A8
	add	byte ptr [bx+si], al	;@163AA
	add	byte ptr [bx+si], al	;@163AC
	add	byte ptr [bx+si], al	;@163AE
	add	byte ptr [bx+si], al	;@163B0
	add	byte ptr [bx+si], al	;@163B2
	add	byte ptr [bx+si], al	;@163B4
	add	byte ptr [bx+si], al	;@163B6
	add	byte ptr [bx+si], al	;@163B8
	add	byte ptr [bx+si], al	;@163BA
	add	byte ptr [bx+si], al	;@163BC
	add	byte ptr [bx+si], al	;@163BE
	add	byte ptr [bx+si], al	;@163C0
	add	byte ptr [bx+si], al	;@163C2
	add	byte ptr [bx+si], al	;@163C4
	add	byte ptr [bx+si], al	;@163C6
	add	byte ptr [bx+si], al	;@163C8
	add	byte ptr [bx+si], al	;@163CA
	add	byte ptr [bx+si], al	;@163CC
	add	byte ptr [bx+si], al	;@163CE
	add	byte ptr [bx+si], al	;@163D0
	add	byte ptr [bx+si], al	;@163D2
	add	byte ptr [bx+si], al	;@163D4
	add	byte ptr [bx+si], al	;@163D6
	add	byte ptr [bx+si], al	;@163D8
	add	byte ptr [bx+si], al	;@163DA
	add	byte ptr [bx+si], al	;@163DC
	add	byte ptr [bx+si], al	;@163DE
	add	byte ptr [bx+si], al	;@163E0
	add	byte ptr [bx+si], al	;@163E2
	add	byte ptr [bx+si], al	;@163E4
	add	byte ptr [bx+si], al	;@163E6
	add	byte ptr [bx+si], al	;@163E8
	add	byte ptr [bx+si], al	;@163EA
	add	byte ptr [bx+si], al	;@163EC
	add	byte ptr [bx+si], al	;@163EE
	add	byte ptr [bx+si], al	;@163F0
	add	byte ptr [bx+si], al	;@163F2
	add	byte ptr [bx+si], al	;@163F4
	add	byte ptr [bx+si], al	;@163F6
	add	byte ptr [bx+si], al	;@163F8
	add	byte ptr [bx+si], al	;@163FA
	add	byte ptr [bx+si], al	;@163FC
	add	byte ptr [bx+si], al	;@163FE
	add	byte ptr [bx+si], al	;@16400
	add	byte ptr [bx+si], al	;@16402
	add	byte ptr [bx+si], al	;@16404
	add	byte ptr [bx+si], al	;@16406
	add	byte ptr [bx+si], al	;@16408
	add	byte ptr [bx+si], al	;@1640A
	add	byte ptr [bx+si], al	;@1640C
	add	byte ptr [bx+si], al	;@1640E
	add	byte ptr [bx+si], al	;@16410
	add	byte ptr [bx+si], al	;@16412
	add	byte ptr [bx+si], al	;@16414
	add	byte ptr [bx+si], al	;@16416
	add	byte ptr [bx+si], al	;@16418
	add	byte ptr [bx+si], al	;@1641A
	add	byte ptr [bx+si], al	;@1641C
	add	byte ptr [bx+si], al	;@1641E
	add	byte ptr [bx+si], al	;@16420
	add	byte ptr [bx+si], al	;@16422
	add	byte ptr [bx+si], al	;@16424
	add	byte ptr [bx+si], al	;@16426
	add	byte ptr [bx+si], al	;@16428
	add	byte ptr [bx+si], al	;@1642A
	add	byte ptr [bx+si], al	;@1642C
	add	byte ptr [bx+si], al	;@1642E
	add	byte ptr [bx+si], al	;@16430
	add	byte ptr [bx+si], al	;@16432
	add	byte ptr [bx+si], al	;@16434
	add	byte ptr [bx+si], al	;@16436
	add	byte ptr [bx+si], al	;@16438
	add	byte ptr [bx+si], al	;@1643A
	add	byte ptr [bx+si], al	;@1643C
	add	byte ptr [bx+si], al	;@1643E
	add	byte ptr [bx+si], al	;@16440
	add	byte ptr [bx+si], al	;@16442
	add	byte ptr [bx+si], al	;@16444
	add	byte ptr [bx+si], al	;@16446
	add	byte ptr [bx+si], al	;@16448
	add	byte ptr [bx+si], al	;@1644A
	add	byte ptr [bx+si], al	;@1644C
	add	byte ptr [bx+si], al	;@1644E
	add	byte ptr [bx+si], al	;@16450
	add	byte ptr [bx+si], al	;@16452
	add	byte ptr [bx+si], al	;@16454
	add	byte ptr [bx+si], al	;@16456
	add	byte ptr [bx+si], al	;@16458
	add	byte ptr [bx+si], al	;@1645A
	add	byte ptr [bx+si], al	;@1645C
	add	byte ptr [bx+si], al	;@1645E
	add	byte ptr [bx+si], al	;@16460
	add	byte ptr [bx+si], al	;@16462
	add	byte ptr [bx+si], al	;@16464
	add	byte ptr [bx+si], al	;@16466
	add	byte ptr [bx+si], al	;@16468
	add	byte ptr [bx+si], al	;@1646A
	add	byte ptr [bx+si], al	;@1646C
	add	byte ptr [bx+si], al	;@1646E
	add	byte ptr [bx+si], al	;@16470
	add	byte ptr [bx+si], al	;@16472
	add	byte ptr [bx+si], al	;@16474
	add	byte ptr [bx+si], al	;@16476
	add	byte ptr [bx+si], al	;@16478
	add	byte ptr [bx+si], al	;@1647A
	add	byte ptr [bx+si], al	;@1647C
	add	byte ptr [bx+si], al	;@1647E
	add	byte ptr [bx+si], al	;@16480
	add	byte ptr [bx+si], al	;@16482
	add	byte ptr [bx+si], al	;@16484
	add	byte ptr [bx+si], al	;@16486
	add	byte ptr [bx+si], al	;@16488
	add	byte ptr [bx+si], al	;@1648A
	add	byte ptr [bx+si], al	;@1648C
	add	byte ptr [bx+si], al	;@1648E
	add	byte ptr [bx+si], al	;@16490
	add	byte ptr [bx+si], al	;@16492
	add	byte ptr [bx+si], al	;@16494
	add	byte ptr [bx+si], al	;@16496
	add	byte ptr [bx+si], al	;@16498
	add	byte ptr [bx+si], al	;@1649A
	add	byte ptr [bx+si], al	;@1649C
	add	byte ptr [bx+si], al	;@1649E
	add	byte ptr [bx+si], al	;@164A0
	add	byte ptr [bx+si], al	;@164A2
	add	byte ptr [bx+si], al	;@164A4
	add	byte ptr [bx+si], al	;@164A6
	add	byte ptr [bx+si], al	;@164A8
	add	byte ptr [bx+si], al	;@164AA
	add	byte ptr [bx+si], al	;@164AC
	add	byte ptr [bx+si], al	;@164AE
	add	byte ptr [bx+si], al	;@164B0
	add	byte ptr [bx+si], al	;@164B2
	add	byte ptr [bx+si], al	;@164B4
	add	byte ptr [bx+si], al	;@164B6
	add	byte ptr [bx+si], al	;@164B8
	add	byte ptr [bx+si], al	;@164BA
	add	byte ptr [bx+si], al	;@164BC
	add	byte ptr [bx+si], al	;@164BE
	add	byte ptr [bx+si], al	;@164C0
	add	byte ptr [bx+si], al	;@164C2
	add	byte ptr [bx+si], al	;@164C4
	add	byte ptr [bx+si], al	;@164C6
	add	byte ptr [bx+si], al	;@164C8
	add	byte ptr [bx+si], al	;@164CA
	add	byte ptr [bx+si], al	;@164CC
	add	byte ptr [bx+si], al	;@164CE
	add	byte ptr [bx+si], al	;@164D0
	add	byte ptr [bx+si], al	;@164D2
	add	byte ptr [bx+si], al	;@164D4
	add	byte ptr [bx+si], al	;@164D6
	add	byte ptr [bx+si], al	;@164D8
	add	byte ptr [bx+si], al	;@164DA
	add	byte ptr [bx+si], al	;@164DC
	add	byte ptr [bx+si], al	;@164DE
	add	byte ptr [bx+si], al	;@164E0
	add	byte ptr [bx+si], al	;@164E2
	add	byte ptr [bx+si], al	;@164E4
	add	byte ptr [bx+si], al	;@164E6
	add	byte ptr [bx+si], al	;@164E8
	add	byte ptr [bx+si], al	;@164EA
	add	byte ptr [bx+si], al	;@164EC
	add	byte ptr [bx+si], al	;@164EE
	add	byte ptr [bx+si], al	;@164F0
	add	byte ptr [bx+si], al	;@164F2
	add	byte ptr [bx+si], al	;@164F4
	add	byte ptr [bx+si], al	;@164F6
	add	byte ptr [bx+si], al	;@164F8
	add	byte ptr [bx+si], al	;@164FA
	add	byte ptr [bx+si], al	;@164FC
	add	byte ptr [bx+si], al	;@164FE
	add	byte ptr [bx+si], al	;@16500
	add	byte ptr [bx+si], al	;@16502
	add	byte ptr [bx+si], al	;@16504
	add	byte ptr [bx+si], al	;@16506
	add	byte ptr [bx+si], al	;@16508
	add	byte ptr [bx+si], al	;@1650A
	add	byte ptr [bx+si], al	;@1650C
	add	byte ptr [bx+si], al	;@1650E
	add	byte ptr [bx+si], al	;@16510
	add	byte ptr [bx+si], al	;@16512
	add	byte ptr [bx+si], al	;@16514
	add	byte ptr [bx+si], al	;@16516
	add	byte ptr [bx+si], al	;@16518
	add	byte ptr [bx+si], al	;@1651A
	add	byte ptr [bx+si], al	;@1651C
	add	byte ptr [bx+si], al	;@1651E
	add	byte ptr [bx+si], al	;@16520
	add	byte ptr [bx+si], al	;@16522
	add	byte ptr [bx+si], al	;@16524
	add	byte ptr [bx+si], al	;@16526
	add	byte ptr [bx+si], al	;@16528
	add	byte ptr [bx+si], al	;@1652A
	add	byte ptr [bx+si], al	;@1652C
	add	byte ptr [bx+si], al	;@1652E
	add	byte ptr [bx+si], al	;@16530
	add	byte ptr [bx+si], al	;@16532
	add	byte ptr [bx+si], al	;@16534
	add	byte ptr [bx+si], al	;@16536
	add	byte ptr [bx+si], al	;@16538
	add	byte ptr [bx+si], al	;@1653A
	add	byte ptr [bx+si], al	;@1653C
	add	byte ptr [bx+si], al	;@1653E
	add	byte ptr [bx+si], al	;@16540
	add	byte ptr [bx+si], al	;@16542
	add	byte ptr [bx+si], al	;@16544
	add	byte ptr [bx+si], al	;@16546
	add	byte ptr [bx+si], al	;@16548
	add	byte ptr [bx+si], al	;@1654A
	add	byte ptr [bx+si], al	;@1654C
	add	byte ptr [bx+si], al	;@1654E
	add	byte ptr [bx+si], al	;@16550
	add	byte ptr [bx+si], al	;@16552
	add	byte ptr [bx+si], al	;@16554
	add	byte ptr [bx+si], al	;@16556
	add	byte ptr [bx+si], al	;@16558
	add	byte ptr [bx+si], al	;@1655A
	add	byte ptr [bx+si], al	;@1655C
	add	byte ptr [bx+si], al	;@1655E
	add	byte ptr [bx+si], al	;@16560
	add	byte ptr [bx+si], al	;@16562
	add	byte ptr [bx+si], al	;@16564
	add	byte ptr [bx+si], al	;@16566
	add	byte ptr [bx+si], al	;@16568
	add	byte ptr [bx+si], al	;@1656A
	add	byte ptr [bx+si], al	;@1656C
	add	byte ptr [bx+si], al	;@1656E
	add	byte ptr [bx+si], al	;@16570
	add	byte ptr [bx+si], al	;@16572
	add	byte ptr [bx+si], al	;@16574
	add	byte ptr [bx+si], al	;@16576
	add	byte ptr [bx+si], al	;@16578
	add	byte ptr [bx+si], al	;@1657A
	add	byte ptr [bx+si], al	;@1657C
	add	byte ptr [bx+si], al	;@1657E
	add	byte ptr [bx+si], al	;@16580
	add	byte ptr [bx+si], al	;@16582
	add	byte ptr [bx+si], al	;@16584
	add	byte ptr [bx+si], al	;@16586
	add	byte ptr [bx+si], al	;@16588
	add	byte ptr [bx+si], al	;@1658A
	add	byte ptr [bx+si], al	;@1658C
	add	byte ptr [bx+si], al	;@1658E
	add	byte ptr [bx+si], al	;@16590
	add	byte ptr [bx+si], al	;@16592
	add	byte ptr [bx+si], al	;@16594
	add	byte ptr [bx+si], al	;@16596
	add	byte ptr [bx+si], al	;@16598
	add	byte ptr [bx+si], al	;@1659A
	add	byte ptr [bx+si], al	;@1659C
	add	byte ptr [bx+si], al	;@1659E
	add	byte ptr [bx+si], al	;@165A0
	add	byte ptr [bx+si], al	;@165A2
	add	byte ptr [bx+si], al	;@165A4
	add	byte ptr [bx+si], al	;@165A6
	add	byte ptr [bx+si], al	;@165A8
	add	byte ptr [bx+si], al	;@165AA
	add	byte ptr [bx+si], al	;@165AC
	add	byte ptr [bx+si], al	;@165AE
	add	byte ptr [bx+si], al	;@165B0
	add	byte ptr [bx+si], al	;@165B2
	add	byte ptr [bx+si], al	;@165B4
	add	byte ptr [bx+si], al	;@165B6
	add	byte ptr [bx+si], al	;@165B8
	add	byte ptr [bx+si], al	;@165BA
	add	byte ptr [bx+si], al	;@165BC
	add	byte ptr [bx+si], al	;@165BE
	add	byte ptr [bx+si], al	;@165C0
	add	byte ptr [bx+si], al	;@165C2
	add	byte ptr [bx+si], al	;@165C4
	add	byte ptr [bx+si], al	;@165C6
	add	byte ptr [bx+si], al	;@165C8
	add	byte ptr [bx+si], al	;@165CA
	add	byte ptr [bx+si], al	;@165CC
	add	byte ptr [bx+si], al	;@165CE
	add	byte ptr [bx+si], al	;@165D0
	add	byte ptr [bx+si], al	;@165D2
	add	byte ptr [bx+si], al	;@165D4
	add	byte ptr [bx+si], al	;@165D6
	add	byte ptr [bx+si], al	;@165D8
	add	byte ptr [bx+si], al	;@165DA
	add	byte ptr [bx+si], al	;@165DC
	add	byte ptr [bx+si], al	;@165DE
	add	byte ptr [bx+si], al	;@165E0
	add	byte ptr [bx+si], al	;@165E2
	add	byte ptr [bx+si], al	;@165E4
	add	byte ptr [bx+si], al	;@165E6
	add	byte ptr [bx+si], al	;@165E8
	add	byte ptr [bx+si], al	;@165EA
	add	byte ptr [bx+si], al	;@165EC
	add	byte ptr [bx+si], al	;@165EE
	add	byte ptr [bx+si], al	;@165F0
	add	byte ptr [bx+si], al	;@165F2
	add	byte ptr [bx+si], al	;@165F4
	add	byte ptr [bx+si], al	;@165F6
	add	byte ptr [bx+si], al	;@165F8
	add	byte ptr [bx+si], al	;@165FA
	add	byte ptr [bx+si], al	;@165FC
	add	byte ptr [bx+si], al	;@165FE
	add	byte ptr [bx+si], al	;@16600
	add	byte ptr [bx+si], al	;@16602
	add	byte ptr [bx+si], al	;@16604
	add	byte ptr [bx+si], al	;@16606
	add	byte ptr [bx+si], al	;@16608
	add	byte ptr [bx+si], al	;@1660A
	add	byte ptr [bx+si], al	;@1660C
	add	byte ptr [bx+si], al	;@1660E
	add	byte ptr [bx+si], al	;@16610
	add	byte ptr [bx+si], al	;@16612
	add	byte ptr [bx+si], al	;@16614
	add	byte ptr [bx+si], al	;@16616
	add	byte ptr [bx+si], al	;@16618
	add	byte ptr [bx+si], al	;@1661A
	add	byte ptr [bx+si], al	;@1661C
	add	byte ptr [bx+si], al	;@1661E
	add	byte ptr [bx+si], al	;@16620
	add	byte ptr [bx+si], al	;@16622
	add	byte ptr [bx+si], al	;@16624
	add	byte ptr [bx+si], al	;@16626
	add	byte ptr [bx+si], al	;@16628
	add	byte ptr [bx+si], al	;@1662A
	add	byte ptr [bx+si], al	;@1662C
	add	byte ptr [bx+si], al	;@1662E
	add	byte ptr [bx+si], al	;@16630
	add	byte ptr [bx+si], al	;@16632
	add	byte ptr [bx+si], al	;@16634
	add	byte ptr [bx+si], al	;@16636
	add	byte ptr [bx+si], al	;@16638
	add	byte ptr [bx+si], al	;@1663A
	add	byte ptr [bx+si], al	;@1663C
	add	byte ptr [bx+si], al	;@1663E
	add	byte ptr [bx+si], al	;@16640
	add	byte ptr [bx+si], al	;@16642
	add	byte ptr [bx+si], al	;@16644
	add	byte ptr [bx+si], al	;@16646
	add	byte ptr [bx+si], al	;@16648
	add	byte ptr [bx+si], al	;@1664A
	add	byte ptr [bx+si], al	;@1664C
	add	byte ptr [bx+si], al	;@1664E
	add	byte ptr [bx+si], al	;@16650
	add	byte ptr [bx+si], al	;@16652
	add	byte ptr [bx+si], al	;@16654
	add	byte ptr [bx+si], al	;@16656
	add	byte ptr [bx+si], al	;@16658
	add	byte ptr [bx+si], al	;@1665A
	add	byte ptr [bx+si], al	;@1665C
	add	byte ptr [bx+si], al	;@1665E
	add	byte ptr [bx+si], al	;@16660
	add	byte ptr [bx+si], al	;@16662
	add	byte ptr [bx+si], al	;@16664
	add	byte ptr [bx+si], al	;@16666
	add	byte ptr [bx+si], al	;@16668
	add	byte ptr [bx+si], al	;@1666A
	add	byte ptr [bx+si], al	;@1666C
	add	byte ptr [bx+si], al	;@1666E
	add	byte ptr [bx+si], al	;@16670
	add	byte ptr [bx+si], al	;@16672
	add	byte ptr [bx+si], al	;@16674
	add	byte ptr [bx+si], al	;@16676
	add	byte ptr [bx+si], al	;@16678
	add	byte ptr [bx+si], al	;@1667A
	add	byte ptr [bx+si], al	;@1667C
	add	byte ptr [bx+si], al	;@1667E
	add	byte ptr [bx+si], al	;@16680
	add	byte ptr [bx+si], al	;@16682
	add	byte ptr [bx+si], al	;@16684
	add	byte ptr [bx+si], al	;@16686
	add	byte ptr [bx+si], al	;@16688
	add	byte ptr [bx+si], al	;@1668A
	add	byte ptr [bx+si], al	;@1668C
	add	byte ptr [bx+si], al	;@1668E
	add	byte ptr [bx+si], al	;@16690
	add	byte ptr [bx+si], al	;@16692
	add	byte ptr [bx+si], al	;@16694
	add	byte ptr [bx+si], al	;@16696
	add	byte ptr [bx+si], al	;@16698
	add	byte ptr [bx+si], al	;@1669A
	add	byte ptr [bx+si], al	;@1669C
	add	byte ptr [bx+si], al	;@1669E
	add	byte ptr [bx+si], al	;@166A0
	add	byte ptr [bx+si], al	;@166A2
	add	byte ptr [bx+si], al	;@166A4
	add	byte ptr [bx+si], al	;@166A6
	add	byte ptr [bx+si], al	;@166A8
	add	byte ptr [bx+si], al	;@166AA
	add	byte ptr [bx+si], al	;@166AC
	add	byte ptr [bx+si], al	;@166AE
	add	byte ptr [bx+si], al	;@166B0
	add	byte ptr [bx+si], al	;@166B2
	add	byte ptr [bx+si], al	;@166B4
	add	byte ptr [bx+si], al	;@166B6
	add	byte ptr [bx+si], al	;@166B8
	add	byte ptr [bx+si], al	;@166BA
	add	byte ptr [bx+si], al	;@166BC
	add	byte ptr [bx+si], al	;@166BE
	add	byte ptr [bx+si], al	;@166C0
	add	byte ptr [bx+si], al	;@166C2
	add	byte ptr [bx+si], al	;@166C4
	add	byte ptr [bx+si], al	;@166C6
	add	byte ptr [bx+si], al	;@166C8
	add	byte ptr [bx+si], al	;@166CA
	add	byte ptr [bx+si], al	;@166CC
	add	byte ptr [bx+si], al	;@166CE
	add	byte ptr [bx+si], al	;@166D0
	add	byte ptr [bx+si], al	;@166D2
	add	byte ptr [bx+si], al	;@166D4
	add	byte ptr [bx+si], al	;@166D6
	add	byte ptr [bx+si], al	;@166D8
	add	byte ptr [bx+si], al	;@166DA
	add	byte ptr [bx+si], al	;@166DC
	add	byte ptr [bx+si], al	;@166DE
	add	byte ptr [bx+si], al	;@166E0
	add	byte ptr [bx+si], al	;@166E2
	add	byte ptr [bx+si], al	;@166E4
	add	byte ptr [bx+si], al	;@166E6
	add	byte ptr [bx+si], al	;@166E8
	add	byte ptr [bx+si], al	;@166EA
	add	byte ptr [bx+si], al	;@166EC
	add	byte ptr [bx+si], al	;@166EE
	add	byte ptr [bx+si], al	;@166F0
	add	byte ptr [bx+si], al	;@166F2
	add	byte ptr [bx+si], al	;@166F4
	add	byte ptr [bx+si], al	;@166F6
	add	byte ptr [bx+si], al	;@166F8
	add	byte ptr [bx+si], al	;@166FA
	add	byte ptr [bx+si], al	;@166FC
	add	byte ptr [bx+si], al	;@166FE
	add	byte ptr [bx+si], al	;@16700
	add	byte ptr [bx+si], al	;@16702
	add	byte ptr [bx+si], al	;@16704
	add	byte ptr [bx+si], al	;@16706
	add	byte ptr [bx+si], al	;@16708
	add	byte ptr [bx+si], al	;@1670A
	add	byte ptr [bx+si], al	;@1670C
	add	byte ptr [bx+si], al	;@1670E
	add	byte ptr [bx+si], al	;@16710
	add	byte ptr [bx+si], al	;@16712
	add	byte ptr [bx+si], al	;@16714
	add	byte ptr [bx+si], al	;@16716
	add	byte ptr [bx+si], al	;@16718
	add	byte ptr [bx+si], al	;@1671A
	add	byte ptr [bx+si], al	;@1671C
	add	byte ptr [bx+si], al	;@1671E
	add	byte ptr [bx+si], al	;@16720
	add	byte ptr [bx+si], al	;@16722
	add	byte ptr [bx+si], al	;@16724
	add	byte ptr [bx+si], al	;@16726
	add	byte ptr [bx+si], al	;@16728
	add	byte ptr [bx+si], al	;@1672A
	add	byte ptr [bx+si], al	;@1672C
	add	byte ptr [bx+si], al	;@1672E
	add	byte ptr [bx+si], al	;@16730
	add	byte ptr [bx+si], al	;@16732
	add	byte ptr [bx+si], al	;@16734
	add	byte ptr [bx+si], al	;@16736
	add	byte ptr [bx+si], al	;@16738
	add	byte ptr [bx+si], al	;@1673A
	add	byte ptr [bx+si], al	;@1673C
	add	byte ptr [bx+si], al	;@1673E
	add	byte ptr [bx+si], al	;@16740
	add	byte ptr [bx+si], al	;@16742
	add	byte ptr [bx+si], al	;@16744
	add	byte ptr [bx+si], al	;@16746
	add	byte ptr [bx+si], al	;@16748
	add	byte ptr [bx+si], al	;@1674A
	add	byte ptr [bx+si], al	;@1674C
	add	byte ptr [bx+si], al	;@1674E
	add	byte ptr [bx+si], al	;@16750
	add	byte ptr [bx+si], al	;@16752
	add	byte ptr [bx+si], al	;@16754
	add	byte ptr [bx+si], al	;@16756
	add	byte ptr [bx+si], al	;@16758
	add	byte ptr [bx+si], al	;@1675A
	add	byte ptr [bx+si], al	;@1675C
	add	byte ptr [bx+si], al	;@1675E
	add	byte ptr [bx+si], al	;@16760
	add	byte ptr [bx+si], al	;@16762
	add	byte ptr [bx+si], al	;@16764
	add	byte ptr [bx+si], al	;@16766
	add	byte ptr [bx+si], al	;@16768
	add	byte ptr [bx+si], al	;@1676A
	add	byte ptr [bx+si], al	;@1676C
	add	byte ptr [bx+si], al	;@1676E
	add	byte ptr [bx+si], al	;@16770
	add	byte ptr [bx+si], al	;@16772
	add	byte ptr [bx+si], al	;@16774
	add	byte ptr [bx+si], al	;@16776
	add	byte ptr [bx+si], al	;@16778
	add	byte ptr [bx+si], al	;@1677A
	add	byte ptr [bx+si], al	;@1677C
	add	byte ptr [bx+si], al	;@1677E
	add	byte ptr [bx+si], al	;@16780
	add	byte ptr [bx+si], al	;@16782
	add	byte ptr [bx+si], al	;@16784
	add	byte ptr [bx+si], al	;@16786
	add	byte ptr [bx+si], al	;@16788
	add	byte ptr [bx+si], al	;@1678A
	add	byte ptr [bx+si], al	;@1678C
	add	byte ptr [bx+si], al	;@1678E
	add	byte ptr [bx+si], al	;@16790
	add	byte ptr [bx+si], al	;@16792
	add	byte ptr [bx+si], al	;@16794
	add	byte ptr [bx+si], al	;@16796
	add	byte ptr [bx+si], al	;@16798
	add	byte ptr [bx+si], al	;@1679A
	add	byte ptr [bx+si], al	;@1679C
	add	byte ptr [bx+si], al	;@1679E
	add	byte ptr [bx+si], al	;@167A0
	add	byte ptr [bx+si], al	;@167A2
	add	byte ptr [bx+si], al	;@167A4
	add	byte ptr [bx+si], al	;@167A6
	add	byte ptr [bx+si], al	;@167A8
	add	byte ptr [bx+si], al	;@167AA
	add	byte ptr [bx+si], al	;@167AC
	add	byte ptr [bx+si], al	;@167AE
	add	byte ptr [bx+si], al	;@167B0
	add	byte ptr [bx+si], al	;@167B2
	add	byte ptr [bx+si], al	;@167B4
	add	byte ptr [bx+si], al	;@167B6
	add	byte ptr [bx+si], al	;@167B8
	add	byte ptr [bx+si], al	;@167BA
	add	byte ptr [bx+si], al	;@167BC
	add	byte ptr [bx+si], al	;@167BE
	add	byte ptr [bx+si], al	;@167C0
	add	byte ptr [bx+si], al	;@167C2
	add	byte ptr [bx+si], al	;@167C4
	add	byte ptr [bx+si], al	;@167C6
	add	byte ptr [bx+si], al	;@167C8
	add	byte ptr [bx+si], al	;@167CA
	add	byte ptr [bx+si], al	;@167CC
	add	byte ptr [bx+si], al	;@167CE
	add	byte ptr [bx+si], al	;@167D0
	add	byte ptr [bx+si], al	;@167D2
	add	byte ptr [bx+si], al	;@167D4
	add	byte ptr [bx+si], al	;@167D6
	add	byte ptr [bx+si], al	;@167D8
	add	byte ptr [bx+si], al	;@167DA
	add	byte ptr [bx+si], al	;@167DC
	add	byte ptr [bx+si], al	;@167DE
	add	byte ptr [bx+si], al	;@167E0
	add	byte ptr [bx+si], al	;@167E2
	add	byte ptr [bx+si], al	;@167E4
	add	byte ptr [bx+si], al	;@167E6
	add	byte ptr [bx+si], al	;@167E8
	add	byte ptr [bx+si], al	;@167EA
	add	byte ptr [bx+si], al	;@167EC
	add	byte ptr [bx+si], al	;@167EE
	add	byte ptr [bx+si], al	;@167F0
	add	byte ptr [bx+si], al	;@167F2
	add	byte ptr [bx+si], al	;@167F4
	add	byte ptr [bx+si], al	;@167F6
	add	byte ptr [bx+si], al	;@167F8
	add	byte ptr [bx+si], al	;@167FA
	add	byte ptr [bx+si], al	;@167FC
	add	byte ptr [bx+si], al	;@167FE
	add	byte ptr [bx+si], al	;@16800
	add	byte ptr [bx+si], al	;@16802
	add	byte ptr [bx+si], al	;@16804
	add	byte ptr [bx+si], al	;@16806
	add	byte ptr [bx+si], al	;@16808
	add	byte ptr [bx+si], al	;@1680A
	add	byte ptr [bx+si], al	;@1680C
	add	byte ptr [bx+si], al	;@1680E
	add	byte ptr [bx+si], al	;@16810
	add	byte ptr [bx+si], al	;@16812
	add	byte ptr [bx+si], al	;@16814
	add	byte ptr [bx+si], al	;@16816
	add	byte ptr [bx+si], al	;@16818
	add	byte ptr [bx+si], al	;@1681A
	add	byte ptr [bx+si], al	;@1681C
	add	byte ptr [bx+si], al	;@1681E
	add	byte ptr [bx+si], al	;@16820
	add	byte ptr [bx+si], al	;@16822
	add	byte ptr [bx+si], al	;@16824
	add	byte ptr [bx+si], al	;@16826
	add	byte ptr [bx+si], al	;@16828
	add	byte ptr [bx+si], al	;@1682A
	add	byte ptr [bx+si], al	;@1682C
	add	byte ptr [bx+si], al	;@1682E
	add	byte ptr [bx+si], al	;@16830
	add	byte ptr [bx+si], al	;@16832
	add	byte ptr [bx+si], al	;@16834
	add	byte ptr [bx+si], al	;@16836
	add	byte ptr [bx+si], al	;@16838
	add	byte ptr [bx+si], al	;@1683A
	add	byte ptr [bx+si], al	;@1683C
	add	byte ptr [bx+si], al	;@1683E
	add	byte ptr [bx+si], al	;@16840
	add	byte ptr [bx+si], al	;@16842
	add	byte ptr [bx+si], al	;@16844
	add	byte ptr [bx+si], al	;@16846
	add	byte ptr [bx+si], al	;@16848
	add	byte ptr [bx+si], al	;@1684A
	add	byte ptr [bx+si], al	;@1684C
	add	byte ptr [bx+si], al	;@1684E
	add	byte ptr [bx+si], al	;@16850
	add	byte ptr [bx+si], al	;@16852
	add	byte ptr [bx+si], al	;@16854
	add	byte ptr [bx+si], al	;@16856
	add	byte ptr [bx+si], al	;@16858
	add	byte ptr [bx+si], al	;@1685A
	add	byte ptr [bx+si], al	;@1685C
	add	byte ptr [bx+si], al	;@1685E
	add	byte ptr [bx+si], al	;@16860
	add	byte ptr [bx+si], al	;@16862
	add	byte ptr [bx+si], al	;@16864
	add	byte ptr [bx+si], al	;@16866
	add	byte ptr [bx+si], al	;@16868
	add	byte ptr [bx+si], al	;@1686A
	add	byte ptr [bx+si], al	;@1686C
	add	byte ptr [bx+si], al	;@1686E
	add	byte ptr [bx+si], al	;@16870
	add	byte ptr [bx+si], al	;@16872
	add	byte ptr [bx+si], al	;@16874
	add	byte ptr [bx+si], al	;@16876
	add	byte ptr [bx+si], al	;@16878
	add	byte ptr [bx+si], al	;@1687A
	add	byte ptr [bx+si], al	;@1687C
	add	byte ptr [bx+si], al	;@1687E
	add	byte ptr [bx+si], al	;@16880
	add	byte ptr [bx+si], al	;@16882
	add	byte ptr [bx+si], al	;@16884
	add	byte ptr [bx+si], al	;@16886
	add	byte ptr [bx+si], al	;@16888
	add	byte ptr [bx+si], al	;@1688A
	add	byte ptr [bx+si], al	;@1688C
	add	byte ptr [bx+si], al	;@1688E
	add	byte ptr [bx+si], al	;@16890
	add	byte ptr [bx+si], al	;@16892
	add	byte ptr [bx+si], al	;@16894
	add	byte ptr [bx+si], al	;@16896
	add	byte ptr [bx+si], al	;@16898
	add	byte ptr [bx+si], al	;@1689A
	add	byte ptr [bx+si], al	;@1689C
	add	byte ptr [bx+si], al	;@1689E
	add	byte ptr [bx+si], al	;@168A0
	add	byte ptr [bx+si], al	;@168A2
	add	byte ptr [bx+si], al	;@168A4
	add	byte ptr [bx+si], al	;@168A6
	add	byte ptr [bx+si], al	;@168A8
	add	byte ptr [bx+si], al	;@168AA
	add	byte ptr [bx+si], al	;@168AC
	add	byte ptr [bx+si], al	;@168AE
	add	byte ptr [bx+si], al	;@168B0
	add	byte ptr [bx+si], al	;@168B2
	add	byte ptr [bx+si], al	;@168B4
	add	byte ptr [bx+si], al	;@168B6
	add	byte ptr [bx+si], al	;@168B8
	add	byte ptr [bx+si], al	;@168BA
	add	byte ptr [bx+si], al	;@168BC
	add	byte ptr [bx+si], al	;@168BE
	add	byte ptr [bx+si], al	;@168C0
	add	byte ptr [bx+si], al	;@168C2
	add	byte ptr [bx+si], al	;@168C4
	add	byte ptr [bx+si], al	;@168C6
	add	byte ptr [bx+si], al	;@168C8
	add	byte ptr [bx+si], al	;@168CA
	add	byte ptr [bx+si], al	;@168CC
	add	byte ptr [bx+si], al	;@168CE
	add	byte ptr [bx+si], al	;@168D0
	add	byte ptr [bx+si], al	;@168D2
	add	byte ptr [bx+si], al	;@168D4
	add	byte ptr [bx+si], al	;@168D6
	add	byte ptr [bx+si], al	;@168D8
	add	byte ptr [bx+si], al	;@168DA
	add	byte ptr [bx+si], al	;@168DC
	add	byte ptr [bx+si], al	;@168DE
	add	byte ptr [bx+si], al	;@168E0
	add	byte ptr [bx+si], al	;@168E2
	add	byte ptr [bx+si], al	;@168E4
	add	byte ptr [bx+si], al	;@168E6
	add	byte ptr [bx+si], al	;@168E8
	add	byte ptr [bx+si], al	;@168EA
	add	byte ptr [bx+si], al	;@168EC
	add	byte ptr [bx+si], al	;@168EE
	add	byte ptr [bx+si], al	;@168F0
	add	byte ptr [bx+si], al	;@168F2
	add	byte ptr [bx+si], al	;@168F4
	add	byte ptr [bx+si], al	;@168F6
	add	byte ptr [bx+si], al	;@168F8
	add	byte ptr [bx+si], al	;@168FA
	add	byte ptr [bx+si], al	;@168FC
	add	byte ptr [bx+si], al	;@168FE
	add	byte ptr [bx+si], al	;@16900
	add	byte ptr [bx+si], al	;@16902
	add	byte ptr [bx+si], al	;@16904
	add	byte ptr [bx+si], al	;@16906
	add	byte ptr [bx+si], al	;@16908
	add	byte ptr [bx+si], al	;@1690A
	add	byte ptr [bx+si], al	;@1690C
	add	byte ptr [bx+si], al	;@1690E
	add	byte ptr [bx+si], al	;@16910
	add	byte ptr [bx+si], al	;@16912
	add	byte ptr [bx+si], al	;@16914
	add	byte ptr [bx+si], al	;@16916
	add	byte ptr [bx+si], al	;@16918
	add	byte ptr [bx+si], al	;@1691A
	add	byte ptr [bx+si], al	;@1691C
	add	byte ptr [bx+si], al	;@1691E
	add	byte ptr [bx+si], al	;@16920
	add	byte ptr [bx+si], al	;@16922
	add	byte ptr [bx+si], al	;@16924
	add	byte ptr [bx+si], al	;@16926
	add	byte ptr [bx+si], al	;@16928
	add	byte ptr [bx+si], al	;@1692A
	add	byte ptr [bx+si], al	;@1692C
	add	byte ptr [bx+si], al	;@1692E
	add	byte ptr [bx+si], al	;@16930
	add	byte ptr [bx+si], al	;@16932
	add	byte ptr [bx+si], al	;@16934
	add	byte ptr [bx+si], al	;@16936
	add	byte ptr [bx+si], al	;@16938
	add	byte ptr [bx+si], al	;@1693A
	add	byte ptr [bx+si], al	;@1693C
	add	byte ptr [bx+si], al	;@1693E
	add	byte ptr [bx+si], al	;@16940
	add	byte ptr [bx+si], al	;@16942
	add	byte ptr [bx+si], al	;@16944
	add	byte ptr [bx+si], al	;@16946
	add	byte ptr [bx+si], al	;@16948
	add	byte ptr [bx+si], al	;@1694A
	add	byte ptr [bx+si], al	;@1694C
	add	byte ptr [bx+si], al	;@1694E
	add	byte ptr [bx+si], al	;@16950
	add	byte ptr [bx+si], al	;@16952
	add	byte ptr [bx+si], al	;@16954
	add	byte ptr [bx+si], al	;@16956
	add	byte ptr [bx+si], al	;@16958
	add	byte ptr [bx+si], al	;@1695A
	add	byte ptr [bx+si], al	;@1695C
	add	byte ptr [bx+si], al	;@1695E
	add	byte ptr [bx+si], al	;@16960
	add	byte ptr [bx+si], al	;@16962
	add	byte ptr [bx+si], al	;@16964
	add	byte ptr [bx+si], al	;@16966
	add	byte ptr [bx+si], al	;@16968
	add	byte ptr [bx+si], al	;@1696A
	add	byte ptr [bx+si], al	;@1696C
	add	byte ptr [bx+si], al	;@1696E
	add	byte ptr [bx+si], al	;@16970
	add	byte ptr [bx+si], al	;@16972
	add	byte ptr [bx+si], al	;@16974
	add	byte ptr [bx+si], al	;@16976
	add	byte ptr [bx+si], al	;@16978
	add	byte ptr [bx+si], al	;@1697A
	add	byte ptr [bx+si], al	;@1697C
	add	byte ptr [bx+si], al	;@1697E
	add	byte ptr [bx+si], al	;@16980
	add	byte ptr [bx+si], al	;@16982
	add	byte ptr [bx+si], al	;@16984
	add	byte ptr [bx+si], al	;@16986
	add	byte ptr [bx+si], al	;@16988
	add	byte ptr [bx+si], al	;@1698A
	add	byte ptr [bx+si], al	;@1698C
	add	byte ptr [bx+si], al	;@1698E
	add	byte ptr [bx+si], al	;@16990
	add	byte ptr [bx+si], al	;@16992
	add	byte ptr [bx+si], al	;@16994
	add	byte ptr [bx+si], al	;@16996
	add	byte ptr [bx+si], al	;@16998
	add	byte ptr [bx+si], al	;@1699A
	add	byte ptr [bx+si], al	;@1699C
	add	byte ptr [bx+si], al	;@1699E
	add	byte ptr [bx+si], al	;@169A0
	add	byte ptr [bx+si], al	;@169A2
	add	byte ptr [bx+si], al	;@169A4
	add	byte ptr [bx+si], al	;@169A6
	add	byte ptr [bx+si], al	;@169A8
	add	byte ptr [bx+si], al	;@169AA
	add	byte ptr [bx+si], al	;@169AC
	add	byte ptr [bx+si], al	;@169AE
	add	byte ptr [bx+si], al	;@169B0
	add	byte ptr [bx+si], al	;@169B2
	add	byte ptr [bx+si], al	;@169B4
	add	byte ptr [bx+si], al	;@169B6
	add	byte ptr [bx+si], al	;@169B8
	add	byte ptr [bx+si], al	;@169BA
	add	byte ptr [bx+si], al	;@169BC
	add	byte ptr [bx+si], al	;@169BE
	add	byte ptr [bx+si], al	;@169C0
	add	byte ptr [bx+si], al	;@169C2
	add	byte ptr [bx+si], al	;@169C4
	add	byte ptr [bx+si], al	;@169C6
	add	byte ptr [bx+si], al	;@169C8
	add	byte ptr [bx+si], al	;@169CA
	add	byte ptr [bx+si], al	;@169CC
	add	byte ptr [bx+si], al	;@169CE
	add	byte ptr [bx+si], al	;@169D0
	add	byte ptr [bx+si], al	;@169D2
	add	byte ptr [bx+si], al	;@169D4
	add	byte ptr [bx+si], al	;@169D6
	add	byte ptr [bx+si], al	;@169D8
	add	byte ptr [bx+si], al	;@169DA
	add	byte ptr [bx+si], al	;@169DC
	add	byte ptr [bx+si], al	;@169DE
	add	byte ptr [bx+si], al	;@169E0
	add	byte ptr [bx+si], al	;@169E2
	add	byte ptr [bx+si], al	;@169E4
	add	byte ptr [bx+si], al	;@169E6
	add	byte ptr [bx+si], al	;@169E8
	add	byte ptr [bx+si], al	;@169EA
	add	byte ptr [bx+si], al	;@169EC
	add	byte ptr [bx+si], al	;@169EE
	add	byte ptr [bx+si], al	;@169F0
	add	byte ptr [bx+si], al	;@169F2
	add	byte ptr [bx+si], al	;@169F4
	add	byte ptr [bx+si], al	;@169F6
	add	byte ptr [bx+si], al	;@169F8
	add	byte ptr [bx+si], al	;@169FA
	add	byte ptr [bx+si], al	;@169FC
	add	byte ptr [bx+si], al	;@169FE
	add	byte ptr [bx+si], al	;@16A00
	add	byte ptr [bx+si], al	;@16A02
	add	byte ptr [bx+si], al	;@16A04
	add	byte ptr [bx+si], al	;@16A06
	add	byte ptr [bx+si], al	;@16A08
	add	byte ptr [bx+si], al	;@16A0A
	add	byte ptr [bx+si], al	;@16A0C
	add	byte ptr [bx+si], al	;@16A0E
	add	byte ptr [bx+si], al	;@16A10
	add	byte ptr [bx+si], al	;@16A12
	add	byte ptr [bx+si], al	;@16A14
	add	byte ptr [bx+si], al	;@16A16
	add	byte ptr [bx+si], al	;@16A18
	add	byte ptr [bx+si], al	;@16A1A
	add	byte ptr [bx+si], al	;@16A1C
	add	byte ptr [bx+si], al	;@16A1E
	add	byte ptr [bx+si], al	;@16A20
	add	byte ptr [bx+si], al	;@16A22
	add	byte ptr [bx+si], al	;@16A24
	add	byte ptr [bx+si], al	;@16A26
	add	byte ptr [bx+si], al	;@16A28
	add	byte ptr [bx+si], al	;@16A2A
	add	byte ptr [bx+si], al	;@16A2C
	add	byte ptr [bx+si], al	;@16A2E
	add	byte ptr [bx+si], al	;@16A30
	add	byte ptr [bx+si], al	;@16A32
	add	byte ptr [bx+si], al	;@16A34
	add	byte ptr [bx+si], al	;@16A36
	add	byte ptr [bx+si], al	;@16A38
	add	byte ptr [bx+si], al	;@16A3A
	add	byte ptr [bx+si], al	;@16A3C
	add	byte ptr [bx+si], al	;@16A3E
	add	byte ptr [bx+si], al	;@16A40
	add	byte ptr [bx+si], al	;@16A42
	add	byte ptr [bx+si], al	;@16A44
	add	byte ptr [bx+si], al	;@16A46
	add	byte ptr [bx+si], al	;@16A48
	add	byte ptr [bx+si], al	;@16A4A
	add	byte ptr [bx+si], al	;@16A4C
	add	byte ptr [bx+si], al	;@16A4E
	add	byte ptr [bx+si], al	;@16A50
	add	byte ptr [bx+si], al	;@16A52
	add	byte ptr [bx+si], al	;@16A54
	add	byte ptr [bx+si], al	;@16A56
	add	byte ptr [bx+si], al	;@16A58
	add	byte ptr [bx+si], al	;@16A5A
	add	byte ptr [bx+si], al	;@16A5C
	add	byte ptr [bx+si], al	;@16A5E
	add	byte ptr [bx+si], al	;@16A60
	add	byte ptr [bx+si], al	;@16A62
	add	byte ptr [bx+si], al	;@16A64
	add	byte ptr [bx+si], al	;@16A66
	add	byte ptr [bx+si], al	;@16A68
	add	byte ptr [bx+si], al	;@16A6A
	add	byte ptr [bx+si], al	;@16A6C
	add	byte ptr [bx+si], al	;@16A6E
	add	byte ptr [bx+si], al	;@16A70
	add	byte ptr [bx+si], al	;@16A72
	add	byte ptr [bx+si], al	;@16A74
	add	byte ptr [bx+si], al	;@16A76
	add	byte ptr [bx+si], al	;@16A78
	add	byte ptr [bx+si], al	;@16A7A
	add	byte ptr [bx+si], al	;@16A7C
	add	byte ptr [bx+si], al	;@16A7E
	add	byte ptr [bx+si], al	;@16A80
	add	byte ptr [bx+si], al	;@16A82
	add	byte ptr [bx+si], al	;@16A84
	add	byte ptr [bx+si], al	;@16A86
	add	byte ptr [bx+si], al	;@16A88
	add	byte ptr [bx+si], al	;@16A8A
	add	byte ptr [bx+si], al	;@16A8C
	add	byte ptr [bx+si], al	;@16A8E
	add	byte ptr [bx+si], al	;@16A90
	add	byte ptr [bx+si], al	;@16A92
	add	byte ptr [bx+si], al	;@16A94
	add	byte ptr [bx+si], al	;@16A96
	add	byte ptr [bx+si], al	;@16A98
	add	byte ptr [bx+si], al	;@16A9A
	add	byte ptr [bx+si], al	;@16A9C
	add	byte ptr [bx+si], al	;@16A9E
	add	byte ptr [bx+si], al	;@16AA0
	add	byte ptr [bx+si], al	;@16AA2
	add	byte ptr [bx+si], al	;@16AA4
	add	byte ptr [bx+si], al	;@16AA6
	add	byte ptr [bx+si], al	;@16AA8
	add	byte ptr [bx+si], al	;@16AAA
	add	byte ptr [bx+si], al	;@16AAC
	add	byte ptr [bx+si], al	;@16AAE
	add	byte ptr [bx+si], al	;@16AB0
	add	byte ptr [bx+si], al	;@16AB2
	add	byte ptr [bx+si], al	;@16AB4
	add	byte ptr [bx+si], al	;@16AB6
	add	byte ptr [bx+si], al	;@16AB8
	add	byte ptr [bx+si], al	;@16ABA
	add	byte ptr [bx+si], al	;@16ABC
	add	byte ptr [bx+si], al	;@16ABE
	add	byte ptr [bx+si], al	;@16AC0
	add	byte ptr [bx+si], al	;@16AC2
	add	byte ptr [bx+si], al	;@16AC4
	add	byte ptr [bx+si], al	;@16AC6
	add	byte ptr [bx+si], al	;@16AC8
	add	byte ptr [bx+si], al	;@16ACA
	add	byte ptr [bx+si], al	;@16ACC
	add	byte ptr [bx+si], al	;@16ACE
	add	byte ptr [bx+si], al	;@16AD0
	add	byte ptr [bx+si], al	;@16AD2
	add	byte ptr [bx+si], al	;@16AD4
	add	byte ptr [bx+si], al	;@16AD6
	add	byte ptr [bx+si], al	;@16AD8
	add	byte ptr [bx+si], al	;@16ADA
	add	byte ptr [bx+si], al	;@16ADC
	add	byte ptr [bx+si], al	;@16ADE
	add	byte ptr [bx+si], al	;@16AE0
	add	byte ptr [bx+si], al	;@16AE2
	add	byte ptr [bx+si], al	;@16AE4
	add	byte ptr [bx+si], al	;@16AE6
	add	byte ptr [bx+si], al	;@16AE8
	add	byte ptr [bx+si], al	;@16AEA
	add	byte ptr [bx+si], al	;@16AEC
	add	byte ptr [bx+si], al	;@16AEE
	add	byte ptr [bx+si], al	;@16AF0
	add	byte ptr [bx+si], al	;@16AF2
	add	byte ptr [bx+si], al	;@16AF4
	add	byte ptr [bx+si], al	;@16AF6
	add	byte ptr [bx+si], al	;@16AF8
	add	byte ptr [bx+si], al	;@16AFA
	add	byte ptr [bx+si], al	;@16AFC
	add	byte ptr [bx+si], al	;@16AFE
	add	byte ptr [bx+si], al	;@16B00
	add	byte ptr [bx+si], al	;@16B02
	add	byte ptr [bx+si], al	;@16B04
	add	byte ptr [bx+si], al	;@16B06
	add	byte ptr [bx+si], al	;@16B08
	add	byte ptr [bx+si], al	;@16B0A
	add	byte ptr [bx+si], al	;@16B0C
	add	byte ptr [bx+si], al	;@16B0E
	add	byte ptr [bx+si], al	;@16B10
	add	byte ptr [bx+si], al	;@16B12
	add	byte ptr [bx+si], al	;@16B14
	add	byte ptr [bx+si], al	;@16B16
	add	byte ptr [bx+si], al	;@16B18
	add	byte ptr [bx+si], al	;@16B1A
	add	byte ptr [bx+si], al	;@16B1C
	add	byte ptr [bx+si], al	;@16B1E
	add	byte ptr [bx+si], al	;@16B20
	add	byte ptr [bx+si], al	;@16B22
	add	byte ptr [bx+si], al	;@16B24
	add	byte ptr [bx+si], al	;@16B26
	add	byte ptr [bx+si], al	;@16B28
	add	byte ptr [bx+si], al	;@16B2A
	add	byte ptr [bx+si], al	;@16B2C
	add	byte ptr [bx+si], al	;@16B2E
	add	byte ptr [bx+si], al	;@16B30
	add	byte ptr [bx+si], al	;@16B32
	add	byte ptr [bx+si], al	;@16B34
	add	byte ptr [bx+si], al	;@16B36
	add	byte ptr [bx+si], al	;@16B38
	add	byte ptr [bx+si], al	;@16B3A
	add	byte ptr [bx+si], al	;@16B3C
	add	byte ptr [bx+si], al	;@16B3E
	add	byte ptr [bx+si], al	;@16B40
	add	byte ptr [bx+si], al	;@16B42
	add	byte ptr [bx+si], al	;@16B44
	add	byte ptr [bx+si], al	;@16B46
	add	byte ptr [bx+si], al	;@16B48
	add	byte ptr [bx+si], al	;@16B4A
	add	byte ptr [bx+si], al	;@16B4C
	add	byte ptr [bx+si], al	;@16B4E
	add	byte ptr [bx+si], al	;@16B50
	add	byte ptr [bx+si], al	;@16B52
	add	byte ptr [bx+si], al	;@16B54
	add	byte ptr [bx+si], al	;@16B56
	add	byte ptr [bx+si], al	;@16B58
	add	byte ptr [bx+si], al	;@16B5A
	add	byte ptr [bx+si], al	;@16B5C
	add	byte ptr [bx+si], al	;@16B5E
	add	byte ptr [bx+si], al	;@16B60
	add	byte ptr [bx+si], al	;@16B62
	add	byte ptr [bx+si], al	;@16B64
	add	byte ptr [bx+si], al	;@16B66
	add	byte ptr [bx+si], al	;@16B68
	add	byte ptr [bx+si], al	;@16B6A
	add	byte ptr [bx+si], al	;@16B6C
	add	byte ptr [bx+si], al	;@16B6E
	add	byte ptr [bx+si], al	;@16B70
	add	byte ptr [bx+si], al	;@16B72
	add	byte ptr [bx+si], al	;@16B74
	add	byte ptr [bx+si], al	;@16B76
	add	byte ptr [bx+si], al	;@16B78
	add	byte ptr [bx+si], al	;@16B7A
	add	byte ptr [bx+si], al	;@16B7C
	add	byte ptr [bx+si], al	;@16B7E
	add	byte ptr [bx+si], al	;@16B80
	add	byte ptr [bx+si], al	;@16B82
	add	byte ptr [bx+si], al	;@16B84
	add	byte ptr [bx+si], al	;@16B86
	add	byte ptr [bx+si], al	;@16B88
	add	byte ptr [bx+si], al	;@16B8A
	add	byte ptr [bx+si], al	;@16B8C
	add	byte ptr [bx+si], al	;@16B8E
	add	byte ptr [bx+si], al	;@16B90
	add	byte ptr [bx+si], al	;@16B92
	add	byte ptr [bx+si], al	;@16B94
	add	byte ptr [bx+si], al	;@16B96
	add	byte ptr [bx+si], al	;@16B98
	add	byte ptr [bx+si], al	;@16B9A
	add	byte ptr [bx+si], al	;@16B9C
	add	byte ptr [bx+si], al	;@16B9E
	add	byte ptr [bx+si], al	;@16BA0
	add	byte ptr [bx+si], al	;@16BA2
	add	byte ptr [bx+si], al	;@16BA4
	add	byte ptr [bx+si], al	;@16BA6
	add	byte ptr [bx+si], al	;@16BA8
	add	byte ptr [bx+si], al	;@16BAA
	add	byte ptr [bx+si], al	;@16BAC
	add	byte ptr [bx+si], al	;@16BAE
	add	byte ptr [bx+si], al	;@16BB0
	add	byte ptr [bx+si], al	;@16BB2
	add	byte ptr [bx+si], al	;@16BB4
	add	byte ptr [bx+si], al	;@16BB6
	add	byte ptr [bx+si], al	;@16BB8
	add	byte ptr [bx+si], al	;@16BBA
	add	byte ptr [bx+si], al	;@16BBC
	add	byte ptr [bx+si], al	;@16BBE
	add	byte ptr [bx+si], al	;@16BC0
	add	byte ptr [bx+si], al	;@16BC2
	add	byte ptr [bx+si], al	;@16BC4
	add	byte ptr [bx+si], al	;@16BC6
	add	byte ptr [bx+si], al	;@16BC8
	add	byte ptr [bx+si], al	;@16BCA
	add	byte ptr [bx+si], al	;@16BCC
	add	byte ptr [bx+si], al	;@16BCE
	add	byte ptr [bx+si], al	;@16BD0
	add	byte ptr [bx+si], al	;@16BD2
	add	byte ptr [bx+si], al	;@16BD4
	add	byte ptr [bx+si], al	;@16BD6
	add	byte ptr [bx+si], al	;@16BD8
	add	byte ptr [bx+si], al	;@16BDA
	add	byte ptr [bx+si], al	;@16BDC
	add	byte ptr [bx+si], al	;@16BDE
	add	byte ptr [bx+si], al	;@16BE0
	add	byte ptr [bx+si], al	;@16BE2
	add	byte ptr [bx+si], al	;@16BE4
	add	byte ptr [bx+si], al	;@16BE6
	add	byte ptr [bx+si], al	;@16BE8
	add	byte ptr [bx+si], al	;@16BEA
	add	byte ptr [bx+si], al	;@16BEC
	add	byte ptr [bx+si], al	;@16BEE
	add	byte ptr [bx+si], al	;@16BF0
	add	byte ptr [bx+si], al	;@16BF2
	add	byte ptr [bx+si], al	;@16BF4
	add	byte ptr [bx+si], al	;@16BF6
	add	byte ptr [bx+si], al	;@16BF8
	add	byte ptr [bx+si], al	;@16BFA
	add	byte ptr [bx+si], al	;@16BFC
	add	byte ptr [bx+si], al	;@16BFE
	add	byte ptr [bx+si], al	;@16C00
	add	byte ptr [bx+si], al	;@16C02
	add	byte ptr [bx+si], al	;@16C04
	add	byte ptr [bx+si], al	;@16C06
	add	byte ptr [bx+si], al	;@16C08
	add	byte ptr [bx+si], al	;@16C0A
	add	byte ptr [bx+si], al	;@16C0C
	add	byte ptr [bx+si], al	;@16C0E
	add	byte ptr [bx+si], al	;@16C10
	add	byte ptr [bx+si], al	;@16C12
	add	byte ptr [bx+si], al	;@16C14
	add	byte ptr [bx+si], al	;@16C16
	add	byte ptr [bx+si], al	;@16C18
	add	byte ptr [bx+si], al	;@16C1A
	add	byte ptr [bx+si], al	;@16C1C
	add	byte ptr [bx+si], al	;@16C1E
	add	byte ptr [bx+si], al	;@16C20
	add	byte ptr [bx+si], al	;@16C22
	add	byte ptr [bx+si], al	;@16C24
	add	byte ptr [bx+si], al	;@16C26
	add	byte ptr [bx+si], al	;@16C28
	add	byte ptr [bx+si], al	;@16C2A
	add	byte ptr [bx+si], al	;@16C2C
	add	byte ptr [bx+si], al	;@16C2E
	add	byte ptr [bx+si], al	;@16C30
	add	byte ptr [bx+si], al	;@16C32
	add	byte ptr [bx+si], al	;@16C34
	add	byte ptr [bx+si], al	;@16C36
	add	byte ptr [bx+si], al	;@16C38
	add	byte ptr [bx+si], al	;@16C3A
	add	byte ptr [bx+si], al	;@16C3C
	add	byte ptr [bx+si], al	;@16C3E
	add	byte ptr [bx+si], al	;@16C40
	add	byte ptr [bx+si], al	;@16C42
	add	byte ptr [bx+si], al	;@16C44
	add	byte ptr [bx+si], al	;@16C46
	add	byte ptr [bx+si], al	;@16C48
	add	byte ptr [bx+si], al	;@16C4A
	add	byte ptr [bx+si], al	;@16C4C
	add	byte ptr [bx+si], al	;@16C4E
	add	byte ptr [bx+si], al	;@16C50
	add	byte ptr [bx+si], al	;@16C52
	add	byte ptr [bx+si], al	;@16C54
	add	byte ptr [bx+si], al	;@16C56
	add	byte ptr [bx+si], al	;@16C58
	add	byte ptr [bx+si], al	;@16C5A
	add	byte ptr [bx+si], al	;@16C5C
	add	byte ptr [bx+si], al	;@16C5E
	add	byte ptr [bx+si], al	;@16C60
	add	byte ptr [bx+si], al	;@16C62
	add	byte ptr [bx+si], al	;@16C64
	add	byte ptr [bx+si], al	;@16C66
	add	byte ptr [bx+si], al	;@16C68
	add	byte ptr [bx+si], al	;@16C6A
	add	byte ptr [bx+si], al	;@16C6C
	add	byte ptr [bx+si], al	;@16C6E
	add	byte ptr [bx+si], al	;@16C70
	add	byte ptr [bx+si], al	;@16C72
	add	byte ptr [bx+si], al	;@16C74
	add	byte ptr [bx+si], al	;@16C76
	add	byte ptr [bx+si], al	;@16C78
	add	byte ptr [bx+si], al	;@16C7A
	add	byte ptr [bx+si], al	;@16C7C
	add	byte ptr [bx+si], al	;@16C7E
	add	byte ptr [bx+si], al	;@16C80
	add	byte ptr [bx+si], al	;@16C82
	add	byte ptr [bx+si], al	;@16C84
	add	byte ptr [bx+si], al	;@16C86
	add	byte ptr [bx+si], al	;@16C88
	add	byte ptr [bx+si], al	;@16C8A
	add	byte ptr [bx+si], al	;@16C8C
	add	byte ptr [bx+si], al	;@16C8E
	add	byte ptr [bx+si], al	;@16C90
	add	byte ptr [bx+si], al	;@16C92
	add	byte ptr [bx+si], al	;@16C94
	add	byte ptr [bx+si], al	;@16C96
	add	byte ptr [bx+si], al	;@16C98
	add	byte ptr [bx+si], al	;@16C9A
	add	byte ptr [bx+si], al	;@16C9C
	add	byte ptr [bx+si], al	;@16C9E
	add	byte ptr [bx+si], al	;@16CA0
	add	byte ptr [bx+si], al	;@16CA2
	add	byte ptr [bx+si], al	;@16CA4
	add	byte ptr [bx+si], al	;@16CA6
	add	byte ptr [bx+si], al	;@16CA8
	add	byte ptr [bx+si], al	;@16CAA
	add	byte ptr [bx+si], al	;@16CAC
	add	byte ptr [bx+si], al	;@16CAE
	add	byte ptr [bx+si], al	;@16CB0
	add	byte ptr [bx+si], al	;@16CB2
	add	byte ptr [bx+si], al	;@16CB4
	add	byte ptr [bx+si], al	;@16CB6
	add	byte ptr [bx+si], al	;@16CB8
	add	byte ptr [bx+si], al	;@16CBA
	add	byte ptr [bx+si], al	;@16CBC
	add	byte ptr [bx+si], al	;@16CBE
	add	byte ptr [bx+si], al	;@16CC0
	add	byte ptr [bx+si], al	;@16CC2
	add	byte ptr [bx+si], al	;@16CC4
	add	byte ptr [bx+si], al	;@16CC6
	add	byte ptr [bx+si], al	;@16CC8
	add	byte ptr [bx+si], al	;@16CCA
	add	byte ptr [bx+si], al	;@16CCC
	add	byte ptr [bx+si], al	;@16CCE
	add	byte ptr [bx+si], al	;@16CD0
	add	byte ptr [bx+si], al	;@16CD2
	add	byte ptr [bx+si], al	;@16CD4
	add	byte ptr [bx+si], al	;@16CD6
	add	byte ptr [bx+si], al	;@16CD8
	add	byte ptr [bx+si], al	;@16CDA
	add	byte ptr [bx+si], al	;@16CDC
	add	byte ptr [bx+si], al	;@16CDE
	add	byte ptr [bx+si], al	;@16CE0
	add	byte ptr [bx+si], al	;@16CE2
	add	byte ptr [bx+si], al	;@16CE4
	add	byte ptr [bx+si], al	;@16CE6
	add	byte ptr [bx+si], al	;@16CE8
	add	byte ptr [bx+si], al	;@16CEA
	add	byte ptr [bx+si], al	;@16CEC
	add	byte ptr [bx+si], al	;@16CEE
	add	byte ptr [bx+si], al	;@16CF0
	add	byte ptr [bx+si], al	;@16CF2
	add	byte ptr [bx+si], al	;@16CF4
	add	byte ptr [bx+si], al	;@16CF6
	add	byte ptr [bx+si], al	;@16CF8
	add	byte ptr [bx+si], al	;@16CFA
	add	byte ptr [bx+si], al	;@16CFC
	add	byte ptr [bx+si], al	;@16CFE
	add	byte ptr [bx+si], al	;@16D00
	add	byte ptr [bx+si], al	;@16D02
	add	byte ptr [bx+si], al	;@16D04
	add	byte ptr [bx+si], al	;@16D06
	add	byte ptr [bx+si], al	;@16D08
	add	byte ptr [bx+si], al	;@16D0A
	add	byte ptr [bx+si], al	;@16D0C
	add	byte ptr [bx+si], al	;@16D0E
	add	byte ptr [bx+si], al	;@16D10
	add	byte ptr [bx+si], al	;@16D12
	add	byte ptr [bx+si], al	;@16D14
	add	byte ptr [bx+si], al	;@16D16
	add	byte ptr [bx+si], al	;@16D18
	add	byte ptr [bx+si], al	;@16D1A
	add	byte ptr [bx+si], al	;@16D1C
	add	byte ptr [bx+si], al	;@16D1E
	add	byte ptr [bx+si], al	;@16D20
	add	byte ptr [bx+si], al	;@16D22
	add	byte ptr [bx+si], al	;@16D24
	add	byte ptr [bx+si], al	;@16D26
	add	byte ptr [bx+si], al	;@16D28
	add	byte ptr [bx+si], al	;@16D2A
	add	byte ptr [bx+si], al	;@16D2C
	add	byte ptr [bx+si], al	;@16D2E
	add	byte ptr [bx+si], al	;@16D30
	add	byte ptr [bx+si], al	;@16D32
	add	byte ptr [bx+si], al	;@16D34
	add	byte ptr [bx+si], al	;@16D36
	add	byte ptr [bx+si], al	;@16D38
	add	byte ptr [bx+si], al	;@16D3A
	add	byte ptr [bx+si], al	;@16D3C
	add	byte ptr [bx+si], al	;@16D3E
	add	byte ptr [bx+si], al	;@16D40
	add	byte ptr [bx+si], al	;@16D42
	add	byte ptr [bx+si], al	;@16D44
	add	byte ptr [bx+si], al	;@16D46
	add	byte ptr [bx+si], al	;@16D48
	add	byte ptr [bx+si], al	;@16D4A
	add	byte ptr [bx+si], al	;@16D4C
	add	byte ptr [bx+si], al	;@16D4E
	add	byte ptr [bx+si], al	;@16D50
	add	byte ptr [bx+si], al	;@16D52
	add	byte ptr [bx+si], al	;@16D54
	add	byte ptr [bx+si], al	;@16D56
	add	byte ptr [bx+si], al	;@16D58
	add	byte ptr [bx+si], al	;@16D5A
	add	byte ptr [bx+si], al	;@16D5C
	add	byte ptr [bx+si], al	;@16D5E
	add	byte ptr [bx+si], al	;@16D60
	add	byte ptr [bx+si], al	;@16D62
	add	byte ptr [bx+si], al	;@16D64
	add	byte ptr [bx+si], al	;@16D66
	add	byte ptr [bx+si], al	;@16D68
	add	byte ptr [bx+si], al	;@16D6A
	add	byte ptr [bx+si], al	;@16D6C
	add	byte ptr [bx+si], al	;@16D6E
	add	byte ptr [bx+si], al	;@16D70
	add	byte ptr [bx+si], al	;@16D72
	add	byte ptr [bx+si], al	;@16D74
	add	byte ptr [bx+si], al	;@16D76
	add	byte ptr [bx+si], al	;@16D78
	add	byte ptr [bx+si], al	;@16D7A
	add	byte ptr [bx+si], al	;@16D7C
	add	byte ptr [bx+si], al	;@16D7E
	add	byte ptr [bx+si], al	;@16D80
	add	byte ptr [bx+si], al	;@16D82
	add	byte ptr [bx+si], al	;@16D84
	add	byte ptr [bx+si], al	;@16D86
	add	byte ptr [bx+si], al	;@16D88
	add	byte ptr [bx+si], al	;@16D8A
	add	byte ptr [bx+si], al	;@16D8C
	add	byte ptr [bx+si], al	;@16D8E
	add	byte ptr [bx+si], al	;@16D90
	add	byte ptr [bx+si], al	;@16D92
	add	byte ptr [bx+si], al	;@16D94
	add	byte ptr [bx+si], al	;@16D96
	add	byte ptr [bx+si], al	;@16D98
	add	byte ptr [bx+si], al	;@16D9A
	add	byte ptr [bx+si], al	;@16D9C
	add	byte ptr [bx+si], al	;@16D9E
	add	byte ptr [bx+si], al	;@16DA0
	add	byte ptr [bx+si], al	;@16DA2
	add	byte ptr [bx+si], al	;@16DA4
	add	byte ptr [bx+si], al	;@16DA6
	add	byte ptr [bx+si], al	;@16DA8
	add	byte ptr [bx+si], al	;@16DAA
	add	byte ptr [bx+si], al	;@16DAC
	add	byte ptr [bx+si], al	;@16DAE
	add	byte ptr [bx+si], al	;@16DB0
	add	byte ptr [bx+si], al	;@16DB2
	add	byte ptr [bx+si], al	;@16DB4
	add	byte ptr [bx+si], al	;@16DB6
	add	byte ptr [bx+si], al	;@16DB8
	add	byte ptr [bx+si], al	;@16DBA
	add	byte ptr [bx+si], al	;@16DBC
	add	byte ptr [bx+si], al	;@16DBE
	add	byte ptr [bx+si], al	;@16DC0
	add	byte ptr [bx+si], al	;@16DC2
	add	byte ptr [bx+si], al	;@16DC4
	add	byte ptr [bx+si], al	;@16DC6
	add	byte ptr [bx+si], al	;@16DC8
	add	byte ptr [bx+si], al	;@16DCA
	add	byte ptr [bx+si], al	;@16DCC
	add	byte ptr [bx+si], al	;@16DCE
	add	byte ptr [bx+si], al	;@16DD0
	add	byte ptr [bx+si], al	;@16DD2
	add	byte ptr [bx+si], al	;@16DD4
	add	byte ptr [bx+si], al	;@16DD6
	add	byte ptr [bx+si], al	;@16DD8
	add	byte ptr [bx+si], al	;@16DDA
	add	byte ptr [bx+si], al	;@16DDC
	add	byte ptr [bx+si], al	;@16DDE
	add	byte ptr [bx+si], al	;@16DE0
	add	byte ptr [bx+si], al	;@16DE2
	add	byte ptr [bx+si], al	;@16DE4
	add	byte ptr [bx+si], al	;@16DE6
	add	byte ptr [bx+si], al	;@16DE8
	add	byte ptr [bx+si], al	;@16DEA
	add	byte ptr [bx+si], al	;@16DEC
	add	byte ptr [bx+si], al	;@16DEE
	add	byte ptr [bx+si], al	;@16DF0
	add	byte ptr [bx+si], al	;@16DF2
	add	byte ptr [bx+si], al	;@16DF4
	add	byte ptr [bx+si], al	;@16DF6
	add	byte ptr [bx+si], al	;@16DF8
	add	byte ptr [bx+si], al	;@16DFA
	add	byte ptr [bx+si], al	;@16DFC
	add	byte ptr [bx+si], al	;@16DFE
	add	byte ptr [bx+si], al	;@16E00
	add	byte ptr [bx+si], al	;@16E02
	add	byte ptr [bx+si], al	;@16E04
	add	byte ptr [bx+si], al	;@16E06
	add	byte ptr [bx+si], al	;@16E08
	add	byte ptr [bx+si], al	;@16E0A
	add	byte ptr [bx+si], al	;@16E0C
	add	byte ptr [bx+si], al	;@16E0E
	add	byte ptr [bx+si], al	;@16E10
	add	byte ptr [bx+si], al	;@16E12
	add	byte ptr [bx+si], al	;@16E14
	add	byte ptr [bx+si], al	;@16E16
	add	byte ptr [bx+si], al	;@16E18
	add	byte ptr [bx+si], al	;@16E1A
	add	byte ptr [bx+si], al	;@16E1C
	add	byte ptr [bx+si], al	;@16E1E
	add	byte ptr [bx+si], al	;@16E20
	add	byte ptr [bx+si], al	;@16E22
	add	byte ptr [bx+si], al	;@16E24
	add	byte ptr [bx+si], al	;@16E26
	add	byte ptr [bx+si], al	;@16E28
	add	byte ptr [bx+si], al	;@16E2A
	add	byte ptr [bx+si], al	;@16E2C
	add	byte ptr [bx+si], al	;@16E2E
	add	byte ptr [bx+si], al	;@16E30
	add	byte ptr [bx+si], al	;@16E32
	add	byte ptr [bx+si], al	;@16E34
	add	byte ptr [bx+si], al	;@16E36
	add	byte ptr [bx+si], al	;@16E38
	add	byte ptr [bx+si], al	;@16E3A
	add	byte ptr [bx+si], al	;@16E3C
	add	byte ptr [bx+si], al	;@16E3E
	add	byte ptr [bx+si], al	;@16E40
	add	byte ptr [bx+si], al	;@16E42
	add	byte ptr [bx+si], al	;@16E44
	add	byte ptr [bx+si], al	;@16E46
	add	byte ptr [bx+si], al	;@16E48
	add	byte ptr [bx+si], al	;@16E4A
	add	byte ptr [bx+si], al	;@16E4C
	add	byte ptr [bx+si], al	;@16E4E
	add	byte ptr [bx+si], al	;@16E50
	add	byte ptr [bx+si], al	;@16E52
	add	byte ptr [bx+si], al	;@16E54
	add	byte ptr [bx+si], al	;@16E56
	add	byte ptr [bx+si], al	;@16E58
	add	byte ptr [bx+si], al	;@16E5A
	add	byte ptr [bx+si], al	;@16E5C
	add	byte ptr [bx+si], al	;@16E5E
	add	byte ptr [bx+si], al	;@16E60
	add	byte ptr [bx+si], al	;@16E62
	add	byte ptr [bx+si], al	;@16E64
	add	byte ptr [bx+si], al	;@16E66
	add	byte ptr [bx+si], al	;@16E68
	add	byte ptr [bx+si], al	;@16E6A
	add	byte ptr [bx+si], al	;@16E6C
	add	byte ptr [bx+si], al	;@16E6E
	add	byte ptr [bx+si], al	;@16E70
	add	byte ptr [bx+si], al	;@16E72
	add	byte ptr [bx+si], al	;@16E74
	add	byte ptr [bx+si], al	;@16E76
	add	byte ptr [bx+si], al	;@16E78
	add	byte ptr [bx+si], al	;@16E7A
	add	byte ptr [bx+si], al	;@16E7C
	add	byte ptr [bx+si], al	;@16E7E
	add	byte ptr [bx+si], al	;@16E80
	add	byte ptr [bx+si], al	;@16E82
	add	byte ptr [bx+si], al	;@16E84
	add	byte ptr [bx+si], al	;@16E86
	add	byte ptr [bx+si], al	;@16E88
	add	byte ptr [bx+si], al	;@16E8A
	add	byte ptr [bx+si], al	;@16E8C
	add	byte ptr [bx+si], al	;@16E8E
	add	byte ptr [bx+si], al	;@16E90
	add	byte ptr [bx+si], al	;@16E92
	add	byte ptr [bx+si], al	;@16E94
	add	byte ptr [bx+si], al	;@16E96
	add	byte ptr [bx+si], al	;@16E98
	add	byte ptr [bx+si], al	;@16E9A
	add	byte ptr [bx+si], al	;@16E9C
	add	byte ptr [bx+si], al	;@16E9E
	add	byte ptr [bx+si], al	;@16EA0
	add	byte ptr [bx+si], al	;@16EA2
	add	byte ptr [bx+si], al	;@16EA4
	add	byte ptr [bx+si], al	;@16EA6
	add	byte ptr [bx+si], al	;@16EA8
	add	byte ptr [bx+si], al	;@16EAA
	add	byte ptr [bx+si], al	;@16EAC
	add	byte ptr [bx+si], al	;@16EAE
	add	byte ptr [bx+si], al	;@16EB0
	add	byte ptr [bx+si], al	;@16EB2
	add	byte ptr [bx+si], al	;@16EB4
	add	byte ptr [bx+si], al	;@16EB6
	add	byte ptr [bx+si], al	;@16EB8
	add	byte ptr [bx+si], al	;@16EBA
	add	byte ptr [bx+si], al	;@16EBC
	add	byte ptr [bx+si], al	;@16EBE
	add	byte ptr [bx+si], al	;@16EC0
	add	byte ptr [bx+si], al	;@16EC2
	add	byte ptr [bx+si], al	;@16EC4
	add	byte ptr [bx+si], al	;@16EC6
	add	byte ptr [bx+si], al	;@16EC8
	add	byte ptr [bx+si], al	;@16ECA
	add	byte ptr [bx+si], al	;@16ECC
	add	byte ptr [bx+si], al	;@16ECE
	add	byte ptr [bx+si], al	;@16ED0
	add	byte ptr [bx+si], al	;@16ED2
	add	byte ptr [bx+si], al	;@16ED4
	add	byte ptr [bx+si], al	;@16ED6
	add	byte ptr [bx+si], al	;@16ED8
	add	byte ptr [bx+si], al	;@16EDA
	add	byte ptr [bx+si], al	;@16EDC
	add	byte ptr [bx+si], al	;@16EDE
	add	byte ptr [bx+si], al	;@16EE0
	add	byte ptr [bx+si], al	;@16EE2
	add	byte ptr [bx+si], al	;@16EE4
	add	byte ptr [bx+si], al	;@16EE6
	add	byte ptr [bx+si], al	;@16EE8
	add	byte ptr [bx+si], al	;@16EEA
	add	byte ptr [bx+si], al	;@16EEC
	add	byte ptr [bx+si], al	;@16EEE
	add	byte ptr [bx+si], al	;@16EF0
	add	byte ptr [bx+si], al	;@16EF2
	add	byte ptr [bx+si], al	;@16EF4
	add	byte ptr [bx+si], al	;@16EF6
	add	byte ptr [bx+si], al	;@16EF8
	add	byte ptr [bx+si], al	;@16EFA
	add	byte ptr [bx+si], al	;@16EFC
	add	byte ptr [bx+si], al	;@16EFE
	add	byte ptr [bx+si], al	;@16F00
	add	byte ptr [bx+si], al	;@16F02
	add	byte ptr [bx+si], al	;@16F04
	add	byte ptr [bx+si], al	;@16F06
	add	byte ptr [bx+si], al	;@16F08
	add	byte ptr [bx+si], al	;@16F0A
	add	byte ptr [bx+si], al	;@16F0C
	add	byte ptr [bx+si], al	;@16F0E
	add	byte ptr [bx+si], al	;@16F10
	add	byte ptr [bx+si], al	;@16F12
	add	byte ptr [bx+si], al	;@16F14
	add	byte ptr [bx+si], al	;@16F16
	add	byte ptr [bx+si], al	;@16F18
	add	byte ptr [bx+si], al	;@16F1A
	add	byte ptr [bx+si], al	;@16F1C
	add	byte ptr [bx+si], al	;@16F1E
	add	byte ptr [bx+si], al	;@16F20
	add	byte ptr [bx+si], al	;@16F22
	add	byte ptr [bx+si], al	;@16F24
	add	byte ptr [bx+si], al	;@16F26
	add	byte ptr [bx+si], al	;@16F28
	add	byte ptr [bx+si], al	;@16F2A
	add	byte ptr [bx+si], al	;@16F2C
	add	byte ptr [bx+si], al	;@16F2E
	add	byte ptr [bx+si], al	;@16F30
	add	byte ptr [bx+si], al	;@16F32
	add	byte ptr [bx+si], al	;@16F34
	add	byte ptr [bx+si], al	;@16F36
	add	byte ptr [bx+si], al	;@16F38
	add	byte ptr [bx+si], al	;@16F3A
	add	byte ptr [bx+si], al	;@16F3C
	add	byte ptr [bx+si], al	;@16F3E
	add	byte ptr [bx+si], al	;@16F40
	add	byte ptr [bx+si], al	;@16F42
	add	byte ptr [bx+si], al	;@16F44
	add	byte ptr [bx+si], al	;@16F46
	add	byte ptr [bx+si], al	;@16F48
	add	byte ptr [bx+si], al	;@16F4A
	add	byte ptr [bx+si], al	;@16F4C
	add	byte ptr [bx+si], al	;@16F4E
	add	byte ptr [bx+si], al	;@16F50
	add	byte ptr [bx+si], al	;@16F52
	add	byte ptr [bx+si], al	;@16F54
	add	byte ptr [bx+si], al	;@16F56
	add	byte ptr [bx+si], al	;@16F58
	add	byte ptr [bx+si], al	;@16F5A
	add	byte ptr [bx+si], al	;@16F5C
	add	byte ptr [bx+si], al	;@16F5E
	add	byte ptr [bx+si], al	;@16F60
	add	byte ptr [bx+si], al	;@16F62
	add	byte ptr [bx+si], al	;@16F64
	add	byte ptr [bx+si], al	;@16F66
	add	byte ptr [bx+si], al	;@16F68
	add	byte ptr [bx+si], al	;@16F6A
	add	byte ptr [bx+si], al	;@16F6C
	add	byte ptr [bx+si], al	;@16F6E
	add	byte ptr [bx+si], al	;@16F70
	add	byte ptr [bx+si], al	;@16F72
	add	byte ptr [bx+si], al	;@16F74
	add	byte ptr [bx+si], al	;@16F76
	add	byte ptr [bx+si], al	;@16F78
	add	byte ptr [bx+si], al	;@16F7A
	add	byte ptr [bx+si], al	;@16F7C
	add	byte ptr [bx+si], al	;@16F7E
	add	byte ptr [bx+si], al	;@16F80
	add	byte ptr [bx+si], al	;@16F82
	add	byte ptr [bx+si], al	;@16F84
	add	byte ptr [bx+si], al	;@16F86
	add	byte ptr [bx+si], al	;@16F88
	add	byte ptr [bx+si], al	;@16F8A
	add	byte ptr [bx+si], al	;@16F8C
	add	byte ptr [bx+si], al	;@16F8E
	add	byte ptr [bx+si], al	;@16F90
	add	byte ptr [bx+si], al	;@16F92
	add	byte ptr [bx+si], al	;@16F94
	add	byte ptr [bx+si], al	;@16F96
	add	byte ptr [bx+si], al	;@16F98
	add	byte ptr [bx+si], al	;@16F9A
	add	byte ptr [bx+si], al	;@16F9C
	add	byte ptr [bx+si], al	;@16F9E
	add	byte ptr [bx+si], al	;@16FA0
	add	byte ptr [bx+si], al	;@16FA2
	add	byte ptr [bx+si], al	;@16FA4
	add	byte ptr [bx+si], al	;@16FA6
	add	byte ptr [bx+si], al	;@16FA8
	add	byte ptr [bx+si], al	;@16FAA
	add	byte ptr [bx+si], al	;@16FAC
	add	byte ptr [bx+si], al	;@16FAE
	add	byte ptr [bx+si], al	;@16FB0
	add	byte ptr [bx+si], al	;@16FB2
	add	byte ptr [bx+si], al	;@16FB4
	add	byte ptr [bx+si], al	;@16FB6
	add	byte ptr [bx+si], al	;@16FB8
	add	byte ptr [bx+si], al	;@16FBA
	add	byte ptr [bx+si], al	;@16FBC
	add	byte ptr [bx+si], al	;@16FBE
	add	byte ptr [bx+si], al	;@16FC0
	add	byte ptr [bx+si], al	;@16FC2
	add	byte ptr [bx+si], al	;@16FC4
	add	byte ptr [bx+si], al	;@16FC6
	add	byte ptr [bx+si], al	;@16FC8
	add	byte ptr [bx+si], al	;@16FCA
	add	byte ptr [bx+si], al	;@16FCC
	add	byte ptr [bx+si], al	;@16FCE
	add	byte ptr [bx+si], al	;@16FD0
	add	byte ptr [bx+si], al	;@16FD2
	add	byte ptr [bx+si], al	;@16FD4
	add	byte ptr [bx+si], al	;@16FD6
	add	byte ptr [bx+si], al	;@16FD8
	add	byte ptr [bx+si], al	;@16FDA
	add	byte ptr [bx+si], al	;@16FDC
	add	byte ptr [bx+si], al	;@16FDE
	add	byte ptr [bx+si], al	;@16FE0
	add	byte ptr [bx+si], al	;@16FE2
	add	byte ptr [bx+si], al	;@16FE4
	add	byte ptr [bx+si], al	;@16FE6
	add	byte ptr [bx+si], al	;@16FE8
	add	byte ptr [bx+si], al	;@16FEA
	add	byte ptr [bx+si], al	;@16FEC
	add	byte ptr [bx+si], al	;@16FEE
	add	byte ptr [bx+si], al	;@16FF0
	add	byte ptr [bx+si], al	;@16FF2
	add	byte ptr [bx+si], al	;@16FF4
	add	byte ptr [bx+si], al	;@16FF6
	add	byte ptr [bx+si], al	;@16FF8
	add	byte ptr [bx+si], al	;@16FFA
	add	byte ptr [bx+si], al	;@16FFC
	add	byte ptr [bx+si], al	;@16FFE
	add	byte ptr [bx+si], al	;@17000
	add	byte ptr [bx+si], al	;@17002
	add	byte ptr [bx+si], al	;@17004
	add	byte ptr [bx+si], al	;@17006
	add	byte ptr [bx+si], al	;@17008
	add	byte ptr [bx+si], al	;@1700A
	add	byte ptr [bx+si], al	;@1700C
	add	byte ptr [bx+si], al	;@1700E
	add	byte ptr [bx+si], al	;@17010
	add	byte ptr [bx+si], al	;@17012
	add	byte ptr [bx+si], al	;@17014
	add	byte ptr [bx+si], al	;@17016
	add	byte ptr [bx+si], al	;@17018
	add	byte ptr [bx+si], al	;@1701A
	add	byte ptr [bx+si], al	;@1701C
	add	byte ptr [bx+si], al	;@1701E
	add	byte ptr [bx+si], al	;@17020
	add	byte ptr [bx+si], al	;@17022
	add	byte ptr [bx+si], al	;@17024
	add	byte ptr [bx+si], al	;@17026
	add	byte ptr [bx+si], al	;@17028
	add	byte ptr [bx+si], al	;@1702A
	add	byte ptr [bx+si], al	;@1702C
	add	byte ptr [bx+si], al	;@1702E
	add	byte ptr [bx+si], al	;@17030
	add	byte ptr [bx+si], al	;@17032
	add	byte ptr [bx+si], al	;@17034
	add	byte ptr [bx+si], al	;@17036
	add	byte ptr [bx+si], al	;@17038
	add	byte ptr [bx+si], al	;@1703A
	add	byte ptr [bx+si], al	;@1703C
	add	byte ptr [bx+si], al	;@1703E
	add	byte ptr [bx+si], al	;@17040
	add	byte ptr [bx+si], al	;@17042
	add	byte ptr [bx+si], al	;@17044
	add	byte ptr [bx+si], al	;@17046
	add	byte ptr [bx+si], al	;@17048
	add	byte ptr [bx+si], al	;@1704A
	add	byte ptr [bx+si], al	;@1704C
	add	byte ptr [bx+si], al	;@1704E
	add	byte ptr [bx+si], al	;@17050
	add	byte ptr [bx+si], al	;@17052
	add	byte ptr [bx+si], al	;@17054
	add	byte ptr [bx+si], al	;@17056
	add	byte ptr [bx+si], al	;@17058
	add	byte ptr [bx+si], al	;@1705A
	add	byte ptr [bx+si], al	;@1705C
	add	byte ptr [bx+si], al	;@1705E
	add	byte ptr [bx+si], al	;@17060
	add	byte ptr [bx+si], al	;@17062
	add	byte ptr [bx+si], al	;@17064
	add	byte ptr [bx+si], al	;@17066
	add	byte ptr [bx+si], al	;@17068
	add	byte ptr [bx+si], al	;@1706A
	add	byte ptr [bx+si], al	;@1706C
	add	byte ptr [bx+si], al	;@1706E
	add	byte ptr [bx+si], al	;@17070
	add	byte ptr [bx+si], al	;@17072
	add	byte ptr [bx+si], al	;@17074
	add	byte ptr [bx+si], al	;@17076
	add	byte ptr [bx+si], al	;@17078
	add	byte ptr [bx+si], al	;@1707A
	add	byte ptr [bx+si], al	;@1707C
	add	byte ptr [bx+si], al	;@1707E
	add	byte ptr [bx+si], al	;@17080
	add	byte ptr [bx+si], al	;@17082
	add	byte ptr [bx+si], al	;@17084
	add	byte ptr [bx+si], al	;@17086
	add	byte ptr [bx+si], al	;@17088
	add	byte ptr [bx+si], al	;@1708A
	add	byte ptr [bx+si], al	;@1708C
	add	byte ptr [bx+si], al	;@1708E
	add	byte ptr [bx+si], al	;@17090
	add	byte ptr [bx+si], al	;@17092
	add	byte ptr [bx+si], al	;@17094
	add	byte ptr [bx+si], al	;@17096
	add	byte ptr [bx+si], al	;@17098
	add	byte ptr [bx+si], al	;@1709A
	add	byte ptr [bx+si], al	;@1709C
	add	byte ptr [bx+si], al	;@1709E
	add	byte ptr [bx+si], al	;@170A0
	add	byte ptr [bx+si], al	;@170A2
	add	byte ptr [bx+si], al	;@170A4
	add	byte ptr [bx+si], al	;@170A6
	add	byte ptr [bx+si], al	;@170A8
	add	byte ptr [bx+si], al	;@170AA
	add	byte ptr [bx+si], al	;@170AC
	add	byte ptr [bx+si], al	;@170AE
	add	byte ptr [bx+si], al	;@170B0
	add	byte ptr [bx+si], al	;@170B2
	add	byte ptr [bx+si], al	;@170B4
	add	byte ptr [bx+si], al	;@170B6
	add	byte ptr [bx+si], al	;@170B8
	add	byte ptr [bx+si], al	;@170BA
	add	byte ptr [bx+si], al	;@170BC
	add	byte ptr [bx+si], al	;@170BE
	add	byte ptr [bx+si], al	;@170C0
	add	byte ptr [bx+si], al	;@170C2
	add	byte ptr [bx+si], al	;@170C4
	add	byte ptr [bx+si], al	;@170C6
	add	byte ptr [bx+si], al	;@170C8
	add	byte ptr [bx+si], al	;@170CA
	add	byte ptr [bx+si], al	;@170CC
	add	byte ptr [bx+si], al	;@170CE
	add	byte ptr [bx+si], al	;@170D0
	add	byte ptr [bx+si], al	;@170D2
	add	byte ptr [bx+si], al	;@170D4
	add	byte ptr [bx+si], al	;@170D6
	add	byte ptr [bx+si], al	;@170D8
	add	byte ptr [bx+si], al	;@170DA
	add	byte ptr [bx+si], al	;@170DC
	add	byte ptr [bx+si], al	;@170DE
	add	byte ptr [bx+si], al	;@170E0
	add	byte ptr [bx+si], al	;@170E2
	add	byte ptr [bx+si], al	;@170E4
	add	byte ptr [bx+si], al	;@170E6
	add	byte ptr [bx+si], al	;@170E8
	add	byte ptr [bx+si], al	;@170EA
	add	byte ptr [bx+si], al	;@170EC
	add	byte ptr [bx+si], al	;@170EE
Y13F40	ends

Y170F0	segment para public 'CODE'
	assume	cs:Y170F0
	db	10h dup (0)	;@170F0
Y170F0	ends

Y17100	segment para public 'CODE'
	assume	cs:Y17100
	db	8A7h dup (0)	;@17100
L179A7:	add	byte ptr [bx+si], al	;@179A7
	add	byte ptr [bx+si], al	;@179A9
	add	byte ptr [bx+si], al	;@179AB
	add	byte ptr [bx+si], al	;@179AD
	add	byte ptr [bx+si], al	;@179AF
	add	byte ptr [bx+si], al	;@179B1
	add	byte ptr [bx+si], al	;@179B3
	add	byte ptr [bx+si], al	;@179B5
	add	byte ptr [bx+si], al	;@179B7
	add	byte ptr [bx+si], al	;@179B9
	add	byte ptr [bx+si], al	;@179BB
	add	byte ptr [bx+si], al	;@179BD
	add	byte ptr [bx+si], al	;@179BF
	add	byte ptr [bx+si], al	;@179C1
	add	byte ptr [bx+si], al	;@179C3
	add	byte ptr [bx+si], al	;@179C5
	add	byte ptr [bx+si], al	;@179C7
	add	byte ptr [bx+si], al	;@179C9
	add	byte ptr [bx+si], al	;@179CB
	add	byte ptr [bx+si], al	;@179CD
	add	byte ptr [bx+si], al	;@179CF
	add	byte ptr [bx+si], al	;@179D1
	add	byte ptr [bx+si], al	;@179D3
	add	byte ptr [bx+si], al	;@179D5
	add	byte ptr [bx+si], al	;@179D7
	add	byte ptr [bx+si], al	;@179D9
	add	byte ptr [bx+si], al	;@179DB
	add	byte ptr [bx+si], al	;@179DD
	add	byte ptr [bx+si], al	;@179DF
	add	byte ptr [bx+si], al	;@179E1
	add	byte ptr [bx+si], al	;@179E3
	add	byte ptr [bx+si], al	;@179E5
	add	byte ptr [bx+si], al	;@179E7
L179E9:	add	byte ptr [bx+si], al	;@179E9
	add	byte ptr [bx+si], al	;@179EB
	add	byte ptr [bx+si], al	;@179ED
	add	byte ptr [bx+si], al	;@179EF
	add	byte ptr [bx+si], al	;@179F1
	add	byte ptr [bx+si], al	;@179F3
	add	byte ptr [bx+si], al	;@179F5
	add	byte ptr [bx+si], al	;@179F7
	add	byte ptr [bx+si], al	;@179F9
	add	byte ptr [bx+si], al	;@179FB
	add	byte ptr [bx+si], al	;@179FD
	add	byte ptr [bx+si], al	;@179FF
	add	byte ptr [bx+si], al	;@17A01
	add	byte ptr [bx+si], al	;@17A03
	add	byte ptr [bx+si], al	;@17A05
	add	byte ptr [bx+si], al	;@17A07
	add	byte ptr [bx+si], al	;@17A09
	add	byte ptr [bx+si], al	;@17A0B
	add	byte ptr [bx+si], al	;@17A0D
	add	byte ptr [bx+si], al	;@17A0F
	add	byte ptr [bx+si], al	;@17A11
	add	byte ptr [bx+si], al	;@17A13
	add	byte ptr [bx+si], al	;@17A15
	add	byte ptr [bx+si], al	;@17A17
	add	byte ptr [bx+si], al	;@17A19
	add	byte ptr [bx+si], al	;@17A1B
	add	byte ptr [bx+si], al	;@17A1D
	add	byte ptr [bx+si], al	;@17A1F
	add	byte ptr [bx+si], al	;@17A21
	add	byte ptr [bx+si], al	;@17A23
	add	byte ptr [bx+si], al	;@17A25
	add	byte ptr [bx+si], al	;@17A27
	add	byte ptr [bx+si], al	;@17A29
	add	byte ptr [bx+si], al	;@17A2B
	add	byte ptr [bx+si], al	;@17A2D
	add	byte ptr [bx+si], al	;@17A2F
	add	byte ptr [bx+si], al	;@17A31
	add	byte ptr [bx+si], al	;@17A33
	add	byte ptr [bx+si], al	;@17A35
	add	byte ptr [bx+si], al	;@17A37
	add	byte ptr [bx+si], al	;@17A39
	add	byte ptr [bx+si], al	;@17A3B
	add	byte ptr [bx+si], al	;@17A3D
	add	byte ptr [bx+si], al	;@17A3F
	add	byte ptr [bx+si], al	;@17A41
	add	byte ptr [bx+si], al	;@17A43
	add	byte ptr [bx+si], al	;@17A45
	add	byte ptr [bx+si], al	;@17A47
	add	byte ptr [bx+si], al	;@17A49
	add	byte ptr [bx+si], al	;@17A4B
	add	byte ptr [bx+si], al	;@17A4D
	add	byte ptr [bx+si], al	;@17A4F
	add	byte ptr [bx+si], al	;@17A51
	add	byte ptr [bx+si], al	;@17A53
	add	byte ptr [bx+si], al	;@17A55
	add	byte ptr [bx+si], al	;@17A57
	add	byte ptr [bx+si], al	;@17A59
	add	byte ptr [bx+si], al	;@17A5B
	add	byte ptr [bx+si], al	;@17A5D
	add	byte ptr [bx+si], al	;@17A5F
	add	byte ptr [bx+si], al	;@17A61
	add	byte ptr [bx+si], al	;@17A63
	add	byte ptr [bx+si], al	;@17A65
	add	byte ptr [bx+si], al	;@17A67
	add	byte ptr [bx+si], al	;@17A69
	add	byte ptr [bx+si], al	;@17A6B
	add	byte ptr [bx+si], al	;@17A6D
	add	byte ptr [bx+si], al	;@17A6F
	add	byte ptr [bx+si], al	;@17A71
	add	byte ptr [bx+si], al	;@17A73
	add	byte ptr [bx+si], al	;@17A75
	add	byte ptr [bx+si], al	;@17A77
	add	byte ptr [bx+si], al	;@17A79
	add	byte ptr [bx+si], al	;@17A7B
	add	byte ptr [bx+si], al	;@17A7D
	add	byte ptr [bx+si], al	;@17A7F
	add	byte ptr [bx+si], al	;@17A81
	add	byte ptr [bx+si], al	;@17A83
	add	byte ptr [bx+si], al	;@17A85
	add	byte ptr [bx+si], al	;@17A87
	add	byte ptr [bx+si], al	;@17A89
	add	byte ptr [bx+si], al	;@17A8B
	add	byte ptr [bx+si], al	;@17A8D
	add	byte ptr [bx+si], al	;@17A8F
	add	byte ptr [bx+si], al	;@17A91
	add	byte ptr [bx+si], al	;@17A93
	add	byte ptr [bx+si], al	;@17A95
	add	byte ptr [bx+si], al	;@17A97
	add	byte ptr [bx+si], al	;@17A99
	add	byte ptr [bx+si], al	;@17A9B
	add	byte ptr [bx+si], al	;@17A9D
	add	byte ptr [bx+si], al	;@17A9F
	add	byte ptr [bx+si], al	;@17AA1
	add	byte ptr [bx+si], al	;@17AA3
	add	byte ptr [bx+si], al	;@17AA5
	add	byte ptr [bx+si], al	;@17AA7
	add	byte ptr [bx+si], al	;@17AA9
	add	byte ptr [bx+si], al	;@17AAB
	add	byte ptr [bx+si], al	;@17AAD
	add	byte ptr [bx+si], al	;@17AAF
	add	byte ptr [bx+si], al	;@17AB1
	add	byte ptr [bx+si], al	;@17AB3
	add	byte ptr [bx+si], al	;@17AB5
	add	byte ptr [bx+si], al	;@17AB7
	add	byte ptr [bx+si], al	;@17AB9
	add	byte ptr [bx+si], al	;@17ABB
	add	byte ptr [bx+si], al	;@17ABD
	add	byte ptr [bx+si], al	;@17ABF
	add	byte ptr [bx+si], al	;@17AC1
	add	byte ptr [bx+si], al	;@17AC3
	add	byte ptr [bx+si], al	;@17AC5
	add	byte ptr [bx+si], al	;@17AC7
	add	byte ptr [bx+si], al	;@17AC9
	add	byte ptr [bx+si], al	;@17ACB
	add	byte ptr [bx+si], al	;@17ACD
	add	byte ptr [bx+si], al	;@17ACF
	add	byte ptr [bx+si], al	;@17AD1
	add	byte ptr [bx+si], al	;@17AD3
	add	byte ptr [bx+si], al	;@17AD5
	add	byte ptr [bx+si], al	;@17AD7
	add	byte ptr [bx+si], al	;@17AD9
	add	byte ptr [bx+si], al	;@17ADB
	add	byte ptr [bx+si], al	;@17ADD
	add	byte ptr [bx+si], al	;@17ADF
	add	byte ptr [bx+si], al	;@17AE1
	add	byte ptr [bx+si], al	;@17AE3
	add	byte ptr [bx+si], al	;@17AE5
	add	byte ptr [bx+si], al	;@17AE7
	add	byte ptr [bx+si], al	;@17AE9
	add	byte ptr [bx+si], al	;@17AEB
	add	byte ptr [bx+si], al	;@17AED
	add	byte ptr [bx+si], al	;@17AEF
	add	byte ptr [bx+si], al	;@17AF1
	add	byte ptr [bx+si], al	;@17AF3
	add	byte ptr [bx+si], al	;@17AF5
	add	byte ptr [bx+si], al	;@17AF7
	add	byte ptr [bx+si], al	;@17AF9
	add	byte ptr [bx+si], al	;@17AFB
	add	byte ptr [bx+si], al	;@17AFD
	add	byte ptr [bx+si], al	;@17AFF
	add	byte ptr [bx+si], al	;@17B01
	add	byte ptr [bx+si], al	;@17B03
	add	byte ptr [bx+si], al	;@17B05
	add	byte ptr [bx+si], al	;@17B07
	add	byte ptr [bx+si], al	;@17B09
	add	byte ptr [bx+si], al	;@17B0B
	add	byte ptr [bx+si], al	;@17B0D
	add	byte ptr [bx+si], al	;@17B0F
	add	byte ptr [bx+si], al	;@17B11
	add	byte ptr [bx+si], al	;@17B13
	add	byte ptr [bx+si], al	;@17B15
	add	byte ptr [bx+si], al	;@17B17
	add	byte ptr [bx+si], al	;@17B19
	add	byte ptr [bx+si], al	;@17B1B
	add	byte ptr [bx+si], al	;@17B1D
	add	byte ptr [bx+si], al	;@17B1F
	add	byte ptr [bx+si], al	;@17B21
	add	byte ptr [bx+si], al	;@17B23
	add	byte ptr [bx+si], al	;@17B25
	add	byte ptr [bx+si], al	;@17B27
	add	byte ptr [bx+si], al	;@17B29
	add	byte ptr [bx+si], al	;@17B2B
	add	byte ptr [bx+si], al	;@17B2D
	add	byte ptr [bx+si], al	;@17B2F
	add	byte ptr [bx+si], al	;@17B31
	add	byte ptr [bx+si], al	;@17B33
	add	byte ptr [bx+si], al	;@17B35
	add	byte ptr [bx+si], al	;@17B37
	add	byte ptr [bx+si], al	;@17B39
	add	byte ptr [bx+si], al	;@17B3B
	add	byte ptr [bx+si], al	;@17B3D
	add	byte ptr [bx+si], al	;@17B3F
	add	byte ptr [bx+si], al	;@17B41
	add	byte ptr [bx+si], al	;@17B43
	add	byte ptr [bx+si], al	;@17B45
	add	byte ptr [bx+si], al	;@17B47
	add	byte ptr [bx+si], al	;@17B49
	add	byte ptr [bx+si], al	;@17B4B
	add	byte ptr [bx+si], al	;@17B4D
	add	byte ptr [bx+si], al	;@17B4F
	add	byte ptr [bx+si], al	;@17B51
	add	byte ptr [bx+si], al	;@17B53
	add	byte ptr [bx+si], al	;@17B55
	add	byte ptr [bx+si], al	;@17B57
	add	byte ptr [bx+si], al	;@17B59
	add	byte ptr [bx+si], al	;@17B5B
	add	byte ptr [bx+si], al	;@17B5D
	add	byte ptr [bx+si], al	;@17B5F
	add	byte ptr [bx+si], al	;@17B61
	add	byte ptr [bx+si], al	;@17B63
	add	byte ptr [bx+si], al	;@17B65
	add	byte ptr [bx+si], al	;@17B67
	add	byte ptr [bx+si], al	;@17B69
	add	byte ptr [bx+si], al	;@17B6B
	add	byte ptr [bx+si], al	;@17B6D
	add	byte ptr [bx+si], al	;@17B6F
	add	byte ptr [bx+si], al	;@17B71
	add	byte ptr [bx+si], al	;@17B73
	add	byte ptr [bx+si], al	;@17B75
	add	byte ptr [bx+si], al	;@17B77
	add	byte ptr [bx+si], al	;@17B79
	add	byte ptr [bx+si], al	;@17B7B
	add	byte ptr [bx+si], al	;@17B7D
	add	byte ptr [bx+si], al	;@17B7F
	add	byte ptr [bx+si], al	;@17B81
	add	byte ptr [bx+si], al	;@17B83
	add	byte ptr [bx+si], al	;@17B85
	add	byte ptr [bx+si], al	;@17B87
	add	byte ptr [bx+si], al	;@17B89
	add	byte ptr [bx+si], al	;@17B8B
	add	byte ptr [bx+si], al	;@17B8D
	add	byte ptr [bx+si], al	;@17B8F
	add	byte ptr [bx+si], al	;@17B91
	add	byte ptr [bx+si], al	;@17B93
	add	byte ptr [bx+si], al	;@17B95
	add	byte ptr [bx+si], al	;@17B97
	add	byte ptr [bx+si], al	;@17B99
	add	byte ptr [bx+si], al	;@17B9B
	add	byte ptr [bx+si], al	;@17B9D
	add	byte ptr [bx+si], al	;@17B9F
	add	byte ptr [bx+si], al	;@17BA1
	add	byte ptr [bx+si], al	;@17BA3
	add	byte ptr [bx+si], al	;@17BA5
	add	byte ptr [bx+si], al	;@17BA7
	add	byte ptr [bx+si], al	;@17BA9
	add	byte ptr [bx+si], al	;@17BAB
	add	byte ptr [bx+si], al	;@17BAD
	add	byte ptr [bx+si], al	;@17BAF
	add	byte ptr [bx+si], al	;@17BB1
	add	byte ptr [bx+si], al	;@17BB3
	add	byte ptr [bx+si], al	;@17BB5
	add	byte ptr [bx+si], al	;@17BB7
	add	byte ptr [bx+si], al	;@17BB9
	add	byte ptr [bx+si], al	;@17BBB
	add	byte ptr [bx+si], al	;@17BBD
	add	byte ptr [bx+si], al	;@17BBF
	add	byte ptr [bx+si], al	;@17BC1
	add	byte ptr [bx+si], al	;@17BC3
	add	byte ptr [bx+si], al	;@17BC5
	add	byte ptr [bx+si], al	;@17BC7
	add	byte ptr [bx+si], al	;@17BC9
	add	byte ptr [bx+si], al	;@17BCB
	add	byte ptr [bx+si], al	;@17BCD
	add	byte ptr [bx+si], al	;@17BCF
	add	byte ptr [bx+si], al	;@17BD1
	add	byte ptr [bx+si], al	;@17BD3
	add	byte ptr [bx+si], al	;@17BD5
	add	byte ptr [bx+si], al	;@17BD7
	add	byte ptr [bx+si], al	;@17BD9
	add	byte ptr [bx+si], al	;@17BDB
	add	byte ptr [bx+si], al	;@17BDD
	add	byte ptr [bx+si], al	;@17BDF
	add	byte ptr [bx+si], al	;@17BE1
	add	byte ptr [bx+si], al	;@17BE3
	add	byte ptr [bx+si], al	;@17BE5
	add	byte ptr [bx+si], al	;@17BE7
	add	byte ptr [bx+si], al	;@17BE9
	add	byte ptr [bx+si], al	;@17BEB
	add	byte ptr [bx+si], al	;@17BED
	add	byte ptr [bx+si], al	;@17BEF
	add	byte ptr [bx+si], al	;@17BF1
	add	byte ptr [bx+si], al	;@17BF3
	add	byte ptr [bx+si], al	;@17BF5
	add	byte ptr [bx+si], al	;@17BF7
	add	byte ptr [bx+si], al	;@17BF9
	add	byte ptr [bx+si], al	;@17BFB
	add	byte ptr [bx+si], al	;@17BFD
	add	byte ptr [bx+si], al	;@17BFF
	add	byte ptr [bx+si], al	;@17C01
	add	byte ptr [bx+si], al	;@17C03
	add	byte ptr [bx+si], al	;@17C05
	add	byte ptr [bx+si], al	;@17C07
	add	byte ptr [bx+si], al	;@17C09
	add	byte ptr [bx+si], al	;@17C0B
	add	byte ptr [bx+si], al	;@17C0D
	add	byte ptr [bx+si], al	;@17C0F
	add	byte ptr [bx+si], al	;@17C11
	add	byte ptr [bx+si], al	;@17C13
	add	byte ptr [bx+si], al	;@17C15
	add	byte ptr [bx+si], al	;@17C17
	add	byte ptr [bx+si], al	;@17C19
	add	byte ptr [bx+si], al	;@17C1B
	add	byte ptr [bx+si], al	;@17C1D
	add	byte ptr [bx+si], al	;@17C1F
	add	byte ptr [bx+si], al	;@17C21
	add	byte ptr [bx+si], al	;@17C23
	add	byte ptr [bx+si], al	;@17C25
	add	byte ptr [bx+si], al	;@17C27
	add	byte ptr [bx+si], al	;@17C29
	add	byte ptr [bx+si], al	;@17C2B
	add	byte ptr [bx+si], al	;@17C2D
	add	byte ptr [bx+si], al	;@17C2F
	add	byte ptr [bx+si], al	;@17C31
	add	byte ptr [bx+si], al	;@17C33
	add	byte ptr [bx+si], al	;@17C35
	add	byte ptr [bx+si], al	;@17C37
	add	byte ptr [bx+si], al	;@17C39
	add	byte ptr [bx+si], al	;@17C3B
	add	byte ptr [bx+si], al	;@17C3D
	add	byte ptr [bx+si], al	;@17C3F
	add	byte ptr [bx+si], al	;@17C41
	add	byte ptr [bx+si], al	;@17C43
	add	byte ptr [bx+si], al	;@17C45
	add	byte ptr [bx+si], al	;@17C47
	add	byte ptr [bx+si], al	;@17C49
	add	byte ptr [bx+si], al	;@17C4B
	add	byte ptr [bx+si], al	;@17C4D
	add	byte ptr [bx+si], al	;@17C4F
	add	byte ptr [bx+si], al	;@17C51
	add	byte ptr [bx+si], al	;@17C53
	add	byte ptr [bx+si], al	;@17C55
	add	byte ptr [bx+si], al	;@17C57
	add	byte ptr [bx+si], al	;@17C59
	add	byte ptr [bx+si], al	;@17C5B
	add	byte ptr [bx+si], al	;@17C5D
	add	byte ptr [bx+si], al	;@17C5F
	add	byte ptr [bx+si], al	;@17C61
	add	byte ptr [bx+si], al	;@17C63
	add	byte ptr [bx+si], al	;@17C65
	add	byte ptr [bx+si], al	;@17C67
	add	byte ptr [bx+si], al	;@17C69
	add	byte ptr [bx+si], al	;@17C6B
	add	byte ptr [bx+si], al	;@17C6D
	add	byte ptr [bx+si], al	;@17C6F
	add	byte ptr [bx+si], al	;@17C71
	add	byte ptr [bx+si], al	;@17C73
	add	byte ptr [bx+si], al	;@17C75
	add	byte ptr [bx+si], al	;@17C77
	add	byte ptr [bx+si], al	;@17C79
	add	byte ptr [bx+si], al	;@17C7B
	add	byte ptr [bx+si], al	;@17C7D
	add	byte ptr [bx+si], al	;@17C7F
	add	byte ptr [bx+si], al	;@17C81
	add	byte ptr [bx+si], al	;@17C83
	add	byte ptr [bx+si], al	;@17C85
	add	byte ptr [bx+si], al	;@17C87
	add	byte ptr [bx+si], al	;@17C89
	add	byte ptr [bx+si], al	;@17C8B
	add	byte ptr [bx+si], al	;@17C8D
	add	byte ptr [bx+si], al	;@17C8F
	add	byte ptr [bx+si], al	;@17C91
	add	byte ptr [bx+si], al	;@17C93
	add	byte ptr [bx+si], al	;@17C95
	add	byte ptr [bx+si], al	;@17C97
	add	byte ptr [bx+si], al	;@17C99
	add	byte ptr [bx+si], al	;@17C9B
	add	byte ptr [bx+si], al	;@17C9D
	add	byte ptr [bx+si], al	;@17C9F
	add	byte ptr [bx+si], al	;@17CA1
	add	byte ptr [bx+si], al	;@17CA3
	add	byte ptr [bx+si], al	;@17CA5
	add	byte ptr [bx+si], al	;@17CA7
	add	byte ptr [bx+si], al	;@17CA9
	add	byte ptr [bx+si], al	;@17CAB
	add	byte ptr [bx+si], al	;@17CAD
	add	byte ptr [bx+si], al	;@17CAF
	add	byte ptr [bx+si], al	;@17CB1
	add	byte ptr [bx+si], al	;@17CB3
	add	byte ptr [bx+si], al	;@17CB5
	add	byte ptr [bx+si], al	;@17CB7
	add	byte ptr [bx+si], al	;@17CB9
	add	byte ptr [bx+si], al	;@17CBB
	add	byte ptr [bx+si], al	;@17CBD
	add	byte ptr [bx+si], al	;@17CBF
	add	byte ptr [bx+si], al	;@17CC1
	add	byte ptr [bx+si], al	;@17CC3
	add	byte ptr [bx+si], al	;@17CC5
	add	byte ptr [bx+si], al	;@17CC7
	add	byte ptr [bx+si], al	;@17CC9
	add	byte ptr [bx+si], al	;@17CCB
	add	byte ptr [bx+si], al	;@17CCD
	add	byte ptr [bx+si], al	;@17CCF
	add	byte ptr [bx+si], al	;@17CD1
	add	byte ptr [bx+si], al	;@17CD3
	add	byte ptr [bx+si], al	;@17CD5
	add	byte ptr [bx+si], al	;@17CD7
	add	byte ptr [bx+si], al	;@17CD9
	add	byte ptr [bx+si], al	;@17CDB
	add	byte ptr [bx+si], al	;@17CDD
	add	byte ptr [bx+si], al	;@17CDF
	add	byte ptr [bx+si], al	;@17CE1
	add	byte ptr [bx+si], al	;@17CE3
	add	byte ptr [bx+si], al	;@17CE5
	add	byte ptr [bx+si], al	;@17CE7
	add	byte ptr [bx+si], al	;@17CE9
	add	byte ptr [bx+si], al	;@17CEB
	add	byte ptr [bx+si], al	;@17CED
	add	byte ptr [bx+si], al	;@17CEF
	add	byte ptr [bx+si], al	;@17CF1
	add	byte ptr [bx+si], al	;@17CF3
	add	byte ptr [bx+si], al	;@17CF5
	add	byte ptr [bx+si], al	;@17CF7
	add	byte ptr [bx+si], al	;@17CF9
	add	byte ptr [bx+si], al	;@17CFB
	add	byte ptr [bx+si], al	;@17CFD
	add	byte ptr [bx+si], al	;@17CFF
	add	byte ptr [bx+si], al	;@17D01
	add	byte ptr [bx+si], al	;@17D03
	add	byte ptr [bx+si], al	;@17D05
	add	byte ptr [bx+si], al	;@17D07
	add	byte ptr [bx+si], al	;@17D09
	add	byte ptr [bx+si], al	;@17D0B
	add	byte ptr [bx+si], al	;@17D0D
	add	byte ptr [bx+si], al	;@17D0F
	add	byte ptr [bx+si], al	;@17D11
	add	byte ptr [bx+si], al	;@17D13
	add	byte ptr [bx+si], al	;@17D15
	add	byte ptr [bx+si], al	;@17D17
	add	byte ptr [bx+si], al	;@17D19
	add	byte ptr [bx+si], al	;@17D1B
	add	byte ptr [bx+si], al	;@17D1D
	add	byte ptr [bx+si], al	;@17D1F
	add	byte ptr [bx+si], al	;@17D21
	add	byte ptr [bx+si], al	;@17D23
	add	byte ptr [bx+si], al	;@17D25
	add	byte ptr [bx+si], al	;@17D27
	add	byte ptr [bx+si], al	;@17D29
	add	byte ptr [bx+si], al	;@17D2B
	add	byte ptr [bx+si], al	;@17D2D
	add	byte ptr [bx+si], al	;@17D2F
	add	byte ptr [bx+si], al	;@17D31
	add	byte ptr [bx+si], al	;@17D33
	add	byte ptr [bx+si], al	;@17D35
	add	byte ptr [bx+si], al	;@17D37
	add	byte ptr [bx+si], al	;@17D39
	add	byte ptr [bx+si], al	;@17D3B
	add	byte ptr [bx+si], al	;@17D3D
	add	byte ptr [bx+si], al	;@17D3F
	add	byte ptr [bx+si], al	;@17D41
	add	byte ptr [bx+si], al	;@17D43
	add	byte ptr [bx+si], al	;@17D45
	add	byte ptr [bx+si], al	;@17D47
	add	byte ptr [bx+si], al	;@17D49
	add	byte ptr [bx+si], al	;@17D4B
	add	byte ptr [bx+si], al	;@17D4D
	add	byte ptr [bx+si], al	;@17D4F
	add	byte ptr [bx+si], al	;@17D51
	add	byte ptr [bx+si], al	;@17D53
	add	byte ptr [bx+si], al	;@17D55
	add	byte ptr [bx+si], al	;@17D57
	add	byte ptr [bx+si], al	;@17D59
	add	byte ptr [bx+si], al	;@17D5B
	add	byte ptr [bx+si], al	;@17D5D
	add	byte ptr [bx+si], al	;@17D5F
	add	byte ptr [bx+si], al	;@17D61
	add	byte ptr [bx+si], al	;@17D63
	add	byte ptr [bx+si], al	;@17D65
	add	byte ptr [bx+si], al	;@17D67
	add	byte ptr [bx+si], al	;@17D69
	add	byte ptr [bx+si], al	;@17D6B
	add	byte ptr [bx+si], al	;@17D6D
	add	byte ptr [bx+si], al	;@17D6F
	add	byte ptr [bx+si], al	;@17D71
	add	byte ptr [bx+si], al	;@17D73
	add	byte ptr [bx+si], al	;@17D75
	add	byte ptr [bx+si], al	;@17D77
	add	byte ptr [bx+si], al	;@17D79
	add	byte ptr [bx+si], al	;@17D7B
	add	byte ptr [bx+si], al	;@17D7D
	add	byte ptr [bx+si], al	;@17D7F
	add	byte ptr [bx+si], al	;@17D81
	add	byte ptr [bx+si], al	;@17D83
	add	byte ptr [bx+si], al	;@17D85
	add	byte ptr [bx+si], al	;@17D87
	add	byte ptr [bx+si], al	;@17D89
	add	byte ptr [bx+si], al	;@17D8B
	add	byte ptr [bx+si], al	;@17D8D
	add	byte ptr [bx+si], al	;@17D8F
	add	byte ptr [bx+si], al	;@17D91
	add	byte ptr [bx+si], al	;@17D93
	add	byte ptr [bx+si], al	;@17D95
	add	byte ptr [bx+si], al	;@17D97
	add	byte ptr [bx+si], al	;@17D99
	add	byte ptr [bx+si], al	;@17D9B
	add	byte ptr [bx+si], al	;@17D9D
	add	byte ptr [bx+si], al	;@17D9F
	add	byte ptr [bx+si], al	;@17DA1
	add	byte ptr [bx+si], al	;@17DA3
	add	byte ptr [bx+si], al	;@17DA5
	add	byte ptr [bx+si], al	;@17DA7
	add	byte ptr [bx+si], al	;@17DA9
	add	byte ptr [bx+si], al	;@17DAB
	add	byte ptr [bx+si], al	;@17DAD
	add	byte ptr [bx+si], al	;@17DAF
	add	byte ptr [bx+si], al	;@17DB1
	add	byte ptr [bx+si], al	;@17DB3
	add	byte ptr [bx+si], al	;@17DB5
	add	byte ptr [bx+si], al	;@17DB7
	add	byte ptr [bx+si], al	;@17DB9
	add	byte ptr [bx+si], al	;@17DBB
	add	byte ptr [bx+si], al	;@17DBD
	add	byte ptr [bx+si], al	;@17DBF
	add	byte ptr [bx+si], al	;@17DC1
	add	byte ptr [bx+si], al	;@17DC3
	add	byte ptr [bx+si], al	;@17DC5
	add	byte ptr [bx+si], al	;@17DC7
	add	byte ptr [bx+si], al	;@17DC9
	add	byte ptr [bx+si], al	;@17DCB
	add	byte ptr [bx+si], al	;@17DCD
	add	byte ptr [bx+si], al	;@17DCF
	add	byte ptr [bx+si], al	;@17DD1
	add	byte ptr [bx+si], al	;@17DD3
	add	byte ptr [bx+si], al	;@17DD5
	add	byte ptr [bx+si], al	;@17DD7
	add	byte ptr [bx+si], al	;@17DD9
	add	byte ptr [bx+si], al	;@17DDB
	add	byte ptr [bx+si], al	;@17DDD
	add	byte ptr [bx+si], al	;@17DDF
	add	byte ptr [bx+si], al	;@17DE1
	add	byte ptr [bx+si], al	;@17DE3
	add	byte ptr [bx+si], al	;@17DE5
	add	byte ptr [bx+si], al	;@17DE7
	add	byte ptr [bx+si], al	;@17DE9
	add	byte ptr [bx+si], al	;@17DEB
	add	byte ptr [bx+si], al	;@17DED
	add	byte ptr [bx+si], al	;@17DEF
	add	byte ptr [bx+si], al	;@17DF1
	add	byte ptr [bx+si], al	;@17DF3
	add	byte ptr [bx+si], al	;@17DF5
	add	byte ptr [bx+si], al	;@17DF7
	add	byte ptr [bx+si], al	;@17DF9
	add	byte ptr [bx+si], al	;@17DFB
	add	byte ptr [bx+si], al	;@17DFD
	add	byte ptr [bx+si], al	;@17DFF
	add	byte ptr [bx+si], al	;@17E01
	add	byte ptr [bx+si], al	;@17E03
	add	byte ptr [bx+si], al	;@17E05
	add	byte ptr [bx+si], al	;@17E07
	add	byte ptr [bx+si], al	;@17E09
	add	byte ptr [bx+si], al	;@17E0B
	add	byte ptr [bx+si], al	;@17E0D
	add	byte ptr [bx+si], al	;@17E0F
	add	byte ptr [bx+si], al	;@17E11
	add	byte ptr [bx+si], al	;@17E13
	add	byte ptr [bx+si], al	;@17E15
	add	byte ptr [bx+si], al	;@17E17
	add	byte ptr [bx+si], al	;@17E19
	add	byte ptr [bx+si], al	;@17E1B
	add	byte ptr [bx+si], al	;@17E1D
	add	byte ptr [bx+si], al	;@17E1F
	add	byte ptr [bx+si], al	;@17E21
	add	byte ptr [bx+si], al	;@17E23
	add	byte ptr [bx+si], al	;@17E25
	add	byte ptr [bx+si], al	;@17E27
	add	byte ptr [bx+si], al	;@17E29
	add	byte ptr [bx+si], al	;@17E2B
	add	byte ptr [bx+si], al	;@17E2D
	add	byte ptr [bx+si], al	;@17E2F
	add	byte ptr [bx+si], al	;@17E31
	add	byte ptr [bx+si], al	;@17E33
	add	byte ptr [bx+si], al	;@17E35
	add	byte ptr [bx+si], al	;@17E37
	add	byte ptr [bx+si], al	;@17E39
	add	byte ptr [bx+si], al	;@17E3B
	add	byte ptr [bx+si], al	;@17E3D
	add	byte ptr [bx+si], al	;@17E3F
	add	byte ptr [bx+si], al	;@17E41
	add	byte ptr [bx+si], al	;@17E43
	add	byte ptr [bx+si], al	;@17E45
	add	byte ptr [bx+si], al	;@17E47
	add	byte ptr [bx+si], al	;@17E49
	add	byte ptr [bx+si], al	;@17E4B
	add	byte ptr [bx+si], al	;@17E4D
	add	byte ptr [bx+si], al	;@17E4F
	add	byte ptr [bx+si], al	;@17E51
	add	byte ptr [bx+si], al	;@17E53
	add	byte ptr [bx+si], al	;@17E55
	add	byte ptr [bx+si], al	;@17E57
	add	byte ptr [bx+si], al	;@17E59
	add	byte ptr [bx+si], al	;@17E5B
	add	byte ptr [bx+si], al	;@17E5D
	add	byte ptr [bx+si], al	;@17E5F
	add	byte ptr [bx+si], al	;@17E61
	add	byte ptr [bx+si], al	;@17E63
	add	byte ptr [bx+si], al	;@17E65
	add	byte ptr [bx+si], al	;@17E67
	add	byte ptr [bx+si], al	;@17E69
	add	byte ptr [bx+si], al	;@17E6B
	add	byte ptr [bx+si], al	;@17E6D
	add	byte ptr [bx+si], al	;@17E6F
	add	byte ptr [bx+si], al	;@17E71
	add	byte ptr [bx+si], al	;@17E73
	add	byte ptr [bx+si], al	;@17E75
	add	byte ptr [bx+si], al	;@17E77
	add	byte ptr [bx+si], al	;@17E79
	add	byte ptr [bx+si], al	;@17E7B
	add	byte ptr [bx+si], al	;@17E7D
	add	byte ptr [bx+si], al	;@17E7F
	add	byte ptr [bx+si], al	;@17E81
	add	byte ptr [bx+si], al	;@17E83
	add	byte ptr [bx+si], al	;@17E85
	add	byte ptr [bx+si], al	;@17E87
	add	byte ptr [bx+si], al	;@17E89
	add	byte ptr [bx+si], al	;@17E8B
	add	byte ptr [bx+si], al	;@17E8D
	add	byte ptr [bx+si], al	;@17E8F
	add	byte ptr [bx+si], al	;@17E91
	add	byte ptr [bx+si], al	;@17E93
	add	byte ptr [bx+si], al	;@17E95
	add	byte ptr [bx+si], al	;@17E97
	add	byte ptr [bx+si], al	;@17E99
	add	byte ptr [bx+si], al	;@17E9B
	add	byte ptr [bx+si], al	;@17E9D
	add	byte ptr [bx+si], al	;@17E9F
	add	byte ptr [bx+si], al	;@17EA1
	add	byte ptr [bx+si], al	;@17EA3
	add	byte ptr [bx+si], al	;@17EA5
	add	byte ptr [bx+si], al	;@17EA7
	add	byte ptr [bx+si], al	;@17EA9
	add	byte ptr [bx+si], al	;@17EAB
	add	byte ptr [bx+si], al	;@17EAD
	add	byte ptr [bx+si], al	;@17EAF
	add	byte ptr [bx+si], al	;@17EB1
	add	byte ptr [bx+si], al	;@17EB3
	add	byte ptr [bx+si], al	;@17EB5
	add	byte ptr [bx+si], al	;@17EB7
	add	byte ptr [bx+si], al	;@17EB9
	add	byte ptr [bx+si], al	;@17EBB
	add	byte ptr [bx+si], al	;@17EBD
	add	byte ptr [bx+si], al	;@17EBF
	add	byte ptr [bx+si], al	;@17EC1
	add	byte ptr [bx+si], al	;@17EC3
	add	byte ptr [bx+si], al	;@17EC5
	add	byte ptr [bx+si], al	;@17EC7
	add	byte ptr [bx+si], al	;@17EC9
	add	byte ptr [bx+si], al	;@17ECB
	add	byte ptr [bx+si], al	;@17ECD
	add	byte ptr [bx+si], al	;@17ECF
	add	byte ptr [bx+si], al	;@17ED1
	add	byte ptr [bx+si], al	;@17ED3
	add	byte ptr [bx+si], al	;@17ED5
	add	byte ptr [bx+si], al	;@17ED7
	add	byte ptr [bx+si], al	;@17ED9
	add	byte ptr [bx+si], al	;@17EDB
	add	byte ptr [bx+si], al	;@17EDD
	add	byte ptr [bx+si], al	;@17EDF
	add	byte ptr [bx+si], al	;@17EE1
	add	byte ptr [bx+si], al	;@17EE3
	add	byte ptr [bx+si], al	;@17EE5
	add	byte ptr [bx+si], al	;@17EE7
	add	byte ptr [bx+si], al	;@17EE9
	add	byte ptr [bx+si], al	;@17EEB
	add	byte ptr [bx+si], al	;@17EED
	add	byte ptr [bx+si], al	;@17EEF
	add	byte ptr [bx+si], al	;@17EF1
	add	byte ptr [bx+si], al	;@17EF3
	add	byte ptr [bx+si], al	;@17EF5
	add	byte ptr [bx+si], al	;@17EF7
	add	byte ptr [bx+si], al	;@17EF9
	add	byte ptr [bx+si], al	;@17EFB
	add	byte ptr [bx+si], al	;@17EFD
	add	byte ptr [bx+si], al	;@17EFF
	add	byte ptr [bx+si], al	;@17F01
	add	byte ptr [bx+si], al	;@17F03
	add	byte ptr [bx+si], al	;@17F05
	add	byte ptr [bx+si], al	;@17F07
	add	byte ptr [bx+si], al	;@17F09
	add	byte ptr [bx+si], al	;@17F0B
	add	byte ptr [bx+si], al	;@17F0D
	add	byte ptr [bx+si], al	;@17F0F
	add	byte ptr [bx+si], al	;@17F11
	add	byte ptr [bx+si], al	;@17F13
	add	byte ptr [bx+si], al	;@17F15
	add	byte ptr [bx+si], al	;@17F17
	add	byte ptr [bx+si], al	;@17F19
	add	byte ptr [bx+si], al	;@17F1B
	add	byte ptr [bx+si], al	;@17F1D
	add	byte ptr [bx+si], al	;@17F1F
	add	byte ptr [bx+si], al	;@17F21
	add	byte ptr [bx+si], al	;@17F23
	add	byte ptr [bx+si], al	;@17F25
	add	byte ptr [bx+si], al	;@17F27
	add	byte ptr [bx+si], al	;@17F29
	add	byte ptr [bx+si], al	;@17F2B
	add	byte ptr [bx+si], al	;@17F2D
	add	byte ptr [bx+si], al	;@17F2F
	add	byte ptr [bx+si], al	;@17F31
	add	byte ptr [bx+si], al	;@17F33
	add	byte ptr [bx+si], al	;@17F35
	add	byte ptr [bx+si], al	;@17F37
	add	byte ptr [bx+si], al	;@17F39
	add	byte ptr [bx+si], al	;@17F3B
	add	byte ptr [bx+si], al	;@17F3D
	add	byte ptr [bx+si], al	;@17F3F
	add	byte ptr [bx+si], al	;@17F41
	add	byte ptr [bx+si], al	;@17F43
	add	byte ptr [bx+si], al	;@17F45
	add	byte ptr [bx+si], al	;@17F47
	add	byte ptr [bx+si], al	;@17F49
	add	byte ptr [bx+si], al	;@17F4B
	add	byte ptr [bx+si], al	;@17F4D
	add	byte ptr [bx+si], al	;@17F4F
	add	byte ptr [bx+si], al	;@17F51
	add	byte ptr [bx+si], al	;@17F53
	add	byte ptr [bx+si], al	;@17F55
	add	byte ptr [bx+si], al	;@17F57
	add	byte ptr [bx+si], al	;@17F59
	add	byte ptr [bx+si], al	;@17F5B
	add	byte ptr [bx+si], al	;@17F5D
	add	byte ptr [bx+si], al	;@17F5F
	add	byte ptr [bx+si], al	;@17F61
	add	byte ptr [bx+si], al	;@17F63
	add	byte ptr [bx+si], al	;@17F65
	add	byte ptr [bx+si], al	;@17F67
	add	byte ptr [bx+si], al	;@17F69
	add	byte ptr [bx+si], al	;@17F6B
	add	byte ptr [bx+si], al	;@17F6D
	add	byte ptr [bx+si], al	;@17F6F
	add	byte ptr [bx+si], al	;@17F71
	add	byte ptr [bx+si], al	;@17F73
	add	byte ptr [bx+si], al	;@17F75
	add	byte ptr [bx+si], al	;@17F77
	add	byte ptr [bx+si], al	;@17F79
	add	byte ptr [bx+si], al	;@17F7B
	add	byte ptr [bx+si], al	;@17F7D
	add	byte ptr [bx+si], al	;@17F7F
	add	byte ptr [bx+si], al	;@17F81
	add	byte ptr [bx+si], al	;@17F83
	add	byte ptr [bx+si], al	;@17F85
	add	byte ptr [bx+si], al	;@17F87
	add	byte ptr [bx+si], al	;@17F89
	add	byte ptr [bx+si], al	;@17F8B
	add	byte ptr [bx+si], al	;@17F8D
	add	byte ptr [bx+si], al	;@17F8F
	add	byte ptr [bx+si], al	;@17F91
	add	byte ptr [bx+si], al	;@17F93
	add	byte ptr [bx+si], al	;@17F95
	add	byte ptr [bx+si], al	;@17F97
	add	byte ptr [bx+si], al	;@17F99
	add	byte ptr [bx+si], al	;@17F9B
	add	byte ptr [bx+si], al	;@17F9D
	add	byte ptr [bx+si], al	;@17F9F
	add	byte ptr [bx+si], al	;@17FA1
	add	byte ptr [bx+si], al	;@17FA3
	add	byte ptr [bx+si], al	;@17FA5
	add	byte ptr [bx+si], al	;@17FA7
	add	byte ptr [bx+si], al	;@17FA9
	add	byte ptr [bx+si], al	;@17FAB
	add	byte ptr [bx+si], al	;@17FAD
	add	byte ptr [bx+si], al	;@17FAF
	add	byte ptr [bx+si], al	;@17FB1
	add	byte ptr [bx+si], al	;@17FB3
	add	byte ptr [bx+si], al	;@17FB5
	add	byte ptr [bx+si], al	;@17FB7
	add	byte ptr [bx+si], al	;@17FB9
	add	byte ptr [bx+si], al	;@17FBB
	add	byte ptr [bx+si], al	;@17FBD
	add	byte ptr [bx+si], al	;@17FBF
	add	byte ptr [bx+si], al	;@17FC1
	add	byte ptr [bx+si], al	;@17FC3
	add	byte ptr [bx+si], al	;@17FC5
	add	byte ptr [bx+si], al	;@17FC7
	add	byte ptr [bx+si], al	;@17FC9
	add	byte ptr [bx+si], al	;@17FCB
	add	byte ptr [bx+si], al	;@17FCD
	add	byte ptr [bx+si], al	;@17FCF
	add	byte ptr [bx+si], al	;@17FD1
	add	byte ptr [bx+si], al	;@17FD3
	add	byte ptr [bx+si], al	;@17FD5
	add	byte ptr [bx+si], al	;@17FD7
	add	byte ptr [bx+si], al	;@17FD9
	add	byte ptr [bx+si], al	;@17FDB
	add	byte ptr [bx+si], al	;@17FDD
	add	byte ptr [bx+si], al	;@17FDF
	add	byte ptr [bx+si], al	;@17FE1
	add	byte ptr [bx+si], al	;@17FE3
	add	byte ptr [bx+si], al	;@17FE5
	add	byte ptr [bx+si], al	;@17FE7
	add	byte ptr [bx+si], al	;@17FE9
	add	byte ptr [bx+si], al	;@17FEB
	add	byte ptr [bx+si], al	;@17FED
	add	byte ptr [bx+si], al	;@17FEF
	add	byte ptr [bx+si], al	;@17FF1
	add	byte ptr [bx+si], al	;@17FF3
	add	byte ptr [bx+si], al	;@17FF5
	add	byte ptr [bx+si], al	;@17FF7
	add	byte ptr [bx+si], al	;@17FF9
	add	byte ptr [bx+si], al	;@17FFB
	add	byte ptr [bx+si], al	;@17FFD
	add	byte ptr [bx+si], al	;@17FFF
	add	byte ptr [bx+si], al	;@18001
	add	byte ptr [bx+si], al	;@18003
	add	byte ptr [bx+si], al	;@18005
	add	byte ptr [bx+si], al	;@18007
	add	byte ptr [bx+si], al	;@18009
	add	byte ptr [bx+si], al	;@1800B
	add	byte ptr [bx+si], al	;@1800D
	add	byte ptr [bx+si], al	;@1800F
	add	byte ptr [bx+si], al	;@18011
	add	byte ptr [bx+si], al	;@18013
	add	byte ptr [bx+si], al	;@18015
	add	byte ptr [bx+si], al	;@18017
	add	byte ptr [bx+si], al	;@18019
	add	byte ptr [bx+si], al	;@1801B
	add	byte ptr [bx+si], al	;@1801D
	add	byte ptr [bx+si], al	;@1801F
	add	byte ptr [bx+si], al	;@18021
	add	byte ptr [bx+si], al	;@18023
	add	byte ptr [bx+si], al	;@18025
	add	byte ptr [bx+si], al	;@18027
	add	byte ptr [bx+si], al	;@18029
	add	byte ptr [bx+si], al	;@1802B
	add	byte ptr [bx+si], al	;@1802D
	add	byte ptr [bx+si], al	;@1802F
	add	byte ptr [bx+si], al	;@18031
	add	byte ptr [bx+si], al	;@18033
	add	byte ptr [bx+si], al	;@18035
	add	byte ptr [bx+si], al	;@18037
	add	byte ptr [bx+si], al	;@18039
	add	byte ptr [bx+si], al	;@1803B
	add	byte ptr [bx+si], al	;@1803D
	add	byte ptr [bx+si], al	;@1803F
	add	byte ptr [bx+si], al	;@18041
	add	byte ptr [bx+si], al	;@18043
	add	byte ptr [bx+si], al	;@18045
	add	byte ptr [bx+si], al	;@18047
	add	byte ptr [bx+si], al	;@18049
	add	byte ptr [bx+si], al	;@1804B
	add	byte ptr [bx+si], al	;@1804D
	add	byte ptr [bx+si], al	;@1804F
	add	byte ptr [bx+si], al	;@18051
	add	byte ptr [bx+si], al	;@18053
	add	byte ptr [bx+si], al	;@18055
	add	byte ptr [bx+si], al	;@18057
	add	byte ptr [bx+si], al	;@18059
	add	byte ptr [bx+si], al	;@1805B
	add	byte ptr [bx+si], al	;@1805D
	add	byte ptr [bx+si], al	;@1805F
	add	byte ptr [bx+si], al	;@18061
	add	byte ptr [bx+si], al	;@18063
	add	byte ptr [bx+si], al	;@18065
	add	byte ptr [bx+si], al	;@18067
	add	byte ptr [bx+si], al	;@18069
	add	byte ptr [bx+si], al	;@1806B
	add	byte ptr [bx+si], al	;@1806D
	add	byte ptr [bx+si], al	;@1806F
	add	byte ptr [bx+si], al	;@18071
	add	byte ptr [bx+si], al	;@18073
	add	byte ptr [bx+si], al	;@18075
	add	byte ptr [bx+si], al	;@18077
	add	byte ptr [bx+si], al	;@18079
	add	byte ptr [bx+si], al	;@1807B
	add	byte ptr [bx+si], al	;@1807D
	add	byte ptr [bx+si], al	;@1807F
	add	byte ptr [bx+si], al	;@18081
	add	byte ptr [bx+si], al	;@18083
	add	byte ptr [bx+si], al	;@18085
	add	byte ptr [bx+si], al	;@18087
	add	byte ptr [bx+si], al	;@18089
	add	byte ptr [bx+si], al	;@1808B
	add	byte ptr [bx+si], al	;@1808D
	add	byte ptr [bx+si], al	;@1808F
	add	byte ptr [bx+si], al	;@18091
	add	byte ptr [bx+si], al	;@18093
	add	byte ptr [bx+si], al	;@18095
	add	byte ptr [bx+si], al	;@18097
	add	byte ptr [bx+si], al	;@18099
	add	byte ptr [bx+si], al	;@1809B
	add	byte ptr [bx+si], al	;@1809D
	add	byte ptr [bx+si], al	;@1809F
	add	byte ptr [bx+si], al	;@180A1
	add	byte ptr [bx+si], al	;@180A3
	add	byte ptr [bx+si], al	;@180A5
	add	byte ptr [bx+si], al	;@180A7
	add	byte ptr [bx+si], al	;@180A9
	add	byte ptr [bx+si], al	;@180AB
	add	byte ptr [bx+si], al	;@180AD
	add	byte ptr [bx+si], al	;@180AF
	add	byte ptr [bx+si], al	;@180B1
	add	byte ptr [bx+si], al	;@180B3
	add	byte ptr [bx+si], al	;@180B5
	add	byte ptr [bx+si], al	;@180B7
	add	byte ptr [bx+si], al	;@180B9
	add	byte ptr [bx+si], al	;@180BB
	add	byte ptr [bx+si], al	;@180BD
	add	byte ptr [bx+si], al	;@180BF
	add	byte ptr [bx+si], al	;@180C1
	add	byte ptr [bx+si], al	;@180C3
	add	byte ptr [bx+si], al	;@180C5
	add	byte ptr [bx+si], al	;@180C7
	add	byte ptr [bx+si], al	;@180C9
	add	byte ptr [bx+si], al	;@180CB
	add	byte ptr [bx+si], al	;@180CD
	add	byte ptr [bx+si], al	;@180CF
	add	byte ptr [bx+si], al	;@180D1
	add	byte ptr [bx+si], al	;@180D3
	add	byte ptr [bx+si], al	;@180D5
	add	byte ptr [bx+si], al	;@180D7
	add	byte ptr [bx+si], al	;@180D9
	add	byte ptr [bx+si], al	;@180DB
	add	byte ptr [bx+si], al	;@180DD
	add	byte ptr [bx+si], al	;@180DF
	add	byte ptr [bx+si], al	;@180E1
	add	byte ptr [bx+si], al	;@180E3
	add	byte ptr [bx+si], al	;@180E5
	add	byte ptr [bx+si], al	;@180E7
	add	byte ptr [bx+si], al	;@180E9
	add	byte ptr [bx+si], al	;@180EB
	add	byte ptr [bx+si], al	;@180ED
	add	byte ptr [bx+si], al	;@180EF
	add	byte ptr [bx+si], al	;@180F1
	add	byte ptr [bx+si], al	;@180F3
	add	byte ptr [bx+si], al	;@180F5
	add	byte ptr [bx+si], al	;@180F7
	add	byte ptr [bx+si], al	;@180F9
	add	byte ptr [bx+si], al	;@180FB
	add	byte ptr [bx+si], al	;@180FD
	add	byte ptr [bx+si], al	;@180FF
	add	byte ptr [bx+si], al	;@18101
	add	byte ptr [bx+si], al	;@18103
	add	byte ptr [bx+si], al	;@18105
	add	byte ptr [bx+si], al	;@18107
	add	byte ptr [bx+si], al	;@18109
	add	byte ptr [bx+si], al	;@1810B
	add	byte ptr [bx+si], al	;@1810D
	add	byte ptr [bx+si], al	;@1810F
	add	byte ptr [bx+si], al	;@18111
	add	byte ptr [bx+si], al	;@18113
	add	byte ptr [bx+si], al	;@18115
	add	byte ptr [bx+si], al	;@18117
	add	byte ptr [bx+si], al	;@18119
	add	byte ptr [bx+si], al	;@1811B
	add	byte ptr [bx+si], al	;@1811D
	add	byte ptr [bx+si], al	;@1811F
	add	byte ptr [bx+si], al	;@18121
	add	byte ptr [bx+si], al	;@18123
	add	byte ptr [bx+si], al	;@18125
	add	byte ptr [bx+si], al	;@18127
	add	byte ptr [bx+si], al	;@18129
	add	byte ptr [bx+si], al	;@1812B
	add	byte ptr [bx+si], al	;@1812D
	add	byte ptr [bx+si], al	;@1812F
	add	byte ptr [bx+si], al	;@18131
	add	byte ptr [bx+si], al	;@18133
	add	byte ptr [bx+si], al	;@18135
	add	byte ptr [bx+si], al	;@18137
	add	byte ptr [bx+si], al	;@18139
	add	byte ptr [bx+si], al	;@1813B
	add	byte ptr [bx+si], al	;@1813D
	add	byte ptr [bx+si], al	;@1813F
	add	byte ptr [bx+si], al	;@18141
	add	byte ptr [bx+si], al	;@18143
	add	byte ptr [bx+si], al	;@18145
	add	byte ptr [bx+si], al	;@18147
	add	byte ptr [bx+si], al	;@18149
	add	byte ptr [bx+si], al	;@1814B
	add	byte ptr [bx+si], al	;@1814D
	add	byte ptr [bx+si], al	;@1814F
	add	byte ptr [bx+si], al	;@18151
	add	byte ptr [bx+si], al	;@18153
	add	byte ptr [bx+si], al	;@18155
	add	byte ptr [bx+si], al	;@18157
	add	byte ptr [bx+si], al	;@18159
	add	byte ptr [bx+si], al	;@1815B
	add	byte ptr [bx+si], al	;@1815D
	add	byte ptr [bx+si], al	;@1815F
	add	byte ptr [bx+si], al	;@18161
	add	byte ptr [bx+si], al	;@18163
	add	byte ptr [bx+si], al	;@18165
	add	byte ptr [bx+si], al	;@18167
	add	byte ptr [bx+si], al	;@18169
	add	byte ptr [bx+si], al	;@1816B
	add	byte ptr [bx+si], al	;@1816D
	add	byte ptr [bx+si], al	;@1816F
	add	byte ptr [bx+si], al	;@18171
	add	byte ptr [bx+si], al	;@18173
	add	byte ptr [bx+si], al	;@18175
	add	byte ptr [bx+si], al	;@18177
	add	byte ptr [bx+si], al	;@18179
	add	byte ptr [bx+si], al	;@1817B
	add	byte ptr [bx+si], al	;@1817D
	add	byte ptr [bx+si], al	;@1817F
	add	byte ptr [bx+si], al	;@18181
	add	byte ptr [bx+si], al	;@18183
	add	byte ptr [bx+si], al	;@18185
	add	byte ptr [bx+si], al	;@18187
	add	byte ptr [bx+si], al	;@18189
	add	byte ptr [bx+si], al	;@1818B
	add	byte ptr [bx+si], al	;@1818D
	add	byte ptr [bx+si], al	;@1818F
	add	byte ptr [bx+si], al	;@18191
	add	byte ptr [bx+si], al	;@18193
	add	byte ptr [bx+si], al	;@18195
	add	byte ptr [bx+si], al	;@18197
	add	byte ptr [bx+si], al	;@18199
	add	byte ptr [bx+si], al	;@1819B
	add	byte ptr [bx+si], al	;@1819D
	db	0	; add byte ptr [bp+42h], al	;@1819F
Y17100	ends

G181A0	segment byte public 'CODE'
	db	'FBOV', 0B0h, 1Dh, 6, 0, 30h, 0C6h, 0, 0, 0BCh, 0, 0, 0	;@181A0
G181A0	ends

O095	segment para public 'CODE'
L181B0	db	12h, 3, 1Ah, 3, 36h, 3, 52h, 3, 71h, 3, 90h, 3, 0B2h, 3, 0C0h	;@181B0
	db	3, 0DAh, 3, 0EEh, 3, 0Ch, 4, 25h, 4, 4Fh, 4, 64h, 4, 85h, 4, 0A2h
	db	4, 0BEh, 4, 0DFh, 4, 9, 5, 1Dh, 5, 34h, 5, 48h, 5, 65h, 5, 7Dh
	db	5, 96h, 5, 0A9h, 5, 0C7h, 5, 0DFh, 5, 0F8h, 5, 14h, 6, 31h, 6
	db	4Eh, 6, 64h, 6, 89h, 6, 0AEh, 6, 0C3h, 6, 0EBh, 6, 9, 7, 22h, 7
	db	3Bh, 7, 55h, 7, 67h, 7, 9Ch, 7, 0D5h, 7, 0E7h, 7, 6, 8, 21h, 8
	db	44h, 8, 62h, 8, 75h, 8, 0, 0, 90h, 8, 0ADh, 8, 0CFh, 8, 0EAh, 8
	db	6, 9, 24h, 9, 3Bh, 9, 5Ch, 9, 70h, 9, 8Ch, 9, 9Ch, 9, 0BFh, 9
	db	0D6h, 9, 0EDh, 9, 4, 0Ah, 2Bh, 0Ah, 45h, 0Ah, 5Eh, 0Ah, 76h, 0Ah
	db	89h, 0Ah, 9Fh, 0Ah, 0, 0, 0BBh, 0Ah, 0CFh, 0Ah, 0E7h, 0Ah, 2, 0Bh
	db	16h, 0Bh, 45h, 0Bh, 75h, 0Bh, 94h, 0Bh, 0B4h, 0Bh, 0D8h, 0Bh, 0F1h
	db	0Bh, 0Dh, 0Ch, 29h, 0Ch, 58h, 0Ch, 82h, 0Ch, 9Bh, 0Ch, 0B6h, 0Ch
	db	0DBh, 0Ch, 0F1h, 0Ch, 9, 0Dh, 0, 0, 22h, 0Dh, 0, 0, 41h, 0Dh, 59h
	db	0Dh, 0, 0, 0, 0, 77h, 0Dh, 0AAh, 0Dh, 0CAh, 0Dh, 0F1h, 0Dh, 1Bh
	db	0Eh, 42h, 0Eh, 74h, 0Eh, 0A6h, 0Eh, 0CBh, 0Eh, 0F7h, 0Eh, 12h
	db	0Fh, 44h, 0Fh, 6Ch, 0Fh, 96h, 0Fh, 0A6h, 0Fh, 0DBh, 0Fh, 0F9h
	db	0Fh, 0Ch, 10h, 40h, 10h, 74h, 10h, 87h, 10h, 0AAh, 10h, 0C8h, 10h
	db	0DEh, 10h, 11h, 11h, 32h, 11h, 5Ch, 11h, 8Fh, 11h, 9Eh, 11h, 0C1h
	db	11h, 0F5h, 11h, 20h, 12h, 4Eh, 12h, 7Ah, 12h, 0ABh, 12h, 0DEh
	db	12h, 4, 13h, 25h, 13h, 4Bh, 13h, 77h, 13h, 9Bh, 13h, 0B4h, 13h
	db	0E8h, 13h, 23h, 14h, 55h, 14h, 7Dh, 14h, 0A5h, 14h, 0CEh, 14h
	db	0Fh, 15h, 44h, 15h, 5Ch, 15h, 8Fh, 15h, 0BBh, 15h, 0EAh, 15h, 19h
	db	16h, 4Ah, 16h, 61h, 16h, 8Bh, 16h, 9Fh, 16h, 0C8h, 16h, 0E7h, 16h
	db	0Bh, 17h, 49h, 17h, 69h, 17h, 9Dh, 17h, 0CBh, 17h, 0F9h, 17h, 1Fh
	db	18h, 30h, 18h, 47h, 18h, 73h, 18h, 9Eh, 18h, 0ADh, 18h, 0D7h, 18h
	db	0F5h, 18h, 23h, 19h, 42h, 19h, 72h, 19h, 93h, 19h, 0C7h, 19h, 0FBh
	db	19h, 19h, 1Ah, 8, 18h, 0, 0, 26h, 1Ah, 52h, 1Ah, 77h, 1Ah, 0A3h
	db	1Ah, 0B8h, 1Ah, 0D8h, 1Ah, 5, 1Bh, 1Fh, 1Bh, 40h, 1Bh, 5Fh, 1Bh
	db	88h, 1Bh, 0A3h, 1Bh, 0DEh, 1Bh, 0FAh, 1Bh, 5, 1Ch, 2Ah, 1Ch, 44h
	db	1Ch, 58h, 1Ch, 6Dh, 1Ch, 78h, 1Ch, 0ADh, 1Ch, 0CFh, 1Ch, 0E8h
	db	1Ch, 1Ah, 1Dh, 2Eh, 1Dh, 48h, 1Dh, 65h, 1Dh, 96h, 1Dh, 0C5h, 1Dh
	db	0D9h, 1Dh, 0F4h, 1Dh, 26h, 1Eh, 4Fh, 1Eh, 5Ah, 1Eh, 8Ch, 1Eh, 97h
	db	1Eh, 0C0h, 1Eh, 0E0h, 1Eh, 0EEh, 1Eh, 1Eh, 1Fh, 48h, 1Fh, 72h
	db	1Fh, 9Ah, 1Fh, 0B5h, 1Fh, 0CCh, 1Fh, 0DDh, 1Fh, 0EAh, 1Fh, 0F5h
	db	1Fh, 1Ch, ' ; F Z z ', 95h, 20h, 0B0h, 20h, 0D2h, 20h, 0F0h, '  !=!W!'
	db	8Eh, 21h, 0A2h, 21h, 0B9h, 21h, 0E2h, 21h, 0F5h, 21h, 13h, '"C"e"'
	db	82h, 22h, 0BCh, 22h, 0E9h, 22h, 14h, '#7#`#', 88h, 23h, 0AFh, 23h
	db	0E0h, 23h, 12h, '$5$R$', 81h, 24h, 0ACh, 24h, 0CCh, 24h, 0F0h
	db	24h, 9, 25h, 1Fh, '%6%e%', 87h, 25h, 0C2h, 25h, 0E9h, 25h, 17h
	db	'&G&u&', 94h, 26h, 0BFh, 26h, 0D6h, 26h, 0FEh, 26h, 26h, 27h, 57h
	db	27h, 81h, 27h, 0AAh, 27h, 0, 0, 0, 0, 0, 0, 0, 0, 0D8h, 27h, 0FEh
	db	27h, '?(s(', 96h, 28h, 0B1h, 28h, 0F1h, '())^)', 91h, 29h, 0BFh
	db	29h, 0E9h, ') */*I*t*', 0A0h, 2Ah, 0CBh, 2Ah, 0ECh, '*!+V+', 8Ch
	db	2Bh, 0C2h, 2Bh, 0ECh, 2Bh, 1Eh, ',@,', 81h, 2Ch, 0B2h, 2Ch, 0DFh
	db	',$-', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 'Z-l', 0Fh, 0D8h, 27h, 98h, 2Dh, 0B0h, 2Dh
	db	0E6h, 2Dh, 8, '.9.k.', 8Ch, 2Eh, 0AEh, 2Eh, 0D7h, 2Eh, 0FFh, './/h/'
	db	95h, 2Fh, 0BEh, 2Fh, 0E9h, 2Fh, 0, 0, 0C7h, 19h, 9, '0.0J0g0'
	db	89h, 30h, 7Ah, 12h, 0A7h, 30h, 0CFh, 30h, 0F2h, 30h, 3, '1"1I1m1'
	db	93h, 31h, 1Ch, 20h, 0B1h, 31h, 0D8h, 31h, 0F9h, 31h, 0Ch, '282J2h2"'
	db	0Dh, 79h, 32h, 93h, 32h, 0B9h, 32h, 0E7h, 32h, 13h, 33h, 1Fh, 18h
	db	0AFh, 23h, 0F0h, '$33`3', 85h, '3W!', 0ACh, 33h, 0BFh, 33h, 0E0h
	db	33h, 0Eh, '4B4Noerror', 0, 'Irreducible expression tree', 0, 'Register allocation failure'
	db	0, 'Bad call of intrinsic function', 0, 'Unable to open input file '
	db	27h, 25h, 73h, 27h, 0, 'Unable to create output file ', 27h, 25h
	db	73h, 27h, 0, 'Out of memory', 0, 'Error writing output file', 0
	db	'Error directive: %s', 0, 'Compiler table limit exceeded', 0, 'Declaration syntax error'
	db	0, 'Wrong number of arguments in call of ', 27h, 25h, 73h, 27h
	db	0, 'Array size too large', 0, 'Invalid macro argument separator'
	db	0, 'Assembler statement too long', 0, 'Macro argument syntax error'
	db	0, 'Improper use of a typedef symbol', 0, 'Bad file name format in include directive'
	db	0, 'Invalid indirection', 0, 'Illegal use of pointer', 0, 'Not an allowed type'
	db	0, 'Incompatible type conversion', 0, 'Misplaced decimal point'
	db	0, 'Incorrect use of default', 0, 'Invalid use of dot', 0, 'Illegal parameter to __emit__'
	db	0, 'Function call missing )', 0, 'Case statement missing :', 0
	db	'Character constant too long', 0, 'Compound statement missing }'
	db	0, 'Cannot modify a const object', 0, 'Declaration missing ;'
	db	0, 'Define directive needs an identifier', 0, 'Too much global data defined in file'
	db	0, 'Two consecutive dots', 0, 'Too many storage classes in declaration'
	db	0, 'Too many types in declaration', 0, 'Misplaced elif directive'
	db	0, 'Misplaced else directive', 0, 'Misplaced endif directive'
	db	0, 'Enum syntax error', 0, 'Unexpected end of file in comment started on line '
	db	25h, 64h, 0, 'Unexpected end of file in conditional started on l'
	db	'ine %d', 0, 'Expression syntax', 0, 'Unable to execute command '
	db	27h, 25h, 73h, 27h, 0, 'Too few parameters in call', 0, 'Too few parameters in call to '
	db	27h, 25h, 73h, 27h, 0, 'Illegal use of floating point', 0, 'File name too long'
	db	0, 'Conflicting type modifiers', 0, 'Goto statement missing label'
	db	0, 'Group overflowed maximum size: %s', 0, 'Bad ifdef directive syntax'
	db	0, 'Bad ifndef directive syntax', 0, 'Illegal character ', 27h
	db	25h, 63h, 27h, ' (0x%x)', 0, 'Illegal initialization', 0, 'Unable to open include file '
	db	27h, 25h, 73h, 27h, 0, 'No file name ending', 0, 'Unable to create turboc.$ln'
	db	0, 'Lvalue required', 0, 'Too many error or warning messages'
	db	0, '%s statement missing (', 0, '%s statement missing )', 0, '%s statement missing ;'
	db	0, 'Type mismatch in redeclaration of ', 27h, 25h, 73h, 27h, 0
	db	'Default outside of switch', 0, 'Macro expansion too long', 0
	db	'Too many decimal points', 0, 'Too many exponents', 0, 'Too many initializers'
	db	0, 'Inline assembly not allowed', 0, 'No file names given', 0
	db	'Incorrect number format', 0, 'Numeric constant too large', 0
	db	'Illegal octal digit', 0, 'Type mismatch in parameter %ld in call to '
	db	27h, 25h, 73h, 27h, 0, 'Type mismatch in parameter ', 27h, 25h
	db	73h, 27h, ' in call to ', 27h, 25h, 73h, 27h, 0, 'Type mismatch in parameter %ld'
	db	0, 'Type mismatch in parameter ', 27h, 25h, 73h, 27h, 0, 'Pointer required on left side of ->'
	db	0, 'Invalid pointer addition', 0, 'Illegal pointer subtraction'
	db	0, 'Illegal structure operation', 0, '# operator not followed by macro argument name'
	db	0, 'Unterminated string or character constant', 0, 'Structure size too large'
	db	0, 'Bad undef directive syntax', 0, 'Unknown preprocessor directive: '
	db	27h, 25h, 73h, 27h, 0, 'Undefined symbol ', 27h, 25h, 73h, 27h
	db	0, 'Incorrect %s option: %s', 0, 'Could not find file ', 27h, 25h
	db	73h, 27h, 0, 'Nonportable pointer conversion', 0, 'Extra parameter in call'
	db	0, 'Extra parameter in call to %s', 0, 'Multiple base classes require explicit class names'
	db	0, 'Field ', 27h, 25h, 73h, 27h, ' is ambiguous in ', 27h, 25h
	db	73h, 27h, 0, 27h, 25h, 73h, 27h, ' cannot be distinguished from '
	db	27h, 25h, 73h, 27h, 0, 27h, 25h, 73h, 27h, ' is inaccessible because also in '
	db	27h, 25h, 73h, 27h, 0, 'Expression of arithmetic type expected'
	db	0, 'Access declarations cannot grant or reduce access', 0, 'Operator cannot be applied to these operand types'
	db	0, 'Array must have at least one element', 0, 'operator-> must return a pointer or a class'
	db	0, 'Cannot assign ', 27h, 25h, 73h, 27h, ' to ', 27h, 25h, 73h
	db	27h, 0, 27h, 25h, 73h, 27h, ' must be a previously defined class or struct'
	db	0, 'Base class cannot be declared protected', 0, 'Bit fields must be signed or unsigned int'
	db	0, 'Misplaced break', 0, 'Switch selection expression must be of integral ty'
	db	70h, 65h, 0, 'Cannot cast from ', 27h, 25h, 73h, 27h, ' to ', 27h
	db	25h, 73h, 27h, 0, 'Unexpected : found', 0, ':: requires a preceeding identifier in this contex'
	db	74h, 0, 'constructor cannot have a return type specificatio', 6Eh
	db	0, 'Misplaced continue', 0, 'Declaration terminated incorrectly'
	db	0, 'Need an identifier to declare', 0, 'Default value missing'
	db	0, 'Declare operator delete (void*) or (void*, size_t)', 0, 'operator delete must return void'
	db	0, 'Destructor name must match the class name', 0, 'Destructor cannot have a return type specification'
	db	0, 'Misplaced else', 0, 'Unknown language, must be C or C++', 0
	db	27h, 25h, 73h, 27h, ' was previously declared with the language '
	db	27h, 25h, 73h, 27h, 0, 'Storage class ', 27h, 25h, 73h, 27h, ' not allowed for a field'
	db	0, 'Storage class ', 27h, 25h, 73h, 27h, ' not allowed for a function'
	db	0, 'Functions cannot return arrays or functions', 0, 'Goto bypasses initialization of a local variable'
	db	0, 'Parameter names are used only with a function body', 0, 'extern variable cannot be initialized'
	db	0, 'Cannot initialize ', 27h, 25h, 73h, 27h, ' with ', 27h, 25h
	db	73h, 27h, 0, 'Classes cannot be initialized with {}', 0, 27h, 25h
	db	73h, 27h, ' was previously declared without static', 0, 'main must have a return type of int'
	db	0, '.* operands do not match', 0, 'Member functions can only have static storage clas'
	db	73h, 0, 'operator new must have an initial parameter of typ', 'e size_t'
	db	0, 'operator new must return an object of type void *', 0, 27h
	db	25h, 73h, 27h, ' must be declared with no arguments', 0, 27h, 25h
	db	73h, 27h, ' must be declared with one argument', 0, 27h, 25h, 73h
	db	27h, ' must be declared with two arguments', 0, 27h, 25h, 73h
	db	27h, ' must be a member function or have an argument of ', 'class type'
	db	0, 'Only one of a set of overloaded functions can be "', 43h, 22h
	db	0, 27h, 25h, 73h, 27h, ' is not a parameter', 0, 'Type qualifier '
	db	27h, 25h, 73h, 27h, ' must be a struct or class name', 0, 'Two operands must evaluate to the same type'
	db	0, 'Expression type does not match the return type', 0, 'Unexpected ) -- check for matching parenthesis'
	db	0, 27h, 'this', 27h, ' can only be used within a member function'
	db	0, 27h, 25h, 73h, 27h, ' is not legal here', 0, 'Virtual function '
	db	27h, 25h, 73h, 27h, ' conflicts with ', 27h, 25h, 73h, 27h, 0
	db	'Bit field too large', 0, 'Bit fields must contain at least one bit'
	db	0, 'Overloadable operator expected', 0, 'The constructor ', 27h
	db	25h, 73h, 27h, ' is not allowed', 0, 'Previously specified default argument value cannot'
	db	' be changed', 0, 'Declaration is not allowed here', 0, 'Vectors of classes must use the default constructo'
	db	72h, 0, 'Trying to derive a far class from a near base', 0, 'Trying to derive a near class from a far base'
	db	0, 'Destructor for ', 27h, 25h, 73h, 27h, ' is not accessible'
	db	0, 'Division by zero', 0, 'Too many default cases', 0, 27h, 25h
	db	73h, 27h, ' specifies multiple or duplicate access', 0, 'Base class '
	db	27h, 25h, 73h, 27h, ' is included more than once', 0, 'Duplicate case'
	db	0, 'Member ', 27h, 25h, 73h, 27h, ' is initialized more than once'
	db	0, 'Multiple declaration for ', 27h, 25h, 73h, 27h, 0, 'Base class '
	db	27h, 25h, 73h, 27h, ' is initialized more than once', 0, 27h, 25h
	db	73h, 27h, ' has already been included', 0, 'Body has already been defined for this function'
	db	0, 'virtual specified more than once', 0, 'File must contain at least one external declaratio'
	db	6Eh, 0, 'Declaration does not specify a tag or an identifie', 72h
	db	0, 'Expression is too complicated', 0, 'Unexpected }', 0, 'Union members cannot require initialization'
	db	0, 'Expression of integral type expected', 0, 'Function defined inline after use as extern'
	db	0, 'Undefined label ', 27h, 25h, 73h, 27h, 0, 'Ambiguity between '
	db	27h, 25h, 73h, 27h, ' and ', 27h, 25h, 73h, 27h, 0, 'Class member '
	db	27h, 25h, 73h, 27h, ' declared outside its class', 0, 'Multiple scope qualifiers'
	db	0, 27h, 25h, 73h, 27h, ' is not a base class of ', 27h, 25h, 73h
	db	27h, 0, 27h, 25h, 73h, 27h, ' must be a member function', 0, 'Cannot have a near member in a far class'
	db	0, 'Parameter %ld missing name', 0, 'Cannot specify base classes except when defining t'
	db	'he class', 0, 'No base class to initialize', 0, '= expected'
	db	0, 'Illegal to take address of bit field', 0, 'Cannot initialize a field'
	db	0, ': expected after %s', 0, 'No : following the ?', 0, ', expected'
	db	0, 'No constructor parameters allowed for array of cla', 73h, 73h
	db	0, 'Cannot find ', 27h, 25h, 73h, 27h, ' to copy a vector', 0
	db	'Declaration was expected', 0, 27h, 25h, 73h, 27h, ' must be a previously defined enumeration tag'
	db	0, 'Expression expected', 0, 'Field identifier expected', 0, 27h
	db	25h, 73h, 27h, ' is not a member of ', 27h, 25h, 73h, 27h, 0, 'Friends must be functions or classes, not fields'
	db	0, 'Functions may not be part of a struct or union', 0, 'Identifier expected'
	db	0, 'Object must be initialized', 0, 'Inline assembly not allowed in an inline function'
	db	0, 'No body defined for this inline function', 0, '{ expected'
	db	0, 'Attempting to return a reference to local name %s', 0, '( expected'
	db	0, 'Reference member ', 27h, 25h, 73h, 27h, ' is not initialized'
	db	0, 'Could not find a match for ', 27h, 25h, 73h, 27h, 0, 'No matching )'
	db	0, 'Use :: to take the address of a member function', 0, 'Cannot find '
	db	27h, 25h, 73h, 27h, ' to initialize base class', 0, 'Cannot find '
	db	27h, 25h, 73h, 27h, ' to initialize field ', 27h, 25h, 73h, 27h
	db	0, 'Cannot find ', 27h, 25h, 73h, 27h, ' to initialize a vector'
	db	0, 27h, 25h, 73h, 27h, ' cannot return a value', 0, 'Use . or -> to call %s'
	db	0, 'Operand expected', 0, '%s missing ]', 0, '} expected', 0, 'Must take address of a memory location'
	db	0, 'Function should return a value', 0, ') expected', 0, 'Statement missing ;'
	db	0, 'Use ; to terminate declarations', 0, 'Statement is required here'
	db	0, 'Bit field cannot be static', 0, 'Global anonymous union not static'
	db	0, 'Left side must be a structure', 0, 27h, 25h, 73h, 27h, ' must be a previously defined structure tag'
	db	0, 'Constant expression required', 0, '%s is only allowed in C++'
	db	0, 'Function definition cannot be a typedef', 27h, 'ed declaration'
	db	0, 'Call of nonfunction', 0, 'Case outside of switch', 0, 'Right side of .* is not a member pointer'
	db	0, 'Type name expected', 0, 'union cannot have a base type', 0
	db	27h, 25h, 73h, 27h, ' cannot be used in a static member function'
	db	0, 'Value of type void is not allowed', 0, 'Do statement must have while'
	db	0, 'Other objects cannot be declared in a function def', 'inition'
	db	0, 'Identifier ', 27h, 25h, 73h, 27h, ' cannot have a type qualifier'
	db	0, 'register is the only storage class allowed', 0, 'Expression of scalar type expected'
	db	0, 'sizeof may not be applied to a bit field', 0, 'sizeof may not be applied to a function'
	db	0, 'Storage class ', 27h, 25h, 73h, 27h, ' is not allowed here'
	db	0, 'Case bypasses initialization of a local variable', 0, 'Access can only be changed to public or protected'
	db	0, 'Variable ', 27h, 25h, 73h, 27h, ' is initialized twice', 0
	db	'Improper use of typedef ', 27h, 25h, 73h, 27h, 0, 'Operands are of differing or incompatible type'
	db	0, 'Size of this expression is unknown or zero', 0, 'Size of '
	db	27h, 25h, 73h, 27h, ' is unknown or zero', 0, 'Size of the type is unknown or zero'
	db	0, 'Undefined structure ', 27h, 25h, 73h, 27h, 0, 'Found : instead of ::'
	db	0, 'Variable name expected', 0, 'Bad return type for a type conversion operator'
	db	0, 'Linkage specification not allowed', 0, 'Reference member '
	db	27h, 25h, 73h, 27h, ' needs a temporary for initialization', 0
	db	'Access specifier ', 27h, 25h, 73h, 27h, ' found in a union', 0
	db	27h, 25h, 73h, 27h, ' cannot be declared in an anonymous union'
	db	0, 'Class %s has a constructor and cannot be hidden', 0, 'Friend declarations need a function signature'
	db	0, 'Function ', 27h, 25h, 73h, 27h, ' cannot be static', 0, 'Cannot call '
	db	27h, 'main', 27h, ' from within the program', 0, 'Cannot overload '
	db	27h, 'main', 27h, 0, 'Non-virtual function ', 27h, 25h, 73h, 27h
	db	' declared pure', 0, 'Bad syntax for pure function definition'
	db	0, 'Cannot create a variable for abstract class ', 27h, 25h, 73h
	db	27h, 0, 'Pure function ', 27h, 25h, 73h, 27h, ' not overridden in '
	db	27h, 25h, 73h, 27h, 0, 'Bad virtual function type match for '
	db	27h, 25h, 73h, 27h, 0, 'Ambiguous conversion functions: ', 27h
	db	25h, 73h, 27h, ' and ', 27h, 25h, 73h, 27h, 0, 'Function ', 27h
	db	25h, 73h, 27h, ' should have a prototype', 0, 'Overlays only supported in medium, large, and huge'
	db	' memory models', 0, 'Cannot define a pointer or reference to a referenc'
	db	65h, 0, 'Array of references is not allowed', 0, 'void & is not a valid type'
	db	0, 'Items of type %s need constructors and can', 27h, 't be passed with ...'
	db	0, 27h, 25h, 73h, 27h, ' is not a data member and can', 27h, 't be initialized here'
	db	0, 'Destructor for %s required in conditional expressi', 6Fh, 6Eh
	db	0, 'The value for %s is not within the range of an int', 0, 'Case constant is out of range of the selector'
	db	0, 'Field %s cannot be used without an object', 0, 'Attempting to return a reference to a temporary ob'
	db	'ject', 0, 'Stack overflow', 0, 'Memory reference expected', 0
	db	'Cannot add or subtract relocatable symbols', 0, 'Invalid register combination (e.g. [BP+BX])'
	db	0, 'Invalid combination of opcode and operands', 0, '286/287 instructions not enabled'
	db	0, 'Trying to derive a huge class from the far base ', 27h, 25h
	db	73h, 27h, 0, 'Trying to derive a far class from the huge base '
	db	27h, 25h, 73h, 27h, 0, 'Trying to derive a huge class from the near base '
	db	27h, 25h, 73h, 27h, 0, 'Trying to derive a near class from the huge base '
	db	27h, 25h, 73h, 27h, 0, 'Cannot have a near member in a huge class'
	db	0, 'Cannot use tiny or huge memory model with Windows', 0, 'Cannot have a %s in a local class'
	db	0, 'Reference member ', 27h, 25h, 73h, 27h, ' initialized with a non-reference parameter'
	db	0, 'Cannot call dynamically dispatched function ', 27h, 25h, 73h
	db	27h, 0, 'Cannot use multiple inheritance with DDVT', 27h, 73h
	db	2Eh, 0, 'Matching base class function for ', 27h, 25h, 73h, 27h
	db	' has different dispatch number.', 0, 'Matching base class function for '
	db	27h, 25h, 73h, 27h, ' is not dynamic.', 0, 'Assignment to ', 27h
	db	'this', 27h, ' is obsolete, use X::operator new instead', 0, 'Initializing %s with %s'
	db	0, 27h, 25h, 73h, 27h, ' is both a structure tag and a name, now obsolete'
	db	0, 'Temporary used to initialize ', 27h, 25h, 73h, 27h, 0, 'Temporary used for parameter %ld in call to '
	db	27h, 25h, 73h, 27h, 0, 'Temporary used for parameter ', 27h, 25h
	db	73h, 27h, ' in call to ', 27h, 25h, 73h, 27h, 0, 'Temporary used for parameter %ld'
	db	0, 'Temporary used for parameter ', 27h, 25h, 73h, 27h, 0, 'Both return and return with a value used'
	db	0, 'Constant member ', 27h, 25h, 73h, 27h, ' is not initialized'
	db	0, 'Functions containing %s are not expanded inline', 0, 'Base initialization without a class name is now ob'
	db	'solete', 0, 'Style of function definition is now obsolete', 0
	db	'overload is now unnecessary and obsolete', 0, 'Initialization is only partially bracketed'
	db	0, 'Obsolete syntax; use :: instead', 0, 'Ambiguous operators need parentheses'
	db	0, 'Superfluous & with function', 0, 'Parameter ', 27h, 25h, 73h
	db	27h, ' is never used', 0, 'Restarting compile using assembly'
	db	0, 'Unknown assembler instruction', 0, 'Call to function ', 27h
	db	25h, 73h, 27h, ' with no prototype', 0, 'Call to function with no prototype'
	db	0, 'Constant is long', 0, 'Nonportable pointer comparison', 0
	db	'Possible use of ', 27h, 25h, 73h, 27h, ' before definition', 0
	db	'Constant out of range in comparison', 0, 'Redefinition of ', 27h
	db	25h, 73h, 27h, ' is not identical', 0, 'Possibly incorrect assignment'
	db	0, 'Conversion may lose significant digits', 0, 'No declaration for function '
	db	27h, 25h, 73h, 27h, 0, 'Code has no effect', 0, 27h, 25h, 73h
	db	27h, ' is assigned a value that is never used', 0, 'Ill-formed pragma'
	db	0, 'Suspicious pointer conversion', 0, 'Unreachable code', 0, 'Structure passed by value'
	db	0, 'Void functions may not return a value', 0, 'Hexadecimal value contains more than 3 digits'
	db	0, 'Mixing pointers to signed and unsigned char', 0, 27h, 25h
	db	73h, 27h, ' is declared but never used', 0, 27h, 25h, 73h, 27h
	db	' is declared as both external and static', 0, 'Untyped bit field assumed signed int'
	db	0, 'Declare ', 27h, 25h, 73h, 27h, ' prior to use in prototype'
	db	0, 'Assigning %s to %s', 0, 27h, 25h, 73h, 27h, ' hides virtual function '
	db	27h, 25h, 73h, 27h, 0, 'Non-const function %s called for const object'
	db	0, 'Non-volatile function %s called for volatile objec', 74h, 0
	db	'Array variable ', 27h, 25h, 73h, 27h, ' is near', 0
O095	ends

G1B60E	segment byte public 'CODE'
	db	12h dup (0)	;@1B60E
G1B60E	ends

O056	segment para public 'CODE'
	assume	cs:O056
C0RELINK:	inc	bp	;@1B620
	push	bp	;@1B621
	mov	bp, sp	;@1B622
	push	si	;@1B624
	push	di	;@1B625
	mov	si, word ptr [bp+4]	;@1B626
	mov	es, word ptr ds:[662Ch]	;@1B629
	mov	al, byte ptr es:[si+7]	;@1B62D
	and	al, 0F8h	;@1B631
	or	al, 1	;@1B633
	mov	byte ptr es:[si+7], al	;@1B635
	mov	bx, word ptr ds:[65B4h]	;@1B639
	mov	es, word ptr ds:[7A46h]	;@1B63D
	mov	ax, word ptr es:[bx+4]	;@1B641
	cmp	ax, word ptr ds:[65F8h]	;@1B645
	je	@@5	;@1B649
	mov	es, word ptr ds:[662Ch]	;@1B64B
	mov	bx, word ptr es:[si+2]	;@1B64F
	mov	es, word ptr ds:[7A4Eh]	;@1B653
	mov	di, word ptr es:[bx]	;@1B657
	xor	dx, dx	;@1B65A
	jmp	short @@2	;@1B65C
@@1:	mov	dx, di	;@1B65E
	mov	es, word ptr ds:[662Ch]	;@1B660
	mov	di, word ptr es:[di]	;@1B664
@@2:	cmp	di, si	;@1B667
	jne	@@1	;@1B669
	or	dx, dx	;@1B66B
	jne	@@3	;@1B66D
	mov	es, word ptr ds:[662Ch]	;@1B66F
	mov	ax, word ptr es:[si]	;@1B673
	mov	bx, word ptr es:[si+2]	;@1B676
	mov	es, word ptr ds:[7A4Eh]	;@1B67A
	jmp	short @@4	;@1B67E
@@3:	mov	es, word ptr ds:[662Ch]	;@1B680
	mov	ax, word ptr es:[si]	;@1B684
	mov	bx, dx	;@1B687
@@4:	mov	word ptr es:[bx], ax	;@1B689
	mov	bx, word ptr ds:[65B4h]	;@1B68C
	mov	es, word ptr ds:[7A46h]	;@1B690
	mov	ax, word ptr es:[bx+4]	;@1B694
	mov	es, word ptr ds:[662Ch]	;@1B698
	mov	word ptr es:[si], ax	;@1B69C
	mov	es, word ptr ds:[7A46h]	;@1B69F
	mov	word ptr es:[bx+4], si	;@1B6A3
@@5:	pop	di	;@1B6A7
	pop	si	;@1B6A8
	pop	bp	;@1B6A9
	dec	bp	;@1B6AA
	ret	2	;@1B6AB
C0SELECT:	inc	bp	;@1B6AE
	push	bp	;@1B6AF
	mov	bp, sp	;@1B6B0
	sub	sp, 6	;@1B6B2
	push	si	;@1B6B5
	push	di	;@1B6B6
	mov	di, word ptr [bp+0Eh]	;@1B6B7
	mov	bx, word ptr ds:[65B4h]	;@1B6BA
	mov	es, word ptr ds:[7A46h]	;@1B6BE
	mov	ax, word ptr es:[bx+4]	;@1B6C2
	mov	word ptr [bp-2], ax	;@1B6C6
	cmp	byte ptr ds:[64BCh], 0	;@1B6C9
	je	@@1	;@1B6CE
	push	word ptr [bp+10h]	;@1B6D0
	push	word ptr es:[bx+6]	;@1B6D3
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@1B6D7
	mov	si, ax	;@1B6DC
	or	si, si	;@1B6DE
	je	@@1	;@1B6E0
	mov	es, word ptr ds:[662Ch]	;@1B6E2
	mov	bx, word ptr es:[si+4]	;@1B6E6
	mov	es, word ptr ds:[65B6h]	;@1B6EA
	mov	bx, word ptr es:[bx]	;@1B6EE
	test	byte ptr [bx+9EAh], 40h	;@1B6F1
	je	@@1	;@1B6F6
	mov	es, word ptr ds:[662Ch]	;@1B6F8
	mov	bx, word ptr es:[si+4]	;@1B6FC
	mov	es, word ptr ds:[65B6h]	;@1B700
	test	byte ptr es:[bx+2], 4	;@1B704
	je	@@1	;@1B709
	cmp	word ptr [bp+0Ch], 0	;@1B70B
	jne	@@1	;@1B70F
	mov	ax, 0ADh	;@1B711
	push	ax	;@1B714
	push	word ptr [bp+10h]	;@1B715
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@1B718
@@1:	push	word ptr [bp+10h]	;@1B71D
	push	word ptr [bp-2]	;@1B720
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@1B723
	mov	si, ax	;@1B728
	mov	al, byte ptr ds:[64BCh]	;@1B72A
	mov	ah, 0	;@1B72D
	or	ax, ax	;@1B72F
	jne	@@3	;@1B731
	or	si, si	;@1B733
	jne	@@3	;@1B735
	cmp	word ptr [bp+0Ch], 6	;@1B737
	je	@@2	;@1B73B
	cmp	di, 36h	;@1B73D
	je	@@2	;@1B740
	mov	ax, word ptr [bp-2]	;@1B742
	cmp	ax, word ptr ds:[65F8h]	;@1B745
	jne	@@3	;@1B749
	cmp	di, 82h	;@1B74B
	jne	@@3	;@1B74F
@@2:	push	word ptr [bp+10h]	;@1B751
	mov	ax, 1	;@1B754
	push	ax	;@1B757
	db	9Ah, 61h, 0, 28h, 3	; lcall 0x328, 0x61	;@1B758
	mov	si, ax	;@1B75D
	or	si, si	;@1B75F
	jne	@@3	;@1B761
	push	word ptr [bp+10h]	;@1B763
	xor	ax, ax	;@1B766
	push	ax	;@1B768
	db	9Ah, 61h, 0, 28h, 3	; lcall 0x328, 0x61	;@1B769
	mov	si, ax	;@1B76E
	or	si, si	;@1B770
	je	@@3	;@1B772
	push	si	;@1B774
	call	C0RELINK	;@1B775
@@3:	or	si, si	;@1B778
	jne	@@4	;@1B77A
	jmp	@@20	;@1B77C
@@4:	mov	es, word ptr ds:[662Ch]	;@1B77F
	mov	al, byte ptr es:[si+7]	;@1B783
	mov	ah, 0	;@1B787
	sar	ax, 1	;@1B789
	sar	ax, 1	;@1B78B
	sar	ax, 1	;@1B78D
	mov	word ptr [bp-4], ax	;@1B78F
	cmp	di, 35h	;@1B792
	jne	@@9	;@1B795
	mov	al, byte ptr ds:[64BCh]	;@1B797
	mov	ah, 0	;@1B79A
	or	ax, ax	;@1B79C
	je	@@5	;@1B79E
	jmp	@@20	;@1B7A0
@@5:	cmp	word ptr [bp-4], 3	;@1B7A3
	jne	@@6	;@1B7A7
	jmp	@@20	;@1B7A9
@@6:	cmp	word ptr es:[si+4], 0	;@1B7AC
	jne	@@7	;@1B7B1
	jmp	@@20	;@1B7B3
@@7:	cmp	byte ptr ds:[60E8h], 0	;@1B7B6
	je	@@8	;@1B7BB
	mov	al, byte ptr es:[si+7]	;@1B7BD
	and	al, 7	;@1B7C1
	or	al, 18h	;@1B7C3
	mov	byte ptr es:[si+7], al	;@1B7C5
	jmp	@@20	;@1B7C9
@@8:	mov	ax, 8Ah	;@1B7CC
	push	ax	;@1B7CF
	push	word ptr [bp+10h]	;@1B7D0
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@1B7D3
	jmp	@@20	;@1B7D8
@@9:	mov	ax, word ptr [bp-2]	;@1B7DB
	cmp	ax, word ptr ds:[65F8h]	;@1B7DE
	jne	@@10	;@1B7E2
	cmp	word ptr [bp-4], 1	;@1B7E4
	je	@@11	;@1B7E8
	cmp	word ptr [bp-4], 2	;@1B7EA
	je	@@11	;@1B7EE
@@10:	cmp	word ptr [bp+0Ch], 6	;@1B7F0
	je	@@11	;@1B7F4
	cmp	di, 36h	;@1B7F6
	jne	@@18	;@1B7F9
@@11:	cmp	word ptr [bp+0Ch], 4	;@1B7FB
	je	@@12	;@1B7FF
	cmp	word ptr [bp+0Ch], 3	;@1B801
	jne	@@15	;@1B805
@@12:	mov	word ptr [bp+0Ch], 5	;@1B807
	cmp	word ptr [bp-4], 1	;@1B80C
	jne	@@13	;@1B810
	mov	ax, 82h	;@1B812
	jmp	short @@14	;@1B815
@@13:	mov	ax, 36h	;@1B817
@@14:	mov	di, ax	;@1B81A
@@15:	cmp	di, 35h	;@1B81C
	jne	@@20	;@1B81F
	cmp	word ptr [bp-4], 1	;@1B821
	je	@@16	;@1B825
	cmp	word ptr [bp-4], 2	;@1B827
	jne	@@20	;@1B82B
@@16:	cmp	byte ptr ds:[64BCh], 0	;@1B82D
	je	@@17	;@1B832
	mov	es, word ptr ds:[662Ch]	;@1B834
	mov	bx, word ptr es:[si+4]	;@1B838
	mov	es, word ptr ds:[65B6h]	;@1B83C
	test	byte ptr es:[bx+2], 1	;@1B840
	jne	@@20	;@1B845
@@17:	mov	ax, 180h	;@1B847
	push	ax	;@1B84A
	push	word ptr [bp+10h]	;@1B84B
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@1B84E
	mov	es, word ptr ds:[662Ch]	;@1B853
	mov	al, byte ptr es:[si+7]	;@1B857
	and	al, 7	;@1B85B
	or	al, 18h	;@1B85D
	mov	byte ptr es:[si+7], al	;@1B85F
	jmp	short @@20	;@1B863
@@18:	cmp	di, 39h	;@1B865
	jne	@@19	;@1B868
	cmp	word ptr [bp-4], 5	;@1B86A
	jne	@@19	;@1B86E
	mov	es, word ptr ds:[662Ch]	;@1B870
	cmp	word ptr es:[si+8], 0	;@1B874
	je	@@20	;@1B879
@@19:	xor	si, si	;@1B87B
@@20:	or	si, si	;@1B87D
	je	@@21	;@1B87F
	jmp	@@31	;@1B881
@@21:	les	bx, dword ptr [bp+4]	;@1B884
	mov	byte ptr es:[bx], 1	;@1B887
	push	word ptr [bp+10h]	;@1B88B
	push	word ptr [bp+0Ch]	;@1B88E
	db	9Ah, 4Dh, 0, 28h, 3	; lcall 0x328, 0x4d	;@1B891
	mov	si, ax	;@1B896
	mov	word ptr [bp-6], 5	;@1B898
	cmp	word ptr [bp+0Ch], 3	;@1B89D
	je	@@22	;@1B8A1
	cmp	word ptr [bp+0Ch], 4	;@1B8A3
	jne	@@23	;@1B8A7
@@22:	mov	word ptr [bp-6], 9	;@1B8A9
	jmp	short @@29	;@1B8AE
@@23:	cmp	di, 35h	;@1B8B0
	jne	@@24	;@1B8B3
	cmp	word ptr [bp+0Ch], 6	;@1B8B5
	je	@@24	;@1B8B9
	mov	ax, word ptr [bp-2]	;@1B8BB
	cmp	ax, word ptr ds:[65F8h]	;@1B8BE
	je	@@24	;@1B8C2
	mov	word ptr [bp-6], 4	;@1B8C4
	jmp	short @@29	;@1B8C9
@@24:	cmp	di, 35h	;@1B8CB
	je	@@25	;@1B8CE
	cmp	di, 6Bh	;@1B8D0
	jne	@@26	;@1B8D3
@@25:	mov	word ptr [bp-6], 3	;@1B8D5
	jmp	short @@29	;@1B8DA
@@26:	cmp	di, 36h	;@1B8DC
	je	@@27	;@1B8DF
	cmp	word ptr [bp+0Ch], 6	;@1B8E1
	jne	@@28	;@1B8E5
@@27:	mov	word ptr [bp-6], 2	;@1B8E7
	jmp	short @@29	;@1B8EC
@@28:	mov	ax, word ptr [bp-2]	;@1B8EE
	cmp	ax, word ptr ds:[65F8h]	;@1B8F1
	jne	@@29	;@1B8F5
	mov	word ptr [bp-6], 1	;@1B8F7
@@29:	cmp	word ptr [bp-6], 5	;@1B8FC
	jae	@@30	;@1B900
	mov	al, 1	;@1B902
	push	ax	;@1B904
	db	9Ah, 0D4h, 0, 28h, 3	; lcall 0x328, 0xd4	;@1B905
@@30:	mov	es, word ptr ds:[662Ch]	;@1B90A
	mov	al, byte ptr es:[si+7]	;@1B90E
	and	al, 7	;@1B912
	mov	dl, byte ptr [bp-6]	;@1B914
	and	dl, 1Fh	;@1B917
	shl	dl, 1	;@1B91A
	shl	dl, 1	;@1B91C
	shl	dl, 1	;@1B91E
	or	al, dl	;@1B920
	mov	byte ptr es:[si+7], al	;@1B922
	jmp	short @@32	;@1B926
@@31:	les	bx, dword ptr [bp+4]	;@1B928
	mov	byte ptr es:[bx], 0	;@1B92B
@@32:	les	bx, dword ptr [bp+8]	;@1B92F
	mov	word ptr es:[bx], si	;@1B932
	pop	di	;@1B935
	pop	si	;@1B936
	mov	sp, bp	;@1B937
	pop	bp	;@1B939
	dec	bp	;@1B93A
	ret	0Eh	;@1B93B
L1B93E:	push	bp	;@1B93E
	mov	bp, sp	;@1B93F
	push	si	;@1B941
	push	di	;@1B942
	mov	si, word ptr [bp+0Ch]	;@1B943
	mov	di, word ptr [bp+8]	;@1B946
	mov	es, word ptr ds:[662Ch]	;@1B949
	mov	word ptr es:[si+4], di	;@1B94D
	mov	al, byte ptr es:[si+7]	;@1B951
	and	al, 7	;@1B955
	push	ax	;@1B957
	cmp	word ptr [bp+6], 35h	;@1B958
	je	@@1	;@1B95C
	cmp	word ptr [bp+6], 6Bh	;@1B95E
	jne	@@2	;@1B962
@@1:	mov	al, 3	;@1B964
	jmp	short @@3	;@1B966
@@2:	mov	al, 2	;@1B968
@@3:	and	al, 1Fh	;@1B96A
	shl	al, 1	;@1B96C
	shl	al, 1	;@1B96E
	shl	al, 1	;@1B970
	pop	dx	;@1B972
	or	dl, al	;@1B973
	mov	es, word ptr ds:[662Ch]	;@1B975
	mov	byte ptr es:[si+7], dl	;@1B979
	mov	es, word ptr ds:[65B6h]	;@1B97D
	cmp	byte ptr es:[di+0Bh], 2	;@1B981
	jne	@@4	;@1B986
	mov	es, word ptr ds:[662Ch]	;@1B988
	or	byte ptr es:[si+6], 40h	;@1B98C
@@4:	mov	es, word ptr ds:[65B6h]	;@1B991
	test	byte ptr es:[di+0Ch], 1	;@1B995
	je	@@5	;@1B99A
	mov	es, word ptr ds:[662Ch]	;@1B99C
	or	byte ptr es:[si+6], 80h	;@1B9A0
@@5:	cmp	byte ptr ds:[64BCh], 0	;@1B9A5
	je	@@10	;@1B9AA
	mov	es, word ptr ds:[662Ch]	;@1B9AC
	mov	word ptr es:[si+15h], 0	;@1B9B0
	mov	al, byte ptr es:[si+0Ch]	;@1B9B6
	and	al, 0FCh	;@1B9BA
	push	ax	;@1B9BC
	cmp	word ptr [bp+6], 6Bh	;@1B9BD
	jne	@@6	;@1B9C1
	mov	al, 1	;@1B9C3
	jmp	short @@7	;@1B9C5
@@6:	mov	al, 0	;@1B9C7
@@7:	and	al, 3	;@1B9C9
	pop	dx	;@1B9CB
	or	dl, al	;@1B9CC
	mov	es, word ptr ds:[662Ch]	;@1B9CE
	mov	byte ptr es:[si+0Ch], dl	;@1B9D2
	cmp	word ptr ds:[669Ah], 0	;@1B9D6
	jne	@@8	;@1B9DB
	mov	ax, 1	;@1B9DD
	jmp	short @@9	;@1B9E0
@@8:	mov	ax, word ptr ds:[669Ah]	;@1B9E2
@@9:	mov	es, word ptr ds:[662Ch]	;@1B9E5
	mov	word ptr es:[si+11h], ax	;@1B9E9
	mov	ax, word ptr [bp+0Ah]	;@1B9ED
	mov	word ptr es:[si+0Fh], ax	;@1B9F0
@@10:	mov	es, word ptr ds:[662Ch]	;@1B9F4
	mov	ax, word ptr es:[si+2]	;@1B9F8
	cmp	ax, word ptr ds:[65D6h]	;@1B9FC
	jne	@@13	;@1BA00
	cmp	word ptr ds:[6654h], 0	;@1BA02
	jne	@@13	;@1BA07
	cmp	byte ptr ds:[64BCh], 0	;@1BA09
	je	@@11	;@1BA0E
	mov	word ptr es:[si+11h], 2	;@1BA10
@@11:	cmp	byte ptr ds:[60E8h], 0	;@1BA16
	je	@@12	;@1BA1B
	mov	es, word ptr ds:[65B6h]	;@1BA1D
	mov	bx, word ptr es:[di+7]	;@1BA21
	cmp	word ptr es:[bx], 0Ch	;@1BA25
	je	@@13	;@1BA29
@@12:	mov	es, word ptr ds:[65B6h]	;@1BA2B
	push	word ptr es:[di+7]	;@1BA2F
	push	word ptr ds:[60E4h]	;@1BA33
	mov	ax, 1	;@1BA37
	push	ax	;@1BA3A
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@1BA3B
	mov	ah, 0	;@1BA40
	or	ax, ax	;@1BA42
	jne	@@13	;@1BA44
	mov	ax, 8Bh	;@1BA46
	push	ax	;@1BA49
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1BA4A
@@13:	pop	di	;@1BA4F
	pop	si	;@1BA50
	pop	bp	;@1BA51
	retf	8	;@1BA52
L1BA55:	push	bp	;@1BA55
	mov	bp, sp	;@1BA56
	sub	sp, 0Ah	;@1BA58
	push	si	;@1BA5B
	push	di	;@1BA5C
	mov	di, word ptr [bp+12h]	;@1BA5D
	mov	si, word ptr [bp+0Ch]	;@1BA60
	mov	word ptr [bp-8], 0	;@1BA63
	mov	es, word ptr ds:[65B6h]	;@1BA68
	mov	ax, word ptr es:[di+9]	;@1BA6C
	mov	word ptr [bp-0Ah], ax	;@1BA70
	test	byte ptr es:[di+0Ch], 8	;@1BA73
	je	@@1	;@1BA78
	mov	ax, 1	;@1BA7A
	jmp	short @@2	;@1BA7D
@@1:	xor	ax, ax	;@1BA7F
@@2:	mov	byte ptr [bp-1], al	;@1BA81
	mov	es, word ptr ds:[65B6h]	;@1BA84
	mov	ax, word ptr es:[di+7]	;@1BA88
	mov	word ptr [bp-6], ax	;@1BA8C
	mov	bx, word ptr [bp-6]	;@1BA8F
	cmp	word ptr es:[bx], 11h	;@1BA92
	je	@@3	;@1BA96
	cmp	word ptr es:[bx], 12h	;@1BA98
	jne	@@4	;@1BA9C
@@3:	mov	ax, 84h	;@1BA9E
	push	ax	;@1BAA1
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1BAA2
	jmp	short @@5	;@1BAA7
@@4:	cmp	byte ptr ds:[64BCh], 0	;@1BAA9
	je	@@5	;@1BAAE
	mov	es, word ptr ds:[65B6h]	;@1BAB0
	mov	bx, word ptr [bp-6]	;@1BAB4
	mov	bx, word ptr es:[bx]	;@1BAB7
	test	byte ptr [bx+9EAh], 40h	;@1BABA
	je	@@5	;@1BABF
	mov	bx, word ptr [bp-6]	;@1BAC1
	mov	bx, word ptr es:[bx+5]	;@1BAC4
	mov	es, word ptr ds:[615Ah]	;@1BAC8
	test	word ptr es:[bx+18h], 80h	;@1BACC
	je	@@5	;@1BAD2
	mov	ax, 11Ah	;@1BAD4
	push	ax	;@1BAD7
	push	word ptr [bp-6]	;@1BAD8
	db	9Ah, 48h, 0, 0C8h, 2	; lcall 0x2c8, 0x48	;@1BADB
	push	dx	;@1BAE0
	push	ax	;@1BAE1
	xor	ax, ax	;@1BAE2
	xor	dx, dx	;@1BAE4
	push	ax	;@1BAE6
	push	dx	;@1BAE7
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@1BAE8
@@5:	or	si, si	;@1BAED
	je	@@8	;@1BAEF
	les	bx, dword ptr [bp+0Eh]	;@1BAF1
	mov	bx, word ptr es:[bx]	;@1BAF4
	mov	es, word ptr ds:[662Ch]	;@1BAF7
	cmp	word ptr es:[bx+4], 0	;@1BAFB
	je	@@6	;@1BB00
	les	bx, dword ptr [bp+0Eh]	;@1BB02
	mov	bx, word ptr es:[bx]	;@1BB05
	mov	es, word ptr ds:[662Ch]	;@1BB08
	mov	bx, word ptr es:[bx+4]	;@1BB0C
	mov	es, word ptr ds:[65B6h]	;@1BB10
	cmp	word ptr es:[bx], 12h	;@1BB14
	jne	@@7	;@1BB18
@@6:	les	bx, dword ptr [bp+0Eh]	;@1BB1A
	mov	bx, word ptr es:[bx]	;@1BB1D
	mov	es, word ptr ds:[662Ch]	;@1BB20
	mov	al, byte ptr es:[bx+7]	;@1BB24
	mov	ah, 0	;@1BB28
	sar	ax, 1	;@1BB2A
	sar	ax, 1	;@1BB2C
	sar	ax, 1	;@1BB2E
	cmp	ax, 8	;@1BB30
	jne	@@8	;@1BB33
@@7:	les	bx, dword ptr [bp+0Eh]	;@1BB35
	mov	bx, word ptr es:[bx]	;@1BB38
	mov	es, word ptr ds:[662Ch]	;@1BB3B
	push	word ptr es:[bx+2]	;@1BB3F
	mov	ax, 6	;@1BB43
	push	ax	;@1BB46
	db	9Ah, 0B6h, 0, 28h, 3	; lcall 0x328, 0xb6	;@1BB47
	les	bx, dword ptr [bp+0Eh]	;@1BB4C
	mov	word ptr es:[bx], ax	;@1BB4F
@@8:	les	bx, dword ptr [bp+0Eh]	;@1BB52
	cmp	word ptr es:[bx], si	;@1BB55
	je	@@9	;@1BB58
	push	word ptr es:[bx]	;@1BB5A
	push	word ptr [bp+14h]	;@1BB5D
	push	di	;@1BB60
	push	word ptr [bp+0Ah]	;@1BB61
	push	cs	;@1BB64
	call	L1B93E	;@1BB65
@@9:	cmp	byte ptr ds:[64BCh], 0	;@1BB68
	je	@@10	;@1BB6D
	les	bx, dword ptr [bp+0Eh]	;@1BB6F
	mov	bx, word ptr es:[bx]	;@1BB72
	mov	es, word ptr ds:[662Ch]	;@1BB75
	cmp	word ptr es:[bx+0Fh], 0	;@1BB79
	je	@@10	;@1BB7E
	les	bx, dword ptr [bp+0Eh]	;@1BB80
	push	word ptr es:[bx]	;@1BB83
	push	di	;@1BB86
	db	9Ah, 43h, 0, 0B8h, 3	; lcall 0x3b8, 0x43	;@1BB87
@@10:	or	si, si	;@1BB8C
	jne	@@15	;@1BB8E
	les	bx, dword ptr [bp+6]	;@1BB90
	mov	byte ptr es:[bx], 0	;@1BB93
	jmp	short @@14	;@1BB97
@@11:	mov	bx, word ptr [bp-0Ah]	;@1BB99
	mov	es, word ptr ds:[6644h]	;@1BB9C
	cmp	word ptr es:[bx+8], 0	;@1BBA0
	je	@@12	;@1BBA5
	inc	word ptr [bp-8]	;@1BBA7
	jmp	short @@13	;@1BBAA
@@12:	cmp	word ptr [bp-8], 0	;@1BBAC
	je	@@13	;@1BBB0
	mov	ax, 7Ah	;@1BBB2
	push	ax	;@1BBB5
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1BBB6
	jmp	@@22	;@1BBBB
@@13:	mov	es, word ptr ds:[6644h]	;@1BBBE
	mov	bx, word ptr [bp-0Ah]	;@1BBC2
	mov	ax, word ptr es:[bx]	;@1BBC5
	mov	word ptr [bp-0Ah], ax	;@1BBC8
@@14:	cmp	word ptr [bp-0Ah], 0	;@1BBCB
	jne	@@11	;@1BBCF
	jmp	@@22	;@1BBD1
@@15:	mov	es, word ptr ds:[662Ch]	;@1BBD4
	mov	ax, word ptr es:[si+4]	;@1BBD8
	mov	word ptr [bp-4], ax	;@1BBDC
	cmp	si, word ptr ds:[6598h]	;@1BBDF
	jne	@@16	;@1BBE3
	jmp	short @@17	;@1BBE5
@@16:	cmp	word ptr [bp-4], 0	;@1BBE7
	jne	@@18	;@1BBEB
	mov	es, word ptr ds:[662Ch]	;@1BBED
	mov	al, byte ptr es:[si+7]	;@1BBF1
	mov	ah, 0	;@1BBF5
	sar	ax, 1	;@1BBF7
	sar	ax, 1	;@1BBF9
	sar	ax, 1	;@1BBFB
	cmp	ax, 0Ah	;@1BBFD
	jne	@@18	;@1BC00
	mov	word ptr es:[si+4], di	;@1BC02
@@17:	les	bx, dword ptr [bp+6]	;@1BC06
	mov	byte ptr es:[bx], 0	;@1BC09
	jmp	@@22	;@1BC0D
@@18:	mov	es, word ptr ds:[65B6h]	;@1BC10
	mov	bx, word ptr [bp-4]	;@1BC14
	cmp	word ptr es:[bx], 12h	;@1BC17
	jne	@@21	;@1BC1B
	cmp	byte ptr ds:[64BCh], 0	;@1BC1D
	je	@@19	;@1BC22
	push	si	;@1BC24
	push	di	;@1BC25
	push	word ptr ds:[669Ah]	;@1BC26
	push	word ptr [bp+10h]	;@1BC2A
	push	word ptr [bp+0Eh]	;@1BC2D
	push	word ptr [bp+8]	;@1BC30
	push	word ptr [bp+6]	;@1BC33
	db	9Ah, 34h, 0, 0B8h, 3	; lcall 0x3b8, 0x34	;@1BC36
	jmp	short @@22	;@1BC3B
@@19:	les	bx, dword ptr [bp+6]	;@1BC3D
	mov	byte ptr es:[bx], 0	;@1BC40
	mov	al, byte ptr [bp-1]	;@1BC44
	mov	ah, 0	;@1BC47
	or	ax, ax	;@1BC49
	jne	@@20	;@1BC4B
	mov	es, word ptr ds:[662Ch]	;@1BC4D
	mov	al, byte ptr es:[si+6]	;@1BC51
	mov	ah, 0	;@1BC55
	test	ax, 2	;@1BC57
	jne	@@20	;@1BC5A
	mov	ax, word ptr ds:[65B4h]	;@1BC5C
	cmp	ax, word ptr ds:[65DCh]	;@1BC5F
	jne	@@20	;@1BC63
	mov	word ptr es:[si+4], di	;@1BC65
@@20:	push	di	;@1BC69
	push	word ptr [bp-4]	;@1BC6A
	xor	ax, ax	;@1BC6D
	push	ax	;@1BC6F
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@1BC70
	mov	ah, 0	;@1BC75
	or	ax, ax	;@1BC77
	jne	@@22	;@1BC79
	mov	ax, 41h	;@1BC7B
	push	ax	;@1BC7E
	mov	es, word ptr ds:[662Ch]	;@1BC7F
	push	word ptr es:[si+2]	;@1BC83
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@1BC87
	jmp	short @@22	;@1BC8C
@@21:	mov	ax, 0ADh	;@1BC8E
	push	ax	;@1BC91
	mov	es, word ptr ds:[662Ch]	;@1BC92
	push	word ptr es:[si+2]	;@1BC96
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@1BC9A
@@22:	pop	di	;@1BC9F
	pop	si	;@1BCA0
	mov	sp, bp	;@1BCA1
	pop	bp	;@1BCA3
	retf	10h	;@1BCA4
L1BCA7:	push	bp	;@1BCA7
	mov	bp, sp	;@1BCA8
	sub	sp, 6	;@1BCAA
	push	si	;@1BCAD
	push	di	;@1BCAE
	mov	di, word ptr [bp+14h]	;@1BCAF
	mov	si, word ptr [bp+0Eh]	;@1BCB2
	cmp	si, 82h	;@1BCB5
	je	@@1	;@1BCB9
	cmp	si, 6Eh	;@1BCBB
	jne	@@2	;@1BCBE
@@1:	mov	si, 36h	;@1BCC0
@@2:	cmp	si, 36h	;@1BCC3
	je	@@3	;@1BCC6
	cmp	si, 35h	;@1BCC8
	je	@@3	;@1BCCB
	cmp	si, 6Bh	;@1BCCD
	je	@@3	;@1BCD0
	mov	ax, 83h	;@1BCD2
	push	ax	;@1BCD5
	mov	bx, si	;@1BCD6
	shl	bx, 1	;@1BCD8
	push	word ptr [bx+639Eh]	;@1BCDA
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@1BCDE
@@3:	push	word ptr [bp+12h]	;@1BCE3
	push	si	;@1BCE6
	mov	ax, 6	;@1BCE7
	push	ax	;@1BCEA
	push	ss	;@1BCEB
	lea	ax, [bp-6]	;@1BCEC
	push	ax	;@1BCEF
	push	word ptr [bp+8]	;@1BCF0
	push	word ptr [bp+6]	;@1BCF3
	call	C0SELECT	;@1BCF6
	les	bx, dword ptr [bp+6]	;@1BCF9
	cmp	byte ptr es:[bx], 0	;@1BCFC
	je	@@4	;@1BD00
	xor	ax, ax	;@1BD02
	jmp	short @@5	;@1BD04
@@4:	mov	ax, word ptr [bp-6]	;@1BD06
@@5:	mov	word ptr [bp-2], ax	;@1BD09
	push	word ptr [bp+10h]	;@1BD0C
	push	di	;@1BD0F
	push	ss	;@1BD10
	lea	ax, [bp-6]	;@1BD11
	push	ax	;@1BD14
	push	word ptr [bp-2]	;@1BD15
	push	si	;@1BD18
	push	ss	;@1BD19
	lea	ax, [bp-3]	;@1BD1A
	push	ax	;@1BD1D
	push	cs	;@1BD1E
	call	L1BA55	;@1BD1F
	cmp	byte ptr ds:[64BCh], 0	;@1BD22
	je	@@7	;@1BD27
	mov	bx, word ptr [bp-6]	;@1BD29
	mov	es, word ptr ds:[662Ch]	;@1BD2C
	cmp	word ptr es:[bx+4], 0	;@1BD30
	jne	@@6	;@1BD35
	push	word ptr [bp-6]	;@1BD37
	push	word ptr [bp+10h]	;@1BD3A
	push	di	;@1BD3D
	push	si	;@1BD3E
	push	cs	;@1BD3F
	call	L1B93E	;@1BD40
	mov	byte ptr [bp-3], 1	;@1BD43
	jmp	short @@7	;@1BD47
@@6:	cmp	byte ptr [bp-3], 0	;@1BD49
	je	@@7	;@1BD4D
	push	word ptr [bp+12h]	;@1BD4F
	mov	ax, 6	;@1BD52
	push	ax	;@1BD55
	db	9Ah, 0B6h, 0, 28h, 3	; lcall 0x328, 0xb6	;@1BD56
	mov	word ptr [bp-6], ax	;@1BD5B
	push	word ptr [bp-6]	;@1BD5E
	push	word ptr [bp+10h]	;@1BD61
	push	di	;@1BD64
	push	si	;@1BD65
	push	cs	;@1BD66
	call	L1B93E	;@1BD67
	mov	bx, word ptr [bp-2]	;@1BD6A
	mov	es, word ptr ds:[662Ch]	;@1BD6D
	mov	ax, word ptr es:[bx+13h]	;@1BD71
	mov	bx, word ptr [bp-6]	;@1BD75
	mov	word ptr es:[bx+13h], ax	;@1BD78
	mov	bx, word ptr [bp-2]	;@1BD7C
	mov	ax, word ptr [bp-6]	;@1BD7F
	mov	word ptr es:[bx+13h], ax	;@1BD82
@@7:	mov	bx, word ptr [bp-6]	;@1BD86
	mov	es, word ptr ds:[662Ch]	;@1BD89
	or	word ptr es:[bx+0Ah], 80h	;@1BD8D
	les	bx, dword ptr [bp+0Ah]	;@1BD93
	mov	ax, word ptr [bp-6]	;@1BD96
	mov	word ptr es:[bx], ax	;@1BD99
	pop	di	;@1BD9C
	pop	si	;@1BD9D
	mov	sp, bp	;@1BD9E
	pop	bp	;@1BDA0
	retf	10h	;@1BDA1
L1BDA4:	push	bp	;@1BDA4
	mov	bp, sp	;@1BDA5
	push	si	;@1BDA7
	push	di	;@1BDA8
	mov	di, word ptr [bp+0Ch]	;@1BDA9
	push	word ptr [bp+6]	;@1BDAC
	mov	bx, word ptr ds:[65B4h]	;@1BDAF
	mov	es, word ptr ds:[7A46h]	;@1BDB3
	push	word ptr es:[bx+4]	;@1BDB7
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@1BDBB
	mov	si, ax	;@1BDC0
	cmp	byte ptr ds:[64BCh], 0	;@1BDC2
	je	@@1	;@1BDC7
	or	si, si	;@1BDC9
	jne	@@1	;@1BDCB
	push	word ptr [bp+6]	;@1BDCD
	mov	bx, word ptr ds:[65B4h]	;@1BDD0
	mov	es, word ptr ds:[7A46h]	;@1BDD4
	push	word ptr es:[bx+6]	;@1BDD8
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@1BDDC
	mov	si, ax	;@1BDE1
@@1:	or	si, si	;@1BDE3
	jne	@@4	;@1BDE5
	push	word ptr [bp+6]	;@1BDE7
	mov	ax, 1	;@1BDEA
	push	ax	;@1BDED
	db	9Ah, 4Dh, 0, 28h, 3	; lcall 0x328, 0x4d	;@1BDEE
	mov	si, ax	;@1BDF3
	mov	es, word ptr ds:[662Ch]	;@1BDF5
	mov	word ptr es:[si+4], di	;@1BDF9
	mov	al, byte ptr es:[si+7]	;@1BDFD
	and	al, 7	;@1BE01
	or	al, 40h	;@1BE03
	mov	byte ptr es:[si+7], al	;@1BE05
	cmp	byte ptr ds:[64BCh], 0	;@1BE09
	jne	@@2	;@1BE0E
	jmp	@@7	;@1BE10
@@2:	mov	es, word ptr ds:[65B6h]	;@1BE13
	mov	bx, word ptr es:[di]	;@1BE17
	test	byte ptr [bx+9EAh], 40h	;@1BE1A
	jne	@@3	;@1BE1F
	jmp	@@7	;@1BE21
@@3:	mov	bx, word ptr es:[di+5]	;@1BE24
	mov	es, word ptr ds:[615Ah]	;@1BE28
	mov	bx, word ptr es:[bx+6]	;@1BE2C
	mov	es, word ptr ds:[662Ch]	;@1BE30
	cmp	word ptr es:[bx+2], 0	;@1BE34
	jne	@@7	;@1BE39
	mov	es, word ptr ds:[65B6h]	;@1BE3B
	mov	bx, word ptr es:[di+5]	;@1BE3F
	mov	es, word ptr ds:[615Ah]	;@1BE43
	mov	bx, word ptr es:[bx+6]	;@1BE47
	mov	es, word ptr ds:[662Ch]	;@1BE4B
	mov	ax, word ptr [bp+6]	;@1BE4F
	mov	word ptr es:[bx+2], ax	;@1BE52
	jmp	short @@7	;@1BE56
@@4:	mov	es, word ptr ds:[662Ch]	;@1BE58
	mov	al, byte ptr es:[si+7]	;@1BE5C
	mov	ah, 0	;@1BE60
	sar	ax, 1	;@1BE62
	sar	ax, 1	;@1BE64
	sar	ax, 1	;@1BE66
	cmp	ax, 8	;@1BE68
	je	@@5	;@1BE6B
	mov	al, byte ptr es:[si+7]	;@1BE6D
	mov	ah, 0	;@1BE71
	sar	ax, 1	;@1BE73
	sar	ax, 1	;@1BE75
	sar	ax, 1	;@1BE77
	cmp	ax, 0Bh	;@1BE79
	jne	@@6	;@1BE7C
	mov	al, byte ptr ds:[64BCh]	;@1BE7E
	mov	ah, 0	;@1BE81
	or	ax, ax	;@1BE83
	je	@@6	;@1BE85
@@5:	mov	es, word ptr ds:[662Ch]	;@1BE87
	push	word ptr es:[si+4]	;@1BE8B
	push	di	;@1BE8F
	xor	ax, ax	;@1BE90
	push	ax	;@1BE92
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@1BE93
	mov	ah, 0	;@1BE98
	or	ax, ax	;@1BE9A
	jne	@@7	;@1BE9C
@@6:	mov	ax, 0ADh	;@1BE9E
	push	ax	;@1BEA1
	push	word ptr [bp+6]	;@1BEA2
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@1BEA5
@@7:	mov	ax, si	;@1BEAA
	add	ax, 8	;@1BEAC
	push	word ptr ds:[662Ch]	;@1BEAF
	push	ax	;@1BEB3
	mov	es, word ptr ds:[65B6h]	;@1BEB4
	mov	bx, word ptr es:[di]	;@1BEB8
	test	byte ptr [bx+9EAh], 14h	;@1BEBB
	je	@@8	;@1BEC0
	mov	ax, 65EAh	;@1BEC2
	mov	dx, ds	;@1BEC5
	jmp	short @@9	;@1BEC7
@@8:	lea	ax, [bp+8]	;@1BEC9
	mov	dx, ss	;@1BECC
@@9:	push	dx	;@1BECE
	push	ax	;@1BECF
	mov	cx, 3	;@1BED0
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@1BED3
	pop	di	;@1BED8
	pop	si	;@1BED9
	pop	bp	;@1BEDA
	retf	8	;@1BEDB
C0FINAL:	push	bp	;@1BEDE
	mov	bp, sp	;@1BEDF
	push	si	;@1BEE1
	push	di	;@1BEE2
	mov	si, word ptr [bp+6]	;@1BEE3
	mov	es, word ptr ds:[662Ch]	;@1BEE6
	mov	al, byte ptr es:[si+7]	;@1BEEA
	and	al, 7	;@1BEEE
	or	al, 10h	;@1BEF0
	mov	byte ptr es:[si+7], al	;@1BEF2
	push	si	;@1BEF6
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1BEF7
	mov	di, ax	;@1BEFC
	push	di	;@1BEFE
	mov	ax, 80h	;@1BEFF
	push	ax	;@1BF02
	db	9Ah, 84h, 0, 28h, 3	; lcall 0x328, 0x84	;@1BF03
	mov	es, word ptr ds:[662Ch]	;@1BF08
	mov	bx, word ptr es:[si+4]	;@1BF0C
	mov	es, word ptr ds:[65B6h]	;@1BF10
	cmp	word ptr es:[bx], 11h	;@1BF14
	jne	@@1	;@1BF18
	mov	es, word ptr ds:[662Ch]	;@1BF1A
	mov	bx, word ptr es:[si+4]	;@1BF1E
	mov	es, word ptr ds:[65B6h]	;@1BF22
	test	byte ptr es:[bx+2], 40h	;@1BF26
	je	@@1	;@1BF2B
	push	di	;@1BF2D
	mov	ax, 10h	;@1BF2E
	push	ax	;@1BF31
	db	9Ah, 84h, 0, 28h, 3	; lcall 0x328, 0x84	;@1BF32
	push	di	;@1BF37
	mov	ax, 4	;@1BF38
	push	ax	;@1BF3B
	db	9Ah, 70h, 0, 28h, 3	; lcall 0x328, 0x70	;@1BF3C
	mov	es, word ptr ds:[662Ch]	;@1BF41
	or	byte ptr es:[si+6], 80h	;@1BF45
@@1:	pop	di	;@1BF4A
	pop	si	;@1BF4B
	pop	bp	;@1BF4C
	retf	2	;@1BF4D
L1BF50:	push	bp	;@1BF50
	mov	bp, sp	;@1BF51
	sub	sp, 0Eh	;@1BF53
	push	si	;@1BF56
	push	di	;@1BF57
	mov	si, word ptr [bp+10h]	;@1BF58
	mov	word ptr [bp-4], 5	;@1BF5B
	cmp	byte ptr ds:[64BCh], 0	;@1BF60
	je	@@4	;@1BF65
	mov	es, word ptr ds:[65B6h]	;@1BF67
	test	byte ptr es:[si+2], 1	;@1BF6B
	je	@@4	;@1BF70
	cmp	word ptr [bp+0Ch], 82h	;@1BF72
	je	@@1	;@1BF77
	cmp	word ptr [bp+0Ch], 35h	;@1BF79
	jne	@@4	;@1BF7D
@@1:	mov	word ptr [bp+0Ch], 35h	;@1BF7F
	cmp	byte ptr [bp+0Ah], 0	;@1BF84
	je	@@3	;@1BF88
	mov	es, word ptr ds:[65B6h]	;@1BF8A
	mov	bx, word ptr es:[si]	;@1BF8E
	test	byte ptr [bx+9EAh], 1	;@1BF91
	je	@@2	;@1BF96
	mov	word ptr [bp-4], 3	;@1BF98
	jmp	short @@4	;@1BF9D
@@2:	mov	es, word ptr ds:[65B6h]	;@1BF9F
	mov	bx, word ptr es:[si]	;@1BFA3
	test	byte ptr [bx+9EAh], 2	;@1BFA6
	je	@@4	;@1BFAB
	mov	word ptr [bp-4], 4	;@1BFAD
	jmp	short @@4	;@1BFB2
@@3:	mov	ax, 0D5h	;@1BFB4
	push	ax	;@1BFB7
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1BFB8
@@4:	push	si	;@1BFBD
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1BFBE
	or	ax, dx	;@1BFC3
	je	@@5	;@1BFC5
	jmp	@@11	;@1BFC7
@@5:	mov	es, word ptr ds:[65B6h]	;@1BFCA
	cmp	word ptr es:[si], 11h	;@1BFCE
	jne	@@6	;@1BFD2
	mov	ax, word ptr es:[si+7]	;@1BFD4
	jmp	short @@7	;@1BFD8
@@6:	mov	ax, si	;@1BFDA
@@7:	mov	word ptr [bp-0Eh], ax	;@1BFDC
	push	word ptr [bp-0Eh]	;@1BFDF
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1BFE2
	or	ax, dx	;@1BFE7
	jne	@@11	;@1BFE9
	jmp	short @@9	;@1BFEB
@@8:	mov	bx, word ptr [bp-0Eh]	;@1BFED
	mov	es, word ptr ds:[65B6h]	;@1BFF0
	mov	ax, word ptr es:[bx+7]	;@1BFF4
	mov	word ptr [bp-0Eh], ax	;@1BFF8
@@9:	mov	es, word ptr ds:[65B6h]	;@1BFFB
	mov	bx, word ptr [bp-0Eh]	;@1BFFF
	cmp	word ptr es:[bx], 11h	;@1C002
	je	@@8	;@1C006
	mov	bx, word ptr es:[bx]	;@1C008
	test	byte ptr [bx+9EAh], 40h	;@1C00B
	je	@@10	;@1C010
	push	word ptr [bp-0Eh]	;@1C012
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1C015
	or	ax, dx	;@1C01A
	jne	@@10	;@1C01C
	cmp	word ptr [bp+0Ch], 36h	;@1C01E
	je	@@11	;@1C022
	mov	ax, 10Bh	;@1C024
	push	ax	;@1C027
	mov	bx, word ptr [bp-0Eh]	;@1C028
	mov	es, word ptr ds:[65B6h]	;@1C02B
	mov	bx, word ptr es:[bx+5]	;@1C02F
	mov	es, word ptr ds:[615Ah]	;@1C033
	mov	bx, word ptr es:[bx+6]	;@1C037
	mov	es, word ptr ds:[662Ch]	;@1C03B
	push	word ptr es:[bx+2]	;@1C03F
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@1C043
	jmp	short @@11	;@1C048
@@10:	mov	ax, 109h	;@1C04A
	push	ax	;@1C04D
	push	word ptr [bp+0Eh]	;@1C04E
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@1C051
@@11:	cmp	byte ptr ds:[64BCh], 0	;@1C056
	je	@@14	;@1C05B
	mov	es, word ptr ds:[65B6h]	;@1C05D
	test	byte ptr es:[si+2], 4	;@1C061
	je	@@14	;@1C066
	mov	word ptr [bp-0Eh], si	;@1C068
	jmp	short @@13	;@1C06B
@@12:	mov	bx, word ptr [bp-0Eh]	;@1C06D
	mov	es, word ptr ds:[65B6h]	;@1C070
	mov	ax, word ptr es:[bx+7]	;@1C074
	mov	word ptr [bp-0Eh], ax	;@1C078
@@13:	mov	es, word ptr ds:[65B6h]	;@1C07B
	mov	bx, word ptr [bp-0Eh]	;@1C07F
	cmp	word ptr es:[bx], 11h	;@1C082
	je	@@12	;@1C086
	mov	bx, word ptr es:[bx+5]	;@1C088
	mov	es, word ptr ds:[615Ah]	;@1C08C
	test	word ptr es:[bx+18h], 80h	;@1C090
	je	@@14	;@1C096
	mov	ax, 11Ah	;@1C098
	push	ax	;@1C09B
	push	word ptr [bp-0Eh]	;@1C09C
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@1C09F
	push	dx	;@1C0A4
	push	ax	;@1C0A5
	xor	ax, ax	;@1C0A6
	xor	dx, dx	;@1C0A8
	push	ax	;@1C0AA
	push	dx	;@1C0AB
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@1C0AC
@@14:	push	word ptr [bp+0Eh]	;@1C0B1
	push	word ptr [bp+0Ch]	;@1C0B4
	push	word ptr [bp-4]	;@1C0B7
	push	ss	;@1C0BA
	lea	ax, [bp-6]	;@1C0BB
	push	ax	;@1C0BE
	push	ss	;@1C0BF
	lea	ax, [bp-1]	;@1C0C0
	push	ax	;@1C0C3
	call	C0SELECT	;@1C0C4
	cmp	word ptr [bp-4], 5	;@1C0C7
	je	@@16	;@1C0CB
	mov	bx, word ptr [bp-6]	;@1C0CD
	mov	es, word ptr ds:[662Ch]	;@1C0D0
	mov	al, byte ptr es:[bx+7]	;@1C0D4
	mov	ah, 0	;@1C0D8
	sar	ax, 1	;@1C0DA
	sar	ax, 1	;@1C0DC
	sar	ax, 1	;@1C0DE
	cmp	ax, 9	;@1C0E0
	jne	@@16	;@1C0E3
	mov	al, byte ptr [bp-1]	;@1C0E5
	mov	ah, 0	;@1C0E8
	or	ax, ax	;@1C0EA
	jne	@@15	;@1C0EC
	mov	ax, 105h	;@1C0EE
	push	ax	;@1C0F1
	push	word ptr [bp+0Eh]	;@1C0F2
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@1C0F5
	jmp	@@80	;@1C0FA
@@15:	jmp	@@80	;@1C0FD
@@16:	mov	bx, word ptr [bp-6]	;@1C100
	mov	es, word ptr ds:[662Ch]	;@1C103
	mov	al, byte ptr es:[bx+7]	;@1C107
	mov	ah, 0	;@1C10B
	sar	ax, 1	;@1C10D
	sar	ax, 1	;@1C10F
	sar	ax, 1	;@1C111
	mov	di, ax	;@1C113
	cmp	byte ptr [bp-1], 0	;@1C115
	jne	@@17	;@1C119
	jmp	@@57	;@1C11B
@@17:	mov	word ptr es:[bx+4], si	;@1C11E
	mov	es, word ptr ds:[65B6h]	;@1C122
	mov	bx, word ptr es:[si]	;@1C126
	test	byte ptr [bx+9EAh], 14h	;@1C129
	je	@@18	;@1C12E
	test	byte ptr es:[si+2], 20h	;@1C130
	je	@@18	;@1C135
	mov	al, byte ptr [bp+0Ah]	;@1C137
	mov	ah, 0	;@1C13A
	or	ax, ax	;@1C13C
	jne	@@18	;@1C13E
	cmp	di, 2	;@1C140
	je	@@18	;@1C143
	mov	ax, 0D5h	;@1C145
	push	ax	;@1C148
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1C149
@@18:	cmp	byte ptr [bp+0Ah], 0	;@1C14E
	je	@@19	;@1C152
	cmp	di, 2	;@1C154
	jne	@@19	;@1C157
	mov	ax, word ptr ds:[65B4h]	;@1C159
	cmp	ax, word ptr ds:[65DCh]	;@1C15C
	jne	@@19	;@1C160
	mov	bx, word ptr [bp-6]	;@1C162
	mov	es, word ptr ds:[662Ch]	;@1C165
	mov	al, byte ptr es:[bx+7]	;@1C169
	and	al, 7	;@1C16D
	or	al, 8	;@1C16F
	mov	byte ptr es:[bx+7], al	;@1C171
	mov	di, 1	;@1C175
@@19:	cmp	word ptr [bp+0Ch], 38h	;@1C178
	jne	@@20	;@1C17C
	mov	bx, word ptr [bp-6]	;@1C17E
	mov	es, word ptr ds:[662Ch]	;@1C181
	or	byte ptr es:[bx+6], 8	;@1C185
@@20:	cmp	di, 3	;@1C18A
	je	@@21	;@1C18D
	cmp	di, 1	;@1C18F
	jne	@@22	;@1C192
@@21:	mov	bx, word ptr [bp-6]	;@1C194
	mov	es, word ptr ds:[662Ch]	;@1C197
	or	byte ptr es:[bx+6], 2	;@1C19B
@@22:	cmp	byte ptr [bp+0Ah], 0	;@1C1A0
	je	@@23	;@1C1A4
	mov	bx, word ptr [bp-6]	;@1C1A6
	mov	es, word ptr ds:[662Ch]	;@1C1A9
	or	byte ptr es:[bx+6], 3	;@1C1AD
@@23:	cmp	byte ptr [bp+6], 2	;@1C1B2
	je	@@24	;@1C1B6
	cmp	byte ptr [bp+6], 0	;@1C1B8
	jne	@@26	;@1C1BC
	cmp	byte ptr ds:[1725h], 1	;@1C1BE
	jne	@@26	;@1C1C3
@@24:	cmp	di, 1	;@1C1C5
	je	@@25	;@1C1C8
	cmp	di, 2	;@1C1CA
	jne	@@26	;@1C1CD
@@25:	mov	bx, word ptr [bp-6]	;@1C1CF
	mov	es, word ptr ds:[662Ch]	;@1C1D2
	or	byte ptr es:[bx+6], 40h	;@1C1D6
@@26:	cmp	byte ptr [bp+7], 8	;@1C1DB
	jne	@@27	;@1C1DF
	mov	bx, word ptr [bp-6]	;@1C1E1
	mov	es, word ptr ds:[662Ch]	;@1C1E4
	or	byte ptr es:[bx+6], 8	;@1C1E8
	jmp	short @@32	;@1C1ED
@@27:	cmp	byte ptr [bp+7], 9	;@1C1EF
	je	@@30	;@1C1F3
	cmp	word ptr ds:[8502h], 0	;@1C1F5
	jne	@@30	;@1C1FA
	cmp	di, 2	;@1C1FC
	je	@@28	;@1C1FF
	cmp	di, 1	;@1C201
	jne	@@32	;@1C204
	push	si	;@1C206
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1C207
	or	dx, dx	;@1C20C
	jl	@@32	;@1C20E
	jne	@@28	;@1C210
	cmp	ax, word ptr ds:[179Ch]	;@1C212
	jb	@@32	;@1C216
@@28:	cmp	byte ptr ds:[79EEh], 0	;@1C218
	je	@@29	;@1C21D
	cmp	byte ptr ds:[179Bh], 0	;@1C21F
	jne	@@30	;@1C224
@@29:	cmp	byte ptr ds:[170Fh], 5	;@1C226
	jne	@@32	;@1C22B
@@30:	cmp	byte ptr ds:[64BCh], 0	;@1C22D
	je	@@31	;@1C232
	mov	es, word ptr ds:[65B6h]	;@1C234
	mov	bx, word ptr es:[si]	;@1C238
	test	byte ptr [bx+9EAh], 40h	;@1C23B
	je	@@31	;@1C240
	mov	bx, word ptr es:[si+5]	;@1C242
	mov	es, word ptr ds:[615Ah]	;@1C246
	test	word ptr es:[bx+18h], 108h	;@1C24A
	jne	@@31	;@1C250
	mov	ax, 31h	;@1C252
	push	ax	;@1C255
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1C256
@@31:	mov	bx, word ptr [bp-6]	;@1C25B
	mov	es, word ptr ds:[662Ch]	;@1C25E
	or	byte ptr es:[bx+6], 80h	;@1C262
@@32:	mov	al, byte ptr [bp+0Ah]	;@1C267
	mov	ah, 0	;@1C26A
	or	ax, ax	;@1C26C
	je	@@33	;@1C26E
	jmp	@@40	;@1C270
@@33:	cmp	byte ptr ds:[64BCh], 0	;@1C273
	jne	@@34	;@1C278
	jmp	@@40	;@1C27A
@@34:	cmp	word ptr [bp+0Ch], 82h	;@1C27D
	je	@@35	;@1C282
	jmp	@@40	;@1C284
@@35:	mov	es, word ptr ds:[65B6h]	;@1C287
	cmp	word ptr es:[si], 11h	;@1C28B
	jne	@@36	;@1C28F
	push	si	;@1C291
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1C292
	or	ax, dx	;@1C297
	jne	@@36	;@1C299
	mov	ax, 109h	;@1C29B
	push	ax	;@1C29E
	push	word ptr [bp+0Eh]	;@1C29F
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@1C2A2
@@36:	cmp	byte ptr ds:[1796h], 0	;@1C2A7
	je	@@37	;@1C2AC
	push	word ptr [bp-6]	;@1C2AE
	push	cs	;@1C2B1
	call	C0FINAL	;@1C2B2
	jmp	short @@39	;@1C2B5
@@37:	mov	es, word ptr ds:[65B6h]	;@1C2B7
	cmp	word ptr es:[si], 11h	;@1C2BB
	jne	@@38	;@1C2BF
	test	byte ptr es:[si+2], 40h	;@1C2C1
	je	@@38	;@1C2C6
	mov	bx, word ptr [bp-6]	;@1C2C8
	mov	es, word ptr ds:[662Ch]	;@1C2CB
	or	byte ptr es:[bx+6], 80h	;@1C2CF
	push	word ptr [bp-6]	;@1C2D4
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1C2D7
	push	ax	;@1C2DC
	push	si	;@1C2DD
	db	9Ah, 20h, 0, 48h, 2	; lcall 0x248, 0x20	;@1C2DE
	push	ax	;@1C2E3
	call	dword ptr ds:[835Ch]	;@1C2E4
	push	word ptr [bp-6]	;@1C2E8
	db	9Ah, 25h, 0, 48h, 2	; lcall 0x248, 0x25	;@1C2EB
	jmp	short @@39	;@1C2F0
@@38:	push	word ptr [bp-6]	;@1C2F2
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1C2F5
	mov	word ptr [bp-0Eh], ax	;@1C2FA
	push	word ptr [bp-0Eh]	;@1C2FD
	call	dword ptr ds:[8350h]	;@1C300
	push	ax	;@1C304
	call	dword ptr ds:[89F4h]	;@1C305
	push	si	;@1C309
	call	dword ptr ds:[82FCh]	;@1C30A
	push	ax	;@1C30E
	call	dword ptr ds:[89F0h]	;@1C30F
	push	word ptr [bp-0Eh]	;@1C313
	call	dword ptr ds:[89ECh]	;@1C316
	push	si	;@1C31A
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1C31B
	mov	word ptr [bp-0Ch], ax	;@1C320
	cmp	word ptr [bp-0Ch], 0	;@1C323
	je	@@39	;@1C327
	push	word ptr [bp-0Ch]	;@1C329
	call	dword ptr ds:[89F8h]	;@1C32C
@@39:	mov	bx, word ptr [bp-6]	;@1C330
	mov	es, word ptr ds:[662Ch]	;@1C333
	or	byte ptr es:[bx+6], 3	;@1C337
@@40:	cmp	di, 5	;@1C33C
	jne	@@45	;@1C33F
	mov	al, byte ptr [bp+6]	;@1C341
	or	al, byte ptr [bp+7]	;@1C344
	or	al, byte ptr [bp+8]	;@1C347
	je	@@41	;@1C34A
	mov	ax, 31h	;@1C34C
	push	ax	;@1C34F
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1C350
@@41:	mov	bx, word ptr [bp-6]	;@1C355
	mov	es, word ptr ds:[662Ch]	;@1C358
	mov	ax, word ptr es:[bx+4]	;@1C35C
	mov	word ptr [bp-0Ah], ax	;@1C360
	cmp	byte ptr ds:[64BCh], 0	;@1C363
	je	@@43	;@1C368
	mov	es, word ptr ds:[65B6h]	;@1C36A
	mov	bx, word ptr [bp-0Ah]	;@1C36E
	mov	bx, word ptr es:[bx]	;@1C371
	test	byte ptr [bx+9EAh], 14h	;@1C374
	je	@@42	;@1C379
	mov	bx, word ptr [bp-0Ah]	;@1C37B
	mov	bx, word ptr es:[bx+7]	;@1C37E
	cmp	word ptr es:[bx], 12h	;@1C382
	je	@@43	;@1C386
@@42:	mov	es, word ptr ds:[65B6h]	;@1C388
	mov	bx, word ptr [bp-0Ah]	;@1C38C
	cmp	word ptr es:[bx], 0Dh	;@1C38F
	jne	@@43	;@1C393
	cmp	byte ptr es:[bx+0Dh], 0Bh	;@1C395
	jne	@@43	;@1C39A
	mov	ax, word ptr ds:[6378h]	;@1C39C
	mov	word ptr [bp-0Ah], ax	;@1C39F
@@43:	push	si	;@1C3A2
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1C3A3
	or	ax, dx	;@1C3A8
	je	@@44	;@1C3AA
	push	word ptr [bp-6]	;@1C3AC
	db	9Ah, 48h, 0, 0D0h, 1	; lcall 0x1d0, 0x48	;@1C3AF
@@44:	jmp	@@80	;@1C3B4
@@45:	cmp	di, 2	;@1C3B7
	je	@@46	;@1C3BA
	cmp	di, 1	;@1C3BC
	jne	@@47	;@1C3BF
@@46:	jmp	@@80	;@1C3C1
@@47:	cmp	di, 3	;@1C3C4
	je	@@48	;@1C3C7
	cmp	di, 4	;@1C3C9
	je	@@48	;@1C3CC
	jmp	@@56	;@1C3CE
@@48:	mov	es, word ptr ds:[65B6h]	;@1C3D1
	cmp	word ptr es:[si], 11h	;@1C3D5
	jne	@@50	;@1C3D9
	test	byte ptr es:[si+2], 40h	;@1C3DB
	je	@@50	;@1C3E0
	mov	bx, word ptr [bp-6]	;@1C3E2
	mov	es, word ptr ds:[662Ch]	;@1C3E5
	or	byte ptr es:[bx+6], 80h	;@1C3E9
	push	word ptr [bp-6]	;@1C3EE
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1C3F1
	push	ax	;@1C3F6
	push	si	;@1C3F7
	db	9Ah, 20h, 0, 48h, 2	; lcall 0x248, 0x20	;@1C3F8
	push	ax	;@1C3FD
	call	dword ptr ds:[835Ch]	;@1C3FE
	mov	ax, word ptr ds:[65B4h]	;@1C402
	cmp	ax, word ptr ds:[65DCh]	;@1C405
	je	@@49	;@1C409
	mov	al, byte ptr [bp+0Ah]	;@1C40B
	mov	ah, 0	;@1C40E
	or	ax, ax	;@1C410
	jne	@@49	;@1C412
	push	word ptr [bp-6]	;@1C414
	db	9Ah, 25h, 0, 48h, 2	; lcall 0x248, 0x25	;@1C417
@@49:	jmp	@@80	;@1C41C
@@50:	cmp	byte ptr [bp+7], 9	;@1C41F
	je	@@52	;@1C423
	cmp	byte ptr ds:[170Fh], 5	;@1C425
	je	@@51	;@1C42A
	cmp	word ptr ds:[8502h], 0	;@1C42C
	je	@@53	;@1C431
@@51:	mov	al, byte ptr [bp+0Ah]	;@1C433
	mov	ah, 0	;@1C436
	or	ax, ax	;@1C438
	jne	@@53	;@1C43A
	cmp	byte ptr [bp+7], 8	;@1C43C
	je	@@53	;@1C440
@@52:	mov	bx, word ptr [bp-6]	;@1C442
	mov	es, word ptr ds:[662Ch]	;@1C445
	or	byte ptr es:[bx+6], 80h	;@1C449
@@53:	push	word ptr [bp-6]	;@1C44E
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1C451
	mov	word ptr [bp-8], ax	;@1C456
	cmp	byte ptr [bp+7], 9	;@1C459
	jne	@@54	;@1C45D
	push	word ptr [bp-8]	;@1C45F
	db	9Ah, 2Ah, 0, 70h, 3	; lcall 0x370, 0x2a	;@1C462
	push	ax	;@1C467
	call	dword ptr ds:[835Ch]	;@1C468
@@54:	mov	ax, word ptr ds:[65B4h]	;@1C46C
	cmp	ax, word ptr ds:[65DCh]	;@1C46F
	je	@@56	;@1C473
	mov	al, byte ptr [bp+0Ah]	;@1C475
	mov	ah, 0	;@1C478
	or	ax, ax	;@1C47A
	jne	@@56	;@1C47C
	push	word ptr [bp-8]	;@1C47E
	call	dword ptr ds:[8350h]	;@1C481
	push	ax	;@1C485
	call	dword ptr ds:[89F4h]	;@1C486
	push	si	;@1C48A
	call	dword ptr ds:[82FCh]	;@1C48B
	push	ax	;@1C48F
	call	dword ptr ds:[89F0h]	;@1C490
	push	word ptr [bp-8]	;@1C494
	call	dword ptr ds:[89ECh]	;@1C497
	push	si	;@1C49B
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1C49C
	mov	word ptr [bp-0Ch], ax	;@1C4A1
	cmp	word ptr [bp-0Ch], 0	;@1C4A4
	jne	@@55	;@1C4A8
	mov	ax, 109h	;@1C4AA
	push	ax	;@1C4AD
	push	word ptr [bp-6]	;@1C4AE
	db	9Ah, 4Dh, 0, 88h, 2	; lcall 0x288, 0x4d	;@1C4B1
	push	dx	;@1C4B6
	push	ax	;@1C4B7
	xor	ax, ax	;@1C4B8
	xor	dx, dx	;@1C4BA
	push	ax	;@1C4BC
	push	dx	;@1C4BD
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@1C4BE
	jmp	short @@56	;@1C4C3
@@55:	push	word ptr [bp-0Ch]	;@1C4C5
	call	dword ptr ds:[89F8h]	;@1C4C8
@@56:	jmp	@@80	;@1C4CC
@@57:	mov	bx, word ptr [bp-6]	;@1C4CF
	mov	es, word ptr ds:[662Ch]	;@1C4D2
	push	word ptr es:[bx+4]	;@1C4D6
	push	si	;@1C4DA
	xor	ax, ax	;@1C4DB
	push	ax	;@1C4DD
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@1C4DE
	mov	ah, 0	;@1C4E3
	or	ax, ax	;@1C4E5
	jne	@@58	;@1C4E7
	mov	ax, 41h	;@1C4E9
	push	ax	;@1C4EC
	push	word ptr [bp+0Eh]	;@1C4ED
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@1C4F0
@@58:	cmp	byte ptr [bp+0Ah], 0	;@1C4F5
	jne	@@59	;@1C4F9
	cmp	word ptr [bp+0Ch], 82h	;@1C4FB
	je	@@59	;@1C500
	jmp	@@79	;@1C502
@@59:	mov	bx, word ptr [bp-6]	;@1C505
	mov	es, word ptr ds:[662Ch]	;@1C508
	or	byte ptr es:[bx+6], 6	;@1C50C
	cmp	di, 2	;@1C511
	jne	@@60	;@1C514
	mov	al, byte ptr es:[bx+7]	;@1C516
	and	al, 7	;@1C51A
	or	al, 8	;@1C51C
	mov	byte ptr es:[bx+7], al	;@1C51E
@@60:	cmp	byte ptr ds:[179Bh], 0	;@1C522
	jne	@@61	;@1C527
	jmp	@@65	;@1C529
@@61:	push	si	;@1C52C
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1C52D
	or	dx, dx	;@1C532
	jl	@@64	;@1C534
	jne	@@62	;@1C536
	cmp	ax, word ptr ds:[179Ch]	;@1C538
	jb	@@64	;@1C53C
@@62:	mov	bx, word ptr [bp-6]	;@1C53E
	mov	es, word ptr ds:[662Ch]	;@1C541
	mov	al, byte ptr es:[bx+6]	;@1C545
	mov	ah, 0	;@1C549
	test	ax, 88h	;@1C54B
	je	@@63	;@1C54E
	jmp	@@65	;@1C550
@@63:	or	byte ptr es:[bx+6], 80h	;@1C553
	cmp	word ptr es:[bx+8], 0	;@1C558
	je	@@65	;@1C55D
	push	word ptr [bp-6]	;@1C55F
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1C562
	mov	word ptr [bp-8], ax	;@1C567
	push	word ptr [bp-8]	;@1C56A
	db	9Ah, 2Ah, 0, 70h, 3	; lcall 0x370, 0x2a	;@1C56D
	push	ax	;@1C572
	call	dword ptr ds:[835Ch]	;@1C573
	push	word ptr [bp-8]	;@1C577
	mov	ax, 4	;@1C57A
	push	ax	;@1C57D
	db	9Ah, 70h, 0, 28h, 3	; lcall 0x328, 0x70	;@1C57E
	push	word ptr [bp-8]	;@1C583
	mov	ax, 10h	;@1C586
	push	ax	;@1C589
	db	9Ah, 84h, 0, 28h, 3	; lcall 0x328, 0x84	;@1C58A
	jmp	short @@65	;@1C58F
@@64:	mov	bx, word ptr [bp-6]	;@1C591
	mov	es, word ptr ds:[662Ch]	;@1C594
	test	byte ptr es:[bx+6], 80h	;@1C598
	je	@@65	;@1C59D
	and	byte ptr es:[bx+6], 7Fh	;@1C59F
	cmp	word ptr es:[bx+8], 0	;@1C5A4
	je	@@65	;@1C5A9
	push	word ptr [bp-6]	;@1C5AB
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1C5AE
	mov	word ptr [bp-8], ax	;@1C5B3
	push	word ptr [bp-8]	;@1C5B6
	push	word ptr ds:[88E4h]	;@1C5B9
	call	dword ptr ds:[835Ch]	;@1C5BD
	push	word ptr [bp-8]	;@1C5C1
	mov	ax, 10h	;@1C5C4
	push	ax	;@1C5C7
	db	9Ah, 70h, 0, 28h, 3	; lcall 0x328, 0x70	;@1C5C8
	push	word ptr [bp-8]	;@1C5CD
	mov	ax, 4	;@1C5D0
	push	ax	;@1C5D3
	db	9Ah, 84h, 0, 28h, 3	; lcall 0x328, 0x84	;@1C5D4
@@65:	cmp	byte ptr [bp+0Ah], 0	;@1C5D9
	jne	@@66	;@1C5DD
	cmp	byte ptr ds:[64BCh], 0	;@1C5DF
	jne	@@66	;@1C5E4
	jmp	@@79	;@1C5E6
@@66:	mov	bx, word ptr [bp-6]	;@1C5E9
	mov	es, word ptr ds:[662Ch]	;@1C5EC
	test	byte ptr es:[bx+6], 1	;@1C5F0
	je	@@67	;@1C5F5
	cmp	di, 5	;@1C5F7
	je	@@67	;@1C5FA
	cmp	di, 4	;@1C5FC
	je	@@67	;@1C5FF
	mov	ax, 105h	;@1C601
	push	ax	;@1C604
	push	word ptr [bp+0Eh]	;@1C605
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@1C608
@@67:	mov	al, byte ptr [bp+0Ah]	;@1C60D
	mov	ah, 0	;@1C610
	or	ax, ax	;@1C612
	je	@@68	;@1C614
	jmp	@@75	;@1C616
@@68:	cmp	byte ptr ds:[1796h], 0	;@1C619
	je	@@70	;@1C61E
	push	word ptr [bp-6]	;@1C620
	push	cs	;@1C623
	call	C0FINAL	;@1C624
@@69:	jmp	@@78	;@1C627
@@70:	mov	es, word ptr ds:[65B6h]	;@1C62A
	cmp	word ptr es:[si], 11h	;@1C62E
	jne	@@71	;@1C632
	test	byte ptr es:[si+2], 40h	;@1C634
	je	@@71	;@1C639
	mov	bx, word ptr [bp-6]	;@1C63B
	mov	es, word ptr ds:[662Ch]	;@1C63E
	or	byte ptr es:[bx+6], 80h	;@1C642
	push	word ptr [bp-8]	;@1C647
	push	si	;@1C64A
	db	9Ah, 20h, 0, 48h, 2	; lcall 0x248, 0x20	;@1C64B
	push	ax	;@1C650
	call	dword ptr ds:[835Ch]	;@1C651
	push	word ptr [bp-6]	;@1C655
	db	9Ah, 25h, 0, 48h, 2	; lcall 0x248, 0x25	;@1C658
	jmp	@@69	;@1C65D
@@71:	push	word ptr [bp-6]	;@1C65F
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1C662
	mov	word ptr [bp-8], ax	;@1C667
	push	word ptr [bp-8]	;@1C66A
	mov	bx, word ptr [bp-6]	;@1C66D
	mov	es, word ptr ds:[662Ch]	;@1C670
	test	byte ptr es:[bx+6], 80h	;@1C674
	je	@@72	;@1C679
	db	9Ah, 2Ah, 0, 70h, 3	; lcall 0x370, 0x2a	;@1C67B
	jmp	short @@73	;@1C680
@@72:	mov	ax, word ptr ds:[886Eh]	;@1C682
@@73:	push	ax	;@1C685
	call	dword ptr ds:[835Ch]	;@1C686
	push	word ptr [bp-8]	;@1C68A
	call	dword ptr ds:[8350h]	;@1C68D
	push	ax	;@1C691
	call	dword ptr ds:[89F4h]	;@1C692
	push	si	;@1C696
	call	dword ptr ds:[82FCh]	;@1C697
	push	ax	;@1C69B
	call	dword ptr ds:[89F0h]	;@1C69C
	push	word ptr [bp-8]	;@1C6A0
	call	dword ptr ds:[89ECh]	;@1C6A3
	push	si	;@1C6A7
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1C6A8
	mov	word ptr [bp-0Ch], ax	;@1C6AD
	cmp	word ptr [bp-0Ch], 0	;@1C6B0
	jne	@@74	;@1C6B4
	mov	ax, 109h	;@1C6B6
	push	ax	;@1C6B9
	push	word ptr [bp-6]	;@1C6BA
	db	9Ah, 4Dh, 0, 88h, 2	; lcall 0x288, 0x4d	;@1C6BD
	push	dx	;@1C6C2
	push	ax	;@1C6C3
	xor	ax, ax	;@1C6C4
	xor	dx, dx	;@1C6C6
	push	ax	;@1C6C8
	push	dx	;@1C6C9
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@1C6CA
	jmp	short @@78	;@1C6CF
@@74:	push	word ptr [bp-0Ch]	;@1C6D1
	call	dword ptr ds:[89F8h]	;@1C6D4
	jmp	short @@78	;@1C6D8
@@75:	mov	bx, word ptr [bp-6]	;@1C6DA
	mov	es, word ptr ds:[662Ch]	;@1C6DD
	test	byte ptr es:[bx+6], 80h	;@1C6E1
	je	@@76	;@1C6E6
	push	word ptr [bp-6]	;@1C6E8
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1C6EB
	push	ax	;@1C6F0
	db	9Ah, 2Ah, 0, 70h, 3	; lcall 0x370, 0x2a	;@1C6F1
	push	ax	;@1C6F6
	jmp	short @@77	;@1C6F7
@@76:	cmp	di, 5	;@1C6F9
	je	@@78	;@1C6FC
	push	word ptr [bp-6]	;@1C6FE
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1C701
	push	ax	;@1C706
	push	word ptr ds:[88E4h]	;@1C707
@@77:	call	dword ptr ds:[835Ch]	;@1C70B
@@78:	mov	bx, word ptr [bp-6]	;@1C70F
	mov	es, word ptr ds:[662Ch]	;@1C712
	or	byte ptr es:[bx+6], 1	;@1C716
@@79:	mov	bx, word ptr [bp-6]	;@1C71B
	mov	es, word ptr ds:[662Ch]	;@1C71E
	push	word ptr es:[bx+4]	;@1C722
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1C726
	or	ax, dx	;@1C72B
	jne	@@80	;@1C72D
	mov	bx, word ptr [bp-6]	;@1C72F
	mov	es, word ptr ds:[662Ch]	;@1C732
	mov	word ptr es:[bx+4], si	;@1C736
@@80:	mov	ax, word ptr [bp-6]	;@1C73A
	pop	di	;@1C73D
	pop	si	;@1C73E
	mov	sp, bp	;@1C73F
	pop	bp	;@1C741
	retf	0Ch	;@1C742
L1C745:	push	bp	;@1C745
	mov	bp, sp	;@1C746
	dec	sp	;@1C748
	dec	sp	;@1C749
	push	si	;@1C74A
	push	di	;@1C74B
	mov	si, word ptr [bp+8]	;@1C74C
	mov	di, word ptr [bp+6]	;@1C74F
	mov	es, word ptr ds:[662Ch]	;@1C752
	mov	al, byte ptr es:[di+7]	;@1C756
	mov	ah, 0	;@1C75A
	sar	ax, 1	;@1C75C
	sar	ax, 1	;@1C75E
	sar	ax, 1	;@1C760
	cmp	ax, 9	;@1C762
	jne	@@2	;@1C765
	mov	ax, 0Bh	;@1C767
	push	ax	;@1C76A
	mov	ax, 0C5h	;@1C76B
	push	ax	;@1C76E
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@1C76F
	push	di	;@1C774
	push	si	;@1C775
	db	9Ah, 20h, 0, 0A8h, 2	; lcall 0x2a8, 0x20	;@1C776
@@1:	jmp	@@11	;@1C77B
@@2:	mov	es, word ptr ds:[65B6h]	;@1C77E
	mov	bx, word ptr es:[si]	;@1C782
	test	byte ptr [bx+9EAh], 14h	;@1C785
	je	@@3	;@1C78A
	test	byte ptr es:[si+2], 20h	;@1C78C
	je	@@3	;@1C791
	push	di	;@1C793
	push	si	;@1C794
	db	9Ah, 3Eh, 0, 0A8h, 2	; lcall 0x2a8, 0x3e	;@1C795
	jmp	@@1	;@1C79A
@@3:	cmp	byte ptr [bp+0Ah], 0	;@1C79C
	je	@@4	;@1C7A0
	push	di	;@1C7A2
	push	si	;@1C7A3
	db	9Ah, 25h, 0, 0A8h, 2	; lcall 0x2a8, 0x25	;@1C7A4
	jmp	@@1	;@1C7A9
@@4:	cmp	word ptr ds:[60DEh], 1	;@1C7AB
	jne	@@5	;@1C7B0
	mov	es, word ptr ds:[65B6h]	;@1C7B2
	mov	bx, word ptr es:[si]	;@1C7B6
	test	byte ptr [bx+9EAh], 7	;@1C7B9
	je	@@5	;@1C7BE
	jmp	short @@6	;@1C7C0
@@5:	mov	ax, 0Bh	;@1C7C2
	push	ax	;@1C7C5
	mov	ax, 0C5h	;@1C7C6
	push	ax	;@1C7C9
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@1C7CA
	mov	es, word ptr ds:[65B6h]	;@1C7CF
	mov	bx, word ptr es:[si]	;@1C7D3
	test	byte ptr [bx+9EAh], 7	;@1C7D6
	jne	@@6	;@1C7DB
	cmp	byte ptr ds:[64BCh], 0	;@1C7DD
	je	@@7	;@1C7E2
	cmp	word ptr es:[si], 11h	;@1C7E4
	je	@@7	;@1C7E8
	cmp	word ptr ds:[60DEh], 5	;@1C7EA
	je	@@7	;@1C7EF
@@6:	push	di	;@1C7F1
	push	si	;@1C7F2
	db	9Ah, 25h, 0, 0E0h, 2	; lcall 0x2e0, 0x25	;@1C7F3
	jmp	@@1	;@1C7F8
@@7:	mov	es, word ptr ds:[65B6h]	;@1C7FA
	cmp	word ptr es:[si], 11h	;@1C7FE
	jne	@@8	;@1C802
	push	si	;@1C804
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1C805
	or	ax, dx	;@1C80A
	jne	@@8	;@1C80C
	mov	es, word ptr ds:[662Ch]	;@1C80E
	mov	al, byte ptr es:[di+6]	;@1C812
	mov	ah, 0	;@1C816
	test	ax, 88h	;@1C818
	jne	@@8	;@1C81B
	mov	ax, 1	;@1C81D
	jmp	short @@9	;@1C820
@@8:	xor	ax, ax	;@1C822
@@9:	mov	byte ptr [bp-1], al	;@1C824
	push	di	;@1C827
	push	si	;@1C828
	db	9Ah, 34h, 0, 0E0h, 2	; lcall 0x2e0, 0x34	;@1C829
	cmp	byte ptr [bp-1], 0	;@1C82E
	je	@@11	;@1C832
	cmp	byte ptr ds:[179Bh], 0	;@1C834
	je	@@11	;@1C839
	push	si	;@1C83B
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1C83C
	or	dx, dx	;@1C841
	jl	@@11	;@1C843
	jne	@@10	;@1C845
	cmp	ax, word ptr ds:[179Ch]	;@1C847
	jb	@@11	;@1C84B
@@10:	mov	ax, 188h	;@1C84D
	push	ax	;@1C850
	push	di	;@1C851
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@1C852
	push	dx	;@1C857
	push	ax	;@1C858
	xor	ax, ax	;@1C859
	xor	dx, dx	;@1C85B
	push	ax	;@1C85D
	push	dx	;@1C85E
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@1C85F
@@11:	pop	di	;@1C864
	pop	si	;@1C865
	mov	sp, bp	;@1C866
	pop	bp	;@1C868
	retf	6	;@1C869
C0DECL:	inc	bp	;@1C86C
	push	bp	;@1C86D
	mov	bp, sp	;@1C86E
	sub	sp, 2Ah	;@1C870
	push	si	;@1C873
	mov	ax, word ptr ds:[6654h]	;@1C874
	mov	word ptr [bp-2Ah], ax	;@1C877
	cmp	word ptr ds:[60DEh], 57h	;@1C87A
	jne	@@1	;@1C87F
	db	9Ah, 2Fh, 0, 0A8h, 3	; lcall 0x3a8, 0x2f	;@1C881
	mov	word ptr ds:[847Ch], 82h	;@1C886
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@1C88C
	jmp	L1CCE6	;@1C891
@@1:	mov	bx, word ptr ds:[60DEh]	;@1C894
	shl	bx, 1	;@1C898
	test	word ptr [bx+7D3h], 18h	;@1C89A
	jne	@@2	;@1C8A0
	mov	ax, 0CDh	;@1C8A2
	push	ax	;@1C8A5
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1C8A6
	mov	byte ptr ds:[6694h], 1	;@1C8AB
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@1C8B0
	mov	ax, 36h	;@1C8B5
	push	ax	;@1C8B8
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@1C8B9
	jmp	L1CCE6	;@1C8BE
@@2:	mov	byte ptr ds:[6694h], 0	;@1C8C1
	mov	word ptr [bp-2], 82h	;@1C8C6
	mov	word ptr [bp-4], 0	;@1C8CB
	lea	ax, [bp-16h]	;@1C8D0
	push	ss	;@1C8D3
	push	ax	;@1C8D4
	mov	ax, 65EAh	;@1C8D5
	push	ds	;@1C8D8
	push	ax	;@1C8D9
	mov	cx, 3	;@1C8DA
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@1C8DD
	push	ds	;@1C8E2
	mov	ax, 659Eh	;@1C8E3
	push	ax	;@1C8E6
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@1C8E7
	or	al, al	;@1C8EC
	jne	@@3	;@1C8EE
	jmp	@@9	;@1C8F0
@@3:	cmp	word ptr ds:[60DEh], 31h	;@1C8F3
	jne	@@4	;@1C8F8
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@1C8FA
	cmp	word ptr ds:[847Ch], 67h	;@1C8FF
	je	@@9	;@1C904
@@4:	xor	ax, ax	;@1C906
	push	ax	;@1C908
	push	ss	;@1C909
	lea	ax, [bp-2]	;@1C90A
	push	ax	;@1C90D
	push	ss	;@1C90E
	lea	ax, [bp-1Fh]	;@1C90F
	push	ax	;@1C912
	push	ss	;@1C913
	lea	ax, [bp-20h]	;@1C914
	push	ax	;@1C917
	push	ss	;@1C918
	lea	ax, [bp-4]	;@1C919
	push	ax	;@1C91C
	push	ss	;@1C91D
	lea	ax, [bp-16h]	;@1C91E
	push	ax	;@1C921
	push	ss	;@1C922
	lea	ax, [bp-0Fh]	;@1C923
	push	ax	;@1C926
	db	9Ah, 34h, 0, 40h, 2	; lcall 0x240, 0x34	;@1C927
	cmp	byte ptr [bp-1Fh], 0	;@1C92C
	jne	@@5	;@1C930
	cmp	byte ptr [bp-20h], 0	;@1C932
	jne	@@5	;@1C936
	cmp	word ptr [bp-2], 39h	;@1C938
	je	@@5	;@1C93C
	cmp	word ptr [bp-2], 38h	;@1C93E
	jne	@@9	;@1C942
@@5:	mov	ax, 102h	;@1C944
	push	ax	;@1C947
	cmp	byte ptr [bp-1Fh], 0	;@1C948
	je	@@6	;@1C94C
	mov	dx, ds	;@1C94E
	mov	ax, 722h	;@1C950
	jmp	short @@8	;@1C953
@@6:	cmp	byte ptr [bp-20h], 0	;@1C955
	je	@@7	;@1C959
	mov	dx, ds	;@1C95B
	mov	ax, 729h	;@1C95D
	jmp	short @@8	;@1C960
@@7:	mov	bx, word ptr [bp-2]	;@1C962
	shl	bx, 1	;@1C965
	push	word ptr [bx+639Eh]	;@1C967
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@1C96B
@@8:	push	dx	;@1C970
	push	ax	;@1C971
	xor	ax, ax	;@1C972
	xor	dx, dx	;@1C974
	push	ax	;@1C976
	push	dx	;@1C977
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@1C978
@@9:	cmp	word ptr [bp-4], 0	;@1C97D
	jne	@@10	;@1C981
	mov	ax, 1	;@1C983
	jmp	short @@11	;@1C986
@@10:	xor	ax, ax	;@1C988
@@11:	mov	byte ptr [bp-13h], al	;@1C98A
	cmp	byte ptr [bp-13h], 0	;@1C98D
	je	@@12	;@1C991
	mov	ax, word ptr ds:[60E4h]	;@1C993
	mov	word ptr [bp-4], ax	;@1C996
@@12:	mov	bx, word ptr ds:[60DEh]	;@1C999
	shl	bx, 1	;@1C99D
	test	word ptr [bx+7D3h], 10h	;@1C99F
	jne	@@16	;@1C9A5
	mov	es, word ptr ds:[65B6h]	;@1C9A7
	mov	bx, word ptr [bp-4]	;@1C9AB
	cmp	word ptr es:[bx], 15h	;@1C9AE
	je	@@16	;@1C9B2
	cmp	byte ptr ds:[64BCh], 0	;@1C9B4
	je	@@13	;@1C9B9
	push	word ptr [bp-4]	;@1C9BB
	push	word ptr [bp-2]	;@1C9BE
	db	9Ah, 3Eh, 0, 0B8h, 3	; lcall 0x3b8, 0x3e	;@1C9C1
	jmp	L1CCD9	;@1C9C6
@@13:	mov	es, word ptr ds:[65B6h]	;@1C9C9
	mov	bx, word ptr [bp-4]	;@1C9CD
	mov	bx, word ptr es:[bx]	;@1C9D0
	test	byte ptr [bx+9EAh], 40h	;@1C9D3
	je	@@14	;@1C9D8
	mov	bx, word ptr [bp-4]	;@1C9DA
	mov	bx, word ptr es:[bx+5]	;@1C9DD
	mov	es, word ptr ds:[615Ah]	;@1C9E1
	mov	bx, word ptr es:[bx+6]	;@1C9E5
	mov	es, word ptr ds:[662Ch]	;@1C9E9
	cmp	word ptr es:[bx+2], 0	;@1C9ED
	jne	@@15	;@1C9F2
	mov	ax, 160h	;@1C9F4
	push	ax	;@1C9F7
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1C9F8
	jmp	L1CCD9	;@1C9FD
@@14:	mov	ax, 0B3h	;@1CA00
	push	ax	;@1CA03
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1CA04
	jmp	L1CCD9	;@1CA09
@@15:	jmp	L1CCD9	;@1CA0C
@@16:	xor	si, si	;@1CA0F
	jmp	L1CCC8	;@1CA11
L1CA14:	lea	ax, [bp-1Ah]	;@1CA14
	push	ss	;@1CA17
	push	ax	;@1CA18
	lea	ax, [bp-16h]	;@1CA19
	push	ss	;@1CA1C
	push	ax	;@1CA1D
	mov	cx, 3	;@1CA1E
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@1CA21
	mov	ax, word ptr ds:[65A3h]	;@1CA26
	mov	word ptr [bp-26h], ax	;@1CA29
	mov	ax, word ptr ds:[65A1h]	;@1CA2C
	mov	word ptr [bp-28h], ax	;@1CA2F
	mov	ax, word ptr ds:[8458h]	;@1CA32
	mov	dx, word ptr ds:[8456h]	;@1CA35
	mov	word ptr [bp-22h], ax	;@1CA39
	mov	word ptr [bp-24h], dx	;@1CA3C
	inc	si	;@1CA3F
	push	word ptr [bp-4]	;@1CA40
	xor	ax, ax	;@1CA43
	push	ax	;@1CA45
	push	ss	;@1CA46
	lea	ax, [bp-6]	;@1CA47
	push	ax	;@1CA4A
	push	ss	;@1CA4B
	lea	ax, [bp-8]	;@1CA4C
	push	ax	;@1CA4F
	push	ss	;@1CA50
	lea	ax, [bp-0Ah]	;@1CA51
	push	ax	;@1CA54
	push	ss	;@1CA55
	lea	ax, [bp-0Ch]	;@1CA56
	push	ax	;@1CA59
	push	ss	;@1CA5A
	lea	ax, [bp-1Ah]	;@1CA5B
	push	ax	;@1CA5E
	push	ss	;@1CA5F
	lea	ax, [bp-1Eh]	;@1CA60
	push	ax	;@1CA63
	db	9Ah, 3Eh, 0, 40h, 2	; lcall 0x240, 0x3e	;@1CA64
	cmp	word ptr [bp-8], 0	;@1CA69
	jne	L1CA7B	;@1CA6D
L1CA6F:	mov	ax, 79h	;@1CA6F
L1CA72:	push	ax	;@1CA72
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1CA73
	jmp	L1CCBF	;@1CA78
L1CA7B:	cmp	word ptr [bp-2], 37h	;@1CA7B
	jne	L1CAC4	;@1CA7F
	cmp	byte ptr [bp-13h], 0	;@1CA81
	je	@@1	;@1CA85
	mov	ax, 0F7h	;@1CA87
	push	ax	;@1CA8A
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1CA8B
@@1:	cmp	word ptr [bp-0Ch], 0	;@1CA90
	je	L1CAA2	;@1CA94
	mov	ax, 0FDh	;@1CA96
	push	ax	;@1CA99
	push	word ptr [bp-8]	;@1CA9A
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@1CA9D
L1CAA2:	cmp	word ptr [bp-0Ah], 0	;@1CAA2
	je	@@1	;@1CAA6
	jmp	L1CA6F	;@1CAA8
@@1:	push	word ptr [bp-6]	;@1CAAA
	lea	ax, [bp-1Ah]	;@1CAAD
	mov	dx, ss	;@1CAB0
	mov	cx, 4	;@1CAB2
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@1CAB5
	push	word ptr [bp-8]	;@1CABA
	push	cs	;@1CABD
	call	L1BDA4	;@1CABE
	jmp	L1CCBF	;@1CAC1
L1CAC4:	mov	es, word ptr ds:[65B6h]	;@1CAC4
	mov	bx, word ptr [bp-6]	;@1CAC8
	cmp	word ptr es:[bx], 12h	;@1CACB
	je	@@1	;@1CACF
	jmp	@@13	;@1CAD1
@@1:	cmp	word ptr ds:[60DEh], 8	;@1CAD4
	je	@@2	;@1CAD9
	cmp	word ptr ds:[60DEh], 7	;@1CADB
	jne	@@5	;@1CAE0
@@2:	mov	bx, word ptr [bp-6]	;@1CAE2
	mov	es, word ptr ds:[65B6h]	;@1CAE5
	test	byte ptr es:[bx+2], 40h	;@1CAE9
	je	@@3	;@1CAEE
	mov	ax, 86h	;@1CAF0
	jmp	L1CA72	;@1CAF3
@@3:	cmp	word ptr [bp-0Ch], 0	;@1CAF6
	je	@@4	;@1CAFA
	mov	ax, 0BDh	;@1CAFC
	push	ax	;@1CAFF
	push	word ptr [bp-8]	;@1CB00
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@1CB03
	jmp	L1CCBF	;@1CB08
@@4:	push	word ptr [bp-6]	;@1CB0B
	push	word ptr [bp-8]	;@1CB0E
	push	word ptr [bp-0Ah]	;@1CB11
	push	word ptr [bp-2]	;@1CB14
	push	ss	;@1CB17
	lea	ax, [bp-0Eh]	;@1CB18
	push	ax	;@1CB1B
	push	ss	;@1CB1C
	lea	ax, [bp-12h]	;@1CB1D
	push	ax	;@1CB20
	push	cs	;@1CB21
	call	L1BCA7	;@1CB22
	jmp	L1CCBF	;@1CB25
@@5:	mov	ax, word ptr [bp-4]	;@1CB28
	cmp	ax, word ptr [bp-6]	;@1CB2B
	jne	@@8	;@1CB2E
	cmp	byte ptr [bp-0Fh], 0	;@1CB30
	je	@@8	;@1CB34
	cmp	byte ptr ds:[64BCh], 0	;@1CB36
	je	@@6	;@1CB3B
	mov	ax, 0F3h	;@1CB3D
	jmp	short @@7	;@1CB40
@@6:	mov	ax, 183h	;@1CB42
@@7:	push	ax	;@1CB45
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1CB46
@@8:	cmp	si, 1	;@1CB4B
	jbe	@@9	;@1CB4E
	mov	al, byte ptr ds:[60E8h]	;@1CB50
	mov	ah, 0	;@1CB53
	or	ax, ax	;@1CB55
	jne	@@9	;@1CB57
	mov	ax, 0FCh	;@1CB59
	push	ax	;@1CB5C
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1CB5D
@@9:	mov	ax, word ptr [bp-22h]	;@1CB62
	mov	dx, word ptr [bp-24h]	;@1CB65
	mov	word ptr ds:[613Ch], ax	;@1CB68
	mov	word ptr ds:[613Ah], dx	;@1CB6B
	mov	ax, word ptr [bp-26h]	;@1CB6F
	mov	word ptr ds:[613Eh], ax	;@1CB72
	mov	ax, word ptr [bp-28h]	;@1CB75
	mov	word ptr ds:[6140h], ax	;@1CB78
	push	word ptr [bp-6]	;@1CB7B
	push	word ptr [bp-0Ch]	;@1CB7E
	push	word ptr [bp-8]	;@1CB81
	push	word ptr [bp-0Ah]	;@1CB84
	push	word ptr [bp-2]	;@1CB87
	mov	al, byte ptr [bp-13h]	;@1CB8A
	push	ax	;@1CB8D
	mov	al, 0	;@1CB8E
	push	ax	;@1CB90
	db	9Ah, 34h, 0, 98h, 2	; lcall 0x298, 0x34	;@1CB91
	jmp	short @@12	;@1CB96
@@10:	mov	al, byte ptr ds:[60E8h]	;@1CB98
	mov	ah, 0	;@1CB9B
	or	ax, ax	;@1CB9D
	jne	@@11	;@1CB9F
	mov	ax, 78h	;@1CBA1
	push	ax	;@1CBA4
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1CBA5
@@11:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@1CBAA
@@12:	cmp	word ptr ds:[60DEh], 7	;@1CBAF
	je	@@10	;@1CBB4
	jmp	L1CCE6	;@1CBB6
@@13:	cmp	word ptr [bp-2], 6Eh	;@1CBB9
	jne	@@14	;@1CBBD
	jmp	L1CCBF	;@1CBBF
@@14:	cmp	byte ptr [bp-13h], 0	;@1CBC2
	je	@@15	;@1CBC6
	cmp	word ptr [bp-2], 82h	;@1CBC8
	jne	@@15	;@1CBCD
	mov	ax, 0F7h	;@1CBCF
	push	ax	;@1CBD2
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1CBD3
	mov	byte ptr ds:[6694h], 1	;@1CBD8
@@15:	cmp	word ptr ds:[60DEh], 0Bh	;@1CBDD
	je	@@16	;@1CBE2
	cmp	word ptr ds:[60DEh], 1	;@1CBE4
	jne	@@17	;@1CBE9
@@16:	mov	ax, 1	;@1CBEB
	jmp	short @@18	;@1CBEE
@@17:	xor	ax, ax	;@1CBF0
@@18:	mov	byte ptr [bp-11h], al	;@1CBF2
	mov	bx, word ptr [bp-6]	;@1CBF5
	mov	es, word ptr ds:[65B6h]	;@1CBF8
	test	byte ptr es:[bx+2], 4	;@1CBFC
	je	@@20	;@1CC01
	cmp	word ptr [bp-2], 36h	;@1CC03
	jne	@@19	;@1CC07
	cmp	byte ptr [bp-11h], 0	;@1CC09
	je	@@20	;@1CC0D
	test	byte ptr es:[bx+2], 1	;@1CC0F
	je	@@20	;@1CC14
@@19:	mov	ax, 1	;@1CC16
	jmp	short @@21	;@1CC19
@@20:	xor	ax, ax	;@1CC1B
@@21:	mov	byte ptr [bp-10h], al	;@1CC1D
	or	byte ptr [bp-11h], al	;@1CC20
	cmp	word ptr [bp-0Ch], 0	;@1CC23
	je	@@22	;@1CC27
	push	word ptr [bp-6]	;@1CC29
	push	word ptr [bp-0Ch]	;@1CC2C
	push	word ptr [bp-8]	;@1CC2F
	push	word ptr [bp-2]	;@1CC32
	mov	al, byte ptr [bp-11h]	;@1CC35
	push	ax	;@1CC38
	db	9Ah, 2Fh, 0, 0B8h, 3	; lcall 0x3b8, 0x2f	;@1CC39
	mov	word ptr [bp-0Eh], ax	;@1CC3E
	mov	ax, word ptr [bp-0Ch]	;@1CC41
	mov	word ptr ds:[6654h], ax	;@1CC44
	mov	bx, word ptr [bp-0Eh]	;@1CC47
	mov	es, word ptr ds:[662Ch]	;@1CC4A
	mov	ax, word ptr es:[bx+4]	;@1CC4E
	mov	word ptr [bp-6], ax	;@1CC52
	jmp	short @@23	;@1CC55
@@22:	push	word ptr [bp-6]	;@1CC57
	push	word ptr [bp-8]	;@1CC5A
	push	word ptr [bp-2]	;@1CC5D
	mov	al, byte ptr [bp-11h]	;@1CC60
	push	ax	;@1CC63
	lea	ax, [bp-1Ah]	;@1CC64
	mov	dx, ss	;@1CC67
	mov	cx, 4	;@1CC69
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@1CC6C
	push	cs	;@1CC71
	call	L1BF50	;@1CC72
	mov	word ptr [bp-0Eh], ax	;@1CC75
@@23:	cmp	byte ptr [bp-11h], 0	;@1CC78
	je	@@24	;@1CC7C
	mov	al, byte ptr [bp-10h]	;@1CC7E
	push	ax	;@1CC81
	push	word ptr [bp-6]	;@1CC82
	push	word ptr [bp-0Eh]	;@1CC85
	push	cs	;@1CC88
	call	L1C745	;@1CC89
	jmp	short @@25	;@1CC8C
@@24:	cmp	byte ptr ds:[64BCh], 0	;@1CC8E
	je	@@25	;@1CC93
	cmp	word ptr [bp-2], 36h	;@1CC95
	je	@@25	;@1CC99
	cmp	word ptr [bp-0Eh], 0	;@1CC9B
	je	@@25	;@1CC9F
	push	word ptr [bp-0Eh]	;@1CCA1
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@1CCA4
	push	ax	;@1CCA9
	push	word ptr [bp-6]	;@1CCAA
	push	word ptr ds:[65E6h]	;@1CCAD
	db	9Ah, 84h, 0, 38h, 2	; lcall 0x238, 0x84	;@1CCB1
	mov	word ptr ds:[65E6h], ax	;@1CCB6
@@25:	mov	ax, word ptr [bp-2Ah]	;@1CCB9
	mov	word ptr ds:[6654h], ax	;@1CCBC
L1CCBF:	mov	ax, 7	;@1CCBF
	push	ax	;@1CCC2
	db	9Ah, 20h, 0, 0B0h, 3	; lcall 0x3b0, 0x20	;@1CCC3
L1CCC8:	mov	bx, word ptr ds:[60DEh]	;@1CCC8
	shl	bx, 1	;@1CCCC
	test	word ptr [bx+7D3h], 10h	;@1CCCE
	je	L1CCD9	;@1CCD4
	jmp	L1CA14	;@1CCD6
L1CCD9:	mov	ax, 7	;@1CCD9
	push	ax	;@1CCDC
	mov	ax, 1Fh	;@1CCDD
	push	ax	;@1CCE0
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@1CCE1
L1CCE6:	pop	si	;@1CCE6
	mov	sp, bp	;@1CCE7
	pop	bp	;@1CCE9
	dec	bp	;@1CCEA
	ret	;@1CCEB
C0LINKAGE:	inc	bp	;@1CCEC
	push	bp	;@1CCED
	mov	bp, sp	;@1CCEE
	sub	sp, 10h	;@1CCF0
	push	si	;@1CCF3
	push	di	;@1CCF4
	xor	di, di	;@1CCF5
	push	ds	;@1CCF7
	mov	ax, 64D0h	;@1CCF8
	push	ax	;@1CCFB
	mov	ax, 4	;@1CCFC
	push	ax	;@1CCFF
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@1CD00
	mov	si, ax	;@1CD05
	mov	es, word ptr ds:[64D0h]	;@1CD07
	mov	ax, word ptr ds:[669Ah]	;@1CD0B
	mov	word ptr es:[si], ax	;@1CD0E
	mov	ax, word ptr ds:[65DAh]	;@1CD11
	mov	word ptr es:[si+2], ax	;@1CD14
	mov	word ptr ds:[65DAh], si	;@1CD18
	lea	ax, [bp-0Ah]	;@1CD1C
	mov	word ptr [bp-0Ch], ss	;@1CD1F
	mov	word ptr [bp-0Eh], ax	;@1CD22
	jmp	short @@2	;@1CD25
@@1:	lea	ax, [bp-1]	;@1CD27
	cmp	ax, word ptr [bp-0Eh]	;@1CD2A
	jbe	@@2	;@1CD2D
	les	bx, dword ptr [bp-0Eh]	;@1CD2F
	mov	al, byte ptr [bp-10h]	;@1CD32
	mov	byte ptr es:[bx], al	;@1CD35
	inc	word ptr [bp-0Eh]	;@1CD38
@@2:	mov	ax, di	;@1CD3B
	inc	di	;@1CD3D
	push	ax	;@1CD3E
	db	9Ah, 2Ah, 0, 30h, 3	; lcall 0x330, 0x2a	;@1CD3F
	mov	word ptr [bp-10h], ax	;@1CD44
	cmp	ax, 0FFFFh	;@1CD47
	jne	@@1	;@1CD4A
	les	bx, dword ptr [bp-0Eh]	;@1CD4C
	mov	byte ptr es:[bx], 0	;@1CD4F
	push	ss	;@1CD53
	lea	ax, [bp-0Ah]	;@1CD54
	push	ax	;@1CD57
	push	ds	;@1CD58
	mov	ax, 731h	;@1CD59
	push	ax	;@1CD5C
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@1CD5D
	or	ax, ax	;@1CD62
	jne	@@3	;@1CD64
	mov	word ptr ds:[669Ah], 1	;@1CD66
	jmp	short @@5	;@1CD6C
@@3:	push	ss	;@1CD6E
	lea	ax, [bp-0Ah]	;@1CD6F
	push	ax	;@1CD72
	push	ds	;@1CD73
	mov	ax, 735h	;@1CD74
	push	ax	;@1CD77
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@1CD78
	or	ax, ax	;@1CD7D
	jne	@@4	;@1CD7F
	mov	word ptr ds:[669Ah], 2	;@1CD81
	jmp	short @@5	;@1CD87
@@4:	mov	word ptr ds:[669Ah], 0	;@1CD89
	mov	ax, 80h	;@1CD8F
	push	ax	;@1CD92
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1CD93
@@5:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@1CD98
	pop	di	;@1CD9D
	pop	si	;@1CD9E
	mov	sp, bp	;@1CD9F
	pop	bp	;@1CDA1
	dec	bp	;@1CDA2
	ret	;@1CDA3
C0UNLINK:	inc	bp	;@1CDA4
	push	bp	;@1CDA5
	mov	bp, sp	;@1CDA6
	push	si	;@1CDA8
	cmp	word ptr ds:[65DAh], 0	;@1CDA9
	jne	@@1	;@1CDAE
	mov	ax, 0B5h	;@1CDB0
	push	ax	;@1CDB3
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1CDB4
	jmp	short @@2	;@1CDB9
@@1:	mov	si, word ptr ds:[65DAh]	;@1CDBB
	mov	es, word ptr ds:[64D0h]	;@1CDBF
	mov	ax, word ptr es:[si+2]	;@1CDC3
	mov	word ptr ds:[65DAh], ax	;@1CDC7
	mov	ax, word ptr es:[si]	;@1CDCA
	mov	word ptr ds:[669Ah], ax	;@1CDCD
	push	ds	;@1CDD0
	mov	ax, 64D0h	;@1CDD1
	push	ax	;@1CDD4
	push	si	;@1CDD5
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@1CDD6
@@2:	pop	si	;@1CDDB
	pop	bp	;@1CDDC
	dec	bp	;@1CDDD
	ret	;@1CDDE
	push	bp	;@1CDDF
	mov	bp, sp	;@1CDE0
	db	9Ah, 20h, 0, 8, 2	; lcall 0x208, 0x20	;@1CDE2
	cmp	word ptr ds:[60DEh], 0	;@1CDE7
	je	@@3	;@1CDEC
	jmp	@@15	;@1CDEE
@@3:	mov	al, byte ptr ds:[60E8h]	;@1CDF1
	mov	ah, 0	;@1CDF4
	or	ax, ax	;@1CDF6
	je	@@4	;@1CDF8
	jmp	@@15	;@1CDFA
@@4:	mov	ax, 0B2h	;@1CDFD
	push	ax	;@1CE00
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1CE01
	jmp	@@15	;@1CE06
@@5:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@1CE09
@@6:	cmp	byte ptr ds:[60E8h], 0	;@1CE0E
	jne	@@7	;@1CE13
	cmp	byte ptr ds:[64BCh], 0	;@1CE15
	je	@@8	;@1CE1A
@@7:	cmp	word ptr ds:[60DEh], 7	;@1CE1C
	je	@@5	;@1CE21
@@8:	cmp	word ptr ds:[60DEh], 0	;@1CE23
	jne	@@9	;@1CE28
	jmp	@@16	;@1CE2A
@@9:	cmp	word ptr ds:[60DEh], 36h	;@1CE2D
	jne	@@12	;@1CE32
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@1CE34
	cmp	word ptr ds:[847Ch], 34h	;@1CE39
	jne	@@12	;@1CE3E
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@1CE40
	call	C0LINKAGE	;@1CE45
	cmp	word ptr ds:[60DEh], 5	;@1CE48
	jne	@@10	;@1CE4D
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@1CE4F
	jmp	short @@15	;@1CE54
@@10:	cmp	word ptr ds:[60DEh], 5	;@1CE56
	je	@@11	;@1CE5B
	cmp	word ptr ds:[60DEh], 0	;@1CE5D
	je	@@11	;@1CE62
	call	C0DECL	;@1CE64
@@11:	call	C0UNLINK	;@1CE67
	jmp	short @@15	;@1CE6A
@@12:	cmp	word ptr ds:[60DEh], 6	;@1CE6C
	jne	@@13	;@1CE71
	call	C0UNLINK	;@1CE73
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@1CE76
	jmp	short @@15	;@1CE7B
@@13:	cmp	word ptr ds:[60DEh], 5	;@1CE7D
	je	@@14	;@1CE82
	cmp	word ptr ds:[60DEh], 0	;@1CE84
	je	@@14	;@1CE89
	call	C0DECL	;@1CE8B
	jmp	short @@15	;@1CE8E
@@14:	mov	ax, 0CDh	;@1CE90
	push	ax	;@1CE93
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@1CE94
	mov	byte ptr ds:[6694h], 1	;@1CE99
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@1CE9E
	mov	ax, 36h	;@1CEA3
	push	ax	;@1CEA6
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@1CEA7
@@15:	cmp	word ptr ds:[60DEh], 0	;@1CEAC
	je	@@16	;@1CEB1
	jmp	@@6	;@1CEB3
@@16:	cmp	byte ptr ds:[64BCh], 0	;@1CEB6
	je	@@17	;@1CEBB
	db	9Ah, 25h, 0, 28h, 2	; lcall 0x228, 0x25	;@1CEBD
@@17:	db	9Ah, 20h, 0, 70h, 2	; lcall 0x270, 0x20	;@1CEC2
	pop	bp	;@1CEC7
	retf	;@1CEC8
O056	ends

G1CEC9	segment byte public 'CODE'
	db	0E8h, 2, 74h, 2, 31h, 2, 0B6h, 1, 4Ch, 1, 3Bh, 1, 6, 1, 0FBh, 0	;@1CEC9
	db	0BAh, 0, 0D1h, 7, 0BFh, 7, 9Eh, 7, 39h, 7, 0C1h, 6, 7Dh, 6, 6Ah
	db	6, 53h, 6, 19h, 6, 99h, 5, 6Ah, 5, 2Ah, 5, 0CBh, 4, 0BEh, 4, 85h
	db	4, 2Dh, 4, 1Eh, 4, 0EAh, 0Bh, 2Ch, 0Bh, 0D8h, 0Ah, 8Fh, 0Ah, 82h
	db	0Ah, 34h, 0Ah, 26h, 0Ah, 0F8h, 9, 0C5h, 9, 0A1h, 9, 9Bh, 9, 1Fh
	db	9, 15h, 9, 0E6h, 8, 0DAh, 8, 0B6h, 8, 88h, 8, 76h, 8, 0EBh, 0Fh
	db	0B7h, 0Fh, 0ABh, 0Fh, 91h, 0Fh, 6Dh, 0Fh, 61h, 0Fh, 50h, 0Fh, 45h
	db	0Fh, 10h, 0Fh, 0D3h, 0Eh, 0C1h, 0Eh, 0A1h, 0Eh, 94h, 0Eh, 7Fh
	db	0Eh, 45h, 0Eh, 34h, 0Eh, 0FAh, 0Dh, 0DBh, 0Dh, 0D4h, 0Dh, 92h
	db	0Dh, 86h, 0Dh, 33h, 0Dh, 0FEh, 0Ch, 0D8h, 0Ch, 0CEh, 0Ch, 0C1h
	db	0Ch, 0BAh, 0Ch, 85h, 0Ch, 75h, 0Ch, 39h, 0Ch, 0E7h, 13h, 0DBh
	db	13h, 0A4h, 13h, 5Bh, 13h, 4Eh, 13h, 0Ah, 13h, 0DDh, 12h, 0CAh
	db	12h, 0C0h, 12h, 9Ch, 12h, 93h, 12h, 89h, 12h, 6Fh, 12h, 64h, 12h
	db	42h, 12h, 35h, 12h, 1Fh, 12h, 0Ch, 12h, 0E8h, 11h, 0D6h, 11h, 0ADh
	db	11h, 87h, 11h, 78h, 11h, 59h, 11h, 52h, 11h, 9, 11h, 0E4h, 10h
	db	0D4h, 10h, 0CEh, 10h, 0ADh, 10h, 0A0h, 10h, 8Bh, 10h, 5Eh, 10h
	db	45h, 10h, 3Bh, 10h, 2Eh, 10h, 0ECh, 17h, 0E4h, 17h, 0C5h, 17h
	db	0B9h, 17h, 97h, 17h, 7Bh, 17h, 76h, 17h, 5Bh, 17h, 40h, 17h, 22h
	db	17h, 0E3h, 16h, 0C4h, 16h, 0A6h, 16h, 94h, 16h, 87h, 16h, 4Fh
	db	16h, 1Ch, 16h, 0B6h, 15h, 8Dh, 15h, 88h, 15h, 74h, 15h, 40h, 15h
	db	29h, 15h, 0E6h, 14h, 98h, 14h, 80h, 14h, 6Eh, 14h, 56h, 14h, 47h
	db	14h, 4, 14h, 0A5h, 18h, 0A0h, 18h, 8Ah, 18h, 81h, 18h, 77h, 18h
	db	59h, 18h, 32h, 18h, 23h, 18h, 17h, 18h, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0
G1CEC9	ends

O057	segment para public 'CODE'
	assume	cs:O057
L1D000:	push	bp	;@1D000
	mov	bp, sp	;@1D001
	push	si	;@1D003
	mov	si, word ptr [bp+6]	;@1D004
	test	si, 1	;@1D007
	db	74h, 10h	; je @@1	;@1D00B
	mov	bx, si	;@1D00D
	db	81h, 0E3h, 0FEh, 0FFh	; and bx, 0FFFEh	;@1D00F
	db	8Eh, 6, 0A6h, 64h	; mov es, word ptr ds:[64A6h]	;@1D013
	mov	ax, word ptr es:[bx+4]	;@1D017
	jmp	short @@2	;@1D01B
@@1:	mov	es, word ptr ds:[65DEh]	;@1D01D
	mov	ax, word ptr es:[si+4]	;@1D021
@@2:	pop	si	;@1D025
	pop	bp	;@1D026
	retf	2	;@1D027
	push	bp	;@1D02A
	mov	bp, sp	;@1D02B
	push	si	;@1D02D
	mov	si, word ptr [bp+6]	;@1D02E
	test	si, 1	;@1D031
	db	74h, 10h	; je @@3	;@1D035
	mov	bx, si	;@1D037
	db	81h, 0E3h, 0FEh, 0FFh	; and bx, 0FFFEh	;@1D039
	db	8Eh, 6, 0A6h, 64h	; mov es, word ptr ds:[64A6h]	;@1D03D
	mov	ax, word ptr es:[bx+2]	;@1D041
	jmp	short @@4	;@1D045
@@3:	mov	es, word ptr ds:[65DEh]	;@1D047
	mov	ax, word ptr es:[si+2]	;@1D04B
@@4:	pop	si	;@1D04F
	pop	bp	;@1D050
	retf	2	;@1D051
	push	bp	;@1D054
	mov	bp, sp	;@1D055
	push	word ptr [bp+6]	;@1D057
	db	9Ah, 6Bh, 0, 28h, 3	; lcall 0x328, 0x6b	;@1D05A
	mov	es, word ptr ds:[662Ch]	;@1D05F
	mov	bx, ax	;@1D063
	mov	al, byte ptr es:[bx+7]	;@1D065
	mov	ah, 0	;@1D069
	sar	ax, 1	;@1D06B
	sar	ax, 1	;@1D06D
	sar	ax, 1	;@1D06F
	pop	bp	;@1D071
	retf	2	;@1D072
	push	bp	;@1D075
	mov	bp, sp	;@1D076
	push	si	;@1D078
	mov	si, word ptr [bp+6]	;@1D079
	cmp	byte ptr ds:[64BCh], 0	;@1D07C
	je	@@5	;@1D081
	mov	es, word ptr ds:[65B6h]	;@1D083
	cmp	word ptr es:[si], 0Dh	;@1D087
	jne	@@5	;@1D08B
	cmp	byte ptr es:[si+0Dh], 0Bh	;@1D08D
	jne	@@5	;@1D092
	mov	bx, word ptr es:[si]	;@1D094
	test	byte ptr [bx+9EAh], 14h	;@1D097
	je	@@5	;@1D09C
	mov	bx, word ptr es:[si+7]	;@1D09E
	cmp	word ptr es:[bx], 12h	;@1D0A2
	jne	@@5	;@1D0A6
	mov	al, 13h	;@1D0A8
	jmp	short @@7	;@1D0AA
@@5:	mov	es, word ptr ds:[65B6h]	;@1D0AC
	cmp	word ptr es:[si], 15h	;@1D0B0
	jne	@@6	;@1D0B4
	mov	bx, word ptr es:[si+5]	;@1D0B6
	mov	es, word ptr ds:[615Ah]	;@1D0BA
	mov	bx, word ptr es:[bx+4]	;@1D0BE
	mov	es, word ptr ds:[65B6h]	;@1D0C2
	mov	al, byte ptr es:[bx]	;@1D0C6
	jmp	short @@7	;@1D0C9
@@6:	mov	es, word ptr ds:[65B6h]	;@1D0CB
	mov	al, byte ptr es:[si]	;@1D0CF
@@7:	pop	si	;@1D0D2
	pop	bp	;@1D0D3
	retf	2	;@1D0D4
	push	bp	;@1D0D7
	mov	bp, sp	;@1D0D8
	push	si	;@1D0DA
	push	word ptr [bp+6]	;@1D0DB
	call	dword ptr ds:[8384h]	;@1D0DE
	mov	si, ax	;@1D0E2
	jmp	short @@9	;@1D0E4
@@8:	mov	es, word ptr ds:[65B6h]	;@1D0E6
	mov	si, word ptr es:[si+7]	;@1D0EA
@@9:	mov	es, word ptr ds:[65B6h]	;@1D0EE
	cmp	word ptr es:[si], 11h	;@1D0F2
	je	@@8	;@1D0F6
	cmp	byte ptr ds:[64BCh], 0	;@1D0F8
	je	@@10	;@1D0FD
	cmp	word ptr es:[si], 0Dh	;@1D0FF
	jne	@@10	;@1D103
	cmp	byte ptr es:[si+0Dh], 0Bh	;@1D105
	jne	@@10	;@1D10A
	mov	bx, word ptr es:[si]	;@1D10C
	test	byte ptr [bx+9EAh], 14h	;@1D10F
	je	@@10	;@1D114
	mov	bx, word ptr es:[si+7]	;@1D116
	cmp	word ptr es:[bx], 12h	;@1D11A
	jne	@@10	;@1D11E
	mov	al, 13h	;@1D120
	jmp	short @@12	;@1D122
@@10:	mov	es, word ptr ds:[65B6h]	;@1D124
	cmp	word ptr es:[si], 15h	;@1D128
	jne	@@11	;@1D12C
	mov	bx, word ptr es:[si+5]	;@1D12E
	mov	es, word ptr ds:[615Ah]	;@1D132
	mov	bx, word ptr es:[bx+4]	;@1D136
	mov	es, word ptr ds:[65B6h]	;@1D13A
	mov	al, byte ptr es:[bx]	;@1D13E
	jmp	short @@12	;@1D141
@@11:	mov	es, word ptr ds:[65B6h]	;@1D143
	mov	al, byte ptr es:[si]	;@1D147
@@12:	pop	si	;@1D14A
	pop	bp	;@1D14B
	retf	2	;@1D14C
	push	bp	;@1D14F
	mov	bp, sp	;@1D150
	push	si	;@1D152
	mov	si, word ptr [bp+6]	;@1D153
	test	si, 1	;@1D156
	db	74h, 0Fh	; je @@13	;@1D15A
	mov	bx, si	;@1D15C
	db	81h, 0E3h, 0FEh, 0FFh	; and bx, 0FFFEh	;@1D15E
	db	8Eh, 6, 0A6h, 64h	; mov es, word ptr ds:[64A6h]	;@1D162
	mov	ax, word ptr es:[bx]	;@1D166
	jmp	short @@14	;@1D169
@@13:	mov	es, word ptr ds:[65DEh]	;@1D16B
	mov	ax, word ptr es:[si]	;@1D16F
@@14:	pop	si	;@1D172
	pop	bp	;@1D173
	retf	2	;@1D174
	push	bp	;@1D177
	mov	bp, sp	;@1D178
	push	si	;@1D17A
	mov	si, word ptr [bp+6]	;@1D17B
	test	si, 1	;@1D17E
	db	74h, 12h	; je @@15	;@1D182
	mov	bx, si	;@1D184
	db	81h, 0E3h, 0FEh, 0FFh	; and bx, 0FFFEh	;@1D186
	db	8Eh, 6, 0A6h, 64h	; mov es, word ptr ds:[64A6h]	;@1D18A
	db	26h, 81h, 4Fh, 8, 20h, 0	; or word ptr es:[bx+8], 20h	;@1D18E
	db	0EBh, 0Ah	; jmp short @@16	;@1D194
@@15:	mov	es, word ptr ds:[65DEh]	;@1D196
	db	26h, 81h, 4Ch, 8, 20h, 0	; or word ptr es:[si+8], 20h	;@1D19A
@@16:	db	5Eh	; pop si	;@1D1A0
	pop	bp	;@1D1A1
	retf	2	;@1D1A2
	push	bp	;@1D1A5
	mov	bp, sp	;@1D1A6
	push	si	;@1D1A8
	push	di	;@1D1A9
	mov	si, word ptr [bp+8]	;@1D1AA
	mov	di, word ptr [bp+6]	;@1D1AD
	test	si, 1	;@1D1B0
	db	74h, 10h	; je @@17	;@1D1B4
	mov	bx, si	;@1D1B6
	db	81h, 0E3h, 0FEh, 0FFh	; and bx, 0FFFEh	;@1D1B8
	db	8Eh, 6, 0A6h, 64h	; mov es, word ptr ds:[64A6h]	;@1D1BC
	mov	word ptr es:[bx+4], di	;@1D1C0
	jmp	short @@18	;@1D1C4
@@17:	mov	es, word ptr ds:[65DEh]	;@1D1C6
	mov	word ptr es:[si+4], di	;@1D1CA
@@18:	pop	di	;@1D1CE
	pop	si	;@1D1CF
	pop	bp	;@1D1D0
	retf	4	;@1D1D1
	push	bp	;@1D1D4
	mov	bp, sp	;@1D1D5
	push	si	;@1D1D7
	push	di	;@1D1D8
	mov	si, word ptr [bp+8]	;@1D1D9
	mov	di, word ptr [bp+6]	;@1D1DC
	test	si, 1	;@1D1DF
	db	74h, 10h	; je @@19	;@1D1E3
	mov	bx, si	;@1D1E5
	db	81h, 0E3h, 0FEh, 0FFh	; and bx, 0FFFEh	;@1D1E7
	db	8Eh, 6, 0A6h, 64h	; mov es, word ptr ds:[64A6h]	;@1D1EB
	mov	word ptr es:[bx+2], di	;@1D1EF
	jmp	short @@20	;@1D1F3
@@19:	mov	es, word ptr ds:[65DEh]	;@1D1F5
	mov	word ptr es:[si+2], di	;@1D1F9
@@20:	pop	di	;@1D1FD
	pop	si	;@1D1FE
	pop	bp	;@1D1FF
	retf	4	;@1D200
	push	bp	;@1D203
	mov	bp, sp	;@1D204
	push	si	;@1D206
	push	di	;@1D207
	mov	si, word ptr [bp+8]	;@1D208
	mov	di, word ptr [bp+6]	;@1D20B
	test	si, 1	;@1D20E
	db	74h, 1Ch	; je @@21	;@1D212
	mov	bx, si	;@1D214
	db	81h, 0E3h, 0FEh, 0FFh	; and bx, 0FFFEh	;@1D216
	db	8Eh, 6, 0A6h, 64h	; mov es, word ptr ds:[64A6h]	;@1D21A
	db	26h, 81h, 4Fh, 8, 8, 0	; or word ptr es:[bx+8], 8	;@1D21E
	db	8Bh, 0DEh	; mov bx, si	;@1D224
	db	81h, 0E3h, 0FEh, 0FFh	; and bx, 0FFFEh	;@1D226
	db	26h, 89h, 7Fh, 2	; mov word ptr es:[bx+2], di	;@1D22A
	db	0EBh, 0Eh	; jmp short @@22	;@1D22E
@@21:	mov	es, word ptr ds:[65DEh]	;@1D230
	db	26h, 81h, 4Ch, 8, 8, 0	; or word ptr es:[si+8], 8	;@1D234
	db	26h, 89h, 7Ch, 2	; mov word ptr es:[si+2], di	;@1D23A
@@22:	pop	di	;@1D23E
	pop	si	;@1D23F
	pop	bp	;@1D240
	retf	4	;@1D241
	push	bp	;@1D244
	mov	bp, sp	;@1D245
	push	si	;@1D247
	push	di	;@1D248
	mov	si, word ptr [bp+8]	;@1D249
	mov	di, word ptr [bp+6]	;@1D24C
	test	si, 1	;@1D24F
	db	74h, 0Fh	; je @@23	;@1D253
	mov	bx, si	;@1D255
	db	81h, 0E3h, 0FEh, 0FFh	; and bx, 0FFFEh	;@1D257
	db	8Eh, 6, 0A6h, 64h	; mov es, word ptr ds:[64A6h]	;@1D25B
	mov	word ptr es:[bx], di	;@1D25F
	jmp	short @@24	;@1D262
@@23:	mov	es, word ptr ds:[65DEh]	;@1D264
	mov	word ptr es:[si], di	;@1D268
@@24:	pop	di	;@1D26B
	pop	si	;@1D26C
	pop	bp	;@1D26D
	retf	4	;@1D26E
	push	bp	;@1D271
	mov	bp, sp	;@1D272
	push	si	;@1D274
	mov	si, word ptr [bp+6]	;@1D275
	mov	es, word ptr ds:[65B6h]	;@1D278
	cmp	word ptr es:[si], 0Dh	;@1D27C
	jne	@@25	;@1D280
	cmp	word ptr es:[si+9], 0	;@1D282
	je	@@25	;@1D287
	mov	ax, 1	;@1D289
	jmp	short @@26	;@1D28C
@@25:	xor	ax, ax	;@1D28E
@@26:	pop	si	;@1D290
	pop	bp	;@1D291
	retf	2	;@1D292
	push	bp	;@1D295
	mov	bp, sp	;@1D296
	push	si	;@1D298
	mov	si, word ptr [bp+6]	;@1D299
	mov	es, word ptr ds:[65B6h]	;@1D29C
	cmp	word ptr es:[si], 0Dh	;@1D2A0
	jne	@@27	;@1D2A4
	mov	al, byte ptr es:[si+0Dh]	;@1D2A6
	cbw	;@1D2AA
	jmp	short @@28	;@1D2AB
@@27:	xor	ax, ax	;@1D2AD
@@28:	pop	si	;@1D2AF
	pop	bp	;@1D2B0
	retf	2	;@1D2B1
	push	bp	;@1D2B4
	mov	bp, sp	;@1D2B5
	mov	bx, word ptr [bp+6]	;@1D2B7
	mov	es, word ptr ds:[65B6h]	;@1D2BA
	mov	al, byte ptr es:[bx+0Ch]	;@1D2BE
	mov	ah, 0	;@1D2C2
	pop	bp	;@1D2C4
	retf	2	;@1D2C5
	push	bp	;@1D2C8
	mov	bp, sp	;@1D2C9
	mov	bx, word ptr [bp+6]	;@1D2CB
	mov	es, word ptr ds:[65B6h]	;@1D2CE
	mov	al, byte ptr es:[bx+0Bh]	;@1D2D2
	mov	ah, 0	;@1D2D6
	pop	bp	;@1D2D8
	retf	2	;@1D2D9
	push	bp	;@1D2DC
	mov	bp, sp	;@1D2DD
	push	word ptr [bp+6]	;@1D2DF
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1D2E2
	pop	bp	;@1D2E7
	retf	2	;@1D2E8
	push	bp	;@1D2EB
	mov	bp, sp	;@1D2EC
	mov	al, byte ptr [bp+6]	;@1D2EE
	mov	ah, 0	;@1D2F1
	shl	ax, 1	;@1D2F3
	les	bx, dword ptr ds:[6638h]	;@1D2F5
	add	bx, ax	;@1D2F9
	mov	ax, word ptr es:[bx]	;@1D2FB
	pop	bp	;@1D2FE
	retf	2	;@1D2FF
	push	bp	;@1D302
	mov	bp, sp	;@1D303
	push	word ptr [bp+6]	;@1D305
	db	9Ah, 6Bh, 0, 28h, 3	; lcall 0x328, 0x6b	;@1D308
	mov	es, word ptr ds:[662Ch]	;@1D30D
	mov	bx, ax	;@1D311
	mov	ax, word ptr es:[bx+4]	;@1D313
	pop	bp	;@1D317
	retf	2	;@1D318
	push	bp	;@1D31B
	mov	bp, sp	;@1D31C
	push	si	;@1D31E
	push	di	;@1D31F
	mov	di, word ptr [bp+8]	;@1D320
	push	ds	;@1D323
	push	di	;@1D324
	xor	ax, ax	;@1D325
	push	ax	;@1D327
	db	9Ah, 20h, 0, 40h, 3	; lcall 0x340, 0x20	;@1D328
	push	ax	;@1D32D
	push	word ptr ds:[65F8h]	;@1D32E
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@1D332
	mov	si, ax	;@1D337
	or	si, si	;@1D339
	je	@@29	;@1D33B
	mov	es, word ptr ds:[662Ch]	;@1D33D
	or	byte ptr es:[si+6], 4	;@1D341
	jmp	short @@33	;@1D346
@@29:	push	ds	;@1D348
	push	di	;@1D349
	push	word ptr ds:[65F6h]	;@1D34A
	xor	ax, ax	;@1D34E
	push	ax	;@1D350
	push	ax	;@1D351
	db	9Ah, 9Dh, 0, 28h, 3	; lcall 0x328, 0x9d	;@1D352
	mov	si, ax	;@1D357
	mov	es, word ptr ds:[662Ch]	;@1D359
	or	byte ptr es:[si+6], 4	;@1D35D
	cmp	word ptr [bp+6], 0	;@1D362
	je	@@30	;@1D366
	or	byte ptr es:[si+6], 40h	;@1D368
	jmp	short @@31	;@1D36D
@@30:	mov	es, word ptr ds:[662Ch]	;@1D36F
	and	byte ptr es:[si+6], 0BFh	;@1D373
@@31:	cmp	byte ptr ds:[64BCh], 0	;@1D378
	je	@@32	;@1D37D
	mov	es, word ptr ds:[662Ch]	;@1D37F
	mov	word ptr es:[si+11h], 2	;@1D383
@@32:	mov	al, 0	;@1D389
	push	ax	;@1D38B
	db	9Ah, 0D4h, 0, 28h, 3	; lcall 0x328, 0xd4	;@1D38C
@@33:	push	si	;@1D391
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1D392
	pop	di	;@1D397
	pop	si	;@1D398
	pop	bp	;@1D399
	retf	4	;@1D39A
	push	bp	;@1D39D
	mov	bp, sp	;@1D39E
	push	word ptr ds:[65C0h]	;@1D3A0
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1D3A4
	cmp	ax, word ptr [bp+6]	;@1D3A9
	jne	@@34	;@1D3AC
	mov	ax, 1	;@1D3AE
	jmp	short @@35	;@1D3B1
@@34:	xor	ax, ax	;@1D3B3
@@35:	pop	bp	;@1D3B5
	retf	2	;@1D3B6
	push	bp	;@1D3B9
	mov	bp, sp	;@1D3BA
	push	word ptr ds:[65C0h]	;@1D3BC
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1D3C0
	pop	bp	;@1D3C5
	retf	;@1D3C6
	push	bp	;@1D3C7
	mov	bp, sp	;@1D3C8
	sub	sp, 6	;@1D3CA
	push	si	;@1D3CD
	push	di	;@1D3CE
	mov	si, word ptr [bp+6]	;@1D3CF
	mov	es, word ptr ds:[65B6h]	;@1D3D2
	mov	bx, word ptr es:[si]	;@1D3D6
	test	byte ptr [bx+9EAh], 14h	;@1D3D9
	je	@@36	;@1D3DE
	mov	si, word ptr es:[si+7]	;@1D3E0
@@36:	mov	es, word ptr ds:[65B6h]	;@1D3E4
	test	byte ptr es:[si+0Ch], 8	;@1D3E8
	je	@@37	;@1D3ED
	mov	ax, 7FFFh	;@1D3EF
	jmp	short @@42	;@1D3F2
@@37:	xor	di, di	;@1D3F4
	mov	es, word ptr ds:[65B6h]	;@1D3F6
	mov	ax, word ptr es:[si+9]	;@1D3FA
	mov	word ptr [bp-2], ax	;@1D3FE
	jmp	short @@39	;@1D401
@@38:	mov	es, word ptr ds:[6644h]	;@1D403
	mov	bx, word ptr [bp-2]	;@1D407
	mov	ax, word ptr es:[bx]	;@1D40A
	mov	word ptr [bp-2], ax	;@1D40D
	inc	di	;@1D410
@@39:	cmp	word ptr [bp-2], 0	;@1D411
	jne	@@38	;@1D415
	mov	es, word ptr ds:[65B6h]	;@1D417
	mov	ax, word ptr es:[si+7]	;@1D41B
	mov	word ptr [bp-4], ax	;@1D41F
	push	word ptr [bp-4]	;@1D422
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1D425
	mov	word ptr [bp-6], ax	;@1D42A
	mov	es, word ptr ds:[65B6h]	;@1D42D
	mov	bx, word ptr [bp-4]	;@1D431
	mov	bx, word ptr es:[bx]	;@1D434
	test	byte ptr [bx+9EAh], 40h	;@1D437
	je	@@41	;@1D43C
	cmp	word ptr [bp-6], 4	;@1D43E
	ja	@@40	;@1D442
	cmp	word ptr [bp-6], 3	;@1D444
	je	@@40	;@1D448
	mov	bx, word ptr [bp-4]	;@1D44A
	test	byte ptr es:[bx+2], 4	;@1D44D
	je	@@41	;@1D452
@@40:	inc	di	;@1D454
@@41:	mov	ax, di	;@1D455
@@42:	pop	di	;@1D457
	pop	si	;@1D458
	mov	sp, bp	;@1D459
	pop	bp	;@1D45B
	retf	2	;@1D45C
	push	bp	;@1D45F
	mov	bp, sp	;@1D460
	dec	sp	;@1D462
	dec	sp	;@1D463
	push	si	;@1D464
	push	di	;@1D465
	mov	di, word ptr [bp+8]	;@1D466
	mov	word ptr [bp-2], 0	;@1D469
	mov	ax, 1Bh	;@1D46E
	push	ax	;@1D471
	push	di	;@1D472
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@1D473
	mov	si, ax	;@1D478
	mov	es, word ptr ds:[83A2h]	;@1D47A
	mov	byte ptr es:[si+6], 0	;@1D47E
	mov	byte ptr es:[si+7], 0	;@1D483
	cmp	word ptr es:[di], 1	;@1D488
	jne	@@43	;@1D48C
	push	word ptr es:[di+0Ah]	;@1D48E
	db	9Ah, 89h, 0, 28h, 3	; lcall 0x328, 0x89	;@1D492
	test	ax, 10h	;@1D497
	je	@@43	;@1D49A
	mov	word ptr [bp-2], 0Fh	;@1D49C
@@43:	push	word ptr [bp+0Ah]	;@1D4A1
	cmp	word ptr [bp+6], 0	;@1D4A4
	je	@@44	;@1D4A8
	mov	ax, 10h	;@1D4AA
	jmp	short @@45	;@1D4AD
@@44:	mov	ax, word ptr [bp-2]	;@1D4AF
@@45:	push	ax	;@1D4B2
	mov	al, 0	;@1D4B3
	push	ax	;@1D4B5
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@1D4B6
	mov	es, word ptr ds:[83A2h]	;@1D4BB
	mov	word ptr es:[si+8], ax	;@1D4BF
	cmp	word ptr es:[di], 5	;@1D4C3
	je	@@46	;@1D4C7
	cmp	word ptr es:[di], 4	;@1D4C9
	je	@@46	;@1D4CD
	cmp	word ptr es:[di], 7	;@1D4CF
	jne	@@47	;@1D4D3
@@46:	cmp	byte ptr ds:[79EEh], 0	;@1D4D5
	jne	@@47	;@1D4DA
	cmp	byte ptr ds:[1733h], 0	;@1D4DC
	je	@@47	;@1D4E1
	mov	es, word ptr ds:[83A2h]	;@1D4E3
	mov	bx, word ptr es:[si+8]	;@1D4E7
	mov	es, word ptr ds:[65B6h]	;@1D4EB
	mov	byte ptr es:[bx+0Dh], 3	;@1D4EF
@@47:	mov	es, word ptr ds:[83A2h]	;@1D4F4
	push	word ptr es:[si+8]	;@1D4F8
	call	dword ptr ds:[8378h]	;@1D4FC
	mov	ah, 0	;@1D500
	mov	es, word ptr ds:[83A2h]	;@1D502
	mov	word ptr es:[si+2], ax	;@1D506
	mov	ax, si	;@1D50A
	pop	di	;@1D50C
	pop	si	;@1D50D
	mov	sp, bp	;@1D50E
	pop	bp	;@1D510
	retf	6	;@1D511
	push	bp	;@1D514
	mov	bp, sp	;@1D515
	push	word ptr [bp+6]	;@1D517
	db	9Ah, 0C0h, 0, 0D8h, 2	; lcall 0x2d8, 0xc0	;@1D51A
	push	ax	;@1D51F
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1D520
	pop	bp	;@1D525
	retf	2	;@1D526
	push	bp	;@1D529
	mov	bp, sp	;@1D52A
	mov	ax, word ptr [bp+6]	;@1D52C
	pop	bp	;@1D52F
	retf	2	;@1D530
O057	ends

G1D533	segment byte public 'CODE'
	db	0C3h, 3, 0A7h, 3, 95h, 3, 8Fh, 3, 55h, 3, 35h, 3, 2Bh, 3, 0Bh	;@1D533
	db	3, 0E5h, 2, 5Dh, 0, 23h, 5, 1Dh, 5, 0B9h, 4, 95h, 4, 76h, 4, 28h
	db	4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G1D533	ends

O058	segment para public 'CODE'
	assume	cs:O058
L1D560:	push	bp	;@1D560
	mov	bp, sp	;@1D561
	cmp	byte ptr ds:[65CAh], 0	;@1D563
	je	@@1	;@1D568
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@1D56A
	jmp	short @@2	;@1D56F
@@1:	xor	ax, ax	;@1D571
@@2:	pop	bp	;@1D573
	retf	;@1D574
	push	bp	;@1D575
	mov	bp, sp	;@1D576
	dec	sp	;@1D578
	dec	sp	;@1D579
	push	si	;@1D57A
	push	di	;@1D57B
	cmp	byte ptr ds:[65CAh], 0	;@1D57C
	jne	@@3	;@1D581
	jmp	@@5	;@1D583
@@3:	mov	bx, word ptr ds:[60F8h]	;@1D586
	mov	es, word ptr ds:[662Ch]	;@1D58A
	mov	si, word ptr es:[bx+4]	;@1D58E
	push	word ptr ds:[60F8h]	;@1D592
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1D596
	mov	word ptr [bp-2], ax	;@1D59B
	cmp	byte ptr ds:[1783h], 3	;@1D59E
	jne	@@4	;@1D5A3
	push	word ptr [bp-2]	;@1D5A5
	call	dword ptr ds:[8350h]	;@1D5A8
	mov	di, ax	;@1D5AC
	cmp	di, -1	;@1D5AE
	je	@@4	;@1D5B1
	cmp	di, word ptr ds:[8880h]	;@1D5B3
	je	@@4	;@1D5B7
	mov	word ptr ds:[8880h], di	;@1D5B9
	push	word ptr ds:[6140h]	;@1D5BD
	db	9Ah, 25h, 0, 0, 5	; lcall 0x500, 0x25	;@1D5C1
	mov	word ptr ds:[6140h], ax	;@1D5C6
@@4:	push	word ptr [bp-2]	;@1D5C9
	mov	es, word ptr ds:[65B6h]	;@1D5CC
	push	word ptr es:[si+7]	;@1D5D0
	push	word ptr es:[si+9]	;@1D5D4
	mov	al, byte ptr es:[si+0Bh]	;@1D5D8
	push	ax	;@1D5DC
	mov	al, byte ptr es:[si+0Ch]	;@1D5DD
	push	ax	;@1D5E1
	push	word ptr ds:[8880h]	;@1D5E2
	push	word ptr ds:[6140h]	;@1D5E6
	push	word ptr ds:[613Eh]	;@1D5EA
	push	word ptr ds:[613Ch]	;@1D5EE
	push	word ptr ds:[613Ah]	;@1D5F2
	db	9Ah, 20h, 0, 90h, 4	; lcall 0x490, 0x20	;@1D5F6
	mov	word ptr ds:[612Ah], ax	;@1D5FB
	push	ds	;@1D5FE
	mov	ax, 8490h	;@1D5FF
	push	ax	;@1D602
	mov	ax, 64h	;@1D603
	push	ax	;@1D606
	db	9Ah, 2Ah, 0, 0E0h, 3	; lcall 0x3e0, 0x2a	;@1D607
	jmp	short @@6	;@1D60C
@@5:	mov	word ptr ds:[612Ah], 0	;@1D60E
@@6:	pop	di	;@1D614
	pop	si	;@1D615
	mov	sp, bp	;@1D616
	pop	bp	;@1D618
	retf	;@1D619
	push	bp	;@1D61A
	mov	bp, sp	;@1D61B
	cmp	byte ptr ds:[65CAh], 0	;@1D61D
	je	@@7	;@1D622
	push	word ptr ds:[612Ah]	;@1D624
	push	word ptr ds:[65A1h]	;@1D628
	push	word ptr ds:[65A3h]	;@1D62C
	db	9Ah, 7Fh, 0, 90h, 4	; lcall 0x490, 0x7f	;@1D630
@@7:	pop	bp	;@1D635
	retf	;@1D636
	push	bp	;@1D637
	mov	bp, sp	;@1D638
	cmp	byte ptr ds:[65CAh], 0	;@1D63A
	je	@@8	;@1D63F
	push	word ptr ds:[65B4h]	;@1D641
	mov	es, word ptr ds:[7A46h]	;@1D645
	mov	bx, word ptr ds:[65B4h]	;@1D649
	mov	bx, word ptr es:[bx]	;@1D64D
	push	word ptr es:[bx+8]	;@1D650
	db	9Ah, 7Ah, 0, 90h, 4	; lcall 0x490, 0x7a	;@1D654
	mov	bx, word ptr ds:[65B4h]	;@1D659
	mov	es, word ptr ds:[7A46h]	;@1D65D
	mov	word ptr es:[bx+8], ax	;@1D661
	push	word ptr ds:[612Ah]	;@1D665
	push	word ptr es:[bx+8]	;@1D669
	push	word ptr ds:[6102h]	;@1D66D
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@1D671
	jmp	short @@9	;@1D676
@@8:	mov	bx, word ptr ds:[65B4h]	;@1D678
	mov	es, word ptr ds:[7A46h]	;@1D67C
	mov	word ptr es:[bx+8], 0	;@1D680
@@9:	pop	bp	;@1D686
	retf	;@1D687
	push	bp	;@1D688
	mov	bp, sp	;@1D689
	cmp	byte ptr ds:[65CAh], 0	;@1D68B
	je	@@10	;@1D690
	push	word ptr ds:[612Ah]	;@1D692
	mov	bx, word ptr ds:[65B4h]	;@1D696
	mov	es, word ptr ds:[7A46h]	;@1D69A
	push	word ptr es:[bx+8]	;@1D69E
	db	9Ah, 6Bh, 0, 90h, 4	; lcall 0x490, 0x6b	;@1D6A2
	push	ax	;@1D6A7
	push	word ptr ds:[6102h]	;@1D6A8
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@1D6AC
@@10:	pop	bp	;@1D6B1
	retf	;@1D6B2
	push	bp	;@1D6B3
	mov	bp, sp	;@1D6B4
	push	si	;@1D6B6
	cmp	byte ptr ds:[65CAh], 0	;@1D6B7
	je	@@11	;@1D6BC
	push	word ptr [bp+0Ch]	;@1D6BE
	db	9Ah, 20h, 0, 10h, 3	; lcall 0x310, 0x20	;@1D6C1
	push	ax	;@1D6C6
	push	word ptr [bp+6]	;@1D6C7
	push	word ptr [bp+8]	;@1D6CA
	push	word ptr ds:[65A1h]	;@1D6CD
	push	word ptr ds:[65A3h]	;@1D6D1
	db	9Ah, 70h, 0, 90h, 4	; lcall 0x490, 0x70	;@1D6D5
	mov	si, ax	;@1D6DA
	push	word ptr ds:[612Ah]	;@1D6DC
	push	si	;@1D6E0
	push	word ptr ds:[6102h]	;@1D6E1
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@1D6E5
	jmp	short @@12	;@1D6EA
@@11:	db	9Ah, 70h, 0, 0D8h, 2	; lcall 0x2d8, 0x70	;@1D6EC
	xor	si, si	;@1D6F1
@@12:	mov	ax, si	;@1D6F3
	pop	si	;@1D6F5
	pop	bp	;@1D6F6
	retf	8	;@1D6F7
	push	bp	;@1D6FA
	mov	bp, sp	;@1D6FB
	cmp	byte ptr ds:[65CAh], 0	;@1D6FD
	je	@@13	;@1D702
	push	word ptr [bp+0Ah]	;@1D704
	push	word ptr [bp+8]	;@1D707
	push	word ptr [bp+6]	;@1D70A
	db	9Ah, 66h, 0, 90h, 4	; lcall 0x490, 0x66	;@1D70D
@@13:	pop	bp	;@1D712
	retf	6	;@1D713
	push	bp	;@1D716
	mov	bp, sp	;@1D717
	dec	sp	;@1D719
	dec	sp	;@1D71A
	cmp	byte ptr ds:[65CAh], 0	;@1D71B
	je	@@14	;@1D720
	xor	ax, ax	;@1D722
	push	ax	;@1D724
	push	word ptr [bp+0Eh]	;@1D725
	db	9Ah, 20h, 0, 10h, 3	; lcall 0x310, 0x20	;@1D728
	push	ax	;@1D72D
	push	word ptr [bp+0Ch]	;@1D72E
	push	word ptr [bp+6]	;@1D731
	push	word ptr [bp+8]	;@1D734
	push	word ptr ds:[65A1h]	;@1D737
	push	word ptr ds:[65A3h]	;@1D73B
	db	9Ah, 48h, 0, 90h, 4	; lcall 0x490, 0x48	;@1D73F
	mov	word ptr [bp-2], ax	;@1D744
	push	word ptr ds:[612Ah]	;@1D747
	push	word ptr [bp-2]	;@1D74B
	push	word ptr ds:[6102h]	;@1D74E
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@1D752
	jmp	short @@15	;@1D757
@@14:	db	9Ah, 70h, 0, 0D8h, 2	; lcall 0x2d8, 0x70	;@1D759
@@15:	mov	sp, bp	;@1D75E
	pop	bp	;@1D760
	retf	0Ah	;@1D761
	push	bp	;@1D764
	mov	bp, sp	;@1D765
	push	si	;@1D767
	push	di	;@1D768
	mov	si, word ptr [bp+0Ch]	;@1D769
	cmp	byte ptr ds:[65CAh], 0	;@1D76C
	je	@@18	;@1D771
	push	word ptr [bp+0Eh]	;@1D773
	db	9Ah, 20h, 0, 10h, 3	; lcall 0x310, 0x20	;@1D776
	mov	di, ax	;@1D77B
	cmp	word ptr [bp+8], 0	;@1D77D
	je	@@16	;@1D781
	mov	ax, 1	;@1D783
	push	ax	;@1D786
	push	di	;@1D787
	push	si	;@1D788
	push	word ptr [bp+6]	;@1D789
	push	word ptr [bp+8]	;@1D78C
	push	word ptr ds:[65A1h]	;@1D78F
	push	word ptr ds:[65A3h]	;@1D793
	db	9Ah, 48h, 0, 90h, 4	; lcall 0x490, 0x48	;@1D797
	jmp	short @@17	;@1D79C
@@16:	mov	ax, 1	;@1D79E
	push	ax	;@1D7A1
	push	di	;@1D7A2
	push	si	;@1D7A3
	xor	ax, ax	;@1D7A4
	push	ax	;@1D7A6
	push	ax	;@1D7A7
	push	ax	;@1D7A8
	push	ax	;@1D7A9
	db	9Ah, 48h, 0, 90h, 4	; lcall 0x490, 0x48	;@1D7AA
@@17:	jmp	short @@19	;@1D7AF
@@18:	db	9Ah, 70h, 0, 0D8h, 2	; lcall 0x2d8, 0x70	;@1D7B1
	xor	ax, ax	;@1D7B6
@@19:	pop	di	;@1D7B8
	pop	si	;@1D7B9
	pop	bp	;@1D7BA
	retf	0Ah	;@1D7BB
	push	bp	;@1D7BE
	mov	bp, sp	;@1D7BF
	dec	sp	;@1D7C1
	dec	sp	;@1D7C2
	cmp	byte ptr ds:[65CAh], 0	;@1D7C3
	je	@@20	;@1D7C8
	mov	ax, 1	;@1D7CA
	push	ax	;@1D7CD
	push	word ptr [bp+0Eh]	;@1D7CE
	db	9Ah, 20h, 0, 10h, 3	; lcall 0x310, 0x20	;@1D7D1
	push	ax	;@1D7D6
	push	word ptr [bp+0Ch]	;@1D7D7
	push	word ptr [bp+6]	;@1D7DA
	push	word ptr [bp+8]	;@1D7DD
	push	word ptr ds:[65A1h]	;@1D7E0
	push	word ptr ds:[65A3h]	;@1D7E4
	db	9Ah, 48h, 0, 90h, 4	; lcall 0x490, 0x48	;@1D7E8
	mov	word ptr [bp-2], ax	;@1D7ED
	push	word ptr ds:[612Ah]	;@1D7F0
	push	word ptr [bp-2]	;@1D7F4
	push	word ptr ds:[6102h]	;@1D7F7
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@1D7FB
	jmp	short @@21	;@1D800
@@20:	db	9Ah, 70h, 0, 0D8h, 2	; lcall 0x2d8, 0x70	;@1D802
@@21:	mov	sp, bp	;@1D807
	pop	bp	;@1D809
	retf	0Ah	;@1D80A
	push	bp	;@1D80D
	mov	bp, sp	;@1D80E
	dec	sp	;@1D810
	dec	sp	;@1D811
	cmp	byte ptr ds:[65CAh], 0	;@1D812
	je	@@22	;@1D817
	push	word ptr [bp+0Ch]	;@1D819
	push	word ptr [bp+6]	;@1D81C
	push	word ptr [bp+8]	;@1D81F
	push	word ptr [bp+6]	;@1D822
	push	word ptr [bp+8]	;@1D825
	db	9Ah, 34h, 0, 90h, 4	; lcall 0x490, 0x34	;@1D828
	mov	word ptr [bp-2], ax	;@1D82D
	push	word ptr ds:[612Ah]	;@1D830
	push	word ptr [bp-2]	;@1D834
	push	word ptr ds:[6102h]	;@1D837
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@1D83B
@@22:	mov	sp, bp	;@1D840
	pop	bp	;@1D842
	retf	8	;@1D843
	push	bp	;@1D846
	mov	bp, sp	;@1D847
	push	si	;@1D849
	push	di	;@1D84A
	mov	si, word ptr [bp+0Ch]	;@1D84B
	cmp	byte ptr ds:[65CAh], 0	;@1D84E
	je	@@25	;@1D853
	or	si, si	;@1D855
	je	@@25	;@1D857
	push	si	;@1D859
	db	9Ah, 20h, 0, 10h, 3	; lcall 0x310, 0x20	;@1D85A
	mov	di, ax	;@1D85F
	cmp	word ptr [bp+8], 0	;@1D861
	je	@@23	;@1D865
	push	di	;@1D867
	push	word ptr [bp+6]	;@1D868
	push	word ptr [bp+8]	;@1D86B
	push	word ptr ds:[65A1h]	;@1D86E
	push	word ptr ds:[65A3h]	;@1D872
	db	9Ah, 75h, 0, 90h, 4	; lcall 0x490, 0x75	;@1D876
	jmp	short @@24	;@1D87B
@@23:	push	di	;@1D87D
	xor	ax, ax	;@1D87E
	push	ax	;@1D880
	push	ax	;@1D881
	push	ax	;@1D882
	push	ax	;@1D883
	db	9Ah, 75h, 0, 90h, 4	; lcall 0x490, 0x75	;@1D884
@@24:	jmp	short @@26	;@1D889
@@25:	db	9Ah, 70h, 0, 0D8h, 2	; lcall 0x2d8, 0x70	;@1D88B
	xor	ax, ax	;@1D890
@@26:	pop	di	;@1D892
	pop	si	;@1D893
	pop	bp	;@1D894
	retf	8	;@1D895
	push	bp	;@1D898
	mov	bp, sp	;@1D899
	dec	sp	;@1D89B
	dec	sp	;@1D89C
	push	si	;@1D89D
	mov	si, word ptr [bp+0Ch]	;@1D89E
	cmp	byte ptr ds:[65CAh], 0	;@1D8A1
	je	@@27	;@1D8A6
	or	si, si	;@1D8A8
	je	@@27	;@1D8AA
	push	si	;@1D8AC
	db	9Ah, 20h, 0, 10h, 3	; lcall 0x310, 0x20	;@1D8AD
	push	ax	;@1D8B2
	push	word ptr [bp+6]	;@1D8B3
	push	word ptr [bp+8]	;@1D8B6
	push	word ptr ds:[65A1h]	;@1D8B9
	push	word ptr ds:[65A3h]	;@1D8BD
	db	9Ah, 75h, 0, 90h, 4	; lcall 0x490, 0x75	;@1D8C1
	mov	word ptr [bp-2], ax	;@1D8C6
	push	word ptr ds:[612Ah]	;@1D8C9
	push	word ptr [bp-2]	;@1D8CD
	push	word ptr ds:[6102h]	;@1D8D0
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@1D8D4
	jmp	short @@28	;@1D8D9
@@27:	db	9Ah, 70h, 0, 0D8h, 2	; lcall 0x2d8, 0x70	;@1D8DB
@@28:	pop	si	;@1D8E0
	mov	sp, bp	;@1D8E1
	pop	bp	;@1D8E3
	retf	8	;@1D8E4
	push	bp	;@1D8E7
	mov	bp, sp	;@1D8E8
	cmp	byte ptr ds:[65CAh], 0	;@1D8EA
	je	@@29	;@1D8EF
	push	word ptr [bp+6]	;@1D8F1
	push	word ptr [bp+8]	;@1D8F4
	push	word ptr ds:[6102h]	;@1D8F7
	db	9Ah, 57h, 0, 90h, 4	; lcall 0x490, 0x57	;@1D8FB
@@29:	pop	bp	;@1D900
	retf	4	;@1D901
	push	bp	;@1D904
	mov	bp, sp	;@1D905
	push	si	;@1D907
	push	di	;@1D908
	mov	si, word ptr [bp+0Ch]	;@1D909
	push	si	;@1D90C
	push	word ptr ds:[64BAh]	;@1D90D
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@1D911
	push	ax	;@1D916
	mov	al, 0	;@1D917
	push	ax	;@1D919
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@1D91A
	mov	si, ax	;@1D91F
	cmp	byte ptr ds:[65CAh], 0	;@1D921
	je	@@32	;@1D926
	push	si	;@1D928
	db	9Ah, 20h, 0, 10h, 3	; lcall 0x310, 0x20	;@1D929
	mov	di, ax	;@1D92E
	cmp	word ptr [bp+8], 0	;@1D930
	je	@@30	;@1D934
	push	di	;@1D936
	push	word ptr [bp+6]	;@1D937
	push	word ptr [bp+8]	;@1D93A
	push	word ptr ds:[65A1h]	;@1D93D
	push	word ptr ds:[65A3h]	;@1D941
	db	9Ah, 5Ch, 0, 90h, 4	; lcall 0x490, 0x5c	;@1D945
	jmp	short @@31	;@1D94A
@@30:	push	di	;@1D94C
	xor	ax, ax	;@1D94D
	push	ax	;@1D94F
	push	ax	;@1D950
	push	ax	;@1D951
	push	ax	;@1D952
	db	9Ah, 5Ch, 0, 90h, 4	; lcall 0x490, 0x5c	;@1D953
@@31:	jmp	short @@33	;@1D958
@@32:	xor	ax, ax	;@1D95A
@@33:	pop	di	;@1D95C
	pop	si	;@1D95D
	pop	bp	;@1D95E
	retf	8	;@1D95F
	push	bp	;@1D962
	mov	bp, sp	;@1D963
	dec	sp	;@1D965
	dec	sp	;@1D966
	cmp	byte ptr ds:[65CAh], 0	;@1D967
	je	@@34	;@1D96C
	push	word ptr [bp+0Ch]	;@1D96E
	db	9Ah, 20h, 0, 10h, 3	; lcall 0x310, 0x20	;@1D971
	push	ax	;@1D976
	push	word ptr [bp+6]	;@1D977
	push	word ptr [bp+8]	;@1D97A
	push	word ptr ds:[65A1h]	;@1D97D
	push	word ptr ds:[65A3h]	;@1D981
	db	9Ah, 5Ch, 0, 90h, 4	; lcall 0x490, 0x5c	;@1D985
	mov	word ptr [bp-2], ax	;@1D98A
	push	word ptr ds:[612Ah]	;@1D98D
	push	word ptr [bp-2]	;@1D991
	push	word ptr ds:[6102h]	;@1D994
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@1D998
	jmp	short @@35	;@1D99D
@@34:	db	9Ah, 70h, 0, 0D8h, 2	; lcall 0x2d8, 0x70	;@1D99F
@@35:	mov	sp, bp	;@1D9A4
	pop	bp	;@1D9A6
	retf	8	;@1D9A7
	push	bp	;@1D9AA
	mov	bp, sp	;@1D9AB
	push	si	;@1D9AD
	mov	si, word ptr [bp+6]	;@1D9AE
	cmp	byte ptr ds:[65CAh], 0	;@1D9B1
	je	@@36	;@1D9B6
	or	si, si	;@1D9B8
	je	@@36	;@1D9BA
	push	word ptr ds:[612Ah]	;@1D9BC
	push	si	;@1D9C0
	push	word ptr ds:[6102h]	;@1D9C1
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@1D9C5
@@36:	pop	si	;@1D9CA
	pop	bp	;@1D9CB
	retf	2	;@1D9CC
	push	bp	;@1D9CF
	mov	bp, sp	;@1D9D0
	push	si	;@1D9D2
	mov	si, word ptr [bp+6]	;@1D9D3
	cmp	byte ptr ds:[65CAh], 0	;@1D9D6
	je	@@37	;@1D9DB
	push	word ptr ds:[612Ah]	;@1D9DD
	push	si	;@1D9E1
	push	word ptr ds:[6102h]	;@1D9E2
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@1D9E6
	push	si	;@1D9EB
	db	9Ah, 52h, 0, 90h, 4	; lcall 0x490, 0x52	;@1D9EC
@@37:	pop	si	;@1D9F1
	pop	bp	;@1D9F2
	retf	2	;@1D9F3
	push	bp	;@1D9F6
	mov	bp, sp	;@1D9F7
	dec	sp	;@1D9F9
	dec	sp	;@1D9FA
	push	si	;@1D9FB
	mov	si, word ptr [bp+6]	;@1D9FC
	push	si	;@1D9FF
	push	word ptr ds:[64BAh]	;@1DA00
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@1DA04
	push	ax	;@1DA09
	mov	al, 1	;@1DA0A
	push	ax	;@1DA0C
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@1DA0D
	mov	si, ax	;@1DA12
	cmp	byte ptr ds:[65CAh], 0	;@1DA14
	je	@@38	;@1DA19
	or	si, si	;@1DA1B
	je	@@38	;@1DA1D
	mov	es, word ptr ds:[83A2h]	;@1DA1F
	cmp	word ptr es:[si], 0	;@1DA23
	je	@@38	;@1DA27
	push	si	;@1DA29
	db	9Ah, 20h, 0, 10h, 3	; lcall 0x310, 0x20	;@1DA2A
	push	ax	;@1DA2F
	xor	ax, ax	;@1DA30
	push	ax	;@1DA32
	push	ax	;@1DA33
	push	ax	;@1DA34
	push	ax	;@1DA35
	db	9Ah, 75h, 0, 90h, 4	; lcall 0x490, 0x75	;@1DA36
	mov	word ptr [bp-2], ax	;@1DA3B
	push	word ptr ds:[612Ah]	;@1DA3E
	push	word ptr [bp-2]	;@1DA42
	push	word ptr ds:[6102h]	;@1DA45
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@1DA49
	jmp	short @@39	;@1DA4E
@@38:	db	9Ah, 70h, 0, 0D8h, 2	; lcall 0x2d8, 0x70	;@1DA50
@@39:	pop	si	;@1DA55
	mov	sp, bp	;@1DA56
	pop	bp	;@1DA58
	retf	2	;@1DA59
	push	bp	;@1DA5C
	mov	bp, sp	;@1DA5D
	push	si	;@1DA5F
	push	di	;@1DA60
	mov	si, word ptr [bp+6]	;@1DA61
	push	si	;@1DA64
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1DA65
	mov	di, ax	;@1DA6A
	push	di	;@1DA6C
	cmp	byte ptr ds:[65CAh], 0	;@1DA6D
	db	74h, 27h	; je @@40	;@1DA72
	push	di	;@1DA74
	mov	es, word ptr ds:[662Ch]	;@1DA75
	mov	bx, word ptr es:[si+4]	;@1DA79
	mov	es, word ptr ds:[65B6h]	;@1DA7D
	mov	al, byte ptr es:[bx]	;@1DA81
	push	ax	;@1DA84
	mov	bx, di	;@1DA85
	db	81h, 0E3h, 0FEh, 0FFh	; and bx, 0FFFEh	;@1DA87
	db	8Eh, 6, 0A6h, 64h	; mov es, word ptr ds:[64A6h]	;@1DA8B
	mov	al, byte ptr es:[bx+8]	;@1DA8F
	push	ax	;@1DA93
	db	9Ah, 2Ah, 0, 0E0h, 4	; lcall 0x4e0, 0x2a	;@1DA94
	jmp	short @@41	;@1DA99
@@40:	xor	ax, ax	;@1DA9B
@@41:	push	ax	;@1DA9D
	call	dword ptr ds:[8364h]	;@1DA9E
	pop	di	;@1DAA2
	pop	si	;@1DAA3
	pop	bp	;@1DAA4
	retf	2	;@1DAA5
	push	bp	;@1DAA8
	mov	bp, sp	;@1DAA9
	dec	sp	;@1DAAB
	dec	sp	;@1DAAC
	push	si	;@1DAAD
	push	di	;@1DAAE
	mov	si, word ptr [bp+6]	;@1DAAF
	cmp	byte ptr ds:[65CAh], 0	;@1DAB2
	je	@@44	;@1DAB7
	push	si	;@1DAB9
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@1DABA
	mov	word ptr [bp-2], ax	;@1DABF
	push	word ptr [bp-2]	;@1DAC2
	call	dword ptr ds:[8350h]	;@1DAC5
	push	ax	;@1DAC9
	call	dword ptr ds:[89F4h]	;@1DACA
	mov	di, ax	;@1DACE
	mov	es, word ptr ds:[662Ch]	;@1DAD0
	push	word ptr es:[si+4]	;@1DAD4
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1DAD8
	or	dx, dx	;@1DADD
	jl	@@43	;@1DADF
	jg	@@42	;@1DAE1
	cmp	ax, 1	;@1DAE3
	jbe	@@43	;@1DAE6
@@42:	cmp	byte ptr ds:[1712h], 0	;@1DAE8
	je	@@43	;@1DAED
	mov	ax, 2	;@1DAEF
	push	ax	;@1DAF2
	call	dword ptr ds:[89F0h]	;@1DAF3
@@43:	push	word ptr [bp-2]	;@1DAF7
	call	dword ptr ds:[89ECh]	;@1DAFA
	jmp	short @@45	;@1DAFE
@@44:	xor	di, di	;@1DB00
@@45:	mov	ax, di	;@1DB02
	pop	di	;@1DB04
	pop	si	;@1DB05
	mov	sp, bp	;@1DB06
	pop	bp	;@1DB08
	retf	2	;@1DB09
	push	bp	;@1DB0C
	mov	bp, sp	;@1DB0D
	cmp	byte ptr ds:[65CAh], 0	;@1DB0F
	je	@@46	;@1DB14
	push	word ptr [bp+6]	;@1DB16
	call	dword ptr ds:[89F4h]	;@1DB19
@@46:	pop	bp	;@1DB1D
	retf	2	;@1DB1E
	push	bp	;@1DB21
	mov	bp, sp	;@1DB22
	push	si	;@1DB24
	cmp	byte ptr ds:[65CAh], 0	;@1DB25
	je	@@49	;@1DB2A
	xor	si, si	;@1DB2C
	jmp	short @@48	;@1DB2E
@@47:	mov	al, 0	;@1DB30
	push	ax	;@1DB32
	call	dword ptr ds:[89FCh]	;@1DB33
	inc	si	;@1DB37
@@48:	cmp	si, word ptr [bp+6]	;@1DB38
	jb	@@47	;@1DB3B
@@49:	pop	si	;@1DB3D
	pop	bp	;@1DB3E
	retf	2	;@1DB3F
	push	bp	;@1DB42
	mov	bp, sp	;@1DB43
	push	si	;@1DB45
	mov	si, word ptr [bp+6]	;@1DB46
	cmp	byte ptr ds:[65CAh], 0	;@1DB49
	je	@@50	;@1DB4E
	or	si, si	;@1DB50
	je	@@50	;@1DB52
	push	si	;@1DB54
	db	9Ah, 20h, 0, 10h, 3	; lcall 0x310, 0x20	;@1DB55
	push	ax	;@1DB5A
	xor	ax, ax	;@1DB5B
	push	ax	;@1DB5D
	db	9Ah, 20h, 0, 78h, 5	; lcall 0x578, 0x20	;@1DB5E
	jmp	short @@51	;@1DB63
@@50:	db	9Ah, 70h, 0, 0D8h, 2	; lcall 0x2d8, 0x70	;@1DB65
@@51:	pop	si	;@1DB6A
	pop	bp	;@1DB6B
	retf	2	;@1DB6C
	push	bp	;@1DB6F
	mov	bp, sp	;@1DB70
	cmp	byte ptr ds:[65CAh], 0	;@1DB72
	je	@@52	;@1DB77
	mov	al, byte ptr [bp+6]	;@1DB79
	push	ax	;@1DB7C
	call	dword ptr ds:[89FCh]	;@1DB7D
	jmp	short @@53	;@1DB81
@@52:	db	9Ah, 70h, 0, 0D8h, 2	; lcall 0x2d8, 0x70	;@1DB83
@@53:	pop	bp	;@1DB88
	retf	2	;@1DB89
O058	ends
	end
