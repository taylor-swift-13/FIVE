
from pathlib import Path
import json
c=Path('paparazzi/models/float_quat_derivative_lagrange')
for name,goal in [('no_error','NoError'),('termination','AllSuccessorsTerminate')]:
 d=c/'rocq'/name/'problem'
 (d/'status.json').write_text(json.dumps({'schema':'five-proof-problem/1','status':'pending','active_attempt':None,'specification':'Spec.v','requested_goals':[goal]},indent=2)+'\n')
 (d/'report.md').write_text((d/'statement.md').read_text()+'\n[Status](status.json), [shared costs](../../report/costs.json). The Spec.v hash was frozen in the problem-stage handoff before attempts; these publication metadata do not change its proposition.\n')
