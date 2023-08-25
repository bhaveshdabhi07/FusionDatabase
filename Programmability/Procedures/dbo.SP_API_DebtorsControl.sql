SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_DebtorsControl]
(
	@FromDate datetime = NULL,
	@EndDate datetime = NULL,
	@DocNo bigint = NULL,
	@Client varchar(max) = NULL,
	@Division varchar(max) = NULL,
	@Description varchar(max) = NULL,
	@ReportCat varchar(max) = NULL,
	@Start int = 0,
	@Length int = 999,
	@DocType varchar(max) = NULL,
	@FromDateCreated datetime = NULL,
	@EndDateCreated datetime = NULL
)
AS

--Created by		: Unknown
--Created date		: Unknown
--Last modified by	: Jarod
--Last modified		: 2023/08/25 08:15
--Comment			: Changed DivisionID to facilitate multiple DivisionSearch - Mubin request for PPLE
--					- Maintains existing functions such as 
--					- @Division = '' or null still returns all divisions
--					- @Division = 'FUS001' still returns only Data for Division 'FUS001'
--					- @Division = 'FUS001,FUS002' now returns data for all specified divisions



--DECLARE @FromDate datetime = '2021/01/01 00:00:00'
--DECLARE @EndDate datetime = '2023/04/25 00:00:00'
--DECLARE @DocNo bigint = 0
--DECLARE @Client varchar(max) = ''
--DECLARE @Division varchar(max) = ''
--DECLARE @Description varchar(max) = ''
--DECLARE @ReportCat varchar(max) = ''
--DECLARE @Start int = 0
--DECLARE @Length int = 999
--DECLARE @DocType varchar(max) = 'Invoice'
--Declare @FromDateCreated datetime = null
--Declare @EndDateCreated datetime = null


--Jarod - 2023/08/25 - This was changed as per Mubins request to facilitate multiple divisions in the search
Declare @DivisionsToSearch table
(
	DivisionID int
)

--Jarod - 2023/06/26 - This was changed from a wildcard search to an explicit search
--This was due to PPLE having a division 'Pple Hospitality'(ID 23039) and 'Hospitality'(ID 32735)
--Results were not being displayed due to the incorrect division being selected

insert into @DivisionsToSearch
select LookupID
from Lookup lkUp
cross Apply STRING_SPLIT(@Division,',') split
where 
	Class = 'Divisions' and lkUp.Value in (split.value)
	or (isnull(@Division, '') = '')

DECLARE @ReportCatID int = (Select Top 1 LookupID From Lookup where Class = 'GLReportCategory' AND Value = @ReportCat Order By LookupID)

Select
	DIV.Value as [Division],
	DM.DocID,
	E.Company as [CustomerName],
	DM.DocType,
	DM.DocNo,
	DM.DocStatus,
	DM.Descr as [Description],
	DM.ClientPO as [OrderNumber],
	ISNULL(RC.Value,'') as [ReportCategory],
	DM.DateCreated,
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
Left join @DivisionsToSearch divSearch on DM.DivisionID = divSearch.DivisionID
Where (DM.DateCompleted BETWEEN @FromDate AND @EndDate or isnull(@FromDate, '') = '' or isnull(@EndDate, '') = '')
AND (DM.DateCreated BETWEEN @FromDateCreated AND @EndDateCreated or isnull(@FromDateCreated, '') = '' or isnull(@EndDateCreated, '') = '')
AND (ISNULL(@DocNo,0) = 0 OR DM.DocNo = @DocNo)
AND (ISNULL(@Client,'') = '' OR E.Company LIKE '%' + @Client + '%')
AND (ISNULL(@Description,'') = '' OR DM.Descr LIKE '%' + @Description + '%')
AND (ISNULL(@ReportCatID,0) = 0 OR E.ReportCategoryID = @ReportCatID)
AND (ISNULL(@DocType,'') = '' OR CharIndex(',' + convert(varchar,DM.DocType) +',' ,  ',' + @DocType + ',') > 0)
AND (divSearch.DivisionID is not null)

Order By DM.DateCompleted
OFFSET @Start ROWS FETCH NEXT @Length ROWS ONLY  





Select
	Count(*) as [CNT]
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
Left join @DivisionsToSearch divSearch on DM.DivisionID = divSearch.DivisionID
Where (DM.DateCompleted BETWEEN @FromDate AND @EndDate or isnull(@FromDate, '') = '' or isnull(@EndDate, '') = '')
AND (DM.DateCreated BETWEEN @FromDateCreated AND @EndDateCreated or isnull(@FromDateCreated, '') = '' or isnull(@EndDateCreated, '') = '')
AND (ISNULL(@DocNo,0) = 0 OR DM.DocNo = @DocNo)
AND (ISNULL(@Client,'') = '' OR E.Company LIKE '%' + @Client + '%')
AND (ISNULL(@Description,'') = '' OR DM.Descr LIKE '%' + @Description + '%')
AND (ISNULL(@ReportCatID,0) = 0 OR E.ReportCategoryID = @ReportCatID)
AND (ISNULL(@DocType,'') = '' OR CharIndex(',' + convert(varchar,DM.DocType) +',' ,  ',' + @DocType + ',') > 0)
AND (divSearch.DivisionID is not null)

Select
	--DIV.Value as [Division],
	--DM.DocID,
	--E.Company as [CustomerName],
	--DM.DocType,
	--DM.DocNo,
	--DM.Descr as [Description],
	--ISNULL(RC.Value,'') as [ReportCategory],
	--DM.DateCompleted,
	ROUND(SUM(ISNULL(DD.TotalExcl,0)),2) as [TotalExcl],
	ROUND(SUM(ISNULL(DD.TotalVAT,0)),2) as [TotalVAT],
	ROUND(SUM(ISNULL(DD.TotalIncl,0)),2) as [TotalIncl]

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
Left join @DivisionsToSearch divSearch on DM.DivisionID = divSearch.DivisionID
Where (DM.DateCompleted BETWEEN @FromDate AND @EndDate or isnull(@FromDate, '') = '' or isnull(@EndDate, '') = '')
AND (DM.DateCreated BETWEEN @FromDateCreated AND @EndDateCreated or isnull(@FromDateCreated, '') = '' or isnull(@EndDateCreated, '') = '')
AND (ISNULL(@DocNo,0) = 0 OR DM.DocNo = @DocNo)
AND (ISNULL(@Client,'') = '' OR E.Company LIKE '%' + @Client + '%')
AND (ISNULL(@Description,'') = '' OR DM.Descr LIKE '%' + @Description + '%')
AND (ISNULL(@ReportCatID,0) = 0 OR E.ReportCategoryID = @ReportCatID)
AND (ISNULL(@DocType,'') = '' OR CharIndex(',' + convert(varchar,DM.DocType) +',' ,  ',' + @DocType + ',') > 0)
AND (divSearch.DivisionID is not null)
GO