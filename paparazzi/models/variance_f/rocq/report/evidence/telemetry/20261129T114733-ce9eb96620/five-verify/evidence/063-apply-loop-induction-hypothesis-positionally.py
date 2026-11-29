from pathlib import Path
p=Path('paparazzi/models/variance_f/rocq/support/Loop.v')
s=p.read_text().replace('eapply H with(m:=Z.to_nat(N-(i+1)))(m0:=mf)(i:=i+1).\n     + rewrite REM;apply Z2Nat.inj_lt;lia.\n     + reflexivity.\n     + lia.\n     + exact CF.','refine(H (Z.to_nat(N-(i+1))) _ (i+1) mf _ _ CF).\n     + rewrite REM;apply Z2Nat.inj_lt;lia.\n     + reflexivity.\n     + lia.')
p.write_text(s)
