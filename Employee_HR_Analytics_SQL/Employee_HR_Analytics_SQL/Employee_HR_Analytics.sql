
--- Database creation ---
create  database Employee
use Employee

--- create Table ---
---- Department Table ---
CREATE TABLE Departments (
    DepartmentID INT PRIMARY KEY,
    DepartmentName VARCHAR(50),
    Location VARCHAR(50)
);
---- Employee_Details Table ----
create Table employee_details (	EmployeeID INT PRIMARY KEY identity (101,1) not null,
EmployeeName VARCHAR(100),
Gender VARCHAR(10),
Age INT,
DepartmentID INT,
JobTitle VARCHAR(50),
HireDate DATE default convert (date,getdate()),
ManagerID INT,
FOREIGN KEY (DepartmentID)
REFERENCES Departments(DepartmentID)
);
--- Salaries ---
CREATE TABLE Salaries (
    SalaryID INT PRIMARY KEY,
    EmployeeID INT,
    Salary DECIMAL(10,2) Default 30000 not null,
    Bonus DECIMAL(10,2) Default 2500 not null,
    EffectiveDate DATE,
    FOREIGN KEY (EmployeeID)
    REFERENCES employee_details(EmployeeID)
);
---- Attendance Table ---
CREATE TABLE Attendance (
    AttendanceID INT PRIMARY KEY,
    EmployeeID INT,
    AttendanceDate DATE,
    Status VARCHAR(20),
    FOREIGN KEY (EmployeeID)
    REFERENCES employee_details(EmployeeID)
);

---- DATA INSERT ---
INSERT INTO Departments VALUES
(1, 'HR', 'Hyderabad'),
(2, 'IT', 'Bangalore'),
(3, 'Finance', 'Mumbai'),
(4, 'Sales', 'Hyderabad'),
(5, 'Operations', 'Chennai')

INSERT INTO employee_details VALUES
('Rahul', 'Male', 25, 2, 'SQL Developer', '2022-01-15', NULL),
('Priya', 'Female', 28, 1, 'HR Executive', '2021-03-10', NULL),
('Arjun', 'Male', 30, 2, 'Data Analyst', '2020-06-20', 101),
('Sneha', 'Female', 26, 3, 'Accountant', '2023-02-12', NULL),
( 'Kiran', 'Male', 32, 4, 'Sales Manager', '2019-08-05', NULL),
('Divya', 'Female', 27, 5, 'Operations Executive', '2022-11-18', NULL),
('Vikram', 'Male', 29, 2, 'Power BI Developer', '2021-07-22', 101),
('Anjali', 'Female', 24, 4, 'Sales Executive', '2024-01-10', 105),
('Suresh', 'Male', 35, 3, 'Finance Manager', '2018-05-15', NULL),
('Meena', 'Female', 31, 1, 'HR Manager', '2019-09-25', 102);

INSERT INTO Salaries VALUES
(1, 101, 55000, 5000, '2025-01-01'),
(2, 102, 40000, 3000, '2025-01-01'),
(3, 103, 65000, 7000, '2025-01-01'),
(4, 104, 45000, 4000, '2025-01-01'),
(5, 105, 75000, 10000, '2025-01-01'),
(6, 106, 38000, 2500, '2025-01-01'),
(7, 107, 60000, 6000, '2025-01-01'),
(8, 108, 35000, 2000, '2025-01-01'),
(9, 109, 85000, 12000, '2025-01-01'),
(10, 110, 70000, 9000, '2025-01-01');

INSERT INTO Attendance VALUES
(1, 101, '2025-01-01', 'Present'),
(2, 102, '2025-01-01', 'Present'),
(3, 103, '2025-01-01', 'Absent'),
(4, 104, '2025-01-01', 'Present'),
(5, 105, '2025-01-01', 'Present'),
(6, 106, '2025-01-01', 'Leave'),
(7, 107, '2025-01-01', 'Present'),
(8, 108, '2025-01-01', 'Absent'),
(9, 109, '2025-01-01', 'Present'),
(10, 110, '2025-01-01', 'Present');

Select * from employee_details

---- Filter salary > 50000 ----
select * from employee_details E
join Salaries S
on e.EmployeeID=s.EmployeeID
where s.Salary >= 50000

---- Filter Employee In IT ---
select * from employee_details E
join Departments D
on e.DepartmentID = d.DepartmentID
where DepartmentName = 'it'

---- Filter Employee hired after 2022-01-01 ---
select * from employee_details
where HireDate >'2022-01-01'

--- employees in descending order of salary ---
select e.EmployeeID,e.EmployeeName,e.JobTitle,s.Salary from employee_details E
join Salaries S
on e.EmployeeID=s.EmployeeID
order by s.Salary Desc

--- Calculated the average salary by department ---
select D.DepartmentName,AVG(Salary) as AVGSALARY from employee_details E join Departments D
on E.DepartmentID =D.DepartmentID
JOIN Salaries S
ON E.EmployeeID = S.EmployeeID
GROUP BY DepartmentName
ORDER BY AVGSALARY DESC

--- Find highest-paid employee ---
select top 1 e.EmployeeID,e.EmployeeName,e.JobTitle,Salary from employee_details e join Salaries s
on e.EmployeeID = s.EmployeeID
order by salary desc

----- Count of employees in each department ---
select DepartmentName,COUNT(EmployeeID) from Departments D JOIN employee_details E
ON D.DepartmentID =E.DepartmentID
GROUP BY DepartmentName

---- employee names with their department names ----
select  EmployeeName, DepartmentName from Departments D JOIN employee_details E
ON D.DepartmentID =E.DepartmentID

--- Find employees earning more than the company's average salary ---
select E.EmployeeID, E.EmployeeName,e.JobTitle, s.Salary  from employee_details E JOIN Salaries S
on E.EmployeeID = S.EmployeeID
where s.Salary >= (select avg(Salary) from Salaries)
order by Salary desc

--- Find the top 3 highest-paid employees in each department ----
select e.EmployeeID,e.EmployeeName,d.DepartmentName,s.Salary, DENSE_RANK () OVER ( partition by d.departmentname  ORDER BY S.Salary DESC) AS SalaryRanking from Departments D join employee_details E
on d.DepartmentID=e.DepartmentID
join Salaries s on e.EmployeeID=s.EmployeeID


WITH EmployeeRank AS
(select E.EmployeeID,
        E.EmployeeName,
        D.DepartmentName,
        S.Salary,
        DENSE_RANK() OVER
        (PARTITION BY D.DepartmentName
            ORDER BY S.Salary DESC) AS SalaryRank from employee_details E
         JOIN Departments D ON E.DepartmentID =D.DepartmentID
        JOIN Salaries S ON E.EmployeeID = S.EmployeeID)

SELECT *
FROM EmployeeRank
WHERE SalaryRank <= 3
ORDER BY DepartmentName, SalaryRank;

---- Ranked Employees Based on Salary Using DENSE_RANK() ----

select E.EmployeeID,E.EmployeeName,D.DepartmentName,S.Salary,
DENSE_RANK () OVER (ORDER BY S.salary desc) as salaryranking
from employee_details E 
JOIN Salaries S ON E.EmployeeID = S.EmployeeID
JOIN Departments D ON E.DepartmentID= D.DepartmentID

--- Calculated Department-Wise Total Salary Using a CTE ---
select D.DepartmentName, SUM(Salary) AS TOTALSALARY from employee_details E 
JOIN Departments D ON E.DepartmentID = D.DepartmentID
JOIN Salaries S ON E.EmployeeID = S.EmployeeID
GROUP BY DepartmentName

WITH Departmentsalary AS
(select D.DepartmentName, SUM(Salary) AS TotalSalary from employee_details E 
JOIN Departments D ON E.DepartmentID = D.DepartmentID
JOIN Salaries S ON E.EmployeeID = S.EmployeeID
GROUP BY DepartmentName)
SELECT DepartmentName,TotalSalary FROM Departmentsalary
ORDER BY TotalSalary DESC;


---- Calculated Attendance Percentage for Each Employee -----

SELECT E.EmployeeID, E.EmployeeName,COUNT(A.AttendanceID) AS TotalDays,
SUM(CASE
            WHEN A.Status = 'Present' THEN 1
            ELSE 0
        END) AS PresentDays,
cast(SUM(
CASE WHEN A.Status = 'Present' THEN 1.0 ELSE 0 END) * 100.0 / NULLIF(COUNT(A.AttendanceID), 0)
AS DECIMAL(5,2)
    ) AS AttendancePercentage

FROM employee_details E
LEFT JOIN Attendance A
    ON E.EmployeeID = A.EmployeeID

GROUP BY
    E.EmployeeID,
    E.EmployeeName

ORDER BY AttendancePercentage DESC;


