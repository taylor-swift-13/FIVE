#include <float.h>
#include <stdint.h>
#include "quat_types.h"
#define CHECK(name,cond) typedef char name[(cond)?1:-1]
CHECK(five_float_size,sizeof(float)==4);
CHECK(five_pointer_size,sizeof(void*)==8);
CHECK(five_u32_size,sizeof(uint32_t)==4);
CHECK(five_u64_size,sizeof(uint64_t)==8);
CHECK(five_quat_size,sizeof(struct FloatQuat)==16);
CHECK(five_binary32,FLT_RADIX==2 && FLT_MANT_DIG==24 && FLT_MIN_EXP==-125 && FLT_EVAL_METHOD==0 && FLT_ROUNDS==1);
