/* opts: -O1 */
/* ERRORMSG.C: __ErrorMessage(), which writes a text to the standard error */
#include <io.h>
#include <string.h>

void __ErrorMessage(const char *text)
{
    _write(2, text, strlen(text));
}
