/*
Q1: find the top 10 companies posting jobs
 and they must have > 3k postings.
*/
--N.B: anything you want to be filtered out and dont want to make for them a column,
--you can mention them in where clause and it would be filtered out. 
-- for example the code below, we mention the job_country in where clause without listing it under select clause.

select 
    cd.name as company_name,
    count (jpf.*) as number_of_jobs

from job_postings_fact as jpf 
left join company_dim as cd 
    on jpf.company_id = cd.company_id
where jpf.job_country = 'United States'
group by cd.name 
having number_of_jobs > 3000
order by number_of_jobs desc
limit 10;