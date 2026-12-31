/* opts: -O1 */
/* ERRORMSG.C: __ErrorMessage(), which writes a text to the standard error, or under Windows shows it in a message box */
#include <io.h>
#include <string.h>
#ifdef _Windows
#include <_winrtl.h>
#endif

void __ErrorMessage(const char *text)
{
#ifdef _Windows
    _errorBox(text);
#else
    _write(2, text, strlen(text));
#endif
}
