
from pathlib import Path
d=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support')
(d/'Cells.v').write_text(r"""From Stdlib Require Import List Bool ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From PprzTrigRelationSupport Require Import PureEval.
From FiveRmatReorthProof Require Import Memory Matrix Locals.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatReorth.Source.
Module QE:=FiveRmatReorth.Execution.
Definition vtype:=Tstruct QS._FloatVect3 noattr.
Definition scalars:list ident:=[QS.__err;QS._s].
Definition vectors:list ident:=[QS._r0;QS._r1;QS._r0_t;QS._r1_t;QS._r2_t].
Definition Key:Type:=ident*nat.
Definition is_scalar(id:ident):bool:=Pos.eqb id QS.__err||Pos.eqb id QS._s.
Definition key_type(k:Key):type:=if is_scalar(fst k)then tfloat else vtype.
Definition key_offset(k:Key):Z:=4*Z.of_nat(snd k).
Definition Valid(k:Key):Prop:=(In(fst k)scalars/\snd k=0%nat)\/(In(fst k)vectors/\(snd k<3)%nat).
Definition vec_field(i:nat):ident:=match i with 0%nat=>QS._x|1%nat=>QS._y|_=>QS._z end.
Definition slot(k:Key):expr:=if is_scalar(fst k)then Evar(fst k)tfloat
 else Efield(Evalof(Evar(fst k)vtype)vtype)(vec_field(snd k))tfloat.
Definition read(k:Key):expr:=Evalof(slot k)tfloat.
Definition Binding(e:env)(k:Key)(b:block):Prop:=e!(fst k)=Some(b,key_type k).
Lemma scalar_test:forall id,In id scalars->is_scalar id=true.
Proof. intros id[EQ|[EQ|BAD]];try contradiction;subst id;vm_compute;reflexivity. Qed.
Lemma vector_test:forall id,In id vectors->is_scalar id=false.
Proof. intros id IN;cbn[vectors In]in IN;repeat destruct IN as[EQ|IN];try contradiction;subst id;vm_compute;reflexivity. Qed.
Lemma slot_simple:forall k,simple(slot k)=true.
Proof. intros[id i];unfold slot;cbn[fst snd];destruct(is_scalar id);reflexivity. Qed.
Lemma slot_type:forall k,typeof(slot k)=tfloat.
Proof. intros[id i];unfold slot;cbn[fst snd];destruct(is_scalar id);reflexivity. Qed.
Lemma key_bound:forall k,Valid k->0<=key_offset k/\key_offset k+4<=sizeof QE.ge(key_type k).
Proof.
 intros[id i][[IN ZERO]|[IN I]];cbn[fst snd]in *;unfold key_type,key_offset;cbn[fst snd].
 - rewrite(scalar_test id IN);subst i;split;change(0<=0) || change(4<=4);lia.
 - rewrite(vector_test id IN);change(0<=4*Z.of_nat i/\4*Z.of_nat i+4<=12);lia.
Qed.
Lemma key_access:forall original e m vars k b,
 Locals original e m vars->Binding e k b->Valid k->
 Mem.valid_access m Mfloat32 b(key_offset k)Writable.
Proof.
 intros original e m vars k b L LOOK VK;constructor.
 - intros z Z;eapply Mem.perm_implies;[eapply(loc_free _ _ _ _ L(fst k)b(key_type k)LOOK)|constructor].
   pose proof(key_bound k VK);cbn[size_chunk]in Z;lia.
 - exists(Z.of_nat(snd k));unfold key_offset;cbn[align_chunk];lia.
Qed.
Lemma key_location:forall e m k b,
 Binding e k b->Valid k->pure_lval QE.ge e m(slot k)=Some(b,Ptrofs.repr(key_offset k),Full).
Proof.
 intros e m[id i]b LOOK[[IN ZERO]|[IN I]];cbn[fst snd]in *.
 - unfold slot,key_offset,key_type,Binding in *;cbn[fst snd]in *;rewrite(scalar_test id IN)in *;subst i.
   cbn[pure_lval];rewrite LOOK,dec_eq_true;reflexivity.
 - unfold slot,key_offset,key_type,Binding in *;cbn[fst snd]in *;rewrite(vector_test id IN)in *.
   cbn[pure_lval pure_rval];rewrite LOOK,dec_eq_true;cbn[typeof];repeat rewrite dec_eq_true.
   destruct i as[|[|[|i]]];try lia;reflexivity.
Qed.
Lemma key_read:forall e m k b x,
 Binding e k b->Valid k->Mem.load Mfloat32 m b(key_offset k)=Some(Vsingle x)->
 pure_rval QE.ge e m(read k)=Some(Vsingle x).
Proof.
 intros e m k b x LOOK VK LOAD;unfold read.
 eapply LocalMemory.read_location_rvalue with(ch:=Mfloat32)(b:=b)(ofs:=Ptrofs.repr(key_offset k)).
 - reflexivity.
 - apply slot_type.
 - eapply key_location;eauto.
 - unfold Mem.loadv.
   assert(B:0<=key_offset k<=8).
   { destruct k as[id i];destruct VK as[[IN ZERO]|[IN I]];unfold key_offset;cbn[fst snd]in *;subst;lia. }
   rewrite Ptrofs.unsigned_repr by(change(0<=key_offset k<=18446744073709551615);lia).
   rewrite zle_true;[exact LOAD|change(key_offset k+4<=18446744073709551616);lia].
Qed.
Lemma key_eq_dec:forall(a b:Key),{a=b}+{a<>b}.
Proof. decide equality;[apply Nat.eq_dec|apply peq]. Defined.
Lemma key_disjoint:forall original e m vars k l b c,
 Locals original e m vars->Binding e k b->Binding e l c->k<>l->
 c<>b\/key_offset l+4<=key_offset k\/key_offset k+4<=key_offset l.
Proof.
 intros original e m vars[id i][jd j]b c L K J NE.
 destruct(peq c b)as[EQ|NB];[subst c|left;exact NB].
 assert(ID:id=jd)by(exact(loc_sep _ _ _ _ L id jd b _ _ K J));subst jd.
 assert(N:i<>j)by(intro EQ;subst j;apply NE;reflexivity).
 assert(ZN:Z.of_nat i<>Z.of_nat j)by(intro EQ;apply N;apply Nat2Z.inj;exact EQ).
 right;unfold key_offset;cbn[snd];lia.
Qed.
""")
