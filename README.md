# 🚴‍♂️ Bike Store Sales & Inventory Performance Analysis (2017)

![Power BI](https://img.shields.io/badge/Power_BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![SQL Server](https://img.shields.io/badge/SQL_Server-CC292B?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)
![DAX](https://img.shields.io/badge/DAX-00758F?style=for-the-badge&logo=data&logoColor=white)
![Business Intelligence](https://img.shields.io/badge/Business_Intelligence-003366?style=for-the-badge)

---

## 📌 Executive Summary

This project delivers an end-to-end data analysis solution for a retail bike store chain operating across multiple branches. Rather than merely creating visual charts, the primary objective was to apply a **business-driven analytical mindset**—bridging transactional sales data with warehouse inventory constraints to expose critical revenue bottlenecks, dead stock risks, and growth opportunities.



---

## 🔍 Core Business Insights & Diagnostics

### 🚨 1. Company-Wide Diagnostics
* **High Customer Dependency Risk:** Over **90% of revenue is driven by New Customers**, with minimal repeat purchases. *Strategic Risk:* Sales will immediately drop if paid marketing acquisition pauses.
* **The Dead Stock Crisis:** The core issue is **not a stock shortage**, but severe **liquidity lockup** caused by stagnant inventory (73%–95% stagnation rate across specific categories like *Cruisers Bicycles* and *Comfort Bicycles*).
* **Staff Efficiency:** Sales contributions are evenly distributed across staff members in all branches, ruling out human resources as a performance bottleneck.

---

### 🏆 2. Baldwin Bikes Analysis (Leading Branch)
* **Revenue Engine:** Generated **$2.48M** in sales, led heavily by the **Mountain Bikes ($749K)** and **Road Bikes ($724K)** categories.
* **Brand Dominance:** Performance is heavily anchored by the overwhelming demand for the **Trek** brand.
* **Volume vs. Value Mismatch:** The branch moved **569 units of Cruisers** to generate only **$272K**, compared to **232 units of Road bikes** generating **$724K**. This highlights significant warehouse space wasted on low-margin categories.
* **Deep Stock Epicenter:** Holds a massive accumulation of **238 stagnant Cruiser products** due to continuous over-purchasing of the *Electra* brand despite weak demand.

---

### ⚠️ 3. Santa Cruz Analysis (Low Average Order Value - AOV)
* **The Issue:** Suffers from a noticeably lower Average Order Value (**~$4.3K**).
* **Direct Cause:** Customer demand heavily favors entry-level **Children Bicycles (Electra brand)**, which carry low price points.
* **The Opportunity:** The **SURLY brand (Mountain category)** holds the branch's highest proportion of **Loyal Customers** alongside substantial warehouse stock. Targeted marketing for SURLY can directly increase AOV and customer retention.

---

## 💡 Actionable Strategic Recommendations

1. **Inventory Control & Purchasing Freeze:** Immediately issue a Freeze on Purchase Orders (POs) for stagnant categories (*Cruisers* & *Comfort*) to unlock tied-up cash flow.
2. **Clearance Sales & Cross-Category Bundling:** Launch promotional discounts to clear *Deep Stock* in Cruisers, and bundle high-demand models (*Trek*) with slow-moving inventory or accessories.
3. **Targeted Marketing (Santa Cruz):** Scale ad campaigns specifically around the *SURLY* brand to leverage warehouse reserves and elevate the branch's AOV.
4. **Retention & Loyalty Strategy:** Implement post-purchase feedback calls (30–60 days post-sale) and establish a point-based *Loyalty Program* to mitigate reliance on cold ad campaigns.

---

## 🛠️ Technical Implementation

### Data Pipeline & Modeling
* **Data Cleansing & Transformation:** Executed in **SQL Server** / **Power Query** to ensure data integrity and remove structural anomalies.
* **Data Modeling:** Modeled using a clean **Star Schema** with clear primary/foreign key relationships between Fact and Dimension tables.

