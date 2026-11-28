
from pathlib import Path
p=Path('paparazzi/models/float_quat_comp_norm_shortest/rocq/support/ClosureTermination.v');s=p.read_text()
s=s.replace('Definition block_cost(b:block):nat :=','Definition block_cost(b:block):nat :=\n if Pos.eqb b(symbol_block FiveQuatComp.Source._float_quat_comp_norm_shortest) then 100000 else\n if Pos.eqb b(symbol_block FiveQuatComp.Source._float_quat_comp) then 10000 else\n if Pos.eqb b(symbol_block FiveQuatComp.Source._float_quat_wrap_shortest) then 10000 else')
names=['f_five_sqrtf','f_float_quat_norm','f_float_quat_normalize','f_float_quat_comp','f_float_quat_wrap_shortest','f_float_quat_comp_norm_shortest']
old='[FiveQuatComp.Source.f_five_sqrtf;FiveQuatComp.Source.f_float_quat_norm;FiveQuatComp.Source.f_float_quat_normalize]'
s=s.replace(old,'['+';'.join('FiveQuatComp.Source.'+n for n in names)+']')
s=s.replace('as[EQ|[EQ|[EQ|BAD]]]','as[EQ|[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]]]')
oldnames='FiveQuatComp.Source.f_five_sqrtf FiveQuatComp.Source.f_float_quat_norm FiveQuatComp.Source.f_float_quat_normalize'
s=s.replace(oldnames,' '.join('FiveQuatComp.Source.'+n for n in names))
idx=s.index('Theorem source_entry:');s=s[:idx]+s[idx:].replace('Source.f_float_quat_normalize','Source.f_float_quat_comp_norm_shortest').replace('Source._float_quat_normalize','Source._float_quat_comp_norm_shortest')
p.write_text(s)
