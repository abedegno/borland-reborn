# BCINST.EXE of Borland C++ 2.0, and TCINST.EXE of Turbo C++ 1.01 and 1.00: build them from src/ and compare them
# with Borland's.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

tc101 tc100:
	$(PYTHON) tools/build.py $@

.PHONY: check tc101 tc100
