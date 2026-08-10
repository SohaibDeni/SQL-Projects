select
    job_id,
    job_title_short,
    salary_year_avg,
    company_id

from 
    job_postings_fact

LIMIT 10;

select *
from information_schema.key_column_usage
where table_catalog = 'data_jobs';




---