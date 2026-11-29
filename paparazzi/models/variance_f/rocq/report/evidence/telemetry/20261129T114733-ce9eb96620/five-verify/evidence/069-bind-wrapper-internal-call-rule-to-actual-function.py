from pathlib import Path
p=Path('paparazzi/models/variance_f/rocq/support/Entry.v')
s=p.read_text().replace('eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).','eapply Control.internal_function_total with(f:=W)(e:=e)(m1:=ma)(m2:=m).')
p.write_text(s)
