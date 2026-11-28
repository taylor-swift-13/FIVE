From Stdlib Require Import List ZArith Lia Bool.
From compcert Require Import Coqlib Maps AST Integers Values Memory Events Globalenvs Ctypes Cop Csyntax Csem Cexec Cstrategy Smallstep.
From FiveShared.pure_semantics Require Import SemanticsSupport.
From PprzTrigRelationSupport Require Import PureEval.
From PidTotalTiltSupport Require Import AttitudeEntry.
Import ListNotations.
Open Scope Z_scope.

Definition memory_kept(m m':mem):Prop :=
 Ple(Mem.nextblock m)(Mem.nextblock m') /\
 forall b ofs k p,Mem.perm m b ofs k p ->Mem.perm m' b ofs k p.
Lemma memory_kept_refl m:memory_kept m m.
Proof. split;[apply Ple_refl|intros;assumption]. Qed.
Lemma memory_kept_trans m m' m'':memory_kept m m'->memory_kept m' m''->memory_kept m m''.
Proof. intros[A B][C D];split;[eapply Ple_trans;eauto|intros;apply D,B;assumption]. Qed.
Lemma store_kept c m b ofs v m':Mem.store c m b ofs v=Some m'->memory_kept m m'.
Proof.
 intros ST;split;[rewrite(Mem.nextblock_store _ _ _ _ _ _ ST);apply Pos.le_refl|].
 intros;eapply Mem.perm_store_1;eauto.
Qed.
Lemma storev_kept c m addr v m':Mem.storev c m addr v=Some m'->memory_kept m m'.
Proof. intros ST;destruct addr;cbn[Mem.storev]in ST;try discriminate;destruct(zle(Ptrofs.unsigned i+size_chunk c)Ptrofs.modulus);try discriminate;eapply store_kept;exact ST. Qed.
Lemma storebytes_kept m b ofs bytes m':Mem.storebytes m b ofs bytes=Some m'->memory_kept m m'.
Proof.
 intros ST;split;[rewrite(Mem.nextblock_storebytes _ _ _ _ _ ST);apply Pos.le_refl|].
 intros;eapply Mem.perm_storebytes_1;eauto.
Qed.
Lemma alloc_kept m lo hi m' b:Mem.alloc m lo hi=(m',b)->memory_kept m m'.
Proof.
 intros A;split;[rewrite(Mem.nextblock_alloc _ _ _ _ _ A);apply Ple_succ|].
 intros;eapply Mem.perm_alloc_1;eauto.
Qed.
Lemma assign_kept ge ty m b ofs bf v t m' v':
 assign_loc ge ty m b ofs bf v t m' v'->memory_kept m m'.
Proof.
 intros A;inversion A;subst;eauto using storev_kept,storebytes_kept.
 - match goal with V:volatile_store _ _ _ _ _ _ _ _|-_=>inversion V;subst;eauto using storev_kept,memory_kept_refl end.
 - match goal with B:store_bitfield _ _ _ _ _ _ _ _ _ _|-_=>inversion B;subst;eauto using storev_kept end.
Qed.
Lemma bind_kept ge e m ps vs m':bind_parameters ge e m ps vs m'->memory_kept m m'.
Proof. induction 1;eauto using memory_kept_refl,memory_kept_trans,assign_kept. Qed.
Lemma rred_kept ge a m t a' m':
 no_builtin a=true->rred ge a m t a' m'->memory_kept m m'.
Proof. intros NB RR;inversion RR;subst;cbn[no_builtin]in NB;try discriminate;eauto using memory_kept_refl,assign_kept. Qed.

Definition env_fresh(base:mem)(e:env):Prop :=forall id b ty,e!id=Some(b,ty)->~Mem.valid_block base b.
Fixpoint kont_fresh(base:mem)(k:cont):Prop :=
 match k with
 |Kstop=>True
 |Kcall _ e _ _ k=>env_fresh base e /\kont_fresh base k
 |Kdo k|Kseq _ k|Kifthenelse _ _ k|Kwhile1 _ _ k|Kwhile2 _ _ k
 |Kdowhile1 _ _ k|Kdowhile2 _ _ k|Kfor2 _ _ _ k|Kfor3 _ _ _ k|Kfor4 _ _ _ k
 |Kswitch1 _ k|Kswitch2 k|Kreturn k=>kont_fresh base k end.
Lemma fresh_call_cont base k:kont_fresh base k->kont_fresh base(call_cont k).
Proof. induction k;cbn;tauto. Qed.
Lemma valid_earlier base m b:Ple(Mem.nextblock base)(Mem.nextblock m)->Mem.valid_block base b->Mem.valid_block m b.
Proof. unfold Mem.valid_block;intros LE LT;eapply Pos.lt_le_trans;eauto. Qed.
Lemma set_fresh base e id b ty:
 env_fresh base e->~Mem.valid_block base b->env_fresh base(PTree.set id(b,ty)e).
Proof.
 intros EF FB id' b' ty' LOOK;rewrite PTree.gsspec in LOOK.
 destruct(peq id' id);[inversion LOOK;subst;exact FB|eapply EF;eauto].
Qed.
Lemma allocations_kept_fresh ge e m vars e' m' base:
 alloc_variables ge e m vars e' m'->
 Ple(Mem.nextblock base)(Mem.nextblock m)->env_fresh base e->
 memory_kept m m' /\env_fresh base e'.
Proof.
 intros A;induction A;intros LE EF.
 - split;[apply memory_kept_refl|exact EF].
 - pose proof(alloc_kept _ _ _ _ _ H)as KA.
   assert(L1:Ple(Mem.nextblock base)(Mem.nextblock m1))by(eapply Pos.le_trans;[exact LE|exact(proj1 KA)]).
   assert(FB:~Mem.valid_block base b1).
   { intro VB;eapply Mem.fresh_block_alloc;[exact H|eapply valid_earlier;eauto]. }
   destruct(IHA L1(set_fresh _ _ _ _ _ EF FB))as[KB EB].
   split;[eapply memory_kept_trans;eauto|exact EB].
Qed.

Definition old_memory_kept(base m:mem):Prop :=
 Ple(Mem.nextblock base)(Mem.nextblock m) /\
 forall b ofs p,Mem.perm base b ofs Cur p->Mem.perm m b ofs Cur p.
Lemma old_kept_trans base m m':old_memory_kept base m->memory_kept m m'->old_memory_kept base m'.
Proof. intros[A B][C D];split;[eapply Ple_trans;eauto|intros;apply D,B;assumption]. Qed.
Lemma old_free_environment ge base e m m':
 old_memory_kept base m->env_fresh base e->
 Mem.free_list m(blocks_of_env ge e)=Some m'->old_memory_kept base m'.
Proof.
 intros[LE KEEP] EF FREE.
 pose proof(entry_free_environment_frame base ge e m m' FREE EF)as FR.
 split;[eapply Pos.le_trans;[exact LE|apply(Mem.unchanged_on_nextblock _ _ _ FR)]|].
 intros b ofs p P;eapply Mem.perm_unchanged_on;[exact FR| |apply KEEP;exact P].
 eapply Mem.perm_valid_block;exact P.
Qed.

Definition state_memory(s:Csem.state):option mem :=
 match s with State _ _ _ _ m|ExprState _ _ _ _ m|Callstate _ _ _ m|Returnstate _ _ m=>Some m|Stuckstate=>None end.
Definition stack_invariant(base:mem)(s:Csem.state):Prop :=
 match s with
 |State _ _ k e m|ExprState _ _ k e m=>env_fresh base e /\kont_fresh base k /\old_memory_kept base m
 |Callstate _ _ k m|Returnstate _ k m=>kont_fresh base k /\old_memory_kept base m
 |Stuckstate=>True end.
Definition administrative_safe(s:Csem.state):Prop :=
 match s with
 |ExprState _ a _ _ _=>no_builtin a=true
 |Callstate(External _ _ _ _) _ _ _=>False
 |State _(Sgoto _) _ _ _=>False
 |_=>True end.

Lemma stack_step ge base s t s':
 stack_invariant base s->administrative_safe s->Csem.step ge s t s'->stack_invariant base s'.
Proof.
 intros INV SAFE[ES|SS].
 - inversion ES;subst;cbn[stack_invariant kont_fresh administrative_safe]in INV,SAFE|-*.
   + match goal with L:lred _ _ _ _ _ _|-_=>destruct(pure_lred _ _ _ _ _ _ L)as[MM REST];subst;exact INV end.
   + destruct INV as[EF[KF OLD]];split;[exact EF|]. split;[exact KF|].
     eapply old_kept_trans;[exact OLD|]. eapply rred_kept;[|eassumption].
     eapply context_no_builtin;[eassumption|exact SAFE].
   + tauto.
   + exact I.
 - inversion SS;subst;cbn[stack_invariant kont_fresh administrative_safe]in INV,SAFE|-*;try tauto;try contradiction.
   all: try solve[destruct INV as[EF[KF OLD]];split;[auto using fresh_call_cont|eapply old_free_environment;eauto]].
   destruct INV as[KF OLD].
   match goal with AV:alloc_variables ?gg empty_env ?mi ?vars ?ee ?ma|-_=>
    destruct(allocations_kept_fresh gg empty_env mi vars ee ma base AV(proj1 OLD)
     ltac:(intros id b ty LOOK;discriminate))as[KA EF] end.
   split;[exact EF|]. split;[exact KF|].
   eapply old_kept_trans;[exact OLD|]. eapply memory_kept_trans;[exact KA|].
   eapply bind_kept;eassumption.
Qed.

Lemma stack_star ge base s t s':star Csem.step ge s t s'->
 stack_invariant base s ->
 (forall u reached,star Csem.step ge s u reached->administrative_safe reached)->
 stack_invariant base s'.
Proof.
 intros PATH;induction PATH;intros INV SAFE.
 - exact INV.
 - apply IHPATH.
   + eapply stack_step;[exact INV|apply(SAFE E0);constructor|exact H].
   + intros u reached MORE;apply(SAFE(t1**u)reached).
     eapply star_trans;[apply star_one;exact H|exact MORE|reflexivity].
Qed.

Theorem all_reachable_initial_permissions ge f args base:
 (forall t reached,star Csem.step ge(Callstate(Internal f)args Kstop base)t reached->administrative_safe reached)->
 forall t reached m,star Csem.step ge(Callstate(Internal f)args Kstop base)t reached->
 state_memory reached=Some m ->
 forall b ofs p,Mem.perm base b ofs Cur p->Mem.perm m b ofs Cur p.
Proof.
 intros SAFE t reached m PATH MEM.
 assert(INIT:stack_invariant base(Callstate(Internal f)args Kstop base)).
 { split;[exact I|]. split;[apply Ple_refl|intros;assumption]. }
 pose proof(stack_star ge base _ _ _ PATH INIT SAFE)as INV.
 destruct reached;cbn[state_memory]in MEM;try discriminate;inversion MEM;subst;
 cbn[stack_invariant old_memory_kept]in INV;firstorder.
Qed.
Print Assumptions all_reachable_initial_permissions.


Corollary all_reachable_initial_range ge f args base b lo hi p:
 (forall t reached,star Csem.step ge(Callstate(Internal f)args Kstop base)t reached->administrative_safe reached)->
 Mem.range_perm base b lo hi Cur p ->
 forall t reached m,star Csem.step ge(Callstate(Internal f)args Kstop base)t reached->
 state_memory reached=Some m ->Mem.range_perm m b lo hi Cur p.
Proof.
 intros SAFE RANGE t reached m PATH MEM ofs B.
 eapply all_reachable_initial_permissions;[exact SAFE|exact PATH|exact MEM|apply RANGE;exact B].
Qed.
Print Assumptions all_reachable_initial_range.

Definition memory_restricted(m m':mem):Prop:=Ple(Mem.nextblock m)(Mem.nextblock m')/\
 forall b ofs p,Mem.valid_block m b->Mem.perm m' b ofs Max p->Mem.perm m b ofs Max p.
Lemma restricted_refl m:memory_restricted m m.
Proof. split;[apply Ple_refl|intros;assumption]. Qed.
Lemma restricted_trans m m' m'':memory_restricted m m'->memory_restricted m' m''->memory_restricted m m''.
Proof.
 intros[LE A][LE' B];split;[eapply Ple_trans;eauto|].
 intros b ofs p VB P;apply A;[exact VB|apply B;[eapply valid_earlier;eauto|exact P]].
Qed.
Lemma store_restricted c m b ofs v m':Mem.store c m b ofs v=Some m'->memory_restricted m m'.
Proof. intros S;split;[exact(proj1(store_kept _ _ _ _ _ _ S))|intros;eapply Mem.perm_store_2;eauto]. Qed.
Lemma storev_restricted c m addr v m':Mem.storev c m addr v=Some m'->memory_restricted m m'.
Proof.
 intros ST;destruct addr;cbn[Mem.storev]in ST;try discriminate;
 destruct(zle(Ptrofs.unsigned i+size_chunk c)Ptrofs.modulus);try discriminate;eapply store_restricted;exact ST.
Qed.
Lemma storebytes_restricted m b ofs bytes m':Mem.storebytes m b ofs bytes=Some m'->memory_restricted m m'.
Proof. intros S;split;[exact(proj1(storebytes_kept _ _ _ _ _ S))|intros;eapply Mem.perm_storebytes_2;eauto]. Qed.
Lemma alloc_restricted m lo hi m' b:Mem.alloc m lo hi=(m',b)->memory_restricted m m'.
Proof.
 intros A;split;[exact(proj1(alloc_kept _ _ _ _ _ A))|].
 intros bx ofs p VB P;eapply Mem.perm_alloc_4;[exact A|exact P|].
 intro EQ;subst bx;eapply Mem.fresh_block_alloc;eauto.
Qed.
Lemma free_restricted m b lo hi m':Mem.free m b lo hi=Some m'->memory_restricted m m'.
Proof.
 intros F;split;[rewrite(Mem.nextblock_free _ _ _ _ _ F);apply Ple_refl|].
 intros;eapply Mem.perm_free_3;eauto.
Qed.
Lemma free_list_restricted m rs m':Mem.free_list m rs=Some m'->memory_restricted m m'.
Proof.
 revert m;induction rs as[|[[b lo]hi]rs IH];intros m F;cbn[Mem.free_list]in F.
 - inversion F;subst;apply restricted_refl.
 - destruct(Mem.free m b lo hi)as[mm|]eqn:F1;try discriminate.
   eapply restricted_trans;[eapply free_restricted;exact F1|apply IH;exact F].
Qed.
Lemma assign_restricted ge ty m b ofs bf v t m' v':
 assign_loc ge ty m b ofs bf v t m' v'->memory_restricted m m'.
Proof.
 intros A;inversion A;subst;eauto using storev_restricted,storebytes_restricted.
 - match goal with V:volatile_store _ _ _ _ _ _ _ _|-_=>inversion V;subst;eauto using storev_restricted,restricted_refl end.
 - match goal with B:store_bitfield _ _ _ _ _ _ _ _ _ _|-_=>inversion B;subst;eauto using storev_restricted end.
Qed.
Lemma bind_restricted ge e m ps vs m':bind_parameters ge e m ps vs m'->memory_restricted m m'.
Proof. induction 1;eauto using restricted_refl,restricted_trans,assign_restricted. Qed.
Lemma allocations_restricted ge e m vars e' m':alloc_variables ge e m vars e' m'->memory_restricted m m'.
Proof. induction 1;eauto using restricted_refl,restricted_trans,alloc_restricted. Qed.
Lemma rred_restricted ge a m t a' m':no_builtin a=true->rred ge a m t a' m'->memory_restricted m m'.
Proof. intros NB RR;inversion RR;subst;cbn[no_builtin]in NB;try discriminate;eauto using restricted_refl,assign_restricted. Qed.
Definition max_invariant(base:mem)(s:Csem.state):Prop:=match state_memory s with Some m=>memory_restricted base m|None=>True end.
Lemma max_step ge base s t s':max_invariant base s->administrative_safe s->Csem.step ge s t s'->max_invariant base s'.
Proof.
 intros INV SAFE[ES|SS].
 - inversion ES;subst;cbn[max_invariant state_memory administrative_safe]in INV,SAFE|-*.
   + match goal with L:lred _ _ _ _ _ _|-_=>destruct(pure_lred _ _ _ _ _ _ L)as[MM REST];subst;exact INV end.
   + eapply restricted_trans;[exact INV|]. eapply rred_restricted;[|eassumption].
     eapply context_no_builtin;[eassumption|exact SAFE].
   + exact INV.
   + exact I.
 - inversion SS;subst;cbn[max_invariant state_memory administrative_safe]in INV,SAFE|-*;try assumption;try contradiction.
   all: try solve[eapply restricted_trans;[exact INV|eapply free_list_restricted;eassumption]].
   eapply restricted_trans;[exact INV|]. eapply restricted_trans;[eapply allocations_restricted;eassumption|].
   eapply bind_restricted;eassumption.
Qed.
Lemma max_star ge base s t s':star Csem.step ge s t s'->max_invariant base s->
 (forall u reached,star Csem.step ge s u reached->administrative_safe reached)->max_invariant base s'.
Proof.
 intros PATH;induction PATH;intros INV SAFE;[exact INV|]. apply IHPATH.
 - eapply max_step;[exact INV|apply(SAFE E0);constructor|exact H].
 - intros u reached MORE;apply(SAFE(t1**u)reached).
   eapply star_trans;[apply star_one;exact H|exact MORE|reflexivity].
Qed.
Theorem all_reachable_initial_max_bound ge f args base:
 (forall t reached,star Csem.step ge(Callstate(Internal f)args Kstop base)t reached->administrative_safe reached)->
 forall t reached m,star Csem.step ge(Callstate(Internal f)args Kstop base)t reached->state_memory reached=Some m->
 forall b ofs p,Mem.valid_block base b->Mem.perm m b ofs Max p->Mem.perm base b ofs Max p.
Proof.
 intros SAFE t reached m PATH MEM.
 pose proof(max_star ge base _ _ _ PATH(restricted_refl base)SAFE)as INV.
 unfold max_invariant in INV;rewrite MEM in INV;exact(proj2 INV).
Qed.
Print Assumptions all_reachable_initial_max_bound.
