#!/usr/bin/env python3
from pathlib import Path
import argparse,hashlib,json,shutil,subprocess,tempfile
CASE=Path(__file__).resolve().parents[1]
ROOT=CASE.parents[2]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def metadata(raw_run=None):
 for stage in ['prepare','cbmc']:
  h=CASE/stage/'handoff.json'
  if h.exists():
   for row in json.loads(h.read_text())['outputs']:assert sha(CASE/row['path'])==row['sha256'],row
 req=json.loads((CASE/'cbmc/request.json').read_text())
 assert sha(CASE/'cbmc/harness.c')==req['harness_sha256']
 assert sha(CASE/'prepare/source/float_mat_invert.c')==req['source_sha256']
 source=(CASE/'prepare/source/float_mat_invert.c').read_text()
 upstream=(CASE/'prepare/report/evidence/upstream/pprz_algebra_float.c').read_text()
 start=upstream.index('void float_mat_invert(');body=upstream[start:upstream.index('\n}',start)+2]
 assert source[source.index('void float_mat_invert('):].strip()==body
 result=json.loads((CASE/'cbmc/results.json').read_text())
 rows=json.loads((CASE/'cbmc/properties.json').read_text())['properties']
 assert len(rows)==143 and len([p for p in rows if p['status']=='FAILURE'])==4
 assert {p['property']for p in rows if p['status']=='FAILURE'}==set(result['failed_property_ids'])
 for w in json.loads((CASE/'cbmc/counterexamples.json').read_text())['counterexamples']:
  path=CASE/w['trace']['path']
  if not path.exists() and raw_run is not None:path=Path(raw_run)/'logs'/path.name
  data=json.loads(path.read_text())
  obj=data
  for key in w['trace']['json_pointer'].split('/')[1:]:obj=obj[int(key)]if isinstance(obj,list)else obj[key]
  assert obj and obj[-1]['stepType']=='failure'
 print('Original body, source/harness hashes, emitted ledger and actual trace references match.')
def native():
 w=json.loads((CASE/'cbmc/cbmc-witness.json').read_text())['input']['matrix']
 with tempfile.TemporaryDirectory(prefix='five-inverse-replay-')as td:
  for opt in ['0','2']:
   binary=str(Path(td)/('replay-O'+opt))
   subprocess.run(['gcc','-std=c99','-Wall','-Wextra','-pedantic-errors','-O'+opt,'-fno-fast-math','-frounding-math','-ffp-contract=off',str(CASE/'cbmc/replay.c'),'-lm','-o',binary],check=True)
   for args in [[str(x)for row in w for x in row],[],['--all']]:
    p=subprocess.run([binary,*args],capture_output=True,text=True,check=True)
    r=json.loads(p.stdout)
    if args==['--all']:assert r=={'nonsingular_inputs':48,'numerical_failures':12,'frame_failures':0}
    else:assert not r['finite']and not r['correct']and r['frame_unchanged']and r['FE_INVALID']and r['FE_DIVBYZERO']
    print('-O'+opt,p.stdout.strip())
def cbmc():
 tool=ROOT/'.tools/cbmc/usr/bin/cbmc'
 binary=str(tool)if tool.exists()else shutil.which('cbmc')
 assert binary,'CBMC is unavailable'
 version=subprocess.run([binary,'--version'],capture_output=True,text=True,check=True).stdout
 assert version.startswith('6.11.0'),version
 args=json.loads((CASE/'cbmc/results.json').read_text())['command']['argv']
 args[0]=binary;args[1]=str(CASE/'cbmc/harness.c')
 p=subprocess.run(args,capture_output=True,text=True)
 assert p.returncode==10,(p.returncode,p.stderr)
 data=json.loads(p.stdout);rows=[v for r in data for v in r.get('result',[])]
 expected=set(json.loads((CASE/'cbmc/results.json').read_text())['failed_property_ids'])
 assert {r['property']for r in rows if r['status']=='FAILURE'}==expected
 print('CBMC reproduced the four original failing property IDs.')
if __name__=='__main__':
 ap=argparse.ArgumentParser();g=ap.add_mutually_exclusive_group()
 g.add_argument('--native-only',action='store_true');g.add_argument('--metadata-only',action='store_true')
 ap.add_argument('--raw-run')
 a=ap.parse_args();metadata(a.raw_run)
 if not a.metadata_only:
  if not a.native_only:cbmc()
  native()
