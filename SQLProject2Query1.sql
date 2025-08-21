-- SQL Project 2 --
-- Data Cleaning --

SELECT *
FROM dbo.[Nashville Housing];
-------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------
-- Standardize date format by adding and removing columns

SELECT SaleDate, CONVERT(Date, SaleDate) AS NewSaleDate
FROM dbo.[Nashville Housing];

ALTER TABLE dbo.[Nashville Housing]
ADD SaleDateConverted Date;

UPDATE dbo.[Nashville Housing]
SET SaleDateConverted = CONVERT(Date, SaleDate);

-------------------------------------------------------------------------------------
-- Populate property address data

SELECT *
FROM dbo.[Nashville Housing]
WHERE PropertyAddress IS NULL;

SELECT *
FROM dbo.[Nashville Housing]
ORDER BY ParcelID;

SELECT a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, ISNULL(a.PropertyAddress, b.PropertyAddress)
FROM dbo.[Nashville Housing] AS a
JOIN dbo.[Nashville Housing] AS b
	ON a.ParcelID = b.ParcelID
	AND a.[UniqueID ] != b.[UniqueID ]
WHERE a.PropertyAddress IS NULL;

UPDATE a
SET PropertyAddress = ISNULL(a.PropertyAddress, b.PropertyAddress)
FROM dbo.[Nashville Housing] AS a
JOIN dbo.[Nashville Housing] AS b
	ON a.ParcelID = b.ParcelID
	AND a.[UniqueID ] != b.[UniqueID ]
WHERE a.PropertyAddress IS NULL;


-------------------------------------------------------------------------------------
-- Separating address into individual columns (address, city, state)
-- Property Address

SELECT PropertyAddress
FROM dbo.[Nashville Housing];

SELECT SUBSTRING (PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1) AS Address, SUBSTRING (PropertyAddress, CHARINDEX(',', PropertyAddress) +1 , LEN(PropertyAddress)) AS City
FROM dbo.[Nashville Housing];

ALTER TABLE dbo.[Nashville Housing]
ADD PropertySplitAddress NVARCHAR(255);

UPDATE dbo.[Nashville Housing]
SET PropertySplitAddress = SUBSTRING (PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1);

ALTER TABLE dbo.[Nashville Housing]
ADD PropertySplitCity NVARCHAR(255);

UPDATE dbo.[Nashville Housing]
SET PropertySplitCity = SUBSTRING (PropertyAddress, CHARINDEX(',', PropertyAddress) +1 , LEN(PropertyAddress));


-------------------------------------------------------------------------------------
-- Separating address into individual columns (address, city, state)
-- Owner Address

SELECT OwnerAddress
FROM dbo.[Nashville Housing];

SELECT PARSENAME (REPLACE(OwnerAddress,',','.'), 3) AS Address, PARSENAME (REPLACE(OwnerAddress,',','.'), 2) AS City, PARSENAME (REPLACE(OwnerAddress,',','.'), 1) AS State
FROM dbo.[Nashville Housing];

ALTER TABLE dbo.[Nashville Housing]
ADD OwnerSplitAddress NVARCHAR(255);

UPDATE dbo.[Nashville Housing]
SET OwnerSplitAddress = PARSENAME (REPLACE(OwnerAddress,',','.'), 3);

ALTER TABLE dbo.[Nashville Housing]
ADD OwnerSplitCity NVARCHAR(255);

UPDATE dbo.[Nashville Housing]
SET OwnerSplitCity = PARSENAME (REPLACE(OwnerAddress,',','.'), 2);

ALTER TABLE dbo.[Nashville Housing]
ADD OwnerSplitState NVARCHAR(255);

UPDATE dbo.[Nashville Housing]
SET OwnerSplitState = PARSENAME (REPLACE(OwnerAddress,',','.'), 1);


-------------------------------------------------------------------------------------
-- Change Y and N to Yes and No in SoldAsVacant

SELECT DISTINCT (SoldAsVacant), COUNT(SoldAsVacant)
FROM dbo.[Nashville Housing]
GROUP BY SoldAsVacant 
ORDER BY COUNT(SoldAsVacant);

SELECT SoldAsVacant,
CASE 
	WHEN SoldAsVacant = 'Y' THEN 'Yes' 
	WHEN SoldAsVacant = 'N' THEN 'No' 
	ELSE SoldAsVacant 
	END
FROM dbo.[Nashville Housing];

UPDATE dbo.[Nashville Housing]
SET SoldAsVacant = 
CASE 
	WHEN SoldAsVacant = 'Y' THEN 'Yes' 
	WHEN SoldAsVacant = 'N' THEN 'No' 
	ELSE SoldAsVacant 
	END;


-------------------------------------------------------------------------------------
-- Remove duplicates

WITH RowNumCTE AS
(
SELECT *, 
ROW_NUMBER() OVER(
	PARTITION BY ParcelID, PropertySplitAddress, SalePrice, SaleDateConverted, LegalReference
	ORDER BY UniqueID) AS RowNum
FROM dbo.[Nashville Housing]
)
SELECT *
FROM RowNumCTE
WHERE RowNum > 1
ORDER BY PropertySplitAddress;

WITH RowNumCTE AS
(
SELECT *, 
ROW_NUMBER() OVER(
	PARTITION BY ParcelID, PropertySplitAddress, SalePrice, SaleDateConverted, LegalReference
	ORDER BY UniqueID) AS RowNum
FROM dbo.[Nashville Housing]
)
DELETE
FROM RowNumCTE
WHERE RowNum > 1;


-------------------------------------------------------------------------------------
-- Delete unused columns

SELECT *
FROM dbo.[Nashville Housing];

ALTER TABLE dbo.[Nashville Housing]
DROP COLUMN SaleDate;

ALTER TABLE dbo.[Nashville Housing]
DROP COLUMN PropertyAddress;

ALTER TABLE dbo.[Nashville Housing]
DROP COLUMN OwnerAddress;

ALTER TABLE dbo.[Nashville Housing]
DROP COLUMN TaxDistrict;

-------------------------------------------------------------------------------------
-- Final Table

SELECT *
FROM dbo.[Nashville Housing];

-------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------