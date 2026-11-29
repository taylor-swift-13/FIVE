from pathlib import Path
import sys,json,hashlib,subprocess,importlib.util
root=Path.cwd();c=root/'paparazzi/models/variance_f';sys.path.insert(0,str(root/'scripts'))
from codex_usage import receipt
runtime=json.loads((c/'rocq/report/evidence/runtime-metadata.json').read_text())
sessions=sorted({h['source']for h in runtime['helpers']})
for idx,path in enumerate(sessions):
 u=receipt(path);u['case_exclusive_scope']='Entire observed variance_closure helper session, exclusively assigned Closure and Witness work for this case. Includes setup, intervals between the three jobs and final status messages; not attributed to a single skill invocation.'
 (c/'rocq/report/evidence'/f'helper-session-usage-{idx}.json').write_text(json.dumps(u,indent=2)+'\n')
 assert u['complete'],u.get('notes')
 print('Case-exclusive helper session model tokens',u['total_tokens'])
sp=importlib.util.spec_from_file_location('v',root/'scripts/check-example-artifacts.py');m=importlib.util.module_from_spec(sp);sp.loader.exec_module(m)
v=m.Validator(root,['ultra','medium']);v.case(c);v.proof_problem(c/'rocq/zero_variance_refutation/problem');v.links(c/'README.md');assert not v.errors,v.errors
for stage in ['prepare','cbmc','align','rocq']:
 for row in json.loads((c/stage/'handoff.json').read_text())['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
for goal in ['no_error','termination','zero_variance_refutation']:
 for row in json.loads((c/'rocq'/goal/'problem/provenance.json').read_text())['files']:assert hashlib.sha256((root/row['path']).read_bytes()).hexdigest()==row['sha256']
assert not(c/'rocq/cbmc_recheck').exists()and not list(c.rglob('spec-recheck.json'))
subprocess.run(['git','add',str(c.relative_to(root))],check=True)
d=subprocess.run(['git','diff','--cached','--name-only','--',str(c.relative_to(root))],capture_output=True,text=True,check=True)
print('All three active goal receipts, frozen hashes, report links and no-recheck scope passed. Staged case files:',len(d.stdout.splitlines()))
