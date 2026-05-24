# SQL Product Analytics Project

E-commerce funnel and revenue analysis using T-SQL on a synthetic `user_events` dataset.

## Project structure

```
sql-product-analytics-project/
├── user_events.csv          # Event-level data (~9k rows)
└── sql/
    ├── SQLfullproject.sql   # All analyses in one script
    ├── funnel.sql           # Funnel stage counts
    ├── funnel_conversion.sql
    ├── source_funnel.sql
    ├── user_journey.sql
    └── revenue.sql
```

## Data

`user_events` columns: `event_id`, `user_id`, `event_type`, `event_date`, `product_id`, `amount`, `traffic_source`.

Event types follow the purchase funnel: `page_view` → `add_to_cart` → `checkout_start` → `payment_info` → `purchase`.

## Setup

1. Load `user_events.csv` into SQL Server as table `user_events`.
2. Run `sql/SQLfullproject.sql` for the full analysis, or run individual scripts in `sql/`.

## Analyses

| Script | What it answers |
|--------|-----------------|
| `funnel.sql` | How many users reach each funnel stage? |
| `funnel_conversion.sql` | What are stage-to-stage and overall conversion rates? |
| `source_funnel.sql` | How does the funnel perform by traffic source? |
| `user_journey.sql` | How long do converted users take between key steps? |
| `revenue.sql` | Visitors, buyers, orders, revenue, and per-user metrics |
