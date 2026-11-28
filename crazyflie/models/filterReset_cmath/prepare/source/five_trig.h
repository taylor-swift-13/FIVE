/* FIVE source-level binary32 Horner binding, GPL-3.0-only.
 * Actual selected C implementation, not platform libm.
 * No global transcendental accuracy claim. Frozen arguments are pure.
 */
#ifndef FIVE_TRIG_BINDING_H
#define FIVE_TRIG_BINDING_H
#define FIVE_SQ(x) ((x)*(x))
#define FIVE_TANF(x) ((x) + ((x)*FIVE_SQ(x))*(0x1.5555560000000p-2f + FIVE_SQ(x)*(0x1.1111120000000p-3f + FIVE_SQ(x)*(0x1.ba1ba20000000p-5f + FIVE_SQ(x)*0x1.664f480000000p-6f))))
#define FIVE_COSF(x) (1.0f + FIVE_SQ(x)*(-0x1.0000000000000p-1f + FIVE_SQ(x)*(0x1.5555560000000p-5f + FIVE_SQ(x)*(-0x1.6c16c20000000p-10f + FIVE_SQ(x)*(0x1.a01a020000000p-16f + FIVE_SQ(x)*-0x1.27e4fc0000000p-22f)))))
#define tanf(x) FIVE_TANF(x)
#define cosf(x) FIVE_COSF(x)
#endif
