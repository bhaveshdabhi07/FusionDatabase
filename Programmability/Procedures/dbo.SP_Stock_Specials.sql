SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_Stock_Specials] 
(
@EntityID as int,
@DivisionID as int,
@ContainerID as int
)
AS

--Created by : Hal Fynn
--Created date : 2017/12/06 14:05
--Last modified : 2017/12/06 18:03

/*
DECLARE @EntityID as int
DECLARE @DivisionID as int
DECLARE @ContainerID as int
SET @EntityID = 50
SET @DivisionID = 1
SET @ContainerID = 1
*/


SET NOCOUNT ON
SET ANSI_WARNINGS OFF

DECLARE @Stock as TABLE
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
BatchNumber	varchar(255),
Pieces float,
Dimensions varchar(1000),
Unit varchar(4000),
QtyInContainer money,
QtyOnSO money,
QtyNeededForManufacture money,
Available money,	
QtyOnPO	money,
QtyBeingManufactured money,
QtyRequiredOnThisDoc money,	
LeadTime float
)
DECLARE @Date as varchar(20)
SET @Date = CONVERT(varchar, getdate(),111)
INSERT INTO @Stock
EXEC SP_Stock_Availability @Date,0,1,1,1,0,''


SELECT STK.StockID, STK.StockCode, STK.StockDescription, SA.Available as [QtyAvailable], SA.QtyInContainer,
isnull(ER.Currency,'') as [Currency], isnull(TT.TaxTypeID,TTT.TaxTypeID) as [TaxTypeID], isnull(TT.TaxTypeName, TTT.TaxTypeName ) as [TaxTypeName] , isnull(TT.TaxPercentage ,TTT.TaxPercentage ) as [TaxPercent],
STKP.CostPriceEx as [UnitCostExVAT],
STKP.SellingPriceEx as [UnitPriceExVAT],
STKP.MinSellingPriceEx as [MinUnitPriceExVAT],
0 as [DiscountFixed], 0 as [DiscountPercent] ,
STK.StockType as [StockTypeID], LT.Value as [StockType], STK.SubTypeID as [StockSubTypeID], LLST.Value as [StockSubType],STK.Specifications,
isnull(STK.[Length],0)/1000 as [Length(m)], isnull(STK.[Width],0) /1000 as [Width(m)], isnull(STK.[Height],0) /1000 as [Height(m)], isnull(STK.[Weight],0) /1000 as [Weight(kg)],
STK.Additional1, STK.Additional2, STK.Additional3, STK.Additional4, LAdd5.value as [Additional5], LAdd6.value as [Additional6] , STK.Additional7, STK.Additional8, LAdd9.value as [Additional9], LAdd10.value as [Additional10],
STK.StockImage 
FROM AccStock STK
LEFT JOIN Lookup LT
	ON STK.StockType  = LT.LookupID 
LEFT JOIN LinkLookup LLST 
	ON STK.SubTypeID = LLST.LinkLookupID 
LEFT JOIN Lookup LAdd5
	ON STK.Additional5   = LAdd5.LookupID 
LEFT JOIN Lookup LAdd6
	ON STK.Additional6  =  LAdd6.LookupID 
LEFT JOIN Lookup LAdd9
	ON STK.Additional9  =  LAdd9.LookupID 
LEFT JOIN Lookup LAdd10
	ON STK.Additional10  =  LAdd10.LookupID  
LEFT JOIN (SELECT * FROM AccStockPrice where  DivisionId = @DivisionID AND GETDATE() BETWEEN ValidFrom and ValidTo )STKP
	ON STK.StockID = STKP.StockId 
LEFT JOIN Lookup LPC
      ON STKP.PriceCategoryID = LPC.LookupID 
LEFT JOIN (SELECT Top 1 EntityID, TaxTypeID,Currency, CreditLimit FROM Entity WHERE EntityID = @EntityID ) E
	ON E.EntityID = @EntityID 
LEFT JOIN AccTaxType TT 
	ON E.TaxTypeID = TT.TaxTypeID 
LEFT JOIN AccTaxType TTT 
	ON  TTT.IsDefault = 1 
LEFT JOIN ExchangeRates ER
	ON E.Currency = ER.ExchangeRateID 
LEFT JOIN (SELECT StockID,ContainerID, Available,QtyInContainer  FROM @Stock WHERE ContainerID = @ContainerID ) SA
	ON STK.StockID = SA.StockID 
WHERE 
(STK.showonB2B = 1 OR STK.ShowonB2C = 1)
AND
isnull(SA.Available,0) > 0
AND
(LPC.Value like '%special%' OR LPC.Value like '%promo%' )

SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO