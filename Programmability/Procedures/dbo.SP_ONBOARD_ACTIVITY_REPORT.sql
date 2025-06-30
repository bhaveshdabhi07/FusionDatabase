SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_ONBOARD_ACTIVITY_REPORT]
(
	@Start AS INT,
	@Length AS INT,
	@SortBy as INT ,
	@SortOrder as NVARCHAR(MAX),
	@ActivityTypeList as NVARCHAR(MAX),
	@CreatedByList as NVARCHAR(MAX),
	@FromDate as DATETIME,
	@ToDate as DATETIME,
	@RegisterList as NVARCHAR(MAX)
)
AS
Begin
/***************************************************************************    
Created by        :        
Created date      :        
Last modified by  :  Hemendra Vanpariya 
Last modified     :  2025/04/28    
Comments          :  Changed filter Condition for Fromdate and Todate
    
***************************************************************************/   

Declare @OnboardActivityReport table
(
	ActivityType varchar(max) null,
	StaffDetailID int null,
	DateCreated datetime null,
	Subject varchar(max) null,
	Description varchar(max) null,
	StaffImage varchar(max) null,
	CreatedBy varchar(max) null,
    CreatedById varchar(max) null
)



Insert into @OnboardActivityReport 
SELECT DISTINCT  
A_1.ActivityType,
A_1.StaffDetailID,
A_1.DateCreated  as DateCreated , 
A_1.Subject,
A_1.Description, 
IIF(A_1.ActivityType='Registration',A_1.StaffImage,U_1.StaffPicture) as StaffImage,
IIF(A_1.ActivityType='Registration',A_1.CreatedByName,U_1.Firstname+' '+U_1.Surname) CreatedBy,
A_1.CreatedBy UserId
FROM            
(
  SELECT    
    N.NoteID AS ID,
	N.StaffDetailID,
  N.createbyid CreatedBy, 
  'Note' AS ActivityType,
  N.Date as DateCreated,
  N.Subject AS Subject,
  N.Description,
  '' StaffImage,
  '' CreatedByName
  FROM  dbo.Notes AS N
  LEFT OUTER JOIN (SELECT        LookupID, Value AS Lookup
                                                         FROM            dbo.Lookup AS Lookup_1) AS L_1_1 ON L_1_1.LookupID = N.NoteTypeID
  LEFT JOIN dbo.LeadDetails AS lead on N.LeadId = lead.LeadID AND ISNULL(lead.isDeal,0) = 0
  LEFT JOIN dbo.LeadDetails AS deal on N.DealID = deal.LeadID OR (N.LeadID = deal.LeadID AND deal.isDeal = 1)
  LEFt JOIn dbo.Projects AS job on (N.ProjectID = job.ProjectID)
  WHERE N.StaffDetailID is not null

UNION ALL

select 
  e.EmailSentLogID AS ID,
  e.DocID StaffDetailID,
  e.SentByUserID AS CreatedBy,
  'Email' as ActivityType,
  e.DateSent as DateCreated,
  e.EmailSubject as Subject,
e.EmailTo as Description,
'' StaffImage,
  '' CreatedByName
from EmailSentLog e
WHERE e.ModuleName = 'Onboard'

UNION ALL

select 
s.SMSLogID AS ID,
s.DocID StaffDetailID,
s.SMSUserID AS CreatedBy,
'SMS' as ActivityType,
s.SMSTime as DateCreated,
s.SMSMsg as Subject,
S.SMSNumber as Description,
'' StaffImage,
  '' CreatedByName
from SMSLog s
join Users usr on usr.UserID= s.SMSUserID
WHERE s.Module = 'Onboard'

UNION ALL --ONBOARD STATUS LOG--

select
CONVERT(int, l.ID) AS ID,
l.StaffDetailID,
u.UserID as CreatedBy, 
'Status' ActivityType,
l.Date as DateCreated,
'' AS Subject, 
isnull(l.sStatus,'-') + ' => ' + l.CurrentStatus AS Description,
'' StaffImage,
  '' CreatedBy
from OnboardStatus_Log l
LEFt JOIn StaffDetails AS sd on (l.StaffDetailID = sd.StaffDetailsID)
Left Join Users u on l.UserID = u.UserID
left join Staff s on u.StaffID = s.StaffID

UNION ALL --REGISTRATION DATE LOG--

select
r.ID,
sd.StaffDetailsID StaffDetailID,
r.ID CratedBy,
'Registration' AS ActivityType,
r.CreatedDate as DateCreated,
'' AS Subject, 
'' AS Description,
sd.StaffPicture StaffImage,
r.Firstname+' '+r.Surname CreatedByName
from Register r
LEFt JOIn StaffDetails AS sd on (r.ID = sd.RegisterID)
) AS A_1
LEFT OUTER JOIN (SELECT  UserID, ISNULL(Users_1.FirstName, '') + ' ' + ISNULL(Users_1.Surname, '') AS Assignee,Users_1.Firstname, Users_1.Surname,Users_1.StaffID, Staffs_1.JobDepartment, Staffs_1.StaffPicture
                               FROM            dbo.Users  AS Users_1 JOIN dbo.Staff  AS Staffs_1 on  Users_1.StaffID = Staffs_1.StaffID) AS U_1 ON A_1.CreatedBy = U_1.UserID

Order by A_1.DateCreated Desc


Declare @Count int=0

select @Count=COUNT(ar.ActivityType) from @OnboardActivityReport ar
where (@FromDate is null or CAST(ar.DateCreated  as DATE) >= CAST(@FromDate as DATE)) and
(@ToDate is null or CAST(ar.DateCreated  as DATE) <= CAST(@ToDate as DATE)) and
(isnull(@CreatedByList,'') = '' or  (CharIndex(',' + convert(varchar,ar.CreatedById ) +',' ,  ',' + @CreatedByList + ',') > 0 and ar.ActivityType != 'Registration')) and
(isnull(@RegisterList,'') = '' or  (CharIndex(',' + convert(varchar,ar.CreatedById ) +',' ,  ',' + @RegisterList + ',') > 0 and ar.ActivityType = 'Registration')) and
(isnull(@ActivityTypeList,'') = '' or  CharIndex(',' + convert(varchar,AR.ActivityType ) +',' ,  ',' + @ActivityTypeList + ',') > 0)

select @Count as [RowCount],ar.* from @OnboardActivityReport ar
where (@FromDate is null or CAST(ar.DateCreated  as DATE) <= CAST(@FromDate as DATE)) and
(@ToDate is null or CAST(ar.DateCreated  as DATE) >= CAST(@ToDate as DATE)) and
(isnull(@CreatedByList,'') = '' or  (CharIndex(',' + convert(varchar,ar.CreatedById ) +',' ,  ',' + @CreatedByList + ',') > 0 and ar.ActivityType != 'Registration')) and
(isnull(@RegisterList,'') = '' or  (CharIndex(',' + convert(varchar,ar.CreatedById ) +',' ,  ',' + @RegisterList + ',') > 0 and ar.ActivityType = 'Registration')) and
(isnull(@ActivityTypeList,'') = '' or  CharIndex(',' + convert(varchar,AR.ActivityType ) +',' ,  ',' + @ActivityTypeList + ',') > 0)
order by
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN ar.CreatedBy END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN ar.CreatedBy END DESC,
			CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN ar.ActivityType END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN ar.ActivityType END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN ar.DateCreated END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN ar.DateCreated END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
            THEN ar.Subject END ASC,
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
            THEN ar.Subject END DESC,
	   CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
            THEN ar.Description END ASC,
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
            THEN ar.Description END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

Declare @StatusViewColumn Table
(
Status nvarchar(max),
Count int
)

Insert into @StatusViewColumn 
values
('Note',0),
('Email',0),
('SMS',0),
('Status',0),
('Registration',0)

select SL.Status,isnull(SLCOUNT.Count,0) Count from @StatusViewColumn SL
lEFT JOIN (
select ar.ActivityType,Count(ar.ActivityType) Count from @OnboardActivityReport ar
where (@FromDate is null or CAST(ar.DateCreated  as DATE) >= CAST(@FromDate as DATE)) and
(@ToDate is null or CAST(ar.DateCreated  as DATE) <= CAST(@ToDate as DATE)) and
(isnull(@CreatedByList,'') = '' or  (CharIndex(',' + convert(varchar,ar.CreatedById ) +',' ,  ',' + @CreatedByList + ',') > 0 and ar.ActivityType != 'Registration')) and
(isnull(@RegisterList,'') = '' or  (CharIndex(',' + convert(varchar,ar.CreatedById ) +',' ,  ',' + @RegisterList + ',') > 0 and ar.ActivityType = 'Registration')) and
(isnull(@ActivityTypeList,'') = '' or  CharIndex(',' + convert(varchar,AR.ActivityType ) +',' ,  ',' + @ActivityTypeList + ',') > 0)
Group by ar.ActivityType
) SLCOUNT
ON SL.Status=SLCOUNT.ActivityType
End
GO