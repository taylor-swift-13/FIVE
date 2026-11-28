/* Explicit binary32 specialization of exact musl v1.2.5 macros.
 * Every caller has float type. Generic sizeof dispatch and non-float branches
 * are removed; float operations and bit-pattern behavior are unchanged.
 */
#ifndef FIVE_MATH_H
#define FIVE_MATH_H
static __inline unsigned __FLOAT_BITS(float __f)
{
	union {float __f; unsigned __i;} __u;
	__u.__f = __f;
	return __u.__i;
}
#define isnan(x) ((__FLOAT_BITS(x) & 0x7fffffff) > 0x7f800000)
#define isfinite(x) ((__FLOAT_BITS(x) & 0x7fffffff) < 0x7f800000)
#define signbit(x) ((int)(__FLOAT_BITS(x)>>31))
float fminf(float,float);
float fmaxf(float,float);
#endif
