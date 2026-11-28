From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveShared.verification Require Import Obligations.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation AtomicDenotation.
From FivePaparazziUpdateMedianFilterFSupport Require Import Certified MedianPrefix InternalCall.
From FivePaparazziGetTransportDelay Require Import Source.
From FivePaparazziGetTransportDelaySupport Require Import Inputs Expressions.
Import ListNotations.
Local Open Scope Z_scope.
Lemma pure_return : forall f e a k m result mf,
 simple a=true -> pure_rval ge e m a=Some(Vsingle result) -> typeof a=tfloat -> fn_return f=tfloat ->
 Mem.free_list m(blocks_of_env ge e)=Some mf ->
 total ge(Returnstate(Vsingle result)(call_cont k)mf) ->
 total ge(State f(Sreturn(Some a))k e m).
Proof.
 intros f e a k m result mf SI EV TY RET FREE DONE.
 eapply total_unique;[right;apply step_return_1| |].
 { intros t other[ES|SS];[inversion ES|inversion SS;subst;repeat match goal with H:_ \/ _|-_=>destruct H end;try discriminate;reflexivity]. }
 eapply pure_value_certificate;[exact SI|exact EV|].
 rewrite TY;eapply total_unique.
 - right;eapply step_return_2;[rewrite RET;reflexivity|exact FREE].
 - intros t other[ES|SS];[exfalso;eapply value_no_estep;eauto|].
   inversion SS;subst.
   match goal with CS:sem_cast _ _ _ _=Some ?v|-_=>rewrite RET in CS;change(Some(Vsingle result)=Some v)in CS;injection CS as VE;subst v end.
   match goal with FR:Mem.free_list _ _=Some ?mo|-_=>rewrite FREE in FR;injection FR as ME;subst mo end;reflexivity.
 - exact DONE.
Qed.
Definition env_for(bp br:block):env:=PTree.set Source._read_index(br,tuchar)(PTree.set Source._td(bp,tptr TD)empty_env).
Lemma env_ptr : forall bp br,(env_for bp br)!Source._td=Some(bp,tptr TD).
Proof. reflexivity. Qed.
Lemma env_read : forall bp br,(env_for bp br)!Source._read_index=Some(br,tuchar).
Proof. reflexivity. Qed.
Lemma env_blocks : forall bp br,blocks_of_env ge(env_for bp br)=[(bp,0,8);(br,0,1)].
Proof. reflexivity. Qed.
Definition Frame(m mf:mem):Prop:=forall ch b z v,Mem.load ch m b z=Some v -> Mem.load ch mf b z=Some v.
Lemma load_valid : forall m ch b z v,Mem.load ch m b z=Some v ->Mem.valid_block m b.
Proof. intros;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;eauto|constructor]. Qed.
Lemma frame_alloc : forall m lo hi ma fresh,Mem.alloc m lo hi=(ma,fresh) ->Frame m ma.
Proof. unfold Frame;intros;eapply Mem.load_alloc_other;eauto. Qed.
Lemma frame_store_fresh : forall m ma ch fresh z v mf,
 Frame m ma -> (forall b,Mem.valid_block m b ->b<>fresh) ->
 Mem.store ch ma fresh z v=Some mf ->Frame m mf.
Proof.
 unfold Frame;intros m ma ch fresh z v mf FR FRESH ST ch0 b z0 v0 LD.
 rewrite(Mem.load_store_other _ _ _ _ _ _ ST ch0 b z0);[apply FR;exact LD|left;apply FRESH;eapply load_valid;exact LD].
Qed.
Lemma frame_memory : forall m mf b ofs w d,Frame m mf ->Memory m b ofs w d ->Memory mf b ofs w d.
Proof.
 intros m mf b ofs w d FR[B[D[W A]]];unfold Memory;split;[exact B|];split;[apply FR;exact D|];split;[apply FR;exact W|].
 intros i I;destruct(A i I)as[f LD];exists f;apply FR;exact LD.
Qed.
Lemma uchar_norm : forall z,0<=z<=20 -> Int.zero_ext 8(Int.repr z)=Int.repr z.
Proof. intros z Z;cases20 z;vm_compute;reflexivity. Qed.
Theorem call_total : forall args m,safe_precondition args m ->total ge(entry args m).
Proof.
 intros args m[b[ofs[w[d[-> [SAFE MEM]]]]]].
 destruct(index_value_safe w d SAFE)as[IDX BIDX].
 destruct(Mem.alloc m 0 8)as[ma bp]eqn:AP.
 destruct(Mem.alloc ma 0 1)as[mb br]eqn:AR.
 assert(FP:forall bx,Mem.valid_block m bx ->bx<>bp)by(intros bx V E;subst bx;exact(Mem.fresh_block_alloc _ _ _ _ _ AP V)).
 assert(FR:forall bx,Mem.valid_block m bx ->bx<>br).
 { intros bx V E;subst bx;apply(Mem.fresh_block_alloc _ _ _ _ _ AR);eapply Mem.valid_block_alloc;[exact AP|exact V]. }
 assert(NE:bp<>br).
 { intro E;subst br;apply(Mem.fresh_block_alloc _ _ _ _ _ AR);eapply Mem.valid_new_block;exact AP. }
 assert(VP:Mem.valid_access mb Mint64 bp 0 Freeable).
 { eapply Mem.valid_access_alloc_other;[exact AR|].
   eapply Mem.valid_access_alloc_same;[exact AP|lia|change(8<=8);lia|exists 0;reflexivity]. }
 assert(VR:Mem.valid_access mb Mint8unsigned br 0 Freeable).
 { eapply Mem.valid_access_alloc_same;[exact AR|lia|change(1<=1);lia|exists 0;reflexivity]. }
 destruct(Mem.valid_access_store mb Mint64 bp 0(Vptr b ofs)ltac:(eapply Mem.valid_access_freeable_any;exact VP))as[mc SP].
 assert(VRC:Mem.valid_access mc Mint8unsigned br 0 Freeable)by(eapply Mem.store_valid_access_1;eauto).
 destruct(Mem.valid_access_store mc Mint8unsigned br 0(Vint(index_value w d))ltac:(eapply Mem.valid_access_freeable_any;exact VRC))as[md SR].
 assert(FB:Frame m mb).
 { intros ch bb z v LD;eapply frame_alloc;[exact AR|eapply frame_alloc;[exact AP|exact LD]]. }
 assert(FC:Frame m mc)by(exact(frame_store_fresh m mb Mint64 bp 0(Vptr b ofs)mc FB FP SP)).
 assert(FD:Frame m md)by(exact(frame_store_fresh m mc Mint8unsigned br 0(Vint(index_value w d))md FC FR SR)).
 assert(MC:Memory mc b ofs w d)by(eapply frame_memory;eauto).
 assert(MD:Memory md b ofs w d)by(eapply frame_memory;eauto).
 assert(PPC:Mem.load Mint64 mc bp 0=Some(Vptr b ofs))by(exact(Mem.load_store_same _ _ _ _ _ _ SP)).
 assert(PPD:Mem.load Mint64 md bp 0=Some(Vptr b ofs)).
 { rewrite(Mem.load_store_other _ _ _ _ _ _ SR Mint64 bp 0);[exact PPC|left;exact NE]. }
 assert(RD:Mem.load Mint8unsigned md br 0=Some(Vint(Int.repr(mathematical_index w d)))).
 { rewrite(Mem.load_store_same _ _ _ _ _ _ SR);rewrite IDX.
   change(Some(Vint(Int.zero_ext 8(Int.repr(mathematical_index w d))))=Some(Vint(Int.repr(mathematical_index w d))));rewrite uchar_norm by lia;reflexivity. }
 assert(PFREE:Mem.range_perm md bp 0 8 Cur Freeable).
 { intros z Z;eapply Mem.perm_store_1;[exact SR|eapply Mem.perm_store_1;[exact SP|apply(proj1 VP);exact Z]]. }
 assert(RFREE:Mem.range_perm md br 0 1 Cur Freeable).
 { intros z Z;eapply Mem.perm_store_1;[exact SR|apply(proj1 VRC);exact Z]. }
 destruct(Mem.range_perm_free md bp 0 8 PFREE)as[me FREE_P].
 assert(RFREEE:Mem.range_perm me br 0 1 Cur Freeable).
 { intros z Z;eapply Mem.perm_free_1;[exact FREE_P|left;congruence|apply RFREE;exact Z]. }
 destruct(Mem.range_perm_free me br 0 1 RFREEE)as[mf FREE_R].
 assert(AL:alloc_variables ge empty_env m(fn_params Source.f_get_transport_delay++fn_vars Source.f_get_transport_delay)(env_for bp br)mb).
 { eapply alloc_variables_cons;[exact AP|eapply alloc_variables_cons;[exact AR|constructor]]. }
 assert(BIND:bind_parameters ge(env_for bp br)mb(fn_params Source.f_get_transport_delay)[Vptr b ofs]mc).
 { eapply bind_parameters_cons with(m1:=mc);[apply env_ptr| |constructor].
   eapply assign_loc_value;[reflexivity|reflexivity|exact SP]. }
 unfold entry;eapply internal_call_total;[|exact AL|exact BIND|].
 { change(list_norepet[Source._td;Source._read_index]);constructor;[cbn;intuition discriminate|constructor;[cbn;tauto|constructor]]. }
 rewrite source_body;apply total_sequence.
 eapply statement_do with(P:=fun mm=>mm=mc)(Q:=fun mm=>mm=md);[|reflexivity|].
 - intros mm ->;exists(Vint(index_value w d)),md;split;[|reflexivity].
   apply atomic_value_certificate;[reflexivity|].
   eapply assign_eval;[apply env_read| | |exact SR].
   + eapply field_read;[left;auto|apply env_ptr|exact PPC|exact(proj1 MC)|exact(proj1(proj2(proj2 MC)))].
   + eapply field_read;[right;auto|apply env_ptr|exact PPC|exact(proj1 MC)|].
     replace(Ptrofs.unsigned ofs+0)with(Ptrofs.unsigned ofs)by lia;exact(proj1(proj2 MC)).
 - intros mm ->;apply total_skip_seq.
   destruct(proj2(proj2(proj2 MD))(mathematical_index w d)BIDX)as[result LD].
   eapply pure_return with(result:=result)(mf:=mf).
   + reflexivity.
   + eapply return_eval;[apply env_ptr|exact PPD|apply env_read|exact RD|exact(proj1 MD)|exact BIDX|exact LD].
   + reflexivity.
   + reflexivity.
   + rewrite env_blocks;cbn[Mem.free_list];rewrite FREE_P,FREE_R;reflexivity.
   + constructor.
Qed.
Theorem no_error : forall args m,safe_precondition args m ->Obligations.no_error ge(entry args m).
Proof. intros;eapply total_no_error;eapply call_total;exact H. Qed.
Theorem termination : forall args m,safe_precondition args m ->Obligations.terminates ge(entry args m).
Proof. intros;eapply total_accessible;eapply call_total;exact H. Qed.
Theorem robust_is_safe : forall args m,robust_precondition args m ->safe_precondition args m.
Proof. intros args m[b[ofs[w[d[A[W[D M]]]]]]];exists b,ofs,w,d;split;[exact A|];split;[unfold SafeRing,Ring;intuition lia|exact M]. Qed.
Print Assumptions no_error.
Print Assumptions termination.
