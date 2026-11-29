from pathlib import Path
p=Path('paparazzi/models/variance_f/rocq/support/Syntax.v')
s=p.read_text().replace('Definition Lit z:=Eval(Vint(Int.repr z))tint.','Definition Lit z:=(Eval(Vint(Int.repr z))tint).').replace('Definition ZF:=Eval(Vsingle Float32.zero)tfloat.','Definition ZF:=(Eval(Vsingle Float32.zero)tfloat).')
p.write_text(s)
