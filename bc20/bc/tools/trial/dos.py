"""Runs Borland's tools for the trial link in headless DOSBox-X, one job at a time.

    run(outdir, {name in DOS: path}, lines, outputs, map_drive=False) -> the log"""
import os, shutil, subprocess, sys, tempfile, time
CONF = '[sdl]\noutput=surface\n[cpu]\ncore=dynamic\ncycles=max\n[mixer]\nnosound=true\n[speaker]\npcspeaker=false\n[dos]\nlfn=false\nhard drive data rate limit=0\nkeyboardlayout=us\n'


def run(outdir, files, lines, outputs, timeout=300, memory=16):
    os.makedirs(outdir, exist_ok=True); w = tempfile.mkdtemp(prefix='trial-'); c, g = os.path.join(w, 'C'), os.path.join(w, 'G'); os.mkdir(c); os.mkdir(g)
    for n, p in files.items(): shutil.copy(p, os.path.join(c, n)); os.chmod(os.path.join(c, n), 0o644)
    open(os.path.join(c, 'JOB.BAT'), 'w', newline='').write('\r\n'.join(['@echo off'] + lines + ['echo DONE > DONE.TXT', '']))
    conf = os.path.join(w, 'c.conf'); open(conf, 'w').write(CONF + '[dosbox]\nmemsize=%d\n' % memory)
    env = dict(os.environ, SDL_VIDEODRIVER='dummy', SDL_AUDIODRIVER='dummy')
    args = [os.environ.get('EXHUME_DOSBOX_X') or 'dosbox-x', '-defaultconf', '-conf', conf, '-silent', '-fastlaunch', '-nogui', '-nomenu']
    for x in ['mount c "%s"' % c, 'mount g "%s"' % g, 'c:', 'call JOB.BAT', 'exit']: args += ['-c', x]
    t = time.time()
    try:
        subprocess.run(args, cwd=c, env=env, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=timeout)
    except subprocess.TimeoutExpired:
        pass
    done = os.path.exists(os.path.join(c, 'DONE.TXT')); have = {}
    for d in (c, g):
        for f in os.listdir(d):
            if f.upper() in outputs: have[f.upper()] = os.path.join(d, f)
    for n in outputs:
        q = os.path.join(outdir, n)
        if os.path.exists(q): os.remove(q)
        if n in have: shutil.copy(have[n], q)
    shutil.rmtree(w, ignore_errors=True)
    return done, time.time() - t
