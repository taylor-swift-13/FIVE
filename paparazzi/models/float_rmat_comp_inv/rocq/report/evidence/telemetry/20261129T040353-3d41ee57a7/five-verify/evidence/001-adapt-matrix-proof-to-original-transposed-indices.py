
from pathlib import Path
import json,hashlib,re
root=Path.cwd();c=root/'paparazzi/models/float_rmat_comp_inv';ref=root/'paparazzi/models/float_rmat_comp';d=c/'rocq/support';d.mkdir()
def adapt(s):
 s=s.replace('float_rmat_comp','float_rmat_comp_inv').replace('FiveRmatComp','FiveRmatCompInv')
 # Source parameter roles: output m_a2b; first input m_a2c.
 s=s.replace('QS._m_a2c','QS.__OUTPUT_PLACEHOLDER').replace('QS._m_a2b','QS._m_a2c').replace('QS.__OUTPUT_PLACEHOLDER','QS._m_a2b')
 return s
for p in sorted((ref/'rocq/support').glob('*.v')):(d/p.name).write_text(adapt(p.read_text()))
for fn in ['build.py','checker.py']:(d/fn).write_text(adapt((ref/'rocq/support'/fn).read_text()))
for n in ['no_error','termination']:
 a=c/'rocq'/n/'attempts/001';a.mkdir(parents=True)
 for fn in ['Proof.v','check.py']:(a/fn).write_text(adapt((ref/'rocq'/n/'attempts/001'/fn).read_text()))
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
for stage in ['prepare','cbmc','align']:
 h=json.loads((c/stage/'handoff.json').read_text());assert h['status']=='passed'
 for row in h['outputs']:assert sha(c/row['path'])==row['sha256']
for n in ['no_error','termination']:
 for row in json.loads((c/'rocq'/n/'problem/provenance.json').read_text())['files']:assert sha(root/row['path'])==row['sha256']
ex=json.loads((c/'prepare/extraction.json').read_text())
u=c/'prepare/report/evidence/upstream/sw/airborne/math'
s=(u/'pprz_algebra_float.c').read_text();a=s.index('void float_rmat_comp_inv(');b=s.index('\n}',a)+2;body=s[a:b]
assert hashlib.sha256(body.encode()).hexdigest()==ex['definitions']['float_rmat_comp_inv']
assert body in(c/'prepare/source/float_rmat_comp_inv.c').read_text()
typ=re.search(r'struct FloatRMat\s*\{.*?\};',(u/'pprz_algebra_float.h').read_text(),re.S).group()
assert hashlib.sha256(typ.encode()).hexdigest()==ex['types']['FloatRMat'];assert typ in(c/'prepare/source/matrix_types.h').read_text()
audit={'status':'passed','prepared_c_sha256':sha(c/'prepare/source/float_rmat_comp_inv.c'),'original_definition_sha256':ex['definitions']['float_rmat_comp_inv'],'original_body_unchanged':True,'original_type_unchanged':True,'source_modifications':[],'runtime_call_closure':['float_rmat_comp_inv'],'external_calls':[],'source_parameter_roles':{'output':'m_a2b','first_input':'m_a2c','second_input':'m_b2c'},'scope':'All original transposed read indices, nine sequential stores and binary32 arithmetic preserved. No orthogonality or mathematical-inverse premise; original model domain unrestricted.'}
(c/'rocq/report/evidence').mkdir(parents=True,exist_ok=True)
(c/'rocq/report/evidence/source-scope-audit.json').write_text(json.dumps(audit,indent=2)+'\n')
print(json.dumps({'support_files':[p.name for p in d.iterdir()],'source_sha256':audit['prepared_c_sha256'],'parameters':audit['source_parameter_roles']}))
