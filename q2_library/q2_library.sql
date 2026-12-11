-- DBMS Module 3 Assignment - Question 2: University Library
-- MySQL 8.0.31+ recommended (for INTERSECT and EXCEPT in Task 17)

-- Task 1: Create and select database
CREATE DATABASE IF NOT EXISTS library_db;
USE library_db;

-- Re-run safety: drop tables in child-to-parent order
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS members;
DROP TABLE IF EXISTS branches;

-- Task 2: Create the four tables with primary and foreign keys
CREATE TABLE branches (
    branch_id VARCHAR(3) PRIMARY KEY,
    branch_name VARCHAR(50) NOT NULL,
    location VARCHAR(50) NOT NULL
);

CREATE TABLE members (
    mem_id VARCHAR(4) PRIMARY KEY,
    mem_name VARCHAR(50) NOT NULL,
    branch_id VARCHAR(3),
    referred_by VARCHAR(4),
    annual_fee DECIMAL(8,2) NOT NULL,
    city VARCHAR(50),
    CONSTRAINT fk_member_branch FOREIGN KEY (branch_id)
        REFERENCES branches(branch_id),
    CONSTRAINT fk_member_referrer FOREIGN KEY (referred_by)
        REFERENCES members(mem_id)
);

CREATE TABLE books (
    book_id VARCHAR(4) PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    branch_id VARCHAR(3) NOT NULL,
    CONSTRAINT fk_book_branch FOREIGN KEY (branch_id)
        REFERENCES branches(branch_id)
);

CREATE TABLE loans (
    mem_id VARCHAR(4),
    book_id VARCHAR(4),
    days_borrowed INT NOT NULL,
    PRIMARY KEY (mem_id, book_id),
    CONSTRAINT fk_loan_member FOREIGN KEY (mem_id)
        REFERENCES members(mem_id),
    CONSTRAINT fk_loan_book FOREIGN KEY (book_id)
        REFERENCES books(book_id)
);

-- Task 3: Insert all given records
INSERT INTO branches VALUES
('B01','Main Library','Block A'),
('B02','Science Library','Block B'),
('B03','Law Library','Block C'),
('B04','Digital Library','Block D'),
('B05','Archives','Block E');

INSERT INTO members VALUES
('M201','Nisha','B01',NULL,1200,'Kochi'),
('M202','Omar','B01','M201',800,'Thrissur'),
('M203','Pooja','B02',NULL,1000,'Kottayam'),
('M204','Qadir','B03','M203',600,'Kochi'),
('M205','Riya','B03','M204',900,'Aluva'),
('M206','Sanjay',NULL,'M201',500,'Kochi');

INSERT INTO books VALUES
('BK01','Database Systems','B01'),
('BK02','Constitutional Law','B03'),
('BK03','Quantum Physics','B02'),
('BK04','Digital Archiving','B05');

INSERT INTO loans VALUES
('M201','BK01',14),
('M202','BK01',10),
('M203','BK03',21),
('M204','BK02',7),
('M206','BK04',5);

-- Task 4: INNER JOIN - members with their branch names
SELECT m.mem_name, b.branch_name
FROM members m
INNER JOIN branches b ON m.branch_id = b.branch_id;

-- Task 5: LEFT JOIN - all members, including those without a branch
SELECT m.mem_name, b.branch_name
FROM members m
LEFT JOIN branches b ON m.branch_id = b.branch_id;

-- Task 6: RIGHT JOIN - all branches, including branches without members
SELECT b.branch_name, m.mem_name
FROM members m
RIGHT JOIN branches b ON m.branch_id = b.branch_id;

-- Task 7: FULL OUTER JOIN equivalent in MySQL
SELECT m.mem_name, b.branch_name
FROM members m
LEFT JOIN branches b ON m.branch_id = b.branch_id
UNION
SELECT m.mem_name, b.branch_name
FROM members m
RIGHT JOIN branches b ON m.branch_id = b.branch_id;

-- Task 8: SELF JOIN - each member and the member who referred them
SELECT m.mem_name AS member_name, r.mem_name AS referred_by_name
FROM members m
LEFT JOIN members r ON m.referred_by = r.mem_id;

-- Task 9: CROSS JOIN - every branch and book combination
SELECT b.branch_name, bk.title
FROM branches b
CROSS JOIN books bk;

-- Task 10: Subquery in WHERE - members paying more than overall average fee
SELECT mem_name, annual_fee
FROM members
WHERE annual_fee > (SELECT AVG(annual_fee) FROM members);

-- Task 11: Subquery in FROM - branches with average member fee above 800
SELECT b.branch_name, fee_avg.avg_fee
FROM branches b
JOIN (
    SELECT branch_id, AVG(annual_fee) AS avg_fee
    FROM members
    WHERE branch_id IS NOT NULL
    GROUP BY branch_id
) AS fee_avg ON b.branch_id = fee_avg.branch_id
WHERE fee_avg.avg_fee > 800;

-- Task 12: Subquery in SELECT - number of members in each branch
SELECT b.branch_name,
       (SELECT COUNT(*)
        FROM members m
        WHERE m.branch_id = b.branch_id) AS member_count
FROM branches b;

-- Task 13: Correlated subquery - members paying more than their own branch average
SELECT m.mem_name, m.branch_id, m.annual_fee
FROM members m
WHERE m.branch_id IS NOT NULL
  AND m.annual_fee > (
      SELECT AVG(m2.annual_fee)
      FROM members m2
      WHERE m2.branch_id = m.branch_id
  );

-- Task 14A: EXISTS - branches having at least one member
SELECT b.branch_id, b.branch_name
FROM branches b
WHERE EXISTS (
    SELECT 1 FROM members m WHERE m.branch_id = b.branch_id
);

-- Task 14B: NOT EXISTS - branches having no members
SELECT b.branch_id, b.branch_name
FROM branches b
WHERE NOT EXISTS (
    SELECT 1 FROM members m WHERE m.branch_id = b.branch_id
);

-- Task 15: ANY - members paying more than at least one member in B03
SELECT mem_name, annual_fee
FROM members
WHERE annual_fee > ANY (
    SELECT annual_fee FROM members WHERE branch_id = 'B03'
);

-- Task 16: ALL - members paying more than every member in B03
SELECT mem_name, annual_fee
FROM members
WHERE annual_fee > ALL (
    SELECT annual_fee FROM members WHERE branch_id = 'B03'
);

-- Task 17A: UNION - distinct branch IDs from members and books
SELECT branch_id FROM members WHERE branch_id IS NOT NULL
UNION
SELECT branch_id FROM books;

-- Task 17B: UNION ALL - branch IDs, retaining duplicates
SELECT branch_id FROM members WHERE branch_id IS NOT NULL
UNION ALL
SELECT branch_id FROM books;

-- Task 17C: INTERSECT - branch IDs present in both sources (MySQL 8.0.31+)
SELECT branch_id FROM members WHERE branch_id IS NOT NULL
INTERSECT
SELECT branch_id FROM books;

-- Task 17D: EXCEPT - branch IDs in members but not in books (MySQL 8.0.31+)
SELECT branch_id FROM members WHERE branch_id IS NOT NULL
EXCEPT
SELECT branch_id FROM books;
