# Database Architecture

## Overview
The schema models creators, their social platform accounts, published content, daily performance, audience demographics and monetization records. The six core business tables are normalized; cached follower totals are maintained as a deliberate read-optimization example.

## Relationships
- One `CREATORS` row owns many `PLATFORM_ACCOUNTS` rows.
- One `PLATFORM_ACCOUNTS` row publishes many `CONTENT_POSTS` rows.
- One account has many `DAILY_METRICS` and `AUDIENCE_DEMOGRAPHICS` rows.
- One post has many post-level `DAILY_METRICS` rows.
- One creator has many `SPONSORSHIPS_PAYOUTS` rows.

`DAILY_METRICS` has two row types: account snapshot (`POST_ID` NULL, `FOLLOWERS` populated) and post metrics (`POST_ID` populated, `FOLLOWERS` NULL). Its composite foreign key `(POST_ID, ACCOUNT_ID)` references `CONTENT_POSTS(POST_ID, ACCOUNT_ID)` so a post metric cannot be attributed to the wrong account.

## Integrity and indexing
Primary/foreign keys enforce identity and relationships. Unique constraints prevent duplicate creator emails, duplicate creator/platform accounts and duplicate demographic splits. Check constraints validate statuses, platform names, non-negative counters, payout values and demographic ranges. A function-based unique index enforces one account-level snapshot per account/date despite Oracle's NULL uniqueness behavior. Supporting indexes cover common joins and date filters.

## PL/SQL layers
| Script | Responsibility |
|---|---|
| `01_anonymous_blocks.sql` | Variables, `SELECT INTO`, branching and output |
| `02_procedures.sql` | Engagement calculation, creator audit and payout workflow |
| `03_functions.sql` | Reusable scalar calculations |
| `04_cursors.sql` | Explicit parameterized and cursor FOR loops |
| `05_triggers.sql` | Follower cache and timestamp maintenance |
| `06_packages.sql` | Public API, `SYS_REFCURSOR`, payout approval |
| `07_audit_logging.sql` | Payout change history |
| `08_exception_handling.sql` | Error logging and exception patterns |
| `09_views_and_analytics.sql` | Reporting view and analytical SQL |

## Compound trigger design
A row-level trigger that queries its mutating table can raise `ORA-04091`. This compound trigger stores affected account IDs during row processing and queries `DAILY_METRICS` only in `AFTER STATEMENT`. It finds the latest follower snapshot by date and metric ID, refreshes the account cache, then recalculates the creator's total.

## Transactions and logging
Business procedures do not commit; transaction ownership stays with the caller. The error logging procedure uses an autonomous transaction so diagnostics can survive rollback of the business operation. The payout audit trigger, by contrast, participates in the same transaction as the payout change.

## ER diagram scope and notation
The ER diagram shows all six core business tables plus the two Oracle operational support tables. Primary-key attributes are underlined and tagged `[PK]`; foreign-key attributes are tagged `[FK]`; unique constraints are tagged `[UQ]`. `PAYOUT_AUDIT_LOG.PAYOUT_ID` is deliberately a historical reference rather than a foreign key, so audit rows remain available even if a payout is deleted. `APPLICATION_ERROR_LOG` is standalone diagnostic storage.

`DAILY_METRICS` has a direct foreign key to `PLATFORM_ACCOUNTS` and a composite foreign key `(POST_ID, ACCOUNT_ID)` to `CONTENT_POSTS(POST_ID, ACCOUNT_ID)`. The composite relationship prevents post metrics from being recorded against a different account from the post's owning account. `POST_ID` is nullable because account-level follower snapshots do not belong to a post.
