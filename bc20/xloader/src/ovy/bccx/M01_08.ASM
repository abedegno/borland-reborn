	.286p
	locals
C0B400	group	Y0B400
C0B450	group	Y0B450
C0B4F0	group	Y0B4F0
C0B6A0	group	Y0B6A0
C0B6C0	group	Y0B6C0
C0B6D0	group	Y0B6D0
C0B6E0	group	Y0B6E0
C0B730	group	Y0B730
C0BD20	group	Y0BD20

F0B350	segment byte public 'CODE'
	assume	cs:F0B350
F0B350	ends

F0B350	segment byte public 'CODE'
	assume	cs:F0B350
F0B350	ends
F0B3E0	segment byte public 'CODE'
	assume	cs:F0B3E0
	db	8 dup (0)	;@0B3E8
BCC_SEG_46:	push	si	;@0B3F0
	inc	sp	;@0B3F1
	dec	cx	;@0B3F2
	push	bx	;@0B3F3
	dec	bx	;@0B3F4
	add	byte ptr [bx+si], al	;@0B3F5
	add	byte ptr [bx+si], al	;@0B3F7
	add	byte ptr [bx+si], al	;@0B3F9
	add	byte ptr [bx+si], al	;@0B3FB
	add	byte ptr [bx+si], al	;@0B3FD
	add	byte ptr [bx+si], al	;@0B3FF
F0B3E0	ends

Y0B400	segment byte public 'CODE'
	assume	cs:C0B400
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0FFh, 0FFh	;@0B401
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0B400	ends

Y0B450	segment byte public 'CODE'
	assume	cs:C0B450
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@0B450
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0FFh, 0FFh, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0A0h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 93h, 0, 0, 0, 0, 0, 0, 0, 93h
	db	0, 0, 0FFh, 0FFh, 0, 0, 0, 92h, 0, 0, 0FFh, 0FFh, 0, 0, 0, 92h
	db	0, 0, 0, 0, 0, 0, 0, 93h, 0, 0, 0, 0, 0, 0, 0, 93h, 0, 0, 0, 0
	db	0
Y0B450	ends

Y0B4F0	segment byte public 'CODE'
	assume	cs:C0B4F0
	db	0, 0, 0E9h, 4Eh, 3Fh, 0, 16h, 52h, 84h, 'Q6R', 16h, 'R-R', 0Eh	;@0B4F0
	db	50h, 0CFh, 4Fh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 80h, 2, 1Fh
	db	0, 0Ch, 0, 8Fh, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
BCC_SEG_50	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'VDISK FAKE'	;@0B5E0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 2Eh, 0FFh, 2Eh, 2Fh
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1Fh, 0, 18h, 4, 1, 0, 0
	db	0, 2Fh, 0, 3Fh, 5, 1, 0, 8, 0, 3Fh, 0, 76h, 52h, 1, 0, 0Fh, 0
	db	4Fh, 0, 0E0h, 0, 1, 0, 6, 0, 5Fh, 0, 0DFh, 1, 1, 0, 0, 0, 6Fh
	db	0, 0D4h, 1, 1, 0, 0Fh, 0, 7Fh, 0, 5Bh, 1, 1, 0, 4, 0, 8Fh, 0, 0E6h
	db	17h, 1, 0, 0Bh, 0, 9Fh, 0, 0BDh, 1Fh, 1, 0, 6, 0, 0AFh, 0, 0A6h
	db	6, 1, 0, 0Dh, 0, 0BFh, 0, 78h, 0, 1, 0, 6, 0, 0CFh, 0, 0D8h, 1
	db	1, 0, 8, 0, 0DFh, 0, 0CEh, 1, 1, 0, 8, 0, 0EFh, 0, 8Ah, 0, 1, 0
	db	0Eh, 0
	db	0FFh	;@0B6A0
Y0B4F0	ends

Y0B6A0	segment byte public 'CODE'
	assume	cs:C0B6A0
	db	0, 2Bh, 1, 1, 0, 0Ah, 0, 0Fh, 1, 0B5h, 0, 1, 0, 0Bh, 0, 1Fh, 1	;@0B6A1
	db	61h, 0, 1, 0, 5, 0, 3Fh, 1, 0Dh, 0, 1, 0, 1, 0
Y0B6A0	ends

Y0B6C0	segment byte public 'CODE'
	assume	cs:C0B6C0
	db	3Fh, 1, 27h, 0, 1, 0, 0Dh, 0, 4Fh, 1, 0B9h, 2, 1, 0, 7, 0	;@0B6C0
Y0B6C0	ends

Y0B6D0	segment byte public 'CODE'
	assume	cs:C0B6D0
	db	5Fh, 1, 7Ch, 0, 1, 0, 9, 0, 6Fh, 1, 36h, 0, 1, 0, 0Ch, 0	;@0B6D0
Y0B6D0	ends

Y0B6E0	segment byte public 'CODE'
	assume	cs:C0B6E0
	db	7Fh, 1, 24h, 0, 1, 0, 6, 0, 8Fh, 1, 23h, 0, 1, 0, 4, 0, 0AFh, 1	;@0B6E0
	db	3, 0, 1, 0, 3, 0, 0AFh, 1, 64h, 0, 1, 0, 3, 0, 0BFh, 1, 5Eh, 0
	db	1, 0, 4, 0, 0CFh, 1, 38h, 0, 1, 0, 0Eh, 0, 0DFh, 1, 9Bh, 0, 1
	db	0, 8, 0, 0EFh, 1, 30h, 0, 1, 0, 0Bh, 0, 0FFh, 1, 23h, 0, 1, 0
	db	0, 0, 0Fh, 2, 22h, 0, 1, 0, 3, 0
Y0B6E0	ends

Y0B730	segment byte public 'CODE'
	assume	cs:C0B730
	db	1Fh, 2, 22h, 0, 1, 0, 2, 0, 2Fh, 2, 89h, 0, 1, 0, 2, 0, 3Fh, 2	;@0B730
	db	2Ah, 0, 1, 0, 9, 0, 4Fh, 2, 74h, 0, 1, 0, 0Ah, 0, 5Fh, 2, 1Fh
	db	0, 1, 0, 4, 0, 6Fh, 2, 57h, 0, 1, 0, 0Fh, 0, 7Fh, 2, 2Dh, 0, 1
	db	0, 7, 0, 8Fh, 2, 2Dh, 0, 1, 0, 0Dh, 0, 9Fh, 2, 93h, 2, 1, 0, 0Dh
	db	0, 0AFh, 2, 0E5h, 0, 1, 0, 3, 0, 0BFh, 2, 33h, 0, 1, 0, 5, 0, 0CFh
	db	2, 24h, 1, 1, 0, 3, 0, 0DFh, 2, 83h, 0, 1, 0, 4, 0, 0EFh, 2, 58h
	db	0, 1, 0, 3, 0, 0FFh, 2, 98h, 0, 1, 0, 8, 0, 17h, 3, 0, 0, 0, 0
	db	0, 0, 17h, 3, 30h, 8, 0, 0, 0, 0, 27h, 3, 0FFh, 0FFh, 4, 0, 0
	db	0, 37h, 3, 0FFh, 0FFh, 4, 0, 0, 0, 47h, 3, 0FFh, 0FFh, 4, 0, 0
	db	0, 67h, 3, 0FFh, 0FFh, 4, 0, 0, 0, 67h, 3, 0FFh, 0FFh, 4, 0, 0
	db	0, 77h, 3, 0FFh, 0FFh, 4, 0, 0, 0, 8Fh, 3, 10h, 0, 1, 0, 0, 0
	db	9Fh, 3, 43h, 0, 3, 0, 0, 0, 0AFh, 3, 9Dh, 0, 3, 0, 0, 0, 0BFh
	db	3, 9Dh, 0, 3, 0, 0, 0, 0CFh, 3, 2Fh, 0, 3, 0, 0, 0, 0DFh, 3, 6Bh
	db	0, 3, 0, 0, 0, 0EFh, 3, 2Fh, 0, 3, 0, 0, 0, 0FFh, 3, 3Eh, 0, 3
	db	0, 0, 0, 0Fh, 4, 66h, 0, 3, 0, 0, 0, 1Fh, 4, 39h, 0, 3, 0, 0, 0
	db	2Fh, 4, 25h, 0, 3, 0, 0, 0, 3Fh, 4, 34h, 0, 3, 0, 0, 0, 4Fh, 4
	db	2Fh, 0, 3, 0, 0, 0, 5Fh, 4, 25h, 0, 3, 0, 0, 0, 6Fh, 4, 2Ah, 0
	db	3, 0, 0, 0, 7Fh, 4, 39h, 0, 3, 0, 0, 0, 8Fh, 4, 0F7h, 0, 3, 0
	db	0, 0, 9Fh, 4, 48h, 0, 3, 0, 0, 0, 0AFh, 4, 39h, 0, 3, 0, 0, 0
	db	0BFh, 4, 48h, 0, 3, 0, 0, 0, 0CFh, 4, 34h, 0, 3, 0, 0, 0, 0DFh
	db	4, 39h, 0, 3, 0, 0, 0, 0EFh, 4, 48h, 0, 3, 0, 0, 0, 0FFh, 4, 25h
	db	0, 3, 0, 0, 0, 0Fh, 5, 2Ah, 0, 3, 0, 0, 0, 1Fh, 5, 2Ah, 0, 3, 0
	db	0, 0, 2Fh, 5, 57h, 0, 3, 0, 0, 0, 3Fh, 5, 2Ah, 0, 3, 0, 0, 0, 4Fh
	db	5, 39h, 0, 3, 0, 0, 0, 5Fh, 5, 5Ch, 0, 3, 0, 0, 0, 6Fh, 5, 43h
	db	0, 3, 0, 0, 0, 7Fh, 5, 39h, 0, 3, 0, 0, 0, 8Fh, 5, 2Fh, 0, 3, 0
	db	0, 0, 9Fh, 5, 34h, 0, 3, 0, 0, 0, 0AFh, 5, 52h, 0, 3, 0, 0, 0
	db	0BFh, 5, 3Eh, 0, 3, 0, 0, 0, 0CFh, 5, 0D9h, 0, 3, 0, 0, 0, 0DFh
	db	5, 39h, 0, 3, 0, 0, 0, 0EFh, 5, 39h, 0, 3, 0, 0, 0, 0FFh, 5, 20h
	db	0, 3, 0, 0, 0, 0Fh, 6, 20h, 0, 3, 0, 0, 0, 1Fh, 6, 2Fh, 0, 3, 0
	db	0, 0, 2Fh, 6, 34h, 0, 3, 0, 0, 0, 3Fh, 6, 25h, 0, 3, 0, 0, 0, 4Fh
	db	6, 7Ah, 0, 3, 0, 0, 0, 5Fh, 6, 34h, 0, 3, 0, 0, 0, 6Fh, 6, 0E3h
	db	0, 3, 0, 0, 0, 7Fh, 6, 2Fh, 0, 3, 0, 0, 0, 8Fh, 6, 57h, 0, 3, 0
	db	0, 0, 9Fh, 6, 25h, 0, 3, 0, 0, 0, 0AFh, 6, 57h, 0, 3, 0, 0, 0
	db	0BFh, 6, 6Bh, 0, 3, 0, 0, 0, 0CFh, 6, 5Ch, 0, 3, 0, 0, 0, 0DFh
	db	6, 39h, 0, 3, 0, 0, 0, 0EFh, 6, 48h, 0, 3, 0, 0, 0, 0FFh, 6, 4Dh
	db	0, 3, 0, 0, 0, 0Fh, 7, 25h, 0, 3, 0, 0, 0, 1Fh, 7, 25h, 0, 3, 0
	db	0, 0, 2Fh, 7, 25h, 0, 3, 0, 0, 0, 3Fh, 7, 2Fh, 0, 3, 0, 0, 0, 4Fh
	db	7, 2Ah, 0, 3, 0, 0, 0, 5Fh, 7, 48h, 0, 3, 0, 0, 0, 6Fh, 7, 39h
	db	0, 3, 0, 0, 0, 7Fh, 7, 43h, 0, 3, 0, 0, 0, 8Fh, 7, 48h, 0, 3, 0
	db	0, 0, 9Fh, 7, 84h, 0, 3, 0, 0, 0, 0AFh, 7, 39h, 0, 3, 0, 0, 0
	db	0BFh, 7, 48h, 0, 3, 0, 0, 0, 0CFh, 7, 25h, 0, 3, 0, 0, 0, 0DFh
	db	7, 39h, 0, 3, 0, 0, 0, 0EFh, 7, 2Ah, 0, 3, 0, 0, 0, 0FFh, 7, 2Fh
	db	0, 3, 0, 0, 0, 0Fh, 8, 57h, 0, 3, 0, 0, 0, 1Fh, 8, 66h, 0, 3, 0
	db	0, 0, 2Fh, 8, 2Ah, 0, 3, 0, 0, 0, 3Fh, 8, 39h, 0, 3, 0, 0, 0, 4Fh
	db	8, 93h, 0, 3, 0, 0, 0, 5Fh, 8, 2Fh, 0, 3, 0, 0, 0, 6Fh, 8, 6Bh
	db	0, 3, 0, 0, 0, 7Fh, 8, 4Dh, 0, 3, 0, 0, 0, 8Fh, 8, 25h, 0, 3, 0
	db	0, 0, 9Fh, 8, 84h, 0, 3, 0, 0, 0, 0AFh, 8, 3Eh, 0, 3, 0, 0, 0
	db	0BFh, 8, 25h, 0, 3, 0, 0, 0, 0CFh, 8, 2Fh, 0, 3, 0, 0, 0, 0DFh
	db	8, 25h, 0, 3, 0, 0, 0, 0EFh, 8, 20h, 0, 3, 0, 0, 0, 0FFh, 8, 61h
	db	0, 3, 0, 0, 0, 0Fh, 9, 20h, 0, 3, 0, 0, 0, 1Fh, 9, 6Bh, 0, 3, 0
	db	0, 0, 2Fh, 9, 6Bh, 0, 3, 0, 0, 0, 3Fh, 9, 84h, 0, 3, 0, 0, 0, 4Fh
	db	9, 39h, 0, 3, 0, 0, 0, 5Fh, 9, 57h, 0, 3, 0, 0, 0, 6Fh, 9, 2Fh
	db	0, 3, 0, 0, 0, 7Fh, 9, 20h, 0, 3, 0, 0, 0, 8Fh, 9, 2Fh, 0, 3, 0
	db	0, 0, 9Fh, 9, 2Ah, 0, 3, 0, 0, 0, 0AFh, 9, 6Bh, 0, 3, 0, 0, 0
	db	0BFh, 9, 25h, 0, 3, 0, 0, 0, 0CFh, 9, 61h, 0, 3, 0, 0, 0, 0DFh
	db	9, 2Fh, 0, 3, 0, 0, 0, 0EFh, 9, 34h, 0, 3, 0, 0, 0, 0FFh, 9, 84h
	db	0, 3, 0, 0, 0, 0Fh, 0Ah, 3Eh, 0, 3, 0, 0, 0, 1Fh, 0Ah, 34h, 0
	db	3, 0, 0, 0, 2Fh, 0Ah, 61h, 0, 3, 0, 0, 0, 3Fh, 0Ah, 25h, 0, 3
	db	0, 0, 0, 4Fh, 0Ah, 25h, 0, 3, 0, 0, 0, 5Fh, 0Ah, 25h, 0, 3, 0
	db	0, 0, 6Fh, 0Ah, 43h, 0, 3, 0, 0, 0, 7Fh, 0Ah, 52h, 0, 3, 0, 0
	db	0, 8Fh, 0Ah, 2Ah, 0, 3, 0, 0, 0, 9Fh, 0Ah, 48h, 0, 3, 0, 0, 0
	db	0AFh, 0Ah, 2Fh, 0, 3, 0, 0, 0, 0BFh, 0Ah, 2Fh, 0, 3, 0, 0, 0, 0CFh
	db	0Ah, 39h, 0, 3, 0, 0, 0, 0DFh, 0Ah, 25h, 0, 3, 0, 0, 0, 0EFh, 0Ah
	db	25h, 0, 3, 0, 0, 0, 0FFh, 0Ah, 20h, 0, 3, 0, 0, 0, 0Fh, 0Bh, 25h
	db	0, 3, 0, 0, 0, 1Fh, 0Bh, 2Ah, 0, 3, 0, 0, 0, 2Fh, 0Bh, 39h, 0
	db	3, 0, 0, 0, 3Fh, 0Bh, 25h, 0, 3, 0, 0, 0, 4Fh, 0Bh, 84h, 0, 3
	db	0, 0, 0, 5Fh, 0Bh, 61h, 0, 3, 0, 0, 0, 6Fh, 0Bh, 2Ah, 0, 3, 0
	db	0, 0, 7Fh, 0Bh, 3Eh, 0, 3, 0, 0, 0, 87h, 0Bh, 4, 0A0h, 0, 0, 0
	db	0, 97h, 0Bh, 5, 0, 4, 0, 6, 0, 0A7h, 0Bh, 9, 0, 4, 0, 0Ah, 0, 0B7h
	db	0Bh, 0FFh, 0FFh, 4, 0, 0, 0, 0CFh, 0Bh, 4, 0, 1, 0, 4, 0, 'bccx.exe'
	db	0, 0, 0, 62h, 1Eh, 1, 0C7h, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 70h, 34h, 0, 0, 0A9h, 18h, 2Ah
	db	1, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
DECLARE_VARIABLE:	int	3Fh	;@0BC50
	dw	930h	;@0BC52
	db	0
DECLARE_FUNCTION:	int	3Fh	;@0BC55
	dw	687h	;@0BC57
	db	0
SET_FUNCTION_SYMBOL_TYPE:	int	3Fh	;@0BC5A
	dw	31Eh	;@0BC5C
	db	0
PARSE_EXTERNAL_DECLARATIONS:	int	3Fh	;@0BC5F
	dw	17BFh	;@0BC61
	db	0
PARSE_DECL_INITIALIZER:	int	3Fh	;@0BC64
	dw	1125h	;@0BC66
	db	0
MERGE_FUNCTION_DECLARATION:	int	3Fh	;@0BC69
	dw	435h	;@0BC6B
	db	0
DECLARE_TYPEDEF:	int	3Fh	;@0BC6E
	dw	784h	;@0BC70
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 50h, 4Eh	;@0BC73
	db	0, 0, 33h, 5, 20h, 0, 19h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0
IS_BASED_NEAR_PTR:	int	3Fh	;@0BCA0
	dw	271h	;@0BCA2
	db	0
STRING_LITERAL_STORAGE:	int	3Fh	;@0BCA5
	dw	3B9h	;@0BCA7
	db	0
STORAGE_INTRINSIC_NUMBER:	int	3Fh	;@0BCAA
	dw	0	;@0BCAC
	db	0
SET_STORAGE_SEGMENT_FLAG_8:	int	3Fh	;@0BCAF
	dw	203h	;@0BCB1
	db	0
STORAGE_SEGMENT:	int	3Fh	;@0BCB4
	dw	2Ah	;@0BCB6
	db	0
STORAGE_TYPE_CLASS:	int	3Fh	;@0BCB9
	dw	0D7h	;@0BCBB
	db	0
DECLARE_RUNTIME_SYMBOL:	int	3Fh	;@0BCBE
	dw	31Bh	;@0BCC0
	db	0
BASIC_TYPE_FOR_KIND:	int	3Fh	;@0BCC3
	dw	2EBh	;@0BCC5
	db	0
TEMP_STORAGE_FOR_TYPE:	int	3Fh	;@0BCC8
	dw	514h	;@0BCCA
	db	0
STORAGE_IDENTITY:	int	3Fh	;@0BCCD
	dw	529h	;@0BCCF
	db	0
SET_STORAGE_FLAG_20:	int	3Fh	;@0BCD2
	dw	177h	;@0BCD4
	db	0
TYPE_CLASS_BYTE:	int	3Fh	;@0BCD7
	dw	75h	;@0BCD9
	db	0
STORAGE_FIRST_WORD:	int	3Fh	;@0BCDC
	dw	14Fh	;@0BCDE
	db	0
TYPE_ATTR_BYTE_0B:	int	3Fh	;@0BCE1
	dw	2C8h	;@0BCE3
	db	0
SET_STORAGE_ARG_COUNT:	int	3Fh	;@0BCE6
	dw	1A5h	;@0BCE8
	db	0
NEAR_PTR_SUBKIND:	int	3Fh	;@0BCEB
	dw	295h	;@0BCED
	db	0
TYPE_ATTR_BYTE_0C:	int	3Fh	;@0BCF0
	dw	2B4h	;@0BCF2
	db	0
PARAMETER_COUNT:	int	3Fh	;@0BCF5
	dw	3C7h	;@0BCF7
	db	0
IS_STRING_LITERAL_STORAGE:	int	3Fh	;@0BCFA
	dw	39Dh	;@0BCFC
	db	0
SET_STORAGE_SEGMENT:	int	3Fh	;@0BCFF
	dw	1D4h	;@0BD01
	db	0
SET_STORAGE_FIRST_WORD:	int	3Fh	;@0BD04
	dw	244h	;@0BD06
	db	0
SYMBOL_CATEGORY:	int	3Fh	;@0BD09
	dw	54h	;@0BD0B
	db	0
SYMBOL_TYPE_OF_STORAGE:	int	3Fh	;@0BD0E
	dw	302h	;@0BD10
	db	0
STORAGE_TYPE_SIZE:	int	3Fh	;@0BD13
	dw	2DCh	;@0BD15
	db	0
MAKE_ADDRESS_OF_TYPED:	int	3Fh	;@0BD18
	dw	45Fh	;@0BD1A
	db	0
	db	0, 0, 0	;@0BD1D
Y0B730	ends

Y0BD20	segment byte public 'CODE'
	assume	cs:C0BD20
	db	0CDh, 3Fh, 0, 0, 0B0h, 53h, 0, 0, 2Ch, 6, 80h, 0, 19h, 0, 0, 0	;@0BD20
Y0BD20	ends
	end
