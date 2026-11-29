from pathlib import Path
import json,hashlib,collections
root=Path.cwd();c=root/'paparazzi/models/float_mat_invert'
state=json.loads(Path('/tmp/five-inverse-bug-state.json').read_text());run=Path(state['runs']['five-cbmc'])
meta=json.loads((run/'run.json').read_text());archive=c/'cbmc/report/evidence/telemetry'/run.parent.name/run.name
replays=[]
for opt in ['0','2']:
 cmd=next(x for x in meta['commands']if x['id'].endswith('native-replay-and-domain-enumeration-O'+opt))
 lines=(run/cmd['stdout']).read_text().splitlines();values=[json.loads(x)for x in lines if x.startswith('{')]
 assert len(values)==3 and values[2]=={'nonsingular_inputs':48,'numerical_failures':12,'frame_failures':0}
 for w in values[:2]:assert not w['finite']and not w['correct']and w['frame_unchanged']and w['FE_INVALID']==1 and w['FE_DIVBYZERO']==1
 replays.append({'compiler':'gcc','optimization':'-O'+opt,'flags':['-std=c99','-fno-fast-math','-frounding-math','-ffp-contract=off'],'command_id':cmd['id'],'stdout':str((archive/cmd['stdout']).relative_to(c)),'cbmc_witness':values[0],'minimal_permutation':values[1],'enumeration':values[2]})
(c/'cbmc/native-replay.json').write_text(json.dumps({'status':'reproduced','scope':'Observed native x86-64 Linux GCC execution, separately from CBMC semantics. NaN bit patterns below are observations, not a cross-backend bit-equivalence claim.','replays':replays},indent=2)+'\n')
(c/'cbmc/report').mkdir(parents=True,exist_ok=True)
(c/'cbmc/report/report.md').write_text("""# float_mat_invert: numerical counterexample found

**Refuted:** finite nonsingular input does not guarantee a finite or correct inverse. CBMC 6.11.0 checked the unchanged original C body and emitted 143 properties: 139 SUCCESS, 4 FAILURE. The expected verifier exit code is 10. This is a confirmed numerical algorithm defect on ordinary valid inputs, not a discovered pointer/bounds error.

[Request](../request.json), [harness](../harness.c), [all original properties](../properties.json), [results and actual command](../results.json), [counterexamples and full-trace pointers](../counterexamples.json), [selected CBMC witness](../cbmc-witness.json), [native replay](../native-replay.json), [replay source](../replay.c), [checker](../check.py), [costs](costs.json).

## Actual failures

| Original property ID | Result |
| --- | --- |
| float_mat_invert.float-division-by-zero.1 | Floating division by zero at a[i][j] / t |
| float_mat_invert.NaN.1 | NaN generation on the same division |
| main.assertion.6 | Returned inverse entry is not finite |
| main.assertion.7 | Returned inverse does not match the exact dyadic reference (signed zeros explicitly equivalent) |

All other emitted checks, including input-byte preservation, four canaries, memory/pointer/bounds and integer/shift checks, are SUCCESS within this harness scope. Failure IDs are source properties, not counts of distinct inputs or of individual matrix cells.

## Input and root cause

The selected completed-return CBMC trace uses n=2, A=[[0,-1],[1,-1]], determinant 1. Its exact inverse is [[-1,1],[-1,0]]. All source input floats are -1,0 or 1, and input/output row arrays are distinct valid objects.

The original code takes t=a[i][i] directly (upstream line 964), then divides by t (line 967), without swapping rows or checking a zero pivot. At i=0 the pivot is zero, although the matrix is nonsingular. The simpler witness A=[[0,1],[1,0]], determinant -1, has A^-1=A and fails for the same reason.

Both witnesses were replayed with the exact original body at GCC -O0 and -O2, with fast math disabled, rounding semantics enabled and FP contraction disabled. Each returned four NaNs, raised FE_INVALID and FE_DIVBYZERO, and preserved input bytes and canaries. Observed native output bits were ffc00000 for all four cells; no claim is made that all backends choose that NaN payload/sign.

Independent native enumeration at both optimization levels found 12 numerical failures among all 48 nonsingular 2x2 matrices over {-1,0,1}, with 0 frame failures. This finite family is not a proof about every nonsingular matrix.

## Scope and reproduction

Traditional CBMC uses --64 --little-endian --c99, bounds/pointer/signed-overflow/integer-div-zero/float-div-zero/NaN/undefined-shift checks, --unwind 17 --unwinding-assertions --json-ui --trace. The longest harness loop has 16 iterations; original inverse loops have at most 4 for n=2. No unwinding property was emitted by this run; all retained numerical traces reach the actual checked operation or post-return assertion.

Output comparison observes all 32 bits per float and explicitly allows the two signed-zero encodings to denote the same numerical inverse entry. The expected values are exact dyadic binary32 numbers because determinants in this family are +/-1 or +/-2. Sixteen input bytes and four guard words are checked separately.

Run `python3 paparazzi/models/float_mat_invert/cbmc/check.py` to reproduce CBMC and native checks, or add --native-only / --metadata-only. A fresh telemetry run should be used when recording new resource receipts. The checker expects the known refutation rather than treating a verifier failure as program correctness.

Original source/license/provenance and all actual trace JSON are retained. No function replacement, pivot fix, VLA specialization or external numerical stub was used. CompCert rejected the unchanged runtime-sized array; no CompCert model or Rocq proof is claimed, and no recheck artifact is generated.
""")
checker=r'''#!/usr/bin/env python3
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
'''
(c/'cbmc/check.py').write_text(checker)
print(json.dumps({'native_O0_O2':'same numerical failures; intact frame','domain_inputs':48,'numerical_failures':12,'formal_proof':'not claimed'}))
