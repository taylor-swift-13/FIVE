#include <stdint.h>
#include <string.h>
#include "../prepare/source/variance_f.c"
static float samples[65536];
int main(void) {
 float result=variance_f(samples,65536u);
 uint32_t u;memcpy(&u,&result,4);
 __CPROVER_assert((u&0x7f800000u)!=0x7f800000u,"zero variance result is finite");
 __CPROVER_assert((u&0x7fffffffu)==0u,"all-zero samples have zero variance");
 return 0;
}
