
from pathlib import Path
base=Path('/home/yangfp/.opam/five/lib/coq/user-contrib/compcert')
for rel,terms in [('common/Memdata.v',['Definition encode_val','Definition decode_val']),('cfrontend/Ctypes.v',['Definition sizeof','Tunion']),('cfrontend/Csem.v',['sem_cast'])]:
 p=base/rel;lines=p.read_text().splitlines();print('FILE',p)
 for i,l in enumerate(lines):
  if any(t in l for t in terms):
   lo=i;hi=min(len(lines),i+(38 if 'Memdata' in rel else 3))
   for j in range(lo,hi):print(f'{j+1}: {lines[j]}')
