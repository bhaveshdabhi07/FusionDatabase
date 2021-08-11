SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_RPT_Project_PL] (@Date datetime)
AS


DECLARE @PeriodStart as datetime
SET @PeriodStart = (SELECT top 1 convert(datetime,CustValue) FROM crmsetup where [Description] = 'GenAccSettings' and Variable = 'FinStartDate')
SET @PeriodStart = Convert(varchar,YEAR(@Date)) + '/' + Convert(varchar,MONTH(@PeriodStart)) + '/' + Convert(varchar,DAY(@PeriodStart))

--Trial Balance
SELECT 
LD.Value as [Division], 
GLCode as [Code],ltrim(rtrim(Type)) as [Type],  [Description], [Description]  as  [Description Filter],[Report Category] ,
[Project Code],[Project],
Convert(money,sum(round( CASE WHEN  Year([DateCompleted]) = year(@Date) AND Month(DateCompleted) = Month(@Date) 
	THEN DR - Cr
	ELSE 0
END ,2))) as [Amount MTD], 
Convert(money,sum(round( CASE WHEN  Year([DateCompleted]) = year(dateadd(m,-1,@Date)) AND Month(DateCompleted) = Month(dateadd(m,-1,@Date)) 
	THEN DR - Cr
	ELSE 0
END ,2))) as [Amount Prior MTD],
Convert(money,round(sum(Dr) - SUM(cr),2)) as [Amount LTD],
[Details]
FROM 	(

	SELECT GC.GLCode, replace(GL, isnull(' - ' + RC.Value,''),'') as [Description],
	[Type],RC.Value as [Report Category],
	P.ProjectNum [Project Code], 
	P.ProjectName as [Project],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) > 0  then sum(isnull(Dr,0)) - sum(isnull(Cr,0)) END as money),0) as [Dr],
	isnull(cast(CASE WHEN sum(isnull(Dr,0)) - sum(isnull(Cr,0)) < 0  then sum(isnull(Cr,0)) - sum(isnull(Dr,0)) END as money),0) as [Cr],
	G.DivisionID,
	DateCompleted,
	G.[Description] as [Details]
	FROM AccGL G
	LEFT JOIN (SELECT * FROM AccGLCode) GC ON (G.Divisionid = GC.Divisionid OR GC.Divisionid = 0) and upper(G.Type) = upper(GC.GLType) AND G.JournalID = GC.GLCateGoryID
	LEFT JOIN Lookup LD ON G.DivisionID = LD.LookupID
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum From Projects) P ON G.ProjectID = P.ProjectID 
	LEFT JOIN Lookup RC ON G.ReportCategoryID = RC.LookupID 
	where round(isnull(Dr,0) + isnull(Cr,0),2) <> 0 
	AND [Type]  in ('EXPENSE', 'COST OF SALES', 'INCOME', 'OTHER INCOME')
	AND DateCompleted <= @Date 
	AND isnull(G.ProjectID,0) > 0
	GROUP BY replace(GL, isnull(' - ' + RC.Value,''),'') ,Type,GC.GLCode, P.ProjectName, G.DivisionID,P.ProjectNum,RC.Value ,
	DateCompleted,
	G.[Description]

		
		
	) A
LEFT JOIN Lookup LD ON A.DivisionID = LD.LookupID 
Group by A.[Type], A.GLCode, A.[Description] , A.[Project],  A.[Project Code] ,  LD.Value ,[Report Category], [Details]
HAVING Convert(money,round(sum(Dr) - sum(Cr),2)) <> 0 

ORDER BY LD.Value desc, [Project Code]
GO