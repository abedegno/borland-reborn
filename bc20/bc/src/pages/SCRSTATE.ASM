; /* target: ovr339 */
; /* place: PAGEINIT_TEXT ovr339:0000 */
; /* opts: /mu */
; /* in 3.0: 70 at 11F2 */
; SCRSTATE.ASM: void getScreenState(videoState far *state): what the adapter does now. The segment of state can be a handle
	include	PAGES.INC
	extrn	handleAddress:far, identifyVideo:far

PAGEINIT_TEXT	segment	byte public 'CODE'
	assume	cs:PAGEINIT_TEXT, ds:DGROUP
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

PAGEINIT_TEXT	ends
	end
