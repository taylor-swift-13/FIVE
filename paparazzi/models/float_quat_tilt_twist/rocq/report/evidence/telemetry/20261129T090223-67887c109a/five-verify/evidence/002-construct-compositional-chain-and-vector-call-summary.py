
from pathlib import Path
root=Path.cwd();c=root/'paparazzi/models/float_quat_tilt_twist';ref=root/'paparazzi/models/float_quat_inv_comp_norm_shortest';d=c/'rocq/support';d.mkdir()
def adapt(s):return s.replace('FiveQuatInvComp','FiveTiltTwist').replace('paparazzi/models/float_quat_inv_comp_norm_shortest','paparazzi/models/float_quat_tilt_twist')
for p in(ref/'rocq/support').glob('*.v'):(d/p.name).write_text(adapt(p.read_text()))
for fn in ['build.py','checker.py']:(d/fn).write_text(adapt((ref/'rocq/support'/fn).read_text()))
# Turn the already proved inverse-composition entry into a caller-continuation summary.
p=d/'Entry.v';s=p.read_text();s=s.replace('Theorem entry_total:','Theorem chain_total:')
s=s.replace(' Total.total QE.ge(fun _ _=>True)(QE.entry[Vptr bo po;Vptr ba pa;Vptr bb pb]original).',r""" forall Q base,is_call_cont base->
 (forall mf,Except original bo mf->Total.total QE.ge Q(Returnstate Vundef base mf))->
 Total.total QE.ge Q(Callstate(Internal QS.f_float_quat_inv_comp_norm_shortest)[Vptr bo po;Vptr ba pa;Vptr bb pb]base original).""")
s=s.replace('intros original bo po ba pa bb pb O A B.','intros original bo po ba pa bb pb O A B Q base BASE END.')
s=s.replace('unfold QE.entry;eapply Control.internal_function_total','eapply Control.internal_function_total')
s=s.replace('intros mf CF;eapply finish_context;[exact CF|exact I|intros;constructor;exact I].','intros mf CF;eapply finish_context;[exact CF|exact BASE|exact END].')
s=s.replace('Print Assumptions entry_total.','Print Assumptions chain_total.')
p.write_text(s)
# General straight-line continuation lemma for the exact original vector-multiply body.
(d/'Straight.v').write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import AST Values Memory Events Ctypes Csyntax Csem Cexec Cstrategy.
From FiveGuidanceAllOrder Require Import AtomicDenotation CallfreeExecution.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveTiltTwistProof Require Import Atomic.
Inductive Straight:statement->Prop:=
| straight_skip:Straight Sskip
| straight_do:forall a,atomic_expr a=true->Straight(Sdo a)
| straight_seq:forall a b,Straight a->Straight b->Straight(Ssequence a b).
Lemma straight_normal:forall s,Straight s->forall ge e ret m out mf,
 stmt_eval ge e ret s m=Some(out,mf)->out=Nnormal.
Proof.
 intros s H;induction H;intros ge e ret m out mf EV;cbn[stmt_eval]in EV.
 - inversion EV;reflexivity.
 - destruct(atomic_eval ge e m a)as[[v mm]|];try discriminate;inversion EV;reflexivity.
 - destruct(stmt_eval ge e ret a m)as[[oo mm]|]eqn:A;try discriminate.
   rewrite(IHStraight1 _ _ _ _ _ _ A)in EV;eapply IHStraight2;eauto.
Qed.
Theorem straight_total:forall s,Straight s->forall ge Q f e k m mf,
 stmt_eval ge e(fn_return f)s m=Some(Nnormal,mf)->
 Total.total ge Q(State f Sskip k e mf)->
 Total.total ge Q(State f s k e m).
Proof.
 intros s H;induction H;intros ge Q f e k m mf EV END.
 - cbn[stmt_eval]in EV;inversion EV;subst;exact END.
 - cbn[stmt_eval]in EV;destruct(atomic_eval ge e m a)as[[v mm]|]eqn:A;try discriminate;inversion EV;subst.
   apply Control.do_total;eapply Atomic.atomic_do_prefix_total;eauto.
 - cbn[stmt_eval]in EV;destruct(stmt_eval ge e(fn_return f)a m)as[[oo mm]|]eqn:A;try discriminate.
   assert(oo=Nnormal)by(eapply straight_normal;eauto);subst oo.
   apply Control.sequence_total;eapply IHStraight1;[exact A|].
   apply Control.skip_sequence_total;eapply IHStraight2;[exact EV|exact END].
Qed.
""")
# Adapt the original vector-multiply exact denotation proof; no source/program substitution.
v=d/'vmult';v.mkdir()
r=root/'paparazzi/models/float_quat_vmult/rocq/support'
def vadapt(s):return s.replace('FiveQuatVmultCase','FiveTiltVmult').replace('FiveQuatVmult','FiveTiltTwist')
for fn in ['Contract.v','Body.v']:(v/fn).write_text(vadapt((r/fn).read_text()))
s=vadapt((r/'Call.v').read_text()).replace('Require Import Contract Body.','Require Import Contract Body.\nFrom FiveTiltTwistProof Require Import Straight.')
s=s.replace('exists mf,state_eval Execution.ge(Execution.entry(Args out q v)m)=Some(Vundef,mf) /\\',r"""exists mf,(forall Q base,is_call_cont base->
 Total.total Execution.ge Q(Returnstate Vundef base mf)->
 Total.total Execution.ge Q(Callstate(Internal Source.f_float_quat_vmult)(Args out q v)base m)) /\ """)
a=s.index(' - change((match Cexec.do_alloc_variables');b=s.index(' - split.\n + intros b z n',a)
s=s[:a]+r""" - intros Q base BASE END.
   eapply PprzTrigInitSupport.Control.internal_function_total with(e:=e)(m1:=ma)(m2:=md).
   + vm_compute;repeat constructor;simpl;intuition discriminate.
   + exact ALLOC.
   + exact(Cexec.sem_bind_parameters_complete Execution.ge PureDenotation.quiet_world e ma(fn_params Source.f_float_quat_vmult)(Args out q v)md BIND).
   + eapply Straight.straight_total.
     * cbn[fn_body Source.f_float_quat_vmult];repeat first[apply straight_seq|apply straight_do;reflexivity|apply straight_skip].
     * exact BODY.
     * eapply PprzTrigInitSupport.Control.skip_call_total;[exact BASE|exact FREE|exact END].
"""+s[b:]
(v/'Call.v').write_text(s)
# Current shared helper paths are resolved before any compilation.
for fn in ['build.py']:
 p=d/fn;s=p.read_text().replace("MAPPINGS={","MAPPINGS={\n'FiveTiltVmult':'paparazzi/models/float_quat_tilt_twist/rocq/support/vmult',\n'FiveLowpassSupport':'paparazzi/models/update_first_order_low_pass/rocq/support',")
 p.write_text(s)
print('Vector helper imports:',list((root/'paparazzi/models/update_first_order_low_pass/rocq/support').glob('*.v')))
