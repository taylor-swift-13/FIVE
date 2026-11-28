from pathlib import Path
import re,json,hashlib,shutil
root=Path('/home/yangfp/five'); up=root/'_build/paparazzi/upstream'; case=root/'paparazzi/models/stab_sp_to_eulers_i'; src=case/'prepare/source'; evidence=case/'prepare/report/evidence'
sha=lambda b:hashlib.sha256(b).hexdigest()
slices=[]
def block(rel, marker, kind='function'):
    p=up/rel;b=p.read_bytes();s=b.decode();start=s.index(marker);i=s.index('{',start);n=1;j=i+1
    while n:
        if s[j]=='{':n+=1
        elif s[j]=='}':n-=1
        j+=1
    if kind=='struct':j=s.index(';',j)+1
    text=s[start:j]
    slices.append({'path':rel,'kind':kind,'marker':marker,'start_byte':len(s[:start].encode()),'end_byte':len(s[:j].encode()),'original_sha256':sha(b),'slice_sha256':sha(text.encode()),'linkage_change':None})
    return text
stab='sw/airborne/firmwares/rotorcraft/stabilization.c'; state='sw/airborne/state.h'; ori='sw/airborne/math/pprz_orientation_conversion.h'; trig='sw/airborne/math/pprz_trig_int.c'
# The existing pinned capture contains the complete, exact State and all layout types.
shared=root/'paparazzi/models/stateGetSpeedEcef_f/prepare/source/StateShared.h'
header=shared.read_text().replace('#endif','',1) if False else shared.read_text()
# Insert the exact original setpoint type and only additional original macros/declarations.
extras=[block('sw/airborne/firmwares/rotorcraft/stabilization.h','struct StabilizationSetpoint {','struct')]
def macro(rel,name):
    b=(up/rel).read_bytes();ss=b.decode();lines=ss.splitlines(keepends=True)
    for ix,line in enumerate(lines):
        if re.match(r'^#define\s+'+re.escape(name)+r'\b',line):
            chunk=[line];j=ix
            while chunk[-1].rstrip('\n').endswith('\\'):
                j+=1;chunk.append(lines[j])
            t=''.join(chunk).rstrip('\n')
            slices.append({'path':rel,'kind':'macro','marker':name,'original_sha256':sha(b),'slice_sha256':sha(t.encode())})
            return t
    raise ValueError(name)
for name in ['EULERS_BFP_OF_REAL','QUAT_BFP_OF_REAL']:
    extras.append(macro('sw/airborne/math/pprz_algebra.h',name))
for name in ['QUAT1_BFP_OF_REAL']:
    extras.append(macro('sw/airborne/math/pprz_algebra_int.h',name))
extras += ['#define ORREP_EULER_I 1','#define ORREP_EULER_F 4',
'extern void orientationCalcEulers_i(struct OrientationReps *orientation);',
'extern void orientationCalcEulers_f(struct OrientationReps *orientation);',
'extern void int32_eulers_of_quat(struct Int32Eulers *e, struct Int32Quat *q);',
'extern float sinf(float);','extern float cosf(float);',
macro('sw/airborne/math/pprz_trig_int.h','PPRZ_ITRIG_SIN'),macro('sw/airborne/math/pprz_trig_int.h','PPRZ_ITRIG_COS')]
# Header final include guard remains in place; extras inserted before it.
pos=header.rfind('#endif');header=header[:pos]+'\n'+'\n\n'.join(extras)+'\n'+header[pos:]
(src/'StabilizationShared.h').write_text(header)
trigbase=root/'paparazzi/models/trig_plain/pprz_itrig_sin/prepare/source'
for name in ['pprz_itrig_sin.c','pprz_trig_config.h']:shutil.copy2(trigbase/name,src/name)
funcs=[block(ori,'static inline struct Int32Eulers *orientationGetEulers_i('),block(ori,'static inline struct FloatEulers *orientationGetEulers_f('),block(state,'static inline struct Int32Eulers *stateGetNedToBodyEulers_i('),block(state,'static inline struct FloatEulers *stateGetNedToBodyEulers_f('),block(trig,'int32_t pprz_itrig_cos('),block(stab,'static struct Int32Eulers stab_sp_rotate_i('),block(stab,'static struct FloatEulers stab_sp_rotate_f('),block(stab,'struct Int32Eulers stab_sp_to_eulers_i(')]
text='/* Exact original function definitions; open external boundaries retain original names. */\n#include "StabilizationShared.h"\n#include "pprz_itrig_sin.c"\nstruct State state;\n\n'+'\n\n'.join(funcs)+'\n'
(src/'stab_sp_to_eulers_i.c').write_text(text)
(evidence/'source-slices.json').write_text(json.dumps({'schema':'five-source-slices/1','upstream_commit':'abfee3dd56eeab12c528635504a429db3daf409a','slices':slices,'reused_exact_capture':{'path':str(shared.relative_to(root)),'sha256':sha(shared.read_bytes()),'provenance':'paparazzi/models/stateGetSpeedEcef_f/prepare/report/source-slices.json'},'trig_capture':{'path':str(trigbase.relative_to(root)),'bindings_sha256':sha((trigbase/'bindings.json').read_bytes())}},indent=2)+'\n')
# Freeze the actual consumer source and expose the actual requested configuration without editing it.
consumer=up/'sw/airborne/firmwares/rotorcraft/stabilization/stabilization_attitude_euler_int.c'
shutil.copy2(consumer,evidence/consumer.name)
bindings={'entry':'stab_sp_to_eulers_i','entry_file':'stab_sp_to_eulers_i.c','signature':'struct Int32Eulers (struct StabilizationSetpoint *)','upstream_commit':'abfee3dd56eeab12c528635504a429db3daf409a','target':{'semantics':'CompCert Csem/Cexec','version':'3.17','arch':'x86','model':'64','abi':'standard','bitsize':64,'system':'linux','endianness':'little','float32':'IEEE754 binary32','rounding':'nearest ties to even'},'prepared_source':{'path':'stab_sp_to_eulers_i.c','sha256':sha((src/'stab_sp_to_eulers_i.c').read_bytes())},'dependencies':[{'path':p.name,'sha256':sha(p.read_bytes())} for p in sorted(src.iterdir()) if p.name not in ['stab_sp_to_eulers_i.c','bindings.json']],'external_bindings':[{'original':n,'actual':n,'redirected':False,'scope':'genuine original separate-compilation external; witness must prove no call reaches it'} for n in ['orientationCalcEulers_i','orientationCalcEulers_f','int32_eulers_of_quat','sinf','cosf']],'configuration':{'consumer':'stabilization_attitude_euler_int.c','call':'stab_att_sp_euler = stab_sp_to_eulers_i(sp);','setpoint_type':'STAB_SP_LTP','setpoint_format':'STAB_SP_INT','trig_backend':'plain original 6434-element table','proof_state':'warm ORREP_EULER_I cache, measured yaw 0','model_domain':'all machine pointer inputs and memories, all original branches retained'},'limitations':['Open component: cold orientation and quaternion/float conversion external definitions are not linked. No closed-domain execution-correspondence claim.','Concrete warm LTP INT witness is required to demonstrate a quiet execution independently of all external callbacks.','Actual Euler-int consumer calls this conversion; proof target is its returned attitude setpoint, not subsequent reference dynamics or achieved aircraft attitude.'],'source_provenance':'../report/evidence/source-slices.json'}
(src/'bindings.json').write_text(json.dumps(bindings,indent=2)+'\n')
print(bindings['prepared_source'])
