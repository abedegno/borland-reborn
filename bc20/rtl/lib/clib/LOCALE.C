/* opts: -O -Z -k- */
/* LOCALE.C: setlocale() and localeconv(), which know the "C" locale only. */
#include <locale.h>
#include <string.h>
#include <limits.h>

static struct lconv C_locale = {
	".", "", "", "", "", "", "", "", "", "",
	CHAR_MAX, CHAR_MAX, CHAR_MAX, CHAR_MAX, CHAR_MAX, CHAR_MAX, CHAR_MAX, CHAR_MAX
};

char *setlocale(int category, const char *locale)	/* the locale's name: NULL for any but "C" and "" */
{
	if (locale == NULL)
		return "C";
	if (*locale && strcmp(locale, "C") != 0)
		return NULL;
	return (char *)locale;
}

struct lconv *localeconv(void)	/* how the locale writes numbers and money */
{
	return &C_locale;
}
