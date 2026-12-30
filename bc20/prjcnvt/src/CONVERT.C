/* opts: -ms */
/* opts101: -ml */
/* CONVERT.C: makes the new file's list of files from the old project file. */
#include <stdio.h>
#include "PRJFILE.H"
#include "PRJCNVT.H"

/* writes the section of files. bug: only the files of the list are written: what they depend on
 * (depends) is dropped. */
void write_files(DEP *list, FILE *fp)
{
	begin_files(fp);
	while (list) {
		write_file(list->name, fp);
		list = list->next;
	}
	end_files(fp);
}

/* reads the old project file and writes its files into the new one */
void convert(FILE *in, FILE *out)
{
	DEP *list;

	list = read_list(in);
	if (list == NULL)
		error(msg_empty);
	write_files(list, out);
}
