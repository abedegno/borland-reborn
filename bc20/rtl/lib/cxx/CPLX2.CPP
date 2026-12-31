/* opts: -O -Z -k- */
/* CPLX2: complex numbers: division, functions, and streams. */
#include <complex.h>

static const complex zero(0, 0);

/* match: 3.0 has the number first */
#ifdef BC30
#define MULTIPLY(z, number) number * z
#else
#define MULTIPLY(z, number) z * number
#endif

/* match: long double, or the far data models add in another order */
inline long double square(double x) { return x * x; }

/* z1 / z2 is z1 * conj(z2) / norm(z2) */
complex& cdecl complex::operator/=(complex& z)
{
    long double divisor = norm(z);
    *this *= conj(z);
    re = re / divisor;
    im = im / divisor;
    return *this;
}

complex cdecl operator/(complex& z1, complex& z2)
{
    return z1 * conj(z2) / norm(z2);
}

complex cdecl operator/(double x, complex& z)
{
    return MULTIPLY(conj(z), x) / norm(z);
}

/* the arc cosine: -i * log(z + i * sqrt(1 - z * z)) */
complex cdecl acos(complex& z)
{
    complex under(1.0 - square(z.re) + square(z.im), -2.0 * z.re * z.im);
    double angle = arg(under) / 2.0;            /* its root, in polar coordinates */
    double size = sqrt(abs(under));
    complex sum(z.re - size * sin(angle), z.im + size * cos(angle));
    return complex(arg(sum), -log(abs(sum)));
}

/* the angle, from -pi to pi; 0 for 0 */
double cdecl arg(complex& z)
{
    return z == zero ? 0.0 : atan2(z.im, z.re);
}

/* the arc sine: -i * log(i * z + sqrt(1 - z * z)) */
complex cdecl asin(complex& z)
{
    complex under(1.0 - square(z.re) + square(z.im), -2.0 * z.re * z.im);
    double angle = arg(under) / 2.0;
    double size = sqrt(abs(under));
    complex sum(-z.im + size * cos(angle), z.re + size * sin(angle));
    return complex(arg(sum), -log(abs(sum)));
}

/* the arc tangent: -i / 2 * log((1 + i * z) / (1 - i * z)) */
complex cdecl atan(complex& z)
{
    double above = z.im + 1.0;
    double re2 = square(z.re);
    double divisor = above * above + re2;
    complex quotient(((1.0 - z.im) * above - re2) / divisor, 2.0 * z.re / divisor);
    return complex(arg(quotient) / 2.0, -log(abs(quotient)) / 2.0);
}

complex cdecl cos(complex& z)
{
    long double e = exp(z.im);
    long double inverse = 1.0 / e;
    return complex(cos(z.re) * (inverse + e) / 2.0, sin(z.re) * (inverse - e) / 2.0);
}

complex cdecl cosh(complex& z)
{
    long double e = exp(z.re);
    long double inverse = 1.0 / e;
    return complex(cos(z.im) * (e + inverse) / 2.0, sin(z.im) * (e - inverse) / 2.0);
}

complex cdecl exp(complex& z)
{
    return polar(exp(z.re), z.im);
}

complex cdecl log(complex& z)
{
    return complex(log(abs(z)), arg(z));
}

complex cdecl log10(complex& z)
{
    return log(z) * M_LOG10E;
}

/* 0 to a positive power is 0; the logarithm would fail */
complex cdecl pow(complex& base, double expon)
{
    if (base == zero && expon > 0.0)
        return zero;
    return polar(pow(abs(base), expon), arg(base) * expon);
}

complex cdecl pow(double base, complex& expon)
{
    if (base == 0.0 && real(expon) > 0.0)
        return zero;
    double ln = log(fabs(base));
    if (base > 0.0)
        return exp(expon * ln);
    return exp(expon * complex(ln, M_PI));
}

complex cdecl pow(complex& base, complex& expon)
{
    if (base == zero && real(expon) > 0.0)
        return zero;
    return exp(expon * log(base));
}

complex cdecl sin(complex& z)
{
    long double e = exp(z.im);
    long double inverse = 1.0 / e;
    return complex(sin(z.re) * (inverse + e) / 2.0, cos(z.re) * -0.5 * (inverse - e));
}

complex cdecl sinh(complex& z)
{
    long double e = exp(z.re);
    long double inverse = 1.0 / e;
    return complex(cos(z.im) * (e - inverse) / 2.0, sin(z.im) * (e + inverse) / 2.0);
}

complex cdecl sqrt(complex& z)
{
    return polar(sqrt(abs(z)), arg(z) / 2.0);
}

/* sin(z) / cos(z), worked out so that only the divisor needs no complex numbers */
complex cdecl tan(complex& z)
{
    double s = sin(z.re);
    double c = cos(z.re);
    long double e = exp(z.im);
    long double inverse = 1.0 / e;
    double difference = inverse - e;
    double sum = inverse + e;
    return complex(MULTIPLY(s, 4.0) * c, -difference * sum) / (square(c * sum) + square(s * difference));
}

complex cdecl tanh(complex& z)
{
    double s = sin(z.im);
    double c = cos(z.im);
    long double e = exp(z.re);
    long double inverse = 1.0 / e;
    double difference = e - inverse;
    double sum = e + inverse;
    return complex(difference * sum, MULTIPLY(s, 4.0) * c) / (square(c * sum) + square(s * difference));
}

/* writes a number as (re, im) */
ostream& cdecl operator<<(ostream& s, complex& z)
{
    return s << "(" << real(z) << ", " << imag(z) << ")";
}

/* reads re, (re) or (re, im) */
istream& cdecl operator>>(istream& s, complex& z)
{
    double re = 0, im = 0;
    char c = 0;

    s >> c;
    if (c == '(') {
        s >> re >> c;
        if (c == ',')
            s >> im >> c;
        if (c != ')')
            s.clear(ios::badbit | s.rdstate());
    } else {
        s.putback(c);
        s >> re;
    }
    if (s)
        z = complex(re, im);
    return s;
}
