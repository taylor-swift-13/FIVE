#!/usr/bin/env python3
from pathlib import Path
import importlib.util
attempt=Path(__file__).resolve().parent
root=attempt.parents[6]
shared=root/'crazyflie/models/pidReset/rocq/support/replay.py'
spec=importlib.util.spec_from_file_location('pid_reset_replay',shared);module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
extra=[root/'crazyflie/models/pidReset/align/model/compcert-manifest.json',root/'crazyflie/models/pidReset/prepare/source/pidReset.c',root/'crazyflie/models/pidReset/prepare/source/bindings.json',root/'crazyflie/models/pidReset/prepare/report/evidence/runtime-config.json']
module.main(attempt,root,root/'crazyflie/models/pidReset/rocq/report/evidence/build-config.json',extra,72)
