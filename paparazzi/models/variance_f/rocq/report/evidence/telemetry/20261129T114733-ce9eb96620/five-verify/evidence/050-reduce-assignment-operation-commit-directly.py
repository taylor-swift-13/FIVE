from pathlib import Path
p=Path('paparazzi/models/variance_f/rocq/support/Steps.v')
s=p.read_text().replace('change((match commit QE.ge m tfloat(slot,Ptrofs.zero,Full)(Vsingle(Float32.add Float32.zero Float32.zero))tfloat with\n Some(v,mm)=>Some(v,mm)|None=>None end)=Some(Vsingle Float32.zero,mf)).','change(commit QE.ge m tfloat(slot,Ptrofs.zero,Full)(Vsingle(Float32.add Float32.zero Float32.zero))tfloat=Some(Vsingle Float32.zero,mf)).')
p.write_text(s)
