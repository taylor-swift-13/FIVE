
from pathlib import Path
import hashlib,json,re
r=Path('/home/yangfp/five');case=r/'paparazzi/models/float_quat_normalize';src=case/'prepare/source';ev=case/'prepare/report/evidence'
sha=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest()
fl=(ev/'upstream/sw/airborne/math/pprz_algebra_float.h').read_text().splitlines(keepends=True)
alg=(ev/'upstream/sw/airborne/math/pprz_algebra.h').read_text().splitlines(keepends=True)
c=(src/'float_quat_normalize.c').read_text();typ=(src/'quat_types.h').read_text()
helper=''.join(fl[377:381]);entry=''.join(fl[382:392]);exposed=entry.replace('static inline void float_quat_normalize(','void float_quat_normalize(',1)
checks={'norm_helper_byte_identical':helper in c,'entry_body_byte_identical':exposed in c,'entry_only_linkage_change':exposed[exposed.index('{'):]==entry[entry.index('{'):],'struct_byte_identical':''.join(fl[62:68]) in typ,'square_macro_byte_identical':alg[47] in typ,'sqrt_binding_unchanged':sha(src/'five_sqrtf.c')=='ba19f7684dc74b1e279c00e57cb9afe974d3e904f849397c990e7b7f49b6918b','target_float_header_unchanged':sha(src/'float.h')==sha('/home/yangfp/.opam/five/lib/compcert/include/float.h'),'sqrt_redirect_explicit':'#define sqrtf five_sqrtf' in c,'no_added_input_assumptions':json.loads((src/'bindings.json').read_text())['input_restrictions_added']==[],'downstream_artifacts_absent':all(not any((case/d).iterdir()) for d in ['cbmc','align','rocq'])}
assert all(checks.values()),checks
files=[]
for p in sorted(src.iterdir()):
 if p.is_file():files.append({'path':str(p.relative_to(case)),'sha256':sha(p),'bytes':p.stat().st_size})
result={'schema':'five-prepare-source-validation/1','status':'passed','checks':checks,'files':files,'semantic_equivalence_proved':False,'preparation_only':True}
(ev/'source-validation.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps({'status':'passed','checks':checks,'source_file_count':len(files)},indent=2))
