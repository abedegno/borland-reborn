; ANALYZE.ASM: TKINST's machine analysis, in assembler (the name of the file is
; descriptive). TKINST.C calls analyze() to find out how this machine switches A20 and
; returns from protected mode, and checkcpu() and bioschecksum(); it reads quiet, and
; switchtime and romname, which live here in DGROUP.
;
; Its own data is in four paragraph-aligned DATA segments in DGROUP: variables, the
; descriptor tables, a buffer, and the $-terminated messages. It runs its tests on its
; own stack (ANALYZE_STACK).
	.286p
	locals
; BIOS addresses
BDA_RESET_OFS	equ	467h		; 0040:0067 (as 0:0467h), the far address the BIOS jumps to
BDA_RESET_SEG	equ	469h		; after a reset with CMOS shutdown code 9 or 0Ah
ROM_RESET_JMP	equ	0FFF1h		; F000:FFF0 is the reset entry, JMP FAR: FFF1h, its offset
ROM_PROBE_WORD	equ	0FFF4h		; a ROM word SHADOW_ROM_TEST watches (just before the BIOS date)
ROM_TOGGLE_A	equ	8000h		; reading these ROM words in turn changes the ROM's mapping
ROM_TOGGLE_B	equ	0E000h		; on a "touchdown" machine (inferred from SHADOW_ROM_TEST)
HP_SIGNATURE	equ	0F8h		; F000:00F8, 'HP' on an HP BIOS (inferred from the compare with 'HP')
HP_BIOS_REV	equ	63h		; F000:0063, the HP BIOS revision letter (inferred)

UNKNOWN		equ	0FFh		; in the results of the tests: not tried yet. In a method: none found
STACK_SIZE	equ	200h		; of analyze()'s own stack
SWITCHES_A_DOT	equ	1000		; showprogress: switches for each of its 32 dots
CR		equ	0Dh
LF		equ	0Ah
BLOCK		equ	0DBh		; a full block, the cursor of the debugging output

; methods of switching A20
A20_KBC_PULSE	equ	1		; keyboard controller, then its command FFh
A20_KBC		equ	2		; keyboard controller
A20_PORT92	equ	3
A20_PORTF2	equ	4

; methods of getting back from protected mode
RM_CODE9	equ	1		; a reset with CMOS shutdown code 9
RM_CODEA	equ	2		; with code 0Ah
RM_CODE9P	equ	3		; with code 9 and a longer frame
RM_386		equ	4		; no reset: CR0
RM_TOUCHDOWN	equ	5

; what analyze() returns
ANALYZE_DONE	equ	0		; the entry is filled in
ANALYZE_KNOWN	equ	1		; the machine is in the database
ANALYZE_EMM	equ	2		; a memory manager is active
ANALYZE_FAILED	equ	-1

; ports
PIC1_MASKS	equ	21h
PIC2_MASKS	equ	0A1h
KBC_DATA	equ	60h
KBC_COMMAND	equ	64h		; the keyboard controller's status, when read
KBC_INPUT_FULL	equ	2		; a bit of it: it has not taken the last byte yet
KBC_WRITE_OUTPUT equ	0D1h		; its command: the next byte of data goes to the output port
KBC_A20_ON	equ	0DFh		; the output port
KBC_A20_OFF	equ	0DDh
KBC_PULSE	equ	0FFh		; its command: pulse no line of the output port
CMOS_INDEX	equ	70h
CMOS_DATA	equ	71h
NMI_OFF		equ	80h		; in the index
CMOS_SHUTDOWN	equ	0Fh		; the byte that tells the BIOS what to do after a reset:
SHUT_IRET	equ	9		; load SS:SP from 0040:0067, pop the registers and IRET
SHUT_JUMP	equ	0Ah		; jump to the address at 0040:0067
PORT92		equ	92h
PORT92_A20	equ	2
PORTF2		equ	0F2h		; writing 0 turns A20 on

ROM_SEG		equ	0F000h
PATCH_SEG	equ	7000h		; where RESET_TOUCHDOWN writes its reset entry
CR0_PE		equ	1
CR0_MP		equ	2

; DOS functions (INT 21h)
DOS_PUTCHAR		equ	2
DOS_PRINT		equ	9
DOS_READ_LINE		equ	0Ah
DOS_FLUSH_KEYS		equ	0Ch
DOS_SET_VECTOR		equ	25h
DOS_GET_VECTOR		equ	35h
DOS_CREATE		equ	3Ch
DOS_OPEN		equ	3Dh
DOS_CLOSE		equ	3Eh
DOS_READ		equ	3Fh
DOS_WRITE		equ	40h
DOS_IOCTL		equ	44h
DOS_EXIT		equ	4Ch

; INT 67h
EMS_ALLOC	equ	43h
EMS_FREE	equ	45h
VCPI_PRESENT_CHECK equ	0DE00h

	public	_analyze, _checkcpu, _bioschecksum, _quiet, _switchtime, _romname
	extrn	_dbname:dword, _reporttime:word
DGROUP	group	ANALYZE_DATA, ANALYZE_GDT, ANALYZE_BUF, ANALYZE_MSG

ANALYZE_DATA	segment para public 'DATA'
A20_ENABLE_METHOD	db	UNKNOWN
A20_DISABLE_METHOD	db	UNKNOWN
RETURN_METHOD	db	UNKNOWN
RETURN_FLAGS	dw	0		; DBENTRY.de_flags
OTHER_FLAGS	dw	0		; DBENTRY.de_other
ROM_CHECKSUM	dw	0		; DBENTRY.de_checksum
ROM_CHECKSUM_HI	dw	0
ENTRY_EXTRA	db	5 dup (0)	; DBENTRY.de_extra
ENABLE_IN_USE	db	UNKNOWN
DISABLE_IN_USE	db	UNKNOWN
METHOD_IN_USE	db	UNKNOWN
FLAGS_IN_USE	dw	0
	db	0Bh dup (0)		; the rest of the in-use entry (unused)
CHECKPOINT_COUNT	dw	0
CHECKPOINT_RESUME	dw	0		; where analyze() resumes after a restart (0: from the start)
CODE9_WORKS	db	UNKNOWN
CODEA_WORKS	db	UNKNOWN
CODE9P_WORKS	db	UNKNOWN
TOUCHDOWN_WORKS	db	UNKNOWN
SWITCH386_WORKS	db	UNKNOWN
KBC1_ENABLE_WORKS	db	UNKNOWN
KBC0_ENABLE_WORKS	db	UNKNOWN
PORT92_ENABLE_WORKS	db	UNKNOWN
PORTF2_ENABLE_WORKS	db	UNKNOWN
KBC1_DISABLE_WORKS	db	UNKNOWN
KBC0_DISABLE_WORKS	db	UNKNOWN
PORT92_DISABLE_WORKS	db	UNKNOWN
PORTF2_DISABLE_WORKS	db	UNKNOWN
CODE9_SAVE_PIC	db	UNKNOWN
CODE9_MASK_PIC	db	UNKNOWN
CODE9_SAVE_NPX	db	UNKNOWN
CODEA_SAVE_PIC	db	UNKNOWN
CODEA_MASK_PIC	db	UNKNOWN
CODEA_SAVE_NPX	db	UNKNOWN
CODE9P_SAVE_PIC	db	UNKNOWN
CODE9P_MASK_PIC	db	UNKNOWN
CODE9P_SAVE_NPX	db	UNKNOWN
CODEA_TIME	dw	0
CODE9_TIME	dw	0
CODE9P_TIME	dw	0
TOUCHDOWN_TIME	dw	0
SWITCH386_TIME	dw	0
FASTEST_METHOD	db	UNKNOWN
_switchtime	dw	0
TIMER_TICKS	dw	0
SHADOW_ROM	db	0
NULL_IDTR	db	6 dup (0)	; limit 0: the RESET_ methods load it to make INT 3 shut the CPU down
	db	4 dup (0)
idtr	db	5 dup (0)		; SIDT stores here (is286)
IDTR_TOP	db	0		; the top byte of the IDT base: FFh on a 286
	db	0, 0
COMMENT_BUF	db	51h		; DOS buffered input (getcomment): at most 81 bytes,
COMMENT_LEN	db	0		; read into _romname
_romname	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
VCPI_ROMNAME	db	'  VCPI present '	; copied into _romname by vcpimsg
SAVED_RESET_JUMP	dw	0		; the 6 bytes at the BIOS reset entry, while
SAVED_RESET_JUMP_2	dw	0		; RESET_TOUCHDOWN has patched them
SAVED_RESET_JUMP_3	dw	0
SAVED_SP	dw	0
SAVED_PIC_MASKS	dw	0
	db	0
; The checkpoint file __CFGCK.DAT holds the variables up to here.
CHECKPOINT_SIZE	equ	$ - A20_ENABLE_METHOD
DEBUG_CURSOR	dw	0		; the debugging output's position, line length and screen
DEBUG_LINE	dw	200h
DEBUG_SEGMENT	dw	50h
DEBUG_VIDEO_SEGMENT	dw	0B800h
ORIGINAL_PIC_MASKS	dw	0
CHECKPOINT_FILE	db	'__CFGCK.DAT', 0
EMS_DEVICE	db	'EMMXXXX0', 0
VCPI_PRESENT	dw	0		; never set: switchtests reads it as 0
dbptr	dw	0		; analyze()'s db argument
DBPTR_SEGMENT	dw	0
dbcount	dw	0		; and its count
REAL_MODE_IDT	db	0FFh, 0FFh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
ANALYZE_DATA	ends

; A machine database entry, as TKINST.C reads it (showchar, writedb). analyze() builds
; this machine's in the first 16 bytes of ANALYZE_DATA and copies it to its entry argument.
DBENTRY	struc
de_enable	db	?		; A20 enable method: 1 8042 (then pulse FFh), 2 8042, 3 port 92h, 4 port F2h
de_disable	db	?		; A20 disable method, numbered alike
de_shutdown	db	?		; return-to-real method: 1 code 9, 2 code 0Ah, 3 code 9P, 4 386, 5 touchdown
de_flags	dw	?		; SF_ bits for that method
de_other	dw	?		; "other flags": DEFAULT_METHODS sets 8 for an HP BIOS revision A
de_checksum	dd	?		; romsum of F000:8000-FFFF
de_extra	db	5 dup (?)	; three more fields TKINST.C writes to the .DB file
DBENTRY	ends

; de_flags bits (and FLAGS_IN_USE's), as RETURN_TO_REAL acts on them
SF_SAVE_PIC	equ	2		; save and restore the 8259 masks across the switch
SF_MASK_PIC	equ	4		; mask every IRQ during the switch
SF_SAVE_NPX	equ	8		; save the coprocessor (checksafety never finds it needed)

; The descriptors of the switch tests' GDT. setupgdt fills in the bases. Descriptor 08h
; doubles as the GDTR image protmode loads (limit FFFFh, base the GDT), and 10h as the
; IDTR image (limit 7FFh, base ANALYZE_BUF).
SEL_GDT		equ	08h		; ANALYZE_GDT
SEL_IDT		equ	10h		; ANALYZE_BUF
SEL_STACK	equ	18h		; ANALYZE_STACK
SEL_CODE	equ	20h		; ANALYZE_TEXT, code
SEL_CODE_DATA	equ	28h		; ANALYZE_TEXT, as data
SEL_DATA	equ	30h		; ANALYZE_DATA
SEL_LOW		equ	38h		; base 0: the interrupt vectors and the BIOS data area
SEL_ROM		equ	40h		; base F0000h: the BIOS ROM
SEL_7000	equ	48h		; base 70000h, where RESET_TOUCHDOWN patches the reset jump (inferred: why 70000h is not clear)
D_BASE		equ	2		; a descriptor's base, bits 0-15
D_BASE_HI	equ	4		; and bits 16-23

descriptor	macro	limit, access
	dw	limit, 0
	db	0, access
	dw	0
	endm

ANALYZE_GDT	segment para public 'DATA'
	descriptor	0, 0		; 00h: null
	descriptor	0FFFFh, 92h	; SEL_GDT
	descriptor	07FFh, 92h	; SEL_IDT
	descriptor	0FFFFh, 92h	; SEL_STACK
	descriptor	0FFFFh, 9Ah	; SEL_CODE
	descriptor	0FFFFh, 92h	; SEL_CODE_DATA
	descriptor	0FFFFh, 92h	; SEL_DATA
	descriptor	0FFFFh, 92h	; SEL_LOW
	descriptor	0FFFFh, 92h	; SEL_ROM
	descriptor	0FFFFh, 92h	; SEL_7000
	descriptor	0FFFFh, 92h	; 50h: unused
	db	18h dup (0)
ANALYZE_GDT	ends

ANALYZE_BUF	segment para public 'DATA'
	db	800h dup (0)
ANALYZE_BUF	ends

ANALYZE_MSG	segment para public 'DATA'
m_restarting_after_checkpoint	db	'Restarting after checkpoint $'
m_restart_crlf	db	' ', CR, LF, '$'
; DEFAULT_METHODS knew the machine (a PS/2, or an HP Vectra by its BIOS)
m_known_machine	db	'  Known machine (VECTRA, PS/2)', CR, LF, '$'
m_no_checkpoint_enable	db	'Error - cannot checkpoint with data on stack', CR, LF, '$'
m_cannot_find_enable	db	'Cannot find method to enable A20', CR, LF, '$'
m_no_checkpoint_disable	db	'Error - cannot checkpoint with data on stack', CR, LF, '$'
m_cannot_find_disable	db	'Cannot find method to disable A20', CR, LF, '$'
m_no_checkpoint_return	db	'Error - cannot checkpoint with data on stack', CR, LF, '$'
m_about_to_analyze_shut	db	'  [about to analyze shut method]', CR, LF, '$'
m_no_checkpoint_safety	db	'Error - cannot checkpoint with data on stack', CR, LF, '$'
m_about_to_check_safety	db	'  [about to check safety]', CR, LF, '$'
m_no_checkpoint_time	db	'Error - cannot checkpoint with data on stack', CR, LF, '$'
m_about_to_time_switch	db	'  [about to time switch]', CR, LF, '$'
m_no_checkpoint_finish	db	'Error - cannot checkpoint with data on stack', CR, LF, '$'
m_warn_crlf	db	' ', CR, LF, '$'
m_warn_type_a_key	db	'  TKINST will periodically ask you to type a key in order', CR
	db	LF, '$'
m_warn_keyboard_working	db	'  to verify that your keyboard is still working.  If the', CR
	db	LF, '$'
m_warn_keyboard_dead	db	'  keyboard appears to be dead, please reboot the machine', CR
	db	LF, '$'
m_warn_run_again	db	'  and run TKINST again.  A checkpoint file is used to', CR, LF
	db	24h
m_warn_restart_beyond	db	'  restart TKINST beyond the failing test.', CR, LF, '$'
m_warn_crlf_end	db	' ', CR, LF, '$'
m_proceed_prompt	db	'  Proceed? (space to continue, control-C to quit): $'
m_warn_proceeding	db	'  proceeding...', CR, LF, '$'
m_error_reading_checkpoint	db	'Error reading checkpoint file', CR, LF, '$'
m_short_checkpoint_read	db	'Error reading checkpoint file', CR, LF, '$'
m_error_creating_checkpoint	db	'Error creating checkpoint file', CR, LF, '$'
m_error_writing_checkpoint	db	'Error writing checkpoint file', CR, LF, '$'
m_short_checkpoint_write	db	'Error writing checkpoint file', CR, LF, '$'
m_a20_already_enabled	db	'A20 was already enabled, so test is meaningless', CR, LF, '$'
m_a20_enabled	db	'A20 enabled$'
m_a20_disabled_now	db	'A20 disabled now$'
m_cannot_enable_a20	db	'Cannot enable A20, so cannot test disable', CR, LF, '$'
m_unknown_a20_enable	db	'_UNKNOWN_ A20 Enable method requested', CR, LF, '$'
m_unknown_a20_disable	db	'_UNKNOWN_ A20 Disable method requested', CR, LF, '$'
m_press_space	db	', please press the space bar..$'
m_press_space_proceeding	db	' proceeding...', CR, LF, '$'
m_press_space_now	db	'Please press the space bar now..$'
m_press_space_now_proceeding	db	' proceeding...', CR, LF, '$'
m_vcpi_crlf	db	' ', CR, LF, '$'
m_cant_analyze_vcpi	db	'Can', 27h, 't analyze machine with VCPI present (use -v flag).'
	db	CR, LF, '$'
m_8086_crlf	db	' ', CR, LF, '$'
m_no_protected_mode	db	'TKINST: protected mode not possible on 8086/8088 machines', CR
	db	LF, '$'
m_attempt_386_switch	db	'  [attempt 386 switch]', CR, LF, '$'
m_attempt_touchdown_switch	db	'  [attempt Touchdown switch]', CR, LF, '$'
m_attempt_code_9	db	'  [attempt code 9 switch]', CR, LF, '$'
m_attempt_code_a	db	'  [attempt code A switch]', CR, LF, '$'
m_press_and_hold_space	db	'Press and HOLD DOWN the space bar.. $'
m_hold_proceeding	db	'...proceeding', CR, LF, '$'
m_release_space	db	'You may release space bar', CR, LF, '$'
m_code_a_back_in_real	db	'Back in real mode$'
m_attempt_code_9p	db	'  [attempt code 9P switch]', CR, LF, '$'
m_about_to_enter_pm	db	'  [about to enter protected mode]', CR, LF, '$'
m_back_in_real_now	db	'  [back in real mode now]', CR, LF, '$'
m_back_in_real	db	'Back in real mode$'
m_check_safety	db	'  [Check safety across switch to real mode]', CR, LF, '$'
m_checking_code_9	db	'  [Checking code 9 safety]', CR, LF, '$'
m_code9_needs_mask	db	'[Interrupts were enabled, 8259 needs to be disabled]', CR, LF
	db	24h
m_code9_needs_save	db	'[8259 save required]', CR, LF, '$'
m_checking_code_a	db	'  [Checking code A safety]', CR, LF, '$'
m_codea_needs_mask	db	'[Interrupts were enabled, 8259 needs to be disabled]', CR, LF
	db	24h
m_codea_needs_save	db	'[8259 save required]', CR, LF, '$'
m_checking_code_9p	db	'  [Checking code 9P safety]', CR, LF, '$'
m_code9p_needs_mask	db	'[Interrupts were enabled, 8259 needs to be disabled]', CR, LF
	db	24h
m_code9p_needs_save	db	'[8259 save required]', CR, LF, '$'
m_check_save_8259	db	'  [check save 8259]', CR, LF, '$'
m_check_disable_8259	db	'  [check disable 8259]', CR, LF, '$'
m_check_save_npx	db	'  [check save NPX]', CR, LF, '$'
m_progress_dots	db	'................................$'
; m_progress_tick01-32: showprogress prints one over each dot, after every 1000 switches
m_progress_tick01	db	20h, '$'
m_progress_tick02	db	20h, '$'
m_progress_tick03	db	20h, '$'
m_progress_tick04	db	20h, '$'
m_progress_tick05	db	20h, '$'
m_progress_tick06	db	20h, '$'
m_progress_tick07	db	20h, '$'
m_progress_tick08	db	20h, '$'
m_progress_tick09	db	20h, '$'
m_progress_tick10	db	20h, '$'
m_progress_tick11	db	20h, '$'
m_progress_tick12	db	20h, '$'
m_progress_tick13	db	20h, '$'
m_progress_tick14	db	20h, '$'
m_progress_tick15	db	20h, '$'
m_progress_tick16	db	20h, '$'
m_progress_tick17	db	20h, '$'
m_progress_tick18	db	20h, '$'
m_progress_tick19	db	20h, '$'
m_progress_tick20	db	20h, '$'
m_progress_tick21	db	20h, '$'
m_progress_tick22	db	20h, '$'
m_progress_tick23	db	20h, '$'
m_progress_tick24	db	20h, '$'
m_progress_tick25	db	20h, '$'
m_progress_tick26	db	20h, '$'
m_progress_tick27	db	20h, '$'
m_progress_tick28	db	20h, '$'
m_progress_tick29	db	20h, '$'
m_progress_tick30	db	20h, '$'
m_progress_tick31	db	20h, '$'
m_progress_tick32	db	20h, '$'
m_progress_crlf	db	' ', CR, LF, '$'
m_timing_switch	db	'  [timing protected/real switch]', CR, LF, '$'
m_timing_code_9	db	'  [timing code 9]', CR, LF, '$'
m_timing_code_a	db	'  [timing code A]', CR, LF, '$'
m_timing_code_9p	db	'  [timing code 9P]', CR, LF, '$'
m_timing_code_touchdown	db	'  [timing code touchdown]', CR, LF, '$'
m_timing_switch_386	db	'Timing protected/real switch.', CR, LF, '$'
m_timing_386_switch	db	'  [timing 386 switch]', CR, LF, '$'
m_comment_crlf	db	' ', CR, LF, '$'
m_enter_comment	db	'Please enter comment for database file:', CR, LF, '$'
m_comment_crlf_end	db	' ', CR, LF, '$'
m_vcpi_info_crlf	db	' ', CR, LF, '$'
m_vcpi_running_emm	db	'  This machine is running an expanded memory manager', CR, LF
	db	24h
m_vcpi_supports_vcpi	db	'  that supports the Virtual Control Program Interface.', CR
	db	LF, '$'
m_vcpi_as_long_as	db	'  As long as that program (QEMM, 386max) remains in', CR, LF
	db	24h
m_vcpi_no_need	db	'  the system, you do not need to configure TKERNEL.', CR, LF
	db	24h
m_vcpi_info_crlf_end	db	' ', CR, LF, '$'
m_ems_running_emm	db	'  This machine is running an expanded memory manager', CR, LF
	db	24h
m_ems_no_vcpi	db	'  that does not support the Virtual Control Program', CR, LF
	db	24h
m_ems_cannot_run	db	'  Interface.  TKERNEL cannot be run out of', CR, LF, '$'
m_ems_while_active	db	'  extended memory while this driver is active. You', CR, LF
	db	24h
m_ems_must_remove	db	'  must remove the expanded memory manager from your', CR, LF
	db	24h
m_ems_config_sys	db	'  config.sys file and then reboot in order to use the', CR, LF
	db	24h
m_ems_kernels	db	'  protected mode kernels.', CR, LF, '$'
m_ems_crlf	db	' ', CR, LF, '$'
ANALYZE_MSG	ends

ANALYZE_STACK	segment para public 'STACK'
	db	STACK_SIZE dup (?)
ANALYZE_STACK	ends

ANALYZE_TEXT	segment para public 'CODE'
	assume	ds:ANALYZE_DATA
	assume	cs:ANALYZE_TEXT

; int analyze(unsigned char far *entry, unsigned char far *db, int count)
; Works out this machine's characteristics (how to switch A20, how to get back from
; protected mode, whether that is safe) and fills in *entry. With count 0 it only
; analyzes; otherwise it looks for the machine in db first. Returns 0 when it filled in
; entry, 1 when the machine is already in db, 2 to stop quietly, and -1 when the
; analysis was inconclusive.
; It runs on its own stack and writes a checkpoint file between tests, so that a test
; that hangs the machine is skipped when TKINST is run again.
ARG_ENTRY	equ	6		; analyze()'s arguments, after BP and the far return
ARG_DB		equ	0Ah
ARG_COUNT	equ	0Eh
_analyze:	push	bp
	mov	bp, sp
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	es
	push	ds
	mov	word ptr cs:savess, ss
	mov	word ptr cs:savesp, sp
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	mov	ax, word ptr [bp+ARG_DB+2]
	mov	word ptr DBPTR_SEGMENT, ax
	mov	ax, word ptr [bp+ARG_DB]
	mov	word ptr dbptr, ax
	mov	ax, word ptr [bp+ARG_COUNT]
	mov	word ptr dbcount, ax
	cli
	mov	ax, ANALYZE_STACK
	mov	ss, ax
	mov	sp, STACK_SIZE
	sti
	call	setupgdt
	call	readcheckpoint
	call	get8259
	mov	word ptr ORIGINAL_PIC_MASKS, bx
	mov	ax, word ptr CHECKPOINT_COUNT
	cmp	ax, 0
	je	@@1
	push	cx
	push	dx
	mov	dx, offset m_restarting_after_checkpoint
	call	print
	pop	dx
	mov	cx, ax
	call	printnum
	push	dx
	mov	dx, offset m_restart_crlf
	call	print
	pop	dx
	pop	cx
	call	pressspace2
@@1:	cmp	word ptr CHECKPOINT_RESUME, 0
	je	@@2
	jmp	word ptr CHECKPOINT_RESUME
@@2:	mov	ax, ANALYZE_DATA
	mov	es, ax
	mov	di, offset A20_ENABLE_METHOD
	call	romsum
	mov	word ptr ROM_CHECKSUM, dx
	mov	word ptr ROM_CHECKSUM_HI, bx
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	call	findentry
	jae	@@3
	push	ds
	push	si
	mov	ax, seg _dbname
	mov	ds, ax
	mov	si, offset _dbname
	xor	ax, ax
	mov	word ptr [si], ax
	mov	word ptr [si+2], ax
	pop	si
	pop	ds
	mov	word ptr cs:analyze_result, ANALYZE_KNOWN
	jmp	@@32
@@3:	call	EMS_PRESENT
	cmp	ah, 0
	jne	@@4
	call	vcpimsg
	push	ds
	push	ds
	pop	es
	lds	si, dword ptr [bp+ARG_ENTRY]
	mov	di, 0
	mov	cx, size DBENTRY
	cld
	rep movsb
	pop	ds
	mov	word ptr cs:analyze_result, ANALYZE_EMM
	jmp	@@32
@@4:	smsw	ax
	test	ax, 1
	je	@@5
	call	emsmsg
	mov	word ptr cs:analyze_result, ANALYZE_EMM
	jmp	@@32
@@5:	call	DEFAULT_METHODS
	jae	@@6
	push	dx
	mov	dx, offset m_known_machine
	call	print
	pop	dx
	mov	word ptr cs:analyze_result, ANALYZE_DONE
	jmp	@@32
@@6:	call	warnuser
	call	getcomment
	call	SHADOW_ROM_TEST
	cmp	byte ptr A20_ENABLE_METHOD, UNKNOWN
	jne	@@9
	cmp	sp, STACK_SIZE
	je	@@7
	push	dx
	mov	dx, offset m_no_checkpoint_enable
	call	print
	pop	dx
	jmp	@@find_enable
@@7:	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	mov	ax, offset @@find_enable
	mov	word ptr CHECKPOINT_RESUME, ax
	call	writecheckpoint
	pop	ds
	pop	ax
@@find_enable:	call	findenable
@@9:	mov	al, byte ptr A20_ENABLE_METHOD
	cmp	al, UNKNOWN
	jne	@@10
	push	dx
	mov	dx, offset m_cannot_find_enable
	call	print
	pop	dx
	jmp	@@33
@@10:	mov	byte ptr ENABLE_IN_USE, al
	cmp	byte ptr A20_DISABLE_METHOD, UNKNOWN
	jne	@@13
	cmp	sp, STACK_SIZE
	je	@@11
	push	dx
	mov	dx, offset m_no_checkpoint_disable
	call	print
	pop	dx
	jmp	@@find_disable
@@11:	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	mov	ax, offset @@find_disable
	mov	word ptr CHECKPOINT_RESUME, ax
	call	writecheckpoint
	pop	ds
	pop	ax
@@find_disable:	call	finddisable
@@13:	mov	al, byte ptr A20_DISABLE_METHOD
	cmp	al, UNKNOWN
	jne	@@14
	push	dx
	mov	dx, offset m_cannot_find_disable
	call	print
	pop	dx
	jmp	@@33
@@14:	mov	byte ptr DISABLE_IN_USE, al
	cmp	byte ptr RETURN_METHOD, UNKNOWN
	je	@@15
	jmp	@@26
@@15:	cmp	sp, STACK_SIZE
	je	@@16
	push	dx
	mov	dx, offset m_no_checkpoint_return
	call	print
	pop	dx
	jmp	@@find_return
@@16:	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	mov	ax, offset @@find_return
	mov	word ptr CHECKPOINT_RESUME, ax
	call	writecheckpoint
	pop	ds
	pop	ax
@@find_return:	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@18
	push	dx
	mov	dx, offset m_about_to_analyze_shut
	call	print
	pop	dx
@@18:	popf
	call	switchtests
	jae	@@19
	jmp	@@26
@@19:	cmp	sp, STACK_SIZE
	je	@@20
	push	dx
	mov	dx, offset m_no_checkpoint_safety
	call	print
	pop	dx
	jmp	@@check_safety
@@20:	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	mov	ax, offset @@check_safety
	mov	word ptr CHECKPOINT_RESUME, ax
	call	writecheckpoint
	pop	ds
	pop	ax
@@check_safety:	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@22
	push	dx
	mov	dx, offset m_about_to_check_safety
	call	print
	pop	dx
@@22:	popf
	call	checksafety
	jb	@@26
	cmp	sp, STACK_SIZE
	je	@@23
	push	dx
	mov	dx, offset m_no_checkpoint_time
	call	print
	pop	dx
	jmp	@@time_switch
@@23:	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	mov	ax, offset @@time_switch
	mov	word ptr CHECKPOINT_RESUME, ax
	call	writecheckpoint
	pop	ds
	pop	ax
@@time_switch:	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@25
	push	dx
	mov	dx, offset m_about_to_time_switch
	call	print
	pop	dx
@@25:	popf
	call	timeswitch
	jb	@@26
	call	CHOOSE_RETURN_METHOD
@@26:	cmp	sp, STACK_SIZE
	je	@@27
	push	dx
	mov	dx, offset m_no_checkpoint_finish
	call	print
	pop	dx
	jmp	@@finish
@@27:	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	mov	ax, offset @@finish
	mov	word ptr CHECKPOINT_RESUME, ax
	call	writecheckpoint
	pop	ds
	pop	ax
@@finish:	cmp	byte ptr A20_ENABLE_METHOD, UNKNOWN
	jne	@@29
	jmp	@@33
@@29:	cmp	byte ptr A20_DISABLE_METHOD, UNKNOWN
	jne	@@30
	jmp	@@33
@@30:	cmp	byte ptr RETURN_METHOD, UNKNOWN
	jne	@@31
	jmp	@@33
@@31:	mov	word ptr cs:analyze_result, ANALYZE_DONE
@@32:	mov	bx, word ptr ORIGINAL_PIC_MASKS
	call	set8259
	cli
	mov	ss, word ptr cs:savess
	mov	sp, word ptr cs:savesp
	sti
	les	di, dword ptr [bp+ARG_ENTRY]
	mov	si, 0
	mov	cx, size DBENTRY
	cld
	rep movsb
	mov	ax, word ptr cs:analyze_result
	pop	ds
	pop	es
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	bp
	retf
@@33:	mov	word ptr cs:analyze_result, ANALYZE_FAILED
	jmp	@@32
; analyze()'s variables, in its code segment: the caller's SS:SP while it runs on
; ANALYZE_STACK, its result, and quiet (public: TKINST.C clears it for -v and -s).
savess	dw	0
savesp	dw	0
analyze_result	dw	0
_quiet	dw	0

; the ROM checksum in DX:BX
romsum:	push	ax
	push	cx
	push	ds
	push	si
	mov	cx, 4000h
	mov	ax, ROM_SEG
	mov	ds, ax
	mov	si, 8000h
	xor	bx, bx
	xor	dx, dx
	cld
@@1:	lodsw
	rol	dx, 1
	rcl	bx, 1
	add	dx, ax
	adc	bx, 0
	loop	@@1
	pop	si
	pop	ds
	pop	cx
	pop	ax
	ret

; explains the key presses and asks to proceed
warnuser:	push	dx
	mov	dx, offset m_warn_crlf
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_warn_type_a_key
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_warn_keyboard_working
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_warn_keyboard_dead
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_warn_run_again
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_warn_restart_beyond
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_warn_crlf_end
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_proceed_prompt
	call	print
	pop	dx
	call	getkey
	push	dx
	mov	dx, offset m_warn_proceeding
	call	print
	pop	dx
	ret

; ends TKINST with exit code AL (on a checkpoint file error or an unknown method)
EXIT_TO_DOS:	mov	ah, DOS_EXIT
	int	21h

; carry set if db holds an entry with checksum DX:BX; copies it to DS:0 (the working entry)
findentry:	push	ax
	push	cx
	push	ds
	push	si
	mov	cx, word ptr dbcount
	jcxz	@@3
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	lds	si, dword ptr dbptr
@@1:	cmp	word ptr [si+de_checksum], dx
	jne	@@2
	cmp	word ptr [si+de_checksum+2], bx
	jne	@@2
	mov	cx, size DBENTRY
	cld
	rep movsb
	stc
	jmp	@@4
@@2:	add	si, size DBENTRY
	loop	@@1
@@3:	clc
@@4:	pop	si
	pop	ds
	pop	cx
	pop	ax
	ret

; carry set for a machine known without tests (PS/2, HP Vectra BIOS): fills in ES:DI's methods and checksum
DEFAULT_METHODS:	call	IS_PS2
	jae	@@3
	mov	byte ptr es:[di+de_enable], A20_PORT92
	mov	byte ptr es:[di+de_disable], A20_PORT92
	call	is286
	jae	@@1
	mov	byte ptr es:[di+de_shutdown], RM_386
	jmp	@@2
@@1:	mov	byte ptr es:[di+de_shutdown], RM_CODEA
@@2:	jmp	@@6
@@3:	call	HP_BIOS_A
	jae	@@4
	mov	byte ptr es:[di+de_enable], A20_KBC
	mov	byte ptr es:[di+de_disable], A20_KBC
	mov	byte ptr es:[di+de_shutdown], RM_CODE9P
	or	word ptr es:[di+de_other], 8
	jmp	@@8
@@4:	call	HP_BIOS_ABOVE_A
	jae	@@5
	mov	byte ptr es:[di+de_enable], A20_KBC_PULSE
	mov	byte ptr es:[di+de_disable], A20_KBC_PULSE
	mov	byte ptr es:[di+de_shutdown], RM_CODE9P
	jmp	@@8
@@5:	clc
	jmp	@@7
@@6:	call	romsum
	mov	word ptr es:[di+de_checksum], dx
	mov	word ptr es:[di+de_checksum+2], bx
	stc
@@7:	ret
@@8:	call	is286
	jae	@@9
	mov	byte ptr es:[di+de_shutdown], RM_386
@@9:	stc
	jmp	@@6

; int checkcpu(void): 0 on an 8086 or 8088 (no protected mode)
_checkcpu:	call	is286
	jae	@@1
	mov	ax, 1
	jmp	@@2
@@1:	mov	ax, 0
@@2:	retf

; carry set on an 8086/8088: SIDT stores a limit whose top byte is FFh there
is286:	push	ax
	sidt	fword ptr idtr
	mov	al, byte ptr IDTR_TOP
	cbw
	cmp	ax, 0
	jne	@@1
	jmp	short @@2
	jmp	@@2
@@1:	jmp	short @@3
@@2:	stc
	jmp	short @@4
@@3:	clc
@@4:	pop	ax
	ret

; carry set on an 8086/8088, where PUSH SP pushes the decremented SP
IS_8086:	push	sp
	pop	ax
	cmp	ax, sp
	je	@@1
	stc
	jmp	@@2
@@1:	clc
@@2:	ret

; AH = FFh without an EMS driver; else the INT 67h DE00h (VCPI installation check) status, 0
; when VCPI is there. It allocates an EMS page around the check (inferred: so that an EMM
; that switches to virtual-86 mode on demand is in that mode).
EMS_PRESENT:	push	bx
	push	cx
	push	dx
	push	es
	mov	dx, offset EMS_DEVICE
	xor	al, al
	xor	bx, bx
	mov	ah, DOS_OPEN
	int	21h
	jae	@@1
	mov	ah, 0FFh		; no driver
	jmp	@@2
@@1:	mov	bx, ax
	mov	al, 0
	mov	ah, DOS_IOCTL
	int	21h
	jb	@@3
	test	dx, 80h
	je	@@3
	mov	ah, DOS_CLOSE
	int	21h
	mov	al, 67h
	mov	ah, DOS_GET_VECTOR
	int	21h
	mov	ax, es
	or	ax, bx
	je	@@3
	mov	ah, EMS_ALLOC
	mov	bx, 1
	int	67h
	mov	ax, VCPI_PRESENT_CHECK
	int	67h
	push	ax
	mov	ah, EMS_FREE
	int	67h
	pop	ax
@@2:	pop	es
	pop	dx
	pop	cx
	pop	bx
	ret
@@3:	mov	ah, DOS_CLOSE
	int	21h
	mov	ah, 0FFh		; no driver
	jmp	@@2

; carry set on a PS/2: INT 15h C3h (watchdog timer) succeeds only there
IS_PS2:	push	ax
	mov	ax, 0C300h		; the watchdog timer: off
	stc
	int	15h
	cmc
	pop	ax
	ret

; carry set for an HP BIOS of a revision after A
HP_BIOS_ABOVE_A:	push	es
	push	ax
	mov	ax, ROM_SEG
	mov	es, ax
	mov	ax, word ptr es:[HP_SIGNATURE]
	cmp	ax, 'PH'
	je	@@1
	clc
	jmp	@@3
@@1:	mov	al, byte ptr es:[HP_BIOS_REV]
	cmp	al, 'A'
	jbe	@@2
	stc
	jmp	@@3
@@2:	clc
@@3:	pop	ax
	pop	es
	ret

; carry set for an HP BIOS of revision A
HP_BIOS_A:	push	es
	push	ax
	mov	ax, ROM_SEG
	mov	es, ax
	mov	ax, word ptr es:[HP_SIGNATURE]
	cmp	ax, 'PH'
	je	@@1
	clc
	jmp	@@3
@@1:	mov	al, byte ptr es:[HP_BIOS_REV]
	cmp	al, 'A'
	jne	@@2
	stc
	jmp	@@3
@@2:	clc
@@3:	pop	ax
	pop	es
	ret

; reads __CFGCK.DAT, if a previous run left one
readcheckpoint:	push	bx
	push	cx
	push	dx
	mov	ax, DOS_OPEN*256
	mov	dx, offset CHECKPOINT_FILE
	int	21h
	jae	@@1
	jmp	@@5
@@1:	mov	bx, ax
	push	bx
	mov	ah, DOS_READ
	mov	cx, CHECKPOINT_SIZE
	mov	dx, offset A20_ENABLE_METHOD
	int	21h
	jae	@@2
	push	dx
	mov	dx, offset m_error_reading_checkpoint
	call	print
	pop	dx
	mov	al, 1
	call	EXIT_TO_DOS
@@2:	cmp	ax, cx
	je	@@3
	push	dx
	mov	dx, offset m_short_checkpoint_read
	call	print
	pop	dx
	mov	al, 1
	call	EXIT_TO_DOS
@@3:	pop	bx
	mov	ah, DOS_CLOSE
	int	21h
	call	romsum
	cmp	bx, word ptr ROM_CHECKSUM_HI
	je	@@4
	mov	word ptr CHECKPOINT_RESUME, 0
@@4:	cmp	dx, word ptr ROM_CHECKSUM
	je	@@5
	mov	word ptr CHECKPOINT_RESUME, 0
@@5:	pop	dx
	pop	cx
	pop	bx
	ret

; writes __CFGCK.DAT before a risky test
writecheckpoint:	push	bx
	push	cx
	push	dx
	inc	word ptr CHECKPOINT_COUNT
	mov	ah, DOS_CREATE
	xor	cx, cx
	mov	dx, offset CHECKPOINT_FILE
	int	21h
	jae	@@1
	push	dx
	mov	dx, offset m_error_creating_checkpoint
	call	print
	pop	dx
	mov	al, 1
	call	EXIT_TO_DOS
@@1:	mov	bx, ax
	mov	ah, DOS_WRITE
	mov	cx, CHECKPOINT_SIZE
	mov	dx, offset A20_ENABLE_METHOD
	int	21h
	jae	@@2
	push	dx
	mov	dx, offset m_error_writing_checkpoint
	call	print
	pop	dx
	mov	al, 1
	call	EXIT_TO_DOS
@@2:	cmp	ax, cx
	je	@@3
	push	dx
	mov	dx, offset m_short_checkpoint_write
	call	print
	pop	dx
	mov	al, 1
	call	EXIT_TO_DOS
@@3:	mov	ah, DOS_CLOSE
	int	21h
	pop	dx
	pop	cx
	pop	bx
	ret

; tries the A20 enable methods (2, 1, 3, 4), with a checkpoint before each, and records the first that works
findenable:	cmp	byte ptr KBC0_ENABLE_WORKS, UNKNOWN
	jne	@@1
	mov	byte ptr KBC0_ENABLE_WORKS, 0
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	mov	byte ptr ENABLE_IN_USE, A20_KBC
	call	testenable
	jae	@@1
	mov	byte ptr KBC0_ENABLE_WORKS, 1
	mov	byte ptr A20_ENABLE_METHOD, A20_KBC
	jmp	@@4
@@1:	cmp	byte ptr KBC1_ENABLE_WORKS, UNKNOWN
	jne	@@2
	mov	byte ptr KBC1_ENABLE_WORKS, 0
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	mov	byte ptr ENABLE_IN_USE, A20_KBC_PULSE
	call	testenable
	jae	@@2
	mov	byte ptr KBC1_ENABLE_WORKS, 1
	mov	byte ptr A20_ENABLE_METHOD, A20_KBC_PULSE
	jmp	@@4
@@2:	cmp	byte ptr PORT92_ENABLE_WORKS, UNKNOWN
	jne	@@3
	mov	byte ptr PORT92_ENABLE_WORKS, 0
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	mov	byte ptr ENABLE_IN_USE, A20_PORT92
	call	testenable
	jae	@@3
	mov	byte ptr PORT92_ENABLE_WORKS, 1
	mov	byte ptr A20_ENABLE_METHOD, A20_PORT92
	jmp	@@4
@@3:	cmp	byte ptr PORTF2_ENABLE_WORKS, UNKNOWN
	jne	@@4
	mov	byte ptr PORTF2_ENABLE_WORKS, 0
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	mov	byte ptr ENABLE_IN_USE, A20_PORTF2
	call	testenable
	jae	@@4
	mov	byte ptr PORTF2_ENABLE_WORKS, 1
	mov	byte ptr A20_ENABLE_METHOD, A20_PORTF2
	jmp	@@4
@@4:	ret

; tries the A20 disable methods the same way
finddisable:	cmp	byte ptr KBC0_DISABLE_WORKS, UNKNOWN
	jne	@@1
	mov	byte ptr KBC0_DISABLE_WORKS, 0
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	mov	byte ptr DISABLE_IN_USE, A20_KBC
	call	testdisable
	jae	@@1
	mov	byte ptr KBC0_DISABLE_WORKS, 1
	mov	byte ptr A20_DISABLE_METHOD, A20_KBC
	jmp	@@4
@@1:	cmp	byte ptr KBC1_DISABLE_WORKS, UNKNOWN
	jne	@@2
	mov	byte ptr KBC1_DISABLE_WORKS, 0
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	mov	byte ptr DISABLE_IN_USE, A20_KBC_PULSE
	call	testdisable
	jae	@@2
	mov	byte ptr KBC1_DISABLE_WORKS, 1
	mov	byte ptr A20_DISABLE_METHOD, A20_KBC_PULSE
	jmp	@@4
@@2:	cmp	byte ptr PORT92_DISABLE_WORKS, UNKNOWN
	jne	@@3
	mov	byte ptr PORT92_DISABLE_WORKS, 0
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	mov	byte ptr DISABLE_IN_USE, A20_PORT92
	call	testdisable
	jae	@@3
	mov	byte ptr PORT92_DISABLE_WORKS, 1
	mov	byte ptr A20_DISABLE_METHOD, A20_PORT92
	jmp	@@4
@@3:	cmp	byte ptr PORTF2_DISABLE_WORKS, UNKNOWN
	jne	@@4
	mov	byte ptr PORTF2_DISABLE_WORKS, 0
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	mov	byte ptr DISABLE_IN_USE, A20_PORTF2
	call	testdisable
	jae	@@4
	mov	byte ptr PORTF2_DISABLE_WORKS, 1
	mov	byte ptr A20_DISABLE_METHOD, A20_PORTF2
	jmp	@@4
@@4:	ret
	ret

; picks the fastest working return method (the 386 switch if it works) and its flags for the entry
CHOOSE_RETURN_METHOD:	mov	byte ptr FASTEST_METHOD, UNKNOWN
	mov	word ptr _switchtime, 0FFFFh
	cmp	byte ptr CODEA_WORKS, 1
	jne	@@1
	mov	byte ptr FASTEST_METHOD, RM_CODEA
	mov	ax, word ptr CODEA_TIME
	mov	word ptr _switchtime, ax
@@1:	cmp	byte ptr CODE9_WORKS, 1
	jne	@@2
	mov	ax, word ptr CODE9_TIME
	cmp	ax, word ptr _switchtime
	jae	@@2
	mov	byte ptr FASTEST_METHOD, RM_CODE9
	mov	word ptr _switchtime, ax
@@2:	cmp	byte ptr CODE9P_WORKS, 1
	jne	@@3
	mov	ax, word ptr CODE9P_TIME
	cmp	ax, word ptr _switchtime
	jae	@@3
	mov	byte ptr FASTEST_METHOD, RM_CODE9P
	mov	word ptr _switchtime, ax
@@3:	cmp	byte ptr SWITCH386_WORKS, 1
	jne	@@4
	mov	byte ptr FASTEST_METHOD, RM_386
@@4:	mov	al, byte ptr FASTEST_METHOD
	cmp	al, RM_CODEA
	jne	@@8
	mov	byte ptr RETURN_METHOD, RM_CODEA
	cmp	byte ptr CODEA_MASK_PIC, 1
	jne	@@5
	or	word ptr RETURN_FLAGS, SF_MASK_PIC
@@5:	cmp	byte ptr CODEA_SAVE_PIC, 1
	jne	@@6
	or	word ptr RETURN_FLAGS, SF_SAVE_PIC
@@6:	cmp	byte ptr CODEA_SAVE_NPX, 1
	jne	@@7
	or	word ptr RETURN_FLAGS, SF_SAVE_NPX
@@7:	jmp	@@18
@@8:	cmp	al, RM_CODE9
	jne	@@12
	mov	byte ptr RETURN_METHOD, RM_CODE9
	cmp	byte ptr CODE9_MASK_PIC, 1
	jne	@@9
	or	word ptr RETURN_FLAGS, SF_MASK_PIC
@@9:	cmp	byte ptr CODE9_SAVE_PIC, 1
	jne	@@10
	or	word ptr RETURN_FLAGS, SF_SAVE_PIC
@@10:	cmp	byte ptr CODE9_SAVE_NPX, 1
	jne	@@11
	or	word ptr RETURN_FLAGS, SF_SAVE_NPX
@@11:	jmp	@@18
@@12:	cmp	al, RM_CODE9P
	jne	@@16
	mov	byte ptr RETURN_METHOD, RM_CODE9P
	cmp	byte ptr CODE9P_MASK_PIC, 1
	jne	@@13
	or	word ptr RETURN_FLAGS, SF_MASK_PIC
@@13:	cmp	byte ptr CODE9P_SAVE_PIC, 1
	jne	@@14
	or	word ptr RETURN_FLAGS, SF_SAVE_PIC
@@14:	cmp	byte ptr CODE9P_SAVE_NPX, 1
	jne	@@15
	or	word ptr RETURN_FLAGS, SF_SAVE_NPX
@@15:	jmp	@@18
@@16:	cmp	al, RM_386
	jne	@@17
	mov	ax, word ptr SWITCH386_TIME
	mov	word ptr _switchtime, ax
	mov	byte ptr RETURN_METHOD, RM_386
	jmp	@@18
@@17:	mov	byte ptr RETURN_METHOD, UNKNOWN
@@18:	ret

; carry set if the method ENABLE_IN_USE turns A20 on (and the keyboard still answers)
testenable:	call	A20_IS_ON
	jae	@@1
	push	dx
	mov	dx, offset m_a20_already_enabled
	call	print
	pop	dx
	jmp	@@2
@@1:	call	doenable
	jae	@@2
	push	dx
	mov	dx, offset m_a20_enabled
	call	print
	pop	dx
	call	pressspace
	jmp	@@3
@@2:	clc
	jmp	short @@4
@@3:	stc
@@4:	ret

; carry set if the method DISABLE_IN_USE turns A20 off again
testdisable:	call	enablea20
	call	dodisable
	jae	@@1
	push	dx
	mov	dx, offset m_a20_disabled_now
	call	print
	pop	dx
	call	pressspace
	jmp	@@2
@@1:	clc
	jmp	short @@3
@@2:	stc
@@3:	ret

; turns A20 on with A20_ENABLE_METHOD unless it is on; carry set on failure
enablea20:	push	ax
	call	A20_IS_ON
	jae	@@1
	jmp	@@2
@@1:	mov	al, byte ptr A20_ENABLE_METHOD
	mov	byte ptr ENABLE_IN_USE, al
	call	doenable
	jb	@@2
	push	dx
	mov	dx, offset m_cannot_enable_a20
	call	print
	pop	dx
	jmp	short @@3
@@2:	clc
	jmp	short @@4
@@3:	stc
@@4:	pop	ax
	ret

; switches A20 on by the method ENABLE_IN_USE; carry set once A20_IS_ON sees it (65536 tries)
doenable:	push	ax
	push	bx
	push	cx
	push	dx
	pushf
	cli
	mov	al, byte ptr ENABLE_IN_USE
	cmp	al, A20_KBC_PULSE
	jne	@@1
	mov	al, 1
	mov	ah, KBC_A20_ON
	call	kbca20
	jmp	@@8
@@1:	cmp	al, A20_KBC
	jne	@@2
	mov	al, 0
	mov	ah, KBC_A20_ON
	call	kbca20
	jmp	@@8
@@2:	cmp	al, A20_PORT92
	jne	@@6
	in	al, PORT92
	jmp	@@3
@@3:	jmp	@@4
@@4:	jmp	@@5
@@5:	or	al, PORT92_A20
	out	PORT92, al
	jmp	@@8
@@6:	cmp	al, A20_PORTF2
	jne	@@7
	mov	al, 0
	out	PORTF2, al
	jmp	@@8
@@7:	push	dx
	mov	dx, offset m_unknown_a20_enable
	call	print
	pop	dx
	mov	al, 1
	call	EXIT_TO_DOS
@@8:	xor	bx, bx
@@9:	call	A20_IS_ON
	jb	@@11
	dec	bx
	cmp	bx, 0
	jne	@@10
	jmp	@@12
	jmp	@@11
@@10:	jmp	@@9
@@11:	popf
	stc
	jmp	@@13
@@12:	popf
	clc
@@13:	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; switches A20 off by the method DISABLE_IN_USE (4 and 7 do nothing); carry set once it is off
dodisable:	push	ax
	push	bx
	push	cx
	push	dx
	pushf
	cli
	mov	al, byte ptr DISABLE_IN_USE
	cmp	al, A20_KBC
	jne	@@1
	mov	al, 0
	mov	ah, KBC_A20_OFF
	call	kbca20
	jmp	@@9
@@1:	cmp	al, A20_KBC_PULSE
	jne	@@2
	mov	al, 1
	mov	ah, KBC_A20_OFF
	call	kbca20
	jmp	@@9
@@2:	cmp	al, A20_PORT92
	jne	@@6
	in	al, PORT92
	jmp	@@3
@@3:	jmp	@@4
@@4:	jmp	@@5
@@5:	and	al, not PORT92_A20
	out	PORT92, al
	jmp	@@9
@@6:	cmp	al, A20_PORTF2
	jne	@@7
	jmp	@@9
@@7:	cmp	al, 7
	jne	@@8
	jmp	@@9
@@8:	push	dx
	mov	dx, offset m_unknown_a20_disable
	call	print
	pop	dx
	mov	al, 1
	call	EXIT_TO_DOS
@@9:	xor	bx, bx
@@10:	call	A20_IS_ON
	jae	@@12
	dec	bx
	cmp	bx, 0
	jne	@@11
	jmp	@@13
	jmp	@@12
@@11:	jmp	@@10
@@12:	popf
	stc
	jmp	@@14
@@13:	popf
	clc
@@14:	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; switches A20 through the keyboard controller (8042): AH = the output port byte (DFh on,
; DDh off); with BL = 1 (method 1) it then sends FFh, a pulse that does nothing (inferred:
; for controllers that latch the output port only then)
kbca20:	push	ax
	push	bx
	mov	bx, ax
	call	@@11
	jne	@@10
	jmp	@@1
@@1:	jmp	@@2
@@2:	jmp	@@3
@@3:	jmp	@@4
@@4:	jmp	@@5
@@5:	jmp	@@6
@@6:	mov	al, KBC_WRITE_OUTPUT
	out	KBC_COMMAND, al
	call	@@11
	jne	@@10
	jmp	@@7
@@7:	jmp	@@8
@@8:	jmp	@@9
@@9:	mov	al, ah
	out	KBC_DATA, al
	call	@@11
	jne	@@10
	cmp	bl, 1
	jne	@@10
	mov	al, KBC_PULSE
	out	KBC_COMMAND, al
	call	@@11
@@10:	pop	bx
	pop	ax
	ret
; @@11: waits until the 8042's input buffer is empty (ZF set), or gives up
@@11:	push	cx
	xor	cx, cx
@@12:	in	al, KBC_COMMAND
	test	al, KBC_INPUT_FULL
	loopne	@@12
	pop	cx
	ret
; A20_TEST_LOW, A20_TEST_HIGH: 0000:0020 and FFFF:0030, the same byte when A20 is off (the
; address wraps): A20_IS_ON compares the 16 bytes at each.
A20_TEST_LOW	dd	00000020h
A20_TEST_HIGH	dd	0FFFF0030h

; carry set when A20 is on: the 16 bytes at 0000:0020 and FFFF:0030 differ
A20_IS_ON:	push	ds
	push	es
	push	cx
	push	si
	push	di
	lds	si, dword ptr cs:A20_TEST_LOW
	les	di, dword ptr cs:A20_TEST_HIGH
	mov	cx, 8
	cld
	repe cmpsw
	jcxz	@@1
	stc
	jmp	short @@2
@@1:	clc
@@2:	pop	di
	pop	si
	pop	cx
	pop	es
	pop	ds
	ret

; asks for the space bar after a test, as a sign that the machine survived
pressspace:	push	dx
	mov	dx, offset m_press_space
	call	print
	pop	dx
	call	getkey
	push	dx
	mov	dx, offset m_press_space_proceeding
	call	print
	pop	dx
	ret

; asks for the space bar, at the start and after the 8259 tests
pressspace2:	push	dx
	mov	dx, offset m_press_space_now
	call	print
	pop	dx
	call	getkey
	push	dx
	mov	dx, offset m_press_space_now_proceeding
	call	print
	pop	dx
	ret

; waits for a key (INT 21h 0Ch: flush, then 01h)
getkey:	push	ax
	mov	ax, DOS_FLUSH_KEYS*256+1
	int	21h
	pop	ax
	ret

; tries each way back from protected mode (386, touchdown, code 9, 0Ah, 9P), a checkpoint before each; carry set to give up
switchtests:	push	ax
	push	bx
	push	cx
	push	dx
	push	es
	push	ds
	push	si
	push	di
	call	EMS_PRESENT
	cmp	ah, 0
	jne	@@2
	cmp	word ptr VCPI_PRESENT, 0
	je	@@1
	mov	byte ptr SWITCH386_WORKS, 1
	mov	byte ptr CODE9_WORKS, 0
	mov	byte ptr CODE9P_WORKS, 0
	mov	byte ptr CODEA_WORKS, 0
	jmp	@@16
	jmp	@@2
@@1:	push	dx
	mov	dx, offset m_vcpi_crlf
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_cant_analyze_vcpi
	call	print
	pop	dx
	jmp	@@18
@@2:	call	IS_8086
	jae	@@3
	push	dx
	mov	dx, offset m_8086_crlf
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_no_protected_mode
	call	print
	pop	dx
	mov	al, 1
	jmp	EXIT_TO_DOS
@@3:	call	is286
	jae	@@5
	mov	byte ptr METHOD_IN_USE, RM_386
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@4
	push	dx
	mov	dx, offset m_attempt_386_switch
	call	print
	pop	dx
@@4:	popf
	call	@@19
	mov	byte ptr SWITCH386_WORKS, 1
	mov	byte ptr CODE9_WORKS, 0
	mov	byte ptr CODE9P_WORKS, 0
	mov	byte ptr CODEA_WORKS, 0
@@5:	cmp	byte ptr SHADOW_ROM, 1
	jne	@@7
	mov	byte ptr METHOD_IN_USE, RM_TOUCHDOWN
	mov	word ptr FLAGS_IN_USE, 0
	mov	byte ptr TOUCHDOWN_WORKS, 0
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@6
	push	dx
	mov	dx, offset m_attempt_touchdown_switch
	call	print
	pop	dx
@@6:	popf
	call	@@19
	mov	byte ptr TOUCHDOWN_WORKS, 1
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
@@7:	cmp	byte ptr CODE9_WORKS, UNKNOWN
	jne	@@9
	mov	byte ptr METHOD_IN_USE, RM_CODE9
	mov	word ptr FLAGS_IN_USE, SF_SAVE_PIC+SF_MASK_PIC
	mov	byte ptr CODE9_WORKS, 0
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@8
	push	dx
	mov	dx, offset m_attempt_code_9
	call	print
	pop	dx
@@8:	popf
	call	@@19
	mov	byte ptr CODE9_WORKS, 1
	mov	byte ptr CODE9P_WORKS, 0
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
@@9:	cmp	byte ptr CODEA_WORKS, UNKNOWN
	je	@@10
	jmp	@@14
@@10:	mov	byte ptr METHOD_IN_USE, RM_CODEA
	mov	word ptr FLAGS_IN_USE, SF_SAVE_PIC+SF_MASK_PIC
	mov	byte ptr CODEA_WORKS, 0
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@11
	push	dx
	mov	dx, offset m_attempt_code_a
	call	print
	pop	dx
@@11:	popf
	call	@@19
	push	dx
	mov	dx, offset m_press_and_hold_space
	call	print
	pop	dx
	call	getkey
	push	dx
	mov	dx, offset m_hold_proceeding
	call	print
	pop	dx
	mov	byte ptr METHOD_IN_USE, RM_CODEA
	mov	word ptr FLAGS_IN_USE, SF_SAVE_PIC+SF_MASK_PIC
	mov	cx, 4000h
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_release_space
	call	print
	pop	dx
	push	cx
	push	dx
	mov	dx, 20			; wait a little before the user can have let go
@@12:	xor	cx, cx
@@13:	loop	@@13
	dec	dx
	ja	@@12
	pop	dx
	pop	cx
	push	dx
	mov	dx, offset m_code_a_back_in_real
	call	print
	pop	dx
	call	pressspace
	mov	byte ptr CODEA_WORKS, 1
	mov	byte ptr CODE9P_WORKS, 0
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
@@14:	cmp	byte ptr CODE9P_WORKS, UNKNOWN
	jne	@@16
	mov	byte ptr METHOD_IN_USE, RM_CODE9P
	mov	word ptr FLAGS_IN_USE, SF_SAVE_PIC+SF_MASK_PIC
	mov	byte ptr CODE9P_WORKS, 0
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@15
	push	dx
	mov	dx, offset m_attempt_code_9p
	call	print
	pop	dx
@@15:	popf
	call	@@19
	mov	byte ptr CODE9P_WORKS, 1
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
@@16:	clc
@@17:	pop	di
	pop	si
	pop	ds
	pop	es
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@18:	stc
	jmp	@@17
; @@19: one switch by METHOD_IN_USE, then the space bar: if it comes back, the method works
@@19:	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@20
	push	dx
	mov	dx, offset m_about_to_enter_pm
	call	print
	pop	dx
@@20:	popf
	mov	cx, 1
	call	REPEAT_SWITCH
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@21
	push	dx
	mov	dx, offset m_back_in_real_now
	call	print
	pop	dx
@@21:	popf
	push	dx
	mov	dx, offset m_back_in_real
	call	print
	pop	dx
	call	pressspace
	ret

; builds the descriptor tables for the switch tests
setupgdt:	push	es
	push	ax
	mov	ax, ANALYZE_GDT
	mov	es, ax
	mov	ax, ANALYZE_GDT
	shl	ax, 4
	mov	word ptr es:[SEL_GDT+D_BASE], ax
	mov	ax, ANALYZE_GDT
	shr	ax, 12
	mov	byte ptr es:[SEL_GDT+D_BASE_HI], al
	mov	ax, ANALYZE_BUF
	shl	ax, 4
	mov	word ptr es:[SEL_IDT+D_BASE], ax
	mov	ax, ANALYZE_BUF
	shr	ax, 12
	mov	byte ptr es:[SEL_IDT+D_BASE_HI], al
	mov	ax, ANALYZE_STACK
	shl	ax, 4
	mov	word ptr es:[SEL_STACK+D_BASE], ax
	mov	ax, ANALYZE_STACK
	shr	ax, 12
	mov	byte ptr es:[SEL_STACK+D_BASE_HI], al
	mov	ax, ANALYZE_TEXT
	shl	ax, 4
	mov	word ptr es:[SEL_CODE+D_BASE], ax
	mov	ax, ANALYZE_TEXT
	shr	ax, 12
	mov	byte ptr es:[SEL_CODE+D_BASE_HI], al
	mov	ax, ANALYZE_TEXT
	shl	ax, 4
	mov	word ptr es:[SEL_CODE_DATA+D_BASE], ax
	mov	ax, ANALYZE_TEXT
	shr	ax, 12
	mov	byte ptr es:[SEL_CODE_DATA+D_BASE_HI], al
	mov	ax, ANALYZE_DATA
	shl	ax, 4
	mov	word ptr es:[SEL_DATA+D_BASE], ax
	mov	ax, ANALYZE_DATA
	shr	ax, 12
	mov	byte ptr es:[SEL_DATA+D_BASE_HI], al
	mov	ax, 0
	shl	ax, 4
	mov	word ptr es:[SEL_LOW+D_BASE], ax
	mov	ax, 0
	shr	ax, 12
	mov	byte ptr es:[SEL_LOW+D_BASE_HI], al
	mov	ax, ROM_SEG
	shl	ax, 4
	mov	word ptr es:[SEL_ROM+D_BASE], ax
	mov	ax, ROM_SEG
	shr	ax, 12
	mov	byte ptr es:[SEL_ROM+D_BASE_HI], al
	mov	ax, PATCH_SEG
	shl	ax, 4
	mov	word ptr es:[SEL_7000+D_BASE], ax
	mov	ax, PATCH_SEG
	shr	ax, 12
	mov	byte ptr es:[SEL_7000+D_BASE_HI], al
	pop	ax
	pop	es
	ret

; enters protected mode (LMSW) and comes back
protmode:	cli
	mov	ax, ANALYZE_GDT
	mov	es, ax
	mov	bx, SEL_GDT
	lgdt	fword ptr es:[bx]
	mov	bx, SEL_IDT
	lidt	fword ptr es:[bx]
	mov	ax, CR0_PE+CR0_MP
	lmsw	ax
	db	0EAh			; jmp far ptr SEL_CODE:the next instruction
	dw	$+4, SEL_CODE
	mov	ax, SEL_STACK
	mov	ss, ax
	nop
	mov	ax, SEL_DATA
	mov	ds, ax
	mov	ax, SEL_DATA
	mov	es, ax
	ret

; for each working shutdown code, tests whether the 8259 masks must be masked or saved across the switch
checksafety:	push	ax
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@1
	push	dx
	mov	dx, offset m_check_safety
	call	print
	pop	dx
@@1:	popf
	cmp	byte ptr CODE9_WORKS, 1
	je	@@2
	jmp	@@9
@@2:	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@3
	push	dx
	mov	dx, offset m_checking_code_9
	call	print
	pop	dx
@@3:	popf
	mov	byte ptr METHOD_IN_USE, RM_CODE9
	cmp	byte ptr CODE9_MASK_PIC, UNKNOWN
	jne	@@6
	mov	byte ptr CODE9_MASK_PIC, 1
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	call	@@34
	cmp	al, 1
	jne	@@5
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@4
	push	dx
	mov	dx, offset m_code9_needs_mask
	call	print
	pop	dx
@@4:	popf
	mov	byte ptr CODE9_SAVE_PIC, 1
@@5:	mov	byte ptr CODE9_MASK_PIC, al
@@6:	cmp	byte ptr CODE9_SAVE_PIC, UNKNOWN
	jne	@@8
	mov	byte ptr CODE9_SAVE_PIC, 1
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	call	@@26
	mov	byte ptr CODE9_SAVE_PIC, al
	cmp	al, 1
	jne	@@8
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@7
	push	dx
	mov	dx, offset m_code9_needs_save
	call	print
	pop	dx
@@7:	popf
@@8:	mov	byte ptr CODE9_SAVE_NPX, 0
	call	@@39
	mov	byte ptr CODE9_SAVE_NPX, al
@@9:	cmp	byte ptr CODEA_WORKS, 1
	je	@@10
	jmp	@@17
@@10:	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@11
	push	dx
	mov	dx, offset m_checking_code_a
	call	print
	pop	dx
@@11:	popf
	mov	byte ptr METHOD_IN_USE, RM_CODEA
	cmp	byte ptr CODEA_MASK_PIC, UNKNOWN
	jne	@@14
	mov	byte ptr CODEA_MASK_PIC, 1
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	call	@@34
	cmp	al, 1
	jne	@@13
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@12
	push	dx
	mov	dx, offset m_codea_needs_mask
	call	print
	pop	dx
@@12:	popf
	mov	byte ptr CODE9_SAVE_PIC, 1	; bug: CODEA_SAVE_PIC is meant (only read)
@@13:	mov	byte ptr CODEA_MASK_PIC, al
@@14:	cmp	byte ptr CODEA_SAVE_PIC, UNKNOWN
	jne	@@16
	mov	byte ptr CODEA_SAVE_PIC, 1
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	call	@@26
	mov	byte ptr CODEA_SAVE_PIC, al
	cmp	al, 1
	jne	@@16
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@15
	push	dx
	mov	dx, offset m_codea_needs_save
	call	print
	pop	dx
@@15:	popf
@@16:	mov	byte ptr CODEA_SAVE_NPX, 0
	call	@@39
	mov	byte ptr CODEA_SAVE_NPX, al
@@17:	cmp	byte ptr CODE9P_WORKS, 1
	je	@@18
	jmp	@@25
@@18:	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@19
	push	dx
	mov	dx, offset m_checking_code_9p
	call	print
	pop	dx
@@19:	popf
	mov	byte ptr METHOD_IN_USE, RM_CODE9P
	cmp	byte ptr CODE9P_MASK_PIC, UNKNOWN
	jne	@@22
	mov	byte ptr CODE9P_MASK_PIC, 1
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	call	@@34
	cmp	al, 1
	jne	@@21
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@20
	push	dx
	mov	dx, offset m_code9p_needs_mask
	call	print
	pop	dx
@@20:	popf
	mov	byte ptr CODE9_SAVE_PIC, 1	; bug: CODE9P_SAVE_PIC is meant (only read)
@@21:	mov	byte ptr CODE9P_MASK_PIC, al
@@22:	cmp	byte ptr CODE9P_SAVE_PIC, UNKNOWN
	jne	@@24
	mov	byte ptr CODE9P_SAVE_PIC, 1
	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	call	writecheckpoint
	pop	ds
	pop	ax
	call	@@26
	mov	byte ptr CODE9P_SAVE_PIC, al
	cmp	al, 1
	jne	@@24
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@23
	push	dx
	mov	dx, offset m_code9p_needs_save
	call	print
	pop	dx
@@23:	popf
@@24:	mov	byte ptr CODE9P_SAVE_NPX, 0
	call	@@39
	mov	byte ptr CODE9P_SAVE_NPX, al
@@25:	clc
	pop	ax
	ret
; @@26: AL = 1 if the 8259 masks change across switches (tried with the current masks, 0
; and FFFFh): they must be saved
@@26:	push	bx
	push	cx
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@27
	push	dx
	mov	dx, offset m_check_save_8259
	call	print
	pop	dx
@@27:	popf
	mov	al, 0
	call	get8259
	call	@@31
	jae	@@28
	mov	al, 1
@@28:	cmp	al, 0
	jne	@@29
	xor	bx, bx
	call	@@31
	jae	@@29
	mov	al, 1
@@29:	cmp	al, 0
	jne	@@30
	mov	bx, 0FFFFh
	call	@@31
	jae	@@30
	mov	al, 1
@@30:	call	pressspace2
	pop	cx
	pop	bx
	ret
; @@31: carry set if 16 switches with the masks set to BX change them
@@31:	push	ax
	push	bx
	push	cx
	push	dx
	and	word ptr FLAGS_IN_USE, not (SF_SAVE_PIC+SF_MASK_PIC)
	mov	ax, bx
	call	get8259
	mov	dx, bx
	mov	bx, ax
	call	set8259
	mov	cx, 10h
	call	REPEAT_SWITCH
	call	get8259
	mov	cx, bx
	mov	bx, dx
	call	set8259
	cmp	cx, ax
	je	@@32
	stc
	jmp	@@33
@@32:	clc
@@33:	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; @@34: AL = 1 if timer interrupts arrive during switches: the IRQs must be masked
@@34:	push	cx
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@35
	push	dx
	mov	dx, offset m_check_disable_8259
	call	print
	pop	dx
@@35:	popf
	and	word ptr FLAGS_IN_USE, not (SF_SAVE_PIC+SF_MASK_PIC)
	pushf
	cli
	call	HOOK_TIMER
	mov	cx, 10h
	call	REPEAT_SWITCH
	cmp	word ptr TIMER_TICKS, 0
	jne	@@36
	mov	cx, 800h
	call	REPEAT_SWITCH
@@36:	cmp	word ptr TIMER_TICKS, 0
	jne	@@37
	mov	al, 0
	jmp	@@38
@@37:	mov	al, 1
@@38:	call	UNHOOK_TIMER
	popf
	call	pressspace2
	pop	cx
	ret
; @@39: AL = 1 if the coprocessor must be saved; it always answers 0
@@39:	push	cx
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@40
	push	dx
	mov	dx, offset m_check_save_npx
	call	print
	pop	dx
@@40:	popf
	mov	al, 0
	pop	cx
	ret

; makes code 9, with the flags its safety tests found, the method REPEAT_SWITCH uses
SELECT_CODE9:	mov	byte ptr METHOD_IN_USE, RM_CODE9
	mov	word ptr FLAGS_IN_USE, 0
	cmp	byte ptr CODE9_MASK_PIC, 1
	jne	@@1
	or	word ptr FLAGS_IN_USE, SF_MASK_PIC
@@1:	cmp	byte ptr CODE9_SAVE_PIC, 1
	jne	@@2
	or	word ptr FLAGS_IN_USE, SF_SAVE_PIC
@@2:	cmp	byte ptr CODE9_SAVE_NPX, 1
	jne	@@3
	or	word ptr FLAGS_IN_USE, SF_SAVE_NPX
@@3:	ret

; the same for code 0Ah
SELECT_CODEA:	mov	byte ptr METHOD_IN_USE, RM_CODEA
	mov	word ptr FLAGS_IN_USE, 0
	cmp	byte ptr CODEA_MASK_PIC, 1
	jne	@@1
	or	word ptr FLAGS_IN_USE, SF_MASK_PIC
@@1:	cmp	byte ptr CODEA_SAVE_PIC, 1
	jne	@@2
	or	word ptr FLAGS_IN_USE, SF_SAVE_PIC
@@2:	cmp	byte ptr CODEA_SAVE_NPX, 1
	jne	@@3
	or	word ptr FLAGS_IN_USE, SF_SAVE_NPX
@@3:	ret

; the same for code 9P
SELECT_CODE9P:	mov	byte ptr METHOD_IN_USE, RM_CODE9P
	mov	word ptr FLAGS_IN_USE, 0
	cmp	byte ptr CODE9P_MASK_PIC, 1
	jne	@@1
	or	word ptr FLAGS_IN_USE, SF_MASK_PIC
@@1:	cmp	byte ptr CODE9P_SAVE_PIC, 1
	jne	@@2
	or	word ptr FLAGS_IN_USE, SF_SAVE_PIC
@@2:	cmp	byte ptr CODE9P_SAVE_NPX, 1
	jne	@@3
	or	word ptr FLAGS_IN_USE, SF_SAVE_NPX
@@3:	ret

; times 32,000 switches by the RTC (INT 1Ah 02h), with a row of dots for progress; AX = seconds
showprogress:	push	bx
	push	cx
	push	dx
	mov	ah, 2			; read the clock: CH hours, CL minutes, DH seconds, in BCD
	int	1Ah
	push	cx
	push	dx
	push	dx
	mov	dx, offset m_progress_dots
	call	print
	pop	dx
	mov	al, CR
	call	putch
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick01
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick02
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick03
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick04
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick05
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick06
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick07
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick08
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick09
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick10
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick11
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick12
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick13
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick14
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick15
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick16
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick17
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick18
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick19
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick20
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick21
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick22
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick23
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick24
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick25
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick26
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick27
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick28
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick29
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick30
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick31
	call	print
	pop	dx
	mov	cx, SWITCHES_A_DOT
	call	REPEAT_SWITCH
	push	dx
	mov	dx, offset m_progress_tick32
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_progress_crlf
	call	print
	pop	dx
	mov	ah, 2			; read the clock: CH hours, CL minutes, DH seconds, in BCD
	int	1Ah
	pop	bx
	pop	ax
	call	BCD_TO_BINARY
	xchg	al, ah
	call	BCD_TO_BINARY
	xchg	ah, al
	xchg	al, bh
	call	BCD_TO_BINARY
	xchg	bh, al
	xchg	al, bl
	call	BCD_TO_BINARY
	xchg	bl, al
	xchg	al, ch
	call	BCD_TO_BINARY
	xchg	ch, al
	xchg	al, cl
	call	BCD_TO_BINARY
	xchg	cl, al
	xchg	al, dh
	call	BCD_TO_BINARY
	xchg	dh, al
	xchg	al, dl
	call	BCD_TO_BINARY
	xchg	dl, al
	cmp	ch, ah
	jbe	@@1
	add	cl, 60
@@1:	mov	bl, bh
	mov	dl, dh
	xor	bh, bh
	xor	dh, dh
@@2:	cmp	cl, al
	jbe	@@3
	add	dx, 60
	dec	cl
	jmp	@@2
@@3:	sub	dx, bx
	mov	ax, dx
	pop	dx
	pop	cx
	pop	bx
	ret

; times each working return method with showprogress (the 386 switch only with -t and no VCPI)
timeswitch:	cmp	byte ptr SWITCH386_WORKS, 1
	je	@@2
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@1
	push	dx
	mov	dx, offset m_timing_switch
	call	print
	pop	dx
@@1:	popf
@@2:	cmp	byte ptr CODE9_WORKS, 1
	jne	@@4
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@3
	push	dx
	mov	dx, offset m_timing_code_9
	call	print
	pop	dx
@@3:	popf
	call	SELECT_CODE9
	call	showprogress
	mov	word ptr CODE9_TIME, ax
@@4:	cmp	byte ptr CODEA_WORKS, 1
	jne	@@6
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@5
	push	dx
	mov	dx, offset m_timing_code_a
	call	print
	pop	dx
@@5:	popf
	call	SELECT_CODEA
	call	showprogress
	mov	word ptr CODEA_TIME, ax
@@6:	cmp	byte ptr CODE9P_WORKS, 1
	jne	@@8
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@7
	push	dx
	mov	dx, offset m_timing_code_9p
	call	print
	pop	dx
@@7:	popf
	call	SELECT_CODE9P
	call	showprogress
	mov	word ptr CODE9P_TIME, ax
@@8:	cmp	byte ptr TOUCHDOWN_WORKS, 1
	jne	@@10
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@9
	push	dx
	mov	dx, offset m_timing_code_touchdown
	call	print
	pop	dx
@@9:	popf
	mov	byte ptr METHOD_IN_USE, RM_TOUCHDOWN
	mov	word ptr FLAGS_IN_USE, 0
	call	showprogress
	mov	word ptr TOUCHDOWN_TIME, ax
@@10:	cmp	byte ptr SWITCH386_WORKS, 1
	jne	@@12
	push	es
	push	di
	mov	di, seg _reporttime
	mov	es, di
	mov	di, offset _reporttime
	cmp	word ptr es:[di], 0
	pop	di
	pop	es
	je	@@12
	call	EMS_PRESENT
	cmp	ah, 0
	je	@@12
	push	dx
	mov	dx, offset m_timing_switch_386
	call	print
	pop	dx
	pushf
	cmp	word ptr cs:_quiet, 0
	jne	@@11
	push	dx
	mov	dx, offset m_timing_386_switch
	call	print
	pop	dx
@@11:	popf
	mov	byte ptr METHOD_IN_USE, RM_386
	mov	word ptr FLAGS_IN_USE, 0
	call	showprogress
	mov	word ptr SWITCH386_TIME, ax
@@12:	clc
	ret

; enters protected mode and returns CX times by the method in use, then disables A20
REPEAT_SWITCH:	push	es
	push	ds
	pusha
@@1:	push	cx
	call	enablea20
	call	protmode
	call	RETURN_TO_REAL
	pop	cx
	loop	@@1
	call	dodisable
	popa
	pop	ds
	pop	es
	ret

; AL = the packed BCD byte AL as binary (low digit + 10 times the high digit)
BCD_TO_BINARY:	push	bx
	push	cx
	xor	cx, cx
	mov	cx, ax
	and	cx, 0Fh
	mov	bl, al
	shr	bx, 3
	and	bx, 1Eh
	add	cx, bx
	shl	bx, 2
	add	cx, bx
	mov	al, cl
	pop	cx
	pop	bx
	ret

; sets SHADOW_ROM if reading ROM_TOGGLE_A and ROM_TOGGLE_B changes ROM_PROBE_WORD: a "touchdown" machine (inferred)
SHADOW_ROM_TEST:	push	es
	push	ax
	push	bx
	pushf
	cli
	mov	ax, ROM_SEG
	mov	es, ax
	mov	bx, word ptr es:[ROM_PROBE_WORD]
	mov	ax, word ptr es:[ROM_TOGGLE_A]
	mov	ax, word ptr es:[ROM_TOGGLE_B]
	mov	ax, word ptr es:[ROM_TOGGLE_A]
	mov	ax, word ptr es:[ROM_TOGGLE_B]
	mov	ax, word ptr es:[ROM_PROBE_WORD]
	cmp	ax, bx
	je	@@1
	mov	byte ptr SHADOW_ROM, 1
	jmp	@@2
@@1:	mov	byte ptr SHADOW_ROM, 0
@@2:	popf
	pop	bx
	pop	ax
	pop	es
	ret

; back to real mode by METHOD_IN_USE, saving or masking the 8259 as FLAGS_IN_USE says
RETURN_TO_REAL:	test	word ptr FLAGS_IN_USE, SF_SAVE_PIC+SF_MASK_PIC
	je	@@1
	call	SAVE_PIC_MASKS
@@1:	test	word ptr FLAGS_IN_USE, SF_MASK_PIC
	je	@@2
	call	MASK_ALL_IRQS
@@2:	mov	al, byte ptr METHOD_IN_USE
	cmp	al, RM_386
	jne	@@3
	call	@@9
	jmp	@@7
@@3:	cmp	al, RM_CODE9
	jne	@@4
	call	RESET_CODE9
	jmp	@@7
@@4:	cmp	al, RM_CODEA
	jne	@@5
	call	RESET_CODEA
	jmp	@@7
@@5:	cmp	al, RM_CODE9P
	jne	@@6
	call	RESET_CODE9P
	jmp	@@7
@@6:	cmp	al, RM_TOUCHDOWN
	jne	@@7
	call	RESET_TOUCHDOWN
	jmp	@@7
@@7:	test	word ptr FLAGS_IN_USE, SF_SAVE_PIC+SF_MASK_PIC
	je	@@8
	call	RESTORE_PIC_MASKS
@@8:	ret
; @@9: the 386 way back: clear PE (and TS, EM) in CR0 (the INC DXs are filler)
@@9:	inc	dx
	.386p
	mov	eax, cr0
	.286p
	and	al, 0F4h		; the low byte of CR0 without PE, MP and TS
	inc	dx
	.386p
	mov	cr0, eax
	.286p
	db	0EAh			; jmp far ptr to the next instruction (clears the prefetch queue)
	dw	$+4, ANALYZE_TEXT

; real mode again: reloads SS, DS and the real-mode IDT
REAL_MODE_RESUME:	mov	ax, ANALYZE_STACK
	mov	ss, ax
	nop
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	lidt	fword ptr REAL_MODE_IDT
	ret

; resets the CPU with CMOS shutdown code 0Ah: the BIOS jumps far through 0040:0067
RESET_CODEA:	pusha
	mov	word ptr SAVED_SP, sp
	mov	ax, SEL_LOW
	mov	es, ax
	mov	ax, ANALYZE_TEXT
	mov	word ptr es:[BDA_RESET_SEG], ax
	mov	word ptr es:[BDA_RESET_OFS], offset CODEA_RESUME
	mov	al, CMOS_SHUTDOWN+NMI_OFF
	out	CMOS_INDEX, al
	jmp	@@1
@@1:	jmp	@@2
@@2:	jmp	@@3
@@3:	mov	al, SHUT_JUMP
	out	CMOS_DATA, al
	jmp	@@4
@@4:	jmp	@@5
@@5:	jmp	@@6
@@6:	mov	bx, offset NULL_IDTR	; through CS, so the IDTR comes from ANALYZE_TEXT:004A, inside
	lidt	fword ptr cs:[bx]	; _analyze: any IDT that cannot take INT 3 makes it shut down
	int	3
@@7:	hlt
	jmp	@@7
; here after the reset, through 0040:0067 (shutdown code 0Ah: a far jump)
CODEA_RESUME:	cli
	cld
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	mov	ax, ANALYZE_STACK
	mov	ss, ax
	mov	sp, word ptr SAVED_SP
	popa
	ret

; resets the CPU with shutdown code 9: the BIOS loads SS:SP from 0040:0067 and pops a frame
RESET_CODE9:	pushf
	push	ANALYZE_TEXT
	push	offset CODE9_RESUME
	pusha
	push	0
	push	0
	mov	ax, SEL_LOW
	mov	es, ax
	mov	ax, ANALYZE_STACK
	mov	word ptr es:[BDA_RESET_SEG], ax
	mov	word ptr es:[BDA_RESET_OFS], sp
	mov	al, CMOS_SHUTDOWN+NMI_OFF
	out	CMOS_INDEX, al
	jmp	@@1
@@1:	jmp	@@2
@@2:	jmp	@@3
@@3:	mov	al, SHUT_IRET
	out	CMOS_DATA, al
	jmp	@@4
@@4:	jmp	@@5
@@5:	jmp	@@6
@@6:	mov	bx, offset NULL_IDTR	; through CS, so the IDTR comes from ANALYZE_TEXT:004A, inside
	lidt	fword ptr cs:[bx]	; _analyze: any IDT that cannot take INT 3 makes it shut down
	int	3
@@7:	hlt
	jmp	@@7
; here after the reset, by the IRET the BIOS does for code 9 (the frame pushed above)
CODE9_RESUME:	cli
	cld
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	ret

; the same as RESET_CODE9 with a frame two words longer ("9P", inferred: for BIOSes that pop more)
RESET_CODE9P:	pushf
	push	ANALYZE_TEXT
	push	offset CODE9P_RESUME
	push	ax
	push	0
	pusha
	push	0
	mov	ax, SEL_LOW
	mov	es, ax
	mov	ax, ANALYZE_STACK
	mov	word ptr es:[BDA_RESET_SEG], ax
	mov	word ptr es:[BDA_RESET_OFS], sp
	mov	al, CMOS_SHUTDOWN+NMI_OFF
	out	CMOS_INDEX, al
	jmp	@@1
@@1:	jmp	@@2
@@2:	jmp	@@3
@@3:	mov	al, SHUT_IRET
	out	CMOS_DATA, al
	jmp	@@4
@@4:	jmp	@@5
@@5:	jmp	@@6
@@6:	mov	bx, offset NULL_IDTR	; through CS, so the IDTR comes from ANALYZE_TEXT:004A, inside
	lidt	fword ptr cs:[bx]	; _analyze: any IDT that cannot take INT 3 makes it shut down
	int	3
@@7:	hlt
	jmp	@@7
; here after the reset, by the pushed IRET frame (code 9 with an extra word)
CODE9P_RESUME:	cli
	cld
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	ret

; the "touchdown" way back: writes a JMP FAR TOUCHDOWN_RESUME at 70000h + the BIOS reset
; entry's offset, flips the ROM mapping with the toggle reads (inferred: so that this RAM
; shows as the ROM), and shuts the CPU down; back in real mode it restores the 6 bytes
RESET_TOUCHDOWN:	cli
	mov	al, CMOS_SHUTDOWN+NMI_OFF
	out	CMOS_INDEX, al
	jmp	@@1
@@1:	jmp	@@2
@@2:	jmp	@@3
@@3:	mov	ax, SEL_ROM
	mov	es, ax
	mov	di, word ptr es:[ROM_RESET_JMP]
	mov	ax, SEL_7000
	mov	es, ax
	mov	ax, word ptr es:[di]
	mov	word ptr SAVED_RESET_JUMP, ax
	mov	ax, word ptr es:[di+2]
	mov	word ptr SAVED_RESET_JUMP_2, ax
	mov	ax, word ptr es:[di+4]
	mov	word ptr SAVED_RESET_JUMP_3, ax
	mov	byte ptr es:[di], 0EAh	; jmp far
	mov	word ptr es:[di+1], offset TOUCHDOWN_RESUME
	mov	ax, ANALYZE_TEXT
	mov	word ptr es:[di+3], ax
	mov	word ptr SAVED_SP, sp
	mov	ax, SEL_ROM
	mov	es, ax
	mov	ax, word ptr es:[ROM_TOGGLE_A]
	mov	ax, word ptr es:[ROM_TOGGLE_B]
	mov	ax, word ptr es:[ROM_TOGGLE_A]
	mov	ax, word ptr es:[ROM_TOGGLE_B]
	mov	word ptr SAVED_SP, sp
	mov	bx, offset NULL_IDTR	; (DS: this one loads the real NULL_IDTR)
	lidt	fword ptr [bx]
	int	3
@@4:	hlt
	jmp	@@4
; here after the reset, through the patched reset jump
TOUCHDOWN_RESUME:	cli
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	mov	ax, ANALYZE_STACK
	mov	ss, ax
	mov	sp, word ptr SAVED_SP
	mov	ax, ROM_SEG
	mov	es, ax
	mov	di, word ptr es:[ROM_RESET_JMP]
	mov	ax, PATCH_SEG
	mov	es, ax
	mov	ax, word ptr SAVED_RESET_JUMP_3
	mov	word ptr es:[di+4], ax
	mov	ax, word ptr SAVED_RESET_JUMP_2
	mov	word ptr es:[di+2], ax
	mov	ax, word ptr SAVED_RESET_JUMP
	mov	word ptr es:[di], ax
	mov	al, CMOS_SHUTDOWN
	out	CMOS_INDEX, al
	jmp	@@5
@@5:	jmp	@@6
@@6:	jmp	@@7
@@7:	ret

; BX = the two 8259 interrupt masks; set8259 puts them back
get8259:	push	ax
	in	al, PIC1_MASKS
	mov	bh, al
	in	al, PIC2_MASKS
	mov	bl, al
	pop	ax
	ret

; sets the master and slave 8259 masks from BH and BL
set8259:	push	ax
	mov	al, bh
	out	PIC1_MASKS, al
	jmp	@@1
@@1:	jmp	@@2
@@2:	jmp	@@3
@@3:	mov	al, bl
	out	PIC2_MASKS, al
	jmp	@@4
@@4:	jmp	@@5
@@5:	jmp	@@6
@@6:	pop	ax
	ret

; saves the 8259 masks in SAVED_PIC_MASKS
SAVE_PIC_MASKS:	push	ax
	push	bx
	call	get8259
	mov	word ptr SAVED_PIC_MASKS, bx
	pop	bx
	pop	ax
	ret

; puts the 8259 masks back as analyze() found them (unused)
RESTORE_ORIGINAL_PIC:	push	bx
	mov	bx, word ptr ORIGINAL_PIC_MASKS
	call	set8259
	pop	bx
	ret

; puts SAVED_PIC_MASKS back
RESTORE_PIC_MASKS:	push	ax
	push	bx
	mov	bx, word ptr SAVED_PIC_MASKS
	call	set8259
	pop	bx
	pop	ax
	ret

; masks every IRQ on both 8259s
MASK_ALL_IRQS:	push	ax
	mov	al, 0FFh
	out	PIC1_MASKS, al
	jmp	@@1
@@1:	jmp	@@2
@@2:	jmp	@@3
@@3:	out	PIC2_MASKS, al
	jmp	@@4
@@4:	jmp	@@5
@@5:	jmp	@@6
@@6:	pop	ax
	ret
; OLD_TIMER_VECTOR, OLD_TIMER_SEGMENT: INT 8 as it was before HOOK_TIMER.
OLD_TIMER_VECTOR	dw	0
OLD_TIMER_SEGMENT	dw	0

; points INT 8 at TIMER_ISR and zeroes TIMER_TICKS
HOOK_TIMER:	push	ax
	push	bx
	push	dx
	push	ds
	push	es
	mov	ah, DOS_GET_VECTOR
	mov	al, 8
	int	21h
	mov	word ptr cs:OLD_TIMER_VECTOR, bx
	mov	bx, es
	mov	word ptr cs:OLD_TIMER_SEGMENT, bx
	mov	word ptr TIMER_TICKS, 0
	mov	ax, ANALYZE_TEXT
	mov	ds, ax
	mov	dx, offset TIMER_ISR
	mov	ah, DOS_SET_VECTOR
	mov	al, 8
	int	21h
	pop	es
	pop	ds
	pop	dx
	pop	bx
	pop	ax
	ret

; puts INT 8 back
UNHOOK_TIMER:	push	ax
	push	dx
	push	ds
	mov	ah, DOS_SET_VECTOR
	mov	al, 8
	lds	dx, dword ptr cs:OLD_TIMER_VECTOR
	int	21h
	pop	ds
	pop	dx
	pop	ax
	ret

; the INT 8 handler while HOOK_TIMER is in force: counts the ticks (up to FFFFh)
TIMER_ISR:	push	ax
	push	ds
	mov	ax, ANALYZE_DATA
	mov	ds, ax
	cmp	word ptr TIMER_TICKS, -1
	je	@@1
	inc	word ptr TIMER_TICKS
@@1:	pop	ds
	pop	ax
	jmp	dword ptr cs:OLD_TIMER_VECTOR

; with a .DB file to write, asks for a comment line, read into _romname
getcomment:	push	si
	push	dx
	push	es
	mov	dx, seg _dbname
	mov	es, dx
	mov	si, offset _dbname
	cmp	word ptr es:[si], 0
	jne	@@1
	cmp	word ptr es:[si+2], 0
	je	@@2
@@1:	push	dx
	mov	dx, offset m_comment_crlf
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_enter_comment
	call	print
	pop	dx
	mov	dx, offset COMMENT_BUF
	mov	ah, DOS_READ_LINE
	int	21h
	push	dx
	mov	dx, offset m_comment_crlf_end
	call	print
	pop	dx
@@2:	pop	es
	pop	dx
	pop	si
	ret

; long bioschecksum(void): a checksum of the BIOS ROM from F000:8000
_bioschecksum:	push	bx
	push	cx
	push	si
	push	di
	push	es
	push	ds
	call	romsum
	mov	ax, bx
	xchg	ax, dx
	pop	ds
	pop	es
	pop	di
	pop	si
	pop	cx
	pop	bx
	retf

; explains that TKERNEL needs no entry under a VCPI server, and makes _romname "  VCPI present "
vcpimsg:	push	es
	push	di
	push	ds
	push	si
	push	cx
	push	dx
	mov	dx, offset m_vcpi_info_crlf
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_vcpi_running_emm
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_vcpi_supports_vcpi
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_vcpi_as_long_as
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_vcpi_no_need
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_vcpi_info_crlf_end
	call	print
	pop	dx
	mov	di, offset _romname
	mov	si, offset VCPI_ROMNAME
	mov	cx, 15
	push	ds
	pop	es
	cld
	rep movsb
	pop	cx
	pop	si
	pop	ds
	pop	di
	pop	es
	ret

; explains that TKERNEL cannot run with an EMS driver without VCPI (the CPU is in virtual-86 mode)
emsmsg:	push	dx
	mov	dx, offset m_ems_running_emm
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_ems_no_vcpi
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_ems_cannot_run
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_ems_while_active
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_ems_must_remove
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_ems_config_sys
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_ems_kernels
	call	print
	pop	dx
	push	dx
	mov	dx, offset m_ems_crlf
	call	print
	pop	dx
	ret

; prints CX in decimal
printnum:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	mov	ax, cx
	mov	cx, 0FFFFh
	push	cx
	mov	cx, 10
@@1:	cmp	ax, cx
	jae	@@2
	add	ax, '0'
	push	ax
	jmp	@@3
@@2:	xor	dx, dx
	div	cx
	add	dx, '0'
	push	dx
	jmp	@@1
@@3:	pop	ax
	cmp	ax, 0FFFFh
	jne	@@4
	jmp	@@5
@@4:	call	putch
	jmp	@@3
@@5:	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; prints CX in hex and a space (unused)
PRINTHEX:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	mov	al, ch
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	@@6
	mov	al, ch
	call	@@6
	mov	al, cl
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	@@6
	mov	al, cl
	call	@@6
	mov	al, ' '
	call	putch
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; @@6: prints the hex digit of AL's low nibble
@@6:	push	cx
	push	ax
	and	al, 0Fh
	cmp	al, 9
	jg	@@7
	add	al, '0'
	jmp	@@8
@@7:	sub	al, 0Ah
	add	al, 'A'
@@8:	call	putch
	pop	ax
	pop	cx
	ret

; prints the character AL (INT 21h 02h)
putch:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	mov	dl, al
	mov	ah, DOS_PUTCHAR
	int	21h
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; prints the $-terminated message at ANALYZE_MSG:DX
print:	push	ds
	push	ax
	mov	ax, ANALYZE_MSG
	mov	ds, ax
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	ds
	ret
; The rest of print's code is debugging output, unused: it writes straight to the screen.
; @@1: CX in hex, through @@6
@@1:	push	ax
	push	cx
	xor	ah, ah
	mov	al, ch
	shr	al, 4
	call	@@3
	call	@@6
	mov	al, ch
	call	@@3
	call	@@6
	mov	al, cl
	shr	al, 4
	call	@@3
	call	@@6
	mov	al, cl
	call	@@3
	call	@@6
	mov	al, ' '
	call	@@6
	pop	cx
	pop	ax
	ret
; @@2: CX in hex, through @@9
@@2:	push	ax
	push	cx
	xor	ah, ah
	mov	al, ch
	shr	al, 4
	call	@@3
	call	@@9
	mov	al, ch
	call	@@3
	call	@@9
	mov	al, cl
	shr	al, 4
	call	@@3
	call	@@9
	mov	al, cl
	call	@@3
	call	@@9
	mov	al, ' '
	call	@@9
	pop	cx
	pop	ax
	ret
; @@3: AL = the hex digit of AL's low nibble
@@3:	and	al, 0Fh
	cmp	al, 9
	jg	@@4
	add	al, '0'
	jmp	@@5
@@4:	add	al, 'A'-10
@@5:	ret
; @@6: the character AL at DEBUG_SEGMENT:DEBUG_CURSOR (a selector: 50h, the unset descriptor
; at base 0, so in protected mode it would write over the interrupt vectors), then a block
; cursor; with AH = 1 it shows CX in hex after it
@@6:	pushf
	push	es
	push	di
	push	bx
	mov	di, word ptr DEBUG_CURSOR
	mov	bx, word ptr DEBUG_LINE
	mov	es, word ptr DEBUG_SEGMENT
	push	ax
	mov	ah, 78h
	mov	word ptr es:[di], ax
	add	di, 2
	cmp	di, bx
	jbe	@@7
	xor	di, di
@@7:	mov	word ptr DEBUG_CURSOR, di
	pop	ax
	cmp	ah, 1
	jne	@@8
	call	@@1
	mov	di, word ptr DEBUG_CURSOR
@@8:	mov	word ptr es:[di], 700h+BLOCK
	pop	bx
	pop	di
	pop	es
	popf
	ret
; @@9: the same in real mode, on the colour screen at B800h (its cursor goes through DS:
; mov [di], 7DBh lacks the ES: override)
@@9:	pushf
	push	es
	push	di
	push	bx
	mov	es, word ptr DEBUG_VIDEO_SEGMENT
	mov	bx, word ptr DEBUG_LINE
	mov	di, word ptr DEBUG_CURSOR
	push	ax
	mov	ah, 7
	mov	word ptr es:[di], ax
	add	di, 2
	cmp	di, bx
	jbe	@@10
	xor	di, di
@@10:	mov	word ptr DEBUG_CURSOR, di
	pop	ax
	cmp	ah, 1
	jne	@@11
	call	@@2
	mov	di, word ptr DEBUG_CURSOR
@@11:	mov	word ptr [di], 700h+BLOCK
	pop	bx
	pop	di
	pop	es
	popf
	ret
ANALYZE_TEXT	ends
	end
