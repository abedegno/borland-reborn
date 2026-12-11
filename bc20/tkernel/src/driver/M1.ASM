	.286p
	locals
; TM_NUMBER, TM_ARG_BYTES: the two words a TRACE_MESSAGE call reserves below its arguments and
; writes through BP: the message number, and the bytes of arguments pushed before (0 or 2).
TM_NUMBER	equ	2
TM_ARG_BYTES	equ	4
; The fields this module names by equ, by where they are (the word after the semicolon):
;   DRIVER_HEADER: the driver's code segment (DRV_CODE), from its header
;   DRIVER_DATA: the driver's data (DRV_DATA)
;   DRIVER_VARS: the driver's data (DRV_DATA)
;   DRIVER_M1_CODE: M1's code
;   RECORD: a record named in the comment
DEVICE_LINK	equ	AIA_OS_HEADER	; DRIVER_HEADER: The link (next device) of the driver's AIA_OS device header at DRV_CODE:50h; LINK_DRIVER_DEVICE copies the NUL device's link into it.
DRIVER_PSP	equ	KERNEL_ENTRY	; DRIVER_HEADER: The driver program's PSP segment, saved at start into M2's KERNEL_ENTRY's first word (DRV_CODE:21Fh); PREPARE_REMOVE gives it as DA_ENTRY_SEG.
SAVED_INT2F	equ	SAVED_INT2F_VECTOR	; DRIVER_HEADER: The previous INT 2Fh vector (M2's SAVED_INT2F_VECTOR).
RESIDENT_SIGNATURE	equ	RESIDENT_REPLY	; DRIVER_M1_CODE: The 'IABH' signature (4149h, 4842h) of the reply at RESIDENT_REPLY (DRV_START:323h).
PSP_ENVIRONMENT	equ	2Ch	; RECORD: A PSP's environment segment.

; DEVICE_HEADER: a DOS device driver's header, as the device chain links them (from the NUL
; device's).
DEVICE_HEADER	struc
DH_NEXT	dd	?	; the next header (offset, segment), offset FFFFh at the chain's end
DH_ATTRIBUTE	dw	?
DH_STRATEGY	dw	?
DH_INTERRUPT	dw	?
DH_NAME	db	8 dup (?)
DEVICE_HEADER	ends
DH_AIA_SIGNATURE	equ	DH_NAME+9	; 13h: in the driver's AIA_OS header, 'IABHPU' after the name and a 0 byte (AIA_OS_NAME)
PB_DEVICE	equ	6Ch	; the parameter block's DEVICE option (CONFIG_OPTIONS, M2's PB_*): nonzero to link AIA_OS into DOS's device chain

; DRIVER_ANSWER: the record a resident driver fills for an IOCTL write (DOS 4403h, device command
; 0Ch, IOCTL output: the driver writes its answer back into the buffer) or INT 2Fh FBA1h, BX 84h
; (M2 defines the same; here at RESIDENT_REPLY, 323h).
DRIVER_ANSWER	struc
DA_SIGNATURE	db	4 dup (?)	; 'IABH'; its first byte is the subfunction for the IOCTL
DA_ENTRY_OFF	dw	?	; 0 when the resident driver gave back its hold on memory
DA_ENTRY_SEG	dw	?	; its PSP (whose environment and block are freed)
DA_KERNEL_SEG	dw	?	; a DOS block freed (its kernel's)
DA_POOL_SEG	dw	?	; a DOS block freed when nonzero (its conventional pool)
DRIVER_ANSWER	ends

; The driver's segments (named from what they hold): DRV_CODE, the device header, the far
; services and the kernel requests; DRV_PM_CODE, the code MACHINE_INIT runs in; DRV_DATA, the
; driver's data and the kernel's parameter block; DRV_STRINGS, messages and the trace file
; handle; DRV_GDT; KSTACK_SEG, the kernel's start-up stack (descriptor 90h); COMM_SEG, the
; communication area; PM_STACK_SEG, the stack of MACHINE_INIT's return path (descriptor 68h);
; TMSG_SEG and TMSG_TEXT_SEG, the trace message table and texts; MACHINE_DB_CODE, FIND_MACHINE;
; DRV_STACK; DRV_BANNER; DRV_START, the start-up code (the program's entry
; and the far entry DRV_START:0); MACHINE_DB_SEG, the machine database; DRV_BSS.
DRV_CODE	segment byte public 'CODE'
DRV_CODE	ends
DRV_PM_CODE	segment para public 'CODE'
DRV_PM_CODE	ends
DRV_DATA	segment para public 'CODE'
DRV_DATA	ends
DRV_STRINGS	segment para public 'CODE'
DRV_STRINGS	ends
DRV_GDT	segment para public 'CODE'
DRV_GDT	ends
KSTACK_SEG	segment para public 'CODE'
KSTACK_SEG	ends
COMM_SEG	segment para public 'CODE'
COMM_SEG	ends
PM_STACK_SEG	segment para public 'CODE'
PM_STACK_SEG	ends
TMSG_SEG	segment para public 'CODE'
TMSG_SEG	ends
TMSG_TEXT_SEG	segment para public 'CODE'
TMSG_TEXT_SEG	ends
MACHINE_DB_CODE	segment para public 'CODE'
MACHINE_DB_CODE	ends
DRV_STACK	segment para stack 'CODE'
DRV_STACK	ends
DRV_BANNER	segment para public 'CODE'
DRV_BANNER	ends
DRV_START	segment byte public 'CODE'
DRV_START	ends
MACHINE_DB_SEG	segment para public 'CODE'
MACHINE_DB_SEG	ends
DRV_BSS	segment para public 'BSS'
DRV_BSS	ends

	public	FIRST_CALL, CFG_DATA_PTR, CMDLINE_SEG, CMDLINE_POS, CMDLINE_LEFT, AIA_ENV_NAME
	public	CFG_TOKEN, CFG_MODE, CFG_IDTR, CFG_QUIET, CFG_CHAR
	extrn	DRIVER_HEADER:byte
	extrn	BIND_KERNEL:far
	extrn	TRACE_MESSAGE:far
	extrn	DRV_DATA_START:byte
	extrn	EXIT_CLEANUP_FLAG:byte
	extrn	STACK_RETURN:byte
	extrn	DRV_BANNER_START:byte
	extrn	STARTUP_CHECKS:near
	extrn	SVC_ENTRY:near, INT2F_HOOK:near, KERNEL_ENTRY:dword, SAVED_INT2F_VECTOR:dword
	extrn	AIA_OS_HEADER:byte, AIA_OS_NAME:byte
	extrn	VERSION_D1:byte, VERSION_D1_HEX:byte, VERSION_DOT_1:byte, VERSION_D2:byte
	extrn	VERSION_D2_HEX:byte, VERSION_DOT_2:byte, VERSION_D3:byte, VERSION_D3_HEX:byte
	extrn	VERSION_D4:byte, VERSION_D4_HEX:byte, BANNER_NEWLINE:byte, BANNER_COPYRIGHT:byte
	extrn	BANNER_TAIL:byte
	public	CFG_LINE, CFG_LINE_2, CONFIG_OPTIONS, CONFIG_OPTIONS_END

DRV_START	segment byte public 'CODE'
	extrn	ENTRY_PTR:dword	; M0's far pointer, DRV_START:5
DRV_START	ends

DRV_START	segment byte public 'CODE'
	assume	cs:DRV_START
; start: the driver program's entry: its own stack set, its memory shrunk (DOS function 4Ah), the
; resident kernel looked for, then STARTUP_CHECKS (the start-up) and the kernel run.
start:	mov	ax, seg STACK_RETURN	;@09FA9
	mov	ss, ax	;@09FAC
	mov	sp, 205h	;@09FAE
	mov	bx, DRV_BSS	;@09FB1
	mov	ax, es	;@09FB4
	sub	bx, ax	;@09FB6
	inc	bx	;@09FB8
	mov	ah, 4Ah	;@09FB9
	int	21h	;@09FBB
	mov	ax, seg DRV_DATA_START	;@09FBD
	mov	ds, ax	;@09FC0
	mov	byte ptr ds:[EXIT_CLEANUP_FLAG], 0	;@09FC2
	mov	ax, seg DRIVER_HEADER	;@09FC7
	mov	ds, ax	;@09FCA
	mov	ax, es	;@09FCC
	mov	word ptr ds:[DRIVER_PSP], ax	;@09FCE
	call	IS_KERNEL_INSTALLED	;@09FD1
	jae	@@1	;@09FD4
	mov	ax, 1	;@09FD6
	jmp	@@2	;@09FD9
@@1:	xor	ax, ax	;@09FDC
@@2:	call	STARTUP_CHECKS	;@09FDE
	cmp	ax, 0	;@09FE1
	jne	@@3	;@09FE4
	jmp	@@7	;@09FE6
@@3:	cmp	ax, 0FFFFh	;@09FE9
	jne	@@6	;@09FEC
	call	IS_KERNEL_INSTALLED	;@09FEE
	jb	@@4	;@09FF1
	call	REMOVE_RESIDENT_KERNEL	;@09FF3
	jmp	@@5	;@09FF6
@@4:	sub	sp, 4	;@09FF9
	push	bp	;@09FFC
	mov	bp, sp	;@09FFD
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@09FFF
	mov	word ptr [bp+TM_NUMBER], 0Eh	;@0A004
	pop	bp	;@0A009
	call	far ptr TRACE_MESSAGE	;@0A00A
	add	sp, 4	;@0A00F
@@5:	jmp	@@23	;@0A012
	jmp	@@7	;@0A015
@@6:	sub	sp, 4	;@0A018
	push	bp	;@0A01B
	mov	bp, sp	;@0A01C
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@0A01E
	mov	word ptr [bp+TM_NUMBER], 10h	;@0A023
	pop	bp	;@0A028
	call	far ptr TRACE_MESSAGE	;@0A029
	add	sp, 4	;@0A02E
	jmp	@@23	;@0A031
@@7:	cmp	byte ptr cs:CFG_QUIET, 0	;@0A034
	je	@@8	;@0A03A
	jmp	@@17	;@0A03C
@@8:	push	ds	;@0A03F
	push	dx	;@0A040
	push	ax	;@0A041
	mov	ax, seg DRV_BANNER_START	;@0A042
	mov	ds, ax	;@0A045
	mov	dx, 0	;@0A047
	mov	ah, 9	;@0A04A
	int	21h	;@0A04C
	pop	ax	;@0A04E
	pop	dx	;@0A04F
	pop	ds	;@0A050
	push	ax	;@0A051
	mov	ax, 2	;@0A052
	cmp	ax, 0Ah	;@0A055
	jae	@@9	;@0A058
	push	ds	;@0A05A
	push	dx	;@0A05B
	push	ax	;@0A05C
	mov	ax, seg DRV_BANNER_START	;@0A05D
	mov	ds, ax	;@0A060
	mov	dx, offset VERSION_D1	;@0A062
	mov	ah, 9	;@0A065
	int	21h	;@0A067
	pop	ax	;@0A069
	pop	dx	;@0A06A
	pop	ds	;@0A06B
	jmp	@@10	;@0A06C
@@9:	push	ds	;@0A06F
	push	dx	;@0A070
	push	ax	;@0A071
	mov	ax, seg DRV_BANNER_START	;@0A072
	mov	ds, ax	;@0A075
	mov	dx, offset VERSION_D1_HEX	;@0A077
	mov	ah, 9	;@0A07A
	int	21h	;@0A07C
	pop	ax	;@0A07E
	pop	dx	;@0A07F
	pop	ds	;@0A080
@@10:	pop	ax	;@0A081
	push	ds	;@0A082
	push	dx	;@0A083
	push	ax	;@0A084
	mov	ax, seg DRV_BANNER_START	;@0A085
	mov	ds, ax	;@0A088
	mov	dx, offset VERSION_DOT_1	;@0A08A
	mov	ah, 9	;@0A08D
	int	21h	;@0A08F
	pop	ax	;@0A091
	pop	dx	;@0A092
	pop	ds	;@0A093
	push	ax	;@0A094
	mov	ax, 0	;@0A095
	cmp	ax, 0Ah	;@0A098
	jae	@@11	;@0A09B
	push	ds	;@0A09D
	push	dx	;@0A09E
	push	ax	;@0A09F
	mov	ax, seg DRV_BANNER_START	;@0A0A0
	mov	ds, ax	;@0A0A3
	mov	dx, offset VERSION_D2	;@0A0A5
	mov	ah, 9	;@0A0A8
	int	21h	;@0A0AA
	pop	ax	;@0A0AC
	pop	dx	;@0A0AD
	pop	ds	;@0A0AE
	jmp	@@12	;@0A0AF
@@11:	push	ds	;@0A0B2
	push	dx	;@0A0B3
	push	ax	;@0A0B4
	mov	ax, seg DRV_BANNER_START	;@0A0B5
	mov	ds, ax	;@0A0B8
	mov	dx, offset VERSION_D2_HEX	;@0A0BA
	mov	ah, 9	;@0A0BD
	int	21h	;@0A0BF
	pop	ax	;@0A0C1
	pop	dx	;@0A0C2
	pop	ds	;@0A0C3
@@12:	pop	ax	;@0A0C4
	push	ds	;@0A0C5
	push	dx	;@0A0C6
	push	ax	;@0A0C7
	mov	ax, seg DRV_BANNER_START	;@0A0C8
	mov	ds, ax	;@0A0CB
	mov	dx, offset VERSION_DOT_2	;@0A0CD
	mov	ah, 9	;@0A0D0
	int	21h	;@0A0D2
	pop	ax	;@0A0D4
	pop	dx	;@0A0D5
	pop	ds	;@0A0D6
	push	ax	;@0A0D7
	mov	ax, 3	;@0A0D8
	cmp	ax, 0Ah	;@0A0DB
	jae	@@13	;@0A0DE
	push	ds	;@0A0E0
	push	dx	;@0A0E1
	push	ax	;@0A0E2
	mov	ax, seg DRV_BANNER_START	;@0A0E3
	mov	ds, ax	;@0A0E6
	mov	dx, offset VERSION_D3	;@0A0E8
	mov	ah, 9	;@0A0EB
	int	21h	;@0A0ED
	pop	ax	;@0A0EF
	pop	dx	;@0A0F0
	pop	ds	;@0A0F1
	jmp	@@14	;@0A0F2
@@13:	push	ds	;@0A0F5
	push	dx	;@0A0F6
	push	ax	;@0A0F7
	mov	ax, seg DRV_BANNER_START	;@0A0F8
	mov	ds, ax	;@0A0FB
	mov	dx, offset VERSION_D3_HEX	;@0A0FD
	mov	ah, 9	;@0A100
	int	21h	;@0A102
	pop	ax	;@0A104
	pop	dx	;@0A105
	pop	ds	;@0A106
@@14:	pop	ax	;@0A107
	push	ax	;@0A108
	mov	ax, 4	;@0A109
	cmp	ax, 0Ah	;@0A10C
	jae	@@15	;@0A10F
	push	ds	;@0A111
	push	dx	;@0A112
	push	ax	;@0A113
	mov	ax, seg DRV_BANNER_START	;@0A114
	mov	ds, ax	;@0A117
	mov	dx, offset VERSION_D4	;@0A119
	mov	ah, 9	;@0A11C
	int	21h	;@0A11E
	pop	ax	;@0A120
	pop	dx	;@0A121
	pop	ds	;@0A122
	jmp	@@16	;@0A123
@@15:	push	ds	;@0A126
	push	dx	;@0A127
	push	ax	;@0A128
	mov	ax, seg DRV_BANNER_START	;@0A129
	mov	ds, ax	;@0A12C
	mov	dx, offset VERSION_D4_HEX	;@0A12E
	mov	ah, 9	;@0A131
	int	21h	;@0A133
	pop	ax	;@0A135
	pop	dx	;@0A136
	pop	ds	;@0A137
@@16:	pop	ax	;@0A138
	push	ds	;@0A139
	push	dx	;@0A13A
	push	ax	;@0A13B
	mov	ax, seg DRV_BANNER_START	;@0A13C
	mov	ds, ax	;@0A13F
	mov	dx, offset BANNER_NEWLINE	;@0A141
	mov	ah, 9	;@0A144
	int	21h	;@0A146
	pop	ax	;@0A148
	pop	dx	;@0A149
	pop	ds	;@0A14A
	push	ds	;@0A14B
	push	dx	;@0A14C
	push	ax	;@0A14D
	mov	ax, seg DRV_BANNER_START	;@0A14E
	mov	ds, ax	;@0A151
	mov	dx, offset BANNER_COPYRIGHT	;@0A153
	mov	ah, 9	;@0A156
	int	21h	;@0A158
	pop	ax	;@0A15A
	pop	dx	;@0A15B
	pop	ds	;@0A15C
	push	ds	;@0A15D
	push	dx	;@0A15E
	push	ax	;@0A15F
	mov	ax, seg DRV_BANNER_START	;@0A160
	mov	ds, ax	;@0A163
	mov	dx, offset BANNER_TAIL	;@0A165
	mov	ah, 9	;@0A168
	int	21h	;@0A16A
	pop	ax	;@0A16C
	pop	dx	;@0A16D
	pop	ds	;@0A16E
@@17:	call	IS_KERNEL_INSTALLED	;@0A16F
	push	ax	;@0A172
	jb	@@18	;@0A173
	sub	sp, 4	;@0A175
	push	bp	;@0A178
	mov	bp, sp	;@0A179
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@0A17B
	mov	word ptr [bp+TM_NUMBER], 13h	;@0A180
	pop	bp	;@0A185
	call	far ptr TRACE_MESSAGE	;@0A186
	add	sp, 4	;@0A18B
	jmp	@@23	;@0A18E
@@18:	call	far ptr BIND_KERNEL	;@0A191
	jae	@@19	;@0A196
	sub	sp, 4	;@0A198
	push	bp	;@0A19B
	mov	bp, sp	;@0A19C
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@0A19E
	mov	word ptr [bp+TM_NUMBER], 0Fh	;@0A1A3
	pop	bp	;@0A1A8
	call	far ptr TRACE_MESSAGE	;@0A1A9
	add	sp, 4	;@0A1AE
	jmp	@@23	;@0A1B1
@@19:	mov	ds, word ptr cs:CFG_DATA_PTR+2	;@0A1B4
	mov	si, word ptr cs:CFG_DATA_PTR	;@0A1B9
	pop	ax	;@0A1BE
	cmp	byte ptr [si+PB_DEVICE], 0	;@0A1BF
	je	@@20	;@0A1C3
	call	LINK_DRIVER_DEVICE	;@0A1C5
	jmp	@@21	;@0A1C8
@@20:	call	HOOK_INT2F	;@0A1CB
@@21:	cmp	byte ptr cs:CFG_QUIET, 0	;@0A1CE
	jne	@@22	;@0A1D4
	sub	sp, 4	;@0A1D6
	push	bp	;@0A1D9
	mov	bp, sp	;@0A1DA
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@0A1DC
	mov	word ptr [bp+TM_NUMBER], 11h	;@0A1E1
	pop	bp	;@0A1E6
	call	far ptr TRACE_MESSAGE	;@0A1E7
	add	sp, 4	;@0A1EC
@@22:	mov	ds, word ptr cs:CFG_DATA_PTR+2	;@0A1EF
	mov	si, word ptr cs:CFG_DATA_PTR	;@0A1F4
	mov	ah, 62h	;@0A1F9
	int	21h	;@0A1FB
	mov	es, bx	;@0A1FD
	mov	dx, seg STACK_RETURN	;@0A1FF
	sub	dx, bx	;@0A202
	inc	dx	;@0A204
	mov	al, 0	;@0A205
	mov	ah, 31h	;@0A207
	int	21h	;@0A209
@@23:	mov	al, 1	;@0A20B
	mov	ah, 4Ch	;@0A20D
	int	21h	;@0A20F

FRK_AH	equ	-2	; a byte set to 0 and never changed, returned in AH at the end
; FIND_RESIDENT_KERNEL (far): asks for a resident kernel, first through INT 2Fh (AX FBA1h, BX 81h,
; the answer at RESIDENT_REPLY), then by opening its device AIA_OS (the name AIA_OS_NAME, DRIVER_HEADER:5Ah)
; and an IOCTL write (4403h) of subfunction 81h. Carry clear when the answer has the 'IABH'
; signature (4149h, 4842h): BX FFFFh when INT 2Fh answered, else the device's open handle. Carry
; set when neither answers (a handle opened is then left open, 0A292). AH is 0; AL means nothing.
FIND_RESIDENT_KERNEL:	push	dx	;@0A211
	push	ds	;@0A212
	push	cx	;@0A213
	push	si	;@0A214
	push	bp	;@0A215
	mov	bp, sp	;@0A216
	sub	sp, 2	;@0A218
	mov	byte ptr [bp+FRK_AH], 0	;@0A21B
	mov	ax, 0FBA1h	;@0A21F
	mov	bx, 81h	;@0A222
	push	cs	;@0A225
	pop	es	;@0A226
	mov	di, offset RESIDENT_REPLY	;@0A227
	mov	word ptr cs:RESIDENT_REPLY, 0	;@0A22A
	mov	word ptr cs:RESIDENT_REPLY+2, 0	;@0A231
	int	2Fh	;@0A238
	jb	@@1	;@0A23A
	cmp	word ptr cs:RESIDENT_REPLY, 4149h	;@0A23C
	jne	@@1	;@0A243
	cmp	word ptr cs:RESIDENT_REPLY+2, 4842h	;@0A245
	jne	@@1	;@0A24C
	mov	ah, 1	; dead: AH is loaded from FRK_AH (0) at @@6	;@0A24E
	mov	bx, 0FFFFh	;@0A250
	jmp	@@5	;@0A253
@@1:	mov	ax, seg DRIVER_HEADER	;@0A256
	mov	ds, ax	;@0A259
	xor	ax, ax	;@0A25B
	mov	dx, offset AIA_OS_NAME	;@0A25D
	mov	ah, 3Dh	;@0A260
	int	21h	;@0A262
	jae	@@2	;@0A264
	jb	@@3	;@0A266
@@2:	push	dx	;@0A268
	push	cs	;@0A269
	pop	ds	;@0A26A
	mov	bx, ax	;@0A26B
	mov	al, 3	;@0A26D
	mov	cx, 4	;@0A26F
	mov	dx, offset RESIDENT_REPLY	;@0A272
	mov	si, dx	;@0A275
	mov	byte ptr [si], 81h	;@0A277
	mov	ah, 44h	;@0A27A
	int	21h	;@0A27C
	pop	dx	;@0A27E
	cmp	word ptr ds:[RESIDENT_SIGNATURE], 4149h	;@0A27F
	jne	@@3	;@0A285
	cmp	word ptr ds:[RESIDENT_SIGNATURE+2], 4842h	;@0A287
	jne	@@3	;@0A28D
	jmp	@@4	;@0A28F
@@3:	stc	;@0A292
	jmp	@@6	;@0A293
@@4:	xor	ax, ax	;@0A296
	cmp	dx, offset AIA_OS_NAME	;@0A298
	je	@@5	;@0A29C
	mov	ax, 1	;@0A29E
@@5:	clc	;@0A2A1
@@6:	mov	ah, byte ptr [bp+FRK_AH]	;@0A2A2
	mov	sp, bp	;@0A2A5
	pop	bp	;@0A2A7
	pop	si	;@0A2A8
	pop	cx	;@0A2A9
	pop	ds	;@0A2AA
	pop	dx	;@0A2AB
	retf	;@0A2AC

; IS_KERNEL_INSTALLED: carry clear when a resident kernel answers FIND_RESIDENT_KERNEL; the device
; handle it opened, if any, is closed. BX is kept.
IS_KERNEL_INSTALLED:	push	bx	;@0A2AD
	nosmart
	call	far ptr FIND_RESIDENT_KERNEL	;@0A2AE
	smart
	push	ax	;@0A2B3
	jb	@@2	;@0A2B4
	cmp	bx, -1	;@0A2B6
	je	@@1	;@0A2B9
	mov	ah, 3Eh	;@0A2BB
	int	21h	;@0A2BD
@@1:	clc	;@0A2BF
@@2:	pop	ax	;@0A2C0
	pop	bx	;@0A2C1
	ret	;@0A2C2

; RESIDENT_REPLY: the DRIVER_ANSWER buffer (18h bytes) for FIND_RESIDENT_KERNEL's subfunction 81h
; and REMOVE_RESIDENT_KERNEL's 84h.
RESIDENT_REPLY	db	18h dup (0)	;@0A2C3

; LINK_DRIVER_DEVICE: the driver put in DOS's device chain after the NUL device (FIND_NUL_DEVICE):
; NUL's link saved as the link of the driver's AIA_OS header (DEVICE_LINK, DRV_CODE:50h) and NUL
; pointed at DRV_CODE:0000. DS is left 0. start calls it for the DEVICE option instead of
; HOOK_INT2F. A bug: DRV_CODE:0000 is the EMMXXXX0 header (strategy and interrupt 0, its link
; SAVED_INT67), not the AIA_OS header at 50h (which works as (DRV_CODE+5):0), so the rest of the
; chain, AIA_OS included, is cut off. (It was named SAVE_DEVICE_LINK.)
LINK_DRIVER_DEVICE:	push	es	;@0A2DB
	call	FIND_NUL_DEVICE	;@0A2DC
	mov	ax, seg DRIVER_HEADER	;@0A2DF
	mov	ds, ax	;@0A2E2
	mov	ax, word ptr es:[bx+DH_NEXT]	;@0A2E4
	mov	word ptr ds:[DEVICE_LINK], ax	;@0A2E7
	mov	ax, word ptr es:[bx+DH_NEXT+2]	;@0A2EA
	mov	word ptr ds:[DEVICE_LINK+2], ax	;@0A2EE
	mov	ax, 0	;@0A2F1
	mov	word ptr es:[bx+DH_NEXT], ax	;@0A2F4
	mov	ds, ax	;@0A2F7
	mov	word ptr es:[bx+DH_NEXT+2], seg DRIVER_HEADER	;@0A2F9
	pop	es	;@0A2FF
	ret	;@0A300

; UNLINK_DRIVER_DEVICE: the driver's AIA_OS header (the one with 'IABHPU' after its name, at +13h)
; looked for in DOS's device chain from the NUL device and, when found, taken out of it (the
; previous header given its link). Registers are kept. (It was named FIND_DRIVER_IN_CHAIN.)
UNLINK_DRIVER_DEVICE:	push	es	;@0A301
	push	ds	;@0A302
	push	ax	;@0A303
	push	bx	;@0A304
	push	dx	;@0A305
	push	si	;@0A306
	call	FIND_NUL_DEVICE	;@0A307
@@1:	mov	si, es	;@0A30A
	mov	ds, si	;@0A30C
	mov	si, bx	;@0A30E
	mov	ax, word ptr es:[bx+DH_NEXT+2]	;@0A310
	mov	bx, word ptr es:[bx+DH_NEXT]	;@0A314
	mov	es, ax	;@0A317
	cmp	bx, -1	;@0A319
	je	@@2	;@0A31C
	db	26h, 81h, 0BFh, DH_AIA_SIGNATURE, 0, 49h, 41h	; cmp word ptr es:[bx+DH_AIA_SIGNATURE], 4149h ('IA')	;@0A31E
	jne	@@1	;@0A325
	db	26h, 81h, 0BFh, DH_AIA_SIGNATURE+2, 0, 42h, 48h	; cmp word ptr es:[bx+DH_AIA_SIGNATURE+2], 4842h ('BH')	;@0A327
	jne	@@1	;@0A32E
	db	26h, 81h, 0BFh, DH_AIA_SIGNATURE+4, 0, 50h, 55h	; cmp word ptr es:[bx+DH_AIA_SIGNATURE+4], 5550h ('PU')	;@0A330
	jne	@@1	;@0A337
	mov	ax, word ptr es:[bx+DH_NEXT]	;@0A339
	mov	word ptr [si+DH_NEXT], ax	;@0A33C
	mov	ax, word ptr es:[bx+DH_NEXT+2]	;@0A33E
	mov	word ptr [si+DH_NEXT+2], ax	;@0A342
@@2:	pop	si	;@0A345
	pop	dx	;@0A346
	pop	bx	;@0A347
	pop	ax	;@0A348
	pop	ds	;@0A349
	pop	es	;@0A34A
	ret	;@0A34B

; HOOK_INT2F: INT 2Fh's vector saved and pointed at the driver's multiplex handler.
HOOK_INT2F:	push	es	;@0A34C
	push	bx	;@0A34D
	push	ds	;@0A34E
	push	dx	;@0A34F
	push	ax	;@0A350
	pushf	;@0A351
	cli	;@0A352
	mov	ax, 352Fh	;@0A353
	int	21h	;@0A356
	mov	ax, seg DRIVER_HEADER	;@0A358
	mov	ds, ax	;@0A35B
	mov	word ptr ds:[SAVED_INT2F], bx	;@0A35D
	mov	word ptr ds:[SAVED_INT2F+2], es	;@0A361
	mov	dx, offset INT2F_HOOK	;@0A365
	mov	ax, 252Fh	;@0A368
	int	21h	;@0A36B
	popf	;@0A36D
	pop	ax	;@0A36E
	pop	dx	;@0A36F
	pop	ds	;@0A370
	pop	bx	;@0A371
	pop	es	;@0A372
	ret	;@0A373

KDI_BY_DEVICE	equ	-2	; 1 when the resident kernel answered through its device (a handle), 0 through INT 2Fh; 1 also unlinks the driver from the device chain
; REMOVE_RESIDENT_KERNEL: the resident kernel removed (start's path when STARTUP_CHECKS returns
; FFFFh): asked for its DRIVER_ANSWER with subfunction 84h, through its device (an IOCTL write,
; then the handle closed) or through INT 2Fh FBA1h. If it could not give back its hooks
; (DA_ENTRY_OFF nonzero) message 57h and a return. Else its DOS blocks freed (DA_KERNEL_SEG,
; DA_POOL_SEG, then the environment and the block of its PSP DA_ENTRY_SEG), its device taken out of
; the chain when it was found that way (UNLINK_DRIVER_DEVICE), message 12h unless QUIET, and the
; program ended with code 0. (It was named KERNEL_DEVICE_IOCTL.)
REMOVE_RESIDENT_KERNEL:	push	ax	;@0A374
	push	bx	;@0A375
	push	cx	;@0A376
	push	dx	;@0A377
	push	si	;@0A378
	push	es	;@0A379
	push	ds	;@0A37A
	push	bp	;@0A37B
	mov	bp, sp	;@0A37C
	sub	sp, 2	;@0A37E
	nosmart
	call	far ptr FIND_RESIDENT_KERNEL	;@0A381
	smart
	jae	@@1	;@0A386
	jmp	@@8	;@0A388
@@1:	cmp	bx, -1	;@0A38B
	je	@@2	;@0A38E
	mov	byte ptr [bp+KDI_BY_DEVICE], 1	;@0A390
	push	cs	;@0A394
	pop	ds	;@0A395
	mov	al, 3	;@0A396
	mov	cx, 0Ch	;@0A398
	mov	dx, offset RESIDENT_REPLY	;@0A39B
	mov	si, dx	;@0A39E
	mov	byte ptr [si], 84h	;@0A3A0
	mov	ah, 44h	;@0A3A3
	int	21h	;@0A3A5
	mov	ah, 3Eh	;@0A3A7
	int	21h	;@0A3A9
	jmp	@@3	;@0A3AB
@@2:	mov	byte ptr [bp+KDI_BY_DEVICE], 0	;@0A3AE
	push	cs	;@0A3B2
	pop	es	;@0A3B3
	mov	di, offset RESIDENT_REPLY	;@0A3B4
	mov	bx, 84h	;@0A3B7
	mov	ax, 0FBA1h	;@0A3BA
	int	2Fh	;@0A3BD
	push	es	;@0A3BF
	pop	ds	;@0A3C0
	mov	si, di	;@0A3C1
@@3:	cmp	word ptr [si+DA_ENTRY_OFF], 0	;@0A3C3
	jne	@@9	;@0A3C7
	mov	ax, word ptr [si+DA_KERNEL_SEG]	;@0A3C9
	cmp	ax, 0	;@0A3CC
	je	@@4	;@0A3CF
	mov	es, ax	;@0A3D1
	mov	ah, 49h	;@0A3D3
	int	21h	;@0A3D5
@@4:	mov	ax, word ptr [si+DA_POOL_SEG]	;@0A3D7
	cmp	ax, 0	;@0A3DA
	je	@@5	;@0A3DD
	mov	es, ax	;@0A3DF
	mov	ah, 49h	;@0A3E1
	int	21h	;@0A3E3
@@5:	mov	es, word ptr [si+DA_ENTRY_SEG]	;@0A3E5
	cmp	byte ptr [bp+KDI_BY_DEVICE], 0	;@0A3E8
	je	@@6	;@0A3EC
	call	UNLINK_DRIVER_DEVICE	;@0A3EE
@@6:	push	es	;@0A3F1
	mov	es, word ptr es:[PSP_ENVIRONMENT]	;@0A3F2
	mov	ah, 49h	;@0A3F7
	int	21h	;@0A3F9
	pop	es	;@0A3FB
	mov	ah, 49h	;@0A3FC
	int	21h	;@0A3FE
	cmp	byte ptr cs:CFG_QUIET, 0	;@0A400
	jne	@@7	;@0A406
	sub	sp, 4	;@0A408
	push	bp	;@0A40B
	mov	bp, sp	;@0A40C
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@0A40E
	mov	word ptr [bp+TM_NUMBER], 12h	;@0A413
	pop	bp	;@0A418
	call	far ptr TRACE_MESSAGE	;@0A419
	add	sp, 4	;@0A41E
@@7:	mov	al, 0	;@0A421
	mov	ah, 4Ch	;@0A423
	int	21h	;@0A425
@@8:	mov	sp, bp	;@0A427
	pop	bp	;@0A429
	pop	ds	;@0A42A
	pop	es	;@0A42B
	pop	si	;@0A42C
	pop	dx	;@0A42D
	pop	cx	;@0A42E
	pop	bx	;@0A42F
	pop	ax	;@0A430
	ret	;@0A431
@@9:	sub	sp, 4	;@0A432
	push	bp	;@0A435
	mov	bp, sp	;@0A436
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@0A438
	mov	word ptr [bp+TM_NUMBER], 57h	;@0A43D
	pop	bp	;@0A442
	call	far ptr TRACE_MESSAGE	;@0A443
	add	sp, 4	;@0A448
	jmp	@@8	;@0A44B

; FIND_NUL_DEVICE: BX = the NUL device header, found in DOS's list of lists.
FIND_NUL_DEVICE:	push	cx	;@0A44D
	push	di	;@0A44E
	mov	ah, 52h	;@0A44F
	int	21h	;@0A451
	mov	di, bx	;@0A453
	mov	cx, 1000h	;@0A455
	mov	al, 4Eh	;@0A458
@@1:	repne scasb	;@0A45A
	cmp	byte ptr es:[di], 55h	;@0A45C
	jne	@@1	;@0A460
	cmp	byte ptr es:[di+1], 4Ch	;@0A462
	jne	@@1	;@0A467
	mov	bx, di	;@0A469
	sub	bx, 0Bh	;@0A46B
	pop	di	;@0A46E
	pop	cx	;@0A46F
	ret	;@0A470

; FIRST_CALL: where the driver's far entry (DRV_START:0, M0) first leads: EXIT_CLEANUP_FLAG set and
; STARTUP_CHECKS run with AX 2 (it is the driver's start-up: the Vcache check, \CONFIG.286 and the
; command line, read with CONFIG_KEYWORDS). On success (AX 0) the entry's pointer (ENTRY_PTR) is
; made DRIVER_HEADER:SVC_ENTRY and the call goes on there; else AX is returned.
FIRST_CALL:	push	ax	;@0A471
	push	ds	;@0A472
	mov	ax, seg DRV_DATA_START	;@0A473
	mov	ds, ax	;@0A476
	mov	byte ptr ds:[EXIT_CLEANUP_FLAG], 1	;@0A478
	mov	ax, 2	;@0A47D
	call	STARTUP_CHECKS	;@0A480
	cmp	ax, 0	;@0A483
	jne	@@1	;@0A486
	jmp	@@3	;@0A488
@@1:	cmp	ax, 0FFFFh	;@0A48B
	jne	@@2	;@0A48E
	jmp	short @@2	;@0A490
	jmp	@@3	; (not reached)	;@0A492
@@2:	pop	ds	;@0A495
	add	sp, 2	;@0A496
	retf	;@0A499
@@3:	mov	word ptr cs:ENTRY_PTR, offset SVC_ENTRY	;@0A49A
	mov	word ptr cs:ENTRY_PTR+2, seg DRIVER_HEADER	;@0A4A1
	pop	ds	;@0A4A8
	pop	ax	;@0A4A9
	jmp	dword ptr cs:ENTRY_PTR	;@0A4AA
	db	0	;@0A4AF
AIA_ENV_NAME	db	'AIA=', 0	; the environment variable M2's STARTUP_CHECKS looks for (0AC63): the file it names is read in place of \CONFIG.286
CFG_DATA_PTR	dd	0	; the far pointer SVC_DATA_AREA returns (the parameter block the keywords' fields are in)
CMDLINE_SEG	dw	0	; the PSP whose command tail is read (DOS function 62h)
CMDLINE_POS	dw	0	; the offset of the next character of the tail (from 81h)
CMDLINE_LEFT	dw	0	; the characters of the tail still to read
CFG_TOKEN	db	0	; the reader's state: 0, 0Ah, FEh, FFh (inferred: the kind of the last token)
CFG_MODE	db	0	; the AL STARTUP_CHECKS was called with (2 from FIRST_CALL)
CFG_IDTR	db	6 dup (0)	; SIDT's limit and base; its last byte the base's top (CFG_IDTR+5)
	db	0, 0
CFG_QUIET	db	0	; the QUIET setting (the parameter block's 91h); the start-up banner is not shown when set
CFG_CHAR	db	0	; the character just read ('#' starts a comment)
CFG_LINE	db	0C7h dup (0), '$'	; a line buffer printed by DOS function 9 (inferred)
CFG_LINE_2	db	0C8h dup (0), '$'	; another
; CONFIG_KEYWORDS: the names of STARTUP_CHECKS's \CONFIG.286 and command line options, then
; CONFIG_OPTIONS: one six-byte entry for each: the name's offset, its kind (1 a byte flag, 2 and 3
; numbers, 5 and 6 more numbers, 7 and 0Ah to 0Dh options handled by code; inferred from the
; values), the field it sets in the parameter block (the kernel data's offsets: 2Ah KD_EXEC_MODE,
; 30h KD_REAL_PSP_MODE, 62h and 64h the conventional memory wanted and left, 91h QUIET), and a byte.
KW_CHARACTERISTICS	db	'CHARACTERISTICS', 0	;@0A65C
KW_CONFIG	db	'CONFIG', 0
KW_DEBUG	db	'DEBUG', 0
KW_DEVICE	db	'DEVICE', 0
KW_ENVSIZE	db	'ENVSIZE', 0
KW_EXPWINDOWS	db	'EXPWINDOWS', 0
KW_HELP	db	'HELP', 0
KW_HIGHKERNEL	db	'HIGHKERNEL', 0
KW_IGNOREINTS	db	'IGNOREINTS', 0
KW_KERNEL	db	'KERNEL', 0
KW_KILOS	db	'KILOS', 0
KW_LDTSIZE	db	'LDTSIZE', 0
KW_LOADLOW	db	'LOADLOW', 0
KW_LOWALLOCATE	db	'LOWALLOCATE', 0
KW_LOWRESERVE	db	'LOWRESERVE', 0
KW_MEGS	db	'MEGS', 0
KW_PRGALLOWSINT68	db	'PRGALLOWSINT68', 0
KW_PS2	db	'PS2', 0
KW_PSPSWITCH	db	'PSPSWITCH', 0
KW_REENABLEA20	db	'REENABLEA20', 0
KW_REMOVE	db	'REMOVE', 0
KW_RKERNEL	db	'RKERNEL', 0
KW_STARTKILO	db	'STARTKILO', 0
KW_STARTMEG	db	'STARTMEG', 0
KW_TRACE	db	'TRACE', 0
KW_X87	db	'X87', 0
KW_QUIET	db	'QUIET', 0
CONFIG_OPTIONS	label	byte
	dw	offset KW_CHARACTERISTICS
	db	7
	dw	0
	db	0
	dw	offset KW_CONFIG
	db	0Ah
	dw	0
	db	0
	dw	offset KW_DEBUG
	db	2
	dw	60h
	db	0
	dw	offset KW_DEVICE
	db	1
	dw	PB_DEVICE
	db	0
	dw	offset KW_ENVSIZE
	db	0Bh
	dw	0
	db	0
	dw	offset KW_EXPWINDOWS
	db	1
	dw	2Ah
	db	0
	dw	offset KW_HELP
	db	0Dh
	dw	0
	db	0
	dw	offset KW_HIGHKERNEL
	db	1
	dw	33h
	db	1
	dw	offset KW_IGNOREINTS
	db	1
	dw	2Fh
	db	0
	dw	offset KW_KERNEL
	db	0Bh
	dw	0
	db	0
	dw	offset KW_KILOS
	db	6
	dw	5Bh
	db	1
	dw	offset KW_LDTSIZE
	db	3
	dw	6Ah
	db	0
	dw	offset KW_LOADLOW
	db	1
	dw	34h
	db	0
	dw	offset KW_LOWALLOCATE
	db	3
	dw	62h
	db	0
	dw	offset KW_LOWRESERVE
	db	3
	dw	64h
	db	0
	dw	offset KW_MEGS
	db	5
	dw	5Bh
	db	0
	dw	offset KW_PRGALLOWSINT68
	db	1
	dw	4Ah
	db	0
	dw	offset KW_PS2
	db	0Bh
	dw	0
	db	0
	dw	offset KW_PSPSWITCH
	db	1
	dw	30h
	db	0
	dw	offset KW_REENABLEA20
	db	0Bh
	dw	0
	db	0
	dw	offset KW_REMOVE
	db	0Ch
	dw	0
	db	0
	dw	offset KW_RKERNEL
	db	0Bh
	dw	0
	db	0
	dw	offset KW_STARTKILO
	db	6
	dw	57h
	db	1
	dw	offset KW_STARTMEG
	db	5
	dw	57h
	db	0
	dw	offset KW_TRACE
	db	2
	dw	27h
	db	0
	dw	offset KW_X87
	db	0Bh
	dw	0
	db	0
	dw	offset KW_QUIET
	db	1
	dw	91h
	db	0
CONFIG_OPTIONS_END	label	byte	; M2's STARTUP_CHECKS compares against it
DRV_START	ends
	end	start
