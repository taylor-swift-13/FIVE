#include <stdint.h>
#include <string.h>
#include <assert.h>
#include "../prepare/source/float_mat_invert.c"
extern int nondet_int(void);
struct Guarded { uint32_t before; float cell[2][2]; uint32_t after; };
static uint32_t bits(float x) { uint32_t u; memcpy(&u,&x,4); return u; }
int main(void) {
  int a=nondet_int(), b=nondet_int(), c=nondet_int(), d=nondet_int();
  __CPROVER_assume(-1<=a && a<=1 && -1<=b && b<=1 &&
                   -1<=c && c<=1 && -1<=d && d<=1);
  int det=a*d-b*c;
  __CPROVER_assume(det!=0);
  struct Guarded in, out;
  memset(&in,0,sizeof in); memset(&out,0,sizeof out);
  in.before=0x13579bdfu; in.after=0x2468ace0u;
  out.before=0x11223344u; out.after=0x55667788u;
  in.cell[0][0]=(float)a; in.cell[0][1]=(float)b;
  in.cell[1][0]=(float)c; in.cell[1][1]=(float)d;
  for(int i=0;i<2;i++) for(int j=0;j<2;j++) out.cell[i][j]=123.0f;
  unsigned char input_before[16]; memcpy(input_before,in.cell,16);
  /* det is +/-1 or +/-2; reference entries are exact dyadic binary32 values.
     Signed zero is explicitly equivalent for this numerical inverse property. */
  float expected[2][2]={{(float)d/(float)det, (float)(-b)/(float)det},
                         {(float)(-c)/(float)det, (float)a/(float)det}};
  float *ip[2]={in.cell[0],in.cell[1]};
  float *op[2]={out.cell[0],out.cell[1]};
  float_mat_invert(op,ip,2);
  __CPROVER_assert(in.before==0x13579bdfu,"input prefix canary");
  __CPROVER_assert(in.after==0x2468ace0u,"input suffix canary");
  __CPROVER_assert(out.before==0x11223344u,"output prefix canary");
  __CPROVER_assert(out.after==0x55667788u,"output suffix canary");
  for(int i=0;i<16;i++)
    __CPROVER_assert(((unsigned char*)in.cell)[i]==input_before[i],
                     "input bytes unchanged");
  for(int i=0;i<2;i++) for(int j=0;j<2;j++) {
    uint32_t got=bits(out.cell[i][j]), want=bits(expected[i][j]);
    __CPROVER_assert((got&0x7f800000u)!=0x7f800000u,
                     "inverse entry is finite");
    __CPROVER_assert(got==want ||
                     ((got&0x7fffffffu)==0 && (want&0x7fffffffu)==0),
                     "inverse matches exact dyadic reference modulo signed zero");
  }
  return 0;
}
