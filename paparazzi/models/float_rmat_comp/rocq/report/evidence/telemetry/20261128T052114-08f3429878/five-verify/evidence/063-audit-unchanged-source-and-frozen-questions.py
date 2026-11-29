
from pathlib import Path
import hashlib,json,re
root=Path.cwd();c=root/'paparazzi/models/float_rmat_comp'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
ex=json.loads((c/'prepare/extraction.json').read_text())
u=c/'prepare/report/evidence/upstream/sw/airborne/math'
s=(u/'pprz_algebra_float.c').read_text();a=s.index('void float_rmat_comp(');b=s.index('\n}',a)+2;body=s[a:b]
assert hashlib.sha256(body.encode()).hexdigest()==ex['definitions']['float_rmat_comp']
prepared=(c/'prepare/source/float_rmat_comp.c').read_text();assert body in prepared
typ=re.search(r'struct FloatRMat\s*\{.*?\};',(u/'pprz_algebra_float.h').read_text(),re.S).group()
assert hashlib.sha256(typ.encode()).hexdigest()==ex['types']['FloatRMat'];assert typ in(c/'prepare/source/matrix_types.h').read_text()
for n in ['no_error','termination']:
 for row in json.loads((c/'rocq'/n/'problem/provenance.json').read_text())['files']:assert sha(root/row['path'])==row['sha256']
d={'status':'passed','prepared_c_sha256':sha(c/'prepare/source/float_rmat_comp.c'),'original_definition_sha256':ex['definitions']['float_rmat_comp'],'original_body_unchanged':True,'original_type_unchanged':True,'source_modifications':[],'runtime_call_closure':['float_rmat_comp'],'external_calls':[],'scope':'Exact selected original function and FloatRMat; nine sequential stores and all float arithmetic preserved. Raw execution domain unrestricted. No CBMC result used as a proof premise.'}
(c/'rocq/report/evidence/source-scope-audit.json').write_text(json.dumps(d,indent=2)+'\n')
print(json.dumps(d))
