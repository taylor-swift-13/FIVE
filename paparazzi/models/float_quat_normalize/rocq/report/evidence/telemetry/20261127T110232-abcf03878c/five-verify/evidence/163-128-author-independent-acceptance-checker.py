
from pathlib import Path
c=Path('paparazzi/models/float_quat_normalize')
p=c/'rocq/support/build.py';s=p.read_text().replace("for row in rows:\n  q=row['module'];dst=ROOT/row['snapshot'];cached=None","for row in rows:\n  if tag!='development':run.capture(ROOT/row['snapshot'],tag+'-'+work.name+'-'+row['module'],area='inputs')\n for row in rows:\n  q=row['module'];dst=ROOT/row['snapshot'];cached=None");p.write_text(s)
(c/'rocq/support/checker.py').write_text(r"""#!/usr/bin/env python3
from pathlib import Path
import argparse,hashlib,json,sys,subprocess,tempfile,shutil
import build as B
ROOT=B.ROOT;CASE=B.CASE
sys.path.insert(0,str(ROOT/'scripts'))
from example_proof_gate import certificate_source
from five_telemetry import Run

def rel(p):return str(Path(p).relative_to(ROOT))
def dump(p,o):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(o,indent=2)+'\n')
TARGETS=[
 {'name':'no_error','ns':'FiveQuatNoErrorAttempt001','spec':'FiveQuatNoError.Spec','proof':'FiveQuatNoErrorAttempt001.Proof','goal':'NoError','theorem':'no_error'},
 {'name':'termination','ns':'FiveQuatTerminationAttempt001','spec':'FiveQuatTermination.Spec','proof':'FiveQuatTerminationAttempt001.Proof','goal':'AllSuccessorsTerminate','theorem':'all_successors_terminate'}]
CLOSURE_NAMES=['domain_preservation','reachable_step_correspondence','whole_execution_correspondence','normal_result_memory_correspondence','invalid_operation_correspondence']
def run_checks(run,selected):
 modules=[t['proof']for t in selected]+['FiveQuatProof.Closure']
 work,flags,rows=B.build(run,modules,tag='checked')
 byq={r['module']:r for r in rows}
 certificates={}
 for t in selected:
  bindings=[{'requested_goal':t['goal'],'theorem':t['proof']+'.'+t['theorem'],'type':t['spec']+'.'+t['goal']}]
  imports=[t['spec'],t['proof']]
  cert=work/t['ns']/'GoalBinding.v';cert.write_text(certificate_source(imports,bindings))
  run.capture(cert,'checked-'+work.name+'-certificate-'+t['ns'],area='inputs')
  comp=run.command(['/home/yangfp/.opam/five/bin/rocq','compile',*flags,str(cert)],'checked-'+work.name+'-exact-binding-'+t['name'],timeout=240,cwd=ROOT)
  certificates[t['name']]=(cert,bindings,imports,comp)
 kernel=run.command(['/home/yangfp/.opam/five/bin/rocq','check','-silent',*flags,*modules,*[t['ns']+'.GoalBinding'for t in selected]],'checked-'+work.name+'-independent-kernel',timeout=600,cwd=ROOT)
 common=[CASE/'workflow-request-20261127.json',CASE/'align/request.json',CASE/'align/model/compcert-manifest.json',CASE/'align/model/preprocessed.i',CASE/'rocq/support/checker.py',CASE/'rocq/support/build.py']
 common+=sorted(p for p in(CASE/'prepare/source').rglob('*')if p.is_file())
 common+=[ROOT/'scripts/example_proof_gate.py',ROOT/'scripts/compcert_gate.py']
 for i,p in enumerate(common):run.capture(p,'checked-'+work.name+'-context-'+str(i),area='inputs')
 for t in selected:
  attempt=CASE/'rocq'/t['name']/'attempts/001';checker=attempt/'check.py'
  run.capture(checker,'checked-'+work.name+'-attempt-checker-'+t['name'],area='inputs')
  qs={q for q,p in B.graph([t['proof']])};sr=[r for r in rows if r['module']in qs]
  deps={r['snapshot']:r['sha256']for r in sr}
  cert,bindings,imports,comp=certificates[t['name']]
  ev=attempt/'evidence'
  receipt={'kind':'rocq-kernel-check','run':rel(run.folder),'command_id':kernel['id'],'theorems':[g['theorem']for g in bindings],'statement_artifacts':[byq[t['spec']]['snapshot'],byq[t['proof']]['snapshot']],'dependency_sha256':deps}
  dump(ev/'kernel-evidence.json',receipt)
  cr={**receipt,'theorems':[t['ns']+'.GoalBinding.goal_0'],'statement_artifacts':[rel(cert)],'dependency_sha256':{**deps,rel(cert):B.sha(cert)}}
  dump(ev/'certificate-kernel-evidence.json',cr)
  inputs={r['path']:{'path':r['path'],'sha256':r['sha256'],'snapshot':r['snapshot']}for r in sr}
  for p in common+[checker]:inputs.setdefault(rel(p),{'path':rel(p),'sha256':B.sha(p)})
  provenance={'schema':'five-proof-attempt-provenance/1','files':[{'path':p,'sha256':r['sha256']}for p,r in sorted(inputs.items())]}
  dump(attempt/'provenance.json',provenance)
  validation={'schema':'five-proof-validation/1','index':{'path':rel(attempt/'provenance.json'),'sha256':B.sha(attempt/'provenance.json')},'inputs':list(inputs.values()),'kernel_evidence':rel(ev/'kernel-evidence.json'),'goal_bindings':bindings,'certificate':{'path':rel(cert),'sha256':B.sha(cert),'module':t['ns']+'.GoalBinding','imports':imports,'run':rel(run.folder),'compile_command_id':comp['id'],'kernel_command_id':kernel['id'],'kernel_evidence':rel(ev/'certificate-kernel-evidence.json')}}
  dump(ev/'goal-validation.json',validation)
  dump(ev/'checked-build.json',{'build':rel(work),'source_index':rel(work/'sources.json'),'source_index_sha256':B.sha(work/'sources.json'),'scope':'Fresh full compilation of every local dependency; no cached objects.'})
 qs={q for q,p in B.graph(['FiveQuatProof.Closure'])}
 sr=[r for r in rows if r['module']in qs]
 closure={'kind':'rocq-kernel-check','run':rel(run.folder),'command_id':kernel['id'],'theorems':['FiveQuatProof.Closure.'+n for n in CLOSURE_NAMES],'statement_artifacts':[byq['FiveQuatProof.Closure']['snapshot']],'dependency_sha256':{r['snapshot']:r['sha256']for r in sr}}
 dump(CASE/'rocq/report/evidence/execution-kernel-evidence.json',closure)
 dump(work/'acceptance.json',{'proof_modules':modules,'kernel_command_id':kernel['id'],'exact_goal_bindings':{t['name']:certificates[t['name']][1]for t in selected}})
 print('Cold compilation, exact typed goal bindings, and independent kernel check passed.')
 return work

def reproduce(selected):
 modules=[t['proof']for t in selected]+['FiveQuatProof.Closure']
 with tempfile.TemporaryDirectory(prefix='five-quat-cold-')as tmp:
  work=Path(tmp);flags=[]
  for ns in B.MAPPINGS:d=work/ns;d.mkdir();flags+=['-Q',str(d),ns]
  for q,p in B.graph(modules):
   dst=work/(q.replace('.','/')+'.v');dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dst)
   subprocess.run(['/home/yangfp/.opam/five/bin/rocq','compile',*flags,str(dst)],cwd=ROOT,check=True)
  for t in selected:
   cert=work/t['ns']/'GoalBinding.v';cert.write_text(certificate_source([t['spec'],t['proof']],[{'type':t['spec']+'.'+t['goal'],'theorem':t['proof']+'.'+t['theorem']}]))
   subprocess.run(['/home/yangfp/.opam/five/bin/rocq','compile',*flags,str(cert)],cwd=ROOT,check=True)
  subprocess.run(['/home/yangfp/.opam/five/bin/rocq','check','-silent',*flags,*modules,*[t['ns']+'.GoalBinding'for t in selected]],cwd=ROOT,check=True)
def main(default=None):
 ap=argparse.ArgumentParser();ap.add_argument('--record-run');ap.add_argument('--all',action='store_true');args=ap.parse_args()
 selected=TARGETS if args.all or default is None else[t for t in TARGETS if t['name']==default]
 if args.record_run:run_checks(Run(args.record_run),selected)
 else:reproduce(selected)
if __name__=='__main__':main()
""")
for name in ['no_error','termination']:
 p=c/'rocq'/name/'attempts/001/check.py'
 p.write_text("#!/usr/bin/env python3\nfrom pathlib import Path\nimport sys\nsys.path.insert(0,str(Path(__file__).resolve().parents[3]/'support'))\nfrom checker import main\nif __name__=='__main__':main("+repr(name)+")\n")
