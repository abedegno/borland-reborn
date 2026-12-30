/* opts: -ms -d */
/* opts101: -ml */
/* MESSAGES.C: the texts of the messages, and the fixed parts of the makefile. */

char msg_memory[] = "Out of memory";
char msg_nofile[] = "Input file not found";		/* never used */
char msg_badprj[] = "Invalid project file";
char msg_empty[] = "Project file is empty";		/* never used */
char msg_diskfull[] = "Disk is full";
#ifdef TC101
char msg_missing[] = "File \"%s\" does not exist";		/* never used */
#else
/* the next six are never used: a warning section for the makefile that no code writes */
char msg_missing[] = "File \"%s\" does not exist";
char msg_warning[] = "Warning:";
char msg_notfound[] = "Not found in the library path : %s\n";
char rule_warning[] = "  @echo WARNING - prj2mak\n";
char rule_correct[] =
	"  @echo Please correct the path of these elements in the makefile,\n"
	"  @echo and delete this warning section\n";
char head_nodebug[] =
	"#\tProject file specifies \"Exclude Debug Information\" on specific\n"
	"#\tfiles.  This is not supported by prj2mak. The makefile will include\n"
	"#\tdebug info for all files.\n\n";
char head_translators[] = "#\t\t*Translator Definitions*\n";
char head_implicit[] = "#\t\t*Implicit Rules*\n";
char head_files[] = "#\t\t*Individual File Dependencies*\n";
char head_path[] = ".PATH.obj =";
char implicit_rules[] =
	".c.obj:\n"
	"  $(CC) -c {$< }\n\n"
	".cpp.obj:\n"
	"  $(CC) -c {$< }\n\n";
char head_lists[] = "#\t\t*List Macros*\n";
char head_explicit[] = "#\t\t*Explicit Rules*\n";
char head_config[] = "#\t\t*Compiler Configuration File*\n";
#endif
