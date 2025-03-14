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
--created date  :  
--created by    :   
--modified by   : Hemendra Vanpariya	
--date modified : 2025/03/13   
--Comments		: Added order by to show completed item first 

DECLARE @UserLeveID int   
DECLARE @IsTicketManager bit   
DECLARE @IsJobManager bit   
DECLARE @IsSalesManager bit   
DECLARE @IsHRManager bit   
select @UserLeveID = u.UserlevelID,@IsTicketManager = s.isTicketManager,@IsJobManager = s.isJobManager,@IsSalesManager = s.IsSalesManager,@IsHRManager = u.isHRManager from Users u join Staff s on u.StaffID = s.StaffID where UserID = @UserID  
Declare @EnableActionTaskToDoList bit=(select Cast(isnull(SettingValue,'FALSE') as bit) from SystemSetting where SettingName = 'ENABLE_ACTIONTASK_TO_DO')  
Declare @EnableActionToDoList bit=(select Cast(isnull(SettingValue,'FALSE') as bit) from SystemSetting where SettingName = 'ENABLE_ACTION_TO_DO')  
Declare @EnableJobToDoList bit=(select Cast(isnull(SettingValue,'FALSE') as bit) from SystemSetting where SettingName = 'ENABLE_JOBS_TO_DO')  
Declare @EnableLeadToDoList bit=(select Cast(isnull(SettingValue,'FALSE') as bit) from SystemSetting where SettingName = 'ENABLE_LEADS_TO_DO')  
Declare @EnableDealToDoList bit=(select Cast(isnull(SettingValue,'FALSE') as bit) from SystemSetting where SettingName = 'ENABLE_DEALS_TO_DO')  
Declare @EnableQuoteToDoList bit=(select Cast(isnull(SettingValue,'FALSE') as bit) from SystemSetting where SettingName = 'ENABLE_QUOTE_TO_DO')  
Declare @EnableTicketToDoList bit=(select Cast(isnull(SettingValue,'FALSE') as bit) from SystemSetting where SettingName = 'ENABLE_TICKETS_TO_DO')  
Declare @EnableProjectToDoList bit=(select Cast(isnull(SettingValue,'FALSE') as bit) from SystemSetting where SettingName = 'ENABLE_PROJECTS_TO_DO')  
  
Declare @LeadQualifiedStatus bigint = (select Cast(isnull(SettingValue,0) as bigint) from SystemSetting where SettingName = 'LEAD_QUALIFIED_STATUS')  
Declare @DealWonStatus bigint = (select Cast(isnull(SettingValue,0) as bigint) from SystemSetting where SettingName = 'DEAL_WON_STATUS')  
Declare @JobCompletedStatus bigint = (select Cast(isnull(SettingValue,0) as bigint) from SystemSetting where SettingName = 'JOB_COMPLETED_STATUS')  
Declare @QuoteCompletedStatus varchar(100) = (select SettingValue from SystemSetting where SettingName = 'QUOTE_COMPLETE_STATUS')  
  
Select  
 T.ToDoID,  
 T.RecordID,  
 dd.Staff Collate database_default,  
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
 dd.Subject,  
 T.Priority,  
 CAST(dd.IsItemComplete as bit) as IsItemComplete,  
 dd.EntityID,  
 dd.EntityContactID,  
 Ec.FirstName + ' ' + EC.Surname as ContactName  
From ToDoList T  
join (  
  Select  
   (select  top 1 UserModuleId from UserModule where ModuleName='TicketReport') UserModuleId,  
   null SubModuleId,  
   'Ticket' as DocType,  
   U.FirstName +' '+ U.Surname +'~'+ ISNULL(S.StaffPicture,'') Collate database_default as [Staff] ,  
   T.ticketID as RecordID,  
   T.tSubj as [Subject],  
   T.tStatus as StatusID,  
   L.Value as [Status],  
   CAST(T.ticketID as varchar(50)) as DocNo,  
   T.EntityID,  
   (select top 1 EntityContactID from TicketContacts where ticketID = T.ticketID) as EntityContactID,  
   e.Company,  
   TT.Value as Type,  
   ISNULL(TT.Colour,'#000000') as TypeColor,  
   T.DateCaptured as DateC,  
   T.ReminderDateTime as DueDate,  
   ISNULL(T.isComplete,0) as IsItemComplete,  
   '' Notes,  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = T.tStatus AND isListStatus = 1 and ClassType = 'TicketStatus'),  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLeveID AND StatusID = T.tStatus AND isListStatus = 1and ClassType = 'TicketStatus'),'#000000')) as StatusColor  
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
   U.FirstName +' '+ U.Surname +'~'+ ISNULL(S.StaffPicture,'') Collate database_default as [Staff],  
   T.LeadID as RecordID,  
   T.LeadName as [Subject],  
   T.StatusID as StatusID,  
   L.Value as [Status],  
   CAST(T.LeadID as varchar(50)) as DocNo,  
   T.EntityID,  
   T.EntityContactID,  
   e.Company,  
   '' as Type,  
   '#000000' as TypeColor,  
   T.DateCreated as DateC,  
   '' as DueDate,  
   (CASE WHEN T.StatusID = @LeadQualifiedStatus THEN CAST(1 as bit) ELSE CAST(0 as  bit) END) as IsItemComplete,  
   T.Notes as Notes,  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = T.StatusID AND isListStatus = 1 and ClassType = 'LeadStatus'),  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLeveID AND StatusID = T.StatusID AND isListStatus = 1and ClassType = 'LeadStatus'),'#000000')) as StatusColor  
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
   U.FirstName +' '+ U.Surname +'~'+ ISNULL(S.StaffPicture,'') Collate database_default as [Staff],  
   T.LeadID as RecordID,  
   T.LeadName as [Subject],  
   T.StatusID as StatusID,  
   L.Value as [Status],  
   CAST(T.LeadID as varchar(50)) as DocNo,  
   T.EntityID,  
   T.EntityContactID,  
   e.Company,  
   '' as Type,  
   '#000000' as TypeColor,  
   T.DateCreated as DateC,  
   '' as DueDate,  
   (CASE WHEN T.StatusID = @DealWonStatus THEN CAST(1 as bit) ELSE CAST(0 as  bit) END) as IsItemComplete,  
   T.Notes as Notes,  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = T.StatusID AND isListStatus = 1 and ClassType = 'DealStatus'),  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLeveID AND StatusID = T.StatusID AND isListStatus = 1and ClassType = 'DealStatus'),'#000000')) as StatusColor  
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
   [Staff] = JSON_VALUE(  
        REPLACE(  
         (Select _ = CAST(s.Firstname +' '+ s.Surname +'~'+ ISNULL(s.StaffPicture,'') Collate database_default AS VARCHAR(max) )  From JobTechnician JT 
		 Left Join Staff S ON JT.StaffID = S.StaffID 
		 Where JT.ProjectID = T.JobID and JT.IsTechnician=1 FOR JSON PATH)  
         ,'"},{"_":"',', '),'$[0]._'),  
   T.JobID as RecordID,  
   T.ProjectName as [Subject],  
   T.JobStatusID as StatusID,  
   T.JobStatus as [Status],  
   CAST(T.JobID as varchar(50)) as DocNo,  
   T.EntityID,  
   (select top 1 EntityContactID from ProjContacts where JobID = T.JobID) as EntityContactID,  
   T.Company,  
   T.JobType as Type,  
   ISNULL(TT.Colour,'#000000') as TypeColor,  
   T.DateCreated as DateC,  
   T.DueDate as DueDate,  
   (CASE WHEN T.JobStatusID = @JobCompletedStatus THEN CAST(1 as bit) ELSE CAST(0 as  bit) END) as IsItemComplete,  
   '' Notes,  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = T.JobStatusID AND isListStatus = 1 and ClassType = 'ProjectState'),  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLeveID AND StatusID = T.JobStatusID AND isListStatus = 1and ClassType = 'ProjectState'),'#000000')) as StatusColor  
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
   where AA.IsTechnician=1 and CHARINDEX(','+ convert(varchar,AA.StaffID) + ',' , ',' + @AssigneeIDs + ',',0) > 0))  
   union  
  Select  
   (select  top 1 UserModuleId from UserModule where ModuleName='Projects') UserModuleId,  
   null SubModuleId,  
   'Project' as DocType,  
   [Staff] = JSON_VALUE(  
        REPLACE(  
         (Select _ = CAST(s.Firstname +' '+ s.Surname +'~'+ ISNULL(s.StaffPicture,'') Collate database_default AS VARCHAR(max)) From ProjectManagers JT Left Join Staff S ON JT.StaffID = S.StaffID Where JT.ProjectID = T.ProjectNo FOR JSON PATH)  
         ,'"},{"_":"',', '),'$[0]._'),  
   T.ProjectNo as RecordID,  
   T.ProjectName as [Subject],  
   T.StatusID as StatusID,  
   T.Status as [Status],  
   CAST(T.ProjectNo as varchar(50)) as DocNo,  
   T.EntityID,  
   T.EntityContactID as EntityContactID,  
   T.Company,  
   T.ProjectType as Type,  
   '#000000' as TypeColor,  
   T.DateAdded as DateC,  
   T.CustomerDueDate as DueDate,  
   (CASE WHEN ISNULL(T.IsComplete,0) = 1 THEN CAST(1 as bit) ELSE CAST(0 as  bit) END) as IsItemComplete,  
   '' Notes,  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = T.StatusID AND isListStatus = 1 and ClassType = 'projectstatus'),  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLeveID AND StatusID = T.StatusID AND isListStatus = 1and ClassType = 'projectstatus'),'#000000')) as StatusColor  
  From V_OnlineProjects T  
  where @EnableProjectToDoList='true' and (@StartDate IS NULL OR CAST(T.DateAdded as Date) >= CAST(@StartDate as date))  
  AND (@EndDate IS NULL OR CAST(T.DateAdded as Date) <= CAST(@EndDate as date))  
  AND (@AssigneeIDs IS NULL OR T.ProjectNo in (select AA.ProjectID from ProjectManagers AA  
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
   U.FirstName +' '+ U.Surname +'~'+ ISNULL(S.StaffPicture,'') Collate database_default as [Staff],  
   T.DocID as RecordID,  
   T.Descr as [Subject],  
   T.DocStatusID as StatusID,  
   T.DocStatus as [Status],  
   CAST(T.DocID as varchar(50)) as DocNo,  
   T.EntityID,  
   T.EntityContactID,  
   T.Company,  
   TT.Value as Type,  
   ISNULL(TT.Colour,'#000000') as TypeColor,  
   T.DateCreated as DateC,  
   T.DateCompleted as DueDate,  
   (CASE WHEN T.DocStatus = @QuoteCompletedStatus THEN CAST(1 as bit) ELSE CAST(0 as  bit) END) as IsItemComplete,  
   '' Notes,  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = 1 AND StatusID = T.DocStatusID AND isListStatus = 1 and ClassType = 'QuoteStatus'),  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = 1 AND StatusID = T.DocStatusID AND isListStatus = 1and ClassType = 'QuoteStatus'),'#000000')) as StatusColor  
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
   [Staff] = JSON_VALUE(  
        REPLACE(  
         (Select _ = CAST(U.FirstName +' '+ U.Surname +'~'+ ISNULL(S.StaffPicture,'') Collate database_default AS VARCHAR(max)) From ActivityAssignee AA Left Join Users U ON AA.AssigneeID = U.UserID  
   Left Join Staff S  
   ON U.StaffID = S.StaffID  
   Where AA.ActivityID = T.ActivityID FOR JSON PATH)  
         ,'"},{"_":"',', '),'$[0]._'),  
   T.ActivityID as RecordID,  
   T.Comments as [Subject],  
   T.ActivityOutcomeID as StatusID,  
   T.ActivityOutcome as [Status],  
   CAST(T.ActivityID as varchar(50)) as DocNo,  
   T.EntityID,  
   T.EntityContactID,  
   T.Company,  
   TT.Value as Type,  
   ISNULL(TT.Colour,'#000000') as TypeColor,  
   T.DateAdded as DateC,  
   T.DateNextAction as DueDate,  
   ISNULL(T.isComplete,0) as IsItemComplete,  
   '' Notes,  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = 1 AND StatusID = T.ActivityOutcomeID AND isListStatus = 1 and ClassType = 'ActOutcome'),  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = 1 AND StatusID = T.ActivityOutcomeID AND isListStatus = 1and ClassType = 'ActOutcome'),'#000000')) as StatusColor  
     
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
   U.FirstName +' '+ U.Surname +'~'+ ISNULL(S.StaffPicture,'') Collate database_default as [Staff],  
   T.ActionTaskID as RecordID,  
   '' as [Subject],  
   T.Status as StatusID,  
   TT.Value as [Status],  
   CAST(T.ActionTaskID as varchar(50)) as DocNo,  
   T.EntityID,  
   T.EntityContactID,  
   e.Company,  
   TY.Value as Type,  
   ISNULL(TY.Colour,'#000000') as TypeColor,  
   T.DateAdded as DateC,  
   T.DueDate as DueDate,  
   0 as IsItemComplete,  
   '' Notes,  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = 1 AND StatusID = T.Status AND isListStatus = 1 and ClassType = 'ActionTaskStatus'),  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = 1 AND StatusID = T.Status AND isListStatus = 1and ClassType = 'ActionTaskStatus'),'#000000')) as StatusColor  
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
Left Join EntityContact EC  
ON dd.EntityContactID = EC.EntityContactID  
Join UserModule UM  
ON T.UserModuleID = UM.UserModuleId  
join UserModulePermission UMP  
ON UM.UserModuleId = UMP.UserModuleId  
left join ToDoSubModule USP  
ON T.SubModuleID = USP.UserSubModuleID  
where T.UserID =  (CASE WHEN @IsTicketManager = 1 THEN T.UserID WHEN @IsHRManager = 1 THEN T.UserID WHEN @IsSalesManager = 1 THEN T.UserID WHEN @IsHRManager = 1 THEN T.UserID ELSE @UserID END)  
AND UMP.ModuleURL IS NULL  
AND ISNULL(T.IsComplete,0) = 0 AND ISNULL(T.IsRemoved,0) = 0 
order by  CASE WHEN dd.IsItemComplete = 1 THEN 0 ELSE 1 END  , t.Priority
GO