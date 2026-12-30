"""Run TC.EXE of Turbo C++ 1.01 twice, Borland's and another one, with the same keys, and compare the screens and the files that they write.

    ../../.venv/bin/python tests/tcsession.py [OTHER.EXE] [PART...]         OTHER.EXE: the padded program of tools/pad.py --tc101 if none is given

The parts: menus (every menu and dialog), compile, debug, edit, project, options. It takes about 7 minutes. The machine is ../td/tests/rundos.py's: FreeDOS in QEMU.
What may differ in a program of another size: the available memory on the screens, and unset memory that the IDE writes to TEST.PRJ, TEST.DSK and TCDEF.DSK (see README.md,
"The padded link"). Borland's program writes the same files each time. The screens stay in build/tcsession. Exit status 1 when another thing differs."""
import os, re, shutil, sys
from concurrent.futures import ProcessPoolExecutor             # processes: rundos changes the current directory
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..')); sys.path.insert(0, os.path.join(ROOT, 'bc20', 'td', 'tests')); import rundos
T = os.path.join(ROOT, 'toolchains', 'TC101') + os.sep; S = os.path.join(HERE, '..', 'build', 'tcsession'); UNSET = 'TEST.PRJ', 'TEST.DSK', 'TCDEF.DSK'
HELLO='''#include <stdio.h>
class Counter {
    int n;
public:
    Counter() { n = 0; }
    int next() { return ++n; }
};
int twice(int v)
{
    int r;
    r = v * 2;
    return r;
}
int main(void)
{
    Counter c;
    int i, sum = 0;
    for (i = 0; i < 3; i++)
        sum += twice(c.next());
    printf("sum %d\\n", sum);
    return 0;
}
'''.replace('\n','\r\n')
BAD='int main(void)\r\n{\r\n    int unused;\r\n    x = 1;\r\n    return 0\r\n}\r\n'
A='extern int other(int);\r\n#include <stdio.h>\r\nint main(void) { printf("%d\\n", other(4)); return 0; }\r\n'; B='int other(int v) { return v * v; }\r\n'
def esc(d): d.keys('esc','esc','esc'); d.quiet()
PARTS={}
def part(f): PARTS[f.__name__]=f; return f
@part
def menus(d,show):
    d.type('TC HELLO.CPP\n'); show('start'); d.keys('alt-o','ret'); show('full menus')
    for m in 'alt-f alt-e alt-s alt-r alt-c alt-d alt-p alt-o alt-w alt-h alt-spc'.split(): d.keys(m); show(m); d.keys('esc','esc')
    for m,ks in (('alt-o','ltmde'),('alt-f','oag'),('alt-s','frle'),('alt-d','iebw'),('alt-c','i'),('alt-p','o'),('alt-w','l')):
        for k in ks: d.keys(m); d.quiet(); d.keys(k); show(m+' '+k); esc(d)
    for k in 'cagoens': d.keys('alt-o','c'); d.quiet(); d.keys(k); show('compiler '+k); esc(d)
    for k in 'pemsdc': d.keys('alt-o','e'); d.quiet(); d.keys(k); show('environment '+k); esc(d)
    d.keys('f1'); show('help'); esc(d); d.keys('alt-x'); show('exit')
@part
def compile(d,show):
    d.type('TC BAD.C\n'); show('start'); d.keys('alt-f9'); show('errors'); d.keys('esc'); show('messages'); d.keys('alt-f8'); show('next'); d.keys('alt-f7'); show('previous'); d.keys('f6'); show('window')
    d.keys('f3'); d.quiet(); d.type('HELLO.CPP\n'); show('opened'); d.keys('f9'); d.wait('Press any key',90); show('made'); d.keys('esc'); d.keys('ctrl-f9'); show('run'); d.keys('alt-f5'); show('user screen'); d.keys('esc'); show('back')
    d.keys('alt-c'); d.quiet(); d.keys('i'); show('information'); esc(d); d.keys('alt-x'); show('exit'); d.type('HELLO\n'); show('program')
@part
def debug(d,show):
    d.type('TC HELLO.CPP\n'); d.quiet(); d.keys('f7'); d.quiet(); show('trace 1')
    for i in range(6): d.keys('f7'); show('trace %d'%(i+2))
    d.keys('ctrl-f7'); d.quiet(); d.type('sum\n'); show('watch'); d.keys('ctrl-f4'); d.quiet(); d.type('sizeof(Counter)+c.n*2\n'); show('evaluate'); esc(d)
    d.keys('alt-f4'); d.quiet(); d.type('c\n'); show('inspect'); esc(d); d.keys('ctrl-f3'); show('call stack'); esc(d)
    d.keys('f8','f8'); show('over'); d.keys('alt-d'); d.quiet(); d.keys('b'); show('breakpoints'); esc(d)
    d.keys('ctrl-home','down*11','ctrl-f8'); show('breakpoint set'); d.keys('ctrl-f9'); show('at the breakpoint'); d.keys('f4'); show('go to cursor'); d.keys('ctrl-f2'); show('reset'); d.keys('alt-x'); show('exit')
@part
def edit(d,show):
    d.type('TC NEW.C\n'); d.quiet(); d.type('int alpha;\nint beta;\n\tint gamma;\n'); show('typed'); d.keys('up*2','home','shift-down','ctrl-insert'); show('copied'); d.keys('ctrl-end','shift-insert','shift-insert'); show('pasted')
    d.keys('ctrl-pgup'); d.keys('alt-s'); d.quiet(); d.keys('f'); d.quiet(); d.type('beta\n'); show('found'); d.keys('ctrl-l'); show('again'); d.keys('ctrl-pgup'); d.keys('alt-s'); d.quiet(); d.keys('r'); d.quiet(); d.type('beta\tdelta'); show('replace dialog'); d.keys('alt-a'); show('replace'); d.type('yyyy'); show('replaced'); esc(d)
    d.keys('ctrl-k','b'); d.keys('down*2'); d.keys('ctrl-k','k'); show('block'); d.keys('ctrl-k','c'); show('block copied'); d.keys('ctrl-k','v'); show('moved'); d.keys('ctrl-k','i'); show('indented'); d.keys('ctrl-k','u'); show('unindented'); d.keys('ctrl-k','y'); show('deleted')
    d.keys('ctrl-y'); show('line gone'); d.type('garbage'); d.keys('ctrl-q','l'); show('line restored'); d.keys('ctrl-t','ctrl-q','y'); show('word and rest'); d.keys('ctrl-k','1','ctrl-end','ctrl-q','1'); show('marker')
    d.type('{([x])}'); d.keys('left','ctrl-q','bracket_right'); show('pair'); d.keys('f5'); show('zoom'); d.keys('ctrl-f5','left*3','up*2','ret'); show('size'); d.keys('f2'); show('saved')
    d.keys('alt-f'); d.quiet(); d.keys('a'); d.quiet(); d.type('OTHER.C\n'); show('save as'); d.keys('alt-f3'); show('closed'); d.keys('alt-x'); show('exit')
@part
def project(d,show):
    d.type('TC\n'); show('empty'); d.keys('alt-o','ret'); d.quiet(); d.keys('alt-p'); d.quiet(); d.keys('o'); d.quiet(); d.type('TEST.PRJ\n'); show('project'); d.keys('insert'); d.quiet(); d.type('A.C\n'); d.quiet(); d.type('B.C\n'); show('items'); esc(d); show('list')
    d.keys('f9'); d.wait('Press any key',90); show('made'); d.keys('esc'); d.keys('ctrl-f9'); d.keys('alt-f5'); show('output'); d.keys('esc'); d.keys('alt-p'); d.quiet(); d.keys('i'); show('includes'); esc(d); d.keys('alt-p'); d.quiet(); d.keys('l'); show('local options'); esc(d)
    d.keys('alt-c'); d.quiet(); d.keys('b'); d.wait('Press any key',90); show('built'); d.keys('esc'); d.keys('alt-o'); d.quiet(); d.keys('s'); show('save options'); d.keys('ret'); d.quiet(); d.keys('alt-x'); show('exit')
@part
def options(d,show):
    d.type('TC HELLO.CPP\n'); d.quiet(); d.keys('alt-o','ret'); d.quiet(); d.keys('alt-o'); d.quiet(); d.keys('c'); d.quiet(); d.keys('c'); d.quiet(); d.keys('tab*2','down'); show('changed'); d.keys('ret'); d.quiet()
    d.keys('alt-o'); d.quiet(); d.keys('e'); d.quiet(); d.keys('p'); d.quiet(); d.keys('down'); show('preferences'); d.keys('ret'); show('taken'); d.keys('alt-f'); d.quiet(); d.keys('d'); show('dos shell'); d.type('VER\nEXIT\n'); show('from dos')
    d.keys('alt-spc'); d.quiet(); d.keys('a'); show('about'); esc(d); d.keys('alt-f9'); d.wait('Press any key',90); show('compiled large'); d.keys('esc'); d.keys('alt-x'); show('exit')
def one(job):
    exe,name,tag=job; out=[]; files={}
    try:
        with rundos.Dos('%s/w_%s_%s'%(S,name,tag),[(exe,'TC.EXE')]+[(S+'/'+f,f) for f in ('HELLO.CPP','BAD.C','A.C','B.C')]+[(T+'INCLUDE','TCLITE/INCLUDE'),(T+'LIB','TCLITE/LIB')]) as d:
            def show(t): d.quiet(); out.append((t,d.text()))
            try: PARTS[name](d,show)
            except rundos.TimeOut as e: out.append(('TIMEOUT '+str(e)[:60],d.text()))
            try:
                d.exit()
                for f in ('HELLO.EXE','HELLO.OBJ','NEW.C','OTHER.C','TEST.PRJ','TEST.DSK','A.OBJ','TEST.EXE','TCCONFIG.TC','TCDEF.DSK'): files[f]=d.get(f)
            except Exception as e: out.append(('NO EXIT '+str(e)[:200],''))
    except Exception as e: out.append(('FAILED '+repr(e)[:300],''))
    return out,files
def bare(t): return re.sub(r'(?i)(available memory: *)\d+K *', r'\1', t)
def main(a):
    exe=[x for x in a if x.upper().endswith('.EXE')]; names=[x for x in a if x in PARTS] or list(PARTS)
    if len(exe)+len([x for x in a if x in PARTS])!=len(a): raise SystemExit(__doc__)
    other=os.path.abspath(exe[0]) if exe else os.path.join(HERE,'..','build','padded101','out','TC.EXE'); bad=0
    shutil.rmtree(S,ignore_errors=True); os.makedirs(S)
    for n,t in (('HELLO.CPP',HELLO),('BAD.C',BAD),('A.C',A),('B.C',B)): open(S+'/'+n,'w',newline='').write(t)
    with ProcessPoolExecutor(max(1,min(8,(os.cpu_count() or 2)-2))) as e: r=list(e.map(one,[(x,n,t) for n in names for x,t in ((T+'IDE/TC.EXE','A'),(other,'B'))]))
    for n,(oa,fa),(ob,fb) in zip(names,r[::2],r[1::2]):
        for t,o in ('A',oa),('B',ob): open('%s/%s_%s.txt'%(S,n,t),'w').write(''.join('===== %s\n%s\n'%x for x in o))
        diff=[(x[0],y[0],[(p,q) for p,q in zip(x[1].split('\n'),y[1].split('\n')) if bare(p)!=bare(q)]) for x,y in zip(oa,ob) if x[0]!=y[0] or bare(x[1])!=bare(y[1])]
        files=[f for f in fa if fa[f]!=fb.get(f)]; failed=[x[0] for x in oa+ob if x[0].split()[0] in ('TIMEOUT','NO','FAILED')]; wrong=len(diff)+abs(len(oa)-len(ob))+len(failed)+sum(f not in UNSET for f in files); bad+=wrong
        print('%-8s %s: %d screens, %d differ; files that differ: %s%s'%(n,'WRONG' if wrong else 'right',len(oa),len(diff),' '.join(files) or 'none',('; '+' '.join(failed)) if failed else ''))
        for x,y,l in diff[:12]:
            print('   ',x,'|',y)
            for p,q in l[:4]: print('      Borland:',p); print('      this:   ',q)
    return int(bad>0)


if __name__=='__main__': sys.exit(main(sys.argv[1:]))
