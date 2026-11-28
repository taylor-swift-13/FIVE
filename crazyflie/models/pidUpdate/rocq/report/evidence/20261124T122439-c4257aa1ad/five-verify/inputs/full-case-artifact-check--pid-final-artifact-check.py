import pathlib,sys,importlib.util,json
root=pathlib.Path('/home/yangfp/five');sys.path.insert(0,str(root/'scripts'))
s=importlib.util.spec_from_file_location('v',root/'scripts/check-example-artifacts.py');m=importlib.util.module_from_spec(s);s.loader.exec_module(m);v=m.Validator(root,['ultra']);v.case(root/'crazyflie/models/pidUpdate');v.proof_problem(root/'crazyflie/relations/pid_real_roundoff/problem');print(json.dumps({'errors':v.errors,'active_attempts':[str(x.relative_to(root))for x in v.active]},indent=2));assert not v.errors
