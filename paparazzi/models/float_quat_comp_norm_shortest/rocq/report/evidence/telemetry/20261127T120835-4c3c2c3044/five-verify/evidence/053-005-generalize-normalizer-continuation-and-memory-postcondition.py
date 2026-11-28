
from pathlib import Path
p=Path('paparazzi/models/float_quat_comp_norm_shortest/rocq/support/Body.v');s=p.read_text().replace('QuatMemory Locals Norm Atomic CallAssign.','QuatMemory Locals Norm Atomic CallAssign Frame.')
s=s.replace('live_original:Mem.valid_block original b\n','live_original:Mem.valid_block original b;\n live_frame:Except original b m\n')
old=' - erewrite Mem.load_store_other;[eapply live_norm;eauto|exact ST|left;congruence].\nQed.'
new=' - erewrite Mem.load_store_other;[eapply live_norm;eauto|exact ST|left;congruence].\n - eapply except_store_trans;[eapply live_frame;eauto|eapply q_write;[eapply live_q;eauto|exact I]|exact ST].\nQed.'
assert old in s;s=s.replace(old,new)
start=s.index('Theorem tail_total:');end=s.index(' assert(TEST:',start)
s=s[:start]+r"""Theorem tail_total:forall original e m bp bn b p r Q base,
 Live original e m bp bn b p r->is_call_cont base->
 (forall mf,Except original b mf->Total.total QE.ge Q(Returnstate Vundef base mf))->
 Total.total QE.ge Q(State QS.f_float_quat_normalize tail base e m).
Proof.
 intros original e m bp bn b p r Q base L BASE END.
 assert(FIN:forall mf,Live original e mf bp bn b p r->
 Total.total QE.ge Q(State QS.f_float_quat_normalize Sskip base e mf)).
 { intros mf LF;destruct(free_except original b e mf(decls true)(live_locals _ _ _ _ _ _ _ _ LF)(live_frame _ _ _ _ _ _ _ _ LF))as[fin[FREE FR]].
   eapply Control.skip_call_total;[exact BASE|exact FREE|apply END;exact FR]. }
"""+s[end:]
start=s.index('Theorem entry_total:');end=s.index(' destruct(allocate_locals',start)
s=s[:start]+r"""Theorem normalize_total:forall original b p,QMemory original b p->
 forall Q base,is_call_cont base->
 (forall mf,Except original b mf->Total.total QE.ge Q(Returnstate Vundef base mf))->
 Total.total QE.ge Q(Callstate(Internal QS.f_float_quat_normalize)[Vptr b p]base original).
Proof.
 intros original b p QM Q base BASE END.
"""+s[end:]
s=s.replace(' unfold QE.entry.\n','')
s=s.replace('+ exact(CALL(fun _ _=>True)).','+ exact(CALL Q).')
old='apply Control.skip_sequence_total;eapply tail_total with(original:=original)(bp:=bp)(bn:=bn)(b:=b)(p:=p)(r:=res).'
new='apply Control.skip_sequence_total;eapply tail_total with(original:=original)(bp:=bp)(bn:=bn)(b:=b)(p:=p)(r:=res);[|exact BASE|exact END].'
assert old in s;s=s.replace(old,new)
old='     * erewrite Mem.load_store_same by exact ST;reflexivity.\nQed.'
new=r"""     * erewrite Mem.load_store_same by exact ST;reflexivity.
     * apply except_of_frame;eapply frame_fresh_store.
       -- eapply frame_trans;[exact FRAME|exact FR].
       -- intro VB;exact(loc_fresh _ _ _ _ L bn VB QS._qnorm tfloat NLOOK).
       -- exact ST.
Qed."""
assert old in s;s=s.replace(old,new).replace('Print Assumptions entry_total.','Print Assumptions normalize_total.')
p.write_text(s)
