SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_DebtorsControl]
(
	@FromDate datetime,
	@EndDate datetime,
	@DocNo bigint = NULL,
	@Client varchar(max) = NULL,
	@Division varchar(max) = NULL,
	@Description varchar(max) = NULL,
	@ReportCat varchar(max) = NULL,
	@Start int = 0,
	@Length int = 999
)
AS
--DECLARE @FromDate datetime = '2023-01-01'
--DECLARE @EndDate datetime = GetDate()
--DECLARE @DocNo bigint = NULL
--DECLARE @Client varchar(max) = NULL
--DECLARE @Description varchar(max) = NULL
--DECLARE @Start int = 0
--DECLARE @Length int = 999

IF (ISNULL(@Division,'') <> '')
BEGIN
DECLARE @DivisionID int = (Select Top 1 LookupID From Lookup where Class = 'Divisions' AND Value LIKE '%' + @Division + '%' Order By LookupID)
END

IF (ISNULL(@ReportCat,'') <> '')
BEGIN
DECLARE @ReportCatID int = (Select Top 1 LookupID From Lookup where Class = 'GLReportCategory' AND Value LIKE '%' + @ReportCat + '%' Order By LookupID)
END

Select
	DIV.Value as [Division],
	DM.DocID,
	E.Company as [CustomerName],
	DM.DocType,
	DM.DocNo,
	DM.Descr as [Description],
	ISNULL(RC.Value,'') as [ReportCategory],
	DM.DateCompleted,
	ISNULL(DD.TotalExcl,0) as [TotalExcl],
	ISNULL(ROUND(DD.TotalVAT,2),0) as [TotalVAT],
	ISNULL(DD.TotalIncl,0) as [TotalIncl]

From Debtor_Master DM
Left Join Entity E
ON DM.EntityID = E.EntityID
Left Join (Select A.DocID, ROUND(A.TotalExcl,2) as TotalExcl, ROUND(A.TotalIncl,2) as TotalIncl, ROUND(A.TotalIncl,2) - ROUND(A.TotalExcl,2) as [TotalVAT] From (
				Select
					DD.DocID,
					SUM(((ISNULL(DD.PriceEx,0) * ISNULL(DD.QTY,0)) / ISNULL(DM.ROE,1)) - ((ISNULL(DD.PriceEx,0) * ISNULL(DD.Qty,0) * ((isnull(DD.discperc,0))/100)) / isnull(DM.ROE,1))) as [TotalExcl],
					SUM((((ISNULL(DD.PriceEx,0) * ISNULL(DD.QTY,0)) / ISNULL(DM.ROE,1)) - ((ISNULL(DD.PriceEx,0) * ISNULL(DD.Qty,0) * ((isnull(DD.discperc,0))/100)) / isnull(DM.ROE,1))) * (ISNULL(DD.Tax,0) /100.00 + 1)) as [TotalIncl]
				From Debtor_Detail DD
				Left Join Debtor_Master DM
				ON DD.DocID = DM.DocID
				Where ISNULL(DM.DocID,0) <> 0
				Group By DD.DocID)A 
				) DD
ON DM.DocID = DD.DocID
Left Join Lookup DIV
ON DM.DivisionID = DIV.LookupID
Left Join Lookup RC
ON E.ReportCategoryID = RC.LookupID
Where DM.DateCompleted BETWEEN @FromDate AND @EndDate
AND (ISNULL(@DocNo,0) = 0 OR DM.DocNo = @DocNo)
AND (ISNULL(@Client,'') = '' OR E.Company LIKE '%' + @Client + '%')
AND (ISNULL(@Description,'') = '' OR DM.Descr LIKE '%' + @Description + '%')
AND (ISNULL(@DivisionID,0) = 0 OR DM.DivisionID = @DivisionID)
AND (ISNULL(@ReportCatID,0) = 0 OR E.ReportCategoryID = @ReportCatID)
Order By DM.DateCompleted
OFFSET @Start ROWS FETCH NEXT @Length ROWS ONLY
GO