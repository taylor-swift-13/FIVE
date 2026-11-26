"""Recheck scope regression tests. Read sealed examples; never invoke CBMC or Rocq."""
from contextlib import ExitStack
from importlib import import_module
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from compcert_gate import case_recheck_policy, check_spec_recheck, recheck_policy

ROOT = Path(__file__).resolve().parents[2]
SUM3 = ROOT / 'examples/models/sum3'


class RecheckScopeTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.case = self.root / 'models/test'
        self.ledger = json.loads((SUM3 / 'rocq/spec-recheck.json').read_text())
        self.selected = {'mode': 'selected', 'property_ids': ['main.assertion.1']}

    def write(self, path, data):
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(data))

    def check_sum3(self, rows, policy, **metadata):
        # Use the genuine run, source snapshots and kernel receipts.
        ledger = dict(self.ledger, properties=rows, **metadata)
        path = self.root / 'ledger.json'
        self.write(path, ledger)
        return check_spec_recheck(ROOT, path, ledger['request_sha256'], ledger['backend_manifest_sha256'],
                                  'examples/models/sum3/prepare/source/sum3.c', policy=policy)

    def test_default_and_legacy_case_scopes(self):
        self.assertEqual(case_recheck_policy(self.root, self.case), {'mode': 'none'})
        ledger = self.case / 'rocq/spec-recheck.json'
        self.write(ledger, {'status': 'not_run', 'properties': []})
        self.assertEqual(case_recheck_policy(self.root, self.case), {'mode': 'none'})
        self.write(ledger, self.ledger)
        self.assertEqual(case_recheck_policy(self.root, self.case), {'mode': 'all'})
        with self.assertRaises(ValueError):
            case_recheck_policy(self.root, self.case, {'cbmc_recheck': {'mode': 'none'}})

    def test_three_authored_questions_do_not_enable_recheck(self):
        pending = {'schema': 'five-proof-problem/1', 'status': 'pending', 'active_attempt': None,
                   'specification': 'Spec.v', 'requested_goals': ['Goal'], 'goal_status': {'Goal': 'pending'}}
        for name in ('no_error', 'termination', 'cbmc_recheck'):
            question = self.case / 'rocq' / name / 'problem'
            self.write(question / 'status.json', pending)
            (question / 'Spec.v').write_text('Definition Goal (b : bool) : Prop := b = true.')
        none = {'mode': 'none'}
        self.assertEqual(case_recheck_policy(self.root, self.case), none)
        for expected in (none, self.selected, {'mode': 'all'}):
            with self.subTest(expected=expected):
                self.assertEqual(case_recheck_policy(self.root, self.case, {'cbmc_recheck': expected}), expected)
        recheck = self.case / 'rocq/cbmc_recheck'
        for invalid in (dict(pending, active_attempt='../attempts/002'), dict(pending, status='proved'),
                        dict(pending, requested_goals=[]), dict(pending, goal_status={'Goal': 'proved'})):
            with self.subTest(invalid=invalid):
                self.write(recheck / 'problem/status.json', invalid)
                with self.assertRaises(ValueError):
                    case_recheck_policy(self.root, self.case, {'cbmc_recheck': none})
        self.write(recheck / 'problem/status.json', pending)
        self.write(recheck / 'attempts/001/run.json', {'status': 'failed'})
        self.assertEqual(case_recheck_policy(self.root, self.case), {'mode': 'all'})
        with self.assertRaises(ValueError):
            case_recheck_policy(self.root, self.case, {'cbmc_recheck': none})

    def test_handoffs_preserve_request_and_examples_remain_full(self):
        self.write(self.case / 'align/request.json', {'cbmc_recheck': self.selected})
        for stage in ('align','rocq'):
            self.write(self.case / stage / 'handoff.json', {'cbmc_recheck': {'mode': 'none'}})
        with self.assertRaises(ValueError):
            case_recheck_policy(self.root, self.case)
        with self.assertRaises(ValueError):
            case_recheck_policy(ROOT, SUM3, {'cbmc_recheck': self.selected})

    def test_every_selected_id_uses_its_real_kernel_receipt(self):
        rows = [r for r in self.ledger['properties'] if r['property_id'] == 'main.assertion.1']
        result = self.check_sum3(rows, self.selected)
        self.assertEqual((result['selected'], result['emitted'], result['proved']), (1, 10, 1))
        for invalid in ([], rows * 2, self.ledger['properties'], [dict(rows[0], evidence=[])]):
            with self.subTest(rows=len(invalid)), self.assertRaises(RuntimeError):
                self.check_sum3(invalid, self.selected)

    def test_full_alignment_map_can_supply_a_selected_recheck(self):
        mapping = json.loads((SUM3 / 'align/spec-map.json').read_text())
        all_ids = [row['property_id'] for row in mapping['properties']]
        selected = self.selected['property_ids']
        check = import_module('check-example-artifacts').check_recheck_mapping
        check(all_ids, selected, self.selected)
        check(all_ids, all_ids, {'mode': 'all'})
        for mapped, checked, policy in [
            (all_ids, all_ids, self.selected), (all_ids, [], self.selected),
            (all_ids, selected * 2, self.selected), (all_ids * 2, selected, self.selected),
            (all_ids, selected, {'mode': 'all'}), ([], selected, self.selected),
        ]:
            with self.subTest(mapped=mapped, checked=checked, policy=policy), self.assertRaises(ValueError):
                check(mapped, checked, policy)

    def test_subset_cannot_certify_full_or_declare_its_own_scope(self):
        row = [self.ledger['properties'][-1]]
        with self.assertRaises(RuntimeError):
            self.check_sum3(row, {'mode': 'all'})
        with self.assertRaises(ValueError):
            self.check_sum3(row, None, cbmc_recheck=self.selected)
        with self.assertRaises(ValueError):
            self.check_sum3(row, {'mode':'selected', 'property_ids':['unknown.property']})

    def test_invalid_policy_is_rejected(self):
        for scope in (None, {'mode': 'none', 'property_ids': []}, {'mode': 'selected'},
                      {'mode': 'selected', 'property_ids': []}, {'mode': 'selected', 'property_ids': ['x','x']}):
            with self.subTest(scope=scope), self.assertRaises(ValueError):
                recheck_policy({'cbmc_recheck':scope})


class IndependentReferenceTests(unittest.TestCase):
    def run_with_hidden(self, role, hidden):
        # Hide the other delivery's outputs. Touching any via metadata or file
        # reads indicates accidental coupling; linked proof dependencies are real.
        def guard(original):
            def checked(path, *args, **kwargs):
                if any(path == entry or entry in path.parents for entry in hidden):
                    raise AssertionError(f'{role} requires unrelated output {path}')
                return original(path, *args, **kwargs)
            return checked
        with ExitStack() as stack:
            for method in ('open', 'is_file', 'exists'):
                stack.enter_context(patch.object(Path, method, guard(getattr(Path, method))))
            validator = import_module('check-example-artifacts').Validator(ROOT)
            return validator.run(reference=role)

    def test_model_reference_is_independent_of_all_recheck_outputs(self):
        result = self.run_with_hidden('model', [SUM3/'rocq/cbmc_recheck', SUM3/'rocq/spec-recheck.json',
                                                SUM3/'align/spec-map.json', ROOT/'examples/relations'])
        self.assertEqual(result['errors'], [])
        self.assertEqual(len(result['active_attempts']), 2)

    def test_recheck_reference_accepts_only_its_own_problem(self):
        hidden = [SUM3/'rocq'/name/'problem/status.json' for name in ('no_error','termination')]
        result = self.run_with_hidden('cbmc-recheck', hidden + [ROOT/'examples/relations'])
        self.assertEqual(result['errors'], [])
        self.assertEqual(result['active_attempts'], ['examples/models/sum3/rocq/cbmc_recheck/attempts/002'])


if __name__ == '__main__':
    unittest.main()
