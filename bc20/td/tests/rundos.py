"""Run a DOS program with a full screen without a person: FreeDOS in QEMU, no window; keys from a script, the text screen as text.

    import rundos
    with rundos.Dos(work, [('path/TD.EXE', 'TD.EXE'), ('path/dir', 'SUB')]) as d:    # files for C:, a directory whole
        d.type('TD BUG\\n')                     # text; \\n is Enter
        d.wait('Module: BUG')                  # until the screen has it (a regular expression); raises TimeOut with the screen
        d.keys('alt-v c', 'f5', 'down*3')      # keys by QEMU's names, separated by blanks; *3: three times
        d.quiet()                              # until the screen has not changed for two seconds
        d.screen()                             # the 25 lines; text() gives them as one string
        d.save('dir/first')                    # writes dir/first.txt (the screen) and dir/first.att (its colours)
        d.peek(0x46C, 4)                       # memory of the machine, by linear address
        d.exit()                               # leaves DOS properly, at its prompt, which writes the disk
        d.get('OUT.TXT')                       # then: a file of C: as bytes, or None

From the shell, for a program that only has to show a screen:

    python3 rundos.py [-t SECONDS] [-k 'KEYS'] [-w 'TEXT'] [-o OUT] FILE... -- 'COMMAND'

FILE... go to C: (PATH=NAME gives another name), COMMAND is typed, then the program waits for TEXT, or SECONDS; KEYS are sent, and the
screen is printed. -k and -w can be given several times and are done in their order. Exit status 1 when a text did not come.

The machine is that of ../../tools/qemudos.py, which also says what has to be installed: a 486 with 8 MB, no EMS or XMS driver, the clock
at 1991-02-13 02:00 and running with the machine, so the timer has its real speed. Only QEMU processes started here are stopped.

A key that comes while a program loads or draws can get lost: wait() or quiet() first."""
import os, re, socket, subprocess, sys, time
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'tools'))
import qemudos

GO = '@echo off\nPATH C:\\;C:\\BIN;A:\\FREEDOS\\BIN\nPROMPT $P$G\nC:\necho READY\n'
NAMES = {' ': 'spc', '\n': 'ret', '\t': 'tab', '.': 'dot', ',': 'comma', '/': 'slash', '\\': 'backslash', '-': 'minus', '=': 'equal', ';': 'semicolon',
         "'": 'apostrophe', '[': 'bracket_left', ']': 'bracket_right', '`': 'grave_accent'}
SHIFT = dict(zip('!@#$%^&*()_+{}|:"<>?~', ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0', 'minus', 'equal', 'bracket_left', 'bracket_right', 'backslash',
             'semicolon', 'apostrophe', 'comma', 'dot', 'slash', 'grave_accent']))
# in TD and TPROF the grey keys, which have the prefix E0h, count twice on this machine, those of the keypad once
PAD = dict(up='kp_8', down='kp_2', left='kp_4', right='kp_6', home='kp_7', end='kp_1', pgup='kp_9', pgdn='kp_3', insert='kp_0', delete='kp_decimal')
GRAPHS = str.maketrans(dict(enumerate(' ☺☻♥♦♣♠•◘○◙♂♀♪♫☼►◄↕‼¶§▬↨↑↓→←∟↔▲▼')))


class TimeOut(Exception):
    pass


def key_of(c):
    """QEMU's name of the key for a character"""
    if c in SHIFT: return 'shift-' + SHIFT[c]
    if c.isupper(): return 'shift-' + c.lower()
    return NAMES.get(c, c)


class Dos:
    def __init__(self, work, files, config='', memory=8, pace=0.06, more=()):
        """CONFIG: more lines for CONFIG.SYS; PACE: seconds between two keys; MORE: more options for QEMU"""
        self.work, self.pace = os.path.abspath(work), pace
        self.part = qemudos.disks(self.work, files, GO, config)
        self.log = open(os.path.join(self.work, 'qemu.log'), 'w')
        self.process = subprocess.Popen(qemudos.machine('unix:mon,server,nowait', memory, more), cwd=self.work,
                                        stdin=subprocess.DEVNULL, stdout=self.log, stderr=subprocess.STDOUT)
        try:
            self._connect(); self.wait(r'READY\s+C:\\>', 60)
        except BaseException:
            self.close(); raise

    def _connect(self):
        old = os.getcwd()                              # the path of a socket may have 104 characters only
        for _ in range(100):
            try:
                os.chdir(self.work)
                self.socket = socket.socket(socket.AF_UNIX); self.socket.settimeout(30); self.socket.connect('mon')
                break
            except OSError:
                time.sleep(0.1)
            finally:
                os.chdir(old)
        else:
            raise TimeOut('QEMU did not start: ' + open(os.path.join(self.work, 'qemu.log')).read())
        self._answer()

    def _answer(self):
        b = b''
        while not b.endswith(b'(qemu) '):
            x = self.socket.recv(65536)
            if not x: raise TimeOut('QEMU has ended')
            b += x
        return b.decode('latin1')

    def monitor(self, line):
        """a command of QEMU's monitor; its answer"""
        self.socket.sendall(line.encode() + b'\n')
        return self._answer().split('\n', 1)[-1].replace('(qemu) ', '').strip()

    # keys
    def key(self, k):
        # QEMU waits HELD milliseconds after each press and each release. Alt, Ctrl and Shift stay down longer: a program may ask for
        # them only when it takes the key from the buffer
        names = [PAD.get(x, x) for x in k.split('-')]; held = 40 if len(names) == 1 else 60 if names[0] == 'shift' else 250
        before = self.ticks()
        self.monitor('sendkey %s %d' % ('-'.join(names), held))
        time.sleep(self.pace + 2 * held * len(names) / 1000)
        # On a busy computer the machine may stand still for a while. Its keyboard keeps 16 bytes, 4 for a key with Shift, and the
        # BIOS 15 keys; what comes then is lost. So the next key waits until the machine's clock has gone on and the program has taken
        # this one. While a program runs that asks for no keys, or one that stops the clock, that never comes: 2 seconds at most
        end = time.time() + 2
        while time.time() < end:
            head, tail = self.peek(0x41A, 2), self.peek(0x41C, 2)
            if head == tail and (self.ticks() - before) % 0x1800B0 >= 2: break
            time.sleep(0.03)

    def keys(self, *text):
        for k in ' '.join(text).split():
            k, _, n = k.partition('*')
            for _ in range(int(n or 1)): self.key(k); time.sleep(0.25)       # a key that comes while a menu is drawn can get lost
        time.sleep(0.2)

    def type(self, text):
        for c in text: self.key(key_of(c))
        time.sleep(0.3)

    # what the machine shows
    def peek(self, at, n):
        f = os.path.join(self.work, 'peek.bin')
        self.monitor('pmemsave 0x%x %d peek.bin' % (at, n))
        with open(f, 'rb') as b: return b.read()

    def ticks(self):
        """the clock of the BIOS, 18.2 a second"""
        return int.from_bytes(self.peek(0x46C, 4), 'little')

    def cells(self):
        """characters and colours of the page that is shown"""
        return self.peek(0xB8000 + int.from_bytes(self.peek(0x44E, 2), 'little'), 4000)

    def screen(self):
        c = self.cells()
        return [c[i:i + 160:2].decode('cp437').translate(GRAPHS).rstrip() for i in range(0, 4000, 160)]

    def text(self):
        return '\n'.join(self.screen())

    def wait(self, what, seconds=30):
        end = time.time() + seconds
        while time.time() < end:
            t = self.text()
            if re.search(what, t): return t
            time.sleep(0.25)
        raise TimeOut('no %r in %d s; the screen:\n%s' % (what, seconds, self.text()))

    def quiet(self, seconds=30):
        old, same, end = None, 0, time.time() + seconds
        while same < 8 and time.time() < end:
            t = self.cells(); same = same + 1 if t == old else 0; old = t
            time.sleep(0.25)
        return self.text()

    def save(self, name, note=''):
        t, c = self.text(), self.cells()
        os.makedirs(os.path.dirname(os.path.abspath(name)), exist_ok=True)
        with open(name + '.txt', 'w') as f: f.write((note + '\n' if note else '') + t + '\n')
        with open(name + '.att', 'w') as f: f.write('\n'.join(c[i + 1:i + 161:2].hex() for i in range(0, 4000, 160)) + '\n')
        return t

    # the end
    def exit(self):
        self.type('A:\\QEXIT')
        try: self.monitor('sendkey ret')            # not key(), which asks the machine afterwards
        except (OSError, TimeOut): pass
        self.process.wait(20)

    def get(self, name):
        return qemudos.fetch(self.part, name.replace('\\', '/'), os.path.join(self.work, 'out', name.replace('\\', '/')))

    def close(self):
        if self.process.poll() is None:
            self.process.terminate()
            try: self.process.wait(10)
            except subprocess.TimeoutExpired: self.process.kill()
        self.log.close()

    def __enter__(self):
        return self

    def __exit__(self, *error):
        self.close()
        for f in ('a.img', 'c.img'):
            if os.path.exists(os.path.join(self.work, f)): os.remove(os.path.join(self.work, f))


def main(a):
    files, steps, seconds, out = [], [], 15, None
    if '--' not in a or a.index('--') != len(a) - 2: sys.exit(__doc__)
    command = a[-1]; a = a[:-2]
    while a:
        x = a.pop(0)
        if x == '-t': seconds = float(a.pop(0))
        elif x in ('-k', '-w'): steps.append((x, a.pop(0)))
        elif x == '-o': out = a.pop(0)
        else:
            path, _, name = x.partition('='); files.append((path, name or os.path.basename(path.rstrip('/')).upper()))
    status = 0
    with Dos(os.path.join(HERE, '..', 'build', 'tests', 'work'), files) as d:
        d.type(command + '\n')
        try:
            if not any(s == '-w' for s, _ in steps): time.sleep(seconds)
            for s, v in steps: d.keys(v) if s == '-k' else d.wait(v, seconds)
        except TimeOut as e:
            print(str(e).split('\n')[0]); status = 1
        if out: d.save(out)
        print(d.text())
    return status


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
