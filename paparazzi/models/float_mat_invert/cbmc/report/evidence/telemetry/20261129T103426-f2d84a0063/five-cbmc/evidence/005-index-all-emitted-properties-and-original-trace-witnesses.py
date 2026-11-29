from pathlib import Path
import json,hashlib,re,collections
root=Path.cwd();c=root/'paparazzi/models/float_mat_invert'
state=json.loads(Path('/tmp/five-inverse-bug-state.json').read_text());run=Path(state['runs']['five-cbmc'])
meta=json.loads((run/'run.json').read_text());cmd=next(x for x in meta['commands']if x['id'].endswith('finite-nonsingular-matrix-inverse'))
data=json.loads((run/cmd['stdout']).read_text())
archive=c/'cbmc/report/evidence/telemetry'/run.parent.name/run.name
props=[];witnesses=[]
for outer,row in enumerate(data):
 for inner,p in enumerate(row.get('result',[])):
  props.append({k:v for k,v in p.items()if k!='trace'})
  if p['status']!='FAILURE':continue
  got={}
  for st in p.get('trace',[]):
   if st.get('stepType')=='assignment' and st.get('assignmentType')=='variable' and not st.get('hidden',False) and st.get('sourceLocation',{}).get('function')=='main':
    m=re.fullmatch(r'in\.cell\[(\d+)l\]\[(\d+)l\]',st.get('lhs',''))
    if m:got[int(m[1])*2+int(m[2])]={'value':int(float(st['value']['data'])),'binary32':st['value']['binary']}
  assert len(got)==4,(p['property'],got)
  x=[got[i]['value']for i in range(4)];det=x[0]*x[3]-x[1]*x[2]
  assert all(-1<=y<=1 for y in x) and det!=0
  witnesses.append({'property':p['property'],'description':p.get('description'),'sourceLocation':p.get('sourceLocation'),'input':{'n':2,'matrix':[x[:2],x[2:]],'determinant':det,'binary32':[[got[i]['binary32']for i in range(2)],[got[i]['binary32']for i in range(2,4)]]},'trace':{'path':str((archive/cmd['stdout']).relative_to(c)),'json_pointer':f'/{outer}/result/{inner}/trace'},'claim':'CBMC counterexample; native replay separately recorded. Not a Rocq proof.'})
counts=dict(collections.Counter(p['status']for p in props))
assert counts=={'SUCCESS':139,'FAILURE':4},counts
(c/'cbmc/properties.json').write_text(json.dumps({'schema':'five-cbmc-properties/1','entry':'float_mat_invert','properties':props},indent=2)+'\n')
(c/'cbmc/counterexamples.json').write_text(json.dumps({'schema':'five-cbmc-counterexamples/1','counterexamples':witnesses},indent=2)+'\n')
chosen=next(w for w in witnesses if w['description']=='inverse entry is finite')
(c/'cbmc/cbmc-witness.json').write_text(json.dumps(chosen,indent=2)+'\n')
result={'schema':'five-cbmc-result/1','entry':'float_mat_invert','status':'refuted','method':'traditional BMC on original body','command':{'run':str(archive.relative_to(c)),'command_id':cmd['id'],'argv':cmd['argv'],'exit_code':cmd['exit_code'],'stdout':str((archive/cmd['stdout']).relative_to(c)),'stderr':str((archive/cmd['stderr']).relative_to(c))},'properties':{'total':len(props),**counts},'failed_property_ids':[w['property']for w in witnesses],'unwinding':{'bound':17,'unwinding_assertions_enabled':True,'emitted_unwinding_properties':[p['property']for p in props if 'unwind'in p['property']],'note':'The configured bound exceeds all loop trip counts in this fixed n=2 harness (max 16); no unwinding property was emitted by CBMC. Each retained numerical counterexample reaches the actual checked expression/return.'},'input_domain':json.loads((c/'cbmc/request.json').read_text())['input_domain'],'source_sha256':hashlib.sha256((c/'prepare/source/float_mat_invert.c').read_bytes()).hexdigest(),'cbmc_recheck':{'mode':'none'},'formal_proof':'not_run','memory_result':'All actually emitted memory/pointer/bounds checks, input-byte frame and canary assertions are SUCCESS within this harness scope.'}
(c/'cbmc/results.json').write_text(json.dumps(result,indent=2)+'\n')
p=c/'cbmc/replay.c';s=p.read_text().replace('#include <fenv.h>','#include <fenv.h>\n#include <stdlib.h>').replace('  (void)argv;','  if(argc==5) {int a=atoi(argv[1]),b=atoi(argv[2]),c=atoi(argv[3]),d=atoi(argv[4]); if(a < -1 || a > 1 || b < -1 || b > 1 || c < -1 || c > 1 || d < -1 || d > 1 || a*d-b*c==0)return 3;return witness(a,b,c,d,1)==1 ? 0 : 2;}')
p.write_text(s)
print(json.dumps({'properties':counts,'failed_ids':result['failed_property_ids'],'chosen_cbmc_witness':chosen['input'],'raw_solver_seconds':cmd['wall_seconds']}))
