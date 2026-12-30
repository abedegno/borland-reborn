# TDINST.EXE and TFINST.EXE of Borland C++ 2.0: build them from src/ and ../td/src and compare them with Borland's.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/checkinst.py -q
	$(PYTHON) tools/linkinst.py

control:
	$(PYTHON) tools/checkinst.py -q --control
	$(PYTHON) tools/linkinst.py --control

bc30:
	$(PYTHON) tools/build30.py

.PHONY: check control bc30
