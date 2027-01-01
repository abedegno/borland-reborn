/* cc: TC201 */
/* opts: -mm -G -O -Z -p */
/* RBSRCH.C: bsearch() of the library, for the words of asm statements (ASMSTMT.C) */
void far * far pascal RTL_BSEARCH(void far *key,void far *base,int count,
    unsigned int width,int (far pascal *compare)(void far *key,void far *element))
{
    char far *low;
    char far *probe;
    int result;
    register int remaining;
    register int half;
    remaining=count;
    low=base;
    while(remaining>0) {
        half=remaining>>1;
        probe=low+half*width;
        if((result=compare(key,probe))==0) return probe;
        /* Key below the probe: keep the elements before it.  Otherwise
           keep the elements after it. */
        if(result<0) remaining=half;
        else {
            low=probe+width;
            remaining=remaining-half-1;
        }
    }
    return 0;
}
