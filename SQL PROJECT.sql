create database emp;
use emp;

-- Table 1: Job Department
CREATE TABLE JobDepartment (
    Job_ID INT PRIMARY KEY,
    jobdept VARCHAR(50),
    name VARCHAR(100),
    description TEXT,
    salaryrange VARCHAR(50)
);
-- Table 2: Salary/Bonus
CREATE TABLE Salary_Bonus (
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
CREATE TABLE Leaves(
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
    CONSTRAINT fk_payroll_salary FOREIGN KEY (salary_ID) REFERENCES SalaryBonus(salary_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_leave FOREIGN KEY (leave_ID) REFERENCES Leaves(leave_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
);
select * from JobDepartment;
select * from Salary_Bonus;
select * from Qualification;
select * from employee;
select * from leaves;
select * from payroll;
-- EMPOLYEE INSIGHTS
--- How many unique employees are currently in the system?
SELECT COUNT(DISTINCT emp_Id) AS unique_employee_count
FROM employee;
--- Which departments have the highest number of employees?
SELECT 
    jd.jobdept AS department_name,
    COUNT(*) AS employee_count
FROM employee e
JOIN jobdepartment jd 
    ON e.job_id = jd.job_id
GROUP BY 
    jd.jobdept
ORDER BY 
    employee_count DESC;
--- What is the average salary per department?
SHOW COLUMNS FROM salary_bonus;
SELECT 
    jd.jobdept AS department_name,
    AVG(sb.Amount) AS average_salary
FROM salary_bonus sb
JOIN jobdepartment jd
    ON sb.Job_ID = jd.job_Id
GROUP BY 
    jd.jobdept
ORDER BY 
    average_salary DESC;
--- Who are the top 5 highest-paid employees?
show  columns from employee;
show tables;
SHOW COLUMNS FROM payroll;
SELECT 
    employee.firstname,
    employee.lastname,
    payroll.TotalAmount AS salary
FROM payroll
JOIN employee
    ON payroll.EmpID = employee.emp_ID
ORDER BY 
    payroll.TotalAmount DESC
LIMIT 5;

--- What is the total salary expenditure across the company?
SELECT 
    SUM(totalamount) AS total_salary_expenditure
FROM payroll;
--- 2.JOB ROLE AND DEPARTMENT ANALYSIS
--- How many different job roles exist in each department?
SELECT 
    jobdept AS department,
    COUNT(DISTINCT job_Id) AS number_of_job_roles
FROM jobdepartment
GROUP BY 
    jobdept;
--- What is the average salary range per department?
SELECT 
    jd.jobdept AS department,
    AVG(sb.Amount + sb.Bonus) AS average_total_compensation
FROM salary_bonus sb
JOIN jobdepartment jd
    ON sb.Job_ID = jd.job_Id
GROUP BY 
    jd.jobdept
ORDER BY 
    average_total_compensation DESC;
--- Which job roles offer the highest salary?
SELECT 
    jobdepartment.name AS job_role,
    jobdepartment.jobdept AS department,
    salary_bonus.Amount AS salary
FROM salary_bonus
JOIN jobdepartment
    ON salary_bonus.Job_ID = jobdepartment.job_Id
ORDER BY 
    salary_bonus.Amount DESC
LIMIT 5;
--- Which departments have the highest total salary allocation?
SELECT 
    jobdepartment.jobdept AS department,
    SUM(salary_bonus.Amount) AS total_salary_allocation
FROM salary_bonus
JOIN jobdepartment
    ON salary_bonus.Job_ID = jobdepartment.job_Id
GROUP BY 
    jobdepartment.jobdept
ORDER BY 
    total_salary_allocation DESC;
--- 3. QUALIFICATION AND SKILLS ANALYSIS
--- How many employees have at least one qualification listed
SELECT 
    COUNT(DISTINCT empid) AS employees_with_qualifications
FROM qualification;
--- Which positions require the most qualifications?


SELECT * FROM qualification ORDER BY position;
SELECT 
    position,
    requirements,
    LENGTH(requirements) AS qualification_length
FROM qualification
ORDER BY qualification_length DESC;

--- **Which employees have the highest number of qualifications?
SELECT 
    position,
    requirements,
    length(requirements) AS requirement_length
FROM qualification
ORDER BY requirement_length desc
limit 1;


--- 4. LEAVE AND ABSENCE PATTERNS
-- Which year had the most employees taking leaves?
SELECT 
    YEAR(leaves.date) AS year,
    COUNT(*) AS total_leaves
FROM leaves
GROUP BY 
    YEAR(leaves.date)
ORDER BY 
    total_leaves DESC;
--- **What is the average number of leave days taken by its employees per department?
SELECT 
    temp.jobdept AS department,
    AVG(temp.leave_days) AS avg_leave_days_per_employee
FROM (
    SELECT 
        employee.emp_ID,
        jobdepartment.jobdept,
        COUNT(leaves.leave_id) AS leave_days
    FROM employee
    JOIN jobdepartment
        ON employee.Job_ID = jobdepartment.job_Id
    LEFT JOIN leaves
        ON leaves.emp_id = employee.emp_ID
    GROUP BY 
        employee.emp_ID,
        jobdepartment.jobdept
) AS temp
GROUP BY 
    temp.jobdept;
SHOW COLUMNS FROM leaves;
select * from leaves;
SELECT 
    temp.jobdept AS department,
    AVG(temp.leave_days) AS avg_leave_days_per_employee
FROM (
    SELECT 
        employee.emp_ID,
        jobdepartment.jobdept,
        COUNT(leaves.leave_id) AS leave_days
    FROM employee
    JOIN jobdepartment
        ON employee.Job_ID = jobdepartment.job_Id
    LEFT JOIN leaves
        ON leaves.emp_id = employee.emp_ID
    GROUP BY 
        employee.emp_ID,
        jobdepartment.jobdept
) AS temp
GROUP BY 
    temp.jobdept;
--- Which employees have taken the most leaves?
SELECT 
    leaves.emp_id,
    COUNT(leaves.leave_id) AS total_leaves
FROM leaves
GROUP BY 
    leaves.emp_id
ORDER BY 
    total_leaves DESC;
SELECT 
    leaves.emp_id,
    COUNT(leaves.leave_id) AS total_leaves
FROM leaves
GROUP BY leaves.emp_id
ORDER BY total_leaves DESC;
SELECT 
    employee.emp_ID,
    employee.firstname,
    employee.lastname,
    COUNT(leaves.leave_id) AS total_leaves
FROM leaves
JOIN employee
    ON leaves.emp_id = employee.emp_ID
GROUP BY 
    employee.emp_ID,
    employee.firstname,
    employee.lastname
ORDER BY 
    total_leaves DESC;
--- What is the total number of leave days taken company-wide?
SELECT 
    COUNT(*) AS total_leave_days
FROM leaves;
--- **How do leave days correlate with payroll amounts?
SELECT
    e.emp_id,
    e.firstname,
    e.lastname,
    COUNT(l.leave_id) AS leave_days,
    p.totalamount AS payroll_amount
FROM employee e
LEFT JOIN leaves l
    ON e.emp_ID = l.emp_id
JOIN payroll p
    ON e.emp_ID = p.empid
GROUP BY 
    e.emp_id,
    e.firstname,
    e.lastname,
    p.totalamount
ORDER BY 
    leave_days DESC;
--- 5. PAYROLL AND COMPENSATION ANALYSIS
-- What is the total monthly payroll processed?
SELECT 
    YEAR(date) AS year,
    MONTH(date) AS month,
    SUM(totalamount) AS total_monthly_payroll
FROM payroll
GROUP BY 
    YEAR(date),
    MONTH(date)
ORDER BY 
    year,
    month;
--- What is the average bonus given per department?
SELECT 
    jobdepartment.jobdept AS department,
    AVG(salary_bonus.Bonus) AS average_bonus
FROM salary_bonus
JOIN jobdepartment
    ON salary_bonus.Job_ID = jobdepartment.job_Id
GROUP BY 
    jobdepartment.jobdept
ORDER BY 
    average_bonus DESC;
--- Which department receives the highest total bonuses?
SELECT 
    jobdepartment.jobdept AS department,
    SUM(salary_bonus.Bonus) AS total_bonus
FROM salary_bonus
JOIN jobdepartment
    ON salary_bonus.Job_ID = jobdepartment.job_Id
GROUP BY 
    jobdepartment.jobdept
ORDER BY 
    total_bonus DESC;
--- What is the average value of total_amount after considering leave deductions?
SELECT 
    AVG(totalamount) AS average_final_salary
FROM payroll;





























