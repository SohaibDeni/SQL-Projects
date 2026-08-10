 /* 
Question: What are the most in-demand skills for data engineers?

• Identify the top 10 in-demand skills for data engineers
• Focus on remote job postings
• Why?
    • Retrieves the top 10 skills with the highest demand in the remote job market,
     providing insights into the most valuable skills for data engineers seeking remote work


select 
sd.skills,
count(jpf.*) as skill_freq,
cd.name as company_name

from job_postings_fact as jpf
inner join company_dim as cd 
    on jpf.company_id = cd.company_id
inner join skills_job_dim as sjd
    on jpf.job_id = sjd.job_id
inner join skills_dim as sd
    on sjd.skill_id = sd.skill_id

where 
    job_title = 'Data Engineer'
group BY  
    sd.skills, company_name
order by skill_freq desc

limit 10;
*/

/*
Question: What are the highest-paying skills for data engineers?
1. Calculate the median salary for each skill required in data engineer positions
2. Focus on remote positions with specified salaries
3. Include skill frequency to identify both salary and demand 

Why?
- Helps identify which skills command the highest compensation 
- while also showing how common those skills are, 
- providing a more complete picture for skill development priorities.
- The median is used instead of the average to reduce the impact of outlier salaries.

*/

select 
sd.skills as skills,
count(jpf.*) as skill_freq,
round (median (jpf.salary_year_avg),2) as median_salary

from job_postings_fact as jpf
inner join company_dim as cd 
    on jpf.company_id = cd.company_id
inner join skills_job_dim as sjdS
    on jpf.job_id = sjd.job_id
inner join skills_dim as sd
    on sjd.skill_id = sd.skill_id

where 
    job_title = 'Data Engineer'
    and (job_work_from_home is true
    and salary_year_avg is not null) 

group BY  
    skills

order by median_salary desc

limit 25;

