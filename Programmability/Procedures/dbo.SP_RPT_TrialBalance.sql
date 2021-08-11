SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO






CREATE PROCEDURE [dbo].[SP_RPT_TrialBalance] (@Date datetime)
AS



DECLARE @PeriodStart as datetime
SET @PeriodStart = (SELECT top 1 convert(datetime,CustValue) FROM crmsetup where [Description] = 'GenAccSettings' and Variable = 'FinStartDate')
SET @PeriodStart = Convert(varchar,YEAR(@Date)) + '/' + Convert(varchar,MONTH(@PeriodStart)) + '/' + Convert(varchar,DAY(@PeriodStart))

--Trial Balance
SELECT 
LD.Value as [Division], [Asset Code], [Asset] , [Asset Code]  + isnull(' - ' +  [Project Code],'') + isnull(' - '  + [SubType] ,'') as [Full Description],
GLCode as [Code],ltrim(rtrim(Type)) as [Type],  [Description], [Description]  as  [Description Filter],[Report Category] ,
[Project Code],[Project], 
Convert(money,round(sum(Dr) - sum(Cr),2)) as [Amount], 
Period , [Date], [Details]
FROM 	(
	--MTD
	SELECT GC.GLCode, replace(GL, isnull(' - ' + RC.Value,''),'') as [Description],
	[Type],RC.Value as [Report Category],
	P.ProjectNum [Project Code], 
	P.ProjectName as [Project],
	A.SerialNo as [Asset Code],
	STK.StockDescription as [Asset],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) > 0  then sum(isnull(Dr,0)) - sum(isnull(Cr,0)) END as money),0) as [Dr],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) < 0  then sum(isnull(Cr,0)) - sum(isnull(Dr,0)) END as money),0) as [Cr],
	G.DivisionID,
	'1.MTD' as [Period],
	SST.value as [SubType],
	CONVERT(varchar,YEAR(DateCompleted)) + '-' + CONVERT(varchar,Month(DateCompleted)) as [Date],
	G.[Description] as [Details]
	FROM AccGL G
	LEFT JOIN (SELECT * FROM AccGLCode) GC ON (G.Divisionid = GC.Divisionid OR GC.Divisionid = 0) and upper(G.Type) = upper(GC.GLType) AND G.JournalID = GC.GLCateGoryID
	LEFT JOIN Lookup LD ON G.DivisionID = LD.LookupID
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum From Projects) P ON G.ProjectID = P.ProjectID
	LEFT JOIN (SELECT AssetID, SerialNo, StockID FROM ACCAsset) A ON G.AssetID = A.AssetID
	LEFT JOIN (SELECT StockID, StockDescription, SubTypeID  FROM AccStock) STK ON A.StockID = STK.StockID
	LEFT JOIN LinkLookup SST ON STK.SubTypeID = SST.LinkLookupID 
	LEFT JOIN Lookup RC ON G.ReportCategoryID = RC.LookupID 
	where round(isnull(Dr,0) + isnull(Cr,0),2) <> 0 
	AND ISNULL(G.AssetID,0) <> 0 
	AND DateCompleted BETWEEN  Convert(varchar,YEAR(@Date)) + '/' + Convert(varchar,MONTH(@Date)) + '/01'   AND @Date 
	GROUP BY replace(GL, isnull(' - ' + RC.Value,''),'') ,Type,GC.GLCode, P.ProjectName,A.SerialNo, STK.StockDescription, G.DivisionID,P.ProjectNum,RC.Value ,SST.Value,
	CONVERT(varchar,YEAR(DateCompleted)) + '-' + CONVERT(varchar,Month(DateCompleted)),
	G.[Description]

	UNION ALL
	
	--YTD
	SELECT GC.GLCode,  replace(GL, isnull(' - ' + RC.Value,''),'') as [Description],
	[Type],RC.Value as [Report Category],
	P.ProjectNum [Project Code], 
	P.ProjectName as [Project],
	A.SerialNo as [Asset Code], 
	STK.StockDescription as [Asset],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) > 0  then sum(isnull(Dr,0)) - sum(isnull(Cr,0)) END as money),0) as [Dr],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) < 0  then sum(isnull(Cr,0)) - sum(isnull(Dr,0)) END as money),0) as [Cr],
	G.DivisionID,
	'2.YTD' as [Period],
	SST.value as [SubType],
	CONVERT(varchar,YEAR(DateCompleted)) + '-' + CONVERT(varchar,Month(DateCompleted)) as [Date],
	G.[Description]
	FROM AccGL G
	LEFT JOIN (SELECT * FROM AccGLCode) GC ON (G.Divisionid = GC.Divisionid OR GC.Divisionid = 0) and upper(G.Type) = upper(GC.GLType) AND G.JournalID = GC.GLCateGoryID
	LEFT JOIN Lookup LD ON G.DivisionID = LD.LookupID
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum From Projects) P ON G.ProjectID = P.ProjectID
	LEFT JOIN (SELECT AssetID, SerialNo, StockID FROM ACCAsset) A ON G.AssetID = A.AssetID
	LEFT JOIN (SELECT StockID, StockDescription, SubTypeID  FROM AccStock) STK ON A.StockID = STK.StockID
	LEFT JOIN LinkLookup SST ON STK.SubTypeID = SST.LinkLookupID 
	LEFT JOIN Lookup RC ON G.ReportCategoryID = RC.LookupID 
	where round(isnull(Dr,0) + isnull(Cr,0),2) <>0 
	AND ISNULL(G.AssetID,0) <> 0 
	AND DateCompleted BETWEEN  @PeriodStart   AND @Date 
	GROUP BY replace(GL, isnull(' - ' + RC.Value,''),'') ,Type,GC.GLCode, P.ProjectName,A.SerialNo, STK.StockDescription, G.DivisionID, P.ProjectNum ,RC.Value ,SST.Value,
	CONVERT(varchar,YEAR(DateCompleted)) + '-' + CONVERT(varchar,Month(DateCompleted)),
	G.[Description]
		
	UNION ALL
	
	--LTD
	SELECT GC.GLCode,  replace(GL, isnull(' - ' + RC.Value,''),'') as [Description],
	[Type],RC.Value as [Report Category],
	P.ProjectNum [Project Code], 
	P.ProjectName as [Project],
	A.SerialNo as [Asset Code], 
	STK.StockDescription as [Asset],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) > 0  then sum(isnull(Dr,0)) - sum(isnull(Cr,0)) END as money),0) as [Dr],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) < 0  then sum(isnull(Cr,0)) - sum(isnull(Dr,0)) END as money),0) as [Cr],
	G.DivisionID,
	'3.LTD' as [Period],
	SST.value as [SubType],
	CONVERT(varchar,YEAR(DateCompleted)) + '-' + CONVERT(varchar,Month(DateCompleted)) as [Date],
	G.[Description]
	FROM AccGL G
	LEFT JOIN (SELECT * FROM AccGLCode) GC ON (G.Divisionid = GC.Divisionid OR GC.Divisionid = 0) and upper(G.Type) = upper(GC.GLType) AND G.JournalID = GC.GLCateGoryID
	LEFT JOIN Lookup LD ON G.DivisionID = LD.LookupID
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum From Projects) P ON G.ProjectID = P.ProjectID
	LEFT JOIN (SELECT AssetID, SerialNo, StockID FROM ACCAsset) A ON G.AssetID = A.AssetID
	LEFT JOIN (SELECT StockID, StockDescription, SubTypeID  FROM AccStock) STK ON A.StockID = STK.StockID
	LEFT JOIN LinkLookup SST ON STK.SubTypeID = SST.LinkLookupID 
	LEFT JOIN Lookup RC ON G.ReportCategoryID = RC.LookupID 
	where round(isnull(Dr,0) + isnull(Cr,0),2) <>0 
	AND ISNULL(G.AssetID,0) <> 0 
	AND DateCompleted <= @Date 
	GROUP BY replace(GL, isnull(' - ' + RC.Value,''),'') ,Type,GC.GLCode, P.ProjectName,A.SerialNo, STK.StockDescription, G.DivisionID, P.ProjectNum ,RC.Value,SST.Value,
	CONVERT(varchar,YEAR(DateCompleted)) + '-' + CONVERT(varchar,Month(DateCompleted)),
	G.[Description]
		
	) A
LEFT JOIN Lookup LD ON A.DivisionID = LD.LookupID 
Group by A.[Type], A.GLCode, A.[Description] , A.[Project], A.[Asset], A.[Project Code] , A.[Asset Code] , LD.Value ,[SubType], A.[Period],[Report Category],A.Date , [Details]
HAVING Convert(money,round(sum(Dr) - sum(Cr),2)) <> 0 

UNION ALL


--Trial Balance Totals
SELECT 
LD.Value as [Division], [Asset Code], [Asset] , [Asset Code]  + isnull(' - ' +  [Project Code],'') + isnull(' - '  + [SubType] ,'') as [Full Description],
GLCode as [Code],ltrim(rtrim(Type)) as [Type],  
CASE WHEN Convert(money,sum(Dr) - sum(Cr),1)  < 0 THEN ' TOTAL INCOME' ELSE ' TOTAL COST' END As [Description],
CASE WHEN Convert(money,sum(Dr) - sum(Cr),1)  < 0 THEN ' TOTAL INCOME' ELSE ' TOTAL COST' END  as  [Description Filter],
[Report Category] ,
[Project Code],[Project], 
Convert(money,round(sum(Dr) - sum(Cr),2)) as [Amount], 
Period , [Date], [Details]
FROM 	(
	--MTD
	SELECT GC.GLCode, replace(GL, isnull(' - ' + RC.Value,''),'') as [Description],
	[Type],RC.Value as [Report Category],
	P.ProjectNum [Project Code], 
	P.ProjectName as [Project],
	A.SerialNo as [Asset Code],
	STK.StockDescription as [Asset],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) > 0  then sum(isnull(Dr,0)) - sum(isnull(Cr,0)) END as money),0) as [Dr],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) < 0  then sum(isnull(Cr,0)) - sum(isnull(Dr,0)) END as money),0) as [Cr],
	G.DivisionID,
	'1.MTD' as [Period],
	SST.value as [SubType],
	CONVERT(varchar,YEAR(DateCompleted)) + '-' + CONVERT(varchar,Month(DateCompleted)) as [Date],
	G.[Description] as [Details]
	FROM AccGL G
	LEFT JOIN (SELECT * FROM AccGLCode) GC ON (G.Divisionid = GC.Divisionid OR GC.Divisionid = 0) and upper(G.Type) = upper(GC.GLType) AND G.JournalID = GC.GLCateGoryID
	LEFT JOIN Lookup LD ON G.DivisionID = LD.LookupID
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum From Projects) P ON G.ProjectID = P.ProjectID
	LEFT JOIN (SELECT AssetID, SerialNo, StockID FROM ACCAsset) A ON G.AssetID = A.AssetID
	LEFT JOIN (SELECT StockID, StockDescription, SubTypeID  FROM AccStock) STK ON A.StockID = STK.StockID
	LEFT JOIN LinkLookup SST ON STK.SubTypeID = SST.LinkLookupID 
	LEFT JOIN Lookup RC ON G.ReportCategoryID = RC.LookupID 
	where round(isnull(Dr,0) + isnull(Cr,0),2) <>0 
	AND ISNULL(G.AssetID,0) <> 0 
	AND DateCompleted BETWEEN  Convert(varchar,YEAR(@Date)) + '/' + Convert(varchar,MONTH(@Date)) + '/01'   AND @Date 
	GROUP BY replace(GL, isnull(' - ' + RC.Value,''),'') ,Type,GC.GLCode, P.ProjectName,A.SerialNo, STK.StockDescription, G.DivisionID,P.ProjectNum,RC.Value ,SST.Value,
	CONVERT(varchar,YEAR(DateCompleted)) + '-' + CONVERT(varchar,Month(DateCompleted)),
	G.[Description]

	UNION ALL
	
	--YTD
	SELECT GC.GLCode,  replace(GL, isnull(' - ' + RC.Value,''),'') as [Description],
	[Type],RC.Value as [Report Category],
	P.ProjectNum [Project Code], 
	P.ProjectName as [Project],
	A.SerialNo as [Asset Code], 
	STK.StockDescription as [Asset],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) > 0  then sum(isnull(Dr,0)) - sum(isnull(Cr,0)) END as money),0) as [Dr],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) < 0  then sum(isnull(Cr,0)) - sum(isnull(Dr,0)) END as money),0) as [Cr],
	G.DivisionID,
	'2.YTD' as [Period],
	SST.value as [SubType],
	CONVERT(varchar,YEAR(DateCompleted)) + '-' + CONVERT(varchar,Month(DateCompleted)) as [Date],
	G.[Description]
	FROM AccGL G
	LEFT JOIN (SELECT * FROM AccGLCode) GC ON (G.Divisionid = GC.Divisionid OR GC.Divisionid = 0) and upper(G.Type) = upper(GC.GLType) AND G.JournalID = GC.GLCateGoryID
	LEFT JOIN Lookup LD ON G.DivisionID = LD.LookupID
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum From Projects) P ON G.ProjectID = P.ProjectID
	LEFT JOIN (SELECT AssetID, SerialNo, StockID FROM ACCAsset) A ON G.AssetID = A.AssetID
	LEFT JOIN (SELECT StockID, StockDescription, SubTypeID  FROM AccStock) STK ON A.StockID = STK.StockID
	LEFT JOIN LinkLookup SST ON STK.SubTypeID = SST.LinkLookupID 
	LEFT JOIN Lookup RC ON G.ReportCategoryID = RC.LookupID 
	where round(isnull(Dr,0) + isnull(Cr,0),2) <>0 
	AND ISNULL(G.AssetID,0) <> 0 
	AND DateCompleted BETWEEN  @PeriodStart   AND @Date 
	GROUP BY replace(GL, isnull(' - ' + RC.Value,''),'') ,Type,GC.GLCode, P.ProjectName,A.SerialNo, STK.StockDescription, G.DivisionID, P.ProjectNum ,RC.Value ,SST.Value,
	CONVERT(varchar,YEAR(DateCompleted)) + '-' + CONVERT(varchar,Month(DateCompleted)),
	G.[Description]
		
	UNION ALL
	
	--LTD
	SELECT GC.GLCode,  replace(GL, isnull(' - ' + RC.Value,''),'') as [Description],
	[Type],RC.Value as [Report Category],
	P.ProjectNum [Project Code], 
	P.ProjectName as [Project],
	A.SerialNo as [Asset Code], 
	STK.StockDescription as [Asset],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) > 0  then sum(isnull(Dr,0)) - sum(isnull(Cr,0)) END as money),0) as [Dr],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) < 0  then sum(isnull(Cr,0)) - sum(isnull(Dr,0)) END as money),0) as [Cr],
	G.DivisionID,
	'3.LTD' as [Period],
	SST.value as [SubType],
	CONVERT(varchar,YEAR(DateCompleted)) + '-' + CONVERT(varchar,Month(DateCompleted)) as [Date],
	G.[Description]
	FROM AccGL G
	LEFT JOIN (SELECT * FROM AccGLCode) GC ON (G.Divisionid = GC.Divisionid OR GC.Divisionid = 0) and upper(G.Type) = upper(GC.GLType) AND G.JournalID = GC.GLCateGoryID
	LEFT JOIN Lookup LD ON G.DivisionID = LD.LookupID
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum From Projects) P ON G.ProjectID = P.ProjectID
	LEFT JOIN (SELECT AssetID, SerialNo, StockID FROM ACCAsset) A ON G.AssetID = A.AssetID
	LEFT JOIN (SELECT StockID, StockDescription, SubTypeID  FROM AccStock) STK ON A.StockID = STK.StockID
	LEFT JOIN LinkLookup SST ON STK.SubTypeID = SST.LinkLookupID 
	LEFT JOIN Lookup RC ON G.ReportCategoryID = RC.LookupID 
	where round(isnull(Dr,0) + isnull(Cr,0),2) <>0 
	AND ISNULL(G.AssetID,0) <> 0 
	AND DateCompleted <= @Date 
	GROUP BY replace(GL, isnull(' - ' + RC.Value,''),'') ,Type,GC.GLCode, P.ProjectName,A.SerialNo, STK.StockDescription, G.DivisionID, P.ProjectNum ,RC.Value,SST.Value,
	CONVERT(varchar,YEAR(DateCompleted)) + '-' + CONVERT(varchar,Month(DateCompleted)),
	G.[Description]
		
	) A
LEFT JOIN Lookup LD ON A.DivisionID = LD.LookupID 
Group by A.[Type], A.GLCode,  A.[Project], A.[Asset], A.[Project Code] , A.[Asset Code] , LD.Value ,[SubType], A.[Period],[Report Category],A.Date, [Details]
HAVING Convert(money,round(sum(Dr) - sum(Cr),2)) <> 0 
ORDER BY LD.Value desc, [Asset Code],[Project Code] ,Period ,A.Date
GO