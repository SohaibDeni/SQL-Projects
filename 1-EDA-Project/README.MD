# 📊 SQL Data Deep Dive: Job Market Insights

![EDA Project Overview](Images/Image_1.jpg)

An analytical SQL project exploring the Data Engineering career landscape using real-world datasets. This repository showcases my proficiency in **writing high-efficiency SQL, architecting complex queries, and translating raw data into strategic career insights**.

---

## 📈 Summary for Recruiters

- ✅ **Core Objectives:** Developed **three high-impact queries** targeting demand, compensation, and career ROI.
- ✅ **Schema Design:** Implemented **multi-way joins** across relational tables to map out the job ecosystem.
- ✅ **Logic & Math:** Utilized **aggregations and log-normalization** to rank skills by market value.
- ✅ **Key Takeaway:** Identified the critical dominance of SQL/Python and the high-value emergence of DevOps tools in data roles.

**Quick Code Access:**

1. [`01_top_demanded_skills.sql`](1_EDA/01_top_demanded_skills.sql) – Tracking skill frequency through table joins. 
2. [`02_top_paying_skills.sql`](1_EDA/02_top_paying_skills.sql) – Statistical salary distribution per skill.
3. [`03_optimal_skills.sql`](1_EDA/02_top_paying_skills.sql) – A custom "Value Score" combining volume and pay.

---

## 🔍 Context & Data Architecture

To navigate the job market effectively, I focused on three central pillars:

- 🎯 **Market Volume:** *Which skills are non-negotiable requirements?*
- 💰 **Economic Value:** *Which technologies drive the highest salary growth?*
- ⚖️ **Strategic Learning:** *What is the "sweet spot" between high demand and high pay?*

The analysis is performed on a **Star Schema** database structured as follows:

![Data Warehouse Schema](Images/Image_2.jpg)

- **The Fact Layer (`job_postings_fact`):** The core record of roles, locations, and salary data.
- **The Context (`company_dim`, `skills_dim`):** Descriptive tables providing depth to companies and tech stacks.
- **The Connection (`skills_job_dim`):** A bridge table managing the many-to-many relationship between postings and tools.

---

## 🛠 Tools & Tech

- 🐤 **Engine:** DuckDB (Optimized for fast, local analytical processing).
- 🧮 **Syntax:** ANSI SQL (Standardized for portability across platforms).
- 📊 **Architecture:** Dimensional modeling (Fact + Dimension + Bridge).
- 🛠 **Environment:** VS Code (Editor) and CLI Terminal (Execution).
- 📦 **Workflow:** Git for version-controlled script management.

```text
1_EDA/
├── 01_top_demanded_skills.sql    # Demand analysis query
├── 02_top_paying_skills.sql      # Salary analysis query
├── 03_optimal_skills.sql         # Combined demand/salary optimization
└── README.md                     # You are here
```
---


## 🏗 Analysis Breakdown

### The Analytical Workflow

1. **[Volume Analysis](./01_top_demanded_skills.sql)** – Highlights the 10 most frequent skills for remote engineers.
2. **[Salary Benchmarking](./02_top_paying_skills.sql)** – Extracts median pay for the top 25 specialized skills.
3. **[ROI Calculation](./03_optimal_skills.sql)** – Uses the natural log of demand paired with median pay to calculate a "Market Value" score.

### Primary Findings

- 🧠 **The Foundation:** SQL and Python are the industry standard, appearing in nearly 30,000 postings.
- ☁️ **Cloud Dominance:** AWS and Azure proficiency is essential for top-tier remote roles.
- 🧱 **Premium Tools:** DevOps skills like Kubernetes and Terraform command significant salary premiums.
- 🔥 **Big Data:** Spark remains a high-demand powerhouse with strong financial returns.

---

## 💻 Technical Proficiencies

### SQL Engineering

- **Relational Logic**: Advanced `INNER JOIN` operations across the star schema.
- **Data Statistics**: Application of `COUNT()`, `MEDIAN()`, and `ROUND()` for clean metrics.
- **Advanced Filtering**: Precision logic using `WHERE` and `HAVING` to handle large result sets.
- **Logic Branching**: Utilizing `LIMIT` and `ORDER BY` for targeted "Top-N" reporting.

### Advanced Analytics

- **Normalization**: Using `LN()` (Natural Log) to balance skewed demand data against salary figures.
- **Clean Data Principles**: Handling `NULL` values and incomplete records to ensure statistical accuracy.
- **Segmentation**: Effective use of `GROUP BY` to categorize insights by tech-type and role.


