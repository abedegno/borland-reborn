# TDREMOTE.EXE of Turbo Debugger 2.5: build it from src/ and compare it with Borland's.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

# Borland C++ 3.0's
bc30:
	$(PYTHON) tools/build.py bc30

.PHONY: check bc30
