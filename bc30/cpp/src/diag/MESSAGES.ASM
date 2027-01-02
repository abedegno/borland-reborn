; segment: 14 at 0000
; in BCC: 6 at 0000
; in the IDE: 104 at 0000
; only data
; opts: /ml
; MESSAGES.ASM: the texts of the messages, in a segment of their own. It begins with a table of their offsets, 0 for a number
; that is not used.

MESSAGES_TEXT	segment	para public 'CODE'
		public	MESSAGES
MESSAGES	label	word

message		macro	number, text
		dw	text_&number
		endm
same_as		macro	number, other
		dw	text_&other
		endm
tail_of		macro	number, other, skip	; the other text without its first characters
		dw	text_&other+skip
		endm
unused		macro	number
		dw	0
		endm
		include	MESSAGES.INC

message		macro	number, text
text_&number	db	text, 0
		endm
same_as		macro	number, other
		endm
tail_of		macro	number, other, skip
		endm
unused		macro	number
		endm
		include	MESSAGES.INC
MESSAGES_TEXT	ends
		end
