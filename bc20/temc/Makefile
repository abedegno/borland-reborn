# TEMC.EXE of Borland C++ 2.0 (check), Turbo C++ 1.01 (tc101) and 1.00 (tc100): build it from src/ and
# compare it with Borland's.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

tc101 tc100:
	$(PYTHON) tools/build.py $@

.PHONY: check tc101 tc100
