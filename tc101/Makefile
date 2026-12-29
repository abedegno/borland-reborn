# Turbo C++ 1.01: build each recovered program and compare it with Borland's.
PYTHON ?= $(if $(wildcard ../.venv/bin/python),../.venv/bin/python,python3)

check: grep touch thelp

grep:
	cd ../bc20/grep && $(PYTHON:../%=../../%) tools/build.py tc101

touch:
	cd ../bc20/touch && $(PYTHON:../%=../../%) tools/build.py tc101

# THELP.COM is the same file in both products
thelp:
	cmp ../toolchains/TC101/BIN/THELP.COM ../toolchains/BC20/BIN/THELP.COM
	$(MAKE) -C ../bc20/thelp check

.PHONY: check grep touch thelp
