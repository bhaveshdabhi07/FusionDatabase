SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_API_RPT_Monthly_IncomeStatement]
(
@UserID bigint,
@DateFrom datetime,
@DateTo datetime,
@FilterDivsionIDs varchar(8000) = '',
@FilterGLTypes varchar(8000) = '',
@FilterReportHeading varchar(8000) = '',
@FilterReportCatgoryIDs varchar(8000) ='',
@FilterBusinessUnitIDs varchar(8000) = '',
@FilterProject varchar(8000) = '',
@FilterAsset varchar(8000) = '',
@FilterGLCodeFrom bigint = 0,
@FilterGLCodeTo bigint = 0
)
AS

/*
DECLARE @DateFrom as datetime = '2019/06/01'
DECLARE @DateTo as datetime = '2019/06/30'
DECLARE @UserID as int = 1
*/

--Created by : Arvind Tiwari
--Created date : 2021/01/18
SELECT  
CASE A.[GL Type] WHEN  'INCOME' THEN 1 WHEN 'COST OF SALES' THEN 2 WHEN 'OTHER INCOME' THEN 3 WHEN 'EXPENSE' THEN 4  END AS [Rank],
convert(varchar(100), CASE A.[GL Type]  WHEN  'ASSET' THEN 'ASSETS' WHEN 'LIABILITY' THEN 'LIABILITIES' WHEN 'CAPITAL' THEN 'EQUITY'  END) AS [Balance Sheet],
[GL Report Heading],
[GL Code],
[GL Name],
[GL Type],
Sum(A.Cr) - Sum(A.Dr) AS [NetValue],
[MonthYear],
[MonthYear1]
FROM
(
SELECT
G.DivisionID,
CASE WHEN G.DateCompleted < @DateFrom THEN @DateFrom ELSE G.DateCompleted END as [Date],
    right(format(CASE WHEN G.DateCompleted < @DateFrom THEN @DateFrom ELSE G.DateCompleted END,'dd-MMM-yyyy'),8)  as [MonthYear],
    CAST ('01-' + right(format(CASE WHEN G.DateCompleted < @DateFrom THEN @DateFrom ELSE G.DateCompleted END,'dd-MMM-yyyy'),8) AS DATE)  as [MonthYear1],
isnull(GC.ReportHeading,'OTHER') as [GL Report Heading],
isnull(convert(varchar,GC.GLCode), 'Not Set') as [GL Code],
isnull(G.GL, 'NOT SET') as [GL Name],
isnull(G.Type,'') as [GL Type],
    (cast(isnull(Dr,0) as money)) as [Dr],
(cast(isnull(Cr,0) as money)) as [Cr],
(cast((isnull(Cr,0)) - (isnull(Dr,0)) as money)) as [LTD Nett]
FROM AccGL G
LEFT JOIN ( SELECT DM.DocID,DM.DocNo ,DM.Period,DM.entityID,DM.ClientPO, DM.DocType FROM DEBTOR_MASTER DM) DM
ON G.DocID = DM.DocID and G.Doc = DM.DocType
LEFT JOIN ( SELECT CM.DocID,CM.DocNo ,CM.Period,CM.EntityID,CM.ClientPO, CM.DocType FROM CREDITOR_MASTER CM) CM
ON G.DocID = CM.DocID and G.Doc  = CM.DocType
LEFT JOIN (SELECT DocID,DocNo , ClientID as [entityID],ClientPO, DocType FROM EXPENDITURE_MASTER) EM
ON G.DocID = EM.DocID and G.Doc  = EM.DocType
LEFT JOIN (SELECT EntityID, AccountNum, IsSupplier , Company  FROM  Entity) E
ON G.EntityID = E.EntityID
LEFT JOIN (SELECT Stockid, Journalid FROM AccStock) STK
ON G.Stockid = Stk.Stockid
LEFT JOIN (SELECT * FROM AccGLCode) GC
ON (g.DivisionID = GC.Divisionid OR GC.Divisionid = 0) and upper(G.Type) = upper(GC.gltype) and g.JournalID = GC.GLCategoryid
LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum FROM Projects )P
ON G.ProjectID = P.ProjectID
LEFT JOIN AccASSETLINK AL
ON G.AssetID = AL.SubAssetID  
LEFT JOIN (SELECT AssetID, StockID, SerialNo FROM AccAsset) A
ON isnull(AL.MainAssetID , G.AssetID) = A.AssetID
LEFT JOIN (SELECT StockID, StockDescription FROM AccStock) STKA
ON A.StockID = STKA.StockID
LEFT JOIN (SELECT * FROM Lookup where Class like 'GLReportCategory' ) LRC
ON G.ReportCategoryID = LRC.LookupID
LEFT JOIN (SELECT * FROM Lookup where Class like 'JobDepartment' ) LBU
ON G.JobDepartmentID  = LBU.LookupID
LEFT JOIN [Lookup] LD
ON G.DivisionID = LD.LookupID
WHERE isnull(G.Ignore,0) = 0
AND (abs(isnull(G.DR,0)) + abs(isnull(CR,0)) <> 0  )
AND G.Type in ('INCOME', 'COST OF SALES',  'OTHER INCOME', 'EXPENSE')
AND G.DateCompleted <= @DateTo
AND Charindex( ',' + convert(varchar,isnull(G.DivisionID,0)) +',' , ',' + @FilterDivsionIDs + ','  ) > 0
AND G.DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)
AND (Charindex(G.Type,@FilterGLTypes) > 0 OR @FilterGLTypes = '' )
AND (Charindex(GC.ReportHeading ,@FilterReportHeading) > 0 OR @FilterReportHeading = '' )
AND (Charindex( ',' + convert(varchar,isnull(G.ReportCategoryID,0)) +',' , ',' + @FilterReportCatgoryIDs + ','  ) > 0 OR @FilterReportCatgoryIDs ='')
AND (Charindex( ',' + convert(varchar,isnull(G.JobDepartmentID,0)) +',' , ',' + @FilterBusinessUnitIDs + ','  ) > 0 OR @FilterBusinessUnitIDs ='')
AND (isnull(P.ProjectNum + ' - ','') + isnull(P.ProjectName,'') like '%' + @FilterProject + '%' OR @FilterProject = '')
AND (isnull(A.SerialNo,'') like '%' + @FilterAsset + '%' OR @FilterAsset = '')
AND ((isnull(@FilterGLCodeFrom,0) = 0 AND isnull(@FilterGLCodeTo,0)= 0) OR (GC.GLCode BETWEEN @FilterGLCodeFrom AND @FilterGLCodeTo ) )

) A
GROUP BY
[GL Report Heading],
[GL Type],
[GL Code],
[GL Name],
[MonthYear1],
[MonthYear]
    ORDER BY [MonthYear1],[MonthYear]
GO