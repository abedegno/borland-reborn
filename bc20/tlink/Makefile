# TLINK.EXE of Borland C++ 2.0: build it from src/ and compare it with Borland's.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

.PHONY: check

gate:
	sh tools/gate.sh

.PHONY: gate

# padded builds: src/ copied, padded and built in a scratch directory, the result compared with
# Borland's program on tests/ (tools/padtest.py; --list shows the pads)
padtest:
	$(PYTHON) tools/padtest.py

.PHONY: padtest
