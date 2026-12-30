# IMPDEF.EXE: build it from src/ and compare it with Borland's. check: Borland C++ 2.0's; bc30: Borland C++ 3.0's.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

bc30:
	$(PYTHON) tools/build.py bc30

.PHONY: check bc30
