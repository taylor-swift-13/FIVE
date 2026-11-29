from pathlib import Path
import json,hashlib,re,shutil,sys,subprocess,time
root=Path.cwd();c=root/'paparazzi/models/variance_f';p=c/'prepare/source';p.mkdir(parents=True)
u=root/'paparazzi/models/mean_i/prepare/report/evidence/upstream'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
src=(u/'pprz_stat.c').read_text();hdr=(u/'pprz_stat.h').read_text()
assert sha(u/'pprz_stat.c')=='ce03d717410067614ba72c5775979b4a5902da5292fbfdf1dbcd8435b3e04fbe'
def definition(name):
 m=re.search(r'(?m)^float '+name+r'\(',src);return src[m.start():src.index('\n}',m.start())+2]
names=['variance_f','covariance_f'];bodies={n:definition(n)for n in names}
license=src[:src.index('*/')+2]
(p/'variance_f.c').write_text(license+'\n#include "stat_types.h"\n\n'+'\n\n'.join(bodies[n]for n in names)+'\n')
proto=re.search(r'extern float covariance_f\([^;]+;',hdr).group()
(p/'stat_types.h').write_text('#ifndef FIVE_STAT_TYPES_H\n#define FIVE_STAT_TYPES_H\n#include <stdint.h>\n'+proto+'\n#endif\n')
shutil.copyfile(root/'paparazzi/models/float_quat_tilt_twist/prepare/source/stdint.h',p/'stdint.h')
shutil.copyfile(u/'COPYING',p/'COPYING.upstream')
snap=c/'prepare/report/evidence/upstream';snap.mkdir(parents=True)
for fn in ['pprz_stat.c','pprz_stat.h','COPYING']:shutil.copyfile(u/fn,snap/fn)
sys.path.insert(0,'scripts');from compcert_backend import target_of,tool_paths
target=target_of(tool_paths()[1])
binding={'schema':'five-source-bindings/1','entry':'variance_f','entry_signature':'float variance_f(float *array, uint32_t n_elements)','source':'prepare/source/variance_f.c','sha256':sha(p/'variance_f.c'),'target':target,'c_dialect':'C99','preprocess_options':[],'frontend_options':[],'original_sources':[{'path':'prepare/report/evidence/upstream/'+fn,'sha256':sha(snap/fn),'upstream_repository':'https://github.com/paparazzi/paparazzi','upstream_commit':'abfee3dd56eeab12c528635504a429db3daf409a','upstream_path':'sw/airborne/math/'+fn}for fn in ['pprz_stat.c','pprz_stat.h']],'dependencies':[{'path':'prepare/source/'+fn,'sha256':sha(p/fn)}for fn in ['stat_types.h','stdint.h']],'call_closure':{'function_definitions':names,'runtime_external_calls':[]},'external_bindings':[],'body_transformations':[],'scope':'Exact two function definitions, original integer multiplication before floating conversion, loop and float accumulations retained. Only unrelated declarations/functions omitted.'}
(p/'bindings.json').write_text(json.dumps(binding,indent=2)+'\n')
extract={'schema':'five-source-extraction/1','upstream_commit':'abfee3dd56eeab12c528635504a429db3daf409a','definitions':{n:hashlib.sha256(b.encode()).hexdigest()for n,b in bodies.items()},'body_transformations':[],'dependency_closure':names,'external_calls':[]}
(c/'prepare/extraction.json').write_text(json.dumps(extract,indent=2)+'\n')
state=json.loads(Path('/tmp/five-variance-state.json').read_text());(c/'workflow-request.json').write_text(json.dumps(state['request'],indent=2)+'\n')
(c/'prepare/report/manifest.json').write_text(json.dumps({'bindings':binding,'extraction':extract},indent=2)+'\n')
(c/'prepare/report/report.md').write_text("""# variance_f preparation

Exact original variance_f and covariance_f bodies frozen from pinned Paparazzi abfee3dd56eeab12c528635504a429db3daf409a. Original loop, uint32_t types, floating operations, and integer n_elements*n_elements before floating conversion are unchanged. No VLA, external numerical binding or function replacement.

[Source](../source/variance_f.c), [bindings](../source/bindings.json), [extraction](../extraction.json), [manifest](manifest.json), [costs](costs.json). Original source/header/license snapshots and exact selected definition hashes are retained.

Target is CompCert 3.17 x86-64 Linux LP64 little-endian. The intended formal domain is a valid initialized all-positive-zero binary32 array of length n=65536*k, 1<=k<=65535, with a nonwrapping pointer range. Concrete native and bounded-CBMC probes use k=1. Safety and all-successor termination will be stated explicitly under this same domain; the functional goal proves actual NaN return and refutes zero variance. No recheck is selected.
""")
print(json.dumps({'source_sha256':binding['sha256'],'definitions':extract['definitions'],'target':target}))
time.sleep(.06)
