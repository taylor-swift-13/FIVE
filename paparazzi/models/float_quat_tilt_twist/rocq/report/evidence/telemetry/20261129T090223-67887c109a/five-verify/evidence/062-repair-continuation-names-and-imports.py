from pathlib import Path
d=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/rocq/support')
p=d/'Cells.v';p.write_text(p.read_text().replace('Csem Cexec.','Csem Cexec Cstrategy.'))
p=d/'Entry.v';s=p.read_text().replace('intros base BASE END;eapply comp_total.','intros callbase CALLBASE CALLEND;eapply comp_total.').replace('intros base BASE END;eapply wrap_total;[eapply output_object;exact C1|exact BASE|exact END].','intros callbase CALLBASE CALLEND;eapply wrap_total;[eapply output_object;exact C1|exact CALLBASE|exact CALLEND].').replace('intros base BASE END;eapply Body.normalize_total;[eapply output_object;exact C2|exact BASE|exact END].','intros callbase CALLBASE CALLEND;eapply Body.normalize_total;[eapply output_object;exact C2|exact CALLBASE|exact CALLEND].')
s=s.replace('* exact BASE.\n     * exact END.','* exact CALLBASE.\n     * exact CALLEND.')
p.write_text(s)
