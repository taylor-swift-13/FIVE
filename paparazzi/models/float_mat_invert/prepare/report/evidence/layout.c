#include <stdio.h>
#include <float.h>
int main(void){printf("int=%zu float=%zu pointer=%zu radix=%d mantissa=%d\n",sizeof(int),sizeof(float),sizeof(void*),FLT_RADIX,FLT_MANT_DIG);return !(sizeof(int)==4 && sizeof(float)==4 && sizeof(void*)==8 && FLT_RADIX==2 && FLT_MANT_DIG==24);}
