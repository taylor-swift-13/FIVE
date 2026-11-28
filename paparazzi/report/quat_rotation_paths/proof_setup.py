exec(open('paparazzi/report/quat_rotation_paths/stages.py').read().split("if __name__")[0])
D=R/'paparazzi/relations/quat_rotation_paths';(D/'problem').mkdir(parents=True,exist_ok=True);(D/'attempts/001/evidence').mkdir(parents=True,exist_ok=True);(D/'support').mkdir(exist_ok=True)
# Generic existing source-closure proof instantiated at each unchanged entry.
old=R/'paparazzi/models/get_first_order_low_pass/rocq/execution_correspondence'
for e,n in zip(ENTRIES,NAMES):
 C=case(e)
 for kind in ['no_error','termination','cbmc_recheck','execution_correspondence']:
  (C/'rocq'/kind/'problem').mkdir(parents=True,exist_ok=True);(C/'rocq'/kind/'attempts/001/evidence').mkdir(parents=True,exist_ok=True)
 repl=lambda s:s.replace('FiveLowpassGetExecutionCorrespondence',n+'Correspondence').replace('FiveLowpassGet',n).replace('f_get_first_order_low_pass','f_'+e)
 for fn in ['Closure.v','Spec.v']:(C/'rocq/execution_correspondence/problem'/fn).write_text(repl((old/'problem'/fn).read_text()))
 (C/'rocq/execution_correspondence/attempts/001/Proof.v').write_text(repl((old/'attempts/001/Proof.v').read_text()))
 (C/'rocq/termination/problem/Spec.v').write_text(f'''From Stdlib Require Import List.
From compcert Require Import Values Memory Csem.
From FiveShared.verification Require Import Obligations.
From {n} Require Import Source Execution.
Definition Termination : Prop := forall args m, Acc (successor Execution.ge) (Execution.entry args m).
''')
 (C/'rocq/termination/attempts/001/Proof.v').write_text(f'''From {n}Termination Require Import Spec.
From FiveLowpassSupport Require Import Straightline.
From FiveGuidanceAllOrder Require Import CallfreeExecution.
Theorem termination_proved : Spec.Termination.
Proof. intros args m;apply normal_all_successors_terminate;vm_compute;reflexivity. Qed.
Print Assumptions termination_proved.
''')
print('Proof skeletons generated; no theorem claimed until compilation/kernel checks.')
