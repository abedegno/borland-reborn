# TD.EXE of Turbo Debugger 2.51
PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

# compile every source and compare it by itself with Borland's TD.EXE
check:
	$(PYTHON) tools/check.py
	$(PYTHON) tools/seg001.py
	$(PYTHON) tools/datacheck.py

# compile, link and compare the whole file
build:
	$(PYTHON) tools/link.py

# with padding everywhere, to be tried in an emulator (tools/pad.py says more)
pad:
	$(PYTHON) tools/pad.py
	$(PYTHON) tools/pad.py --tprof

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
	$(PYTHON) tools/datacheck.py --tprof
	$(PYTHON) tools/link.py --tprof

.PHONY: check build pad setup map tprof
