/* --Question 5
select
    job_id,
    job_title,
    job_location,
    job_work_from_home

from
    job_postings_fact
where 
    (job_title = 'Data Analyst'
    or job_work_from_home is true)
    and job_title != 'Senior'
order by
    salary_year_avg asc
limit 10;
*/


/*
--Question 6
select
    job_title_short as job_title,
    count (job_title_short) as number_of_jobs,
    round (avg (salary_year_avg), 2) as Avg_Salary
from
    job_postings_fact
group by
    job_title_short,
having 
   avg (salary_year_avg) > 100000
order by 
   avg (salary_year_avg) desc
limit 10;

*/

/*
--Question 7

select
    job_title_short, 
    job_location,
    salary_year_avg
from
    job_postings_fact
WHERE 
    job_work_from_home = True 
    AND job_title_short IN ('Data Analyst', 'Business Analyst')
    AND salary_year_avg IS NOT NULL
order by
    salary_year_avg desc
limit 10;
*/

/*
-- Question 8

select 
    job_title, 
    salary_year_avg, 
    round (salary_year_avg/12, 2) as monthly_salary
from job_postings_fact

where salary_year_avg > 150000.
order by monthly_salary desc
limit 10;

*/
/*
--Question 9

select 
    job_title,  
    salary_year_avg,
    case 
        when salary_year_avg > 160000 then 'High_Salary'
        when salary_year_avg  between 100000 and 160000 then 'Standard_Salary'
        else  'Entry_Salary'
END AS salary_category
from job_postings_fact
where 
    salary_year_avg is not null
limit 15;
*/

/*
-- Question 10
select
    count (job_title) as job_count,
    job_location
from job_postings_fact,

group by
    job_location
having
    job_count > 5000
order by
    job_count desc
limit 10;
*/


select
    job_location,
    count (job_title) as job_count,
    ROUND(Avg(salary_year_avg),0) as Avg_yearly_Salary,
    max (salary_year_avg) - min (salary_year_avg) as Salary_Spread,
    case 
        when Avg(salary_year_avg) >= 110000 then 'Premium Market'
        else  'Standard Market'
END AS salary_category
from
    job_postings_fact
where
    (job_title in ('Data Analyst', 'Data Scientist')
    and job_title not like '%Senior%')
    and salary_year_avg is not null

group by
    job_location
having
    job_count >= 100
order by
    Salary_Spread desc
limit 20;


