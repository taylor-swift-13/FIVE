
from pathlib import Path
c=Path('paparazzi/models/float_quat_normalize')
p=c/'rocq/support/Closure.v';p.write_text(p.read_text().replace('Lemma internal_body:','Local Opaque SourceClosure.valid_call.\nLemma internal_body:'))
p=c/'rocq/no_error/attempts/001/Proof.v';p.write_text(p.read_text().replace('exists i;reflexivity','exists i;cbn[align_chunk];lia'))
