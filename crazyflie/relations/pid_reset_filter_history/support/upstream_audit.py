#!/usr/bin/env python3
"""Read a pinned public source archive without extracting or executing it."""
from pathlib import Path
import argparse,hashlib,io,json,re,tarfile,urllib.request
parser=argparse.ArgumentParser();parser.add_argument('--output',required=True);args=parser.parse_args()
root=Path(__file__).resolve().parents[4];out=Path(args.output).resolve();out.mkdir(parents=True,exist_ok=True)
commit='d794c5ca081d19aa1e1bbcb6fd4a3711784fb8b1';url='https://codeload.github.com/bitcraze/crazyflie-firmware/tar.gz/'+commit
request=urllib.request.Request(url,headers={'User-Agent':'FIVE-pinned-source-contract-review'})
with urllib.request.urlopen(request,timeout=60)as response:data=response.read(64*1024*1024+1)
assert len(data)<=64*1024*1024,'archive exceeds review bound'
digest=lambda b:hashlib.sha256(b).hexdigest();sha=lambda p:digest(p.read_bytes())
strip=re.compile(r'//[^\n]*|/\*[\s\S]*?\*/|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'')
def code_only(text):return strip.sub(lambda m:''.join('\n'if c=='\n'else' 'for c in m.group()),text)
pattern=re.compile(r'\b(pidReset|filterReset|lpf2pReset|lpf2pInit|attitudeControllerResetRollAttitudePID|attitudeControllerResetPitchAttitudePID|attitudeControllerResetAllPID|positionControllerResetAllPID|positionControllerResetAllfilters)\s*\(')
old=root/'crazyflie/models/pidUpdate/prepare/report/evidence/upstream';matches=[];files=[];scanned=0;core={}
with tarfile.open(fileobj=io.BytesIO(data),mode='r:gz')as archive:
 for member in archive.getmembers():
  if not member.isfile()or not member.name.endswith(('.c','.h')):continue
  path=member.name.split('/',1)[1];content=archive.extractfile(member).read();scanned+=1
  if path in['src/utils/src/pid.c','src/utils/interface/pid.h']:core[path]=digest(content)
  text=content.decode('utf-8',errors='replace');plain=code_only(text);hits=list(pattern.finditer(plain))
  if not hits:continue
  existing=old/path
  if existing.is_file()and sha(existing)==digest(content):snapshot=existing
  else:snapshot=out/'sources'/path;snapshot.parent.mkdir(parents=True,exist_ok=True);snapshot.write_bytes(content)
  filehits=[];lines=text.splitlines()
  for hit in hits:
   lineno=plain.count('\n',0,hit.start())+1;line=lines[lineno-1];prefix=plain[plain.rfind('\n',0,hit.start())+1:hit.start()].strip()
   kind='declaration'if path.endswith('.h')else('definition'if prefix in['void','float','static void','static float']else'call')
   row={'symbol':hit.group(1),'path':path,'line':lineno,'classification':kind,'source_line':line,'context_start':max(1,lineno-5),'context':lines[max(0,lineno-6):min(len(lines),lineno+7)],'source_sha256':digest(content),'snapshot':str(snapshot.relative_to(root))};matches.append(row);filehits.append(lineno)
  files.append({'path':path,'sha256':digest(content),'snapshot':str(snapshot.relative_to(root)),'matched_lines':filehits})
assert core['src/utils/src/pid.c']=='a3d6ec109253f3ceb28267ad5b4c92561341136dd931b1d117251acbac7d4d95'
assert core['src/utils/interface/pid.h']=='58a8b3f57ab7914e278ef6d838abce0aaaee17ccd72e1f2eeaaca349ba5b87fd'
result={'schema':'five-upstream-caller-audit/1','status':'scanned','repository':'https://github.com/bitcraze/crazyflie-firmware','commit':commit,'archive_url':url,'archive_sha256':digest(data),'archive_bytes':len(data),'c_header_files_scanned':scanned,'lexical_policy':'All regular .c/.h in the pinned committed archive; C comments/string/character literals removed while retaining line positions. Function definitions/header prototypes labelled separately; all other lexical call sites retained for human protocol review. No source archive extraction or downloaded execution.','limitations':['Committed archive only; submodule/generated configurations and flight execution/reachability are not proved.','Lexical call sites plus actual source contexts support documentation review, not whole-firmware control-flow verification.'],'files':files,'matches':matches}
(out/'audit.json').write_text(json.dumps(result,indent=2)+'\n')
from collections import Counter
print(json.dumps({'status':'scanned','commit':commit,'archive_bytes':len(data),'c_header_files_scanned':scanned,'matched_files':len(files),'symbol_counts':dict(Counter(x['symbol']for x in matches)),'evidence':str(out/'audit.json')},indent=2))
