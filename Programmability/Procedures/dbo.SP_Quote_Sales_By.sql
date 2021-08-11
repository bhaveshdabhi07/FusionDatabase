SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[SP_Quote_Sales_By] 
(@UserID NVARCHAR(MAX),
@GroupName varchar(5000),
@StartDate datetime,
@EndDate datetime,
@DivisionID NVARCHAR(MAX),
@ReportCateGoryID NVARCHAR(MAX)
)

AS

-------------------------------------------------------
--Created By:  Freddy Schlechter
--Created Date: 2020/07/10
--Modified By: Freddy Schlechter
--Modified Date: 2020/08/28
--Comment:  Changed to only display results for Accepted Quotes
-------------------------------------------------------

--DECLARE @GroupName varchar(50) = 'Created By'

IF OBJECT_ID('tempdb..#TempSales') IS NOT NULL
DROP TABLE #TempSales

CREATE TABLE #TempSales 
(
DocID Bigint,
PreviousDocID Bigint,
Revision int,
LineID Bigint, 
EntityID Int,
Ref varchar(255),
DateCompleted datetime,
DivisionID bigint,
StockID bigint,
StockCode varchar (4000),
StockDescription varchar(4000),
Qty money,
EstCost money,
Discount money,
TotalExVat money,
TotalVat money, 
TotalInclVat money,
ReportCategoryID bigint, 
SalesRepID int,
SalesConsID int,
StockTypeID int,
StockSubTypeID int,
CreatedBy bigint
)

INSERT INTO #TempSales 
SELECT  
		DD.DocID,
		DM.PreviousDocID,
		DM.Revision,
		DD.LineID,
		DM.Entityid,
		DM.ClientPO as [Ref], 
		DM.DateCompleted,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID], 
		DD.StockID,
		DD.StockCode,
		DD.StockDescription,
		DD.Qty as [Qty],
		ISNULL(CostPriceEx, 0) * qty AS [EstCost],
		ISNULL(1 * (- PriceEx * Qty * (( isnull(discperc,0))/100)),0) as [Discount],
		ISNULL(1 * (PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(HandlingFeePerc, 0) / 100 + 1)),0)  as [TotalExVAT],
		ISNULL(1 * (PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(HandlingFeePerc, 0) / 100 + 1) * (ISNULL(DD.Tax, 0) / 100)),0) AS [TotalVAT],
		ISNULL(1 * (PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(HandlingFeePerc, 0) / 100 + 1) * (ISNULL(DD.Tax, 0) / 100 + 1)),0) AS [TotalInclVAT],
		DD.ReportCategoryID,
		DM.SalesRepID,
		E.SalesConsID,
		STK.StockType,
		STK.SubTypeID,
		DM.CreatedBy
		FROM COST_ESTIMATE_DETAIL DD
		LEFT JOIN (SELECT DocID,DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,ClientPO,Memo, Currency, ProjectID,SalesRepID,PreviousDocID,Revision,CreatedBy FROM COST_ESTIMATE_MASTER) DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT StockID, JournalID,IsTangible,BalanceSheetOnly,StockType, SubTypeID, SoldBy  FROM AccStock) STK
		ON DD.Stockid = STK.StockID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON DD.ReportCategoryID = RC.LookupID
		LEFT JOIN (SELECT EntityID, SalesConsID FROM entity) E
		ON DM.EntityID = E.EntityID 
		WHERE isnull(DD.ComponentOfLineID,0) = 0
		AND ISNULL(DD.StockID,0) <> 0
		AND(CAST(DM.DateCompleted as date) >= CAST(@StartDate as date) AND CAST(DM.DateCompleted as date) <= CAST(@EndDate as date))
		AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar, DM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
		AND (@UserID IS NULL OR CharIndex(',' + convert(varchar, DM.CreatedBy) +',' ,  ',' + @UserID + ',') > 0)
		AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar, DD.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
		AND DM.DocStatus = 'Accepted'


IF @GroupName = 'Detailed'
BEGIN

	SELECT 
	lDiv.Value as [Division],
	T.DateCompleted as [Date],
	ISNULL(left('00000000', 8- len(CASE WHEN isnull(T.Revision,0) > 0 then isnull(T.PreviousDocID,T.DocID) ELSE  T.DocID END)) + convert(varchar,CASE WHEN isnull(T.Revision,0) > 0 then isnull(T.PreviousDocID,T.DocID) ELSE  T.DocID END),0) as [DocNo],
	E.accountnum as [ClientAccount],
	E.Company as [Client],
	U.[SalesConsultant],
	UR.[SalesRep],
	LT.Value as [Type], 
	LST.Value as [SubType],
	T.StockCode as [Code],
	T.StockDescription as [Description],
	LRC.Value as [ReportCategory],
	sum(isnull(Qty,0)) as [Qty],
	sum(isnull(EstCost,0)) as [EstCost],
	sum(isnull(Discount,0)) as [Discount],
	sum(isnull(TotalExVat,0)) as [TotalExVAT],
	sum(isnull(TotalVat,0)) as [TotalVAT],
	sum(isnull(TotalInclVat,0)) as [TotalInclVAT],
	sum(isnull(TotalExVat,0) - isnull(EstCost,0)) as [GrossProfit],
	CAST( CASE WHEN sum(isnull(EstCost,0)) <> 0 THEN
		((sum(isnull(TotalExVat,0)) - sum(isnull(EstCost,0))) / abs(sum(isnull(EstCost,0)))) * 100
	ELSE 0 END as money) as [MarkupPerc],
	CAST( CASE WHEN sum(isnull(TotalExVat,0)) <> 0 THEN
		((sum(isnull(TotalExVat,0)) - sum(isnull(EstCost,0))) / abs(sum(isnull(TotalExVat,0)))) *100
	ELSE 0 END as money) as [MarginPerc]
	FROM #TempSales T
	LEFT JOIN Lookup LDiv 
		ON T.DivisionID = LDiv.LookupID 
	LEFT JOIN (SELECT EntityID, Company, AccountNum, SalesConsID  FROM Entity) E
		ON T.EntityID = E.Entityid 
	LEFT JOIN (SELECT StockID , StockType, SubTypeID FROM accStock) STK
		ON T.StockID = STK.StockID 
	LEFT JOIN Lookup LT
		ON STK.StockType = LT.LookupID 
	LEFT JOIN LinkLookup LST
		ON STK.SubTypeID  = LST.LinkLookupID 
	LEFT JOIN Lookup LRC
		ON T.ReportCategoryID = LRC.LookupID
	LEFT JOIN (SELECT UserID,ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '') AS [SalesConsultant]  FROM Users) U
		ON T.SalesRepID = U.UserID
	LEFT JOIN (SELECT StaffID,ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '') AS [SalesRep]  FROM Staff) UR
		ON E.SalesConsID  = UR.StaffID
	GROUP BY T.DateCompleted ,E.accountnum, E.Company , LDiv.value, 
	U.[SalesConsultant],UR.[SalesRep], LT.Value, LST.Value,T.StockCode, T.StockDescription, LRC.Value,T.Revision,T.PreviousDocID,T.DocID
	ORDER BY Client, StockCode 

END

IF  @GroupName like 'Type' 
BEGIN
	SELECT 
	lDiv.Value as [Division],
	LT.Value as [Type],
	LST.Value  as [SubType],
	sum(isnull(Qty,0)) as [Qty],
	sum(isnull(EstCost,0)) as [EstCost],
	sum(isnull(Discount,0)) as [Discount],
	sum(isnull(TotalExVat,0)) as [TotalExVAT],
	sum(isnull(TotalVat,0)) as [TotalVAT],
	sum(isnull(TotalInclVat,0)) as [TotalInclVAT],
	sum(isnull(TotalExVat,0) - isnull(EstCost,0)) as [GrossProfit],
	CAST( CASE WHEN sum(isnull(EstCost,0)) <> 0 THEN
		((sum(isnull(TotalExVat,0)) - sum(isnull(EstCost,0))) / abs(sum(isnull(EstCost,0)))) * 100
	ELSE 0 END as money) as [MarkupPerc],
	CAST( CASE WHEN sum(isnull(TotalExVat,0)) <> 0 THEN
		((sum(isnull(TotalExVat,0)) - sum(isnull(EstCost,0))) / abs(sum(isnull(TotalExVat,0)))) *100
	ELSE 0 END as money) as [MarginPerc]
	FROM #TempSales T
	LEFT JOIN Lookup LDiv 
		ON T.DivisionID = LDiv.LookupID 
	LEFT JOIN (SELECT StockID, StockType, SubTypeID  FROM AccStock) STK
		ON T.StockID =STK.StockID
	LEFT JOIN Lookup LT
		ON LT.LookupID = STK.StockType 
	LEFT JOIN LinkLookup LST
		ON STK.SubTypeID  = LST.LinkLookupID 
	GROUP BY LDiv.value,LT.Value, LST.Value
	ORDER BY  LT.Value, LST.Value
END

IF  @GroupName = 'Created By' 
BEGIN
SELECT 
	lDiv.Value as [Division],
	UR.[SalesRep],
	sum(isnull(Qty,0)) as [Qty],
	sum(isnull(EstCost,0)) as [EstCost],
	sum(isnull(Discount,0)) as [Discount],
	sum(isnull(TotalExVat,0)) as [TotalExVAT],
	sum(isnull(TotalVat,0)) as [TotalVAT],
	sum(isnull(TotalInclVat,0)) as [TotalInclVAT],
	sum(isnull(TotalExVat,0) - isnull(EstCost,0)) as [GrossProfit],
	CASE WHEN SUM(isnull(EstCost,0)) <> 0 THEN
		((sum(isnull(TotalExVat,0)) - sum(isnull(EstCost,0))) / abs(sum(isnull(EstCost,0)))) * 100
	ELSE 0 END as [MarkupPerc],
	CASE WHEN sum(isnull(TotalExVat,0)) <> 0 THEN
		((sum(isnull(TotalExVat,0)) - sum(isnull(EstCost,0))) / abs(sum(isnull(TotalExVat,0)))) *100
	ELSE 0 END as [MarginPerc]
	FROM #TempSales T
	LEFT JOIN Lookup LDiv 
		ON T.DivisionID = LDiv.LookupID 
	LEFT JOIN (SELECT UserID,ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '') AS [SalesRep]  FROM Users) UR
		ON T.CreatedBy  = UR.UserID
	GROUP BY LDiv.value, UR.[SalesRep]
	ORDER BY  UR.[SalesRep] 
END

IF  @GroupName = 'Sales Rep' 
BEGIN
SELECT 
	lDiv.Value as [Division],
	UR.[SalesRep] ,
	sum(isnull(Qty,0)) as [Qty],
	sum(isnull(EstCost,0)) as [EstCost],
	sum(isnull(Discount,0)) as [Discount],
	sum(isnull(TotalExVat,0)) as [TotalExVAT],
	sum(isnull(TotalVat,0)) as [TotalVAT],
	sum(isnull(TotalInclVat,0)) as [TotalInclVAT],
	sum(isnull(TotalExVat,0) - isnull(EstCost,0)) as [GrossProfit],
	CASE WHEN SUM(isnull(EstCost,0)) <> 0 THEN
		((sum(isnull(TotalExVat,0)) - sum(isnull(EstCost,0))) / abs(sum(isnull(EstCost,0)))) * 100
	ELSE 0 END as [MarkupPerc],
	CASE WHEN sum(isnull(TotalExVat,0)) <> 0 THEN
		((sum(isnull(TotalExVat,0)) - sum(isnull(EstCost,0))) / abs(sum(isnull(TotalExVat,0)))) *100
	ELSE 0 END as [MarginPerc]
	FROM #TempSales T
	LEFT JOIN Lookup LDiv 
		ON T.DivisionID = LDiv.LookupID 
	LEFT JOIN (SELECT EntityID, SalesconsID FROM Entity ) E
		ON T.EntityID = E.EntityID
	LEFT JOIN (SELECT StaffID,ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '') AS [SalesRep]  FROM Staff) UR
		ON E.SalesConsID  = UR.StaffID
	GROUP BY LDiv.value, UR.[SalesRep]
	ORDER BY  UR.[SalesRep] 
END


IF  @GroupName like 'Sales Consultant' 
BEGIN
	SELECT 
	lDiv.Value as [Division],
	U.[SalesConsultant] ,
	sum(isnull(Qty,0)) as [Qty],
	sum(isnull(EstCost,0)) as [EstCost],
	sum(isnull(Discount,0)) as [Discount],
	sum(isnull(TotalExVat,0)) as [TotalExVAT],
	sum(isnull(TotalVat,0)) as [TotalVAT],
	sum(isnull(TotalInclVat,0)) as [TotalInclVAT],
	sum(isnull(TotalExVat,0) - isnull(EstCost,0)) as [GrossProfit],
	CAST( CASE WHEN sum(isnull(EstCost,0)) <> 0 THEN
		((sum(isnull(TotalExVat,0)) - sum(isnull(EstCost,0))) / abs(sum(isnull(EstCost,0)))) * 100
	ELSE 0 END as money) as [MarkupPerc],
	CAST( CASE WHEN sum(isnull(TotalExVat,0)) <> 0 THEN
		((sum(isnull(TotalExVat,0)) - sum(isnull(EstCost,0))) / abs(sum(isnull(TotalExVat,0)))) *100
	ELSE 0 END as money) as [MarginPerc]
	FROM #TempSales T
	LEFT JOIN Lookup LDiv 
		ON T.DivisionID = LDiv.LookupID 
	LEFT JOIN (SELECT UserID,ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '') AS [SalesConsultant]  FROM Users) U
		ON T.SalesRepID = U.UserID
	GROUP BY LDiv.value, U.[SalesConsultant] 
	ORDER BY  U.[SalesConsultant] 
END

IF  @GroupName like 'Item' 
BEGIN
	SELECT 
	lDiv.Value as [Division],
	T.StockCode as [Code],
	T.StockDescription as [Description],
	LT.Value as [Type],
	LST.Value as [SubType],
	sum(isnull(Qty,0)) as [Qty],
	sum(isnull(EstCost,0)) as [EstCost],
	sum(isnull(Discount,0)) as [Discount],
	sum(isnull(TotalExVat,0)) as [TotalExVAT],
	sum(isnull(TotalVat,0)) as [TotalVAT],
	sum(isnull(TotalInclVat,0)) as [TotalInclVAT],
	sum(isnull(TotalExVat,0) -isnull(EstCost,0)) as [GrossProfit],
	CAST( CASE WHEN sum(isnull(EstCost,0)) <> 0 THEN
		((sum(isnull(TotalExVat,0)) - sum(isnull(EstCost,0))) / abs(sum(isnull(EstCost,0)))) * 100
	ELSE 0 END as money) as [MarkupPerc],
	CAST( CASE WHEN sum(isnull(TotalExVat,0)) <> 0 THEN
		((sum(isnull(TotalExVat,0)) - sum(isnull(EstCost,0))) / abs(sum(isnull(TotalExVat,0)))) *100
	ELSE 0 END as money) as [MarginPerc]
	FROM #TempSales T
	LEFT JOIN Lookup LDiv 
		ON T.DivisionID = LDiv.LookupID 
	LEFT JOIN Lookup LT
		ON T.StockTypeID = LT.LookupID
	LEFT JOIN LinkLookup LST
		ON T.StockSubTypeID = LST.LinkLookupID 
	GROUP BY LDiv.value, T.StockCode, T.StockDescription , LST.Value, LT.Value
	ORDER BY T.StockCode, T.StockDescription 
END

IF  @GroupName like 'Client' 
BEGIN
	SELECT 
	lDiv.Value as [Division],
	E.AccountNum as [ClientAccount],
	E.Company as [Client],
	U.[SalesConsultant] ,
	UR.[SalesRep] ,
	sum(isnull(Qty,0)) as [Qty],
	sum(isnull(EstCost,0)) as [EstCost],
	sum(isnull(Discount,0)) as [Discount],
	sum(isnull(TotalExVat,0)) as [TotalExVAT],
	sum(isnull(TotalVat,0)) as [TotalVAT],
	sum(isnull(TotalInclVat,0)) as [TotalInclVAT],
	sum(isnull(TotalExVat,0) - isnull(EstCost,0)) as [GrossProfit],
	CAST( CASE WHEN sum(isnull(EstCost,0)) <> 0 THEN
		((sum(isnull(TotalExVat,0)) - sum(isnull(EstCost,0))) / abs(sum(isnull(EstCost,0)))) * 100
	ELSE 0 END as money) as [MarkupPerc],
	CAST( CASE WHEN sum(isnull(TotalExVat,0)) <> 0 THEN
		((sum(isnull(TotalExVat,0)) - sum(isnull(EstCost,0))) / abs(sum(isnull(TotalExVat,0)))) *100
	ELSE 0 END as money) as [MarginPerc]
	FROM #TempSales T
	LEFT JOIN Lookup LDiv 
		ON T.DivisionID = LDiv.LookupID 
	LEFT JOIN (SELECT EntityID, Company, AccountNum, SalesConsID  FROM Entity) E
		ON T.Entityid = E.Entityid 
	LEFT JOIN (SELECT UserID,ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '') AS [SalesConsultant]  FROM Users) U
		ON T.SalesRepID = U.UserID
	LEFT JOIN (SELECT StaffID,ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '') AS [SalesRep]  FROM Staff) UR
		ON E.SalesConsID  = UR.StaffID
	GROUP BY LDiv.value, E.Accountnum, E.Company, U.[SalesConsultant],UR.[SalesRep]
	ORDER BY E.accountnum, E.Company
END
GO