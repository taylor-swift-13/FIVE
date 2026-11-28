from pathlib import Path
import json,hashlib,sys
r=Path('/home/yangfp/five'); c=r/'paparazzi/models/get_transport_delay'
p=c/'rocq/report/evidence/native-cbmc-reuse-audit.json'
props=json.loads((c/'cbmc/properties.json').read_text())
raw=json.loads((r/props['original_json']).read_text())
rows=[x for msg in raw for x in msg.get('result',[]) if 'property' in x]
assert [(x['property'],x['status']) for x in rows]==[(x['property'],x['status']) for x in props['properties']]
failed=[x for x in rows if x['status']=='FAILURE']
assert len(rows)==25 and len(failed)==1 and failed[0]['property']=='get_transport_delay.array_bounds.1'
observations=[{'lhs':x.get('lhs'),'value':x.get('value',{}).get('data')} for x in failed[0].get('trace',[]) if x.get('stepType')=='assignment' and x.get('lhs') in ('read_index','td.delay_samples','td.write_index')]
idx=json.loads((c/'cbmc/caller-checks/index.json').read_text());summary=[]
for ch in idx['checks']:
 assert hashlib.sha256((c/ch['harness']).read_bytes()).hexdigest()==ch['harness_sha256']
 actual=json.loads((r/ch['raw_json']).read_text()); rr=[x for msg in actual for x in msg.get('result',[]) if 'property' in x]
 counts={}
 for row in rr:counts[row['status']]=counts.get(row['status'],0)+1
 assert counts==ch['counts']
 summary.append({'name':ch['name'],'counts':counts,'raw_json':ch['raw_json'],'raw_sha256':hashlib.sha256((r/ch['raw_json']).read_bytes()).hexdigest(),'exit_code':ch['exit_code'],'harness':ch['harness'],'harness_sha256':ch['harness_sha256']})
receipt={'schema':'five-existing-native-cbmc-audit/1','method':'Inspect recorded traditional original-C results, sources and full original property ledger; no new CBMC or Rocq CBMC recheck run','ordinary_properties':25,'ordinary_success':24,'ordinary_failure':1,'failed_id':failed[0]['property'],'trace_observations':observations,'raw_json':props['original_json'],'raw_sha256':hashlib.sha256((r/props['original_json']).read_bytes()).hexdigest(),'caller_checks':summary,'cbmc_recheck':{'mode':'none'}}
p.write_text(json.dumps(receipt,indent=2)+'\n')
print(json.dumps({'ordinary':[25,24,1],'caller_counts':[{x['name']:x['counts']} for x in summary],'trace':observations}))
