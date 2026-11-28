#include <stdbool.h>
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include <float.h>
#ifndef __CPROVER
#include <stdio.h>
#include <fenv.h>
#endif
extern bool float_mat_inv_2d(float inv_out[4],const float mat_in[4]);
struct Packet { uint32_t before; float a[4]; uint32_t after; };
_Static_assert(sizeof(float)==4 && FLT_RADIX==2 && FLT_MANT_DIG==24,"binary32");
_Static_assert(sizeof(struct Packet)==24 && offsetof(struct Packet,a)==4 && offsetof(struct Packet,after)==20,"packet layout");
#ifdef __CPROVER
#define CHECK(c,m) __CPROVER_assert((c),(m))
#else
static unsigned failures;
#define CHECK(c,m) do { if(!(c)) { ++failures; printf("failed expected predicate: %s\n",(m)); } } while(0)
#endif
int main(void) {
#ifndef __CPROVER
 if(fesetround(FE_TONEAREST)!=0 || fegetround()!=FE_TONEAREST) return 2;
#endif
 struct Packet src={0x11223344u,{2.0f,0.0f,0.0f,4.0f},0x55667788u};
 struct Packet dis={0x91a2b3c4u,{0.0f,0.0f,0.0f,0.0f},0xd5e6f708u};
 struct Packet alias={0x192a3b4cu,{2.0f,0.0f,0.0f,4.0f},0x5d6e7f80u};
 bool rd=float_mat_inv_2d(dis.a,src.a);
 bool ra=float_mat_inv_2d(alias.a,alias.a);
 uint32_t wd[4],wa[4],ws[4];
 memcpy(wd,dis.a,16); memcpy(wa,alias.a,16); memcpy(ws,src.a,16);
 CHECK(!rd && !ra,"both return false/success");
 CHECK(wd[0]==0x3f000000u && wd[1]==0x80000000u && wd[2]==0x80000000u && wd[3]==0x3e800000u,"disjoint exact four words");
 CHECK(wa[0]==0x3f000000u && wa[1]==0x80000000u && wa[2]==0x80000000u && wa[3]==0x3d800000u,"alias exact four words");
 CHECK(ws[0]==0x40000000u && ws[1]==0u && ws[2]==0u && ws[3]==0x40800000u,"disjoint source unchanged");
 CHECK(src.before==0x11223344u && src.after==0x55667788u && dis.before==0x91a2b3c4u && dis.after==0xd5e6f708u && alias.before==0x192a3b4cu && alias.after==0x5d6e7f80u,"all wrapper frame sentinels unchanged");
 CHECK(wd[0]==wa[0] && wd[1]==wa[1] && wd[2]==wa[2] && wd[3]==wa[3],"same-input in-place/disjoint complete bit equivalence");
#ifndef __CPROVER
 printf("input    %08x %08x %08x %08x\n",ws[0],ws[1],ws[2],ws[3]);
 printf("disjoint %08x %08x %08x %08x status=%u\n",wd[0],wd[1],wd[2],wd[3],(unsigned)rd);
 printf("alias    %08x %08x %08x %08x status=%u\n",wa[0],wa[1],wa[2],wa[3],(unsigned)ra);
 printf("expected equivalence failures=%u\n",failures);
 return failures==1 ? 0 : 3;
#else
 return 0;
#endif
}
