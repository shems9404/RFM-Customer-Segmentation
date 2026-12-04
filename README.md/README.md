# RFM Customer Segmentation

A customer segmentation project using **RFM analysis** and **SQL Server**, based on the AdventureWorks2022 sample database.

## Project Overview

The goal of this project is to analyze customer purchasing behavior using three key metrics:

- **Recency (R):** How recently a customer made a purchase.
- **Frequency (F):** How often a customer makes a purchase.
- **Monetary (M):** How much a customer has spent.

Customers are scored based on these metrics and grouped into meaningful segments to better understand their purchasing behavior and value.

## Dataset

- Database: AdventureWorks2022
- Total Orders: 31,465
- Customers with Purchase History: 19,119
- Main Tables:
  - `Sales.SalesOrderHeader`
  - `Sales.SalesOrderDetail`

## Analysis Workflow

1. Determine the reference date based on the latest order date.
2. Calculate Recency, Frequency, and Monetary values for each customer.
3. Assign RFM scores.
4. Create combined RFM scores.
5. Classify customers into main segments.
6. Perform additional segmentation for customers in the Others group.
7. Analyze customer distribution and revenue contribution.

## RFM Scoring Method

| Metric | Scoring Method |
|---|---|
| Recency | Quintile-based scoring using `NTILE(5)` |
| Frequency | Rule-based scoring according to the number of orders |
| Monetary | Quintile-based scoring using `NTILE(5)` |

### Customer Segments

- **High Value:** High scores across all three RFM dimensions.
- **Loyal:** Recent customers with high purchase frequency.
- **At Risk:** Less recent customers with high frequency or monetary value.
- **Low Value:** Low scores across all three dimensions.
- **Others:** Customers who do not match the main segment definitions.

The Others group was further divided into:
- Potential High Value
- Dormant Customers
- Low Engagement
- Other Customers

## Key Findings

| Segment | Customers | Customer Share | Revenue Share |
|---|---:|---:|---:|
| High Value | 482 | 2.52% | 61.48% |
| Loyal | 178 | 0.93% | 0.39% |
| At Risk | 3,086 | 16.14% | 21.80% |
| Low Value | 3,151 | 16.48% | 0.12% |
| Others | 12,222 | 63.94% | 16.21% |

The analysis highlights the significant revenue contribution of the High Value segment, despite its relatively small customer share.

## Tools & Technologies

- Microsoft SQL Server
- T-SQL
- Common Table Expressions (CTEs)
- Window Functions
- Aggregate Functions
- `CASE` Expressions
- Date Functions

## Repository Structure

```text
RFM-Customer-Segmentation/
├── SQL/
│   └── RFM_Analysis.sql
├── Documentation/
│   └── RFM-Customer-Analysis-Report.pdf
└── README.md
```

## How to Run

1. Restore or connect to the AdventureWorks2022 database.
2. Open `SQL/RFM_Analysis.sql` in SQL Server Management Studio (SSMS).
3. Execute the script.
4. Review the final customer segmentation and performance metrics.

## Project Report

The detailed project report is available in the `Documentation` folder (Persian).

