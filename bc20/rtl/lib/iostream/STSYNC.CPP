/* opts: -O -Z -Vs -k- */
/* ios::sync_with_stdio. */
#include <stdiostr.h>

static int done = 0;
static stdiobuf *stdinbuf, *stdoutbuf, *stderrbuf;

/* put cin, cout, cerr and clog on stdin, stdout and stderr, once, so that both can be used */
void _Cdecl ios::sync_with_stdio()
{
    if (done) return;
    done = 1;
    cin.sync();
    cout.flush();
    clog.flush();
    /* end the old buffers' use without freeing their memory */
    cin.rdbuf()->streambuf::~streambuf();
    cout.rdbuf()->streambuf::~streambuf();
    clog.rdbuf()->streambuf::~streambuf();
    stdinbuf = new stdiobuf(stdin);
    stdoutbuf = new stdiobuf(stdout);
    stderrbuf = new stdiobuf(stderr);
    cin = stdinbuf;
    cout = stdoutbuf;
    clog = stderrbuf;
    cerr = stderrbuf;
    cout.setf(unitbuf);
    clog.setf(unitbuf);
}
