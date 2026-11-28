from pathlib import Path
import re,json,hashlib,subprocess,sys
R=Path.cwd();U=R/'_build/paparazzi/upstream';P=R/'paparazzi/report/quat_rotation_paths';pin='abfee3dd56eeab12c528635504a429db3daf409a'
assert subprocess.check_output(['git','-C',str(U),'rev-parse','HEAD'],text=True).strip()==pin
files=['sw/airborne/math/pprz_algebra_float.c','sw/airborne/math/pprz_algebra_float.h','sw/airborne/math/pprz_algebra.h']
src=[(U/f).read_text()for f in files]
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def dump(p,x):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(x,indent=2)+'\n')
def get(i,pat):return re.search(pat,src[i],re.M|re.S).group()
parts=[(1,get(1,r'^struct '+n+r' \{.*?^};'))for n in ['FloatVect3','FloatQuat','FloatRMat']]
parts += [(1,get(1,r'^#define M_SQRT2[^\n]+')),(2,get(2,r'^#define MAT33_ELMT[^\n]+')),(2,get(2,r'^#define RMAT_ELMT[^\n]+'))]
header='#ifndef FIVE_PAPARAZZI_QUAT_TYPES\n#define FIVE_PAPARAZZI_QUAT_TYPES\n'+'\n\n'.join(s for _,s in parts)+'\n#endif\n'
target={'semantics':'CompCert Csem/Cexec','arch':'x86','bitsize':64,'system':'linux','endianness':'little','float32':'IEEE754 binary32','rounding':'round-to-nearest-ties-to-even','nan_policy':'CompCert 3.17 x86-64 Archi/Floats recorded by manifest'}
for entry in ['float_quat_vmult','float_rmat_of_quat','float_rmat_vmult']:
 C=R/'paparazzi/models'/entry;p=C/'prepare';(p/'source').mkdir(parents=True,exist_ok=True);(p/'report').mkdir(exist_ok=True)
 body=get(0,r'^void '+entry+r'\([^\n]+\)\n\{.*?^}')
 source=p/'source'/(entry+'.c');source.write_text('/* Exact pinned original Paparazzi entry; extraction.json records provenance. */\n#include "quat_types.h"\n\n'+body+'\n')
 (p/'source/quat_types.h').write_text(header)
 slices=[]
 for i,s in parts+[(0,body)]:
  at=src[i].index(s);slices.append({'upstream_path':files[i],'upstream_sha256':sha(U/files[i]),'start_line':src[i][:at].count('\n')+1,'end_line':src[i][:at+len(s)].count('\n')+1,'text_sha256':hashlib.sha256(s.encode()).hexdigest()})
 for f in files:
  dst=p/'upstream'/f;dst.parent.mkdir(parents=True,exist_ok=True);dst.write_bytes((U/f).read_bytes())
 license=U/'COPYING';(p/'upstream/COPYING').write_bytes(license.read_bytes())
 dump(p/'extraction.json',{'upstream_commit':pin,'slices':slices,'method':'unchanged exact entry/type/macro textual slices','added':['include guard','include of shared exact type/macro slices'],'excluded':'all unreachable functions and unused dependencies; no external call remains','semantic_correspondence':'exact retained text provenance; full application build equivalence not claimed'})
 dump(p/'source/bindings.json',{'entry':entry,'signature':body.split('\n')[0],'source':'prepare/source/'+entry+'.c','sha256':sha(source),'dependencies':[{'path':'prepare/source/quat_types.h','sha256':sha(p/'source/quat_types.h')}],'upstream_commit':pin,'external_bindings':[],'callees':[],'c_dialect':'C99','preprocess_options':[],'target':target,'source_preservation':'Original double 0.5, original double M_SQRT2 and original integer constants retained unchanged; no reassociation or float replacement.'})
 request={'schema':'five-verification-request/1','entry':entry,'implementation':'prepare/source/'+entry+'.c','authorization':'Complete three original functions and quat rotation path equality candidate1, allowing genuine refutation','model_domain':'all machine arguments and all CompCert memories, without proof-domain clipping','assumptions':['valid separately allocated disjoint source/destination objects','initialized finite components with abs(q_i)<=1 and abs(v_i)<=1024 for relation BMC'],'properties':['automatic original-function bounds/pointer/undefined arithmetic guards','relation: all 12 destination bytes of direct quat path equal composed matrix path','frame outside destination retained'],'bounds':{'loops':'none','recursion':'none','unwind':1},'target':target,'harness':'cbmc/harness.c','memory_observation':'Little-endian binary32 memval bytes; output 12 bytes or 36 for matrix; distinct block frame. No padding in retained structs.'}
 dump(p/'verification-request.json',request)
 (p/'report/report.md').write_text('Prepared exact pinned original entry and complete required type/macro slices. Original mixed double/single expressions are unchanged. No callee, external adapter or transcendental binding. Complete upstream snapshots and GPL licence retained outside compiler input. All machine states remain in execution model; finite bounds belong solely to relation proof request.\n')
 print(entry,sha(source))
# Configuration receipt contains public execution metadata only.
session=Path('/mnt/c/Users/50635/.codex/sessions/2026/11/20/rollout-2026-11-20T11-09-08-01a1f6ed-e6e5-7551-a795-35a639dde3af.jsonl')
for line in session.read_text().splitlines():
 x=json.loads(line)
 if x.get('type')=='turn_context':
  z=x['payload'];dump(P/'runtime-configuration.json',{'schema':'five-runtime-configuration/1','session':str(session),'session_id':'01a1f6ed-e6e5-7551-a795-35a639dde3af','requested_model':'gpt-6.1-sol','requested_effort':'ultra','observed_model':z.get('model'),'observed_effort':z.get('effort'),'source_event_timestamp':x.get('timestamp')});break
