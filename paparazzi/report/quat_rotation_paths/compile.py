exec(open('paparazzi/report/quat_rotation_paths/stages.py').read().split("if __name__")[0])
r=Run(json.loads((BASE/'resume-run.json').read_text())['run']);flags=[]
for n,p in json.loads((P/'mappings.json').read_text()).items():
 if n not in ['FiveQuatVmultRecheck','FiveRmatVmultRecheck','FiveRmatOfQuatRecheck']:flags+=['-Q',str(R/p),n]
for namespace,path in {
 'FiveQuatVmultRecheck':'_build/quat-rotation-ultra/evidence-support/direct-proof-checked/FiveQuatVmultRecheck',
 'FiveRmatVmultRecheck':'_build/quat-rotation-ultra/evidence-support/matrix-proof-checked/FiveRmatVmultRecheck',
 'FiveRmatOfQuatRecheck':'_build/quat-rotation-ultra/ofquat-proof/checked-20261120T102324/FiveRmatOfQuatRecheck'
}.items():flags+=['-Q',str(R/path),namespace]
for p in sys.argv[1:]:
 r.command(['/home/yangfp/.opam/five/bin/rocq','compile',*flags,str(R/p)],'compile-'+Path(p).stem,600)
 print('compiled',p)
