from pathlib import Path
p=Path('paparazzi/relations/quat_rotation_paths/support/Initial.v');s=p.read_text();s+='''Lemma make_fixture_facts:forall q v,length q=4%nat->length v=3%nat->exists f,make_fixture q v=Some f /\\FixtureFacts f q v.
Proof. intros q v QLEN VLEN.
'''
blocks=['bq','bv','ba','br','bb','bca','bcb'];sizes=[16,12,12,36,12,12,12]
for i,(b,n)in enumerate(zip(blocks,sizes),1):s+=f' destruct(Mem.alloc '+('base_memory'if i==1 else f'm{i-1}')+f' 0 {n})as[m{i} {b}]eqn:A{i}.\n'
for i,b in enumerate(blocks,1):
 m0='base_memory'if i==1 else f'm{i-1}';s+=f' assert(B{i}:{b}=Mem.nextblock {m0})by(eapply Mem.alloc_result;exact A{i}).\n assert(N{i}:Mem.nextblock m{i}=Pos.succ {b}).\n {{ erewrite Mem.nextblock_alloc by exact A{i};rewrite<-B{i};reflexivity. }}\n'
 if i>1:s+=f' assert(S{i}:{b}=Pos.succ {blocks[i-2]})by(rewrite B{i},N{i-1};reflexivity).\n'
s+=' assert(NOD:NoDup[bq;bv;ba;br;bb;bca;bcb])by(repeat constructor;simpl;intuition(subst;zify;lia)).\n'
for i,(b,n)in enumerate(zip(blocks,sizes),1):
 s+=f' assert(P{i}:Mem.range_perm m7 {b} 0 {n} Cur Writable).\n {{ intros z Z;'
 for j in reversed(range(i+1,8)):s+=f'eapply Mem.perm_alloc_1;[exact A{j}|];'
 s+=f'eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;[exact A{i}|exact Z]|constructor]. }}\n'
s+=''' destruct(put_exists q m7 bq 0)as[m8 PUTQ].
 - intros i IX;replace(0+4*Z.of_nat i)with(4*Z.of_nat i)by lia;apply(range_access m7 bq 16(Z.of_nat i)P1);rewrite QLEN in IX;lia.
 - destruct(put_exists v m8 bv 0)as[m9 PUTV].
 + intros i IX;replace(0+4*Z.of_nat i)with(4*Z.of_nat i)by lia;apply range_access with(n:=12).
 * intros z Z;eapply put_perm;[exact PUTQ|apply P2;exact Z].
 * lia.
 * rewrite VLEN in IX;lia.
 + exists(Fixture m9 bq bv ba br bb bca bcb);split.
 * unfold make_fixture;rewrite A1,A2,A3,A4,A5,A6,A7,PUTQ,PUTV;reflexivity.
 * constructor;cbn[initial qb vb ab rb bb ca cb].
 -- exact NOD.
 -- intros i IX;rewrite(put_earlier v m8 bv 0 m9 Mfloat32 bq(0+4*Z.of_nat i)PUTV ltac:(left;intro EQ;subst;zify;lia));exact(put_cells q m7 bq 0 m8 PUTQ i IX).
 -- exact(put_cells v m8 bv 0 m9 PUTV).
'''
for i in [3,4,5,6,7]:s+=f' -- intros z Z;eapply put_perm;[exact PUTV|];eapply put_perm;[exact PUTQ|apply P{i};exact Z].\n'
s+=''' -- intros old VB;unfold Mem.valid_block in VB.
 rewrite(put_nextblock v m8 bv 0 m9 PUTV),(put_nextblock q m7 bq 0 m8 PUTQ),N7 in VB;zify;lia.
Qed.
Lemma make_fixture_result_facts:forall q v f,length q=4%nat->length v=3%nat->make_fixture q v=Some f->FixtureFacts f q v.
Proof. intros q v f Q V MAKE;destruct(make_fixture_facts q v Q V)as[ff[E F]];rewrite MAKE in E;injection E as<-;exact F. Qed.
Lemma unit_fixture_defined:make_fixture q_unit v_unit=Some unit_fixture.
Proof. destruct(make_fixture_facts q_unit v_unit eq_refl eq_refl)as[f[MAKE FACTS]];unfold unit_fixture,force_fixture;rewrite MAKE;exact MAKE. Qed.
Lemma trace_fixture_defined:make_fixture q_trace v_trace=Some trace_fixture.
Proof. destruct(make_fixture_facts q_trace v_trace eq_refl eq_refl)as[f[MAKE FACTS]];unfold trace_fixture,force_fixture;rewrite MAKE;exact MAKE. Qed.
Lemma unit_facts:FixtureFacts unit_fixture q_unit v_unit.
Proof. eapply make_fixture_result_facts;[reflexivity|reflexivity|exact unit_fixture_defined]. Qed.
Lemma trace_facts:FixtureFacts trace_fixture q_trace v_trace.
Proof. eapply make_fixture_result_facts;[reflexivity|reflexivity|exact trace_fixture_defined]. Qed.
''';p.write_text(s)
