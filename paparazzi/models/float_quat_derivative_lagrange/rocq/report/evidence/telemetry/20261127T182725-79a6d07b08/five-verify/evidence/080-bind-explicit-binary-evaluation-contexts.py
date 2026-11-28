
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text()
s=s.replace('Lemma waiting_immediate:',"""Lemma waiting_literal:forall a ty,Waiting a ty->literal RV a=false.
Proof. intros a ty W;destruct W;reflexivity. Qed.
Lemma waiting_immediate:""")
s=s.replace('[constructor;constructor|rewrite(waiting_simple _ _ W);reflexivity|exact IHW].','[exact(ctx_binop_right RV(fun x=>x) Osub one tfloat(ctx_top RV))|apply waiting_literal with(ty:=tfloat);exact W|exact IHW].',1)
s=s.replace('[constructor;constructor|rewrite(waiting_simple _ _ W);reflexivity|exact IHW].','[exact(ctx_binop_right RV(fun x=>x) Omul ks tfloat(ctx_top RV))|apply waiting_literal with(ty:=tfloat);exact W|exact IHW].',1)
s=s.replace('[constructor;constructor|rewrite(waiting_simple _ _ W);reflexivity|exact IHW].','[exact(ctx_binop_left RV(fun x=>x) Odiv hs tdouble(ctx_top RV))|apply waiting_literal with(ty:=tfloat);exact W|exact IHW].',1)
p.write_text(s)
