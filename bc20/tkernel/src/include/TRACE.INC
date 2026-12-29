; TM_NUMBER, TM_ARG_BYTES: the two words a call of TRACE_MESSAGE reserves below its arguments and
; writes through BP: the message's number, and the bytes of arguments pushed before.
TM_NUMBER	equ	2
TM_ARG_BYTES	equ	4
; TRACE: message TM_x printed; its arguments, ARGBYTES bytes, have been pushed and are taken away.
TRACE	macro	message, argbytes
	sub	sp, 4
	push	bp
	mov	bp, sp
	mov	word ptr [bp+TM_ARG_BYTES], argbytes+0
	mov	word ptr [bp+TM_NUMBER], message
	pop	bp
	call	far ptr TRACE_MESSAGE
	add	sp, 4+argbytes+0
	endm
