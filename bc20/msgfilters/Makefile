# the IDE's four message filters: build them from Borland's shipped sources and compare them.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

# Turbo C++ 1.01's and 1.00's
tc101 tc100:
	$(PYTHON) tools/build.py $@

.PHONY: check tc101 tc100
