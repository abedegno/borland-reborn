	.286p
	locals

O089	segment byte public 'CODE'
	assume	cs:O089
O089	ends

G379F7	segment byte public 'CODE'
	db	69h, 4, 8Fh, 9, 0, 0, 0, 0, 0	;@379F7
G379F7	ends

O090	segment para public 'CODE'
	assume	cs:O090
O090	ends
	end