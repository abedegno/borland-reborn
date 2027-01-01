// C++: the same words, and the operators that only it has
#ifdef __cplusplus
class A : public virtual B { A(); ~A(); int operator->*(int); };
template <class T> T f(T t) { return t; }
int A::*p = &A::x, B::*q; a.*p; b->*q; new delete this friend inline
#endif
#include "INNER.H"
#include "INNER.H"
