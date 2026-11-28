#include <stddef.h>
#include "pid.h"
_Static_assert(sizeof(PidObject)==96,"pid96");
_Static_assert(offsetof(PidObject,error)==4,"error4");
_Static_assert(offsetof(PidObject,prevMeasured)==8,"prev8");
_Static_assert(offsetof(PidObject,integ)==12,"integ12");
_Static_assert(offsetof(PidObject,deriv)==16,"deriv16");
_Static_assert(offsetof(PidObject,dFilter)==64,"filter64");
_Static_assert(offsetof(PidObject,dFilter.delay_element_1)==84,"delay84");
_Static_assert(offsetof(PidObject,dFilter.delay_element_2)==88,"delay88");
_Static_assert(offsetof(PidObject,enableDFilter)==92,"flag92");
