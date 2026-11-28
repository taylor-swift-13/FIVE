#include "source/quat_types.h"
#include <stddef.h>
_Static_assert(sizeof(void*)==8,"LP64");
_Static_assert(sizeof(float)==4,"binary32");
_Static_assert(sizeof(struct FloatQuat)==16,"quat");
_Static_assert(sizeof(struct FloatRates)==12,"rates");
_Static_assert(_Alignof(struct FloatQuat)==4,"quat align");
_Static_assert(_Alignof(struct FloatRates)==4,"rates align");
_Static_assert(offsetof(struct FloatQuat,qz)==12,"qz");
_Static_assert(offsetof(struct FloatRates,p)==0,"p");
_Static_assert(offsetof(struct FloatRates,q)==4,"q");
_Static_assert(offsetof(struct FloatRates,r)==8,"r");
