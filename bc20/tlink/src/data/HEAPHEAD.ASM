; HEAPHEAD.ASM: the first 4 bytes of DGROUP, linked before every other DGROUP data.
; ACTIVE_HEAP names offset 0: the heap code reaches the fields of the current bank's
; control block as ACTIVE_HEAP.field with DS set to that bank's descriptor segment, so
; the name has to stand for offset 0 of a segment.  The 4 zero bytes themselves are
; TLINK.EXE's.  Through DGROUP the first word has a use of its own: STARTUP stores the
; environment segment (PSP:2Ch) there, and FIND_PROGRAM_PATH and FETCH_STUB_EXE's PATH=
; search read it back (DGROUP_ENV_SEGMENT in core/TABLES.INC).

DGROUP		group	_DATA
_DATA		segment word public 'DATA'
		public	ACTIVE_HEAP
ACTIVE_HEAP	label	byte
ifndef	TC101	; TLINK 3.01 does not keep the environment segment here
		dd	0
endif
_DATA		ends
		end
