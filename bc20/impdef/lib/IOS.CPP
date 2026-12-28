/* opts: -O -Z -Vs -k- -zE_DATA -zFDATA -zHDGROUP */
/* IOS.CPP: ios: the format and state of a stream.
 * One module of the library, from the files of ../../rtl/lib/iostream.
 * match: the -z switches put the classes' static members in the near data segment, where IMPDEF.EXE
 * has them; the compact model has a far segment for each otherwise. */
#include <iostream.h>
#include <_ios2.h>

#include "STCTR1.CPP"
#include "STCTR2.CPP"
#include "STINIT.CPP"

const long ios::basefield = ios::dec | ios::oct | ios::hex;
const long ios::adjustfield = ios::left | ios::right | ios::internal;
const long ios::floatfield = ios::scientific | ios::fixed;
long ios::nextbit = 16;             /* bitalloc()'s last flag; iostream.h uses bits 0 to 14 */
int ios::usercount = 0;             /* xalloc()'s last index */

/* free the user words */
_Cdecl ios::~ios()
{
    if (userwords) delete userwords;
}

#include "STTIE.CPP"
#include "STFLAGS.CPP"
#include "STSETF2.CPP"
#include "STSETF1.CPP"
#include "STUNSET.CPP"
#include "STDEC.CPP"
#include "STHEX.CPP"
#include "STOCT.CPP"
#include "STCLEAR.CPP"
#include "STSETST.CPP"
#include "STSKIP.CPP"
#include "STBTALC.CPP"
#include "STXALC.CPP"

/* grow the array of user words to n, the new ones zero; if memory is short nothing changes */
void _Cdecl ios::usersize(int n)
{
    ios_user_union *p = new ios_user_union[n];

    if (p) {
        if (nwords) {
            memcpy(p, userwords, nwords * sizeof(ios_user_union));
            delete userwords;
        }
        userwords = p;
        do p[nwords].lword = 0;
        while (++nwords < n);
    }
}

static long nolong = 0;			/* what a bad index gets */

/* user word i, which xalloc() handed out, as a long */
long& _Cdecl ios::iword(int i)
{
	if (i < 1 || usercount < i) return nolong;
	if (nwords < i) usersize(i);
	return nwords < i ? nolong : userwords[i - 1].lword;
}

static void *nopointer = 0;		/* what a bad index gets */

/* the same as a pointer */
void *& _Cdecl ios::pword(int i)
{
	if (i < 1 || usercount < i) return nopointer;
	if (nwords < i) usersize(i);
	return nwords < i ? nopointer : userwords[i - 1].pword;
}
