# 📊 Customer 360 & RFM Analysis for E-commerce

## 1. Business Context
An e-commerce company wants to better understand customer behavior and identify high-value, potential, and churn-risk customers to improve customer retention and revenue growth.

## 2. Project Objective
- Build a unified Customer 360 view from customer and transaction data.
- Segment customers using the RFM (Recency, Frequency, Monetary) model.
- Provide actionable insights to support marketing and retention strategies.

## 3. Dataset
- Customer transactions: ~1,048,000 records  
  (transaction date, customer ID, GMV)
- Customer profiles: ~940,000 customers  
  (registration info, location, status)
- Time range: 06/2022 – 08/2022

## 4. Methodology
- Cleaned and joined customer and transaction data using SQL.
- Calculated Recency, Frequency, and Monetary metrics for each customer.
- Assigned RFM scores using quartile-based ranking.
- Segmented customers into VIP, Loyal, Potential, and Churn groups.
- Analyzed customer distribution and revenue contribution by segment.
- Derived business insights to support retention and marketing decisions.

## 5. Key Insights
- VIP and Potential customers account for ~60% of the customer base and contribute the majority of total revenue.
- VIP customers show the highest purchase frequency and spending, making them the top priority for retention.
- Churn customers represent a significant portion, indicating opportunities for win-back campaigns.

## 6. Business Recommendations
- Retain VIP customers through loyalty programs and personalized offers.
- Nurture Potential customers with targeted promotions to convert them into VIPs.
- Run selective win-back campaigns for Churn customers to reduce customer loss.

## 7. Tech Stack
- SQL (PostgreSQL)
- Excel

## 8. Repository Structure
```
customer-360-rfm-analysis/
│
├── README.md
├── sql/
│ ├── rfm_calculation.sql
│ └── customer_segmentation.sql
├── data/
│ └── schema_description.md
└── report/
└── customer_360_summary.pdf
```