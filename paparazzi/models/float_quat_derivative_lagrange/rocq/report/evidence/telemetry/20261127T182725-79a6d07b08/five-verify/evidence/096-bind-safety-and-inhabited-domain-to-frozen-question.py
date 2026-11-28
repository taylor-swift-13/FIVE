
from pathlib import Path
d=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/no_error/attempts/001')
s=Path('paparazzi/models/float_quat_integrate_fi/rocq/no_error/attempts/001/Proof.v').read_text().replace('FiveQuatIntegrate','FiveQuatLagrange').replace('Memory Rates Body','QuatMemory Rates Body')
a=s.index('Theorem no_error:');b=s.index('Print Assumptions no_error.')
s=s[:a]+r"""Theorem no_error:Spec.NoError.
Proof.
 intros args m[o[r[q[EQ[O[R Q]]]]]].
 destruct(valid_memory o m O)as[ob[op[OEQ OM]]].
 destruct(rates_memory r m R)as[rb[rp[REQ RM]]].
 destruct(valid_memory q m Q)as[qb[qp[QEQ QM]]].
 subst args o r q;apply(Total.total_no_error _ (fun _ _=>True)).
 exact(Body.entry_total m ob op rb rp qb qp OM RM QM).
Qed.
"""+s[b:]
s=s.replace('exists[q;q;Vsingle Float32.zero],m.\n exists q,q,Float32.zero;split;[reflexivity|];split;[exact Q|apply quaternion_as_rates;exact Q].','exists[q;q;q],m.\n exists q,q,q;split;[reflexivity|];split;[exact Q|];split;[apply quaternion_as_rates;exact Q|exact Q].')
(d/'Proof.v').write_text(s)
