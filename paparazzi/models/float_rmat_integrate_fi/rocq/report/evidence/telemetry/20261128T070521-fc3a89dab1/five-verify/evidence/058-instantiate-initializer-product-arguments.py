
from pathlib import Path
p=Path('paparazzi/models/float_rmat_integrate_fi/rocq/support/MainExpressions.v');s=p.read_text()
a=s.index(' intros original e sr sw sd exp out rm rp omega wp dt m done i L I.',s.index('Lemma rhs_eval:'));b=s.index('Qed.',a)
s=s[:a]+r"""
 intros original e sr sw sd exp out rm rp omega wp dt m done i L I.
 assert(P:forall neg j,(j<3)%nat->exists v x,pure_rval QE.ge e m(product neg j)=Some v/\sem_cast v(typeof(product neg j))tfloat m=Some(Vsingle x)).
 { intros neg j J;destruct(product_eval original e sr sw sd exp out rm rp omega wp dt m done neg j L J)as[x X].
   exists(Vsingle x),x;split;[exact X|reflexivity]. }
 destruct i as[|[|[|[|[|[|[|[|[|i]]]]]]]]];try lia;cbn[rhs].
 all:first[repeat eexists;reflexivity|apply P;lia].
"""+s[b:]
s=s.replace('rhs_eval _ _ _ _ _ _ _ _ _ _ _ _ _ _ L I','rhs_eval _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ L I')
p.write_text(s)
