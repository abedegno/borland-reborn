// SHAPES1.CPP: classes, templates and local types
#include <stdio.h>
#include "shapes.h"

int Shape::count = 0;
Shape::Shape(int n) : next(0), colour(n > 3 ? BLUE : GREEN) { value.l = n; count++; name[0] = 0; }
Shape::~Shape() { count--; }
int Shape::operator==(const Shape &other) const { return area() == other.area(); }
void Named::show(int n) { printf("%s %d\n", text, n); }
void Named::show(const char *t) { printf("%s %s\n", text, t); }

static int handler(Point near &p, double d)
{
    struct Local { int a; long b; } local;
    enum { SMALL = 1, LARGE } size = LARGE;
    local.a = p.x * size;
    local.b = (long) d;
    { int inner = local.a + 1; local.b += inner; }
    return (int) (local.a + local.b);
}

int main()
{
    Box a(2, 3), b(3, 2);
    List<int> numbers;
    List<Shape *> shapes;
    unsigned char bytes[3];
    unsigned long total = 7;
    numbers.add(5);
    shapes.add(&a);
    a.show(a == b);
    a.show("text");
    bytes[0] = 1;
    printf("%d %d %d\n", show(handler, bytes, &total), work(1, 9), Shape::count);
    return 0;
}
