/* opts: -O1 */
/* rtldll30: -P -WDE -O1 */
/* DIRECT.C: opendir(), readdir(), rewinddir() and closedir() */
#include <errno.h>
#include <dirent.h>
#include <dos.h>
#include <stdlib.h>
#include <string.h>

#define MAGIC	0xDD		/* in _d_magic of an open directory */
#define FOUND	(_A_RDONLY | _A_HIDDEN | _A_SYSTEM | _A_SUBDIR)

/* opens a directory for readdir(); NULL if it is not there, or if there is no memory, with errno set */
DIR *opendir(char *dirname)
{
	register char *name;
	register DIR *dir;
	int length;

	length = strlen(dirname);
	if ((name = (char *)malloc(length + 5)) == NULL) {
		errno = ENOMEM;
		return NULL;
	}
	strcpy(name, dirname);
	if (length-- && name[length] != ':' && name[length] != '\\' && name[length] != '/')
		strcat(name, "\\*.*");
	else
		strcat(name, "*.*");
	if ((dir = (DIR *)malloc(sizeof(DIR))) == NULL) {
		errno = ENOMEM;
		free(name);
		return NULL;
	}
	if (_dos_findfirst(name, FOUND, (struct find_t *)dir) != 0) {
		free(name);
		free(dir);
		return NULL;
	}
	dir->_d_dirname = name;
	dir->_d_first = 1;
	dir->_d_magic = MAGIC;
	return dir;
}

/* goes back to the first file */
void rewinddir(DIR *dir)
{
	if (dir->_d_magic != MAGIC)
		return;
	_dos_findfirst(dir->_d_dirname, FOUND, (struct find_t *)dir);
	dir->_d_first = 1;
}

/* the next file; NULL at the end */
struct dirent *readdir(DIR *dir)
{
	if (dir->_d_magic != MAGIC) {
		errno = EBADF;
		return NULL;
	}
	if (!dir->_d_first && _dos_findnext((struct find_t *)dir) != 0)
		return NULL;
	dir->_d_first = 0;
	return &dir->_d_dirent;
}

int closedir(DIR *dir)
{
	if (dir->_d_magic != MAGIC) {
		errno = EBADF;
		return -1;
	}
	dir->_d_magic = 0;
	free(dir->_d_dirname);
	free(dir);
	return 0;
}
