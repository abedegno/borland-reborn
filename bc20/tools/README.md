# bc20/tools: tooling the Borland C++ 2.0 projects share

The projects that began as generated assembler drafts (tasm, tasmx, tkernel, xloader) share
these tools; each project's `tools/gen/` keeps only its specs and fallback lists. The C projects
have their own tools, and `../../scripts/` and Exhume (`../../exhume`) serve every project.

## Making and checking a draft

- [genloop.py](genloop.py): makes a draft, or checks one. `genloop.py SPEC` generates the
  draft, assembles and links it in DOS, compares the result with the original, and adds
  fallbacks until the image is identical. `genloop.py SPEC --check` regenerates the draft from
  the saved fallback list and compares it with the committed source. Its docstring lists what a
  spec gives beyond exegen's keys (`SRC`, `BUILD`, `ORIGINAL`, `POST`).
- [exegen.py](exegen.py): the generator. It writes TASM source for an executable's segments
  from a spec, decoding what it traces from the entry points and writing the rest as bytes.
  With `SWITCHES` it also follows BCC's switch statements: their case tables become data and
  their cases are traced.
- [rawstarts.py](rawstarts.py): the start of each run a draft left as bytes in its code, for a
  spec's entries (assembler programs: in compiled C a run may be a switch table).
- [fbrecover.py](fbrecover.py): the fallback list a committed draft was generated with, read
  back from the source.
- [dosbuild.py](dosbuild.py): TASM and TLINK in headless DOS, and a TASM listing parser.
- [libscan.py](libscan.py): finds the library modules an executable was linked with, and
  their public names by address.
- [matchstarts.py](matchstarts.py): carries a decoded draft's instruction starts, with its names,
  over to another build of the same program (TASM.EXE to TASMX, TLINK.EXE to TLINKX.OVY).

From a project directory, for example:

```sh
../../.venv/bin/python ../tools/genloop.py tools/gen/tasm.py --check
```

The check holds only while a draft is as generated. Once names and comments are added to a
project's source, the spec and the fallback list stay as the record of how it began.

## Image formats

- [ne2mz.py](ne2mz.py), [mz2ne.py](mz2ne.py): a New Executable's segments as a DOS image for
  the generator, and the writer that makes TASMX.EXE's NE file from a DOS program and its stub
  (the layout of Microsoft LINK 5.10, which Borland used).
- [yo2mz.py](yo2mz.py), [mz2yo.py](mz2yo.py): the same for the A.I. Architects extender's "YO"
  images, TLINKX.OVY and BCCX.OVY.
- [revfix.py](revfix.py), [bcccuts.py](bcccuts.py): re-cut a TASM object's data records and
  sort their fixups as BCC writes them, and find BCC's record cuts from an executable's
  relocation order (for an assembler stand-in of a module that was C).
