#!/usr/bin/env python3
from pathlib import Path
import sys
ROOT=next(p for p in Path(__file__).resolve().parents if (p/'scripts/five_telemetry.py').is_file())
sys.path.insert(0,str(ROOT/'paparazzi/models/variance_f/rocq/support'))
from checker import main
if __name__=='__main__':main('zero_variance_refutation')
