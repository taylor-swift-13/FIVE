
from pathlib import Path
p=Path('paparazzi/models/float_quat_of_rmat/rocq/support/Live.v');s=p.read_text()
s=s.replace('left;apply OUT with(id:=QS._q)(ty:=qptr);exact(lv_qlook L)','left;intro EQ;apply(OUT QS._q sq qptr(lv_qlook L));symmetry;exact EQ')
s=s.replace('left;apply OUT with(id:=QS._rm)(ty:=mptr);exact(lv_wlook L)','left;intro EQ;apply(OUT QS._rm sw mptr(lv_wlook L));symmetry;exact EQ')
s=s.replace('left;apply OUT with(id:=id)(ty:=tfloat);exact LOOK','left;intro EQ;apply(OUT id b tfloat LOOK);symmetry;exact EQ')
p.write_text(s)
