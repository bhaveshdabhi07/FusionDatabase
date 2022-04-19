SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Activity_Calendar] 
(
@UserIDs nvarchar(max),
@StartDate datetime,
@EndDate datetime,
@EventType varchar(5000),
@Types nvarchar(max) = null,
@CompanyName varchar(5000) = null
)
AS
/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2019/05/13
Last modified by  :     Bhavesh Dabhi
Last modified     :     2020/08/28
Note			  :	    Added new status for confirmed appointment

***************************************************************************/

Declare @UDTAble Table
(
	[id] [int] NULL,
	[title] [varchar](max) NULL,
	[allDay] [bit] NULL,
	[StartDate] [datetime] NULL,
	[EnDate] [datetime] NULL,
	[UserName] [varchar](max) NULL,
	[Company] [varchar](max) NULL,
	[ContactList] [varchar](max) NULL,
	[EventType] [varchar](max) NULL,
	[isCompleted] [bit] NULL,
	[isCancelled] [bit] NULL,
	[backgroundColor] [varchar](max) NULL,
	[textColor] [varchar](max) NULL,
	[AddedBy] [varchar](max) NULL,
	[AddedByPicture] [varchar](max) NULL,
	[CreatedDate] [datetime] NULL,
	[Status] [varchar](max) NULL,
	[Description] [varchar](max) NULL,
	[Subject] [varchar](max) NULL
)

IF (@EventType = 'All' OR @EventType = 'Appointment' OR @EventType = 'HideCompletedAll' OR @EventType = 'HideCompletedAppointment' 
OR @EventType = 'HideCompletedCallLog' OR @EventType = 'HideCompletedAction' OR @EventType = 'HideCompletedLeave')
BEGIN 

	DECLARE @baccolor varchar(max)
	DECLARE @textcolor varchar(max)
	set @baccolor = ISNULL((select Value from Configs where Name = 'CALENDER_APPT_COLOR'),'#66ccff')
	set @textcolor = ISNULL((select Value from Configs where Name = 'CALENDER_APPT_TXTCOLOR'),'#66ccff')

	insert into @UDTAble 
	SELECT
		 A.AppointmentID AS id, 
		  A.Subject as title, 
		  ISNULL(A.IsAllDayAppt,0) as allDay,
           A.ActualStartDate as StartDate,
		   A.ActualEndDate as EnDate,
		   (U.FirstName +' '+U.Surname) as UserName,
		   e.Company as Company,
            STUFF((SELECT DISTINCT ',' + enc.FirstName + ' ' + enc.Surname
                        FROM AppointmentContacts md
                        left join EntityContact enc on enc.EntityContactID = md.EntityContactID
                        WHERE md.apptID = A.AppointmentID
                        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '') as ContactList,
            'Appointment' as EventType,
			ISNULL(A.Held,0) as isCompleted,
			ISNULL(A.Cancelled,0) as isCancelled,
			@baccolor as backgroundColor,
			@textcolor as textColor,
			(au.FirstName +' '+au.Surname) as AddedBy,
			s.StaffPicture as AddedByPicture,
			A.CreatedDate as DateCreated,
			 (CASE WHEN A.Cancelled = 1 THEN 'CANCELLED'
                  WHEN A.NotHeld = 1 THEN 'NOTHELD'
				  WHEN A.isConfirmed = 1 THEN 'CONFIRMED'
                  WHEN [EndDate] < getdate() THEN 'COMPLETED'
                  ELSE 'OPEN' END) AS [Status], 
				  A.Notes,
				  A.Subject
      FROM Appointment AS A
      LEFT JOIN Users U ON A.ForUserID = U.UserID
	  LEFT JOIN Entity e on A.EntityID = e.EntityID
	  --CROSS APPLY dbo.Split(',',A.InvitedUserIds) AS f
	  --LEFT JOIN dbo.Users AS IU on f.s = IU.UserID
	  LEFT JOIN Users au ON A.CreateUserID = au.UserID
	  LEFT JOIN Staff s ON au.StaffID = s.StaffID
      WHERE  CAST(A.ActualStartDate as date) >= CAST(@StartDate as date) AND CAST(A.ActualEndDate as date) <= CAST(@EndDate as date) AND
	  ISNULL(A.Held,0) = (CASE @EventType WHEN 'HideCompletedAppointment' THEN 0 WHEN 'HideCompletedAll' THEN 0 ELSE ISNULL(A.Held,0) END)
	  AND
	  (@UserIDs Is NULL OR 
	  CHARINDEX(','+CONVERT(varchar,ISnull(A.ForUserID ,0))+',',','+@UserIDs+',')>0 
	  --OR CHARINDEX(','+CONVERT(varchar,ISnull(f.s ,0))+',',','+@UserIDs+',')>0
	  )
	  AND (@Types IS NULL OR CHARINDEX(','+'Appointment'+',',','+@Types+',')>0)
	   AND (@CompanyName IS NULL OR e.Company LIKE '%'+@CompanyName+'%')
END


IF (@EventType = 'All' OR @EventType = 'CallLog' OR @EventType = 'HideCompletedAll' OR @EventType = 'HideCompletedAppointment' 
OR @EventType = 'HideCompletedCallLog' OR @EventType = 'HideCompletedAction' OR @EventType = 'HideCompletedLeave')
BEGIN
	DECLARE @baccolorc varchar(max)
	DECLARE @textcolorc varchar(max)
	set @baccolorc = ISNULL((select Value from Configs where Name = 'CALENDER_CALL_COLOR'),'#66ccff')
	set @textcolorc = ISNULL((select Value from Configs where Name = 'CALENDER_CALL_TXTCOLOR'),'#66ccff')

	insert into @UDTAble 
	SELECT
		 C.CallLogID AS id, 
		  ISNULL(C.CallSubject,'~') as title, 
		  0 as allDay,
           c.ReminderDate as StartDate,
		   (CASE when c.Date = c.Enddate THEN DATEADD(minute,30,c.ReminderDate) ELSE c.Enddate END) as EnDate,
		   (U.FirstName +' '+U.Surname) as UserName,
		   e.Company as Company,
            (ec.FirstName +' '+ec.Surname) as ContactList ,
            'CallLog' as EventType,
			ISNULL(C.isComplete,0) as isCompleted,
			0 as isCancelled,
			@baccolorc as backgroundColor,
			@textcolorc as textColor,
			 (cc.FirstName +' '+cc.Surname) as AddedBy,
			 s.StaffPicture as AddedByPicture,
			 C.CallDate,
			 (CASE WHEN C.isComplete = 1 THEN 'COMPLETED' ELSE 'OPEN' END) as [Status],
			 C.CallDescription,
			 C.CallSubject 
      FROM CallLog AS C
      LEFT JOIN Users U ON C.UserID = U.UserID
	  LEFT JOIN Users cc ON C.CallCreatorID = cc.UserID
	  LEFT JOIN EntityContact ec on C.EntityContactID = ec.EntityContactID
	  LEFT JOIN Entity e on ec.EntityID = e.EntityID
	   LEFT JOIN Staff s ON cc.StaffID = s.StaffID
      WHERE CAST(C.ReminderDate as date) >= CAST(@StartDate as date) AND CAST(C.ReminderDate as date) <= CAST(@EndDate as date) AND

	  ISNULL(C.isComplete,0) = (CASE @EventType WHEN 'HideCompletedCallLog' THEN 0 WHEN 'HideCompletedAll' THEN 0 ELSE ISNULL(C.isComplete,0) END)
	  AND
	  (@UserIDs Is NULL OR 
	  CHARINDEX(','+CONVERT(varchar,ISnull(C.UserID ,0))+',',','+@UserIDs+',')>0) 
	  AND (@Types IS NULL OR CHARINDEX(','+'CallLog'+',',','+@Types+',')>0)
	   AND (@CompanyName IS NULL OR e.Company LIKE '%'+@CompanyName+'%')
END

IF (@EventType = 'All' OR @EventType = 'Action' OR @EventType = 'HideCompletedAll' OR @EventType = 'HideCompletedAppointment' 
OR @EventType = 'HideCompletedCallLog' OR @EventType = 'HideCompletedAction' OR @EventType = 'HideCompletedLeave')
BEGIN
	DECLARE @baccolora varchar(max)
	DECLARE @textcolora varchar(max)
	set @baccolora = ISNULL((select Value from Configs where Name = 'CALENDER_ACTION_COLOR'),'#66ccff')
	set @textcolora = ISNULL((select Value from Configs where Name = 'CALENDER_ACTION_TXTCOLOR'),'#66ccff')

	insert into @UDTAble 
	SELECT
		 A.ActivityID AS id, 
		  A.Comments as title, 
		  0 as allDay,
           A.DateAction as StartDate,
		   A.DateNextAction as EnDate,
		    STUFF((SELECT DISTINCT ', ' + u.FirstName + ' ' + u.Surname
                        FROM ActivityAssignee aa
                        left join Users u on aa.AssigneeID = u.UserID
                        WHERE aa.ActivityID = A.ActivityID
                        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '') as UserName,
		   e.Company as Company,
            (ec.FirstName +' '+ec.Surname) as ContactList ,
            'Action' as EventType,
			ISNULL(A.isComplete,0) as isCompleted,
			0 as isCancelled,
			@baccolora as backgroundColor,
			@textcolora as textColor,
			(U.FirstName +' '+U.Surname) as AddedBy,
			s.StaffPicture as AddedByPicture,
			A.DateAdded,
			LO.Value as [Status],
			'' as Subject,
			A.Comments
      FROM Activity AS A
	  LEFT JOIN Users U ON A.AddedByID = U.UserID
	  LEFT JOIN EntityContact ec on A.EntityContactID = ec.EntityContactID
	  LEFT JOIN Entity e on A.EntityID = e.EntityID
	   LEFT JOIN Staff s ON U.StaffID = s.StaffID
	  LEFT JOIN Lookup AS LO 
            ON A.ActivityOutcomeID = LO.LookupID 
      WHERE  CAST(A.DateAction as date) >= CAST(@StartDate as date) AND CAST(A.DateAction as date) <= CAST(@EndDate as date) AND
	  ISNULL(A.isComplete,0) = (CASE @EventType WHEN 'HideCompletedAction' THEN 0 WHEN 'HideCompletedAll' THEN 0 ELSE ISNULL(A.isComplete,0) END) AND
	  (@UserIDs Is NULL OR 
	  A.ActivityID IN (select ActivityID from ActivityAssignee where 
	  CHARINDEX(','+CONVERT(varchar,ISnull(AssigneeID ,0))+',',','+@UserIDs+',')>0)) 
	   AND (@Types IS NULL OR CHARINDEX(','+'Action'+',',','+@Types+',')>0)
	   AND (@CompanyName IS NULL OR e.Company LIKE '%'+@CompanyName+'%')
END

select * FROM  @UDTAble

GO