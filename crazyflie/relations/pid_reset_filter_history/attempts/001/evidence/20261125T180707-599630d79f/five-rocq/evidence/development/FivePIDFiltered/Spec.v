From Stdlib Require Import List String ZArith Reals.
From compcert Require Import Integers Floats AST Values Memory Memdata Ctypes Csyntax Csem Smallstep.
From FiveShared.verification Require Import Obligations.
From FivePIDSupport Require Import Contract.
From FiveLPSupport Require Import Contract.
From FivePIDReal Require Import Spec.
From FiveLPReal Require Import Spec.
From FivePIDFilteredSupport Require Import Contract.
From FivePIDRecheckSupport Require Import MathGuards.
Import ListNotations.
Local Open Scope R_scope.
Fixpoint actual_state(s:Snapshot)(r y:nat->float32)(n:nat):Snapshot:=match n with
 O=>s|S k=>filtered_updated(FivePIDReal.Spec.set_desired(actual_state s r y k)(r k))(y k)end.
Definition DReference(s:Snapshot)(y:nat->float32)(k:nat):R:= -(real32(y k)-FivePIDReal.Spec.previous s y k)/real32 h.
Fixpoint FilterReference(s:Snapshot)(y:nat->float32)(n:nat):FiveLPReal.Spec.Vec:=match n with
 O=>FiveLPReal.Spec.actual_vector(filter_view s)|S k=>FiveLPReal.Spec.reference_step(filter_view s)(FilterReference s y k)(DReference s y k)end.
Definition FReference(s:Snapshot)(y:nat->float32)(k:nat):R:=FiveLPReal.Spec.reference_output(filter_view s)(FilterReference s y k)(DReference s y k).
Definition UReference(s:Snapshot)(r y:nat->float32)(k:nat):R:=FivePIDReal.Spec.C 256(
 real32(s 5%nat)*(real32(r k)-real32(y k))+real32(s 7%nat)*FReference s y k+
 real32(s 6%nat)*FivePIDReal.Spec.IReference s r y(S k)+real32(s 8%nat)*real32(r k)).
Definition delta_combined:R:=65/1024.
Definition FilterEnvelope(k:nat):R:=(1/8)*FiveLPReal.Spec.state_envelope delta_combined(S k)+(3/8)*FiveLPReal.Spec.state_envelope delta_combined k+1/32.
Definition OutputEnvelope(s:Snapshot)(n:nat):R:=Rmin 512(Rabs(real32(s 6%nat))*FivePIDReal.Spec.IEnvelope n+Rabs(real32(s 7%nat))*(1137/1024)+1).
Definition Admissible(s:Snapshot)(r y:nat->float32):Prop:=FivePIDReal.Spec.Admissible s r y/\Coefficients(filter_view s)/\Bounded(s 21%nat)131072/\Bounded(s 22%nat)131072.
Definition NoError:Prop:=forall args m,FivePIDFilteredSupport.Contract.Precondition args m->no_error FiveCrazyfliePID.Execution.ge(FiveCrazyfliePID.Execution.entry args m).
Definition NormalCallSummary:Prop:=forall b p s y m,FivePIDFilteredSupport.Contract.PidMemory m b p s->FDomain s y->exists mf,
 FivePIDSupport.Contract.Returns[Vptr b p;Vsingle y;Vint Int.zero]m(Vsingle(filtered_output s y))mf/\
 FivePIDFilteredSupport.Contract.PidMemory mf b p(filtered_updated s y)/\Frame m mf b p FivePIDFilteredSupport.Contract.dirty/\(forall bb,Mem.valid_block m bb->Mem.valid_block mf bb).
Definition AllReturns:Prop:=forall b p s y m,FivePIDFilteredSupport.Contract.PidMemory m b p s->FDomain s y->forall v mf,
 FivePIDSupport.Contract.Returns[Vptr b p;Vsingle y;Vint Int.zero]m v mf->v=Vsingle(filtered_output s y)/\
 FivePIDFilteredSupport.Contract.PidMemory mf b p(filtered_updated s y)/\Frame m mf b p FivePIDFilteredSupport.Contract.dirty/\(forall bb,Mem.valid_block m bb->Mem.valid_block mf bb).
Definition Termination:Prop:=forall args m,Acc(fun next current=>exists t,Csem.step FiveCrazyfliePID.Execution.ge current t next)(FiveCrazyfliePID.Execution.entry args m).
Inductive Driver(b:block)(p:ptrofs)(r y:nat->float32):nat->mem->mem->list val->Prop:=
 |driver_zero:forall m,Driver b p r y O m m[]
 |driver_succ:forall n m0 before ms mf values v,Driver b p r y n m0 before values->
 Mem.store Mfloat32 before b(base p)(Vsingle(r n))=Some ms->
 FivePIDSupport.Contract.Returns[Vptr b p;Vsingle(y n);Vint Int.zero]ms v mf->Driver b p r y(S n)m0 mf(values++[v]).
Definition Observed(s:Snapshot)(r y:nat->float32)(n:nat)(b:block)(p:ptrofs)(m0 mf:mem)(values:list val):Prop:=
 FivePIDFilteredSupport.Contract.PidMemory mf b p(actual_state s r y n)/\
 Frame m0 mf b p(0%Z::FivePIDFilteredSupport.Contract.dirty)/\(forall bb,Mem.valid_block m0 bb->Mem.valid_block mf bb)/\List.length values=n/\
 Bounded(actual_state s r y n 3%nat)64/\Rabs(real32(actual_state s r y n 3%nat)-FivePIDReal.Spec.IReference s r y n)<=FivePIDReal.Spec.IEnvelope n/\
 Bounded(actual_state s r y n 21%nat)262144/\Bounded(actual_state s r y n 22%nat)262144/\
 FiveLPReal.Spec.distance(FiveLPReal.Spec.actual_vector(filter_view(actual_state s r y n)))(FilterReference s y n)<=FiveLPReal.Spec.state_envelope delta_combined n/\
 FiveLPReal.Spec.distance(FiveLPReal.Spec.actual_vector(filter_view(actual_state s r y n)))(FilterReference s y n)<=1105/512/\
 (forall k,(k<n)%nat->let current:=FivePIDReal.Spec.set_desired(actual_state s r y k)(r k)in
 nth_error values k=Some(Vsingle(filtered_output current(y k)))/\Bounded(filtered_output current(y k))256/\
 Rabs(real32(filtered_derivative current(y k))-FReference s y k)<=FilterEnvelope k/\
 Rabs(real32(filtered_derivative current(y k))-FReference s y k)<=1137/1024/\
 Rabs(real32(filtered_output current(y k))-UReference s r y k)<=OutputEnvelope s(S k)).
Definition ExecutionExists:Prop:=forall s r y b p m0,Admissible s r y->FivePIDFilteredSupport.Contract.PidMemory m0 b p s->forall n,
 exists mf values,Driver b p r y n m0 mf values/\Observed s r y n b p m0 mf values.
Definition EveryExecution:Prop:=forall s r y b p m0,Admissible s r y->FivePIDFilteredSupport.Contract.PidMemory m0 b p s->forall n mf values,
 Driver b p r y n m0 mf values->Observed s r y n b p m0 mf values.
Inductive Initialize(s:Snapshot)(b:block):nat->mem->mem->Prop:=
 |initialize_zero:forall m,Initialize s b O m m
 |initialize_step:forall j m before after,(j<23)%nat->Initialize s b j m before->Mem.store Mfloat32 before b(4*Z.of_nat j)%Z(Vsingle(s j))=Some after->Initialize s b(S j)m after.
Definition Nonvacuity:Prop:=forall starting:mem,exists allocated b flagged initialized s,
 Mem.alloc starting 0 96=(allocated,b)/\Mem.store Mbool allocated b 92(Vint Int.one)=Some flagged/\Initialize s b 23 flagged initialized/\
 FivePIDFilteredSupport.Contract.PidMemory initialized b Ptrofs.zero s/\FiveLPReal.Spec.WitnessCoefficients(filter_view s)/\real32(s 6%nat)=1/\real32(s 7%nat)=1/\
 Admissible s(fun _=>Float32.zero)(fun _=>Float32.zero)/\
 (forall r y,(forall k,Bounded(r k)16/\Bounded(y k)16)->Admissible s r y).
Fixpoint source_tail(n:nat)(st:statement):statement:=match n,st with O,_=>st|S k,Ssequence _ rest=>source_tail k rest|_,_=>Sskip end.
Definition head(f:function)(n:nat):statement:=match source_tail n(fn_body f)with Ssequence a _=>a|a=>a end.
Definition yes(st:statement):statement:=match st with Sifthenelse _ a _=>a|_=>Sskip end.
Definition no(st:statement):statement:=match st with Sifthenelse _ _ a=>a|_=>Sskip end.
Definition pid_statements:list statement:=map(fun n=>source_tail n(fn_body FiveCrazyfliePID.Source.f_pidUpdate))(seq 0 20)++map(head FiveCrazyfliePID.Source.f_pidUpdate)(seq 0 20)++[Sskip;yes(head FiveCrazyfliePID.Source.f_pidUpdate 7);yes(head FiveCrazyfliePID.Source.f_pidUpdate 12);yes(head FiveCrazyfliePID.Source.f_pidUpdate 17)].
Definition lp_statements:list statement:=map(fun n=>source_tail n(fn_body FiveCrazyfliePID.Source.f_lpf2pApply))(seq 0 6)++map(head FiveCrazyfliePID.Source.f_lpf2pApply)(seq 0 6)++[Sskip].
Definition helpers:list function:=[FiveCrazyfliePID.Source.f___FLOAT_BITS;FiveCrazyfliePID.Source.f_fminf;FiveCrazyfliePID.Source.f_fmaxf;FiveCrazyfliePID.Source.f_constrain].
Definition SourceControl(st:Csem.state):Prop:=match st with
 |State f code _ _ _=>(f=FiveCrazyfliePID.Source.f_pidUpdate/\In code pid_statements)\/(f=FiveCrazyfliePID.Source.f_lpf2pApply/\In code lp_statements)\/In f helpers
 |ExprState f a _ e m=>In f(FiveCrazyfliePID.Source.f_pidUpdate::FiveCrazyfliePID.Source.f_lpf2pApply::helpers)/\(f=FiveCrazyfliePID.Source.f_pidUpdate\/f=FiveCrazyfliePID.Source.f_lpf2pApply->fp_math_guarded FiveCrazyfliePID.Execution.ge e m a)
 |Callstate(Internal f)_ _ _=>In f(FiveCrazyfliePID.Source.f_pidUpdate::FiveCrazyfliePID.Source.f_lpf2pApply::helpers)
 |Callstate(External _ _ _ _)_ _ _=>False|Returnstate _ _ _=>True|Stuckstate=>False end.
Definition RuntimeSourceControl:Prop:=forall args m,FivePIDFilteredSupport.Contract.Precondition args m->forall t st,star Csem.step FiveCrazyfliePID.Execution.ge(FiveCrazyfliePID.Execution.entry args m)t st->SourceControl st.
Definition Wrapper112(m:mem)(b:block):Prop:=Mem.range_perm m b 0 112 Cur Writable.
Definition LoopSafety:Prop:=forall m b before,Wrapper112 m b->Wrapper112 m before->forall j,(0<=j<112)%Z->(0<=j<18446744073709551616)%Z/\Int64.unsigned(Int64.repr j)=j/\Mem.valid_block m b/\Mem.valid_block m before/\Mem.valid_access m Mint8unsigned b j Readable/\Mem.valid_access m Mint8unsigned before j Writable.
Definition Field(m:mem)(b:block)(p:ptrofs)(j:nat)(P:float32->Prop):Prop:=exists z,Mem.load Mfloat32 m b(base p+float_offset j)%Z=Some(Vsingle z)/\P z.
Definition Assertion(k:nat):Prop:=forall b p s y m,FivePIDFilteredSupport.Contract.PidMemory m b p s->FDomain s y->Bounded(s 21%nat)131072->Bounded(s 22%nat)131072->forall v mf,
 FivePIDSupport.Contract.Returns[Vptr b p;Vsingle y;Vint Int.zero]m v mf->match k with
 |1%nat=>exists z,v=Vsingle z/\finite32 z
 |2%nat=>Field mf b p 1%nat finite32/\Field mf b p 4%nat finite32/\Field mf b p 3%nat finite32
 |3%nat=>Field mf b p 9%nat finite32/\Field mf b p 11%nat finite32/\Field mf b p 10%nat finite32/\Field mf b p 12%nat finite32
 |4%nat=>Field mf b p 1%nat(fun z=>Bounded z 32)
 |5%nat=>Field mf b p 4%nat(fun z=>Bounded z 131072)
 |6%nat=>Field mf b p 3%nat(fun z=>Bounded z 64)
 |7%nat=>exists z,v=Vsingle z/\Bounded z 256
 |8%nat=>Field mf b p 2%nat(fun z=>Float32.to_bits z=Float32.to_bits y)
 |9%nat=>Frame m mf b p FivePIDFilteredSupport.Contract.dirty
 |10%nat=>Field mf b p 21%nat finite32/\Field mf b p 22%nat finite32
 |11%nat=>Field mf b p 21%nat(fun z=>Bounded z 262144)
 |_=>False end.
Inductive Kind:=Kpointer|Ksource|Kloop|Kassert(n:nat).
Definition property_table:list(string*Kind):=[
 ("lpf2pApply.pointer_dereference.1"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.2"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.3"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.4"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.5"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.6"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.7"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.8"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.9"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.10"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.11"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.12"%string,Kpointer);
 ("lpf2pApply.NaN.1"%string,Ksource);
 ("lpf2pApply.overflow.1"%string,Ksource);
 ("lpf2pApply.NaN.2"%string,Ksource);
 ("lpf2pApply.overflow.2"%string,Ksource);
 ("lpf2pApply.pointer_dereference.13"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.14"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.15"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.16"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.17"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.18"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.19"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.20"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.21"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.22"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.23"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.24"%string,Kpointer);
 ("lpf2pApply.NaN.3"%string,Ksource);
 ("lpf2pApply.overflow.3"%string,Ksource);
 ("lpf2pApply.NaN.4"%string,Ksource);
 ("lpf2pApply.overflow.4"%string,Ksource);
 ("lpf2pApply.pointer_dereference.25"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.26"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.27"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.28"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.29"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.30"%string,Kpointer);
 ("lpf2pApply.NaN.5"%string,Ksource);
 ("lpf2pApply.overflow.5"%string,Ksource);
 ("lpf2pApply.pointer_dereference.31"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.32"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.33"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.34"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.35"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.36"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.37"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.38"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.39"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.40"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.41"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.42"%string,Kpointer);
 ("lpf2pApply.NaN.6"%string,Ksource);
 ("lpf2pApply.overflow.6"%string,Ksource);
 ("lpf2pApply.NaN.7"%string,Ksource);
 ("lpf2pApply.overflow.7"%string,Ksource);
 ("lpf2pApply.pointer_dereference.43"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.44"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.45"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.46"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.47"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.48"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.49"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.50"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.51"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.52"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.53"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.54"%string,Kpointer);
 ("lpf2pApply.NaN.8"%string,Ksource);
 ("lpf2pApply.overflow.8"%string,Ksource);
 ("lpf2pApply.NaN.9"%string,Ksource);
 ("lpf2pApply.overflow.9"%string,Ksource);
 ("lpf2pApply.pointer_dereference.55"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.56"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.57"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.58"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.59"%string,Kpointer);
 ("lpf2pApply.pointer_dereference.60"%string,Kpointer);
 ("main.array_bounds.1"%string,Kloop);
 ("main.pointer_arithmetic.1"%string,Kloop);
 ("main.pointer_arithmetic.2"%string,Kloop);
 ("main.pointer_dereference.1"%string,Kloop);
 ("main.pointer_dereference.2"%string,Kloop);
 ("main.assertion.1"%string,(Kassert 1%nat));
 ("main.assertion.2"%string,(Kassert 2%nat));
 ("main.assertion.3"%string,(Kassert 3%nat));
 ("main.assertion.4"%string,(Kassert 4%nat));
 ("main.assertion.5"%string,(Kassert 5%nat));
 ("main.assertion.6"%string,(Kassert 6%nat));
 ("main.assertion.7"%string,(Kassert 7%nat));
 ("main.assertion.8"%string,(Kassert 8%nat));
 ("main.pointer_arithmetic.3"%string,Kloop);
 ("main.pointer_arithmetic.4"%string,Kloop);
 ("main.pointer_dereference.3"%string,Kloop);
 ("main.pointer_dereference.4"%string,Kloop);
 ("main.array_bounds.2"%string,Kloop);
 ("main.assertion.9"%string,(Kassert 9%nat));
 ("main.assertion.10"%string,(Kassert 10%nat));
 ("main.assertion.11"%string,(Kassert 11%nat));
 ("pidUpdate.pointer_dereference.1"%string,Kpointer);
 ("pidUpdate.pointer_dereference.2"%string,Kpointer);
 ("pidUpdate.pointer_dereference.3"%string,Kpointer);
 ("pidUpdate.pointer_dereference.4"%string,Kpointer);
 ("pidUpdate.pointer_dereference.5"%string,Kpointer);
 ("pidUpdate.pointer_dereference.6"%string,Kpointer);
 ("pidUpdate.pointer_dereference.7"%string,Kpointer);
 ("pidUpdate.pointer_dereference.8"%string,Kpointer);
 ("pidUpdate.pointer_dereference.9"%string,Kpointer);
 ("pidUpdate.pointer_dereference.10"%string,Kpointer);
 ("pidUpdate.pointer_dereference.11"%string,Kpointer);
 ("pidUpdate.pointer_dereference.12"%string,Kpointer);
 ("pidUpdate.NaN.1"%string,Ksource);
 ("pidUpdate.overflow.1"%string,Ksource);
 ("pidUpdate.pointer_dereference.13"%string,Kpointer);
 ("pidUpdate.pointer_dereference.14"%string,Kpointer);
 ("pidUpdate.pointer_dereference.15"%string,Kpointer);
 ("pidUpdate.pointer_dereference.16"%string,Kpointer);
 ("pidUpdate.pointer_dereference.17"%string,Kpointer);
 ("pidUpdate.pointer_dereference.18"%string,Kpointer);
 ("pidUpdate.overflow.2"%string,Ksource);
 ("pidUpdate.pointer_dereference.19"%string,Kpointer);
 ("pidUpdate.pointer_dereference.20"%string,Kpointer);
 ("pidUpdate.pointer_dereference.21"%string,Kpointer);
 ("pidUpdate.pointer_dereference.22"%string,Kpointer);
 ("pidUpdate.pointer_dereference.23"%string,Kpointer);
 ("pidUpdate.pointer_dereference.24"%string,Kpointer);
 ("pidUpdate.overflow.3"%string,Ksource);
 ("pidUpdate.pointer_dereference.25"%string,Kpointer);
 ("pidUpdate.pointer_dereference.26"%string,Kpointer);
 ("pidUpdate.pointer_dereference.27"%string,Kpointer);
 ("pidUpdate.pointer_dereference.28"%string,Kpointer);
 ("pidUpdate.pointer_dereference.29"%string,Kpointer);
 ("pidUpdate.pointer_dereference.30"%string,Kpointer);
 ("pidUpdate.pointer_dereference.31"%string,Kpointer);
 ("pidUpdate.pointer_dereference.32"%string,Kpointer);
 ("pidUpdate.pointer_dereference.33"%string,Kpointer);
 ("pidUpdate.pointer_dereference.34"%string,Kpointer);
 ("pidUpdate.pointer_dereference.35"%string,Kpointer);
 ("pidUpdate.pointer_dereference.36"%string,Kpointer);
 ("pidUpdate.pointer_dereference.37"%string,Kpointer);
 ("pidUpdate.pointer_dereference.38"%string,Kpointer);
 ("pidUpdate.pointer_dereference.39"%string,Kpointer);
 ("pidUpdate.pointer_dereference.40"%string,Kpointer);
 ("pidUpdate.pointer_dereference.41"%string,Kpointer);
 ("pidUpdate.pointer_dereference.42"%string,Kpointer);
 ("pidUpdate.NaN.2"%string,Ksource);
 ("pidUpdate.overflow.4"%string,Ksource);
 ("pidUpdate.pointer_dereference.43"%string,Kpointer);
 ("pidUpdate.pointer_dereference.44"%string,Kpointer);
 ("pidUpdate.pointer_dereference.45"%string,Kpointer);
 ("pidUpdate.pointer_dereference.46"%string,Kpointer);
 ("pidUpdate.pointer_dereference.47"%string,Kpointer);
 ("pidUpdate.pointer_dereference.48"%string,Kpointer);
 ("pidUpdate.NaN.3"%string,Ksource);
 ("pidUpdate.overflow.5"%string,Ksource);
 ("pidUpdate.pointer_dereference.49"%string,Kpointer);
 ("pidUpdate.pointer_dereference.50"%string,Kpointer);
 ("pidUpdate.pointer_dereference.51"%string,Kpointer);
 ("pidUpdate.pointer_dereference.52"%string,Kpointer);
 ("pidUpdate.pointer_dereference.53"%string,Kpointer);
 ("pidUpdate.pointer_dereference.54"%string,Kpointer);
 ("pidUpdate.NaN.4"%string,Ksource);
 ("pidUpdate.overflow.6"%string,Ksource);
 ("pidUpdate.overflow.7"%string,Ksource);
 ("pidUpdate.overflow.8"%string,Ksource);
 ("pidUpdate.pointer_dereference.55"%string,Kpointer);
 ("pidUpdate.pointer_dereference.56"%string,Kpointer);
 ("pidUpdate.pointer_dereference.57"%string,Kpointer);
 ("pidUpdate.pointer_dereference.58"%string,Kpointer);
 ("pidUpdate.pointer_dereference.59"%string,Kpointer);
 ("pidUpdate.pointer_dereference.60"%string,Kpointer);
 ("pidUpdate.pointer_dereference.61"%string,Kpointer);
 ("pidUpdate.pointer_dereference.62"%string,Kpointer);
 ("pidUpdate.pointer_dereference.63"%string,Kpointer);
 ("pidUpdate.pointer_dereference.64"%string,Kpointer);
 ("pidUpdate.pointer_dereference.65"%string,Kpointer);
 ("pidUpdate.pointer_dereference.66"%string,Kpointer);
 ("pidUpdate.NaN.5"%string,Ksource);
 ("pidUpdate.overflow.9"%string,Ksource);
 ("pidUpdate.pointer_dereference.67"%string,Kpointer);
 ("pidUpdate.pointer_dereference.68"%string,Kpointer);
 ("pidUpdate.pointer_dereference.69"%string,Kpointer);
 ("pidUpdate.pointer_dereference.70"%string,Kpointer);
 ("pidUpdate.pointer_dereference.71"%string,Kpointer);
 ("pidUpdate.pointer_dereference.72"%string,Kpointer);
 ("pidUpdate.pointer_dereference.73"%string,Kpointer);
 ("pidUpdate.pointer_dereference.74"%string,Kpointer);
 ("pidUpdate.pointer_dereference.75"%string,Kpointer);
 ("pidUpdate.pointer_dereference.76"%string,Kpointer);
 ("pidUpdate.pointer_dereference.77"%string,Kpointer);
 ("pidUpdate.pointer_dereference.78"%string,Kpointer);
 ("pidUpdate.pointer_dereference.79"%string,Kpointer);
 ("pidUpdate.pointer_dereference.80"%string,Kpointer);
 ("pidUpdate.pointer_dereference.81"%string,Kpointer);
 ("pidUpdate.pointer_dereference.82"%string,Kpointer);
 ("pidUpdate.pointer_dereference.83"%string,Kpointer);
 ("pidUpdate.pointer_dereference.84"%string,Kpointer);
 ("pidUpdate.NaN.6"%string,Ksource);
 ("pidUpdate.overflow.10"%string,Ksource);
 ("pidUpdate.pointer_dereference.85"%string,Kpointer);
 ("pidUpdate.pointer_dereference.86"%string,Kpointer);
 ("pidUpdate.pointer_dereference.87"%string,Kpointer);
 ("pidUpdate.pointer_dereference.88"%string,Kpointer);
 ("pidUpdate.pointer_dereference.89"%string,Kpointer);
 ("pidUpdate.pointer_dereference.90"%string,Kpointer);
 ("pidUpdate.pointer_dereference.91"%string,Kpointer);
 ("pidUpdate.pointer_dereference.92"%string,Kpointer);
 ("pidUpdate.pointer_dereference.93"%string,Kpointer);
 ("pidUpdate.pointer_dereference.94"%string,Kpointer);
 ("pidUpdate.pointer_dereference.95"%string,Kpointer);
 ("pidUpdate.pointer_dereference.96"%string,Kpointer);
 ("pidUpdate.pointer_dereference.97"%string,Kpointer);
 ("pidUpdate.pointer_dereference.98"%string,Kpointer);
 ("pidUpdate.pointer_dereference.99"%string,Kpointer);
 ("pidUpdate.pointer_dereference.100"%string,Kpointer);
 ("pidUpdate.pointer_dereference.101"%string,Kpointer);
 ("pidUpdate.pointer_dereference.102"%string,Kpointer);
 ("pidUpdate.pointer_dereference.103"%string,Kpointer);
 ("pidUpdate.pointer_dereference.104"%string,Kpointer);
 ("pidUpdate.pointer_dereference.105"%string,Kpointer);
 ("pidUpdate.pointer_dereference.106"%string,Kpointer);
 ("pidUpdate.pointer_dereference.107"%string,Kpointer);
 ("pidUpdate.pointer_dereference.108"%string,Kpointer);
 ("pidUpdate.pointer_dereference.109"%string,Kpointer);
 ("pidUpdate.pointer_dereference.110"%string,Kpointer);
 ("pidUpdate.pointer_dereference.111"%string,Kpointer);
 ("pidUpdate.pointer_dereference.112"%string,Kpointer);
 ("pidUpdate.pointer_dereference.113"%string,Kpointer);
 ("pidUpdate.pointer_dereference.114"%string,Kpointer);
 ("pidUpdate.NaN.7"%string,Ksource);
 ("pidUpdate.overflow.11"%string,Ksource);
 ("pidUpdate.pointer_dereference.115"%string,Kpointer);
 ("pidUpdate.pointer_dereference.116"%string,Kpointer);
 ("pidUpdate.pointer_dereference.117"%string,Kpointer);
 ("pidUpdate.pointer_dereference.118"%string,Kpointer);
 ("pidUpdate.pointer_dereference.119"%string,Kpointer);
 ("pidUpdate.pointer_dereference.120"%string,Kpointer);
 ("pidUpdate.NaN.8"%string,Ksource);
 ("pidUpdate.overflow.12"%string,Ksource);
 ("pidUpdate.pointer_dereference.121"%string,Kpointer);
 ("pidUpdate.pointer_dereference.122"%string,Kpointer);
 ("pidUpdate.pointer_dereference.123"%string,Kpointer);
 ("pidUpdate.pointer_dereference.124"%string,Kpointer);
 ("pidUpdate.pointer_dereference.125"%string,Kpointer);
 ("pidUpdate.pointer_dereference.126"%string,Kpointer);
 ("pidUpdate.pointer_dereference.127"%string,Kpointer);
 ("pidUpdate.pointer_dereference.128"%string,Kpointer);
 ("pidUpdate.pointer_dereference.129"%string,Kpointer);
 ("pidUpdate.pointer_dereference.130"%string,Kpointer);
 ("pidUpdate.pointer_dereference.131"%string,Kpointer);
 ("pidUpdate.pointer_dereference.132"%string,Kpointer);
 ("pidUpdate.pointer_dereference.133"%string,Kpointer);
 ("pidUpdate.pointer_dereference.134"%string,Kpointer);
 ("pidUpdate.pointer_dereference.135"%string,Kpointer);
 ("pidUpdate.pointer_dereference.136"%string,Kpointer);
 ("pidUpdate.pointer_dereference.137"%string,Kpointer);
 ("pidUpdate.pointer_dereference.138"%string,Kpointer);
 ("pidUpdate.NaN.9"%string,Ksource);
 ("pidUpdate.overflow.13"%string,Ksource);
 ("pidUpdate.NaN.10"%string,Ksource);
 ("pidUpdate.overflow.14"%string,Ksource);
 ("pidUpdate.pointer_dereference.139"%string,Kpointer);
 ("pidUpdate.pointer_dereference.140"%string,Kpointer);
 ("pidUpdate.pointer_dereference.141"%string,Kpointer);
 ("pidUpdate.pointer_dereference.142"%string,Kpointer);
 ("pidUpdate.pointer_dereference.143"%string,Kpointer);
 ("pidUpdate.pointer_dereference.144"%string,Kpointer);
 ("pidUpdate.pointer_dereference.145"%string,Kpointer);
 ("pidUpdate.pointer_dereference.146"%string,Kpointer);
 ("pidUpdate.pointer_dereference.147"%string,Kpointer);
 ("pidUpdate.pointer_dereference.148"%string,Kpointer);
 ("pidUpdate.pointer_dereference.149"%string,Kpointer);
 ("pidUpdate.pointer_dereference.150"%string,Kpointer);
 ("pidUpdate.pointer_dereference.151"%string,Kpointer);
 ("pidUpdate.pointer_dereference.152"%string,Kpointer);
 ("pidUpdate.pointer_dereference.153"%string,Kpointer);
 ("pidUpdate.pointer_dereference.154"%string,Kpointer);
 ("pidUpdate.pointer_dereference.155"%string,Kpointer);
 ("pidUpdate.pointer_dereference.156"%string,Kpointer);
 ("pidUpdate.pointer_dereference.157"%string,Kpointer);
 ("pidUpdate.pointer_dereference.158"%string,Kpointer);
 ("pidUpdate.pointer_dereference.159"%string,Kpointer);
 ("pidUpdate.pointer_dereference.160"%string,Kpointer);
 ("pidUpdate.pointer_dereference.161"%string,Kpointer);
 ("pidUpdate.pointer_dereference.162"%string,Kpointer);
 ("pidUpdate.pointer_dereference.163"%string,Kpointer);
 ("pidUpdate.pointer_dereference.164"%string,Kpointer);
 ("pidUpdate.pointer_dereference.165"%string,Kpointer);
 ("pidUpdate.pointer_dereference.166"%string,Kpointer);
 ("pidUpdate.pointer_dereference.167"%string,Kpointer);
 ("pidUpdate.pointer_dereference.168"%string,Kpointer);
 ("pidUpdate.pointer_dereference.169"%string,Kpointer);
 ("pidUpdate.pointer_dereference.170"%string,Kpointer);
 ("pidUpdate.pointer_dereference.171"%string,Kpointer);
 ("pidUpdate.pointer_dereference.172"%string,Kpointer);
 ("pidUpdate.pointer_dereference.173"%string,Kpointer);
 ("pidUpdate.pointer_dereference.174"%string,Kpointer);
 ("pidUpdate.NaN.11"%string,Ksource);
 ("pidUpdate.overflow.15"%string,Ksource);
 ("pidUpdate.pointer_dereference.175"%string,Kpointer);
 ("pidUpdate.pointer_dereference.176"%string,Kpointer);
 ("pidUpdate.pointer_dereference.177"%string,Kpointer);
 ("pidUpdate.pointer_dereference.178"%string,Kpointer);
 ("pidUpdate.pointer_dereference.179"%string,Kpointer);
 ("pidUpdate.pointer_dereference.180"%string,Kpointer);
 ("pidUpdate.NaN.12"%string,Ksource);
 ("pidUpdate.overflow.16"%string,Ksource);
 ("pidUpdate.pointer_dereference.181"%string,Kpointer);
 ("pidUpdate.pointer_dereference.182"%string,Kpointer);
 ("pidUpdate.pointer_dereference.183"%string,Kpointer);
 ("pidUpdate.pointer_dereference.184"%string,Kpointer);
 ("pidUpdate.pointer_dereference.185"%string,Kpointer);
 ("pidUpdate.pointer_dereference.186"%string,Kpointer);
 ("pidUpdate.pointer_dereference.187"%string,Kpointer);
 ("pidUpdate.pointer_dereference.188"%string,Kpointer);
 ("pidUpdate.pointer_dereference.189"%string,Kpointer);
 ("pidUpdate.pointer_dereference.190"%string,Kpointer);
 ("pidUpdate.pointer_dereference.191"%string,Kpointer);
 ("pidUpdate.pointer_dereference.192"%string,Kpointer);
 ("pidUpdate.pointer_dereference.193"%string,Kpointer);
 ("pidUpdate.pointer_dereference.194"%string,Kpointer);
 ("pidUpdate.pointer_dereference.195"%string,Kpointer);
 ("pidUpdate.pointer_dereference.196"%string,Kpointer);
 ("pidUpdate.pointer_dereference.197"%string,Kpointer);
 ("pidUpdate.pointer_dereference.198"%string,Kpointer);
 ("pidUpdate.NaN.13"%string,Ksource);
 ("pidUpdate.overflow.17"%string,Ksource);
 ("pidUpdate.pointer_dereference.199"%string,Kpointer);
 ("pidUpdate.pointer_dereference.200"%string,Kpointer);
 ("pidUpdate.pointer_dereference.201"%string,Kpointer);
 ("pidUpdate.pointer_dereference.202"%string,Kpointer);
 ("pidUpdate.pointer_dereference.203"%string,Kpointer);
 ("pidUpdate.pointer_dereference.204"%string,Kpointer);
 ("pidUpdate.NaN.14"%string,Ksource);
 ("pidUpdate.overflow.18"%string,Ksource);
 ("pidUpdate.pointer_dereference.205"%string,Kpointer);
 ("pidUpdate.pointer_dereference.206"%string,Kpointer);
 ("pidUpdate.pointer_dereference.207"%string,Kpointer);
 ("pidUpdate.pointer_dereference.208"%string,Kpointer);
 ("pidUpdate.pointer_dereference.209"%string,Kpointer);
 ("pidUpdate.pointer_dereference.210"%string,Kpointer);
 ("pidUpdate.pointer_dereference.211"%string,Kpointer);
 ("pidUpdate.pointer_dereference.212"%string,Kpointer);
 ("pidUpdate.pointer_dereference.213"%string,Kpointer);
 ("pidUpdate.pointer_dereference.214"%string,Kpointer);
 ("pidUpdate.pointer_dereference.215"%string,Kpointer);
 ("pidUpdate.pointer_dereference.216"%string,Kpointer)
].
Fixpoint lookup_property(id:string)(table:list(string*Kind)):option Kind:=match table with []=>None|(name,k)::rest=>if String.eqb id name then Some k else lookup_property id rest end.
Definition property_goal(id:string):Prop:=match lookup_property id property_table with Some Kpointer=>NoError|Some Ksource=>RuntimeSourceControl|Some Kloop=>LoopSafety|Some(Kassert n)=>Assertion n|None=>False end.
