From Stdlib Require Import List String ZArith.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Csyntax Csyntaxdefs Csem Smallstep.
From FivePIDSupport Require Import Contract.
From PprzTrigRelationSupport Require Import Total.
Require FivePIDFiltered.Spec FivePIDFilteredSupport.Contract FivePIDFilteredSupport.Cycles.
Require FivePIDResetSupport.Contract FiveCrazyflieFilterReset.Source FiveCrazyflieFilterReset.Execution.
Import ListNotations.
Module F := FivePIDFiltered.Spec.
Module FC := FivePIDFilteredSupport.Contract.
Module CY := FivePIDFilteredSupport.Cycles.
Module RC := FivePIDResetSupport.Contract.
Module FS := FiveCrazyflieFilterReset.Source.
Module FE := FiveCrazyflieFilterReset.Execution.
Local Open Scope Z_scope.
Definition pi32 := Float32.of_bits(Int.repr 1078530011).
Definition one32 := Float32.of_bits(Int.repr 1065353216).
Definition two32 := Float32.of_bits(Int.repr 1073741824).
Definition four32 := Float32.of_bits(Int.repr 1082130432).
Definition angle(sample cutoff:float32):float32 := Float32.div pi32(Float32.div sample cutoff).
Definition math_signature := mksignature [AST.Xsingle] AST.Xsingle cc_default.
Definition math_external(name:string) := EF_external name math_signature.
Definition Allowed(sample cutoff:float32)(name:string)(x:float32):Prop :=
 (name="tanf"%string /\ x=angle sample cutoff) \/ (name="cosf"%string /\ x=Float32.div pi32 four32).
(* Explicit ideal, quiet, memory-pure call-site interface; NOT established for stock libm. *)
Definition MathInterface(sample cutoff:float32)(T C:float32->float32):Prop :=
 forall name x,Allowed sample cutoff name x->forall (ge:Senv.t)m tr v mf,
 external_call(math_external name)ge[Vsingle x]m tr v mf <->
 tr=E0 /\ v=Vsingle(if String.eqb name "tanf"%string then T x else C x) /\ mf=m.
(* Source-derived initialization SPECIFICATION, never a replacement execution model. *)
Definition ohm(T:float32->float32)(sample cutoff:float32):float32 := T(angle sample cutoff).
Definition cosine(C:float32->float32):float32 := C(Float32.div pi32 four32).
Definition denominator(T C:float32->float32)(sample cutoff:float32):float32 :=
 let o:=ohm T sample cutoff in Float32.add(Float32.add one32(Float32.mul(Float32.mul two32(cosine C))o))(Float32.mul o o).
Definition b0(T C:float32->float32)(sample cutoff:float32):float32 :=
 let o:=ohm T sample cutoff in Float32.div(Float32.mul o o)(denominator T C sample cutoff).
Definition a1(T C:float32->float32)(sample cutoff:float32):float32 :=
 let o:=ohm T sample cutoff in Float32.div(Float32.mul two32(Float32.sub(Float32.mul o o)one32))(denominator T C sample cutoff).
Definition a2(T C:float32->float32)(sample cutoff:float32):float32 :=
 let o:=ohm T sample cutoff in Float32.div(Float32.add(Float32.sub one32(Float32.mul(Float32.mul two32(cosine C))o))(Float32.mul o o))(denominator T C sample cutoff).
Definition initialized(s:Snapshot)(actual sample cutoff:float32)(T C:float32->float32)(j:nat):float32 :=
 match j with 1%nat=>Float32.zero|2%nat=>actual|3%nat=>Float32.zero|4%nat=>Float32.zero|
 16%nat=>a1 T C sample cutoff|17%nat=>a2 T C sample cutoff|18%nat=>b0 T C sample cutoff|
 19%nat=>Float32.mul two32(b0 T C sample cutoff)|20%nat=>b0 T C sample cutoff|
 21%nat=>Float32.zero|22%nat=>Float32.zero|_=>s j end.
Definition OldHistories(s t:Snapshot):Prop := forall j,
 ~In j [1%nat;2%nat;3%nat;4%nat;16%nat;17%nat;18%nat;19%nat;20%nat;21%nat;22%nat]->s j=t j.
Record Object(m:mem)(b:block)(p:ptrofs)(s:Snapshot):Prop := {
 object_memory:RC.ResetMemory m b p;
 object_fields:forall j,(j<23)%nat->Mem.load Mfloat32 m b(base p+float_offset j)=Some(Vsingle(s j))
}.
Definition FilterReturns(b:block)(p:ptrofs)(sample cutoff:float32)(enabled:bool)(m:mem)(v:val)(mf:mem):Prop :=
 exists tr,star Csem.step FE.ge(FE.entry[Vptr b p;Vsingle sample;Vsingle cutoff;Vint(if enabled then Int.one else Int.zero)]m)tr(Returnstate v Kstop mf).
Inductive Protocol(b:block)(p:ptrofs)(actual sample cutoff:float32):mem->mem->Prop :=
 |protocol:forall m mr mf vr vf,RC.Returns b p actual m vr mr->FilterReturns b p sample cutoff true mr vf mf->Protocol b p actual sample cutoff m mf.
Definition Positive(cutoff:float32):Prop := finite32 cutoff /\ Float32.cmp Cle cutoff Float32.zero=false.
(* Requested source bridge; this remains PENDING until proved over the actual source entry. *)
Definition SourceJoin:Prop := forall T C sample cutoff actual s b p m,
 MathInterface sample cutoff T C->Positive cutoff->Object m b p s->
 (exists mf,Protocol b p actual sample cutoff m mf /\ FC.PidMemory mf b p(initialized s actual sample cutoff T C)) /\
 (forall mf,Protocol b p actual sample cutoff m mf->FC.PidMemory mf b p(initialized s actual sample cutoff T C)).
Definition OutputWords(values:list val):list(option int) :=
 map(fun v=>match v with Vsingle z=>Some(Float32.to_bits z)|_=>None end)values.
Definition SameSnapshotContinuation:Prop := forall s r y ba pa bb pb ma mb,
 F.Admissible s r y->FC.PidMemory ma ba pa s->FC.PidMemory mb bb pb s->forall n,
 (exists fa fb values,F.Driver ba pa r y n ma fa values /\ F.Driver bb pb r y n mb fb values) /\
 (forall fa fb va vb,F.Driver ba pa r y n ma fa va->F.Driver bb pb r y n mb fb vb->
 va=vb /\ OutputWords va=OutputWords vb /\
 FC.PidMemory fa ba pa(F.actual_state s r y n) /\ FC.PidMemory fb bb pb(F.actual_state s r y n) /\
 Frame ma fa ba pa(0::FC.dirty) /\ Frame mb fb bb pb(0::FC.dirty)).
(* Main requested scope: arbitrary NATURAL n, shared bounded symbolic streams, and only INITIAL numerical admissibility. *)
Definition HistoryIndependence:Prop := forall T C sample cutoff actual s t ba pa bb pb ma mb,
 MathInterface sample cutoff T C->Positive cutoff->OldHistories s t->Object ma ba pa s->Object mb bb pb t->
 forall r y,F.Admissible(initialized s actual sample cutoff T C)r y->forall n,
 (exists ra rb fa fb values,Protocol ba pa actual sample cutoff ma ra /\ Protocol bb pb actual sample cutoff mb rb /\
 F.Driver ba pa r y n ra fa values /\ F.Driver bb pb r y n rb fb values) /\
 (forall ra rb fa fb va vb,Protocol ba pa actual sample cutoff ma ra->Protocol bb pb actual sample cutoff mb rb->
 F.Driver ba pa r y n ra fa va->F.Driver bb pb r y n rb fb vb->
 OutputWords va=OutputWords vb /\
 FC.PidMemory fa ba pa(F.actual_state(initialized s actual sample cutoff T C)r y n) /\
 FC.PidMemory fb bb pb(F.actual_state(initialized s actual sample cutoff T C)r y n) /\
 Frame ra fa ba pa(0::FC.dirty) /\ Frame rb fb bb pb(0::FC.dirty)).

Definition SpecificationErasure:Prop := forall s t actual sample cutoff T C,
 OldHistories s t->initialized s actual sample cutoff T C=initialized t actual sample cutoff T C.
Definition ExternalCallTotality:Prop := forall T C sample cutoff name x (ge:Csem.genv) k m Q,
 MathInterface sample cutoff T C->Allowed sample cutoff name x->
 Total.total ge Q(Returnstate(Vsingle(if String.eqb name "tanf"%string then T x else C x))k m)->
 Total.total ge Q(Callstate(External(math_external name)[tfloat]tfloat cc_default)[Vsingle x]k m).

(* Selected configuration revision 2026-11-26.
   The original stock-libm question above remains verbatim and conditional.
   The selected actual program uses prepare/source/five_trig.h in filterReset_cmath.
   These aliases are closed for that frozen C configuration; no stock-libm equivalence is asserted. *)
From Stdlib Require Import Reals.
Require FivePIDCompleteResetBound.Spec FivePIDCompleteResetBoundSupport.Initializer FivePIDCompleteResetBoundSupport.Witness.
Module Selected := FivePIDCompleteResetBound.Spec.
Definition SelectedClosedSourceJoin:Prop := FivePIDCompleteResetBound.Spec.ClosedSourceJoin.
Definition SelectedClosedHistoryIndependence:Prop := FivePIDCompleteResetBound.Spec.ClosedHistoryIndependence.
Definition SelectedSpecificationErasure:Prop := FivePIDCompleteResetBound.Spec.SpecificationErasure.
Definition SelectedSameSnapshotContinuation:Prop := FivePIDCompleteResetBound.Spec.SameSnapshotContinuation.
Definition SelectedSourceDelaySuffix:Prop := FivePIDCompleteResetBoundSupport.Initializer.DelaySuffixGoal.
Definition SelectedClosedNoError:Prop := forall m b p s sample cutoff,Selected.Object m b p s->Selected.Positive cutoff->
 FiveShared.verification.Obligations.no_error Selected.FE.ge(Selected.FE.entry(Vptr b p::Vsingle sample::Vsingle cutoff::Vint Int.one::nil)m).
Definition SelectedClosedTermination:Prop := forall m b p s sample cutoff,Selected.Object m b p s->Selected.Positive cutoff->
 FiveShared.verification.Obligations.terminates Selected.FE.ge(Selected.FE.entry(Vptr b p::Vsingle sample::Vsingle cutoff::Vint Int.one::nil)m).
Definition SelectedObjectNonvacuity:Prop := forall(original:mem)s,exists m b,Selected.Object m b Ptrofs.zero s.
Definition SelectedInitialNumericalNonvacuity:Prop := forall r y,(forall k,Bounded(r k)16%R/\Bounded(y k)16%R)->
 Selected.F.Admissible FivePIDCompleteResetBoundSupport.Witness.initial r y.
Definition SelectedConfiguredProtocolNonvacuity:Prop := forall(original:mem)s,
 Selected.OldHistories s FivePIDCompleteResetBoundSupport.Witness.seed->
 exists m b mf,Selected.Object m b Ptrofs.zero s /\
 Selected.Protocol b Ptrofs.zero Float32.zero FivePIDCompleteResetBoundSupport.Witness.sample128 FivePIDCompleteResetBoundSupport.Witness.cutoff16 m mf /\
 Selected.FC.PidMemory mf b Ptrofs.zero(Selected.initialized s Float32.zero FivePIDCompleteResetBoundSupport.Witness.sample128 FivePIDCompleteResetBoundSupport.Witness.cutoff16 Selected.tan32 Selected.cos32) /\
 (forall r y,(forall k,Bounded(r k)16%R/\Bounded(y k)16%R)->
 Selected.F.Admissible(Selected.initialized s Float32.zero FivePIDCompleteResetBoundSupport.Witness.sample128 FivePIDCompleteResetBoundSupport.Witness.cutoff16 Selected.tan32 Selected.cos32)r y).
