# Borland C++ 3.0: build the programs that are recovered so far and compare them with Borland's.
PYTHON ?= $(if $(wildcard ../.venv/bin/python),../.venv/bin/python,python3)
PROGRAMS = bgi bgiobj impdef implib msgfilters objxref prjcnvt td286 td386 tdh386 tdinst tdnmi tdremote tdrf tdstrip tdump tfremote tlib trancopy trigraph wrsetup

check: $(PROGRAMS)

$(PROGRAMS):
	$(MAKE) -C ../bc20/$@ bc30

survey:
	$(PYTHON) tools/survey.py

.PHONY: check survey $(PROGRAMS)
