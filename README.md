# Kartify — Cart Abandonment & Pattern Analysis

## Project overview
Kartify is an end-to-end e-commerce / retail product analytics portfolio project. It investigates where checkout journeys lose customers, how behaviour varies across devices, products, customers and time, and what payment and recovery patterns may indicate opportunities for improving conversion.

**Important:** All records are synthetic. The data and findings are for analytical practice only and are not representative of any actual retailer or Indian e-commerce market benchmarks.

## Business problem
Customers may add products to carts and initiate checkout but fail to complete purchases. The project examines checkout activity and potential friction across the customer journey, then translates observed patterns into prioritised, testable product recommendations.

## Objectives
- Understand activity and drop-off across checkout stages.
- Compare checkout behaviour across devices and time periods.
- Explore cart value, product category and customer-segment patterns.
- Analyse payment methods, statuses, failures and retries.
- Examine cart abandonment and recovery using explicit observation windows.
- Communicate findings and limitations through SQL, Python and Power BI.

## Tools
- **SQL:** MySQL 8.0
- **Python:** Jupyter Notebook, Pandas, NumPy, Matplotlib and Seaborn
- **BI:** Microsoft Power BI
- **Data:** Eight related synthetic CSV tables

## Dataset
The supplied data contains eight tables:

| Table | Grain | Rows in current uploaded files |
|---|---|---:|
| Dim_Customers | One row per customer | 75,000 |
| Dim_Products | One row per product | 800 |
| Dim_Sessions | One row per session | 209,734 |
| Dim_Date | One row per calendar date | 373 |
| Fact_Cart_Items | One row per cart product line | 487,609 |
| Fact_Checkout_Events | One row per event delivery | 839,177 |
| Fact_Payment_Attempts | One row per payment attempt | 52,344 |
| Fact_Orders | One row per order record | 48,189 |

See `Kartify_Data_Dictionary.xlsx` for column definitions, observed types, table grain, keys and relationship notes.

## Repository contents
```text
kartify-cart-abandonment-analysis/
├── README.md
├── data/
│   ├── raw/
│   └── clean/
├── python/
│   ├── Kartify_Phase_1_Data_Loading_Inspection_Cleaning.ipynb
│   └── Kartify_Phase_3_EDA_Statistical_Analysis.ipynb
├── sql/
│   └── SQL - Cart Abandonment and Pattern Analysis.sql
├── power_bi/
│   └── Cart Abandonment and Pattern Analysis Dashboard.pbix
├── documentation/
│   ├── Kartify_Data_Dictionary.xlsx
│   ├── Kartify_Quality_Checks_Report.docx
│   └── Kartify_Business_Recommendations.docx
└── screenshots/
    ├── executive_overview.png
    ├── checkout_funnel_analysis.png
    ├── customer_product_behaviour.png
    └── payment_recovery_analysis.png
```
Adjust filenames in the repository tree to match the final files you commit. Do not include both raw and cleaned copies under ambiguous filenames; label each clearly.

## Analysis workflow
1. **Data loading, inspection and cleaning (Python):** profile the eight tables, review data types and missing values, standardise fields, derive analytical fields and validate business rules.
2. **Business analysis (SQL):** answer business questions covering checkout activity, device usage, payment behaviour, product/cart activity, time patterns, order outcomes and customer segments.
3. **Exploratory data analysis (Python):** inspect distributions, engineer session/cart features, explore relationships and identify outliers without automatically deleting legitimate observations.
4. **Power BI reporting:** four report pages:
   - Executive Overview
   - Checkout Funnel Analysis
   - Customer & Product Behaviour
   - Payment & Recovery Analysis
5. **Documentation and recommendations:** provide a data dictionary, quality-check report and evidence-based recommendations.

## Metric definitions
- **Cart abandonment:** a cart is created but checkout is never initiated.
- **Checkout abandonment:** a checkout-initiated session has no completed order within 24 hours. Exclude sessions that have not completed the full observation window.
- **Cart recovery:** an initially abandoned cart results in a completed purchase within seven days, using the original cart/customer linkage where available. Exclude immature carts.
- **Payment failure rate:** failed payment attempts divided by eligible payment attempts. Pending attempts are excluded; COD pending/accepted is not an online gateway failure.
- **Fact-table grain:** aggregate cart lines, event deliveries, payment attempts and orders at their natural grain before joining to avoid row multiplication.

## Current findings and interpretation
The submitted SQL script reports mobile as the largest session and checkout cohort, UPI as the most frequently used payment method, debit-card failures as a method-level area to inspect, evening checkout activity peaking around 9 PM, and Fashion/Electronics as large contributors to active cart value. The Python EDA notebook reports a Spearman correlation of 0.70 between cart value and cart item count.

These are exploratory findings from the submitted analysis, not causal conclusions. The latest uploaded cleaned files differ in row counts from earlier project documentation and contain unresolved session-key coverage, event chronology and payment/order reconciliation issues. Therefore, these findings should be re-run and confirmed on one reconciled dataset before being presented as final business outcomes.

## Data quality status
The current quality report records:
- Unique, non-null primary keys across all eight uploaded files.
- Zero unmatched product references from cart items and zero unmatched identified customer references from sessions.
- Orphan session references in checkout events, payment attempts and orders.
- Event timestamps later than linked session-end timestamps for a subset of matched events.
- Payment-to-order amount mismatches requiring row-level investigation.
- Zero mismatches in cart-line and order-value arithmetic under the documented formulas.

See `Kartify_Quality_Checks_Report.docx` for exact counts and remediation steps. Do not describe the dataset as fully validated until the open issues are resolved or explicitly justified.

## Limitations
- The dataset is synthetic and does not represent real customers, retailer performance or market benchmarks.
- Observed relationships are associations, not proof of causation.
- The potential-bot field is a heuristic and should not be interpreted as definitive bot detection.
- Checkout abandonment and recovery require 24-hour and seven-day maturity windows respectively.
- Local time analysis depends on correctly deriving IST timestamps from original UTC timestamps.
- Results may change after reconciling the latest uploaded CSV files and rerunning SQL, Python and Power BI.

## Final deliverables
- SQL analysis scripts
- Python notebooks
- Power BI report
- README
- Data dictionary
- Data quality checks
- Business recommendations

## Author's note
This project demonstrates an analytical workflow across data preparation, SQL querying, exploratory analysis, BI reporting and business interpretation. The goal is not merely to display metrics, but to explain their definitions, validate their reliability and translate supported patterns into testable recommendations.
