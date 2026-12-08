# Implementation checklist — proposed / not approved

## Phase 0 — Discover
- [ ] Obtain Nick/Sela September 2 policy decisions and applicability by source.
- [ ] Confirm Sela's August Goal 4D workbooks and production output; compare exact suppression cells.
- [ ] Inventory the existing `sp_HGHF_Goal4D_*` SQL definitions with `sql/02_read_only_inventory.sql`.
- [ ] Resolve 1–4 versus 1–5 syntax ambiguity and true zero / missing handling.
- [ ] Inventory actual dashboard filters, cross-year overlaps and exports.

## Phase 1 — Governed data model
- [ ] Approve security roles (no public grants to `prod`, private `publish`, `audit`).
- [ ] Create isolated development copy and review DDL before execution.
- [ ] Define canonical CellID, versioned slice keys, hierarchy and equation semantics.
- [ ] Define rule scope, approval and change control by partner and measure type.
- [ ] Ensure a validated frozen MetricRun is referenced by every release.

## Phase 2 — Engine and validation
- [ ] SQL primary suppression flags and stable reason codes.
- [ ] Dependency extraction only from certified additive partitions.
- [ ] Implement formal optimization adapter; keep exact integer feasibility tests.
- [ ] Separate independent adversarial validation from optimization.
- [ ] Handle rates, precision/rounding, denominators, zero and complements explicitly.
- [ ] Include already-public releases and external known totals in inference tests.
- [ ] Fail closed on timeout, unsupported constraints and infeasible scope.

## Phase 3 — Publication
- [ ] Immutable release content hash and required approver identity.
- [ ] Publish only from approved snapshot, never raw metric cells.
- [ ] UI filters/downloads reuse same released cells.
- [ ] Compare public exports and dashboards byte-for-byte on value/suppression status.
- [ ] Store internal release evidence with least privilege and retention policy.

## Phase 4 — Go-live
- [ ] Load, security and disaster recovery tests.
- [ ] Support runbook, monitoring and regression suite.
- [ ] Document external review and custodian-approved SDC rules.
- [ ] Sign-off and operational ownership.
