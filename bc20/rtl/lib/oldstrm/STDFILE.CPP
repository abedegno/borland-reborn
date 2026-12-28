/* opts: -O -Z -Vs -k- */
/* library: OLDSTRM */
/* STDFILE.CPP: the old stream library's standard streams, cout, cin and cerr, with their buffers, and
   the whitespace object WS. */
#include <stream.h>

static filebuf outbuf(stdout);
ostream cout(&outbuf);

static filebuf inbuf(stdin);
istream cin(&inbuf, 1, &cout);

static filebuf errbuf(stderr);
ostream cerr(&errbuf);

whitespace WS = { 0 };
