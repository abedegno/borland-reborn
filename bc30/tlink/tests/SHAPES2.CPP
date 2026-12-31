// SHAPES2.CPP: the same types in a second module; compiled with register variables that change places
#include "shapes.h"

Box::Box(int w, int h) : Shape(w), Named("box"), wide(w), high(h)
{
    member = &Box::wide;
    method = &Box::area;
    corner[0].x = corner[0].y = 0;
    corner[1].x = w;
    corner[1].y = h;
}
Box::~Box() {}
long Box::area() const { return (long) wide * high; }

int show(Handler h, unsigned char huge *p, unsigned long far *q)
{
    Point point;
    point.x = p[0];
    point.y = (int) *q;
    return h(point, 2.5);
}

int work(int from, int to)
{
    int sum = 0, i, j;
    for (i = from; i < to; i++) sum += i;
    for (j = to; j > from; j--) sum ^= j;
    { register int k = sum; while (k > 3) k >>= 1; sum += k; }
    return sum;
}
