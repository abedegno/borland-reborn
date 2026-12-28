# Borland C++ 2.0's run-time libraries: build them all from lib/ and compare them.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

modules:
	$(PYTHON) tools/libmatch.py --all

.PHONY: check modules
