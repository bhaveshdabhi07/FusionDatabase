SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_SCHEDULE_JOB_BY_ID](
@RoleID AS INT,
@UserID AS INT,
@IsAdmin as bit,
@JobID as INT)

AS

/***************************************************************************
Created by        :     MUBIN SAIYED
Created date      :     2019/12/18
***************************************************************************/


Declare @RowCount int
Declare @JobIDs Table
(
  JobID int
)

Declare @EntityIDs Table
(
  EntityID int
)

Declare @DivEntityIDs Table
(
  EntityID int
)

if(@IsAdmin != 1)
Begin
       Insert into @DivEntityIDs
       select ed.EntityID from UserDivisions ud join EntityDivision ed on ud.DivisionID = ed.DivisionID
	   where ud.UserID = @UserID
End

Declare @StatusViewColumn Table
(
StatusID int,
Color nvarchar(max),
Position int
)

insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where UserID=@UserID and ClassType='ProjectState' and isListStatus=1 and isHidden !=1

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='ProjectState' and isListStatus=1 and isHidden !=1
END

DECLARE @CancelID int
set @CancelID = (select LookupID from Lookup where Class = 'ProjectState' AND Value = 'Cancelled')

SELECT
       JobID,
       V.ProjectName as JobName,
	   V.DateStart as StartDate,
       V.DateEnd as EndDate,
	   V.JobType as JobTypeName,
	   V.JobSubType as JobSubTypeName,
	   V.EntityContacts as CompanyContact,
	   V.JobNo as ProjectNum,
       V.Company,
       V.Description,
       V.Address as Location,
	   V.JobCode,
       V.JobStatus,
	   V.EntityID,
	   ISNULL(svc.Color,'#ccc') as StatusColor,
	   V.ClientPO,
	   (CASE WHEN V.JobAddress is not null AND RTRIM(LTRIM(V.JobAddress)) != '' THEN V.JobAddress ELSE V.Address END) as Address,
       V.DueDate as CustomerDueDate,
      (CASE WHEN @JobID is not null AND V.JobID = @JobID THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsDefault
from V_JOB_LIST V
Left join @StatusViewColumn svc on V.JobStatusID = svc.StatusID
where
 V.JobID= @JobID
GO