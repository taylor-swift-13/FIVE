#!/usr/bin/env python3
from pathlib import Path
import runpy,sys
root=Path(__file__).resolve().parents[7]
sys.argv=[str(root/'paparazzi/models/update_median_filter_f/rocq/support/check_median.py'),'--family','termination_v2',*sys.argv[1:]]
runpy.run_path(sys.argv[0],run_name='__main__')
