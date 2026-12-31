/* SHAPES.H: types of many kinds, for two modules that both have debug information on them */
enum Colour { RED, GREEN = 5, BLUE };
union Value { int i; long l; float f; char far *text; };
struct Point { int x, y; unsigned flag : 3; unsigned rest : 5; };
typedef int (*Handler)(Point near &, double);

class Shape {
public:
    Shape(int n);
    virtual ~Shape();
    virtual long area() const = 0;
    static int count;
    int operator==(const Shape &other) const;
    Shape *next;
protected:
    char name[12];
    Colour colour;
    Value value;
};

class Named { public: Named(const char *t) : text(t) {} const char *text; void show(int); void show(const char *); };

class Box : public Shape, virtual public Named {
public:
    Box(int w, int h);
    ~Box();
    long area() const;
    int Box::*member;
    long (Box::*method)() const;
    int wide, high;
private:
    Point corner[2];
};

template <class T> class List {
public:
    List() : used(0) {}
    void add(T item);
    T items[4];
    int used;
};
template <class T> void List<T>::add(T item) { if (used < 4) items[used++] = item; }

extern int show(Handler h, unsigned char huge *p, unsigned long far *q);
extern int work(int from, int to);
