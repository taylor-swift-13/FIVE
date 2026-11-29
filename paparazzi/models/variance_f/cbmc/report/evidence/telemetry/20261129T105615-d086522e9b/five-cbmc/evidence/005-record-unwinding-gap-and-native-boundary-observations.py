from pathlib import Path
import json,collections,time
root=Path.cwd();c=root/'paparazzi/models/variance_f';s=json.loads(Path('/tmp/five-variance-state.json').read_text());r=Path(s['runs']['five-cbmc']);meta=json.loads((r/'run.json').read_text())
cmd=next(x for x in meta['commands']if x['id'].endswith('short-bound-original-variance'))
data=json.loads((r/cmd['stdout']).read_text());props=[p for row in data for p in row.get('result',[])]
bad=[p for p in props if p['status']=='FAILURE']
assert bad and all('unwind'in p['property']for p in bad),[(p['property'],p.get('description'))for p in bad]
archive=c/'cbmc/report/evidence/telemetry'/r.parent.name/r.name
(c/'cbmc/properties.json').write_text(json.dumps(props,indent=2)+'\n')
res={'status':'inconclusive','entry':'variance_f','run':str(archive.relative_to(c)),'command_id':cmd['id'],'argv':cmd['argv'],'exit_code':cmd['exit_code'],'json_stdout':str((archive/cmd['stdout']).relative_to(c)),'input_sha256':json.loads((c/'prepare/source/bindings.json').read_text())['sha256'],'scope':json.loads((c/'cbmc/request.json').read_text()),'counts':dict(collections.Counter(p['status']for p in props)),'failed_properties':[p['property']for p in bad],'interpretation':'Only loop unwinding failed. No completed numerical counterexample was found within unwind 16; post-return assertions are not covered. This is not a proof of zero variance or program correctness.','cbmc_recheck':{'mode':'none'}}
(c/'cbmc/results.json').write_text(json.dumps(res,indent=2)+'\n')
native=[]
for opt in ['0','2']:
 cmd=next(x for x in meta['commands']if x['id'].endswith('native-replay-O'+opt))
 rows=[json.loads(x)for x in(r/cmd['stdout']).read_text().splitlines()if x.startswith('{')]
 assert len(rows)==5 and next(x for x in rows if x['n']==65536)['is_nan']
 assert all(x['input_frame_unchanged']for x in rows)
 native.append({'optimization':'-O'+opt,'command_id':cmd['id'],'stdout':str((archive/cmd['stdout']).relative_to(c)),'observations':rows})
(c/'cbmc/native-replay.json').write_text(json.dumps({'status':'reproduced','replays':native,'scope':'Observed native results, not a formal equivalence claim. NaN at 65536 under O0/O2; FE_INVALID differs under optimization and is not a proof goal.'},indent=2)+'\n')
(c/'cbmc/report').mkdir(exist_ok=True)
(c/'cbmc/report/report.md').write_text("""# variance_f bounded check and native replay

Traditional CBMC on the unchanged source at n=65536, unwind 16, is inconclusive: only loop-unwinding assertions fail. The actual loop cannot finish within the chosen bound; post-return numerical assertions are not covered. This is not a passing verification or an intrinsic limitation of CBMC with larger bounds.

[Harness](../harness.c), [request](../request.json), [all actual properties and traces](../properties.json), [results and complete command](../results.json), [native replay](../native-replay.json), [costs](costs.json).

Native GCC O0/O2 with fast math disabled both return NaN for 65536 positive-zero samples, and positive zero for lengths 0,1,65535,65537. All input bytes/canaries remain unchanged. The native FE_INVALID observation differs at O2; floating-environment flags are not a formal proof target.

The original uint32 multiplication wraps 65536*65536 to zero before float conversion. Full original-source Csem proof is the next selected stage; no CBMC outcome is used as an axiom, and no independent CBMC recheck question is requested.
""")
print(json.dumps({'counts':res['counts'],'failed':res['failed_properties'],'bounded_result':'inconclusive','native':'NaN at 65536 in both O0/O2'}))
time.sleep(.06)
