From Stdlib Require Import List ZArith Reals.
From compcert Require Import AST Integers Values Memory Memdata Events Globalenvs Ctypes Csem Smallstep.
From FiveGuidanceEntry Require Import BigstepSupport.
Require PidPositionRunPos.Source PidTiltAttitude.Source PidTiltAttitude.Execution.
Require PidPositionTranslationSupport.MemoryLayout.
From PidTotalTiltSupport Require Import PIDDefinitions PIDSemantic AttitudeInitialMemory AttitudeEntry TotalTiltGeometry ReferenceLimiter.
Import ListNotations.
Open Scope Z_scope.
Module PS:=PidPositionRunPos.Source.
Module PM:=PidPositionTranslationSupport.MemoryLayout.
Module A:=PidTiltAttitude.Source.
Module X:=PidTiltAttitude.Execution.

(** Typed representation handoff between two independently allocated model
    memories. Each field is present on both sides and has the same int bits.
    This does not assert equality of padding or of unrelated global blocks. *)
Definition SameInt(source target:option val):Prop:=
 exists i,source=Some(Vint i) /\target=Some(Vint i).
Record Handoff(pm:mem)(ret:block)(am:mem)(bs sb:block):Prop:={
 handoff_tag:SameInt(PM.load_path Mint32 pm ret PM.sp_type[PS._type])(Mem.load Mint32 am bs 0);
 handoff_format:SameInt(PM.load_path Mint32 pm ret PM.sp_type[PS._format])(Mem.load Mint32 am bs 4);
 handoff_x:SameInt(PM.load_path Mint32 pm ret PM.sp_type[PS._sp;PS._ltp_i;PS._vect;PS._x])(Mem.load Mint32 am bs 8);
 handoff_y:SameInt(PM.load_path Mint32 pm ret PM.sp_type[PS._sp;PS._ltp_i;PS._vect;PS._y])(Mem.load Mint32 am bs 12);
 handoff_heading:SameInt(PM.load_path Mint32 pm ret PM.sp_type[PS._sp;PS._ltp_i;PS._heading])(Mem.load Mint32 am bs 16);
 handoff_orientation_status:SameInt(PM.load_global Mint8unsigned pm PS._state PM.state_type[PS._ned_to_body_orientation;PS._status])(Mem.load Mint8unsigned am sb 436);
 handoff_measured_yaw:SameInt(PM.load_global Mint32 pm PS._state PM.state_type[PS._ned_to_body_orientation;PS._eulers_i;PS._psi])(Mem.load Mint32 am sb 464)
}.

Definition PIDRun(pm0 pmf:mem)(gh ret:block):Prop:=
 SymmetricInput pm0 gh ret 2048 64 1 Int.zero /\
 RepeatedCalls gh ret 45728 pm0 pmf /\OrientationReady pmf /\
 (forall axis,In axis[PS._x;PS._y] ->PIDAxisObservation axis ret pmf integral_limit 2858).

Definition DownstreamPrepared(am:mem)(bo bs sb tb:block):Prop:=
 exists m0 m1 m2,
 Genv.init_mem A.prog=Some m0 /\Mem.alloc m0 0 12=(m1,bo) /\
 Mem.alloc m1 0 36=(m2,bs) /\apply_writes(attitude_writes bs sb)m2=Some am /\
 attitude_ready am bo bs sb tb.

Definition EulerObservation(m:mem)(bo:block)(phi theta psi:int):Prop:=
 Mem.load Mint32 m bo 0=Some(Vint phi) /\
 Mem.load Mint32 m bo 4=Some(Vint theta) /\
 Mem.load Mint32 m bo 8=Some(Vint psi).
Definition TiltOfEulerBits(phi theta:int):R:=
 total_tilt(angle_of_code(Int.signed phi))(angle_of_code(Int.signed theta)).

(** A real path through each unchanged source model, joined by the typed
    handoff. The geometric observation reads the actual returned Euler bits. *)
Definition ActualPipelineCounterexample:Prop:=
 exists pm0 pmf gh ret am bo bs sb tb mf phi theta psi,
 PIDRun pm0 pmf gh ret /\DownstreamPrepared am bo bs sb tb /\
 Handoff pmf ret am bs sb /\
 star Csem.step X.ge(X.entry[Vptr bo Ptrofs.zero;Vptr bs Ptrofs.zero]am)E0(Returnstate Vundef Kstop mf) /\
 Mem.loadbytes mf bo 0 12=Some entry_result_bytes /\
 EulerObservation mf bo phi theta psi /\
 phi=Int.repr 2857 /\theta=Int.repr(-2858) /\psi=Int.zero /\
 (PI/4<TiltOfEulerBits phi theta)%R /\access_preserved am mf /\
 Mem.unchanged_on(fun b _=>Mem.valid_block am b /\b<>bo)am mf.

Open Scope R_scope.
Definition SymbolicSufficientTiltCondition:Prop:=
 forall phi theta alpha:R,0<=alpha<=PI ->
 (total_tilt phi theta<=alpha <->cos alpha<=vertical_cosine phi theta) /\
 (Rabs phi+Rabs theta<=alpha ->total_tilt phi theta<=alpha) /\
 (forall b:R,0<=b ->b<=PI/2 ->b*b<=1-cos alpha ->
  -b<=phi<=b ->-b<=theta<=b ->total_tilt phi theta<=alpha).

(** Pure unbounded-Z policy applied to the already converted Euler codes.
    Machine-width safety of a replacement C implementation is a separate goal. *)
Record ReferencePolicyPostcondition(x y:Z):Prop:={
 reference_l1:(Z.abs(fst(reference_limit_45 x y))+Z.abs(snd(reference_limit_45 x y))<=3216)%Z;
 reference_tilt:total_tilt(angle_of_code(fst(reference_limit_45 x y)))
                          (angle_of_code(snd(reference_limit_45 x y)))<=PI/4;
 reference_preserves:(Z.abs x+Z.abs y<=3216)%Z ->reference_limit_45 x y=(x,y);
 reference_magnitude:(Z.abs(fst(reference_limit_45 x y))<=Z.abs x /\
                      Z.abs(snd(reference_limit_45 x y))<=Z.abs y)%Z;
 reference_signs:((0<=x)%Z ->(0<=fst(reference_limit_45 x y))%Z) /\
   ((x<=0)%Z ->(fst(reference_limit_45 x y)<=0)%Z) /\
   ((0<=y)%Z ->(0<=snd(reference_limit_45 x y))%Z) /\
   ((y<=0)%Z ->(snd(reference_limit_45 x y)<=0)%Z)
}.
Definition PostEulerReferenceLimiterSafety:Prop:=
 (forall x y:Z,ReferencePolicyPostcondition x y) /\
 reference_limit_45 2857 (-2858)=(1607,-1608)%Z.
