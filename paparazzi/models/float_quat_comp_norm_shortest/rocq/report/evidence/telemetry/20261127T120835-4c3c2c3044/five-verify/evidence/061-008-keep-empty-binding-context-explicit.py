
from pathlib import Path
p=Path('paparazzi/models/float_quat_comp_norm_shortest/rocq/support/Pointers.v');s=p.read_text();a=s.index(' - exists m;repeat split;');z=s.index(' - inversion ND',a)
s=s[:a]+r""" - exists m;split;[constructor|];split;[exact L|];split.
   + intros ch bb z perm VA;exact VA.
   + split;[intros id bb p IN;contradiction|intros;reflexivity].
"""+s[z:];p.write_text(s)
