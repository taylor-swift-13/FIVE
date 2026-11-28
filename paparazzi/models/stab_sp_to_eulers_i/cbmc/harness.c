#include "../prepare/source/stab_sp_to_eulers_i.c"
#include <string.h>
extern int32_t nondet_i32(void);
int main(void) {
  int32_t x=nondet_i32(), y=nondet_i32();
  __CPROVER_assume(x>=-2858 && x<=2858);
  __CPROVER_assume(y>=-2858 && y<=2858);
  state.ned_to_body_orientation.status=(1u<<ORREP_EULER_I);
  state.ned_to_body_orientation.eulers_i.psi=0;
  struct StabilizationSetpoint input={0};
  input.type=STAB_SP_LTP; input.format=STAB_SP_INT;
  input.sp.ltp_i.vect.x=x; input.sp.ltp_i.vect.y=y; input.sp.ltp_i.heading=0;
  struct Int32Eulers output=stab_sp_to_eulers_i(&input);
  __CPROVER_assert(output.phi==((16383*y)>>14),"symbolic original roll formula");
  __CPROVER_assert(output.theta==(-(16383*x)>>14),"symbolic original pitch formula with negative floor");
  __CPROVER_assert(output.psi==0,"heading preserved");
  __CPROVER_assert(output.phi>=-2858 && output.phi<=2858,"roll code bounded");
  __CPROVER_assert(output.theta>=-2858 && output.theta<=2858,"pitch code bounded");
  __CPROVER_assert(state.ned_to_body_orientation.status==(1u<<ORREP_EULER_I) && state.ned_to_body_orientation.eulers_i.psi==0,"warm attitude cache preserved");
  __CPROVER_assert(pprz_itrig_sin(0)==0 && pprz_itrig_cos(0)==16383,"actual lookup endpoint bits");
  input.sp.ltp_i.vect.x=2858; input.sp.ltp_i.vect.y=2858;
  struct Int32Eulers actual=stab_sp_to_eulers_i(&input);
  __CPROVER_assert(actual.phi==2857 && actual.theta==-2858 && actual.psi==0,"reachable PID command conversion witness");
  uint32_t words[3];
  memcpy(words,&actual,sizeof(actual));
  __CPROVER_assert(words[0]==2857u && words[1]==4294964438u && words[2]==0u,"all12 returned Euler bytes via uint32 words");
  return 0;
}
