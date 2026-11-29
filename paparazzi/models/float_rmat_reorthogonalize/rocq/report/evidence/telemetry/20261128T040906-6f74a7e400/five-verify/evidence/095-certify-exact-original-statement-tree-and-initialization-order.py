
from pathlib import Path
import re
d=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support')
src=(d.parent.parent/'align/model/Source.v').read_text();part=src.split('Definition f_float_rmat_reorthogonalize :=')[1].split('fn_body :=')[1].split('|}.')[0]
tok=re.findall(r'\(|\)|[^\s()]+',part);pos=0
def parse():
 global pos
 a=tok[pos];pos+=1
 if a!='(':return a
 out=[]
 while tok[pos]!=')':out.append(parse())
 pos+=1;return out
tree=parse()
def valint(x):
 if x[0]=='Eval':return int(x[1][1][1])
 if x[0]=='Ebinop':
  a,b=valint(x[2]),valint(x[3])
  return a+b if x[1]=='Oadd'else a*b
 raise ValueError(x)
def key(lhs):
 if lhs[0]=='Evar':return(lhs[1],0)
 assert lhs[0]=='Efield'and lhs[1][0]=='Evalof'and lhs[1][1][0]=='Evar',lhs
 return(lhs[1][1][1],{'_x':0,'_y':1,'_z':2}[lhs[2]])
def kstr(k):return '(QS.'+k[0]+','+str(k[1])+'%nat)'
def rstr(r):return '['+';'.join(kstr(k)for k in r)+']'
actions=[]
def plan(t,r):
 if t[0]=='Sskip':return r,'apply pl_skip.\n'
 if t[0]=='Ssequence':
  mid,a=plan(t[1],r);out,b=plan(t[2],mid)
  return out,'eapply pl_seq with(mid:='+rstr(mid)+').\n{\n'+a+'}\n{\n'+b+'}\n'
 assert t[0]=='Sdo' and t[1][0]=='Eassign',t
 lhs,rhs=t[1][1:3];ty=rhs[-1]
 if rhs[0]=='Ecall':
  assert rhs[1][1][1]=='_renorm_factor' and lhs==['Evar','_s','tfloat']
  actions.append('call');return[('_s',0)]+r,'apply pl_call;solve_formula.\n'
 if lhs[0]=='Ederef':
  i=valint(lhs[1][3]);actions.append('matrix'+str(i))
  return r,'eapply pl_matrix with(i:='+str(i)+'%nat)(ty:='+ty+');[lia|solve_rhs].\n'
 k=key(lhs);actions.append(str(k))
 return[k]+r,'eapply pl_local with(k:='+kstr(k)+')(ty:='+ty+');[vm_compute;auto 30|solve_rhs].\n'
def program(t,r):
 if t[0]=='Sreturn':
  assert t[1][0]=='Some';a=t[1][1];assert a[0]=='Evalof'
  k=key(a[1]);return 'apply pr_return with(k:='+kstr(k)+');[vm_compute;auto 30|cbn;auto 60].\n'
 assert t[0]=='Ssequence',t
 mid,a=plan(t[1],r);b=program(t[2],mid)
 return 'eapply pr_seq with(mid:='+rstr(mid)+').\n{\n'+a+'}\n{\n'+b+'}\n'
proof=program(tree,[])
s=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveRmatReorthProof Require Import Memory Matrix Locals Cells State Init Expressions Calls Plans.
Import ListNotations. Local Open Scope nat_scope.
Module QS:=FiveRmatReorth.Source.
Module QE:=FiveRmatReorth.Execution.
Ltac solve_formula :=
 repeat first[
"""
keys=[('__err',0),('_s',0)]+[(n,i)for n in ['_r0','_r1','_r0_t','_r1_t','_r2_t']for i in range(3)]
s+=' |\n'.join(' solve[apply form_key with(k:='+kstr(k)+');[vm_compute;auto 30|cbn;auto 60]]'for k in keys)+' |\n'
s+=' |\n'.join(' solve[apply form_matrix with(i:='+str(i)+'%nat);lia]'for i in range(9))+' |\n'
s+=r""" eapply form_bin;[cbn;tauto| |]].
Ltac solve_rhs:=first[apply rhs_float;solve_formula|apply rhs_negative_scale;solve_formula].
Lemma source_program:Program[](fn_body QS.f_float_rmat_reorthogonalize).
Proof.
 cbn[fn_body QS.f_float_rmat_reorthogonalize].
"""+proof+r"""Qed.
Theorem entry_total:forall original mb mp,
 MMemory original mb mp->
 (forall i,(i<9)->Mem.valid_access original Mfloat32 mb(offset mp i)Writable)->
 Total.total QE.ge(fun _ _=>True)(QE.entry[Vptr mb mp]original).
Proof.
 intros original mb mp MM WRITE.
 destruct(initialize original mb mp MM WRITE)as[e[ma[m[bp[AL[BIND L]]]]]].
 unfold QE.entry;eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - eapply program_total;[exact source_program|exact L].
Qed.
Print Assumptions entry_total.
"""
(d/'Body.v').write_text(s)
print('EXACT_ACTIONS',len(actions),actions)
