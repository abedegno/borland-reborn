; KEYTABLE.INC: a table of keys for the editor engine: EDITKEYS.ASM has the default one, and TEMC makes others. It is a
; KEYTABLE, the lists of keys, the macros and the pairs. The offsets are from the beginning of the table.

KEYTABLE	struc
keySize		dw	?
keyPairs	dw	?		; offset of the PAIRs, for MCMD_MATCH_PAIR_RIGHT
wordChars	db	32 dup (?)	; a set: the characters of a word. Character 0 is the top bit of the first byte
ifndef	BC30
commandKeys	db	32 dup (?)	; and the keys in the first list
endif
keyOffset	dw	?		; the lists: this and the next word for each
keyCount	dw	?
KEYTABLE	ends

ifdef	BC30
KEYENTRY	struc
keyCode		dw	0		; as the IDE gives it: a character, or a number with a high byte
keyMacro	dw	0		; offset
KEYENTRY	ends
else
KEYENTRY	struc
keyChar		db	0		; a character; in the list of the keys without one the second byte from the BIOS
keyShift	db	0		; SAME_
keyMacro	dw	0		; offset
KEYENTRY	ends
SAME_CTRL	equ	1		; of the keys after the first: Ctrl and the letter is the same as the letter
SAME_CASE	equ	2
endif

PAIR		struc			; characters that go together
pairKind	db	0		; NESTED for brackets, 0 for comments and quotes, LAST_PAIR
pairOpen1	db	0		; one character or two
pairOpen2	db	0
pairClose1	db	0
pairClose2	db	0
PAIR		ends
NESTED		equ	1		; such pairs can be inside of each other
LAST_PAIR	equ	2		; the end of the list
