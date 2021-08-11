SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_MultiBilling_Graph]
(@StartDate datetime,
 @EndDate datetime,
 @DivisionID nvarchar(max) = NULL,
 @StatusName nvarchar(max) = NULL,
 @InvoiceType nvarchar(max) = NULL)
 AS

 -------------------------------------------
 --CREATED BY	:	Freddy Schlechter
 --CREATED Date	:	2021-03-09
 -------------------------------------------


--DECLARE @StartDate datetime = '2021-01-01'
--DECLARE @EndDate datetime = '2021-03-31'
--DECLARE @DivisionID nvarchar(max) = ('3028,3525,3526')
--DECLARE @StatusName nvarchar(max) = ('Active,Contract Complete,On-Hold,Cancelled,ACCOUNT QUERIES')


DECLARE @CalendarStart datetime = DATEADD(year,-1,@StartDate)
DECLARE @CalendarEnd datetime = DATEADD(day,-1,DATEADD(month,1,@StartDate))

DECLARE @Calendar datetime = @StartDate


DECLARE @CalDay as TABLE
(CalDay datetime)

WHILE @Calendar <= @EndDate
BEGIN
Insert Into @CalDay
Select
@Calendar

SET @Calendar = DATEADD(MONTH,1,@Calendar)
END

DECLARE @BillingTable as Table
(Total decimal(18,2),
InvoiceType varchar(500),
Year int,
Month int,
MonthName varchar(500)
)

WHILE @CalendarEnd <= @EndDate
BEGIN
INSERT INTO @BillingTable (Total,InvoiceType,Year,Month,MonthName)

SELECT
   SUM(ISNULL([A].[Total Ex. VAT],0)) AS [Total]
   ,LIT.Value AS [InvoiceType],
   YEAR(@CalendarStart) as [Year],
   MONTH(@CalendarStart) as [Month],
   DATENAME(MONTH,@CalendarStart) as [MonthName]
FROM	( 
		SELECT 
		DM.DocID AS [DocID],
		DM.DocType AS [Doc. Type],
		LEFT('00000000', 8 - LEN(DM.DocNo)) + CONVERT(VARCHAR, DM.DocNo) AS [Doc. No.],
		DM.DivisionID AS [DivisionID],
		DM.EntityID,
		ISNULL(DM.UseEC, 0) AS [UseEC],
		[ClientPO],
		P.ProjectName AS [Project],
		ISNULL(DM.Memo, '') AS Notes,
		DateCreated AS [Created],
		DateCompleted AS [Doc. Date],
		DocStatus AS [Status],
		DM.SalesRepID AS [SalesRepID],
		DM.CreatedBy,
		DM.Currency,
		DM.AttentionOf,
		CONVERT(VARCHAR, CAST(DM.ROE AS MONEY), 1) AS [R.O.E.],
		CASE DM.DocType WHEN 'Credit Note' THEN -1 ELSE 1	END * ([DD].[Total Ex. VAT] / ISNULL(DM.ROE, 1)) AS [Total Ex. VAT],
		CASE DM.DocType	WHEN 'Credit Note' THEN -1	ELSE 1	END * (([DD].[Total Incl. VAT] - [DD].[Total Ex. VAT]) / ISNULL(DM.ROE, 1)) AS [Total VAT],
		CASE DM.DocType	WHEN 'Credit Note' THEN -1	ELSE 1	END * ([DD].[Total Incl. VAT] / ISNULL(DM.ROE, 1)) AS [Total Incl. VAT],
		CASE DM.DocType	WHEN 'Credit Note' THEN -1	ELSE 1 END * ([DD].[Est. Cost] / ISNULL(DM.ROE, 1)) AS [Est. Cost],
		DM.[Period],
		DM.BatchID,
		DM.Startdate,
		DM.EndDate,
		DM.OCInterval,
		InvoiceTypeID,
		RuleID
		FROM BILLING_MASTER DM
		LEFT JOIN ( SELECT DocID ,SUM(PriceEx * Qty * ((100 - ISNULL(DiscPerc, 0)) / 100)) AS [Total Ex. VAT],
					SUM(PriceEx * Qty * ((100 - ISNULL(DiscPerc, 0)) / 100) * (ISNULL(Tax, 0) / 100 + 1)) AS [Total Incl. VAT],
					CAST(SUM(ISNULL(CostPriceEx, 0) * Qty) AS MONEY) AS [Est. Cost],
					SUM(PriceEx * Qty * ((ISNULL(DiscPerc, 0)) / 100)) AS [Total Discount]
					FROM BILLING_DETAIL
					WHERE ISNULL(ComponentOfLineID, 0) = 0
					GROUP BY DocID) DD
			ON DM.DocID = DD.Docid
		LEFT JOIN (SELECT	MAX(StockID) AS [StockID]  ,DocID ,StockDescription	FROM BILLING_DETAIL	WHERE stockid = -5	GROUP BY DocID,StockDescription) SD
			ON DM.DocID = SD.DocID
		LEFT JOIN (SELECT ProjectID,ProjectName FROM Projects) P
			ON DM.ProjectID = P.ProjectID
		WHERE ISNULL(DM.IsCreditor, 0) = 0
	) A
LEFT JOIN (SELECT UserID ,ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '') AS [Consultant] FROM Users) U
	ON A.SalesRepID = U.UserID
LEFT JOIN (SELECT LookupID,Value FROM Lookup WHERE class = 'Divisions') LD
	ON A.DivisionID = LD.LookupID
LEFT JOIN (SELECT EntityID,
			CASE WHEN ISNULL(Accountnum, '') = '' THEN CONVERT(VARCHAR, EntityID) ELSE Accountnum END AS [AccountNum],
			Company,SalesConsID,AlternateCompanyID	FROM Entity) E
	ON A.EntityID = E.EntityID AND ISNULL(A.useEC, 0) = 0
LEFT JOIN (SELECT EntityID,
			CASE WHEN ISNULL(Accountnum, '') = '' THEN CONVERT(VARCHAR, EntityID) ELSE Accountnum END AS [AccountNum],
			Company ,SalesConsID FROM Entity) EH
	ON E.AlternateCompanyID = EH.EntityID AND ISNULL(A.useEC, 0) = 0
LEFT JOIN (SELECT EntityContactID,
			CASE WHEN ISNULL(Accountnum, '') = '' THEN CONVERT(VARCHAR, EntityContactID) ELSE Accountnum END AS [AccountNum],
			ISNULL(Firstname, '') + ' ' + ISNULL(surname, '') AS [Contact] FROM EntityContact) EC
	ON A.Entityid = EC.EntityContactID	AND ISNULL(A.useEC, 0) = 1
LEFT JOIN (SELECT LookupID,Value FROM Lookup WHERE class = 'salescons') ExtSal
	ON E.SalesConsID = ExtSal.lookupid
LEFT JOIN Lookup LIT
	On LIT.LookupID = InvoiceTypeID
LEFT JOIN (SELECT EntityContactID ,ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '') AS [Contact] FROM EntityContact) ECon ON ECon.EntityContactID = A.AttentionOf
WHERE ( 
(startDate between  @CalendarStart AND @CalendarEnd) 
OR (endDate between @CalendarStart AND @CalendarEnd) 
OR (startDate < @CalendarStart AND Enddate >  @CalendarEnd) ) 
AND  (cast(CASE WHEN OCInterval in ('Daily','Weekly','Fortnightly','Monthly') THEN  DateAdd(Day, day([Doc. Date]) -1 ,@CalendarStart)   ELSE convert(varchar,year(@CalendarStart)) + '/' + convert(varchar,month([Doc. Date])) + '/' +  convert(varchar,day([Doc. Date])) END as dateTime)  BETWEEN @CalendarStart AND @CalendarEnd)  
AND  (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,DivisionID) +',' ,  ',' + @DivisionID + ',') > 0 )
AND  (@StatusName IS NULL OR CharIndex(',' + convert(varchar,[Status]) + ',' , ',' + @StatusName + ',') > 0)
AND  (@InvoiceType IS NULL OR CharIndex(',' + convert(varchar,LIT.Value) + ',' , ',' + @InvoiceType + ',') > 0)
Group By LIT.Value

SET @CalendarStart = DATEADD(month,1,@CalendarStart)
SET @CalendarEnd = DATEADD(day,-1,DATEADD(MONTH,1,@CalendarStart))

END

DELETE From @BillingTable Where [Month] NOT IN (Select MONTH(CalDay) From @CalDay)

Select * From @BillingTable
GO