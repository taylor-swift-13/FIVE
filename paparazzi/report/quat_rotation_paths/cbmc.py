exec((__import__('pathlib').Path('paparazzi/report/quat_rotation_paths/stages.py')).read_text().split("if __name__")[0])
run=Run(json.loads((BASE/'cbmc-run.json').read_text())['run']);D=P/'cbmc';D.mkdir(exist_ok=True)
incs='\n'.join('#include "'+str((case(e)/'prepare/source'/(e+'.c')).relative_to(R))+'"'for e in ENTRIES)
base=incs+'\n#include <stdint.h>\n#include <string.h>\n'
harness=base+'''extern float nondet_float(void);
int main(void) {
 struct FloatQuat q={nondet_float(),nondet_float(),nondet_float(),nondet_float()};
 struct FloatVect3 v={nondet_float(),nondet_float(),nondet_float()}, a,b;
 struct FloatRMat r;
 __CPROVER_assume(q.qi>=-1.0f && q.qi<=1.0f && q.qx>=-1.0f && q.qx<=1.0f && q.qy>=-1.0f && q.qy<=1.0f && q.qz>=-1.0f && q.qz<=1.0f);
 __CPROVER_assume(v.x>=-1024.0f && v.x<=1024.0f && v.y>=-1024.0f && v.y<=1024.0f && v.z>=-1024.0f && v.z<=1024.0f);
 float_quat_vmult(&a,&q,&v);
 float_rmat_of_quat(&r,&q);
 float_rmat_vmult(&b,&r,&v);
 uint32_t ab[3],bb[3];memcpy(ab,&a,12);memcpy(bb,&b,12);
 __CPROVER_assert(ab[0]==bb[0] && ab[1]==bb[1] && ab[2]==bb[2],"candidate1 all output binary32 bits equal");
 return 0;
}
'''
(D/'harness.c').write_text(harness)
for e in ENTRIES:
 C=case(e);(C/'cbmc/report').mkdir(parents=True,exist_ok=True);(C/'cbmc/harness.c').write_text(harness)
native=base+'''#include <stdio.h>
int main(void){struct FloatQuat q={1,0,0,0};struct FloatVect3 v={1,0,0},a,b;struct FloatRMat r;float_quat_vmult(&a,&q,&v);float_rmat_of_quat(&r,&q);float_rmat_vmult(&b,&r,&v);uint32_t ab[3],bb[3],rb[9];memcpy(ab,&a,12);memcpy(bb,&b,12);memcpy(rb,&r,36);printf("q=(1,0,0,0) v=(1,0,0)\\nA=%08x,%08x,%08x\\nB=%08x,%08x,%08x\\nR=",ab[0],ab[1],ab[2],bb[0],bb[1],bb[2]);for(int i=0;i<9;i++)printf("%08x%s",rb[i],i==8?"\\n":",");}
'''
(D/'native.c').write_text(native)
run.command(['gcc','-std=c99','-O0','-fno-fast-math','-ffp-contract=off','-I',str(R),str(D/'native.c'),'-o',str(D/'native')],'native-compile',60)
run.command([str(D/'native')],'native-original-identity',60)
# First genuine general symbolic BMC query, no singleton replacement.
try:run.command([str(R/'.tools/cbmc/usr/bin/cbmc'),str(D/'harness.c'),'-I',str(R),'--function','main','--64','--little-endian','--floatbv','--bounds-check','--pointer-check','--signed-overflow-check','--undefined-shift-check','--unwind','1','--unwinding-assertions','--trace','--json-ui'],'cbmc-general-bitequality',600)
except RuntimeError as ex:print(ex)
print(run.folder)
