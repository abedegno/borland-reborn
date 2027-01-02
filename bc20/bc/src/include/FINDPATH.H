/* FINDPATH.H: functions of FILENAME.C that look for a file in the directories of a list. They stand in another place of it in 3.0 */
/* the next of the directories in PATH, which blanks and semicolons part. Returns the place after it, 0 at the end */
static char * near nextDirectory(char *list, char *directory)
{
	char *end;
	char *path = list;
	int length;

	if (!path || !*path) return 0;
	while (*path && findCharacter(" ;", *path)) path++;
	end = path;
	while (*end && !findCharacter(" ;", *end)) end++;
	copyLetters(directory, path, length = end - path);
	directory[length] = 0;
	return path + length;
}

/* looks for the file in the directories of PATH, and in the current one first (1) or last (2). When it is there, NAME becomes the
   whole name */
int findOnPath(char *name, char *path, int currentToo)
{
	char *rest;
	char directory[68], list[130], found[PATH_SIZE];

	rest = list;
	splitName(copyText(found, name));
	if (currentToo == 1) copyText(list, ".;");
	else list[0] = 0;
	if (path) joinText(list, path);
	if (currentToo == 2) joinText(list, ".;");
	while (rest = nextDirectory(rest, directory)) {
		if (directory[1] == ':') {
			pathDrive[0] = directory[0];
			PUT_LAST(pathDrive + 1, ':');
			copyText(directory, directory + 2);
		} else pathDrive[0] = 0;
		copyText(pathDirectory, directory);
		joinName(found);
		if (fileExists(found)) {
			copyText(name, found);
			return 1;
		}
	}
	return 0;
}
