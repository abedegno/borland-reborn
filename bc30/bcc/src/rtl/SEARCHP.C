/* cc: TC15 */
/* opts: -ml -p */
/* SEARCHP.C: searchpath() of the library: looks for a file here and in the directories of PATH.
   The result is in a buffer that the next call overwrites, or 0 */
/* bug: when PATH does not end with a semicolon, the loop looks one character behind it */
extern int cdecl _chmod(char far *path,int func,...);   /* RCHMOD */
extern char far * far pascal RTL_GETENV(char far *name);   /* getenv */
extern void far pascal RTL_MEMMOVE(void far *,void far *,unsigned int);   /* memmove */
extern unsigned int far pascal STRING_LENGTH(char far *);
extern char far * far pascal STRING_APPEND(char far *,char far *);
extern char far * far pascal STRING_COPY(char far *,char far *);

static char SEARCH_BUFFER[128];

char far * far pascal RTL_SEARCHPATH(char far *file)
{
    char far *p;
    char far *path;
    if(_chmod(file,0)==-1) {
        path=RTL_GETENV("PATH");
        if(!path) return 0;
        do {
            /* Copy the next directory of PATH (up to ';' or the end) into
               the buffer and step path past it. */
            for(p=path;*p && *p!=';';p++) ;
            RTL_MEMMOVE(SEARCH_BUFFER,path,p-path);
            SEARCH_BUFFER[p-path]=0;
            path=p+1;
            /* Append "\" unless the directory already ends in a separator,
               then the file name, and test whether that file exists. */
            p=SEARCH_BUFFER+STRING_LENGTH(SEARCH_BUFFER)-1;
            if(SEARCH_BUFFER<p && *p!=':' && *p!='/' && *p!='\\')
                STRING_APPEND(SEARCH_BUFFER,"\\");
            STRING_APPEND(SEARCH_BUFFER,file);
            if(_chmod(SEARCH_BUFFER,0)!=-1) return SEARCH_BUFFER;
        } while(*path);
        return 0;
    } else
        STRING_COPY(SEARCH_BUFFER,file);
    return SEARCH_BUFFER;
}
