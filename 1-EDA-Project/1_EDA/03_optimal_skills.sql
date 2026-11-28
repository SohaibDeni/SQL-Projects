/*
Question: 
What are the most optimal skills for data engineers—balancing both demand and salary?
1. Create a ranking column that combines demand count and median salary to identify the most valuable skills.
2. Focus only on remote Data Engineer positions with specified annual salaries.
3. Why?
    a. This approach highlights skills that balance market demand and financial reward. It weights core skills appropriately, 
    rather than letting rare, outlier skills distort the results.
*/

SELECT
    sd.skills,
    round (median (jpf.salary_year_avg), 0) AS median_salary,
    count (jpf.*) as demend_count,
    round (ln(count(jpf.*)),1) AS ln_demand_count,
    round (median (jpf.salary_year_avg) * ln(count(jpf.*))/1000000, 2) AS optimal_score
FROM job_postings_fact as jpf
INNER JOIN skills_job_dim AS sjd 
    ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd 
    ON sjd.skill_id = sd.skill_id
WHERE
    jpf.job_title_short = 'Data Engineer'
    AND jpf.job_work_from_home = true
    AND jpf.salary_year_avg
GROUP BY
    sd.skills
HAVING
    count (jpf.*) > 100
ORDER BY
    optimal_score DESC
LIMIT 25;

/*
Key Insights and Takeaways:
1. Top Financial Value: Terraform is the highest-paying skill at $184,000, indicating that Infrastructure as Code (IaC) is the most lucrative niche.
2. Market Essentials: Python and SQL are non-negotiable foundations with the highest demand (1,100+ postings each).
3. The "Optimal" Sweet Spot: Python, AWS, and SQL provide the best balance of high volume and high pay, making them the safest bets for career growth.
4. Orchestration Premium: Specialized tools like Airflow ($150k) and Kubernetes ($150.5k) command a $15k–$20k premium over standard data processing.
5. Real-Time Data Value: Streaming and big data tools like Kafka ($145k) and Spark ($140k) pay more than traditional cloud warehousing (Snowflake/Redshift).
6. Cloud Dominance: AWS remains the leader in both demand (783) and salary ($137k) compared to Azure and GCP.
7. Efficiency Wins: Git and Docker appear as "optimal" supporting skills, showing that software engineering best practices are expected in high-paying remote roles.
7. Evolution of the Role: The data suggests that a top-tier Data Engineer is now a hybrid of a Developer (Python), Cloud Architect (AWS), and DevOps Engineer (Terraform).

┌────────────┬───────────────┬──────────────┬─────────────────┬───────────────┐
│   skills   │ median_salary │ demend_count │ ln_demand_count │ optimal_score │
│  varchar   │    double     │    int64     │     double      │    double     │
├────────────┼───────────────┼──────────────┼─────────────────┼───────────────┤
│ terraform  │      184000.0 │          193 │             5.3 │          0.97 │
│ python     │      135000.0 │         1133 │             7.0 │          0.95 │
│ aws        │      137320.0 │          783 │             6.7 │          0.91 │
│ sql        │      130000.0 │         1128 │             7.0 │          0.91 │
│ airflow    │      150000.0 │          386 │             6.0 │          0.89 │
│ spark      │      140000.0 │          503 │             6.2 │          0.87 │
│ kafka      │      145000.0 │          292 │             5.7 │          0.82 │
│ snowflake  │      135500.0 │          438 │             6.1 │          0.82 │
│ azure      │      128000.0 │          475 │             6.2 │          0.79 │
│ java       │      135000.0 │          303 │             5.7 │          0.77 │
│ scala      │      137290.0 │          247 │             5.5 │          0.76 │
│ git        │      140000.0 │          208 │             5.3 │          0.75 │
│ kubernetes │      150500.0 │          147 │             5.0 │          0.75 │
│ databricks │      132750.0 │          266 │             5.6 │          0.74 │
│ redshift   │      130000.0 │          274 │             5.6 │          0.73 │
│ gcp        │      136000.0 │          196 │             5.3 │          0.72 │
│ nosql      │      134415.0 │          193 │             5.3 │          0.71 │
│ hadoop     │      135000.0 │          198 │             5.3 │          0.71 │
│ pyspark    │      140000.0 │          152 │             5.0 │           0.7 │
│ mongodb    │      135750.0 │          136 │             4.9 │          0.67 │
│ docker     │      135000.0 │          144 │             5.0 │          0.67 │
│ r          │      134775.0 │          133 │             4.9 │          0.66 │
│ go         │      140000.0 │          113 │             4.7 │          0.66 │
│ github     │      135000.0 │          127 │             4.8 │          0.65 │
│ bigquery   │      135000.0 │          123 │             4.8 │          0.65 │
├────────────┴───────────────┴──────────────┴─────────────────┴───────────────┤
│ 25 rows                                                           5 columns │
└─────────────────────────────────────────────────────────────────────────────┘

*/
