from pathlib import Path
import json
p=Path('paparazzi/models/variance_f/rocq/support/build.py');p.write_text(p.read_text().replace("'compile',*flags","'compile','-time',*flags"))
p=Path('paparazzi/models/variance_f/rocq/report/evidence/development-compiler-intervention.json');p.write_text(json.dumps({'scope':'Development only','first_attempt':'GNU outer timeout retained; its CPU receipt unavailable','second_attempt':'Stopped exact rocqworker PID 1188932 after checking argv equals development/006/FiveVarianceProof/Expr.v; GNU recorder remained to collect result. Original source/code unchanged by stop.','next_attempt':'Per-tactic timeout and compiler -time diagnostics to locate expensive proof search.'},indent=2)+'\n')
