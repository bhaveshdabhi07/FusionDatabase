SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_MultiBilling_Report]
(
@Start BIGINT = null,
@Length BIGINT = null,
@SortColumn AS INT = null,
@SortDir AS NVARCHAR(10) = null,
@StartDate datetime,
@EndDate datetime,
@DivisionID nvarchar(max) = NULL,
@StatusName nvarchar(max) = NULL,
@InvoiceType nvarchar(max) = NULL
)
 AS

 -------------------------------------------
 --CREATED BY	:	Freddy Schlechter
 --CREATED Date	:	2021-03-09
 -------------------------------------------

 
--DECLARE @StartDate datetime = '2020-01-01'
--DECLARE @EndDate datetime = '2021-03-31'
--DECLARE @DivisionID nvarchar(max) = ('1,271,298,881,1057,13640')
--DECLARE @StatusName nvarchar(max) = ('Active,On-Hold')


if @Start IS NULL Set @Start = 0

if @Length IS NULL Set @Length = 2147483647 - @Start

if @SortDir IS NULL Set @SortDir = 'desc'

if @SortColumn IS NULL Set @SortColumn = 0

select outtbl.* into #tmptbl
from (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.DocType END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.DocType END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.Division END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.Division END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.Account END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.Account END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.Client END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.Client END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.HoldingCompany END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.HoldingCompany END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.CustomerOrderNumber END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.CustomerOrderNumber END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.Contact END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.Contact END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.Notes END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.Notes END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.BillingStartDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.BillingStartDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.BillingEndDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.BillingEndDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.Created END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.Created END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.BillingDay END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.BillingDay END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.Status END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.Status END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.ExtConsultant END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.ExtConsultant END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.Currency END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.Currency END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.ROE END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.ROE END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 17 THEN B.TotalExVAT END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 17 THEN B.TotalExVAT END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 18 THEN B.TotalVAT END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 18 THEN B.TotalVAT END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 19 THEN B.TotalInclVAT END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 19 THEN B.TotalInclVAT END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 20 THEN B.EstCost END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 20 THEN B.EstCost END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 21 THEN B.InvoiceType END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 21 THEN B.InvoiceType END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 23 THEN B.Interval END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 23 THEN B.Interval END desc,
CASE WHEN @SortDir is null AND @SortColumn = 0 THEN B.DocID END desc
--DateCreated
) AS [Key], *
FROM
(
SELECT
	A.DocID
   ,[A].[DocType]
   ,LD.[Value] AS [Division]
   ,CASE
		WHEN ISNULL(A.UseEC, 0) = 1 THEN EC.AccountNum
		ELSE E.AccountNum
	END AS [Account]
   ,CASE
		WHEN ISNULL(A.UseEC, 0) = 1 THEN EC.Contact
		ELSE E.Company
	END AS [Client]
   ,ISNULL(EH.Company, '') AS [HoldingCompany]
   ,A.ClientPO AS [CustomerOrderNumber]
   ,Econ.[Contact]
   --,A.Project
   ,A.Notes
   ,A.StartDate AS [BillingStartDate]
   ,A.EndDate AS [BillingEndDate]
   ,A.Created AS [Created]
   ,[A].[Doc. Date] AS [BillingDay]
   ,[A].[Status]
   --,U.Consultant
   ,ExtSal.[Value] AS [ExtConsultant]
   ,A.Currency
   ,ISNULL([A].[ROE],0) as ROE
   ,ISNULL([A].[Total Ex. VAT],0) AS [TotalExVAT]
   ,ISNULL([A].[Total VAT],0) AS [TotalVAT]
   ,ISNULL([A].[Total Incl. VAT],0) AS [TotalInclVAT]
   ,ISNULL([A].[Est. Cost],0) AS [EstCost]
   ,LIT.Value AS [InvoiceType]
   ,OCInterval AS [Interval]
FROM	( 
		SELECT 
		DM.DocID AS [DocID],
		DM.DocType AS [DocType],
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
		CONVERT(VARCHAR, CAST(DM.ROE AS MONEY), 1) AS [ROE],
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
(startDate between  @StartDate AND @EndDate) 
OR (endDate between @StartDate AND @EndDate) 
OR (startDate < @StartDate AND Enddate >  @EndDate) ) 
AND  ( cast(CASE WHEN OCInterval in ('Daily','Weekly','Fortnightly','Monthly') THEN  DateAdd(Day, day([Doc. Date]) -1 ,@StartDate)   ELSE DATEPART(year,@StartDate) + '/' + convert(varchar,month([Doc. Date])) + '/' +  convert(varchar,day([Doc. Date])) END as dateTime)  BETWEEN @StartDate AND @EndDate)  
AND  (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,DivisionID) +',' ,  ',' + @DivisionID + ',') > 0 )
AND  (@StatusName IS NULL OR CharIndex(',' + convert(varchar,[Status]) + ',' , ',' + @StatusName + ',') > 0)
AND  (@InvoiceType IS NULL OR CharIndex(',' + convert(varchar,LIT.Value) + ',' , ',' + @InvoiceType + ',') > 0)
) B
) outtbl

SELECT *
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)
GO