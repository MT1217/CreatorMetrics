# Content Creator Analytics Dashboard — Oracle Edition

Oracle SQL and PL/SQL portfolio project for managing multi-platform creator accounts, content performance, audience demographics and creator payouts.

**Target:** Oracle Database 19c or newer | **Client:** SQL Developer or SQLcl | **Language:** Oracle SQL + PL/SQL

## Highlights
- Normalized relational schema with PKs, FKs, unique and check constraints.
- Daily time-series tracking for account followers and post-level performance.
- CTEs, `DENSE_RANK`, `LAG`, conditional aggregation and reporting views.
- Procedures, scalar functions, explicit/parameterized cursors and packages.
- Compound trigger to refresh follower caches without querying a mutating table.
- `SYS_REFCURSOR`, payout audit trail, autonomous error logging and transaction tests.

## Repository structure

```text
Content-Creator-Analytics/
├── README.md
├── docs/
│   ├── ER_Diagram.png
│   ├── ER_Diagram.svg
│   └── Database_Architecture.md
├── plsql/
│   ├── 00_schema.sql
│   ├── 00_seed_data.sql
│   ├── 01_anonymous_blocks.sql
│   ├── 02_procedures.sql
│   ├── 03_functions.sql
│   ├── 04_cursors.sql
│   ├── 05_triggers.sql
│   ├── 06_packages.sql
│   ├── 07_audit_logging.sql
│   ├── 08_exception_handling.sql
│   └── 09_views_and_analytics.sql
└── tests/
    ├── test_procedures.sql
    ├── test_functions.sql
    ├── test_triggers.sql
    └── test_transactions.sql
```

Only Oracle SQL/PLSQL scripts are included; the old MySQL implementation is not retained.

## Setup and execution
1. Connect to Oracle 19c+ using a dedicated project schema user (not `SYS`/`SYSTEM`).
2. Open SQL Developer and execute scripts with **Run Script (F5)** so SQL*Plus commands and `/` block terminators are processed.
3. Run in this order:

```text
plsql/00_schema.sql
plsql/05_triggers.sql
plsql/00_seed_data.sql
plsql/02_procedures.sql
plsql/03_functions.sql
plsql/04_cursors.sql
plsql/06_packages.sql
plsql/07_audit_logging.sql
plsql/08_exception_handling.sql
plsql/09_views_and_analytics.sql
plsql/01_anonymous_blocks.sql
```

4. Run tests:

```text
tests/test_procedures.sql
tests/test_functions.sql
tests/test_triggers.sql
tests/test_transactions.sql
```

The schema script is a first-time setup, not a migration/rebuild script. The seed script inserts fixed sample IDs and should be run only once in a fresh schema. For a clean repeatable demo, create a fresh Oracle schema and rerun setup.

## Core tables
| Table | Purpose |
|---|---|
| `CREATORS` | Creator profiles and cached combined follower count |
| `PLATFORM_ACCOUNTS` | Creator's accounts on YouTube, TikTok, Twitch and Instagram |
| `CONTENT_POSTS` | Published videos, shorts, streams and posts |
| `DAILY_METRICS` | Account follower snapshots and post-level daily metrics |
| `AUDIENCE_DEMOGRAPHICS` | Audience age, country and gender distribution |
| `SPONSORSHIPS_PAYOUTS` | Revenue source, amount, platform cut and payment status |
| `PAYOUT_AUDIT_LOG` | Before/after changes to payout rows |
| `APPLICATION_ERROR_LOG` | Persisted PL/SQL error diagnostics |

## ER diagram notation
The updated ER diagram is generated from the Oracle schema. Underlined attributes are primary keys (`[PK]`); `[FK]` marks foreign keys and `[UQ]` marks unique constraints. It includes the six core business tables and the two Oracle support tables for payout auditing and application error logging. The SVG version is provided for zooming and editing.

## Important design decisions

### Daily metrics
`POST_ID IS NULL` identifies an account-level follower snapshot; `FOLLOWERS` is required for that row. A post-level row has a non-null `POST_ID` and a null `FOLLOWERS` value. A check constraint enforces this distinction. Post metrics are daily increments, so lifetime post totals are calculated by summing daily rows. Follower counts are point-in-time snapshots.

### Compound trigger
A row trigger that queries `DAILY_METRICS` while that table is being modified can raise Oracle's mutating-table error `ORA-04091`. The compound trigger collects affected account IDs in `AFTER EACH ROW`, then recalculates caches in `AFTER STATEMENT`, when querying the table is safe.

### Transaction ownership
Business procedures deliberately do not call `COMMIT` or `ROLLBACK`; the caller owns transaction boundaries. The error logger is autonomous so diagnostics can persist if the business transaction is rolled back.

## Demo commands

```sql
SELECT get_creator_net_revenue(1) AS net_revenue FROM dual;
SELECT get_latest_follower_count(1) AS followers FROM dual;
SELECT * FROM monthly_revenue_summary ORDER BY payout_year,payout_month,creator_id;
SELECT * FROM payout_audit_log ORDER BY changed_at DESC;

SET SERVEROUTPUT ON;
BEGIN
  generate_creator_performance_audit(1,DATE '2026-06-01',DATE '2026-06-30');
END;
/
```

## Interview talking points
1. Why separate creator profiles from platform accounts?
2. Why store daily metrics as time-series rows rather than overwriting totals?
3. How does a compound trigger avoid `ORA-04091`?
4. When should logic be implemented as a procedure versus a function?
5. Why expose a `SYS_REFCURSOR` from a package?
6. Why should a procedure generally leave commit/rollback decisions to its caller?
7. What is an autonomous transaction and why is it useful for error logging?
8. How do analytic functions differ from `GROUP BY` aggregation?

## Production considerations
This is an interview/portfolio database, not a production financial ledger. A production implementation should add role-based access control, currency codes, payout idempotency keys, immutable financial transactions, reconciliation, retention policies and workload-specific indexing. Audience percentage totals also need a clearly defined grouping rule before enforcing a 100% aggregate constraint.


## ER diagram notation
The updated `docs/ER_Diagram.png` is based on the original six-entity model and matches the Oracle schema. Primary keys are underlined and marked `[PK]`, foreign keys are marked `[FK]`, and relationship cardinalities are shown as `1:M`. The nullable `DAILY_METRICS.POST_ID` supports account-level follower snapshots; post-level metrics are constrained to the same account through a composite foreign key.
