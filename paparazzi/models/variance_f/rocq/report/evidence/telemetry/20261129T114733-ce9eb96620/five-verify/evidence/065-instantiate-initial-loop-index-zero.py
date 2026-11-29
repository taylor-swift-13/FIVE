from pathlib import Path
p=Path('paparazzi/models/variance_f/rocq/support/Loop.v');p.write_text(p.read_text().replace('eapply loop_skip_total;[exact ENV','eapply loop_skip_total with(i:=0);[exact ENV'))
