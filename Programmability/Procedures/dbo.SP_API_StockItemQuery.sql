SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_API_StockItemQuery]
(
@UserID bigint, @FilterStockID bigint , @FilterStockCode varchar(4000), @FitlerStockDescription varchar (4000), @FilterRentableOnly bit, @FilterTangibleOnly bit , @FilterIntangibleOnly bit
)
AS
--Created by : Hal Fynn
--Created date : 2018/06/07 20:21
--Last modified by : Hal Fynn
--Last modified : 2018/06/07 20:21

SELECT
STK.StockID,
isnull(STK.DateCreated,'2000/01/01') as [DateCreated],
isnull(STK.DateModified,'2000/01/01')  as [DateLastEdited],
STK.StockCode,
STK.StockDescription,
isnull(STK.Barcode,'') as [Barcode],
STK.StockType  as [StockTypeID],
LST.Value as [StockType],
STK.SubTypeID as [StockSubTypeID],
LLSST.Value as [StockSubType],
isnull(STK.IsTangible,0) as [IsTangible],
isnull(STK.IsManufactured ,0) as [IsManufactured],
isnull(STK.IsRentable,0) as [IsRentable],
isnull(STK.RentalPeriodType,0) as [DefaultRentalPeriodType],
isnull(STK.RentalDuration,0) as [DefaultRentalPeriod] ,
isnull(STK.RequiresDeposit,0) as  [RequiresRentalDeposit] ,
isnull(STK.DepositValue,0) as  [RentalDepositValue],
isnull(STK.IsSplittable,0) as [IsSplittable],
isnull(STK.SplitType,0) as [SplitType],
isnull(STK.RequiresScanning,0) as  [RequiresSerialNumber],
isnull(STK.RequiresBatchNo,0) as [RequiresBatchNumber],
STK.PurchasedBy as  [PurchaseUnitOfMeasurementID] ,
PUOM.Value as [PurchaseUnitOfMeasurement],
STK.SoldBy as [SalesUnitOfMeasurementID] ,
SUOM.Value as [SalesUnitOfMeasurement],
STK.SoldByToPurchasedByRatio  as [SalesToPurchaseRatio] ,
STK.JournalID as  [GLGroupID] ,
LGL.Value as [GLGroupName],
GLAss.GLCode as [GLAssetAccountNumber],
GLCos.GLCode as [GLCostOfSalesAccountNumber] ,
GLInc.GLCode as [GLIncomeAccountNumber] ,
GLExp.GLCode as [GLExpenseAccountNumber]
FROM AccStock STK
LEFT JOIN Lookup LST
ON STK.StockType = LST.LookupID
LEFT JOIN LinkLookup LLSST
ON STK.SubTypeID = LLSST.LinkLookupID
LEFT JOIN Lookup PUOM
ON STK.PurchasedBy = PUOM.LookupID
LEFT JOIN Lookup SUOM
ON STK.SoldBy = SUOM.LookupID
LEFT JOIN Lookup LGL
ON STK.JournalID = LGL.LookupID
LEFT JOIN (SELECT Max(GLCode) as [GLCode], GLCategoryID   FROM AccGLCode WHERE GLType = 'ASSET' Group by GLCategoryID) GLAss
ON STK.JournalID = GLAss.GLCategoryID
LEFT JOIN (SELECT Max(GLCode) as [GLCode], GLCategoryID   FROM AccGLCode WHERE GLType = 'INCOME' Group by GLCategoryID) GLInc
ON STK.JournalID = GLInc.GLCategoryID
LEFT JOIN (SELECT Max(GLCode) as [GLCode], GLCategoryID   FROM AccGLCode WHERE GLType = 'COST OF SALES' Group by GLCategoryID) GLCos
ON STK.JournalID = GLCos.GLCategoryID
LEFT JOIN (SELECT Max(GLCode) as [GLCode], GLCategoryID   FROM AccGLCode WHERE GLType = 'EXPENSE' Group by GLCategoryID) GLExp
ON STK.JournalID = GLExp.GLCategoryID
WHERE isnull(stk.IsHidden ,0) = 0
AND ( Stk.Stockid = @FilterStockID OR isnull(@FilterStockID,0) = 0  )
AND ( STK.StockCode like '%' + @FilterStockCode + '%' OR isnull(@FilterStockCode,'') = '' )
AND ( STK.StockDescription like '%' + @FitlerStockDescription + '%' OR isnull(@FitlerStockDescription,'') = '' )
AND ( isnull(STK.IsRentable,0)  =@FilterRentableOnly   OR isnull(@FilterRentableOnly,0) = 0  )
AND ( isnull(STK.IsTangible,0)  =@FilterTangibleOnly   OR isnull(@FilterTangibleOnly,0) = 0  )
AND ( isnull(STK.IsTangible,0)  <> @FilterIntangibleOnly   OR isnull(@FilterIntangibleOnly,0) = 0  )
GO