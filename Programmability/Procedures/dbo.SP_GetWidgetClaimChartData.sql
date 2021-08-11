SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE procedure [dbo].[SP_GetWidgetClaimChartData] (
@UserID nvarchar(max),
@WidgetName varchar(5000),
@StartDate datetime,
@EndDate datetime,
@DivisionID NVARCHAR(MAX),
@BusinessUnit NVARCHAR(MAX),
@ReportCategoryID NVARCHAR(MAX)
)

AS
BEGIN

IF(@WidgetName = 'TopFiveProjectsAssigned')
BEGIN
	select Top 5 p.ProjectName as [name], Convert(decimal(18,2),ISNULL(SUM((CASE When em.Tax > 0 THEN (em.CostPriceEx * ((100 + em.Tax) / 100)) ELSE em.CostPriceEx END) * em.Qty),0)) as [y] from EXPENDITURE_MASTER em 
	JOIN Projects p on em.ProjectID = p.ProjectID
	Left Join USers U
	ON EM.CreatedBy = U.UserID
	Left Join UserReportCategories UR
	ON U.USerID = UR.UserID
	where CharIndex(',' + convert(varchar,em.CreatedBy) +',' ,  ',' + @UserID + ',') > 0 AND em.DocType = 'Expense Claim'
	AND CAST(DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
	AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,em.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
	AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,em.JobDepartmentID) +',' ,  ',' + @BusinessUnit + ',') > 0)
	AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
	group by em.ProjectID,p.ProjectName
	Order By y DESC
END
ELSE IF(@WidgetName = 'ClaimsPerBusinessUnit')
BEGIN
	select l.Value as [name], Convert(decimal(18,2),ISNULL(SUM((CASE When em.Tax > 0 THEN (em.CostPriceEx * ((100 + em.Tax) / 100)) ELSE em.CostPriceEx END) * em.Qty),0)) as [y] from EXPENDITURE_MASTER em 
	JOIN Lookup l on em.JobDepartmentID = l.LookupID
	Left Join USers U
	ON EM.CreatedBy = U.UserID
	Left Join UserReportCategories UR
	ON U.USerID = UR.UserID
	where CharIndex(',' + convert(varchar,em.CreatedBy) +',' ,  ',' + @UserID + ',') > 0 AND em.DocType = 'Expense Claim'
	AND CAST(EM.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
	AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,em.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
	AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,em.JobDepartmentID) +',' ,  ',' + @BusinessUnit + ',') > 0)
	AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
	group by em.JobDepartmentID,l.Value
END
ELSE IF(@WidgetName = 'ClaimsStatusChart')
BEGIN
	select em.DocStatus as [name], Convert(decimal(18,2),ISNULL(SUM((CASE When em.Tax > 0 THEN (em.CostPriceEx * ((100 + em.Tax) / 100)) ELSE em.CostPriceEx END) * em.Qty),0)) as [y] from EXPENDITURE_MASTER em 
	Left Join Users U
	ON EM.CreatedBy = U.UserID
	Left Join UserReportCategories UR
	ON U.USerID = UR.UserID
	where CharIndex(',' + convert(varchar,em.CreatedBy) +',' ,  ',' + @UserID + ',') > 0 AND em.DocType = 'Expense Claim'
	AND CAST(DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
	AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,em.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
	AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,em.JobDepartmentID) +',' ,  ',' + @BusinessUnit + ',') > 0)
	AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
	group by em.DocStatus
END
ELSE IF (@WidgetName = 'PendingClaimTable')
BEGIN
Select 
	E.Company as ClientName,
	P.ProjectName,
	EM.DateCreated,
	U.FirstName + ' ' + U.Surname as CreatedName,
	Sum(CostPRiceEx * QTY * (100 + EM.Tax) /100) as Total
From EXPENDITURE_MASTER EM
Left Join Entity E
ON EM.ClientID = E.EntityID
Left Join Projects P
ON EM.ProjectID = P.ProjectID
Left Join Users U
ON EM.CreatedBy = U.UserID
Left Join UserReportCategories UR
ON U.USerID = UR.UserID
Where DocType = 'Expense Claim' AND DocStatus = 'Pending'
AND (CharIndex(',' + convert(varchar,em.Appr1) +',' ,  ',' + @UserID + ',') > 0 OR 
CharIndex(',' + convert(varchar,em.Appr2) +',' ,  ',' + @UserID + ',') > 0 OR 
CharIndex(',' + convert(varchar,em.Appr3) +',' ,  ',' + @UserID + ',') > 0)
AND (@DivisionID is null OR (CharIndex(',' + convert(varchar,DivisionID) +',' ,  ',' + @DivisionID + ',') > 0))
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,em.JobDepartmentID) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND CAST(DateCreated AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
Group By E.Company,	P.ProjectName,EM.DateCreated, U.FirstName,U.Surname
END
END
GO