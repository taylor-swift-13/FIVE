#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include "pid.h"
#ifndef __CPROVER
#error Explicit __CPROVER required for this verification harness
#endif
extern unsigned char nondet_uchar(void);
extern uint32_t nondet_u32(void);
void __CPROVER_assert(_Bool, const char*);
typedef struct { uint64_t left; PidObject pid; uint64_t right; } Packet;
_Static_assert(sizeof(Packet)==112 && offsetof(Packet,pid)==8,"packet layout");
int main(void) {
 Packet packet; unsigned char before[112];
 unsigned char *bytes=(unsigned char*)&packet;
 for (unsigned i=0;i<112;i++) bytes[i]=nondet_uchar();
 memcpy(before,bytes,112);
 uint32_t actual_bits=nondet_u32(); float actual;
 memcpy(&actual,&actual_bits,4);
 pidReset(&packet.pid,actual);
 uint32_t changed[4]; memcpy(changed,&packet.pid.error,16);
 __CPROVER_assert(changed[0]==0 && changed[1]==actual_bits && changed[2]==0 && changed[3]==0,"reset four exact field words");
 for (unsigned i=0;i<112;i++) if (!(12<=i && i<28))
  __CPROVER_assert(bytes[i]==before[i],"reset byte frame");
 for (unsigned i=92;i<100;i++)
  __CPROVER_assert(bytes[i]==before[i],"filter delay bytes preserved");
 return 0;
}
