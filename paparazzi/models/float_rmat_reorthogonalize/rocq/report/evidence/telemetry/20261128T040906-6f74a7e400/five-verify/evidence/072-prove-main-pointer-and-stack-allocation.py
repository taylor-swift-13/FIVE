
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/Init.v')
p.write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigInitSupport Require Import Control.
From FiveRmatReorthProof Require Import Memory Matrix Locals Cells State.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatReorth.Source.
Module QE:=FiveRmatReorth.Execution.
Theorem initialize:forall original mb mp,
 MMemory original mb mp->
 (forall i,(i<9)%nat->Mem.valid_access original Mfloat32 mb(offset mp i)Writable)->
 exists e ma m bp,do_alloc_variables QE.ge empty_env original ds=(e,ma)/\
 sem_bind_parameters QE.ge Control.quiet e ma(fn_params QS.f_float_rmat_reorthogonalize)[Vptr mb mp]=Some m/\
 Live original e bp mb mp m[].
Proof.
 intros original mb mp MM WRITE.
 destruct(allocate_vars ds original ltac:(vm_compute;repeat constructor;simpl;intuition discriminate))as[e[ma[AL[L[F ALL]]]]].
 destruct(ALL QS._rm mptr ltac:(left;reflexivity))as[bp LOOK].
 assert(HAS:forall k,Valid k->exists b,Binding e k b).
 { intros[id i][[IN ZERO]|[IN I]];unfold Binding,key_type;cbn[fst snd]in *.
   - rewrite(scalar_test id IN);apply ALL;cbn[scalars In]in IN;repeat destruct IN as[EQ|IN];try contradiction;subst id;vm_compute;auto 40.
   - rewrite(vector_test id IN);apply ALL;cbn[vectors In]in IN;repeat destruct IN as[EQ|IN];try contradiction;subst id;vm_compute;auto 40. }
 assert(VA:Mem.valid_access ma Mint64 bp 0 Writable).
 { constructor;[|exists 0;lia].
   intros z Z;eapply Mem.perm_implies;[apply(loc_free _ _ _ _ L QS._rm bp mptr LOOK);change(0<=z<8);cbn[size_chunk]in Z;lia|constructor]. }
 destruct(Mem.valid_access_store ma Mint64 bp 0(Vptr mb mp)VA)as[m ST].
 assert(FRESH:~Mem.valid_block original bp)by(intro VB;exact(loc_fresh _ _ _ _ L bp VB QS._rm mptr LOOK)).
 assert(FM:Frame original m)by(eapply frame_fresh_store;eauto).
 exists e,ma,m,bp;split;[exact AL|];split.
 - apply sem_bind_parameters_complete;eapply bind_parameters_cons;[exact LOOK| |constructor].
   eapply assign_loc_value with(chunk:=Mint64);try reflexivity.
   unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true by(change(8<=18446744073709551616);lia);exact ST.
 - constructor;[eapply locals_store;eauto|exact LOOK| | | |exact HAS| |].
   + erewrite Mem.load_store_same by exact ST;reflexivity.
   + eapply m_after_frame;eauto.
   + intros i I;eapply frame_access;[exact FM|apply WRITE;exact I].
   + intros k BAD;contradiction.
   + exact(access_valid _ _ _ _ _(WRITE 0%nat ltac:(lia))).
Qed.
""")
