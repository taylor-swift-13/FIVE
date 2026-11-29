from pathlib import Path
import sys,json,hashlib,importlib.util
root=Path.cwd();c=root/'paparazzi/models/variance_f';sys.path.insert(0,str(root/'scripts'))
sp=importlib.util.spec_from_file_location('v',root/'scripts/check-example-artifacts.py');m=importlib.util.module_from_spec(sp);sp.loader.exec_module(m)
actual=m.Validator(root,['ultra','medium']);actual.case(c);actual.proof_problem(c/'rocq/zero_variance_refutation/problem')
default=m.Validator(root);default.case(c);default.proof_problem(c/'rocq/zero_variance_refutation/problem')
d={'status':'passed'if not actual.errors else'failed','scope':'Gold structure, exact current source/spec/dependency snapshots, three typed goal bindings and independent kernel receipts under observed mixed runtime. Accounting completeness is separate.','errors':actual.errors,'default_reference_runtime_profile':{'status':'differs'if default.errors else'passed','errors':default.errors},'accounting_status':'incomplete; see measurement-limitations.json'}
(c/'rocq/report/evidence/artifact-acceptance.json').write_text(json.dumps(d,indent=2)+'\n');print(json.dumps(d,indent=2))
assert not actual.errors,actual.errors
assert all('proof runtime model/effort:'in e for e in default.errors)
for stage in ['prepare','cbmc','align','rocq']:
 for row in json.loads((c/stage/'handoff.json').read_text())['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
print('Every current handoff hash matches. Extra refutation goal explicitly validated.')
