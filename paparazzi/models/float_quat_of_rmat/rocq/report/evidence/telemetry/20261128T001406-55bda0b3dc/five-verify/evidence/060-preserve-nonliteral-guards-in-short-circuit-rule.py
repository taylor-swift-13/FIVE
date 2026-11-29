
from pathlib import Path
p=Path('paparazzi/models/float_quat_of_rmat/rocq/support/ShortCircuit.v');s=p.read_text()
s=s.replace('literal RV a=true','literal RV a=false')
s=s.replace('(C:=fun x=>Eseqand x b ty);[constructor;constructor|','(C:=fun x=>Eseqand x b ty);[exact(ctx_seqand RV(fun x=>x)b ty(ctx_top RV))|')
s=s.replace('(C:=fun x=>Eseqand x b tint);[constructor;constructor|','(C:=fun x=>Eseqand x b tint);[exact(ctx_seqand RV(fun x=>x)b tint(ctx_top RV))|')
p.write_text(s)
