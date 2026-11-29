from pathlib import Path
import re
d=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/rocq/support')
p=d/'MainExpr.v';s=p.read_text().replace('apply(local_param_distinct _ _ _ _ _ _ _ (ml_locals _ _ _ _ _ L)(vec_local _ ID));[rewrite TY;exact LOOK|exact LP|reflexivity].','eapply local_param_distinct with(id:=id)(ip:=ip)(b:=b)(bp:=b);[exact(ml_locals _ _ _ _ _ L)|apply vec_local;exact ID|rewrite TY;exact LOOK|exact LP|reflexivity].')
p.write_text(s)
src=(d.parents[1]/'align/model/Source.v').read_text()
part=src.split('Definition f_float_quat_tilt_twist :=')[1].split('fn_body :=')[1].split('|}.')[0]
ts=re.findall(r'\(|\)|[^\s()]+',part)
def parse(i):
 if ts[i]!='(':return ts[i],i+1
 out=[];i+=1
 while ts[i]!=')':
  a,i=parse(i);out.append(a)
 return out,i+1
tree,j=parse(0);assert j==len(ts)
acts=[]
def skeleton(t):
 if t=='Sskip':return 'Sskip'
 assert isinstance(t,list),t
 if t[0]=='Sdo':
  n=len(acts);acts.append(t[1]);return '(Sdo(act'+str(n)+'))'
 assert t[0]=='Ssequence',t[0]
 return '(Ssequence '+skeleton(t[1])+' '+skeleton(t[2])+')'
shape=skeleton(tree)
print('main atomic actions:',len(acts),'shape',shape)
head='''From Stdlib Require Import List ZArith.
From compcert Require Import AST Values Ctypes Csyntax Csyntaxdefs.
From FiveTiltTwist Require Import Source.
Import ListNotations.
Module QS:=FiveTiltTwist.Source.
Fixpoint statements(s:statement):list expr:=match s with Sdo a=>[a]|Ssequence a b=>statements a++statements b|_=>[]end.
Definition acts:=Eval cbv[statements QS.f_float_quat_tilt_twist fn_body app]in statements(fn_body QS.f_float_quat_tilt_twist).
'''
for i in range(len(acts)):head+='Definition act'+str(i)+':=Eval cbv[acts nth]in nth '+str(i)+' acts(Eval Vundef tvoid).\n'
head+='Lemma body_shape:fn_body QS.f_float_quat_tilt_twist='+shape+'.\nProof. reflexivity. Qed.\n'
(d/'MainShape.v').write_text(head)
