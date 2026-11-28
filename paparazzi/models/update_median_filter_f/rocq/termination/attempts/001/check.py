#!/usr/bin/env python3
from pathlib import Path
import json,hashlib,sys
a=Path(__file__).resolve().parent
root=Path(__file__).resolve().parents[7]
d=json.loads((a/"inputs.json").read_text())
for p,h in d["dependency_sha256"].items():
 q=Path(p) if Path(p).is_absolute() else root/p
 assert hashlib.sha256(q.read_bytes()).hexdigest()==h,p
v=json.loads((a/"evidence/goal-validation.json").read_text())
print("Exact inputs match; requested goal theorem/GoalBinding certificate absent; helper lemmas are not program or CBMC-ID proofs.")
sys.exit(2)
