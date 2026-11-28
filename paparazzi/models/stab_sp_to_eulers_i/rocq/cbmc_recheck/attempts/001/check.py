#!/usr/bin/env python3
"""Validate all original CBMC IDs, then cold-check their exact Rocq goal bindings."""
from pathlib import Path
import argparse,hashlib,json,re,shutil,subprocess,sys,tempfile
root=Path(__file__).resolve().parents[7]
attempt=Path(__file__).resolve().parent
case=root/'paparazzi/models/stab_sp_to_eulers_i'
def sha(path):return hashlib.sha256(Path(path).read_bytes()).hexdigest()
def read(path):return json.loads(Path(path).read_text())
def main():
 parser=argparse.ArgumentParser();parser.add_argument('--validate-only',action='store_true');args=parser.parse_args()
 index=read(attempt/'inputs.json');config=read(attempt/'evidence/build-configuration.json')
 for name,digest in {**index['dependency_sha256'],**index.get('semantic_dependencies',{})}.items():
  path=Path(name)if Path(name).is_absolute()else root/name
  if sha(path)!=digest:raise RuntimeError('Frozen input changed: '+str(path))
 ledger=read(case/'rocq/spec-recheck.json');bindings=read(attempt/'property-bindings.json')['properties']
 raw=read(root/ledger['cbmc_json']);original=[row for block in raw for row in block.get('result',[])]
 ids=[r['property']for r in original]
 if len(ids)!=160 or len(set(ids))!=160:raise RuntimeError('Original CBMC scope is not exactly160 unique properties')
 if any(r['status']!='SUCCESS'for r in original):raise RuntimeError('Original statuses changed')
 for rows,key in [(ledger['properties'],'property_id'),(bindings,'property_id'),(read(case/'align/spec-map.json')['properties'],'property_id')]:
  if len(rows)!=160 or {r[key]for r in rows}!=set(ids):raise RuntimeError('An original ID was omitted, duplicated or replaced')
 typed=read(attempt/'goal-bindings.json')
 if len(typed['bindings'])!=162:raise RuntimeError('Exact162 requested goal bindings are missing')
 certified={(r['theorem'],r['type'])for r in typed['bindings']}
 mapped={r['property_id']:r for r in ledger['properties']}
 for row in bindings:
  if (row['theorem'],row['proposition'])not in certified:raise RuntimeError('Original property lacks an exact certified stronger statement: '+row['property_id'])
  if mapped[row['property_id']]['theorem']!=row['theorem']or mapped[row['property_id']]['scope']['canonical_proposition']!=row['proposition']:raise RuntimeError('Original property ledger differs from certified mapping: '+row['property_id'])
 if read(case/'rocq/cbmc_recheck/problem/status.json')['requested_goals']!=[r['requested_goal']for r in typed['bindings']]:raise RuntimeError('Requested goals differ from typed bindings')
 certificate_item=next(r for r in config['sources']if r['module']==config['certificate_module'])
 certificate_path=root/certificate_item['path']
 sys.path.insert(0,str(root/'scripts'))
 from example_proof_gate import certificate_source,validate_current
 if certificate_path.read_text()!=certificate_source(typed['imports'],typed['bindings']):raise RuntimeError('Certificate differs from exact deterministic162 goal bindings')
 validate_current(root,case/'rocq/cbmc_recheck/problem',attempt,read(case/'rocq/cbmc_recheck/problem/status.json'))
 for path in [attempt/'Proof.v',certificate_path,case/'rocq/cbmc_recheck/problem/Spec.v']:
  if re.search(r'\b(?:Admitted|admit|Axiom|Parameter)\b',path.read_text()):raise RuntimeError('Unproved declaration in final goal files: '+str(path))
 sys.path.insert(0,str(root/'scripts'))
 from compcert_gate import check_spec_recheck
 manifest=read(case/'align/model/compcert-manifest.json')
 execution={row['path']:row['sha256']for row in [manifest['source'],manifest['files']['Source.v'],manifest['files']['Execution.v']]}
 result=check_spec_recheck(root,str((case/'rocq/spec-recheck.json').relative_to(root)),ledger['request_sha256'],sha(case/'align/model/compcert-manifest.json'),manifest['source']['path'],execution)
 if result['proved']!=160 or result['refuted']!=0:raise RuntimeError('Original property replay is incomplete')
 if not args.validate_only:
  rocq=config.get('rocq_executable','rocq')
  with tempfile.TemporaryDirectory(prefix='five-stab-original160-')as tmp:
   checked=Path(tmp)/'checked';flags=[]
   for item in config['loadpaths']:
    dst=checked/item['directory'];dst.mkdir(parents=True,exist_ok=True);flags+=['-Q',str(dst),item['namespace']]
   for item in config['sources']:
    dst=checked/item['path'];dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(root/item['path'],dst)
    subprocess.run([rocq,'compile',*flags,str(dst)],cwd=root,check=True)
   subprocess.run([rocq,'check','-silent',*flags,config['proof_module'],config['certificate_module']],cwd=root,check=True)
 print(json.dumps({'status':'passed','original_properties':160,'proved':160,'refuted':0,'exact_typed_bindings':162,'cold_kernel_replay':not args.validate_only},sort_keys=True))
if __name__=='__main__':main()
