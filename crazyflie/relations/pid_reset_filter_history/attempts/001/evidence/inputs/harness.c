#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include "pid.h"
extern float pidUpdate(PidObject*,const float,const bool);
typedef struct { uint64_t left; PidObject pid; uint64_t right; } Packet;
_Static_assert(sizeof(Packet)==112 && offsetof(Packet,pid)==8,"packet112");
#ifdef __CPROVER
void __CPROVER_assert(_Bool,const char*);
#define CHECK(c,m) __CPROVER_assert((c),(m))
#else
#include <stdio.h>
#include <fenv.h>
static unsigned failures;
#define CHECK(c,m) do { if (!(c)) { failures++; printf("FAIL %s\n",(m)); } } while(0)
#endif
int main(void) {
#ifndef __CPROVER
 if (fesetround(FE_TONEAREST)!=0 || fegetround()!=FE_TONEAREST) return 2;
#endif
 Packet a,b; memset(&a,0,sizeof a); memset(&b,0,sizeof b);
 a.left=b.left=UINT64_C(0x1122334455667788);
 a.right=b.right=UINT64_C(0x99aabbccddeeff00);
 a.pid.kd=b.pid.kd=1.0f; a.pid.dt=b.pid.dt=0x1p-7f;
 a.pid.iLimit=b.pid.iLimit=64.0f; a.pid.outputLimit=b.pid.outputLimit=256.0f;
 a.pid.enableDFilter=b.pid.enableDFilter=true;
 a.pid.dFilter.a1=b.pid.dFilter.a1=-0x1.e2p-1f;
 a.pid.dFilter.a2=b.pid.dFilter.a2=0x1.54p-2f;
 a.pid.dFilter.b0=b.pid.dFilter.b0=0x1.9p-4f;
 a.pid.dFilter.b1=b.pid.dFilter.b1=0x1.9p-3f;
 a.pid.dFilter.b2=b.pid.dFilter.b2=0x1.9p-4f;
 b.pid.dFilter.delay_element_1=1.0f;
 unsigned char beforeA[112],beforeB[112];
 memcpy(beforeA,&a,112); memcpy(beforeB,&b,112);
 pidReset(&a.pid,0.0f); pidReset(&b.pid,0.0f);
 unsigned char *ba=(unsigned char*)&a,*bb=(unsigned char*)&b;
 for (unsigned i=0;i<112;i++) CHECK(ba[i]==beforeA[i] && bb[i]==beforeB[i],"fixed reset exact packet bytes");
 uint32_t ha[2],hb[2]; memcpy(ha,&a.pid.dFilter.delay_element_1,8); memcpy(hb,&b.pid.dFilter.delay_element_1,8);
 CHECK(ha[0]==0 && ha[1]==0 && hb[0]==0x3f800000u && hb[1]==0,"reset keeps different filter history words");
 float oa=pidUpdate(&a.pid,0.0f,false); float ob=pidUpdate(&b.pid,0.0f,false);
 uint32_t ua,ub,wa[23],wb[23];
 memcpy(&ua,&oa,4); memcpy(&ub,&ob,4); memcpy(wa,&a.pid,92); memcpy(wb,&b.pid,92);
 CHECK(ua==0 && ub==0x3e931200u,"next output exact words");
 CHECK(wa[4]==0 && wa[11]==0 && wa[21]==0 && wa[22]==0 && wb[4]==0x3e931200u && wb[11]==0x3e931200u && wb[21]==0x3f710000u && wb[22]==0x3f800000u,"actual derivative and filter state words");
 for(unsigned i=0;i<112;i++) if(!((12<=i && i<28)||(44<=i && i<60)||(92<=i && i<100)))
  CHECK(ba[i]==beforeA[i] && bb[i]==beforeB[i],"update ten-field byte frame");
 CHECK(ua==ub,"reset erases filter-history effect on next output");
#ifndef __CPROVER
 printf("reset histories A=%08x,%08x B=%08x,%08x\n",ha[0],ha[1],hb[0],hb[1]);
 printf("output A=%08x B=%08x values=%.17g,%.17g\n",ua,ub,(double)oa,(double)ob);
 printf("new history A=%08x,%08x B=%08x,%08x deriv=%08x,%08x outD=%08x,%08x\n",wa[21],wa[22],wb[21],wb[22],wa[4],wb[4],wa[11],wb[11]);
 return failures==1?0:1;
#else
 return 0;
#endif
}
