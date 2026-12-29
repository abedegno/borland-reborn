"""What is wrong in Turbo Profiler 1.11, shown by running it. The sources (../src, ../../tprof/src) have a comment "bug (seen by running):" at each place."""
import time
from lab import test


@test('TEST')
def percent_of_total(d):
    """PROFWIN.C, collectAreas() and areaLine(): 100 * time is more than a long can hold above 36 seconds, room * time above 90"""
    for seconds, percent in ((10, '9[0-9]'), (45, '19'), (100, '27')):
        d.profile('TEST %d' % seconds); d.run(seconds + 60); d.keys('f5'); d.quiet()
        d.save('percent_%d' % seconds, 'TPROF TEST %d, F9, F5' % seconds)
        d.expect('"%% of total" after %d s is %s %%' % (seconds, percent), d.shows(r'%% of total: %s ' % percent))
        bar = d.line('#TEST#14').count('▬') + d.line('#TEST#14').count('=')
        d.expect('the bar of the line with 99 %% has %d characters' % bar, (bar == 43) == (seconds < 90))
        d.leave()


@test('TEST')
def files_and_areas(d):
    """FILESWIN.C: the error code of a failed open counts as handle; AREAWIN.C, printAreaList(): the last area is missing"""
    d.profile('TEST'); d.print_to('OUT.PRN')
    d.keys('alt-v f f5'); d.run(); d.keys('up*3 down'); d.quiet()
    d.save('files_failed_open', 'TPROF TEST, View Files, F9; NONE.XYZ, which does not exist, selected')
    d.expect('NONE.XYZ has handle 2 and what was written to stderr', d.shows('Handle 2') and d.shows('1 writes, 11 bytes') and not d.shows('STDERR'))
    d.keys('alt-f3 alt-v a f5 ctrl-pgdn'); d.quiet(); d.save('areas_last', 'the Areas window, its end')
    d.expect('the last area is in the window', d.shows('#TEST#78 '))
    d.keys('alt-p s'); d.quiet()
    lines = d.printed('OUT.PRN', 'areas_printed')
    d.expect('the last but one is printed with its address', any(l.startswith('#TEST#77 ') and 'Separate' in l for l in lines))
    d.expect('the last one is not', not any(l.startswith('#TEST#78 ') and 'Separate' in l for l in lines))


@test('FILES')
def when_full(d):
    """FILESWIN.C, whenFullSetting(): "Wrap" and "Stop" are exchanged"""
    for setting in ('Wrap', 'Stop'):
        d.profile('FILES 1500'); d.keys('alt-v f f5'); d.quiet()
        if setting == 'Stop': d.menu('w')
        d.menu(); d.save('full_%s_menu' % setting, 'the local menu of the Files window')
        d.expect('the menu says ' + setting, d.shows('When full +%s ' % setting))
        d.keys('esc*2'); d.run(180); d.keys('home'); d.quiet(); d.save('full_%s_first' % setting, 'TPROF FILES 1500, F9; the first ones')
        first = d.shows('F0001')
        d.keys('ctrl-pgdn'); d.quiet(); d.save('full_%s_last' % setting, 'the last ones')
        d.expect('with "%s" %s' % (setting, 'recording stops' if setting == 'Wrap' else 'the oldest go'),
                 (first and not d.shows('F1500')) if setting == 'Wrap' else (not first and d.shows('F1500')))
        d.leave()


@test('TEST')
def interrupt_events(d):
    """INTWIN.C, printCount(): in a printed event the two times are exchanged"""
    d.profile('TEST'); d.print_to('OUT.PRN')
    watch_dos(d); d.menu('d e'); d.keys('ctrl-f2'); d.quiet(); d.run(); d.save('events', 'View Interrupts, Add 21, Display Events, F9')
    shown = [l.split() for l in d.screen() if l.startswith('║Close at')]
    d.keys('alt-p s'); d.quiet()
    lines = [l.split() for l in d.printed('OUT.PRN', 'events_printed') if l.startswith('Int 21H/3EH')]
    d.expect('screen: Close at %s for %s; printed: at %s for %s' % (shown[0][2], shown[0][5], lines[0][3], lines[0][6]),
             (shown[0][2], shown[0][5]) == (lines[0][6], lines[0][3]) != (shown[0][5], shown[0][2]))


@test('TEST')
def interrupts_both(d):
    """INTWIN.C, printInterrupts(): with "Both time and calls" pairs without a name follow the last one"""
    d.profile('TEST'); d.print_to('OUT.PRN')
    watch_dos(d); d.menu('d b'); d.keys('ctrl-f2'); d.quiet(); d.run(); d.save('both', 'View Interrupts, Add 21, Display Both, F9')
    d.keys('alt-p s'); d.quiet()
    lines = d.printed('OUT.PRN', 'both_printed'); at = lines.index('Interrupt call statistics')
    unnamed = [l for l in lines[at:] if '% |' in l and l.split()[0].replace('.', '').isdigit()]
    d.expect('%d printed lines have no name' % len(unnamed), unnamed)


def watch_dos(d):
    d.keys('alt-v i f5'); d.quiet(); d.menu('a'); d.type('21\n'); d.quiet(); d.keys('tab')
    d.expect('interrupt 21H is in the list', d.shows('21H DOS'))


@test('TEST')
def interrupt_number(d):
    """INTWIN.C, watchNumber(): four hexadecimal digits from 8000 on are taken"""
    d.profile('TEST'); d.keys('alt-v i f5'); d.quiet()
    for number in ('121', '8021'):
        d.menu('a'); d.type(number + '\n'); d.quiet(); d.save('interrupt_' + number, 'Interrupts window, Add: ' + number)
        if number == '121':
            d.expect('121 is refused', d.shows('Bad interrupt number')); d.keys('esc')
        else:
            d.expect('8021 is 21H', d.shows('21H DOS'))


@test('CALLS')
def callers_by_frequency(d):
    """CALLWIN.C, compareCallFrequency(): the order is that of the first calls, 1, N, N - 1 ... 2, whatever the counts are"""
    d.profile('CALLS'); d.keys('alt-v a f5'); d.type('_target'); d.keys('esc'); d.menu('o'); d.keys('alt-i ret alt-f3')
    d.run(); d.keys('alt-v c f5 tab'); d.quiet(); d.save('callers_called', 'TPROF CALLS, Callers of _target, Sort: Called')
    counts = lambda: [l.split('│')[1].split()[0] for l in d.screen() if '│' in l and '  _' in l]
    d.expect('called: 5 50 2 30 10', counts() == '5 50 2 30 10'.split())
    d.menu('s f'); d.keys('tab'); d.quiet(); d.save('callers_frequency', 'Sort: Frequency; Tab, because the pane is not drawn again before')
    d.expect('by frequency: 5 10 30 2 50', counts() == '5 10 30 2 50'.split())


@test('TEST')
def goto_nowhere(d):
    """CODEWIN.C, getCodePlace(): after a wrong address the window goes to the address that it had"""
    d.profile('TEST'); d.keys('alt-v d f5 down*6'); d.quiet(); before = d.selected(); d.save('goto_before', 'View Disassembly, Down 6 times')
    d.menu('g'); d.type('nonsense\n'); d.quiet(); d.save('goto_message', 'Goto: nonsense')
    d.expect('the message comes', d.shows('Symbol not found'))
    d.keys('esc'); d.quiet(); d.save('goto_after', 'Esc')
    d.expect('another line is selected', before[4:12] != d.selected()[4:12] == d.screen()[3][4:12])


@test('TWO')
def profile_window(d):
    """PROFWIN.C: the last module is left out; with Both, "Current" hides another area; what it hid comes back"""
    d.profile('TWO'); d.keys('alt-v a f5'); d.quiet(); d.menu('a a'); d.quiet(); d.keys('alt-f3'); d.run()
    d.keys('alt-v e'); d.quiet(); d.keys('f5 tab'); d.quiet()
    d.menu('d'); d.keys('down*5 ret ctrl-pgdn'); d.quiet(); d.save('modules_end', 'Display Modules, the end of the list')
    d.expect('NEARHEAP, the last module of TWO.EXE, is missing behind WRITEA', d.shows('║WRITEA ') and not d.shows('NEARHEAP'))
    d.menu('d'); d.keys('up*3 ret pgup*3 down*2'); d.quiet(); d.save('current_before', 'Display Both, the second area selected')
    areas = [l[1:16].strip() for l in d.screen()[6:22] if l[1:2] in '_#']; chosen = d.selected()[1:16].strip()
    d.menu('f c'); d.quiet(); d.save('current_after', 'Filter, Current')
    left = [l[1:16].strip() for l in d.screen()[6:22] if l[1:2] in '_#']; gone = [a for a in areas if a not in left]
    d.expect('%s was selected, %s is gone' % (chosen, ' '.join(gone)), chosen and gone and chosen not in gone)
    d.menu('d'); d.keys('up*2 ret'); d.quiet(); d.save('current_back', 'Display Time')
    d.expect('it is there again, with "Filter: Partial"', gone and d.shows(gone[0] + ' ') and d.shows('Filter: Partial'))


@test('TEST')
def hint_of_print_options(d):
    """MAINCMDS.C, printItems[]: the menu shows the hint of an item of the dialog"""
    d.profile('TEST'); d.keys('alt-p down*2'); d.quiet(); d.save('hint_menu', 'Print menu, Options selected')
    d.expect('the menu item has the text about printer or file', 'printer or a file' in d.screen()[-1])
    d.keys('ret'); d.quiet(); d.keys('alt-f'); d.quiet(); d.save('hint_dialog', 'its dialog, File')
    d.expect('the dialog has the text of the menu', 'Set options for printing' in d.screen()[-1])


@test('TEST', more=['-serial', 'null'])
def remote_options(d):
    """CMDLINE.C: TPROF takes -r, -rp and -rs, but nothing opens the link. TD does with the same options"""
    d.monitor('o /b 0x3fb 0x83'); d.monitor('o /b 0x3f8 0x30'); d.monitor('o /b 0x3fb 0x03')
    def divisor():
        d.monitor('o /b 0x3fb 0x83'); v = d.monitor('i /b 0x3f8').split()[-1]; d.monitor('o /b 0x3fb 0x03')
        return int(v, 16)
    d.type('TPROF -rs1 TEST\n'); d.wait('Execution Profile'); d.quiet(); d.save('remote_tprof', 'TPROF -rs1 TEST'); v = divisor()
    d.expect('TPROF starts here; the divisor of the port stays 48 (%d)' % v, v == 48)
    d.keys('esc'); d.leave()
    d.type('TD -rs1 TEST\n'); d.wait('Waiting for handshake'); time.sleep(2); d.save('remote_td', 'TD -rs1 TEST'); v = divisor()
    d.expect('TD waits for the other machine; the divisor is 12 (%d)' % v, v == 12)


@test('TEST')
def passive_clock(d):
    """TIMER.C, setTimer(): from 19 to 36 ticks a second the BIOS gets no ticks. The last speed hangs TEST, which waits for the clock"""
    for speed in (100, 37, 18, 25):
        d.profile('TEST 4'); d.keys('alt-s p'); d.quiet(); d.keys('alt-p alt-c end backspace*4'); d.type(str(speed) + '\n'); d.quiet()
        d.key('f9'); time.sleep(1.5); a = d.ticks(); time.sleep(2); n = d.ticks() - a
        d.expect('%d a second: the clock of the BIOS goes on by %d in 2 s' % (speed, n), (n == 0) == (speed == 25))
        if speed != 25:
            d.wait('Statistics  Print', 30); d.quiet(); d.save('passive_%d' % speed, 'TPROF TEST 4, passive, %d a second, F9' % speed); d.leave()
