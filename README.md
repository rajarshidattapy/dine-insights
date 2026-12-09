# dine-insights

A [dbt](https://www.getdbt.com/) project on [DuckDB](https://duckdb.org/) that turns raw Zomato-style food delivery data into a cleaned silver layer, a star schema, and analytics marts for revenue, restaurant performance and delivery SLAs.

## Architecture

```
MinIO bronze bucket (CSV)
        │  loaded into DuckDB (schema: main)
        ▼
  raw sources ──► silver (views) ──► mart (tables: dims, facts, marts)
        │
        ├──► gold (tables)
        └──► snapshot (SCD2 history of restaurants)
```

| Layer    | Schema     | Materialization | Purpose |
|----------|------------|-----------------|---------|
| raw      | `main`     | source tables   | CSVs as loaded from the bronze bucket |
| silver   | `silver`   | view            | Renamed and typed columns. Raw text is kept next to the parsed values |
| gold     | `gold`     | table           | Simple aggregates over raw orders |
| mart     | `mart`     | table           | Star schema (dimensions + facts) and business marts |
| snapshot | `snapshot` | snapshot        | Change history of restaurant attributes |

## Models

### Sources (`models/sources.yml`)
`food`, `menu`, `order_items`, `orders`, `restaurant`, `reviews`, `users`

### Silver (`models/silver/`)
| Model | Notes |
|-------|-------|
| `silver_food` | Parses the veg/non-veg flag into a boolean `is_veg` |
| `silver_menu` | Parses price text such as `₹200 FOR TWO` into `price_value` and `price_is_for_two` |
| `silver_order_items` | Order line items |
| `silver_orders` | Order facts: timestamps, amounts, payment, status, delivery time |
| `silver_restaurant` | Parses `rating` (`--` becomes null), `rating_count` (`1K+ ratings` becomes 1000, with an approximate flag), `cost` (₹ string), and `license_id` |
| `silver_reviews` | Customer reviews linked to orders |
| `silver_users` | Renames columns to snake_case and parses income brackets into min/max bounds |

### Mart: star schema (`models/mart/`)
**Dimensions:** `dim_date`, `dim_restaurant`, `dim_food`, `dim_user`, `dim_menu`, `dim_payment_method`, `dim_order_status`

**Facts:**
| Fact | Grain |
|------|-------|
| `fact_orders` | one row per order |
| `fact_order_items` | one row per order line item |
| `fact_reviews` | one row per review |

### Mart: analytics
| Model | Grain | Metrics |
|-------|-------|---------|
| `mart_daily_city_revenue` | date × city | order count, delivered and cancelled count, cancel rate, GMV, AOV |
| `mart_restaurant_performance` | restaurant | delivered revenue, total sales, average customer rating, average delivery time |
| `mart_delivery_sla` | date × city × hour | p50 and p90 delivery time (minutes), delivered orders only |

### Gold (`models/gold/`)
- `gold_daily_sales`: daily order count and sales amount per city.

### Snapshots (`snapshots/`)
- `zomato_snapshot`: a `check`-strategy snapshot of `raw.restaurant` keyed on `id`. It tracks changes to name, city, rating, rating count, cost and cuisine.

Column-level documentation is in `models/schema.yml` and `models/mart/schema.yml`.

## Getting started

### Prerequisites
- Python 3.9+
- A DuckDB warehouse file with the raw tables loaded into the `main` schema

### Install
```bash
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install dbt-core dbt-duckdb
```

### Configure the connection
`profiles.yml` points at a local DuckDB file. Change `path` to where your warehouse lives:

```yaml
zomato:
  target: dev
  outputs:
    dev:
      type: duckdb
      path: /path/to/zomato_wh.duckdb
      threads: 1
```

### Run
```bash
dbt debug --profiles-dir .      # check the connection
dbt run --profiles-dir .        # build silver, gold and mart
dbt snapshot --profiles-dir .   # record restaurant history
dbt docs generate --profiles-dir . && dbt docs serve --profiles-dir .
```

To build one layer and everything downstream of it:
```bash
dbt run --profiles-dir . --select silver+
dbt run --profiles-dir . --select mart_daily_city_revenue+
```

## Dashboard UI

`ui/index.html` is a single-file dashboard. It runs [DuckDB-WASM](https://duckdb.org/docs/api/wasm/overview) in the browser and reads the mart tables straight from your warehouse file. Nothing is uploaded.

```bash
python -m http.server 8000 --directory ui
# open http://localhost:8000 and choose "Open warehouse (.duckdb)"
```

It shows GMV, delivered orders, AOV and cancel rate, a daily GMV chart, p50/p90 delivery time by hour, the top 10 restaurants and a city breakdown. You can filter by date range and city. It reads `mart_daily_city_revenue`, `fact_orders` and `dim_restaurant` from the `mart` schema, or from `main_mart` if they landed there. **Load demo data** fills it with randomly generated orders, so you can try it without a warehouse.

## Project layout
```
.
├── dbt_project.yml
├── profiles.yml
├── models/
│   ├── sources.yml
│   ├── schema.yml          # silver + gold docs
│   ├── silver/
│   ├── gold/
│   └── mart/
│       └── schema.yml      # mart docs
├── ui/
│   └── index.html          # browser dashboard (DuckDB-WASM)
├── snapshots/
│   └── zomato_snapshot.sql
└── sql/
    └── generate_schema_name.sql
```

## Notes
- **Schema naming macro:** `sql/generate_schema_name.sql` makes models land in `silver`, `gold` and `mart` rather than dbt's default `main_silver` and so on. `dbt_project.yml` sets `macro-paths: ["macros"]`, so dbt does not load this file from `sql/`. To use it, move it to `macros/` or set `macro-paths: ["sql"]`.
- **Tests:** none are defined yet. Good first candidates are `unique` and `not_null` on primary keys (`order_id`, `restaurant_id`, `user_id`, `food_id`) and `relationships` tests between facts and dimensions.
- **Sensitive data:** `silver_users` passes through `email` and `password` from the source. `dim_user` drops them.
