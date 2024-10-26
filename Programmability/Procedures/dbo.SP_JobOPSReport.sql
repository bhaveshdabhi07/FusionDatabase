SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_JobOPSReport]
(
	@Technician int,
	@Statuses nvarchar(max) = NULL,
	@EntityID int,
	@StartDate date,
	@EndDate date,
	@JobTypeID int
)
AS
BEGIN
/**********************************
--Created By	:	Mubin Saiyed
--Created Date	:	2023-01-16

***********************************/


Select js.ProjectID,
Sum((cast(isnull(iif(st.IsTangible=1,0,(js.PriceEx * js.Qty * ((100 - isnull(js.Discperc,0)) /100 )  * (1 + isnull(js.HandlingFeePerc,0)/100)  * (js.TAX /100.00 + 1))),0) as decimal(18,2)))) TotalLabour,
Sum((cast(isnull(iif(st.IsTangible=1,(js.PriceEx * js.Qty * ((100 - isnull(js.Discperc,0)) /100 )  * (1 + isnull(js.HandlingFeePerc,0)/100)  * (js.TAX /100.00 + 1)),0),0) as decimal(18,2)))) TotalMaterial,
Sum((cast(isnull((js.PriceEx * js.Qty * ((100 - isnull(js.Discperc,0)) /100 )  * (1 + isnull(js.HandlingFeePerc,0)/100)  * (js.TAX /100.00 + 1)),0) as decimal(18,2)))) TotalInc 
into #JobStock 
from Job_Stock js
left join AccStock st 
	on js.StockID=st.StockID
Where js.ProjectID is not null
Group by js.ProjectID

select 
P.JobID,
P.DateCreated,
P.Company,
P.JobStatus,
STUFF((Select ','+CAST(s.Firstname +' '+ s.Surname  AS VARCHAR(max)) From JobTechnician JT 
		Left Join Staff S ON JT.StaffID = S.StaffID Where JT.ProjectID = P.JobID and JT.IsTechnician='true'   
        FOR XML PATH('')),1,1,'') JobTechnicians,
P.CreatedBy,
ET.Value EntityTypeName,
ES.Value EntitySubTypeName,
LD.Notes LeadNotes, 
cast(ISNULL(JS.TotalLabour,0) as decimal(18,2)) TotalQuoteLabour,
cast(ISNULL(JS.TotalMaterial,0) as decimal(18,2)) TotalQuoteMaterial,isnull(JS.TotalInc,0) TotalQuote
from V_JOB_LIST P 
LEFT JOIN Entity E ON P.EntityID=E.EntityID
LEFT JOIN Lookup ET ON E.EntityTypeID=ET.LookupID
LEFT JOIN Lookup ES ON E.entitysubtypeid=ET.LookupID
LEFT JOIN LeadDetails LD ON P.LeadID=LD.LeadID
LEFT JOIN #JobStock JS ON P.JobID=JS.ProjectID
Where P.DateCreated >= @StartDate AND P.DateCreated <= @EndDate 
AND (@Technician IS NULL OR P.JobID in (select AA.ProjectID from JobTechnician AA
			Left Join Staff S
			ON AA.StaffID = S.StaffID
			Left Join Users U
			ON S.StaffID = U.StaffID
			where AA.StaffID=@Technician and AA.IsTechnician='true'))
AND (@Statuses IS NULL OR CharIndex(','+convert(varchar,P.JobStatusID)+',',','+@Statuses+',')>0)
AND (@EntityID IS NULL OR P.EntityID=@EntityID)
AND (@JobTypeID IS NULL OR P.JobTypeID=@JobTypeID)
order by P.JobID 
END
GO