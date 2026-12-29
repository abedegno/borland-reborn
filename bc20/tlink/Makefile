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

# TLINK 3.01 of Turbo C++ 1.01 and TLINK 3.00 of Turbo C++ 1.00: the same source
tc101:
	$(PYTHON) tools/build.py tc101

tc100:
	$(PYTHON) tools/build.py tc100

padtest-tc101:
	TLINK_VERSION=tc101 $(PYTHON) tools/padtest.py

padtest-tc100:
	TLINK_VERSION=tc100 $(PYTHON) tools/padtest.py

.PHONY: tc101 tc100 padtest-tc101 padtest-tc100
