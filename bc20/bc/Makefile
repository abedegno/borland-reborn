PYTHON ?= $(if $(wildcard ../../.venv/bin/python),../../.venv/bin/python,python3)

# link BC.EXE from the sources, with fillers from your own copy of BC.EXE for what has no source, and compare it with the original.
# An error if fewer bytes than before come from sources, if more bytes differ, or if the tool has to correct more in the objects.
trial: build/state.json
	$(PYTHON) tools/trial/run.py

# the same for BCX.OVY, the IDE for protected mode: bc20/bcx
trial-bcx:
	$(PYTHON) tools/trial/run.py --bcx

# the same for TC.EXE of Turbo C++ 1.01, from the same sources: tc101/
trial-tc101:
	$(PYTHON) tools/trial/run.py --tc101

# take the present result as the new target
trial-accept: build/state.json
	$(PYTHON) tools/trial/run.py --accept

# BC.EXE with padding between everything, so that nothing has its old address: build/padded/out. SEED chooses the amounts
SEED ?= 1
padded: trial
	$(PYTHON) tools/pad.py $(SEED)

# which compiler sources are equal
build/state.json:
	$(PYTHON) tools/compare.py

# the same for TC.EXE of Turbo C++ 1.01: build/padded101/out; then tests/tcsession.py runs it beside Borland's in QEMU
padded-tc101: trial-tc101
	$(PYTHON) tools/pad.py --tc101 $(SEED)

.PHONY: trial trial-bcx trial-tc101 trial-accept padded padded-tc101
