
from pathlib import Path
p=Path('paparazzi/models/float_rmat_comp/rocq/support/Body.v')
s=p.read_text().replace('Lemma source_plan:','Lemma source_plan:').replace('|apply pl_skip].\nQed.','|apply pl_skip].\nall:match goal with |- ?G=>idtac G end.\nQed.')
p.write_text(s)
