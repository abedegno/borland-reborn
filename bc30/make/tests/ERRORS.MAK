# messages: a division by zero, a bad line, an endif too many
!if 5 / 0
X = 1
!endif
this is no line of a makefile
!endif
!if "a" + "b"
!endif
all: missing.xyz
	echo never
