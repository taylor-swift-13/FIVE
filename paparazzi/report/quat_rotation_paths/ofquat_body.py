from pathlib import Path
D=Path('paparazzi/models/float_rmat_of_quat/rocq/support')
header='''From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Smallstep.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation CallfreeExecution.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveRmatOfQuat Require Import Source Execution.
From FiveRmatOfQuatCase Require Import Base Contract.
Import ListNotations.
Local Open Scope Z_scope.
'''
ids=['__a','__b','__c','__d','_a2_1','_ab','_ac','_ad','_bc','_bd','_cd']
vals=['scale qi','scale qx','scale qy','scale qz','Float32.sub(Float32.mul(scale qi)(scale qi))(Float32.of_int(Int.repr 1))','Float32.mul(scale qi)(scale qx)','Float32.mul(scale qi)(scale qy)','Float32.mul(scale qi)(scale qz)','Float32.mul(scale qx)(scale qy)','Float32.mul(scale qx)(scale qz)','Float32.mul(scale qy)(scale qz)']
idsS=';'.join('Source.'+x for x in ids)
s=header+'''Definition scale(x:float32):float32:=Float.to_single(Float.mul(Float.of_bits(Int64.repr 4609047870845172685))(Float.of_single x)).
Definition rho0(q out:block):PTree.t val:=PTree.set Source._q(Vptr q Ptrofs.zero)(PTree.set Source._rm(Vptr out Ptrofs.zero)(PTree.empty val)).
'''
for i,(id,val)in enumerate(zip(ids,vals)):
 s+=f'Definition rho{i+1}(q out:block)(qi qx qy qz:float32):PTree.t val:=PTree.set Source.{id}(Vsingle({val}))(rho{i} q out'+(' qi qx qy qz'if i else'')+').\n'
s+='''Definition locals_defined(e:env):Prop:=forall id,In id['''+idsS+''']->exists b,e!id=Some(b,tfloat).
Section BODY.
Variable e:env.
Variable q out:block.
Variable qi qx qy qz:float32.
Hypothesis SEP:env_separated e.
Hypothesis NL:Nonlocal e q out.
Hypothesis DEFS:locals_defined e.
Variable bq br:block.
Hypothesis LOOKQ:e!Source._q=Some(bq,qtype).
Hypothesis LOOKRM:e!Source._rm=Some(br,rmtype).
Theorem locals_body:forall m,
 Context e q out qi qx qy qz(rho0 q out)m->
 exists mf,stmt_eval Execution.ge e tvoid
 (fold_right(fun a s=>Ssequence(Sdo a)s)Sskip(firstn 11 acts))m=Some(Nnormal,mf) /\\
 Context e q out qi qx qy qz(rho11 q out qi qx qy qz)mf /\\ stores e out m mf.
Proof.
 intros m CT0.
'''
for id in ids:s+=f' destruct(DEFS Source.{id} ltac:(simpl;auto))as[b{id} L{id}].\n'
for i,(id,val)in enumerate(zip(ids,vals)):
 mi='m'if i==0 else f'm{i}'; rhoi=f'rho{i} q out'+(' qi qx qy qz'if i else''); c=f'CT{i}'
 if i<4:
  field=['_qi','_qx','_qy','_qz'][i];x=['qi','qx','qy','qz'][i]
  rhsval=f'Vfloat(Float.mul(Float.of_bits(Int64.repr 4609047870845172685))(Float.of_single {x}))'
  s+=f''' assert(PQ{i}:Mem.load Mptr {mi} bq 0=Some(Vptr q Ptrofs.zero)).
 {{ exact(context_repr _ _ _ _ _ _ _ _ _ {c} Source._q bq qtype(Vptr q Ptrofs.zero) LOOKQ eq_refl). }}
 assert(Q{i}:Mem.load Mfloat32 {mi} q {4*i}=Some(Vsingle {x}))by(exact({['lqi','lqx','lqy','lqz'][i]} _ _ _ _ _ _ _(context_inputs _ _ _ _ _ _ _ _ _ {c}))).
 assert(RV{i}:pure_rval Execution.ge e {mi}(rhs act{i})=Some({rhsval})).
 {{ change(match pure_rval Execution.ge e {mi}(Evalof(qfield Source.{field})tfloat)with Some w=>sem_binary_operation Execution.ge Omul(Vfloat(Float.of_bits(Int64.repr 4609047870845172685)))tdouble w tfloat {mi}|None=>None end=Some({rhsval})).
 rewrite(q_value e {mi} bq q Source.{field} {4*i} {x} LOOKQ PQ{i} ltac:(simpl;tauto) Q{i});reflexivity. }}
'''
 else:
  deps=[0]if i==4 else ({5:[0,1],6:[0,2],7:[0,3],8:[1,2],9:[1,3],10:[2,3]}[i])
  for j in deps:
   s+=f''' assert(V{i}_{j}:pure_rval Execution.ge e {mi}(scalar Source.{ids[j]})=Some(Vsingle({vals[j]}))).
 {{ unfold scalar;eapply local_float;[exact(context_repr _ _ _ _ _ _ _ _ _ {c})|exact L{ids[j]}|reflexivity]. }}
'''
  rhsval=f'Vsingle({val})'
  s+=f' assert(RV{i}:pure_rval Execution.ge e {mi}(rhs act{i})=Some({rhsval})).\n {{ '
  if i==4:s+=f'change(pure_rval Execution.ge e {mi}(Ebinop Osub(Ebinop Omul(scalar Source.__a)(scalar Source.__a)tfloat)(Eval(Vint(Int.repr 1))tint)tfloat)=Some({rhsval}));apply subtract_one;[reflexivity|];apply mul_value;try reflexivity;exact V{i}_0.'
  else:s+=f'change(pure_rval Execution.ge e {mi}(Ebinop Omul(scalar Source.{ids[deps[0]]})(scalar Source.{ids[deps[1]]})tfloat)=Some({rhsval}));apply mul_value;try reflexivity;assumption.'
  s+=' }\n'
 s+=f''' destruct(write_local e q out qi qx qy qz({rhoi}){mi} Source.{id} b{id}(rhs act{i})({rhsval})({val})SEP NL {c} L{id} RV{i} ltac:(reflexivity))as[m{i+1}[A{i}[CT{i+1} ST{i}]]].
'''
for i,val in enumerate(vals):
 mi='m'if i==0 else f'm{i}'
 s+=f' change(atomic_eval Execution.ge e {mi} act{i}=Some(Vsingle({val}),m{i+1}))in A{i}.\n'
s+=' exists m11;split.\n - change(stmt_eval Execution.ge e tvoid(fold_right(fun a s=>Ssequence(Sdo a)s)Sskip['+';'.join(f'act{i}'for i in range(11))+'])m=Some(Nnormal,m11)).\n cbn[fold_right stmt_eval];rewrite '+','.join(f'A{i}'for i in range(11))+';reflexivity.\n - split;[exact CT11|].\n'
for i in reversed(range(11)):
 s+=f' eapply stores_step;[|right;exists Source.{ids[i]},tfloat;exact L{ids[i]}|exact ST{i}].\n'
s+=' constructor.\nQed.\nEnd BODY.\nPrint Assumptions locals_body.\n'
(D/'Body.v').write_text(s)
