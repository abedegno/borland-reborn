; /* target: ovr339 */
; /* place: PAGES_TEXT ovr339:0000 */
; /* opts: /mu */
; SCRSTATE.ASM: void getScreenState(videoState far *state): what the adapter does now. The segment of state can be a handle
	include	PAGES.INC
	extrn	handleAddress:far, identifyVideo:far

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	getScreenState

getScreenState	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	push	word ptr [bp+8]
	call	handleAddress
	add	ax, [bp+6]
	push	dx
	push	ax
	call	identifyVideo
	pop	bp
	ret	4
getScreenState	endp

PAGES_TEXT	ends
	end
