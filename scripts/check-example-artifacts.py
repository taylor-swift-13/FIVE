#!/usr/bin/env python3
"""Validate FIVE reference artifact links/receipts, without proving propositions.

Run from any directory. Default checks retained metadata and active attempts;
--compile additionally invokes active checkers (and can take several minutes).
"""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys


def check_recheck_mapping(mapped_ids, checked_ids, policy):
    from compcert_gate import requested_ids

    if len(mapped_ids) != len(set(mapped_ids)):
        raise ValueError('Duplicate property ID in the alignment mapping')
    expected = requested_ids(policy, mapped_ids)
    if len(checked_ids) != len(set(checked_ids)) or set(checked_ids) != expected:
        raise ValueError('Independently rechecked IDs differ from the requested mapped IDs')


class Validator:
    def __init__(self, root, allowed_proof_efforts=None):
        self.root = Path(root).resolve()
        self.allowed_proof_efforts = frozenset(allowed_proof_efforts or ("medium",))
        if not self.allowed_proof_efforts <= {"low", "medium", "high", "xhigh", "max", "ultra"}:
            raise ValueError("Unsupported allowed proof reasoning effort")
        self.errors = []
        self.active = []

    def require(self, ok, message):
        if not ok:
            self.errors.append(message)
        return bool(ok)

    def read(self, path):
        path = Path(path)
        try:
            return json.loads(path.read_text())
        except (OSError, ValueError) as exc:
            self.errors.append(f'{path}: {exc}')
            return {}

    def file(self, path):
        return self.require(Path(path).is_file(), f'missing file: {path}')

    def bound(self, base, rows):
        for row in rows:
            path = Path(base) / row.get('path', '')
            if self.file(path):
                digest = hashlib.sha256(path.read_bytes()).hexdigest()
                self.require(digest == row.get('sha256'), f'stale hash: {path}')

    def links(self, report):
        if not self.file(report):
            return
        for ref in re.findall(r'\[[^\]]*\]\(([^)]+)\)', report.read_text()):
            if re.match(r'^[a-z]+:', ref) or ref.startswith('#'):
                continue
            dest = ref.split('#', 1)[0].strip('<>')
            if dest:
                self.require((report.parent / dest).exists(), f'broken report link: {report}: {ref}')

    def costs(self, path, proof=False, *, exclude_recheck=False):
        costs = self.read(path)
        self.require(costs.get('schema') == 'five-stage-costs/1', f'cost schema: {path}')
        rows = costs.get('records', [])
        self.require(bool(rows), f'empty cost records: {path}')
        for row in rows:
            if exclude_recheck and any('rocq/cbmc_recheck/' in r for r in row.get('evidence', [])):
                continue
            for group, keys in [('time', ['wall_seconds', 'tool_cpu_seconds']),
                                ('token', ['input', 'output', 'total', 'cached_input', 'reasoning_output']),
                                ('memory', ['tool_peak_rss_bytes'])]:
                for key in keys:
                    self.require(key in row.get(group, {}), f'missing cost {group}.{key}: {path}')
                    value = row.get(group, {}).get(key)
                    self.require(value is None or (isinstance(value, (int, float)) and value >= 0),
                                 f'invalid cost {group}.{key}: {path}')
            token = row.get('token', {})
            if all(isinstance(token.get(k), int) for k in ('input', 'output', 'total')):
                self.require(token['total'] == token['input'] + token['output'], f'token sum: {path}')
            refs = list(row.get('evidence', []))
            case_base = path.parents[2] if path.parent.name == 'report' else None
            def reference(ref):
                # Stage evidence is case-relative in the reference handoff;
                # proof-attempt evidence is relative to its costs.json.
                if case_base and ref.split('/', 1)[0] in ('prepare', 'cbmc', 'align', 'rocq'):
                    return case_base / ref
                return path.parent / ref
            if row.get('shared_costs'):
                refs.append(row['shared_costs'])
            if proof:
                agent = row.get('agent', {})
                requested_effort = agent.get('requested_reasoning_effort')
                self.require(agent.get('model') == 'gpt-6.1-sol' and
                             requested_effort in self.allowed_proof_efforts and
                             agent.get('actual_reasoning_effort') == requested_effort, f'proof runtime model/effort: {path}')
                runtime_ref = agent.get('evidence') or agent.get('runtime_evidence') or next(
                    (ref for ref in refs if Path(ref).name in ('runtime-metadata.json', 'runtime-config.json')), None)
                self.require(bool(runtime_ref), f'missing runtime receipt: {path}')
                if runtime_ref:
                    runtime = self.read(reference(runtime_ref))
                    events = runtime if isinstance(runtime, list) else runtime.get('selected_runtime_metadata')
                    if isinstance(events, list):
                        actual = next((r for r in events if r.get('type') == 'turn_context'), {})
                    else:
                        actual = runtime.get('actual', runtime)
                    self.require(actual.get('model') == 'gpt-6.1-sol' and
                                 (actual.get('effort') or actual.get('actual_reasoning_effort')) == requested_effort,
                                 f'actual runtime receipt mismatch: {reference(runtime_ref)}')
            if row.get('status') == 'not_measured':
                self.require(all(value is None for group in ('time', 'token', 'memory')
                                 for value in row.get(group, {}).values()) and
                             bool(row.get('measurement_scope') or row.get('missing_reason')),
                             f'unexplained historical measurement absence: {path}')
            elif row.get('status') not in ('not_run', 'not_applicable'):
                self.require(bool(refs), f'missing cost evidence: {path}')
            for ref in refs:
                self.file(reference(ref))

    def proof_status(self, problem):
        question = self.read(problem/'status.json')
        result_path = problem.parent/'attempts/status.json'
        if not result_path.is_file():
            return question
        result = self.read(result_path)
        self.require(question.get('status')=='pending' and 'active_attempt' in question and
                     question['active_attempt'] is None, 'attempt index requires the immutable pending question')
        number = result.get('active_attempt')
        if not self.require(isinstance(number,str) and re.fullmatch(r'[0-9]{3,}', number),
                            f'expected a numbered active attempt in {result_path}'):
            return question
        spec = problem/'Spec.v'
        self.require(question.get('specification')=='Spec.v' and spec.is_file() and
                     hashlib.sha256(spec.read_bytes()).hexdigest()==result.get('specification_sha256'),
                     f'attempt index does not bind the question specification: {result_path}')
        self.require(result.get('status') in ('proved','refuted','failed'), f'invalid attempt result: {result_path}')
        return dict(question, status=result.get('status'), active_attempt='../attempts/'+number)

    def proof_problem(self, problem):
        problem = Path(problem)
        self.links(problem / 'report.md')
        status = self.proof_status(problem)
        self.require(status.get('schema') == 'five-proof-problem/1', f'problem status schema: {problem}')
        self.require(bool(status.get('requested_goals')), f'missing requested goals: {problem}')
        self.require(status.get('specification') == 'Spec.v', f'canonical problem specification must be Spec.v: {problem}')
        self.file(problem / status.get('specification', 'Spec.v'))
        pointer = status.get('active_attempt')
        if not self.require(isinstance(pointer, str) and re.fullmatch(r'\.\./attempts/[0-9]{3,}', pointer),
                            f'missing or invalid active attempt: {problem}'):
            return
        active = (problem / pointer).resolve()
        attempts = sorted((problem.parent / 'attempts').glob('[0-9]*'))
        self.require(active in [p.resolve() for p in attempts], f'active attempt not retained: {problem}')
        for attempt in attempts:
            self.file(attempt / 'Proof.v')
            self.file(attempt / 'check.py')
            self.links(attempt / 'report.md')
            self.costs(attempt / 'costs.json', proof=True)
        if not active.is_dir():
            return
        self.active.append(active)
        if status.get('status') not in ('proved', 'refuted'):
            try:
                from example_proof_gate import input_index
                input_index(self.root, active)
            except Exception as exc:
                self.errors.append(f'active input index failed: {active}: {exc}')
        closed = status.get('status') in ('proved', 'refuted')
        report = (active / 'report.md').read_text() if (active / 'report.md').is_file() else ''
        self.require(closed or not re.search(r'\bCOMPLETE\b', report), f'false COMPLETE for open problem: {problem}')
        if closed:
            try:
                from example_proof_gate import validate_current
                validate_current(self.root, problem.resolve(), active, status)
            except Exception as exc:
                self.errors.append(f'current proof receipt failed: {problem}: {exc}')
            proof = (active / 'Proof.v').read_text() if (active / 'Proof.v').is_file() else ''
            proof = re.sub(r'\(\*.*?\*\)', '', proof, flags=re.S)
            self.require(not re.search(r'\b(?:Admitted|admit|Axiom|Axioms)\b', proof), f'unproved active proof: {active}')

    def execution_model(self, case):
        manifest = self.read(case / 'align/model/compcert-manifest.json')
        self.require(manifest.get('backend') == 'compcert-csyntax-cexec', f'execution backend: {case}')
        self.require(bool(manifest.get('target')) and bool(manifest.get('semantic_dependencies')),
                     f'missing target/semantic dependencies: {case}')
        self.bound(self.root, [manifest.get('source', {}), manifest.get('tool', {})])
        self.bound(self.root, list(manifest.get('files', {}).values()))
        self.bound(self.root, [{'path': name, 'sha256': digest}
                              for name, digest in manifest.get('semantic_dependencies', {}).items()])
        return manifest

    def case(self, case, *, recheck_scope=None):
        case = Path(case).resolve()
        for stage in ('prepare', 'cbmc', 'align', 'rocq'):
            directory = case / stage
            self.links(directory / 'report/report.md')
            self.costs(directory / 'report/costs.json')
            handoff = self.read(directory / 'handoff.json')
            self.require(handoff.get('schema') == 'five-stage-handoff/1', f'handoff schema: {directory}')
            self.bound(case, handoff.get('outputs', []))
        manifest = self.execution_model(case)
        for name in ('no_error', 'termination'):
            self.proof_problem(case / 'rocq' / name / 'problem')
        try:
            from compcert_gate import case_recheck_policy
            policy = case_recheck_policy(self.root, case,
                {'cbmc_recheck': recheck_scope} if recheck_scope is not None else {})
            if policy['mode'] != 'none':
                self.recheck(case, manifest, policy)
        except Exception as exc:
            self.errors.append(f'canonical CBMC recheck failed: {case}: {exc}')

    def recheck(self, case, manifest, policy, reference_ids=None):
        from compcert_gate import check_spec_recheck
        problem = case / 'rocq/cbmc_recheck/problem'
        self.proof_problem(problem)
        if self.proof_status(problem).get('status') not in ('proved', 'refuted'):
            raise ValueError('Requested CBMC recheck is still open')
        ledger_path = case / 'rocq/spec-recheck.json'
        ledger = self.read(ledger_path)
        self.bound(case, ledger.get('bindings', []))
        # Historical sum2 stores its full mapping elsewhere. New scoped
        # cases bind the requested IDs in both mapping and recheck ledger.
        handoff = self.read(case / 'rocq/handoff.json')
        if reference_ids is not None or 'cbmc_recheck' in handoff or policy['mode'] == 'selected':
            align = self.read(case / 'align/handoff.json')
            outputs = {row['path'] for row in align.get('outputs', [])}
            candidates = outputs.intersection({'align/spec-map.json', 'align/model/spec-map.json'})
            if len(candidates) != 1:
                raise ValueError('Scoped recheck requires one handoff-bound spec-map.json')
            if 'rocq/spec-recheck.json' not in {row['path'] for row in handoff.get('outputs', [])}:
                raise ValueError('Scoped recheck requires a handoff-bound recheck ledger')
            map_path = candidates.pop()
            self.bound(case, [r for r in align['outputs'] if r['path'] == map_path])
            self.bound(case, [r for r in handoff['outputs'] if r['path'] == 'rocq/spec-recheck.json'])
            mapping = self.read(case / map_path)
            ids = [r['property_id'] for r in mapping['properties']]
            if reference_ids is not None and (len(ids) != len(reference_ids) or set(reference_ids) != set(ids)):
                raise ValueError('Reference ID list differs from the mapping')
            check_recheck_mapping(ids, [r['property_id'] for r in ledger['properties']], policy)
            for key in ('request_sha256', 'backend_manifest_sha256', 'cbmc_json',
                        'cbmc_run', 'cbmc_command_id', 'cbmc_input_sha256'):
                if mapping[key] != ledger[key]:
                    raise ValueError(f'CBMC mapping/recheck evidence differs for {key}')
        original = manifest['source']['path']
        execution = {str((case / 'align/model' / name).relative_to(self.root)):
                     hashlib.sha256((case / 'align/model' / name).read_bytes()).hexdigest()
                     for name in ('Source.v', 'Execution.v')}
        request_sha = (manifest.get('request') or {}).get('sha256', ledger.get('request_sha256'))
        manifest_sha = hashlib.sha256((case / 'align/model/compcert-manifest.json').read_bytes()).hexdigest()
        check_spec_recheck(self.root, str(ledger_path.relative_to(self.root)),
                           request_sha, manifest_sha, original, execution, policy=policy)

    def reference(self, role):
        """Check one gold reference without accepting the other reference's results."""
        source = self.root / 'examples/reference' / role / 'reference.json'
        ref = self.read(source)
        model = role == 'model'
        problems = ['no_error', 'termination'] if model else ['cbmc_recheck']
        if not self.require(ref.get('schema') == 'five-reference/1' and ref.get('role') == role and
                            ref.get('case') == 'examples/models/sum3' and ref.get('problems') == problems,
                            f'invalid gold reference: {source}'):
            return
        case = self.root / ref['case']
        manifest = self.execution_model(case)
        if not model:
            ids = ref.get('property_ids')
            if not self.require(ref.get('cbmc_recheck') == {'mode':'all'} and isinstance(ids, list) and
                                len(ids) == 10 and all(isinstance(x, str) for x in ids) and len(set(ids)) == 10,
                                f'expected the ten original sum3 property IDs: {source}'):
                return
            self.recheck(case, manifest, {'mode':'all'}, reference_ids=ids)
            return
        if not self.require('cbmc_recheck' not in ref and 'property_ids' not in ref,
                            f'model reference scope must only request its two proof problems: {source}'):
            return
        for stage in ('prepare', 'cbmc', 'align', 'rocq'):
            directory = case / stage
            handoff = self.read(directory / 'handoff.json')
            self.require(handoff.get('schema') == 'five-stage-handoff/1', f'handoff schema: {directory}')
            rows = handoff.get('outputs', [])
            # These frozen handoffs contain outputs of both skills. Project
            # the mixed stages onto their owned files before opening a path.
            if stage == 'align':
                rows = [r for r in rows if not r['path'].endswith('/spec-map.json')]
            if stage == 'rocq':
                rows = [r for r in rows if r['path'].startswith(('rocq/no_error/', 'rocq/termination/')) or
                        r['path'] in ('rocq/report/report.md', 'rocq/report/costs.json')]
            self.require(bool(rows), f'no model-reference handoff outputs: {directory}')
            self.bound(case, rows)
            report = directory / 'report/report.md'
            if stage in ('prepare', 'cbmc'):
                self.links(report)
            else:
                self.file(report)  # shared report links include the optional recheck
            if stage == 'rocq':
                # The shared stage ledger also contains recheck-only sessions.
                # Validate the cost entries owned by the two model proofs below.
                self.costs(directory / 'report/costs.json', exclude_recheck=True)
            else:
                self.costs(directory / 'report/costs.json')
        for name in problems:
            problem = case / 'rocq' / name / 'problem'
            self.proof_problem(problem)
            self.require(self.proof_status(problem).get('status') == 'proved',
                         f'open model reference problem: {problem}')

    def functional_relation(self, report, names, *, required=False):
        if not required:
            return
        # The sum2/sum3 reference names its goal in ordinary prose. Accept
        # alternative headings and languages; the actual semantics need review.
        body = re.sub(r'```.*?```', '', report.read_text(), flags=re.S)
        prose = ' '.join(line.strip() for line in body.splitlines()
                         if line.strip() and not line.lstrip().startswith('#'))
        self.require(any(re.search(r"(?<![\w'])" + re.escape(n) + r"(?![\w'])", prose)
                         for n in names), 'name the requested functional goal in the report')
        lines = [line for line in body.splitlines() if line.strip() and
                 not line.lstrip().startswith('#') and
                 not re.match(r'^\s*(?:requested|本次目标)\s*[:：]', line, re.I)]
        description = re.sub(r'\[[^\]]*\]\([^)]*\)', '', ' '.join(lines))
        for name in names:
            description = description.replace(name, '')
        description = re.sub(r'[^\w]+', ' ', description).strip().casefold()
        self.require(any(c.isalpha() for c in description) and description not in
                     ('todo','tbd','pending','placeholder','待填写','待补充','待定','无','none'),
                     'describe the functional relation in prose')

    def cbmc_question(self, spec, names):
        descriptor = self.read(spec)
        self.require(descriptor.get('schema') == 'five-cbmc-problem/1', 'invalid CBMC question schema')
        inputs = {}
        for kind in ('source', 'harness'):
            row = descriptor.get(kind, {})
            if not self.require(isinstance(row, dict) and isinstance(row.get('path'), str), f'missing {kind} binding'):
                return
            ref = Path(row['path'])
            path = (self.root/ref).resolve()
            if not self.require(not ref.is_absolute() and path.is_relative_to(self.root), f'expected repository-relative {kind}'):
                return
            self.bound(self.root, [row])
            inputs[kind] = path
        if not inputs['harness'].is_file():
            return
        lines = inputs['harness'].read_bytes().splitlines()
        assertions = descriptor.get('assertions')
        if not self.require(isinstance(assertions, list) and all(isinstance(a, dict) for a in assertions),
                            'missing CBMC assertions'):
            return
        goals = [a.get('goal') for a in assertions]
        self.require(len(goals)==len(names) and set(goals)==set(names), 'assertion anchors must cover exactly the requested goals')
        for row in assertions:
            line = row.get('line')
            self.require(type(line) is int and 1 <= line <= len(lines) and bool(lines[line-1].strip()),
                         'invalid 1-based assertion line in the original harness')
            if 'property_id' in row:
                self.require(isinstance(row['property_id'], str) and row['property_id'].strip(), 'empty CBMC ID')

    def problem_only(self, problem):
        """Check a question or its archived receipts, without starting a prover."""
        problem = Path(problem).resolve()
        if not self.require(problem.name == 'problem' and problem.is_relative_to(self.root),
                            'expected a problem directory inside the repository'):
            return
        status = self.proof_status(problem)
        specification = status.get('specification')
        active = status.get('active_attempt')
        if not self.require(status.get('schema') == 'five-proof-problem/1' and
                            'active_attempt' in status and specification in ('Spec.v', 'Spec.json'),
                            f'invalid problem status: {problem}'):
            return
        if active is None:
            self.require(status.get('status') == 'pending', 'a fresh question must be pending')
        elif not self.require(isinstance(active, str) and re.fullmatch(r'\.\./attempts/[0-9]{3,}', active)
                              and (problem/active).is_dir(), 'invalid active attempt'):
            return
        # Archived sum examples predate separate question-authoring runs.
        # Their real proof receipts bind the checked goal to the current Spec.v.
        archived = self.root/'examples'
        old_model = (problem.parent.parent.parent in (archived/'models/sum2', archived/'models/sum3')
                     and problem.parent.parent.name == 'rocq'
                     and problem.parent.name in ('no_error', 'termination', 'cbmc_recheck'))
        old_relation = problem == archived/'relations/sum2_sum3/problem'
        if active and status.get('status') in ('proved','refuted') and (old_model or old_relation):
            self.proof_problem(problem)
            return
        names = status.get('requested_goals')
        if not self.require(isinstance(names, list) and bool(names) and
                            all(isinstance(n, str) and n.strip() for n in names)
                            and len(set(names)) == len(names), 'expected distinct local goal names'):
            return
        if active is None and 'goal_status' in status:
            self.require(status['goal_status'] == dict.fromkeys(names, 'pending'),
                         'every authored goal must remain pending')
        attempts = problem.parent / 'attempts'
        if active is None:
            self.require(not attempts.exists() or not any(attempts.iterdir()), 'a question-only bundle has no attempts')
        self.require(not (problem/'Proof.v').exists(), 'Proof.v belongs to an actual verification attempt')
        report = problem/'report.md'
        self.links(report)
        if report.is_file():
            self.functional_relation(report, names, required=(problem.parent.parent.name == 'relations'))
        self.require(not (problem/('Spec.v' if specification == 'Spec.json' else 'Spec.json')).exists(),
                     'declare one canonical problem specification')
        if specification == 'Spec.json':
            self.cbmc_question(problem/'Spec.json', names)
        elif specification == 'Spec.v' and self.file(problem/'Spec.v'):
            # Discard nested Rocq comments and quoted strings before looking at
            # vernacular declarations. This is a structural check, not coqc.
            source = (problem/'Spec.v').read_text()
            parts, depth = [], 0
            for token in re.findall(r'\(\*|\*\)|"(?:[^"]|"")*"|[^("*]+|.', source, flags=re.S):
                if token == '(*':
                    depth += 1
                elif token == '*)' and depth:
                    depth -= 1
                    if not depth:
                        parts.append(' ')
                elif not depth:
                    parts.append(' ' if token.startswith('"') else token)
            code = ''.join(parts)
            self.require(depth == 0, 'unterminated comment in Spec.v')
            self.require(not re.search(r'\b(?:Axioms?|Conjectures?|Admitted|admit|Qed)\b|'
                                       r'(?:^|\.\s+)\s*Proof\b', code), 'unexpected proof or axiom in Spec.v')
            for name in names:
                declaration = r'\bDefinition\s+' + re.escape(name) + r"(?![\w'])(?:(?!\.\s).)*?:\s*Prop\s*:="
                self.require(re.search(declaration, code, flags=re.S), f'missing explicit Prop definition for {name}')
        self.authoring_costs(problem, specification)

    def authoring_costs(self, problem, specification):
        report = problem/'report.md'
        ledgers = {problem/'costs.json'}
        if problem.parent.parent.name == 'rocq':
            ledgers.add(problem.parent.parent/'report/costs.json')
        # A relation can share a measured run with several problems. Read the
        # explicit report link instead of scanning the project for cost files.
        receipts = []
        if report.is_file():
            for link in re.findall(r'\[[^\]]*\]\(([^)]+)\)', report.read_text()):
                target = (problem/link.split('#', 1)[0].strip('<>')).resolve()
                if target.name == 'run.json' and target.is_file():
                    receipts.append((target.parent, None))
                elif target.name.endswith('costs.json') and target.is_file():
                    ledgers.add(target)
        for costs in sorted(ledgers):
            if not costs.is_file():
                continue
            self.costs(costs)
            for rec in self.read(costs).get('records', []):
                if rec.get('stage') != 'five-problem':
                    continue
                self.require(rec.get('status') == 'recorded', 'authoring cost is not recorded')
                run_ref = rec.get('run')
                if not self.require(isinstance(run_ref, str) and bool(run_ref), 'missing actual authoring run'):
                    continue
                bases = [costs.parent, self.root]
                if costs.parent.name == 'report':
                    bases.append(costs.parents[2])
                paths = {(base/run_ref).resolve() for base in bases if (base/run_ref/'run.json').is_file()}
                if self.require(len(paths) == 1, f'unresolved or ambiguous authoring run: {run_ref}'):
                    receipts.append((paths.pop(), rec))
        accepted = False
        for run_dir, rec in receipts:
            run, metrics = self.read(run_dir/'run.json'), self.read(run_dir/'metrics.json')
            if not self.require(run.get('skill') == 'five-problem' and run.get('status') == 'passed'
                                and run.get('run_id') and run['run_id'] == metrics.get('run_id')
                                and metrics.get('skill') == 'five-problem', 'wrong authoring run/metrics'):
                continue
            products = {Path(row['source']).resolve(): row for row in run.get('result', {}).get('outputs', {}).values()
                        if row.get('status') == 'present' and row.get('source')}
            actual = {
                'time': {'wall_seconds':metrics.get('time',{}).get('wall_seconds'),
                         'tool_cpu_seconds':metrics.get('time',{}).get('cpu_tool_seconds')},
                'memory': {'tool_peak_rss_bytes':metrics.get('memory',{}).get('peak_process_tree_rss_sampled_bytes')},
                'token': {k:metrics.get('tokens',{}).get(k+'_tokens')
                          for k in ('input','output','total','cached_input','reasoning_output')},
            }
            if rec is not None:
                for group, values in actual.items():
                    for key, value in values.items():
                        recorded = rec.get(group, {}).get(key)
                        # Shared sessions may leave individual numbers unallocated.
                        if recorded is not None or not rec.get('shared_costs'):
                            self.require(recorded == value, f'authoring cost differs from measured {group}.{key}')
            else:
                keys = {'time': ('wall_seconds', 'cpu_tool_seconds'),
                        'tokens': tuple(k + '_tokens' for k in actual['token']),
                        'memory': ('peak_process_tree_rss_sampled_bytes',)}
                if not self.require(all(k in metrics.get(group, {}) for group in keys for k in keys[group])
                                    and isinstance(actual['time']['wall_seconds'], (float, int)),
                                    'missing measured authoring time, token or memory ledger'):
                    continue
            required = [problem/specification, report, problem/'status.json']
            if not all(p in products and (run_dir/products[p]['path']).is_file() and
                       hashlib.sha256((run_dir/products[p]['path']).read_bytes()).hexdigest() ==
                       products[p].get('sha256') for p in required):
                continue
            if not all(p.is_file() and hashlib.sha256(p.read_bytes()).hexdigest() == products[p]['sha256']
                       for p in required[:2]):
                continue
            # The gold status pointer changes when an attempt is published;
            # the originally measured pending question fields must still match.
            status_file = required[-1]
            initial = self.read(run_dir/products[status_file]['path'])
            current = self.read(status_file)
            mutable = {'status','active_attempt','goal_status'}
            if (initial.get('status') == 'pending' and 'active_attempt' in initial and
                initial['active_attempt'] is None and
                {k:v for k,v in initial.items() if k not in mutable} ==
                {k:v for k,v in current.items() if k not in mutable}):
                accepted = True
        self.require(accepted, 'no authoring run binds the submitted question, report and initial pending status')

    def run(self, compile_checks=False, reference=None):
        if reference is None:
            self.file(self.root / 'examples/README.md')
            for name in ('sum2', 'sum3'):
                self.case(self.root / 'examples/models' / name)
            for problem in sorted((self.root / 'examples/relations').glob('*/problem')):
                self.proof_problem(problem)
        else:
            try:
                self.reference(reference)
            except (OSError, ValueError, RuntimeError, KeyError, TypeError) as exc:
                self.errors.append(f'{reference} reference failed: {exc}')
        if compile_checks and not self.errors:
            for attempt in self.active:
                result = subprocess.run([sys.executable, str(attempt / 'check.py')], cwd=self.root)
                self.require(result.returncode == 0, f'active checker failed: {attempt}')
        return {'status': 'failed' if self.errors else 'passed',
                'scope': 'artifact metadata and retained receipts; proposition adequacy requires semantic review',
                'reference': reference or 'combined',
                'active_attempts': [str(p.relative_to(self.root)) for p in self.active],
                'compile_checkers': compile_checks, 'errors': self.errors}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root', type=Path, default=Path(__file__).resolve().parents[1])
    target = parser.add_mutually_exclusive_group()
    target.add_argument('--problem-only', type=Path, metavar='DIR',
                        help='validate a question and its retained receipts without running a proof')
    target.add_argument('--reference', choices=('model','cbmc-recheck'),
                        help='validate one sum3 reference; default checks the full retained examples')
    parser.add_argument('--compile', action='store_true', help='rerun active checkers after metadata passes')
    parser.add_argument('--allow-proof-effort', action='append',
                        choices=('low', 'medium', 'high', 'xhigh', 'max', 'ultra'),
                        help='explicit allowed requested proof effort; repeat for mixed histories; default medium')
    args = parser.parse_args()
    if args.reference and args.compile:
        parser.error('--reference checks retained evidence; use --compile only for the combined historical checkers')
    validator = Validator(args.root, args.allow_proof_effort)
    if args.problem_only:
        if args.compile:
            parser.error('--problem-only checks question metadata and cannot run --compile')
        try:
            validator.problem_only(validator.root/args.problem_only)
        except (OSError, KeyError, TypeError, ValueError) as exc:
            validator.errors.append(str(exc))
        result = {'status':'failed' if validator.errors else 'passed',
                  'scope':'question metadata and retained receipts', 'proofs_checked':0,
                  'errors':validator.errors}
    else:
        result = validator.run(args.compile, args.reference)
    print(json.dumps(result, indent=2))
    return int(bool(result['errors']))


if __name__ == '__main__':
    sys.exit(main())
