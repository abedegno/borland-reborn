// A program for tools/padtest.py: precompiled headers, classes, a template, inline assembler, long doubles, a switch, loops.
#include <windows.h>
#include <iostream.h>
#include <complex.h>

template <class T> class Stack {
    T *items; int count, room;
public:
    Stack(int n) : items(new T[n]), count(0), room(n) {}
    ~Stack() { delete [] items; }
    int push(const T &item) { return count < room ? (items[count++] = item, 1) : 0; }
    T pop() { return items[--count]; }
    int size() const { return count; }
};

class Shape {
public:
    virtual ~Shape() {}
    virtual long double area() const = 0;
};
class Square : virtual public Shape {
    double side;
public:
    Square(double s) : side(s) {}
    long double area() const { return (long double) side * side; }
};
class Circle : virtual public Shape {
    double radius;
public:
    Circle(double r) : radius(r) {}
    long double area() const { return 3.14159265358979323846L * radius * radius; }
};

static unsigned long table[10][4];

unsigned swap_bytes(unsigned value)
{
    asm {
        mov ax, value
        xchg al, ah
        mov value, ax
    }
    return value;
}

int kind(int c)
{
    switch (c) {
    case 'a': case 'b': case 'c': case 'd': return 1;
    case '0': case '1': case '2': return 2;
    case 1000: return 3;
    case -5: return 4;
    default: return c > 200 ? 5 : 0;
    }
}

int main(int argc, char **argv)
{
    Stack<Shape *> shapes(8);
    Stack<complex> numbers(4);
    shapes.push(new Square(argc));
    shapes.push(new Circle(2.5));
    numbers.push(complex(1, 2) * complex(3, 4));
    for (int i = 0; i < 10; i++)
        for (int k = 0; k < 4; k++)
            table[i][k] = (unsigned long) i * 10 + k * swap_bytes(i);
    while (shapes.size()) {
        Shape *shape = shapes.pop();
        cout << (double) shape->area() << ' ' << kind(argv[0][0]) << '\n';
        delete shape;
    }
    cout << numbers.pop() << table[3][2] << endl;
    return 0;
}
