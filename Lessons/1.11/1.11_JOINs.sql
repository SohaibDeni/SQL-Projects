/* N.B:
The left join repeats all the data in table A,
and anything matches with table B.
but Right join does the opposit, ad sometiems you may get 
the same result. if you want to switch from right to left join
only the thing you have to do is change left to right or opposite
dont change anything else.
about the inner join its acutally the default one. and sometimes
you can just use "join" instead of "inner join"
and finally the last one is full join which basically returns
all the data in both tables. usually its used to check if the 
data is complete.
*/
--joining 2 tables
select
jpf.job_id,
jpf.job_title_short,
jpf.job_location,
cd.company_id,
cd.name as company_name

from job_postings_fact as jpf 
full join company_dim as cd 
    on jpf.company_id = cd.company_id

limit 10;


-- joining 3 tanles 
select
    jpf.job_id,
    jpf.job_title_short,
    sjd.skill_id,
    sd.skills

from job_postings_fact as jpf
left join skills_job_dim as sjd 
    on jpf.job_id = sjd.job_id
left join skills_dim as sd 
    on sjd.skill_id = sd.skill_id
limit 10;



