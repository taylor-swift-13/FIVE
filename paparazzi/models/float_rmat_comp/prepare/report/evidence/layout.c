#include <stddef.h>
#include "../../source/matrix_types.h"
_Static_assert(sizeof(void*)==8,"ptr");
_Static_assert(sizeof(float)==4 && sizeof(double)==8,"float");
_Static_assert(sizeof(struct FloatRMat)==36 && _Alignof(struct FloatRMat)==4,"matrix");
_Static_assert(offsetof(struct FloatRMat,m)==0,"m");
