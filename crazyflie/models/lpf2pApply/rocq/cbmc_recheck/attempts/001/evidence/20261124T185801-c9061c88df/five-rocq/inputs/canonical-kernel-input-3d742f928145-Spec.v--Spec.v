From Stdlib Require Import List String ZArith Reals.
From compcert Require Import Integers Floats AST Values Memory Memdata Ctypes Csyntax Csem Smallstep.
From FiveShared.verification Require Import Obligations.
From FiveCrazyflieLPF2P Require Import Source Execution.
From FivePIDSupport Require Import Contract.
From FiveLPSupport Require Import Contract.
From FivePIDRecheckSupport Require Import MathGuards.
Import ListNotations.
Local Open Scope string_scope.
Local Open Scope Z_scope.
Fixpoint source_tail(n:nat)(st:statement):statement:=match n,st with O,_=>st|S k,Ssequence _ rest=>source_tail k rest|_,_=>Sskip end.
Definition head(n:nat):statement:=match source_tail n(fn_body FiveCrazyflieLPF2P.Source.f_lpf2pApply)with Ssequence a _=>a|a=>a end.
Definition allowed_statements:list statement:=map(fun n=>source_tail n(fn_body FiveCrazyflieLPF2P.Source.f_lpf2pApply))(seq 0 6)++map head(seq 0 6)++[Sskip].
Definition SourceControl(st:Csem.state):Prop:=match st with
 |State f code _ _ _=>(f=FiveCrazyflieLPF2P.Source.f_lpf2pApply/\In code allowed_statements)\/f=FiveCrazyflieLPF2P.Source.f___FLOAT_BITS
 |ExprState f a _ e m=>(f=FiveCrazyflieLPF2P.Source.f_lpf2pApply\/f=FiveCrazyflieLPF2P.Source.f___FLOAT_BITS)/\(f=FiveCrazyflieLPF2P.Source.f_lpf2pApply->fp_math_guarded FiveCrazyflieLPF2P.Execution.ge e m a)
 |Callstate(Internal f)_ _ _=>f=FiveCrazyflieLPF2P.Source.f_lpf2pApply\/f=FiveCrazyflieLPF2P.Source.f___FLOAT_BITS
 |Callstate(External _ _ _ _)_ _ _=>False
 |Returnstate _ _ _=>True|Stuckstate=>False end.
Definition RuntimeSourceControl:Prop:=forall args m,LPPrecondition args m->forall t st,star Csem.step FiveCrazyflieLPF2P.Execution.ge(FiveCrazyflieLPF2P.Execution.entry args m)t st->SourceControl st.
Definition PointerSafety:Prop:=forall args m,LPPrecondition args m->no_error FiveCrazyflieLPF2P.Execution.ge(FiveCrazyflieLPF2P.Execution.entry args m).
Definition Wrapper44(m:mem)(b:block):Prop:=Mem.range_perm m b 0 44 Cur Writable.
Definition LoopSafety:Prop:=forall m b before,Wrapper44 m b->Wrapper44 m before->forall j,
 0<=j<44->0<=j<18446744073709551616/\Int64.unsigned(Int64.repr j)=j/\
 Mem.valid_block m b/\Mem.valid_block m before/\Mem.valid_access m Mint8unsigned b j Readable/\Mem.valid_access m Mint8unsigned before j Writable.
Definition Field(m:mem)(b:block)(p:ptrofs)(j:nat)(P:float32->Prop):Prop:=exists z,Mem.load Mfloat32 m b(base p+float_offset j)=Some(Vsingle z)/\P z.
Definition Assertion(k:nat):Prop:=forall b p s x m,LPMemory m b p s->LPDomain s x->Bounded(s 5%nat)131072->Bounded(s 6%nat)131072->forall v mf,
 LPReturns[Vptr b p;Vsingle x]m v mf->match k with
 |1%nat=>exists z,v=Vsingle z/\finite32 z
 |2%nat=>exists z,v=Vsingle z/\Bounded z 131072
 |3%nat=>Field mf b p 5%nat finite32
 |4%nat=>Field mf b p 5%nat(fun z=>Bounded z 262144)
 |5%nat=>Field mf b p 6%nat(fun z=>Float32.to_bits z=Float32.to_bits(s 5%nat))
 |6%nat=>Frame m mf b p lp_dirty
 |_=>False end.
Inductive Kind:=Kpointer|Ksource|Kloop|Kassert(n:nat).
Definition property_table:list(string*Kind):=[
 ("lpf2pApply.pointer_dereference.1",Kpointer);
 ("lpf2pApply.pointer_dereference.2",Kpointer);
 ("lpf2pApply.pointer_dereference.3",Kpointer);
 ("lpf2pApply.pointer_dereference.4",Kpointer);
 ("lpf2pApply.pointer_dereference.5",Kpointer);
 ("lpf2pApply.pointer_dereference.6",Kpointer);
 ("lpf2pApply.pointer_dereference.7",Kpointer);
 ("lpf2pApply.pointer_dereference.8",Kpointer);
 ("lpf2pApply.pointer_dereference.9",Kpointer);
 ("lpf2pApply.pointer_dereference.10",Kpointer);
 ("lpf2pApply.pointer_dereference.11",Kpointer);
 ("lpf2pApply.pointer_dereference.12",Kpointer);
 ("lpf2pApply.NaN.1",Ksource);
 ("lpf2pApply.overflow.1",Ksource);
 ("lpf2pApply.NaN.2",Ksource);
 ("lpf2pApply.overflow.2",Ksource);
 ("lpf2pApply.pointer_dereference.13",Kpointer);
 ("lpf2pApply.pointer_dereference.14",Kpointer);
 ("lpf2pApply.pointer_dereference.15",Kpointer);
 ("lpf2pApply.pointer_dereference.16",Kpointer);
 ("lpf2pApply.pointer_dereference.17",Kpointer);
 ("lpf2pApply.pointer_dereference.18",Kpointer);
 ("lpf2pApply.pointer_dereference.19",Kpointer);
 ("lpf2pApply.pointer_dereference.20",Kpointer);
 ("lpf2pApply.pointer_dereference.21",Kpointer);
 ("lpf2pApply.pointer_dereference.22",Kpointer);
 ("lpf2pApply.pointer_dereference.23",Kpointer);
 ("lpf2pApply.pointer_dereference.24",Kpointer);
 ("lpf2pApply.NaN.3",Ksource);
 ("lpf2pApply.overflow.3",Ksource);
 ("lpf2pApply.NaN.4",Ksource);
 ("lpf2pApply.overflow.4",Ksource);
 ("lpf2pApply.pointer_dereference.25",Kpointer);
 ("lpf2pApply.pointer_dereference.26",Kpointer);
 ("lpf2pApply.pointer_dereference.27",Kpointer);
 ("lpf2pApply.pointer_dereference.28",Kpointer);
 ("lpf2pApply.pointer_dereference.29",Kpointer);
 ("lpf2pApply.pointer_dereference.30",Kpointer);
 ("lpf2pApply.NaN.5",Ksource);
 ("lpf2pApply.overflow.5",Ksource);
 ("lpf2pApply.pointer_dereference.31",Kpointer);
 ("lpf2pApply.pointer_dereference.32",Kpointer);
 ("lpf2pApply.pointer_dereference.33",Kpointer);
 ("lpf2pApply.pointer_dereference.34",Kpointer);
 ("lpf2pApply.pointer_dereference.35",Kpointer);
 ("lpf2pApply.pointer_dereference.36",Kpointer);
 ("lpf2pApply.pointer_dereference.37",Kpointer);
 ("lpf2pApply.pointer_dereference.38",Kpointer);
 ("lpf2pApply.pointer_dereference.39",Kpointer);
 ("lpf2pApply.pointer_dereference.40",Kpointer);
 ("lpf2pApply.pointer_dereference.41",Kpointer);
 ("lpf2pApply.pointer_dereference.42",Kpointer);
 ("lpf2pApply.NaN.6",Ksource);
 ("lpf2pApply.overflow.6",Ksource);
 ("lpf2pApply.NaN.7",Ksource);
 ("lpf2pApply.overflow.7",Ksource);
 ("lpf2pApply.pointer_dereference.43",Kpointer);
 ("lpf2pApply.pointer_dereference.44",Kpointer);
 ("lpf2pApply.pointer_dereference.45",Kpointer);
 ("lpf2pApply.pointer_dereference.46",Kpointer);
 ("lpf2pApply.pointer_dereference.47",Kpointer);
 ("lpf2pApply.pointer_dereference.48",Kpointer);
 ("lpf2pApply.pointer_dereference.49",Kpointer);
 ("lpf2pApply.pointer_dereference.50",Kpointer);
 ("lpf2pApply.pointer_dereference.51",Kpointer);
 ("lpf2pApply.pointer_dereference.52",Kpointer);
 ("lpf2pApply.pointer_dereference.53",Kpointer);
 ("lpf2pApply.pointer_dereference.54",Kpointer);
 ("lpf2pApply.NaN.8",Ksource);
 ("lpf2pApply.overflow.8",Ksource);
 ("lpf2pApply.NaN.9",Ksource);
 ("lpf2pApply.overflow.9",Ksource);
 ("lpf2pApply.pointer_dereference.55",Kpointer);
 ("lpf2pApply.pointer_dereference.56",Kpointer);
 ("lpf2pApply.pointer_dereference.57",Kpointer);
 ("lpf2pApply.pointer_dereference.58",Kpointer);
 ("lpf2pApply.pointer_dereference.59",Kpointer);
 ("lpf2pApply.pointer_dereference.60",Kpointer);
 ("main.pointer_arithmetic.1",Kloop);
 ("main.pointer_arithmetic.2",Kloop);
 ("main.pointer_dereference.1",Kloop);
 ("main.pointer_dereference.2",Kloop);
 ("main.array_bounds.1",Kloop);
 ("main.pointer_arithmetic.3",Kloop);
 ("main.pointer_arithmetic.4",Kloop);
 ("main.pointer_dereference.3",Kloop);
 ("main.pointer_dereference.4",Kloop);
 ("main.assertion.1",(Kassert 1%nat));
 ("main.assertion.2",(Kassert 2%nat));
 ("main.assertion.3",(Kassert 3%nat));
 ("main.assertion.4",(Kassert 4%nat));
 ("main.assertion.5",(Kassert 5%nat));
 ("main.pointer_arithmetic.5",Kloop);
 ("main.pointer_arithmetic.6",Kloop);
 ("main.pointer_dereference.5",Kloop);
 ("main.pointer_dereference.6",Kloop);
 ("main.array_bounds.2",Kloop);
 ("main.assertion.6",(Kassert 6%nat))
].
Fixpoint lookup_property(id:string)(table:list(string*Kind)):option Kind:=match table with []=>None|(name,k)::rest=>if String.eqb id name then Some k else lookup_property id rest end.
Definition property_goal(id:string):Prop:=match lookup_property id property_table with Some Kpointer=>PointerSafety|Some Ksource=>RuntimeSourceControl|Some Kloop=>LoopSafety|Some(Kassert n)=>Assertion n|None=>False end.
