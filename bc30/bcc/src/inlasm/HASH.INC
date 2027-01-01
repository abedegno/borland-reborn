; HASH.INC: macros for a table of words, for find_in_table in INLINASM.ASM.
;	hash_table NAME, 16	the beginning. The number of chains is a power of 2.
;	word_entry <MOV>	a word; what belongs to it stands behind it
;	end_hash_table		the end
; The table begins with a mask for twice the hash, and the first entry of each chain. An entry is the address of the next one in its
; chain or 0, the length of the word, and the word in capital letters. The hash is the sum of its characters, each less 1.
; A new entry becomes the first of its chain: so the words that are defined last are found first.

hash_table	macro	name, chains
name		label	word
hash_chains	=	chains
		dw	chains*2 - 2
hash_heads	label	word
		dw	chains dup (0)
chain_number	=	0
		rept	chains
		set_chain	%chain_number, 0
chain_number	=	chain_number + 1
		endm
		endm

set_chain	macro	number, place
chain_&number	=	place
		endm

word_entry	macro	word
hash_sum	=	0
word_length	=	0
		irpc	char, <word>
hash_sum	=	hash_sum + '&char' - 1
word_length	=	word_length + 1
		endm
		add_to_chain	%(hash_sum and (hash_chains - 1))
		db	word_length, '&word'
		endm

add_to_chain	macro	number
		local	entry
entry		label	word
	if chain_&number eq 0
		dw	0
	else
		dw	hash_heads + chain_&number
	endif
chain_&number	=	offset entry - offset hash_heads
		endm

; fills in the chains
end_hash_table	macro
		local	table_end
table_end	label	byte
		org	hash_heads
chain_number	=	0
		rept	hash_chains
		put_chain	%chain_number
chain_number	=	chain_number + 1
		endm
		org	table_end
		endm

put_chain	macro	number
		dw	hash_heads + chain_&number
		endm
