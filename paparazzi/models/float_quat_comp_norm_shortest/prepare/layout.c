#include "source/quat_types.h"
#include <stddef.h>
_Static_assert(sizeof(void*)==8,"LP64");
_Static_assert(sizeof(struct FloatQuat)==16,"quat size");
_Static_assert(_Alignof(struct FloatQuat)==4,"quat alignment");
_Static_assert(offsetof(struct FloatQuat,qi)==0,"qi");
_Static_assert(offsetof(struct FloatQuat,qx)==4,"qx");
_Static_assert(offsetof(struct FloatQuat,qy)==8,"qy");
_Static_assert(offsetof(struct FloatQuat,qz)==12,"qz");
