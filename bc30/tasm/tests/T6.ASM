; T6.ASM: MASM mode of 3.0: VERSION, the simplified directives, a USE32 segment, errors in the new statements
	version	M510
	.model	medium, c
	.386
	.stack	200h
	.data
items	dw	10 dup (1, 2 dup (?))
text	db	'text', 0
	.data?
room	db	100 dup (?)
	version	T300
	.code
	.startup
	push	1234h
	pushad
	mov	eax, dword ptr items[bx+si*1]
	lea	ecx, [eax+ecx*4+12345678h]
	jc	far_away
	retcode
work	proc	far uses si di, first:word, second:far ptr byte
	local	buffer[10]:byte, count:word = LOCALSIZE
	mov	cx, LOCALSIZE
	les	di, second
	rep	stosb
	ret
work	endp
	call	work c, ax, ds dx
	db	200 dup (90h)
far_away:
	.exit	0
flat32	segment	para public use32 'CODE'
	mov	eax, [ebx+8]
	jmp	short $
	call	word ptr ds:[10h]
flat32	ends
; errors and warnings
	tblptr
	call	bx method nothing:else
	mov	ax, undefinedname
	version	X999
	enum	BAD { a, b
	}
	record
	mov	al, 300h
	goto	nowhere
	end
