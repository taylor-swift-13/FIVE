from pathlib import Path
import json,collections
root=Path.cwd();c=root/'paparazzi/models/float_mat_invert'
s=json.loads(Path('/tmp/five-inverse-bug-state.json').read_text());r=Path(s['runs']['five-cbmc'])
cmd=next(x for x in json.loads((r/'run.json').read_text())['commands']if x['id'].endswith('finite-nonsingular-matrix-inverse'))
data=json.loads((r/cmd['stdout']).read_text());props=[p for row in data if 'result'in row for p in row['result']]
print('COUNTS',dict(collections.Counter(p['status']for p in props)))
bad=[p for p in props if p['status']=='FAILURE']
print('FAILED',[(p['property'],p.get('description'))for p in bad])
print('UNWIND',[(p['property'],p['status'])for p in props if 'unwind'in p['property']])
chosen=next(p for p in bad if p.get('description')=='inverse entry is finite')
print('CHOSEN',chosen['property'])
for step in chosen['trace']:
 if step.get('stepType')=='assignment' and step.get('sourceLocation',{}).get('function')=='main':
  if step.get('lhs')in['a','b','c','d'] or step.get('lhs','').startswith('in.cell'):
   print('INPUT_STEP',json.dumps(step)[:1600])