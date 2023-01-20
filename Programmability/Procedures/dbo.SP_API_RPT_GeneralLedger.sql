SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_RPT_GeneralLedger]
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
@FilterGLCodeFrom bigint =0,
@FilterGLCodeTo bigint =0
)
AS
/*
DECLARE @DateFrom as datetime = '2019/06/01'
DECLARE @DateTo as datetime = '2019/06/30'
DECLARE @UserID as int = 1
*/
--Created by : Hal Fynn
--Created date : 2019/08/25 12:00
--Last modified by : Freddy Schlechter
--Last modified : 2020/12/03 08:02
--Comments : Removed Comment and DebtorDetail Join as this was causing Duplicates.

Set @DateFrom = DateAdd(second,-1,@DateFrom)

Declare @ConcatenateReportCategory as varchar(max)
DECLARE @ConcatenateDivisions AS VARCHAR(max)

-- For Report Category--
Select @ConcatenateReportCategory=stuff((
SELECT ',' + LRC.Value
FROM AccGL G
LEFT JOIN ( SELECT DocID, DocNo, DocType FROM DEBTOR_MASTER
UNION ALL
SELECT DocID, DocNo, DocType FROM CREDITOR_MASTER
UNION ALL
SELECT DocID, DocNo, DocType FROM EXPENDITURE_MASTER
) DM
ON G.DocID = DM.DocID and G.Doc = DM.DocType
--LEFT JOIN debtor_detail AS DD
--ON DD.DocId = DM.DocID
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
and @FilterReportCatgoryIDs <> ''
AND (abs(isnull(G.DR,0)) + abs(isnull(CR,0)) <> 0  )
AND G.DateCompleted <= @DateTo
AND Charindex( ',' + convert(varchar,isnull(G.DivisionID,0)) +',' , ',' + @FilterDivsionIDs + ','  ) > 0
AND G.DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)
AND (Charindex(G.Type,@FilterGLTypes) > 0 OR @FilterGLTypes = '' )
AND (Charindex(GC.ReportHeading ,@FilterReportHeading) > 0 OR @FilterReportHeading = '' )
AND /*ISNULL(G.ReportCategoryID,0) = 0 OR*/ (Charindex( ',' + convert(varchar,isnull(G.ReportCategoryID,0)) +',' , ',' + @FilterReportCatgoryIDs + ','  ) > 0 /*OR @FilterReportCatgoryIDs =''*/)
AND (Charindex( ',' + convert(varchar,isnull(G.JobDepartmentID,0)) +',' , ',' + @FilterBusinessUnitIDs + ','  ) > 0 OR @FilterBusinessUnitIDs ='')
AND (isnull(P.ProjectNum + ' - ','') + isnull(P.ProjectName,'') like '%' + @FilterProject + '%' OR @FilterProject = '')
AND (isnull(A.SerialNo,'') like '%' + @FilterAsset + '%' OR @FilterAsset = '')
AND ((isnull(@FilterGLCodeFrom,0) = 0 AND isnull(@FilterGLCodeTo,0)= 0) OR (GC.GLCode BETWEEN @FilterGLCodeFrom AND @FilterGLCodeTo ) )
GROUP BY LRC.Value
FOR XML path ('')),1,1,'')

--  For Divisions
SELECT @ConcatenateDivisions = stuff((
SELECT ',' + LD.Value
FROM AccGL G
LEFT JOIN ( SELECT DocID, DocNo, DocType FROM DEBTOR_MASTER
UNION ALL
SELECT DocID, DocNo, DocType FROM CREDITOR_MASTER
UNION ALL
SELECT DocID, DocNo, DocType FROM EXPENDITURE_MASTER
) DM
ON G.DocID = DM.DocID and G.Doc = DM.DocType
--LEFT JOIN debtor_detail AS DD
--ON DD.DocId = DM.DocID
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
AND G.DateCompleted <= @DateTo
AND Charindex( ',' + convert(varchar,isnull(G.DivisionID,0)) +',' , ',' + @FilterDivsionIDs + ','  ) > 0
AND G.DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)
AND (Charindex(G.Type,@FilterGLTypes) > 0 OR @FilterGLTypes = '' )
AND (Charindex(GC.ReportHeading ,@FilterReportHeading) > 0 OR @FilterReportHeading = '' )
AND /*ISNULL(G.ReportCategoryID,0) = 0 OR*/ (Charindex( ',' + convert(varchar,isnull(G.ReportCategoryID,0)) +',' , ',' + @FilterReportCatgoryIDs + ','  ) > 0 /*OR @FilterReportCatgoryIDs =''*/)
AND (Charindex( ',' + convert(varchar,isnull(G.JobDepartmentID,0)) +',' , ',' + @FilterBusinessUnitIDs + ','  ) > 0 OR @FilterBusinessUnitIDs ='')
AND (isnull(P.ProjectNum + ' - ','') + isnull(P.ProjectName,'') like '%' + @FilterProject + '%' OR @FilterProject = '')
AND (isnull(A.SerialNo,'') like '%' + @FilterAsset + '%' OR @FilterAsset = '')
AND ((isnull(@FilterGLCodeFrom,0) = 0 AND isnull(@FilterGLCodeTo,0)= 0) OR (GC.GLCode BETWEEN @FilterGLCodeFrom AND @FilterGLCodeTo ) )
GROUP BY LD.Value
FOR XML path ('')),1,1,'')


SELECT
[ID],
[DivisionID],
(SELECT @ConcatenateDivisions) AS ConcatenateDivisions,
(SELECT @ConcatenateReportCategory) as ConcatenateReportCategory,
[Date],
[Doc. Type],
[Doc. No.],
[Doc. Full Description],
[Ref. No.],
[Entity Account],
[Entity Full Description],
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
sum([Nett]) as [Nett],
[Comments]

FROM
(
SELECT
CASE WHEN G.DateCompleted < @DateFrom THEN '0#0#Balance Brought Forward' ELSE
Convert(varchar,0) + '#' + Convert(Varchar,(G.DocID)) + '#' + (G.Doc)
END as [ID],
isnull(G.DivisionID,0) as [DivisionID],
isnull(LD.Value,'') as [Division],
convert(varchar,CASE WHEN G.DateCompleted < @DateFrom THEN @DateFrom ELSE G.DateCompleted END,111) as [Date],
CASE WHEN G.DateCompleted < @DateFrom THEN 'Balance Brought Forward' ELSE  isnull(G.Doc,'') END as [Doc. Type],
CASE WHEN G.DateCompleted < @DateFrom THEN '' ELSE
left('00000000', 8- len((ISNULL(DM.DocNo, ISNULL(G.DocID,0)))) ) + convert(varchar,(ISNULL(DM.DocNo, ISNULL(G.DocID,0)) ))
END AS [Doc. No.],
CASE WHEN G.DateCompleted < @DateFrom THEN 'Balance Brought Forward' ELSE
convert(varchar,(G.DateCompleted),111) + ' - ' + G.Doc + ' ' + left('00000000', 8- len((ISNULL(DM.DocNo, ISNULL(G.DocID,0)) ))) + convert(varchar,(ISNULL(DM.DocNo, ISNULL(G.DocID,0)) ))
END as [Doc. Full Description],
CASE WHEN G.DateCompleted < @DateFrom THEN '' ELSE
isnull(e.accountNum,'')
END as  [Entity Account],
CASE WHEN G.DateCompleted < @DateFrom THEN '' ELSE
isnull(e.AccountNum +' - ','') + isnull(E.Company,'')
END as [Entity Full Description],
isnull(GC.ReportHeading,'OTHER') as [GL Report Heading],
isnull(convert(varchar,GC.GLCode), 'Not Set') as [GL Code],
isnull(G.JournalID,0) as [GLCategoryID],
isnull(G.GL, 'NOT SET') as [GL Name],
isnull(G.Type,'') as [GL Type],
CASE WHEN G.DateCompleted < @DateFrom THEN  0 ELSE
isnull(G.ReportCategoryID,0)
END as [ReportCategoryID],
CASE WHEN G.DateCompleted < @DateFrom THEN '' ELSE
isnull(LRC.Value,'')
END as [Report Category],
CASE WHEN G.DateCompleted < @DateFrom THEN 0 ELSE
isnull(G.JobDepartmentID,0)
END as [BusinessUnitID],
CASE WHEN G.DateCompleted < @DateFrom THEN '' ELSE
isnull(LBU.Value, '')
END as [Business Unit],
CASE WHEN G.DateCompleted < @DateFrom THEN 'Balance Brought Forward' ELSE
isnull(G.[Description],'')
END as [Transaction Description],
CASE WHEN G.DateCompleted < @DateFrom THEN '' ELSE
isnull(G.Ref,'')
END as [Ref. No.],
CASE WHEN G.DateCompleted < @DateFrom THEN 0 ELSE
isnull(G.ProjectID,0)
END as [ProjectID],
CASE WHEN G.DateCompleted < @DateFrom THEN '' ELSE
isnull(P.ProjectNum,'')
END as [Project No.],
CASE WHEN G.DateCompleted < @DateFrom THEN '' ELSE
isnull(P.ProjectName,'')
END as [Project Name],
CASE WHEN G.DateCompleted < @DateFrom THEN 0 ELSE
isnull(G.AssetID,0)
END as [AssetID],
CASE WHEN G.DateCompleted < @DateFrom THEN '' ELSE
isnull(A.SerialNo,'')
END as [Asset No.],  
CASE WHEN G.DateCompleted < @DateFrom THEN '' ELSE
isnull(STKA.StockDescription,'')
END as [Asset Name],
CASE WHEN G.DateCompleted < @DateFrom THEN 'Balance Brought Forward' ELSE
isnull(G.Notes,'')
END as [Notes],
(cast(isnull(Dr,0) as money)) as [Dr],
(cast(isnull(Cr,0) as money)) as [Cr],
(cast(isnull(Dr,0) - isnull(CR,0) as money)) as [Nett],
'' as Comments
FROM AccGL G
LEFT JOIN ( SELECT DocID, DocNo, DocType FROM DEBTOR_MASTER
UNION ALL
SELECT DocID, DocNo, DocType FROM CREDITOR_MASTER
UNION ALL
SELECT DocID, DocNo, DocType FROM EXPENDITURE_MASTER
) DM
ON G.DocID = DM.DocID and G.Doc = DM.DocType
--LEFT JOIN debtor_detail AS DD
--ON DD.DocId = DM.DocID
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
AND G.DateCompleted <= @DateTo
AND Charindex( ',' + convert(varchar,isnull(G.DivisionID,0)) +',' , ',' + @FilterDivsionIDs + ','  ) > 0
AND G.DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)
AND (Charindex(G.Type,@FilterGLTypes) > 0 OR @FilterGLTypes = '' )
AND (Charindex(GC.ReportHeading ,@FilterReportHeading) > 0 OR @FilterReportHeading = '' )
AND /*ISNULL(G.ReportCategoryID,0) = 0 OR*/ (Charindex( ',' + convert(varchar,isnull(G.ReportCategoryID,0)) +',' , ',' + @FilterReportCatgoryIDs + ','  ) > 0 /*OR @FilterReportCatgoryIDs =''*/)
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
[Ref. No.],
[Entity Account],
[Entity Full Description],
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
[Comments]
ORDER BY [GL Code],[Date]
GO