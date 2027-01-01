# Borland C++ 3.0: build the programs that are recovered so far and compare them with Borland's.
PYTHON ?= $(if $(wildcard ../.venv/bin/python),../.venv/bin/python,python3)
PROGRAMS = bgi bgiobj impdef implib msgfilters objxref prjcnvt td286 td386 tdh386 tdinst tdnmi tdremote tdrf tdstrip tdump tfremote tlib trancopy trigraph wrsetup

check: $(PROGRAMS) maker make-exe td tprof tdw tprofw tasm tasmx tlink cpp bcc rtl

$(PROGRAMS):
	$(MAKE) -C ../bc20/$@ bc30

maker:
	$(PYTHON) make/tools/build.py

make-exe:
	$(PYTHON) make/tools/build.py --protected

maker-padtest:
	$(PYTHON) make/tools/padtest.py -j 5

make-padtest:
	$(PYTHON) make/tools/padtest_protected.py -j 5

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

tasmx:
	$(PYTHON) tasmx/tools/build.py

tasmx-padtest:
	$(PYTHON) tasmx/tools/padtest.py -j 5

tlink:
	$(PYTHON) tlink/tools/build.py

tlink-padtest:
	$(PYTHON) tlink/tools/padtest.py -j 6

cpp:
	$(PYTHON) cpp/tools/build.py

bcc:
	$(PYTHON) bcc/tools/build.py

bcc-padtest:
	$(PYTHON) bcc/tools/padtest.py

cpp-padtest:
	$(PYTHON) cpp/tools/padtest.py -j 5

rtl:
	$(MAKE) -C ../bc20/rtl bc30

survey:
	$(PYTHON) tools/survey.py

.PHONY: check maker make-exe maker-padtest make-padtest td tprof tdw tprofw tasm tasm-padtest tasmx tasmx-padtest tlink tlink-padtest cpp cpp-padtest rtl survey $(PROGRAMS)
