From Stdlib Require Import Bool ZArith.
From compcert Require Import Integers Floats.
Open Scope Z_scope.

(** Observation-only arithmetic checks for the exact original CBMC trace's
    final bits. These are not an execution replay, memory proof or all-ID
    recheck; the missing inverse and harness correspondence remain open. *)
Definition observed_speed := Float32.of_bits (Int.repr 1073741824).
Definition observed_variance := Float32.of_bits (Int.repr 3229614080).
Definition interval_assertion :=
  andb (Float32.cmp Cge observed_speed Float32.zero)
       (Float32.cmp Cle observed_speed (Float32.of_bits (Int.repr 1065353216))).
Definition variance_assertion := Float32.cmp Cge observed_variance Float32.zero.

Theorem observed_speed_bits : Float32.to_bits observed_speed = Int.repr 1073741824.
Proof. vm_compute. reflexivity. Qed.
Theorem observed_variance_bits : Float32.to_bits observed_variance = Int.repr 3229614080.
Proof. vm_compute. reflexivity. Qed.
Theorem observed_interval_is_false : interval_assertion = false.
Proof. vm_compute. reflexivity. Qed.
Theorem observed_nonnegative_variance_is_false : variance_assertion = false.
Proof. vm_compute. reflexivity. Qed.

Print Assumptions observed_speed_bits.
Print Assumptions observed_variance_bits.
Print Assumptions observed_interval_is_false.
Print Assumptions observed_nonnegative_variance_is_false.
