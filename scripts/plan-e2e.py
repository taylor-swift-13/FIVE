#!/usr/bin/env python3
"""Preview a FIVE end-to-end request. This command only resolves requested goals."""
import argparse
import json
from pathlib import Path


BASE_PROBLEMS = ("no_error", "termination", "cbmc_recheck")
BASE_PROOFS = ("no_error", "termination")


def nonempty_text(value):
    return isinstance(value, str) and bool(value.strip())


def names(value, field):
    if not isinstance(value, list) or not all(nonempty_text(item) for item in value):
        raise ValueError(f"{field} must be a list of nonempty names")
    items = [item.strip() for item in value]
    if len(set(items)) != len(items):
        raise ValueError(f"duplicate name in {field}")
    return items


def resolve(request):
    if not isinstance(request, dict):
        raise ValueError("request must be an object")
    allowed = {"function", "relation", "generate", "prove", "property_ids"}
    unknown = set(request) - allowed
    if unknown:
        raise ValueError("unknown request fields: " + ", ".join(sorted(unknown)))
    function = request.get("function")
    if isinstance(function, dict):
        if set(function) != {"path", "entry"} or not all(nonempty_text(x) for x in function.values()):
            raise ValueError("function requires a source path and entry name")
    elif not nonempty_text(function):
        raise ValueError("identify the target function or frozen case")

    relation = request.get("relation")
    if relation is not None and not nonempty_text(relation):
        raise ValueError("relation must name or describe the property")
    extra = ["relation"] if relation else []
    generate = names(request.get("generate", [*BASE_PROBLEMS, *extra]), "generate")
    default_proofs = [goal for goal in (*BASE_PROOFS, *extra) if goal in generate]
    prove = names(request.get("prove", default_proofs), "prove")
    if "relation" in generate + prove and not relation:
        raise ValueError("a relation goal requires a named or described relation")

    plan = {"function": function}
    if relation:
        plan["relation"] = relation
    plan.update(generate=generate, prove=prove,
                requires_existing=[goal for goal in prove if goal not in generate])
    if "property_ids" in request:
        if "cbmc_recheck" not in generate + prove:
            raise ValueError("property_ids requires a cbmc_recheck question")
        ids = request["property_ids"]
        if ids != "all":
            ids = names(ids, "property_ids")
            if not ids:
                raise ValueError("provide at least one original property ID or all")
        plan["property_ids"] = ids
    return plan


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--request", type=Path, required=True, help="path to a request in JSON")
    args = parser.parse_args()
    try:
        plan = resolve(json.loads(args.request.read_text(encoding="utf-8")))
    except (OSError, ValueError) as exc:
        parser.error(str(exc))
    print(json.dumps(plan, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
