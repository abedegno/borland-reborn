# paths, silent and ignored commands, redirection, double colons, & and $? and $d()
.SUFFIXES: .out .txt .in
.PATH.txt = .
.SILENT:
NAME = value
all:: one.txt
	echo first $**
all:: two.txt one.txt
	&echo each $**
	@echo $(**:.txt=.new) $d(NAME) $d(NOTHING)
	-nosuchcommand
	type < one.txt > copy.txt
	echo more >> copy.txt
	type copy.txt
