
from pathlib import Path
c=Path('paparazzi/models/float_quat_comp_norm_shortest');old=Path('paparazzi/models/float_quat_normalize')
src=(old/'rocq/no_error/attempts/001/Proof.v').read_text()
memory=src[src.index('Lemma valid_memory:'):src.index('Theorem no_error:')]
memory=memory.replace('args','pointer').replace('Spec.ValidQuaternion','Spec.Quaternion').replace('pointer=[Vptr b p]','pointer=Vptr b p')
witness=src[src.index('Theorem domain_inhabited:'):src.index('Print Assumptions domain_inhabited.')]
witness=witness.replace('domain_inhabited:exists args m,Spec.ValidQuaternion args m','single_inhabited:exists pointer m,Spec.Quaternion pointer m').replace('exists [Vptr b Ptrofs.zero],m4.','exists(Vptr b Ptrofs.zero),m4.')
head=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Integers Floats AST Values Memory.
From FiveQuatCompNoError Require Import Spec.
From FiveQuatCompProof Require Import QuatMemory Entry.
From PprzTrigRelationSupport Require Import Total.
Import ListNotations. Local Open Scope Z_scope.
"""
proof=r"""Theorem no_error:Spec.NoError.
Proof.
 intros args m[out[left[right[EQ[OUT[LEFT RIGHT]]]]]].
 destruct(valid_memory out m OUT)as[bo[po[EO O]]].
 destruct(valid_memory left m LEFT)as[ba[pa[EA A]]].
 destruct(valid_memory right m RIGHT)as[bb[pb[EB B]]].
 subst args out left right.
 apply(Total.total_no_error _ (fun _ _=>True)).
 exact(Entry.entry_total m bo po ba pa bb pb O A B).
Qed.
Print Assumptions no_error.
"""
tail=r"""Theorem domain_inhabited:exists args m,Spec.ValidInputs args m.
Proof.
 destruct single_inhabited as[q[m Q]];exists[q;q;q],m.
 exists q,q,q;auto.
Qed.
Print Assumptions domain_inhabited.
"""
(c/'rocq/no_error/attempts/001/Proof.v').write_text(head+memory+proof+witness+tail)
p=c/'rocq/support/Closure.v';s=p.read_text()
names=['f_five_sqrtf','f_float_quat_norm','f_float_quat_normalize','f_float_quat_comp','f_float_quat_wrap_shortest','f_float_quat_comp_norm_shortest']
oldlist='[QS.f_five_sqrtf;QS.f_float_quat_norm;QS.f_float_quat_normalize]'
s=s.replace(oldlist,'['+';'.join('QS.'+n for n in names)+']')
start=s.index('Lemma compatible_call:');end=s.index('Local Opaque SourceClosure.valid_call.',start)
s=s[:start]+r"""Definition signatures:list(list type*type):=
 [([tfloat],tfloat);([qptr],tfloat);([qptr],tvoid);([qptr;qptr;qptr],tvoid)].
Lemma compatible_call:forall tyargs ret,
 In(tyargs,ret)signatures->
 SourceClosure.valid_call ge allowed budget(Tfunction tyargs ret cc_default)ret.
Proof.
 intros tyargs ret TYPES vf fd tas tyres cc FIND CLASS TYPE.
 cbn[classify_fun]in CLASS;inversion CLASS;subst tas tyres cc.
 assert(IN:ClosureTermination.allowed fd)by(eapply ClosureTermination.allowed_call;exact FIND).
 destruct IN as[id IN];unfold QS.global_definitions in IN.
 repeat destruct IN as[IN|IN];try contradiction;inversion IN;subst;
 destruct TYPES as[EQ|[EQ|[EQ|[EQ|BAD]]]];try contradiction;
 inversion EQ;subst;cbn[type_of_fundef]in TYPE;try discriminate TYPE.
 all: split;[cbn[allowed In];auto 10|exact I].
Qed.
"""+s[end:]
s=s.replace('as[EQ|[EQ|[EQ|BAD]]]','as[EQ|[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]]]')
s=s.replace('fn_body QS.f_five_sqrtf QS.f_float_quat_norm QS.f_float_quat_normalize','fn_body '+' '.join('QS.'+n for n in names))
s=s.replace('apply compatible_call;auto.','apply compatible_call;cbn[signatures In];auto 10.')
s=s.replace('unfold allowed;right;right;left;reflexivity','cbn[allowed In];auto 10')
s=s.replace('QE.entry args m=Callstate(Internal QS.f_float_quat_normalize)','QE.entry args m=Callstate(Internal QS.f_float_quat_comp_norm_shortest)')
p.write_text(s)
