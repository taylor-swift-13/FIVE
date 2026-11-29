#include <stddef.h>
#include "../../source/quat_types.h"
_Static_assert(sizeof(void*)==8,"ptr");
_Static_assert(sizeof(float)==4 && sizeof(double)==8,"float");
_Static_assert(sizeof(struct FloatQuat)==16 && _Alignof(struct FloatQuat)==4,"quat");
_Static_assert(sizeof(struct FloatVect3)==12 && _Alignof(struct FloatVect3)==4,"vec");
