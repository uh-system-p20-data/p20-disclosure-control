# Hawai‘i P-20 — Reporting and Statistical Disclosure Control Implementation Package

**Version:** draft 0.1 · **Date:** 2026-11-08 · **Classification:** design / synthetic reference; **NOT APPROVED FOR PRODUCTION**.

Accompanying report: `P20_Disclosure_Control_Analytical_Report.docx` (distributed alongside ZIP).

## Contents
- `diagrams/`: eight diagram PNGs plus editable Graphviz `.dot` sources.
- `sql/01_create_schema.sql`: proposed DDL for metadata/rules/metric/release/audit entities; DBA review required.
- `sql/02_read_only_inventory.sql`: read-only inventory of existing Goal 4D SQL objects.
- `config/sample_rules.json`: deliberately unapproved sample configuration, explicitly blocks publication.
- `config/synthetic_counts.json`: purely synthetic linked count table.
- `python/reference_sdc.py`: illustrative primary suppression, small-instance exhaustive complementary selection, exact-integer reconstruction ranges. **Not a production solution.**
- `tests/test_reference.py`: synthetic regression checks.
- `docs/`: phased checklist, deployment plan and unresolved policy register.

## Test the reference example
```bash
python -m pip install -r requirements.txt
python -m unittest discover -s tests -v
python python/reference_sdc.py
```

## Essential caveats
1. Numerical primary threshold in sample is **synthetic** and cannot substitute for HIDOE, UH or other custodians' approved rules.
2. The reference code assumes nonnegative integer additive counts only; the exhaustive search is limited to 12 candidates, and its weighted cost model is only illustrative.
3. It does **not** support publishable rates, percentages, multiple historical releases, rounding, known auxiliary margins, dominance, user-filter inference or source classification logic.
4. The sample feasible-range width is not an approved disclosure criterion.
5. The code always returns `public_release_authorized=false` and a `REFERENCE_ONLY_NOT_VALIDATED` state. Production must fail closed.
6. Develop a production-grade constrained optimizer, independent attack-testing engine, security model, rule approvals and release workflow before deployment.
