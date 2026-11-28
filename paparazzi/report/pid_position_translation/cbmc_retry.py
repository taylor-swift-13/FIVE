import sys,json,shutil
sys.path.insert(0,'paparazzi/report/pid_position_translation');from stages import *
r=Run(json.loads((BASE/'cbmc-run.json').read_text())['run']);p=CASE/'cbmc';source=CASE/'prepare/source/guidance_pid_h_run_pos.c'
shutil.copyfile(p/'harness.c',p/'first_attempt_harness.c')
args=['/home/yangfp/five/.tools/cbmc/usr/bin/cbmc',str(p/'first_attempt_harness.c'),'-I',str(source.parent),'--function','main','--64','--little-endian','--bounds-check','--pointer-check','--signed-overflow-check','--undefined-shift-check','--unwind','1','--unwinding-assertions','--json-ui','--show-properties']
r.command(args,label='first-attempt-emitted-property-index',timeout=30)
r.capture(p/'native_witness.c','native-witness-only-input',area='inputs')
r.command(['gcc','-std=c99','-O2','-fsanitize=undefined','-fno-sanitize-recover=all','-I',str(source.parent),str(p/'native_witness.c'),'-lm','-o',str(p/'report/native_witness')],label='native-witness-compile',timeout=30)
r.command([str(p/'report/native_witness')],label='native-witness-four-cases',timeout=30)
s=(p/'harness.c').read_text();s=s[:s.index(' __CPROVER_cover')]+s[s.rindex('\n}'):];s=s.replace('bounded(-1000000,1000000);guidance_pid_trim_att_integrator.y=bounded(-1000000,1000000)','bounded(-100000000,100000000);guidance_pid_trim_att_integrator.y=bounded(-100000000,100000000)');(p/'harness.c').write_text(s)
r.capture(p/'first_attempt_harness.c','first-attempt-harness',area='inputs');r.capture(p/'harness.c','retry-harness',area='inputs')
args[1]=str(p/'harness.c');args.remove('--show-properties');args+=['--slice-formula']
try:r.command(args,label='safety-equality-retry-no-coverage-trace',timeout=300)
except RuntimeError as e:print(e)
print(r.folder)
