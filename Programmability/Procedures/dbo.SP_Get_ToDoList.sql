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

Select
	T.ToDoID,
	T.RecordID,
	dd.StaffPicture,
	dd.Staff,
	ISNULL(UMP.DisplayLabel,UMP.Label) as ModuleName,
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
	dd.DocType
From ToDoList T
join (
		Select
			'Ticket' as DocType,
			S.StaffPicture,
			U.FirstName + ' ' + U.Surname as [Staff],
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
		where (@StartDate IS NULL OR CAST(T.ReminderDateTime as Date) >= CAST(@StartDate as date))
		AND (@EndDate IS NULL OR CAST(T.ReminderDateTime as Date) <= CAST(@EndDate as date))
		AND (@AssigneeIDs IS NULL OR CHARINDEX(','+ convert(varchar,T.userID) + ',' , ',' + @AssigneeIDs + ',',0) > 0)
) dd
on T.RecordID = dd.RecordID
Left Join Users U
ON T.UserID = U.UserID
Left Join Staff S
ON U.StaffID = S.StaffID
Left Join UserModule UM
ON T.UserModuleID = UM.UserModuleId
left join UserModulePermission UMP
ON UM.UserModuleId = UMP.UserModuleId
where T.UserID = @UserID
AND UMP.ModuleURL IS NULL
AND ISNULL(T.IsComplete,0) = 0
GO