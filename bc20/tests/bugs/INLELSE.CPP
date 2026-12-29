#ifdef STRAY
inline int f(int a) { else return a; }
#else
inline int f(int a) { return a; }
#endif
int g(int x) { return f(x); }
