from pathlib import Path
import json,hashlib,itertools
root=Path.cwd();c=root/'paparazzi/models/float_mat_invert';d=c/'cbmc';d.mkdir()
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
for row in json.loads((c/'prepare/handoff.json').read_text())['outputs']:assert sha(c/row['path'])==row['sha256']
harness=r'''#include <stdint.h>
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
'''
(d/'harness.c').write_text(harness)
replay=r'''#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <fenv.h>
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
  (void)argv;
  if(argc==1) return witness(0,1,1,0,1)==1 ? 0 : 2;
  int total=0,bad=0,frame_bad=0;
  for(int a=-1;a<=1;a++)for(int b=-1;b<=1;b++)
    for(int c=-1;c<=1;c++)for(int d=-1;d<=1;d++)if(a*d-b*c!=0) {
      int r=witness(a,b,c,d,0);total++;bad+=r==1;frame_bad+=r==2;
    }
  printf("{\"nonsingular_inputs\":%d,\"numerical_failures\":%d,\"frame_failures\":%d}\n",total,bad,frame_bad);
  return frame_bad!=0 || total!=48 || bad!=12;
}
'''
(d/'replay.c').write_text(replay)
domain=[x for x in itertools.product(range(-1,2),repeat=4)if x[0]*x[3]-x[1]*x[2]!=0]
request={'entry':'float_mat_invert','harness':'cbmc/harness.c','source_sha256':sha(c/'prepare/source/float_mat_invert.c'),'harness_sha256':sha(d/'harness.c'),'method':'traditional symbolic execution and bounded model checking; original functions and loops, no contract replacement','target':json.loads((c/'prepare/source/bindings.json').read_text())['target'],'input_domain':{'n':2,'entries':[-1,0,1],'determinant':'nonzero exact int determinant','nonsingular_input_count':len(domain),'memory':'Distinct valid initialized input/output row arrays; 4 float cells each. Input bytes and four guard words must remain unchanged.'},'properties':['memory/pointer/bounds','integer arithmetic/shift safety','floating-point division by zero','NaN generation','all inverse entries finite','four output bit patterns match exact dyadic inverse, with signed zeros explicitly equivalent','16 input bytes and four canaries unchanged','all loop unwinding assertions'],'unwind':17,'unwind_reason':'The longest harness loop checks 16 input bytes; original inverse loops have at most 4 iterations for n=2.','cbmc_recheck':{'mode':'none'},'source_changes':False}
(d/'request.json').write_text(json.dumps(request,indent=2)+'\n')
print(json.dumps({'domain_count':len(domain),'source_unchanged':True,'source_sha256':request['source_sha256'],'harness_sha256':request['harness_sha256']}))
