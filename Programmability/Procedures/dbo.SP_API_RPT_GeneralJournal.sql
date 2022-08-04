SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_RPT_GeneralJournal] 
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
@FilterGLCodeTo bigint = 0
)
AS
--Created by		:	Hal Fynn
--Created date		:	2019/08/20 10:51
--Last modified by	:	Hal Fynn
--Last modified		:	2020/07/24 13:42

Set @DateFrom = DateAdd(second,-1,@DateFrom)

DECLARE @ConcatenateDivisions AS VARCHAR(max)
SELECT @ConcatenateDivisions = stuff((

SELECT ',' + LD.Value FROM AccGL G
LEFT JOIN ( SELECT DM.DocID,DM.DocNo ,DM.Period,DM.entityID,DM.ClientPO, DM.DocType,
			CASE WHEN DMi.DocType like '%Order%' THEN DMi.DocNo ELSE CASE WHEN DMii.DocType like '%Order%' THEN DMii.DocNo ELSE Null END END as [OrderDocNo]
			FROM DEBTOR_MASTER DM
			LEFT JOIN (SELECT DocID, PreviousDocID, DocNo, DocType FROM DEBTOR_MASTER) DMi
			ON isnull(DM.PreviousDocID,0) = DMi.DocID
			LEFT JOIN (SELECT DocID, PreviousDocID, DocNo, DocType FROM DEBTOR_MASTER) DMii
			ON isnull(DMi.PreviousDocID,0) = DMii.DocID
			) DM
	ON G.DocID = DM.DocID and G.Doc = DM.DocType
LEFT JOIN ( SELECT CM.DocID,CM.DocNo ,CM.Period,CM.EntityID,CM.ClientPO, CM.DocType,
			CASE WHEN CMi.DocType like '%Order%' THEN CMi.DocNo ELSE CASE WHEN CMii.DocType like '%Order%' THEN CMii.DocNo ELSE Null END END as [OrderDocNo]
			FROM CREDITOR_MASTER CM
			LEFT JOIN (SELECT DocID, PreviousDocID, DocNo, DocType FROM CREDITOR_MASTER) CMi
			ON isnull(CM.PreviousDocID,0) = CMi.DocID
			LEFT JOIN (SELECT DocID, PreviousDocID, DocNo, DocType FROM CREDITOR_MASTER) CMii
			ON isnull(CMi.PreviousDocID,0) = CMii.DocID
			) CM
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
--AND (abs(isnull(G.DR,0)) + abs(isnull(CR,0)) <> 0  )
AND G.DateCompleted BETWEEN @DateFrom AND @DateTo 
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
Convert(varchar,0) + '#' + Convert(Varchar,(G.DocID)) + '#' + (G.Doc) as [ID],
G.DivisionID, 
isnull(LD.Value,'') as [Division], 
(SELECT @ConcatenateDivisions) AS ConcatenateDivisions,
convert(varchar,Convert(date,DateCompleted),111) as [Date],
isnull(G.Doc,'') as [Doc. Type],
left('00000000', 8- len((ISNULL(DM.DocNo, ISNULL(CM.DocNo, ISNULL(EM.DocNo, ISNULL(G.DocID,0)))) ))) + convert(varchar,(ISNULL(DM.DocNo, ISNULL(CM.DocNo, ISNULL(EM.DocNo, ISNULL(G.DocID,0)))) ))  AS [Doc. No.],
convert(varchar,(G.DateCompleted),111) + ' - ' + G.Doc + ' ' + left('00000000', 8- len((ISNULL(DM.DocNo, ISNULL(CM.DocNo, ISNULL(EM.DocNo, ISNULL(G.DocID,0)))) ))) + convert(varchar,(ISNULL(DM.DocNo, ISNULL(CM.DocNo, ISNULL(EM.DocNo, ISNULL(G.DocID,0)))) ))   as [Doc. Full Description],
isnull(e.accountNum,'') as  [Entity Account],
isnull(e.AccountNum +' - ','') + isnull(E.Company,'') as [Entity Full Description],
isnull(GC.ReportHeading,'OTHER') as [GL Report Heading], 
GC.GLCode as [GL Code], 
G.JournalID as [GLCategoryID],
isnull(G.GL, 'NOT SET') as [GL Name], 
isnull(G.Type,'') as [GL Type], 
G.ReportCategoryID,
isnull(LRC.Value,'') as [Report Category],
G.JobDepartmentID as [BusinessUnitID],
isnull(LBU.Value, '') as [Business Unit],
isnull(G.[Description],'') as [Transaction Description], 
isnull(G.Ref,'') as [Ref. No.],
G.ProjectID,
isnull(P.ProjectNum,'') as [Project No.],
isnull(P.ProjectName,'') as [Project Name], 
G.AssetID,
isnull(A.SerialNo,'') as [Asset No.],  
isnull(STKA.StockDescription,'') as [Asset Name], 
isnull(G.Comments,'') as [Line Comments],
isnull(G.Notes,'') as [Notes],
Sum(cast(isnull(Dr,0) as money)) as [Dr], 
sum(cast(isnull(Cr,0) as money)) as [Cr],
sum(cast((isnull(Dr,0)) - (isnull(Cr,0)) as money)) as [Nett]
FROM AccGL G
LEFT JOIN ( SELECT DM.DocID,DM.DocNo ,DM.Period,DM.entityID,DM.ClientPO, DM.DocType,
			CASE WHEN DMi.DocType like '%Order%' THEN DMi.DocNo ELSE CASE WHEN DMii.DocType like '%Order%' THEN DMii.DocNo ELSE Null END END as [OrderDocNo]
			FROM DEBTOR_MASTER DM
			LEFT JOIN (SELECT DocID, PreviousDocID, DocNo, DocType FROM DEBTOR_MASTER) DMi
			ON isnull(DM.PreviousDocID,0) = DMi.DocID
			LEFT JOIN (SELECT DocID, PreviousDocID, DocNo, DocType FROM DEBTOR_MASTER) DMii
			ON isnull(DMi.PreviousDocID,0) = DMii.DocID
			) DM
	ON G.DocID = DM.DocID and G.Doc = DM.DocType
LEFT JOIN ( SELECT CM.DocID,CM.DocNo ,CM.Period,CM.EntityID,CM.ClientPO, CM.DocType,
			CASE WHEN CMi.DocType like '%Order%' THEN CMi.DocNo ELSE CASE WHEN CMii.DocType like '%Order%' THEN CMii.DocNo ELSE Null END END as [OrderDocNo]
			FROM CREDITOR_MASTER CM
			LEFT JOIN (SELECT DocID, PreviousDocID, DocNo, DocType FROM CREDITOR_MASTER) CMi
			ON isnull(CM.PreviousDocID,0) = CMi.DocID
			LEFT JOIN (SELECT DocID, PreviousDocID, DocNo, DocType FROM CREDITOR_MASTER) CMii
			ON isnull(CMi.PreviousDocID,0) = CMii.DocID
			) CM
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
--AND (abs(isnull(G.DR,0)) + abs(isnull(CR,0)) <> 0  )
AND G.DateCompleted BETWEEN @DateFrom AND @DateTo 
AND Charindex( ',' + convert(varchar,isnull(G.DivisionID,0)) +',' , ',' + @FilterDivsionIDs + ','  ) > 0
AND G.DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)
AND (Charindex(G.Type,@FilterGLTypes) > 0 OR @FilterGLTypes = '' )
AND (Charindex(GC.ReportHeading ,@FilterReportHeading) > 0 OR @FilterReportHeading = '' )
AND (Charindex( ',' + convert(varchar,isnull(G.ReportCategoryID,0)) +',' , ',' + @FilterReportCatgoryIDs + ','  ) > 0 OR @FilterReportCatgoryIDs ='')
AND (Charindex( ',' + convert(varchar,isnull(G.JobDepartmentID,0)) +',' , ',' + @FilterBusinessUnitIDs + ','  ) > 0 OR @FilterBusinessUnitIDs ='')
AND (isnull(P.ProjectNum + ' - ','') + isnull(P.ProjectName,'') like '%' + @FilterProject + '%' OR @FilterProject = '')
AND (isnull(A.SerialNo,'') like '%' + @FilterAsset + '%' OR @FilterAsset = '')
AND ((isnull(@FilterGLCodeFrom,0) = 0 AND isnull(@FilterGLCodeTo,0)= 0) OR (GC.GLCode BETWEEN @FilterGLCodeFrom AND @FilterGLCodeTo ) )
GROUP BY G.DocID, G.Doc,G.DivisionID, LD.Value, LRC.LookupID , isnull(LRC.Value,''), isnull(LBU.Value,''), G.DateCompleted,
DM.DocNo, CM.DocNo, EM.DocNo , E.accountnum , E.Company , GC.ReportHeading , GC.GLCode , G.JournalID , G.GL, G.Type , G.ReportCategoryID ,
G.JobDepartmentID , G.Description , G.Ref, G.ProjectID , P.ProjectNum , P.ProjectName , G.AssetID , A.SerialNo , STKA.StockDescription ,
G.Comments , G.Notes 

ORDER BY [GL Code], [Date], [Doc. Full Description]
GO