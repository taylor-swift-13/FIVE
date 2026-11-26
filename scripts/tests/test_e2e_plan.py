"""Selection must preserve user intent before any authoring or solving starts."""
import runpy
import unittest
from pathlib import Path


resolve = runpy.run_path(str(Path(__file__).resolve().parents[1] / "plan-e2e.py"))["resolve"]


class PlanTest(unittest.TestCase):
    def test_defaults_ask_three_questions_and_solve_only_two(self):
        plan = resolve({"function": "sum3", "property_ids": "all"})
        self.assertEqual(plan["generate"], ["no_error", "termination", "cbmc_recheck"])
        self.assertEqual(plan["prove"], ["no_error", "termination"])

    def test_relation_is_optional_and_explicit_empty_prove_is_authoring_only(self):
        request = {"function": {"path": "sum3.c", "entry": "sum3"}, "relation": "Sum2EqualsSum3"}
        self.assertEqual(resolve(request)["prove"], ["no_error", "termination", "relation"])
        self.assertEqual(resolve({**request, "prove": []})["prove"], [])
        with self.assertRaises(ValueError):
            resolve({"function": "sum3", "prove": ["relation"]})

    def test_existing_frozen_goal_can_be_solved_without_authoring(self):
        plan = resolve({"function": "sum3", "generate": [], "prove": ["cbmc_recheck"],
                        "property_ids": ["main.assertion.1"]})
        self.assertEqual(plan["generate"], [])
        self.assertEqual(plan["requires_existing"], ["cbmc_recheck"])
        self.assertEqual(plan["prove"], ["cbmc_recheck"])

    def test_limiting_generation_does_not_expand_proof_scope(self):
        self.assertEqual(resolve({"function": "sum3", "generate": []})["prove"], [])
        self.assertEqual(resolve({"function": "sum3", "generate": ["termination"]})["prove"], ["termination"])
        with self.assertRaises(ValueError):
            resolve({"function": "sum3", "proof": []})
