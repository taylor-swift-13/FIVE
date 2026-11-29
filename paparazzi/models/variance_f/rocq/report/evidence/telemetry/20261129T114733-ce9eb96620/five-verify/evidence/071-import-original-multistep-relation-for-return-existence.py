from pathlib import Path
p=Path('paparazzi/models/variance_f/rocq/support/Entry.v');p.write_text(p.read_text().replace('Csem Cexec Cstrategy.','Csem Cexec Cstrategy Smallstep.'))
