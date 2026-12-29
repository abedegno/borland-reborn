PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

# compile every source of Turbo Profiler, shared with Turbo Debugger or its own, compare each with Borland's TPROF.EXE, and link
check:
	$(MAKE) -C ../td tprof

# compile, link and compare the whole file
build:
	cd ../td && $(PYTHON) tools/link.py --tprof

.PHONY: check build
