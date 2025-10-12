SHOW DATABASES;
CREATE DATABASE SQL_assignments;
USE SQL_assignments;
/* Initially, look at the tables that are given to you. Check which table is the easiest to create. Without any complications
like foreign keys. Then go from easy to hard. Remeber that the table names are always plural and the coloumn names are camelCase.
Also, do not add a foreign key reference to a table that is not created yet. Shows error. */

SHOW TABLES;
CREATE TABLE projects (
projectId VARCHAR (6) PRIMARY KEY,
duration INT NOT NULL
);

CREATE TABLE countries (
cId VARCHAR (7) PRIMARY KEY,
cName VARCHAR (15) NOT NULL
);

CREATE TABLE clients (
clientId VARCHAR (7) PRIMARY KEY,
clientName VARCHAR (15) NOT NULL,
cId VARCHAR (7),
FOREIGN KEY (cId) REFERENCES countries(cId)
);

CREATE TABLE departments (
deptId VARCHAR (7) PRIMARY KEY,
deptName VARCHAR (20) NOT NULL,
dept_Off VARCHAR (10),
deptHead INT
);

CREATE TABLE employees (
empId INT PRIMARY KEY,
empName VARCHAR (15) NOT NULL,
department VARCHAR (7),
contactNo INT,
emailId VARCHAR (20),
empHeadId INT,
FOREIGN KEY (department) REFERENCES departments(deptId)
);

CREATE TABLE empsalaries (
empId INT,
salary INT,
isPermanent VARCHAR (3),
FOREIGN KEY (empId) REFERENCES employees(empId)
);
/* If you want each employee has exactly one salary record, then you can make empId itself the primary key in the salaries table too.
empId is PK in salaries. It’s also a FK referencing employees.This enforces a strict 1:1 relationship (one employee → one salary). */

CREATE TABLE employeeprojects (
empId INT,
projectId VARCHAR (7),
clientId VARCHAR (7),
startYear YEAR,
endYear YEAR,
FOREIGN KEY (empId) REFERENCES employees(empId),
FOREIGN KEY (projectId) REFERENCES projects(projectId),
FOREIGN KEY (clientId) REFERENCES clients(clientId)
);


INSERT INTO projects VALUES
('p-1',23),
('p-2',15),
('p-3',45),
('p-4',2),
('p-5',30);

INSERT INTO countries VALUES
('c-1','India'),
('c-2','USA'),
('c-3','China'),
('c-4','Pakistan'),
('c-5','Russia');

INSERT INTO clients VALUES
('cl-1','ABC Group','c-1'),
('cl-2','PQR','c-1'),
('cl-3','XYZ','c-2'),
('cl-4','tech altum','c-3'),
('cl-5','mnp','c-5');

# This didn't work out initially since I have to enter the values in the employees table first for it to reference to departments.
INSERT INTO departments VALUES
('E-101','HR','Monday',105),
('E-102','Development','Tuesday',101),
('E-103','House Keeping','Saturday',103),
('E-104','Sales','Sunday',104),
('E-105','Purchase','Tuesday',104);


INSERT INTO employees VALUES
('101','Isha','E-101',1234567890,'isha@gmail.com',105),
('102','Priya','E-104',1234567890,'priya@gmail.com',103),
('103','Neha','E-101',1234567890,'neha@gmail.com',101),
('104','Rahul','E-102',1234567890,'rahul@gmail.com',105),
('105','Abhishek','E-101',1234567890,'abhishek@gmail.com',102);

/*empId is declared as INT, but you’re inserting '101' (a string literal).
What happens?
MySQL will implicitly convert '101' (string) into 101 (integer).
Since it’s a valid numeric string, it works fine — no error.
If you gave 'ABC' instead of '101', MySQL would try to convert it to integer → result would be 0 (and usually throw a warning).
✅ So:
'101' and 101 behave the same here because of automatic type conversion.
Best practice is to not quote numeric columns. Use plain 101 for clarity and to avoid unexpected results later. */

INSERT INTO empsalaries VALUES
(101,2000,'Yes'),
(102,10000,'Yes'),
(103,5000,'No'),
(104,1900,'Yes'),
(105,2300,'Yes');

INSERT INTO employeeprojects VALUES
(101,'p-1','cl-1',2010,2010),
(102,'p-2','cl-2',2010,2012),
(103,'p-1','cl-3',2013,null),
(104,'p-4','cl-1',2014,2015),
(105,'p-4','cl-5',2015,null);

ALTER TABLE departments
ADD CONSTRAINT
FOREIGN KEY (deptHead) REFERENCES employees(empId);

ALTER TABLE employees
ADD CONSTRAINT
FOREIGN KEY (empHeadId) REFERENCES employees(empId);

/* This block is used to delete tables when there are foreign key constraints preventing us from doing so.
We are telling the database to just ignore the foreign key constraints for now.
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE departments;
DROP TABLE employees;
DROP TABLE clients;
DROP TABLE countries;
DROP TABLE projects;
DROP TABLE employeeprojects;
DROP TABLE empsalaries;

SET FOREIGN_KEY_CHECKS = 1;  */

/* Assignment - 1 - Single table queries
1. List all Employees. */
SELECT * FROM employees;

# 2. List all Departments. 
SELECT * FROM departments;

# 3. List all Projects.
SELECT * FROM projects;

# 4. List all Countries. 
SELECT * FROM countries;

# 5. List all Clients.
SELECT * FROM clients;

# 6. List all employee salaries.
SELECT * FROM empsalaries; 

# 7. List all employee project details.
SELECT * FROM employeeprojects;

# 8. Select the employees who are not permanent.
SELECT empId, salary, isPermanent 
FROM empsalaries 
WHERE isPermanent = "No"; 

# 9. Select all employees whose employeehead is 105.
SELECT * FROM employees WHERE empHeadId = "105";

# 10. Select the details of the employee whose name starts with P.
SELECT * FROM employees WHERE empName LIKE "P%";
 
# 11. Select the details of the employee who work either for department E-104 or E-102. 
SELECT * FROM employees WHERE department = "E-104" OR department = "E-102";

# 12. What is the department name for DeptID E-102? 
SELECT deptId, deptName FROM departments WHERE deptId = "E-102";

# 13. What is total salary that is paid to permanent employees?
SELECT  SUM(salary) FROM empsalaries WHERE isPermanent = "Yes";

# 14. How many permanent candidates take salary more than 5000?
SELECT COUNT(empId) AS 'Total Count' FROM empsalaries WHERE isPermanent = "Yes" AND salary > 5000;

# 15. Select the detail of employee whose emailId is in gmail. 
SELECT * FROM employees WHERE emailId LIKE "%gmail%";

# 16. List name of all employees whose name ends with a. 
SELECT empName FROM employees WHERE empName LIKE "%a";

# 17. List the number of employees in each project.
SELECT projectId, COUNT(empId) FROM employeeprojects GROUP BY projectId;

# 18. How many project started in year 2010? 
SELECT COUNT(projectId) FROM employeeprojects WHERE startYear = "2010";

# 19. How many projects started and finished in the same year?
SELECT COUNT(projectId) FROM employeeprojects WHERE startYear = endYear;

# 20. Select the name of the employee whose name's 3rd character is 'h'.
SELECT empName FROM employees WHERE empName LIKE "__h%";

# 21. Fetch the first record from employee project table.
SELECT * FROM employeeprojects limit 1;

/* 22. Display first 50% records from the country table.
SELECT * FROM countries LIMIT (SELECT COUNT(*)//2 FROM countries);
This doesn't work as MySQL does not allow SUBQUERY INSIDE limit. Otherwise, you can set variables, but that is too complex. 
So use 2 queries instead.
This rounds down, so you get 2.
SELECT FLOOR(COUNT(*)/2) FROM employees; 
This rounds up, so you get 3. And then use limit. */
SELECT ceil(COUNT(*)/2) FROM employees; 
SELECT * FROM employees limit 3;

# 23. Display all employees where name not in Isha and Neha.
SELECT * FROM employees WHERE empName NOT IN ('Isha','Neha');

# 24. Display all departments whose Off day is Sunday.
SELECT deptName FROM departments WHERE dept_Off = "Sunday"; 

# 25. Display only the odd rows from the employee table.
SELECT * 
FROM (SELECT e.*, ROW_NUMBER() OVER (ORDER BY empId) AS 'rowNumber'
FROM employees e ) t
WHERE (t.empId%2)=1;

/*ROW_NUMBER() OVER (ORDER BY empId) → assigns a sequential number to each row. Then that whole query is given an alias t:
WHERE row_num % 2 = 1 → keeps only the odd rows (1, 3, 5...). */

# 26. Display the names of all clients in uppercase.
SELECT upper(clientName) AS clients FROM clients;

# 27. Display the years in which the projects started.
SELECT DISTINCT startYear FROM employeeprojects;

# 28. Display the first three characters of country name.
SELECT LEFT(cName,3) AS 'firstThree' FROM countries;

# 29. Display the first three characters of country name in uppercase with the title country code .
SELECT LEFT(UPPER(cName),3) AS 'countryCode' FROM countries;

# 30. Sort and display employees in the ascending order of their names.
SELECT empId,empName FROM employees ORDER BY empName;

# 31. Sort and display employees in the descending order of their names.
SELECT empId,empName FROM employees ORDER BY empName DESC;

/* Assignment - 2 - Join table queries
1. Select the department name of the company which is assigned to the employee whose employee id is greater than 103. */
SELECT deptId, deptName
FROM departments d JOIN employees e 
ON d.deptId = e.department
WHERE e.empId > 103;

# 2. Select the name of the employee who is working under Abhishek. 
SELECT e1.empId, e1.empName 
FROM employees e1 JOIN employees e2 
ON e1.empHeadId = e2.empId
WHERE e2.empName = "Abhishek";

# 3. Select the name of the employee who is department head of HR. 
SELECT empName 
FROM employees e JOIN departments d 
ON e.empId = d.deptHead 
WHERE d.deptName = "HR";

# 4. Select the name of the employee head who is permanent.
SELECT DISTINCT e2.empName 
FROM employees e1 JOIN employees e2
ON e1.empHeadId = e2.empId
JOIN empsalaries emp
ON e2.empId = emp.empId
WHERE emp.isPermanent="Yes"; 

# 5. Select the name and email of the Dept Head who is not Permanent. 
SELECT e.empName, e.emailId 
FROM employees e JOIN departments d 
ON e.empId = d.deptHead 
JOIN empsalaries emp
ON e.empId = emp.empId
WHERE emp.isPermanent = "No";

# 6. Select the employee whose department off is Monday.
SELECT empName 
FROM employees e JOIN departments d
ON e.department = d.deptId
WHERE dept_Off = "Monday";

# 7. Select the Indian client’s details.
SELECT cl.clientId, cl.clientName, c.cId, c.cName
FROM clients cl JOIN countries c 
ON cl.cId = c.cId
WHERE c.cName = "India";

# 8. Select the details of all employees working in development department. 
SELECT e.empId, e.empName, e.contactNo, e.emailId, e.empHeadId
FROM employees e JOIN departments d
ON e.department = d.deptId
WHERE d.deptName = "Development";

# 9.  Select the name, email and salary of the employees.
SELECT e.empName, e.emailId, emp.salary 
FROM employees e JOIN empsalaries emp
ON e.empId = emp.empId;

# 10. Select the name and email of the permanent employees.
SELECT e.empName, e.emailId
FROM employees e JOIN empsalaries emp
ON e.empId = emp.empId
WHERE emp.isPermanent = "Yes";

# 11. Select employee name, department name, client name, country, project id, duration, start year, end year.
SELECT e.empName, d.deptName, cl.clientName, c.cName AS 'Country', p.projectId, p.duration, emp.startYear, emp.endYear
FROM employees e JOIN departments d
ON e.department = d.deptId
JOIN employeeprojects emp
ON e.empId = emp.empId
JOIN projects p
ON emp.projectId = p.projectId
JOIN clients cl
ON emp.clientId = cl.clientId
JOIN countries c
ON cl.cId = c.cId;

# 12. Display all clients and their respective projects.
SELECT cl.clientId, cl.clientName, emp.projectId, p.duration
FROM clients cl JOIN employeeprojects emp
ON cl.clientId = emp.clientId
JOIN projects p
ON emp.projectId = p.projectId;

# 13. Display all clients who doesn’t have projects.
SELECT cl.clientId, cl.clientName 
FROM clients cl JOIN employeeprojects emp
ON cl.clientId = emp.clientId
WHERE emp.projectId = "NULL";

# 14. Display the projects not having employees assigned.
SELECT projectId FROM employeeprojects WHERE empId = "NULL";

# 15. Display all countries and client names.
SELECT c.cName, cl.clientName FROM countries c JOIN clients cl ON c.cId = cl.cId;

# 16. Display employee name, department name and department head name.
SELECT e1.empName, d.deptName, d.deptHead, e2.empName 
FROM employees e1
JOIN departments d 
ON e1.department = d.deptId
JOIN employees e2
ON d.deptHead = e2.empId;

# 17. Display the employees belonging to the same department.
SELECT GROUP_CONCAT(e.empName), deptName 
FROM employees e 
JOIN departments d 
ON e.department = d.deptId
GROUP BY d.deptName
HAVING COUNT(e.empId) > 1;

/* GROUP_CONCAT() is a MySQL aggregate function.It takes values from multiple rows in the same group and combines them into a 
single string (with commas by default).*/


