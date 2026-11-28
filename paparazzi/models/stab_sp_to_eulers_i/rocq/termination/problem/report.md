# All-successor termination

The canonical question is `Spec.Goal`, the unchanged generated
`PidTiltAttitude.proof.Obligations.termination_goal` instantiated with the
same explicit inhabited warm precondition as the no-error problem.

It universally quantifies arguments and initial CompCert memory. The
precondition admits every original symbolic harness pair x,y in
[-2858,2858], with warm LTP integer tag 2, format 0, heading 0, cached
integer Euler status 2 and yaw 0, initialized trig table, valid separated
objects and the stated read/write permissions.

The target is `Acc` over every original CompCert Csem successor of the
actual generated `f_stab_sp_to_eulers_i` call. It has no execution fuel or
unrolling bound. All original model branches remain in Source.v; the
warm precondition proves which branch is reachable. Attempt 001 is the
current solution and records compilation, exact-goal binding and
independent kernel checking separately from the CBMC recheck problem.
