#include <stdint.h>
#include <stddef.h>
#ifndef MAX_N
#define MAX_N 256u
#endif
extern uint32_t nondet_u32(void);
extern int32_t nondet_i32(void);
extern int32_t *nondet_pointer(void);
extern int32_t mean_i(int32_t *array, uint32_t n_elements);
int main(void)
{
  int32_t array[MAX_N];
  uint32_t n = nondet_u32();
  __CPROVER_assume(n <= MAX_N);
  for (uint32_t k=0; k<n; ++k) {
    array[k] = nondet_i32();
    __CPROVER_assume(array[k] >= -32768 && array[k] <= 32768);
  }
  int32_t *p = n == 0 ? nondet_pointer() : array;
  int32_t result = mean_i(p,n);
  __CPROVER_assert(result >= -32768 && result <= 32768, "result signed range");
  if (n == 0) __CPROVER_assert(result == 0, "empty input returns zero without array access");
  return 0;
}
