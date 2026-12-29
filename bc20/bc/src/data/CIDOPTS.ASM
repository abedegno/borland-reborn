; /* target: seg384 */
; /* place: _DATA DS:66FB */
; /* opts: /mu */
; the variables of the options -P to -W and the tables of all options, as the IDE has them (see bcc/src/driver/OPTIONS.C).
; Not in the IDE: -c -e -E -I -L -l -M -Q of the program BCC, and the second variable of -Y and -W.
; @code: the offset of a near function in the segment of OPTIONS.C
DGROUP	group	_DATA
_DATA	segment byte public 'DATA'
	public	IDE_DEFINES
	public	LINK_OUTPUT_NAME
	public	OPTION_FLAGS
	public	VTABLE_MODE
	public	OPTION_ENUMS_AS_INT
	public	PCH_OPTION_MODE
	public	PCH_FILE_NAME
	public	IDE_EXTRA_OPTIONS
	public	INOVERLAY
	public	OPTION_EXPAND_INLINES
	public	OPTION_WINDOWS_MODE
	public	MEMORY_LIMIT_GIVEN
	public	OPTION_FLAG
	public	OPTION_COMDEFS
	public	OPTION_SS_EQUALS_DS
	public	OPTION_AUTO_FAR_DATA
	public	FAR_DATA_THRESHOLD
	public	COMMAND_OPTION_TABLE
	extrn	BCC_PACK_FLAG:byte
	extrn	BSS_CLASS_OPTION:byte
	extrn	BSS_GROUP_OPTION:byte
	extrn	BSS_NAME_OPTION:byte
	extrn	CODE_CLASS_OPTION:byte
	extrn	CODE_GROUP_OPTION:byte
	extrn	CODE_NAME_OPTION:byte
	extrn	DATA_CLASS_OPTION:byte
	extrn	DATA_GROUP_OPTION:byte
	extrn	DATA_NAME_OPTION:byte
	extrn	FAR_CLASS_OPTION:byte
	extrn	FAR_GROUP_OPTION:byte
	extrn	FAR_NAME_OPTION:byte
	extrn	COMMENT_NESTED:byte
	extrn	COMPILER_MODE:byte
	extrn	DEFINESTEXT:byte
	extrn	HUGE_PTR_AHSHIFT_MODE:byte
	extrn	LANGUAGE_MODE:byte
	extrn	NAME_LIMIT:byte
	extrn	OPTIMIZE_ENABLED:byte
	extrn	OPTION_CALLING_CONVENTION:byte
	extrn	OPTION_COMPILE_VIA_ASM:byte
	extrn	OPTION_DS_NOT_SS:byte
	extrn	OPTION_ERROR_LIMIT:byte
	extrn	OPTION_FAST_FLOAT:byte
	extrn	OPTION_FLOAT_MODE:byte
	extrn	OPTION_LINE_NUMBERS:byte
	extrn	OPTION_MEMORY_MODEL:byte
	extrn	OPTION_MERGE_STRINGS:byte
	extrn	OPTION_NO_AUTODEPEND:byte
	extrn	OPTION_OBJECT_NAME:byte
	extrn	OPTION_OPTIMIZE_SPEED:byte
	extrn	OPTION_OUTPUT_DIR:byte
	extrn	OPTION_OVERLAY_CODE:byte
	extrn	OPTION_REGISTER_VARS:byte
	extrn	OPTION_SOURCE_DEBUG:byte
	extrn	OPTION_STACK_CHECK:byte
	extrn	OPTION_STANDARD_FRAME:byte
	extrn	OPTION_SUPPRESS_RELOADS:byte
	extrn	OPTION_TARGET_CPU:byte
	extrn	OPTION_UNDERSCORES:byte
	extrn	OPTION_WARNING_LIMIT:byte
	extrn	UNSIGNED_CHAR:byte

IDE_DEFINES	label	byte
	dw	offset DGROUP:DEFINESTEXT,DGROUP		; far pointer: the text of the "Defines" box
LINK_OUTPUT_NAME	label	byte
	dd	0
OPTION_FLAGS	label	byte
	db	0		; -P: the source is C++ whatever its extension
VTABLE_MODE	label	byte
	db	3		; -V
OPTION_ENUMS_AS_INT	label	byte
	db	1		; -b
PCH_OPTION_MODE	label	byte
	db	0		; -H
PCH_FILE_NAME	label	byte
	dd	0		; -H=name
IDE_EXTRA_OPTIONS	label	byte
	dd	0		; far pointer: options of the project's file; BCC has EMS_PAGE_LIMIT here
INOVERLAY	label	byte
	db	0		; -Yo; OPTION_LINK_OVERLAY in BCC
OPTION_EXPAND_INLINES	label	byte
	db	0		; -vi; 1 in BCC
OPTION_WINDOWS_MODE	label	byte
	db	0		; -W
MEMORY_LIMIT_GIVEN	label	byte
	db	1
OPTION_FLAG	label	byte
	db	0		; -Vf
OPTION_COMDEFS	label	byte
	db	0		; -Fc
OPTION_SS_EQUALS_DS	label	byte
	db	0		; -Fs
OPTION_AUTO_FAR_DATA	label	byte
	db	0		; -Ff
FAR_DATA_THRESHOLD	label	byte
	dw	7FFFh		; -Ff=n

; the first letters: letter, level, function, variable, value. A letter 0 fits when the argument is at its end; a line of zeros ends a table
COMMAND_OPTION_TABLE	label	byte
	db	'A',2
	dw	07B1h,offset DGROUP:OPTIONS_A,0	; @code HANDLE_SUBTABLE_OPTION
	db	'f',2
	dw	07B1h,offset DGROUP:OPTIONS_FLOAT,0	; @code HANDLE_SUBTABLE_OPTION
	db	'm',1
	dw	07B1h,offset DGROUP:OPTIONS_M,0	; @code HANDLE_SUBTABLE_OPTION
	db	'r',2
	dw	07B1h,offset DGROUP:OPTIONS_R,0	; @code HANDLE_SUBTABLE_OPTION
	db	'z',2
	dw	07B1h,offset DGROUP:OPTIONS_Z,0	; @code HANDLE_SUBTABLE_OPTION
	db	'1',2
	dw	05CEh,offset DGROUP:OPTION_TARGET_CPU,0	; @code HANDLE_FLAG_OPTION
	db	'2',2
	dw	07CDh,offset DGROUP:OPTION_TARGET_CPU,2	; @code SET_OPTION_VALUE
	db	'C',2
	dw	05CEh,offset DGROUP:COMMENT_NESTED,0	; @code HANDLE_FLAG_OPTION
	db	'G',2
	dw	05CEh,offset DGROUP:OPTION_OPTIMIZE_SPEED,0	; @code HANDLE_FLAG_OPTION
	db	'K',2
	dw	05CEh,offset DGROUP:UNSIGNED_CHAR,0	; @code HANDLE_FLAG_OPTION
	db	'N',2
	dw	05CEh,offset DGROUP:OPTION_STACK_CHECK,0	; @code HANDLE_FLAG_OPTION
	db	'O',2
	dw	07B1h,offset DGROUP:OPTIONS_O,0	; @code HANDLE_SUBTABLE_OPTION
	db	'Z',2
	dw	05CEh,offset DGROUP:OPTION_SUPPRESS_RELOADS,0	; @code HANDLE_FLAG_OPTION
	db	'a',2
	dw	05CEh,offset DGROUP:BCC_PACK_FLAG,0	; @code HANDLE_FLAG_OPTION
	db	'b',2
	dw	05CEh,offset DGROUP:OPTION_ENUMS_AS_INT,0	; @code HANDLE_FLAG_OPTION
	db	'd',2
	dw	05CEh,offset DGROUP:OPTION_MERGE_STRINGS,0	; @code HANDLE_FLAG_OPTION
	db	'k',2
	dw	05CEh,offset DGROUP:OPTION_STANDARD_FRAME,0	; @code HANDLE_FLAG_OPTION
	db	'p',2
	dw	07B1h,offset DGROUP:OPTIONS_P,0	; @code HANDLE_SUBTABLE_OPTION
	db	'u',1
	dw	05CEh,offset DGROUP:OPTION_UNDERSCORES,0	; @code HANDLE_FLAG_OPTION
	db	'v',2
	dw	07B1h,offset DGROUP:OPTIONS_V,0	; @code HANDLE_SUBTABLE_OPTION
	db	'y',2
	dw	05CEh,offset DGROUP:OPTION_LINE_NUMBERS,0	; @code HANDLE_FLAG_OPTION
	db	'n',1
	dw	07F6h,offset DGROUP:OPTION_OUTPUT_DIR,0	; @code SET_STRING_OPTION
	db	'o',1
	dw	07F6h,offset DGROUP:OPTION_OBJECT_NAME,0	; @code SET_STRING_OPTION
	db	'g',2
	dw	0845h,offset DGROUP:OPTION_WARNING_LIMIT,255	; @code SET_BYTE_NUMBER_OPTION
	db	'i',1
	dw	0845h,offset DGROUP:NAME_LIMIT,32	; @code SET_BYTE_NUMBER_OPTION
	db	'j',2
	dw	0845h,offset DGROUP:OPTION_ERROR_LIMIT,255	; @code SET_BYTE_NUMBER_OPTION
	db	'w',2
	dw	0689h,0,0	; @code HANDLE_WARNING_OPTION
	db	'Y',1
	dw	07CDh,offset DGROUP:OPTION_WINDOWS_MODE,0	; @code SET_OPTION_VALUE
	db	'Y',1
	dw	07B1h,offset DGROUP:OPTIONS_Y,0	; @code HANDLE_SUBTABLE_OPTION
	db	'B',0
	dw	05CEh,offset DGROUP:OPTION_COMPILE_VIA_ASM,0	; @code HANDLE_FLAG_OPTION
	db	'S',0
	dw	05CEh,offset DGROUP:COMPILER_MODE,0	; @code HANDLE_FLAG_OPTION
	db	'T',0
	dw	08F5h,0,0	; @code ADD_NAME_LIST_OPTION
	db	'D',1
	dw	099Fh,0,0	; @code DEFINE_MACROS_OPTION
	db	'U',1
	dw	0AA2h,0,0	; @code UNDEFINE_MACRO_OPTION
	db	'h',2
	dw	05CEh,offset DGROUP:HUGE_PTR_AHSHIFT_MODE,0	; @code HANDLE_FLAG_OPTION
	db	'P',0
	dw	05CEh,offset DGROUP:OPTION_FLAGS,0	; @code HANDLE_FLAG_OPTION
	db	'X',0
	dw	05CEh,offset DGROUP:OPTION_NO_AUTODEPEND,0	; @code HANDLE_FLAG_OPTION
	db	'V',0
	dw	07B1h,offset DGROUP:OPTIONS_VTABLE,0	; @code HANDLE_SUBTABLE_OPTION
	db	'H',0
	dw	07B1h,offset DGROUP:OPTIONS_H,0	; @code HANDLE_SUBTABLE_OPTION
	db	'W',1
	dw	07CDh,offset DGROUP:OPTION_OVERLAY_CODE,0	; @code SET_OPTION_VALUE
	db	'W',1
	dw	07B1h,offset DGROUP:OPTIONS_W,0	; @code HANDLE_SUBTABLE_OPTION
	db	'F',0
	dw	07B1h,offset DGROUP:OPTIONS_F,0	; @code HANDLE_SUBTABLE_OPTION
	db	8 dup (0)

OPTIONS_FF	label	byte		; -Ff
	db	'-',0
	dw	07CDh,offset DGROUP:OPTION_AUTO_FAR_DATA,0	; @code SET_OPTION_VALUE
	db	0,0
	dw	07CDh,offset DGROUP:OPTION_AUTO_FAR_DATA,1	; @code SET_OPTION_VALUE
	db	'=',0
	dw	089Dh,offset DGROUP:FAR_DATA_THRESHOLD,0FFFFh	; @code SET_INT_NUMBER_OPTION
	db	8 dup (0)

OPTIONS_FM	label	byte		; -Fm
	db	'-',0
	dw	07CDh,offset DGROUP:OPTION_COMDEFS,0	; @code SET_OPTION_VALUE
	db	'-',0
	dw	07CDh,offset DGROUP:OPTION_SS_EQUALS_DS,0	; @code SET_OPTION_VALUE
	db	'-',0
	dw	07CDh,offset DGROUP:OPTION_AUTO_FAR_DATA,0	; @code SET_OPTION_VALUE
	db	0,0
	dw	07CDh,offset DGROUP:OPTION_COMDEFS,1	; @code SET_OPTION_VALUE
	db	0,0
	dw	07CDh,offset DGROUP:OPTION_SS_EQUALS_DS,1	; @code SET_OPTION_VALUE
	db	0,0
	dw	07CDh,offset DGROUP:OPTION_AUTO_FAR_DATA,1	; @code SET_OPTION_VALUE
	db	8 dup (0)

OPTIONS_F	label	byte		; -F
	db	'c',0
	dw	05CEh,offset DGROUP:OPTION_COMDEFS,0	; @code HANDLE_FLAG_OPTION
	db	's',0
	dw	05CEh,offset DGROUP:OPTION_SS_EQUALS_DS,0	; @code HANDLE_FLAG_OPTION
	db	'f',0
	dw	07CDh,offset DGROUP:OPTION_AUTO_FAR_DATA,1	; @code SET_OPTION_VALUE
	db	'f',0
	dw	07B1h,offset DGROUP:OPTIONS_FF,0	; @code HANDLE_SUBTABLE_OPTION
	db	'm',0
	dw	07B1h,offset DGROUP:OPTIONS_FM,0	; @code HANDLE_SUBTABLE_OPTION
	db	8 dup (0)

OPTIONS_WD	label	byte		; -WD
	db	0,2
	dw	07CDh,offset DGROUP:OPTION_WINDOWS_MODE,2	; @code SET_OPTION_VALUE
	db	'E',2
	dw	07CDh,offset DGROUP:OPTION_WINDOWS_MODE,5	; @code SET_OPTION_VALUE
	db	8 dup (0)

OPTIONS_WE	label	byte		; -WE
	db	0,2
	dw	07CDh,offset DGROUP:OPTION_WINDOWS_MODE,3	; @code SET_OPTION_VALUE
	db	'D',2
	dw	07CDh,offset DGROUP:OPTION_WINDOWS_MODE,5	; @code SET_OPTION_VALUE
	db	8 dup (0)

OPTIONS_W	label	byte		; -W
	db	0,2
	dw	07CDh,offset DGROUP:OPTION_WINDOWS_MODE,1	; @code SET_OPTION_VALUE
	db	'-',2
	dw	07CDh,offset DGROUP:OPTION_WINDOWS_MODE,0	; @code SET_OPTION_VALUE
	db	'S',2
	dw	07CDh,offset DGROUP:OPTION_WINDOWS_MODE,4	; @code SET_OPTION_VALUE
	db	'D',2
	dw	07B1h,offset DGROUP:OPTIONS_WD,0	; @code HANDLE_SUBTABLE_OPTION
	db	'E',2
	dw	07B1h,offset DGROUP:OPTIONS_WE,0	; @code HANDLE_SUBTABLE_OPTION
	db	8 dup (0)

OPTIONS_P	label	byte		; -p
	db	0,2
	dw	07CDh,offset DGROUP:OPTION_CALLING_CONVENTION,1	; @code SET_OPTION_VALUE
	db	'-',2
	dw	07CDh,offset DGROUP:OPTION_CALLING_CONVENTION,0	; @code SET_OPTION_VALUE
	db	8 dup (0)

OPTIONS_Y	label	byte		; -Y
	db	0,1
	dw	07CDh,offset DGROUP:OPTION_OVERLAY_CODE,1	; @code SET_OPTION_VALUE
	db	'-',1
	dw	07CDh,offset DGROUP:OPTION_OVERLAY_CODE,0	; @code SET_OPTION_VALUE
	db	'f',1
	dw	07CDh,offset DGROUP:OPTION_OVERLAY_CODE,1	; @code SET_OPTION_VALUE
	db	'n',1
	dw	07CDh,offset DGROUP:OPTION_OVERLAY_CODE,2	; @code SET_OPTION_VALUE
	db	'o',1
	dw	05CEh,offset DGROUP:INOVERLAY,0	; @code HANDLE_FLAG_OPTION
	db	8 dup (0)

OPTIONS_A	label	byte		; -A
	db	0,2
	dw	07CDh,offset DGROUP:LANGUAGE_MODE,1	; @code SET_OPTION_VALUE
	db	'+',2
	dw	07CDh,offset DGROUP:LANGUAGE_MODE,1	; @code SET_OPTION_VALUE
	db	'K',2
	dw	07CDh,offset DGROUP:LANGUAGE_MODE,3	; @code SET_OPTION_VALUE
	db	'T',2
	dw	07CDh,offset DGROUP:LANGUAGE_MODE,0	; @code SET_OPTION_VALUE
	db	'U',2
	dw	07CDh,offset DGROUP:LANGUAGE_MODE,2	; @code SET_OPTION_VALUE
	db	'-',2
	dw	07CDh,offset DGROUP:LANGUAGE_MODE,0	; @code SET_OPTION_VALUE
	db	'.',2
	dw	0780h,offset DGROUP:LANGUAGE_MODE,0	; @code RESTORE_OPTION_DEFAULT
	db	8 dup (0)

OPTIONS_FLOAT	label	byte		; -f
	db	0,1
	dw	07CDh,offset DGROUP:OPTION_FLOAT_MODE,1	; @code SET_OPTION_VALUE
	db	'+',1
	dw	07CDh,offset DGROUP:OPTION_FLOAT_MODE,1	; @code SET_OPTION_VALUE
	db	'2',1
	dw	07CDh,offset DGROUP:OPTION_FLOAT_MODE,3	; @code SET_OPTION_VALUE
	db	'8',1
	dw	07CDh,offset DGROUP:OPTION_FLOAT_MODE,2	; @code SET_OPTION_VALUE
	db	'-',1
	dw	07CDh,offset DGROUP:OPTION_FLOAT_MODE,0	; @code SET_OPTION_VALUE
	db	'.',1
	dw	0780h,offset DGROUP:OPTION_FLOAT_MODE,0	; @code RESTORE_OPTION_DEFAULT
	db	'f',2
	dw	05CEh,offset DGROUP:OPTION_FAST_FLOAT,0	; @code HANDLE_FLAG_OPTION
	db	8 dup (0)

OPTIONS_O	label	byte		; -O
	db	0,2
	dw	07CDh,offset DGROUP:OPTIMIZE_ENABLED,1	; @code SET_OPTION_VALUE
	db	'0',2
	dw	07CDh,offset DGROUP:OPTIMIZE_ENABLED,0	; @code SET_OPTION_VALUE
	db	'1',2
	dw	07CDh,offset DGROUP:OPTIMIZE_ENABLED,1	; @code SET_OPTION_VALUE
	db	'2',2
	dw	07CDh,offset DGROUP:OPTIMIZE_ENABLED,2	; @code SET_OPTION_VALUE
	db	'-',2
	dw	07CDh,offset DGROUP:OPTIMIZE_ENABLED,0	; @code SET_OPTION_VALUE
	db	'.',2
	dw	0780h,offset DGROUP:OPTIMIZE_ENABLED,0	; @code RESTORE_OPTION_DEFAULT
	db	8 dup (0)

OPTIONS_M	label	byte		; -m
	db	'c',1
	dw	07CDh,offset DGROUP:OPTION_MEMORY_MODEL,3	; @code SET_OPTION_VALUE
	db	'h',1
	dw	07CDh,offset DGROUP:OPTION_MEMORY_MODEL,5	; @code SET_OPTION_VALUE
	db	'l',1
	dw	07CDh,offset DGROUP:OPTION_MEMORY_MODEL,4	; @code SET_OPTION_VALUE
	db	'm',1
	dw	07CDh,offset DGROUP:OPTION_MEMORY_MODEL,2	; @code SET_OPTION_VALUE
	db	's',1
	dw	07CDh,offset DGROUP:OPTION_MEMORY_MODEL,1	; @code SET_OPTION_VALUE
	db	't',1
	dw	07CDh,offset DGROUP:OPTION_MEMORY_MODEL,0	; @code SET_OPTION_VALUE
	db	'm',1
	dw	07B1h,offset DGROUP:OPTIONS_MODEL_SS,0	; @code HANDLE_SUBTABLE_OPTION
	db	's',1
	dw	07B1h,offset DGROUP:OPTIONS_MODEL_SS,0	; @code HANDLE_SUBTABLE_OPTION
	db	't',1
	dw	07B1h,offset DGROUP:OPTIONS_MODEL_SS,0	; @code HANDLE_SUBTABLE_OPTION
	db	8 dup (0)

OPTIONS_MODEL_SS	label	byte		; -mm, -ms and -mt: behind the letter
	db	0,1
	dw	07E8h,0,0	; @code IGNORE_OPTION
	db	'!',1
	dw	05CEh,offset DGROUP:OPTION_DS_NOT_SS,0	; @code HANDLE_FLAG_OPTION
	db	8 dup (0)

OPTIONS_R	label	byte		; -r
	db	'd',2
	dw	07CDh,offset DGROUP:OPTION_REGISTER_VARS,2	; @code SET_OPTION_VALUE
	db	'-',2
	dw	07CDh,offset DGROUP:OPTION_REGISTER_VARS,0	; @code SET_OPTION_VALUE
	db	'+',2
	dw	07CDh,offset DGROUP:OPTION_REGISTER_VARS,1	; @code SET_OPTION_VALUE
	db	0,2
	dw	07CDh,offset DGROUP:OPTION_REGISTER_VARS,1	; @code SET_OPTION_VALUE
	db	'.',2
	dw	0780h,offset DGROUP:OPTION_REGISTER_VARS,0	; @code RESTORE_OPTION_DEFAULT
	db	8 dup (0)

OPTIONS_Z	label	byte		; -z
	db	'D',1
	dw	07F6h,offset DGROUP:BSS_NAME_OPTION,0	; @code SET_STRING_OPTION
	db	'G',1
	dw	07F6h,offset DGROUP:BSS_GROUP_OPTION,0	; @code SET_STRING_OPTION
	db	'B',1
	dw	07F6h,offset DGROUP:BSS_CLASS_OPTION,0	; @code SET_STRING_OPTION
	db	'C',1
	dw	07F6h,offset DGROUP:CODE_NAME_OPTION,0	; @code SET_STRING_OPTION
	db	'P',1
	dw	07F6h,offset DGROUP:CODE_GROUP_OPTION,0	; @code SET_STRING_OPTION
	db	'A',1
	dw	07F6h,offset DGROUP:CODE_CLASS_OPTION,0	; @code SET_STRING_OPTION
	db	'R',1
	dw	07F6h,offset DGROUP:DATA_NAME_OPTION,0	; @code SET_STRING_OPTION
	db	'S',1
	dw	07F6h,offset DGROUP:DATA_GROUP_OPTION,0	; @code SET_STRING_OPTION
	db	'T',1
	dw	07F6h,offset DGROUP:DATA_CLASS_OPTION,0	; @code SET_STRING_OPTION
	db	'E',2
	dw	07F6h,offset DGROUP:FAR_NAME_OPTION,0	; @code SET_STRING_OPTION
	db	'H',2
	dw	07F6h,offset DGROUP:FAR_GROUP_OPTION,0	; @code SET_STRING_OPTION
	db	'F',2
	dw	07F6h,offset DGROUP:FAR_CLASS_OPTION,0	; @code SET_STRING_OPTION
	db	8 dup (0)

OPTIONS_VTABLE	label	byte		; -V
	db	0,0
	dw	07CDh,offset DGROUP:VTABLE_MODE,3	; @code SET_OPTION_VALUE
	db	'0',0
	dw	07CDh,offset DGROUP:VTABLE_MODE,1	; @code SET_OPTION_VALUE
	db	'1',0
	dw	07CDh,offset DGROUP:VTABLE_MODE,2	; @code SET_OPTION_VALUE
	db	's',0
	dw	07CDh,offset DGROUP:VTABLE_MODE,0	; @code SET_OPTION_VALUE
	db	'f',0
	dw	05CEh,offset DGROUP:OPTION_FLAG,0	; @code HANDLE_FLAG_OPTION
	db	8 dup (0)

OPTIONS_V	label	byte		; -v
	db	0,2
	dw	07CDh,offset DGROUP:OPTION_SOURCE_DEBUG,1	; @code SET_OPTION_VALUE
	db	'-',2
	dw	07CDh,offset DGROUP:OPTION_SOURCE_DEBUG,0	; @code SET_OPTION_VALUE
	db	'.',2
	dw	0780h,offset DGROUP:OPTION_SOURCE_DEBUG,0	; @code RESTORE_OPTION_DEFAULT
	db	0,2
	dw	07CDh,offset DGROUP:OPTION_EXPAND_INLINES,0	; @code SET_OPTION_VALUE
	db	'-',2
	dw	07CDh,offset DGROUP:OPTION_EXPAND_INLINES,1	; @code SET_OPTION_VALUE
	db	'.',2
	dw	0780h,offset DGROUP:OPTION_EXPAND_INLINES,0	; @code RESTORE_OPTION_DEFAULT
	db	'i',2
	dw	05CEh,offset DGROUP:OPTION_EXPAND_INLINES,0	; @code HANDLE_FLAG_OPTION
	db	8 dup (0)

OPTIONS_H	label	byte		; -H
	db	'-',0
	dw	07CDh,offset DGROUP:PCH_OPTION_MODE,0	; @code SET_OPTION_VALUE
	db	'u',0
	dw	07CDh,offset DGROUP:PCH_OPTION_MODE,4	; @code SET_OPTION_VALUE
	db	'=',0
	dw	07CDh,offset DGROUP:PCH_OPTION_MODE,2	; @code SET_OPTION_VALUE
	db	'=',0
	dw	07F6h,offset DGROUP:PCH_FILE_NAME,0	; @code SET_STRING_OPTION
	db	0,0
	dw	07CDh,offset DGROUP:PCH_OPTION_MODE,2	; @code SET_OPTION_VALUE
	db	8 dup (0)
_DATA	ends
	end
