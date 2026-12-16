# AI Chatbot Analytics Platform

A SQL-based analytics project built with **MySQL 8.0** that analyzes a
**simulated** AI chatbot business: user activity, conversations, prompts,
AI model usage and cost, customer satisfaction, and subscription revenue.

> **Data notice:** all data in this project is simulated sample data for
> learning purposes. It is **not** connected to a real chatbot, AI API, or
> live business system, and revenue figures are simulated, not earnings.

---

## Project Overview

The platform answers practical business questions about a chatbot product:
how users behave, which topics they ask about, how the AI models perform
and cost, how satisfied users are, and how subscription plans convert into
monthly revenue — all with accurate SQL that avoids the classic
join fan-out revenue inflation mistake.

## Objectives

- Design a normalized six-table database with enforced foreign keys
- Load consistent simulated sample data and validate its quality
- Analyze user activity, prompt categories, and conversation behaviour
- Measure AI model usage: tokens, response time, and estimated cost
- Measure customer satisfaction from 1–5 ratings
- Analyze subscription plans, status, revenue, and usage per plan
- Demonstrate core and advanced SQL: joins, CTEs, window functions,
  views, stored procedures, transactions, and data-quality checks

## Technologies Used

| Technology | Purpose |
|---|---|
| MySQL 8.0+ | Database engine (CHECK constraints enforced from 8.0.16) |
| MySQL Workbench 8.0 | Query execution, ER diagrams (Reverse Engineering) |
| SQL | DDL, DML, analytics queries, views, procedures, transactions |
| Mermaid | ER diagram and data-flow diagram source code |

## Database Schema

Six tables, six foreign-key relationships (all one-to-many):

```
users (PK user_id)
 ├─< conversations (PK conversation_id, FK user_id)
 |     └─< prompts (PK prompt_id, FK conversation_id)
 |           ├─< model_usage (PK usage_id, FK prompt_id)
 |           └─< feedback (PK feedback_id, FK prompt_id, FK user_id)
 ├─< feedback (FK user_id)
 └─< subscriptions (PK subscription_id, FK user_id)
```

| Table | Stores | Key columns |
|---|---|---|
| `users` | Registered users | user_id PK, username, email (unique), country, signup_date |
| `conversations` | Chat sessions | conversation_id PK, user_id FK, title, status |
| `prompts` | User prompts | prompt_id PK, conversation_id FK, prompt_text, category |
| `model_usage` | AI model calls | usage_id PK, prompt_id FK, model, tokens, response time, estimated cost (NOT NULL, >= 0) |
| `feedback` | Ratings and comments | feedback_id PK, prompt_id FK, user_id FK, rating (1–5, NOT NULL) |
| `subscriptions` | Plan records over time | subscription_id PK, user_id FK, plan, price, prompt limit, start/end, status |

## ER Diagrams

| Diagram | File |
|---|---|
| Complete database ERD (all six tables) | `02_Documentation/ER_Diagram.png` |
| Subscription relationship diagram | `02_Documentation/Subscription_ER_Diagram.png` |
| Analytics data-flow diagram | `02_Documentation/Data_Flow_Diagram.png` |

![ER Diagram](02_Documentation/ER_Diagram.png)

![Subscription ER Diagram](02_Documentation/Subscription_ER_Diagram.png)

![Data Flow Diagram](02_Documentation/Data_Flow_Diagram.png)

To regenerate the images from the real schema, follow
[`02_Documentation/diagrams_source/HOW_TO_CREATE_DIAGRAMS.md`](02_Documentation/diagrams_source/HOW_TO_CREATE_DIAGRAMS.md)
(MySQL Workbench → Database → Reverse Engineer). The Mermaid source code
for every diagram is in the same folder.

## Dashboards

Two ready-made dashboards are included in `03_Dashboards/`, built on the same
active-subscription definition as the SQL views, so the numbers match the queries
(active revenue $95.00, 8 active subscribers, 4.40 average rating):

| File | How to open | What it shows |
|---|---|---|
| `AI_chatbot_dashboard.pbix` | Power BI Desktop (double-click the file) | 3-page report: Overview (KPI cards, plan and country slicers, prompts-per-day line chart), AI Models (requests, response time, tokens), Subscriptions (revenue by plan, satisfaction by plan, active subscriber table) |
| `AI_chatbot_analytics_dashboard.html` | Any browser (double-click the file) | Single-page interactive dashboard: same KPIs, charts and working plan/country filters |

## SQL Concepts Demonstrated

- `CREATE DATABASE`, `CREATE TABLE`, `INSERT INTO`
- `SELECT`, `WHERE`, `ORDER BY`, `GROUP BY`, `HAVING`, `DISTINCT`
- Aggregate functions (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`)
- `INNER JOIN`, `LEFT JOIN`, five-table and six-table joins
- Subqueries (scalar, `IN`, derived tables)
- CTEs (`WITH`), including chained CTEs for revenue-safe analytics
- `CASE` expressions
- `UNION` and `UNION ALL`
- `EXISTS` / `NOT EXISTS`
- Window functions: `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()`,
  `PARTITION BY`, `LAG()`, `LEAD()`, `NTILE()`, running totals
- Views (`CREATE OR REPLACE VIEW`, 4 views)
- Indexes, stored procedures (with and without parameters)
- Transactions with both `ROLLBACK` and `COMMIT`
- Data-quality checks (orphans, duplicates, invalid values, consistency)

## Key Business Questions

1. How many users, conversations, prompts, and feedback records exist?
2. Which prompt categories are most popular?
3. Which AI model is used most, and what are its speed and cost?
4. How satisfied are users overall and per category?
5. How many subscriptions are active, expired, or cancelled?
6. What is the monthly revenue per plan (accurately counted)?
7. How does usage and satisfaction differ between Free, Basic, and Premium?
8. Which users have no subscriptions or no conversations?
9. What is the duration of each subscription?
10. Which users are more active than average?

## Key Findings (simulated dataset)

- **10 users**, **12 conversations**, **20 prompts**, **20 model-usage
  records**, **20 feedback records**, **11 subscription records across
  10 users** (includes one committed renewal — legitimate history)
- **Python** is the most popular prompt category (7 of 20 prompts), followed
  by SQL (5)
- **GPT-4** handled 13 of 20 requests; average response time
  **1.64 s** vs **0.91 s** for GPT-3.5
- Total token consumption: **2,794**; total estimated model cost: **$0.0419**
- Average customer rating: **4.40 / 5**
- **Premium** is the most popular plan; **8 subscriptions active** with
  **$95.00 simulated monthly revenue** (3 Premium, 2 Basic, 3 Free active
  after the renewal)
- Premium users rate responses highest (~4.50 / 5) and generate the most
  prompts per plan

## Folder Structure

```
AI_chatbot_Analytics/
│
├── 01_Database/
│   ├── 01_create_tables.sql        # schema: 6 tables, FKs, CHECKs, index
│   ├── 02_insert_data.sql          # simulated sample data
│   ├── 03_data_quality_checks.sql  # validation queries
│   └── 04_analysis_queries.sql     # views, procedures, transactions, analytics
│
├── 02_Documentation/
│   ├── AI_Chatbot_Analytics_Documentation.docx
│   ├── ER_Diagram.png
│   ├── Subscription_ER_Diagram.png
│   ├── Data_Flow_Diagram.png
│   └── diagrams_source/            # Mermaid code + how-to guide
│
├── 03_Dashboards/
│   ├── AI_chatbot_dashboard.pbix          # Power BI report (3 pages)
│   └── AI_chatbot_analytics_dashboard.html # browser dashboard
│
└── README.md
```

## How to Run the Project (MySQL Workbench)

1. Open **MySQL Workbench** and connect to your local MySQL 8.0 server.
2. Open each SQL file in order and execute it fully
   (lightning-bolt ⚡ icon or `Ctrl + Shift + Enter`):
   1. `01_Database/01_create_tables.sql` — drops/recreates the database
   2. `01_Database/02_insert_data.sql` — loads sample data
   3. `01_Database/03_data_quality_checks.sql` — sections A (error checks) and
      B (schema contract checks) must return 0 rows; section C (informational)
      returns summary rows by design
   4. `01_Database/04_analysis_queries.sql` — analytics (adds one committed renewal)
3. Browse results in the result grid after each statement, or run
   individual statements with `Ctrl + Enter`.
4. Generate the ER diagram: **Database → Reverse Engineer** (see the
   guide in `02_Documentation/diagrams_source/`).

## Sample Queries

**Revenue per plan — computed at subscription level (no join fan-out):**

```sql
WITH plan_revenue AS (
    SELECT plan_name,
           COUNT(*)          AS active_subscriptions,
           SUM(monthly_price) AS active_monthly_revenue
    FROM subscriptions
    WHERE status = 'Active'
    GROUP BY plan_name
)
SELECT plan_name, active_subscriptions, active_monthly_revenue
FROM plan_revenue
ORDER BY active_monthly_revenue DESC;
```

**Ranking users by activity (window function):**

```sql
SELECT u.username,
       COUNT(c.conversation_id) AS total_conversations,
       RANK() OVER (ORDER BY COUNT(c.conversation_id) DESC) AS user_rank
FROM users u
INNER JOIN conversations c ON u.user_id = c.user_id
GROUP BY u.user_id, u.username;
```

**Each user's current ACTIVE subscription (latest record + status filter):**

```sql
SELECT * FROM user_active_subscription;
```

## Limitations

- All data is **simulated**; figures are illustrative, not real earnings.
- One model-usage and one feedback record per prompt (1:1), so some
  averages are exact only under that assumption.
- The dataset spans a few weeks; monthly trends are therefore indicative.
- Revenue is a rate (price per month), not recognized accounting revenue.

## Future Improvements

- Larger generated dataset (hundreds of users, months of history) for
  realistic trend analysis
- Monthly revenue trend with `LAG()`/`LEAD()` period-over-period growth
- Prompt-limit utilization tracking (usage vs `monthly_prompt_limit`)
- Churn analysis: cancelled/expired subscriptions vs renewal events
- A feedback dimension table and normalized prompt categories
- Host the HTML dashboard on GitHub Pages
