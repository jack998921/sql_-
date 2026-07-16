WITH skills_demand AS (
    SELECT
         skills_dim.skill_id, 
         skills_dim.skills,
         COUNT(skills_job_dim.job_id) as job_count
    FROM 
        job_postings_fact INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id 
        INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id 
    WHERE 
        job_title_Short='Data Analyst' AND
        job_work_from_home='TRUE' AND
        salary_year_avg IS NOT NULL
    GROUP BY skills_dim.skill_id
    
  
), average_salary AS (
    SELECT 
        skills_job_dim.skill_id,
        ROUND(AVG(salary_year_avg),0) as avg_salary
        
    FROM job_postings_fact 
        INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id 
        INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id 
    WHERE job_title_Short='Data Analyst' AND
        salary_year_avg IS NOT NULL AND
        job_work_from_home='True'
    GROUP BY skills_job_dim.skill_id


)

SELECT
 skills_demand.skill_id,
 skills_demand.skills,
 job_count,
 avg_salary
FROM skills_demand INNER JOIN average_salary ON skills_demand.skill_id=average_salary.skill_id
WHERE job_count>10
ORDER BY  avg_salary DESC, job_count DESC
LIMIT 25