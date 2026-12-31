one.a: two.a
	echo one
two.a: three.a
	echo two
three.a: one.a
	echo three
