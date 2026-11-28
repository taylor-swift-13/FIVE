#!/usr/bin/env python3
from pathlib import Path
import runpy,sys
root=next(p for p in Path(__file__).resolve().parents if (p/'scripts/five_telemetry.py').is_file())
sys.argv[1:1]=['--module','FiveClosedFilterSafetyAttempt001.Proof','--module','FiveClosedFilterSafetyAttempt001.GoalBinding']
runpy.run_path(str(root/'crazyflie/relations/pid_complete_reset/attempts/003/check.py'),run_name='__main__')
