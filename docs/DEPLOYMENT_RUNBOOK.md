# Deployment runbook — guarded design only

1. Review Policy Decision Register and complete required approvals. Do not deploy draft thresholds as policy.
2. On isolated development SQL Server, inventory the existing procedures using `sql/02_read_only_inventory.sql`.
3. Review `sql/01_create_schema.sql` with the DBA and security reviewer, then apply only to a development copy.
4. Provision separate service identities for ingestion/worker, publication approver, auditors and public read-only consumer.
5. Use governed batch staging to populate `prod.MetricRun` / `prod.MetricCell` and validate `QAStatus='PASS'`.
6. Select a release scope with explicit years, reporting levels, demographic breakouts and intended publications.
7. Build certified additive dependencies and link to prior public releases. Reject unsupported categories/overlaps.
8. Run primary suppression using approved versioned rules, then optimization and independent exact integer reconstruction validation. The included Python is *only* a synthetic reference.
9. Produce an internal-only candidate release and compare to Sela's benchmark workbook.
10. Obtain peer, governance and authorized release sign-off. Never promote a candidate with skipped, unproven or failed tests.
11. Freeze approved output and hash content. Public views should query only this snapshot; test all outputs/filters.
12. Track usage, feedback, defects and corrections in a new version rather than modifying a released snapshot.

## Security minimums
- No public access to unredacted metric cells, dependency details, or confidential QA evidence.
- Log service reads/writes, validation decisions and release actions.
- Encrypt protected assets and backups according to UH/partner classification and policies.
- Prevent arbitrary SQL stored in business rule expressions; use validated parameter schema.
- Production publishing service must refuse `DRAFT`, `BLOCKED`, `SDC_PASSED` without approvals.
