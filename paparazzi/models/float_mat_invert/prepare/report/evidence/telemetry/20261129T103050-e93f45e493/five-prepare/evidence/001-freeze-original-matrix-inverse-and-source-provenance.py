from pathlib import Path
import json,hashlib,shutil,re
root=Path.cwd();c=root/'paparazzi/models/float_mat_invert';p=c/'prepare/source';p.mkdir(parents=True)
u=root/'paparazzi/models/float_quat_tilt_twist/prepare/report/evidence/upstream'
src=u/'sw/airborne/math/pprz_algebra_float.c';sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert sha(src)=='68f0476a5cdfef046f71e11eed7146aef2e14d9ed2d2f3a140bd8f5c46b39c00'
s=src.read_text();m=re.search(r'(?m)^void float_mat_invert\(',s);body=s[m.start():s.index('\n}',m.start())+2]
license=s[:s.index('*/')+2]
(p/'float_mat_invert.c').write_text(license+'\n\n'+body+'\n')
shutil.copyfile(u/'COPYING',p/'COPYING.upstream')
snap=c/'prepare/report/evidence/upstream';snap.mkdir(parents=True)
shutil.copyfile(src,snap/'pprz_algebra_float.c');shutil.copyfile(u/'COPYING',snap/'COPYING')
extract={'schema':'five-source-extraction/1','entry':'float_mat_invert','upstream_commit':'abfee3dd56eeab12c528635504a429db3daf409a','upstream_path':'sw/airborne/math/pprz_algebra_float.c','original_source_sha256':sha(src),'original_definition_sha256':hashlib.sha256(body.encode()).hexdigest(),'original_lines':[943,986],'body_transformations':[],'reachable_callees':[],'excluded':'All unrelated functions and headers; this entry uses only builtin float/int types and a VLA.'}
(c/'prepare/extraction.json').write_text(json.dumps(extract,indent=2)+'\n')
target={'arch':'x86_64','bitsize':64,'abi':'Linux LP64','endianness':'little','float32':'IEEE754 binary32','rounding':'round-to-nearest-ties-to-even','c_dialect':'C99','arithmetic_note':'Floating NaN/Inf are numerical failures being checked, not automatically language undefined behavior.'}
binding={'schema':'five-source-bindings/1','entry':'float_mat_invert','entry_signature':'void float_mat_invert(float **o, float **mat, const int n)','source':'prepare/source/float_mat_invert.c','sha256':sha(p/'float_mat_invert.c'),'original_source':{'path':'prepare/report/evidence/upstream/pprz_algebra_float.c','sha256':sha(src),'repository':'https://github.com/paparazzi/paparazzi','commit':extract['upstream_commit'],'upstream_path':extract['upstream_path']},'dependencies':[],'callee_closure':['float_mat_invert'],'external_bindings':[],'source_transformations':[],'target':target,'preprocess_options':[],'frontend_options':[],'limitations':['Original runtime-sized float a[n][2*n] retained; native/CBMC support checked separately from CompCert feasibility.'],'extraction':'prepare/extraction.json'}
(p/'bindings.json').write_text(json.dumps(binding,indent=2)+'\n')
request={'schema':'five-workflow-request/1','entry':'float_mat_invert','requested_stages':['prepare','cbmc'],'generate':[],'prove':[],'cbmc_recheck':{'mode':'none'},'intent':'Find a numerical counterexample on finite nonsingular 2x2 input, with disjoint valid row arrays; retain original body and replay natively.','target':target,'source_changes':False}
(c/'workflow-request.json').write_text(json.dumps(request,indent=2)+'\n')
(c/'prepare/report/manifest.json').write_text(json.dumps({'entry':binding['entry'],'source':binding['source'],'source_sha256':binding['sha256'],'dependencies':[],'target':target,'extraction':extract},indent=2)+'\n')
print(json.dumps({'source_sha256':binding['sha256'],'definition_sha256':extract['original_definition_sha256'],'definition_unchanged':True,'external_calls':0}))
