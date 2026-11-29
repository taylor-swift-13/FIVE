from pathlib import Path
p=Path('paparazzi/models/float_rmat_integrate_fi/rocq/support/Copy.v');p.write_text(p.read_text().replace('Events.possible_trace_nil','Determinism.possible_trace_nil'))