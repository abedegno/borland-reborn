void __emit__();
void f(int a) {
#if CASE == 0
    __emit__(0x90, 0x1234);
#elif CASE == 1
    __emit__(0x12345678L);
#elif CASE == 2
    __emit__((int)0x1234L);
#elif CASE == 3
    __emit__(a);
#elif CASE == 4
    __emit__();
#elif CASE == 5
    __emit__((char far *)0x12345678L);
#elif CASE == 6
    __emit__(0x5678L);
#endif
}
