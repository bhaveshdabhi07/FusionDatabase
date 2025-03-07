SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Custom_General_Journal_Report_Danoher]
(
	@dateFrom varchar(16) = '',
	@dateTo varchar(16) = '',
	@division varchar(16) = '',
	@reportCategoryList varchar(1024) = '',
	@Project varchar(128) = ''
)

AS

DECLARE @divisionID int =
(
	SELECT TOP 1
		LookupID
	FROM Lookup
	WHERE Class = 'Divisions'
	AND [Value] = @division
)
DECLARE @ProjectID int =
(
	SELECT TOP 1
		ProjectID
	FROM Projects
	WHERE ProjectName = @Project
)
DECLARE @RC TABLE
(
	ReportCategoryID int
)
INSERT INTO @RC
SELECT
	rcl.LookupID
FROM STRING_SPLIT(@reportCategoryList, ',') rc
LEFT JOIN 
(
	SELECT 
		LookupID,
		[Value]
	FROM Lookup
	WHERE Class = 'GLReportCategory'
) rcl
	ON rcl.[Value] = rc.value

SELECT
	[Division],
	[Date],
	[Heading],
	[GL Code],
	GL,
	[Type],
	[Report Category],
	[Description],
	[Doc],
	[Doc. No.],
	[Order No.],
	[Project],
	[Asset No],
	[Asset],
	[Comments],
	[Acc No],
	Notes,
	[Ref No],
	[Dr],
	[Cr],
	[Nett]
FROM
(
	SELECT 
		--newID(),
		g.DocID as docid,
		LD.[Value] as [Division], 
		convert(varchar,G.DateCompleted,111) as [Date],
		GC.ReportHeading as [Heading], 
		GC.GLCode as [GL Code], 
		G.GL, 
		G.[Type], 
		LRC.Value as [Report Category],
		G.[Description],
		G.Doc , 
		ISNULL(DM.DocNo, ISNULL(CM.DocNo, ISNULL(EM.DocNo, ISNULL(G.DocID,0)))) AS [Doc. No.], 
		isnull(DM.[OrderDocNo],CM.[OrderDocNo]) as [Order No.],
		isnull(P.ProjectNum + ' - ', '') + P.ProjectName as [Project], 
		isnull(A.SerialNo ,'')  as [Asset No],  
		STKA.StockDescription as [Asset], 
		G.Comments  ,
		e.accountNum as [Acc No],
		G.Notes,
		g.ref as [Ref No], 
		convert(varchar,cast(sum(G.Dr) as money),1) as [Dr], 
		convert(varchar,cast(sum(G.Cr) as money),1) as [Cr],
		convert(varchar,cast(sum(isnull(G.Dr,0)) - sum(isnull(G.Cr,0)) as money),1) as [Nett]
		--convert(varchar,cast(sum(isnull(INV.Dr,0)) as money),1) as [VAT DR],
		--convert(varchar,cast(sum(isnull(INV.CR,0)) as money),1) as [VAT CR]
	FROM AccGL G
	LEFT JOIN @RC RC
		ON RC.ReportCategoryID = G.ReportCategoryID
	LEFT JOIN ( SELECT DM.DocID,DM.DocNo ,DM.[Period],DM.entityID,DM.ClientPO, DM.DocType,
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
	left join entity e 
		on (e.EntityID = DM.EntityID or e.EntityID = CM.EntityID or e.EntityID = EM.EntityID )
	LEFT JOIN (SELECT Stockid, Journalid FROM AccStock) STK
		ON G.Stockid = Stk.Stockid
	left join (SELECT * FROM AccGLCode) GC
		on (g.DivisionID = GC.Divisionid OR GC.Divisionid = 0) and upper(G.Type) = upper(GC.gltype) and g.JournalID = GC.GLCategoryid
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
	LEFT JOIN [Lookup] LD
		ON G.DivisionID = LD.LookupID
	--Left Join (Select * From AccGL Where GL = 'INPUT VAT CONTROL' OR GL = 'OUTPUT VAT Control') INV
	--	ON G.Doc = INV.Doc AND INV.DocID = G.DocID AND G.DivisionID = INV.DivisionID AND G.LineID = INV.LineID
	WHERE isnull(G.Ignore,0) = 0
	AND (G.DateCompleted BETWEEN @dateFrom AND @dateTo) 
	AND (G.DivisionID = @divisionID OR ISNULL(@division, '') = '') 
	AND (G.ProjectID = @ProjectID OR ISNULL(@Project, '') = '')
	AND (RC.ReportCategoryID IS NOT NULL OR ISNULL(@reportCategoryList, '') = '')
	Group by 
		LD.[Value],
		convert(varchar,G.DateCompleted,111),
		g.GL,g.[Description],
		g.[Type], 
		LRC.[Value],
		g.DocID,
		G.Doc,
		g.Notes,
		g.ref,
		e.accountNum,
		GC.ReportHeading,
		gc.glcode, 
		P.ProjectNum, 
		P.ProjectName, 
		A.SerialNo, 
		STKA.StockDescription,
		ISNULL(DM.DocNo, ISNULL(CM.DocNo, ISNULL(EM.DocNo, ISNULL(G.DocID,0)))),
		isnull(DM.[OrderDocNo],CM.[OrderDocNo]),G.Comments ,
	CASE WHEN G.Doc  = 'General Ledger Adjustment' THEN G.AccGLID ELSE 0 END  --< Uses this to ensure that GL Adjustments are not summed.
	HAVING round(cast(sum(isnull(G.Dr,0)) as money) - cast(sum(isnull(G.Cr,0)) as money),2) <> 0
	 --ORDER BY convert(varchar,G.DateCompleted,111),g.Doc,G.DocID--,G.Cr,G.Dr 
	 
)A	
ORDER BY convert(varchar,[Date],111), Doc, DocID, Cr, Dr
GO