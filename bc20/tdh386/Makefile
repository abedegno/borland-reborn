# TDH386.SYS of Borland C++ 2.0: build it from src/ and compare it with Borland's.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

bc30:            # the same of Borland C++ 3.0
	$(PYTHON) tools/build.py bc30

.PHONY: check bc30
