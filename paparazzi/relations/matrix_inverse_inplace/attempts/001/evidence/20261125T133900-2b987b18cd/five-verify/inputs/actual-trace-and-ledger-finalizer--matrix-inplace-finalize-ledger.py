from pathlib import Path
import sys,json,re
r=Path('/home/yangfp/five');sys.path.insert(0,str(r/'scripts'))
from five_telemetry import Run,dump,sha
from example_proof_gate import validate_current
from compcert_gate import check_spec_recheck
rel=r/'paparazzi/relations/matrix_inverse_inplace';a=rel/'attempts/001';e=a/'evidence';status=json.loads((rel/'problem/status.json').read_text());assert status['status']=='proved'and len(status['requested_goals'])==209;validate_current(r,rel/'problem',a,status)
raw=json.loads((e/'cbmc-properties.json').read_text());request=json.loads((e/'inputs/request.json').read_text());manifestp=r/request['model_manifest']['path'];manifest=json.loads(manifestp.read_text());bindings=json.loads((e/'exact-bindings.json').read_text());assert status['requested_goals']==[x['requested_goal']for x in bindings]
run=Run(Path('/tmp/matrix-inplace-current-run').read_text().strip());meta=run.read('run.json');assert meta['status']=='passed';common=json.loads((e/'kernel-evidence.json').read_text())
canonical={x['path']:x['sha256']for x in[manifest['files']['Source.v'],manifest['files']['Execution.v']]}
for i,(name,h)in enumerate(canonical.items()):
 assert sha(r/name)==h and any(x.get('sha256')==h for x in meta['inputs'])
 if not any(Path(x['source']).resolve()==(r/name).resolve()and x.get('sha256')==h for x in run.read('run.json')['inputs']):run.capture(r/name,'canonical-model-alias-'+str(i),'inputs')
receipt={**common,'theorems':[x['theorem']for x in bindings[8:]],'dependency_sha256':{**common['dependency_sha256'],**canonical},'model_binding':'Canonical Source/Execution aliases verified byte-for-byte equal to actually compiled snapshots in this same run. Original C/native/harness are separate provenance, never claimed as Rocq compilation.','provenance_inputs':{'original_C':{'kind':'frozen-C-source-provenance','path':manifest['source']['path'],'sha256':manifest['source']['sha256'],'backend_manifest':str(manifestp.relative_to(r)),'backend_manifest_sha256':sha(manifestp),'actual_cbmc_run':raw['run'],'actual_cbmc_input_sha256':raw['input_sha256'][manifest['source']['path']]}}}
dump(e/'property-kernel-evidence.json',receipt)
cbraw=r/raw['raw_json'];blocks=json.loads(cbraw.read_text());props=[x for b in blocks for x in b.get('result',[])];assert len(props)==201 and len({p['property']for p in props})==201
failed=[p for p in props if p['status']=='FAILURE'];assert len(failed)==1 and failed[0]['property']=='main.assertion.6';trace=failed[0]['trace']
def visible(t):return t.get('stepType')=='assignment'and not t.get('hidden')
def rec(i,t):return {'trace_step':i,'lhs':t.get('lhs'),'source_location':t.get('sourceLocation'),'value':t.get('value')}
writes=[rec(i,t)for i,t in enumerate(trace)if visible(t)and re.fullmatch(r'(dis|alias)\.a\[[0-3]l?\]',t.get('lhs',''))and str(t.get('sourceLocation',{}).get('file','')).endswith('float_mat_inv_2d.c')]
assert len(writes)==8
expected_d=['3f000000','80000000','80000000','3e800000'];expected_a=['3f000000','80000000','80000000','3d800000'];expected_s=['40000000','00000000','00000000','40800000']
hexvalue=lambda t:format(int(t['value']['binary'],2),'08x')
assert[hexvalue(t)for t in writes[:4]]==expected_d and[hexvalue(t)for t in writes[4:]]==expected_a
initial={};final={};flags={};det=[];unknown=[]
for i,t in enumerate(trace):
 if not visible(t):continue
 lhs=t.get('lhs','');v=t.get('value',{})
 if lhs=='det'and str(t.get('sourceLocation',{}).get('file','')).endswith('float_mat_inv_2d.c'):det.append(rec(i,t))
 if re.fullmatch(r'(src|dis|alias)\.a\[[0-3]l?\]',lhs):initial.setdefault(lhs,rec(i,t))
 if re.fullmatch(r'(wd|wa|ws)\[[0-3]l?\]',lhs):final[lhs]=rec(i,t)
 if lhs in['rd','ra']:flags[lhs]=rec(i,t)
 if v.get('name')=='unknown':unknown.append(rec(i,t))
assert len(det)==2 and all(hexvalue(t)=='41000000'for t in det)
for name,expected in [('wd',expected_d),('wa',expected_a),('ws',expected_s)]:assert[hexvalue(final[next(k for k in final if re.fullmatch(name+r'\['+str(j)+r'l?\]',k))])for j in range(4)]==expected
assert all(int(flags[x]['value']['binary'],2)==0 for x in['rd','ra'])
replay={'schema':'five-cbmc-counterexample-replay/1','status':'reproduced','property_id':'main.assertion.6','request_sha256':raw['request_sha256'],'backend_manifest_sha256':sha(manifestp),'cbmc_json_sha256':sha(cbraw),'actual_raw_trace_steps':len(trace),'input_state':{'kind':'source-analysis-selected fixed witness, independently reproduced by CBMC; not an unrestricted-input discovery','initial_visible_matrix_cells':list(initial.values()),'unknown_raw_values':unknown,'memory_family':'Six distinct real allocated initialized objects as Spec.Nonvacuity/HarnessCase; symbolic Csem block identities are not fabricated CBMC pointer-byte encodings.'},'fault_operation':{'kind':'functional equivalence assertion fails; no language UB is claimed','failed_assertion':failed[0]['sourceLocation'],'cause_last_write':writes[-1],'description':'Original first alias store replaces input[0]=2 by0.5; final original in[0]/fixed initial det8 writes0.0625.'},'memory_prefix':{'actual_visible_original_C_output_writes':writes,'actual_original_det_assignments':det,'note':'CBMC hidden initialization, library helper variables and IR steps are not claimed to be original C statements or Csem step-isomorphism.'},'bit_observations':{'disjoint_words_hex':expected_d,'alias_words_hex':expected_a,'source_words_hex':expected_s,'actual_copy_element_assignments':list(final.values()),'actual_status_assignments':flags,'frame':'Original source/guards checked by actual SUCCESS properties and proved by HarnessReplay/PacketFrame/harness_sentinels; no extra trace stores invented.'},'formal_replay':{'theorem':'FiveMatrixInplaceAttempt001.Proof.counterexample_proved','type':'FiveMatrixInplace.Spec.Counterexample','kernel_evidence':str((e/'kernel-evidence.json').relative_to(r))}}
dump(e/'counterexample-replay.json',replay)
text=(rel/'problem/Spec.v').read_text();kinds={}
for name,k in re.findall(r'\("([^\"]+)"%string,([^;\n]+)',text[text.index('Definition property_table'):]):
 m=re.search(r'Kmemory|Kmath|Kcopy|Kassert\s+\d+',k)
 if m:kinds[name]=m.group(0)
assert len(kinds)==201
ledger={'schema':'five-cbmc-rocq-recheck/1','status':'refuted','summary':{'proved':200,'refuted':1,'primary_counterexample':'main.assertion.6'},'request_sha256':raw['request_sha256'],'backend_manifest_sha256':sha(manifestp),'verification_method':'traditional-bounded-model-checking','cbmc_run':raw['run'],'cbmc_command_id':raw['command_id'],'cbmc_json':raw['raw_json'],'cbmc_input_sha256':raw['input_sha256'],'properties':[]};mapped=[]
for p,b in zip(props,bindings[8:]):
 assert p['property']==b['requested_goal'];kind=kinds[p['property']]
 meaning={'Kmemory':'All-reachable original-Csem NoError plus full four-element address validity/alignment/no-wrap; actual caller permissions survive allocation/stores/cleanup.','Kmath':'Every actual reachable ExprState carries FP operation finite32 guards and nonzero division denominator8. All seven source arithmetic locations, not only final result.','Kcopy':'Actual memcpy semantics/safety/word observation; Harness.three_copy_positions derives each of three CopyPre instances from real six-object HarnessCase and both actual call posts/access frames; includes constant16-byte temporary/caller bounds.'}.get(kind,'Exact actual calls, outputs/status/frame and memcpy word observations in HarnessReplay; Csem expected assertions true and full pair assertion false. Initial/input bits and all signedzeros retained.')
 row={'property_id':p['property'],'cbmc_status':p['status'],'status':'refuted'if p['status']=='FAILURE'else'proved','scope':{'preconditions':str((e/'inputs/scope.json').relative_to(r)),'location':p['sourceLocation'],'observation':p['description'],'memory':'Three initialized24-byte packets with float[4]atoffset4 and guards0/20, three distinct16-byte copy arrays; actual disjoint then exactalias calls; caller outside-array byte frames.','calls':2,'unwind':8,'rocq_adapter':kind,'source_binding':str((e/'property-bindings.json').relative_to(r)),'meaning':meaning},'theorem':b['theorem'],'evidence':[str((e/'property-kernel-evidence.json').relative_to(r))]}
 if p['status']=='FAILURE':row['counterexample_replay']=str((e/'counterexample-replay.json').relative_to(r))
 ledger['properties'].append(row);mapped.append({'property_id':p['property'],'status':row['status'],'source_location':p['sourceLocation'],'description':p['description'],'adapter':kind,'canonical_type':b['type'],'theorem':b['theorem'],'meaning':meaning})
dump(e/'property-bindings.json',{'schema':'five-cbmc-property-bindings/1','specification_sha256':sha(rel/'problem/Spec.v'),'request_sha256':raw['request_sha256'],'properties':mapped});dump(e/'spec-recheck.json',ledger)
result=check_spec_recheck(r,e/'spec-recheck.json',raw['request_sha256'],sha(manifestp),manifest['source']['path'],canonical);assert result['proved']==200 and result['refuted']==1;dump(e/'ledger-validation.json',result);run.render()
print('Actual209 status/current gate, full201 ledger and actual188-step trace replay accepted:200proved,1refuted')
