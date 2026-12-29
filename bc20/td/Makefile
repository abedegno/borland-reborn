# TD.EXE of Turbo Debugger 2.5: compile every source written so far and compare its segment with Borland's.
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

check:
	$(PYTHON) tools/check.py
	$(PYTHON) tools/seg001.py
	$(PYTHON) tools/datacheck.py

setup:
	$(PYTHON) tools/setup.py

map: setup
	$(PYTHON) tools/survey.py
	$(PYTHON) tools/evidence.py > map/compiler.tsv
	$(PYTHON) tools/linktest.py > map/linker.txt

# the same for Turbo Profiler, whose tables are in ../tprof
tprof:
	$(PYTHON) tools/check.py --tprof
	$(PYTHON) tools/seg001.py --tprof

.PHONY: check setup map tprof
