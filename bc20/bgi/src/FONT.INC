; FONT.INC: the drivers' own letters, 8 x 8 pixels, for 'A' to 'z'; the other characters are the BIOS's.
letters	db	38h, 6Ch, 0C6h, 0C6h, 0FEh, 0C6h, 0C6h, 0	; A
		db	0FCh, 0C6h, 0C6h, 0FCh, 0C6h, 0C6h, 0FCh, 0; B
		db	7Ch, 0C6h, 0C6h, 0C0h, 0C0h, 0C6h, 7Ch, 0; C
		db	0F8h, 0CCh, 0C6h, 0C6h, 0C6h, 0CCh, 0F8h, 0; D
		db	0FEh, 0C0h, 0C0h, 0FCh, 0C0h, 0C0h, 0FEh, 0; E
		db	0FEh, 0C0h, 0C0h, 0FCh, 0C0h, 0C0h, 0C0h, 0; F
		db	7Ch, 0C6h, 0C0h, 0CEh, 0C6h, 0C6h, 7Eh, 0; G
		db	0C6h, 0C6h, 0C6h, 0FEh, 0C6h, 0C6h, 0C6h, 0; H
		db	78h, 30h, 30h, 30h, 30h, 30h, 78h, 0	; I
		db	1Eh, 6, 6, 6, 0C6h, 0C6h, 7Ch, 0	; J
		db	0C6h, 0CCh, 0D8h, 0F0h, 0D8h, 0CCh, 0C6h, 0; K
		db	0C0h, 0C0h, 0C0h, 0C0h, 0C0h, 0C0h, 0FEh, 0; L
		db	0C6h, 0EEh, 0FEh, 0D6h, 0C6h, 0C6h, 0C6h, 0; M
		db	0C6h, 0E6h, 0F6h, 0DEh, 0CEh, 0C6h, 0C6h, 0; N
		db	7Ch, 0C6h, 0C6h, 0C6h, 0C6h, 0C6h, 7Ch, 0; O
		db	0FCh, 0C6h, 0C6h, 0FCh, 0C0h, 0C0h, 0C0h, 0; P
		db	7Ch, 0C6h, 0C6h, 0C6h, 0C6h, 0C6h, 7Ch, 6; Q
		db	0FCh, 0C6h, 0C6h, 0FCh, 0C6h, 0C6h, 0C6h, 0; R
		db	78h, 0CCh, 60h, 30h, 18h, 0CCh, 78h, 0	; S
		db	0FCh, 30h, 30h, 30h, 30h, 30h, 30h, 0	; T
		db	0C6h, 0C6h, 0C6h, 0C6h, 0C6h, 0C6h, 7Ch, 0; U
		db	0C6h, 0C6h, 0C6h, 0C6h, 0C6h, 6Ch, 38h, 0; V
		db	0C6h, 0C6h, 0C6h, 0D6h, 0FEh, 0EEh, 0C6h, 0; W
		db	0C6h, 0C6h, 6Ch, 38h, 6Ch, 0C6h, 0C6h, 0; X
		db	0C3h, 0C3h, 66h, 3Ch, 18h, 18h, 18h, 0	; Y
		db	0FEh, 0Ch, 18h, 30h, 60h, 0C0h, 0FEh, 0	; Z
		db	3Ch, 30h, 30h, 30h, 30h, 30h, 3Ch, 0	; [
		db	0C0h, 60h, 30h, 18h, 0Ch, 6, 3, 0	; \
		db	3Ch, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch, 3Ch, 0	; ]
		db	0, 38h, 6Ch, 0C6h, 0, 0, 0, 0		; ^
		db	0, 0, 0, 0, 0, 0, 0, 0FFh		; _
		db	30h, 30h, 18h, 0, 0, 0, 0, 0		; `
		db	0, 0, 7Ch, 6, 7Eh, 0C6h, 7Eh, 0		; a
		db	0C0h, 0C0h, 0FCh, 0C6h, 0C6h, 0E6h, 0DCh, 0; b
		db	0, 0, 7Ch, 0C6h, 0C0h, 0C0h, 7Eh, 0	; c
		db	6, 6, 7Eh, 0C6h, 0C6h, 0CEh, 76h, 0	; d
		db	0, 0, 7Ch, 0C6h, 0FEh, 0C0h, 7Eh, 0	; e
		db	1Eh, 30h, 7Ch, 30h, 30h, 30h, 30h, 0	; f
		db	0, 0, 7Eh, 0C6h, 0CEh, 76h, 6, 7Ch	; g
		db	0C0h, 0C0h, 0FCh, 0C6h, 0C6h, 0C6h, 0C6h, 0; h
		db	18h, 0, 38h, 18h, 18h, 18h, 3Ch, 0	; i
		db	18h, 0, 38h, 18h, 18h, 18h, 18h, 0F0h	; j
		db	0C0h, 0C0h, 0CCh, 0D8h, 0F0h, 0D8h, 0CCh, 0; k
		db	38h, 18h, 18h, 18h, 18h, 18h, 3Ch, 0	; l
		db	0, 0, 0CCh, 0FEh, 0D6h, 0C6h, 0C6h, 0	; m
		db	0, 0, 0FCh, 0C6h, 0C6h, 0C6h, 0C6h, 0	; n
		db	0, 0, 7Ch, 0C6h, 0C6h, 0C6h, 7Ch, 0	; o
		db	0, 0, 0FCh, 0C6h, 0C6h, 0E6h, 0DCh, 0C0h; p
		db	0, 0, 7Eh, 0C6h, 0C6h, 0CEh, 76h, 6	; q
		db	0, 0, 6Eh, 70h, 60h, 60h, 60h, 0	; r
		db	0, 0, 7Ch, 0C0h, 7Ch, 6, 0FCh, 0	; s
		db	30h, 30h, 7Ch, 30h, 30h, 30h, 1Ch, 0	; t
		db	0, 0, 0C6h, 0C6h, 0C6h, 0C6h, 7Eh, 0	; u
		db	0, 0, 0C6h, 0C6h, 0C6h, 6Ch, 38h, 0	; v
		db	0, 0, 0C6h, 0C6h, 0D6h, 0FEh, 6Ch, 0	; w
		db	0, 0, 0C6h, 6Ch, 38h, 6Ch, 0C6h, 0	; x
		db	0, 0, 0C6h, 0C6h, 0CEh, 76h, 6, 7Ch	; y
		db	0, 0, 0FCh, 18h, 30h, 60h, 0FCh, 0	; z
