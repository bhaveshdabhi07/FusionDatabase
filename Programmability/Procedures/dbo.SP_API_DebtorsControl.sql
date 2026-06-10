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
	@EndDateCreated datetime = NULL,
	@Other4 varchar(500) = null,
	@Other5 varchar(500) = null,
	@Other6 varchar(500) = null,
	@DocStatuses varchar(500) = null,
	@Other1 int = null,
	@Other2 int = null,
	@Other3 int = null
)
AS

--Created by		: Unknown
--Created date		: Unknown
--Last modified by	: Freddy
--Last modified		: 2026/02/18 15:26
--Comment			: added prefix and shoehorned in some 'AI'


--DECLARE @FromDate datetime = null
--DECLARE @EndDate datetime = null
--DECLARE @DocNo bigint = 0
--DECLARE @Client varchar(max) = ''
--DECLARE @Division varchar(max) = 'FUS002,FUS003,FUS001,FUS004,Hospitality,Industrial,Test Staff Link'
--DECLARE @Description varchar(max) = ''
--DECLARE @ReportCat varchar(max) = ''
--DECLARE @Start int = 0
--DECLARE @Length int = 999
--DECLARE @DocType varchar(max) = null
--Declare @FromDateCreated datetime = null
--Declare @EndDateCreated datetime = null
--Declare @Other4 varchar(500) = null
--Declare @Other5 varchar(500) = null
--Declare @Other6 varchar(500) = ''
--Declare @DocStatuses varchar(500) = null
--DECLARE @Other1 int = null
--DECLARE @Other2 int = null
--DECLARE @Other3 int = null


--Jarod - 2023/08/25 - This was changed as per Mubins request to facilitate multiple divisions in the search
Declare @DivisionsToSearch table
(
	DivisionID int
)
--Jarod - 2023/09/21 - This was changed as per Mubins request to facilitate multiple docTypes in the search
Declare @DocTypesToReturn table
(
	DocType varchar(100)
)
--Jarod - 2023/10/03 - This was changed as per Mubins request to facilitate multiple Other6 in the search
Declare @Other6ToReturn table
(
	RecordValue varchar(100)
)

--Jarod - 2024/02/13 - Ticket 74532
Declare @StatusesToReturn table
(
	StatusValue varchar(15)
)

--Jarod - 2024/02/13 - Ticket 74532
Declare @ReportCategoriesToReturn table
(
	ReportCategory varchar(15)
)

--Jarod - 2024/02/13 - Ticket 74532
Declare @ClientsIDsToReturn table
(
	ClientID integer
)



--Jarod - 2023/06/26 - This was changed from a wildcard search to an explicit search
--This was due to PPLE having a division 'Pple Hospitality'(ID 23039) and 'Hospitality'(ID 32735)
--Results were not being displayed due to the incorrect division being selected

insert into @DivisionsToSearch
select LookupID
from (select LookupID, Value from Lookup where Class = 'Divisions') lkUp
cross Apply STRING_SPLIT(isnull(@Division, ''),',') split
where 
	lkUp.Value in (split.value)
	or (isnull(@Division, '') = '')


insert into @DocTypesToReturn
select dm.DocType
from (select doctype from DEBTOR_MASTER group by Doctype) dm
cross Apply STRING_SPLIT(ISNULL(@DocType, ''),',') split
where Dm.DocType in (split.value)
	or (ISNULL(@DocType, '') = '')

insert into @Other6ToReturn
select dm.other6
from (select other6 from DEBTOR_MASTER group by other6) dm
cross Apply STRING_SPLIT(ISNULL(@Other6, ''),',') split
where Dm.other6 in (split.value)
	or (ISNULL(@Other6, '') = '')

insert into @StatusesToReturn
select split.value
from STRING_SPLIT(ISNULL(@DocStatuses, ''),',') split

insert into @ClientsIDsToReturn
select cast(split.value as int)
from STRING_SPLIT(ISNULL(@Client, ''),',') split

insert into @ReportCategoriesToReturn
select LookupID
from (select LookupID, Value from Lookup where Class = 'GLReportCategory') lkUp
cross Apply STRING_SPLIT(isnull(@ReportCat, ''),',') split
where 
	lkUp.Value in (split.value)
	or (isnull(@ReportCat, '') = '')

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
	DM.Memo,
	ISNULL(RC.Value,'') as [ReportCategory],
	DM.DateCreated,
	DM.DateCompleted,
	ISNULL(DD.TotalExcl,0) * CASE WHEN DM.DocType IN ('Credit Note', 'Payment Receipt') THEN -1 ELSE 1 END as [TotalExcl],
    ISNULL(DD.TotalVAT,0) * CASE WHEN DM.DocType IN ('Credit Note', 'Payment Receipt') THEN -1 ELSE 1 END as [TotalVAT],
    ISNULL(DD.TotalIncl,0) * CASE WHEN DM.DocType IN ('Credit Note', 'Payment Receipt') THEN -1 ELSE 1 END as [TotalIncl],
	DM.other4,
	DM.other5,
	DM.other6,
	E.EntityID,
	OT1.Value as [Other1],
	OT2.Value as [Other2],
	OT3.Value as [Other3],
	ISNULL(AiDS.Prefix,'') AS Prefix
FROM Debtor_Master DM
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
Left join @DivisionsToSearch divSearch 
	on DM.DivisionID = divSearch.DivisionID
Left join @DocTypesToReturn docReturn 
	on DM.DocType = docReturn.DocType
Left join @Other6ToReturn other6Return 
	on DM.other6 = other6Return.RecordValue
left join @StatusesToReturn statusSearch 
	on DM.DocStatus = statusSearch.StatusValue
left join @ClientsIDsToReturn clientSearch 
	on E.EntityID = clientSearch.ClientID
Left Join Lookup OT1
	ON DM.other1 = OT1.LookupID
Left Join Lookup OT2
	ON DM.other2 = OT2.LookupID
Left Join Lookup OT3
	ON DM.other3 = OT3.LookupID
LEFT JOIN AccDocumentSetup AiDS
	ON DM.DivisionID = AiDS.DivisionID 
Where (DM.DateCompleted BETWEEN @FromDate AND @EndDate or isnull(@FromDate, '') = '' or isnull(@EndDate, '') = '')
AND (DM.DateCreated BETWEEN @FromDateCreated AND @EndDateCreated or isnull(@FromDateCreated, '') = '' or isnull(@EndDateCreated, '') = '')
AND (ISNULL(@DocNo,0) = 0 OR DM.DocNo = @DocNo)
AND (Isnull(@client, '') = '' or clientSearch.ClientID is not null)
AND (ISNULL(@Description,'') = '' OR DM.Descr LIKE '%' + @Description + '%')
AND (ISNULL(@ReportCatID,'') = '' OR E.ReportCategoryID = @ReportCatID)
AND (divSearch.DivisionID is not null)
AND (docReturn.DocType is not null)
AND (ISNULL(@Other6,'') = '' OR other6Return.RecordValue is not null)
And (isnull(@Other4,'') = '' or DM.other4 like '%' + @Other4 + '%')
And (isnull(@Other5,'') = '' or DM.other5 like '%' + @Other5 + '%')
and (isnull(@DocStatuses,'') = '' or statusSearch.StatusValue is not null)
AND (ISNULL(@Other1,0) = 0 OR DM.other1 = @Other1)
AND (ISNULL(@Other2,0) = 0 OR DM.other2 = @Other2)
AND (ISNULL(@Other3,0) = 0 OR DM.other3 = @Other3)

Order By DM.DocID DESC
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
Left join @DocTypesToReturn docReturn on DM.DocType = docReturn.DocType
Left join @Other6ToReturn other6Return on DM.other6 = other6Return.RecordValue
left join @StatusesToReturn statusSearch on DM.DocStatus = statusSearch.StatusValue
left join @ClientsIDsToReturn clientSearch on E.EntityID = clientSearch.ClientID
Where (DM.DateCompleted BETWEEN @FromDate AND @EndDate or isnull(@FromDate, '') = '' or isnull(@EndDate, '') = '')
AND (DM.DateCreated BETWEEN @FromDateCreated AND @EndDateCreated or isnull(@FromDateCreated, '') = '' or isnull(@EndDateCreated, '') = '')
AND (ISNULL(@DocNo,0) = 0 OR DM.DocNo = @DocNo)
AND (Isnull(@client, '') = '' or clientSearch.ClientID is not null)
AND (ISNULL(@Description,'') = '' OR DM.Descr LIKE '%' + @Description + '%')
AND (ISNULL(@ReportCatID,0) = 0 OR E.ReportCategoryID = @ReportCatID)
AND (divSearch.DivisionID is not null)
AND (docReturn.DocType is not null)
AND (ISNULL(@Other6,'') = '' OR other6Return.RecordValue is not null)
And (isnull(@Other4,'') = '' or DM.other4 like '%' + @Other4 + '%')
And (isnull(@Other5,'') = '' or DM.other5 like '%' + @Other5 + '%')
and (isnull(@DocStatuses,'') = '' or statusSearch.StatusValue is not null)
AND (ISNULL(@Other1,0) = 0 OR DM.other1 = @Other1)
AND (ISNULL(@Other2,0) = 0 OR DM.other2 = @Other2)
AND (ISNULL(@Other3,0) = 0 OR DM.other3 = @Other3)

Select
	--DIV.Value as [Division],
	--DM.DocID,
	--E.Company as [CustomerName],
	--DM.DocType,
	--DM.DocNo,
	--DM.Descr as [Description],
	--ISNULL(RC.Value,'') as [ReportCategory],
	--DM.DateCompleted,
	ROUND(SUM(ISNULL(DD.TotalExcl,0) * CASE WHEN DM.DocType IN ('Credit Note', 'Payment Receipt') THEN -1 ELSE 1 END), 2) as [TotalExcl],
	ROUND(SUM(ISNULL(DD.TotalVAT,0) * CASE WHEN DM.DocType IN ('Credit Note', 'Payment Receipt') THEN -1 ELSE 1 END), 2) as [TotalVAT],
	ROUND(SUM(ISNULL(DD.TotalIncl,0) * CASE WHEN DM.DocType IN ('Credit Note', 'Payment Receipt') THEN -1 ELSE 1 END), 2) as [TotalIncl]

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
Left join @DocTypesToReturn docReturn on DM.DocType = docReturn.DocType
Left join @Other6ToReturn other6Return on DM.other6 = other6Return.RecordValue
left join @StatusesToReturn statusSearch on DM.DocStatus = statusSearch.StatusValue
left join @ClientsIDsToReturn clientSearch on E.EntityID = clientSearch.ClientID
Where (DM.DateCompleted BETWEEN @FromDate AND @EndDate or isnull(@FromDate, '') = '' or isnull(@EndDate, '') = '')
AND (DM.DateCreated BETWEEN @FromDateCreated AND @EndDateCreated or isnull(@FromDateCreated, '') = '' or isnull(@EndDateCreated, '') = '')
AND (ISNULL(@DocNo,0) = 0 OR DM.DocNo = @DocNo)
AND (Isnull(@client, '') = '' or clientSearch.ClientID is not null)
AND (ISNULL(@Description,'') = '' OR DM.Descr LIKE '%' + @Description + '%')
AND (ISNULL(@ReportCatID,0) = 0 OR E.ReportCategoryID = @ReportCatID)
AND (divSearch.DivisionID is not null)
AND (docReturn.DocType is not null)
AND (ISNULL(@Other6,'') = '' OR other6Return.RecordValue is not null)
And (isnull(@Other4,'') = '' or DM.other4 like '%' + @Other4 + '%')
And (isnull(@Other5,'') = '' or DM.other5 like '%' + @Other5 + '%')
and (isnull(@DocStatuses,'') = '' or statusSearch.StatusValue is not null)
AND (ISNULL(@Other1,0) = 0 OR DM.other1 = @Other1)
AND (ISNULL(@Other2,0) = 0 OR DM.other2 = @Other2)
AND (ISNULL(@Other3,0) = 0 OR DM.other3 = @Other3)
GO