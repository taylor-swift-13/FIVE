
from pathlib import Path
p=Path('paparazzi/models/float_rmat_integrate_fi/rocq/support/Copy.v');s=p.read_text()
a=s.index('   + unfold ignored_size;');b=s.index('   + apply Control.do_value_total;',a)
s=s[:a]+r"""   + assert(SIZE:pure_rval QE.ge e m(Evalof(Evar QS._size tulong)tulong)=Some(Vlong size)).
     { eapply LocalMemory.read_scalar_local with(b:=sn)(ch:=Mint64);try exact LN;try exact PN;reflexivity. }
     change((match pure_rval QE.ge e m(Evalof(Evar QS._size tulong)tulong)with Some v=>sem_cast v tulong tvoid m|None=>None end)=Some Vundef).
     rewrite SIZE;reflexivity.
"""+s[b:]
p.write_text(s)
