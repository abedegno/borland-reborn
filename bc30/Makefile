# Borland C++ 3.0: build the programs that are recovered so far and compare them with Borland's.
PYTHON ?= $(if $(wildcard ../.venv/bin/python),../.venv/bin/python,python3)
PROGRAMS = bgi bgiobj impdef implib msgfilters objxref prjcnvt td286 td386 tdh386 tdinst tdnmi tdremote tdrf tdstrip tdump tfremote tlib trancopy trigraph wrsetup

check: $(PROGRAMS) td tprof tdw tprofw tasm

$(PROGRAMS):
	$(MAKE) -C ../bc20/$@ bc30

td:
	$(PYTHON) td/tools/link.py

tprof:
	$(PYTHON) td/tools/link.py --tprof

tdw:
	$(PYTHON) td/tools/link_windows.py

tprofw:
	$(PYTHON) td/tools/link_windows.py --tprof

tasm:
	$(PYTHON) tasm/tools/build.py

tasm-padtest:
	$(PYTHON) tasm/tools/padtest.py -j 5

survey:
	$(PYTHON) tools/survey.py

.PHONY: check td tprof tdw tprofw tasm tasm-padtest survey $(PROGRAMS)
