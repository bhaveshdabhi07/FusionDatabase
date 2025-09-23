SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_NOTES]
(@Start AS BIGINT,
@Length AS BIGINT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@ID int,
@Type varchar(100),
@IsPopupNotes BIT = 0
)
AS
BEGIN
--Created by : BHAVESH DABHI
--Created date : 2024/02/29	
--Modified by : Bhavesh Dabhi	
--Last modified : 2025/04/10
--Comments    : Added condition to get notes for projects.

if @Length = -1 Set @Length = 9223372036854775807 

 IF OBJECT_ID(N'tempdb..#NoteList', 'U') IS NOT NULL BEGIN DROP TABLE #NoteList END
CREATE TABLE #NoteList
(
	ID int Identity(1,1),
	NoteID int,
	ProjectID int,
	ClientID int,
	ContactID int,
	DivID int,
	DateAdded datetime,
	CreatedBy varchar(500),
	Subject varchar(500),
	Description varchar(8000),
	ModifiedBy varchar(500),
	NoteType varchar(500),
	NoteTypeID int,
	CreatedByImagePath varchar(500),
	ModifiedByImagePath varchar(500),
	FilePath varchar(500)
)

INSERT INTO #NoteList
SElect DISTINCT
n.NoteID,
n.ProjectID,
n.EntityID as ClientID,
n.EntityContactID as ContactID,
n.DivID,
n.Date as DateAdded,
cu.FirstName + ' ' + cu.Surname as CreatedBy,
n.Subject,
n.Description,
mu.FirstName + ' ' + mu.Surname as ModifiedBy,
nt.Value as NoteType,
n.NoteTypeID,
cs.StaffPicture as CreatedByImagePath,
ms.StaffPicture as ModifiedByImagePath,
nd.FilePath
From Notes n
left join Users cu on n.createbyid = cu.UserID
LEFT join Staff cs on cu.StaffID = cs.StaffID
left join Users mu on n.ModifiedByID = mu.UserID
LEFT join Staff ms on mu.StaffID = ms.StaffID
left join lookup nt on n.NoteTypeID = nt.LookupID
left join NoteDocument nd on n.NoteID = nd.NoteID
left join (select OriginDoc,OriginDocID,NewDocID from TimelineLink where NewDoc = 'Note') tl on n.NoteID = tl.NewDocID 
where 
(@Type = 'Lead' AND n.LeadID = @ID) OR
(@Type = 'Deal' AND (n.DealID = @ID OR n.LeadID = @ID)) OR
(@Type = 'Opportunity' AND n.OpportunityID = @ID) OR
(@Type = 'Quote' AND n.QuoteID = @ID) OR
(@Type = 'Action' AND n.ActivityID = @ID) OR
(@Type = 'Invoice' AND n.InvoiceID = @ID) OR
(@Type = 'Ticket' AND n.TicketID = @ID) OR
((@Type = 'Job' OR @Type = 'Project') AND n.ProjectID = @ID) OR
(@Type = 'Onboard' AND n.StaffDetailID = @ID) OR
(@Type = 'Member' AND n.MemberID = @ID) OR
(@Type = 'Liability' AND n.LiabilityID = @ID) OR
(@Type = 'StaffBooking' AND tl.OriginDoc='StaffBooking' AND tl.OriginDocID = @ID) OR
(@Type = 'Entity' AND ISNULL(@IsPopupNotes,0) = 1 AND n.EntityID = @ID AND ISNULL(n.isPopup,0) = 1) OR
(@Type = 'Creditor' AND n.CreditorDocID = @ID)

select * from #NoteList q
order by
CASE WHEN @SortColumn = 0 AND @SortDir is null
THEN DateAdded END DESC,
CASE WHEN @SortColumn = 0 AND @SortDir = 'asc'
THEN DateAdded END ASC,
  CASE WHEN @SortColumn = 0 AND @SortDir = 'desc'
THEN DateAdded END DESC,
CASE WHEN @SortColumn = 1 AND @SortDir = 'asc'
THEN CreatedBy END ASC,
  CASE WHEN @SortColumn = 1 AND @SortDir = 'desc'
THEN CreatedBy END DESC,
CASE WHEN @SortColumn = 2 AND @SortDir = 'asc'
THEN ModifiedBy END ASC,
  CASE WHEN @SortColumn = 2 AND @SortDir = 'desc'
THEN ModifiedBy END DESC,
CASE WHEN @SortColumn = 3 AND @SortDir = 'asc'
THEN NoteType END ASC,
  CASE WHEN @SortColumn = 3 AND @SortDir = 'desc'
THEN NoteType END DESC,
CASE WHEN @SortColumn = 4 AND @SortDir = 'asc'
THEN Subject END ASC,
  CASE WHEN @SortColumn = 4 AND @SortDir = 'desc'
THEN Subject END DESC,
CASE WHEN @SortColumn = 5 AND @SortDir = 'asc'
THEN Description END ASC,
  CASE WHEN @SortColumn = 5 AND @SortDir = 'desc'
THEN Description END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

select COUNT(*) from #NoteList

END
GO