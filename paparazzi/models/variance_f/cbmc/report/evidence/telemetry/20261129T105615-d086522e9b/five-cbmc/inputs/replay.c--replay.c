#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <fenv.h>
#include "../prepare/source/variance_f.c"
static struct {uint32_t before;float data[65537];uint32_t after;} input;
static unsigned char snapshot[sizeof(input.data)];
int main(void) {
 const uint32_t sizes[]={0,1,65535,65536,65537};
 memset(&input,0,sizeof input);input.before=0x12345678u;input.after=0xabcdef01u;
 memcpy(snapshot,input.data,sizeof input.data);
 for(unsigned j=0;j<sizeof sizes/sizeof sizes[0];j++) {
  uint32_t n=sizes[j];feclearexcept(FE_ALL_EXCEPT);
  float result=variance_f(input.data,n);
  int invalid=!!fetestexcept(FE_INVALID);
  uint32_t u;memcpy(&u,&result,4);
  int isnan=(u&0x7f800000u)==0x7f800000u && (u&0x007fffffu)!=0;
  int frame=memcmp(snapshot,input.data,sizeof input.data)==0 &&
   input.before==0x12345678u && input.after==0xabcdef01u;
  printf("{\"n\":%u,\"wrapped_n_squared\":%u,\"result_bits\":\"%08x\",\"is_nan\":%s,\"FE_INVALID\":%d,\"input_frame_unchanged\":%s}\n",
    n,(uint32_t)(n*n),u,isnan?"true":"false",invalid,frame?"true":"false");
  if(!frame || isnan!=(n==65536u) || (n!=65536u && (u&0x7fffffffu)!=0))return 2;
 }
 return 0;
}
