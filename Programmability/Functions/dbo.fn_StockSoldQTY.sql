SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE  FUNCTION [dbo].[fn_StockSoldQTY](@SDate date,@Code bigint)
      RETURNS VARCHAR(8000)
AS 
BEGIN 

DECLARE @Value VARCHAR(255)
DECLARE @Line Cursor
DECLARE @Return VARCHAR(8000)

Declare @RSdate as date


set @RSdate=@SDate

SET @Line = CURSOR FAST_FORWARD FOR


SELECT
 -- NEWID()
 --A.StockCode AS [Code]
 --,A.StockDescription AS [Description]
 --,ST.Value AS [Stock Type]
 --,LL.Value AS [Sub Type]
 --,A.Currency
 --,CONVERT(VARCHAR, AVG([A].[R.O.E.]), 1) AS [Avg. R.O.E]
 SUM(([A].[Qty])) AS [Qty]
 --,dbo.fnFormatNumber(SUM([A].[Handling])) AS [Handling Fee]
 --,dbo.fnFormatNumber(SUM([A].[Total Ex. VAT])) AS [Total Ex. VAT]
 --,dbo.fnFormatNumber(SUM([A].[Total VAT])) AS [Total VAT]
 --,dbo.fnFormatNumber(SUM([A].[Total Incl. VAT])) AS [Total Incl. VAT]
 --,dbo.fnFormatNumber(SUM([A].[Est. Cost])) AS [Est. Cost]
 --,dbo.fnFormatNumber(SUM([A].[Profit])) AS [Profit]
 --,dbo.fnFormatNumber(SUM(CASE [A].[Est. Cost]
 --   WHEN 0 THEN 0
 --   ELSE [A].[Profit] / [A].[Est. Cost]
 -- END * 100)) AS [Margin %]
 --,dbo.fnFormatNumber(SUM(
 -- CASE [A].[Total Ex. VAT]
 --   WHEN 0 THEN 0
 --   ELSE (CASE [A].[Est. Cost]
 --       WHEN 0 THEN 0
 --       ELSE ([A].[Total Ex. VAT] - [A].[Est. Cost]) / [A].[Total Ex. VAT]
 --     END * 100)
 -- END)) AS [GP]
FROM (SELECT
    CONVERT(VARCHAR, DD.LineID) + '#' + DM.DocType AS [DocID]
   ,DM.DocType AS [Doc. Type]
   ,LEFT('00000000', 8 - LEN(DM.DocNo)) + CONVERT(VARCHAR, DM.DocNo) AS [Doc. No.]
   ,DM.DivisionID AS [DivisionID]
   ,DM.EntityID
   ,ISNULL(DM.UseEC, 0) AS [UseEC]
   ,[DM].[ClientPO]
   ,P.ProjectName AS [Project]
   ,ISNULL(DM.Memo, '') AS Notes
   ,DM.DateCreated AS [Created]
   ,DM.DateCompleted AS [Doc. Date]
   ,DM.DocStatus AS [Status]
   ,DM.SalesRepID AS [SalesRepID]
   ,DM.CreatedBy
   ,DM.Currency
   --,DM.DateCreated
   ,CAST(DM.ROE AS MONEY) AS [R.O.E.]
   ,DD.StockCode
   ,DD.StockDescription
   ,DD.QTY
   ,CASE DM.DocType
	  WHEN 'Credit Note' THEN -1
	  ELSE 1
	END * ([DD].[Handling] / ISNULL(DM.ROE, 1)) AS [Handling]
   ,CASE DM.DocType
      WHEN 'Credit Note' THEN -1
      ELSE 1
    END * ([DD].[Total Ex. VAT] / ISNULL(DM.ROE, 1)) AS [Total Ex. VAT]
   ,CASE DM.DocType
      WHEN 'Credit Note' THEN -1
      ELSE 1
    END * (([DD].[Total Incl. VAT] - [DD].[Total Ex. VAT]) / ISNULL(DM.ROE, 1)) AS [Total VAT]
   ,CASE DM.DocType
      WHEN 'Credit Note' THEN -1
      ELSE 1
    END * ([DD].[Total Incl. VAT] / ISNULL(DM.ROE, 1)) AS [Total Incl. VAT]
   ,CASE DM.DocType
      WHEN 'Credit Note' THEN -1
      ELSE 1
    END * ([DD].[Est. Cost] / ISNULL(DM.ROE, 1)) AS [Est. Cost]
   ,(
    CASE doctype
      WHEN 'Credit Note' THEN -1
      ELSE 1
    END * ([DD].[Total Ex. VAT] / ISNULL(DM.ROE, 1))
    -
     CASE doctype
       WHEN 'Credit Note' THEN -1
       ELSE 1
     END * ([DD].[Est. Cost] / ISNULL(DM.ROE, 1))
    ) AS [Profit]
   ,DM.[Period]
   ,DM.BatchID
   ,DD.StockID
  FROM DEBTOR_MASTER DM
  LEFT JOIN (SELECT
      LineID
     ,DocID
     ,StockID
     ,StockCode
     ,StockDescription
     ,Qty
     ,(PriceEx * Qty * ((100 - ISNULL(DiscPerc, 0)) / 100) * (ISNULL(HandlingFeePerc, 0) / 100 + 1)) AS [Total Ex. VAT]
     ,(PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(HandlingFeePerc, 0) / 100 + 1) * (ISNULL(Tax, 0) / 100 + 1)) AS [Total Incl. VAT]
     ,(PriceEx * Qty * ((100 - ISNULL(DiscPerc, 0)) / 100) * (ISNULL(HandlingFeePerc, 0) / 100)) AS [Handling]
     ,CAST((ISNULL(CostPriceEx, 0) * qty) AS MONEY) AS [Est. Cost]
     ,(PriceEx * Qty * ((ISNULL(Discperc, 0)) / 100)) AS [Total Discount]
    FROM DEBTOR_DETAIL
    WHERE ISNULL(ComponentOfLineID, 0) = 0) DD
    ON DM.DocID = DD.Docid
  LEFT JOIN (SELECT
      MAX(StockID) AS [StockID]
     ,DocID
     ,StockDescription
    FROM DEBTOR_DETAIL
    WHERE stockid = -5
    GROUP BY docid
            ,stockdescription) SD
    ON DM.DocID = SD.DocID
  LEFT JOIN (SELECT
      ProjectID
     ,ProjectName
    FROM Projects) P
    ON DM.ProjectID = P.ProjectID) A
LEFT JOIN (SELECT
    UserID
   ,ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '') AS [Consultant]
  FROM Users) U
  ON A.SalesRepID = U.UserID
LEFT JOIN (SELECT
    LookupID
   ,Value
  FROM Lookup
  WHERE class = 'Divisions') LD
  ON A.DivisionID = LD.LookupID
LEFT JOIN (SELECT
    EntityID
   ,CASE
      WHEN ISNULL(Accountnum, '') = '' THEN CONVERT(VARCHAR, EntityID)
      ELSE Accountnum
    END AS [AccountNum]
   ,Company
   ,SalesConsID
   ,AlternateCompanyID
  FROM Entity) E
  ON A.EntityID = E.EntityID
  AND ISNULL(A.useEC, 0) = 0
LEFT JOIN (SELECT
    EntityID
   ,CASE
      WHEN ISNULL(Accountnum, '') = '' THEN CONVERT(VARCHAR, EntityID)
      ELSE Accountnum
    END AS [AccountNum]
   ,Company
   ,SalesConsID
  FROM Entity) EH
  ON E.AlternateCompanyID = EH.EntityID
  AND ISNULL(A.useEC, 0) = 0
LEFT JOIN (SELECT
    EntityContactID
   ,CASE
      WHEN ISNULL(Accountnum, '') = '' THEN CONVERT(VARCHAR, EntityContactID)
      ELSE Accountnum
    END AS [AccountNum]
   ,ISNULL(Firstname, '') + ' ' + ISNULL(surname, '') AS [Contact]
  FROM EntityContact) EC
  ON A.Entityid = EC.EntityContactID
  AND ISNULL(A.useEC, 0) = 1
LEFT JOIN (SELECT
    lookupid
   ,value
  FROM Lookup
  WHERE class = 'salescons') ExtSal
  ON E.SalesConsID = ExtSal.lookupid
LEFT JOIN AccStock STK
  ON STK.StockID = A.StockID
LEFT JOIN Lookup ST
  ON ST.LookupID = STK.StockType
LEFT JOIN LinkLookup LL
  ON LL.LinkLookupID = STK.SubTypeID
  AND LL.LinkedTo = ST.LookupID
WHERE  ([Doc. Type] in( 'Sales Order','Quote'))   AND  (DocID is not null)  
 AND ((convert(varchar,DateCreated,111)) between (@RSdate) AND ( convert(Varchar,getdate(),111)))
 --AND ((convert(varchar,A.DateCreated,111)) between replace('{Sdate}','{Sdate}',@sdate) AND replace('{Edate}','{Edate}',@EDate))
and    STK.StockID=@Code
GROUP BY A.StockCode
        --,A.StockDescription
        --,ST.Value
        --,LL.Value
        --,A.Currency
        --,A.DateCreated
ORDER BY A.StockCode asc



SET @Return = ''

OPEN @Line
FETCH NEXT FROM @Line INTO @Value

WHILE @@FETCH_STATUS = 0
BEGIN 
      Set @Return = @Return + @Value + ', '
      FETCH NEXT FROM @Line INTO @Value
END
CLOSE @Line
DEALLOCATE @Line

IF @Return <> ''
BEGIN
      SET @Return =  LEFT(@Return, Len(@Return) - 1)
END
ELSE
BEGIN
      SET @Return =0
END 

RETURN @Return

END
GO