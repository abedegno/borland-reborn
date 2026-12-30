# TRIGRAPH.EXE of Borland C++ 2.0: build it from src/ and compare it with Borland's.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

# Borland C++ 3.0's and Turbo C++ 1.01's
bc30 tc101:
	$(PYTHON) tools/build.py $@

gate:
	sh tools/gate.sh

.PHONY: check bc30 tc101 gate
