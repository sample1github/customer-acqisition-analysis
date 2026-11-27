# Customer Acquisition & Segmentation Analysis (Python & SQL)

An end-to-end data analytics project examining **25,000 customer records** across geographic regions, age brackets, genders, and customer tiers (`Consumer`, `Business`, `Premium`, `VIP`) using both **Python** and **SQL**.

## Business Objective
Evaluate Customer Acquisition Cost (CAC), customer distribution, and segment economics to identify cost efficiencies, regional or demographic patterns, and opportunities for marketing budget optimization.

## Tech Stack
* **Python:** `pandas`, `matplotlib`, Jupyter Notebook
* **SQL:** Aggregations (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`), `GROUP BY`, `HAVING`, `CASE WHEN`, Common Table Expressions (`CTEs`), and window functions (`RANK()`, `ROW_NUMBER()`, `DENSE_RANK()`, `SUM() OVER()`)
* **Version Control & Presentation:** Git, GitHub

## Dataset Overview
The `customer_master` dataset contains **25,000 customer records** with core attributes including:
* `customer_id`: Unique customer identifier
* `customer_name`: Customer name
* `customer_country` / `region`: Geographic location and region
* `customer_age` & `gender`: Customer demographics
* `customer_segment`: Tier classification (`Consumer`, `Business`, `Premium`, `VIP`)
* `customer_acquisition_cost`: Acquisition spend per customer

## Project Components

### 1. Python Exploratory Data Analysis (`Customer_Acquisition_EDA.ipynb`)
* **Data Validation & Cleaning:** Checked row counts, unique customer IDs, missing values, and summary statistics across 25,000 records.
* **Segment & Demographic Analysis:** Examined customer counts, acquisition spend volume, age brackets (`18-25`, `26-35`, `36-50`, `51+`), and gender splits.
* **Visualizations:** Built segment comparisons, age-group distributions, and a cross-tabulated Country × Segment CAC heatmap with executive Markdown summaries.

### 2. SQL Analysis (`customer_acquisition_analysis.sql`)
* **Data Hygiene & Benchmarks:** Verified record counts, null checks, overall average/min/max CAC, and total acquisition spend.
* **Segmented & Regional Breakdowns:** Aggregated customer counts, average CAC, total CAC, and budget share percentages by segment, country, region, gender, and age bracket.
* **Cost Tiering & Benchmark Comparisons:** Classified customers into Low, Medium, and High CAC tiers using `CASE WHEN` and flagged segments or countries above company average CAC using `CTEs` and `HAVING`.
* **Top-N & Efficiency Rankings:** Identified top highest-CAC customers per segment (`RANK()` and `ROW_NUMBER()`) and most cost-efficient countries per segment (`DENSE_RANK()`).

## Key Insights & Business Value
* **Dual-Tool Workflow:** Mirrors analytical findings across SQL queries and Python visualizations so results can be audited and reproduced in either environment.
* **Actionable Cost Focus:** Compares high-volume acquisition segments against per-customer acquisition cost and cost tiers to support targeted marketing spend.

## Repository Structure
```text
├── Customer_Acquisition_EDA.ipynb     # Python EDA, cleaning, charts, and executive summary
├── customer_acquisition_analysis.sql  # Business-focused SQL queries (CTEs, CASE, window functions)
└── README.md                          # Project documentation and setup guide
