#include "../prepare/source/float_quat_normalize.c"
extern float nondet_float(void);
int main(void) {
  struct { uint32_t before; struct FloatQuat q; uint32_t after; } guarded;
  guarded.before = 0x13579bdfU;
  guarded.after = 0x2468ace0U;
  guarded.q.qi = nondet_float();
  guarded.q.qx = nondet_float();
  guarded.q.qy = nondet_float();
  guarded.q.qz = nondet_float();
  float_quat_normalize(&guarded.q);
  __CPROVER_assert(guarded.before == 0x13579bdfU, "caller prefix frame is preserved");
  __CPROVER_assert(guarded.after == 0x2468ace0U, "caller suffix frame is preserved");
  return 0;
}
