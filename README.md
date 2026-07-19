# Introduction
📊 Dive into the data job market! Focusing on Data Analyst roles, this project explores 💰 top-paying jobs, 🔥 in-demand skills, and 📈 where high demand meets high salary in the world of data analytics.

🔍 SQL queries? Check them out here: [project_sql folder](./project_sql/)

# Background
Driven by a quest to navigate the data analyst job market more effectively, this project was born from a desire to pinpoint top-paid and in-demand skills, streamlining the process of finding optimal jobs for others.

The data comes from a SQL-based job postings dataset covering job titles, salaries, locations, and required skills. Through a series of SQL queries, I set out to answer the following questions:

1. What are the top-paying Data Analyst jobs?
2. What skills are required for these top-paying jobs?
3. What skills are most in demand for Data Analysts?
4. Which skills are associated with higher salaries?
5. What are the most optimal skills to learn (high demand **and** high salary)?

# Tools I Used
For my deep dive into the Data Analyst job market, I harnessed the power of several key tools:

- **SQL**: The backbone of my analysis, allowing me to query the database and unearth critical insights.
- **PostgreSQL**: The chosen database management system, ideal for handling job posting data.
- **Visual Studio Code**: My go-to for database management and executing SQL queries.
- **Git & GitHub**: Essential for version control and sharing my SQL scripts and analysis, ensuring collaboration and project tracking.

# The Analysis
Each query for this project aimed at investigating specific aspects of the data analyst job market. Here's how I approached each question.

### 1. Top Paying Data Analyst Jobs
To identify the highest-paying roles, I filtered Data Analyst positions by average yearly salary and location, focusing on remote jobs (`job_location = 'Anywhere'`).

```sql
SELECT
    job_id,
    job_title,
    job_location,
    job_schedule_type,
    salary_year_avg,
    job_posted_date,
    name as company_name
FROM
    job_postings_fact
    LEFT JOIN company_dim ON job_postings_fact.company_id = company_dim.company_id
WHERE
    job_title_short = 'Data Analyst' AND
    job_location = 'Anywhere' AND
    salary_year_avg IS NOT NULL
ORDER BY
    salary_year_avg DESC
LIMIT 10;
```

This query surfaces the top 10 highest-paying remote Data Analyst roles, along with the company offering each position, giving a clear picture of where compensation is highest in this segment of the market.

### 2. Skills for Top Paying Jobs
Building on the previous result set, I joined the top 10 highest-paying jobs against their required skills to see what qualifications those employers were asking for.

```sql
WITH top_paying_jobs AS (
    SELECT
        job_id,
        job_title,
        salary_year_avg,
        name as company_name
    FROM
        job_postings_fact
        LEFT JOIN company_dim ON job_postings_fact.company_id = company_dim.company_id
    WHERE
        job_title_short = 'Data Analyst' AND
        job_location = 'Anywhere' AND
        salary_year_avg IS NOT NULL
    ORDER BY
        salary_year_avg DESC
    LIMIT 10
)

SELECT
    top_paying_jobs.*,
    skills
FROM
    top_paying_jobs
    INNER JOIN skills_job_dim ON top_paying_jobs.job_id = skills_job_dim.job_id
    INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
ORDER BY
    salary_year_avg DESC;
```

Using a CTE here kept the logic readable: first isolate the top 10 highest-paying jobs, then join that smaller result set out to the skills tables rather than filtering the entire dataset twice.

### 3. In-Demand Skills for Data Analysts
This query aggregates skill mentions across all Data Analyst postings to find which skills appear most frequently — a proxy for market demand.

```sql
SELECT
    skills,
    COUNT(skills_job_dim.job_id) as job_count
FROM
    job_postings_fact
    INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
    INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_title_short = 'Data Analyst'
GROUP BY
    skills
ORDER BY
    job_count DESC
LIMIT 5;
```

### 4. Skills Based on Salary
Next, I looked at which skills, on average, are tied to the highest-paying remote Data Analyst roles.

```sql
SELECT
    ROUND(AVG(salary_year_avg), 0) as avg_salary,
    skills
FROM
    job_postings_fact
    INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
    INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_title_short = 'Data Analyst' AND
    salary_year_avg IS NOT NULL AND
    job_work_from_home = 'True'
GROUP BY
    skills
ORDER BY
    avg_salary DESC
LIMIT 25;
```

### 5. Most Optimal Skills to Learn
Combining demand and salary data, this final query pinpoints skills that are both frequently requested **and** well-compensated — the sweet spot for prioritizing what to learn next. I used two CTEs (one for demand count, one for average salary) and joined them together, filtering for skills that appear in more than 10 postings.

```sql
WITH skills_demand AS (
    SELECT
        skills_dim.skill_id,
        skills_dim.skills,
        COUNT(skills_job_dim.job_id) as job_count
    FROM
        job_postings_fact
        INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
        INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
    WHERE
        job_title_short = 'Data Analyst' AND
        job_work_from_home = 'True' AND
        salary_year_avg IS NOT NULL
    GROUP BY
        skills_dim.skill_id
), average_salary AS (
    SELECT
        skills_job_dim.skill_id,
        ROUND(AVG(salary_year_avg), 0) as avg_salary
    FROM
        job_postings_fact
        INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
        INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
    WHERE
        job_title_short = 'Data Analyst' AND
        salary_year_avg IS NOT NULL AND
        job_work_from_home = 'True'
    GROUP BY
        skills_job_dim.skill_id
)

SELECT
    skills_demand.skill_id,
    skills_demand.skills,
    job_count,
    avg_salary
FROM
    skills_demand
    INNER JOIN average_salary ON skills_demand.skill_id = average_salary.skill_id
WHERE
    job_count > 10
ORDER BY
    avg_salary DESC,
    job_count DESC
LIMIT 25;
```

# What I Learned
Throughout this project, I sharpened several core SQL skills:

- 🧩 **Complex Query Construction**: Learned how to build multi-step queries using **CTEs (Common Table Expressions)** to break down complex problems into readable, logical stages rather than writing one dense, hard-to-follow statement.
- 🔗 **Table Joins**: Got hands-on practice with `LEFT JOIN` and `INNER JOIN` to combine data across the job postings, company, and skills tables, and understood when each join type is appropriate.
- 📊 **Data Aggregation**: Became comfortable with `GROUP BY`, `COUNT()`, and `AVG()` to summarize data and turn raw rows into meaningful metrics.
- 🎯 **Strategic Filtering**: Used `WHERE` clauses (and `HAVING`-style filtering on aggregated CTE results) to zero in on the specific segment of the job market that mattered most — remote, salaried Data Analyst roles.
- 🧠 **Analytical Thinking**: Translated a real-world question ("what should I learn next?") into a structured, multi-part SQL investigation, then interpreted the output as a decision-making tool rather than just a data dump.

# Conclusions

### Insights
From the analysis, several general takeaways emerged:

1. **Top-Paying Data Analyst Jobs**: Remote Data Analyst roles span a wide salary range, showing that high compensation is achievable in flexible, location-independent positions.
2. **Skills for Top-Paying Jobs**: The highest-paying roles tend to demand a more specialized or advanced skill set, distinguishing them from typical postings.
3. **Most In-Demand Skills**: Certain core skills dominate the volume of postings, making them the most reliable ones to prioritize for employability.
4. **Skills with Higher Salaries**: Specialized, often more technical skills tend to command higher average salaries compared to more common, foundational tools.
5. **Optimal Skills for Job Market Value**: The skills that combine both high demand and high average salary represent the most strategic areas to focus learning efforts on for maximizing career opportunity.

### Closing Thoughts
This project strengthened my SQL skills and gave me practical, actionable insight into the Data Analyst job market. The findings from the analysis serve as a guide for prioritizing skill development and job search efforts. Aspiring data analysts can better position themselves in a competitive job market by focusing on high-demand, high-salary skills. This exploration highlights the importance of continuous learning and adaptation to emerging trends in the field of data analytics.
