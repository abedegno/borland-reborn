/* opts: -O -Z -Vs */
/* ios destructor, and the static members of ios. */

#if defined(TC101) || defined(BC30)
#include <iostream.h>       /* stdioflush has no definition in 1.01, which doesn't ask for one */
#else
/* match: in the far data models stdioflush alone is in DGROUP, so Borland compiled this with a
   header that declared it near. The iostream.h that was sold does not, and near cannot be put into
   its line `static void _Cdecl (*stdioflush)();`. This macro turns the line into three: two
   member functions nobody defines or calls, and between them the declaration that is wanted. */
typedef void cdecl (*FLUSHER)();
#define stdioflush notused1())(); static FLUSHER near stdioflush; static void (notused2
#include <iostream.h>
#undef stdioflush
#endif
#include "_ios2.h"

const long ios::basefield = ios::dec | ios::oct | ios::hex;
const long ios::adjustfield = ios::left | ios::right | ios::internal;
const long ios::floatfield = ios::scientific | ios::fixed;
long ios::nextbit = 16;             /* bitalloc()'s last flag; iostream.h uses bits 0 to 14 */
int ios::usercount = 0;             /* xalloc()'s last index */
#ifdef BC30
void (*ios::stdioflush)() = 0;
#elif !defined(TC101)
FLUSHER near ios::stdioflush = 0;
#endif

/* free the user words */
_Cdecl ios::~ios()
{
    if (userwords) delete userwords;
}
