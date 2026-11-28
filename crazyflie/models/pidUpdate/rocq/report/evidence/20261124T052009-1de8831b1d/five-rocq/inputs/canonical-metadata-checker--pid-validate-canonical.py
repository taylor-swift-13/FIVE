import pathlib,sys,importlib.util
root=pathlib.Path('/home/yangfp/five');sys.path.insert(0,str(root/'scripts'))
s=importlib.util.spec_from_file_location('v',root/'scripts/check-example-artifacts.py');m=importlib.util.module_from_spec(s);s.loader.exec_module(m);v=m.Validator(root,['ultra'])
for n in ['no_error','termination','cbmc_recheck']:v.proof_problem(root/'crazyflie/models/pidUpdate/rocq'/n/'problem')
v.proof_problem(root/'crazyflie/relations/pid_real_roundoff/problem')
print('errors',v.errors);assert not v.errors
