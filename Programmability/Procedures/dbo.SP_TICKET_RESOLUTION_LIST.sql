SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_TICKET_RESOLUTION_LIST](
	@Start AS INT,  
	@Length AS INT,  
	@SortBy AS int ,  
	@SortOrder AS Nvarchar(4),
	@CompletedFromDate AS Datetime,
	@CompletedToDate AS Datetime,
	@ResolutionTypeList AS nvarchar(1000),
	@ResolutionMethodList AS nvarchar(1000),
	@TicketIDList AS nvarchar(1000)
)
AS
BEGIN
--Created by : MUBIN SAIYED
--Created date : 2024/09/26
--Modified by : Hemendra
--Last modified : 28-10-2025
--Comments    : Added New columns
select 
tk.ticketID,
et.Company,
tk.DateCaptured,
tk.DateCompleted,
rt.Value ResolutionType,
rm.Value ResolutionMethod,
tk.tResults as 'TicketDescription',CONCAT(ISNULL(s.Firstname, ''), ' ', ISNULL(s.Surname, '')) as CreateBy,
CONCAT(ISNULL(U.Firstname, ''), ' ', ISNULL(U.Surname, '')) as CompletedBy,
 tk.tSubj as Subject,
 TT.value as TicketType,
 TS.value as TicketSubType,
 TSS.value as TicketSubSubType,
 PR.ProjectName as  Project,
 P.value as Priority
into #TicketResolution
from Tickets tk
left join Entity et on tk.EntityID=et.EntityID
left join lookup rt on tk.ResolutionType=rt.LookupID and rt.Class='ResolutionType'
left join lookup rm on tk.ResolutionMethodID=rm.LookupID and rm.Class='ResolutionMethod'
left join Lookup TT on TT.LookupID = tk.TicketType
left join Lookup TS on TS.LookupID = tk.TicketSubTypeID
left join Lookup TSS on TSS.LookupID = tk.TicketSubSubTypeID
left join Lookup P on P.LookupID = tk.PriorityID
left join staff s on s.StaffID = tk.LogByID
Left Join Projects PR on PR.ProjectID =  tk.projectID
left join (select TicketID, userID from ticketStatus_log where CurrentStatus='Complete' and ID = (select MAX(ID) from ticketStatus_log t2 where t2.TicketID = ticketStatus_log.TicketID and t2.CurrentStatus='Complete')) tl on tl.TicketID = tk.ticketID
Left join Users U on U.UserID = tl.userID
where (ISNULL(@CompletedFromDate,'') = '' OR (CAST(tk.DateCompleted as Date) >= CAST(@CompletedFromDate as Date)))
and (ISNULL(@CompletedToDate,'') = '' OR (CAST(tk.DateCompleted as Date) <= CAST(@CompletedToDate as Date)))
and (ISNULL(@ResolutionTypeList,'') = '' OR CharIndex(',' + convert(varchar,tk.ResolutionType ) +',' ,  ',' + @ResolutionTypeList + ',') > 0)
and (ISNULL(@ResolutionMethodList,'') = '' OR CharIndex(',' + convert(varchar,tk.ResolutionMethodID ) +',' ,  ',' + @ResolutionMethodList + ',') > 0)
and (ISNULL(@TicketIDList,'') = '' OR CharIndex(',' + convert(varchar,tk.ticketID ) +',' ,  ',' + @TicketIDList + ',') > 0)  

Declare @Count int=(select COUNT(tr.ticketID) from #TicketResolution tr)

select @Count AS 'RowCount',tk.* from #TicketResolution tk
order by
	CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN tk.ticketID END ASC,
	CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN tk.ticketID END DESC,
	CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
            THEN tk.Company END ASC,
    CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
            THEN tk.Company END DESC,
	CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
            THEN tk.DateCaptured END ASC,
    CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
            THEN tk.DateCaptured END DESC,
	CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'
            THEN tk.DateCompleted END ASC,
    CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'
            THEN tk.DateCompleted END DESC,
	CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
            THEN tk.ResolutionType END ASC,
    CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
            THEN tk.ResolutionType END DESC,
	CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'
            THEN tk.ResolutionMethod END ASC,
    CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'
            THEN tk.ResolutionMethod END DESC,
	CASE WHEN @SortBy = 9 AND @SortOrder = 'ASC'
            THEN tk.TicketDescription END ASC,
    CASE WHEN @SortBy = 9 AND @SortOrder = 'DESC'
            THEN tk.TicketDescription END DESC,
	CASE WHEN @SortBy = 0 
            THEN tk.ticketID END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

END
GO