#include "../../prepare/source/get_transport_delay.c"
extern unsigned char nondet_uchar(void);
extern float nondet_float(void);
int main(void) {
 struct TransportDelay td;
 td.delay_samples=nondet_uchar(); td.write_index=nondet_uchar();
 __CPROVER_assume(td.delay_samples<=20);
 __CPROVER_assume(td.write_index<20);
 for(int i=0; i<20; ++i) td.buffer[i]=nondet_float();
 __CPROVER_assume(td.delay_samples < 20 || td.write_index != 0);
 (void)get_transport_delay(&td);
 return 0;
}
