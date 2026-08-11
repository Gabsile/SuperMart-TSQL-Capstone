
---Activity 1 – Create the Database

CREATE DATABASE SupeMartDb;

CREATE TABLE customer(
    CustomerId INT PRIMARY KEY,
    FirstName VARCHAR(20) NOT NULL,
    LastName VARCHAR(20) NOT NULL,
    City VARCHAR(20) NOT NULL,
    Phone VARCHAR(15),
    Email VARCHAR(50) NOT NULL
);

CREATE TABLE orders(
    OrderId INT PRIMARY KEY,
    CustomerId INT NOT NULL,
    OrderDate DATE NOT NULL,
    StatusCode VARCHAR(20) NOT NULL,
    TotalAmount DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_Order_Customer
        FOREIGN KEY (CustomerId)
        REFERENCES Customer(CustomerId)
);


---Activity 2 – Populating  the Database

INSERT INTO Customers
VALUES

(001,'Gabsile', 'Nhlabathi', 'Johannesburg', '0823456789', 'Gabsile.smith@email.com'),
(002, 'Ntokozo', 'Ntuli',  'Gaborone', NULL, 'Ntokozo.Ntuli@email.com'),
(003, 'Vusumuzi', 'Shabangu',  'Cape Town', '0834567890', 'Vusumuzi.S@email.com'),
(004, 'Mlungusi', 'Mahlangu',  'kwaMhlanga', '0812233445', 'Mlungusi.m@email.com'),
(005, 'Melokuhle', 'Nyembe',  'Witbank', NULL, 'Melokuhle.N@email.com'),
(006, 'Ayanda', 'Motau',  'Harare', '0771122334', 'Ayanda.M@email.com'),
(007, 'Emely', 'Mokoena', 'Pretoria', NULL, 'Emely.m@email.com');

SELECT*
FROM Customers;

INSERT INTO Orderss
(OrderID, CustomerID, OrderDate, StatusCode, TotalAmount)
VALUES
(001, 1, '2026-01-05', 'Delivered', 2500.00),
(002, 2, '2026-01-10', 'Pending', 850.00),
(003, 3, '2026-02-14', 'Delivered', 1200.00),
(004, 4, '2026-02-20', 'Cancelled', 430.00),
(005, 5, '2026-03-01', 'Processing', 3200.00),
(006, 6, '2026-03-15', 'Delivered', 540.00),
(007, 7, '2026-04-08', 'Delivered', 1750.00);


SELECT *
FROM Orderss


---Activity 3 – Basic Data Retrieval

SELECT
    CustomerId AS [Customer ID],
    FirstName + ' ' + LastName AS [Customer Name],
    
    City,
    COALESCE(CAST(Phone AS VARCHAR(20)), 'No Phone Number') AS [Phone Number]
FROM Customer;

---Activity 4 – Filtering Data

SELECT
    FirstName + ' ' + LastName AS [Customer Name],
    Email,
    City
FROM Customer
WHERE City IN ('Johannesburg', 'Pretoria');


SELECT OrderId AS [Order ID],
    CustomerId AS [Customer ID],
    OrderDate AS [Order Date],
    StatusCode AS [Status],
    TotalAmount AS [Total Amount]
FROM Orders
WHERE OrderDate BETWEEN '2026-01-01' AND '2026-03-31';

ALTER TABLE Orders
ALTER COLUMN StatusCode VARCHAR(20) NOT NULL;

---Activity 5 – SQL Joins
---Inner Join

SELECT
    C.FirstName + ' ' + C.LastName AS [Customer Name],
    O.OrderId AS [Order ID],
    O.OrderDate AS [Order Date],
    O.TotalAmount AS [Total Amount]
FROM Customer AS C
INNER JOIN Orders AS O
ON C.CustomerId = O.CustomerId;

SELECT
    C.FirstName + ' ' + C.LastName AS [Customer Name],
    O.OrderId AS [Order ID],
    O.OrderDate AS [Order Date],
    O.TotalAmount AS [Total Amount]
FROM Customer AS C
LEFT JOIN Orders AS O
ON C.CustomerId = O.CustomerId;

---RIGHT JOIN

SELECT
    C.FirstName + ' ' + C.LastName AS [Customer Name],
    O.OrderId AS [Order ID],
    O.OrderDate AS [Order Date],
    O.TotalAmount AS [Total Amount]
FROM Customer AS C
RIGHT JOIN Orders AS O
ON C.CustomerId = O.CustomerId;

SELECT
    C.FirstName + ' ' + C.LastName AS [Customer Name],
    O.OrderId AS [Order ID],
    O.OrderDate AS [Order Date],
    O.TotalAmount AS [Total Amount]
FROM Customer AS C
FULL OUTER JOIN Orders AS O
ON C.CustomerId = O.CustomerId;

---Activity 6 – Sorting, Aggregation, Date and String Functions

---Task 1

SELECT
    UPPER(FirstName + ' ' + LastName) AS [Customer Name],
    LEN(FirstName) AS [First Name Length]
FROM Customer
ORDER BY FirstName ASC;

SELECT
    UPPER(FirstName + ' ' + LastName) AS [Customer Name],
    City,
    LEN(FirstName) AS [First Name Length]
FROM Customer
ORDER BY FirstName ASC;

--- Task 2

SELECT
    City,
    COUNT(CustomerId) AS [Total Customers]
FROM Customer
GROUP BY City
ORDER BY [Total Customers] DESC;

--- Task 3 

SELECT
    COUNT(OrderId) AS [Total Number of Orders],
    AVG(TotalAmount) AS [Average Order Amount],
    MAX(TotalAmount) AS [Highest Order Amount],
    MIN(TotalAmount) AS [Lowest Order Amount]
FROM Orders;

--- Task 4

SELECT
    OrderId AS [Order ID],
    OrderDate AS [Order Date],
    YEAR(OrderDate) AS [Order Year],
    MONTH(OrderDate) AS [Order Month],
    DATEDIFF(DAY, OrderDate, GETDATE()) AS [Number of Days Since Order]
FROM Orders
ORDER BY TotalAmount DESC;

--- Activity 7 – Advance Queries and Stored Procedures
--- Section A
--- Query 1: Using IN

SELECT
    CustomerId AS [Customer ID],
    FirstName + ' ' + LastName AS [Customer Name],
    City
FROM Customer
WHERE CustomerId IN (
    SELECT CustomerId
    FROM Orders
);

--- Query 2: Using EXISTS

SELECT
    C.CustomerId AS [Customer ID],
    C.FirstName + ' ' + C.LastName AS [Customer Name],
    C.City
FROM Customer AS C
WHERE EXISTS (
    SELECT 1
    FROM Orders AS O
    WHERE O.CustomerId = C.CustomerId
);

--- Section B

DROP VIEW IF EXISTS CustomerOrders;
GO

CREATE VIEW CustomerOrders
AS
SELECT
    C.FirstName + ' ' + C.LastName AS [Customer Name],
    O.OrderDate AS [Order Date],
    O.TotalAmount AS [Total Amount]
FROM Customer AS C
INNER JOIN Orders AS O
    ON C.CustomerId = O.CustomerId;
GO

SELECT * FROM CustomerOrders;

WITH CustomerOrderCount AS
(
    SELECT
        C.CustomerId,
        C.FirstName + ' ' + C.LastName AS [Customer Name],
        COUNT(O.OrderId) AS [Number of Orders]
    FROM Customer AS C
    INNER JOIN Orders AS O
        ON C.CustomerId = O.CustomerId
    GROUP BY
        C.CustomerId,
        C.FirstName,
        C.LastName
)
SELECT
    [Customer Name],
    [Number of Orders]
FROM CustomerOrderCount;

--- Section C
DROP PROCEDURE IF EXISTS GetCustomerOrders;
GO

CREATE PROCEDURE GetCustomerOrders
    @CustomerID INT
AS
BEGIN
    SELECT
        OrderId AS [Order ID],
        OrderDate AS [Order Date],
        StatusCode AS [Order Status],
        TotalAmount AS [Total Amount]
    FROM Orders
    WHERE CustomerId = @CustomerID;
END;
GO

EXEC GetCustomerOrders @CustomerID = 1;