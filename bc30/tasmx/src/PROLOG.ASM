; PROLOG.ASM: what is written for a procedure and at the ends of a module: the entry and exit code
; of PROC and RET by language (source lines that are queued: BEGIN_QUEUED_SOURCE, QUEUE_BUFFER_LINE,
; READ_QUEUED_SOURCE), .STARTUP, PUBLIC names, and the values that END, ORG, ASSUME and = take.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	ASSUME_ITEM_VALUE, CHECK_SEGMENT_QUANTITY, CHECK_TRUNCATION, CLEAR_PENDING_PARTS
	public	END_START_ADDRESS, EQUALS_VALUE, ERROR_FORWARD_REF, ERROR_TYPE_SPECIFIER, EVAL_OPERAND
	public	FRAME_ITEM_OPERAND, NO_START_ADDRESS, NUMBER_EQUALS_VALUE, NUMERIC_EQU_VALUE
	public	OPERAND_COUNT, OPERAND_VALUE, ORG_ADDRESS, SYMBOL_ADDRESS, TYPE_OPERAND
	extrn	CHECK_EQUATE_NAME:near, CHECK_NO_REGISTERS:near, CHECK_NUMERIC_EQUATE_NAME:near
	extrn	CHECK_REGISTER_NAME:near, DEFINE_EQUALS_VALUE:near, DEFINE_NUMERIC_EQUATE:near
	extrn	DEFINE_SEGREG_ASSUME:near, ERROR_CLEAR_REGISTERS:near, ERROR_REPORT:near
	extrn	ERROR_REPORT_CLEAR:near, LIST_EQUATE_IF:near, NEED_ABSOLUTE:near
	extrn	NEED_PLAIN_VALUE:near, NEED_POINTER:near, NEED_SCALAR:near, NEW_OPERAND:near
	extrn	NOTE_START_ADDRESS:near, OPERAND_AS_POINTER:near, OPERAND_VALUE_FORM:near
	extrn	RESOLVE_OPERAND:near, SEGMENT_AND_GROUP:near, TERM_SYMBOL:near
	extrn	WARN_NEEDS_BRACKETS:near, XREF_DEF_IF_LISTING:near
SEG1	segment byte public 'CODE'
SEG1	ends
SEG2	segment byte public 'CODE'
	extrn	ADDRESS_HANDLE:far, HANDLE_ADDRESS:far
SEG2	ends
SEG3	segment byte public 'CODE'
SEG3	ends
	extrn	CURRENT_SEGMENT:abs, LEFT_OPERAND:abs, LINE_STATUS_FLAGS:abs, MODE_FLAGS:abs
	extrn	PASS_FLAGS:abs, REG_BP:abs, REG_EBP:abs, SIMPLIFIED_SEG_DEPTH:abs
SEG1	segment byte public 'CODE'
	assume	cs:SEG1
; SYMBOL_ADDRESS: the value of the symbol DX for its public definition: DX:AX = its value, CX and BX
; = its segment and the segment's group (0 for a plain number), ES = the symbol. A relocatable
; address must have no registers; a value must be an absolute scalar.
SYMBOL_ADDRESS:	push	dx
	call	TERM_SYMBOL
	pop	cx
	call	EVAL_OPERAND
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	je	@@2
	call	CHECK_NO_REGISTERS
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@3
	mov	ax, word ptr es:[bp+OPND_SEGMENT]
	push	cx
	and	ax, ax
	je	@@1
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_AND_GROUP
@@1:	mov	bx, cx
	mov	cx, ax
	les	bp, dword ptr ds:[LEFT_OPERAND]
	jmp	short @@4
@@2:	call	NEED_SCALAR
	call	NEED_ABSOLUTE
@@3:	push	cx
	xor	cx, cx
	xor	bx, bx
@@4:	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	pop	di
	push	ax
	mov	ax, di
	call	far ptr HANDLE_ADDRESS
	pop	ax
	ret
; FRAME_ITEM_OPERAND: a frame item (LOCAL, ARG) as an address relative to BP, or to EBP in a 32-bit
; model (SIMPLIFIED_SEG_DEPTH+1): the name CX made an "=" equate of the operand [BP+DX:AX], with the
; type BL and the type symbol DI when BL has TC_TYPED set.
FRAME_ITEM_OPERAND:	push	bx
	push	cx
	push	di
	push	ax
	push	dx
	mov	ax, word ptr ds:[REG_BP]
	cmp	byte ptr ds:[SIMPLIFIED_SEG_DEPTH+1], 0
	je	@@1
	mov	ax, word ptr ds:[REG_EBP]
@@1:	mov	dx, ax
	call	TERM_SYMBOL
	pop	dx
	pop	ax
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
	mov	al, dh
	cbw
	mov	byte ptr es:[bp+OPND_VALUE_TOP], ah
	or	byte ptr es:[bp+OPND_STATE], OPSTF_BRACKETS
	call	OPERAND_AS_POINTER
	pop	di
	pop	cx
	pop	bx
	test	bl, TC_TYPED
	je	@@2
	mov	byte ptr es:[bp+OPND_SIZE], bl
	mov	word ptr es:[bp+OPND_TYPE], di
@@2:	call	far ptr ADDRESS_HANDLE
	push	ax
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	call	CHECK_NUMERIC_EQUATE_NAME
	pop	ax
	jne	@@3
	jmp	DEFINE_EQUALS_VALUE
@@3:	ret
; NUMBER_EQUALS_VALUE: a new operand holding the number DX:AX, then EQUALS_VALUE: the name CX made
; an "=" equate of it and listed.
NUMBER_EQUALS_VALUE:	push	ax
	push	dx
	push	cx
	call	NEW_OPERAND
	pop	cx
	pop	dx
	pop	ax
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
; EQUALS_VALUE: "=": the expression evaluated and the name made a numeric equate of it.
EQUALS_VALUE:	call	EVAL_OPERAND
	call	far ptr ADDRESS_HANDLE
	push	ax
	call	CLEAR_PENDING_PARTS
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	call	CHECK_NUMERIC_EQUATE_NAME
	pop	ax
	jne	@@1
	call	XREF_DEF_IF_LISTING
	call	DEFINE_EQUALS_VALUE
	jmp	short @@1
; NUMERIC_EQU_VALUE: "name EQU expression" once the expression has been evaluated (TRY_EXPRESSION in
; NAMED_EQU; the operand in ES:BP, the name CX): the name made a numeric EQU equate
; (CHECK_EQUATE_NAME, DEFINE_NUMERIC_EQUATE; "=" uses CHECK_NUMERIC_EQUATE_NAME and
; DEFINE_EQUALS_VALUE), then listed.
NUMERIC_EQU_VALUE	label	near
	mov	word ptr ds:[LEFT_OPERAND], bp
	mov	word ptr ds:[LEFT_OPERAND+2], es
	call	far ptr ADDRESS_HANDLE
	push	ax
	call	CLEAR_PENDING_PARTS
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	call	CHECK_EQUATE_NAME
	pop	ax
	jne	@@1
	call	XREF_DEF_IF_LISTING
	call	DEFINE_NUMERIC_EQUATE
@@1:	les	bp, dword ptr ds:[LEFT_OPERAND]
	jmp	LIST_EQUATE_IF
; CLEAR_PENDING_PARTS: unless MODEF_NOQUIRKS is set, OFFSET, SEG and PTR dropped from the operand
; ES:BP that becomes an equate's value: OPSTF_OFFSET, OPSTF_SEGMENT_PART and OPSTF_PTR_TYPE, the
; assumes and the PTR type cleared.
CLEAR_PENDING_PARTS:	testflag	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	je	@@1
	ret
@@1:	xor	ax, ax
	and	byte ptr es:[bp+OPND_STATE], not (OPSTF_OFFSET+OPSTF_SEGMENT_PART+OPSTF_PTR_TYPE)
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], ax
	mov	word ptr es:[bp+OPND_ASSUME_REG], ax
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax
	ret
; ASSUME_ITEM_VALUE: the segment or group a register is assumed to ("Expecting segment or group
; quantity").
ASSUME_ITEM_VALUE:	call	EVAL_OPERAND
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	call	CHECK_REGISTER_NAME
	jne	@@1
	push	es
	push	bp
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	CHECK_SEGMENT_QUANTITY
	call	far ptr ADDRESS_HANDLE
	pop	bp
	pop	es
	jmp	DEFINE_SEGREG_ASSUME
@@1:	ret
; END_START_ADDRESS: END's operand, the program's start address.
END_START_ADDRESS:	call	EVAL_OPERAND
	call	NEED_POINTER
	call	CHECK_NO_REGISTERS
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	NO_START_ADDRESS
	mov	bx, word ptr es:[bp+OPND_FRAME]
	mov	di, word ptr es:[bp+OPND_SEGMENT]
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	cl, 0FFh
	jmp	NOTE_START_ADDRESS
; NO_START_ADDRESS: END without a start address.
NO_START_ADDRESS:	xor	cl, cl
	jmp	NOTE_START_ADDRESS
; ORG_ADDRESS: ORG's operand: the new location ("Illegal origin address").
ORG_ADDRESS:	call	OPERAND_VALUE_FORM
	call	EVAL_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_PLAIN_VALUE
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	ERROR_FORWARD_REF
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	CHECK_TRUNCATION
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	cmp	word ptr es:[bp+OPND_SEGMENT], ax
	je	CHECK_TRUNCATION
	mov	cx, E_ILLEGAL_ORIGIN_ADDRESS
	call	ERROR_REPORT
	jmp	short CHECK_TRUNCATION
; OPERAND_VALUE: the operand ES:BP made final, which must be an absolute plain number: AX its low
; word, CX its high word under Ideal or .386 (MODEF_P386+MODEF_IDEAL), else 0 after the truncation
; check (CHECK_TRUNCATION); a forward reference is "Illegal forward reference".
OPERAND_VALUE:	call	EVAL_OPERAND
	call	NEED_SCALAR
	call	NEED_ABSOLUTE
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	je	CHECK_TRUNCATION
; ERROR_FORWARD_REF: "Illegal forward reference".
ERROR_FORWARD_REF:	and	byte ptr ds:[LINE_STATUS_FLAGS], not LINEF_FORWARD_REF
	mov	di, word ptr es:[bp+OPND_SYMBOL]
	mov	cx, E_ILLEGAL_FORWARD_REFERENCE+ERRF_SYMBOL
	call	ERROR_REPORT
; CHECK_TRUNCATION: the operand's value in AX (low word) and CX: under Ideal or .386
; (MODEF_P386+MODEF_IDEAL) CX is the high word, unchecked; otherwise CX = 0 and the warning "32-bit
; value truncated to 16 bits" when the high word is not the sign of the byte above it
; (OPND_VALUE_TOP).
CHECK_TRUNCATION:	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	cx, word ptr es:[bp+OPND_VALUE_HIGH]
	test	word ptr ds:[MODE_FLAGS], MODEF_P386+MODEF_IDEAL
	jne	@@2
	push	ax
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	cbw
	cmp	ax, cx
	je	@@1
	mov	cx, E_32_BIT_VALUE_TRUNCATED+ERRF_WARNING
	call	ERROR_REPORT
@@1:	xor	cx, cx
	pop	ax
@@2:	ret
; OPERAND_COUNT: OPERAND_VALUE, which must be a positive count (1 for anything else).
OPERAND_COUNT:	call	OPERAND_VALUE
	cmp	byte ptr es:[bp+OPND_VALUE_TOP], 0
	jne	@@1
	mov	bx, ax
	or	bx, cx
	je	@@1
	ret
@@1:	mov	cx, E_POSITIVE_COUNT_NEEDED
	call	ERROR_REPORT
	mov	ax, 1
	xor	cx, cx
	ret
; TYPE_OPERAND: a type operand (LABEL, PROC): BL its kind, DI the type.
TYPE_OPERAND:	call	EVAL_OPERAND
	mov	di, word ptr es:[bp+OPND_TYPE]
	mov	bl, byte ptr es:[bp+OPND_SIZE]
	mov	ax, word ptr es:[bp+OPND_SYMBOL]
	and	ax, ax
	jne	ERROR_TYPE_SPECIFIER
	ret
; ERROR_TYPE_SPECIFIER: "Missing or illegal type specifier" (forward reference).
ERROR_TYPE_SPECIFIER:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	mov	ax, word ptr es:[bp+OPND_SYMBOL]
	je	@@1
	push	bx
	push	di
	mov	di, ax
	mov	cx, E_BAD_TYPE+ERRF_SYMBOL
	call	ERROR_REPORT
	pop	di
	pop	bx
@@1:	ret
; EVAL_OPERAND: the operand ES:BP, kept at LEFT_OPERAND, made final (its value and kind).
EVAL_OPERAND:	mov	word ptr ds:[LEFT_OPERAND], bp
	mov	word ptr ds:[LEFT_OPERAND+2], es
	push	cx
	call	RESOLVE_OPERAND
	pop	cx
	ret
; CHECK_SEGMENT_QUANTITY: ASSUME's value checked: a register is "Illegal use of register", a defined
; relocatable value that is no segment or group (OPND_RELOC kind 4) is "Expecting segment or group
; quantity", each with its part dropped; a plain number or an undefined symbol passes.
CHECK_SEGMENT_QUANTITY:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE+OPNDF_REGISTER
	jne	@@1
	ret
@@1:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@2
	mov	cx, E_ILLEGAL_USE_OF_REGISTER
	call	ERROR_CLEAR_REGISTERS
@@2:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@3
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@3
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 4
	je	@@3
	mov	cx, E_NEED_SEGMENT_OR_GROUP
	jmp	ERROR_REPORT_CLEAR
@@3:	ret
SEG1	ends
	end
