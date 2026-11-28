
from pathlib import Path
import hashlib,json,shutil,subprocess,datetime
root=Path('/home/yangfp/five');up=root/'_build/paparazzi/upstream'
case=root/'paparazzi/models/float_quat_normalize'
assert not case.exists(), 'Existing case must not be overwritten'
for rel in ['prepare/source','prepare/report/evidence/upstream/sw/airborne/math','prepare/report/evidence/checks','cbmc','align','rocq']:(case/rel).mkdir(parents=True,exist_ok=True)
source=case/'prepare/source';ev=case/'prepare/report/evidence'
sha=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest()
def write_json(p,d):p.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n')
fl=up/'sw/airborne/math/pprz_algebra_float.h';alg=up/'sw/airborne/math/pprz_algebra.h'
flines=fl.read_text().splitlines(keepends=True);alines=alg.read_text().splitlines(keepends=True)
region=lambda lines,lo,hi:''.join(lines[lo-1:hi])
original_entry=region(flines,383,392)
assert original_entry.startswith('static inline void float_quat_normalize(')
entry=original_entry.replace('static inline void float_quat_normalize(','void float_quat_normalize(',1)
helper=region(flines,378,381)
struct=region(flines,63,68)
square=region(alines,48,48)
license_notice=region(flines,1,19)
(source/'quat_types.h').write_text(region(alines,1,20)+'\n'+license_notice+'\n/* Exact selected FloatQuat and SQUARE definitions; see extraction.json. */\n#ifndef FIVE_QUAT_NORMALIZE_TYPES_H\n#define FIVE_QUAT_NORMALIZE_TYPES_H\n\n'+square+'\n'+struct+'\n#endif\n')
(source/'stdint.h').write_text('/* FIVE target-only standard integer typedefs for x86-64 Linux LP64.\n * This file supplies only the two types used by the retained software sqrt.\n * Their widths are independently checked during preparation. */\n#ifndef FIVE_QUAT_TARGET_STDINT_H\n#define FIVE_QUAT_TARGET_STDINT_H\ntypedef unsigned int uint32_t;\ntypedef unsigned long uint64_t;\n#endif\n')
float_header=Path('/home/yangfp/.opam/five/lib/compcert/include/float.h')
shutil.copyfile(float_header,source/'float.h')
sqrt_source=root/'paparazzi/models/gh_update_ref_from_speed_sp/prepare/source/five_sqrtf.c'
assert sha(sqrt_source)=='ba19f7684dc74b1e279c00e57cb9afe974d3e904f849397c990e7b7f49b6918b'
shutil.copyfile(sqrt_source,source/'five_sqrtf.c')
(source/'float_quat_normalize.c').write_text(license_notice+'\n/* Selected Paparazzi entry. Only its static-inline linkage is exposed.\n * sqrtf is explicitly rebound to the frozen software C implementation.\n * Original source snapshots are outside this compilation directory. */\n#include <float.h>\n#include "quat_types.h"\n#include "five_sqrtf.c"\n\n#define sqrtf five_sqrtf\n\n'+helper+'\n'+entry+'\n#undef sqrtf\n')
shutil.copyfile(up/'COPYING',source/'COPYING.upstream')
for rel in ['sw/airborne/math/pprz_algebra_float.h','sw/airborne/math/pprz_algebra.h','COPYING']:
 dest=ev/'upstream'/rel;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(up/rel,dest)
chunks=[]
for role,rel,lo,hi,text,mod in [
 ('entry','sw/airborne/math/pprz_algebra_float.h',383,392,original_entry,'Only leading static inline removed; body byte-identical'),
 ('callee','sw/airborne/math/pprz_algebra_float.h',378,381,helper,'None'),
 ('type','sw/airborne/math/pprz_algebra_float.h',63,68,struct,'None'),
 ('macro','sw/airborne/math/pprz_algebra.h',48,48,square,'None')]:
 chunks.append({'role':role,'upstream_path':rel,'start_line':lo,'end_line':hi,'original_sha256':sha(up/rel),'slice_sha256':hashlib.sha256(text.encode()).hexdigest(),'modification':mod})
write_json(case/'prepare/extraction.json',{'schema':'five-source-extraction/1','upstream_commit':'abfee3dd56eeab12c528635504a429db3daf409a','regions':chunks,'preservation':'Original norm expression, left-associative source tree, SQUARE macro, float FLT_MIN comparison and four ordered divisions retained.','removed':'All unrelated functions/types/macros, C++ guards, message pragmas and unused math/string/std header dependencies.','entry_linkage':'static inline -> external definition for a directly selectable entry; no whole-firmware equivalence theorem claimed.','external_math_redirection':'sqrtf -> five_sqrtf via a local macro; no replacement with double sqrt or an uninterpreted stub.'})
target={'semantics':'CompCert Csem/Cexec','version':'3.17','arch':'x86','model':'64','bitsize':64,'abi':'standard','system':'linux','endianness':'little','float32':'IEEE754 binary32','rounding':'round-to-nearest-ties-to-even','integer_model':'LP64; unsigned int=32, unsigned long=64','nan_policy':'CompCert target policy for ordinary float operations; software sqrt has its own explicit bit-level NaN policy.'}
original_sources=[{'repository':'https://github.com/paparazzi/paparazzi','commit':'abfee3dd56eeab12c528635504a429db3daf409a','path':rel,'sha256':sha(up/rel),'snapshot':'prepare/report/evidence/upstream/'+rel} for rel in ['sw/airborne/math/pprz_algebra_float.h','sw/airborne/math/pprz_algebra.h','COPYING']]
deps=[{'path':'prepare/source/'+name,'sha256':sha(source/name),'role':role} for name,role in [('quat_types.h','Exact upstream selected type and SQUARE macro'),('five_sqrtf.c','Explicit fixed internal software sqrt binding'),('stdint.h','Frozen target LP64 typedefs used by software sqrt'),('float.h','Unchanged CompCert 3.17 target header; FLT_MIN=0x1p-126F')]]
limitations=[
 'The software square-root binding is a selected C implementation, not the unrecovered original firmware libm implementation. No original-libm equivalence or correctly-rounded IEEE accuracy theorem has been proved.',
 'No theorem transfers this extracted external entry to the complete firmware translation unit or to GCC/ARM/native hardware.',
 'No model, CBMC property, safety proof, termination proof or normalization accuracy property is produced by this prepare-only request.',
 'Software sqrt union bit interpretation is target-specific; no errno, floating exception flags, dynamic rounding modes or trap behavior is modeled.',
 'The retained repository software sqrt fixture has no separate license notice; its bytes and repository provenance are preserved without inventing a license.'
]
bindings={'schema':'five-source-bindings/1','entry':'float_quat_normalize','entry_signature':'void float_quat_normalize(struct FloatQuat *q)','source':'prepare/source/float_quat_normalize.c','sha256':sha(source/'float_quat_normalize.c'),'original_sources':original_sources,'prepared_source':{'path':'prepare/source/float_quat_normalize.c','sha256':sha(source/'float_quat_normalize.c')},'dependencies':deps,'c_dialect':'C99','target':target,'preprocessor_arguments':['-Iprepare/source'],'compilation_options':{'gcc':['-std=c99','-m64','-fno-fast-math','-ffp-contract=off'],'compcert':['-O0'],'source_semantics':'No fast-math, reassociation or replacement of float division by reciprocal multiplication.'},'external_call_bindings':[{'original':'sqrtf','actual':'five_sqrtf','kind':'explicit fixed internal C implementation','path':'prepare/source/five_sqrtf.c','sha256':sha(source/'five_sqrtf.c'),'provenance':{'repository':'https://github.com/taylor-swift-13/FIVE','source_path':'paparazzi/models/gh_update_ref_from_speed_sp/prepare/source/five_sqrtf.c','source_commit':subprocess.check_output(['git','-C',str(root),'rev-parse','HEAD'],text=True).strip(),'source_git_blob':subprocess.check_output(['git','-C',str(root),'hash-object',str(sqrt_source)],text=True).strip()},'implementation_verified':False,'correspondence':'No original-libm/IEEE correct-rounding equivalence theorem is claimed. The same actual prepared C must feed CBMC and CompCert.'}],'call_closure':{'entry':'float_quat_normalize','function_definitions':['float_quat_normalize','float_quat_norm','five_sqrtf'],'external_calls_after_preparation':[],'function_pointers':[],'globals':[],'runtime_branches':'Original norm > FLT_MIN guard and software-sqrt exceptional/normal branches all retained; no input clipping.','complete_for_selected_binding':True},'external_environment':[],'input_restrictions_added':[],'unresolved_dependencies':[],'extraction':{'path':'prepare/extraction.json','sha256':sha(case/'prepare/extraction.json')},'correspondence_obligations':limitations}
write_json(source/'bindings.json',bindings)
write_json(case/'prepare/verification-request.json',{'schema':'five-verification-request/1','function':'float_quat_normalize','requested_stages':['five-prepare'],'generate':[],'prove':[],'checks':None,'checks_reason':'This request selects source preparation only; later CBMC properties, input domains and bounds must be requested/frozen separately.','target':target,'cbmc_recheck':{'mode':'none'}})
checks=ev/'checks'
(checks/'target_checks.c').write_text('#include <float.h>\n#include <stdint.h>\n#include "quat_types.h"\n#define CHECK(name,cond) typedef char name[(cond)?1:-1]\nCHECK(five_float_size,sizeof(float)==4);\nCHECK(five_pointer_size,sizeof(void*)==8);\nCHECK(five_u32_size,sizeof(uint32_t)==4);\nCHECK(five_u64_size,sizeof(uint64_t)==8);\nCHECK(five_quat_size,sizeof(struct FloatQuat)==16);\nCHECK(five_binary32,FLT_RADIX==2 && FLT_MANT_DIG==24 && FLT_MIN_EXP==-125 && FLT_EVAL_METHOD==0 && FLT_ROUNDS==1);\n')
(case/'README.md').write_text('# float_quat_normalize\n\nPreparation-only case for the original Paparazzi in-place quaternion normalization entry.\n\n| Stage | Status | Artifacts |\n| --- | --- | --- |\n| prepare | pending minimum checks | [source](prepare/source/float_quat_normalize.c), [bindings](prepare/source/bindings.json), [report](prepare/report/report.md) |\n| cbmc | not_run | No harness or results requested |\n| align | not_run | No CompCert model requested |\n| rocq | not_run | No questions or proof attempts requested |\n\nOriginal entry: Paparazzi `abfee3dd56eeab12c528635504a429db3daf409a`, `sw/airborne/math/pprz_algebra_float.h:383`.\nThe original body and arithmetic tree are retained; only entry linkage is exposed. `sqrtf` is explicitly bound to the retained software `five_sqrtf` C implementation. Original-libm equivalence and square-root accuracy remain unproved.\n')
write_json(ev/'construction.json',{'case':str(case),'source_files':[{'path':str(p.relative_to(case)),'sha256':sha(p)} for p in sorted(source.iterdir()) if p.is_file()],'source_regions':chunks,'prepare_checks':'pending','later_stages':'not_run'})
print(json.dumps({'case':str(case),'source_files':[p.name for p in sorted(source.iterdir())],'entry_sha256':sha(source/'float_quat_normalize.c'),'sqrt_sha256':sha(source/'five_sqrtf.c'),'external_calls_after_binding':[]},indent=2))
