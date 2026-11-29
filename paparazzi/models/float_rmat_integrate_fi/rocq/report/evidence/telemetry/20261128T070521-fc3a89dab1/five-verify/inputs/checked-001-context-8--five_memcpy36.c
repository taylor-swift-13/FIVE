/* FIVE selected fixed-size memcpy binding, authored for this case.
 * Scope: size==36, aligned nonoverlapping FloatRMat objects.
 * CompCert struct assignment is a By_copy of all 36 memval bytes.
 * Not a general libc memcpy implementation. */
static void *five_memcpy36(void *dst, const void *src, unsigned long size)
{
  (void)size;
  *(struct FloatRMat *)dst = *(const struct FloatRMat *)src;
  return dst;
}
