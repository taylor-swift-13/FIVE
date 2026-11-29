
from pathlib import Path
import json,hashlib
root=Path.cwd();c=root/'paparazzi/models/float_quat_inv_comp_norm_shortest';ref=root/'paparazzi/models/float_quat_comp_norm_shortest';d=c/'rocq/support';d.mkdir()
def adapt(s):
 s=s.replace('float_quat_comp_norm_shortest','float_quat_inv_comp_norm_shortest').replace('FiveQuatComp','FiveQuatInvComp')
 s=s.replace('_float_quat_comp','_float_quat_inv_comp')
 s=s.replace('._a2c','.__OUTPUT_PLACEHOLDER').replace('._b2c','._a2c').replace('.__OUTPUT_PLACEHOLDER','._b2c')
 return s
for p in sorted((ref/'rocq/support').glob('*.v')):(d/p.name).write_text(adapt(p.read_text()))
for fn in ['build.py','checker.py']:(d/fn).write_text(adapt((ref/'rocq/support'/fn).read_text()))
p=d/'Algebra.v';s=p.read_text();a=s.index('Definition comp_rhs(');b=s.index('Lemma comp_body:',a)
s=s[:a]+r"""Definition comp_rhs(i:nat):=
 match i with
 |0%nat=>add(add(add(mul(av 0)(bv 0))(mul(av 1)(bv 1)))(mul(av 2)(bv 2)))(mul(av 3)(bv 3))
 |1%nat=>add(sub(sub(mul(av 0)(bv 1))(mul(av 1)(bv 0)))(mul(av 2)(bv 3)))(mul(av 3)(bv 2))
 |2%nat=>sub(sub(add(mul(av 0)(bv 2))(mul(av 1)(bv 3)))(mul(av 2)(bv 0)))(mul(av 3)(bv 1))
 |_=>sub(add(sub(mul(av 0)(bv 3))(mul(av 1)(bv 2)))(mul(av 2)(bv 1)))(mul(av 3)(bv 0))
 end.
"""+s[b:];p.write_text(s)
for n in ['no_error','termination']:
 a=c/'rocq'/n/'attempts/001';a.mkdir(parents=True)
 for fn in ['Proof.v','check.py']:(a/fn).write_text(adapt((ref/'rocq'/n/'attempts/001'/fn).read_text()))
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
for n in ['no_error','termination']:
 for row in json.loads((c/'rocq'/n/'problem/provenance.json').read_text())['files']:assert sha(root/row['path'])==row['sha256']
ex=json.loads((c/'prepare/extraction.json').read_text());u=c/'prepare/report/evidence/upstream/sw/airborne/math'
prepared=(c/'prepare/source/float_quat_inv_comp_norm_shortest.c').read_text()
import re
for name,expected in ex['definitions'].items():
 text=(u/('pprz_algebra_float.c'if name in ['float_quat_inv_comp','float_quat_inv_comp_norm_shortest']else'pprz_algebra_float.h')).read_text()
 m=re.search(r'(?m)^(?:static inline )?(?:void|float) '+re.escape(name)+r'\(',text);assert m
 body=text[m.start():text.index('\n}',m.start())+2]
 assert hashlib.sha256(body.encode()).hexdigest()==expected;assert body in prepared
audit={'status':'passed','prepared_c_sha256':sha(c/'prepare/source/float_quat_inv_comp_norm_shortest.c'),'original_definitions_unchanged':list(ex['definitions']),'original_body_transformations':[],'runtime_call_closure':json.loads((c/'prepare/source/bindings.json').read_text())['call_closure']['function_definitions'],'external_calls':[],'source_parameter_roles':ex['source_parameter_roles'],'scope':'Source signs, arithmetic, original wrap/normalize threshold branches and sequential alias behavior preserved. Concrete existing software sqrt fixture. Safety has an explicit sufficient all-three-writable input domain; original execution model unrestricted.'}
(c/'rocq/report/evidence/source-scope-audit.json').write_text(json.dumps(audit,indent=2)+'\n')
print('Copied proof support with source-exact inverse signs and argument roles.')
