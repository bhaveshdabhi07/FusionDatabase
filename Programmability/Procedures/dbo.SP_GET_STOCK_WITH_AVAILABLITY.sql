SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_STOCK_WITH_AVAILABLITY]
(
@UserID int,
@Search varchar(5000),
@ContainerID int = null
)
--Created by  :     
--Created date  :      
--Last modified by : Bhavesh Dabhi   
--Last modified date: 2025/09/08    
--Comments   : Added ContainerID filter
AS

DECLARE @UserStockTypes VARCHAR(1000) = (SELECT TOP 1 ISNULL(Producttypes,'') FROM USers WHERE UserID = @UserID)  
DECLARE @UserStockSubTypes VARCHAR(1000) = (SELECT TOP 1 ISNULL(Productsubtypes,'') FROM USers WHERE UserID = @UserID)  

IF OBJECT_ID('tempdb..#Stock') IS NOT NULL DROP TABLE #Stock  
  
CREATE TABLE #Stock  
(  
StockID bigint,  
ContainerID bigint,  
StockBatchID bigint,  
Container varchar(4000),  
[Type] varchar(4000),  
[SubType] varchar(4000),  
[Code] varchar(4000),   
[Description] varchar(4000),  
[Barcode] varchar (4000),   
SerialNumber varchar(255),  
BatchNumber varchar(255),  
Pieces float,  
Dimensions varchar(1000),  
Unit varchar(4000),  
QtyInContainer money,  
QtyOnSO money,  
QtyNeededForManufacture money,  
Available money,   
QtyOnPO money,  
QtyBeingManufactured money,  
QtyRequiredOnThisDoc money,   
LeadTime float  
)  

DECLARE @Date as varchar(20)  
SET @Date = CONVERT(varchar, getdate(),111) + ' 23:59:59'  
 
 
INSERT INTO #Stock  
EXEC SP_Stock_Availability @Date,0,1,1,1,0,''  

select top 100
 STK.StockID as ID,   
 STK.StockCode as Name,   
 STK.StockDescription as Description,   
 STK.RequiresScanning,
 STK.RequiresBatchNo,
 ISNULL(SA.Available,0) as [QtyAvailable],   
 ISNULL(SA.QtyInContainer,0) as QtyInContainer,
 CASE WHEN ISNULL(SP.CostPriceExBuffer,0) > 0 THEN ISNULL(SP.CostPriceEx,0) * ((ISNULL(SP.CostPriceExBuffer,0) + 100) / 100 ) ELSE ISNULL(SP.CostPriceEx,0) END as [CostPriceX] 
from AccStock stk
--Get the B2B or B2C or Sales Rep info:  
CROSS JOIN (SELECT top 1 UserID, Default_Customer, DefaultContainerID  FROM Users WHERE UserID = @UserID) U   
--Get all containers that this user is allowed to see (based on division):  
CROSS JOIN (SELECT Distinct LinklookupID, LinkedTo, Value, LinkedTo2 FROM LinkLookup where class = 'StockContainer' and LinkedTo in (SELECT divisionid from UserDivisions where userID = @UserID)) LLC  
--Get all containers that this user is allowed to see (based on user limitations):  
LEFT JOIN (SELECT * FROM UserContainers Where @ContainerID IS NULL OR ContainerID = @ContainerID) UC  
 ON U.UserID = UC.UserID AND LLC.LinkLookupID = UC.ContainerID   
--Get a count to see if this user is actually limited to any containers:  
LEFT JOIN (SELECT Count(UserContainerID) as [UserLimitedContainerCount] FROM UserContainers where UserID = @UserID) UCC  
 ON 1 = 1  
LEFT JOIN (SELECT StockID,ContainerID, Available,QtyInContainer  FROM #Stock ) SA  
 ON STK.StockID = SA.StockID  AND LLC.LinkLookupID = SA.ContainerID   
--Get all price lists  
LEFT JOIN ( SELECT  StockId, CostPriceEx as [CostPriceEx], (SellingPriceEx) as [SellingPriceEx], (MinSellingPriceEx ) as [MinSellingPriceEx], CostPriceExBuffer, DivisionID, PriceCategoryID,NoDiscountAllowed FROM AccStockPrice WHERE (ISNULL(NeverExpire,0) = 1 OR GETDATE() BETWEEN ValidFrom AND ValidTo)) SP  
 ON STK.StockID = SP.StockID AND LLC.LinkedTo = SP.DivisionId   
where ISNULL(stk.IsHidden,0) != 1
AND (@Search IS NULL OR stk.StockCode LIKE '%'+@Search+'%' OR stk.StockDescription LIKE '%'+@Search+'%')
AND ((CharIndex(',' + convert(varchar, STK.StockType) + ',' ,  ',' + @UserStockTypes + ',') > 0) OR @UserStockTypes = '')  
AND ((CharIndex(',' + convert(varchar, STK.StockID) + ',' ,  ',' + @UserStockSubTypes + ',') > 0) OR @UserStockSubTypes = '')  
AND ((isnull(UCC.UserLimitedContainerCount,0) = 0  OR UC.UserContainerID is not null))
GO