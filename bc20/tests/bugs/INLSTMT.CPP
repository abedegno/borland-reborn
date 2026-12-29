// An inline function whose body is one statement. CASE 1 and 2 begin with the name of a built-in type.
int h(int);
struct Foo { int v; Foo(int); };
#if CASE == 1
inline void f(int a) { int(h(a)); }
#elif CASE == 2
inline void f(int a) { long(h(a)); h(9); }
#elif CASE == 3
inline void f(int a) { (int)h(a); }
#elif CASE == 4
inline void f(int a) { Foo(a + 1); }
#else
inline void f(int a) { h(a); }
#endif
void use(void) { f(1); }
