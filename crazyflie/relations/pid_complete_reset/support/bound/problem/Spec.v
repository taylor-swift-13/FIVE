From Stdlib Require Import List String ZArith.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Csyntax Csyntaxdefs Csem Smallstep.
From FivePIDSupport Require Import Contract.
From PprzTrigRelationSupport Require Import Total.
Require FivePIDFiltered.Spec FivePIDFilteredSupport.Contract FivePIDFilteredSupport.Cycles.
Require FivePIDResetSupport.Contract FiveCrazyflieFilterResetC.Source FiveCrazyflieFilterResetC.Execution.
Import ListNotations.
Module F := FivePIDFiltered.Spec.
Module FC := FivePIDFilteredSupport.Contract.
Module CY := FivePIDFilteredSupport.Cycles.
Module RC := FivePIDResetSupport.Contract.
Module FS := FiveCrazyflieFilterResetC.Source.
Module FE := FiveCrazyflieFilterResetC.Execution.
Local Open Scope Z_scope.
Definition pi32 := Float32.of_bits(Int.repr 1078530011).
Definition one32 := Float32.of_bits(Int.repr 1065353216).
Definition two32 := Float32.of_bits(Int.repr 1073741824).
Definition four32 := Float32.of_bits(Int.repr 1082130432).
Definition angle(sample cutoff:float32):float32 := Float32.div pi32(Float32.div sample cutoff).
(* Exact binary32 numerical specification of the frozen five_trig.h Horner expressions.
   This is a pure output specification; execution uses the generated Csyntax AST. *)
Definition f32(z:Z):float32 := Float32.of_bits(Int.repr z).
Definition sq32(x:float32):float32 := Float32.mul x x.
Definition tan32(x:float32):float32 :=
 let x2:=sq32 x in
 let t9:=Float32.mul x2(f32 1018374052) in
 let t7:=Float32.add(f32 1029508561)t9 in
 let t5:=Float32.add(f32 1040746633)(Float32.mul x2 t7) in
 let t3:=Float32.add(f32 1051372203)(Float32.mul x2 t5) in
 Float32.add x(Float32.mul(Float32.mul x x2)t3).
Definition cos32(x:float32):float32 :=
 let x2:=sq32 x in
 let c10:=Float32.mul x2(Float32.neg(f32 882111102)) in
 let c8:=Float32.add(f32 936381697)c10 in
 let c6:=Float32.add(Float32.neg(f32 985008993))(Float32.mul x2 c8) in
 let c4:=Float32.add(f32 1026206379)(Float32.mul x2 c6) in
 let c2:=Float32.add(Float32.neg(f32 1056964608))(Float32.mul x2 c4) in
 Float32.add one32(Float32.mul x2 c2).
Definition NumericalBinding(sample cutoff:float32)(T C:float32->float32):Prop :=
 T=tan32 /\ C=cos32.
Lemma numerical_binding:forall sample cutoff,NumericalBinding sample cutoff tan32 cos32.
Proof. intros;split;reflexivity. Qed.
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
(* Source bridge to the actual frozen C-math configuration. *)
Definition SourceJoin:Prop := forall T C sample cutoff actual s b p m,
 NumericalBinding sample cutoff T C->Positive cutoff->Object m b p s->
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
 NumericalBinding sample cutoff T C->Positive cutoff->OldHistories s t->Object ma ba pa s->Object mb bb pb t->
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

(* Public selected-configuration targets have no library/interface premise. *)
Definition ClosedSourceJoin:Prop := forall sample cutoff actual s b p m,
 Positive cutoff->Object m b p s->
 (exists mf,Protocol b p actual sample cutoff m mf /\ FC.PidMemory mf b p(initialized s actual sample cutoff tan32 cos32)) /\
 (forall mf,Protocol b p actual sample cutoff m mf->FC.PidMemory mf b p(initialized s actual sample cutoff tan32 cos32)).
Definition ClosedHistoryIndependence:Prop := forall sample cutoff actual s t ba pa bb pb ma mb,
 Positive cutoff->OldHistories s t->Object ma ba pa s->Object mb bb pb t->
 forall r y,F.Admissible(initialized s actual sample cutoff tan32 cos32)r y->forall n,
 (exists ra rb fa fb values,Protocol ba pa actual sample cutoff ma ra /\ Protocol bb pb actual sample cutoff mb rb /\
 F.Driver ba pa r y n ra fa values /\ F.Driver bb pb r y n rb fb values) /\
 (forall ra rb fa fb va vb,Protocol ba pa actual sample cutoff ma ra->Protocol bb pb actual sample cutoff mb rb->
 F.Driver ba pa r y n ra fa va->F.Driver bb pb r y n rb fb vb->
 OutputWords va=OutputWords vb /\
 FC.PidMemory fa ba pa(F.actual_state(initialized s actual sample cutoff tan32 cos32)r y n) /\
 FC.PidMemory fb bb pb(F.actual_state(initialized s actual sample cutoff tan32 cos32)r y n) /\
 Frame ra fa ba pa(0::FC.dirty) /\ Frame rb fb bb pb(0::FC.dirty)).
