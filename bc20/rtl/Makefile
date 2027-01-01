# The run-time libraries of Borland C++ 2.0, Turbo C++ 1.01 and Borland C++ 3.0: build them all from lib/ and compare them.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

modules:
	$(PYTHON) tools/libmatch.py --all

tc101:
	$(PYTHON) tools/build.py tc101

bc30:
	$(PYTHON) tools/build.py bc30 -j 10
	$(PYTHON) tools/rtldll.py -j 10

rtldll:
	$(PYTHON) tools/rtldll.py -j 10

.PHONY: check modules tc101 bc30 rtldll
