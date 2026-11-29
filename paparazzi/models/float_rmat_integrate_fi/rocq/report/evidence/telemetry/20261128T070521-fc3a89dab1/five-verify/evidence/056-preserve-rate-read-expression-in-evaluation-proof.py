
from pathlib import Path
p=Path('paparazzi/models/float_rmat_integrate_fi/rocq/support/MainExpressions.v');s=p.read_text()
a=s.index('Lemma product_eval:')
s=s[:a]+r"""Lemma binary:forall e m op a b va vb,
 pure_rval QE.ge e m a=Some va->pure_rval QE.ge e m b=Some vb->
 pure_rval QE.ge e m(Ebinop op a b tfloat)=sem_binary_operation QE.ge op va(typeof a)vb(typeof b)m.
Proof. intros;cbn[pure_rval];fold(pure_rval QE.ge e m);rewrite H,H0;reflexivity. Qed.
"""+s[a:]
s=s.replace(' destruct neg;unfold product;cbn[pure_rval];fold(pure_rval QE.ge e m);rewrite D,R;cbn[typeof];eexists;reflexivity.',r"""
 destruct neg;unfold product.
 - exists(Float32.mul(Float32.neg dt)x).
   rewrite binary with(va:=Vsingle(Float32.neg dt))(vb:=Vsingle x);try exact R;try reflexivity.
   cbn[pure_rval];fold(pure_rval QE.ge e m);rewrite D;reflexivity.
 - exists(Float32.mul dt x).
   rewrite binary with(va:=Vsingle dt)(vb:=Vsingle x);try exact D;try exact R;reflexivity.
""")
p.write_text(s)
