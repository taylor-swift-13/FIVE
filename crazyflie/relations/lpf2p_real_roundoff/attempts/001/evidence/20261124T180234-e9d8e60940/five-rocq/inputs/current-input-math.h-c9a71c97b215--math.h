/* Concrete binary32 specialization of musl v1.2.5 classification.
 * __FLOAT_BITS and the used isfinite float branch are retained verbatim.
 * See MUSL-COPYRIGHT; no external libm implementation is assumed. */
#ifndef FIVE_LPF2P_MATH_H
#define FIVE_LPF2P_MATH_H
static __inline unsigned __FLOAT_BITS(float __f)
{
	union {float __f; unsigned __i;} __u;
	__u.__f = __f;
	return __u.__i;
}
#define isfinite(x) ((__FLOAT_BITS(x) & 0x7fffffff) < 0x7f800000)
#endif
