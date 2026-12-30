/* target: ovr111_C53UNIT */
/* opts: -mm -G -O -Z -p -Y */
/* Role: options and initialisation: reads TURBOC.CFG (from the current or BCC.EXE
   directory) and command-line options, locates the default precompiled-header file. Entry
   points: READ_CONFIG_AND_ARGS. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: READ_CONFIG_AND_ARGS is called once from RMAIN13C, after @response files are
   expanded, and applies every option BCC will use, in this order:
   1. Finds the directory BCC.EXE was started from (DOS 3+ stores the program's full path
      after the environment strings) and sets PCH_FILE_NAME, the default precompiled
      header file TCDEF.SYM: in the current directory if it exists there, else in
      BCC.EXE's directory.
   2. Pre-scans the leading options: "+file" names another configuration file
      (CONFIG_FILE_PATH, TURBOC.CFG by default); -I and -L are applied now (pass 65535) so
      their directories come before those of the configuration file.
   3. Reads the configuration file (current directory, then BCC.EXE's directory; a file
      named with + must exist) into a pool segment and applies each word as an option
      (pass 1). READ_CONFIG_WORD hands out one word at a time; ';' starts a comment.
   4. Applies the leading command-line options again, all but -I/-L (pass 0), so they
      win over the file.
   5. Checks options that appear between file names: only -Yo, -Yo-, -v, -v-, -vi and
      -vi- are allowed there (RMAIN13C and RUN_LINKER handle them per file).
   APPLY_OPTION (OPTIONS.C) reads the pass number. A bad option is fatal (BAD_OPTION_EXIT),
   naming "command line" or "configuration file". At the end the warning switches are
   saved as the defaults each compile starts from (SAVE_WARNINGS_AS_DEFAULT). */
#include "CONFIG.H"
#include "MSG.H"

#define DOS_GET_VERSION 0x30
#define END_MARK 26         /* ^Z, put after the text of the configuration file */
#define SEEK_FROM_START 0
#define SEEK_FROM_END 2
/* READ_CONFIG_AND_ARGS: argc/argv: the expanded command line, argv[0] the program name.
   Returns the argv entry after the last argument (the vector's end); RMAIN13C ignores
   it. */
#ifdef TC101
char far * far pascal READ_CONFIG_AND_ARGS(int argc,char far * far *argv)
#else
char far * far pascal READ_CONFIG_AND_ARGS(register int argc,char far * far *argv)
#endif
{
    char far * far *cursor;
    char drive[MAXDRIVE+1];
#ifndef TC101
    int remaining;
#endif
    unsigned int size;
    int explicit_config;
    char far *environment;
#ifndef TC101
    char far *argument;
#endif
    char token[129];
    char directory[MAXDIR+1];
    char pathname[MAXPATH+1];
    register int handle;

#ifdef TC101
    register int remaining;
#endif
    RESET_WARNINGS_TO_DEFAULT();
#ifndef TC101         /* 1.01 looks for its directory further on, and has no TCDEF.SYM */
    environment=0;
    /* DOS function 30h (get version): AL is the major version (kept in remaining for
       the moment). From DOS 3 on, the
       environment block is followed by a word count and the program's full path; walk
       past the double 0 that ends the strings and skip 3 bytes (the 0 and the count). */
    remaining=DOS_CALL_AH(DOS_GET_VERSION,0,0)&255;
    if(remaining>=3) {
        environment=(char far *)((long)ENVIRONMENT_SEG<<16);
        while(*environment) {
            while(*++environment) ;
            ++environment;
        }
        environment+=3;
        FNSPLIT(environment,drive,directory,0,0);
    }
    /* TCDEF.SYM in the current directory, else in BCC.EXE's directory. */
    PCH_FILE_NAME=DEFAULT_PCH_NAME;
    if(!FILE_TEST(PCH_FILE_NAME) && environment) {
        FNMERGE(TOKEN_TEXT_BUFFER,drive,directory,DEFAULT_PCH_NAME,0);
        PCH_FILE_NAME=MALLOC(STRING_LENGTH(TOKEN_TEXT_BUFFER)+1);
        STRING_COPY(PCH_FILE_NAME,TOKEN_TEXT_BUFFER);
    }
#endif
    explicit_config=0;
    remaining=argc-1;
    cursor=argv+1;
    /* Pre-scan (step 2 of the overview). MALLOC(STRING_LENGTH(*cursor)) is exactly
       enough for the name after '+' plus its 0. */
    while(remaining>0 && (**cursor=='-' || **cursor=='+')) {
        if(**cursor=='+') {
            CONFIG_FILE_PATH=MALLOC(STRING_LENGTH(*cursor));
            STRING_COPY(CONFIG_FILE_PATH,*cursor+1);
            explicit_config=1;
        } else if(!APPLY_OPTION(*cursor+1,65535U)) {
            BAD_OPTION_EXIT(COMMAND_LINE_TEXT,*cursor);
        }
        ++cursor;
        --remaining;
    }
    handle=RTL_OPEN(CONFIG_FILE_PATH,0);
    if(handle<0) {
        if(explicit_config) {
            OPTION_ERROR_LIMIT=0;
            REPORT_ERROR(MSG_COULD_NOT_FIND_FILE,CONFIG_FILE_PATH);
            SHUTDOWN_HEAP_BANKS();
            EXIT(1);
#ifdef TC101
        } else {
            /* the program's directory, found as 2.0 does at the start of the function */
            remaining=DOS_CALL_AH(48,0,0)&255;
            if(remaining>=3) {
                environment=(char far *)((long)ENVIRONMENT_SEG<<16);
                while(*environment) {
                    while(*++environment) ;
                    ++environment;
                }
                environment+=3;
                FNSPLIT(environment,drive,directory,0,0);
                FNMERGE(pathname,drive,directory,CONFIG_FILE_PATH,0);
                handle=RTL_OPEN(pathname,0);
            }
        }
#else
        } else if(environment) {
            FNMERGE(pathname,drive,directory,CONFIG_FILE_PATH,0);
            handle=RTL_OPEN(pathname,0);
        }
#endif
    }
    /* Read the whole configuration file into a new pool segment (BCC_LINE_SEGMENT),
       put END_MARK after it and apply its words one by one. */
    if(handle>=0) {
        size=RTL_LSEEK(handle,0L,SEEK_FROM_END);
        RTL_LSEEK(handle,0L,SEEK_FROM_START);
        POOL_INIT(&BCC_LINE_SEGMENT,size+1);
        BCC_LINE_OFFSET=0;
        RTL_READ(handle,MK_FP(BCC_LINE_SEGMENT,0),size);
        RTL_CLOSE(handle);
        *(char far *)MK_FP(BCC_LINE_SEGMENT,BCC_LINE_OFFSET+size)=END_MARK;
        for(;;) {
            remaining=READ_CONFIG_WORD(token);
            if(remaining==-1) break;
            if(token[0]!='-' || !APPLY_OPTION(token+1,1))
                BAD_OPTION_EXIT(CONFIG_FILE_TEXT,token);
        }
        FREE_HANDLE_BLOCK(&BCC_LINE_SEGMENT);
    }
    --argc;
    ++argv;
    while(argc>0 && (**argv=='-' || **argv=='+')) {
        if(**argv=='-' && !APPLY_OPTION(*argv+1,0))
            BAD_OPTION_EXIT(COMMAND_LINE_TEXT,*argv);
        ++argv;
        --argc;
    }
    while(argc>0) {
        if(**argv=='-') {
#ifdef TC101
            if((*argv)[1]!='Y' || (*argv)[2]!='o' || ((*argv)[3]!='-' && (*argv)[3]!=0))
                BAD_OPTION_EXIT(COMMAND_LINE_TEXT,*argv);
            OPTION_OVERLAY_CODE=1;
#else
            argument=*argv+1;
            if(!STRING_COMPARE(argument,OPT_TEXT_YO) || !STRING_COMPARE(argument,OPT_TEXT_YO_OFF))
                OPTION_OVERLAY_CODE=1;
            else if(STRING_COMPARE(argument,OPT_TEXT_V) && STRING_COMPARE(argument,OPT_TEXT_V_OFF) &&
                    STRING_COMPARE(argument,OPT_TEXT_VI) && STRING_COMPARE(argument,OPT_TEXT_VI_OFF))
                BAD_OPTION_EXIT(COMMAND_LINE_TEXT,*argv);
#endif
        }
        ++argv;
        --argc;
    }
    /* COMPILER_MODE here holds -S (assembly output only), which also means no link.
       After this COMPILER_MODE is nonzero whenever assembly text is written: for -S and
       for -B (OPTION_COMPILE_VIA_ASM, compile through TASM). */
    SKIP_LINK|=COMPILER_MODE;
    COMPILER_MODE|=OPTION_COMPILE_VIA_ASM;
    SAVE_WARNINGS_AS_DEFAULT();
    return *argv;
}

/* READ_CONFIG_WORD: copies the next blank-separated word of the configuration text
   (BCC_LINE_SEGMENT at BCC_LINE_OFFSET) into out and returns 1; returns -1 at the end
   of the text. A word starting with ';' begins a comment to the end of the line. When
   END_MARK is read the offset is stepped back, so later calls see it again.
   _CTYPE[ch+1]&1 is the run-time library's isspace test. */
static int near pascal READ_CONFIG_WORD(char far *out)
{
    int ch;
    for(;;) {
        do {
            ch=((char far *)MK_FP(BCC_LINE_SEGMENT,0))[BCC_LINE_OFFSET++];
        } while((_CTYPE[ch+1]&1) || ch=='\r');
        if(ch==0 || ch==END_MARK) return -1;
        if(ch==';') {
            while(ch && ch!='\n' && ch!=END_MARK)
                ch=((char far *)MK_FP(BCC_LINE_SEGMENT,0))[BCC_LINE_OFFSET++];
            if(ch==END_MARK) --BCC_LINE_OFFSET;
        } else break;
    }
    do {
        *out++=ch;
        ch=((char far *)MK_FP(BCC_LINE_SEGMENT,0))[BCC_LINE_OFFSET++];
    } while(!(_CTYPE[ch+1]&1) && ch && ch!='\r' && ch!=END_MARK);
    if(ch==END_MARK) --BCC_LINE_OFFSET;
    *out=0;
    return 1;
}

/* FILE_TEST: returns 1 when path names an existing file. */
#ifndef TC101
static int near pascal FILE_TEST(char far *path)
{
    struct ffblk info;
    return FINDFIRST(path,&info,0)==0;
}
#endif

/* BAD_OPTION_EXIT: reports "Incorrect <where> option: <option>" (where = "command line" or
   "configuration file") and exits with status 1. */
static void near pascal BAD_OPTION_EXIT(char far *where,char far *option)
{
    OPTION_ERROR_LIMIT=0;
    REPORT_ERROR(MSG_INCORRECT_OPTION,where,option);
    SHUTDOWN_HEAP_BANKS();
    EXIT(1);
}
