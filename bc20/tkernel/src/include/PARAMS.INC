; The parameter block: what the driver tells the kernel. It starts from the values at PARAM_BLOCK
; (M4), \CONFIG.286 and the command line change it (CONFIG_OPTIONS in M1, STARTUP_CHECKS in M2),
; DRIVER_INIT adds what it finds, and the kernel copies it over its own KD_PARAMS.
PB_MACHINE	equ	2	; the MACHINE_RECORD
; the machine flags, the record's MR_FLAGS: 10h extended memory through XMS, 4 the FM-R's way to
; find its size, 60h no extended memory
PB_SYSTEM_FLAGS	equ	7
PB_KERNEL_IP	equ	13h	; the loaded kernel's entry: offset
PB_KERNEL_CS	equ	15h	; and segment
PB_KERNEL_SEG	equ	17h	; the DOS block that holds the kernel image
PB_KERNEL_PARAS	equ	19h	; the image's size in paragraphs
; with PB_KERNEL_LATER set: the open handle of the file the kernel is bound into
PB_KERNEL_HANDLE	equ	1Bh
PB_KERNEL_POS	equ	1Dh	; with it: the kernel's offset in that file (a dword, BIND_KERNEL_POS)
PB_TSS386_COPY1	equ	21h	; set to COMM_TSS386 by SVC_INIT (its use is not known)
; KD_QUERY_MODE: 1 on a 386: under VCPI, or when SIDT leaves the base's top byte 0 (a 286 stores FFh
; there)
PB_CPU_386	equ	22h
PB_TSS386_COPY2	equ	25h	; the same
PB_TRACE	equ	27h	; the TRACE option (the kernel's KD_OPTION_FLAGS)
PB_EXPWINDOWS	equ	2Ah	; the EXPWINDOWS option (the kernel's KD_EXEC_MODE)
; the IGNOREINTS option: the driver leaves the real mode vectors alone (SERVE_DOS_SET_VECTOR)
PB_IGNOREINTS	equ	2Fh
PB_PSPSWITCH	equ	30h	; the PSPSWITCH option (the kernel's KD_REAL_PSP_MODE)
; the HIGHKERNEL option: the kernel image is moved into the pool; also set when conventional memory
; is wanted (PB_LOW_MEM_KB)
PB_LOAD_HIGH	equ	33h
; the LOADLOW option: the kernel's pool is conventional memory; also set when there is no extended
; memory
PB_CONV_POOL	equ	34h
; when set, LOAD_KERNEL does not load the kernel but leaves PB_KERNEL_HANDLE and PB_KERNEL_POS for
; it to be read later (no option sets it; inferred from LOAD_KERNEL)
PB_KERNEL_LATER	equ	35h
PB_POOL_NEXT	equ	46h	; the linear address of the pool's first free byte
PB_ALLOW_INT68	equ	4Ah	; the PRGALLOWSINT68 option (the kernel's KD_KEEP_INT68_GATES)
PB_VIDEO_KIND	equ	4Dh	; 1 monochrome, 2 colour (INT 11h's video bits), with 4 and 8 added (inferred)
PB_POOL_BASE	equ	57h	; the STARTKILO and STARTMEG options: the pool's linear address
PB_POOL_SIZE	equ	5Bh	; the KILOS and MEGS options: the pool's size in bytes
PB_DEBUG	equ	60h	; the DEBUG option (the kernel's KD_KERNEL_OPTIONS)
PB_LOW_MEM_KB	equ	62h	; the LOWALLOCATE option: the kilobytes of conventional memory wanted
PB_LOW_MEM_LEAVE	equ	64h	; the LOWRESERVE option: the kilobytes left to DOS
PB_LOW_MEM_SEG	equ	66h	; the conventional memory block taken: segment
PB_LOW_MEM_TAKEN	equ	68h	; and size in kilobytes, 0 for none
PB_LDT_SIZE	equ	6Ah	; the LDTSIZE option: descriptors in a task's LDT, at most 1FFFh
PB_DEVICE	equ	6Ch	; the DEVICE option: the driver is linked into DOS's device chain (LINK_DRIVER_DEVICE)
PB_TRACE_SCREEN_SEG	equ	8Bh	; the trace screen's segment: B000h or B800h by PB_VIDEO_KIND
PB_TRACE_SCREEN_HI	equ	8Dh	; B0h or B8h with it (inferred: the segment's high byte)
PB_TRACE_SCREEN_END	equ	8Fh	; the last offset for trace characters, 3FFh or FFFh
PB_QUIET	equ	91h	; the QUIET option (copied to CFG_QUIET)

; CONFIG_OPTION: an entry of CONFIG_OPTIONS.
CONFIG_OPTION	struc
CO_NAME	dw	?	; the option's word
CO_KIND	db	?	; how its value is read (OPT_*)
CO_FIELD	dw	?	; the field it sets (PB_*)
CO_SHOWN	db	?	; nonzero for the options that HELP shows with their values
CONFIG_OPTION	ends
SHOWN	equ	1
OPT_FLAG	equ	1	; yes or no, a byte
OPT_HEX	equ	2	; a hexadecimal word
OPT_DECIMAL	equ	3	; a decimal word
OPT_HEX16	equ	4	; a hexadecimal number times 16, a word (no option has it)
OPT_MEGABYTES	equ	5	; megabytes, kept as a dword in bytes
OPT_KILOBYTES	equ	6	; kilobytes, kept as a dword in bytes
OPT_MACHINE	equ	7	; CHARACTERISTICS: the numbers of a MACHINE_RECORD
OPT_FILE	equ	0Ah	; CONFIG: another file to read
OPT_OBSOLETE	equ	0Bh	; still taken, but ignored with a message
OPT_REMOVE	equ	0Ch	; REMOVE: the resident kernel is removed
OPT_HELP	equ	0Dh	; HELP: the settings are shown
