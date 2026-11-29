
from pathlib import Path
import hashlib,json,re
root=Path.cwd();c=root/'paparazzi/models/float_rmat_integrate_fi';sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
ex=json.loads((c/'prepare/extraction.json').read_text());u=c/'prepare/report/evidence/upstream/sw/airborne/math';s=(u/'pprz_algebra_float.c').read_text();prepared=(c/'prepare/source/float_rmat_integrate_fi.c').read_text()
for name in ['float_rmat_comp','float_rmat_integrate_fi']:
 a=s.index('void '+name+'(');b=s.index('\n}',a)+2;body=s[a:b]
 assert hashlib.sha256(body.encode()).hexdigest()==ex['definitions'][name];assert body in prepared
for name in ['FloatRates','FloatRMat']:
 typ=re.search(r'struct '+name+r'\s*\{.*?\};',(u/'pprz_algebra_float.h').read_text(),re.S).group()
 assert hashlib.sha256(typ.encode()).hexdigest()==ex['types'][name];assert typ in(c/'prepare/source/matrix_types.h').read_text()
bindings=json.loads((c/'prepare/source/bindings.json').read_text())
assert sha(c/bindings['source'])==bindings['sha256']
for row in bindings['dependencies']:assert sha(c/row['path'])==row['sha256']
for n in ['no_error','termination']:
 for row in json.loads((c/'rocq'/n/'problem/provenance.json').read_text())['files']:assert sha(root/row['path'])==row['sha256']
d={'status':'passed','prepared_c_sha256':sha(c/'prepare/source/float_rmat_integrate_fi.c'),'original_definitions_unchanged':list(ex['definitions']),'original_types_unchanged':list(ex['types']),'original_body_transformations':[],'runtime_call_closure':['float_rmat_integrate_fi','float_rmat_comp','five_memcpy36'],'external_calls':[],'selected_binding':bindings['external_call_bindings'],'scope':'Original functions and arithmetic unchanged. Explicit case-authored fixed-size copy binding. Copy.copy_operation_exact proves actual By_copy assignment agrees with extcall_memcpy_sem 36 4 and preserves exact memval bytes at the operation. Native libc implementation equivalence is outside scope. Model domain unrestricted.'}
(c/'rocq/report/evidence/source-scope-audit.json').write_text(json.dumps(d,indent=2)+'\n')
print('Frozen sources, binding, both questions and original extraction hashes match.')
