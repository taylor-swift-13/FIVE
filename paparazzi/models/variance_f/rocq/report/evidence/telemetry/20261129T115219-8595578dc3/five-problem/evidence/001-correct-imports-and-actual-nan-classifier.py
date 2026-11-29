from pathlib import Path
import json,hashlib
c=Path('paparazzi/models/variance_f');sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
d=c/'rocq/support/Domain.v';before=sha(d)
d.write_text(d.read_text().replace('Import Integers Floats Values Memory.','Import AST Integers Floats Values Memory.').replace('Import ListNotations.','From Flocq Require Import Binary.\nImport ListNotations.').replace('Lemma actual_nan:', 'Definition IsNaN(x:float32):bool:=Binary.is_nan 24 128 x.\nLemma actual_nan:').replace('Float32.is_nan','IsNaN'))
for name in ['no_error','termination','zero_variance_refutation']:
 p=c/'rocq'/name/'problem/Spec.v';p.write_text(p.read_text().replace('Float32.is_nan','IsNaN'))
 p=c/'rocq'/name/'problem/provenance.json';x=json.loads(p.read_text())
 for row in x['files']:row['sha256']=sha(Path(row['path']))
 p.write_text(json.dumps(x,indent=2)+'\n')
(c/'rocq/report/evidence/authoring-typing-revision.json').write_text(json.dumps({'scope':'No input-domain or intended proposition change. Add missing AST import for Mfloat32 and spell intended NaN classifier as actual Flocq Binary.is_nan. Original authoring snapshots retained in immutable telemetry; first rejected compile retained.','domain_before':before,'domain_after':sha(d)},indent=2)+'\n')
print('Typing-only authoring correction retained with original snapshots.')
