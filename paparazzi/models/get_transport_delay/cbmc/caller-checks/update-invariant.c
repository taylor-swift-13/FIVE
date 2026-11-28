#include "../../prepare/caller-source/transport_delay.h"
extern unsigned char nondet_uchar(void);
extern float nondet_float(void);
int main(void) {
 struct TransportDelay td;
 td.delay_samples=nondet_uchar(); td.write_index=nondet_uchar();
 __CPROVER_assume(td.delay_samples<=20);
 __CPROVER_assume(td.write_index<20);
 for(int i=0; i<20; ++i) td.buffer[i]=nondet_float();
 uint8_t old_delay=td.delay_samples, old_write=td.write_index;
 (void)update_transport_delay(&td,nondet_float());
 __CPROVER_assert(td.delay_samples == old_delay, "update preserves delay");
 __CPROVER_assert(td.write_index == (old_write+1)%20, "update preserves exact circular index");
 __CPROVER_assert(td.write_index < 20, "update preserves ring index range");
 return 0;
}
