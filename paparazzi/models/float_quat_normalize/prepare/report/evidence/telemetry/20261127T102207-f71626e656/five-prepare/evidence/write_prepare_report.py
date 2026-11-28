
from pathlib import Path
import json,hashlib,shutil
root=Path('/home/yangfp/five');case=root/'paparazzi/models/float_quat_normalize';ev=case/'prepare/report/evidence'
active=json.loads(Path('/tmp/five-quat-normalize-prepare-active.json').read_text());folder=Path(active['run'])
peer=root/'runs/20261127T102340-ecab79db10/five-prepare'
shutil.copyfile(peer/'evidence/closure-review.json',ev/'closure-review.json')
meta={};last={}
for line in Path(active['session']).read_text().splitlines():
 try:d=json.loads(line)
 except json.JSONDecodeError:continue
 if d.get('type')=='session_meta':
  p=d.get('payload',{});meta={'id':p.get('id'),'timestamp':p.get('timestamp'),'originator':p.get('originator'),'cli_version':p.get('cli_version')}
 elif d.get('type')=='turn_context':
  p=d.get('payload',{});last={'model':p.get('model'),'reasoning_effort':p.get('effort',p.get('reasoning_effort'))}
runtime={'schema':'five-runtime-config/1','session':meta,'observed':last,'requested':{'model':None,'reasoning_effort':None,'reason':'User selected preparation only; no model or effort override.'},'source_kind':'Codex session metadata and turn_context only; no conversation or reasoning content retained.'}
(ev/'runtime-config.json').write_text(json.dumps(runtime,indent=2)+'\n')
commands=json.loads((folder/'run.json').read_text()).get('commands',[])
report="""# float_quat_normalize — prepare

Status: passed for preparation. No CBMC checking, CompCert model export, problem authoring or proof attempt was requested or run.

## Frozen entry and source

Original Paparazzi revision: abfee3dd56eeab12c528635504a429db3daf409a. Entry: void float_quat_normalize(struct FloatQuat *q), originally static inline at sw/airborne/math/pprz_algebra_float.h:383-392. Full original headers and COPYING are retained under evidence/upstream/. The original function body, norm helper, FloatQuat layout and SQUARE macro are retained exactly; only the entry linkage is made external. prepare/extraction.json and evidence/source-validation.json record exact slices and checks.

## Target and actual binding

CompCert 3.17 x86-64/Linux standard ABI, LP64, little endian, IEEE binary32, nearest ties to even. The unchanged CompCert target float.h fixes FLT_MIN to 0x1p-126F. A frozen target-only stdint.h supplies unsigned-int uint32_t and unsigned-long uint64_t. Both GCC and CompCert accepted compile-time pointer, integer, float and struct layout checks.

The original sqrtf call is explicitly mapped to the unchanged repository five_sqrtf.c (SHA-256 ba19f7684dc74b1e279c00e57cb9afe974d3e904f849397c990e7b7f49b6918b). This concrete integer-restoring software implementation is shared by later CBMC and CompCert consumers. CompCert's double __builtin_sqrt is not used as a substitute for binary32 sqrtf. The selected call closure has three definitions and no unresolved external calls. No input-domain restrictions were added.

## Minimum checks

GCC C99 with -Wall -Wextra -Werror -pedantic syntax checking passed. CompCert -S -O0 compilation passed. Both compilers accepted target layout checks. Assembly outputs are preparation checks, not formal execution models or correctness proofs. Source-preservation checks passed. One unsupported ccomp -print-includes discovery probe failed; its original failure is retained in telemetry. A control-wrapper quoting error was corrected before its metered subprocess was launched; its record is retained without inventing CPU/RSS observations.

## Limitations and handoff

No theorem establishes software-square-root correct rounding or equivalence to the original firmware libm, errno, floating exception flags, dynamic rounding or traps. No whole-firmware extraction/GCC/ARM/hardware equivalence is claimed. The selected software sqrt fixture has no separate license notice; its bytes and provenance are retained without asserting a new license. Original Paparazzi GPL-2.0-or-later and the CompCert float.h embedded redistribution notice remain intact.

The next stage consumes prepare/handoff.json and its exact hashed source inputs. CBMC properties, assumptions and bounds must be frozen by a later request; this prepare-only request does not select them. cbmc/, align/ and rocq/ contain no fabricated outputs.

## Recorded costs

Actual parent-session and independent-review boundaries, including failures and retries, are retained in telemetry. Final measured input/output/cache/reasoning tokens, direct elapsed wall time, GNU CPU and sampled RSS are in [costs.json](costs.json). Parent totals contain the child event union and must not be added to the child again. Initial skill/reference discovery and post-finish cost-audit/archive packaging are outside the boundary. Control-wrapper CPU/RSS are outside the launched-tool scope; unknown measurements are not replaced with zero.
"""
(case/'prepare/report/report.md').write_text(report)
print(json.dumps({'runtime':runtime['observed'],'peer_review_sha256':hashlib.sha256((ev/'closure-review.json').read_bytes()).hexdigest(),'report_written':True,'command_record_keys':list(commands[0]) if commands else []},indent=2))
