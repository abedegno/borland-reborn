; SYMTAB.ASM: the cross-reference and the symbol tables. The XREF_ routines keep which line refers
; to which symbol (NEW_XREF_ENTRY, XREF_ADD) and write that to the .XRF file for TCREF
; (XREF_WRITE_RECORDS). LIST_SYMBOLS, the SYMTAB_ and the HEADING_ routines write the tables at the
; end of the listing, LIST_RECORDED_ERRORS the errors after them.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	COMPARE_SYMBOL_NAMES, COPY_NAME_TO_LINE, HEADING_CREF, HEADING_MACROS, HEADING_RECORDS
	public	HEADING_SEGMENTS, HEADING_STRUCTURES, HEADING_SYMBOLS, HEADING_TABLES
	public	HEADING_TYPE_OFFSET, LIST_MESSAGE_LINE, LIST_RECORDED_ERRORS, LIST_SYMBOLS
	public	LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE, LIST_WRITE_FIELD_LINE, NEW_XREF_ENTRY
	public	NEXT_TREE_ENTRY, NOTE_ALL_SYMBOL_NAMES, PUT_HEADING, SYMTAB_ALIAS, SYMTAB_ENUM
	public	SYMTAB_EQUATE, SYMTAB_EXTERN, SYMTAB_FIELD_LINE, SYMTAB_FINISH_LINE
	public	SYMTAB_GROUP_SEGMENTS, SYMTAB_HEX_VALUE, SYMTAB_LINE_OUT, SYMTAB_MEMBER_LINE
	public	SYMTAB_NAME, SYMTAB_NAME_NO_INDENT, SYMTAB_NEAR, SYMTAB_NUMBER, SYMTAB_RECORD_LINE
	public	SYMTAB_SEGMENT, SYMTAB_SEGMENT_FIELDS, SYMTAB_SEGMENT_LINE, SYMTAB_START
	public	SYMTAB_STRUCTURE_LINE, SYMTAB_STRUC_NAME, SYMTAB_SYMBOL_LINE, SYMTAB_TABLE_LINE
	public	SYMTAB_TABLE_MEMBER_LINE, SYMTAB_TEXT, SYMTAB_TYPEDEF, SYMTAB_TYPE_NAME
	public	SYMTAB_WRITE_LINE, SYMTAB_XREF_FIELD, XREF_ADD, XREF_BEGIN_RECORD, XREF_END_RECORD
	public	XREF_FLUSH, XREF_FLUSH_LAST, XREF_NAME_RECORD, XREF_NOTE_NAME, XREF_SOURCE_RECORD
	public	XREF_SYMBOL_RECORDS, XREF_WRITE_ENTRIES, XREF_WRITE_RECORDS
	extrn	BUFFER_ADVANCE:near, BUFFER_CLEAR:near, BUFFER_POINTER:near, BUFFER_SET_LENGTH:near
	extrn	COPY_STRING:near, FATAL_XREF_FILE_WRITE:near, FIELDS_WIDTH_ALL:near
	extrn	FIELDS_WIDTH_TEXT:near, LIST_FORM_FEED:near, LIST_LINE_OUT:near, LIST_NEW_PAGE:near
	extrn	LIST_ROOM:near, LIST_WRITE_LINE:near, PUT_DECIMAL:near, PUT_FIELD:near
	extrn	PUT_FIELD_PADDED:near, PUT_HEX:near, TRIM_BLANKS:near, WALK_RECORD_FIELDS:near
	extrn	WALK_STRUC_MEMBERS:near, WALK_SYMBOLS:near, WALK_TABLE_MEMBERS:near
SEG1	segment byte public 'CODE'
	extrn	FAR_ALIAS_TARGET:far, FAR_ENUM_TYPE_INFO:far, FAR_IS_PUBLIC:far
	extrn	FAR_LABEL_DEFINED_HERE:far, FAR_LABEL_LOCATION:far, FAR_LOAD_EQUATE_VALUE:far
	extrn	FAR_SEGMENT_FIELDS:far, FAR_SEGMENT_LOCATION:far, FAR_SYMBOL_CURRENT_VALUE:far
	extrn	FAR_SYMBOL_KIND:far, FAR_SYMBOL_NAME:far, FAR_SYMBOL_NAME_TEXT:far
	extrn	FAR_TEXT_MACRO_VALUE:far
SEG1	ends
SEG2	segment byte public 'CODE'
	extrn	ADDRESS_HANDLE:far, ALLOC_BLOCK:far, DOS_WRITE:far, FAR_WRITE_OPERAND:far
	extrn	FOR_EACH_SOURCE_FILE:far, FREE_BLOCK:far, HANDLE_ADDRESS:far, REPORT_ERRORS:far
	extrn	RESET_OPERANDS:far, SET_SOURCE_INDEX:far, SMALL_HANDLE_ADDRESS:far
	extrn	SOURCE_CONTEXT_NAME:far, SOURCE_FILE_LINE:far
SEG2	ends
SEG3	segment byte public 'CODE'
	extrn	EXPAND_MESSAGE:far
SEG3	ends
	extrn	KW_DOT_TYPE:abs, LINE_SOURCE:abs, LISTING_FLAGS:abs, LIST_AT_PAGE_TOP:abs
	extrn	LIST_BUFFER_BYTES:abs, LIST_CODE_FIELD:abs, LIST_FILE_HANDLE:abs, LIST_LINE_NUMBER:abs
	extrn	LIST_LINE_UNLISTED:abs, LIST_OUT_POS:abs, LIST_PAGE_LENGTH:abs, LIST_PAGE_LINES:abs
	extrn	LIST_PAGE_WIDTH:abs, LIST_TEXT_FIELD:abs, LIST_VALUE:abs, LIST_VALUE_HIGH:abs
	extrn	SEGMENT_ALIGN_NAMES:abs, SEGMENT_COMBINE_TEXTS:abs, SORTED_SYMBOLS:abs
	extrn	SORTED_SYMBOLS_TAIL:abs, SOURCE_LINE_NUMBER:abs, SYMTAB_ENTRY:abs, SYMTAB_GROUP:abs
	extrn	SYMTAB_SECTIONS:abs, SYMTAB_SECTIONS_END:abs, SYMTAB_SECTION_PTR:abs
	extrn	SYMTAB_SEGMENT_ATTRS:abs, SYMTAB_SYMBOL:abs, SYMTAB_SYMBOL_INFO:abs
	extrn	SYMTAB_SYMBOL_KIND:abs, SYMTAB_SYMBOL_SEGMENT:abs, SYMTAB_TYPE_NAMES:abs
	extrn	SYMTAB_VALUE_WRITERS:abs, TABLE_HEADING_PENDING:abs, TXT_16:abs, TXT_32:abs
	extrn	TXT_ABS:abs, TXT_ALIAS:abs, TXT_BIT_SIZE_ALIGN_COMBINE:abs, TXT_BLANK:abs
	extrn	TXT_CREF_DEFINED_AT:abs, TXT_DASHES:abs, TXT_ENUM:abs, TXT_EXTERN:abs, TXT_GROUP:abs
	extrn	TXT_GROUPS_SEGMENTS:abs, TXT_MACRO_NAME:abs, TXT_NEAR:abs, TXT_NUMBER:abs
	extrn	TXT_RECORD_NAME:abs, TXT_STAT:abs, TXT_STRUCTURE_NAME:abs, TXT_SYMBOL_NAME:abs
	extrn	TXT_TABLE_NAME:abs, TXT_TEXT:abs, TXT_TYPEDEF:abs, TXT_TYPE_OFFSET:abs
	extrn	TXT_TYPE_OFFSET_VALUE:abs, TXT_TYPE_VALUE:abs, TXT_VIRT:abs, TXT_WIDTH_SHIFT:abs
	extrn	XREF_FIELD:abs, XREF_POOL_LEFT:abs, XREF_POOL_NEXT:abs, XREF_RECORD_START:abs
	extrn	XREF_SOURCE_NUMBER:abs, XREF_TREE_PARENT:abs, XREF_TREE_ROOT:abs
SEG2	segment byte public 'CODE'
	assume	cs:SEG2
; NEW_XREF_ENTRY, XREF_ADD: a cross-reference entry for the symbol BX (one paragraph from a pool of
; up to 100h paragraphs; ES = it), holding the source, the source line and the listing line.
; XREF_ADD makes it the symbol's node in the name-ordered tree (XREF_TREE_ROOT), or appends it to
; the chain of the symbol's existing node. A use of a symbol marked by %NOCREF (node flag 2) is
; freed instead.
NEW_XREF_ENTRY:	cmp	word ptr ds:[XREF_POOL_LEFT], 0
	jne	@@1
	mov	ax, 1
	mov	cx, 100h
	call	far ptr ALLOC_BLOCK
	mov	word ptr ds:[XREF_POOL_NEXT], ax
	mov	word ptr ds:[XREF_POOL_LEFT], cx
@@1:	mov	ax, word ptr ds:[XREF_POOL_NEXT]
	call	far ptr HANDLE_ADDRESS
	mov	ax, 1
	add	word ptr ds:[XREF_POOL_NEXT], ax
	sub	word ptr ds:[XREF_POOL_LEFT], ax
	xor	ax, ax
	mov	di, bp
	add	di, ax
	stosw
	stosw
	stosw
	stosw
	mov	word ptr es:[bp+XENT_SYMBOL], bx
	mov	ax, word ptr ds:[LIST_LINE_NUMBER]
	mov	word ptr es:[bp+XENT_LIST_LINE], ax
	mov	ax, word ptr ds:[LINE_SOURCE]
	mov	word ptr es:[bp+XENT_SOURCE], ax
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr es:[bp+XENT_LINE], ax
	ret
XREF_ADD:	call	far ptr ADDRESS_HANDLE
	mov	bx, ax
	mov	cx, word ptr ds:[XREF_TREE_ROOT]
	jcxz	@@9
@@1:	mov	dx, word ptr es:[bp+XENT_SYMBOL]
	mov	si, word ptr es:[bp+XENT_FLAGS]
	push	es
	push	bp
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+XENT_SYMBOL]
	cmp	ax, dx
	je	@@5
	push	es
	push	bp
	push	bx
	call	COMPARE_SYMBOL_NAMES
	pop	bx
	pop	bp
	pop	es
	ja	@@3
	mov	cx, word ptr es:[bp+XENT_AFTER]
	jcxz	@@2
	pop	bp
	pop	es
	jmp	@@1
@@2:	pop	ax
	pop	ax
	mov	word ptr es:[bp+XENT_AFTER], bx
	ret
@@3:	mov	cx, word ptr es:[bp+XENT_BEFORE]
	jcxz	@@4
	pop	bp
	pop	es
	jmp	@@1
@@4:	pop	ax
	pop	ax
	mov	word ptr es:[bp+XENT_BEFORE], bx
	ret
@@5:	pop	ax
	pop	ax
	test	byte ptr es:[bp+XENT_FLAGS], 2
	jne	@@8
	and	si, 2
	or	word ptr es:[bp+XENT_FLAGS], si
@@6:	mov	cx, word ptr es:[bp+XENT_NEXT]
	jcxz	@@7
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	jmp	@@6
@@7:	mov	word ptr es:[bp+XENT_NEXT], bx
	ret
@@8:	test	si, 1
	jne	@@6
	mov	ax, bx
	mov	dx, 1
	call	far ptr FREE_BLOCK
	ret
@@9:	mov	word ptr ds:[XREF_TREE_ROOT], bx
	ret
; COMPARE_SYMBOL_NAMES: the names of the symbols AX and DX compared (for sorting).
COMPARE_SYMBOL_NAMES:	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_SYMBOL_NAME
	push	es
	mov	si, di
	mov	bx, cx
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_SYMBOL_NAME
	pop	ds
	cmp	cx, bx
	mov	bh, cl
	jb	@@1
	mov	cl, bl
@@1:	repe cmpsb
	je	@@2
	push	ss
	pop	ds
	ret
@@2:	cmp	bl, bh
	push	ss
	pop	ds
	ret
; NOTE_ALL_SYMBOL_NAMES: XREF_NOTE_NAME for every symbol (FOR_EACH_SYMBOL), so that every symbol is
; in the cross-reference tree before LIST_SYMBOLS takes them out in name order.
NOTE_ALL_SYMBOL_NAMES:	mov	si, offset XREF_NOTE_NAME
	jmp	WALK_SYMBOLS
; XREF_NOTE_NAME: put the symbol AX in the cross-reference tree, as a name-only entry (flag 4), when
; it has no node there yet (otherwise the entry is freed again). Not for .TYPE, undefined symbols,
; registers or names beginning with a digit. Called for every symbol before the symbol table is
; listed (NOTE_ALL_SYMBOL_NAMES), so the tree holds all of them in name order.
XREF_NOTE_NAME:	cmp	ax, word ptr ds:[KW_DOT_TYPE]	; ".TYPE"
	je	@@2
	mov	bx, ax
	call	far ptr FAR_SYMBOL_KIND
	and	al, al
	je	@@2
	test	al, KIND_LABEL
	jne	@@1
	cmp	al, KIND_DIGIT_NAME
	je	@@2
	cmp	al, KIND_REGISTER
	je	@@2
@@1:	call	NEW_XREF_ENTRY
	mov	byte ptr es:[bp+XENT_FLAGS], 4
	jmp	short @@3
@@2:	ret
@@3:	call	far ptr ADDRESS_HANDLE
	mov	bx, ax
	mov	cx, word ptr ds:[XREF_TREE_ROOT]
	jcxz	@@9
@@4:	mov	dx, word ptr es:[bp+XENT_SYMBOL]
	push	es
	push	bp
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+XENT_SYMBOL]
	cmp	ax, dx
	je	@@8
	push	es
	push	bp
	push	bx
	call	COMPARE_SYMBOL_NAMES
	pop	bx
	pop	bp
	pop	es
	ja	@@6
	mov	cx, word ptr es:[bp+XENT_AFTER]
	jcxz	@@5
	pop	bp
	pop	es
	jmp	@@4
@@5:	pop	ax
	pop	ax
	mov	word ptr es:[bp+XENT_AFTER], bx
	ret
@@6:	mov	cx, word ptr es:[bp+XENT_BEFORE]
	jcxz	@@7
	pop	bp
	pop	es
	jmp	@@4
@@7:	pop	ax
	pop	ax
	mov	word ptr es:[bp+XENT_BEFORE], bx
	ret
@@8:	pop	ax
	pop	ax
	mov	ax, bx
	mov	dx, 1
	call	far ptr FREE_BLOCK
	ret
@@9:	mov	word ptr ds:[XREF_TREE_ROOT], bx
	ret
; LIST_SYMBOLS: the symbol table. The symbols (all but .TYPE, undefined symbols, registers and names
; beginning with a digit) are put in the cross-reference tree (NOTE_ALL_SYMBOL_NAMES) and taken out
; in name order into the sorted list (SORTED_SYMBOLS). Each gets its line in the "Symbol Name" table
; (SYMTAB_SYMBOL_LINE, which leaves out symbols by %CREFREF and %CREFUREF, and kinds with their own
; tables). Then, through SYMTAB_SECTIONS, come the "Macro Name", "Structure Name", "Record Name" and
; "Groups & Segments" tables, each with its heading only when it has a symbol.
LIST_SYMBOLS:	call	NOTE_ALL_SYMBOL_NAMES
	call	HEADING_SYMBOLS
	call	SYMTAB_START
	call	NEXT_TREE_ENTRY
	jcxz	@@2
	mov	word ptr ds:[SORTED_SYMBOLS], cx
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx
	call	SYMTAB_SYMBOL_LINE
@@1:	call	NEXT_TREE_ENTRY
	jcxz	@@2
	mov	ax, word ptr ds:[SORTED_SYMBOLS_TAIL]
	call	far ptr HANDLE_ADDRESS
	mov	word ptr es:[bp+XENT_SORTED], cx
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx
	call	SYMTAB_SYMBOL_LINE
	jmp	@@1
@@2:	mov	word ptr ds:[SYMTAB_SECTION_PTR], SYMTAB_SECTIONS
@@3:	cmp	word ptr ds:[SYMTAB_SECTION_PTR], SYMTAB_SECTIONS_END
	je	@@6
	mov	cx, word ptr ds:[SORTED_SYMBOLS]
	mov	byte ptr ds:[TABLE_HEADING_PENDING], 1
@@4:	jcxz	@@10
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	es
	push	bp
	mov	word ptr ds:[SYMTAB_ENTRY], cx
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx
	mov	ax, word ptr es:[bp+XENT_SYMBOL]
	mov	word ptr ds:[SYMTAB_SYMBOL], ax
	call	far ptr FAR_SYMBOL_KIND
	mov	word ptr ds:[SYMTAB_SYMBOL_INFO], di
	mov	byte ptr ds:[SYMTAB_SYMBOL_KIND], al
	test	al, 20h
	jne	@@5
	mov	bx, word ptr ds:[SYMTAB_SECTION_PTR]
	mov	ah, byte ptr [bx]
	cmp	al, ah
	je	@@8
	cmp	ah, 6
	je	@@7
@@5:	pop	bp
	pop	es
	mov	cx, word ptr es:[bp+XENT_SORTED]
	jmp	@@4
@@6:	ret
@@7:	cmp	al, 5
	jne	@@5
@@8:	cmp	byte ptr ds:[TABLE_HEADING_PENDING], 0
	je	@@9
	mov	byte ptr ds:[TABLE_HEADING_PENDING], 0
	mov	bx, word ptr ds:[SYMTAB_SECTION_PTR]
	call	word ptr [bx+SSEC_HEADING]
	call	SYMTAB_START
@@9:	mov	bx, word ptr ds:[SYMTAB_SECTION_PTR]
	call	word ptr [bx+SSEC_LINE]
	jmp	@@5
@@10:	add	word ptr ds:[SYMTAB_SECTION_PTR], 6
	jmp	@@3
; NEXT_TREE_ENTRY: the first entry by name taken out of the cross-reference tree (XREF_TREE_ROOT),
; in ES:BP, CX and SYMTAB_ENTRY; CX 0 when the tree is empty. XREF_TREE_PARENT is the node whose
; XENT_BEFORE side the last one came from, where the next search begins (0: at the root).
NEXT_TREE_ENTRY:	mov	ax, word ptr ds:[XREF_TREE_PARENT]
	or	ax, ax
	je	@@4
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr es:[bp+XENT_BEFORE]
	jcxz	@@4
@@1:	mov	dx, es
	mov	di, bp
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr es:[bp+XENT_BEFORE]
	jcxz	@@2
	jmp	@@1
@@2:	mov	bx, word ptr es:[bp+XENT_AFTER]
	call	far ptr ADDRESS_HANDLE
	mov	cx, ax
	mov	es, dx
	mov	word ptr es:[di+XENT_BEFORE], bx
	mov	bp, di
	call	far ptr ADDRESS_HANDLE
	mov	word ptr ds:[XREF_TREE_PARENT], ax
@@3:	mov	word ptr ds:[SYMTAB_ENTRY], cx
	ret
@@4:	mov	cx, word ptr ds:[XREF_TREE_ROOT]
	jcxz	@@3
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr es:[bp+XENT_BEFORE]
	or	cx, cx
	jne	@@1
	mov	cx, ax
	mov	ax, word ptr es:[bp+XENT_AFTER]
	mov	word ptr ds:[XREF_TREE_ROOT], ax
	mov	word ptr ds:[XREF_TREE_PARENT], ax
	jmp	@@3
; LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE: go on at SYMTAB_FINISH_LINE: a jump island placed after
; LIST_SYMBOLS.
LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE:	jmp	SYMTAB_FINISH_LINE
; SYMTAB_SEGMENT_LINE: the symbol table's line for a segment (kind 5) not in a group; for a group
; (kind 6), its heading line and then a line for each segment in it (SYMTAB_GROUP).
SYMTAB_SEGMENT_LINE:	mov	al, byte ptr ds:[SYMTAB_SYMBOL_KIND]
	cmp	al, KIND_GROUP
	je	@@1
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_SEGMENT_FIELDS
	or	bx, bx
	jne	@@2
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	SYMTAB_SEGMENT_FIELDS
	jmp	SYMTAB_FINISH_LINE
@@1:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	mov	word ptr ds:[SYMTAB_GROUP], ax
	mov	bx, LIST_CODE_FIELD
	mov	si, TXT_GROUP
	call	PUT_HEADING
	call	SYMTAB_FINISH_LINE
	call	SYMTAB_GROUP_SEGMENTS
@@2:	ret
; SYMTAB_GROUP_SEGMENTS: a line for each segment of the group SYMTAB_GROUP, in the order of the
; sorted list, its name indented two columns.
SYMTAB_GROUP_SEGMENTS:	mov	cx, word ptr ds:[SORTED_SYMBOLS]
@@1:	jcxz	@@5
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	word ptr ds:[SYMTAB_ENTRY], cx
	mov	ax, word ptr es:[bp+XENT_SYMBOL]
	mov	word ptr ds:[SYMTAB_SYMBOL], ax
	push	es
	push	bp
	call	far ptr FAR_SYMBOL_KIND
	pop	bp
	pop	es
	test	al, KIND_LABEL
	jne	@@2
	cmp	al, KIND_SEGMENT
	je	@@3
@@2:	mov	cx, word ptr es:[bp+XENT_SORTED]
	jmp	@@1
@@3:	push	es
	push	bp
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_SEGMENT_FIELDS
	cmp	bx, word ptr ds:[SYMTAB_GROUP]
	jne	@@4
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	mov	ax, 2
	push	es
	push	bp
	call	SYMTAB_NAME
	pop	bp
	pop	es
	call	SYMTAB_SEGMENT_FIELDS
	call	SYMTAB_XREF_FIELD
@@4:	pop	bp
	pop	es
	jmp	@@2
@@5:	ret
; SYMTAB_SEGMENT_FIELDS: the segment ES:BP's columns into the code field: 16 or 32 bit, size,
; alignment, then the combine type and class (for AT its frame); for a VIRTUAL segment its size,
; "Virt" and, unless the AX of FAR_SEGMENT_FIELDS is 0, the name DI.
SYMTAB_SEGMENT_FIELDS:	call	far ptr FAR_SEGMENT_LOCATION
	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], dx
	call	far ptr FAR_SEGMENT_FIELDS
	mov	word ptr ds:[SYMTAB_SEGMENT_ATTRS], cx
	push	di
	push	ax
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	test	word ptr ds:[SYMTAB_SEGMENT_ATTRS], 2
	je	@@1
	mov	si, TXT_BLANK
	call	COPY_STRING
	call	SYMTAB_HEX_VALUE
	mov	si, TXT_VIRT
	call	COPY_STRING
	pop	cx
	pop	ax
	jcxz	@@4
	call	COPY_NAME_TO_LINE
	jmp	short @@4
@@1:	test	word ptr ds:[SYMTAB_SEGMENT_ATTRS], 1
	mov	si, TXT_16
	je	@@2
	mov	si, TXT_32
@@2:	call	COPY_STRING
	call	SYMTAB_HEX_VALUE
	mov	cl, 4
	mov	si, word ptr ds:[SYMTAB_SEGMENT_ATTRS]
	and	si, 0E0h
	push	si
	shr	si, cl
	add	si, SEGMENT_ALIGN_NAMES
	mov	si, word ptr [si]
	call	COPY_STRING
	pop	cx
	pop	ax
	jcxz	@@3
	mov	si, word ptr ds:[SYMTAB_SEGMENT_ATTRS]
	and	si, 1Ch
	shr	si, 1
	add	si, SEGMENT_COMBINE_TEXTS
	mov	si, word ptr [si]
	call	COPY_STRING
	pop	cx
	jcxz	@@4
	call	COPY_NAME_TO_LINE
	jmp	short @@4
@@3:	pop	si
	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], cx
	call	SYMTAB_HEX_VALUE
@@4:	jmp	BUFFER_SET_LENGTH
; SYMTAB_TABLE_LINE, SYMTAB_STRUCTURE_LINE, SYMTAB_RECORD_LINE: the symbol table's lines for a
; table, a structure and a record (SYMTAB_SECTIONS: kind, heading, writer): the line of its name,
; then one for each member or field.
SYMTAB_TABLE_LINE:	call	SYMTAB_FINISH_LINE
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	mov	si, offset SYMTAB_TABLE_MEMBER_LINE
	jmp	WALK_TABLE_MEMBERS
; SYMTAB_TABLE_MEMBER_LINE: a table member's line in the symbol table. It writes the member ES:BP's
; name indented one column, its type (BL), its offset DX:AX in hex or, when BH is not 0, "Stat" for
; a static member, the name of the structure CX for a Struct type, and its default value, the
; operand DI (0 for none).
SYMTAB_TABLE_MEMBER_LINE:	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE_HIGH], dx
	mov	byte ptr ds:[SYMTAB_SYMBOL_KIND], bl
	mov	word ptr ds:[SYMTAB_SYMBOL_INFO], cx
	push	di
	push	bx
	mov	ax, 1
	call	SYMTAB_NAME
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	call	SYMTAB_TYPE_NAME
	pop	ax
	and	ah, ah
	je	@@1
	mov	si, TXT_STAT
	call	COPY_STRING
	jmp	short @@2
@@1:	call	SYMTAB_HEX_VALUE
@@2:	mov	al, ' '
	stosb
	call	SYMTAB_STRUC_NAME
	call	BUFFER_ADVANCE
	pop	ax
	and	ax, ax
	je	@@3
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_WRITE_OPERAND
	call	far ptr RESET_OPERANDS
@@3:	jmp	SYMTAB_LINE_OUT
SYMTAB_STRUCTURE_LINE:	call	SYMTAB_FINISH_LINE
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	mov	si, offset SYMTAB_MEMBER_LINE
	jmp	WALK_STRUC_MEMBERS
; SYMTAB_MEMBER_LINE: a structure member's line in the symbol table (for WALK_STRUC_MEMBERS). It
; writes the member ES:BP's name indented one column, its type (BL), its offset DX:AX in hex and,
; for a Struct type, the name of the structure CX. Far.
SYMTAB_MEMBER_LINE:	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], dx
	mov	byte ptr ds:[SYMTAB_SYMBOL_KIND], bl
	mov	word ptr ds:[SYMTAB_SYMBOL_INFO], cx
	mov	ax, 1
	call	SYMTAB_NAME
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	call	SYMTAB_TYPE_NAME
	call	SYMTAB_HEX_VALUE
	call	SYMTAB_STRUC_NAME
	call	BUFFER_ADVANCE
	jmp	SYMTAB_LINE_OUT
SYMTAB_RECORD_LINE:	call	SYMTAB_FINISH_LINE
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	mov	si, offset SYMTAB_FIELD_LINE
	jmp	WALK_RECORD_FIELDS
; SYMTAB_FIELD_LINE: a record field's line in the symbol table: its width and shift as hex.
SYMTAB_FIELD_LINE:	mov	word ptr ds:[LIST_VALUE], cx
	mov	ax, 1
	call	SYMTAB_NAME
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	mov	si, LIST_VALUE
	mov	cx, 1
	call	PUT_HEX
	mov	al, ' '
	mov	cx, 4
	rep stosb
	mov	cx, 1
	mov	si, LIST_VALUE+1
	call	PUT_HEX
	call	BUFFER_ADVANCE
	jmp	SYMTAB_LINE_OUT
; SYMTAB_SYMBOL_LINE: the "Symbol Name" table's line for the sorted list entry CX (ES = it), for
; LIST_SYMBOLS. It writes no line under %CREFUREF (LISTF_ONLY_UNREFERENCED) when the entry has a
; chained entry after it ([ES:4]), nor under %CREFREF (200h) when it has none. For a label it writes
; its type, its segment, its location (or "---- Extern ") and a Struct type's name. For other kinds
; it writes the type and value columns through SYMTAB_VALUE_WRITERS, and writes no line for kinds
; without a writer (among them macros, structures, records, segments and groups, which have tables
; of their own, and structure members and record fields, listed under theirs). The line is then
; finished (SYMTAB_FINISH_LINE).
SYMTAB_SYMBOL_LINE:	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[LISTING_FLAGS]
	cmp	word ptr es:[bp+XENT_NEXT], 0
	je	@@1
	test	ax, LISTF_ONLY_UNREFERENCED
	je	@@2
	ret
@@1:	test	ax, LISTF_ONLY_REFERENCED
	jne	@@3
@@2:	mov	ax, word ptr es:[bp+XENT_SYMBOL]
	mov	word ptr ds:[SYMTAB_SYMBOL], ax
	call	far ptr FAR_SYMBOL_KIND
	mov	byte ptr ds:[SYMTAB_SYMBOL_KIND], al
	test	al, 20h
	jne	@@4
	mov	ah, 0
	mov	si, SYMTAB_VALUE_WRITERS
	add	si, ax
	add	si, ax
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	cmp	word ptr [si], 0
	je	@@3
	call	word ptr [si]
	jmp	short SYMTAB_FINISH_LINE
@@3:	ret
@@4:	mov	word ptr ds:[SYMTAB_SYMBOL_INFO], di
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_LABEL_LOCATION
	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], dx
	mov	word ptr ds:[SYMTAB_SYMBOL_SEGMENT], di
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	call	SYMTAB_TYPE_NAME
	call	SYMTAB_SEGMENT
	test	byte ptr ds:[SYMTAB_SYMBOL_KIND], 10h
	je	@@5
	mov	si, TXT_EXTERN
	call	COPY_STRING
	jmp	short @@6
@@5:	call	SYMTAB_HEX_VALUE
@@6:	call	SYMTAB_STRUC_NAME
	call	BUFFER_ADVANCE
; SYMTAB_FINISH_LINE: finish a symbol-table line. It puts the name of the symbol SYMTAB_SYMBOL in
; the name column (SYMTAB_NAME_NO_INDENT) and, when the table has a cross-reference column
; (LISTF_CREF_COLUMN), its cross-references there (SYMTAB_XREF_FIELD), then writes the line
; (SYMTAB_LINE_OUT).
SYMTAB_FINISH_LINE:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	SYMTAB_NAME_NO_INDENT
; SYMTAB_XREF_FIELD: the line numbers of a symbol's cross-references, in the table's last column.
SYMTAB_XREF_FIELD:	test	word ptr ds:[LISTING_FLAGS], LISTF_CREF_COLUMN
	je	@@4
	mov	bx, XREF_FIELD
	call	BUFFER_POINTER
@@1:	mov	ax, word ptr ds:[SYMTAB_ENTRY]
	or	ax, ax
	je	@@3
	mov	cx, di
	sub	cx, bp
	sub	cx, -2
	cmp	cx, word ptr [bx+LFLD_SIZE]
	ja	@@3
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr es:[bp+XENT_LIST_LINE]
	mov	ax, word ptr es:[bp+XENT_NEXT]
	mov	word ptr ds:[SYMTAB_ENTRY], ax
	mov	al, byte ptr es:[bp+XENT_FLAGS]
	pop	bp
	pop	es
	test	al, 4
	jne	@@3
	test	al, 1
	je	@@2
	mov	al, '#'
	stosb
@@2:	inc	cx
	call	PUT_DECIMAL
	mov	ax, 2020h
	stosw
	jmp	@@1
@@3:	call	BUFFER_SET_LENGTH
@@4:	jmp	SYMTAB_LINE_OUT
; SYMTAB_HEX_VALUE: the value at LIST_VALUE in hex (four or eight digits) and a blank.
SYMTAB_HEX_VALUE:	mov	si, LIST_VALUE
	mov	cx, 2
	cmp	word ptr ds:[LIST_VALUE+2], 0
	je	@@1
	add	cx, cx
@@1:	call	PUT_HEX
	mov	al, ' '
	stosb
	ret
; SYMTAB_TYPE_NAME: the name of a symbol's type (SYMTAB_SYMBOL_KIND), from SYMTAB_TYPE_NAMES.
SYMTAB_TYPE_NAME:	mov	al, byte ptr ds:[SYMTAB_SYMBOL_KIND]
	and	ax, 0Fh
	mov	si, SYMTAB_TYPE_NAMES
	add	si, ax
	add	si, ax
	mov	si, word ptr [si]
	jmp	COPY_STRING
; SYMTAB_STRUC_NAME: after a label's or structure member's type, when that type is Struct (type code
; 0Ah), the name of its structure (SYMTAB_SYMBOL_INFO); nothing for other types.
SYMTAB_STRUC_NAME:	mov	al, byte ptr ds:[SYMTAB_SYMBOL_KIND]
	and	al, 0Fh
	cmp	al, 0Ah
	je	@@1
	ret
@@1:	mov	cx, word ptr ds:[SYMTAB_SYMBOL_INFO]
	jmp	short COPY_NAME_TO_LINE
; SYMTAB_NAME_NO_INDENT: SYMTAB_NAME with no indent (AX = 0): the symbol ES:BP's name at the start
; of the name column.
SYMTAB_NAME_NO_INDENT:	xor	ax, ax
; SYMTAB_NAME: the symbol ES:BP's name in the symbol table's name column (LIST_TEXT_FIELD), after AX
; blanks of indent. When its stored name text (FAR_SYMBOL_NAME_TEXT) is at another address than its
; name (FAR_SYMBOL_NAME), that text follows in parentheses.
SYMTAB_NAME:	push	es
	push	bp
	push	ax
	mov	bx, LIST_TEXT_FIELD
	call	BUFFER_POINTER
	pop	cx
	mov	al, ' '
	rep stosb
	mov	ax, es
	pop	bp
	pop	es
	push	es
	push	bp
	push	ax
	push	di
	call	far ptr FAR_SYMBOL_NAME
	mov	si, di
	push	es
	pop	ds
	pop	di
	pop	es
	mov	bx, si
	mov	dx, ds
	rep movsb
	push	ss
	pop	ds
	pop	bp
	pop	ax
	push	di
	push	es
	mov	es, ax
	push	bx
	push	dx
	call	far ptr FAR_SYMBOL_NAME_TEXT
	pop	dx
	pop	bx
	mov	ax, es
	cmp	ax, dx
	jne	@@1
	cmp	di, bx
	jne	@@1
	pop	es
	pop	di
	jmp	short @@2
@@1:	mov	si, di
	mov	ds, ax
	pop	es
	pop	di
	mov	ax, '('*256+' '
	stosw
	rep movsb
	mov	al, ')'
	stosb
	push	ss
	pop	ds
@@2:	mov	ax, word ptr ds:[LIST_TEXT_FIELD+2]
	call	far ptr HANDLE_ADDRESS
	jmp	BUFFER_SET_LENGTH
; COPY_NAME_TO_LINE: the name of the symbol CX copied to ES:DI (a listing line).
COPY_NAME_TO_LINE:	push	bx
	push	es
	push	bp
	push	di
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_SYMBOL_NAME
	mov	si, di
	push	es
	pop	ds
	pop	di
	pop	bp
	pop	es
	rep movsb
	push	ss
	pop	ds
	pop	bx
	ret
; SYMTAB_SEGMENT: a symbol's segment and ":", or "----:" when it has none.
SYMTAB_SEGMENT:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	mov	cx, word ptr ds:[SYMTAB_SYMBOL_SEGMENT]
	jcxz	@@2
	cmp	ax, cx
	je	@@2
	call	COPY_NAME_TO_LINE
@@1:	mov	al, ':'
	stosb
	ret
@@2:	mov	si, TXT_DASHES
	call	COPY_STRING
	jmp	@@1
; SYMTAB_NEAR, SYMTAB_ALIAS, SYMTAB_TEXT, SYMTAB_EXTERN, SYMTAB_NUMBER, SYMTAB_EQUATE: the type and
; value columns of a symbol-table line, by the symbol's kind: "Near" and its address, "Alias" and
; its target, "Text" and the text macro's text, "Abs ---- Extern", "Number" and its value.
SYMTAB_NEAR:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_LABEL_DEFINED_HERE
	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], dx
	mov	word ptr ds:[SYMTAB_SYMBOL_SEGMENT], di
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	mov	si, TXT_NEAR
	call	COPY_STRING
	call	SYMTAB_SEGMENT
	call	SYMTAB_HEX_VALUE
	jmp	BUFFER_ADVANCE
SYMTAB_ALIAS:	mov	si, TXT_ALIAS
	call	COPY_STRING
	call	BUFFER_ADVANCE
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_ALIAS_TARGET
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_SYMBOL_NAME
	mov	si, di
	mov	dx, es
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	push	ds
	mov	ds, dx
	rep movsb
	pop	ds
	jmp	BUFFER_ADVANCE
SYMTAB_TEXT:	mov	si, TXT_TEXT
	call	COPY_STRING
	call	BUFFER_ADVANCE
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_TEXT_MACRO_VALUE
	call	far ptr SMALL_HANDLE_ADDRESS
	mov	si, di
	mov	dx, es
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	push	ds
	mov	ds, dx
	rep movsb
	pop	ds
	mov	al, ' '
	stosb
	jmp	BUFFER_ADVANCE
	ret
SYMTAB_EXTERN:	mov	si, TXT_ABS
	call	COPY_STRING
	mov	si, TXT_EXTERN
	call	COPY_STRING
	jmp	BUFFER_ADVANCE
SYMTAB_NUMBER:	mov	si, TXT_NUMBER
	call	COPY_STRING
	call	BUFFER_ADVANCE
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_SYMBOL_CURRENT_VALUE
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_WRITE_OPERAND
	call	far ptr RESET_OPERANDS
	ret
; SYMTAB_ENUM: "Enum" and the low byte of the AX that FAR_ENUM_TYPE_INFO gives, in hex, as the
; symbol-table line's type and value columns.
SYMTAB_ENUM:	mov	si, TXT_ENUM
	call	COPY_STRING
	call	BUFFER_ADVANCE
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_ENUM_TYPE_INFO
	mov	word ptr ds:[LIST_VALUE], ax
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	mov	si, LIST_VALUE
	mov	cx, 1
	call	PUT_HEX
	jmp	BUFFER_ADVANCE
; SYMTAB_TYPEDEF: "Typedef" as the symbol-table line's type column.
SYMTAB_TYPEDEF:	mov	si, TXT_TYPEDEF
	call	COPY_STRING
	jmp	BUFFER_ADVANCE
SYMTAB_EQUATE:	mov	si, TXT_NUMBER
	call	COPY_STRING
	call	BUFFER_ADVANCE
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_LOAD_EQUATE_VALUE
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_WRITE_OPERAND
	call	far ptr RESET_OPERANDS
	ret
; PUT_HEADING: the heading text SI into the listing text buffer BX.
PUT_HEADING:	call	BUFFER_POINTER
	call	COPY_STRING
	jmp	BUFFER_SET_LENGTH
; HEADING_SYMBOLS, HEADING_CREF, HEADING_MACROS, HEADING_STRUCTURES, HEADING_TABLES,
; HEADING_RECORDS, HEADING_SEGMENTS: the column headings of each table of the listing's symbol table
; ("Symbol Name", "Macro Name", "Structure Name", "Table Name", "Record Name", "Groups & Segments"),
; each with the cross-reference column ("Cref (defined at #)"). HEADING_TYPE_OFFSET is the end of
; HEADING_STRUCTURES, the "Type Offset" column.
HEADING_SYMBOLS:	mov	bx, LIST_TEXT_FIELD
	mov	si, TXT_SYMBOL_NAME
	call	PUT_HEADING
	mov	bx, LIST_CODE_FIELD
	mov	si, TXT_TYPE_VALUE
	call	PUT_HEADING
HEADING_CREF:	mov	bx, XREF_FIELD
	mov	si, TXT_CREF_DEFINED_AT
	call	PUT_HEADING
	ret
HEADING_MACROS:	mov	bx, LIST_TEXT_FIELD
	mov	si, TXT_MACRO_NAME
	call	PUT_HEADING
	jmp	HEADING_CREF
HEADING_STRUCTURES:	mov	bx, LIST_TEXT_FIELD
	mov	si, TXT_STRUCTURE_NAME
	call	PUT_HEADING
HEADING_TYPE_OFFSET:	mov	bx, LIST_CODE_FIELD
	mov	si, TXT_TYPE_OFFSET
	call	PUT_HEADING
	jmp	HEADING_CREF
HEADING_TABLES:	mov	bx, LIST_TEXT_FIELD
	mov	si, TXT_TABLE_NAME
	call	PUT_HEADING
	mov	bx, LIST_CODE_FIELD
	mov	si, TXT_TYPE_OFFSET_VALUE
	call	PUT_HEADING
	jmp	HEADING_CREF
HEADING_RECORDS:	mov	bx, LIST_TEXT_FIELD
	mov	si, TXT_RECORD_NAME
	call	PUT_HEADING
	mov	bx, LIST_CODE_FIELD
	mov	si, TXT_WIDTH_SHIFT
	call	PUT_HEADING
	jmp	HEADING_CREF
HEADING_SEGMENTS:	mov	bx, LIST_TEXT_FIELD
	mov	si, TXT_GROUPS_SEGMENTS
	call	PUT_HEADING
	mov	bx, LIST_CODE_FIELD
	mov	si, TXT_BIT_SIZE_ALIGN_COMBINE
	call	PUT_HEADING
	jmp	HEADING_CREF
; SYMTAB_LINE_OUT: write the symbol-table line built in the text and code buffers.
SYMTAB_LINE_OUT:	mov	ax, word ptr ds:[LIST_CODE_FIELD]
	mov	word ptr ds:[LIST_CODE_FIELD+2], ax
	call	far ptr HANDLE_ADDRESS
	mov	ax, bp
	add	ax, 6
	mov	word ptr es:[bp+TBUF_START], ax
	mov	si, offset SYMTAB_WRITE_LINE
	call	LIST_LINE_OUT
	mov	bx, LIST_TEXT_FIELD
	call	BUFFER_CLEAR
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_CLEAR
	mov	bx, XREF_FIELD
	call	BUFFER_CLEAR
	ret
; SYMTAB_WRITE_LINE, LIST_WRITE_FIELD_LINE: a symbol table line of three fields, or of one, written.
SYMTAB_WRITE_LINE:	call	FIELDS_WIDTH_ALL
	call	LIST_ROOM
	mov	bx, LIST_TEXT_FIELD
	call	PUT_FIELD_PADDED
	mov	bx, LIST_CODE_FIELD
	call	PUT_FIELD_PADDED
	mov	bx, XREF_FIELD
	call	PUT_FIELD
	call	TRIM_BLANKS
	jmp	LIST_WRITE_LINE
; SYMTAB_START: start a table of the symbol table. It starts a new page unless six more lines fit,
; writing the page heading when a page starts. Then it writes a blank line, the table's column
; headings (the name, type and, with cross-references, cross-reference fields set by the HEADING_
; routines) and a blank line, and clears those fields.
SYMTAB_START:	mov	es, word ptr ds:[LIST_OUT_POS+2]
	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 1
	je	@@1
	mov	ax, word ptr ds:[LIST_PAGE_LINES]
	add	ax, 6
	cmp	ax, word ptr ds:[LIST_PAGE_LENGTH]
	jbe	@@1
	call	LIST_FORM_FEED
@@1:	call	LIST_NEW_PAGE
	xor	cx, cx
	call	LIST_ROOM
	call	LIST_WRITE_LINE
	call	FIELDS_WIDTH_TEXT
	call	LIST_ROOM
	mov	bx, LIST_TEXT_FIELD
	call	PUT_FIELD_PADDED
	mov	bx, LIST_CODE_FIELD
	call	PUT_FIELD_PADDED
	test	word ptr ds:[LISTING_FLAGS], LISTF_CREF_COLUMN
	je	@@2
	mov	bx, XREF_FIELD
	call	PUT_FIELD_PADDED
@@2:	call	TRIM_BLANKS
	call	LIST_WRITE_LINE
	xor	cx, cx
	call	LIST_ROOM
	call	LIST_WRITE_LINE
	add	word ptr ds:[LIST_PAGE_LINES], 3
	mov	bx, XREF_FIELD
	call	BUFFER_CLEAR
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_CLEAR
	mov	bx, LIST_TEXT_FIELD
	call	BUFFER_CLEAR
	ret
; LIST_RECORDED_ERRORS: the recorded errors written to the listing (REPORT_ERRORS, each line through
; LIST_MESSAGE_LINE: its message, and under /z its source line first; past the most errors allowed,
; message 56h and then only the records marked 4000h).
LIST_RECORDED_ERRORS:	mov	byte ptr ds:[TABLE_HEADING_PENDING], 0
	mov	si, offset LIST_MESSAGE_LINE
	call	far ptr REPORT_ERRORS
	ret
; LIST_MESSAGE_LINE: the message BX expanded on a line of its own in the listing.
LIST_MESSAGE_LINE:	mov	byte ptr ds:[TABLE_HEADING_PENDING], 1
	mov	si, bx
	mov	bx, LIST_TEXT_FIELD
	call	BUFFER_POINTER
	push	es
	push	bp
	call	far ptr EXPAND_MESSAGE
	pop	bp
	pop	es
	call	BUFFER_SET_LENGTH
	mov	si, offset LIST_WRITE_FIELD_LINE
	call	LIST_LINE_OUT
	mov	bx, LIST_TEXT_FIELD
	jmp	BUFFER_CLEAR
LIST_WRITE_FIELD_LINE:	mov	cx, word ptr ds:[LIST_PAGE_WIDTH]
	call	LIST_ROOM
	mov	bx, LIST_TEXT_FIELD
	call	PUT_FIELD
	jmp	LIST_WRITE_LINE
; XREF_WRITE_RECORDS: all the cross-reference file's records. It writes a type 0 record with the
; module name SI, a type 2 record for each source file (XREF_SOURCE_RECORD), a type 3 record for
; each symbol in the sorted list that has cross-reference entries (XREF_WRITE_ENTRIES, which skips
; name-only nodes) and a type 1 end record, then writes out the buffer (XREF_FLUSH_LAST).
XREF_WRITE_RECORDS:	mov	ax, ds
	mov	es, ax
	mov	di, si
	mov	cx, 0FFFFh
	xor	al, al
	repne scasb
	neg	cx
	sub	cx, 2
	mov	al, 0
	call	XREF_BEGIN_RECORD
	mov	al, cl
	stosb
	rep movsb
	call	XREF_END_RECORD
	mov	word ptr ds:[XREF_SOURCE_NUMBER], 1
	mov	si, offset XREF_SOURCE_RECORD
	mov	ax, cs
	call	far ptr FOR_EACH_SOURCE_FILE
	call	XREF_WRITE_ENTRIES
	mov	al, 1
	call	XREF_BEGIN_RECORD
	call	XREF_END_RECORD
	call	XREF_FLUSH_LAST
	ret
; XREF_SOURCE_RECORD: a source file's record in the cross-reference file (its number noted).
XREF_SOURCE_RECORD:	mov	ax, word ptr ds:[XREF_SOURCE_NUMBER]
	call	far ptr SET_SOURCE_INDEX
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
	call	far ptr SOURCE_CONTEXT_NAME
	call	XREF_NAME_RECORD
	inc	word ptr ds:[XREF_SOURCE_NUMBER]
	retf
; XREF_WRITE_ENTRIES: every symbol's cross-reference entries written.
XREF_WRITE_ENTRIES:	mov	ax, word ptr ds:[SORTED_SYMBOLS]
@@1:	or	ax, ax
	je	@@2
	call	far ptr HANDLE_ADDRESS
	push	es
	push	bp
	call	XREF_SYMBOL_RECORDS
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+XENT_SORTED]
	jmp	@@1
@@2:	ret
; XREF_SYMBOL_RECORDS: the symbol of the node ES:BP (AX) written to the cross-reference file,
; nothing for a name-only node (XENT_FLAGS 4): a type 3 record, and another one each time it passes
; 3FAh bytes: a byte (80h a public symbol, 40h an external one, 0 another), the name, then for each
; entry whether it is a definition (0 for an external symbol), the file number, the line and the
; listing line.
XREF_SYMBOL_RECORDS:	mov	word ptr ds:[SYMTAB_ENTRY], ax
	test	byte ptr es:[bp+XENT_FLAGS], 4
	je	@@1
	ret
@@1:	push	word ptr es:[bp+XENT_SYMBOL]
	mov	al, 3
	call	XREF_BEGIN_RECORD
	pop	ax
	push	ax
	call	far ptr FAR_IS_PUBLIC
	jne	@@5
	push	es
	push	di
	call	far ptr FAR_SYMBOL_KIND
	pop	di
	pop	es
	test	al, KIND_LABEL
	jne	@@3
	cmp	al, KIND_EXTERNAL
	je	@@4
@@2:	xor	al, al
	jmp	short @@6
@@3:	test	al, 10h
	je	@@2
@@4:	mov	al, 40h
	jmp	short @@6
@@5:	mov	al, 80h
@@6:	mov	byte ptr ds:[LIST_LINE_UNLISTED], al
	stosb
	mov	bx, es
	mov	si, di
	pop	ax
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_SYMBOL_NAME_TEXT
	xchg	si, di
	push	ds
	push	es
	pop	ds
	mov	es, bx
	mov	al, cl
	stosb
	rep movsb
	pop	ds
@@7:	mov	cx, word ptr ds:[SYMTAB_ENTRY]
	jcxz	@@11
	push	ds
	push	es
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	xor	al, al
	test	byte ptr ss:[LIST_LINE_UNLISTED], 40h
	jne	@@8
	mov	al, byte ptr ds:[bp+XENT_FLAGS]
	and	al, 1
@@8:	stosb
	mov	ax, word ptr ds:[bp+XENT_LINE]
	mov	bx, word ptr ds:[bp+XENT_LIST_LINE]
	mov	dx, word ptr ds:[bp+XENT_SOURCE]
	pop	ds
	push	di
	call	far ptr SOURCE_FILE_LINE
	pop	di
	xchg	cx, ax
	mov	es, word ptr ds:[LIST_OUT_POS+2]
	cmp	ax, 7Fh
	ja	@@9
	stosb
	jmp	short @@10
@@9:	or	ah, 80h
	xchg	ah, al
	stosw
@@10:	mov	ax, cx
	inc	ax
	stosw
	mov	ax, bx
	inc	ax
	stosw
	push	es
	mov	ax, word ptr ds:[SYMTAB_ENTRY]
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr es:[bp+XENT_NEXT]
	mov	word ptr ds:[SYMTAB_ENTRY], cx
	pop	es
	jcxz	@@11
	mov	ax, di
	sub	ax, word ptr ds:[XREF_RECORD_START]
	cmp	ax, 3FAh
	jb	@@7
	call	XREF_END_RECORD
	mov	ax, word ptr ds:[SYMTAB_ENTRY]
	call	far ptr HANDLE_ADDRESS
	jmp	@@1
@@11:	call	XREF_END_RECORD
	ret
; XREF_END_RECORD, XREF_FLUSH, XREF_FLUSH_LAST, XREF_BEGIN_RECORD: the cross-reference file's
; records: one is closed with its length and started (type AL) in the buffer at LIST_OUT_POS+2; the
; buffer is written to the file when nearly full and at the end.
XREF_END_RECORD:	push	bx
	mov	bx, word ptr ds:[XREF_RECORD_START]
	mov	ax, di
	sub	ax, 3
	sub	ax, bx
	mov	word ptr es:[bx+XREC_LENGTH], ax
	pop	bx
	mov	ax, word ptr ds:[LIST_BUFFER_BYTES]
	sub	ax, 404h
	cmp	di, ax
	ja	XREF_FLUSH
	mov	word ptr ds:[XREF_RECORD_START], di
	ret
XREF_FLUSH:	push	bx
	push	si
	push	dx
	xor	dx, dx
	mov	cx, di
	sub	cx, dx
	mov	ax, es
	mov	bx, word ptr ds:[LIST_FILE_HANDLE]
	call	far ptr DOS_WRITE
	pop	dx
	pop	si
	pop	bx
	jae	@@1
	jmp	FATAL_XREF_FILE_WRITE
@@1:	mov	word ptr ds:[XREF_RECORD_START], 0
	ret
XREF_FLUSH_LAST:	mov	di, word ptr ds:[XREF_RECORD_START]
	mov	ax, di
	and	ax, ax
	je	@@1
	mov	es, word ptr ds:[LIST_OUT_POS+2]
	call	XREF_FLUSH
@@1:	ret
; XREF_NAME_RECORD: a cross-reference record of type 2 with the zero-ended name at DI.
XREF_NAME_RECORD:	mov	si, di
	mov	cx, 0FFFFh
	xor	al, al
	repne scasb
	neg	cx
	sub	cx, 2
	mov	al, 2
	push	ds
	push	es
	call	XREF_BEGIN_RECORD
	pop	ds
	mov	al, cl
	stosb
	rep movsb
	pop	ds
	jmp	XREF_END_RECORD
XREF_BEGIN_RECORD:	mov	es, word ptr ds:[LIST_OUT_POS+2]
	mov	di, word ptr ds:[XREF_RECORD_START]
	stosb
	add	di, 2
	ret
SEG2	ends
	end
