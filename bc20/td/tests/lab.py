"""What the tests of profiler.py and debugger.py have in common: a machine with the two programs, and what is often done with them.

A test is a function with @test(...), which names its test programs of programs/. It gets a Lab, saves each screen that matters with
save(), and says with expect() what the screen has to show; run.py collects both."""
import re, time
import rundos
from rundos import TimeOut

TESTS = []          # (function, programs, what else the machine needs)
PROMPT = r'C:\\>\s*$'


def test(*programs, **machine):
    def add(f):
        TESTS.append((f, programs, machine))
        return f
    return add


class Lab(rundos.Dos):
    def __init__(self, work, files, out, **machine):
        self.out, self.failed = out, []
        super().__init__(work, files, **machine)

    def save(self, name, note=''):
        return super().save('%s/%s' % (self.out, name), note)

    def expect(self, what, true):
        print('    %-6s %s' % ('ok' if true else 'FAILED', what), flush=True)
        if not true: self.failed.append(what)

    def shows(self, what):
        return re.search(what, self.text(), re.M) is not None

    def type(self, text):
        """a line is looked at before its Enter, and typed again when a key was lost or came twice"""
        line = text.rstrip('\n'); end = text[len(line):]
        whole = lambda: len(re.findall(re.escape(line) + r'(?![\w.])', self.text()))
        before = whole()
        super().type(line)
        for _ in range(3 if end and '\n' not in line else 0):
            for _ in range(4):
                if whole() > before: break
                time.sleep(0.5)
            if whole() > before: break
            self.keys('backspace*%d' % (len(line) + 4)); super().type(line)
            time.sleep(1)
            if whole(): break
        else:
            if end and '\n' not in line and not whole(): raise TimeOut('"%s" does not arrive; the screen:\n%s' % (line, self.text()))
        old = self.cells(); dos = re.search(r'C:\\>.*$', self.text().rstrip())
        super().type(end)
        if not end: return
        time.sleep(1)                       # until the program begins to answer; quiet() would take the old screen
        for _ in range(3):                  # Enter in a dialog always changes the screen, but a lost one does not
            if dos or self.cells() != old: break
            time.sleep(2)
            if self.cells() == old: super().type('\n'); time.sleep(1)

    def line(self, what):
        """the first line of the screen with WHAT in it"""
        return next((l for l in self.screen() if re.search(what, l)), '')

    def selected(self):
        """the line of a list that has another colour than most of them"""
        c = self.cells(); colours = [c[160 * k + 21] for k in range(3, 22)]
        usual = max(set(colours), key=colours.count)
        lines = self.screen()
        return next((lines[k + 3] for k, x in enumerate(colours) if x != usual and '───' not in lines[k + 3]), '')

    def menu(self, *keys):
        """opens the local menu, and then KEYS"""
        for _ in range(4):
            self.key('alt-f10'); time.sleep(0.5)
            if self.screen()[0].endswith('MENU'): break
        else:
            raise TimeOut('no local menu; the screen:\n' + self.text())
        self.keys(*keys)

    def leave(self):
        for _ in range(3):
            self.keys('alt-x')
            try: return self.wait(PROMPT, 10)
            except TimeOut as e: stopped = e
        raise stopped

    # Turbo Profiler
    def profile(self, command):
        self.type('TPROF %s\n' % command); self.wait('Execution Profile'); self.quiet(); self.keys('esc')

    def run(self, seconds=60):
        """F9, until the profiler is back"""
        self.key('f9'); time.sleep(1); self.wait('Statistics  Print', seconds); self.quiet()

    def print_to(self, name):
        """Print/Options: File, ASCII, and the name"""
        self.keys('alt-p o alt-f alt-d'); self.type(name + '\n'); self.quiet()

    def printed(self, name, note):
        """leaves TPROF and DOS; what was printed, as lines"""
        self.leave(); self.exit()
        b = (self.get(name) or b'').decode('cp437').replace('\r', '')
        with open('%s/%s.txt' % (self.out, note), 'w') as f: f.write(b)
        return b.split('\n')

    # Turbo Debugger
    def debug(self, command, module='BUG'):
        self.type('TD %s\n' % command); self.wait('Module: ' + module, 40); self.quiet()

    def evaluate(self, text, name=None):
        """Data/Evaluate: the result, or the message"""
        self.keys('ctrl-f4'); self.type(text + '\n'); self.quiet(8)
        if name: self.save(name, 'Evaluate: ' + text)
        s = self.screen(); at = [k for k, l in enumerate(s) if 'Result' in l]
        self.keys('esc esc'); self.quiet(8)
        return s[at[0] + 1].split('║')[2][:50].strip() if at else ''
