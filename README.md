# CreatorMetrics
### Content Creator Analytics & Performance Management System

CreatorMetrics is a database-driven analytics system designed to help content creators monitor their social media performance, understand audience demographics, analyze revenue streams, and track monetization efficiency across multiple digital platforms.

The project provides a centralized database solution for managing creators, platform accounts, content posts, daily performance metrics, audience insights, and financial transactions. It leverages advanced SQL and Oracle PL/SQL capabilities to automate business operations, generate analytical reports, maintain data consistency, and implement database-level auditing.

---

## Key Features

- **Creator & Platform Management:** Maintain creator profiles and manage multiple social media accounts across YouTube, Instagram, TikTok, and Twitch.
- **Content Performance Tracking:** Store and analyze daily views, likes, comments, shares, and follower statistics for individual content posts.
- **Audience Demographics Analysis:** Analyze audience distribution based on age groups, gender, and geographical location.
- **Revenue & Payout Management:** Track earnings from advertisements, sponsorships, affiliate marketing, and platform subscriptions.
- **Advanced Performance Analytics:** Identify top-performing content, calculate engagement rates, and analyze month-over-month growth.
- **Automated Data Synchronization:** Use database triggers to maintain updated follower counts and creator-level subscriber aggregates.
- **Audit Logging:** Maintain historical records of financial transactions to support accountability and traceability.
- **Exception & Error Management:** Implement structured exception handling and application-level error logging.

---

## Technology Stack

| Technology | Purpose |
|---|---|
| Oracle Database | Relational database management |
| Oracle SQL | Data definition, manipulation and analytical queries |
| PL/SQL | Procedural database programming |
| PL/SQL Packages | Encapsulation of related business operations |
| Stored Procedures | Reusable business logic |
| Stored Functions | Reusable calculations |
| Cursors | Controlled query-result processing |
| Database Triggers | Automated database operations |
| SQL Developer | Database development and execution |

---

## Database Architecture

The database follows a normalized relational design to minimize data redundancy and maintain referential integrity.

### Core Entities

| Entity | Description |
|---|---|
| CREATORS | Stores creator profiles and account-level information |
| PLATFORM_ACCOUNTS | Maintains creators' social media platform accounts |
| CONTENT_POSTS | Stores published content and associated platform details |
| DAILY_METRICS | Maintains time-series performance statistics |
| AUDIENCE_DEMOGRAPHICS | Stores audience distribution and demographic information |
| SPONSORSHIPS_PAYOUTS | Tracks creator earnings and payment information |
| PAYOUT_AUDIT_LOG | Maintains historical records of payout changes |
| APPLICATION_ERROR_LOG | Stores application-level errors and diagnostic information |

### Entity Relationship Diagram

The ER diagram illustrates the relationships between creators, their platform accounts, published content, performance metrics, demographics, and financial records.

![CreatorMetrics ER Diagram](docs/ER_Diagram.png)

---

## Oracle SQL & PL/SQL Implementation

The project demonstrates practical applications of Oracle SQL and PL/SQL through the following modules.

### 1. Anonymous PL/SQL Blocks
- Execute procedural SQL statements without permanently storing program units.
- Demonstrate variable declarations, conditional statements, loops, and procedural execution.

### 2. Stored Procedures
- Calculate post engagement rates using cumulative performance metrics.
- Generate creator performance reports for a specified date range.
- Encapsulate reusable business operations.

### 3. Stored Functions
- Calculate engagement percentages.
- Perform reusable analytical calculations.
- Return computed values to SQL statements and other PL/SQL programs.

### 4. Explicit Cursors
- Process creator performance records row by row.
- Generate platform-level analytical summaries.
- Demonstrate cursor declaration, opening, fetching, and closing.

### 5. Database Triggers
- Automatically synchronize follower counts after metric changes.
- Maintain creator-level subscriber aggregates.
- Demonstrate compound trigger implementation and controlled database updates.

### 6. PL/SQL Packages
- Group related procedures and functions into reusable program units.
- Encapsulate creator analytics and payout-related operations.
- Demonstrate package specifications and package bodies.

### 7. Audit Logging
- Record payout insertions, updates, and deletions.
- Maintain old and new transaction values.
- Capture database user and transaction details for traceability.

### 8. Exception Handling
- Handle predefined and user-defined exceptions.
- Use `RAISE_APPLICATION_ERROR` for application-specific validation.
- Capture diagnostic information using `SQLCODE`, `SQLERRM`, and error backtraces.
- Implement autonomous transaction-based error logging.

---

## Analytical Capabilities

CreatorMetrics supports several business-oriented analytical operations:

| Analysis | Purpose |
|---|---|
| Top-Performing Content | Rank posts based on views within each platform |
| Monthly View Growth | Calculate previous-month views and growth percentages |
| Audience Concentration | Identify major audience regions for creators |
| Revenue Retention | Calculate net earnings after platform deductions |
| Engagement Analysis | Measure audience interaction relative to total views |
| Monthly Revenue Summary | Analyze creator earnings across different revenue streams |

**SQL concepts demonstrated:**
- Common Table Expressions (CTEs)
- Window Functions (`DENSE_RANK`, `LAG`)
- Aggregate Functions
- Conditional Aggregation
- Multi-table Joins
- Subqueries
- Views
- Constraints and Referential Integrity

---

## Project Structure

```text
CreatorMetrics/
│
├── README.md
│
├── docs/
│   ├── ER_Diagram.png
│   └── Database_Architecture.md
│
├── plsql/
│   ├── 01_anonymous_blocks.sql
│   ├── 02_procedures.sql
│   ├── 03_functions.sql
│   ├── 04_cursors.sql
│   ├── 05_triggers.sql
│   ├── 06_packages.sql
│   ├── 07_audit_logging.sql
│   └── 08_exception_handling.sql
│
└── tests/
    ├── test_procedures.sql
    ├── test_functions.sql
    ├── test_triggers.sql
    └── test_transactions.sql
```

---

## Getting Started

### Prerequisites

Before running the project, ensure that you have:

- Oracle Database 19c or later.
- Oracle SQL Developer.
- Basic knowledge of SQL and PL/SQL.

### Installation & Execution

**Step 1: Clone the repository**

```bash
git clone https://github.com/YOUR_USERNAME/YOUR_REPOSITORY.git
```

**Step 2: Open the project**

Open the cloned project directory and connect to your Oracle Database using SQL Developer.

**Step 3: Create the database schema**

Execute the schema creation script to create the required tables, constraints, and relationships.

**Step 4: Insert sample data**

Execute the seed data script to populate the database with sample creators, platform accounts, content posts, metrics, demographics, and payouts.

**Step 5: Compile PL/SQL modules**

Execute the PL/SQL scripts in their appropriate dependency order:

1. Anonymous Blocks
2. Procedures
3. Functions
4. Cursors
5. Triggers
6. Packages
7. Audit Logging
8. Exception Handling

Execute any additional schema, seed, view, or supporting scripts provided in the project before running dependent modules.

**Step 6: Execute test scripts**

Run the SQL test files to validate procedures, functions, triggers, and transaction-related operations.

---

## Testing

The project includes dedicated SQL test scripts to validate the major database components.

- **Procedure Tests:** Validate business logic and performance calculations.
- **Function Tests:** Verify calculated values and return results.
- **Trigger Tests:** Verify automatic updates and auditing behavior.
- **Transaction Tests:** Validate commit, rollback, and transaction consistency.

---

## Learning Outcomes

Through this project, the following database concepts are demonstrated:

- Relational database design and normalization.
- Primary keys, foreign keys, unique constraints, and referential integrity.
- Advanced SQL queries and analytical functions.
- Procedural database programming using PL/SQL.
- Stored procedures, functions, cursors, and packages.
- Row-level and compound triggers.
- Exception handling and error logging.
- Database auditing and transaction management.
- Modular and reusable database architecture.

---

## Future Enhancements

- Integration with social media APIs for real-time performance data.
- Automated scheduled reports using Oracle DBMS_SCHEDULER.
- Advanced revenue forecasting and trend analysis.
- Role-based access control for creators and administrators.
- Materialized views for improving analytical query performance.
- Integration with a web-based analytics dashboard.

---

## Author

**Tapan**

Computer Science & Engineering

---

## License

This project is intended for educational and portfolio purposes. You are welcome to explore the implementation and use it as a reference for learning SQL, Oracle PL/SQL, and relational database design.
