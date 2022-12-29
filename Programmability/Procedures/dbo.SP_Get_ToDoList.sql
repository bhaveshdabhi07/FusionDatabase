SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Get_ToDoList]
(
	@UserID int,
	@StartDate datetime,
	@EndDate datetime,
	@AssigneeIDs nvarchar(max)
)

AS
DECLARE @UserLeveID int = (select UserlevelID from Users where UserID = @UserID)
Declare @EnableActionTaskToDoList bit=(select Cast(isnull(SettingValue,'FALSE') as bit) from SystemSetting where SettingName = 'ENABLE_ACTIONTASK_TO_DO')
Declare @EnableActionToDoList bit=(select Cast(isnull(SettingValue,'FALSE') as bit) from SystemSetting where SettingName = 'ENABLE_ACTION_TO_DO')
Declare @EnableJobToDoList bit=(select Cast(isnull(SettingValue,'FALSE') as bit) from SystemSetting where SettingName = 'ENABLE_JOBS_TO_DO')
Declare @EnableLeadToDoList bit=(select Cast(isnull(SettingValue,'FALSE') as bit) from SystemSetting where SettingName = 'ENABLE_LEADS_TO_DO')
Declare @EnableDealToDoList bit=(select Cast(isnull(SettingValue,'FALSE') as bit) from SystemSetting where SettingName = 'ENABLE_DEALS_TO_DO')
Declare @EnableQuoteToDoList bit=(select Cast(isnull(SettingValue,'FALSE') as bit) from SystemSetting where SettingName = 'ENABLE_QUOTE_TO_DO')
Declare @EnableTicketToDoList bit=(select Cast(isnull(SettingValue,'FALSE') as bit) from SystemSetting where SettingName = 'ENABLE_TICKETS_TO_DO')

Select
	T.ToDoID,
	T.RecordID,
	dd.StaffPicture,
	dd.Staff,
	IIF(T.SubModuleId is not null,ISNULL(USP.SubModuleName,''),ISNULL(UMP.DisplayLabel,UMP.Label)) as ModuleName,
	T.CreatedDate,
	T.IsComplete,
	T.CompletedDate,
	dd.Company,
	dd.Type,
	dd.DocNo,
	dd.DateC,
	dd.DueDate,
	dd.Status,
	dd.StatusID,
	dd.TypeColor,
	dd.StatusColor,
	dd.DocType,
	dd.Notes,
	dd.IsMultipleAssignees
From ToDoList T
join (
		Select
			(select  top 1 UserModuleId from UserModule where ModuleName='TicketReport') UserModuleId,
			null SubModuleId,
			'Ticket' as DocType,
			S.StaffPicture,
			concat(U.FirstName,' ',U.Surname) as [Staff],
			T.ticketID as RecordID,
			T.tSubj as [Subject],
			T.tStatus as StatusID,
			L.Value as [Status],
			CAST(T.ticketID as varchar(50)) as DocNo,
			e.Company,
			TT.Value as Type,
			ISNULL(TT.Colour,'#000000') as TypeColor,
			T.DateCaptured as DateC,
			T.ReminderDateTime as DueDate,
			'' Notes,
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = T.tStatus AND isListStatus = 1 and ClassType = 'TicketStatus'),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLeveID AND StatusID = T.tStatus AND isListStatus = 1and ClassType = 'TicketStatus'),'#000000')) as StatusColor,
			cast(0 as bit) IsMultipleAssignees
		From Tickets T
		Left Join Users U
			ON T.UserID = U.UserID
		Left Join Staff S
			ON U.StaffID = S.StaffID
		Left Join Lookup L
			ON T.tStatus = L.LookupID
		Left Join Lookup TT
			ON T.TicketType = TT.LookupID
		Left Join Entity e 
			ON T.EntityID = e.EntityID
		where @EnableTicketToDoList='true' and (@StartDate IS NULL OR CAST(T.DateCaptured as Date) >= CAST(@StartDate as date))
		AND (@EndDate IS NULL OR CAST(T.DateCaptured as Date) <= CAST(@EndDate as date))
		AND (@AssigneeIDs IS NULL OR CHARINDEX(','+ convert(varchar,T.userID) + ',' , ',' + @AssigneeIDs + ',',0) > 0)
		union
		Select
			(select  top 1 UserModuleId from UserModule where ModuleName='MiLeads') UserModuleId,
			null SubModuleId,
			'Lead' as DocType,
			S.StaffPicture,
			concat(U.FirstName,' ',U.Surname) as [Staff],
			T.LeadID as RecordID,
			'' as [Subject],
			T.StatusID as StatusID,
			L.Value as [Status],
			CAST(T.LeadID as varchar(50)) as DocNo,
			e.Company,
			T.LeadName as Type,
			'#000000' as TypeColor,
			T.DateCreated as DateC,
			'' as DueDate,
			T.Notes as Notes,
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = T.StatusID AND isListStatus = 1 and ClassType = 'LeadStatus'),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLeveID AND StatusID = T.StatusID AND isListStatus = 1and ClassType = 'LeadStatus'),'#000000')) as StatusColor,
		cast(0 as bit)  IsMultipleAssignees
		From LeadDetails T
		Left Join Staff S
			ON T.SalesConsID = S.StaffID
		Left Join Users U
			ON S.StaffID = U.StaffID
		Left Join Lookup L
			ON T.StatusID = L.LookupID
		Left Join Entity e 
			ON T.EntityID = e.EntityID
		where @EnableLeadToDoList='true' and isnull(T.isDeal,0)=0  and (@AssigneeIDs IS NULL OR CHARINDEX(','+ convert(varchar,U.UserID) + ',' , ',' + @AssigneeIDs + ',',0) > 0)
		AND (@StartDate IS NULL OR CAST(T.DateCreated as Date) >= CAST(@StartDate as date))
		AND (@EndDate IS NULL OR CAST(T.DateCreated as Date) <= CAST(@EndDate as date))
		union
		Select
		(select  top 1 UserModuleId from UserModule where ModuleName='MiDeals') UserModuleId,
			null SubModuleId,
			'Deal' as DocType,
			S.StaffPicture,
			concat(U.FirstName,' ',U.Surname) as [Staff],
			T.LeadID as RecordID,
			'' as [Subject],
			T.StatusID as StatusID,
			L.Value as [Status],
			CAST(T.LeadID as varchar(50)) as DocNo,
			e.Company,
			T.LeadName as Type,
			'#000000' as TypeColor,
			T.DateCreated as DateC,
			'' as DueDate,
			T.Notes as Notes,
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = T.StatusID AND isListStatus = 1 and ClassType = 'DealStatus'),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLeveID AND StatusID = T.StatusID AND isListStatus = 1and ClassType = 'DealStatus'),'#000000')) as StatusColor,
			cast(0 as bit)  IsMultipleAssignees
		From LeadDetails T
		Left Join Staff S
			ON T.SalesConsID = S.StaffID
		Left Join Users U
			ON S.StaffID = U.StaffID
		Left Join Lookup L
			ON T.StatusID = L.LookupID
		Left Join Entity e 
			ON T.EntityID = e.EntityID
		where @EnableDealToDoList='true' and isnull(T.isDeal,0)=1  and (@AssigneeIDs IS NULL OR CHARINDEX(','+ convert(varchar,U.UserID) + ',' , ',' + @AssigneeIDs + ',',0) > 0)
		AND (@StartDate IS NULL OR CAST(T.DateCreated as Date) >= CAST(@StartDate as date))
		AND (@EndDate IS NULL OR CAST(T.DateCreated as Date) <= CAST(@EndDate as date))
		union
		Select
			(select  top 1 UserModuleId from UserModule where ModuleName='Jobs') UserModuleId,
			null SubModuleId,
			'Job' as DocType,
			(select Top 1 StaffPicture from JobTechnician AA
			Left Join Staff S
			ON AA.StaffID = S.StaffID
			Left Join Users U
			ON S.StaffID = U.StaffID
			where ProjectID=T.JOBID
			ORDER BY U.FirstName,U.Surname) StaffPicture,
			STUFF((select ',' + concat(U.FirstName,' ',U.Surname) from JobTechnician AA
			Left Join Staff S
			ON AA.StaffID = S.StaffID
			Left Join Users U
			ON S.StaffID = U.StaffID
			where ProjectID=T.JOBID
			ORDER BY U.FirstName,U.Surname
			FOR XML PATH('')),1,1,'') AS [Staff],
			T.JobID as RecordID,
			'' as [Subject],
			T.JobStatusID as StatusID,
			T.JobStatus as [Status],
			CAST(T.JobID as varchar(50)) as DocNo,
			T.Company,
			T.JobType as Type,
			ISNULL(TT.Colour,'#000000') as TypeColor,
			T.DateCreated as DateC,
			T.DueDate as DueDate,
			'' Notes,
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = T.JobStatusID AND isListStatus = 1 and ClassType = 'ProjectState'),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLeveID AND StatusID = T.JobStatusID AND isListStatus = 1and ClassType = 'ProjectState'),'#000000')) as StatusColor,
			cast((select iif(count(AA.StaffID)>1,1,0) from JobTechnician AA
			Left Join Staff S
			ON AA.StaffID = S.StaffID
			Left Join Users U
			ON S.StaffID = U.StaffID
			where ProjectID=T.JOBID) as bit)  IsMultipleAssignees
		From V_JOB_LIST T
		Left Join Lookup TT
			ON T.JobTypeID = TT.LookupID
		where @EnableJobToDoList='true' and (@StartDate IS NULL OR CAST(T.DateCreated as Date) >= CAST(@StartDate as date))
		AND (@EndDate IS NULL OR CAST(T.DateCreated as Date) <= CAST(@EndDate as date))
		AND (@AssigneeIDs IS NULL OR T.JobID in (select AA.ProjectID from JobTechnician AA
			Left Join Staff S
			ON AA.StaffID = S.StaffID
			Left Join Users U
			ON S.StaffID = U.StaffID
			where CHARINDEX(','+ convert(varchar,AA.StaffID) + ',' , ',' + @AssigneeIDs + ',',0) > 0))
		union
		Select
			(select  top 1 UserModuleId from UserModule where ModuleName='Quote') UserModuleId,
			null SubModuleId,
			'Quote' as DocType,
			S.StaffPicture,
			concat(U.FirstName,' ',U.Surname) as [Staff],
			T.DocID as RecordID,
			'' as [Subject],
			T.DocStatusID as StatusID,
			T.DocStatus as [Status],
			CAST(T.DocID as varchar(50)) as DocNo,
			T.Company,
			TT.Value as Type,
			ISNULL(TT.Colour,'#000000') as TypeColor,
			T.DateCreated as DateC,
			T.DateCompleted as DueDate,
			'' Notes,
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = 1 AND StatusID = T.DocStatusID AND isListStatus = 1 and ClassType = 'QuoteStatus'),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = 1 AND StatusID = T.DocStatusID AND isListStatus = 1and ClassType = 'QuoteStatus'),'#000000')) as StatusColor,
			cast(0 as bit)  IsMultipleAssignees
		From V_QUOTE_LIST T
		Left Join Users U
			ON T.SalesRepID = U.UserID
		Left Join Staff S
			ON U.StaffID = S.StaffID
		Left Join Lookup TT
			ON T.QuoteType = TT.LookupID
		where @EnableQuoteToDoList='true' and (@StartDate IS NULL OR CAST(T.DateCreated as Date) >= CAST(@StartDate as date))
		AND (@EndDate IS NULL OR CAST(T.DateCreated as Date) <= CAST(@EndDate as date))
		AND (@AssigneeIDs IS NULL OR CHARINDEX(','+ convert(varchar,T.SalesRepID) + ',' , ',' + @AssigneeIDs + ',',0) > 0)
		union
		Select
			(select  top 1 UserModuleId from UserModule where ModuleName='Action') UserModuleId,
			null SubModuleId,
			'Action' as DocType,
			(select TOP 1 S.StaffPicture from ActivityAssignee AA
			Left Join Users U
			ON AA.AssigneeID = U.UserID
			Left Join Staff S
			ON U.StaffID = S.StaffID
			where ActivityID=T.ActivityID
			ORDER BY U.FirstName,U.Surname) StaffPicture,
			STUFF((select ',' + concat(U.FirstName,' ',U.Surname) from ActivityAssignee AA
			Left Join Users U
			ON AA.AssigneeID = U.UserID
			Left Join Staff S
			ON U.StaffID = S.StaffID
			where ActivityID=T.ActivityID
			ORDER BY U.FirstName,U.Surname
			FOR XML PATH('')),1,1,'') AS [Staff],
			T.ActivityID as RecordID,
			'' as [Subject],
			T.ActivityOutcomeID as StatusID,
			T.ActivityOutcome as [Status],
			CAST(T.ActivityID as varchar(50)) as DocNo,
			T.Company,
			TT.Value as Type,
			ISNULL(TT.Colour,'#000000') as TypeColor,
			T.DateAdded as DateC,
			T.DateNextAction as DueDate,
			'' Notes,
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = 1 AND StatusID = T.ActivityOutcomeID AND isListStatus = 1 and ClassType = 'ActOutcome'),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = 1 AND StatusID = T.ActivityOutcomeID AND isListStatus = 1and ClassType = 'ActOutcome'),'#000000')) as StatusColor,
			cast((select iif(count(AA.AssigneeID)>1,1,0) from ActivityAssignee AA
			Left Join Users U
			ON AA.AssigneeID = U.UserID
			Left Join Staff S
			ON U.StaffID = S.StaffID
			where ActivityID=T.ActivityID) as bit)  IsMultipleAssignees
		From V_ACTION_LIST T
		Left Join Lookup TT
			ON T.ActivityTypeID = TT.LookupID
		where @EnableActionToDoList='true' and (@StartDate IS NULL OR CAST(T.DateAdded as Date) >= CAST(@StartDate as date))
		AND (@EndDate IS NULL OR CAST(T.DateAdded as Date) <= CAST(@EndDate as date))
		AND (@AssigneeIDs IS NULL OR  T.ActivityID in(select ActivityID from ActivityAssignee AA
			Left Join Users U
			ON AA.AssigneeID = U.UserID
			Left Join Staff S
			ON U.StaffID = S.StaffID
			where CHARINDEX(','+ convert(varchar,AA.AssigneeID) + ',' , ',' + @AssigneeIDs + ',',0) > 0))
	union
	Select
		(select  top 1 UserModuleId from UserModule where ModuleName='Action') UserModuleId,
			(select  top 1 UserSubModuleID from ToDoSubModule where SubModuleName='Action Tasks') SubModuleId,
			'Action Tasks' as DocType,
			S.StaffPicture,
			concat(U.FirstName,' ',U.Surname) as [Staff],
			T.ActionTaskID as RecordID,
			'' as [Subject],
			T.Status as StatusID,
			TT.Value as [Status],
			CAST(T.ActionTaskID as varchar(50)) as DocNo,
			e.Company,
			TY.Value as Type,
			ISNULL(TY.Colour,'#000000') as TypeColor,
			T.DateAdded as DateC,
			T.DueDate as DueDate,
			'' Notes,
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = 1 AND StatusID = T.Status AND isListStatus = 1 and ClassType = 'ActionTaskStatus'),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = 1 AND StatusID = T.Status AND isListStatus = 1and ClassType = 'ActionTaskStatus'),'#000000')) as StatusColor,
			cast(0 as bit)  IsMultipleAssignees
		From ActionTask T
		Left Join Users U
			ON T.AssignedTo = U.UserID
		Left Join Staff S
			ON U.StaffID = S.StaffID
		Left Join Lookup TT
			ON T.Status = TT.LookupID
		Left Join Lookup TY
			ON T.TaskTypeID = TY.LookupID
		Left Join Entity e 
			ON T.EntityID = e.EntityID
		where @EnableActionTaskToDoList='true' and (@StartDate IS NULL OR CAST(T.DateAdded as Date) >= CAST(@StartDate as date))
		AND (@EndDate IS NULL OR CAST(T.DateAdded as Date) <= CAST(@EndDate as date))
		AND (@AssigneeIDs IS NULL OR CHARINDEX(','+ convert(varchar,T.AssignedTo) + ',' , ',' + @AssigneeIDs + ',',0) > 0)
) dd
on T.RecordID = dd.RecordID and T.UserModuleID=dd.UserModuleId and (T.SubModuleId is null or T.SubModuleID=dd.SubModuleId)
Left Join Users U
ON T.UserID = U.UserID
Left Join Staff S
ON U.StaffID = S.StaffID
Join UserModule UM
ON T.UserModuleID = UM.UserModuleId
join UserModulePermission UMP
ON UM.UserModuleId = UMP.UserModuleId
left join ToDoSubModule USP
ON T.SubModuleID = USP.UserSubModuleID
where T.UserID = @UserID
AND UMP.ModuleURL IS NULL
AND ISNULL(T.IsComplete,0) = 0
order by t.ToDoID
GO