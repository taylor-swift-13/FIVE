
from pathlib import Path
import json
r=Path('/home/yangfp/five');c=r/'paparazzi/models/float_quat_normalize';sup=c/'rocq/support';sup.mkdir(exist_ok=True)
for name in ['no_error','termination']:(c/'rocq'/name/'attempts/001/evidence').mkdir(parents=True,exist_ok=True)
s=(r/'crazyflie/models/lpf2pApply/rocq/termination/attempts/001/Proof.v').read_text()
s=s[:s.index('Theorem termination_proved')]
s=s.replace('FiveCrazyflieLPF2P','FiveQuatNormalize').replace('From FiveLPTermination Require Import Spec.\n','')
start=s.index('Definition block_cost(');end=s.index('Definition symbol_cost(',start)
s=s[:start]+"""Definition block_cost(b:block):nat :=
 if Pos.eqb b(symbol_block FiveQuatNormalize.Source._float_quat_normalize) then 40000 else
 if Pos.eqb b(symbol_block FiveQuatNormalize.Source._float_quat_norm) then 20000 else
 if Pos.eqb b(symbol_block FiveQuatNormalize.Source._five_sqrtf) then 10000 else 10.
"""+s[end:]
s=s.replace('In f[FiveQuatNormalize.Source.f___FLOAT_BITS;FiveQuatNormalize.Source.f_lpf2pApply].','In f[FiveQuatNormalize.Source.f_five_sqrtf;FiveQuatNormalize.Source.f_float_quat_norm;FiveQuatNormalize.Source.f_float_quat_normalize].')
s=s.replace('as[EQ|[EQ|BAD]]','as[EQ|[EQ|[EQ|BAD]]]')
s=s.replace('FiveQuatNormalize.Source.f___FLOAT_BITS FiveQuatNormalize.Source.f_lpf2pApply','FiveQuatNormalize.Source.f_five_sqrtf FiveQuatNormalize.Source.f_float_quat_norm FiveQuatNormalize.Source.f_float_quat_normalize')
(sup/'ClosureTermination.v').write_text(s)
(c/'rocq/termination/attempts/001/Proof.v').write_text("""From FiveQuatTermination Require Import Spec.
From FiveQuatProof Require Import ClosureTermination.
Theorem all_successors_terminate : Spec.AllSuccessorsTerminate.
Proof. exact ClosureTermination.all_successor_termination. Qed.
Print Assumptions all_successors_terminate.
""")
driver=r"""from pathlib import Path
import re,json,hashlib,shutil,sys
ROOT=next(p for p in Path(__file__).resolve().parents if (p/'scripts/five_telemetry.py').is_file())
CASE=ROOT/'paparazzi/models/float_quat_normalize'
MAPPINGS={
'FiveQuatNormalize':'paparazzi/models/float_quat_normalize/align/model',
'FiveQuatProof':'paparazzi/models/float_quat_normalize/rocq/support',
'FiveQuatNoError':'paparazzi/models/float_quat_normalize/rocq/no_error/problem',
'FiveQuatTermination':'paparazzi/models/float_quat_normalize/rocq/termination/problem',
'FiveQuatNoErrorAttempt001':'paparazzi/models/float_quat_normalize/rocq/no_error/attempts/001',
'FiveQuatTerminationAttempt001':'paparazzi/models/float_quat_normalize/rocq/termination/attempts/001',
'FivePIDTerminationSupport':'paparazzi/relations/pid_position_translation/attempts/002/safety',
'FiveShared':'shared',
'FiveGuidanceSemantics':'paparazzi/relations/guidance_mode/support/semantics',
'FiveGuidanceAllOrder':'paparazzi/relations/guidance_mode/support/allorder',
'FiveGuidanceSoftwareProof':'paparazzi/relations/guidance_mode/support/software',
'FiveGuidanceEntry':'paparazzi/relations/guidance_mode/support/entry',
'FiveGuidanceAllocation':'paparazzi/relations/guidance_mode/support/allocation',
'FiveGhSpeed':'paparazzi/models/gh_update_ref_from_speed_sp/align/model',
'FiveGhAccel':'paparazzi/models/gh_update_ref_from_accel_sp/align/model',
'FivePaparazziState':'paparazzi/relations/parameter_order/support',
'PprzTrigRelationSupport':'paparazzi/relations/trig_plain_compressed_12/support'}
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def imports(p):
 s=re.sub(r'\(\*.*?\*\)','',p.read_text(),flags=re.S);rows=[]
 for prefix,names in re.findall(r'From\s+([\w.]+)\s+Require\s+(?:Import\s+|Export\s+)?([\w.\s]+?)\.',s):rows.extend(prefix+'.'+n for n in names.split())
 s=re.sub(r'From\s+[\w.]+\s+Require\s+(?:Import\s+|Export\s+)?[\w.\s]+?\.','',s)
 for names in re.findall(r'Require\s+(?:Import\s+|Export\s+)?([\w.\s]+?)\.(?=\s|$)',s):rows.extend(names.split())
 return rows
def graph(targets):
 order=[];visiting=set();done=set()
 def visit(q):
  if q in done:return
  ns=q.split('.')[0]
  if ns not in MAPPINGS:
   if ns.startswith(('Five','Pprz')):raise ValueError('Unknown local namespace '+q)
   return
  if q in visiting:raise ValueError('Cycle '+q)
  visiting.add(q);p=ROOT/MAPPINGS[ns]/(q[len(ns)+1:].replace('.','/')+'.v')
  if not p.is_file():raise FileNotFoundError(str(p))
  for dep in imports(p):visit(dep)
  visiting.remove(q);done.add(q);order.append((q,p))
 for q in targets:visit(q)
 return order
def build(run,targets,tag='development',kernel=False):
 base=CASE/'rocq/report/evidence'/tag;base.mkdir(parents=True,exist_ok=True)
 n=len(list(base.iterdir()))+1;work=base/f'{n:03d}';work.mkdir()
 order=graph(targets);flags=[]
 for ns in MAPPINGS:
  d=work/ns;d.mkdir(exist_ok=True);flags+=['-Q',str(d),ns]
 rows=[]
 for q,p in order:
  dst=work/(q.replace('.','/')+'.v');dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dst)
  rows.append({'module':q,'path':str(p.relative_to(ROOT)),'sha256':sha(p),'snapshot':str(dst.relative_to(ROOT))})
 (work/'sources.json').write_text(json.dumps({'files':rows},indent=2)+'\n')
 for row in rows:
  run.command(['/home/yangfp/.opam/five/bin/rocq','compile',*flags,str(ROOT/row['snapshot'])],'compile-'+str(work.name)+'-'+row['module'],timeout=240,cwd=ROOT)
 if kernel:run.command(['/home/yangfp/.opam/five/bin/rocq','check','-silent',*flags,*targets],'kernel-'+work.name,timeout=240,cwd=ROOT)
 print(json.dumps({'build':str(work),'modules':len(rows),'targets':targets,'compiled':True}))
 return work,flags,rows
"""
(sup/'build.py').write_text(driver)
print('Termination instance and deterministic source-closure build driver written.')
