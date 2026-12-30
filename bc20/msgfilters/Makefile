# the IDE's four message filters: build them from Borland's shipped sources and compare them.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

# Borland C++ 3.0's, and Turbo C++ 1.01's and 1.00's
bc30 tc101 tc100:
	$(PYTHON) tools/build.py $@

.PHONY: check bc30 tc101 tc100
