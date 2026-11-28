#!/usr/bin/env python3
from pathlib import Path
import json,hashlib,sys
attempt=Path(__file__).resolve().parent
root=Path(__file__).resolve().parents[7]
case=attempt.parents[3]
index=json.loads((attempt/'inputs.json').read_text())
for name,digest in index['dependency_sha256'].items():
    path=Path(name) if Path(name).is_absolute() else root/name
    if not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest()!=digest:
        raise SystemExit('Changed/missing bound verification input: '+str(path))
gap=json.loads((case/'align/report/evidence/ultra-binding-audit.json').read_text())
validation=json.loads((attempt/'evidence/goal-validation.json').read_text())
if gap['full_call_coverage']!='gap':
    raise SystemExit('Prerequisite changed: create a new measured proof attempt; this historical attempt cannot be relabelled.')
print(json.dumps({'status':'blocked','bound_inputs':'matched','requested_goal_count':len(validation['goal_bindings']),'proved':0,'refuted_in_Rocq':0,'independent_kernel_goal_evidence':None,'reason':'Original VLA inverse and exact fabsf environment are not bound; no goal theorem or GoalBinding certificate exists. Statement-definition checks do not close these goals.'},indent=2))
sys.exit(2)
