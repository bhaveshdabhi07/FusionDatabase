SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_RPT_TrialBalance_Consolidated] (@Date datetime)
AS

DECLARE @PeriodStart as datetime
SET @PeriodStart = 0

--Trial Balance
SELECT 
LD.Value as [Division], 
GLCode as [Code],Type,  [Description],[Report Category] ,
[Project Code],[Project], [Asset Code], [Asset] ,
sum(MonthDr) - sum(MonthCr) as [MTD], 
sum(YearDr) - sum(YearCr) as [YTD]
FROM 	(
	
	SELECT GC.GLCode, replace(GL, isnull(' - ' + RC.Value,''),'') as [Description],
	[Type],RC.Value as [Report Category],
	P.ProjectNum [Project Code], 
	P.ProjectName as [Project],
	isnull(A.SerialNo,'') as [Asset Code],
	STK.StockDescription as [Asset],
	0 as [MonthDr],
	0 as [MonthCr],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) > 0  then sum(isnull(Dr,0)) - sum(isnull(Cr,0)) END as money),0) as [YearDr],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) < 0  then sum(isnull(Cr,0)) - sum(isnull(Dr,0)) END as money),0) as [YearCr],
	G.DivisionID
	FROM AccGL G
	LEFT JOIN (SELECT * FROM AccGLCode) GC ON (G.Divisionid = GC.Divisionid OR GC.Divisionid = 0) and upper(G.Type) = upper(GC.GLType) AND G.JournalID = GC.GLCateGoryID
	LEFT JOIN Lookup LD ON G.DivisionID = LD.LookupID
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum From Projects) P ON G.ProjectID = P.ProjectID
	LEFT JOIN (SELECT AssetID, SerialNo, StockID FROM ACCAsset) A ON G.AssetID = A.AssetID
	LEFT JOIN (SELECT StockID, StockDescription FROM AccStock) STK ON A.StockID = STK.StockID
	LEFT JOIN Lookup RC ON G.ReportCategoryID = RC.LookupID 
	where isnull(Dr,0) + isnull(Cr,0) <>0 
	AND DateCompleted <= @Date 
	--{where}
	GROUP BY replace(GL, isnull(' - ' + RC.Value,''),'') ,Type,GC.GLCode, P.ProjectName,A.SerialNo, STK.StockDescription, G.DivisionID,P.ProjectNum,RC.Value 

	UNION ALL
	
	SELECT GC.GLCode,  replace(GL, isnull(' - ' + RC.Value,''),'') as [Description],
	[Type],RC.Value as [Report Category],
	P.ProjectNum [Project Code], 
	P.ProjectName as [Project],
	A.SerialNo as [Asset Code], 
	STK.StockDescription as [Asset],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) > 0  then sum(isnull(Dr,0)) - sum(isnull(Cr,0)) END as money),0) as [MonthDr],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) < 0  then sum(isnull(Cr,0)) - sum(isnull(Dr,0)) END as money),0) as [MonthCr],
	0 as [YearDr],
	0 as [YearCr],
	G.DivisionID
	FROM AccGL G
	LEFT JOIN (SELECT * FROM AccGLCode) GC ON (G.Divisionid = GC.Divisionid OR GC.Divisionid = 0) and upper(G.Type) = upper(GC.GLType) AND G.JournalID = GC.GLCateGoryID
	LEFT JOIN Lookup LD ON G.DivisionID = LD.LookupID
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum From Projects) P ON G.ProjectID = P.ProjectID
	LEFT JOIN (SELECT AssetID, SerialNo, StockID FROM ACCAsset) A ON G.AssetID = A.AssetID
	LEFT JOIN (SELECT StockID, StockDescription FROM AccStock) STK ON A.StockID = STK.StockID
	LEFT JOIN Lookup RC ON G.ReportCategoryID = RC.LookupID 
	where isnull(Dr,0) + isnull(Cr,0) <>0 
	AND DateCompleted <= @Date AND DateCompleted >= @PeriodStart
	--{where}
	GROUP BY replace(GL, isnull(' - ' + RC.Value,''),'') ,Type,GC.GLCode, P.ProjectName,A.SerialNo, STK.StockDescription, G.DivisionID, P.ProjectNum ,RC.Value 
		
	) A
LEFT JOIN Lookup LD ON A.DivisionID = LD.LookupID 
Group by A.[Type], A.GLCode, A.[Description] , A.[Project], A.[Asset], A.[Project Code] , A.[Asset Code] , LD.Value ,[Report Category]
ORDER BY LD.Value Desc, [Code],[Project Code]
GO