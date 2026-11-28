exec(open('paparazzi/report/quat_rotation_paths/stages.py').read().split("if __name__")[0])
r=Run(json.loads((BASE/'align-run.json').read_text())['run'])
for e,n in zip(ENTRIES,NAMES):
 C=case(e);validate(e,'prepare');validate(e,'cbmc');(C/'align/report').mkdir(parents=True,exist_ok=True)
 req=json.loads((R/'paparazzi/models/get_first_order_low_pass/align/request.json').read_text());dump(C/'align/request.json',req)
 r.command(['bash','-lc',f'source scripts/env.sh && python3 scripts/compcert-align.py export --source {C.relative_to(R)}/prepare/source/{e}.c --function f_{e} --output {C.relative_to(R)}/align/model --namespace {n} --request {C.relative_to(R)}/align/request.json'],e+'-export',300)
 r.command(['bash','-lc',f'source scripts/env.sh && python3 scripts/compcert-align.py audit --manifest {C.relative_to(R)}/align/model/compcert-manifest.json'],e+'-audit',300)
print(r.folder)
