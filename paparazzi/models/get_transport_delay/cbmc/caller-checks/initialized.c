#include "../../prepare/caller-source/transport_delay.h"
extern unsigned char nondet_uchar(void);
extern float nondet_float(void);
int main(void) {
 struct TransportDelay td;
 uint8_t requested_delay = nondet_uchar();
 init_transport_delay(&td, requested_delay, nondet_float());
 __CPROVER_assert(td.delay_samples == (requested_delay > 20 ? 20 : requested_delay), "initializer clamp is exact");
 __CPROVER_assert(td.write_index == 0, "initializer write index zero");
 (void)get_transport_delay(&td);
 return 0;
}
