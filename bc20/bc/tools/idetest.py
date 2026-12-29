"""The clean-copy test of the IDE's own code: copies what the check needs into an empty directory, without anything from build/, and checks all there.

    ../../.venv/bin/python tools/idetest.py"""
import os, shutil, subprocess, sys, tempfile, time
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
# bcc's headers, because sources of the IDE include them; the linker is TLINK's core
PARTS = ['bc20/bc/src', 'bc20/bc/tools', 'bc20/bc/ide.toml', 'bc20/bc/ide-symbols.tsv', 'bc20/bc/ide-dgroup.tsv', 'bc20/bc/ide-matched.txt', 'bc20/bc/symbols.tsv',
         'bc20/td/tools', 'bc20/bcc/src/include', 'bc20/tlink/src/core', 'exhume/tools', 'exhume/profiles', 'exhume/runtime/include']


def main():
    began = time.time()
    with tempfile.TemporaryDirectory(prefix='bcide-clean') as d:
        for p in PARTS:
            a, b = os.path.join(ROOT, p), os.path.join(d, p); os.makedirs(os.path.dirname(b), exist_ok=True)
            shutil.copytree(a, b, ignore=shutil.ignore_patterns('__pycache__', 'build', 'node_modules')) if os.path.isdir(a) else shutil.copy(a, b)
        os.symlink(os.path.join(ROOT, 'toolchains'), os.path.join(d, 'toolchains'))
        r = subprocess.run([sys.executable, 'tools/idecheck.py', '-q'], cwd=os.path.join(d, 'bc20', 'bc'))
    print('clean copy: %s, %.0f seconds' % ('all equal' if not r.returncode else 'FAILED', time.time() - began))
    return r.returncode


if __name__ == '__main__':
    sys.exit(main())
