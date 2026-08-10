/*

Question: What are the highest-paying skills for data engineers?
1. Calculate the median salary for each skill required in data engineer positions
2. Focus on remote positions with specified salaries
3. Include skill frequency to identify both salary and demand
4. Why?
    a. Helps identify which skills command the highest compensation while also showing how common those skills are, providing a more complete picture for skill development priorities.
    The median is used instead of the average to reduce the impact of outlier salaries.

*/

SELECT
    sd.skills,
     round (median (jpf.salary_year_avg), 0) AS median_salary,
    count (jpf.*) AS demend_count 
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd 
    ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd 
    ON sjd.skill_id = sd.skill_id
Where
    jpf.job_title_short = 'Data Engineer'
    AND jpf.job_work_from_home = true
GROUP BY
    sd.skills
HAVING
    count (jpf.*) > 100
ORDER BY
    median_salary DESC
LIMIT 25;

/* 
Key insights and Takeaways:

1. Top Paying Skills and Job Demand
2. Top Earner: Rust has the highest pay at $210,000, but there are fewer jobs available for it.
3. Most Popular: Airflow is in very high demand with nearly 10,000 job openings, paying a solid $150,000.
4. Best Balance: Terraform is a great choice because it pays very well ($184,000) and has plenty of job openings (3,248).
5. Cloud & Tools Matter: High salaries for Kubernetes and Terraform show that companies are paying a lot for people who can manage cloud systems.
6. Newer Tech Pays More: Modern tools like Golang and FastAPI generally pay better than older or more common skills like CSS or Node.
7. Specialty Skills: Even with fewer jobs, knowing specific things like GDPR (rules) or Neo4j 
    (special databases) can get you a higher paycheck than general web design.

┌────────────┬───────────────┬──────────────┐
│   skills   │ median_salary │ demend_count │
│  varchar   │    double     │    int64     │
├────────────┼───────────────┼──────────────┤
│ rust       │      210000.0 │          232 │
│ terraform  │      184000.0 │         3248 │
│ golang     │      184000.0 │          912 │
│ spring     │      175500.0 │          364 │
│ neo4j      │      170000.0 │          277 │
│ gdpr       │      169616.0 │          582 │
│ zoom       │      168438.0 │          127 │
│ graphql    │      167500.0 │          445 │
│ mongo      │      162250.0 │          265 │
│ fastapi    │      157500.0 │          204 │
│ bitbucket  │      155000.0 │          478 │
│ django     │      155000.0 │          265 │
│ crystal    │      154224.0 │          129 │
│ c          │      151500.0 │          444 │
│ atlassian  │      151500.0 │          249 │
│ typescript │      151000.0 │          388 │
│ kubernetes │      150500.0 │         4202 │
│ ruby       │      150000.0 │          736 │
│ airflow    │      150000.0 │         9996 │
│ node       │      150000.0 │          179 │
│ css        │      150000.0 │          262 │
│ redis      │      149000.0 │          605 │
│ vmware     │      148798.0 │          136 │
│ ansible    │      148798.0 │          475 │
│ jupyter    │      147500.0 │          400 │
├────────────┴───────────────┴──────────────┤
│ 25 rows                         3 columns │
└───────────────────────────────────────────┘
*/