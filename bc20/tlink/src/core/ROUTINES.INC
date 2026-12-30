; ROUTINES.INC: what the modules of the linker use of each other. "global" is "public" in the module that has the name and "extrn"
; in the others.
;
; In the IDE the linker is an overlay, and each public name of its segment has an entry in the overlay's stub. BC.EXE therefore
; shows which names Borland made public: these 166, also the ones that nothing outside uses. It shows their order too. TASM writes
; the public names of a module in the order of a hash of the name, and TLINK puts the entries in the reverse of that order, module by
; module. The names here give Borland's order (bc20/bc/tools/ideasm.py checks it), so a new name must keep it.
;
; The names themselves are ours, with one exception: the handlers of the object records. The plain names of the records (PUBDEF, SEGDEF),
; with 1 and 2 where both passes have one that differs, are in Borland's order as they stand, so these are very probably the
; original names. Two do not fit: plain COMDEF would come before LCOMDEF, and plain LPUBDEF on the wrong side of FIXUPP1, since
; TASM's own word END has its slot. READ_COMDEF and LPUBDEF_1 are therefore ours.

ifdef	TL3
; Turbo Link 3.01: fewer modules, and which names Borland made public is not known. These are the ones that another module uses.
; TLSTART.ASM
	global	CLOSE_FILE:near, CORE_START:byte, DATA_SEGMENT:word, DOS_CALL:near, DOS_CALL_FULL:near
	global	FAIL_OUT_OF_MEMORY:near, FILE_SIZE:near, LIB_EXTENSION:byte, OPEN_INPUT:near
	global	SHUTDOWN:near
; CMDLINE.ASM
	global	GET_OPTIONS:near
; PASS1.ASM
	global	ADDEXTERN:near, ADD_GROUP_SEGMENT:near, COMENT:near, DEF_PUBLIC:near
	global	EXTDEF:near, FIXUPP1:near, GRPDEF:near, LCOMDEF:near
	global	LEDATA1:near, LEXTDEF:near, LIBRARY_HEADER:near, LIDATA1:near
	global	LINNUM:near, LNAMES:near, LPUBDEF_1:near, MODEND:near
	global	NUMBER_NAME_AND_CLASS:near, PUBDEF:near, READ_COMDEF:near, SEGDEF:near
	global	THEADR:near
; PASS2.ASM
	global	COMENT2:near, COM_BAD_ENTRY:near, FIXUPP2:near, LEDATA2:near
	global	LIDATA2:near, LINNUM2:near, MODEND2:near, THEADR2:near
; EXTDICT.ASM
	global	FIND_EXTENDED_DICTIONARY:near, RELEASE_BUFFER:near
; DEBUGINF.ASM
	global	BUILD_DEBUG_SEGMENTS:near, DEBUG_NAME_LOOKUP:near, SUM_DEBUG_COUNTS:near, WRITE_AT:near
	global	WRITE_DEBUG_TABLES:near
; POOLS.ASM
	global	ALLOC_FROM_POOL:near, FAIL_POOL_FULL:near, INIT_ALL_POOLS:near, POOL_ALLOC_CHAIN:near
	global	SHRINK_ALL_POOLS:near, TRIM_TABLE:near
; LINK.ASM
	global	ADD_SCALED:near, ALLOCATE_SEGMENT:near, COM_IMPOSSIBLE:near, LEAVE_REST_OF_RECORD:near
	global	MODULE_ENTRY_SIZES:byte, NEXT_RECORD:near, PERFORM_LINK:near, PUBLIC_ADDRESS:near
	global	READ_MODULE:near
; SUPPORT.ASM
	global	BEGIN_ERROR:near, BEGIN_WARNING:near, CLOSE_CACHED_FILES:near, CLOSE_LINE:near
	global	CORRUPT_OBJECT:near, DELETE_OUTPUT:near, FIND_EXTERNAL_LINK_ENTRY:near, FIND_OPTION_CHAR:near
	global	FLUSH_OUTPUT_PAGES:near, GET_FRAME:near, GET_NAME_DS:near, GOTO_TABLES_FULL:near
	global	GO_TO_NEXT_LINKED_MODULE:near, IMAGE_PUT_BUFFER:near, IMAGE_WRITE_FAR:near, IS_COM_OUTPUT:near
	global	LOOKUP_COUNTED_NAME:near, LOOK_UP_SYMBOL:near, MAKE_FILE_TABLE:near, PRINT_DECIMAL_PADDED:near
	global	PRINT_LINEAR_ADDRESS:near, PROCESS_FILE_LIST:near, PUT_NAME_PADDED:near, PUT_OTHER_MODULE_NAME:near
	global	READ_MORE_INPUT:near, SEGMENT_CLASS_KIND:near, SET_IMAGE:near, SORT:near
	global	STOP_OVERLAYS:near, STORE_IMAGE:near, SYMBOL_IS_USED:near, TEST_DEBUG_ENTRIES:near
	global	WRITE_NAME_OF_MODULE:near
; TEXTOUT.ASM
	global	BEGIN_CONSOLE_COPY:near, EMIT_CHAR:near, END_CONSOLE:near, END_LINE:near
	global	FATAL_INLINE:near, PRINT_DECIMAL:near, PRINT_PASCAL_STRING:near, PUT_HEX_DIGIT:near
	global	PUT_HEX_PAIR:near, PUT_INLINE:near, PUT_SYMBOL_NAME:near, PUT_ZERO_STRING:near
	global	WRITE_ENTRYS_NAME:near, WRITE_HEXWORD:near, WRITE_OUT_OUTPUT:near, WRITE_PATH_NAME:near
else
; TLSTART.ASM: the entry point and the order of the work
	global	CORE_SIGNATURE:byte, RUN:near, LIB_EXTENSION:byte
ifndef	IDE
	global	CLOSE_FILE:near, CORE_START:byte, DATA_SEGMENT:word, DOS_CALL:near
	global	DOS_CALL_FULL:near, FILE_SIZE:near, OPEN_INPUT:near, FAIL_OUT_OF_MEMORY:near
	global	SHUTDOWN:near
endif
; CMDLINE.ASM: command line, response files, TLINK.CFG (not in the IDE; nothing else is used from outside)
ifndef	IDE
	global	GET_OPTIONS:near
endif
; PASS1.ASM: object records, first pass
	global	THEADR:near, COMENT:near, MODEND:near, MAKE_SYMBOL:near
	global	ADDEXTERN:near, EXTDEF:near, LEXTDEF:near, DEF_PUBLIC:near
	global	PUBDEF:near, LPUBDEF_1:near, LINNUM:near, LNAMES:near
	global	NUMBER_NAME_AND_CLASS:near, SEGDEF:near, ADD_GROUP_SEGMENT:near, GRPDEF:near
	global	FIXUPP1:near, LEDATA1:near, LIDATA1:near, LIBRARY_HEADER:near
	global	READ_COMDEF:near, LCOMDEF:near
; PASS2.ASM: object records, second pass
	global	THEADR2:near, COMENT2:near, MODEND2:near, LINNUM2:near
	global	WRITE_RELOCATION:near, FIXUPP2:near, LEDATA2:near, LIDATA2:near
ifndef	IDE
	global	COM_BAD_ENTRY:near
endif
; EXTDICT.ASM: libraries' extended dictionaries (not in the IDE)
ifndef	IDE
	global	FIND_EXTENDED_DICTIONARY:near, RELEASE_BUFFER:near
endif
; DEBUGINF.ASM: debug information of the program
	global	SUM_DEBUG_COUNTS:near, BUILD_DEBUG_SEGMENTS:near, WRITE_AT:near, DEBUG_NAME_LOOKUP:near
	global	WRITE_DEBUG_TABLES:near
; POOLS.ASM: the pools of the tables
	global	FAIL_POOL_FULL:near, ALLOC_FROM_POOL:near, POOL_ALLOC_CHAIN:near, DATA_REPORT:near
	global	SET_UP_POOL:near, INIT_ALL_POOLS:near, INIT_FOUR_POOLS:near, CLEAR_LIST_POOLS:near
	global	FREE_FOUR_POOLS:near, TRIM_TABLE:near, SHRINK_ALL_POOLS:near
; LINK.ASM: the link: layout, header, map
	global	MODULE_ENTRY_SIZES:byte, READ_MODULE:near, LEAVE_REST_OF_RECORD:near, NEXT_RECORD:near
	global	ALLOCATE_SEGMENT:near, ADD_SCALED:near, GET_VALUE_OF_NAME:near, FINISH_DEBUG_HEADER:near
	global	WARN_STACK_MISSING:near, PUBLIC_ADDRESS:near, PERFORM_LINK:near
; SUPPORT.ASM: image, files, names, sorting
	global	END_FAILED:near, READ_MORE_INPUT:near, CORRUPT_OBJECT:near, FLUSH_OUTPUT_PAGES:near
	global	HEAP_PAGE_CALLBACK:near, SET_IMAGE:near, IMAGE_PUT_BUFFER:near, IMAGE_WRITE_FAR:near
	global	STORE_IMAGE:near, STOP_OVERLAYS:near, TEST_DEBUG_ENTRIES:near, PROCESS_FILE_LIST:near
	global	TOUCH_HEAP_BLOCK:near, GO_TO_NEXT_LINKED_MODULE:near, WRITE_NAME_OF_MODULE:near, PUT_OTHER_MODULE_NAME:near
	global	CLOSE_LINE:near, GET_NAME_DS:near, LOOKUP_COUNTED_NAME:near, GOTO_TABLES_FULL:near
	global	LOOK_UP_SYMBOL:near, SORT:near, UPDATE_STATUS:near, PRINT_DECIMAL_PADDED:near
	global	PRINT_LINEAR_ADDRESS:near, PUT_NAME_PADDED:near, DELETE_OUTPUT:near, FIND_EXTERNAL_LINK_ENTRY:near
	global	GET_FRAME:near, SYMBOL_IS_USED:near, CLOSE_CACHED_FILES:near, MAKE_FILE_TABLE:near
	global	ALLOC_NEAR_BYTES:near, FIND_OPTION_CHAR:near, SEGMENT_CLASS_KIND:near, PASCAL_TO_ASCIZ:near
	global	LINKER_FAULT:near, SET_OUTPUT_EXT:near, LOOK_UP_ENV_STRING:near, SCAN_PATHS:near
	global	LOCATE_FILE:near, CHECK_ALIGN:near, STORE_IMAGE_SIZE:near
ifndef	IDE
	global	FIND_PROGRAM_PATH:near, IS_COM_OUTPUT:near
endif
; TEXTOUT.ASM: text for the map and the console
	global	WRITE_OUT_OUTPUT:near, EMIT_CHAR:near, PUT_HEX_DIGIT:near, BYTE_IN_HEX:near
	global	PUT_HEX_PAIR:near, WRITE_HEXWORD:near, END_LINE:near
ifdef	TC101
FOUR_HEX_DIGITS	equ	<WRITE_HEXWORD>		; one function in 3.01
else
	global	FOUR_HEX_DIGITS:near
endif
	global	PRINT_PASCAL_STRING:near, PUT_ZERO_STRING:near, PUT_INLINE:near, UNMANGLE_NAME:near
	global	PUT_SYMBOL_NAME:near, WRITE_ENTRYS_NAME:near, PRINT_DECIMAL:near, PUT_DECIMAL_WORD_FLUSH:near
	global	WRITE_PATH_NAME:near, BEGIN_CONSOLE_COPY:near, END_CONSOLE:near, DISPLAY_MESSAGE:near
	global	TAKE_NAME:near, WRITE_FAR_STRING:near
ifdef	IDE3
	global	FATAL_INLINE:near, BEGIN_ERROR:near, BEGIN_WARNING:near
endif
; NEWEXE.ASM: new executables
	global	COMENT_A0:near, NE_FLOAT_OSFIXUP:near, NE_ADD_RELOCATION:near, COLLECT_MODULE_TABLE:near
	global	FETCH_STUB_EXE:near, BUILD_NE_HEADER:near, WRITE_NE_TABLES:near, NE_COUNT_IMPORT_RELOCS:near
; DEFFILE.ASM: module definition file, exports, imports
	global	CREATE_RESIDENT_TABLE:near, BUILD_ENTRY_TABLE:near, MAKE_NONRESIDENT_NAMES:near, WRITE_RESIDENT_NAMES:near
	global	WRITE_NONRESIDENT_NAMES:near, PUT_ENTRY_TABLE:near, READ_HEAP_STACK:near, SET_ATTRIBUTES:near
	global	ASSIGN_ENTRY_ORDINALS:near, LOOK_UP_ENTRY_NUMBER:near, PROCESS_DEF_IMPORTS:near, NEW_IMPORT:near
	global	FIND_EXETYPE_OS:near, NEW_EXPORT:near, TAKE_DEFINITION_FILE:near, RESOLVE_EXPORT_SYMBOLS:near
; REPORT.ASM: messages
	global	FORMAT_TEXT:near, FATAL:near, ERROR:near, WARNING:near
; LASTERR.ASM: the last error
	global	LASTLINKERERROR:near
; IDEHOST.ASM: the files and the memory of the IDE
ifdef	IDE
	global	FAIL_OUT_OF_MEMORY:near, INT_21:near, MAKE_FILE:near, OPEN_INPUT:near
	global	SEEK_FILE:near, DOS_CALL:near, FILE_WRITE:near, FINISH_LINK:near
	global	GET_OPTIONS:near, BREAKLINK:near, NOMEMORYINLINKER:near, STARTLINKER:near
DOS_CALL	equ	<READ_DATA>	; int 21h with AH=3Fh, for the code that all the programs have
endif
endif
