#!/usr/bin/env python3
from pathlib import Path
import importlib.util
attempt=Path(__file__).resolve().parent;root=attempt.parents[4]
shared=root/'crazyflie/models/pidReset/rocq/support/replay.py'
spec=importlib.util.spec_from_file_location('pid_reset_replay',shared);module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
extra=[root/'crazyflie/models/pidReset/align/model/compcert-manifest.json',root/'crazyflie/models/pidUpdate/align/model/compcert-manifest.json',root/'crazyflie/models/pidReset/prepare/source/pidReset.c',root/'crazyflie/models/pidUpdate/prepare/source/pidUpdate.c',root/'crazyflie/models/pidReset/prepare/source/bindings.json',root/'crazyflie/models/pidUpdate/prepare/source/bindings.json',root/'crazyflie/models/pidReset/prepare/report/evidence/runtime-config.json',attempt/'evidence/inputs/harness.c',attempt/'evidence/inputs/scope.json',attempt/'evidence/inputs/request.json',attempt/'evidence/cbmc-properties.json']
module.main(attempt,root,attempt/'evidence/build-config.json',extra,470)
