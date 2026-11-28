#!/usr/bin/env python3
"""Cold-compile the frozen source closure and independently check the exact no-error goal."""
from pathlib import Path
import hashlib,json,shutil,subprocess,tempfile
root=Path(__file__).resolve().parents[7]
attempt=Path(__file__).resolve().parent
config=json.loads((attempt/'evidence/build-configuration.json').read_text())
index=json.loads((attempt/'inputs.json').read_text())
for path,digest in {**index['dependency_sha256'],**index.get('semantic_dependencies',{})}.items():
 actual=Path(path) if Path(path).is_absolute() else root/path
 if hashlib.sha256(actual.read_bytes()).hexdigest()!=digest:raise RuntimeError(f'Frozen input changed: {actual}')
with tempfile.TemporaryDirectory(prefix='five-stab-no-error-') as tmp:
 b=Path(tmp)/'checked';flags=[]
 for item in config['loadpaths']:
  dest=b/item['directory'];dest.mkdir(parents=True,exist_ok=True);flags+=['-Q',str(dest),item['namespace']]
 for item in config['sources']:
  dst=b/item['path'];dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(root/item['path'],dst)
  subprocess.run(['rocq','compile',*flags,str(dst)],cwd=root,check=True)
 subprocess.run(['rocq','check','-silent',*flags,config['proof_module'],config['certificate_module']],cwd=root,check=True)
 print('Cold-compiled every frozen local dependency; independently kernel-checked the exact generated all-reachable no-error goal and certificate.')
