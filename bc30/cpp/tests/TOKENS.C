/* every kind of token, and numbers in every form */
int f(x, ...) { a += b -= c *= d /= e %= f &= g |= h ^= i <<= 2; j >>= 3; }
x = a < b > c <= d >= e == f != g && h || !i; y = a & b | c ^ ~d << 1 >> 2;
z = p->q . r [ 3 ] ? s++ : --t; { ; , }
0 1 32767 32768 65535 65536 2147483647 4294967295 0x7fff 0xFFFF 0x10000 0177 1L 2u 3UL
1.0 .5 3. 1e10 1.5e-3 2.5f 3.5L 1e300 1e-300 123456789.123456789
'a' '\n' 'ab' '\x41' '\101' '\'' "text \"quoted\" \x41" "one " "two"
interrupt near far huge pascal cdecl _ss _seg asm
