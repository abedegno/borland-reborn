# Turbo C++ 1.01: build each recovered program and compare it with Borland's.
PYTHON ?= $(if $(wildcard ../.venv/bin/python),../.venv/bin/python,python3)

check: grep touch objxref tlib trigraph make cpp tlink prjcnvt prj2mak tcinst emstest temc msgfilters install bgiobj bgi rtl tour tcc tc thelp

grep:
	cd ../bc20/grep && $(PYTHON:../%=../../%) tools/build.py tc101

touch:
	cd ../bc20/touch && $(PYTHON:../%=../../%) tools/build.py tc101

objxref:
	cd ../bc20/objxref && $(PYTHON:../%=../../%) tools/build.py tc101

tlib:
	cd ../bc20/tlib && $(PYTHON:../%=../../%) tools/build.py tc101
	cd ../bc20/tlib && $(PYTHON:../%=../../%) tools/build.py tc100

trigraph:
	cd ../bc20/trigraph && $(PYTHON:../%=../../%) tools/build.py tc101

# MAKE 3.0: 3.5 changed too much for one source
make:
	cd make && $(PYTHON:../%=../../%) tools/build.py
	cd make && $(PYTHON:../%=../../%) tools/build.py tc100

cpp:
	cd ../bc20/cpp && $(PYTHON:../%=../../%) scripts/prepare.py tc101
	cd ../bc20/cpp && $(PYTHON:../%=../../%) ../../exhume/tools/gate.py check --all --config exhume-tc101.toml
	cd ../bc20/cpp && $(PYTHON:../%=../../%) scripts/prepare.py tc100
	cd ../bc20/cpp && $(PYTHON:../%=../../%) ../../exhume/tools/gate.py check --all --config exhume-tc100.toml

tlink:
	$(MAKE) -C ../bc20/tlink tc101 tc100

prjcnvt prj2mak:
	cd ../bc20/$@ && $(PYTHON:../%=../../%) tools/build.py tc101

tcinst:
	$(MAKE) -C ../bc20/bcinst tc101 tc100

# needs Turbo Pascal 3.02A (../bc20/emstest/README.md)
emstest:
	$(MAKE) -C ../bc20/emstest tc101

msgfilters:
	$(MAKE) -C ../bc20/msgfilters tc101 tc100

install bgiobj:
	$(MAKE) -C ../bc20/$@ tc101

# the graphics drivers are the same files in both products
bgi:
	$(MAKE) -C ../bc20/bgi check

# the run-time libraries and the start-up objects
rtl:
	$(MAKE) -C ../bc20/rtl tc101

# the program that starts the guided tour; needs Turbo Pascal 5.5 and 6.0
tour:
	cd tour && $(PYTHON:../%=../../%) tools/build.py

temc:
	$(MAKE) -C ../bc20/temc tc101 tc100

tcc:
	cd ../bc20/bcc && $(PYTHON:../%=../../%) tools/tcc101.py

# TC.EXE, the IDE
tc:
	$(MAKE) -C ../bc20/bc trial-tc101

# THELP.COM is the same file in both products
thelp:
	cmp ../toolchains/TC101/BIN/THELP.COM ../toolchains/BC20/BIN/THELP.COM
	$(MAKE) -C ../bc20/thelp check

.PHONY: check grep touch objxref tlib trigraph make cpp tlink prjcnvt prj2mak tcinst emstest temc msgfilters install bgiobj bgi rtl tour tcc tc thelp
