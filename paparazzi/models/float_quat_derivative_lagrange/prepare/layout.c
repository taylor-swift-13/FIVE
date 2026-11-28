#include "source/quat_types.h"
#include <stddef.h>
_Static_assert(sizeof(void*)==8,"LP64");
_Static_assert(sizeof(float)==4 && sizeof(double)==8,"IEEE sizes");
_Static_assert(sizeof(struct FloatQuat)==16 && _Alignof(struct FloatQuat)==4,"quat");
_Static_assert(sizeof(struct FloatRates)==12 && _Alignof(struct FloatRates)==4,"rates");
_Static_assert(offsetof(struct FloatQuat,qz)==12,"qz");
_Static_assert(offsetof(struct FloatRates,r)==8,"r");
