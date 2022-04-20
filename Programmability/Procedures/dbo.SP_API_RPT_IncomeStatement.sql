SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_RPT_IncomeStatement]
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

SET @DateFrom = DATEADD(second,-1,@DateFrom)
--DECLARE @DateFrom as datetime = '2021-10-01 00:00:01'
--DECLARE @DateTo as datetime = '2021-10-31 23:59:59'
--DECLARE @UserID as int = 1
--DECLARE @FilterDivsionIDs varchar(8000) = '24859'
--DECLARE @FilterGLTypes varchar(8000) = ''
--DECLARE @FilterReportHeading varchar(8000) = ''
--DECLARE @FilterReportCatgoryIDs varchar(8000) =''
--DECLARE @FilterBusinessUnitIDs varchar(8000) = ''
--DECLARE @FilterProject varchar(8000) = ''
--DECLARE @FilterAsset varchar(8000) = ''
--DECLARE @FilterGLCodeFrom bigint = 0
--DECLARE @FilterGLCodeTo bigint = 0

--Created by : Hal Fynn
--Created date : 2019/08/24 16:35
--Last modified by : Freddy Schlechter
--Last modified : 2020/11/02
--Comment : Commented out @DateFrom Set


DECLARE @FinYearStartDate as DateTime
SET @FinYearStartDate = (SELECT top 1 isnull(custValue,'2000/03/01') FROM CRMSetup WHERE [Description]= 'GenAccSettings' AND [Variable] = 'FinStartDate' )
SET @FinYearStartDate = (SELECT DateAdd(year,   DateDiff(month,@FinYearStartDate, @DateTo ) /12.00  , @FinYearStartDate) )
--SET @DateFrom = convert(varchar,year(@DateTo)) + '/' + convert(varchar,Month(@DateTo)) + '/01 00:00:00'
--SET @DateTo = DATEADD(day,1,@DateTo)
--Set @DateTo = DateAdd(MINUTE,-1,@DateTo)


DECLARE @ConcatenateDivisions AS VARCHAR(max)
SELECT @ConcatenateDivisions = stuff((
SELECT ',' + isnull(LD.Value,'')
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
GROUP BY LD.Value
FOR XML path ('')),1,1,'')


SELECT
[ID],
CASE WHEN  A.[GL Type]  IN   ('INCOME', 'COST OF SALES') THEN 'GROSS PROFIT' ELSE 'OTHER INCOME AND EXPENSES' END As [Section1],
CASE WHEN  A.[GL Type]  IN   ('INCOME', 'COST OF SALES') THEN 1 ELSE 2 END As [Section1Rank],
[GL Type] as [Section2],
CASE [GL Type] WHEN  'INCOME' THEN 1 WHEN 'COST OF SALES' THEN 2 WHEN 'OTHER INCOME' THEN 3 WHEN 'EXPENSE' THEN 4  END As [Section2Rank],
[DivisionID],
(SELECT @ConcatenateDivisions) AS ConcatenateDivisions,
[Date],
[Doc. Type],
[Doc. No.],
[Doc. Full Description],
[GL Report Heading],
[GL Code],
[GLCategoryID],
[GL Name],
[GL Type],
[ReportCategoryID],
[Report Category] ,
[BusinessUnitID],
[Business Unit],
[Transaction Description],
[ProjectID],
[Project No.],
[Project Name],
[AssetID],
[Asset No.],
[Asset Name],
sum([DR]) as [Dr],
sum([Cr]) as [Cr],
sum([MTD Dr]) as [MTD Dr],
sum([MTD Cr]) as [MTD Cr],
sum([MTD Cr] - [MTD Dr]) as [MTD Nett],
sum([YTD Dr]) as [YTD Dr],
sum([YTD Cr]) as [YTD Cr],
sum([YTD Cr] - [YTD Dr]) as [YTD Nett],
sum([Prior YTD Dr]) as [Prior YTD Dr],
sum([Prior YTD Cr]) as [Prior YTD Cr],
sum([Prior YTD Cr] - [Prior YTD Dr]) as [Prior YTD Nett],
sum([LTD Nett]) as [LTD Nett]
FROM
(
SELECT
CASE WHEN G.DateCompleted < @DateFrom THEN '0#0#Balance Brought Forward' ELSE
Convert(varchar,0) + '#' + Convert(Varchar,(G.DocID)) + '#' + (G.Doc)
END as [ID],
G.DivisionID,
isnull(LD.Value,'') as [Division],
convert(varchar,CASE WHEN G.DateCompleted < @DateFrom THEN @DateFrom ELSE G.DateCompleted END,111) as [Date],
CASE WHEN G.DateCompleted < @DateFrom THEN 'Balance Brought Forward' ELSE  isnull(G.Doc,'') END as [Doc. Type],
CASE WHEN G.DateCompleted < @DateFrom THEN '' ELSE
left('00000000', 8- len((ISNULL(DM.DocNo, ISNULL(CM.DocNo, ISNULL(EM.DocNo, ISNULL(G.DocID,0)))) ))) + convert(varchar,(ISNULL(DM.DocNo, ISNULL(CM.DocNo, ISNULL(EM.DocNo, ISNULL(G.DocID,0)))) ))
END AS [Doc. No.],
CASE WHEN G.DateCompleted < @DateFrom THEN 'Balance Brought Forward' ELSE
convert(varchar,(G.DateCompleted),111) + ' - ' + G.Doc + ' ' + left('00000000', 8- len((ISNULL(DM.DocNo, ISNULL(CM.DocNo, ISNULL(EM.DocNo, ISNULL(G.DocID,0)))) ))) + convert(varchar,(ISNULL(DM.DocNo, ISNULL(CM.DocNo, ISNULL(EM.DocNo, ISNULL(G.DocID,0)))) ))
END as [Doc. Full Description],
isnull(e.accountNum,'') as  [Entity Account],
isnull(e.AccountNum +' - ','') + isnull(E.Company,'') as [Entity Full Description],
isnull(GC.ReportHeading,'OTHER') as [GL Report Heading],
isnull(convert(varchar,GC.GLCode), 'Not Set') as [GL Code],
G.JournalID as [GLCategoryID],
isnull(G.GL, 'NOT SET') as [GL Name],
isnull(G.Type,'') as [GL Type],
isnull(G.ReportCategoryID,0) as [ReportCategoryID],
isnull(LRC.Value,'Not Set') as [Report Category],
G.JobDepartmentID as [BusinessUnitID],
isnull(LBU.Value, 'Not Set') as [Business Unit],
CASE WHEN G.DateCompleted < @DateFrom THEN 'Balance Brought Forward' ELSE
isnull(G.[Description],'')
END as [Transaction Description],
CASE WHEN G.DateCompleted < @DateFrom THEN 'Balance Brought Forward' ELSE
isnull(G.Ref,'')
END as [Ref. No.],
G.ProjectID,
isnull(P.ProjectNum,'') as [Project No.],
isnull(P.ProjectName,'') as [Project Name],
G.AssetID,
isnull(A.SerialNo,'') as [Asset No.],  
isnull(STKA.StockDescription,'') as [Asset Name],
CASE WHEN G.DateCompleted < @DateFrom THEN 'Balance Brought Forward' ELSE
isnull(G.Notes,'')
END as [Notes],

(cast(isnull(Dr,0) as money)) as [Dr],
(cast(isnull(Cr,0) as money)) as [Cr],

--(cast(isnull(Dr,0) as money)) as [MTD Dr],
--(cast(isnull(Cr,0) as money)) as [MTD Cr],
(cast(CASE WHEN Year(G.DateCompleted) = Year(@DateTo) AND Month(G.DateCompleted) BETWEEN month(@DateFrom) AND month(@DateTo )  THEN isnull(Dr,0) ELSE 0 END as money)) as [MTD Dr],
(cast(CASE WHEN Year(G.DateCompleted) = Year(@DateTo) AND Month(G.DateCompleted) BETWEEN month(@DateFrom) AND month(@DateTo ) THEN isnull(CR,0) ELSE 0 END as money)) as [MTD Cr],

(cast(CASE WHEN G.DateCompleted BETWEEN @FinYearStartDate AND @DateTo  THEN isnull(Dr,0) ELSE 0 END as money)) as [YTD Dr],
(cast(CASE WHEN G.DateCompleted BETWEEN @FinYearStartDate AND @DateTo  THEN isnull(CR,0) ELSE 0 END as money)) as [YTD Cr],

(cast(CASE WHEN G.DateCompleted BETWEEN DateAdd(year,-1,@FinYearStartDate) AND DateAdd(year,-1,@DateTo)  THEN isnull(Dr,0) ELSE 0 END as money)) as [Prior YTD Dr],
(cast(CASE WHEN G.DateCompleted BETWEEN DateAdd(year,-1,@FinYearStartDate) AND DateAdd(year,-1,@DateTo)  THEN isnull(CR,0) ELSE 0 END as money)) as [Prior YTD Cr],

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
[ID],
[DivisionID],
[Date],
[Doc. Type],
[Doc. No.],
[Doc. Full Description],
[GL Report Heading],
[GL Code],
[GLCategoryID],
[GL Name],
[GL Type],
[ReportCategoryID],
[Report Category] ,
[BusinessUnitID],
[Business Unit],
[Transaction Description],
[ProjectID],
[Project No.],
[Project Name],
[AssetID],
[Asset No.],
[Asset Name]

ORDER BY [Doc. No.],[Date]
GO