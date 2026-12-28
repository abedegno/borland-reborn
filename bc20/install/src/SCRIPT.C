/* opts: -ms */
/* SCRIPT.C: what INSTALL installs and how: the texts, the menus, the settings, the disks, and what to do with the
   files. Only data; INTERP.C and RULES.C carry it out. INSTALL.H describes the structures */
#include <stdlib.h>
#include <io.h>
#include "INSTALL.H"

/* the kinds of text; next is the part that follows, or 0 */
#define LITERAL(string, next)	{ TEXT_LITERAL, string, next }
#define VALUE(setting, next)	{ TEXT_SETTING, &setting, next }
#define THEFILE(next)		{ TEXT_FILE, 0, next }		/* the file that is being installed */
#define PATHOF(text, next)	{ TEXT_PATH, &text, next }
#define NAMEOF(text, next)	{ TEXT_NAME, &text, next }

extern struct setting dir_main, dir_bin, dir_lib, dir_include, dir_td, dir_tdexamples, dir_tasm,
	dir_tasmexamples, dir_tprof, dir_tprofexamples, dir_bgi, dir_class, dir_classsource, dir_classinclude,
	dir_classlib, dir_classexamples, dir_examples, dir_tcalc, dir_startup, dir_doc, list_models,
	list_examplesets, list_products, with_windows, with_cmdline, with_ide, with_debugger, with_assembler,
	with_profiler, with_c_examples, with_td_examples, with_tasm_examples, with_tprof_examples, with_small,
	with_medium, with_compact, with_large, with_huge, td_in_bin, tasm_in_bin, tprof_in_bin;
extern struct menu dirsmenu, examplesmenu, productsmenu, modelsmenu;
extern struct rules installation[];
int	patchcfg(char *file, char *includedir, char *libdir);

struct disk *disks;	/* the disks of the size the user has, and how many */
int diskcount;

/* ---- texts ---- */
char file_dummy[] = "\\DUMMY.DMY";
char file_unzip[] = "\\UNZIP.EXE";
char option_overwrite[] = "-o";
char file_thelp[] = "\\THELP.COM";
char thelp_options[] = "/W /F";
char file_tchelp[] = "\\TCHELP.TCH";
char file_tchelpw[] = "\\TCHELPW.TCH";
char file_readmecom[] = "\\README.COM";
char file_readme[] = "\\README";
char text_baddir[] = "Invalid directory name or format.";
char help_main[] =
	"Press ENTER to change the directory in which to place the Borland C++ executable files and "
	"system files.  This includes the configuration files and the help file.";
char help_lib[] =
	"Press ENTER to change the directory in which to place library and object files necessary for "
	"the Borland C++ runtime library of functions.";
char help_td[] = "Press ENTER to change the directory in which to place the Turbo Debugger executable files.";
char help_tdexamples[] = "Press ENTER to change the directory in which to place the Turbo Debugger example files.";
char help_tasm[] =
	"Press ENTER to change the directory in which to place the Turbo Assembler executable files.";
char help_tasmexamples[] = "Press ENTER to change the directory in which to place the Turbo Assembler example files.";
char help_tprof[] = "Press ENTER to change the directory in which to place the Turbo Profiler executable files.";
char help_tprofexamples[] = "Press ENTER to change the directory in which to place the Turbo Profiler example files.";
char help_bin[] =
	"Press ENTER to change the directory in which to place the binary executable files.  This "
	"includes the compiler and utilities.";
char help_include[] =
	"Press ENTER to change the directory in which to place the header files.  These files end in the "
	".H extension.";
char help_bgi[] =
	"Press ENTER to change the directory in which to place all the files necessary to use the "
	"Borland Graphics Interface (BGI).  This includes the graphics drivers, fonts, and example files.";
char help_class[] = "Press ENTER to change the directory in which to place the Borland C++ Class Library files.";
char help_dirmenu[] =
	"Selecting this option will allow you to change directories where the Borland C++ files are to "
	"be copied.  By default the files are copied to default directories. ";
char help_dirs[] =
	"This screen allows you to specify where the Borland C++ files are to be copied. To change a "
	"path, move the selection bar there and press ENTER.";
char help_examplemenu[] =
	"Selecting this option will allow you to select which example files (Ex: C/C++, Debugger, "
	"Assembler, etc.) are to be installed on to your hard drive. By default all of them will be "
	"installed.\n          Disk Requirement        Windows        No-Windows\n             "
	"C/C++                  535K            275K\n             TD                     230K            "
	"125K\n             TASM                   525K            525K\n             "
	"TPROF                  200K            200K";
char help_whichexamples[] =
	"Move the cursor to the specific example you wish to change. Press ENTER to toggle between Yes "
	"and No.";
char help_c_examples[] =
	"Press ENTER to toggle between Yes and No, to change the option of copying TURBO C/C++ example "
	"Files.";
char help_td_examples[] =
	"Press ENTER to toggle between Yes and No, to change the option of copying TURBO Debugger "
	"example Files.";
char help_tasm_examples[] =
	"Press ENTER to toggle between Yes and No, to change the option of copying TURBO Assembler "
	"example Files.";
char help_tprof_examples[] =
	"Press ENTER to toggle between Yes and No, to change the option of copying TURBO Profiler "
	"example Files.";
char help_products[] =
	"Selecting this option will allow you to select which option files are to be copied on to your "
	"hard drive.  By default all of them will be installed.";
char help_cmdline[] =
	"Selecting this option will install the necessary files required for the command line compiler.";
char help_ide[] =
	"Selecting this option will install the necessary files required for the Integrated Development "
	"Environment (IDE).";
char help_debugger[] = "Selecting this option will install the necessary files required for the Turbo Debugger.";
char help_assembler[] = "Selecting this option will install the necessary files required for the Turbo Assembler.";
char help_profiler[] = "Selecting this option will install the necessary files required for the Turbo Profiler.";
char help_optionmenu[] =
	"Selecting this option will allow you to select different options. By default all of them will "
	"be selected.\n          Disk Requirement        Windows        No-Windows\n             "
	"CMD                    1530K           1530K\n             IDE                    "
	"2320K           2320K\n             TD                     2140K           1465K\n             "
	"TASM                    740K            740K\n             TPROF                   "
	"550K            550K";
char help_windows[] =
	"Selecting this option will install the WINDOWS-based Borland C++ files. In addition to the disk "
	"requirements provided in other option selections, this option requires additional 2370K disk "
	"space.";
char help_examples[] =
	"Press ENTER to change the directory in which to place the example files.  This includes "
	"TurboCalc, examples from the User guide, and files to demonstrate linking Borland C++ to Turbo "
	"Pascal.";
char help_mainmenu[] =
	"This screen allows you to specify different options for this installation process. To select an "
	"option, move the selection bar there and press ENTER.";
char help_start[] =
	"Selecting this option will begin copying files to your hard drive into the directories "
	"specified above.";
char text_done[] =
	"Borland C++ is now installed on your system.  All the necessary files have been copied to your "
	"hard drive and a configuration file has been created for the command-line version of the "
	"compiler. Make sure the line:\n  FILES = 20\n"
	"is in your CONFIG.SYS file and ";
char text_done_path[] = " is in your path.  For example:\n  PATH=C:\\BIN;";
char text_done_key[] = "\n           Press any key to continue";
char help_sourcedrive[] =
	"Enter the drive from which you wish the INSTALL utility to copy files. Typically, this is the "
	"drive that contains the INSTALL disk.";
char text_welcome[] =
	"Welcome to the Borland C++ installation program.  This program will copy the files needed to "
	"install Borland C++ on your system.  You will need about 15.0 megabytes of available disk "
	"space. Press ENTER to continue, ESC to quit.";
char text_copyright[] = " Copyright (c) 1991 by Borland International, Inc. ";
char help_modelmenu[] =
	"Selecting this option will allow you to select which memory models to copy on to your hard "
	"drive.  By default all of them will be installed.\n          Disk Requirement        "
	"Windows        No-Windows\n             Small                  280K            280K\n             "
	"Medium                 285K            285K\n             Compact                290K            "
	"290K\n             Large                  295K            295K\n             "
	"Huge                   290K            290K";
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
char help_sourcepath[] = "Enter the path to the directory containing the Borland C++ files.";
char text_nospace[] =
	"Warning: There may not be enough available disk space to install the full Borland C++.  Press "
	"ESC for previous menu or any other key\n"
	"to continue installation.";
char text_microsoft[] =
	"If you've made the choice to convert from Microsoft C to Borland C++, you might be interested "
	"in reading Chapter 3, \"For Microsoft C users,\" in the Borland C++ Getting Started manual. That "
	"chapter highlights the major differences between Microsoft C and Borland C++, and gives you "
	"some valuable information on converting your Microsoft C files for use with Borland C++.\n   "
	"Press any key to view the README file which contains last-minute information that may not be in "
	"the manuals.";
char text_yes[] = "Yes ";
char text_no[] = "No ";

/* ---- the title, with its place on the screen */
struct box title = { " Borland C++ 2.0 Installation Utility ", 0, 1 };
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
char unused = 1;

/* ---- texts made from parts. val_: the value of a setting; in_: a path in the directory of a setting; note_: what
   the notes say when a program runs */
struct text sub_borlandc = LITERAL("\\BORLANDC", 0);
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
struct text in_td_dummy = VALUE(dir_td, &sub_dummy);
struct text sub_examples = LITERAL("\\EXAMPLES", 0);
struct text in_main_examples = VALUE(dir_main, &sub_examples);
struct text in_tdexamples_dummy = VALUE(dir_tdexamples, &sub_dummy);
struct text in_tasm_dummy = VALUE(dir_tasm, &sub_dummy);
struct text in_tasmexamples_dummy = VALUE(dir_tasmexamples, &sub_dummy);
struct text in_tprof_dummy = VALUE(dir_tprof, &sub_dummy);
struct text in_tprofexamples_dummy = VALUE(dir_tprofexamples, &sub_dummy);
struct text sub_bgi = LITERAL("\\BGI", 0);
struct text in_main_bgi = VALUE(dir_main, &sub_bgi);
struct text in_bgi_dummy = VALUE(dir_bgi, &sub_dummy);
struct text sub_classlib = LITERAL("\\CLASSLIB", 0);
struct text in_main_classlib = VALUE(dir_main, &sub_classlib);
struct text in_class_dummy = VALUE(dir_class, &sub_dummy);
struct text sub_source = LITERAL("\\SOURCE", 0);
struct text in_class_source = VALUE(dir_class, &sub_source);
struct text in_classsource_dummy = VALUE(dir_classsource, &sub_dummy);
struct text in_class_include = VALUE(dir_class, &sub_include);
struct text in_classinclude_dummy = VALUE(dir_classinclude, &sub_dummy);
struct text in_class_lib = VALUE(dir_class, &sub_lib);
struct text in_classlib_dummy = VALUE(dir_classlib, &sub_dummy);
struct text in_class_examples = VALUE(dir_class, &sub_examples);
struct text in_classexamples_dummy = VALUE(dir_classexamples, &sub_dummy);
struct text in_examples_dummy = VALUE(dir_examples, &sub_dummy);
struct text sub_tcalc = LITERAL("\\TCALC", 0);
struct text in_examples_tcalc = VALUE(dir_examples, &sub_tcalc);
struct text in_tcalc_dummy = VALUE(dir_tcalc, &sub_dummy);
struct text sub_startup = LITERAL("\\STARTUP", 0);
struct text in_examples_startup = VALUE(dir_examples, &sub_startup);
struct text in_startup_dummy = VALUE(dir_startup, &sub_dummy);
struct text sub_doc = LITERAL("\\DOC", 0);
struct text in_main_doc = VALUE(dir_main, &sub_doc);
struct text in_doc_dummy = VALUE(dir_doc, &sub_dummy);
struct text t_s_m_c_l_h = LITERAL("[ S M C L H ]", 0);
struct text t_c_cpp_td_tasm_tprof = LITERAL("[ C/C++ TD TASM TPROF ]", 0);
struct text t_cmd_ide_td_tasm_tprof = LITERAL("[ CMD IDE TD TASM TPROF ]", 0);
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
struct text t_disk9_dsk = LITERAL("DISK9.DSK", 0);
struct text t_disk10_dsk = LITERAL("DISK10.DSK", 0);
struct text t_disk11_dsk = LITERAL("DISK11.DSK", 0);
struct text t_disk12_dsk = LITERAL("DISK12.DSK", 0);
struct text t_disk13_dsk = LITERAL("DISK13.DSK", 0);
struct text t_disk14_dsk = LITERAL("DISK14.DSK", 0);
struct text t_disk15_dsk = LITERAL("DISK15.DSK", 0);
struct text t_disk16_dsk = LITERAL("DISK16.DSK", 0);
struct text t_disk17_dsk = LITERAL("DISK17.DSK", 0);
struct text t_disk18_dsk = LITERAL("DISK18.DSK", 0);
struct text t_disk19_dsk = LITERAL("DISK19.DSK", 0);
struct text t_disk20_dsk = LITERAL("DISK20.DSK", 0);
struct text t_disk21_dsk = LITERAL("DISK21.DSK", 0);
struct text t_disk22_dsk = LITERAL("DISK22.DSK", 0);
struct text t_disk23_dsk = LITERAL("DISK23.DSK", 0);
struct text t_nospace = LITERAL(text_nospace, 0);
struct text t_blank2 = LITERAL(" ]", 0);
struct text in_main_blank2 = VALUE(dir_main, &t_blank2);
struct text t_blank3 = LITERAL("[ ", &in_main_blank2);
struct text t_directories = LITERAL(" Directories...                ", &t_blank3);
struct text t_help_dirmenu = LITERAL(help_dirmenu, 0);
struct text val_examplesets = VALUE(list_examplesets, 0);
struct text label_examplesets = LITERAL(" Install Examples...           ", &val_examplesets);
struct text t_help_examplemenu = LITERAL(help_examplemenu, 0);
struct text val_products = VALUE(list_products, 0);
struct text label_products = LITERAL(" Install Options...            ", &val_products);
struct text t_help_optionmenu = LITERAL(help_optionmenu, 0);
struct text val_models = VALUE(list_models, 0);
struct text label_models = LITERAL(" Memory Models...              ", &val_models);
struct text t_help_modelmenu = LITERAL(help_modelmenu, 0);
struct text t_close = LITERAL("]", 0);
struct text in_windows_close = VALUE(with_windows, &t_close);
struct text t_blank4 = LITERAL("[ ", &in_windows_close);
struct text t_windows_capability = LITERAL(" Windows Capability:           ", &t_blank4);
struct text t_help_windows = LITERAL(help_windows, 0);
struct text t_start_installation = LITERAL(" Start Installation", 0);
struct text t_help_start = LITERAL(help_start, 0);
struct text t_f1 = LITERAL("F1", 0);
struct text t_help = LITERAL("Help", 0);
struct text t_help_mainmenu = LITERAL(help_mainmenu, 0);
struct text t_f9 = LITERAL("F9", 0);
struct text t_start_the_installation = LITERAL("Start the installation", 0);
struct text t_enter = LITERAL("ENTER", 0);
struct text t_select = LITERAL("Select", 0);
struct text t_esc = LITERAL("ESC", 0);
struct text t_previous = LITERAL("Previous", 0);
struct text val_main = VALUE(dir_main, 0);
struct text label_main = LITERAL(" Borland C++ Directory:           ", &val_main);
struct text t_help_main = LITERAL(help_main, 0);
struct text val_bin = VALUE(dir_bin, 0);
struct text label_bin = LITERAL(" Binary Files Subdirectory:       ", &val_bin);
struct text t_help_bin = LITERAL(help_bin, 0);
struct text val_include = VALUE(dir_include, 0);
struct text label_include = LITERAL(" Header Files Subdirectory:       ", &val_include);
struct text t_help_include = LITERAL(help_include, 0);
struct text val_lib = VALUE(dir_lib, 0);
struct text label_lib = LITERAL(" Library Subdirectory:            ", &val_lib);
struct text t_help_lib = LITERAL(help_lib, 0);
struct text val_bgi = VALUE(dir_bgi, 0);
struct text label_bgi = LITERAL(" BGI Subdirectory:                ", &val_bgi);
struct text t_help_bgi = LITERAL(help_bgi, 0);
struct text val_class = VALUE(dir_class, 0);
struct text label_class = LITERAL(" Class Library Subdirectory:      ", &val_class);
struct text t_help_class = LITERAL(help_class, 0);
struct text val_examples = VALUE(dir_examples, 0);
struct text label_examples = LITERAL(" C/C++ Examples Subdirectory:     ", &val_examples);
struct text t_help_examples = LITERAL(help_examples, 0);
struct text val_td = VALUE(dir_td, 0);
struct text label_td = LITERAL(" Debugger Subdirectory:           ", &val_td);
struct text t_help_td = LITERAL(help_td, 0);
struct text val_tdexamples = VALUE(dir_tdexamples, 0);
struct text label_tdexamples = LITERAL(" Debugger Examples Subdirectory:  ", &val_tdexamples);
struct text t_help_tdexamples = LITERAL(help_tdexamples, 0);
struct text val_tasm = VALUE(dir_tasm, 0);
struct text label_tasm = LITERAL(" Assembler Subdirectory:          ", &val_tasm);
struct text t_help_tasm = LITERAL(help_tasm, 0);
struct text val_tasmexamples = VALUE(dir_tasmexamples, 0);
struct text label_tasmexamples = LITERAL(" Assembler Examples Subdirectory: ", &val_tasmexamples);
struct text t_help_tasmexamples = LITERAL(help_tasmexamples, 0);
struct text val_tprof = VALUE(dir_tprof, 0);
struct text label_tprof = LITERAL(" Profiler Subdirectory:           ", &val_tprof);
struct text t_help_tprof = LITERAL(help_tprof, 0);
struct text val_tprofexamples = VALUE(dir_tprofexamples, 0);
struct text label_tprofexamples = LITERAL(" Profiler Examples Subdirectory:  ", &val_tprofexamples);
struct text t_help_tprofexamples = LITERAL(help_tprofexamples, 0);
struct text t_help_dirs = LITERAL(help_dirs, 0);
struct text val_c_examples = VALUE(with_c_examples, 0);
struct text label_c_examples = LITERAL(" Install C/C++ Examples:       ", &val_c_examples);
struct text t_help_c_examples = LITERAL(help_c_examples, 0);
struct text val_td_examples = VALUE(with_td_examples, 0);
struct text label_td_examples = LITERAL(" Install TD Examples:          ", &val_td_examples);
struct text t_help_td_examples = LITERAL(help_td_examples, 0);
struct text val_tasm_examples = VALUE(with_tasm_examples, 0);
struct text label_tasm_examples = LITERAL(" Install TASM Examples:        ", &val_tasm_examples);
struct text t_help_tasm_examples = LITERAL(help_tasm_examples, 0);
struct text val_tprof_examples = VALUE(with_tprof_examples, 0);
struct text label_tprof_examples = LITERAL(" Install TPROF Examples:       ", &val_tprof_examples);
struct text t_help_tprof_examples = LITERAL(help_tprof_examples, 0);
struct text t_help_whichexamples = LITERAL(help_whichexamples, 0);
struct text t_open = LITERAL("[ ", 0);
struct text t_c_cpp = LITERAL("C/C++ ", 0);
struct text in_examplesets_c_cpp = VALUE(list_examplesets, &t_c_cpp);
struct text t_td = LITERAL("TD ", 0);
struct text in_examplesets_td = VALUE(list_examplesets, &t_td);
struct text t_tasm = LITERAL("TASM ", 0);
struct text in_examplesets_tasm = VALUE(list_examplesets, &t_tasm);
struct text t_tprof = LITERAL("TPROF ", 0);
struct text in_examplesets_tprof = VALUE(list_examplesets, &t_tprof);
struct text in_examplesets_close = VALUE(list_examplesets, &t_close);
struct text val_cmdline = VALUE(with_cmdline, 0);
struct text label_cmdline = LITERAL(" Install Command Line Version: ", &val_cmdline);
struct text t_help_cmdline = LITERAL(help_cmdline, 0);
struct text val_ide = VALUE(with_ide, 0);
struct text label_ide = LITERAL(" Install IDE Version:          ", &val_ide);
struct text t_help_ide = LITERAL(help_ide, 0);
struct text val_debugger = VALUE(with_debugger, 0);
struct text label_debugger = LITERAL(" Install Turbo Debugger:       ", &val_debugger);
struct text t_help_debugger = LITERAL(help_debugger, 0);
struct text val_assembler = VALUE(with_assembler, 0);
struct text label_assembler = LITERAL(" Install Turbo Assembler:      ", &val_assembler);
struct text t_help_assembler = LITERAL(help_assembler, 0);
struct text val_profiler = VALUE(with_profiler, 0);
struct text label_profiler = LITERAL(" Install Turbo Profiler:       ", &val_profiler);
struct text t_help_profiler = LITERAL(help_profiler, 0);
struct text t_help_products = LITERAL(help_products, 0);
struct text t_cmd = LITERAL("CMD ", 0);
struct text in_products_cmd = VALUE(list_products, &t_cmd);
struct text t_ide = LITERAL("IDE ", 0);
struct text in_products_ide = VALUE(list_products, &t_ide);
struct text in_products_td = VALUE(list_products, &t_td);
struct text in_products_tasm = VALUE(list_products, &t_tasm);
struct text in_products_tprof = VALUE(list_products, &t_tprof);
struct text in_products_close = VALUE(list_products, &t_close);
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
struct text in_models_close = VALUE(list_models, &t_close);
struct text t_pkno386_y = LITERAL("PKNO386=Y", 0);
struct text t_blank = LITERAL(" ", 0);
struct text t_nothing = LITERAL("", 0);
struct text t_unzip_exe = LITERAL("UNZIP.EXE", 0);
struct text sub_unzip_exe = LITERAL("\\UNZIP.EXE", 0);
struct text in_bin_unzip_exe = VALUE(dir_bin, &sub_unzip_exe);
struct text sub_unzip = LITERAL(file_unzip, 0);
struct text in_bin_unzip = VALUE(dir_bin, &sub_unzip);
struct text t_option_overwrite = LITERAL(option_overwrite, 0);
struct text the_file = THEFILE(0);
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
struct text val_windows = VALUE(with_windows, 0);
struct text arg_bin = LITERAL(" ", &val_bin);
struct text file_bin = THEFILE(&arg_bin);
struct text blank_bin = LITERAL(" ", &file_bin);
struct text unzip_bin = PATHOF(in_bin_unzip, &blank_bin);
struct text note_bin = LITERAL("\n Executing:\n     ", &unzip_bin);
struct text sub_thelp = LITERAL(file_thelp, 0);
struct text in_bin_thelp = VALUE(dir_bin, &sub_thelp);
struct text sub_tchelp = LITERAL(file_tchelp, 0);
struct text in_bin_tchelp = VALUE(dir_bin, &sub_tchelp);
struct text t_thelp_options = LITERAL(thelp_options, &in_bin_tchelp);
struct text arg_bgi = LITERAL(" ", &val_bgi);
struct text file_bgi = THEFILE(&arg_bgi);
struct text blank_bgi = LITERAL(" ", &file_bgi);
struct text unzip_bgi = PATHOF(in_bin_unzip, &blank_bgi);
struct text note_bgi = LITERAL("\n Executing:\n     ", &unzip_bgi);
struct text val_classsource = VALUE(dir_classsource, 0);
struct text arg_classsource = LITERAL(" ", &val_classsource);
struct text file_classsource = THEFILE(&arg_classsource);
struct text blank_classsource = LITERAL(" ", &file_classsource);
struct text unzip_classsource = PATHOF(in_bin_unzip, &blank_classsource);
struct text note_classsource = LITERAL("\n Executing:\n     ", &unzip_classsource);
struct text val_classinclude = VALUE(dir_classinclude, 0);
struct text arg_classinclude = LITERAL(" ", &val_classinclude);
struct text file_classinclude = THEFILE(&arg_classinclude);
struct text blank_classinclude = LITERAL(" ", &file_classinclude);
struct text unzip_classinclude = PATHOF(in_bin_unzip, &blank_classinclude);
struct text note_classinclude = LITERAL("\n Executing:\n     ", &unzip_classinclude);
struct text val_classlib = VALUE(dir_classlib, 0);
struct text arg_classlib = LITERAL(" ", &val_classlib);
struct text file_classlib = THEFILE(&arg_classlib);
struct text blank_classlib = LITERAL(" ", &file_classlib);
struct text unzip_classlib = PATHOF(in_bin_unzip, &blank_classlib);
struct text note_classlib = LITERAL("\n Executing:\n     ", &unzip_classlib);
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
struct text val_doc = VALUE(dir_doc, 0);
struct text arg_doc = LITERAL(" ", &val_doc);
struct text file_doc = THEFILE(&arg_doc);
struct text blank_doc = LITERAL(" ", &file_doc);
struct text unzip_doc = PATHOF(in_bin_unzip, &blank_doc);
struct text note_doc = LITERAL("\n Executing:\n     ", &unzip_doc);
struct text name_of_file = NAMEOF(the_file, 0);
struct text in_main_name_of_file = VALUE(dir_main, &name_of_file);
struct text arg_td = LITERAL(" ", &val_td);
struct text file_td = THEFILE(&arg_td);
struct text blank_td = LITERAL(" ", &file_td);
struct text unzip_td = PATHOF(in_bin_unzip, &blank_td);
struct text note_td = LITERAL("\n Executing:\n     ", &unzip_td);
struct text in_td_name_of_file = VALUE(dir_td, &name_of_file);
struct text in_tprof_name_of_file = VALUE(dir_tprof, &name_of_file);
struct text arg_tasm = LITERAL(" ", &val_tasm);
struct text file_tasm = THEFILE(&arg_tasm);
struct text blank_tasm = LITERAL(" ", &file_tasm);
struct text unzip_tasm = PATHOF(in_bin_unzip, &blank_tasm);
struct text note_tasm = LITERAL("\n Executing:\n     ", &unzip_tasm);
struct text val_tasm_in_bin = VALUE(tasm_in_bin, 0);
struct text sub_thelp_com = LITERAL("\\THELP.COM", 0);
struct text in_tasm_thelp_com = VALUE(dir_tasm, &sub_thelp_com);
struct text sub_tasm_tah = LITERAL("\\TASM.TAH", 0);
struct text in_tasm_tasm_tah = VALUE(dir_tasm, &sub_tasm_tah);
struct text t_w_f = LITERAL("/W /F", &in_tasm_tasm_tah);
struct text arg_tprof = LITERAL(" ", &val_tprof);
struct text file_tprof = THEFILE(&arg_tprof);
struct text blank_tprof = LITERAL(" ", &file_tprof);
struct text unzip_tprof = PATHOF(in_bin_unzip, &blank_tprof);
struct text note_tprof = LITERAL("\n Executing:\n     ", &unzip_tprof);
struct text arg_tdexamples = LITERAL(" ", &val_tdexamples);
struct text file_tdexamples = THEFILE(&arg_tdexamples);
struct text blank_tdexamples = LITERAL(" ", &file_tdexamples);
struct text unzip_tdexamples = PATHOF(in_bin_unzip, &blank_tdexamples);
struct text note_tdexamples = LITERAL("\n Executing:\n     ", &unzip_tdexamples);
struct text sub_doc2 = LITERAL("\\DOC", &sub_dummy);
struct text in_tasm_doc2 = VALUE(dir_tasm, &sub_doc2);
struct text in_tasm_doc = VALUE(dir_tasm, &sub_doc);
struct text arg_tasmexamples = LITERAL(" ", &val_tasmexamples);
struct text file_tasmexamples = THEFILE(&arg_tasmexamples);
struct text blank_tasmexamples = LITERAL(" ", &file_tasmexamples);
struct text unzip_tasmexamples = PATHOF(in_bin_unzip, &blank_tasmexamples);
struct text note_tasmexamples = LITERAL("\n Executing:\n     ", &unzip_tasmexamples);
struct text arg_tprofexamples = LITERAL(" ", &val_tprofexamples);
struct text file_tprofexamples = THEFILE(&arg_tprofexamples);
struct text blank_tprofexamples = LITERAL(" ", &file_tprofexamples);
struct text unzip_tprofexamples = PATHOF(in_bin_unzip, &blank_tprofexamples);
struct text note_tprofexamples = LITERAL("\n Executing:\n     ", &unzip_tprofexamples);
struct text val_td_in_bin = VALUE(td_in_bin, 0);
struct text in_td_doc2 = VALUE(dir_td, &sub_doc2);
struct text in_td_doc = VALUE(dir_td, &sub_doc);
struct text val_tprof_in_bin = VALUE(tprof_in_bin, 0);
struct text in_tprof_doc2 = VALUE(dir_tprof, &sub_doc2);
struct text in_tprof_doc = VALUE(dir_tprof, &sub_doc);
struct text sub_cmdline_zip = LITERAL("\\CMDLINE.ZIP", 0);
struct text in_bin_cmdline_zip = VALUE(dir_bin, &sub_cmdline_zip);
struct text sub_wbin_zip = LITERAL("\\WBIN.ZIP", 0);
struct text in_bin_wbin_zip = VALUE(dir_bin, &sub_wbin_zip);
struct text sub_help_zip = LITERAL("\\HELP.ZIP", 0);
struct text in_bin_help_zip = VALUE(dir_bin, &sub_help_zip);
struct text sub_whelp_zip = LITERAL("\\WHELP.ZIP", 0);
struct text in_bin_whelp_zip = VALUE(dir_bin, &sub_whelp_zip);
struct text sub_bc_zip = LITERAL("\\BC.ZIP", 0);
struct text in_bin_bc_zip = VALUE(dir_bin, &sub_bc_zip);
struct text sub_td_zip = LITERAL("\\TD.ZIP", 0);
struct text in_td_td_zip = VALUE(dir_td, &sub_td_zip);
struct text sub_whelp = LITERAL("\\WHELP", 0);
struct text in_bin_whelp = VALUE(dir_bin, &sub_whelp);
struct text arg_whelpzip = LITERAL(" WHELP.ZIP ", &val_bin);
struct text unzip_whelpzip = PATHOF(in_bin_unzip, &arg_whelpzip);
struct text note_whelpzip = LITERAL("\n Executing:\n     ", &unzip_whelpzip);
struct text sub_tchelpw = LITERAL(file_tchelpw, 0);
struct text in_bin_tchelpw = VALUE(dir_bin, &sub_tchelpw);
struct text sub_cmdline = LITERAL("\\CMDLINE", 0);
struct text in_bin_cmdline = VALUE(dir_bin, &sub_cmdline);
struct text arg_cmdlinezip = LITERAL(" CMDLINE.ZIP ", &val_bin);
struct text unzip_cmdlinezip = PATHOF(in_bin_unzip, &arg_cmdlinezip);
struct text note_cmdlinezip = LITERAL("\n Executing:\n     ", &unzip_cmdlinezip);
struct text sub_tlink_cfg = LITERAL("\\TLINK.CFG", 0);
struct text in_bin_tlink_cfg = VALUE(dir_bin, &sub_tlink_cfg);
struct text t_newline = LITERAL("\r\n", 0);
struct text in_lib_newline = VALUE(dir_lib, &t_newline);
struct text t_libswitch = LITERAL("-L", &in_lib_newline);
struct text sub_turboc_cfg = LITERAL("\\TURBOC.CFG", 0);
struct text in_bin_turboc_cfg = VALUE(dir_bin, &sub_turboc_cfg);
struct text t_newline_libswitch = LITERAL("\r\n-L", &in_lib_newline);
struct text in_include_newline_libswitch = VALUE(dir_include, &t_newline_libswitch);
struct text t_includeswitch = LITERAL("-I", &in_include_newline_libswitch);
struct text sub_wbin = LITERAL("\\WBIN", 0);
struct text in_bin_wbin = VALUE(dir_bin, &sub_wbin);
struct text arg_wbinzip = LITERAL(" WBIN.ZIP ", &val_bin);
struct text unzip_wbinzip = PATHOF(in_bin_unzip, &arg_wbinzip);
struct text note_wbinzip = LITERAL("\n Executing:\n     ", &unzip_wbinzip);
struct text sub_help = LITERAL("\\HELP", 0);
struct text in_bin_help = VALUE(dir_bin, &sub_help);
struct text arg_helpzip = LITERAL(" HELP.ZIP ", &val_bin);
struct text unzip_helpzip = PATHOF(in_bin_unzip, &arg_helpzip);
struct text note_helpzip = LITERAL("\n Executing:\n     ", &unzip_helpzip);
struct text sub_bc = LITERAL("\\BC", 0);
struct text in_bin_bc = VALUE(dir_bin, &sub_bc);
struct text arg_bczip = LITERAL(" BC.ZIP ", &val_bin);
struct text unzip_bczip = PATHOF(in_bin_unzip, &arg_bczip);
struct text note_bczip = LITERAL("\n Executing:\n     ", &unzip_bczip);
struct text sub_td = LITERAL("\\TD", 0);
struct text in_td_td = VALUE(dir_td, &sub_td);
struct text arg_tdzip = LITERAL(" TD.ZIP ", &val_td);
struct text unzip_tdzip = PATHOF(in_bin_unzip, &arg_tdzip);
struct text note_tdzip = LITERAL("\n Executing:\n     ", &unzip_tdzip);
struct text sub_bc_exe = LITERAL("\\BC.EXE", 0);
struct text in_bin_bc_exe = VALUE(dir_bin, &sub_bc_exe);
struct text sub_bcx_ovy = LITERAL("\\BCX.OVY", 0);
struct text in_bin_bcx_ovy = VALUE(dir_bin, &sub_bcx_ovy);
struct text t_done_key = LITERAL(text_done_key, 0);
struct text in_bin_done_key = VALUE(dir_bin, &t_done_key);
struct text t_done_path = LITERAL(text_done_path, &in_bin_done_key);
struct text in_bin_done_path = VALUE(dir_bin, &t_done_path);
struct text t_done = LITERAL(text_done, &in_bin_done_path);
struct text t_microsoft = LITERAL(text_microsoft, 0);
struct text sub_readmecom = LITERAL(file_readmecom, 0);
struct text in_main_readmecom = VALUE(dir_main, &sub_readmecom);
struct text sub_readme = LITERAL(file_readme, 0);
struct text in_main_readme = VALUE(dir_main, &sub_readme);

/* ---- the choices of a setting, and the arguments of programs and functions */
struct text *yes_or_no[] = { &t_yes, &t_no, 0 };
struct text *args_pkno386_y[] = { &t_pkno386_y, 0 };
struct text *args_lib_dummy[] = { &in_lib_dummy, &t_blank, 0 };
struct text *args_include_dummy[] = { &in_include_dummy, &t_blank, 0 };
struct text *args_doc_dummy[] = { &in_doc_dummy, &t_blank, 0 };
struct text *args_unzip_exe[] = { &t_unzip_exe, &in_bin_unzip_exe, 0 };
struct text *args_unzip_include[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_include, 0 };
struct text *args_include_stat_h[] = { &in_include_stat_h, &in_include_sys_stat_h, 0 };
struct text *args_include_timeb_h[] = { &in_include_timeb_h, &in_include_sys_timeb_h, 0 };
struct text *args_include_types_h[] = { &in_include_types_h, &in_include_sys_types_h, 0 };
struct text *args_unzip_lib[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_lib, 0 };
struct text *args_unzip_bin[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_bin, 0 };
struct text *args_bin_thelp[] = { &in_bin_thelp, &t_thelp_options, 0 };
struct text *args_bgi_dummy[] = { &in_bgi_dummy, &t_blank, 0 };
struct text *args_unzip_bgi[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_bgi, 0 };
struct text *args_classsource_dummy[] = { &in_classsource_dummy, &t_blank, 0 };
struct text *args_unzip_classsource[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_classsource, 0 };
struct text *args_classinclude_dummy[] = { &in_classinclude_dummy, &t_blank, 0 };
struct text *args_unzip_classinclude[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_classinclude, 0 };
struct text *args_classlib_dummy[] = { &in_classlib_dummy, &t_blank, 0 };
struct text *args_unzip_classlib[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_classlib, 0 };
struct text *args_classexamples_dummy[] = { &in_classexamples_dummy, &t_blank, 0 };
struct text *args_unzip_classexamples[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_classexamples, 0 };
struct text *args_examples_dummy[] = { &in_examples_dummy, &t_blank, 0 };
struct text *args_unzip_examples[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_examples, 0 };
struct text *args_tcalc_dummy[] = { &in_tcalc_dummy, &t_blank, 0 };
struct text *args_unzip_tcalc[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_tcalc, 0 };
struct text *args_startup_dummy[] = { &in_startup_dummy, &t_blank, 0 };
struct text *args_unzip_startup[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_startup, 0 };
struct text *args_unzip_doc[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_doc, 0 };
struct text *args_copy_main_name_of_file[] = { &the_file, &in_main_name_of_file, 0 };
struct text *args_td_dummy[] = { &in_td_dummy, &t_blank, 0 };
struct text *args_unzip_td[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_td, 0 };
struct text *args_copy_td_name_of_file[] = { &the_file, &in_td_name_of_file, 0 };
struct text *args_tprof_dummy[] = { &in_tprof_dummy, &t_blank, 0 };
struct text *args_copy_tprof_name_of_file[] = { &the_file, &in_tprof_name_of_file, 0 };
struct text *args_tasm_dummy[] = { &in_tasm_dummy, &t_blank, 0 };
struct text *args_unzip_tasm[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_tasm, 0 };
struct text *args_tasm_thelp_com[] = { &in_tasm_thelp_com, &t_w_f, 0 };
struct text *args_unzip_tprof[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_tprof, 0 };
struct text *args_tdexamples_dummy[] = { &in_tdexamples_dummy, &t_blank, 0 };
struct text *args_unzip_tdexamples[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_tdexamples, 0 };
struct text *args_tasm_doc2[] = { &in_tasm_doc2, &t_blank, 0 };
struct text *args_unzip_asm_doc[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &in_tasm_doc, 0 };
struct text *args_tasmexamples_dummy[] = { &in_tasmexamples_dummy, &t_blank, 0 };
struct text *args_unzip_tasmexamples[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_tasmexamples, 0 };
struct text *args_tprofexamples_dummy[] = { &in_tprofexamples_dummy, &t_blank, 0 };
struct text *args_unzip_tprofexamples[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &val_tprofexamples, 0 };
struct text *args_td_doc2[] = { &in_td_doc2, &t_blank, 0 };
struct text *args_unzip_d_doc[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &in_td_doc, 0 };
struct text *args_tprof_doc2[] = { &in_tprof_doc2, &t_blank, 0 };
struct text *args_unzip_prof_doc[] = { &in_bin_unzip, &t_option_overwrite, &the_file, &in_tprof_doc, 0 };
struct text *args_copy_bin_cmdline_zip[] = { &the_file, &in_bin_cmdline_zip, 0 };
struct text *args_copy_bin_wbin_zip[] = { &the_file, &in_bin_wbin_zip, 0 };
struct text *args_copy_bin_help_zip[] = { &the_file, &in_bin_help_zip, 0 };
struct text *args_copy_bin_whelp_zip[] = { &the_file, &in_bin_whelp_zip, 0 };
struct text *args_copy_bin_bc_zip[] = { &the_file, &in_bin_bc_zip, 0 };
struct text *args_copy_td_td_zip[] = { &the_file, &in_td_td_zip, 0 };
struct text *args_unzip_bin_whelp[] = { &in_bin_unzip, &t_option_overwrite, &in_bin_whelp, &val_bin, 0 };
struct text *args_bin_whelp_zip[] = { &in_bin_whelp_zip, 0 };
struct text *args_bin_tchelpw[] = { &in_bin_tchelpw, &in_bin_tchelp, 0 };
struct text *args_unzip_bin_cmdline[] = { &in_bin_unzip, &t_option_overwrite, &in_bin_cmdline, &val_bin, 0 };
struct text *args_bin_tlink_cfg[] = { &in_bin_tlink_cfg, &t_libswitch, 0 };
struct text *args_bin_turboc_cfg[] = { &in_bin_turboc_cfg, &t_includeswitch, 0 };
struct text *args_bin_cmdline_zip[] = { &in_bin_cmdline_zip, 0 };
struct text *args_unzip_bin_wbin[] = { &in_bin_unzip, &t_option_overwrite, &in_bin_wbin, &val_bin, 0 };
struct text *args_bin_wbin_zip[] = { &in_bin_wbin_zip, 0 };
struct text *args_unzip_bin_help[] = { &in_bin_unzip, &t_option_overwrite, &in_bin_help, &val_bin, 0 };
struct text *args_bin_help_zip[] = { &in_bin_help_zip, 0 };
struct text *args_unzip_bin_bc[] = { &in_bin_unzip, &t_option_overwrite, &in_bin_bc, &val_bin, 0 };
struct text *args_bin_bc_zip[] = { &in_bin_bc_zip, 0 };
struct text *args_unzip_td_td[] = { &in_bin_unzip, &t_option_overwrite, &in_td_td, &val_td, 0 };
struct text *args_td_td_zip[] = { &in_td_td_zip, 0 };
struct text *args_bin_bc_exe[] = { &in_bin_bc_exe, &val_include, &val_lib, 0 };
struct text *args_bin_bcx_ovy[] = { &in_bin_bcx_ovy, &val_include, &val_lib, 0 };
struct text *args_main_readmecom[] = { &in_main_readmecom, &in_main_readme, 0 };

/* ---- tests: of directories, and to know the disks by a file */
struct check can_write_main = { CHECK_WRITE, &in_main_dummy };
struct check can_write_bin = { CHECK_WRITE, &in_bin_dummy };
struct check can_write_lib = { CHECK_WRITE, &in_lib_dummy };
struct check can_write_include = { CHECK_WRITE, &in_include_dummy };
struct check can_write_td = { CHECK_WRITE, &in_td_dummy };
struct check can_write_tdexamples = { CHECK_WRITE, &in_tdexamples_dummy };
struct check can_write_tasm = { CHECK_WRITE, &in_tasm_dummy };
struct check can_write_tasmexamples = { CHECK_WRITE, &in_tasmexamples_dummy };
struct check can_write_tprof = { CHECK_WRITE, &in_tprof_dummy };
struct check can_write_tprofexamples = { CHECK_WRITE, &in_tprofexamples_dummy };
struct check can_write_bgi = { CHECK_WRITE, &in_bgi_dummy };
struct check can_write_class = { CHECK_WRITE, &in_class_dummy };
struct check can_write_classsource = { CHECK_WRITE, &in_classsource_dummy };
struct check can_write_classinclude = { CHECK_WRITE, &in_classinclude_dummy };
struct check can_write_classlib = { CHECK_WRITE, &in_classlib_dummy };
struct check can_write_classexamples = { CHECK_WRITE, &in_classexamples_dummy };
struct check can_write_examples = { CHECK_WRITE, &in_examples_dummy };
struct check can_write_tcalc = { CHECK_WRITE, &in_tcalc_dummy };
struct check can_write_startup = { CHECK_WRITE, &in_startup_dummy };
struct check can_write_doc = { CHECK_WRITE, &in_doc_dummy };
struct check is_disk_1 = { CHECK_FILE, &t_disk1_dsk };
struct check is_disk_2 = { CHECK_FILE, &t_disk2_dsk };
struct check is_disk_3 = { CHECK_FILE, &t_disk3_dsk };
struct check is_disk_4 = { CHECK_FILE, &t_disk4_dsk };
struct check is_disk_5 = { CHECK_FILE, &t_disk5_dsk };
struct check is_disk_6 = { CHECK_FILE, &t_disk6_dsk };
struct check is_disk_7 = { CHECK_FILE, &t_disk7_dsk };
struct check is_disk_8 = { CHECK_FILE, &t_disk8_dsk };
struct check is_disk_9 = { CHECK_FILE, &t_disk9_dsk };
struct check is_disk_10 = { CHECK_FILE, &t_disk10_dsk };
struct check is_disk_11 = { CHECK_FILE, &t_disk11_dsk };
struct check is_disk_12 = { CHECK_FILE, &t_disk12_dsk };
struct check is_disk_13 = { CHECK_FILE, &t_disk13_dsk };
struct check is_disk_14 = { CHECK_FILE, &t_disk14_dsk };
struct check is_disk_15 = { CHECK_FILE, &t_disk15_dsk };
struct check is_disk_16 = { CHECK_FILE, &t_disk16_dsk };
struct check is_disk_17 = { CHECK_FILE, &t_disk17_dsk };
struct check is_disk_18 = { CHECK_FILE, &t_disk18_dsk };
struct check is_disk_19 = { CHECK_FILE, &t_disk19_dsk };
struct check is_disk_20 = { CHECK_FILE, &t_disk20_dsk };
struct check is_disk_21 = { CHECK_FILE, &t_disk21_dsk };
struct check is_disk_22 = { CHECK_FILE, &t_disk22_dsk };
struct check is_disk_23 = { CHECK_FILE, &t_disk23_dsk };

/* ---- settings: directories, lists for the main menu, and Yes or No */
struct setting dir_main = { SET_PATH, 0, &sub_borlandc, &can_write_main, &t_baddir };
struct setting dir_bin = { SET_PATH, 0, &in_main_bin, &can_write_bin, &t_baddir };
struct setting dir_lib = { SET_PATH, 0, &in_main_lib, &can_write_lib, &t_baddir };
struct setting dir_include = { SET_PATH, 0, &in_main_include, &can_write_include, &t_baddir };
struct setting dir_td = { SET_PATH, 0, &in_main_bin, &can_write_td, &t_baddir };
struct setting dir_tdexamples = { SET_PATH, 0, &in_main_examples, &can_write_tdexamples, &t_baddir };
struct setting dir_tasm = { SET_PATH, 0, &in_main_bin, &can_write_tasm, &t_baddir };
struct setting dir_tasmexamples = { SET_PATH, 0, &in_main_examples, &can_write_tasmexamples, &t_baddir };
struct setting dir_tprof = { SET_PATH, 0, &in_main_bin, &can_write_tprof, &t_baddir };
struct setting dir_tprofexamples = { SET_PATH, 0, &in_main_examples, &can_write_tprofexamples, &t_baddir };
struct setting dir_bgi = { SET_PATH, 0, &in_main_bgi, &can_write_bgi, &t_baddir };
struct setting dir_class = { SET_PATH, 0, &in_main_classlib, &can_write_class, &t_baddir };
struct setting dir_classsource = { SET_PATH, 0, &in_class_source, &can_write_classsource, &t_baddir };
struct setting dir_classinclude = { SET_PATH, 0, &in_class_include, &can_write_classinclude, &t_baddir };
struct setting dir_classlib = { SET_PATH, 0, &in_class_lib, &can_write_classlib, &t_baddir };
struct setting dir_classexamples = { SET_PATH, 0, &in_class_examples, &can_write_classexamples, &t_baddir };
struct setting dir_examples = { SET_PATH, 0, &in_main_examples, &can_write_examples, &t_baddir };
struct setting dir_tcalc = { SET_PATH, 0, &in_examples_tcalc, &can_write_tcalc, &t_baddir };
struct setting dir_startup = { SET_PATH, 0, &in_examples_startup, &can_write_startup, &t_baddir };
struct setting dir_doc = { SET_PATH, 0, &in_main_doc, &can_write_doc, &t_baddir };
struct setting list_models = { SET_TEXT, 0, &t_s_m_c_l_h };
struct setting list_examplesets = { SET_TEXT, 0, &t_c_cpp_td_tasm_tprof };
struct setting list_products = { SET_TEXT, 0, &t_cmd_ide_td_tasm_tprof };
struct setting with_windows = { SET_TOGGLE, 0, yes_or_no };
struct setting with_cmdline = { SET_TOGGLE, 0, yes_or_no };
struct setting with_ide = { SET_TOGGLE, 0, yes_or_no };
struct setting with_debugger = { SET_TOGGLE, 0, yes_or_no };
struct setting with_assembler = { SET_TOGGLE, 0, yes_or_no };
struct setting with_profiler = { SET_TOGGLE, 0, yes_or_no };
struct setting with_c_examples = { SET_TOGGLE, 0, yes_or_no };
struct setting with_td_examples = { SET_TOGGLE, 0, yes_or_no };
struct setting with_tasm_examples = { SET_TOGGLE, 0, yes_or_no };
struct setting with_tprof_examples = { SET_TOGGLE, 0, yes_or_no };
struct setting with_small = { SET_TOGGLE, 0, yes_or_no };
struct setting with_medium = { SET_TOGGLE, 0, yes_or_no };
struct setting with_compact = { SET_TOGGLE, 0, yes_or_no };
struct setting with_large = { SET_TOGGLE, 0, yes_or_no };
struct setting with_huge = { SET_TOGGLE, 0, yes_or_no };
struct setting td_in_bin = { SET_TOGGLE, 0, yes_or_no };
struct setting tasm_in_bin = { SET_TOGGLE, 0, yes_or_no };
struct setting tprof_in_bin = { SET_TOGGLE, 0, yes_or_no };

struct setting *settings[] = {
	&dir_main, &dir_bin, &dir_lib, &dir_include, &dir_td, &dir_tdexamples, &dir_tasm, &dir_tasmexamples,
	&dir_tprof, &dir_tprofexamples, &dir_bgi, &dir_class, &dir_classsource, &dir_classinclude,
	&dir_classlib, &dir_classexamples, &dir_examples, &dir_tcalc, &dir_startup, &dir_doc, &list_models,
	&list_examplesets, &list_products, &with_windows, &with_cmdline, &with_ide, &with_debugger,
	&with_assembler, &with_profiler, &with_c_examples, &with_td_examples, &with_tasm_examples,
	&with_tprof_examples, &with_small, &with_medium, &with_compact, &with_large, &with_huge, &td_in_bin,
	&tasm_in_bin, &tprof_in_bin, 0
};

/* ---- the free disk space that is needed */
struct need needs[] = { { 1, 15000, &t_nospace }, { 0 } };

/* ---- conditions */
struct condition same_td_bin = { COND_EQUAL, &val_td, &val_bin };
struct condition same_tasm_bin = { COND_EQUAL, &val_tasm, &val_bin };
struct condition same_tprof_bin = { COND_EQUAL, &val_tprof, &val_bin };
struct condition is_c_examples = { COND_EQUAL, &val_c_examples, &t_yes };
struct condition is_td_examples = { COND_EQUAL, &val_td_examples, &t_yes };
struct condition is_tasm_examples = { COND_EQUAL, &val_tasm_examples, &t_yes };
struct condition is_tprof_examples = { COND_EQUAL, &val_tprof_examples, &t_yes };
struct condition is_cmdline = { COND_EQUAL, &val_cmdline, &t_yes };
struct condition is_ide = { COND_EQUAL, &val_ide, &t_yes };
struct condition is_debugger = { COND_EQUAL, &val_debugger, &t_yes };
struct condition is_assembler = { COND_EQUAL, &val_assembler, &t_yes };
struct condition is_profiler = { COND_EQUAL, &val_profiler, &t_yes };
struct condition is_small = { COND_EQUAL, &val_small, &t_yes };
struct condition is_medium = { COND_EQUAL, &val_medium, &t_yes };
struct condition is_compact = { COND_EQUAL, &val_compact, &t_yes };
struct condition is_large = { COND_EQUAL, &val_large, &t_yes };
struct condition is_huge = { COND_EQUAL, &val_huge, &t_yes };
struct condition is_windows = { COND_EQUAL, &val_windows, &t_yes };
struct condition not_debugger = { COND_EQUAL, &val_debugger, &t_no };
struct condition not_tasm_in_bin = { COND_EQUAL, &val_tasm_in_bin, &t_no };
struct condition is_tasm_in_bin = { COND_EQUAL, &val_tasm_in_bin, &t_yes };
struct condition is_td_in_bin = { COND_EQUAL, &val_td_in_bin, &t_yes };
struct condition not_td_in_bin = { COND_EQUAL, &val_td_in_bin, &t_no };
struct condition is_tprof_in_bin = { COND_EQUAL, &val_tprof_in_bin, &t_yes };
struct condition not_tprof_in_bin = { COND_EQUAL, &val_tprof_in_bin, &t_no };
struct condition not_windows = { COND_EQUAL, &val_windows, &t_no };

/* ---- what the items of the menus do */
struct action open_dirs[] = { { ACT_MENU, &dirsmenu }, { ACT_END } };
struct action about_dirmenu[] = { { ACT_DESCRIBE, &t_help_dirmenu }, { ACT_END } };
struct action open_examples[] = { { ACT_MENU, &examplesmenu }, { ACT_END } };
struct action about_examplemenu[] = { { ACT_DESCRIBE, &t_help_examplemenu }, { ACT_END } };
struct action open_products[] = { { ACT_MENU, &productsmenu }, { ACT_END } };
struct action about_optionmenu[] = { { ACT_DESCRIBE, &t_help_optionmenu }, { ACT_END } };
struct action open_models[] = { { ACT_MENU, &modelsmenu }, { ACT_END } };
struct action about_modelmenu[] = { { ACT_DESCRIBE, &t_help_modelmenu }, { ACT_END } };
struct action change_windows[] = { { ACT_SET, &with_windows }, { ACT_END } };
struct action about_windows[] = { { ACT_DESCRIBE, &t_help_windows }, { ACT_END } };
struct action start_installation[] = { { ACT_INSTALL, installation }, { ACT_END } };
struct action about_start[] = { { ACT_DESCRIBE, &t_help_start }, { ACT_END } };
struct action helpfor_main[] = { { ACT_MESSAGE, &t_help_mainmenu }, { ACT_END } };
struct action start_installation2[] = { { ACT_INSTALL, installation }, { ACT_END } };
struct action do_item[] = { { ACT_ENTER }, { ACT_END } };
struct action leave_main[] = { { ACT_LEAVE }, { ACT_END } };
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
struct action change_class[] = { { ACT_SET, &dir_class }, { ACT_END } };
struct action about_class[] = { { ACT_DESCRIBE, &t_help_class }, { ACT_END } };
struct action change_examples[] = { { ACT_SET, &dir_examples }, { ACT_END } };
struct action about_examples[] = { { ACT_DESCRIBE, &t_help_examples }, { ACT_END } };
struct action change_td[] = { { ACT_SET, &dir_td }, { ACT_END } };
struct action about_td[] = { { ACT_DESCRIBE, &t_help_td }, { ACT_END } };
struct action change_tdexamples[] = { { ACT_SET, &dir_tdexamples }, { ACT_END } };
struct action about_tdexamples[] = { { ACT_DESCRIBE, &t_help_tdexamples }, { ACT_END } };
struct action change_tasm[] = { { ACT_SET, &dir_tasm }, { ACT_END } };
struct action about_tasm[] = { { ACT_DESCRIBE, &t_help_tasm }, { ACT_END } };
struct action change_tasmexamples[] = { { ACT_SET, &dir_tasmexamples }, { ACT_END } };
struct action about_tasmexamples[] = { { ACT_DESCRIBE, &t_help_tasmexamples }, { ACT_END } };
struct action change_tprof[] = { { ACT_SET, &dir_tprof }, { ACT_END } };
struct action about_tprof[] = { { ACT_DESCRIBE, &t_help_tprof }, { ACT_END } };
struct action change_tprofexamples[] = { { ACT_SET, &dir_tprofexamples }, { ACT_END } };
struct action about_tprofexamples[] = { { ACT_DESCRIBE, &t_help_tprofexamples }, { ACT_END } };
struct action helpfor_dirs[] = { { ACT_MESSAGE, &t_help_dirs }, { ACT_END } };
struct action show_same_td_bin[] = { { ACT_ASSIGN, &td_in_bin, &t_yes }, { ACT_END } };
struct action show_same_tasm_bin[] = { { ACT_ASSIGN, &tasm_in_bin, &t_yes }, { ACT_END } };
struct action show_same_tprof_bin[] = { { ACT_ASSIGN, &tprof_in_bin, &t_yes }, { ACT_END } };
struct action leave_dirs[] = {
	{ ACT_ASSIGN, &td_in_bin, &t_no },
	{ ACT_ASSIGN, &tasm_in_bin, &t_no },
	{ ACT_ASSIGN, &tprof_in_bin, &t_no },
	{ ACT_IF, &same_td_bin, show_same_td_bin },
	{ ACT_IF, &same_tasm_bin, show_same_tasm_bin },
	{ ACT_IF, &same_tprof_bin, show_same_tprof_bin },
	{ ACT_LEAVE },
	{ ACT_END }
};
struct action change_c_examples[] = { { ACT_SET, &with_c_examples }, { ACT_END } };
struct action about_c_examples[] = { { ACT_DESCRIBE, &t_help_c_examples }, { ACT_END } };
struct action change_td_examples[] = { { ACT_SET, &with_td_examples }, { ACT_END } };
struct action about_td_examples[] = { { ACT_DESCRIBE, &t_help_td_examples }, { ACT_END } };
struct action change_tasm_examples[] = { { ACT_SET, &with_tasm_examples }, { ACT_END } };
struct action about_tasm_examples[] = { { ACT_DESCRIBE, &t_help_tasm_examples }, { ACT_END } };
struct action change_tprof_examples[] = { { ACT_SET, &with_tprof_examples }, { ACT_END } };
struct action about_tprof_examples[] = { { ACT_DESCRIBE, &t_help_tprof_examples }, { ACT_END } };
struct action helpfor_examples[] = { { ACT_MESSAGE, &t_help_whichexamples }, { ACT_END } };
struct action show_c_examples[] = { { ACT_ASSIGN, &list_examplesets, &in_examplesets_c_cpp }, { ACT_END } };
struct action show_td_examples[] = { { ACT_ASSIGN, &list_examplesets, &in_examplesets_td }, { ACT_END } };
struct action show_tasm_examples[] = { { ACT_ASSIGN, &list_examplesets, &in_examplesets_tasm }, { ACT_END } };
struct action show_tprof_examples[] = { { ACT_ASSIGN, &list_examplesets, &in_examplesets_tprof }, { ACT_END } };
struct action leave_examples[] = {
	{ ACT_ASSIGN, &list_examplesets, &t_open },
	{ ACT_IF, &is_c_examples, show_c_examples },
	{ ACT_IF, &is_td_examples, show_td_examples },
	{ ACT_IF, &is_tasm_examples, show_tasm_examples },
	{ ACT_IF, &is_tprof_examples, show_tprof_examples },
	{ ACT_ASSIGN, &list_examplesets, &in_examplesets_close },
	{ ACT_LEAVE },
	{ ACT_END }
};
struct action change_cmdline[] = { { ACT_SET, &with_cmdline }, { ACT_END } };
struct action about_cmdline[] = { { ACT_DESCRIBE, &t_help_cmdline }, { ACT_END } };
struct action change_ide[] = { { ACT_SET, &with_ide }, { ACT_END } };
struct action about_ide[] = { { ACT_DESCRIBE, &t_help_ide }, { ACT_END } };
struct action change_debugger[] = { { ACT_SET, &with_debugger }, { ACT_END } };
struct action about_debugger[] = { { ACT_DESCRIBE, &t_help_debugger }, { ACT_END } };
struct action change_assembler[] = { { ACT_SET, &with_assembler }, { ACT_END } };
struct action about_assembler[] = { { ACT_DESCRIBE, &t_help_assembler }, { ACT_END } };
struct action change_profiler[] = { { ACT_SET, &with_profiler }, { ACT_END } };
struct action about_profiler[] = { { ACT_DESCRIBE, &t_help_profiler }, { ACT_END } };
struct action helpfor_products[] = { { ACT_MESSAGE, &t_help_products }, { ACT_END } };
struct action show_cmdline[] = { { ACT_ASSIGN, &list_products, &in_products_cmd }, { ACT_END } };
struct action show_ide[] = { { ACT_ASSIGN, &list_products, &in_products_ide }, { ACT_END } };
struct action show_debugger[] = { { ACT_ASSIGN, &list_products, &in_products_td }, { ACT_END } };
struct action show_assembler[] = { { ACT_ASSIGN, &list_products, &in_products_tasm }, { ACT_END } };
struct action show_profiler[] = { { ACT_ASSIGN, &list_products, &in_products_tprof }, { ACT_END } };
struct action leave_products[] = {
	{ ACT_ASSIGN, &list_products, &t_open },
	{ ACT_IF, &is_cmdline, show_cmdline },
	{ ACT_IF, &is_ide, show_ide },
	{ ACT_IF, &is_debugger, show_debugger },
	{ ACT_IF, &is_assembler, show_assembler },
	{ ACT_IF, &is_profiler, show_profiler },
	{ ACT_ASSIGN, &list_products, &in_products_close },
	{ ACT_LEAVE },
	{ ACT_END }
};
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
	{ ITEM_CHOICE, &t_directories, 0, open_dirs, about_dirmenu },
	{ ITEM_CHOICE, &label_examplesets, 0, open_examples, about_examplemenu },
	{ ITEM_CHOICE, &label_products, 0, open_products, about_optionmenu },
	{ ITEM_CHOICE, &label_models, 0, open_models, about_modelmenu },
	{ ITEM_CHOICE, &t_windows_capability, 0, change_windows, about_windows },
	{ ITEM_BLANK },
	{ ITEM_CHOICE, &t_start_installation, 0, start_installation, about_start },
	{ ITEM_KEY, &t_f1, KEY_F1, helpfor_main, 0, &t_help },
	{ ITEM_KEY, &t_f9, KEY_F9, start_installation2, 0, &t_start_the_installation },
	{ ITEM_KEY, &t_enter, KEY_ENTER, do_item, 0, &t_select },
	{ ITEM_KEY, &t_esc, KEY_ESC, leave_main, 0, &t_previous },
	{ ITEM_DRIVE, 0, 'C' }
};
struct item items_dirs[] = {
	{ ITEM_CHOICE, &label_main, 0, change_main, about_main },
	{ ITEM_CHOICE, &label_bin, 0, change_bin, about_bin },
	{ ITEM_CHOICE, &label_include, 0, change_include, about_include },
	{ ITEM_CHOICE, &label_lib, 0, change_lib, about_lib },
	{ ITEM_CHOICE, &label_bgi, 0, change_bgi, about_bgi },
	{ ITEM_CHOICE, &label_class, 0, change_class, about_class },
	{ ITEM_CHOICE, &label_examples, 0, change_examples, about_examples },
	{ ITEM_CHOICE, &label_td, 0, change_td, about_td },
	{ ITEM_CHOICE, &label_tdexamples, 0, change_tdexamples, about_tdexamples },
	{ ITEM_CHOICE, &label_tasm, 0, change_tasm, about_tasm },
	{ ITEM_CHOICE, &label_tasmexamples, 0, change_tasmexamples, about_tasmexamples },
	{ ITEM_CHOICE, &label_tprof, 0, change_tprof, about_tprof },
	{ ITEM_CHOICE, &label_tprofexamples, 0, change_tprofexamples, about_tprofexamples },
	{ ITEM_KEY, &t_f1, KEY_F1, helpfor_dirs, 0, &t_help },
	{ ITEM_KEY, &t_enter, KEY_ENTER, do_item, 0, &t_select },
	{ ITEM_KEY, &t_esc, KEY_ESC, leave_dirs, do_item, &t_previous },
	{ ITEM_DRIVE, 0, 'C' }
};
struct item items_examples[] = {
	{ ITEM_CHOICE, &label_c_examples, 0, change_c_examples, about_c_examples },
	{ ITEM_CHOICE, &label_td_examples, 0, change_td_examples, about_td_examples },
	{ ITEM_CHOICE, &label_tasm_examples, 0, change_tasm_examples, about_tasm_examples },
	{ ITEM_CHOICE, &label_tprof_examples, 0, change_tprof_examples, about_tprof_examples },
	{ ITEM_KEY, &t_f1, KEY_F1, helpfor_examples, 0, &t_help },
	{ ITEM_KEY, &t_enter, KEY_ENTER, do_item, 0, &t_select },
	{ ITEM_KEY, &t_esc, KEY_ESC, leave_examples, do_item, &t_previous }
};
struct item items_products[] = {
	{ ITEM_CHOICE, &label_cmdline, 0, change_cmdline, about_cmdline },
	{ ITEM_CHOICE, &label_ide, 0, change_ide, about_ide },
	{ ITEM_CHOICE, &label_debugger, 0, change_debugger, about_debugger },
	{ ITEM_CHOICE, &label_assembler, 0, change_assembler, about_assembler },
	{ ITEM_CHOICE, &label_profiler, 0, change_profiler, about_profiler },
	{ ITEM_KEY, &t_f1, KEY_F1, helpfor_products, 0, &t_help },
	{ ITEM_KEY, &t_enter, KEY_ENTER, do_item, 0, &t_select },
	{ ITEM_KEY, &t_esc, KEY_ESC, leave_products, do_item, &t_previous }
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
struct menu mainmenu = { 0, 5, items_main, sizeof(items_main) / sizeof(struct item), 70, 15 };
struct menu dirsmenu = { 0, 5, items_dirs, sizeof(items_dirs) / sizeof(struct item), 65, 20 };
struct menu examplesmenu = { 0, 0, items_examples, sizeof(items_examples) / sizeof(struct item), 0, 18 };
struct menu productsmenu = { 0, 0, items_products, sizeof(items_products) / sizeof(struct item), 0, 18 };
struct menu modelsmenu = { 0, 0, items_models, sizeof(items_models) / sizeof(struct item), 0, 18 };

/* ---- the disks, for each size */
struct disk disks_720[] = {
	{ "Borland C++ Disk #1", &is_disk_1 },
	{ "Borland C++ Disk #2", &is_disk_2 },
	{ "Borland C++ Disk #3", &is_disk_3 },
	{ "Borland C++ Disk #4", &is_disk_4 },
	{ "Borland C++ Disk #5", &is_disk_5 },
	{ "Borland C++ Disk #6", &is_disk_6 },
	{ "Borland C++ Disk #7", &is_disk_7 },
	{ "Borland C++ Disk #8", &is_disk_8 },
	{ "Borland C++ Disk #9", &is_disk_9 },
	{ "Borland C++ Disk #10", &is_disk_10 },
	{ "Borland C++ Disk #11", &is_disk_11 }
};
int ndisks_720 = sizeof(disks_720) / sizeof(struct disk);
struct disk disks_1440[] = {
	{ "Borland C++ Disk #1", &is_disk_1 },
	{ "Borland C++ Disk #2", &is_disk_2 },
	{ "Borland C++ Disk #3", &is_disk_3 },
	{ "Borland C++ Disk #4", &is_disk_4 },
	{ "Borland C++ Disk #5", &is_disk_5 },
	{ "Borland C++ Disk #6", &is_disk_6 }
};
int ndisks_1440 = sizeof(disks_1440) / sizeof(struct disk);
struct disk disks_360[] = {
	{ "Borland C++ Disk #1", &is_disk_1 },
	{ "Borland C++ Disk #2", &is_disk_2 },
	{ "Borland C++ Disk #3", &is_disk_3 },
	{ "Borland C++ Disk #4", &is_disk_4 },
	{ "Borland C++ Disk #5", &is_disk_5 },
	{ "Borland C++ Disk #6", &is_disk_6 },
	{ "Borland C++ Disk #7", &is_disk_7 },
	{ "Borland C++ Disk #8", &is_disk_8 },
	{ "Borland C++ Disk #9", &is_disk_9 },
	{ "Borland C++ Disk #10", &is_disk_10 },
	{ "Borland C++ Disk #11", &is_disk_11 },
	{ "Borland C++ Disk #12", &is_disk_12 },
	{ "Borland C++ Disk #13", &is_disk_13 },
	{ "Borland C++ Disk #14", &is_disk_14 },
	{ "Borland C++ Disk #15", &is_disk_15 },
	{ "Borland C++ Disk #16", &is_disk_16 },
	{ "Borland C++ Disk #17", &is_disk_17 },
	{ "Borland C++ Disk #18", &is_disk_18 },
	{ "Borland C++ Disk #19", &is_disk_19 },
	{ "Borland C++ Disk #20", &is_disk_20 },
	{ "Borland C++ Disk #21", &is_disk_21 },
	{ "Borland C++ Disk #22", &is_disk_22 },
	{ "Borland C++ Disk #23", &is_disk_23 }
};
int ndisks_360 = sizeof(disks_360) / sizeof(struct disk);
struct disk disks_1200[] = {
	{ "Borland C++ Disk #1", &is_disk_1 },
	{ "Borland C++ Disk #2", &is_disk_2 },
	{ "Borland C++ Disk #3", &is_disk_3 },
	{ "Borland C++ Disk #4", &is_disk_4 },
	{ "Borland C++ Disk #5", &is_disk_5 },
	{ "Borland C++ Disk #6", &is_disk_6 },
	{ "Borland C++ Disk #7", &is_disk_7 }
};
int ndisks_1200 = sizeof(disks_1200) / sizeof(struct disk);

/* ---- what to do with the files on the disks */
struct command on_before[] = {
	{ CMD_CALL, putenv, args_pkno386_y },
	{ CMD_CREATE, &t_nothing, args_lib_dummy },
	{ CMD_CALL, unlink, args_lib_dummy },
	{ CMD_CREATE, &t_nothing, args_include_dummy },
	{ CMD_CALL, unlink, args_include_dummy },
	{ CMD_CREATE, &t_nothing, args_doc_dummy },
	{ CMD_CALL, unlink, args_doc_dummy },
	{ CMD_COPY, 0, args_unzip_exe },
	{ CMD_END }
};
struct command do_nothing[] = {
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
struct command on_slib[] = { { CMD_IF, &is_small, unzip_to_lib }, { CMD_END } };
struct command on_mlib[] = { { CMD_IF, &is_medium, unzip_to_lib }, { CMD_END } };
struct command on_clib[] = { { CMD_IF, &is_compact, unzip_to_lib }, { CMD_END } };
struct command on_llib[] = { { CMD_IF, &is_large, unzip_to_lib }, { CMD_END } };
struct command on_hlib[] = { { CMD_IF, &is_huge, unzip_to_lib }, { CMD_END } };
struct command on_winlib[] = { { CMD_IF, &is_windows, unzip_to_lib }, { CMD_END } };
struct command unzip_to_bin[] = { { CMD_RUN, &note_bin, args_unzip_bin }, { CMD_END } };
struct command on_bcc[] = { { CMD_IF, &is_cmdline, unzip_to_bin }, { CMD_END } };
struct command on_bin[] = {
	{ CMD_RUN, &note_bin, args_unzip_bin },
	{ CMD_RUN, 0, args_bin_thelp },
	{ CMD_END }
};
struct command on_bgi[] = {
	{ CMD_CREATE, &t_nothing, args_bgi_dummy },
	{ CMD_CALL, unlink, args_bgi_dummy },
	{ CMD_RUN, &note_bgi, args_unzip_bgi },
	{ CMD_END }
};
struct command on_classsrc[] = {
	{ CMD_CREATE, &t_nothing, args_classsource_dummy },
	{ CMD_CALL, unlink, args_classsource_dummy },
	{ CMD_RUN, &note_classsource, args_unzip_classsource },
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
struct command do_examples[] = {
	{ CMD_CREATE, &t_nothing, args_examples_dummy },
	{ CMD_CALL, unlink, args_examples_dummy },
	{ CMD_RUN, &note_examples, args_unzip_examples },
	{ CMD_END }
};
struct command on_examples[] = { { CMD_IF, &is_c_examples, do_examples }, { CMD_END } };
struct command do_tcalc[] = {
	{ CMD_CREATE, &t_nothing, args_tcalc_dummy },
	{ CMD_CALL, unlink, args_tcalc_dummy },
	{ CMD_RUN, &note_tcalc, args_unzip_tcalc },
	{ CMD_END }
};
struct command on_tcalc[] = { { CMD_IF, &is_c_examples, do_tcalc }, { CMD_END } };
struct command on_startup[] = {
	{ CMD_CREATE, &t_nothing, args_startup_dummy },
	{ CMD_CALL, unlink, args_startup_dummy },
	{ CMD_RUN, &note_startup, args_unzip_startup },
	{ CMD_END }
};
struct command on_doc[] = { { CMD_RUN, &note_doc, args_unzip_doc }, { CMD_END } };
struct command on_readmecom[] = { { CMD_COPY, 0, args_copy_main_name_of_file }, { CMD_END } };
struct command do_tdutil[] = {
	{ CMD_CREATE, &t_nothing, args_td_dummy },
	{ CMD_CALL, unlink, args_td_dummy },
	{ CMD_RUN, &note_td, args_unzip_td },
	{ CMD_END }
};
struct command on_tdutil[] = { { CMD_IF, &is_debugger, do_tdutil }, { CMD_END } };
struct command do_tdh386_sys_debugger[] = {
	{ CMD_CREATE, &t_nothing, args_td_dummy },
	{ CMD_CALL, unlink, args_td_dummy },
	{ CMD_COPY, 0, args_copy_td_name_of_file },
	{ CMD_END }
};
struct command do_tdh386_sys_debugger3[] = {
	{ CMD_CREATE, &t_nothing, args_tprof_dummy },
	{ CMD_CALL, unlink, args_tprof_dummy },
	{ CMD_COPY, 0, args_copy_tprof_name_of_file },
	{ CMD_END }
};
struct command do_tdh386_sys_debugger2[] = { { CMD_IF, &is_profiler, do_tdh386_sys_debugger3 }, { CMD_END } };
struct command on_tdh386_sys[] = {
	{ CMD_IF, &is_debugger, do_tdh386_sys_debugger },
	{ CMD_IF, &not_debugger, do_tdh386_sys_debugger2 },
	{ CMD_END }
};
struct command do_tasm[] = {
	{ CMD_CREATE, &t_nothing, args_tasm_dummy },
	{ CMD_CALL, unlink, args_tasm_dummy },
	{ CMD_RUN, &note_tasm, args_unzip_tasm },
	{ CMD_END }
};
struct command on_tasm[] = { { CMD_IF, &is_assembler, do_tasm }, { CMD_END } };
struct command do_thelp2[] = { { CMD_RUN, 0, args_tasm_thelp_com }, { CMD_END } };
struct command do_thelp[] = {
	{ CMD_CREATE, &t_nothing, args_tasm_dummy },
	{ CMD_CALL, unlink, args_tasm_dummy },
	{ CMD_RUN, &note_tasm, args_unzip_tasm },
	{ CMD_IF, &not_tasm_in_bin, do_thelp2 },
	{ CMD_END }
};
struct command on_thelp[] = { { CMD_IF, &is_assembler, do_thelp }, { CMD_END } };
struct command do_tprof[] = {
	{ CMD_CREATE, &t_nothing, args_tprof_dummy },
	{ CMD_CALL, unlink, args_tprof_dummy },
	{ CMD_RUN, &note_tprof, args_unzip_tprof },
	{ CMD_END }
};
struct command on_tprof[] = { { CMD_IF, &is_profiler, do_tprof }, { CMD_END } };
struct command do_tdexmpl[] = {
	{ CMD_CREATE, &t_nothing, args_tdexamples_dummy },
	{ CMD_CALL, unlink, args_tdexamples_dummy },
	{ CMD_RUN, &note_tdexamples, args_unzip_tdexamples },
	{ CMD_END }
};
struct command on_tdexmpl[] = { { CMD_IF, &is_td_examples, do_tdexmpl }, { CMD_END } };
struct command do_tdwexmpl[] = { { CMD_IF, &is_windows, do_tdexmpl }, { CMD_END } };
struct command on_tdwexmpl[] = { { CMD_IF, &is_td_examples, do_tdwexmpl }, { CMD_END } };
struct command do_manual_tasm_in_bin[] = {
	{ CMD_CREATE, &t_nothing, args_tasm_doc2 },
	{ CMD_CALL, unlink, args_tasm_doc2 },
	{ CMD_RUN, 0, args_unzip_asm_doc },
	{ CMD_END }
};
struct command do_manual[] = {
	{ CMD_IF, &is_tasm_in_bin, on_doc },
	{ CMD_IF, &not_tasm_in_bin, do_manual_tasm_in_bin },
	{ CMD_END }
};
struct command on_manual[] = { { CMD_IF, &is_assembler, do_manual }, { CMD_END } };
struct command on_wexample[] = { { CMD_IF, &is_windows, do_examples }, { CMD_END } };
struct command do_winclude[] = {
	{ CMD_CREATE, &t_nothing, args_include_dummy },
	{ CMD_CALL, unlink, args_include_dummy },
	{ CMD_RUN, &note_include, args_unzip_include },
	{ CMD_END }
};
struct command on_winclude[] = { { CMD_IF, &is_windows, do_winclude }, { CMD_END } };
struct command do_mmacros[] = {
	{ CMD_CREATE, &t_nothing, args_tasmexamples_dummy },
	{ CMD_CALL, unlink, args_tasmexamples_dummy },
	{ CMD_RUN, &note_tasmexamples, args_unzip_tasmexamples },
	{ CMD_END }
};
struct command on_mmacros[] = { { CMD_IF, &is_tasm_examples, do_mmacros }, { CMD_END } };
struct command do_tfexmpl[] = {
	{ CMD_CREATE, &t_nothing, args_tprofexamples_dummy },
	{ CMD_CALL, unlink, args_tprofexamples_dummy },
	{ CMD_RUN, &note_tprofexamples, args_unzip_tprofexamples },
	{ CMD_END }
};
struct command on_tfexmpl[] = { { CMD_IF, &is_tprof_examples, do_tfexmpl }, { CMD_END } };
struct command do_helptnt_debugger_td_in_bin[] = {
	{ CMD_CREATE, &t_nothing, args_td_doc2 },
	{ CMD_CALL, unlink, args_td_doc2 },
	{ CMD_RUN, 0, args_unzip_d_doc },
	{ CMD_END }
};
struct command do_helptnt_debugger[] = {
	{ CMD_IF, &is_td_in_bin, on_doc },
	{ CMD_IF, &not_td_in_bin, do_helptnt_debugger_td_in_bin },
	{ CMD_END }
};
struct command do_helptnt_profiler_tprof_in_b[] = {
	{ CMD_CREATE, &t_nothing, args_tprof_doc2 },
	{ CMD_CALL, unlink, args_tprof_doc2 },
	{ CMD_RUN, 0, args_unzip_prof_doc },
	{ CMD_END }
};
struct command do_helptnt_profiler[] = {
	{ CMD_IF, &is_tprof_in_bin, on_doc },
	{ CMD_IF, &not_tprof_in_bin, do_helptnt_profiler_tprof_in_b },
	{ CMD_END }
};
struct command on_helptnt[] = {
	{ CMD_IF, &is_debugger, do_helptnt_debugger },
	{ CMD_IF, &is_assembler, do_manual },
	{ CMD_IF, &is_profiler, do_helptnt_profiler },
	{ CMD_END }
};
struct command on_ide[] = { { CMD_IF, &is_ide, unzip_to_bin }, { CMD_END } };
struct command on_tdw[] = { { CMD_IF, &is_windows, on_tdutil }, { CMD_END } };
struct command do_cmdline_ca1[] = { { CMD_COPYPART, 0, args_copy_bin_cmdline_zip }, { CMD_END } };
struct command on_cmdline_ca1[] = { { CMD_IF, &is_cmdline, do_cmdline_ca1 }, { CMD_END } };
struct command do_wbin_ca1[] = { { CMD_COPYPART, 0, args_copy_bin_wbin_zip }, { CMD_END } };
struct command on_wbin_ca1[] = { { CMD_IF, &is_windows, do_wbin_ca1 }, { CMD_END } };
struct command do_help_ca1[] = { { CMD_COPYPART, 0, args_copy_bin_help_zip }, { CMD_END } };
struct command on_help_ca1[] = { { CMD_IF, &not_windows, do_help_ca1 }, { CMD_END } };
struct command do_whelp_ca1[] = { { CMD_COPYPART, 0, args_copy_bin_whelp_zip }, { CMD_END } };
struct command on_whelp_ca1[] = { { CMD_IF, &is_windows, do_whelp_ca1 }, { CMD_END } };
struct command do_bc_ca1[] = { { CMD_COPYPART, 0, args_copy_bin_bc_zip }, { CMD_END } };
struct command on_bc_ca1[] = { { CMD_IF, &is_ide, do_bc_ca1 }, { CMD_END } };
struct command do_td_ca1[] = { { CMD_COPYPART, 0, args_copy_td_td_zip }, { CMD_END } };
struct command on_td_ca1[] = { { CMD_IF, &is_debugger, do_td_ca1 }, { CMD_END } };
struct command finish_bin_whelp[] = {
	{ CMD_RUN, &note_whelpzip, args_unzip_bin_whelp },
	{ CMD_CALL, unlink, args_bin_whelp_zip },
	{ CMD_COPY, 0, args_bin_tchelpw },
	{ CMD_CALL, unlink, args_bin_tchelpw },
	{ CMD_END }
};
struct command finish_bin_cmdline[] = {
	{ CMD_RUN, &note_cmdlinezip, args_unzip_bin_cmdline },
	{ CMD_CREATE, 0, args_bin_tlink_cfg },
	{ CMD_CREATE, 0, args_bin_turboc_cfg },
	{ CMD_CALL, unlink, args_bin_cmdline_zip },
	{ CMD_END }
};
struct command finish_bin_wbin[] = {
	{ CMD_RUN, &note_wbinzip, args_unzip_bin_wbin },
	{ CMD_CALL, unlink, args_bin_wbin_zip },
	{ CMD_END }
};
struct command finish_bin_help[] = {
	{ CMD_RUN, &note_helpzip, args_unzip_bin_help },
	{ CMD_CALL, unlink, args_bin_help_zip },
	{ CMD_END }
};
struct command finish_bin_bc[] = {
	{ CMD_RUN, &note_bczip, args_unzip_bin_bc },
	{ CMD_CALL, unlink, args_bin_bc_zip },
	{ CMD_END }
};
struct command finish_td_td[] = {
	{ CMD_RUN, &note_tdzip, args_unzip_td_td },
	{ CMD_CALL, unlink, args_td_td_zip },
	{ CMD_END }
};
struct command finish_bin_bc_exe[] = {
	{ CMD_CALL, patchcfg, args_bin_bc_exe },
	{ CMD_CALL, patchcfg, args_bin_bcx_ovy },
	{ CMD_END }
};
struct command on_after[] = {
	{ CMD_IF, &is_windows, finish_bin_whelp },
	{ CMD_IF, &is_cmdline, finish_bin_cmdline },
	{ CMD_IF, &is_windows, finish_bin_wbin },
	{ CMD_IF, &not_windows, finish_bin_help },
	{ CMD_IF, &is_ide, finish_bin_bc },
	{ CMD_IF, &is_debugger, finish_td_td },
	{ CMD_IF, &is_ide, finish_bin_bc_exe },
	{ CMD_MESSAGE, 0, &t_done },
	{ CMD_MESSAGE, 0, &t_microsoft },
	{ CMD_RUN, 0, args_main_readmecom },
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
	{ "DISK10  .DSK", do_nothing },
	{ "DISK11  .DSK", do_nothing },
	{ "DISK12  .DSK", do_nothing },
	{ "DISK13  .DSK", do_nothing },
	{ "DISK14  .DSK", do_nothing },
	{ "DISK15  .DSK", do_nothing },
	{ "DISK16  .DSK", do_nothing },
	{ "DISK17  .DSK", do_nothing },
	{ "DISK18  .DSK", do_nothing },
	{ "DISK19  .DSK", do_nothing },
	{ "DISK20  .DSK", do_nothing },
	{ "DISK21  .DSK", do_nothing },
	{ "DISK22  .DSK", do_nothing },
	{ "INCLUDE .ZIP", on_include },
	{ "SLIB    .ZIP", on_slib },
	{ "MLIB    .ZIP", on_mlib },
	{ "CLIB    .ZIP", on_clib },
	{ "LLIB    .ZIP", on_llib },
	{ "HLIB    .ZIP", on_hlib },
	{ "XLIB    .ZIP", unzip_to_lib },
	{ "WINLIB  .ZIP", on_winlib },
	{ "BCC     .ZIP", on_bcc },
	{ "BIN     .ZIP", on_bin },
	{ "BGI     .ZIP", on_bgi },
	{ "CLASSSRC.ZIP", on_classsrc },
	{ "CLASSINC.ZIP", on_classinc },
	{ "CLASSLIB.ZIP", on_classlib },
	{ "CLASSEXM.ZIP", on_classexm },
	{ "EXAMPLES.ZIP", on_examples },
	{ "TCALC   .ZIP", on_tcalc },
	{ "STARTUP .ZIP", on_startup },
	{ "DOC     .ZIP", on_doc },
	{ "README  .COM", on_readmecom },
	{ "README  .   ", on_readmecom },
	{ "FILELIST.DOC", on_readmecom },
	{ "TDUTIL  .ZIP", on_tdutil },
	{ "TDH386  .SYS", on_tdh386_sys },
	{ "TASM    .ZIP", on_tasm },
	{ "THELP   .ZIP", on_thelp },
	{ "TPROF   .ZIP", on_tprof },
	{ "TDEXMPL .ZIP", on_tdexmpl },
	{ "TDWEXMPL.ZIP", on_tdwexmpl },
	{ "MANUAL  .ZIP", on_manual },
	{ "WEXAMPLE.ZIP", on_wexample },
	{ "WINCLUDE.ZIP", on_winclude },
	{ "MMACROS .ZIP", on_mmacros },
	{ "CHAPXMPL.ZIP", on_mmacros },
	{ "TAEXMPL1.ZIP", on_mmacros },
	{ "TAEXMPL2.ZIP", on_mmacros },
	{ "TFEXMPL .ZIP", on_tfexmpl },
	{ "HELPTNT .ZIP", on_helptnt },
	{ "MANTNT  .ZIP", on_helptnt },
	{ "IDE     .ZIP", on_ide },
	{ "TDW     .ZIP", on_tdw },
	{ "CMDLINE .CA1", on_cmdline_ca1 },
	{ "CMDLINE .CA2", on_cmdline_ca1 },
	{ "WBIN    .CA1", on_wbin_ca1 },
	{ "WBIN    .CA2", on_wbin_ca1 },
	{ "HELP    .CA1", on_help_ca1 },
	{ "HELP    .CA2", on_help_ca1 },
	{ "WHELP   .CA1", on_whelp_ca1 },
	{ "WHELP   .CA2", on_whelp_ca1 },
	{ "WHELP   .CA3", on_whelp_ca1 },
	{ "BC      .CA1", on_bc_ca1 },
	{ "BC      .CA2", on_bc_ca1 },
	{ "BC      .CA3", on_bc_ca1 },
	{ "TD      .CA1", on_td_ca1 },
	{ "TD      .CA2", on_td_ca1 },
	{ "AFTER", on_after },
	{ 0 }
};

struct rules installation[] = { { 0, 0, 0, files }, { 2 } };
