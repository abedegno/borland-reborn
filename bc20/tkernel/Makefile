# TKERNEL.EXE of Borland C++ 2.0: build it from src/ and compare it with Borland's.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

# Borland's TKERNEL.EXE, ours and padded builds run in DOSBox-X and QEMU (tools/padtest.py)
padtest:
	$(PYTHON) tools/padtest.py

.PHONY: check padtest
