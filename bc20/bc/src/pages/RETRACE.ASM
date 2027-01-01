; /* target: ovr339 */
; /* place: PAGEINIT_TEXT ovr339:001F */
; /* opts: /mu */
; /* in 3.0: 70 at 1211 */
; RETRACE.ASM: against the snow of a CGA the screen library writes only during a retrace, which is slow
;
; int waitForRetrace(char how)	0: never, 1: always, 2: when the adapter needs it. Returns what it was. Without effect on
;				an adapter that needs nothing
; int retraceNow(void)		the present state
	include	PAGES.INC

AS_NEEDED	equ	2
how	equ	<byte ptr [bp+6]>

PAGEINIT_TEXT	segment	byte public 'CODE'
	assume	cs:PAGEINIT_TEXT, ds:DGROUP
	public	waitForRetrace, retraceNow

waitForRetrace	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	mov	ax, word ptr snow	; and snowPossible
	or	ah, ah
	je	@@leave
	mov	bl, how
	cmp	bl, AS_NEEDED
	je	@@asNeeded
	mov	snow, bl
	jmp	short @@leave
@@asNeeded:
	mov	snow, ah
@@leave:
	sub	ah, ah
	pop	bp
	ret	2
waitForRetrace	endp

retraceNow	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	mov	al, snow
	sub	ah, ah
	pop	bp
	ret
retraceNow	endp

PAGEINIT_TEXT	ends
	end
