# BGIOBJ.EXE of Borland C++ 2.0: build it from src/ and compare it with Borland's.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

# Turbo C++ 1.01's
tc101:
	$(PYTHON) tools/build.py tc101

# Borland C++ 3.0's
bc30:
	$(PYTHON) tools/build.py bc30

.PHONY: check tc101 bc30
