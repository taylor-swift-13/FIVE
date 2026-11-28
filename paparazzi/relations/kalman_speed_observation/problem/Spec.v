From Stdlib Require Import List ZArith QArith Bool String.
From compcert Require Import Coqlib Maps AST Integers Floats Values Memory Events Globalenvs Ctypes Csyntax Csyntaxdefs Csem Smallstep.
From FiveKalmanSpeed Require Import Source Execution.
From FiveKalmanSpeedSupport Require Import Replay.
Import ListNotations.
Open Scope Z_scope.
Module S := FiveKalmanSpeed.Source.
Module E := FiveKalmanSpeed.Execution.

Definition single_bits (bits:Z) := Vsingle (Float32.of_bits (Int.repr bits)).
Definition fzero := single_bits 0.
Definition fone := single_bits 1065353216.
Definition ftwo := single_bits 1073741824.
Definition ffour := single_bits 1082130432.
Definition fdt := single_bits 1006632960. (* exactly 1/128 *)
Definition global_memory := match Genv.init_mem S.prog with Some m=>m |None=>Mem.empty end.
Definition kalman_allocation := Mem.alloc global_memory 0 608.
Definition kalman_block := snd kalman_allocation.
Definition measurement_allocation := Mem.alloc (fst kalman_allocation) 0 12.
Definition measurement_block := snd measurement_allocation.
Definition raw_memory := fst measurement_allocation.
Definition setup_measurement : option mem :=
 match Mem.store Mfloat32 raw_memory measurement_block 0 fone with
 |Some m1=>match Mem.store Mfloat32 m1 measurement_block 4 fzero with
 |Some m2=>Mem.store Mfloat32 m2 measurement_block 8 fzero
 |None=>None end |None=>None end.
Definition initial_memory := match setup_measurement with Some m=>m|None=>Mem.empty end.
Definition init_start := Callstate (Internal S.f_simple_kinematic_kalman_init)
 [Vptr kalman_block Ptrofs.zero; fone;ffour;fzero;fone;fdt] Kstop initial_memory.
Definition speed_start m := Callstate (Internal S.f_simple_kinematic_kalman_update_speed)
 [Vptr kalman_block Ptrofs.zero;Vptr measurement_block Ptrofs.zero;Vint(Int.repr 3)] Kstop m.
Definition return_stop (s:Csem.state) := match s with Returnstate _ Kstop _=>true|_=>false end.
Definition external_stop (s:Csem.state) := match s with Callstate (External _ _ _ _) _ _ _=>true|_=>false end.
Definition init_run := Replay.drive E.ge 25000 return_stop init_start.
Definition prefix_run := match init_run with
 |Some(Returnstate _ Kstop m)=>Replay.drive E.ge 3000 external_stop (speed_start m)
 |_=>None end.

Definition scalar_bits (m:mem)(b:block)(ofs bits:Z):bool :=
 match Mem.load Mfloat32 m b ofs with
 |Some(Vsingle v)=>Int.eq(Float32.to_bits v)(Int.repr bits)|_=>false end.
Definition matrix_bits(m:mem)(b:block)(base:Z)(n:nat)(expected:nat->Z):bool :=
 forallb(fun i=>scalar_bits m b (base+4*Z.of_nat i)(expected i))(seq 0 n).
Definition diagonal_bits(n:nat)(diag:Z)(i:nat):Z :=
 if Nat.eqb (Nat.div i n)(Nat.modulo i n) then diag else 0.
Definition prior_bits(i:nat):Z :=
 if Nat.eqb(Nat.div i 6)(Nat.modulo i 6)
 then if Nat.even(Nat.div i 6) then 1065353216 else 1082130432 else 0.
Definition speed_h_bits(i:nat):Z :=
 if Nat.eqb(Nat.modulo i 6)(2*Nat.div i 6+1) then 1065353216 else 0.
Definition prefix_observation(s:Csem.state):bool :=
 match s with
 |Callstate _ args (Kcall _ e _ _ _) m=>
  match PTree.get S._S e with
  |Some(b,_)=>matrix_bits m b 0 9 (diagonal_bits 3 1073741824) &&
    matrix_bits m kalman_block 24 36 prior_bits &&
    matrix_bits m kalman_block 528 18 speed_h_bits &&
    scalar_bits m kalman_block 600 1065353216
  |_=>false end
 |_=>false end.

(** This is a reachable, exact binary32 memory observation before the first
 external callback. It does not assert a complete return through inversion. *)
Definition PrefixWitnessGoal : Prop :=
 exists mi final,
 star Csem.step E.ge init_start E0 (Returnstate Vundef Kstop mi) /\
 star Csem.step E.ge (speed_start mi) E0 final /\
 external_stop final=true /\ prefix_observation final=true.

(** Standard innovation covariance H P H^T + r I for the initialized 3D
 speed selector H[i,j]=1 precisely at j=2i+1. Integer arithmetic is exact. *)
Definition prior(i j:nat):Z :=
 if Nat.eqb i j then if Nat.even i then 1 else 4 else 0.
Definition speed_h(i j:nat):Z := if Nat.eqb j(2*i+1) then 1 else 0.
Definition sum6(f:nat->Z):Z := fold_right Z.add 0 (map f(seq 0 6)).
Definition standard_s(i j:nat):Z :=
 sum6(fun a=>sum6(fun b=>speed_h i a * prior a b * speed_h j b)) +
 if Nat.eqb i j then 1 else 0.
Definition StandardInnovationGoal : Prop :=
 forall i j, (i<3)%nat -> (j<3)%nat ->standard_s i j=if Nat.eqb i j then 5 else 0.
Definition InnovationDisagreementGoal : Prop :=
 PrefixWitnessGoal /\ standard_s 0 0=5 /\ (2:Z)<>standard_s 0 0.

(** Reference rational calculation, explicitly conditional on supplying an
 exact inverse to the algebra. It is separate from original C execution. *)
Definition correction(s:Q):Q := (4/s)%Q.
Definition corrected_variance(s:Q):Q := (4-(4/s)*4)%Q.
Definition ReferenceCorrectionGoal : Prop :=
 (correction 5 == 4#5)%Q /\ (corrected_variance 5 == 4#5)%Q /\
 (correction 2 == 2)%Q /\ (corrected_variance 2 == -4)%Q.
