from pathlib import Path
p=Path('paparazzi/models/variance_f/rocq/support/Steps.v');s=p.read_text().replace('cbn[sums];auto','unfold sums;cbn[In];intuition congruence').replace('eauto;cbn;auto','eauto;cbn[In];intuition congruence');p.write_text(s)
