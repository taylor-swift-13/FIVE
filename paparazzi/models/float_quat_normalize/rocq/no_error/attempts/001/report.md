# no_error: attempt 001

Proved FiveQuatNoError.Spec.NoError. For an initialized writable 16-byte FloatQuat object with nonwrapping offsets, every state reachable by original Csem can step or is a normal function return. All four fields are arbitrary binary32 including NaN/Inf. The proof allocates/binds/frees actual local memory, evaluates the concrete software helper, and composes all-order expression/assignment proof trees. domain_inhabited constructs a concrete zero quaternion memory witness.

Frozen [specification](../../problem/Spec.v), [proof](Proof.v), [reproducible checker](check.py), [exact goal validation](evidence/goal-validation.json), [independent kernel receipt](evidence/kernel-evidence.json), [input provenance](provenance.json), [runtime receipt](evidence/runtime-metadata.json), [recorded shared costs](costs.json).

Target: CompCert 3.17, x86-64 Linux LP64, little-endian, IEEE binary32 round-to-nearest ties-to-even. Entry/model namespace FiveQuatNormalize. Source/spec/import hashes are bound in provenance and the cold-build source index. Prepared C and explicit software sqrt binding are unchanged. Model byte observations use actual Mem.loadbytes/memval under the target representation. No assertion recheck or numerical normalization accuracy is claimed.

Method: fresh full 54-module compilation, exact typed GoalBinding and independent rocq check -silent. Development failures remain in immutable snapshots and raw command logs. The shared source-and-assumptions audit records theorem-specific stdout paths.

Inherited assumptions: ClassicalDedekindReals.sig_not_dec, ClassicalDedekindReals.sig_forall_dec, Classical_Prop.classic, FunctionalExtensionality.functional_extensionality_dep; source-semantic theorems also inherit Events.external_functions_sem and Events.inline_assembly_sem. Exact theorem-specific lists are retained in Print Assumptions stdout. No new target axiom or admit is used.

Actual actor: gpt-6.1-sol / high. Reference default: gpt-6.1-sol / medium. The observed runtime is not relabeled and no secondary agent ran. Proof/evidence format follows the model reference; default runtime-profile equality is reported separately from theorem acceptance.

Costs belong to one shared verification run, counted once across both attempts. Includes analysis, failures, compilation and kernel checking. Model-server memory is unobserved; GNU CPU and sampled tool-tree RSS cover launched proof tools. See costs.json for numbers, scope and audit.
