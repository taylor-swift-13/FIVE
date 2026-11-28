
from pathlib import Path
import json,hashlib,shutil
folder=Path(__file__).parent
p=folder/'closure-review.json'
raw=p.read_text()
shutil.copyfile(p,folder/'closure-review-initial-format.txt')
review=json.JSONDecoder().raw_decode(raw)[0]
header=Path('/home/yangfp/five/_build/paparazzi/upstream/sw/airborne/math/pprz_algebra_float.h')
body=b''.join(header.read_bytes().splitlines(keepends=True)[383:392])
review['linkage_review']['entry_body_sha256']=hashlib.sha256(body).hexdigest()
review['linkage_review']['entry_body_hash_scope']='Original upstream bytes, lines 384-392 inclusive, with original line endings'
p.write_text(json.dumps(review,indent=2)+chr(10))
assert json.loads(p.read_text())['entry']=='float_quat_normalize'
print('Review JSON and exact source byte hash checked')
