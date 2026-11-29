from pathlib import Path
p=Path('/home/yangfp/five/runs/20261129T041602-8b06834dd7/five-verify/evidence/063-audit-current-source-and-frozen-questions.py')
s=p.read_text().replace('float_quat_inv_comp_norm_shortest','float_quat_tilt_twist').replace('FiveQuatInvComp','FiveTiltTwist')
exec(compile(s,str(p),'exec'))
