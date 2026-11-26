"""Problem-authoring receipts and immutable questions, using disposable metadata fixtures."""
from contextlib import redirect_stdout
import hashlib
from importlib import import_module
import io
import json
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from five_telemetry import Run

Validator = import_module('check-example-artifacts').Validator
ROOT = Path(__file__).resolve().parents[2]


def save(path, data):
    path.write_text(json.dumps(data))


class AuthoringTests(unittest.TestCase):
    def setUp(self):
        temp = TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.problem = self.root/'case/problem'
        self.problem.mkdir(parents=True)
        (self.problem/'report.md').write_text('One question about finite inputs on the designated model.\n\n## Functional relation\nRequested: MyGoal\nEqual starting inputs produce equal returned values.\n')

    def draft(self, bmc=False):
        skill = 'five-problem'
        spec = self.problem/('Spec.json' if bmc else 'Spec.v')
        if bmc:
            source = self.root/'sample.c'
            source.write_text('int entry(void) { return 1; }\n')
            harness = self.root/'harness.c'
            harness.write_text('void main(void) { __CPROVER_assert(entry() == 1, "value"); }\n')
            def binding(path):
                return {'path':path.name,'sha256':hashlib.sha256(path.read_bytes()).hexdigest()}
            save(spec, {'schema':'five-cbmc-problem/1','source':binding(source),'harness':binding(harness),
                        'assertions':[{'goal':'MyGoal','line':1}]})
        else:
            spec.write_text('(* outer (* Admitted. *) (* Axiom x : Prop. *) *)\n'
                            'Parameter input : nat.\nDefinition MyGoal : Prop := input = input.\n')
        status = {'schema':'five-proof-problem/1','status':'pending','active_attempt':None,
                  'specification':spec.name,'requested_goals':['MyGoal']}
        save(self.problem/'status.json', status)
        run = Run.start(self.root/'runs',skill,[],{'fixture':'authoring metadata only'})
        with redirect_stdout(io.StringIO()):
            run.finish('passed','Disposable fixture', {p.name:p for p in (spec,self.problem/'report.md',self.problem/'status.json')})
        m = run.read('metrics.json')
        row = {'stage':skill,'run':str(run.folder),'status':'recorded','evidence':[str(run.folder/'run.json'),str(run.folder/'metrics.json')],
               'time':{'wall_seconds':m['time']['wall_seconds'],'tool_cpu_seconds':m['time']['cpu_tool_seconds']},
               'token':{k:m['tokens'].get(k+'_tokens') for k in ('input','output','total','cached_input','reasoning_output')},
               'memory':{'tool_peak_rss_bytes':m['memory']['peak_process_tree_rss_sampled_bytes']}}
        save(self.problem/'costs.json',{'schema':'five-stage-costs/1','records':[row]})
        return spec

    def check(self):
        v=Validator(self.root)
        v.problem_only(self.problem)
        return v.errors

    def test_pending_rocq_question_with_costs(self):
        spec=self.draft()
        self.assertEqual(self.check(),[])
        spec.write_text('Axiom MyGoal : Prop.')
        self.assertTrue(any('axiom' in e for e in self.check()))

    def test_relation_report_needs_a_named_goal_and_description(self):
        v=Validator(self.root)
        report=self.problem/'report.md'
        report.write_text('The Goal compares the returned bits of the two executions.')
        v.functional_relation(report,['Goal'],required=True)
        self.assertEqual(v.errors,[])
        report.write_text('## Functional relation\nRequested: Wrong\nTBD\n')
        v.functional_relation(report,['Goal'],required=True)
        self.assertEqual(len(v.errors),2)

    def test_standard_model_questions_do_not_require_a_functional_relation(self):
        for kind in ('no_error', 'termination', 'cbmc_recheck'):
            with self.subTest(kind=kind):
                self.problem = self.root/'project'/'models'/'test'/'rocq'/kind/'problem'
                self.problem.mkdir(parents=True)
                (self.problem/'report.md').write_text('The requested model question is ' + kind + '.\n')
                self.draft()
                self.assertEqual(self.check(), [])

    def test_canonical_relation_problem_requires_a_requested_functional_relation(self):
        self.problem = self.root/'project'/'relations'/'output_equivalence'/'problem'
        self.problem.mkdir(parents=True)
        for section, accepted in [
            ('', False),
            ('## Functional relation\nCandidate\nEqual inputs give equal outputs.\n', False),
            ('## Functional relation\nRequested: MyGoal\nEqual inputs give equal outputs.\n', True),
            ('MyGoal equates the returned bits for equal inputs.', True),
        ]:
            with self.subTest(section=section):
                (self.problem/'report.md').write_text('Compare two model executions.\n' + section)
                self.draft()
                self.assertEqual(self.check() == [], accepted)

    def test_model_question_reuses_existing_stage_costs(self):
        self.problem = self.root/'case/rocq/no_error/problem'
        self.problem.mkdir(parents=True)
        (self.problem/'report.md').write_text('The entry must stay safe for all permitted inputs.')
        self.draft()
        stage_costs = self.root/'case/rocq/report/costs.json'
        stage_costs.parent.mkdir()
        (self.problem/'costs.json').rename(stage_costs)
        self.assertEqual(self.check(),[])
        stage_costs.unlink()
        self.assertTrue(any('no authoring run' in e for e in self.check()))

    def test_relation_can_link_shared_run_without_a_local_cost_file(self):
        self.problem = self.root/'project/relations/equal/problem'
        self.problem.mkdir(parents=True)
        report = self.problem/'report.md'
        report.write_text('MyGoal compares the results for arbitrary initial inputs. '
                          '[Authoring run](../../../author/run.json)\n')
        self.draft()
        costs = self.problem/'costs.json'
        run = Path(json.loads(costs.read_text())['records'][0]['run'])
        (self.root/'project/author').symlink_to(run, target_is_directory=True)
        costs.unlink()
        self.assertEqual(self.check(),[])
        (self.problem/'Spec.v').write_text('Definition MyGoal : Prop := True.')
        self.assertTrue(any('no authoring run' in e for e in self.check()))

    def test_authoring_receipt_remains_bound_after_active_status_update(self):
        self.draft()
        status_file = self.problem/'status.json'
        status = json.loads(status_file.read_text())
        (self.problem.parent/'attempts/001').mkdir(parents=True)
        status.update(status='failed', active_attempt='../attempts/001')
        save(status_file, status)
        self.assertEqual(self.check(), [])
        status['scope'] = 'different initial domain'
        save(status_file, status)
        self.assertTrue(any('no authoring run' in e for e in self.check()))

    def test_gold_question_with_current_status_and_numbered_attempt(self):
        v=Validator(ROOT)
        v.problem_only(ROOT/'examples/models/sum3/rocq/no_error/problem')
        self.assertEqual(v.errors,[])
        v.problem_only(ROOT/'examples/relations/sum2_sum3/problem')
        self.assertEqual(v.errors,[])

    def test_pending_bmc_question_rejects_changed_harness(self):
        self.draft(bmc=True)
        self.assertEqual(self.check(),[])
        (self.root/'harness.c').write_text('void main(void) {}')
        self.assertTrue(any('stale hash' in e for e in self.check()))

    def test_cost_and_pretend_attempt_fail(self):
        self.draft()
        p=self.problem/'costs.json'
        data=json.loads(p.read_text())
        data['records'][0]['time']['wall_seconds']+=1
        save(p,data)
        (self.problem.parent/'attempts/001').mkdir(parents=True)
        errors=self.check()
        self.assertTrue(any('differs from measured' in e for e in errors))
        self.assertTrue(any('no attempts' in e for e in errors))

    def test_real_sum3_proof_can_use_immutable_question_and_new_attempt_index(self):
        # Provide the new status documents in memory and use the genuine
        # originally compiled statements, dependency hashes and kernel receipts.
        v=Validator(ROOT)
        problem=ROOT/'examples/models/sum3/rocq/no_error/problem'
        path=problem.parent/'attempts/status.json'
        original_read=v.read
        q=original_read(problem/'status.json')
        index={'status':'proved','active_attempt':'001',
               'specification_sha256':hashlib.sha256((problem/'Spec.v').read_bytes()).hexdigest()}
        def read(p):
            if p==problem/'status.json':
                return dict(q,status='pending',active_attempt=None)
            if p==path:
                return index
            return original_read(p)
        is_file=Path.is_file
        with patch.object(v,'read',read), patch.object(Path,'is_file',lambda p:p==path or is_file(p)):
            v.proof_problem(problem)
            self.assertEqual(v.errors,[])
            index['specification_sha256']='0'*64
            v.proof_status(problem)
            self.assertTrue(any('does not bind' in e for e in v.errors))



class EndToEndAccountingTests(unittest.TestCase):
    def test_parented_and_top_level_runs_deduplicate_shared_child_events(self):
        fixture = ROOT/'examples/models/sum3/rocq/cbmc_recheck/attempts/002/evidence/run/run.json'
        events = json.loads(fixture.read_text())['tokens']['events'][:2]
        self.assertEqual(len({e['event_id'] for e in events}), 2)
        with TemporaryDirectory() as tmp:
            directory = Path(tmp)
            outer = Run.start(directory,'five-e2e',[],{'fixture':'accounting only'})
            inner = Run.start(directory,'five-e2e',[],{},parent=outer.folder)
            author = Run.start(directory,'five-problem',[],{},parent=inner.folder)
            solver = Run.start(directory,'five-verify',[],{},parent=inner.folder)
            for run, items in ((outer,events[:1]),(inner,events[:1]),(author,events[:1]),(solver,events)):
                path = run.folder/'fixture-usage.json'
                save(path, {'source':{'kind':'codex-session-event','reference':str(fixture)},
                            'scope':'archived events replayed in a disposable accounting test',
                            'complete':True,'events':items})
                run.import_tokens(path)
            inner.link_child(author)
            outer.link_child(inner)
            self.assertEqual(inner.read('run.json')['children'],[str(author.folder),str(solver.folder)])
            self.assertEqual(outer.read('run.json')['children'],[str(inner.folder)])
            usage = outer.refresh_metrics()['tokens']
            self.assertEqual(usage['events'], events)
            self.assertEqual(usage['total_tokens'],sum(e['input_tokens']+e['output_tokens'] for e in events))
