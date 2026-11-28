From Stdlib Require Import List ZArith Reals.
From compcert Require Import Integers Floats AST Values Memory Csem Smallstep.
From FivePIDSupport Require Import Contract.
From FiveLPSupport Require Import Contract.
Import ListNotations.
Open Scope R_scope.
Definition Vec:=(R*R)%type.
Definition norm(v:Vec):R:=Rmax(Rabs(fst v))(Rabs(snd v)).
Definition distance(v w:Vec):R:=norm(fst v-fst w,snd v-snd w).
Definition actual_vector(s:Snapshot):Vec:=(real32(s 5%nat),real32(s 6%nat)).
Definition pcoef(s:Snapshot):R:= -real32(s 0%nat).
Definition qcoef(s:Snapshot):R:=real32(s 1%nat).
Definition reference_step(s:Snapshot)(v:Vec)(input:R):Vec:=
 (input+pcoef s*fst v-qcoef s*snd v,fst v).
Definition reference_output(s:Snapshot)(v:Vec)(input:R):R:=
 real32(s 2%nat)*fst(reference_step s v input)+real32(s 3%nat)*fst v+real32(s 4%nat)*snd v.
Fixpoint actual_state(initial:Snapshot)(input:nat->float32)(n:nat):Snapshot:=
 match n with O=>initial|S k=>lp_updated(actual_state initial input k)(input k)end.
Fixpoint reference_state(initial:Snapshot)(input:nat->float32)(n:nat):Vec:=
 match n with O=>actual_vector initial|S k=>reference_step initial(reference_state initial input k)(real32(input k))end.
Definition actual_output(initial:Snapshot)(input:nat->float32)(k:nat):float32:=lp_output(actual_state initial input k)(input k).
Definition ideal_output(initial:Snapshot)(input:nat->float32)(k:nat):R:=reference_output initial(reference_state initial input k)(real32(input k)).
Definition delta_state:R:=1/16.
Definition delta_output:R:=1/32.
Definition block_envelope(delta:R)(m:nat):R:=24*delta*(1-(7/8)^m).
Definition state_envelope(delta:R)(n:nat):R:=
 let G:=block_envelope delta(Nat.div n 3)in
 match Nat.modulo n 3 with O=>G|S O=>(13/10)*G+delta|_=>(13/10)*G+(23/10)*delta end.
Definition output_envelope(k:nat):R:=
 (1/8)*state_envelope delta_state(S k)+(3/8)*state_envelope delta_state k+delta_output.
Definition Admissible(initial:Snapshot)(input:nat->float32):Prop:=
 Coefficients initial/\Bounded(initial 5%nat)131072/\Bounded(initial 6%nat)131072/\
 (forall k,Bounded(input k)4096).
Inductive Driver(b:block)(p:ptrofs)(input:nat->float32):nat->mem->list val->mem->Prop:=
 |driver_zero:forall m,Driver b p input O m [] m
 |driver_step:forall n m before outputs v after,
   Driver b p input n m outputs before->
   LPReturns[Vptr b p;Vsingle(input n)]before v after->
   Driver b p input(S n)m(outputs++[v])after.
Definition Observed(initial:Snapshot)(input:nat->float32)(b:block)(p:ptrofs)(n:nat)(m:mem)(outputs:list val)(mf:mem):Prop:=
 LPMemory mf b p(actual_state initial input n)/\Frame m mf b p lp_dirty/\
 (forall bb,Mem.valid_block m bb->Mem.valid_block mf bb)/\
 length outputs=n/\
 Bounded(actual_state initial input n 5%nat)262144/\Bounded(actual_state initial input n 6%nat)262144/\
 distance(actual_vector(actual_state initial input n))(reference_state initial input n)<=state_envelope delta_state n/\
 distance(actual_vector(actual_state initial input n))(reference_state initial input n)<=17/8/\
 norm(reference_state initial input n)<=262144+17/8/\
 (forall k,(k<n)%nat->
 nth_error outputs k=Some(Vsingle(actual_output initial input k))/\
 Bounded(actual_output initial input k)142336/\
 Rabs(real32(actual_output initial input k)-ideal_output initial input k)<=output_envelope k/\
 Rabs(real32(actual_output initial input k)-ideal_output initial input k)<=35/32).
Definition ExecutionExists:Prop:=forall initial input b p m,
 Admissible initial input->LPMemory m b p initial->forall n,
 exists outputs mf,Driver b p input n m outputs mf/\Observed initial input b p n m outputs mf.
Definition EveryExecution:Prop:=forall initial input b p m,
 Admissible initial input->LPMemory m b p initial->forall n outputs mf,
 Driver b p input n m outputs mf->Observed initial input b p n m outputs mf.
Inductive Initialize(s:Snapshot)(b:block):nat->mem->mem->Prop:=
 |initialize_zero:forall m,Initialize s b O m m
 |initialize_step:forall j m before after,
   (j<7)%nat->Initialize s b j m before->
   Mem.store Mfloat32 before b(4*Z.of_nat j)%Z(Vsingle(s j))=Some after->
   Initialize s b(S j)m after.
Definition WitnessCoefficients(s:Snapshot):Prop:=
 real32(s 0%nat)= -241/256/\real32(s 1%nat)=85/256/\
 real32(s 2%nat)=25/256/\real32(s 3%nat)=25/128/\real32(s 4%nat)=25/256/\
 s 5%nat=Float32.zero/\s 6%nat=Float32.zero.
Definition Nonvacuity:Prop:=forall starting:mem,exists allocated b initialized s,
 Mem.alloc starting 0 28=(allocated,b)/\Initialize s b 7 allocated initialized/\
 LPMemory initialized b Ptrofs.zero s/\WitnessCoefficients s/\
 Admissible s(fun _=>Float32.zero)/\
 (forall input,(forall k,Bounded(input k)4096)->Admissible s input).
