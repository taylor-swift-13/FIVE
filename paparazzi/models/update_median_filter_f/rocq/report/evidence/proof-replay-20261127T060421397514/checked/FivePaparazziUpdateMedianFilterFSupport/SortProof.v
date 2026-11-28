From Stdlib Require Import List ZArith Lia Wellfounded.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cstrategy.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation AtomicDenotation.
From FivePaparazziUpdateMedianFilterF Require Import Source Execution.
From FivePaparazziUpdateMedianFilterFSupport Require Import SourceShape MedianMemory MedianPrefix SortMemory SortExpressions Certified ControlRules ShortCircuit PostIncrement.
Import ListNotations.
Local Open Scope Z_scope.
Section Sort.
Variables(e:env)(b:block)(ofs:ptrofs)(n:Z)(bp bi bj bt:block).
Hypothesis CTX:SortContext e b ofs n bp bi bj bt.
Let F:=Source.f_update_median_filter_f.
Let M:=SortMemory e b ofs n bp.
Let N:1<=n<=13:=ctx_window _ _ _ _ _ _ _ _ CTX.
Let EF:=ctx_filter _ _ _ _ _ _ _ _ CTX.
Let EI:=ctx_i _ _ _ _ _ _ _ _ CTX.
Let EJ:=ctx_j _ _ _ _ _ _ _ _ CTX.
Let ET:=ctx_temp _ _ _ _ _ _ _ _ CTX.
Let WRAP:=ctx_nowrap _ _ _ _ _ _ _ _ CTX.
Let ALIGN:=ctx_aligned _ _ _ _ _ _ _ _ CTX.
Let OB:=ctx_object_separate _ _ _ _ _ _ _ _ CTX.
Let SEP:=ctx_local_separate _ _ _ _ _ _ _ _ CTX.
Ltac separated := destruct OB as[BP[BI[BJ BT]]];destruct SEP as[PI[PJ[PT[IJ[IT JT]]]]];congruence.
Definition AtIJ(i j:Z)(temp:float32)(m:mem):Prop:=
 M m /\ IntSlot m bi i /\ FloatSlot m bt temp /\ IntSlot m bj j.

Lemma shift_wp : forall i j temp,
 1<=i<n -> 0<=j<i -> statement_total ge F e Shift(AtIJ i j temp)(AtIJ i j temp).
Proof.
 intros i j temp HI HJ;unfold Shift;apply statement_do.
 intros m[C[LI[LT LJ]]].
 destruct(sort_samples _ _ _ _ _ _ C j ltac:(lia))as[sample LD].
 destruct(sort_array_exists e b ofs n bp m(j+1)sample C ALIGN N ltac:(lia))as[mf ST].
 exists(Vsingle sample),mf;split.
 - apply atomic_value_certificate;[reflexivity|].
   eapply sort_assignment with(z:=j+1);[exact EF|exact(sort_pointer _ _ _ _ _ _ C)|exact WRAP|reflexivity| |lia|reflexivity| |exact ST].
   + apply plus_one_read;[reflexivity|eapply local_int_read;eauto|lia].
   + eapply sort_read with(z:=j);[exact EF|exact(sort_pointer _ _ _ _ _ _ C)|exact WRAP|reflexivity|eapply local_int_read;eauto|lia|exact LD].
 - unfold AtIJ;split.
   + eapply sort_array_store with(k:=j+1)(f:=sample);[exact C|exact N|separated|lia|exact ST].
   + split.
     * eapply intslot_store_other;[exact LI| |exact ST];separated.
     * split.
       -- eapply floatslot_store_other;[exact LT| |exact ST];separated.
       -- eapply intslot_store_other;[exact LJ| |exact ST];separated.
Qed.
Lemma jdec_wp : forall i j temp,
 1<=i<n -> 0<=j<i -> statement_total ge F e JDec(AtIJ i j temp)(AtIJ i(j-1)temp).
Proof.
 intros i j temp HI HJ;unfold JDec;apply statement_do.
 intros m[C[LI[LT LJ]]].
 destruct(sort_local_int_exists e b ofs n bp m Source._j bj(j-1)C EJ)as[mf ST].
 exists(Vint(Int.repr(j-1))),mf;split.
 - apply atomic_value_certificate;[reflexivity|].
   eapply local_int_assignment;[exact EJ|reflexivity| |exact ST].
   apply minus_one_read;[reflexivity|eapply local_int_read;eauto|lia].
 - unfold AtIJ;split.
   + eapply sort_local_store with(ch:=Mint32)(bx:=bj)(v:=Vint(Int.repr(j-1)));[exact C|separated|separated|exact ST].
   + split.
     * eapply intslot_store_other;[exact LI| |exact ST];separated.
     * split.
       -- eapply floatslot_store_other;[exact LT| |exact ST];separated.
       -- eapply intslot_store_same;exact ST.
Qed.
Lemma inner_body_at_wp : forall i j temp,
 1<=i<n -> 0<=j<i ->
 statement_total ge F e InnerBody(AtIJ i j temp)(AtIJ i(j-1)temp).
Proof. intros;unfold InnerBody;eapply statement_sequence;[apply shift_wp|apply jdec_wp];assumption. Qed.

Definition InnerInv(i:Z)(temp:float32)(m:mem):Prop:=
 M m /\ IntSlot m bi i /\ FloatSlot m bt temp /\
 exists j,-1<=j<i /\ IntSlot m bj j.
Definition InnerVariant(m:mem):nat:=Z.to_nat(slot_value m bj+1).
Definition InnerTrue(m:mem):Prop:=0<=slot_value m bj.

Lemma inner_test_certificate : forall i temp,
 1<=i<n -> forall m,InnerInv i temp m -> exists v bb,
 value_certificate ge F e InnerTest m v m /\ bool_val v(typeof InnerTest)m=Some bb /\
 (bb=true -> InnerTrue m) /\ (bb=false -> InnerInv i temp m).
Proof.
 intros i temp HI m INV;pose proof INV as KEEP;destruct INV as[C[LI[LT[j[HJ LJ]]]]].
 assert(SV:slot_value m bj=j)by(eapply slot_value_known;[exact LJ|lia]).
 pose proof(inner_left_read e m bj j EJ LJ ltac:(lia))as LEFT.
 destruct(Z_le_dec 0 j)as[POS|NEG].
 - assert(LB:zltb j 0=false)by(apply zltb_false;lia);rewrite LB in LEFT;cbn in LEFT.
   destruct(sort_samples _ _ _ _ _ _ C j ltac:(lia))as[sample LD].
   pose proof(inner_right_read e m bp b ofs bj bt j temp sample EF(sort_pointer _ _ _ _ _ _ C)WRAP EJ LJ ltac:(lia)ET LT LD)as RIGHT.
   set(bb:=Float32.cmp Clt temp sample).
   exists(Val.of_bool bb),bb;split.
   + unfold InnerTest;eapply seqand_value_certificate with(v:=Val.of_bool true)(b:=true).
     * reflexivity.
     * exact LEFT.
     * apply bool_value.
     * intros _;eapply paren_value_certificate;[reflexivity|exact RIGHT|apply bool_cast].
     * discriminate.
   + split;[apply bool_value|split;[intros _;unfold InnerTrue;rewrite SV;exact POS|intros _;exact KEEP]].
 - assert(LB:zltb j 0=true)by(apply zltb_true;lia);rewrite LB in LEFT;cbn in LEFT.
   exists(Val.of_bool false),false;split.
   + unfold InnerTest;eapply seqand_value_certificate with(v:=Val.of_bool false)(b:=false).
     * reflexivity.
     * exact LEFT.
     * apply bool_value.
     * discriminate.
     * reflexivity.
   + split;[apply bool_value|split;[discriminate|intros _;exact KEEP]].
Qed.

Lemma inner_loop_wp : forall i temp,
 1<=i<n -> statement_total ge F e InnerLoop(InnerInv i temp)(InnerInv i temp).
Proof.
 intros i temp HI;unfold InnerLoop.
 eapply statement_while with(B:=InnerTrue)(variant:=InnerVariant).
 - apply inner_test_certificate;exact HI.
 - intros rank k m[INV[TRUE VR]]POST.
   destruct INV as[C[LI[LT[j[HJ LJ]]]]].
   assert(SV:slot_value m bj=j)by(eapply slot_value_known;[exact LJ|lia]).
   assert(JPOS:0<=j)by(unfold InnerTrue in TRUE;lia).
   apply(inner_body_at_wp i j temp HI ltac:(lia) k m).
   + unfold AtIJ;auto.
   + intros mf[CF[LIF[LTF LJF]]].
     apply POST;split.
     * unfold InnerInv;split;[exact CF|];split;[exact LIF|];split;[exact LTF|exists(j-1);split;[lia|exact LJF]].
     * unfold InnerVariant in *.
       rewrite(slot_value_known mf bj(j-1)LJF ltac:(lia)).
       rewrite SV in VR;replace(j-1+1)with j by lia;rewrite <-VR.
       apply Z2Nat.inj_lt;lia.
Qed.
Print Assumptions inner_loop_wp.

Definition AtI(i:Z)(m:mem):Prop:=M m /\ IntSlot m bi i.
Definition TempInv(i:Z)(temp:float32)(m:mem):Prop:=M m /\ IntSlot m bi i /\ FloatSlot m bt temp.
Lemma tempset_wp : forall i,1<=i<n ->
 statement_total ge F e TempSet(AtI i)(fun m=>exists temp,TempInv i temp m).
Proof.
 intros i HI;unfold TempSet;apply statement_do.
 intros m[C LI];destruct(sort_samples _ _ _ _ _ _ C i ltac:(lia))as[temp LD].
 destruct(sort_local_float_exists e b ofs n bp m Source._temp bt temp C ET)as[mf ST].
 exists(Vsingle temp),mf;split.
 - apply atomic_value_certificate;[reflexivity|].
   eapply local_float_assignment;[exact ET|reflexivity| |exact ST].
   eapply sort_read with(z:=i);[exact EF|exact(sort_pointer _ _ _ _ _ _ C)|exact WRAP|reflexivity|eapply local_int_read;eauto|lia|exact LD].
 - exists temp;unfold TempInv;split.
   + eapply sort_local_store with(ch:=Mfloat32)(bx:=bt)(v:=Vsingle temp);[exact C|separated|separated|exact ST].
   + split.
     * eapply intslot_store_other;[exact LI| |exact ST];separated.
     * eapply floatslot_store_same;exact ST.
Qed.
Lemma jinit_wp : forall i temp,1<=i<n ->
 statement_total ge F e JInit(TempInv i temp)(InnerInv i temp).
Proof.
 intros i temp HI;unfold JInit;apply statement_do.
 intros m[C[LI LT]];destruct(sort_local_int_exists e b ofs n bp m Source._j bj(i-1)C EJ)as[mf ST].
 exists(Vint(Int.repr(i-1))),mf;split.
 - apply atomic_value_certificate;[reflexivity|].
   eapply local_int_assignment;[exact EJ|reflexivity| |exact ST].
   apply minus_one_read;[reflexivity|eapply local_int_read;eauto|lia].
 - unfold InnerInv;split.
   + eapply sort_local_store with(ch:=Mint32)(bx:=bj)(v:=Vint(Int.repr(i-1)));[exact C|separated|separated|exact ST].
   + split.
     * eapply intslot_store_other;[exact LI| |exact ST];separated.
     * split.
       -- eapply floatslot_store_other;[exact LT| |exact ST];separated.
       -- exists(i-1);split;[lia|eapply intslot_store_same;exact ST].
Qed.
Lemma insert_wp : forall i temp,1<=i<n ->
 statement_total ge F e Insert(InnerInv i temp)(AtI i).
Proof.
 intros i temp HI;unfold Insert;apply statement_do.
 intros m[C[LI[LT[j[HJ LJ]]]]].
 destruct(sort_array_exists e b ofs n bp m(j+1)temp C ALIGN N ltac:(lia))as[mf ST].
 exists(Vsingle temp),mf;split.
 - apply atomic_value_certificate;[reflexivity|].
   eapply sort_assignment with(z:=j+1);[exact EF|exact(sort_pointer _ _ _ _ _ _ C)|exact WRAP|reflexivity| |lia|reflexivity|eapply local_float_read;eauto|exact ST].
   apply plus_one_read;[reflexivity|eapply local_int_read;eauto|lia].
 - unfold AtI;split.
   + eapply sort_array_store with(k:=j+1)(f:=temp);[exact C|exact N|separated|lia|exact ST].
   + eapply intslot_store_other;[exact LI| |exact ST];separated.
Qed.
Lemma after_temp_wp : forall i temp,1<=i<n ->
 statement_total ge F e(Ssequence JInit(Ssequence InnerLoop Insert))(TempInv i temp)(AtI i).
Proof.
 intros;eapply statement_sequence;[apply jinit_wp;assumption|].
 eapply statement_sequence;[apply inner_loop_wp;assumption|apply insert_wp;assumption].
Qed.
Lemma outer_body_wp : forall i,1<=i<n ->
 statement_total ge F e OuterBody(AtI i)(AtI i).
Proof.
 intros i HI;unfold OuterBody;eapply statement_sequence;[apply tempset_wp;exact HI|].
 intros k m[temp INV]POST;apply(after_temp_wp i temp HI k m INV POST).
Qed.
Print Assumptions outer_body_wp.

Definition OuterInv(m:mem):Prop:=exists i,1<=i<=n /\ AtI i m.
Definition OuterVariant(m:mem):nat:=Z.to_nat(n-slot_value m bi).
Definition OuterTrue(m:mem):Prop:=slot_value m bi<n.
Definition OuterMid(rank:nat)(m:mem):Prop:=exists i,1<=i<n /\ AtI i m /\ Z.to_nat(n-i)=rank.
Lemma outer_init_wp : statement_total ge F e OuterInit M OuterInv.
Proof.
 unfold OuterInit;apply statement_do;intros m C.
 destruct(sort_local_int_exists e b ofs n bp m Source._i bi 1 C EI)as[mf ST].
 exists(Vint(Int.repr 1)),mf;split.
 - apply atomic_value_certificate;[reflexivity|eapply local_int_assignment;[exact EI|reflexivity|reflexivity|exact ST]].
 - exists 1;split;[lia|];unfold AtI;split.
   + eapply sort_local_store with(ch:=Mint32)(bx:=bi)(v:=Vint(Int.repr 1));[exact C|separated|separated|exact ST].
   + eapply intslot_store_same;exact ST.
Qed.
Lemma outer_inc_at_wp : forall i,1<=i<n ->
 statement_total ge F e OuterInc(AtI i)(AtI(i+1)).
Proof.
 intros i HI;unfold OuterInc;apply statement_do;intros m[C LI].
 destruct(sort_local_int_exists e b ofs n bp m Source._i bi(i+1)C EI)as[mf ST].
 assert(STADD:Mem.store Mint32 m bi 0(Vint(Int.add(Int.repr i)Int.one))=Some mf).
 { rewrite Int.add_signed,(small_signed i ltac:(lia));exact ST. }
 exists(Vint(Int.repr i)),mf;split.
 - eapply local_postincrement_certificate;[exact EI|exact LI|rewrite(small_signed i ltac:(lia));lia|exact STADD].
 - unfold AtI;split.
   + eapply sort_local_store with(ch:=Mint32)(bx:=bi)(v:=Vint(Int.repr(i+1)));[exact C|separated|separated|exact ST].
   + eapply intslot_store_same;exact ST.
Qed.
Lemma outer_test_certificate : forall m,OuterInv m -> exists v bb,
 value_certificate ge F e OuterTest m v m /\ bool_val v(typeof OuterTest)m=Some bb /\
 (bb=true -> OuterTrue m) /\ (bb=false -> M m).
Proof.
 intros m[i[HI[C LI]]].
 assert(SV:slot_value m bi=i)by(eapply slot_value_known;[exact LI|lia]).
 exists(Val.of_bool(zltb i n)),(zltb i n);split.
 - apply pure_value_certificate;[reflexivity|].
   eapply outer_test_read;[exact EF|exact(sort_pointer _ _ _ _ _ _ C)|exact WRAP|exact(sort_size _ _ _ _ _ _ C)|exact EI|exact LI|lia|exact N].
 - split;[apply bool_value|split].
   + intros TRUE;unfold OuterTrue;rewrite SV;apply zltb_true;exact TRUE.
   + intros _;exact C.
Qed.
Theorem sort_loop_wp : statement_total ge F e SortLoop M M.
Proof.
 unfold SortLoop;eapply statement_for_start with(I:=OuterInv);[discriminate|exact outer_init_wp|].
 eapply statement_for_skip with(B:=OuterTrue)(M:=OuterMid)(variant:=OuterVariant).
 - exact outer_test_certificate.
 - intros rank k m[INV[TRUE VR]]POST;destruct INV as[i[HI[C LI]]].
   assert(SV:slot_value m bi=i)by(eapply slot_value_known;[exact LI|lia]).
   assert(IN:1<=i<n)by(unfold OuterTrue in TRUE;lia).
   apply(outer_body_wp i IN k m).
   + unfold AtI;auto.
   + intros mf DONE;apply POST;exists i;split;[exact IN|];split;[exact DONE|].
     unfold OuterVariant in VR;rewrite SV in VR;exact VR.
 - intros rank k m[i[HI[INV VR]]]POST;apply(outer_inc_at_wp i HI k m INV).
   intros mf[CF LIF];apply POST;split.
   + exists(i+1);split;[lia|unfold AtI;auto].
   + unfold OuterVariant.
     rewrite(slot_value_known mf bi(i+1)LIF ltac:(lia));rewrite <-VR.
     apply Z2Nat.inj_lt;lia.
Qed.
Print Assumptions sort_loop_wp.
End Sort.
