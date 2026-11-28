exec(open('paparazzi/report/quat_rotation_paths/ofquat_body.py').read().split("s=header")[0])
# indices of values from Body generator
exec(open('paparazzi/report/quat_rotation_paths/ofquat_body.py').read().split("s=header")[0])
ids=['__a','__b','__c','__d','_a2_1','_ab','_ac','_ad','_bc','_bd','_cd']
vals=['scale qi','scale qx','scale qy','scale qz','Float32.sub(Float32.mul(scale qi)(scale qi))(Float32.of_int(Int.repr 1))','Float32.mul(scale qi)(scale qx)','Float32.mul(scale qi)(scale qy)','Float32.mul(scale qi)(scale qz)','Float32.mul(scale qx)(scale qy)','Float32.mul(scale qx)(scale qz)','Float32.mul(scale qy)(scale qz)']
nodes=[('add',4,('mul',1,1)),('add',8,7),('sub',9,6),('sub',8,7),('add',4,('mul',2,2)),('add',10,5),('add',9,6),('sub',10,5),('add',4,('mul',3,3))]
def value(n):return vals[n]if isinstance(n,int)else'Float32.'+n[0]+'('+value(n[1])+')('+value(n[2])+')'
def expr(n):return'(scalar Source.'+ids[n]+')'if isinstance(n,int)else'(Ebinop O'+n[0]+' '+expr(n[1])+' '+expr(n[2])+' tfloat)'
def proof(n,i):return'exact V'+str(i)+'_'+str(n)if isinstance(n,int)else'apply '+n[0]+'_value;[reflexivity|reflexivity|'+proof(n[1],i)+'|'+proof(n[2],i)+']'
s=header+'From FiveRmatOfQuatCase Require Import Body.\n'
s+='Definition matrix_values(qi qx qy qz:float32):list float32:= ['+';'.join(value(n)for n in nodes)+'].\n'
s+='Definition nine_stores(m:mem)(out:block)(values:list float32)(mf:mem):Prop:=exists '+' '.join('m'+str(i)for i in range(1,9))+',\n'
for i in range(9):
 mi='m'if i==0 else f'm{i}';mj='mf'if i==8 else f'm{i+1}';s+=f'Mem.store Mfloat32 {mi} out {4*i}(Vsingle(nth {i} values Float32.zero))=Some {mj}'+(' /\\\n'if i<8 else'.\n')
s+='''Section OUTPUT.
Variable e:env.
Variable q out:block.
Variable qi qx qy qz:float32.
Hypothesis NL:Nonlocal e q out.
Hypothesis DEFS:locals_defined e.
Variable br:block.
Hypothesis LOOKRM:e!Source._rm=Some(br,rmtype).
Theorem output_body:forall m,
 Context e q out qi qx qy qz(rho11 q out qi qx qy qz)m->
 exists mf,stmt_eval Execution.ge e tvoid
 (fold_right(fun a s=>Ssequence(Sdo a)s)Sskip(skipn 11 acts))m=Some(Nnormal,mf) /\\
 Context e q out qi qx qy qz(rho11 q out qi qx qy qz)mf /\\
 nine_stores m out(matrix_values qi qx qy qz)mf /\\stores e out m mf.
Proof. intros m CT0.
'''
for id in ids:s+=f' destruct(DEFS Source.{id} ltac:(simpl;tauto))as[b{id} L{id}].\n'
for i,n in enumerate(nodes):
 mi='m'if i==0 else f'm{i}';v=value(n);deps=[]
 def visit(k):
  if isinstance(k,int):
   if k not in deps:deps.append(k)
  else:visit(k[1]);visit(k[2])
 visit(n)
 for j in deps:s+=f''' assert(V{i}_{j}:pure_rval Execution.ge e {mi}(scalar Source.{ids[j]})=Some(Vsingle({vals[j]}))).
 {{ unfold scalar;eapply local_float;[exact(context_repr _ _ _ _ _ _ _ _ _ CT{i})|exact L{ids[j]}|reflexivity]. }}
'''
 s+=f''' assert(RV{i}:pure_rval Execution.ge e {mi}(rhs act{i+11})=Some(Vsingle({v}))).
 {{ change(pure_rval Execution.ge e {mi}{expr(n)}=Some(Vsingle({v})));{proof(n,i)}. }}
 assert(PR{i}:Mem.load Mptr {mi} br 0=Some(Vptr out Ptrofs.zero)).
 {{ exact(context_repr _ _ _ _ _ _ _ _ _ CT{i} Source._rm br rmtype(Vptr out Ptrofs.zero)LOOKRM eq_refl). }}
 pose proof(wout _ _ _ _ _ _ _(context_inputs _ _ _ _ _ _ _ _ _ CT{i}) {4*i} ltac:(simpl;tauto))as W{i}.
 destruct(Mem.valid_access_store {mi} Mfloat32 out {4*i}(Vsingle({v}))W{i})as[m{i+1} ST{i}].
 assert(A{i}:atomic_eval Execution.ge e {mi} act{i+11}=Some(Vsingle({v}),m{i+1})).
 {{ change(atomic_eval Execution.ge e {mi}(Eassign(lhs act{i+11})(rhs act{i+11})tfloat)=Some(Vsingle({v}),m{i+1})).
 eapply assign_float_any;[reflexivity|exact(rm_location{i} e {mi} br out LOOKRM PR{i})|exact RV{i}|reflexivity|change({4*i}+4<=18446744073709551616);lia|change(Mem.store Mfloat32 {mi} out {4*i}(Vsingle({v}))=Some m{i+1});exact ST{i}]. }}
 assert(CT{i+1}:Context e q out qi qx qy qz(rho11 q out qi qx qy qz)m{i+1})by(eapply store_output_context;eauto).
'''
s+=' exists m9;split.\n - change(stmt_eval Execution.ge e tvoid(fold_right(fun a s=>Ssequence(Sdo a)s)Sskip['+';'.join(f'act{i}'for i in range(11,20))+'])m=Some(Nnormal,m9)).\n cbn[fold_right stmt_eval];rewrite '+','.join(f'A{i}'for i in range(9))+';reflexivity.\n - split;[exact CT9|];split.\n + exists '+','.join(f'm{i}'for i in range(1,9))+';repeat split;assumption.\n + '
for i in reversed(range(9)):s+=f'eapply stores_step;[|left;reflexivity|exact ST{i}].\n'
s+='constructor.\nQed.\nEnd OUTPUT.\nPrint Assumptions output_body.\n'
(D/'Output.v').write_text(s)
