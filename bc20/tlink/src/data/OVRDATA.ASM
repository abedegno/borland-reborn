; OVRDATA.ASM: the two far data segments of the overlay library's EMS and extended-memory
; support (OVREXMEM.ASM; bcc20 calls them BCC_SEG_46 and BCC_SEG_50 after their places in
; BCC.EXE).  The bytes are TLINK.EXE's.  FAR46 starts with 'VDISK', the name the VDISK
; check of DETECT_EXTENDED_MEMORY looks for, and holds the state of both memories; the
; field names are bcc20's:
;   20h OVR_EMS_FRAME_SEG     the EMS page frame segment
;   22h OVR_EMS_HANDLE        our EMS handle (FFFFh: none)
;   26h OVR_EMS_PAGE_COUNT    free EMS pages found
;   2Ah OVR_EXT_MEMORY_START  extended memory we may use, linear start
;   2Eh OVR_EXT_MEMORY_END    and end
; FAR50 holds the fake VDISK header ('VDISK FAKE') put at 1M when extended memory is
; claimed the VDISK way, and the int 19h hook's data.

ifdef	TC101
; the paragraph after TLINK's tables: nothing is in it, only its address is used, below
PROGRAM_END	segment para public 'BSS'
PROGRAM_END	ends
		extrn	__FAR_RETURN:far
CODE2		segment byte public 'CODE'
		extrn	RH_SELF_CALL_BEFORE_DOS_IO:near
		extrn	RH_EMPTY_FAR_STUB:near	; far, but only its offset is wanted
CODE2		ends
endif

FAR46		segment para public 'FAR_DATA'
		public	BCC_SEG_46
		public	OVR_EMS_FRAME_SEG
		public	OVR_EMS_HANDLE
		public	OVR_EMS_PAGE_COUNT
		public	OVR_EXT_MEMORY_START
		public	OVR_EXT_MEMORY_END
BCC_SEG_46	label	byte
		db	56h,44h,49h,53h,4Bh,0,0,0,0,0,0,0,0,0,0,0
		db	0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
		db	0,0,0FFh,0FFh,0,0,0,0,0,0,0,0,0,0,0,0
		db	0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
		db	0,0,93h,0,0,0,0,0,0,0,93h,0,0,0FFh,0FFh,0
		db	0,0,92h,0,0,0FFh,0FFh,0,0,0,92h,0,0,0,0,0
		db	0,0,93h,0,0,0,0,0,0,0,93h,0,0,0,0,0
ifdef	TC101
; Turbo Link 3.01 has more of the library's data: three times an empty routine of the heap library, then two addresses. What they
; are for is not known: nothing in the program uses them. CPP.EXE of Turbo C++ 1.01 has the same.
		dw	RH_SELF_CALL_BEFORE_DOS_IO,RH_EMPTY_FAR_STUB,RH_EMPTY_FAR_STUB
		dd	__FAR_RETURN
		dw	0Eh,PROGRAM_END
		db	(100h-7Eh) dup (0)
		db	0CDh,3Fh
		db	(140h-102h) dup (0)
else
		db	0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
		db	0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
endif
		org	20h
OVR_EMS_FRAME_SEG	label	word
		org	22h
OVR_EMS_HANDLE		label	word
		org	26h
OVR_EMS_PAGE_COUNT	label	word
		org	2Ah
OVR_EXT_MEMORY_START	label	dword
		org	2Eh
OVR_EXT_MEMORY_END	label	dword
FAR46		ends

FAR50		segment para public 'FAR_DATA'
		public	BCC_SEG_50
BCC_SEG_50	label	byte
		db	0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
		db	0,0,56h,44h,49h,53h,4Bh,20h,46h,41h,4Bh,45h,0,0,0,0
		db	0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
		db	0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,2Eh
		db	0FFh,2Eh,2Fh,0,0,0,0,0,0,0,0,0,0,0,0,0
FAR50		ends
		end
