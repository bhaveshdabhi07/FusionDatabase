SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE procedure [dbo].[SP_USER_TRAGET_INVOICE] (@EntityID INT,@userID INT)
AS
/***************************************************************************

Created by        :     Dylan Auton

Created date      :     2018/10/24

Last modified by  :     Dylan Auton

Last modified     :     2018/10/24

***************************************************************************/
--DECLARE @userID INT
--DECLARE @EntityID INT
--SET @userID = 1
--SET @EntityID = 459

DECLARE @FromDate DATETIME
DECLARE @ToDate DATETIME

SET @FromDate = CONVERT(VARCHAR,YEAR(GETDATE())) + '/01/01'
SET @ToDate = DATEADD(DAY,-1,DATEADD(YEAR, 1,@FromDate))

--stock calcs from the sales by report

DECLARE @Temp as Table

(

DocID Bigint,
LineID Bigint,
EntityID Int,
SupplierID Int,
Ref varchar(255),
DocType varchar(1000),
DocNo int,
DateCompleted datetime,
DivisionID bigint,
StockID bigint,
StockCode varchar (4000),
StockDescription varchar(4000),
IsTangible bit,
Currency varchar(10),
ROE float,
Qty money,
EstCost money,
ActualCost money,
Discount money,
Handling money,
TotalExVat money,
TotalVat money,
TotalInclVat money,
JournalID int,
ProjectID int,
ReportCategoryID bigint,
JobDepartmentID bigint,
AssetID bigint,
SalesRepID int,
SalesConsID int,
StockTypeID int,
StockSubTypeID int
)

 

INSERT INTO @Temp
SELECT * FROM (
            --Income and Revenue:
            SELECT
            DD.DocID,
            DD.LineID,
            DM.Entityid,
            DD.SupplierID,
            DM.ClientPO as [Ref],
            DM.DocType,
            DM.DocNo,
            DM.DateCompleted,
            CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
            DD.StockID,
            DD.StockCode,
            DD.StockDescription,
            STK.IsTangible ,
            DM.Currency, DM.ROE,
            CASE WHEN DocType = 'Credit Note' THEN -1 ELSE 1 END * DD.Qty as [Qty],
            CASE WHEN DocType = 'Credit Note' THEN -1 ELSE 1 END * (ISNULL(CostPriceEx, 0) * qty) AS [EstCost],
            0 as [AcutalCost],
            CASE WHEN DocType = 'Credit Note' THEN -1 ELSE 1 END * (- PriceEx * Qty * (( isnull(discperc,0))/100)) as [Discount],
            CASE WHEN DocType = 'Credit Note' THEN -1 ELSE 1 END * (PriceEx * Qty * ((100 - ISNULL(DiscPerc, 0)) / 100) * (ISNULL(HandlingFeePerc, 0) / 100)) AS [Handling],
            CASE WHEN DocType = 'Credit Note' THEN -1 ELSE 1 END * (PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(HandlingFeePerc, 0) / 100 + 1))  as [TotalExVAT],
            CASE WHEN DocType = 'Credit Note' THEN -1 ELSE 1 END * (PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(HandlingFeePerc, 0) / 100 + 1) * (ISNULL(DD.Tax, 0) / 100)) AS [TotalVAT],
            CASE WHEN DocType = 'Credit Note' THEN -1 ELSE 1 END * (PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(HandlingFeePerc, 0) / 100 + 1) * (ISNULL(DD.Tax, 0) / 100 + 1)) AS [TotalInclVAT],
            STK.JournalID,
            isnull(DD.ProjectID,DM.ProjectID) as [ProjectID],
            DD.ReportCategoryID,
            DD.JobDepartmentID,
            DD.AssetID,
            DM.SalesRepID,
            E.SalesConsID,
            STK.StockType,
            STK.SubTypeID
            FROM DEBTOR_DETAIL DD
            LEFT JOIN (SELECT DocID,DocNo, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,ClientPO,Memo, Currency, ProjectID,SalesRepID FROM DEBTOR_MASTER) DM
            ON DD.DocID = DM.DocID
            LEFT JOIN (SELECT StockID, JournalID,IsTangible,BalanceSheetOnly,StockType, SubTypeID, SoldBy  FROM AccStock) STK
            ON DD.Stockid = STK.StockID
            LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
            ON DD.ReportCategoryID = RC.LookupID
            LEFT JOIN (SELECT EntityID, SalesConsID FROM entity) E
            ON DM.EntityID = E.EntityID
            WHERE DM.DocType in ('Invoice', 'Credit Note') AND DocStatus in ('Completed','Accepted')
            AND isnull(DD.ComponentOfLineID,0) = 0
            AND isnull(DD.StockID,0) <> 0
            AND DM.DateCompleted BETWEEN @FromDate AND @ToDate
            AND DM.SalesRepID = @userID

            UNION ALL
            --Actual Cost Of Sales

            SELECT
            SC.DocID,
            SC.LineID,
            DM.Entityid,
            DD.SupplierID,
            DM.ClientPO as [Ref],
            isnull(DMPrev.DocType,DM.DocType),
            isnull(DMPrev.DocNo, DM.DocNo)  AS [DocNo],
            DM.DateCompleted,
            SC.DivisionID ,
            SC.StockID,
            STK.StockCode,
            STK.StockDescription,
            1 as [IsTangible],
            DM.Currency,
            DM.ROE,
            0 as [Qty],
            0 AS [EstCost],
            CASE WHEN Qty > 0 THEN
                  -LastUnitPrice * qty
            ELSE
                  SCV.CalculatedCost

            END as [AcutalCost],
            0 as [Discount],
            0 AS [Handling],
            0  as [TotalExVAT],
            0 AS [TotalVAT],
            0 AS [TotalInclVAT],
            STK.JournalID,
            SC.ProjectID,
            SC.ReportCategoryID,
            SC.JobDepartmentID,
            DD.AssetID,
            DM.SalesRepID,
            E.SalesConsID,
            STK.StockType,
            STK.SubTypeID
            FROM AccStockControl SC
            LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
            ON SC.StockControlID = SCV.StockControlID
            LEFT JOIN (SELECT DocID, DocNo, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,clientpo, Memo, Currency,SalesRepID, PreviousDocID  FROM DEBTOR_MASTER) DM
            ON SC.DocID = DM.DocID
            LEFT JOIN (SELECT DocID, PreviousDocID, DocNo, DocType FROM DEBTOR_MASTER  WHERE docType = 'Invoice') DMPrev
            ON DM.PreviousDocID = DMPrev.docid OR DM.PreviousDocID = DMPRev.PreviousDocID OR DM.DocID = DMPrev.PreviousDocID 
            LEFT JOIN (SELECT DocID, LineID, AssetID,SupplierID FROM DEBTOR_DETAIL) DD
            ON Sc.DocID = DD.DocID AND SC.LineID = DD.LineID 
            LEFT JOIN (SELECT StockID, JournalID,StockCode, StockDescription,StockType,SubTypeID FROM AccStock) STK
            ON SC.Stockid = STK.StockID
            LEFT JOIN (SELECT distinct GLCategoryID, GLType, DivisionID  FROM AccGLCode where GLType= 'COST OF SALES' ) GLCC
            ON STK.JournalID = GLCC.GLCategoryID AND (SC.DivisionID = GLCC.DivisionID OR GLCC.DivisionID = 0 )
            LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
            ON SC.ReportCategoryID = RC.LookupID
            LEFT JOIN (SELECT EntityID, SalesConsID FROM entity) E
            ON DM.EntityID = E.EntityID
            WHERE SC.DocType in ('Dispatch Note', 'Invoice', 'Credit Note')
            AND DM.DateCompleted BETWEEN @FromDate AND @ToDate
            AND DM.SalesRepID = @userID
      ) A

DECLARE @Months AS TABLE
(
sdate DATETIME,
edate DATETIME,
MonthNo INT,
YearNo INT
)

INSERT INTO @Months
SELECT TOP (DATEDIFF(MONTH, @FromDate, @ToDate)+1)
DATEADD(MONTH, number, @FromDate) AS [sDate],
DATEADD(Second,- 1,DATEADD(MONTH, number + 1, @FromDate)) AS [eDate],
MONTH(DATEADD(MONTH, number, @FromDate)) as MonthNo,
YEAR(DATEADD(MONTH, number, @FromDate)) As YearNo 
FROM [master].dbo.spt_values
WHERE [type] = N'P' ORDER BY number


DECLARE @Result AS TABLE
(
MonthNo INT,
[Target] MONEY,
Sales MONEY,
TargetYTD MONEY,
SalesYTD MONEY
)    

INSERT INTO @Result
SELECT
      M.MonthNo,
      UT.Target AS TValue,
      V.Val As AValue,
      NULL,
      NULL
FROM @Months M

LEFT JOIN Client_Sales_Target UT
      ON DATEPART(MM,UT.Month + ' 01 2011') = M.MonthNo AND UT.FinYear = M.YearNo
            AND UT.EntityID = @EntityID
LEFT JOIN (
                  SELECT
                        MONTH(DateCompleted) AS MonthNo,
                        SUM(TotalExVat) As Val
                  FROM @Temp
                  GROUP BY MONTH(DateCompleted)
                  ) V
      ON V.MonthNo = M.MonthNo

UPDATE RU SET SalesYTD = (SELECT SUM(ISNULL(Sales,0)) FROM @Result WHERE MonthNo <= RU.MonthNo)
FROM @Result RU
UPDATE RU SET TargetYTD = (SELECT SUM(ISNULL([Target],0)) FROM @Result WHERE MonthNo <= RU.MonthNo)
FROM @Result RU

SELECT
      MonthNo,
      ISNULL(Target,0) AS MTarget,
      ISNULL(sales,0) AS MSales,   
      ISNULL(TargetYTD,0) AS TargetYTD,
      ISNULL(SalesYTD,0) AS SalesYTD
FROM @Result
GO