# macros, implicit and explicit rules, conditionals, batches, in-line files
SRC = one.txt two.txt
NAMES = $(SRC:.txt=.out)
!ifndef MODE
MODE = plain
!endif
!if $(MODE) == plain && 1 + 2 * 3 == 7
WORD = seven
!elif "$(MODE)" == "other"
WORD = other
!else
WORD = none
!endif
!ifdef NOSUCH
!error not reached
!endif
.txt.out:
	copy $< $*.out
all: $(NAMES) list.txt
	echo $(WORD) $(__MAKE__)
	echo $** $@
list.txt: $(SRC)
	copy &&|
first $(WORD)
second $(SRC)
| list.txt
	type list.txt
