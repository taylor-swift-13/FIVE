#include "../../prepare/caller-source/transport_delay.h"
extern unsigned char nondet_uchar(void);
extern float nondet_float(void);
int main(void) {
 struct TransportDelay td;
 init_transport_delay(&td, 20, nondet_float());
 for(int i=0; i<20; ++i) (void)update_transport_delay(&td, nondet_float());
 __CPROVER_assert(td.delay_samples == 20, "update preserves configured delay");
 __CPROVER_assert(td.write_index == 0, "twenty updates return index to zero");
 (void)get_transport_delay(&td);
 return 0;
}
