
from pathlib import Path
p=Path('paparazzi/models/float_rmat_comp/rocq/support/Body.v');s=p.read_text()
s=s.replace('eapply form_matrix;[cbn;auto 10|lia]', '|'.join('eapply form_matrix with(i:='+str(i)+');[cbn;auto 10|lia]'for i in range(9)))
s=s.replace('all:match goal with |- ?G=>idtac G end.\n','')
p.write_text(s)
