# INSTALL.EXE of Borland C++ 2.0 (check) and Turbo C++ 1.01 (tc101): build it from src/ and compare it with Borland's.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

tc101:
	$(PYTHON) tools/build.py tc101

.PHONY: check tc101
