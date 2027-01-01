/* macros: with and without parameters, # and ##, nested calls, over several lines */
#define ONE 1
#define ADD(a, b) ((a) + (b))
#define TEXT(x) #x
#define TEXT2(x) TEXT(x)
#define JOIN(a, b) a ## b
#define EMPTY
#define SELF SELF + 1
#define NOTHING() nothing
#define LONG_ONE(first, second) first \
        and second
int a = ADD(ONE, ADD(2, ONE));
char *b = TEXT(ONE "x\n" 'c'), *c = TEXT2(ONE), *d = TEXT( a   b );
int JOIN(na, me) = JOIN(1, 2);
SELF EMPTY NOTHING() NOTHING
LONG_ONE((1, 2), "a, b")
ADD(
    1,      /* a comment in a call */
    2)      // and after it
#undef ONE
ONE
__LINE__ __FILE__ __MSDOS__ __BORLANDC__ __STDC__ __cplusplus
#line 100 "other.c"
__LINE__ __FILE__
