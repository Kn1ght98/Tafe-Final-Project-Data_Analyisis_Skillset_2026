-- Queries for Final Project --

-- Remove UnNecessary Values -- 
ALTER TABLE dbo.HR_Analytics
DROP COLUMN MaritalStatus;

-- Remove UnNecessary Values -- 
ALTER TABLE dbo.HR_Analytics
DROP COLUMN RelationshipSatisfaction;

-- Turn all Country Values to Capitals -- 
UPDATE us_companies
SET country = UPPER(country);

-- Join Companies Data to Financial Budget Data on Columnn RecordID -- 
SELECT *
FROM FinancialBudgeting.dbo.Financial_Budgeting_Dataset b
INNER JOIN Businesses.dbo.us_companies c
    ON b.Record_ID = c.Record_ID;

-- Join Companies Data to Financial Budget Data on Columnn RecordID with only selected data -- 
SELECT
    b.*,
    c.company_name_id,
    c.company_name,
    c.company_type,
    c.company_category,
    c.city,
    c.state,
    c.country,
    c.zip_code
INTO dbo.Company_Budget_Data
FROM dbo.Financial_Budgeting_Dataset b
INNER JOIN Businesses.dbo.us_companies c
    ON b.Record_ID = c.Record_ID;

-- Find all zip codes values that have no values -- 
SELECT *
FROM dbo.Company_Budget_Data
WHERE city IS NULL
  AND zip_code IS NOT NULL
ORDER BY zip_code;

-- Update all zip codes values that have no values -- 
UPDATE dbo.Company_Budget_Data
SET city = 'Hoboken'
WHERE zip_code = 7030;

UPDATE dbo.Company_Budget_Data
SET city = 'New York'
WHERE zip_code = 10013;

UPDATE dbo.Company_Budget_Data
SET city = 'New York'
WHERE zip_code = 0;

UPDATE dbo.Company_Budget_Data
SET city = 'Haymarket'
WHERE zip_code = 20169;

UPDATE dbo.Company_Budget_Data
SET city = 'Alexandria',
    state = 'Virginia'
WHERE zip_code = 22312;

UPDATE dbo.Company_Budget_Data
SET city = 'Sunnyvale'
WHERE zip_code = 94087;

UPDATE dbo.Company_Budget_Data
SET city = 'Santa Cruz'
WHERE zip_code = 95062;

-- Find all city values that have no values -- 
SELECT *
FROM dbo.Company_Budget_Data
WHERE zip_code IS NULL
  AND city IS NOT NULL
ORDER BY city;

-- Update all city values that have no values -- 
UPDATE dbo.Company_Budget_Data
SET zip_code = 10504
WHERE city = 'Armonk';

UPDATE dbo.Company_Budget_Data
SET zip_code = 21201 
WHERE city = 'Baltimore';

UPDATE dbo.Company_Budget_Data
SET zip_code = 98004 
WHERE city = 'Bellevue';

UPDATE dbo.Company_Budget_Data
SET zip_code = 02108  
WHERE city = 'Boston';

UPDATE dbo.Company_Budget_Data
SET zip_code = 61820
WHERE city = 'Champaign';

UPDATE dbo.Company_Budget_Data
SET zip_code = 10001
WHERE city = 'New York';

UPDATE dbo.Company_Budget_Data
SET zip_code = 68102
WHERE city = 'Omaha';

UPDATE dbo.Company_Budget_Data
SET zip_code = 98033
WHERE city = 'Redmond';

UPDATE dbo.Company_Budget_Data
SET zip_code = 20001
WHERE city = 'Washington'
  AND zip_code IS NULL;

-- Find all city and zip code values that have no values -- 
SELECT *
FROM dbo.Company_Budget_Data
WHERE zip_code IS NULL
  AND city IS NULL
ORDER BY state;

-- Update all city and zip code values that have no values -- 
UPDATE dbo.Company_Budget_Data
SET zip_code = 90001,
    city = 'Los Angeles'
WHERE city IS NULL
  AND zip_code IS NULL
  AND state = 'CA';

UPDATE dbo.Company_Budget_Data
SET zip_code = 27603,
    city = 'Raleigh'
WHERE city IS NULL
  AND zip_code IS NULL
  AND company_name = 'BuildFax';

-- Find company type values that have no values -- 
SELECT *
FROM dbo.Company_Budget_Data
WHERE company_type IS NULL
ORDER BY company_category;

-- Update company type values that have no values -- 
UPDATE dbo.Company_Budget_Data
SET company_type = 'Private'
WHERE company_type IS NULL
  AND company_category = 'Business & Legal Services';

  UPDATE dbo.Company_Budget_Data
SET company_type = 'Private'
WHERE company_type IS NULL
  AND company_category NOT IN (
      'Healthcare',
      'Research & Consulting',
      'Scientific Research'
  );

  UPDATE dbo.Company_Budget_Data
SET company_type = 'Private'
WHERE company_type IS NULL
  AND company_category IN (
      'Healthcare',
      'Research & Consulting',
      'Scientific Research'
  );

 --Create Stored Procedure that finds businesses by state --
CREATE PROCEDURE GetCompaniesByState
    @state VARCHAR(50)
AS
BEGIN
    SELECT *
    FROM dbo.Company_Budget_Data
    WHERE state = @State;
END;

--Execute Stored Procedure --
EXEC GetCompaniesByState 'NY';

-- CreatePrimaryKey for realtionship linkage --
ALTER TABLE Company_Budget_Data
ADD Company_ID INT;

ALTER TABLE HR_Analytics
ADD Company_ID INT;

-- Create new table --
CREATE TABLE dbo.DimCompany
(
    CompanyID INT PRIMARY KEY,
    CompanyName VARCHAR(100),
    CompanyType VARCHAR(50),
    CompanyCategory VARCHAR(100),
    City VARCHAR(100),
    State VARCHAR(50),
    Country VARCHAR(50),
    ZipCode INT
);


-- Insert data into DimCompany --

INSERT INTO Businesses.dbo.DimCompany
(
    CompanyID,
    CompanyName,
    CompanyType,
    CompanyCategory,
    City,
    State,
    Country,
    ZipCode
)
SELECT
    Record_ID,
    company_name,
    company_type,
    company_category,
    city,
    state,
    country,
    zip_code
FROM Businesses.dbo.us_companies;

-- Insert data into Company_Budget_Data --
UPDATE b
SET b.Company_ID = d.CompanyID
FROM FinancialBudgeting.dbo.Company_Budget_Data b
INNER JOIN Businesses.dbo.DimCompany d
    ON b.company_name = d.CompanyName;

-- Insert data into HR Analytics --
UPDATE h
SET h.Company_ID = d.CompanyID
FROM dbo.HR_Analytics hs
INNER JOIN Businesses.dbo.DimCompany d
    ON h.CompanyName = d.CompanyName;

-- Create DimDate Table --
 CREATE TABLE dbo.DimDate
(
    DateKey INT PRIMARY KEY,
    FullDate DATE,
    CalendarYear INT,
    CalendarQuarter INT,
    MonthNumber INT,
    MonthName VARCHAR(20),
    DayNumber INT,
    DayName VARCHAR(20)
);

-- POpulated DimDate with Data --
DECLARE @StartDate DATE = '2020-01-01';
DECLARE @EndDate DATE = '2030-12-31';

WHILE @StartDate <= @EndDate
BEGIN

    INSERT INTO dbo.DimDate
    (
        DateKey,
        FullDate,
        CalendarYear,
        CalendarQuarter,
        MonthNumber,
        MonthName,
        DayNumber,
        DayName
    )
    VALUES
    (
        CONVERT(INT, FORMAT(@StartDate,'yyyyMMdd')),
        @StartDate,
        YEAR(@StartDate),
        DATEPART(QUARTER,@StartDate),
        MONTH(@StartDate),
        DATENAME(MONTH,@StartDate),
        DAY(@StartDate),
        DATENAME(WEEKDAY,@StartDate)
    );

    SET @StartDate = DATEADD(DAY,1,@StartDate);

END;

