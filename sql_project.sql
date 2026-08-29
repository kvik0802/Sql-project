create database employee_management;
use employee_management;

-- Table 1: Job Department
CREATE TABLE JobDepartment (
Job_ID INT PRIMARY KEY,
jobdept VARCHAR(50),
name VARCHAR(100),
description TEXT,
salaryrange VARCHAR(50)
);

-- Table 2: Salary/Bonus
CREATE TABLE SalaryBonus (
salary_ID INT PRIMARY KEY,
Job_ID INT,
amount DECIMAL(10,2),
annual DECIMAL(10,2),
bonus DECIMAL(10,2),
CONSTRAINT fk_salary_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(Job_ID)
ON DELETE CASCADE ON UPDATE CASCADE
);

-- Table 3: Employee
CREATE TABLE Employee (
emp_ID INT PRIMARY KEY,
firstname VARCHAR(50),
lastname VARCHAR(50),
gender VARCHAR(10),
age INT,
contact_add VARCHAR(100),
emp_email VARCHAR(100) UNIQUE,
emp_pass VARCHAR(50),
Job_ID INT,
CONSTRAINT fk_employee_job FOREIGN KEY (Job_ID)
REFERENCES JobDepartment(Job_ID)
ON DELETE SET NULL
ON UPDATE CASCADE
);

-- Table 4: Qualification
CREATE TABLE Qualification (
QualID INT PRIMARY KEY,
Emp_ID INT,
Position VARCHAR(50),
Requirements VARCHAR(255),
Date_In DATE,
CONSTRAINT fk_qualification_emp FOREIGN KEY (Emp_ID)
REFERENCES Employee(emp_ID)
ON DELETE CASCADE
ON UPDATE CASCADE
);

-- Table 5: Leaves
CREATE TABLE Leaves (
leave_ID INT PRIMARY KEY,
emp_ID INT,
date DATE,
reason TEXT,
CONSTRAINT fk_leave_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
ON DELETE CASCADE ON UPDATE CASCADE
);

-- Table 6: Payroll
CREATE TABLE Payroll (
payroll_ID INT PRIMARY KEY,
emp_ID INT,
job_ID INT,
salary_ID INT,
leave_ID INT,
date DATE,
report TEXT,
total_amount DECIMAL(10,2),
CONSTRAINT fk_payroll_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT fk_payroll_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(job_ID)
ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT fk_payroll_salary FOREIGN KEY (salary_ID) REFERENCES
SalaryBonus(salary_ID)
ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT fk_payroll_leave FOREIGN KEY (leave_ID) REFERENCES Leaves(leave_ID)
ON DELETE SET NULL ON UPDATE CASCADE
);
select * from employee;
select * from jobdepartment;
select * from payroll;
select * from leaves;
select * from qualification;
select * from salarybonus;
##Analysis Questions##

##1. EMPLOYEE INSIGHTS##
#● How many unique employees are currently in the system?
select count(distinct Emp_ID) as unique_employee
from employee;

#● Which departments have the highest number of employees?
SELECT jd.jobdept,COUNT(e.emp_ID) AS employee_count
FROM employee e JOIN jobdepartment jd
ON e.Job_ID = jd.job_ID
GROUP BY jd.jobdept
ORDER BY employee_count DESC;
#● What is the average salary per department?
SELECT jd.jobdept,AVG(sb.Annual) AS average_salary
FROM salarybonus sb JOIN jobdepartment jd
ON sb.Job_ID = jd.job_ID
GROUP BY jd.jobdept
ORDER BY average_salary DESC;
#● Who are the top 5 highest-paid employees?
SELECT e.emp_ID,e.FirstName,e.LastName,jd.jobdept,sb.Annual AS annual_salary
FROM employee e JOIN salarybonus sb
ON e.Job_ID = sb.Job_ID JOIN jobdepartment jd
ON e.Job_ID = jd.job_ID
ORDER BY sb.Annual DESC
LIMIT 5;
#4. What is the total salary expenditure across the company?
SELECT SUM(Annual) AS total_salary_expenditure
FROM salarybonus;

###2. JOB ROLE AND DEPARTMENT ANALYSIS####

# How many different job roles exist in each department?
SELECT jobdept,COUNT(DISTINCT name) AS number_of_job_roles
FROM jobdepartment
GROUP BY jobdept
ORDER BY number_of_job_roles DESC;
#What is the average salary range per department?
SELECT jobdept,
       AVG(
           (
               CAST(REPLACE(SUBSTRING_INDEX(salaryrange, '-', 1), '$', '') AS DECIMAL(12,2))
               +
               CAST(REPLACE(SUBSTRING_INDEX(salaryrange, '-', -1), '$', '') AS DECIMAL(12,2))
           ) / 2
       ) AS average_salary_range
FROM jobdepartment
GROUP BY jobdept
ORDER BY average_salary_range DESC;
# Which job roles offer the highest salary?
SELECT name AS job_role,jobdept,salaryrange
FROM jobdepartment
ORDER BY CAST(
    REPLACE(
        SUBSTRING_INDEX(salaryrange, '-', -1),
        '$',
        ''
    ) AS DECIMAL(12,2)
) DESC
LIMIT 5;
#Which departments have the highest total salary allocation?
SELECT jd.jobdept,SUM(sb.Annual) AS total_salary_allocation
FROM salarybonus sb JOIN jobdepartment jd
ON sb.Job_ID = jd.job_ID
GROUP BY jd.jobdept
ORDER BY total_salary_allocation DESC;
####3.QUALIFICATION AND SKILLS ANALYSIS###

##How many employees have at least one qualification listed?
SELECT COUNT(DISTINCT Emp_ID) AS employees_with_qualification
FROM qualification;
#Which positions require the most qualifications?
SELECT Position,COUNT(*) AS qualification_count
FROM qualification
GROUP BY Position
ORDER BY qualification_count DESC;
#Which employees have the highest number of qualifications?
SELECT q.emp_ID,e.FirstName,e.LastName,COUNT(q.QualID) AS qualification_count
FROM qualification q JOIN employee e
ON q.Emp_ID = e.Emp_ID
GROUP BY q.Emp_ID, e.FirstName, e.LastName
ORDER BY qualification_count DESC;
##4. LEAVE AND ABSENCE PATTERNS###
#Which year had the most employees taking leaves?
SELECT YEAR(Date) AS leave_year,COUNT(DISTINCT Emp_ID) AS employees_on_leave
FROM leaves
GROUP BY YEAR(Date)
ORDER BY employees_on_leave DESC;
#What is the average number of leave days taken by its employees per department?
SELECT jd.jobdept,COUNT(l.Leave_ID) / COUNT(DISTINCT e.Emp_ID) AS avg_leave_days_per_employee
FROM employee e
JOIN leaves l ON e.Emp_ID = l.Emp_ID
JOIN jobdepartment jd ON e.Job_ID = jd.job_ID
GROUP BY jd.jobdept
ORDER BY avg_leave_days_per_employee DESC;
#Which employees have taken the most leaves?
SELECT e.Emp_ID,e.FirstName,e.LastName,COUNT(l.Leave_ID) AS total_leaves
FROM employee e
JOIN leaves l ON e.Emp_ID = l.Emp_ID
GROUP BY e.Emp_ID, e.FirstName, e.LastName
ORDER BY total_leaves DESC;
#What is the total number of leave days taken company-wide?
SELECT COUNT(Leave_ID) AS total_leave_days
FROM leaves;
#How do leave days correlate with payroll amounts?
SELECT e.Emp_ID,e.FirstNamee.LastName,COUNT(DISTINCT l.Leave_ID) AS leave_days,
SUM(p.Total_Amount) AS total_payroll
FROM employee e
LEFT JOIN leaves l ON e.Emp_ID = l.Emp_ID
LEFT JOIN payroll p ON e.Emp_ID = p.Emp_ID
GROUP BY e.Emp_ID, e.FirstName, e.LastName
ORDER BY leave_days DESC;

###5. PAYROLL AND COMPENSATION ANALYSIS###

#What is the total monthly payroll processed?
SELECT YEAR(Date) AS payroll_year,
MONTH(Date) AS payroll_month,
SUM(Total_Amount) AS monthly_payroll
FROM payroll
GROUP BY YEAR(Date), MONTH(Date)
ORDER BY payroll_year, payroll_month;
# What is the average bonus given per department?
SELECT jd.jobdept,
       AVG(sb.Bonus) AS average_bonus
FROM salarybonus sb JOIN jobdepartment jd
ON sb.Job_ID = jd.job_ID
GROUP BY jd.jobdept
ORDER BY average_bonus DESC;
# Which department receives the highest total bonuses?
SELECT jd.jobdept,
       SUM(sb.Bonus) AS total_bonus
FROM salarybonus sb
JOIN jobdepartment jd
ON sb.Job_ID = jd.job_ID
GROUP BY jd.jobdept
ORDER BY total_bonus DESC
LIMIT 1;
#What is the average value of total_amount after considering leave deductions?
SELECT AVG(Total_Amount) AS average_payroll_after_deductions
FROM payroll;
#shows leaves;