From FivePIDResetHistory Require Import Spec.
From FivePIDResetHistorySupport Require Import Contract Numerics Memory.
Theorem cross_model_bridge:Spec.CrossModelBridge.
Proof. intros m q H ma mb A B;destruct(reset_pair_post m q H ma mb A B)as[MA MB];split;[exact MA|split;[exact MB|split;apply initial_fdomain]]. Qed.
Print Assumptions cross_model_bridge.
