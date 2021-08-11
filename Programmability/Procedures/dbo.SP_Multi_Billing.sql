SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
--cv_Acc_Billing_Man
--@DivisionID, @DateFrom, @DateTo, @Client, @InvoiceType, @Frequency.

CREATE PROCEDURE [dbo].[SP_Multi_Billing] (@DivisionID varchar(100),@DateFrom DATETIME, @DateTo DATETIME, @Client varchar(100),@InvoiceType varchar(100),@Frequency VARCHAR(100))
AS

/***************************************************************************
Created by : Dylan Auton
Created date : 2018/09/26
Last modified : 2018/09/26
Modified by :   Dylan Auton
***************************************************************************/

--DateFrom to be fromatted as "yyyy/MM/dd 00:00:00"
--DateTo to be fromatted as "yyyy/MM/dd 23:59:59"

--Frequency options are:
--Daily
--Weekly
--Fortnightly
--Monthly
--Yearly



--DECLARE @DateFrom as Datetime
--DECLARE @DateTo as Datetime

--DECLARE @Client as varchar(8000)
--DECLARE @InvoiceType as varchar(8000)
--DECLARE @Frequency as varchar(8000)
--DECLARE @DivisionID as varchar(8000)

--SET @DateFrom = DATEADD(YEAR,-1,getdate())
--SET @DateTo = DATEADD(MONTH,0,getdate())

--SET @Client = ''
--SET @InvoiceType = '0'
--SET @Frequency = ''
--SET @DivisionID = '0'


SELECT
	A.DocID
   ,[A].[Doc. Type]
   ,[A].[Doc. No.]
   ,LD.[Value] AS [Division]
   ,CASE
		WHEN ISNULL(A.UseEC, 0) = 1 THEN EC.AccountNum
		ELSE E.AccountNum
	END AS [Account]
   ,CASE
		WHEN ISNULL(A.UseEC, 0) = 1 THEN EC.Contact
		ELSE E.Company
	END AS [Client]
   ,ISNULL(EH.Company, '') AS [Holding Company]
   ,A.ClientPO AS [Customer Order Number]
   ,A.Project
   ,A.Notes
   ,CONVERT(VARCHAR, A.StartDate, 111) AS [Billing Start Date]
   ,CONVERT(VARCHAR, A.EndDate, 111) AS [Billing End Date]
   ,CONVERT(VARCHAR, A.Created, 111) AS [Created]
   ,CONVERT(VARCHAR, [A].[Doc. Date], 111) AS [Billing Day]
   ,[A].[Status]
   ,U.Consultant
   ,ExtSal.[Value] AS [Ext. Consultant]
   ,A.Currency
   ,[A].[R.O.E.]
   ,dbo.fnFormatNumber([A].[Total Ex. VAT]) AS [Total Ex. VAT]
   ,dbo.fnFormatNumber([A].[Total VAT]) AS [Total VAT]
   ,dbo.fnFormatNumber([A].[Total Incl. VAT]) AS [Total Incl. VAT]
   ,dbo.fnFormatNumber([A].[Est. Cost]) AS [Est. Cost]
   ,LIT.Value AS [Invoice Type]
   ,OCInterval AS [Interval]
FROM	( 
		SELECT CONVERT(VARCHAR, DM.DocID) + '#' + DM.DocType AS [DocID],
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
WHERE
	((E.company like '%'+@Client+'%') OR (EC.accountnum like '%'+@Client+'%') OR (E.accountnum like '%'+@Client+'%')) AND
	(@DivisionID = 0 OR  CharIndex( ',' + convert(varchar,DivisionID) +',' ,  ',' + @DivisionID + ',') > 0) AND
	(@InvoiceType = 0 OR CharIndex( ',' + convert(varchar,InvoiceTypeID) +',' ,  ',' + @InvoiceType + ',') > 0) AND
	(@Frequency = '' OR CharIndex( ',' + convert(varchar,OCInterval) +',' ,  ',' + @Frequency + ',') > 0) AND
	((startDate between @DateFrom AND @DateTo) OR (endDate between @DateFrom AND @DateTo) OR (startDate < @DateFrom AND Enddate >  @DateTo) )
ORDER BY A.DocID DESC
GO