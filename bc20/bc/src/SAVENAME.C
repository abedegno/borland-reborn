/* target: ovr155_0000 */
/* part: 0000-001B */
/* opts: -mm -p -Y -O -d -y */
/* saving files of the editor: the name without directory and extension. Begin of ovr155 */
#include "FILENAME.H"

static char *bareName(char *to, char *path)
{
    completeName(to, path, 0, 0);
    return to;
}
