# TD286.EXE of Turbo Debugger 2.51
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

# compile every source and compare it by itself with Borland's TD286.EXE: the debugger and its library, then the part in real mode and its library
check:
	$(PYTHON) tools/check286.py -q
	$(PYTHON) tools/library.py
	$(PYTHON) tools/real286.py
	$(PYTHON) tools/library.py --real

# mistakes that the checks must find
controls:
	$(PYTHON) tools/check286.py --controls
	$(PYTHON) tools/library.py --controls
	$(PYTHON) tools/library.py --real --controls

# compile, link and compare the whole file. The driver and the kernel, which are not Borland's, are cut from your copy of TD286.EXE
build:
	$(PYTHON) tools/make286.py

# the same for the TD286.EXE of Borland C++ 3.0, which is Turbo Debugger 3.0: its tables are in ../../bc30/td286
bc30:
	$(PYTHON) tools/make286.py --bc30

bc30-check:
	$(PYTHON) tools/check286.py --bc30 -q
	$(PYTHON) tools/library.py --bc30
	$(PYTHON) tools/real286.py --bc30
	$(PYTHON) tools/library.py --real --bc30

.PHONY: check controls build bc30 bc30-check
