/* opts: -ms */
/* SCRIPT.C: what the INSTALL of Turbo C++ 1.01 installs and how: the texts, the menus, the settings, the disks, and
   what to do with the files. Only data; INTERP.C and RULES.C carry it out. INSTALL.H describes the structures */
#include <stdlib.h>
#include <io.h>
#include <dir.h>
#include "INSTALL.H"

/* the kinds of text; next is the part that follows, or 0 */
#define LITERAL(string, next)	{ TEXT_LITERAL, string, next }
#define VALUE(setting, next)	{ TEXT_SETTING, &setting, next }
#define THEFILE(next)		{ TEXT_FILE, 0, next }		/* the file that is being installed */
#define PATHOF(text, next)	{ TEXT_PATH, &text, next }
#define NAMEOF(text, next)	{ TEXT_NAME, &text, next }

extern struct setting dir_main, dir_bin, dir_lib, dir_include, dir_bgi, dir_tour, dir_class,
	dir_classsource, dir_classinclude, dir_classlib, dir_classexamples, dir_examples, dir_tcalc,
	dir_startup, list_models, model, floatingpoint, with_unpacking, with_tour, with_small, with_medium,
	with_compact, with_large, with_huge;
extern struct menu modelsmenu;
extern struct rules installation[];
int	patchcfg(char *file, char *includedir, char *libdir);

struct disk *disks;	/* the disks of the size the user has, and how many */
int diskcount;

/* ---- texts ---- */
char file_dummy[] = "\\DUMMY.DMY";
char file_unzip[] = "\\UNZIP.EXE";
char option_overwrite[] = "-o";
char file_thelp[] = "\\THELP.COM";
char file_tchelp[] = "\\TCHELP.TCH";
char thelp_options[] = "-W -F";
char text_baddir[] = "Invalid directory name or format.";
char help_main[] =
	"Press ENTER to change the directory in which to place the Turbo C++ executable files and system "
	"files.  This includes the configuration files and the help file.";
char help_lib[] =
	"Press ENTER to change the directory in which to place library and object files necessary for "
	"the Turbo C++ runtime library of functions.";
char help_bin[] =
	"Press ENTER to change the directory in which to place the binary executable files.  This "
	"includes the Turbo C++ compiler and utilities.";
char help_include[] =
	"Press ENTER to change the directory in which to place the header files.  These files end in the "
	".H extension.";
char help_bgi[] =
	"Press ENTER to change the directory in which to place all the files necessary to use the "
	"Borland Graphics Interface (BGI).  This includes the graphics drivers, fonts, and example files.";
char help_tour[] = "Press ENTER to change the directory in which to place the Turbo C++ Tour files.";
char help_with_tour[] = "This option determines whether to install the Turbo C++ Tour.";
char help_class[] = "Press ENTER to change the directory in which to place the Turbo C++ Class Library files.";
char help_examples[] =
	"Press ENTER to change the directory in which to place the example files.  This includes "
	"TurboCalc, examples from the User guide, and files to demonstrate linking Turbo C++ to Turbo "
	"Pascal.";
char help_unpacking[] =
	"The example files come archived (they end in the .ZIP extension). If they are not unpacked, you "
	"must enter the UNZIP command to access the files.  Packed (archived) files take up less room on "
	"your hard drive.";
char help_dirs[] =
	"This screen allows you to specify where Turbo C++ files are copied. To change a path, move the "
	"selection bar there and press ENTER.";
char help_start[] =
	"Selecting this option will begin copying files to your hard drive into the directories "
	"specified above.";
char text_done[] =
	"Turbo C++ is now installed on your system.  All the necessary files have been copied to your "
	"hard drive and a configuration file has been created for the command-line version of the "
	"compiler. You should now read the README file by typing README and pressing ENTER in your Turbo "
	"C++ directory. Next, make sure the line:\n  FILES = 20\n"
	"is in your CONFIG.SYS file and ";
char text_done_path[] = " is in your path.  For example:\n  PATH=C:\\BIN;";
char text_done_key[] = "\n           Press any key to continue";
char help_sourcedrive[] =
	"Enter the drive from which you wish the INSTALL utility to copy files. Typically, this is the "
	"drive that contains the INSTALL disk.";
char text_welcome[] =
	"Welcome to the Turbo C++ installation program.  This program will copy the files needed to "
	"install Turbo C++ on your system.  You will need about 7.5 megabytes of available disk space if "
	"you wish to install all the memory models, unpack the examples, and copy the Tour files.\n\n"
	"Press ENTER to continue, ESC to quit.";
char text_copyright[] = " Copyright (c) 1991 by Borland International, Inc. ";
char help_modelmenu[] =
	"Selecting this option will allow you to select which memory models to copy on to your hard "
	"drive.  By default all of them will be installed.";
char help_small[] =
	"The small memory model allows 64k for code and 64k for data. The tiny memory model allows up to "
	"64k for code and data.  Certain tiny model programs can also be made into .COM files. For a "
	"complete description of the small memory model, see the User's Guide.";
char help_compact[] =
	"The compact memory model allows up to 64k for code, 64k for static data, and 1 Meg for dynamic "
	"data.  For a complete description of the compact memory model, see the User's Guide.";
char help_medium[] =
	"The medium memory model allows up to 1 Meg for code and 64k for data.  For a complete "
	"description of the medium memory model, see the User's Guide.";
char help_large[] =
	"The large memory model allows up to 1 Meg for code, 64k for static data, and 1 Meg for dynamic "
	"data.  For a complete description of the large memory model, see the User's Guide.";
char help_huge[] =
	"The huge memory model allows up to 1 Meg for code and 1 Meg for data.  For a complete "
	"description of the huge memory model, see the User's Guide.";
char help_models[] =
	"Move the cursor to the memory model you wish to change.  Press ENTER to toggle between Yes and "
	"No.";
char help_sourcepath[] = "Enter the path to the directory containing the Turbo C++ files.";
char text_nospace[] =
	"Warning: There may not be enough available disk space to install the full Turbo C++.  You may "
	"be able to install if you:\n\n"
	"1) Are not installing all of the memory models\n"
	"2) Decided not to unpack the examples\n"
	"3) Already installed a copy of Turbo C++\n\n"
	"Press ESC for previous menu or any other key\n"
	"to continue installation.";
char text_yes[] = "Yes ";
char text_no[] = "No  ";
char text_tour[] =
	"For a tutorial on the Turbo C++ integrated environment, change to the Turbo C++ Tour directory "
	"and run the Turbo C++ Tour.\n"
	"For example:\n\n"
	"Change to: ";
char text_tctour[] = "\n And type: TCTOUR\n";

/* ---- the title, with its place on the screen */
struct box title = { " Turbo C++ 2nd Edition Installation Utility ", 0, 1 };
struct box copyright = { text_copyright, 0, 5 };
struct box welcome = { text_welcome, 0, 9 };

/* ---- colours: monochrome, colour, black and white */
char background[] = { 0x07, 0x01, 0x07 };
char menucolor[] = { 0x07, 0x70, 0x07 };
char barcolor[] = { 0x70, 0x0f, 0x70 };
char errorcolor[] = { 0x0f, 0x1f, 0x0f };
char statuscolor[] = { 0x07, 0x70, 0x07 };
char hotcolor[] = { 0x0f, 0x74, 0x0f };
char textcolor[] = { 0x07, 0x17, 0x07 };
char askcolor[] = { 0x07, 0x4f, 0x07 };
char unused = 1;	/* nothing uses it; its name and its use are not known */

/* ---- texts made from parts. val_: the value of a setting; in_: a path in the directory of a setting; note_: what
   the notes say when a program runs */
struct text sub_tc = LITERAL("\\TC", 0);
struct text sub_dummy = LITERAL(file_dummy, 0);
struct text in_main_dummy = VALUE(dir_main, &sub_dummy);
struct text t_baddir = LITERAL(text_baddir, 0);
struct text sub_bin = LITERAL("\\BIN", 0);
struct text in_main_bin = VALUE(dir_main, &sub_bin);
struct text in_bin_dummy = VALUE(dir_bin, &sub_dummy);
struct text sub_lib = LITERAL("\\LIB", 0);
struct text in_main_lib = VALUE(dir_main, &sub_lib);
struct text in_lib_dummy = VALUE(dir_lib, &sub_dummy);
struct text sub_include = LITERAL("\\INCLUDE", 0);
struct text in_main_include = VALUE(dir_main, &sub_include);
struct text in_include_dummy = VALUE(dir_include, &sub_dummy);
struct text sub_bgi = LITERAL("\\BGI", 0);
struct text in_main_bgi = VALUE(dir_main, &sub_bgi);
struct text in_bgi_dummy = VALUE(dir_bgi, &sub_dummy);
struct text sub_tour = LITERAL("\\TOUR", 0);
struct text in_main_tour = VALUE(dir_main, &sub_tour);
struct text in_tour_dummy = VALUE(dir_tour, &sub_dummy);
struct text sub_classlib = LITERAL("\\CLASSLIB", 0);
struct text in_main_classlib = VALUE(dir_main, &sub_classlib);
struct text in_class_dummy = VALUE(dir_class, &sub_dummy);
struct text sub_source = LITERAL("\\SOURCE", 0);
struct text in_class_source = VALUE(dir_class, &sub_source);
struct text in_class_include = VALUE(dir_class, &sub_include);
struct text in_class_lib = VALUE(dir_class, &sub_lib);
struct text sub_examples = LITERAL("\\EXAMPLES", 0);
struct text in_class_examples = VALUE(dir_class, &sub_examples);
struct text in_main_examples = VALUE(dir_main, &sub_examples);
struct text in_examples_dummy = VALUE(dir_examples, &sub_dummy);
struct text sub_tcalc = LITERAL("\\TCALC", 0);
struct text in_examples_tcalc = VALUE(dir_examples, &sub_tcalc);
struct text in_tcalc_dummy = VALUE(dir_tcalc, &sub_dummy);
struct text sub_startup = LITERAL("\\STARTUP", 0);
struct text in_examples_startup = VALUE(dir_examples, &sub_startup);
struct text in_startup_dummy = VALUE(dir_startup, &sub_dummy);
struct text t_s_m_c_l_h = LITERAL("[ S M C L H ]", 0);
struct text t_small_tiny = LITERAL("Small/Tiny", 0);
struct text t_medium = LITERAL("Medium", 0);
struct text t_compact = LITERAL("Compact", 0);
struct text t_large = LITERAL("Large", 0);
struct text t_huge = LITERAL("Huge", 0);
struct text t_emulation = LITERAL("Emulation   ", 0);
struct text t_8087_80287 = LITERAL("8087/80287  ", 0);
struct text t_none = LITERAL("None        ", 0);
struct text t_yes = LITERAL(text_yes, 0);
struct text t_no = LITERAL(text_no, 0);
struct text t_disk1_dsk = LITERAL("DISK1.DSK", 0);
struct text t_disk2_dsk = LITERAL("DISK2.DSK", 0);
struct text t_disk3_dsk = LITERAL("DISK3.DSK", 0);
struct text t_disk4_dsk = LITERAL("DISK4.DSK", 0);
struct text t_disk5_dsk = LITERAL("DISK5.DSK", 0);
struct text t_disk6_dsk = LITERAL("DISK6.DSK", 0);
struct text t_disk7_dsk = LITERAL("DISK7.DSK", 0);
struct text t_disk8_dsk = LITERAL("DISK8.DSK", 0);
struct text t_nospace = LITERAL(text_nospace, 0);
struct text val_main = VALUE(dir_main, 0);
struct text label_main = LITERAL(" Turbo C++ Directory:          ", &val_main);
struct text t_help_main = LITERAL(help_main, 0);
struct text val_bin = VALUE(dir_bin, 0);
struct text label_bin = LITERAL(" Binary Files Subdirectory:    ", &val_bin);
struct text t_help_bin = LITERAL(help_bin, 0);
struct text val_include = VALUE(dir_include, 0);
struct text label_include = LITERAL(" Header Files Subdirectory:    ", &val_include);
struct text t_help_include = LITERAL(help_include, 0);
struct text val_lib = VALUE(dir_lib, 0);
struct text label_lib = LITERAL(" Library Subdirectory:         ", &val_lib);
struct text t_help_lib = LITERAL(help_lib, 0);
struct text val_bgi = VALUE(dir_bgi, 0);
struct text label_bgi = LITERAL(" BGI Subdirectory:             ", &val_bgi);
struct text t_help_bgi = LITERAL(help_bgi, 0);
struct text val_tour = VALUE(dir_tour, 0);
struct text label_tour = LITERAL(" Tour Subdirectory:            ", &val_tour);
struct text t_help_tour = LITERAL(help_tour, 0);
struct text val_class = VALUE(dir_class, 0);
struct text label_class = LITERAL(" Class Library Subdirectory:   ", &val_class);
struct text t_help_class = LITERAL(help_class, 0);
struct text val_examples = VALUE(dir_examples, 0);
struct text label_examples = LITERAL(" Examples Subdirectory:        ", &val_examples);
struct text t_help_examples = LITERAL(help_examples, 0);
struct text val_with_tour = VALUE(with_tour, 0);
struct text label_with_tour = LITERAL(" Install Tour:                 ", &val_with_tour);
struct text t_help_with_tour = LITERAL(help_with_tour, 0);
struct text val_unpacking = VALUE(with_unpacking, 0);
struct text label_unpacking = LITERAL(" Unpack Examples:              ", &val_unpacking);
struct text t_help_unpacking = LITERAL(help_unpacking, 0);
struct text val_models = VALUE(list_models, 0);
struct text label_models = LITERAL(" Memory Models...              ", &val_models);
struct text t_help_modelmenu = LITERAL(help_modelmenu, 0);
struct text t_start_installation = LITERAL(" Start Installation", 0);
struct text t_help_start = LITERAL(help_start, 0);
struct text t_f1 = LITERAL("F1", 0);
struct text t_help = LITERAL("Help", 0);
struct text t_help_dirs = LITERAL(help_dirs, 0);
struct text t_f9 = LITERAL("F9", 0);
struct text t_start_the_installation = LITERAL("Start the installation", 0);
struct text t_enter = LITERAL("ENTER", 0);
struct text t_select = LITERAL("Select", 0);
struct text t_esc = LITERAL("ESC", 0);
struct text t_previous = LITERAL("Previous", 0);
struct text val_small = VALUE(with_small, 0);
struct text label_small = LITERAL(" Install Small/Tiny: ", &val_small);
struct text t_help_small = LITERAL(help_small, 0);
struct text val_compact = VALUE(with_compact, 0);
struct text label_compact = LITERAL(" Install Compact:    ", &val_compact);
struct text t_help_compact = LITERAL(help_compact, 0);
struct text val_medium = VALUE(with_medium, 0);
struct text label_medium = LITERAL(" Install Medium:     ", &val_medium);
struct text t_help_medium = LITERAL(help_medium, 0);
struct text val_large = VALUE(with_large, 0);
struct text label_large = LITERAL(" Install Large:      ", &val_large);
struct text t_help_large = LITERAL(help_large, 0);
struct text val_huge = VALUE(with_huge, 0);
struct text label_huge = LITERAL(" Install Huge:       ", &val_huge);
struct text t_help_huge = LITERAL(help_huge, 0);
struct text t_help_models = LITERAL(help_models, 0);
struct text t_open = LITERAL("[ ", 0);
struct text t_s = LITERAL("S ", 0);
struct text in_models_s = VALUE(list_models, &t_s);
struct text t_m = LITERAL("M ", 0);
struct text in_models_m = VALUE(list_models, &t_m);
struct text t_c = LITERAL("C ", 0);
struct text in_models_c = VALUE(list_models, &t_c);
struct text t_l = LITERAL("L ", 0);
struct text in_models_l = VALUE(list_models, &t_l);
struct text t_h = LITERAL("H ", 0);
struct text in_models_h = VALUE(list_models, &t_h);
struct text t_close = LITERAL("]", 0);
struct text in_models_close = VALUE(list_models, &t_close);
struct text t_pkno386_y = LITERAL("PKNO386=Y", 0);
struct text t_unzip_exe = LITERAL("UNZIP.EXE", 0);
struct text sub_unzip_exe = LITERAL("\\UNZIP.EXE", 0);
struct text in_bin_unzip_exe = VALUE(dir_bin, &sub_unzip_exe);
struct text sub_unzip = LITERAL(file_unzip, 0);
struct text in_bin_unzip = VALUE(dir_bin, &sub_unzip);
struct text t_option_overwrite = LITERAL(option_overwrite, 0);
struct text the_file = THEFILE(0);
struct text arg_bgi = LITERAL(" ", &val_bgi);
struct text file_bgi = THEFILE(&arg_bgi);
struct text blank_bgi = LITERAL(" ", &file_bgi);
struct text unzip_bgi = PATHOF(in_bin_unzip, &blank_bgi);
struct text note_bgi = LITERAL("\n Executing:\n     ", &unzip_bgi);
/* the rules for the files compare the settings with texts of their own, t_rule_yes and t_rule_no */
struct text t_rule_yes = LITERAL("Yes ", 0);
struct text arg_tour = LITERAL(" ", &val_tour);
struct text file_tour = THEFILE(&arg_tour);
struct text blank_tour = LITERAL(" ", &file_tour);
struct text unzip_tour = PATHOF(in_bin_unzip, &blank_tour);
struct text note_tour = LITERAL("\n Executing:\n     ", &unzip_tour);
struct text t_rule_no = LITERAL("No  ", 0);
struct text in_classsource_dummy = VALUE(dir_classsource, &sub_dummy);
struct text t_blank = LITERAL(" ", 0);
struct text t_nothing = LITERAL("", 0);
struct text val_classsource = VALUE(dir_classsource, 0);
struct text arg_classsource = LITERAL(" ", &val_classsource);
struct text file_classsource = THEFILE(&arg_classsource);
struct text blank_classsource = LITERAL(" ", &file_classsource);
struct text unzip_classsource = PATHOF(in_bin_unzip, &blank_classsource);
struct text note_classsource = LITERAL("\n Executing:\n     ", &unzip_classsource);
struct text sub_classlib_doc = LITERAL("\\CLASSLIB.DOC", 0);
struct text in_classsource_classlib_doc = VALUE(dir_classsource, &sub_classlib_doc);
struct text in_class_classlib_doc = VALUE(dir_class, &sub_classlib_doc);
struct text in_classinclude_dummy = VALUE(dir_classinclude, &sub_dummy);
struct text val_classinclude = VALUE(dir_classinclude, 0);
struct text arg_classinclude = LITERAL(" ", &val_classinclude);
struct text file_classinclude = THEFILE(&arg_classinclude);
struct text blank_classinclude = LITERAL(" ", &file_classinclude);
struct text unzip_classinclude = PATHOF(in_bin_unzip, &blank_classinclude);
struct text note_classinclude = LITERAL("\n Executing:\n     ", &unzip_classinclude);
struct text in_classlib_dummy = VALUE(dir_classlib, &sub_dummy);
struct text val_classlib = VALUE(dir_classlib, 0);
struct text arg_classlib = LITERAL(" ", &val_classlib);
struct text file_classlib = THEFILE(&arg_classlib);
struct text blank_classlib = LITERAL(" ", &file_classlib);
struct text unzip_classlib = PATHOF(in_bin_unzip, &blank_classlib);
struct text note_classlib = LITERAL("\n Executing:\n     ", &unzip_classlib);
struct text in_classexamples_dummy = VALUE(dir_classexamples, &sub_dummy);
struct text val_classexamples = VALUE(dir_classexamples, 0);
struct text arg_classexamples = LITERAL(" ", &val_classexamples);
struct text file_classexamples = THEFILE(&arg_classexamples);
struct text blank_classexamples = LITERAL(" ", &file_classexamples);
struct text unzip_classexamples = PATHOF(in_bin_unzip, &blank_classexamples);
struct text note_classexamples = LITERAL("\n Executing:\n     ", &unzip_classexamples);
struct text arg_examples = LITERAL(" ", &val_examples);
struct text file_examples = THEFILE(&arg_examples);
struct text blank_examples = LITERAL(" ", &file_examples);
struct text unzip_examples = PATHOF(in_bin_unzip, &blank_examples);
struct text note_examples = LITERAL("\n Executing:\n     ", &unzip_examples);
struct text name_of_file = NAMEOF(the_file, 0);
struct text in_examples_name_of_file = VALUE(dir_examples, &name_of_file);
struct text val_tcalc = VALUE(dir_tcalc, 0);
struct text arg_tcalc = LITERAL(" ", &val_tcalc);
struct text file_tcalc = THEFILE(&arg_tcalc);
struct text blank_tcalc = LITERAL(" ", &file_tcalc);
struct text unzip_tcalc = PATHOF(in_bin_unzip, &blank_tcalc);
struct text note_tcalc = LITERAL("\n Executing:\n     ", &unzip_tcalc);
struct text val_startup = VALUE(dir_startup, 0);
struct text arg_startup = LITERAL(" ", &val_startup);
struct text file_startup = THEFILE(&arg_startup);
struct text blank_startup = LITERAL(" ", &file_startup);
struct text unzip_startup = PATHOF(in_bin_unzip, &blank_startup);
struct text note_startup = LITERAL("\n Executing:\n     ", &unzip_startup);
struct text arg_include = LITERAL(" ", &val_include);
struct text file_include = THEFILE(&arg_include);
struct text blank_include = LITERAL(" ", &file_include);
struct text unzip_include = PATHOF(in_bin_unzip, &blank_include);
struct text note_include = LITERAL("\n Executing:\n     ", &unzip_include);
struct text sub_stat_h = LITERAL("\\STAT.H", 0);
struct text in_include_stat_h = VALUE(dir_include, &sub_stat_h);
struct text sub_sys_stat_h = LITERAL("\\SYS\\STAT.H", 0);
struct text in_include_sys_stat_h = VALUE(dir_include, &sub_sys_stat_h);
struct text sub_timeb_h = LITERAL("\\TIMEB.H", 0);
struct text in_include_timeb_h = VALUE(dir_include, &sub_timeb_h);
struct text sub_sys_timeb_h = LITERAL("\\SYS\\TIMEB.H", 0);
struct text in_include_sys_timeb_h = VALUE(dir_include, &sub_sys_timeb_h);
struct text sub_types_h = LITERAL("\\TYPES.H", 0);
struct text in_include_types_h = VALUE(dir_include, &sub_types_h);
struct text sub_sys_types_h = LITERAL("\\SYS\\TYPES.H", 0);
struct text in_include_sys_types_h = VALUE(dir_include, &sub_sys_types_h);
struct text arg_lib = LITERAL(" ", &val_lib);
struct text file_lib = THEFILE(&arg_lib);
struct text blank_lib = LITERAL(" ", &file_lib);
struct text unzip_lib = PATHOF(in_bin_unzip, &blank_lib);
struct text note_lib = LITERAL("\n Executing:\n     ", &unzip_lib);
struct text arg_bin = LITERAL(" ", &val_bin);
struct text file_bin = THEFILE(&arg_bin);
struct text blank_bin = LITERAL(" ", &file_bin);
struct text unzip_bin = PATHOF(in_bin_unzip, &blank_bin);
struct text note_bin = LITERAL("\n Executing:\n     ", &unzip_bin);
struct text sub_turboc_cfg = LITERAL("\\TURBOC.CFG", 0);
struct text in_bin_turboc_cfg = VALUE(dir_bin, &sub_turboc_cfg);
struct text t_newline = LITERAL("\r\n", 0);
struct text in_lib_newline = VALUE(dir_lib, &t_newline);
struct text t_newline_libswitch = LITERAL("\r\n-L", &in_lib_newline);
struct text in_include_newline_libswitch = VALUE(dir_include, &t_newline_libswitch);
struct text t_includeswitch = LITERAL("-I", &in_include_newline_libswitch);
struct text arg_main = LITERAL(" ", &val_main);
struct text file_main = THEFILE(&arg_main);
struct text blank_main = LITERAL(" ", &file_main);
struct text unzip_main = PATHOF(in_bin_unzip, &blank_main);
struct text note_main = LITERAL("\n Executing:\n     ", &unzip_main);
struct text sub_tc_zip = LITERAL("\\TC.ZIP", 0);
struct text in_bin_tc_zip = VALUE(dir_bin, &sub_tc_zip);
struct text sub_help_zip = LITERAL("\\HELP.ZIP", 0);
struct text in_bin_help_zip = VALUE(dir_bin, &sub_help_zip);
struct text in_main_name_of_file = VALUE(dir_main, &name_of_file);
struct text in_bin_name_of_file = VALUE(dir_bin, &name_of_file);
struct text sub_help = LITERAL("\\HELP", 0);
struct text in_bin_help = VALUE(dir_bin, &sub_help);
struct text arg_helpzip = LITERAL(" HELP.ZIP ", &val_bin);
struct text unzip_helpzip = PATHOF(in_bin_unzip, &arg_helpzip);
struct text note_helpzip = LITERAL("\n Executing:\n     ", &unzip_helpzip);
struct text sub_thelp_com = LITERAL(file_thelp, 0);
struct text in_bin_thelp_com = VALUE(dir_bin, &sub_thelp_com);
struct text sub_tchelp_tch = LITERAL(file_tchelp, 0);
struct text in_bin_tchelp_tch = VALUE(dir_bin, &sub_tchelp_tch);
struct text t_thelp_options = LITERAL(thelp_options, &in_bin_tchelp_tch);
struct text in_bin_tc = VALUE(dir_bin, &sub_tc);
struct text arg_tczip = LITERAL(" TC.ZIP ", &val_bin);
struct text unzip_tczip = PATHOF(in_bin_unzip, &arg_tczip);
struct text note_tczip = LITERAL("\n Executing:\n     ", &unzip_tczip);
struct text sub_tc_exe = LITERAL("\\TC.EXE", 0);
struct text in_bin_tc_exe = VALUE(dir_bin, &sub_tc_exe);
struct text sub_thelp_com2 = LITERAL("\\THELP.COM", 0);
struct text in_bin_thelp_com2 = VALUE(dir_bin, &sub_thelp_com2);
struct text sub_tchelp_tch2 = LITERAL("\\TCHELP.TCH", 0);
struct text in_bin_tchelp_tch2 = VALUE(dir_bin, &sub_tchelp_tch2);
struct text t_f = LITERAL("/F", &in_bin_tchelp_tch2);
struct text t_w = LITERAL("/W", 0);
struct text t_done_key = LITERAL(text_done_key, 0);
struct text in_bin_done_key = VALUE(dir_bin, &t_done_key);
struct text t_done_path = LITERAL(text_done_path, &in_bin_done_key);
struct text in_bin_done_path = VALUE(dir_bin, &t_done_path);
struct text t_done = LITERAL(text_done, &in_bin_done_path);
struct text t_tctour = LITERAL(text_tctour, &t_done_key);
struct text in_tour_tctour = VALUE(dir_tour, &t_tctour);
struct text t_tour = LITERAL(text_tour, &in_tour_tctour);

/* ---- the choices of a setting, and the arguments of programs and functions */
struct text *model_choices[] = { &t_small_tiny, &t_medium, &t_compact, &t_large, &t_huge, 0 };
struct text *floatingpoint_choices[] = { &t_emulation, &t_8087_80287, &t_none, 0 };
struct text *yes_or_no[] = { &t_yes, &t_no, 0 };
struct text *args_pkno386_y[] = { &t_pkno386_y, 0 };
struct text *args_unzip_exe[] = { &t_unzip_exe, &in_bin_unzip_exe, 0 };
struct text *args_unzip_bgi[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_bgi, 0 };
struct text *args_unzip_tour[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_tour, 0 };
struct text *args_rmdir_tour[] = { &val_tour, 0 };
struct text *args_classsource_dummy[] = { &in_classsource_dummy, &t_blank, 0 };
struct text *args_unzip_classsource[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_classsource, 0 };
struct text *args_classsource_classlib_doc[] = { &in_classsource_classlib_doc, &in_class_classlib_doc, 0 };
struct text *args_classinclude_dummy[] = { &in_classinclude_dummy, &t_blank, 0 };
struct text *args_unzip_classinclude[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_classinclude, 0 };
struct text *args_classlib_dummy[] = { &in_classlib_dummy, &t_blank, 0 };
struct text *args_unzip_classlib[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_classlib, 0 };
struct text *args_classexamples_dummy[] = { &in_classexamples_dummy, &t_blank, 0 };
struct text *args_unzip_classexamples[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_classexamples, 0 };
struct text *args_unzip_examples[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_examples, 0 };
struct text *args_copy_examples[] = { &the_file, &in_examples_name_of_file, 0 };
struct text *args_tcalc_dummy[] = { &in_tcalc_dummy, &t_blank, 0 };
struct text *args_unzip_tcalc[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_tcalc, 0 };
struct text *args_startup_dummy[] = { &in_startup_dummy, &t_blank, 0 };
struct text *args_unzip_startup[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_startup, 0 };
struct text *args_unzip_include[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_include, 0 };
struct text *args_include_stat_h[] = { &in_include_stat_h, &in_include_sys_stat_h, 0 };
struct text *args_include_timeb_h[] = { &in_include_timeb_h, &in_include_sys_timeb_h, 0 };
struct text *args_include_types_h[] = { &in_include_types_h, &in_include_sys_types_h, 0 };
struct text *args_unzip_lib[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_lib, 0 };
struct text *args_unzip_bin[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_bin, 0 };
struct text *args_bin_turboc_cfg[] = { &in_bin_turboc_cfg, &t_includeswitch, 0 };
struct text *args_unzip_main[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_main, 0 };
struct text *args_copy_bin_tc_zip[] = { &the_file, &in_bin_tc_zip, 0 };
struct text *args_copy_bin_help_zip[] = { &the_file, &in_bin_help_zip, 0 };
struct text *args_copy_main[] = { &the_file, &in_main_name_of_file, 0 };
struct text *args_copy_bin[] = { &the_file, &in_bin_name_of_file, 0 };
struct text *args_unzip_bin_help[] = { &in_bin_unzip, &t_option_overwrite, &in_bin_help, &val_bin, 0 };
struct text *args_bin_help_zip[] = { &in_bin_help_zip, 0 };
struct text *args_bin_thelp_com[] = { &in_bin_thelp_com, &t_thelp_options, 0 };
struct text *args_unzip_bin_tc[] = { &in_bin_unzip, &t_option_overwrite, &in_bin_tc, &val_bin, 0 };
struct text *args_bin_tc_zip[] = { &in_bin_tc_zip, 0 };
struct text *args_bin_tc_exe[] = { &in_bin_tc_exe, &val_include, &val_lib, 0 };
struct text *args_bin_thelp_com2[] = { &in_bin_thelp_com2, &t_f, &t_w, 0 };

/* ---- tests: of directories, and to know the disks by a file */
struct check can_write_main = { CHECK_WRITE, &in_main_dummy };
struct check can_write_bin = { CHECK_WRITE, &in_bin_dummy };
struct check can_write_lib = { CHECK_WRITE, &in_lib_dummy };
struct check can_write_include = { CHECK_WRITE, &in_include_dummy };
struct check can_write_bgi = { CHECK_WRITE, &in_bgi_dummy };
struct check can_write_tour = { CHECK_WRITE, &in_tour_dummy };
struct check can_write_class = { CHECK_WRITE, &in_class_dummy };
struct check can_write_examples = { CHECK_WRITE, &in_examples_dummy };
struct check can_write_tcalc = { CHECK_WRITE, &in_tcalc_dummy };
struct check can_write_startup = { CHECK_WRITE, &in_startup_dummy };
struct check is_disk_1 = { CHECK_FILE, &t_disk1_dsk };
struct check is_disk_2 = { CHECK_FILE, &t_disk2_dsk };
struct check is_disk_3 = { CHECK_FILE, &t_disk3_dsk };
struct check is_disk_4 = { CHECK_FILE, &t_disk4_dsk };
struct check is_disk_5 = { CHECK_FILE, &t_disk5_dsk };
struct check is_disk_6 = { CHECK_FILE, &t_disk6_dsk };
struct check is_disk_7 = { CHECK_FILE, &t_disk7_dsk };
struct check is_disk_8 = { CHECK_FILE, &t_disk8_dsk };

/* ---- settings: directories, lists for the main menu, and Yes or No */
struct setting dir_main = { SET_PATH, 0, &sub_tc, &can_write_main, &t_baddir };
struct setting dir_bin = { SET_PATH, 0, &in_main_bin, &can_write_bin, &t_baddir };
struct setting dir_lib = { SET_PATH, 0, &in_main_lib, &can_write_lib, &t_baddir };
struct setting dir_include = { SET_PATH, 0, &in_main_include, &can_write_include, &t_baddir };
struct setting dir_bgi = { SET_PATH, 0, &in_main_bgi, &can_write_bgi, &t_baddir };
struct setting dir_tour = { SET_PATH, 0, &in_main_tour, &can_write_tour, &t_baddir };
struct setting dir_class = { SET_PATH, 0, &in_main_classlib, &can_write_class, &t_baddir };
struct setting dir_classsource = { SET_PATH, 0, &in_class_source, &can_write_class, &t_baddir };
struct setting dir_classinclude = { SET_PATH, 0, &in_class_include, &can_write_class, &t_baddir };
struct setting dir_classlib = { SET_PATH, 0, &in_class_lib, &can_write_class, &t_baddir };
struct setting dir_classexamples = { SET_PATH, 0, &in_class_examples, &can_write_class, &t_baddir };
struct setting dir_examples = { SET_PATH, 0, &in_main_examples, &can_write_examples, &t_baddir };
struct setting dir_tcalc = { SET_PATH, 0, &in_examples_tcalc, &can_write_tcalc, &t_baddir };
struct setting dir_startup = { SET_PATH, 0, &in_examples_startup, &can_write_startup, &t_baddir };
struct setting list_models = { SET_TEXT, 0, &t_s_m_c_l_h };
/* these two are in no menu and nothing uses their values */
struct setting model = { SET_PICK, 0, model_choices };
struct setting floatingpoint = { SET_TOGGLE, 0, floatingpoint_choices };
struct setting with_unpacking = { SET_TOGGLE, 0, yes_or_no };
struct setting with_tour = { SET_TOGGLE, 0, yes_or_no };
struct setting with_small = { SET_TOGGLE, 0, yes_or_no };
struct setting with_medium = { SET_TOGGLE, 0, yes_or_no };
struct setting with_compact = { SET_TOGGLE, 0, yes_or_no };
struct setting with_large = { SET_TOGGLE, 0, yes_or_no };
struct setting with_huge = { SET_TOGGLE, 0, yes_or_no };

struct setting *settings[] = {
	&dir_main, &dir_bin, &dir_lib, &dir_include, &dir_bgi, &dir_tour, &dir_class, &dir_classsource,
	&dir_classinclude, &dir_classlib, &dir_classexamples, &dir_examples, &dir_tcalc, &dir_startup,
	&list_models, &model, &floatingpoint, &with_unpacking, &with_tour, &with_small, &with_medium,
	&with_compact, &with_large, &with_huge, 0
};

/* ---- the free disk space that is needed */
struct need needs[] = { { NEED_DISK, 7500, &t_nospace }, { 0 } };

/* ---- conditions */
struct condition is_small = { COND_EQUAL, &val_small, &t_yes };
struct condition is_medium = { COND_EQUAL, &val_medium, &t_yes };
struct condition is_compact = { COND_EQUAL, &val_compact, &t_yes };
struct condition is_large = { COND_EQUAL, &val_large, &t_yes };
struct condition is_huge = { COND_EQUAL, &val_huge, &t_yes };
struct condition want_tour = { COND_EQUAL, &val_with_tour, &t_rule_yes };
struct condition skip_tour = { COND_EQUAL, &val_with_tour, &t_rule_no };
struct condition want_unpacking = { COND_EQUAL, &val_unpacking, &t_rule_yes };
struct condition skip_unpacking = { COND_EQUAL, &val_unpacking, &t_rule_no };
struct condition want_small = { COND_EQUAL, &val_small, &t_rule_yes };
struct condition want_medium = { COND_EQUAL, &val_medium, &t_rule_yes };
struct condition want_compact = { COND_EQUAL, &val_compact, &t_rule_yes };
struct condition want_large = { COND_EQUAL, &val_large, &t_rule_yes };
struct condition want_huge = { COND_EQUAL, &val_huge, &t_rule_yes };

/* ---- what the items of the menus do */
struct action change_main[] = { { ACT_SET, &dir_main }, { ACT_END } };
struct action about_main[] = { { ACT_DESCRIBE, &t_help_main }, { ACT_END } };
struct action change_bin[] = { { ACT_SET, &dir_bin }, { ACT_END } };
struct action about_bin[] = { { ACT_DESCRIBE, &t_help_bin }, { ACT_END } };
struct action change_include[] = { { ACT_SET, &dir_include }, { ACT_END } };
struct action about_include[] = { { ACT_DESCRIBE, &t_help_include }, { ACT_END } };
struct action change_lib[] = { { ACT_SET, &dir_lib }, { ACT_END } };
struct action about_lib[] = { { ACT_DESCRIBE, &t_help_lib }, { ACT_END } };
struct action change_bgi[] = { { ACT_SET, &dir_bgi }, { ACT_END } };
struct action about_bgi[] = { { ACT_DESCRIBE, &t_help_bgi }, { ACT_END } };
struct action change_tour[] = { { ACT_SET, &dir_tour }, { ACT_END } };
struct action about_tour[] = { { ACT_DESCRIBE, &t_help_tour }, { ACT_END } };
struct action change_class[] = { { ACT_SET, &dir_class }, { ACT_END } };
struct action about_class[] = { { ACT_DESCRIBE, &t_help_class }, { ACT_END } };
struct action change_examples[] = { { ACT_SET, &dir_examples }, { ACT_END } };
struct action about_examples[] = { { ACT_DESCRIBE, &t_help_examples }, { ACT_END } };
struct action change_with_tour[] = { { ACT_SET, &with_tour }, { ACT_END } };
struct action about_with_tour[] = { { ACT_DESCRIBE, &t_help_with_tour }, { ACT_END } };
struct action change_unpacking[] = { { ACT_SET, &with_unpacking }, { ACT_END } };
struct action about_unpacking[] = { { ACT_DESCRIBE, &t_help_unpacking }, { ACT_END } };
struct action open_models[] = { { ACT_MENU, &modelsmenu }, { ACT_END } };
struct action about_modelmenu[] = { { ACT_DESCRIBE, &t_help_modelmenu }, { ACT_END } };
struct action start_installation[] = { { ACT_INSTALL, installation }, { ACT_END } };
struct action about_start[] = { { ACT_DESCRIBE, &t_help_start }, { ACT_END } };
struct action helpfor_main[] = { { ACT_MESSAGE, &t_help_dirs }, { ACT_END } };
struct action start_installation2[] = { { ACT_INSTALL, installation }, { ACT_END } };
struct action do_item[] = { { ACT_ENTER }, { ACT_END } };
struct action leave_main[] = { { ACT_LEAVE }, { ACT_END } };
struct action change_small[] = { { ACT_SET, &with_small }, { ACT_END } };
struct action about_small[] = { { ACT_DESCRIBE, &t_help_small }, { ACT_END } };
struct action change_compact[] = { { ACT_SET, &with_compact }, { ACT_END } };
struct action about_compact[] = { { ACT_DESCRIBE, &t_help_compact }, { ACT_END } };
struct action change_medium[] = { { ACT_SET, &with_medium }, { ACT_END } };
struct action about_medium[] = { { ACT_DESCRIBE, &t_help_medium }, { ACT_END } };
struct action change_large[] = { { ACT_SET, &with_large }, { ACT_END } };
struct action about_large[] = { { ACT_DESCRIBE, &t_help_large }, { ACT_END } };
struct action change_huge[] = { { ACT_SET, &with_huge }, { ACT_END } };
struct action about_huge[] = { { ACT_DESCRIBE, &t_help_huge }, { ACT_END } };
struct action helpfor_models[] = { { ACT_MESSAGE, &t_help_models }, { ACT_END } };
struct action show_small[] = { { ACT_ASSIGN, &list_models, &in_models_s }, { ACT_END } };
struct action show_medium[] = { { ACT_ASSIGN, &list_models, &in_models_m }, { ACT_END } };
struct action show_compact[] = { { ACT_ASSIGN, &list_models, &in_models_c }, { ACT_END } };
struct action show_large[] = { { ACT_ASSIGN, &list_models, &in_models_l }, { ACT_END } };
struct action show_huge[] = { { ACT_ASSIGN, &list_models, &in_models_h }, { ACT_END } };
struct action leave_models[] = {
	{ ACT_ASSIGN, &list_models, &t_open },
	{ ACT_IF, &is_small, show_small },
	{ ACT_IF, &is_medium, show_medium },
	{ ACT_IF, &is_compact, show_compact },
	{ ACT_IF, &is_large, show_large },
	{ ACT_IF, &is_huge, show_huge },
	{ ACT_ASSIGN, &list_models, &in_models_close },
	{ ACT_LEAVE },
	{ ACT_END }
};

/* ---- the menus */
struct item items_main[] = {
	{ ITEM_CHOICE, &label_main, 0, change_main, about_main },
	{ ITEM_CHOICE, &label_bin, 0, change_bin, about_bin },
	{ ITEM_CHOICE, &label_include, 0, change_include, about_include },
	{ ITEM_CHOICE, &label_lib, 0, change_lib, about_lib },
	{ ITEM_CHOICE, &label_bgi, 0, change_bgi, about_bgi },
	{ ITEM_CHOICE, &label_tour, 0, change_tour, about_tour },
	{ ITEM_CHOICE, &label_class, 0, change_class, about_class },
	{ ITEM_CHOICE, &label_examples, 0, change_examples, about_examples },
	{ ITEM_CHOICE, &label_with_tour, 0, change_with_tour, about_with_tour },
	{ ITEM_CHOICE, &label_unpacking, 0, change_unpacking, about_unpacking },
	{ ITEM_CHOICE, &label_models, 0, open_models, about_modelmenu },
	{ ITEM_BLANK },
	{ ITEM_CHOICE, &t_start_installation, 0, start_installation, about_start },
	{ ITEM_KEY, &t_f1, KEY_F1, helpfor_main, 0, &t_help },
	{ ITEM_KEY, &t_f9, KEY_F9, start_installation2, 0, &t_start_the_installation },
	{ ITEM_KEY, &t_enter, KEY_ENTER, do_item, 0, &t_select },
	{ ITEM_KEY, &t_esc, KEY_ESC, leave_main, 0, &t_previous },
	{ ITEM_DRIVE, 0, 'C' }
};
struct item items_models[] = {
	{ ITEM_CHOICE, &label_small, 0, change_small, about_small },
	{ ITEM_CHOICE, &label_compact, 0, change_compact, about_compact },
	{ ITEM_CHOICE, &label_medium, 0, change_medium, about_medium },
	{ ITEM_CHOICE, &label_large, 0, change_large, about_large },
	{ ITEM_CHOICE, &label_huge, 0, change_huge, about_huge },
	{ ITEM_KEY, &t_f1, KEY_F1, helpfor_models, 0, &t_help },
	{ ITEM_KEY, &t_enter, KEY_ENTER, do_item, 0, &t_select },
	{ ITEM_KEY, &t_esc, KEY_ESC, leave_models, do_item, &t_previous }
};
struct menu mainmenu = { 0, 5, items_main, sizeof(items_main) / sizeof(struct item), 70, 20 };
struct menu modelsmenu = { 0, 0, items_models, sizeof(items_models) / sizeof(struct item), 0, 18 };

/* ---- the disks, for each size */
struct disk disks_720[] = {
	{ "Turbo C++ Disk #1", &is_disk_1 },
	{ "Turbo C++ Disk #2", &is_disk_2 },
	{ "Turbo C++ Disk #3", &is_disk_3 },
	{ "Turbo C++ Disk #4", &is_disk_4 }
};
int ndisks_720 = sizeof(disks_720) / sizeof(struct disk);
struct disk disks_1440[] = {
	{ "Turbo C++ Disk #1", &is_disk_1 },
	{ "Turbo C++ Disk #2", &is_disk_2 }
};
int ndisks_1440 = sizeof(disks_1440) / sizeof(struct disk);
struct disk disks_360[] = {
	{ "Turbo C++ Disk #1", &is_disk_1 },
	{ "Turbo C++ Disk #2", &is_disk_2 },
	{ "Turbo C++ Disk #3", &is_disk_3 },
	{ "Turbo C++ Disk #4", &is_disk_4 },
	{ "Turbo C++ Disk #5", &is_disk_5 },
	{ "Turbo C++ Disk #6", &is_disk_6 },
	{ "Turbo C++ Disk #7", &is_disk_7 },
	{ "Turbo C++ Disk #8", &is_disk_8 }
};
int ndisks_360 = sizeof(disks_360) / sizeof(struct disk);
/* also for a hard disk: INTERP.C takes this set when the number of clusters is that of no floppy disk */
struct disk disks_1200[] = {
	{ "Turbo C++ Disk #1", &is_disk_1 },
	{ "Turbo C++ Disk #2", &is_disk_2 },
	{ "Turbo C++ Disk #3", &is_disk_3 }
};
int ndisks_1200 = sizeof(disks_1200) / sizeof(struct disk);

/* ---- what to do with the files on the disks */
struct command on_before[] = {
	{ CMD_CALL, putenv, args_pkno386_y },
	{ CMD_COPY, 0, args_unzip_exe },
	{ CMD_END }
};
struct command do_nothing[] = {
	{ CMD_END }
};
struct command on_bgi[] = { { CMD_RUN, &note_bgi, args_unzip_bgi }, { CMD_END } };
struct command install_tour[] = { { CMD_RUN, &note_tour, args_unzip_tour }, { CMD_END } };
/* the check of the settings has made the directory for the tour; take it away when the tour is not wanted */
struct command remove_tour[] = { { CMD_CALL, rmdir, args_rmdir_tour }, { CMD_END } };
struct command on_tour[] = {
	{ CMD_IF, &want_tour, install_tour },
	{ CMD_IF, &skip_tour, remove_tour },
	{ CMD_END }
};
struct command on_classsrc[] = {
	{ CMD_CREATE, &t_nothing, args_classsource_dummy },
	{ CMD_CALL, unlink, args_classsource_dummy },
	{ CMD_RUN, &note_classsource, args_unzip_classsource },
	{ CMD_COPY, 0, args_classsource_classlib_doc },
	{ CMD_CALL, unlink, args_classsource_classlib_doc },
	{ CMD_END }
};
struct command on_classinc[] = {
	{ CMD_CREATE, &t_nothing, args_classinclude_dummy },
	{ CMD_CALL, unlink, args_classinclude_dummy },
	{ CMD_RUN, &note_classinclude, args_unzip_classinclude },
	{ CMD_END }
};
struct command on_classlib[] = {
	{ CMD_CREATE, &t_nothing, args_classlib_dummy },
	{ CMD_CALL, unlink, args_classlib_dummy },
	{ CMD_RUN, &note_classlib, args_unzip_classlib },
	{ CMD_END }
};
struct command on_classexm[] = {
	{ CMD_CREATE, &t_nothing, args_classexamples_dummy },
	{ CMD_CALL, unlink, args_classexamples_dummy },
	{ CMD_RUN, &note_classexamples, args_unzip_classexamples },
	{ CMD_END }
};
struct command do_examples_unpacking[] = { { CMD_RUN, &note_examples, args_unzip_examples }, { CMD_END } };
struct command copy_to_examples[] = { { CMD_COPY, 0, args_copy_examples }, { CMD_END } };
struct command on_examples[] = {
	{ CMD_IF, &want_unpacking, do_examples_unpacking },
	{ CMD_IF, &skip_unpacking, copy_to_examples },
	{ CMD_END }
};
struct command do_tcalc_unpacking[] = {
	{ CMD_CREATE, &t_nothing, args_tcalc_dummy },
	{ CMD_CALL, unlink, args_tcalc_dummy },
	{ CMD_RUN, &note_tcalc, args_unzip_tcalc },
	{ CMD_END }
};
struct command on_tcalc[] = {
	{ CMD_IF, &want_unpacking, do_tcalc_unpacking },
	{ CMD_IF, &skip_unpacking, copy_to_examples },
	{ CMD_END }
};
struct command do_startup_unpacking[] = {
	{ CMD_CREATE, &t_nothing, args_startup_dummy },
	{ CMD_CALL, unlink, args_startup_dummy },
	{ CMD_RUN, &note_startup, args_unzip_startup },
	{ CMD_END }
};
struct command on_startup[] = {
	{ CMD_IF, &want_unpacking, do_startup_unpacking },
	{ CMD_IF, &skip_unpacking, copy_to_examples },
	{ CMD_END }
};
struct command on_include[] = {
	{ CMD_RUN, &note_include, args_unzip_include },
	{ CMD_COPY, 0, args_include_stat_h },
	{ CMD_COPY, 0, args_include_timeb_h },
	{ CMD_COPY, 0, args_include_types_h },
	{ CMD_CALL, unlink, args_include_stat_h },
	{ CMD_CALL, unlink, args_include_timeb_h },
	{ CMD_CALL, unlink, args_include_types_h },
	{ CMD_END }
};
struct command unzip_to_lib[] = { { CMD_RUN, &note_lib, args_unzip_lib }, { CMD_END } };
struct command on_slib[] = { { CMD_IF, &want_small, unzip_to_lib }, { CMD_END } };
struct command on_mlib[] = { { CMD_IF, &want_medium, unzip_to_lib }, { CMD_END } };
struct command on_clib[] = { { CMD_IF, &want_compact, unzip_to_lib }, { CMD_END } };
struct command on_llib[] = { { CMD_IF, &want_large, unzip_to_lib }, { CMD_END } };
struct command on_hlib[] = { { CMD_IF, &want_huge, unzip_to_lib }, { CMD_END } };
struct command on_tcc[] = {
	{ CMD_RUN, &note_bin, args_unzip_bin },
	{ CMD_CREATE, 0, args_bin_turboc_cfg },
	{ CMD_END }
};
struct command on_bin[] = { { CMD_RUN, &note_bin, args_unzip_bin }, { CMD_END } };
struct command on_doc[] = { { CMD_RUN, &note_main, args_unzip_main }, { CMD_END } };
struct command join_tc[] = { { CMD_COPYPART, 0, args_copy_bin_tc_zip }, { CMD_END } };
struct command join_help[] = { { CMD_COPYPART, 0, args_copy_bin_help_zip }, { CMD_END } };
struct command copy_to_main[] = { { CMD_COPY, 0, args_copy_main }, { CMD_END } };
struct command copy_to_bin[] = { { CMD_COPY, 0, args_copy_bin }, { CMD_END } };
struct command show_tour[] = { { CMD_MESSAGE, 0, &t_tour }, { CMD_END } };
/* all disks are read: unpack what came in parts, write the directories into TC.EXE and THELP.COM, and say what to do
   next. THELP.COM gets its options twice, before TC.EXE is unpacked and after */
struct command on_after[] = {
	{ CMD_RUN, &note_helpzip, args_unzip_bin_help },
	{ CMD_CALL, unlink, args_bin_help_zip },
	{ CMD_RUN, 0, args_bin_thelp_com },
	{ CMD_RUN, &note_tczip, args_unzip_bin_tc },
	{ CMD_CALL, unlink, args_bin_tc_zip },
	{ CMD_CALL, patchcfg, args_bin_tc_exe },
	{ CMD_RUN, 0, args_bin_thelp_com2 },
	{ CMD_MESSAGE, 0, &t_done },
	{ CMD_IF, &want_tour, show_tour },
	{ CMD_END }
};

/* ---- the files on the disks */
struct filerule files[] = {
	{ "BEFORE", on_before },
	{ "INSTALL .EXE", do_nothing },
	{ "DISK1   .DSK", do_nothing },
	{ "DISK2   .DSK", do_nothing },
	{ "DISK3   .DSK", do_nothing },
	{ "DISK4   .DSK", do_nothing },
	{ "DISK5   .DSK", do_nothing },
	{ "DISK6   .DSK", do_nothing },
	{ "DISK7   .DSK", do_nothing },
	{ "DISK8   .DSK", do_nothing },
	{ "DISK9   .DSK", do_nothing },
	{ "BGI     .ZIP", on_bgi },
	{ "TOUR    .ZIP", on_tour },
	{ "CLASSSRC.ZIP", on_classsrc },
	{ "CLASSINC.ZIP", on_classinc },
	{ "CLASSLIB.ZIP", on_classlib },
	{ "CLASSEXM.ZIP", on_classexm },
	{ "EXAMPLES.ZIP", on_examples },
	{ "TCALC   .ZIP", on_tcalc },
	{ "STARTUP .ZIP", on_startup },
	{ "INCLUDE .ZIP", on_include },
	{ "SLIB    .ZIP", on_slib },
	{ "MLIB    .ZIP", on_mlib },
	{ "CLIB    .ZIP", on_clib },
	{ "LLIB    .ZIP", on_llib },
	{ "HLIB    .ZIP", on_hlib },
	{ "TCC     .ZIP", on_tcc },
	{ "XLIB????.ZIP", unzip_to_lib },
	{ "BIN?????.ZIP", on_bin },
	{ "DOC     .ZIP", on_doc },
	{ "TC      .CA1", join_tc },
	{ "TC      .CA2", join_tc },
	{ "HELP    .CA1", join_help },
	{ "HELP    .CA2", join_help },
	{ "README  .COM", copy_to_main },
	{ "????????.COM", copy_to_bin },
	{ "????????.EXE", copy_to_bin },
	{ "????????.???", copy_to_main },
	{ "AFTER", on_after },
	{ 0 }
};

struct rules installation[] = { { 0, 0, 0, files }, { 2 } };
