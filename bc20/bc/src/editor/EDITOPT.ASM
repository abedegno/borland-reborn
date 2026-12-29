; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:2485 */
; /* opts: /ml /m3 */
; EDITOPT.ASM: the commands that change options

	locals
	include EDIT.INC

	extrn	LoadEdit:far

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:EDITDATA, ss:DGROUP
	public	SetAutoIndent, SetAutoOutdent, SetCursorThroughTabMode, SetInsertMode
	public	SetOptimalFillMode, SetTabbingMode, ToggleAutoIndent, ToggleAutoOutdent
	public	ToggleCursorThroughTabMode, ToggleInsert, ToggleOptimalFillMode, ToggleTabbingMode

ToggleInsert	proc	far
	EDITPROC
	xor	win.options, INSERT_MODE
	LEAVEPROC
ToggleInsert	endp

; What it does is to clear it
SetInsertMode	proc	far
	EDITPROC
	and	win.options, not INSERT_MODE
	LEAVEPROC
SetInsertMode	endp

ToggleAutoIndent	proc	far
	EDITPROC
	xor	win.options, AUTO_INDENT
	LEAVEPROC
ToggleAutoIndent	endp

SetAutoIndent	proc	far
	EDITPROC
	or	win.options, AUTO_INDENT
	LEAVEPROC
SetAutoIndent	endp

ToggleAutoOutdent	proc	far
	EDITPROC
	xor	win.options, AUTO_OUTDENT
	LEAVEPROC
ToggleAutoOutdent	endp

SetAutoOutdent	proc	far
	EDITPROC
	or	win.options, AUTO_OUTDENT
	LEAVEPROC
SetAutoOutdent	endp

ToggleTabbingMode	proc	far
	EDITPROC
	xor	win.options, TAB_MODE
	LEAVEPROC
ToggleTabbingMode	endp

SetTabbingMode	proc	far
	EDITPROC
	or	win.options, TAB_MODE
	LEAVEPROC
SetTabbingMode	endp

ToggleOptimalFillMode	proc	far
	EDITPROC
	xor	win.options, OPTIMAL_FILL
	LEAVEPROC
ToggleOptimalFillMode	endp

SetOptimalFillMode	proc	far
	EDITPROC
	or	win.options, OPTIMAL_FILL
	LEAVEPROC
SetOptimalFillMode	endp

ToggleCursorThroughTabMode	proc	far
	EDITPROC
	xor	win.options, CURSOR_IN_TABS
	LEAVEPROC
ToggleCursorThroughTabMode	endp

SetCursorThroughTabMode	proc	far
	EDITPROC
	or	win.options, CURSOR_IN_TABS
	LEAVEPROC
SetCursorThroughTabMode	endp

EDIT2_TEXT	ends
	end
