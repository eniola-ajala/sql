-- Create the database

CREATE DATABASE SalfordBankLtd;

USE SalfordBankLtd; GO


CREATE TABLE Customers (
CustomerID int NOT NULL PRIMARY KEY, CustomerFirstName
nvarchar(50) NOT NULL, CustomerLastName nvarchar(50) NOT
NULL, CustomerAddressID int NOT NULL,
CustomerEmail nvarchar(100) UNIQUE NOT NULL CHECK
(CustomerEmail LIKE '%_@_%._%'), CustomerTelephone
nvarchar(20) NOT NULL, CustomerGender nvarchar(15) NOT
NULL,
CustomerDOB date NOT NULL, CustomerBranchcode
nvarchar(6) NOT NULL);

CREATE TABLE AccountTypes (
AccountTypeID int IDENTITY NOT NULL PRIMARY KEY,
AccountType nvarchar(50) UNIQUE NOT NULL,
AccountInterestRate decimal(4,2) NOT NULL);


CREATE TABLE Accounts (
AccountNumber nvarchar(8) NOT NULL PRIMARY KEY, AccountTypeID
int NOT NULL FOREIGN KEY (AccountTypeID) REFERENCES
AccountTypes (AccountTypeID), AccountBalance money NOT NULL);

CREATE TABLE CustomerAccounts (
AccountNumber nvarchar(8) NOT NULL FOREIGN KEY (AccountNumber)
REFERENCES Accounts (AccountNumber),
CustomerID int NOT NULL FOREIGN KEY (CustomerID) REFERENCES Customers
(CustomerID),
PRIMARY KEY (AccountNumber, CustomerID));

CREATE TABLE Branches (
Branchcode nvarchar(6) NOT NULL PRIMARY KEY,
BranchName nvarchar(50) UNIQUE NOT NULL,
BranchAddressID int NOT NULL,
BranchTelephone nvarchar(20) NOT NULL);

CREATE TABLE Addresses (
AddressID int IDENTITY NOT NULL PRIMARY KEY,
Address1 nvarchar(50) NOT NULL,
Address2 nvarchar(50) NULL,
City nvarchar(50) NULL,
Postcode nvarchar(10) NOT NULL,
CONSTRAINT UC_Address UNIQUE (Address1, Postcode));

ALTER TABLE Branches
ADD FOREIGN KEY (BranchAddressID) REFERENCES Addresses (AddressID);
ALTER TABLE Customers
ADD FOREIGN KEY (CustomerAddressID) REFERENCES Addresses (AddressID);
ALTER TABLE Customers
ADD FOREIGN KEY (CustomerBranchCode) REFERENCES Branches (BranchCode);


INSERT INTO Addresses (Address1, Address2, City, Postcode)
SELECT DISTINCT CustomerAddress1, CustomerAddress2, CustomerCity,
CustomerPostcode
FROM dbo.Bank_Data
UNION
SELECT DISTINCT BranchAddress1, BranchAddress2, BranchCity, BranchPostcode
FROM dbo.Bank_Data;


INSERT INTO AccountTypes (AccountType, AccountInterestRate)
SELECT DISTINCT AccountType, AccountInterestRate
FROM dbo.Bank_Data;

INSERT INTO Accounts (AccountNumber, AccountBalance, AccountTypeID)
SELECT DISTINCT b.AccountNumber, b.AccountBalance, t.AccountTypeID
FROM dbo.Bank_Data b INNER JOIN AccountTypes t
ON b.AccountType = t.AccountType;

INSERT INTO Branches (BranchCode,BranchName, BranchTelephone,
BranchAddressID)
SELECT DISTINCT b.BranchCode, b.BranchName, b.BranchTelephone, a.AddressID
FROM dbo.Bank_Data b INNER JOIN Addresses a
ON (b.BranchAddress1 = a.Address1 AND b.BranchPostcode =a.Postcode);

INSERT INTO Customers (CustomerID, CustomerFirstName,
CustomerLastName, CustomerEmail, CustomerGender, CustomerDOB,
CustomerTelephone, CustomerAddressID, CustomerBranchCode)
SELECT DISTINCT b.CustomerID, b.CustomerFirstName,
b.CustomerLastName, b.CustomerEmail, b.CustomerGender,
b.CustomerDOB, b.CustomerTelephone, a.AddressID, b.BranchCode
FROM dbo.Bank_Data b INNER JOIN Addresses a
ON (b.CustomerAddress1 = a.Address1 AND b.CustomerPostcode = a.Postcode)

INSERT INTO CustomerAccounts (CustomerID, AccountNumber)
SELECT b.CustomerID, a. AccountNumber
FROM dbo.Bank_Data b INNER JOIN Accounts a
ON b.AccountNumber= a.AccountNumber;


DROP TABLE dbo.Bank_data;


WITH CustomerCTE(CustomerID, NumberOfAccounts) AS
(
SELECT CustomerID, COUNT(*)
FROM CustomerAccounts
GROUP BY CustomerID
HAVING COUNT(*) > 1
)
SELECT COUNT(*) as 'Number Customers with more than one Account'
FROM CustomerCTE;

SELECT top 1 t.AccountType, COUNT(*) AS NumberOfAccounts
FROM AccountTypes t INNER JOIN Accounts a
ON t.AccountTypeID=a.AccountTypeID
GROUP BY t.AccountType
ORDER BY NumberOfAccounts DESC;

SELECT AVG(a.AccountBalance) As 'Average Bal for Customer > 50yrs'
FROM Accounts a INNER JOIN CustomerAccounts ca
ON a.AccountNumber = ca.AccountNumber INNER JOIN Customers c
ON c.CustomerID = ca.CustomerID
WHERE DATEDIFF(YEAR,c.CustomerDOB,GETDATE()) > 50;

SELECT COUNT(*)
FROM Accounts
WHERE AccountBalance > 10000;



