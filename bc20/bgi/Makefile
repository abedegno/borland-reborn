# The graphics drivers (.BGI) of Borland C++ 2.0: build them from src/ and compare them with Borland's.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/build.py

bc30:
	$(PYTHON) tools/build.py bc30

# Borland's drivers and builds of ours with pads in them draw the same pictures in DOSBox-X
padtest:
	$(PYTHON) tools/padtest.py

.PHONY: check bc30 padtest
