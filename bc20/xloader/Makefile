# TLINKX, BCCX and BCX.EXE of Borland C++ 2.0: build them from src/ and compare them with Borland's.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

# padded builds of TLINKX.OVY, run under TKERNEL in QEMU (tools/padtest.py)
padtest:
	$(PYTHON) tools/padtest.py

.PHONY: check padtest
