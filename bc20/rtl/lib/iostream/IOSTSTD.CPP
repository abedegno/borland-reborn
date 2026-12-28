/* opts: -O -Z -k- -Vs */
/* The standard streams cin, cout, cerr and clog. */
#include <iostream.h>
#include <fstream.h>
#include <io.h>

istream_withassign cin;
ostream_withassign cout;
ostream_withassign cerr;
ostream_withassign clog;

/* The buffers on handles 0, 1 and 2; cerr and clog share the last. */
static filebuf *stdin_buf, *stdout_buf, *stderr_buf;

/* Places an object where the caller says. */
inline void *operator new(size_t, void *place)
{
    return place;
}

/* Makes the buffers and the streams. It runs before the constructors of static objects
   (priority 16 against 32), so that those can use the streams; that is why it calls the
   streams' constructors itself. The compiler calls them again later; what init and
   setf set stays, because they only set the virtual tables, gcount_ and userwords.
   match: compiled without stack frames (-k-), unlike the rest of the library. */
static void Iostream_init()
{
    stdin_buf = new filebuf(0);
    stdout_buf = new filebuf(1);
    stderr_buf = new filebuf(2);

    new (&cin) istream_withassign;
    new (&cout) ostream_withassign;
    new (&cerr) ostream_withassign;
    new (&clog) ostream_withassign;
    cin = stdin_buf;
    cout = stdout_buf;
    clog = stderr_buf;
    cerr = stderr_buf;

    cin.tie(&cout);
    clog.tie(&cout);
    cerr.tie(&cout);
    cerr.setf(ios::unitbuf);
    if (isatty(1))
        cout.setf(ios::unitbuf);
}

/* Deletes the buffers, which writes what is still in them. It runs after the destructors
   of static objects. */
void Iostream_delete()
{
    delete stdin_buf;
    delete stdout_buf;
    delete stderr_buf;
}

#pragma startup Iostream_init 16
#pragma exit Iostream_delete 16
