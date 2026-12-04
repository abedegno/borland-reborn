# tools/gen: how src/ was generated

`tasm.py` is TASM.EXE's spec for [../../../tools/genloop.py](../../../tools/genloop.py): its
segments, the entry points (with `cands.json`, the handler-table and constant entries), the
seven modules and the interleaving of segment pieces that gives TASM.EXE's relocation order,
and the `nosmart` wrapping of far calls to labels of the same segment. `tasm.fb` is its
fallback list. From bc20/tasm:

    ../../.venv/bin/python ../tools/genloop.py tools/gen/tasm.py --check

regenerates src/M1..M7 and compares them with the committed files. Once names and comments
are added in src/, the check stops matching by design; the spec stays as the record of the
draft.
