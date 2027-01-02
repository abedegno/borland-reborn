; BUILTIN.ASM: the names that the linker itself uses and defines.
	include	LINKER.INC
BUILTIN_TEXT	segment para public 'BUILTIN'
	assume	cs:nothing, ds:nothing
BUILTIN_SYMBOLS	label	byte
S_DGROUP	db	6, 'DGROUP'
S_BEGDATA	db	7, 'BEGDATA'
S_ENDCODE	db	7, 'ENDCODE'
S_BSS	db	3, 'BSS'
S_FAR_BSS	db	7, 'FAR_BSS'
S_GHOST	db	9, '__GHOST__'
S_DEBSYM	db	6, 'DEBSYM'
S_DEBTYP	db	6, 'DEBTYP'
S_LIBRARY	db	7, 'LIBRARY'
S_COMDEF	db	8, '_COMDEF_'
S_STACK	db	5, 'STACK'
S_CODE	db	4, 'CODE'
S_OVERLAY_CLASS	db	4, '????'
S_OVYDATA	db	8, '@OVYDATA'
S_STUBSEG	db	7, 'STUBSEG'
S_EXEINFO	db	9, '_EXEINFO_'
S_OVRINFO	db	7, 'OVRINFO'
S_SEGTABLE	db	0Ch, '__SEGTABLE__'
S_SEGTABEND	db	0Dh, '__SEGTABEND__'
S_OVRTRAP	db	0Bh, '__OVRTRAP__'
S_EXENAME	db	0Bh, '__EXENAME__'
S_EXEDATE	db	0Bh, '__EXEDATE__'
S_OVRPREPARE	db	0Ch, '__OvrPrepare'
ifndef	IDE
S_TEXT	db	5, '_TEXT'
S_EDATA	db	6, '_edata'
S_END	db	4, '_end'
endif
S_FIARQQ	db	6, 'FIARQQ'
S_FISRQQ	db	6, 'FISRQQ'
S_FICRQQ	db	6, 'FICRQQ'
S_FIERQQ	db	6, 'FIERQQ'
S_FIDRQQ	db	6, 'FIDRQQ'
S_FIWRQQ	db	6, 'FIWRQQ'
S_FJARQQ	db	6, 'FJARQQ'
S_FJSRQQ	db	6, 'FJSRQQ'
S_FJCRQQ	db	6, 'FJCRQQ'
S_UNDERSCORE_WEP	db	5, '__WEP'
S_WEP	db	3, 'WEP'
PREDEFINED_NAMES	label	byte
	dw	offset S_CODE, CODE_NAME
	db	80h
	dw	offset S_EXEINFO, EXEINFO_NAME
	db	80h
	dw	offset S_OVRINFO, OVRINFO_NAME
	db	80h
	dw	offset S_STUBSEG, STUBSEG_NAME
	db	80h
	dw	offset S_DGROUP, DGROUP_NAME
	db	80h
	dw	offset S_BEGDATA, BEGDATA_NAME
	db	80h
	dw	offset S_ENDCODE, ENDCODE_NAME
	db	80h
	dw	offset S_BSS, BSS_NAME
	db	80h
	dw	offset S_FAR_BSS, FAR_BSS_NAME
	db	80h
	dw	offset S_LIBRARY, LIBRARY_NAME
	db	80h
	dw	offset S_COMDEF, COMDEF_NAME
	db	80h
	dw	offset S_STACK, STACK_NAME
	db	80h
	dw	offset S_GHOST, GHOST_NAME
	db	80h
ifndef	IDE
	dw	offset S_TEXT, TEXT_NAME
	db	80h
endif
	dw	offset S_DEBSYM, DEBSYM_NAME
	db	80h
	dw	offset S_DEBTYP, DEBTYP_NAME
	db	80h
	dw	offset S_OVERLAY_CLASS, OVERLAY_CLASS_NAME
	db	80h
	dw	offset S_OVYDATA, OVYDATA_NAME
	db	80h
	dw	offset S_FIARQQ, FP_NAME_ENTRIES
	db	0
	dw	offset S_FISRQQ, FP_NAME_ENTRIES+2
	db	0
	dw	offset S_FICRQQ, FP_NAME_ENTRIES+4
	db	0
	dw	offset S_FIERQQ, FP_NAME_ENTRIES+6
	db	0
	dw	offset S_FIDRQQ, FP_NAME_ENTRIES+8
	db	0
	dw	offset S_FIWRQQ, FP_NAME_ENTRIES+10
	db	0
	dw	offset S_FJARQQ, FP_NAME_ENTRIES+12
	db	0
	dw	offset S_FJSRQQ, FP_NAME_ENTRIES+14
	db	0
	dw	offset S_FJCRQQ, FP_NAME_ENTRIES+16
	db	0
	dw	offset S_WEP, WEP_NAME
	db	0
	dw	offset S_UNDERSCORE_WEP, UNDERSCORE_WEP_NAME
	db	0
BUILTIN_TEXT	ends
	end
