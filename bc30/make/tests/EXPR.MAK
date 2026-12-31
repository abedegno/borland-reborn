# the expressions of !if
!if (0x10 | 7) == 23 && 017 == 15 && 'A' == 65
A = 1
!endif
!if "abc" == "abc"
B = 1
!endif
!if "abc" != "abd"
C = 1
!endif
!if (12 / 5) == 2 && (12 % 5) == 2 && !(3 > 4) && ~0 == -1
D = 1
!endif
!if (1 ? 5 : 6) == 5 && (1 << 4) == 16 && (256 >> 4) == 16 && (6 ^ 3) == 5
E = 1
!endif
all:
	echo A$(A) B$(B) C$(C) D$(D) E$(E)
