SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_GetActivityCountWidgetData] (
@UserID NVARCHAR(MAX),
@Type varchar(5000),
@StartDate datetime,
@EndDate datetime,
@DivisionID NVARCHAR(MAX),
@BusinessUnit NVARCHAR(MAX),
@Status NVARCHAR(MAX)
)

-------------------------------------------------------
--Created By: Bhavesh Dabhi
--Created Date: 29/04/2020
--Modified By: Bhavesh Dabhi
--Modified Date: 30/04/2020
--Comment:  Added new list for quote and jobs

AS
BEGIN
IF(@Type = 'CALLS')
BEGIN
	SELECT
	A.CallLogID,
	E.Company as CompanyName,
	EC.FirstName + ' ' + EC.Surname as ContactName,
	L.[Value] as CallTypeName,
	A.[CallSubject] as CallSubject,
	A.ReminderDate as ReminderDate,
	(select StatusColor from StatusViewColumn where ClassType = 'calllog call type' AND isListStatus = 1 AND StatusID = A.CallTypeID AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [StatusColor],
	ISNULL(A.isComplete,0) as IsCompleted,
	CASE WHEN ISNULL(A.isComplete,0) = 0 AND CAST(A.ReminderDate as Date) < CAST(GETDATE() AS date) THEN CAST(1 as bit) ELSE CAST(0 as bit) END as IsOverdue
	FROM CallLog A
	Left Join EntityContact EC
	ON A.EntityContactID = EC.EntityContactID
	Left Join Entity E
	ON EC.EntityID = E.EntityID
	Left Join Lookup L
	ON A.CallTypeID = L.LookupID AND L.Class = 'calllog call type'
	left join Users u on A.UserID = u.UserID
	left join Staff s ON s.StaffID = u.StaffID
	where CAST(A.CallDate as Date) between CAST(@StartDate as Date) and CAST(@EndDate as Date)
	AND (CharIndex(',' + convert(varchar, U.UserID) +',' ,  ',' + @UserID + ',') > 0 OR @UserID is null)
	AND (CharIndex(',' + convert(varchar, s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0 OR @BusinessUnit is null)
	AND (CharIndex(',' + convert(varchar, s.Departmentid) +',' ,  ',' + @DivisionId + ',') > 0 OR @DivisionId is null)
END
ELSE IF(@Type = 'MEETINGS')
BEGIN
	SELECT 
	A.AppointmentID,
	A.EntityID,
	E.Company as CompanyName,
	EC.FirstName + ' ' + EC.Surname as ContactName,
	A.[Date] as DateCreated,
	A.[Subject] as [Subject],
	A.[Location] as [Location],
	(CASE WHEN A.Held = 1 THEN 'Meeting Held (Complete)' WHEN A.NotHeld = 1 THEN 'Meeting Not Held' WHEN A.Cancelled = 1 THEN 'Meeting Cancelled' WHEN A.newSale = 1 THEN  'New Appointment' ELSE 'Open' END) as Status,
	(select StatusColor from StatusViewColumn where ClassType = 'AppointmentMeetingType' AND isListStatus = 1 AND StatusID = 
	(CASE WHEN A.Held = 1 THEN 2 WHEN A.NotHeld = 1 THEN 3 WHEN A.Cancelled = 1 THEN 4 WHEN A.newSale = 1 THEN 5 ELSE 1 END)
	 AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [StatusColor],
	 CASE WHEN ISNULL(A.Held,0) = 1 THEN CAST(1 as bit) ELSE CAST(0 as bit) END as IsCompleted,
	 CASE WHEN isnull(Dismissed,0) = 0 AND Isnull(Held,0) = 0 AND isnull(NotHeld,0) = 0 AND CAST(A.Date as Date) < CAST(GETDATE() AS date) THEN CAST(1 as bit) ELSE CAST(0 as bit) END as IsOverdue
	FROM Appointment A
	Left Join Entity E
	ON A.EntityID = E.EntityID
	Left Join EntityContact EC
	ON A.EntityContactID = EC.EntityContactID
	left join Users u on A.ForUserID = u.UserID
	left join Staff s ON s.StaffID = u.StaffID
	where CAST(A.Date as Date) between CAST(@StartDate as Date) and CAST(@EndDate as Date)
	AND (CharIndex(',' + convert(varchar, U.UserID) +',' ,  ',' + @UserID + ',') > 0 OR @UserID is null)
	AND (CharIndex(',' + convert(varchar, s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0 OR @BusinessUnit is null)
	AND (CharIndex(',' + convert(varchar, s.Departmentid) +',' ,  ',' + @DivisionId + ',') > 0 OR @DivisionId is null)
END
ELSE IF(@Type = 'ACTIONS')
BEGIN
	SELECT DISTINCT
	A.ActivityID,
	E.Company AS [CompanyName],
	EC.FirstName + ' ' + EC.Surname AS [ContactName],
	LG.Value AS [ActionGroup],
	(select TOP 1 StatusColor from StatusViewColumn where ClassType = 'actiongroup' AND isListStatus = 1 AND StatusID = A.ActionSectionID AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [ActGroupColor],
	LT.Value AS [ActionType],
	(select TOP 1 Color from ActionStatusMapping where ClassType = 'activity type' AND StatusID = A.ActivityTypeID AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [ActTypeColor],
	LS.Value AS [ActionStatus],
	(select TOP 1 Color from ActionStatusMapping where ClassType = 'actoutcome' AND  StatusID = A.ActivityOutcomeID AND ActionGroupID = A.ActionSectionID AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [ActStatusColor],
	ISNULL(A.isComplete,0) as IsCompleted,
	CASE WHEN isnull(L.TimeToExpiry,0) <> 0 AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,AOL.[Date])  < dateAdd(hour,-1, getdate()) THEN CAST(1 as bit) ELSE CAST(0 as bit) END as IsOverdue
	FROM Activity A
	Left Join Entity E
	ON A.EntityID = E.EntityID
	Left Join EntityContact EC
	ON A.EntityContactID = EC.EntityContactID
	Left Join Lookup LG
	ON A.ActionSectionID = LG.LookupID AND LG.Class = 'actiongroup'
	Left Join Lookup LT
	ON A.ActivityTypeID = LT.LookupID AND LT.Class = 'activity type'
	Left Join Lookup LS
	ON A.ActivityOutcomeID = LS.LookupID AND LS.Class = 'ActOutcome'
	LEFT JOIN (SELECT ActivityID,  max(ActivityOutcomeLogID) as [ActivityOutcomeLogID]  FROM ActivityOutcomeLog GROUP BY ActivityID) AOLM
	ON A.ActivityID = AOLM.ActivityID
	LEFT JOIN (SELECT ActivityOutcomeLogID, NewOutcomeID as [StatusID], [DateChanged] as [Date] FROM ActivityOutcomeLog) AOL
	ON AOLM.ActivityOutcomeLogID= AOL.ActivityOutcomeLogID
	LEFT JOIN (SELECT * FROM Lookup where Class = 'ActOutcome') L
	ON AOL.StatusID = L.LookupID
	LEFT JOIN (SELECT * FROM  ActivityAssignee) AA
	ON A.ActivityID = AA.ActivityID
	LEFT JOIN Users u on AA.AssigneeID = u.UserID
	left join (select UserID,StaffID from Users) uu
	ON A.AddedByID = uu.UserID
	left join Staff s ON s.StaffID = uu.StaffID
	where CAST(A.DateAdded as Date) between CAST(@StartDate as Date) and CAST(@EndDate as Date)
	AND (CharIndex(',' + convert(varchar, uu.UserID) +',' ,  ',' + @UserID + ',') > 0 OR @UserID is null)
	AND (CharIndex(',' + convert(varchar, s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0 OR @BusinessUnit is null)
	AND (CharIndex(',' + convert(varchar, s.Departmentid) +',' ,  ',' + @DivisionId + ',') > 0 OR @DivisionId is null)
END
ELSE IF(@Type = 'NEW LEADS')
BEGIN

	declare @NewLeadStatus int
	set @NewLeadStatus = (select TOP 1 LookupID from Lookup where Class = 'leadstatus' AND Value LIKE '%new%')

	SELECT DISTINCT
	LD.LeadID,
	E.Company AS [CompanyName],
	EC.FirstName + ' ' + EC.Surname AS [ContactName],
	LD.LeadName AS [LeadName],
	L.Value AS [LeadStatus],
	(select StatusColor from StatusViewColumn where ClassType = 'leadstatus' AND isListStatus = 1 AND StatusID = LD.StatusID AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [StatusColor],
	CASE WHEN isnull(L.TimeToExpiry,0) <> 0 AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,LS.[Date])  < dateAdd(hour,-1, getdate()) THEN CAST(1 as bit) ELSE CAST(0 as bit) END as IsOverdue
	From LeadDetails LD
	Left Join Entity E
	ON LD.EntityID = E.EntityID
	Left Join EntityContact EC
	ON LD.EntityContactID = EC.EntityContactID
	Left Join Lookup L
	ON LD.StatusID = L.LookupID
	Left Join LeadStatusLog LS
	ON LD.LeadID = LS.LeadID
	left join Users u on LD.SalesConsID = u.StaffID
	left join Staff s ON s.StaffID = u.StaffID
	WHERE ISNULL(LD.IsDeal,0)=0
	AND ((@Status IS NULL AND LD.StatusID = @NewLeadStatus) OR (@Status IS NOT NULL AND CharIndex(',' + convert(varchar, LD.StatusID) +',' ,  ',' + @Status + ',') > 0))
	AND CAST(LD.DateCreated as Date) between CAST(@StartDate as Date) and CAST(@EndDate as Date)
	AND (CharIndex(',' + convert(varchar, U.UserID) +',' ,  ',' + @UserID + ',') > 0 OR @UserID is null)
	AND (CharIndex(',' + convert(varchar, s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0 OR @BusinessUnit is null)
	AND (CharIndex(',' + convert(varchar, s.Departmentid) +',' ,  ',' + @DivisionId + ',') > 0 OR @DivisionId is null)
END
ELSE IF(@Type = 'NEW DEALS')
BEGIN

	declare @NewDealStatus int
	set @NewDealStatus = (select TOP 1 LookupID from Lookup where Class = 'dealstatus' AND Value LIKE '%new%')

	SELECT DISTINCT
	LD.LeadID,
	E.Company AS [CompanyName],
	EC.FirstName + ' ' + EC.Surname AS [ContactName],
	LD.LeadName AS [LeadName],
	L.Value AS [LeadStatus],
	(select StatusColor from StatusViewColumn where ClassType = 'dealstatus' AND isListStatus = 1 AND StatusID = LD.StatusID AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [StatusColor],
	CASE WHEN isnull(L.TimeToExpiry,0) <> 0 AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,LS.[Date])  < dateAdd(hour,-1, getdate()) THEN CAST(1 as bit) ELSE CAST(0 as bit) END as IsOverdue
	From LeadDetails LD
	Left Join Entity E
	ON LD.EntityID = E.EntityID
	Left Join EntityContact EC
	ON LD.EntityContactID = EC.EntityContactID
	Left Join Lookup L
	ON LD.StatusID = L.LookupID AND L.Class = 'DealStatus'
	Left Join LeadStatusLog LS
	ON LD.LeadID = LS.LeadID
	left join Users u on LD.SalesConsID = u.StaffID 
	left join Staff s ON s.StaffID = u.StaffID
	WHERE LD.isDeal = 1
	AND ((@Status IS NULL AND LD.StatusID = @NewDealStatus) OR (@Status IS NOT NULL AND LD.StatusID = @Status))
	AND CAST(LD.DateCreated as Date) between CAST(@StartDate as Date) and CAST(@EndDate as Date)
	AND (CharIndex(',' + convert(varchar, U.UserID) +',' ,  ',' + @UserID + ',') > 0 OR @UserID is null)
	AND (CharIndex(',' + convert(varchar, s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0 OR @BusinessUnit is null)
	AND (CharIndex(',' + convert(varchar, s.Departmentid) +',' ,  ',' + @DivisionId + ',') > 0 OR @DivisionId is null)
END
ELSE IF(@Type = 'QUOTE')
BEGIN
	SELECT 
	CEM.DocID,
	E.Company AS [ClientName],
	EC.FirstName + ' ' + EC.Surname AS AttentionName,
	SUM(ISNULL(CED.[TotalEx],0)) AS TotalExclVat,
	CEM.EndDate AS ExpiryDate,
	U.FirstName + ' ' + U.Surname AS SalesRepName,
	CEM.Descr AS Descr,
	CASE WHEN isnull(L.TimeToExpiry,0) <> 0 AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,QS.DateChanged)  < dateAdd(hour,-1, getdate()) THEN CAST(1 as bit) ELSE CAST(0 as bit) END as IsOverdue
	FROM COST_ESTIMATE_MASTER CEM
	Left Join (Select DocID,Sum(priceEx * Qty) AS [TotalEx] From COST_ESTIMATE_DETAIL Group By DocID) CED
		On CEM.DocID = CED.DocID
	Left Join Entity E
		ON E.EntityID = CEM.EntityID
	Left Join EntityContact EC
		ON EC.EntityContactID = CEM.AttentionOf
	Left Join Users U
		ON U.UserID = CEM.SalesRepID
	Left Join Users UU
		ON U.UserID = CEM.CreatedBy
	Left Join Staff s
		ON UU.StaffID = S.StaffID
	Left Join (select * from Lookup where Class = 'quotestatus') L
		ON CEM.DocStatus = L.Value
	Left Join COST_ESTIMATE_STATUS_LOG QS
	ON CEM.DocID = QS.DocID
	WHERE CharIndex(',' + convert(varchar,CEM.CreatedBy) +',' ,  ',' + @UserID + ',') > 0
	AND (@Status IS NULL OR CharIndex(',' + convert(varchar,L.LookupID) +',' ,  ',' + @Status + ',') > 0)
	AND CAST(CEM.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
	AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,CEM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
	AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
	group by CEM.DocID,E.Company,EC.FirstName, EC.Surname,CEM.EndDate,U.FirstName , U.Surname,CEM.Descr,L.TimeToExpiry,L.ExpiryType,QS.DateChanged
END
ELSE IF(@Type = 'JOB')
BEGIN
	SELECT
	P.ProjectID as JobID,
	P.ProjectNum AS [JobNo],
	E.Company AS [ClientName],
	P.ProjectName AS [JobName],
	L.Value AS [JobStatus],
	P.CustomerDueDate AS [DueDate],
	P.DateStart AS [ScheduleDate],
	(select StatusColor from StatusViewColumn where ClassType = 'ProjectState' AND isListStatus = 1 AND StatusID = P.ProjectStateID AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [StatusColor],
	CASE WHEN P.CustomerDueDate IS NOT NULL AND P.DateStart IS NOT NULL AND CAST(P.DateStart as DATE) > CAST(P.CustomerDueDate as Date) THEN CAST(1 as bit) ELSE CAST(0 as bit) END as IsOverdue
	FROM Projects P 
	Left Join Entity E
	ON P.EntityID = E.EntityID
	Left Join Lookup L
	ON P.ProjectStateID = L.LookupID 
	Left Join Staff s
	ON P.ProjectManagerID = s.StaffID 
	Left Join Users u
	ON s.StaffID = u.StaffID 
	WHERE ISNULL(P.isJob,0) = 1
	AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
	AND (@Status IS NULL OR CharIndex(',' + convert(varchar,L.LookupID) +',' ,  ',' + @Status + ',') > 0)
	AND CAST(P.DateAdded AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
	AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,P.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
	AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,P.JobDepartmentID) +',' ,  ',' + @BusinessUnit + ',') > 0)
END
ELSE IF(@Type = 'New Tickets Today')
BEGIN
	SELECT
	T.ticketID as TicketID,
	CAST(T.ticketID as varchar(50)) AS [TicketNo],
	E.Company AS [ClientName],
	ts.Value as [TicketStatus],
	tt.Value AS [TicketType],
	ISNULL(tt.Colour,'#000000') AS [TicketTypeColor],
	s.Firstname + ' ' + s.Surname AS [AssignedTo],
	T.tSubj as Subject,
	ISNULL((select StatusColor from StatusViewColumn where ClassType = 'TicketStatus' AND isListStatus = 1 AND StatusID = T.tStatus AND (UserID = u.UserID OR RoleID = u.UserlevelID)),'#000000') as [TicketStatusColor]
	From Tickets T
	left join Entity e on T.EntityID = e.EntityID
	left join Users u on T.userID = u.UserID
	left join Staff s on u.StaffID = s.StaffID
	Left Join Lookup ts
	ON T.tStatus = ts.LookupID 
	Left Join Lookup tt
	ON T.TicketType = tt.LookupID 
	Where CAST(T.DateCaptured as date)	 = CAST(GetDATE() as date)
	AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
	AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,T.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
	AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
END
ELSE IF(@Type = 'Tickets Completed Today')
BEGIN
	SELECT
	T.ticketID as TicketID,
	CAST(T.ticketID as varchar(50)) AS [TicketNo],
	E.Company AS [ClientName],
	ts.Value as [TicketStatus],
	tt.Value AS [TicketType],
	ISNULL(tt.Colour,'#000000') AS [TicketTypeColor],
	s.Firstname + ' ' + s.Surname AS [AssignedTo],
	T.tSubj as Subject,
	ISNULL((select StatusColor from StatusViewColumn where ClassType = 'TicketStatus' AND isListStatus = 1 AND StatusID = T.tStatus AND (UserID = u.UserID OR RoleID = u.UserlevelID)),'#000000') as [TicketStatusColor]
	From Tickets T
	left join Entity e on T.EntityID = e.EntityID
	left join Users u on T.userID = u.UserID
	left join Staff s on u.StaffID = s.StaffID
	Left Join Lookup ts
	ON T.tStatus = ts.LookupID 
	Left Join Lookup tt
	ON T.TicketType = tt.LookupID 
	Where CAST(T.DateCompleted as date)	 = CAST(GetDATE() as date)
	AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
	AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,T.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
	AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
END
END
GO