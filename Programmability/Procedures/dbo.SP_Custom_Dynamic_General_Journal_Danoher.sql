SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Custom_Dynamic_General_Journal_Danoher]
(
	@dateFrom varchar(16),
	@dateTo varchar(16),
	@division varchar(16),
	@reportCategoryList varchar(1024),
	@Project varchar(128)
)

AS

DECLARE @StartDate datetime
DECLARE @EndDate datetime
SET @StartDate =  @dateFrom
SET @EndDate =  @dateTo

DECLARE @DivisionID int =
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
	isnull(convert(varchar,DocID),'') + '|' + 
	isnull(Doc,'') + '|' + 
	convert(varchar(100),NewID()) +  
	CASE OrderRank WHEN 5 THEN '' ELSE '#BOLD' END, 
	convert(varchar,[Date],111) as [Date], 
	[Description],
	Doc as [Doc.], 
	DocNo as [Doc. No.],
	[Report Category], 
	[Ref], 
	[Doc. Full Description], 
	[Notes],
	convert(varchar,Cast([DR] as money),1) as [DR], 
	convert(varchar,Cast([CR] as money),1) as [CR]
FROM 
(
	--Heading
	SELECT 
		convert(varchar,isnull(GC.GLCode,0)) + '#' + convert(varchar, isnull(JournalID,0))  + '##' +  isnull([Type],'')  as [GLRank],
		1 as [OrderRank],
		null as [Date],
		Upper(isnull(GL,'?') + ' - ' + isnull(Type,'?') + ' ('+ isnull(convert(Varchar,GC.GLCode),'?') +')') as [Description],
		null as [Ref],
		null as [Notes],
		null as [DR],
		null as [CR],
		null as [DocID],
		null as [Doc],
		null as [Report Category],
		null as [Project No],
		null as [Project],
		Null as [Asset No],
		Null as [Division],
		null as [DocNo],
		null as [Doc. Full Description]
	FROM AccGL
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum FROM Projects) P 
		ON AccGL.ProjectID = P.ProjectID
	LEFT JOIN (SELECT * FROM AccGLCode) GC 
		ON (AccGL.Divisionid = GC.Divisionid OR GC.Divisionid = 0) 
		and upper(AccGL.[Type]) = upper(GC.GLType) 
		AND AccGL.JournalID = GC.GLCateGoryID
	LEFT JOIN (SELECT EntityID, EntityTypeID, Company, LegalName, accountnum FROM Entity) E ON AccGL.EntityID = E.EntityID
	LEFT JOIN (SELECT *  FROM Lookup) LET ON E.EntityTypeID = LET.LookupID
	LEFT JOIN (SELECT LookupID, Value 
				FROM Lookup 
				where class like 'JournalType' 
				UNION ALL
				SELECT -1, 'ACCOUNTS RECEIVABLE'
				UNION ALL
				SELECT -2, 'OUTPUT VAT CONTROL' 
				UNION ALL
				SELECT -3, 'COST OF SALES' 
				UNION ALL
				SELECT -4, 'INVENTORY' 
				UNION ALL
				SELECT -5, 'INPUT VAT CONTROL' 
				UNION ALL
				SELECT -6, 'BANK' 
				UNION ALL
				SELECT -8, 'FOREIGN EXCHANGE' 
				UNION ALL
				SELECT -9, 'ACCOUNTS PAYABLE' 
				UNION ALL
				SELECT -10, 'UN-RECEIVED INVENTORY' 
				UNION ALL
				SELECT -11, 'PREPAID EXPENSE' 
				UNION ALL
				SELECT -12, 'CAPITAL' 
				UNION ALL
				SELECT -13, 'INVENTORY EXPENSE' 
				UNION ALL
				SELECT -14, 'CAPITAL INPUT VAT CONTROL' 
				UNION ALL
				SELECT -15, 'CAPITAL OUTPUT VAT CONTROL' 
				UNION ALL
				SELECT -16, 'DISCOUNT ALLOWED' 
				UNION ALL
				SELECT -17, 'DISCOUNT RECEIVED' 
				UNION ALL
		        SELECT -18, 'OPENING BALANCE' 
	) L ON ACCGL.JournalID = L.LookupID
	LEFT JOIN (SELECT AssetID, SerialNo FROM AccAsset) AA ON AccGL.AssetID = AA.AssetID
	LEFT JOIN Lookup LD ON AccGL.DivisionID = LD.LookupID
	LEFT JOIN @RC RC
		ON AccGL.ReportCategoryID = RC.ReportCategoryID
	WHERE  isnull(Ignore,0) = 0
	-- AND (AccGL.DivisionID in  (SELECT divisionID FROM userDivisions WHERE Userid = 1)) 	
	AND (AccGL.DivisionID = @DivisionID OR @DivisionID IS NULL)
	AND (RC.ReportCategoryID IS NOT NULL OR ISNULL(@reportCategoryList, '') = '')
	AND ACCGL.ProjectID = @ProjectID OR ISNULL(@Project, '') = '' 
	Group by JournalID,Type, ACCGL.GL, GC.GLCode

	UNION ALL
	
	
	--Opening balance
	SELECT 
		convert(varchar,isnull(GC.GLCode,0)) + '#' + convert(varchar, isnull(JournalID,0))  + '##' +  isnull([Type],'')  as [GLRank],
		4 as [OrderRank],
		CONVERT(varchar,@Startdate,111) as [Date],
		'BALANCE B/F:'  as [Description],
		null as [Ref],
		null as [Notes],
		CASE WHEN sum(isnull(Dr,0)) > sum(isnull(Cr,0)) THEN sum(isnull(Dr,0))  -sum(isnull(Cr,0)) END as [DR],
		CASE WHEN sum(isnull(Cr,0)) > sum(isnull(Dr,0)) THEN sum(isnull(Cr,0)) - sum(isnull(Dr,0)) END as [CR],
		null as [DocID],
		null as [Doc],
		null as [ReportCategory],
		null as [ProjectNum],
		null as [ProjectName],
		Null as [AssetNo],
		Null as [Division],
		null as [DocNo],
		null as [Doc. Full Description]
	FROM AccGL
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum FROM Projects ) P ON AccGL.ProjectID = P.ProjectID
	LEFT JOIN (SELECT * FROM AccGLCode) GC ON (AccGL.Divisionid = GC.Divisionid OR GC.Divisionid = 0) and upper(AccGL.[Type]) = upper(GC.GLType) AND AccGL.JournalID = GC.GLCateGoryID
	LEFT JOIN Lookup L ON ACCGL.JournalID = L.LookupID
	LEFT JOIN (SELECT AssetID, SerialNo FROM AccAsset) AA ON AccGL.AssetID = AA.AssetID
	LEFT JOIN Lookup LD ON AccGL.DivisionID = LD.LookupID
	LEFT JOIN (SELECT EntityID, EntityTypeID, Company, LegalName, accountnum FROM Entity) E ON AccGL.EntityID = E.EntityID
	LEFT JOIN (SELECT *  FROM Lookup) LET ON E.EntityTypeID = LET.LookupID
	LEFT JOIN @RC RC
		ON AccGL.ReportCategoryID = RC.ReportCategoryID
	WHERE DateCompleted < @StartDate 
	AND isnull(Ignore,0) = 0
	 --AND (AccGL.DivisionID in  (SELECT divisionID FROM userDivisions WHERE Userid = 1)) 
	AND (AccGL.DivisionID = @DivisionID OR @DivisionID IS NULL)
	AND (RC.ReportCategoryID IS NOT NULL OR ISNULL(@reportCategoryList, '') = '')
	AND ACCGL.ProjectID = @ProjectID OR ISNULL(@Project, '') = '' 
	Group by JournalID,Type, GC.GLCode
	
	UNION ALL
	
	--Details
	SELECT convert(varchar,isnull(GC.GLCode,0)) + '#' + convert(varchar, isnull(JournalID,0))  + '##' +  isnull([Type],'')  as [GLRank],
	5 as [OrderRank],
	DateCompleted  as [Date],
	[Description]  as [Description],
	Ref  as [Ref],
	Notes as [Notes],
	CASE WHEN isnull(DR,0) <> 0 THEN DR END as [DR],
	CASE WHEN isnull(CR,0) <> 0 THEN CR END as [CR],
	ACCGL.DocID, 
	ACCGL.Doc,
	LRC.Value as [ReportCategory],
	P.ProjectNum as [ProjectNum],
	P.ProjectName as [ProjectName],
	SerialNo as [AssetNo],
	LD.Value as [Division],
	isnull(M.DocNo, ACCGL.DocID) as [DocNo],
	--convert(varchar,(ACCGL.DateCompleted),111) + ' - ' + ACCGL.Doc + ' ' + left('00000000', 8- len((ISNULL(M.DocNo, ISNULL(ACCGL.DocID,0)) ))) + convert(varchar,(ISNULL(M.DocNo, ISNULL(ACCGL.DocID,0)) )) as [Doc. Full Description]
	ISNULL(M.Descr,AccGL.[Description]) as [Doc. Full Description]
	FROM AccGL
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum FROM Projects ) P 
		ON AccGL.ProjectID = P.ProjectID
	LEFT JOIN (SELECT * FROM AccGLCode) GC ON (AccGL.Divisionid = GC.Divisionid OR GC.Divisionid = 0) and upper(AccGL.[Type]) = upper(GC.GLType) AND AccGL.JournalID = GC.GLCateGoryID
	LEFT JOIN Lookup L ON ACCGL.JournalID = L.LookupID
	LEFT JOIN Lookup LRC ON AccGL.ReportCategoryID = LRC.LookupID
	LEFT JOIN (SELECT AssetID, SerialNo FROM AccAsset) AA ON AccGL.AssetID = AA.AssetID
	LEFT JOIN Lookup LD ON AccGL.DivisionID = LD.LookupID
	LEFT JOIN (SELECT EntityID, EntityTypeID, Company, LegalName, accountnum FROM Entity) E ON AccGL.EntityID = E.EntityID
	LEFT JOIN (SELECT *  FROM Lookup) LET ON E.EntityTypeID = LET.LookupID
	LEFT JOIN (	SELECT DocID, DocNo, DocType,Descr FROM DEBTOR_MASTER
				UNION ALL
				SELECT DocID, DocNo, DocType,Descr FROM CREDITOR_MASTER
				UNION ALL
				SELECT DocID, DocNo, DocType,Comments FROM EXPENDITURE_MASTER
				UNION ALL
				Select DocID, DocID, 'Bank Journal',TransNotes From CASH_TRANSACTION_MASTER
				UNION ALL
				Select DocID, DocID, 'General Ledger Adjustment',TransNotes From LEDGER_ADJUST_MASTER
				) M
		ON ACCGL.DocID = M.DocID AND ACCGL.Doc = M.DocType
	LEFT JOIN @RC RC
		ON AccGL.ReportCategoryID = RC.ReportCategoryID
	WHERE NOT ( (isnull(Dr,0)) = 0 AND (isnull(Cr,0)) = 0)
	AND DateCompleted >= @StartDate AND DateCompleted <= @EndDate 
	AND isnull(Ignore,0) = 0
	 --AND (AccGL.DivisionID in  (SELECT divisionID FROM userDivisions WHERE Userid = 1)) 
	 AND (AccGL.DivisionID = @DivisionID OR @DivisionID IS NULL)
	 AND (RC.ReportCategoryID IS NOT NULL OR ISNULL(@reportCategoryList, '') = '')
	AND ACCGL.ProjectID = @ProjectID OR ISNULL(@Project, '') = '' 
	
	UNION ALL
	
	--Totals
	SELECT 
		convert(varchar,isnull(GC.GLCode,0)) + '#' + convert(varchar, isnull(JournalID,0))  + '##' +  isnull([Type],'')  as [GLRank],
		6 as [OrderRank],
		CONVERT(varchar,@Enddate,111) as [DR Date],
		'TOTAL:' as [Description],
		null as [Ref],
		null as [Notes],
		sum(isnull(Dr,0)) as [DR],
		sum(isnull(Cr,0)) as [CR],
		null as [DocID],
		null as [Doc],
		null as [ReportCategory],
		null as [ProjectNum],
		null as [ProjectName],
		Null as [AssetNo],
		Null as [Division],
		null as [DocNo],
		null as [Doc. Full Description]
	FROM AccGL
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum FROM Projects) P ON AccGL.ProjectID = P.ProjectID
	LEFT JOIN (SELECT * FROM AccGLCode) GC ON (AccGL.Divisionid = GC.Divisionid OR GC.Divisionid = 0) and upper(AccGL.[Type]) = upper(GC.GLType) AND AccGL.JournalID = GC.GLCateGoryID
	LEFT JOIN Lookup L ON ACCGL.JournalID = L.LookupID
	LEFT JOIN (SELECT AssetID, SerialNo FROM AccAsset) AA ON AccGL.AssetID = AA.AssetID
	LEFT JOIN Lookup LD ON AccGL.DivisionID = LD.LookupID
	LEFT JOIN (SELECT EntityID, EntityTypeID, Company, LegalName, accountnum FROM Entity) E ON AccGL.EntityID = E.EntityID
	LEFT JOIN (SELECT *  FROM Lookup) LET ON E.EntityTypeID = LET.LookupID
	LEFT JOIN @RC RC
		ON AccGL.ReportCategoryID = RC.ReportCategoryID
	WHERE  DateCompleted <= @EndDate 
	AND DateCompleted  >= @StartDate 
	AND isnull(Ignore,0) = 0
	--AND (AccGL.DivisionID in  (SELECT divisionID FROM userDivisions WHERE Userid = 1)) 
	AND (AccGL.DivisionID = @DivisionID OR @DivisionID IS NULL)
	AND (RC.ReportCategoryID IS NOT NULL OR ISNULL(@reportCategoryList, '') = '')
	AND ACCGL.ProjectID = @ProjectID OR ISNULL(@Project, '') = '' 
	Group by JournalID,Type, GC.GLCode
	
	UNION ALL
	
	--Closing Balance
	SELECT 
		convert(varchar,isnull(GC.GLCode,0)) + '#' + convert(varchar, isnull(JournalID,0))  + '##' +  isnull([Type],'')  as [GLRank],
		7 as [OrderRank],
		CONVERT(varchar,@Enddate,111) as [Date],
		'BALANCE:'  as [Description],
		null as [Ref],
		null as [Notes],
		CASE WHEN sum(isnull(Dr,0)) > sum(isnull(Cr,0)) THEN sum(isnull(Dr,0))  -sum(isnull(Cr,0)) END as [DR],
		CASE WHEN sum(isnull(Cr,0)) > sum(isnull(Dr,0)) THEN sum(isnull(Cr,0)) - sum(isnull(Dr,0)) END as [CR],
		null as [DocID],
		null as [Doc],
		null as [ReportCategory],
		null as [ProjectNum],
		null as [ProjectName],
		Null as [AssetNo],
		Null as [Division],
		null as [DocNo],
		null as [Doc. Full Description]
	FROM AccGL
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum FROM Projects ) P 
		ON AccGL.ProjectID = P.ProjectID
	LEFT JOIN (SELECT * FROM AccGLCode) GC ON (AccGL.Divisionid = GC.Divisionid OR GC.Divisionid = 0) and upper(AccGL.[Type]) = upper(GC.GLType) AND AccGL.JournalID = GC.GLCateGoryID
	LEFT JOIN Lookup L ON ACCGL.JournalID = L.LookupID
	LEFT JOIN (SELECT AssetID, SerialNo FROM AccAsset) AA ON AccGL.AssetID = AA.AssetID
	LEFT JOIN Lookup LD ON AccGL.DivisionID = LD.LookupID
	LEFT JOIN (SELECT EntityID, EntityTypeID, Company, LegalName, accountnum FROM Entity) E ON AccGL.EntityID = E.EntityID
	LEFT JOIN (SELECT *  FROM Lookup) LET ON E.EntityTypeID = LET.LookupID
	LEFT JOIN @RC RC
		ON AccGL.ReportCategoryID = RC.ReportCategoryID
	WHERE DateCompleted <= @EndDate 
	AND isnull(Ignore,0) = 0
	--AND (AccGL.DivisionID in  (SELECT divisionID FROM userDivisions WHERE Userid = 1)) 
	AND (AccGL.DivisionID = @DivisionID OR @DivisionID IS NULL)
	AND (RC.ReportCategoryID IS NOT NULL OR ISNULL(@reportCategoryList, '') = '')
	AND ACCGL.ProjectID = @ProjectID OR ISNULL(@Project, '') = '' 
	Group by JournalID,Type, GC.GLCode
	
	UNION ALL
	
	--Spacer line
	SELECT convert(varchar,isnull(GC.GLCode,0)) + '#' + convert(varchar, isnull(JournalID,0))  + '##' +  isnull([Type],'')  as [GLRank],
	8 as [OrderRank],
	null as [DR Date],
	null as [DR Description],
	null as [DR Ref],
	null as [Notes],
	null as [DR],
	null as [CR],
	null as [DocID],
	null as [Doc],
	null as [ReportCategory],
	null as [ProjectNum],
	null as [ProjectName],
	Null as [AssetNo],
	Null as [Division],
	null as [DocNo],
	null as [Doc. Full Description]
	FROM AccGL
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum FROM Projects ) P ON AccGL.ProjectID = P.ProjectID
	LEFT JOIN (SELECT * FROM AccGLCode) GC ON (AccGL.Divisionid = GC.Divisionid OR GC.Divisionid = 0) and upper(AccGL.[Type]) = upper(GC.GLType) AND AccGL.JournalID = GC.GLCateGoryID
    LEFT JOIN Lookup L ON ACCGL.JournalID = L.LookupID
    LEFT JOIN (SELECT AssetID, SerialNo FROM AccAsset) AA ON AccGL.AssetID = AA.AssetID
	LEFT JOIN Lookup LD ON AccGL.DivisionID = LD.LookupID
	LEFT JOIN (SELECT EntityID, EntityTypeID, Company, LegalName, accountnum FROM Entity) E ON AccGL.EntityID = E.EntityID
	LEFT JOIN (SELECT *  FROM Lookup) LET ON E.EntityTypeID = LET.LookupID
	LEFT JOIN @RC RC
		ON AccGL.ReportCategoryID = RC.ReportCategoryID
	WHERE  isnull(Ignore,0) = 0
	-- AND (AccGL.DivisionID in  (SELECT divisionID FROM userDivisions WHERE Userid = 1)) 
	AND (AccGL.DivisionID = @DivisionID OR @DivisionID IS NULL)
	AND (RC.ReportCategoryID IS NOT NULL OR ISNULL(@reportCategoryList, '') = '')
	AND ACCGL.ProjectID = @ProjectID OR ISNULL(@Project, '') = '' 
	Group by JournalID, Type, GC.GLCode
) A

ORDER BY GLRank, OrderRank, [Date]
GO