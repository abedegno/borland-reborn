/* opts: -O -Z -zR* -zTDATA */
/* library: MATH */
/* The largest numbers and other special values, bit by bit. */

unsigned _huge_flt[2]   = { 0xFFFF, 0x7F7F };                           /* the largest float */
unsigned _huge_dble[4]  = { 0xFFFF, 0xFFFF, 0xFFFF, 0x7FEF };           /* the largest double, HUGE_VAL */
unsigned _huge_ldble[5] = { 0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF, 0x7FFE };   /* the largest long double */
unsigned _indefinite[2] = { 0, 0x7FC0 };                                /* a float that is not a number */
unsigned _tiny_ldble[5] = { 0, 0, 0, 0x8000, 0x0001 };                  /* the smallest normal long double */
