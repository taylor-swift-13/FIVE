From Stdlib Require Import List ZArith.
From compcert Require Import AST Values Memory Integers Floats.
From PaparazziMeanI.proof Require Import Obligations.
Import ListNotations.
Local Open Scope Z_scope.

(** Ordinary caller data, with no execution property assumed.  Empty input
    never requires any valid array block. Target pointer values include
    CompCert undefined pointers, all 64-bit integers, and arbitrary blocks. *)
Definition typed_arguments(args:list val)(m:mem):Prop :=
 exists p n, args=[p;Vint(Int.repr n)] /\ Val.has_type p AST.Tptr /\
 0<=n<=256 /\
 (n=0 \/ exists b ofs samples,
   p=Vptr b ofs /\ Z.of_nat(length samples)=n /\
   Ptrofs.unsigned ofs+4*n<=Ptrofs.modulus /\
   Forall(fun x=> -32768<=Int.signed x<=32768)samples /\
   forall k x,nth_error samples k=Some x ->
     Mem.load Mint32 m b(Ptrofs.unsigned ofs+4*Z.of_nat k)=Some(Vint x)).

Definition Goal:Prop := PaparazziMeanI.proof.Obligations.no_error_goal typed_arguments.
