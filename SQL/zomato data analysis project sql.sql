CREATE DATABASE IF NOT EXISTS zomato_db;
USE zomato_db;
RENAME TABLE `zomato restaurant data` TO restaurants;
SELECT COUNT(*) FROM restaurants;

SELECT * FROM `country data`;

SELECT * FROM currency;

CREATE TABLE calendar_table AS
SELECT DISTINCT 
    Datekey_Opening AS DateKey,
    STR_TO_DATE(REPLACE(Datekey_Opening, '_', '-'), '%Y-%m-%d') AS ActualDate,
    YEAR(STR_TO_DATE(REPLACE(Datekey_Opening, '_', '-'), '%Y-%m-%d')) AS Year,
    MONTH(STR_TO_DATE(REPLACE(Datekey_Opening, '_', '-'), '%Y-%m-%d')) AS Monthno,
    MONTHNAME(STR_TO_DATE(REPLACE(Datekey_Opening, '_', '-'), '%Y-%m-%d')) AS Monthfullname,
    CONCAT('Q', QUARTER(STR_TO_DATE(REPLACE(Datekey_Opening, '_', '-'), '%Y-%m-%d'))) AS Quarter,
    DATE_FORMAT(STR_TO_DATE(REPLACE(Datekey_Opening, '_', '-'), '%Y-%m-%d'), '%Y-%b') AS YearMonth,
    DAYOFWEEK(STR_TO_DATE(REPLACE(Datekey_Opening, '_', '-'), '%Y-%m-%d')) AS Weekdayno,
    DAYNAME(STR_TO_DATE(REPLACE(Datekey_Opening, '_', '-'), '%Y-%m-%d')) AS Weekdayname,
    CONCAT('FM', CASE 
        WHEN MONTH(STR_TO_DATE(REPLACE(Datekey_Opening, '_', '-'), '%Y-%m-%d')) >= 4 
            THEN MONTH(STR_TO_DATE(REPLACE(Datekey_Opening, '_', '-'), '%Y-%m-%d')) - 3
        ELSE MONTH(STR_TO_DATE(REPLACE(Datekey_Opening, '_', '-'), '%Y-%m-%d')) + 9
    END) AS FinancialMonth,
    CASE 
        WHEN MONTH(STR_TO_DATE(REPLACE(Datekey_Opening, '_', '-'), '%Y-%m-%d')) IN (4,5,6) THEN 'FQ1'
        WHEN MONTH(STR_TO_DATE(REPLACE(Datekey_Opening, '_', '-'), '%Y-%m-%d')) IN (7,8,9) THEN 'FQ2'
        WHEN MONTH(STR_TO_DATE(REPLACE(Datekey_Opening, '_', '-'), '%Y-%m-%d')) IN (10,11,12) THEN 'FQ3'
        ELSE 'FQ4'
    END AS FinancialQuarter
FROM restaurants
WHERE Datekey_Opening IS NOT NULL AND Datekey_Opening != '';

-- 2. Build a Calendar Table using the Column Datekey
SELECT * FROM calendar_table LIMIT 10;

DESCRIBE restaurants;
ALTER TABLE restaurants CHANGE COLUMN `ï»¿RestaurantID` RestaurantID INT;

DESCRIBE country;
ALTER TABLE country CHANGE COLUMN `ï»¿Country Code` `Country Code` INT;


-- 3. Find the Number of Restaurants Based on City and Country

SELECT 
    c.Country,
    r.City,
    COUNT(r.RestaurantID) AS NumberOfRestaurants
FROM restaurants r
JOIN country c ON r.CountryCode = c.`Country Code`
GROUP BY c.Country, r.City
ORDER BY c.Country, NumberOfRestaurants DESC;


-- 4. Find the Number of Restaurants Opened Based on Year, Quarter, and Month

SELECT 
    cal.Year,
    cal.Quarter,
    cal.Monthfullname AS MonthName,
    COUNT(r.RestaurantID) AS RestaurantsOpened
FROM restaurants r
JOIN calendar_table cal ON r.Datekey_Opening = cal.DateKey
GROUP BY cal.Year, cal.Quarter, cal.Monthno, cal.Monthfullname
ORDER BY cal.Year, cal.Monthno;




-- 5. Count the Number of Restaurants Based on Average Ratings

SELECT 
    Rating,
    COUNT(RestaurantID) AS RestaurantCount
FROM restaurants
GROUP BY Rating
ORDER BY Rating DESC;

-- 6. Create Price Buckets Based on Average Price Range and Find the Number of Restaurants in Each Bucket

SELECT 
    CASE 
        WHEN Average_Cost_for_two BETWEEN 0 AND 500 THEN '0 - 500'
        WHEN Average_Cost_for_two BETWEEN 501 AND 1000 THEN '501 - 1000'
        WHEN Average_Cost_for_two BETWEEN 1001 AND 2000 THEN '1001 - 2000'
        WHEN Average_Cost_for_two BETWEEN 2001 AND 5000 THEN '2001 - 5000'
        ELSE '5000+'
    END AS PriceBucket,
    COUNT(RestaurantID) AS RestaurantCount
FROM restaurants
GROUP BY PriceBucket
ORDER BY MIN(Average_Cost_for_two);

-- 7. Calculate the Percentage of Restaurants Based on "Has_Table_booking"

SELECT 
    Has_Table_booking,
    COUNT(RestaurantID) AS TotalRestaurants,
    ROUND((COUNT(RestaurantID) * 100.0 / (SELECT COUNT(*) FROM restaurants)), 2) AS Percentage
FROM restaurants
GROUP BY Has_Table_booking;

-- 8. Calculate the Percentage of Restaurants Based on "Has_Online_delivery"


SELECT 
    Has_Online_delivery,
    COUNT(RestaurantID) AS TotalRestaurants,
    ROUND((COUNT(RestaurantID) * 100.0 / (SELECT COUNT(*) FROM restaurants)), 2) AS Percentage
FROM restaurants
GROUP BY Has_Online_delivery;

-- 9. Develop Charts Based on Cuisines, City, and Ratings

SELECT 
    Cuisines, 
    COUNT(RestaurantID) AS RestaurantCount
FROM restaurants
GROUP BY Cuisines
ORDER BY RestaurantCount DESC
LIMIT 10;

SELECT 
    City, 
    COUNT(RestaurantID) AS RestaurantCount
FROM restaurants
GROUP BY City
ORDER BY RestaurantCount DESC
LIMIT 10;
