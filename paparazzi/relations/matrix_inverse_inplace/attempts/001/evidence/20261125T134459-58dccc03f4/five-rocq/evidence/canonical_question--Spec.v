From Stdlib Require Import List String ZArith.
From compcert Require Import Integers Floats AST Values Memory Memdata Ctypes Csyntax Csem Smallstep.
From FiveShared.verification Require Import Obligations.
From FivePprzFloatMatInv2d Require Import Source Execution.
From FiveInv2Case Require Import Contract.
From FiveMatrixInplaceSupport Require Import Contract MathGuards.
Import ListNotations.
Local Open Scope Z_scope.
Definition Nonvacuity:Prop:=forall starting:mem,exists initialized src out ali wd wa ws,AllocatedHarness starting initialized src out ali wd wa ws/\HarnessCase initialized src out ali wd wa ws.
Definition CallTotal(alias:bool):Prop:=forall m bo bi po pi,Pre alias m bo bi po pi->exists mf,
 Returns(Args bo bi po pi)m(Vint Int.zero)mf/\Post alias m mf bo po/\
 (forall v after,Returns(Args bo bi po pi)m v after->v=Vint Int.zero/\after=mf).
Definition DisjointCall:Prop:=CallTotal false.
Definition AliasedCall:Prop:=CallTotal true.
Definition NoError:Prop:=forall alias m bo bi po pi,Pre alias m bo bi po pi->no_error FivePprzFloatMatInv2d.Execution.ge(FivePprzFloatMatInv2d.Execution.entry(Args bo bi po pi)m).
Definition Termination:Prop:=forall args m,Acc(successor FivePprzFloatMatInv2d.Execution.ge)(FivePprzFloatMatInv2d.Execution.entry args m).
Definition RuntimeMath:Prop:=forall alias m bo bi po pi,Pre alias m bo bi po pi->forall t f a k e current,
 star Csem.step FivePprzFloatMatInv2d.Execution.ge(FivePprzFloatMatInv2d.Execution.entry(Args bo bi po pi)m)t(ExprState f a k e current)->fp_math_guarded FivePprzFloatMatInv2d.Execution.ge e current a.
Definition CopyObservation:Prop:=CopyChecks.
Definition Counterexample:Prop:=HarnessReplay.
Definition AddressChecks:Prop:=forall alias m bo bi po pi,Pre alias m bo bi po pi->forall i,0<=i<4->
 Vptr bo(Ptrofs.add po(Ptrofs.repr(4*i)))<>Vnullptr/\Vptr bi(Ptrofs.add pi(Ptrofs.repr(4*i)))<>Vnullptr/\
 Mem.valid_access m Mfloat32 bo(Ptrofs.unsigned po+4*i)Writable/\Mem.valid_access m Mfloat32 bi(Ptrofs.unsigned pi+4*i)Readable/\
 Ptrofs.unsigned(Ptrofs.add po(Ptrofs.repr(4*i)))=Ptrofs.unsigned po+4*i/\Ptrofs.unsigned(Ptrofs.add pi(Ptrofs.repr(4*i)))=Ptrofs.unsigned pi+4*i.
Inductive Kind:=Kmemory|Kmath|Kcopy|Kassert(n:nat).
Definition property_table:list(string*Kind):=[
 ("float_mat_inv_2d.pointer_arithmetic.1"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.2"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.3"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.4"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.5"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.6"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.1"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.2"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.3"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.4"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.5"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.6"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.7"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.8"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.9"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.10"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.11"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.12"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.7"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.8"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.9"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.10"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.11"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.12"%string,Kmemory);
 ("float_mat_inv_2d.NaN.1"%string,Kmath);
 ("float_mat_inv_2d.overflow.1"%string,Kmath);
 ("float_mat_inv_2d.pointer_arithmetic.13"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.14"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.15"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.16"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.17"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.18"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.13"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.14"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.15"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.16"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.17"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.18"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.19"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.20"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.21"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.22"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.23"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.24"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.19"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.20"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.21"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.22"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.23"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.24"%string,Kmemory);
 ("float_mat_inv_2d.NaN.2"%string,Kmath);
 ("float_mat_inv_2d.overflow.2"%string,Kmath);
 ("float_mat_inv_2d.NaN.3"%string,Kmath);
 ("float_mat_inv_2d.overflow.3"%string,Kmath);
 ("float_mat_inv_2d.pointer_arithmetic.25"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.26"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.27"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.28"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.29"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.30"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.25"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.26"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.27"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.28"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.29"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.30"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.31"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.32"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.33"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.34"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.35"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.36"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.31"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.32"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.33"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.34"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.35"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.36"%string,Kmemory);
 ("float_mat_inv_2d.float-division-by-zero.1"%string,Kmath);
 ("float_mat_inv_2d.NaN.4"%string,Kmath);
 ("float_mat_inv_2d.overflow.4"%string,Kmath);
 ("float_mat_inv_2d.pointer_arithmetic.37"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.38"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.39"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.40"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.41"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.42"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.37"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.38"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.39"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.40"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.41"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.42"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.43"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.44"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.45"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.46"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.47"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.48"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.43"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.44"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.45"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.46"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.47"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.48"%string,Kmemory);
 ("float_mat_inv_2d.float-division-by-zero.2"%string,Kmath);
 ("float_mat_inv_2d.NaN.5"%string,Kmath);
 ("float_mat_inv_2d.overflow.5"%string,Kmath);
 ("float_mat_inv_2d.pointer_arithmetic.49"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.50"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.51"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.52"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.53"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.54"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.49"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.50"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.51"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.52"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.53"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.54"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.55"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.56"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.57"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.58"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.59"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.60"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.55"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.56"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.57"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.58"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.59"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.60"%string,Kmemory);
 ("float_mat_inv_2d.float-division-by-zero.3"%string,Kmath);
 ("float_mat_inv_2d.NaN.6"%string,Kmath);
 ("float_mat_inv_2d.overflow.6"%string,Kmath);
 ("float_mat_inv_2d.pointer_arithmetic.61"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.62"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.63"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.64"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.65"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.66"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.61"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.62"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.63"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.64"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.65"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.66"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.67"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.68"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.69"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.70"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.71"%string,Kmemory);
 ("float_mat_inv_2d.pointer_arithmetic.72"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.67"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.68"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.69"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.70"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.71"%string,Kmemory);
 ("float_mat_inv_2d.pointer_dereference.72"%string,Kmemory);
 ("float_mat_inv_2d.float-division-by-zero.4"%string,Kmath);
 ("float_mat_inv_2d.NaN.7"%string,Kmath);
 ("float_mat_inv_2d.overflow.7"%string,Kmath);
 ("memcpy.pointer_arithmetic.1"%string,Kcopy);
 ("memcpy.pointer.1"%string,Kcopy);
 ("memcpy.pointer_arithmetic.2"%string,Kcopy);
 ("memcpy.pointer_arithmetic.3"%string,Kcopy);
 ("memcpy.pointer_arithmetic.4"%string,Kcopy);
 ("memcpy.pointer_arithmetic.5"%string,Kcopy);
 ("memcpy.pointer.2"%string,Kcopy);
 ("memcpy.pointer_arithmetic.6"%string,Kcopy);
 ("main.precondition_instance.1"%string,Kcopy);
 ("main.precondition_instance.2"%string,Kcopy);
 ("main.precondition_instance.3"%string,Kcopy);
 ("memcpy.pointer_arithmetic.7"%string,Kcopy);
 ("memcpy.pointer.3"%string,Kcopy);
 ("memcpy.pointer_arithmetic.8"%string,Kcopy);
 ("memcpy.pointer_arithmetic.9"%string,Kcopy);
 ("memcpy.pointer_arithmetic.10"%string,Kcopy);
 ("memcpy.pointer_arithmetic.11"%string,Kcopy);
 ("memcpy.pointer.4"%string,Kcopy);
 ("memcpy.pointer_arithmetic.12"%string,Kcopy);
 ("main.precondition_instance.4"%string,Kcopy);
 ("main.precondition_instance.5"%string,Kcopy);
 ("main.precondition_instance.6"%string,Kcopy);
 ("memcpy.pointer_arithmetic.13"%string,Kcopy);
 ("memcpy.pointer.5"%string,Kcopy);
 ("memcpy.pointer_arithmetic.14"%string,Kcopy);
 ("memcpy.pointer_arithmetic.15"%string,Kcopy);
 ("memcpy.pointer_arithmetic.16"%string,Kcopy);
 ("memcpy.pointer_arithmetic.17"%string,Kcopy);
 ("memcpy.pointer.6"%string,Kcopy);
 ("memcpy.pointer_arithmetic.18"%string,Kcopy);
 ("main.precondition_instance.7"%string,Kcopy);
 ("main.precondition_instance.8"%string,Kcopy);
 ("main.precondition_instance.9"%string,Kcopy);
 ("main.assertion.1"%string,(Kassert 1%nat));
 ("main.assertion.2"%string,(Kassert 2%nat));
 ("main.assertion.3"%string,(Kassert 3%nat));
 ("main.assertion.4"%string,(Kassert 4%nat));
 ("main.assertion.5"%string,(Kassert 5%nat));
 ("main.assertion.6"%string,(Kassert 6%nat))
].
Fixpoint lookup_property(id:string)(xs:list(string*Kind)):option Kind:=match xs with []=>None|(name,k)::rest=>if String.eqb id name then Some k else lookup_property id rest end.
Definition property_goal(id:string):Prop:=match lookup_property id property_table with
 |Some Kmemory=>NoError/\AddressChecks|Some Kmath=>RuntimeMath|Some Kcopy=>CopyObservation
 |Some(Kassert n)=>match n with 1%nat=>DisjointCall/\AliasedCall|2%nat|3%nat|4%nat|5%nat|6%nat=>Counterexample|_=>False end
 |None=>False end.
