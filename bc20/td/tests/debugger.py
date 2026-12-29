"""What is wrong in Turbo Debugger 2.51, shown by running it. The sources (../src) have a comment "bug (seen by running):" at each place."""
import re
from lab import test


@test('BUG')
def assembler(d):
    """ASSEMBLE.C and ASMOPER.C: constants of one byte, registers of 16 bits that cannot address, [eax*4+10h]"""
    d.debug('BUG'); d.keys('alt-v c f5'); d.quiet()
    lines = (('push 100d', '6A64'), ('push -200d', '6A38'), ('push -56d', '6AC8'),
             ('imul ax,bx,100d', '6BC364'), ('imul ax,bx,200d', '6BC3C8'), ('imul ax,bx,300d', '69C32C01'),
             ('mov ax,[bx+si]', '8B00'), ('mov ax,[bx+dx]', '8B04'), ('mov ax,[bx+cx]', '8B07'), ('mov eax,[eax*4+10h]', '67668B448510'))
    for text, _ in lines:
        d.type(text + '\n'); d.quiet(6)
    d.save('assembler', 'CPU window; typed there: ' + '; '.join(t for t, _ in lines)); shown = d.text()
    for text, code in lines: d.expect('%s is %s' % (text, code), re.search(r'cs:\w{4}\W%s\+? ' % code, shown))
    d.leave()
    d.debug('BUG'); d.keys('alt-v c f5'); d.quiet(); d.type('mov eax,[eax*4]\n'); d.quiet(); d.save('assembler_scaled', 'CPU window: mov eax,[eax*4]')
    d.expect('mov eax,[eax*4] alone is right', d.shows(r'67668B04850000.*\[4\*eax\]'))


@test('BUG')
def expressions(d):
    """CPARSE.C: the type of 32767, and a : behind ? :"""
    d.debug('BUG')
    for name, text, result in (('int', '32766', r'^int 32766'), ('unsigned', '32767', r'^unsigned int 32767'),
                               ('colon', '1 + *(int *)(ds:4)', r'^int '), ('colon_after', '(1 ? 0 : 1) + *(int *)(ds:4)', r"^'\)' expected"),
                               ('far', 'distant', r'^int far \* \w+:\w+'), ('far_minus', 'distant -= 1', r'^int far \* \w+:\w+')):
        r = d.evaluate(text, 'evaluate_' + name)
        d.expect('%s: %s' % (text, r), re.search(result, r))


@test('BUG')
def watch_that_counts(d):
    """CPARSE.C, unaryLevel(): ++ in front of a name is not refused where changes are forbidden"""
    for name, text in (('front', '++number'), ('behind', 'number++'), ('added', 'number += 1')):
        d.debug('BUG'); d.keys('ctrl-f7'); d.type(text + '\n'); d.quiet()
        refused = d.shows('side effects not permitted')
        if refused: d.keys('esc'); d.quiet()
        for _ in range(3): d.keys('f8'); d.quiet()
        d.save('watch_' + name, 'watch %s, F8 three times' % text); r = d.evaluate('number')
        d.expect('%s is %s; number is then %s' % (text, 'refused' if refused else 'taken', r), refused == (name != 'front') and ('int 101 ' in r) == refused)
        d.leave()


@test('BUG')
def search_in_dump(d):
    """CPUWIN.C, findBytes(): "aab" is not found in "xxaaabyyzz" """
    d.debug('BUG'); d.keys('alt-v d f5'); d.quiet()
    for text, found in (('aaab', 1), ('aab', 0), ('aby', 1)):
        d.menu('g'); d.type('&text\n'); d.quiet(); d.menu('s'); d.type('"%s"\n' % text); d.quiet(); d.save('search_' + text, 'Dump window at &text, Search "%s"' % text)
        d.expect('"%s" is %s' % (text, 'found' if found else 'not found'), d.shows('║  ds:....  *') and d.shows('expression not found') != bool(found))
        d.keys('esc'); d.quiet()


@test('BUG')
def symbol_memory(d):
    """CMDLINE.C: -sm256, the most that the help text allows, is 0, because the number is kept in a byte"""
    shown = {}
    for k in (0, 64, 100, 256, 300):
        d.debug('-sm%d BUG' % k); d.keys('alt-f g'); d.quiet(); d.save('symbols_%d' % k, 'TD -sm%d BUG, File, Get info' % k)
        shown[k] = int(re.search(r'Symbols +: *(\d+)Kb', d.text())[1]); d.keys('esc'); d.leave()
    d.expect('Symbols: ' + ', '.join('-sm%d %dKb' % x for x in shown.items()), shown[64] >= 64 and shown[100] >= 100 and shown[256] == shown[300] == shown[0])


@test('BUG')
def missing_files(d):
    """no bug: View/File and the log file refuse a name that does not exist"""
    d.debug('BUG'); d.keys('alt-v f'); d.type('NOTHERE.TXT\n'); d.quiet(); d.save('missing_file', 'View File: NOTHERE.TXT')
    d.expect('View File says so', d.shows('Path or file not found')); d.keys('esc*3'); d.quiet()
    d.keys('alt-v l'); d.quiet(); d.menu('o'); d.type('Q:\\NO\\X.LOG\n'); d.quiet(); d.save('missing_log', 'Log window, Open log file: Q:\\NO\\X.LOG')
    d.expect('the log file, too', d.shows('Path or file not found'))
