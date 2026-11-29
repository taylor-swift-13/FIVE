#include <stddef.h>
#include "../../source/quat_types.h"
_Static_assert(sizeof(void*)==8,"ptr");
_Static_assert(sizeof(float)==4 && sizeof(double)==8,"float");
_Static_assert(sizeof(struct FloatQuat)==16 && _Alignof(struct FloatQuat)==4,"quat");
_Static_assert(sizeof(struct FloatRMat)==36 && _Alignof(struct FloatRMat)==4,"rmat");
_Static_assert(offsetof(struct FloatRMat,m)==0,"m");
