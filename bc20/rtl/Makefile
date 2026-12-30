# The run-time libraries of Borland C++ 2.0 and Turbo C++ 1.01: build them all from lib/ and compare them.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

modules:
	$(PYTHON) tools/libmatch.py --all

tc101:
	$(PYTHON) tools/build.py tc101

.PHONY: check modules tc101
