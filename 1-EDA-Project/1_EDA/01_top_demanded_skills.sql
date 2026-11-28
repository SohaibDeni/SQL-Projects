/*
Question:
whata are the most in-demand skills for data engineers?
1. indentify the top 1o in-demand skills for data engineers
2. focus on remote job postings
3. why 
    a. retrieves the top 10 skills with the highest demand in the remote job market, providing insights into the most valuable skills for data engineers seeking remote work.
*/

SELECT
    sd.skills,
    count (jpf.*) AS demand_count

FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd 
    on jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd 
    ON sjd.skill_id = sd.skill_id

Where
    jpf.job_title_short = 'Data Engineer'
    AND jpf.job_work_from_home = true
GROUP BY
    sd.skills
ORDER BY
    demand_count DESC
LIMIT 10;

/*
 Results and Keytakeaways:

> SQL and Python remain the foundational skills for data engineers
> Cloud platforms (AWS, Azure) are critical for modern data engineering
> Big data tools like Spark continue to be highly valued
> Data pipeline tools (Airflow, Snowflake, Databricks) show growing demand
> Java and GCP round out the top 10 most requested skills

┌────────────┬──────────────┐
│   skills   │ demend_count │
│  varchar   │    int64     │
├────────────┼──────────────┤
│ sql        │        29221 │
│ python     │        28776 │
│ aws        │        17823 │
│ azure      │        14143 │
│ spark      │        12799 │
│ airflow    │         9996 │
│ snowflake  │         8639 │
│ databricks │         8183 │
│ java       │         7267 │
│ gcp        │         6446 │
├────────────┴──────────────┤
│ 10 rows         2 columns │
└───────────────────────────┘

*/