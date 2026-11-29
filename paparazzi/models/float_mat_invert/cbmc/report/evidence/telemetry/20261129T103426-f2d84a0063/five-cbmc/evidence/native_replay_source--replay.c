#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <fenv.h>
#include <stdlib.h>
#include "../prepare/source/float_mat_invert.c"
struct Guarded { uint32_t before; float cell[2][2]; uint32_t after; };
static uint32_t bits(float x) { uint32_t u; memcpy(&u,&x,4); return u; }
static int witness(int a,int b,int c,int d,int verbose) {
  struct Guarded in,out; memset(&in,0,sizeof in);memset(&out,0,sizeof out);
  in.before=0x13579bdfu;in.after=0x2468ace0u;
  out.before=0x11223344u;out.after=0x55667788u;
  in.cell[0][0]=(float)a;in.cell[0][1]=(float)b;
  in.cell[1][0]=(float)c;in.cell[1][1]=(float)d;
  for(int i=0;i<2;i++)for(int j=0;j<2;j++)out.cell[i][j]=123.0f;
  unsigned char before[16];memcpy(before,in.cell,16);
  int det=a*d-b*c;
  float expect[4]={(float)d/det,(float)(-b)/det,(float)(-c)/det,(float)a/det};
  float *ip[2]={in.cell[0],in.cell[1]},*op[2]={out.cell[0],out.cell[1]};
  feclearexcept(FE_ALL_EXCEPT);
  float_mat_invert(op,ip,2);
  int invalid=!!fetestexcept(FE_INVALID), divzero=!!fetestexcept(FE_DIVBYZERO);
  int finite=1,correct=1;
  for(int i=0;i<4;i++) {
    uint32_t got=bits(out.cell[i/2][i%2]), want=bits(expect[i]);
    finite &= (got&0x7f800000u)!=0x7f800000u;
    correct &= got==want || ((got&0x7fffffffu)==0 && (want&0x7fffffffu)==0);
  }
  int frame=memcmp(before,in.cell,16)==0 && in.before==0x13579bdfu &&
    in.after==0x2468ace0u && out.before==0x11223344u && out.after==0x55667788u;
  if(verbose) {
    printf("{\"input\":[[%d,%d],[%d,%d]],\"determinant\":%d,",a,b,c,d,det);
    printf("\"input_bits\":[\"%08x\",\"%08x\",\"%08x\",\"%08x\"],",
           bits(in.cell[0][0]),bits(in.cell[0][1]),bits(in.cell[1][0]),bits(in.cell[1][1]));
    printf("\"output_bits\":[\"%08x\",\"%08x\",\"%08x\",\"%08x\"],",
           bits(out.cell[0][0]),bits(out.cell[0][1]),bits(out.cell[1][0]),bits(out.cell[1][1]));
    printf("\"expected_bits\":[\"%08x\",\"%08x\",\"%08x\",\"%08x\"],",
           bits(expect[0]),bits(expect[1]),bits(expect[2]),bits(expect[3]));
    printf("\"finite\":%s,\"correct\":%s,\"frame_unchanged\":%s,\"FE_INVALID\":%d,\"FE_DIVBYZERO\":%d}\n",
           finite?"true":"false",correct?"true":"false",frame?"true":"false",invalid,divzero);
  }
  return frame ? (finite && correct ? 0 : 1) : 2;
}
int main(int argc,char **argv) {
  if(argc==5) {int a=atoi(argv[1]),b=atoi(argv[2]),c=atoi(argv[3]),d=atoi(argv[4]); if(a < -1 || a > 1 || b < -1 || b > 1 || c < -1 || c > 1 || d < -1 || d > 1 || a*d-b*c==0)return 3;return witness(a,b,c,d,1)==1 ? 0 : 2;}
  if(argc==1) return witness(0,1,1,0,1)==1 ? 0 : 2;
  int total=0,bad=0,frame_bad=0;
  for(int a=-1;a<=1;a++)for(int b=-1;b<=1;b++)
    for(int c=-1;c<=1;c++)for(int d=-1;d<=1;d++)if(a*d-b*c!=0) {
      int r=witness(a,b,c,d,0);total++;bad+=r==1;frame_bad+=r==2;
    }
  printf("{\"nonsingular_inputs\":%d,\"numerical_failures\":%d,\"frame_failures\":%d}\n",total,bad,frame_bad);
  return frame_bad!=0 || total!=48 || bad!=12;
}
