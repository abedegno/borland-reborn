/* target: ovr155_0000 */
/* part: 0000-001B */
/* opts: -mm -p -Y -O -Z -d -y */
/* saving files of the editor: a name, with the directory when it has none. Begin of ovr155 */
#include "FILENAME.H"

static char *inDirectory(char *name, char *directory)
{
    completeName(name, directory, 0, 0);
    return name;
}
