	.286
	locals

STUB	segment para public 'CODE'
	assume	cs:STUB
	assume	ds:STUB
PATH_BUFFER	db	40h dup (0)	; a program's path being built (DPMILOAD.EXE, TASM.EXE)	;@00000

; COMMAND_TAIL: the command tail for EXEC (a length, then the text): this program's own path, then
; the arguments it was given.
COMMAND_TAIL	db	50h dup (0)	;@00040

; EXEC_ENVIRONMENT ... EXEC_FCB2_SEGMENT: the EXEC parameter block (environment, command tail,
; the two FCBs).
EXEC_ENVIRONMENT	db	0, 0	;@00090
EXEC_TAIL_OFFSET	db	0, 0	;@00092
EXEC_TAIL_SEGMENT	db	0, 0, 5Ch, 0	;@00094
EXEC_FCB1_SEGMENT	db	0, 0, 0, 0	;@00098
EXEC_FCB2_SEGMENT	db	0, 0, 6Ch, 0, 0, 0, 0, 0, 0, 0	;@0009C
PATH_PREFIX	db	'PATH='	; the start of the environment string the stub searches
PATH_VALUE	db	0, 0	;@000AB
PATH_CURSOR	db	0, 0, 0	;@000AD
PROGRAM_NAME	db	0, 0	;@000B0
PSP_SEGMENT	db	0, 0	;@000B2
TAIL_END	db	0, 0	;@000B4

; The names of the two programs the stub can start, and its messages.
DPMILOAD_NAME	db	'dpmiload.exe', 0
TASM_NAME	db	'tasm.exe', 0
SHRINK_ERROR_TEXT	db	0Dh, 0Ah, '     Shrink Error$'
EXEC_ERROR_TEXT	db	0Dh, 0Ah, '     Load & Execute Error$'	; (not used)
NO_TASM_TEXT	db	0Dh, 0Ah, '     Failed to locate real mode assembler (TASM.EXE)$'
NO_DPMILOAD_TEXT	db	0Dh, 0Ah, '     Failed to locate protected mode loader (DPMILOAD.EXE)$'
NO_DPMI_TEXT	db	0Dh, 0Ah, '     DPMI services not available: real mode assembler will be used', 0Dh, 0Ah, '$'
LOAD_ERROR_TEXT	db	0Dh, 0Ah, '     Fatal load error:  program loading aborted$'
DPMI_RESIDENT_TEXT	db	0Dh, 0Ah, '     DPMI services resident$'
EXEC_PROGRAM:	mov	ax, ds	;@00207
	mov	es, ax	;@00209
	mov	bx, offset EXEC_ENVIRONMENT	;@0020B
	mov	dx, offset PATH_BUFFER	;@0020E
	mov	ax, 4B00h	;@00211
	int	21h	;@00214
	jb	EXEC_FAILED	;@00216
EXIT_PROGRAM:	mov	ax, 4C00h	;@00218
	int	21h	;@0021B
SHRINK_FAILED:	mov	dx, offset SHRINK_ERROR_TEXT	;@0021D
	mov	ax, 900h	;@00220
	int	21h	;@00223
	jmp	EXIT_PROGRAM	;@00225
EXEC_FAILED:	mov	dx, offset NO_TASM_TEXT	;@00227
	mov	ax, 900h	;@0022A
	int	21h	;@0022D
	mov	dx, offset LOAD_ERROR_TEXT	;@0022F
	mov	ax, 900h	;@00232
	int	21h	;@00235
	jmp	EXIT_PROGRAM	;@00237

; start: find the program to run (DPMILOAD.EXE with TASMX.EXE when DPMI services are
; present, else the real-mode TASM.EXE, each along PATH), make its command tail and run it.
start:	int	3	;@00239
	mov	ax, ds	;@0023A
	mov	es, ax	;@0023C
	push	cs	;@0023E
	pop	ds	;@0023F
	mov	word ptr PSP_SEGMENT, ax	;@00240
	mov	bx, ss	;@00243
	mov	cx, sp	;@00245
	shr	cx, 4	;@00247
	inc	cx	;@0024A
	add	bx, cx	;@0024B
	mov	ax, es	;@0024D
	sub	bx, ax	;@0024F
	mov	ax, 4A00h	;@00251
	int	21h	;@00254
	jb	SHRINK_FAILED	;@00256
	call	GET_OWN_PATH	;@00258
	mov	dx, word ptr es:[2Ch]	;@0025B
	mov	es, dx	;@00260
	call	FIND_PATH_VARIABLE	;@00262
	mov	word ptr PATH_VALUE, di	;@00265
	call	CHOOSE_PROGRAM	;@00269
	jb	EXIT_PROGRAM	;@0026C
	mov	es, word ptr PSP_SEGMENT	;@0026E
	mov	cl, byte ptr COMMAND_TAIL	;@00272
	mov	di, word ptr TAIL_END	;@00276
	mov	bl, byte ptr es:[80h]	;@0027A
	cmp	bl, 0	;@0027F
	je	@@2	;@00282
	add	cl, bl	;@00284
	mov	byte ptr COMMAND_TAIL, cl	;@00286
	dec	byte ptr COMMAND_TAIL	;@0028A
	mov	cl, bl	;@0028E
	mov	si, 81h	;@00290
@@1:	mov	al, byte ptr es:[si]	;@00293
	mov	byte ptr [di], al	;@00296
	inc	di	;@00298
	inc	si	;@00299
	loop	@@1	;@0029A
	mov	byte ptr [di], 0Dh	;@0029C
@@2:	call	FILL_EXEC_PARAMS	;@0029F
	jmp	EXEC_PROGRAM	;@002A2
GET_OWN_PATH:	push	es	;@002A5
	mov	dx, word ptr es:[2Ch]	;@002A6
	mov	es, dx	;@002AB
	sub	si, si	;@002AD
@@1:	mov	ax, word ptr es:[si]	;@002AF
	cmp	ax, 0	;@002B2
	je	@@2	;@002B5
	inc	si	;@002B7
	jmp	@@1	;@002B8
@@2:	inc	si	;@002BA
	inc	si	;@002BB
	inc	si	;@002BC
	inc	si	;@002BD
	sub	cx, cx	;@002BE
	mov	di, offset COMMAND_TAIL+1	;@002C0
@@3:	mov	al, byte ptr es:[si]	;@002C3
	cmp	al, 0	;@002C6
	je	@@4	;@002C8
	mov	byte ptr [di], al	;@002CA
	inc	si	;@002CC
	inc	di	;@002CD
	inc	cx	;@002CE
	jmp	@@3	;@002CF
@@4:	inc	cl	;@002D1
	mov	byte ptr COMMAND_TAIL, cl	;@002D3
	mov	word ptr TAIL_END, di	;@002D7
	mov	byte ptr [di], 0	;@002DB
	pop	es	;@002DE
	ret	;@002DF
FIND_PATH_VARIABLE:	sub	di, di	;@002E0
@@1:	mov	si, offset PATH_PREFIX	;@002E2
	mov	cx, 5	;@002E5
	repe cmpsb	;@002E8
	je	@@4	;@002EA
@@2:	cmp	byte ptr es:[di], 0	;@002EC
	je	@@3	;@002F0
	inc	di	;@002F2
	jmp	@@2	;@002F3
@@3:	inc	di	;@002F5
	cmp	byte ptr es:[di], 0	;@002F6
	jne	@@1	;@002FA
	stc	;@002FC
	ret	;@002FD
@@4:	clc	;@002FE
	ret	;@002FF
CHOOSE_PROGRAM:	pusha	;@00300
	push	es	;@00301
	mov	ax, 1687h	;@00302
	int	2Fh	;@00305
	cmp	ax, 0	;@00307
	pop	es	;@0030A
	popa	;@0030B
	jne	@@2	;@0030C
	mov	dx, offset DPMI_RESIDENT_TEXT	;@0030E
	mov	ax, 900h	;@00311
	int	21h	;@00314
	mov	ax, word ptr PATH_VALUE	;@00316
	mov	si, offset DPMILOAD_NAME	;@00319
	call	SEARCH_PATH	;@0031C
	jae	@@1	;@0031F
	mov	dx, offset NO_DPMILOAD_TEXT	;@00321
	mov	ax, 900h	;@00324
	int	21h	;@00327
	mov	dx, offset LOAD_ERROR_TEXT	;@00329
	mov	ax, 900h	;@0032C
	int	21h	;@0032F
	stc	;@00331
@@1:	ret	;@00332
@@2:	mov	dx, offset NO_DPMI_TEXT	;@00333
	mov	ax, 900h	;@00336
	int	21h	;@00339
	mov	word ptr TAIL_END, offset COMMAND_TAIL+1	;@0033B
	mov	byte ptr COMMAND_TAIL, 0	;@00341
	mov	es, word ptr PSP_SEGMENT	;@00346
	inc	byte ptr es:[80h]	;@0034A
	mov	si, 81h	;@0034F
	mov	di, offset PATH_BUFFER	;@00352
	mov	ax, word ptr es:[2Ch]	;@00355
	mov	es, ax	;@00359
	sub	si, si	;@0035B
@@3:	mov	ax, word ptr es:[si]	;@0035D
	cmp	ax, 0	;@00360
	je	@@4	;@00363
	inc	si	;@00365
	jmp	@@3	;@00366
@@4:	inc	si	;@00368
	inc	si	;@00369
	inc	si	;@0036A
	inc	si	;@0036B
	mov	di, offset PATH_BUFFER	;@0036C
@@5:	mov	al, byte ptr es:[si]	;@0036F
	cmp	al, 0	;@00372
	je	@@6	;@00374
	mov	byte ptr [di], al	;@00376
	inc	si	;@00378
	inc	di	;@00379
	jmp	@@5	;@0037A
@@6:	dec	di	;@0037C
	mov	al, byte ptr [di]	;@0037D
	cmp	al, 5Ch	;@0037F
	je	@@7	;@00381
	jmp	@@6	;@00383
@@7:	inc	di	;@00385
	mov	si, offset TASM_NAME	;@00386
@@8:	mov	al, byte ptr [si]	;@00389
	cmp	al, 0	;@0038B
	je	@@9	;@0038D
	mov	byte ptr [di], al	;@0038F
	inc	si	;@00391
	inc	di	;@00392
	jmp	@@8	;@00393
@@9:	mov	byte ptr [di], 0	;@00395
	clc	;@00398
	ret	;@00399
SEARCH_PATH:	mov	word ptr PATH_CURSOR, ax	;@0039A
	mov	word ptr PROGRAM_NAME, si	;@0039D
	mov	di, offset PATH_BUFFER	;@003A1
@@1:	mov	si, word ptr PROGRAM_NAME	;@003A4
@@2:	mov	al, byte ptr [si]	;@003A8
	cmp	al, 0	;@003AA
	je	@@3	;@003AC
	mov	byte ptr [di], al	;@003AE
	inc	si	;@003B0
	inc	di	;@003B1
	jmp	@@2	;@003B2
@@3:	mov	byte ptr [di], 0	;@003B4
	mov	ax, 3D00h	;@003B7
	mov	dx, offset PATH_BUFFER	;@003BA
	int	21h	;@003BD
	jae	@@7	;@003BF
	mov	si, word ptr PATH_CURSOR	;@003C1
	mov	di, offset PATH_BUFFER	;@003C5
@@4:	mov	al, byte ptr es:[si]	;@003C8
	cmp	al, 3Bh	;@003CB
	je	@@5	;@003CD
	cmp	al, 0	;@003CF
	je	@@8	;@003D1
	mov	byte ptr [di], al	;@003D3
	inc	si	;@003D5
	inc	di	;@003D6
	jmp	@@4	;@003D7
@@5:	cmp	byte ptr [di-1], 5Ch	;@003D9
	je	@@6	;@003DD
	mov	byte ptr [di], 5Ch	;@003DF
	inc	di	;@003E2
@@6:	inc	si	;@003E3
	mov	word ptr PATH_CURSOR, si	;@003E4
	jmp	@@1	;@003E8
@@7:	mov	ax, 3E00h	;@003EA
	int	21h	;@003ED
	clc	;@003EF
	ret	;@003F0
@@8:	mov	si, word ptr PROGRAM_NAME	;@003F1
	stc	;@003F5
	ret	;@003F6
FILL_EXEC_PARAMS:	mov	dx, word ptr es:[2Ch]	;@003F7
	mov	word ptr EXEC_ENVIRONMENT, dx	;@003FC
	mov	word ptr EXEC_TAIL_SEGMENT, ds	;@00400
	mov	ax, offset COMMAND_TAIL	;@00404
	mov	word ptr EXEC_TAIL_OFFSET, ax	;@00407
	mov	word ptr EXEC_FCB1_SEGMENT, es	;@0040A
	mov	word ptr EXEC_FCB2_SEGMENT, es	;@0040E
	ret	;@00412
STUB	ends

STK	segment byte stack 'STACK'
	db	0C8h dup (0)	;@00413
STK	ends
	end	start
