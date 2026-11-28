exec(open('paparazzi/report/quat_rotation_paths/stages.py').read().split("if __name__")[0])
r=Run(json.loads((BASE/'verify-run.json').read_text())['run']);D=R/'paparazzi/relations/quat_rotation_paths';A=D/'attempts/001';cfg=json.loads((A/'check-config.json').read_text())
dump(D/'problem/status.json',{'schema':'five-proof-problem/1','status':'refuted','active_attempt':'../attempts/001','specification':'Spec.v','requested_goals':[x['requested_goal']for x in cfg['goal_bindings']],'goal_outcomes':{x['requested_goal']:('refuted'if x['type'].endswith('.Refutation') else 'proved')for x in cfg['goal_bindings']}})
(D/'problem/report.md').write_text('候选1：固定原 Paparazzi float_quat_vmult 与 float_rmat_of_quat→float_rmat_vmult 是否对同一有限有界输入逐位相等。问题保留 forall 初始内存、输入、真实正常 Csem 调用及全部12字节观察；模型没有按证明域裁剪。\n\n结论：refuted。原 CBMC 301 项共享 ledger 中300安全/观察属性已独立重验，唯一相等断言由实际 trace 反驳。单位四元数与实际 CBMC trace 均有非空、全局初始化兼容的七块内存构造、三次原 Csem 正常调用的真实内存交接、完整输出字节、caller frame、两次真实 memcpy 及原18 guard；复制后完整三个 uint32 && 断言通过 Csem 五步归约为假。每个模型另证全可达 no-error、全后继 Acc 终止及八类全域执行对应。\n')
proof=r.folder/'evidence/validate_relation.py';proof.parent.mkdir(parents=True,exist_ok=True)
proof.write_text('''from pathlib import Path
import json,sys
root=Path.cwd();sys.path.insert(0,str(root/"scripts"))
from example_proof_gate import validate_current
p=root/"paparazzi/relations/quat_rotation_paths/problem";a=p.parent/"attempts/001"
print(validate_current(root,p,a,json.loads((p/"status.json").read_text())))
''')
r.command(['python3',str(proof)],'strict-relation-current-goals',60)
# Independent native replay of the exact original CBMC bit input; no entry rewrite.
incs='\n'.join('#include "'+str((case(e)/'prepare/source'/(e+'.c')).relative_to(R))+'"'for e in ENTRIES)
native=P/'cbmc/native-trace.c';native.write_text(incs+'''\n#include <stdint.h>
#include <stdio.h>
#include <string.h>
int main(void){uint32_t qbits[4]={0xbf37aaca,0xbe3dbde6,0xa03504f3,0x10073b11},vbits[3]={0x43004017,0x44800000,0x8e000000};struct FloatQuat q;struct FloatVect3 v,a,b;struct FloatRMat m;memcpy(&q,qbits,16);memcpy(&v,vbits,12);float_quat_vmult(&a,&q,&v);float_rmat_of_quat(&m,&q);float_rmat_vmult(&b,&m,&v);uint32_t aa[3],bb[3];memcpy(aa,&a,12);memcpy(bb,&b,12);printf("A=%08x,%08x,%08x\\nB=%08x,%08x,%08x\\n",aa[0],aa[1],aa[2],bb[0],bb[1],bb[2]);return 0;}
''')
for e in ENTRIES:
 for p in [case(e)/'prepare/source'/(e+'.c'),case(e)/'prepare/source/quat_types.h']:r.capture(p,e+'-'+p.name,area='inputs')
for label,source in [('unit',P/'cbmc/native.c'),('trace',native)]:
 r.capture(source,'native-'+label,area='inputs');binary=r.folder/'evidence'/('native-'+label)
 r.command(['gcc','-std=c99','-O0','-fno-fast-math','-ffp-contract=off','-I',str(R),str(source),'-o',str(binary)],'native-'+label+'-compile',60)
 cmd=r.command([str(binary)],'native-'+label+'-replay',60)
 actual=(r.folder/cmd['stdout']).read_text();expected='A=3f800000,00000000,00000000\nB=3f7ffffe,00000000,00000000'if label=='unit' else'A=41496084,41f167c0,c3882155\nB=41496085,41f167c0,c3882155'
 assert expected in actual,(label,actual)
 print(label,actual.strip())
print('Strict current relation and both original native replays passed.')
