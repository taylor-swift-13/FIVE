#include "../../prepare/source/get_transport_delay.c"
extern unsigned char nondet_uchar(void);
extern float nondet_float(void);
int main(void) {
 struct TransportDelay td;
 td.delay_samples=nondet_uchar(); td.write_index=nondet_uchar();
 __CPROVER_assume(td.delay_samples<=20);
 __CPROVER_assume(td.write_index<20);
 for(int i=0; i<20; ++i) td.buffer[i]=nondet_float();
 uint8_t read_index = (td.write_index + TRANSPORT_DELAY_BUFFER_SIZE - td.delay_samples - 1) % TRANSPORT_DELAY_BUFFER_SIZE;
 __CPROVER_assert((read_index < 20) == (td.delay_samples < 20 || td.write_index != 0), "exact necessary and sufficient array index bound on admitted ring domain");
 return 0;
}
