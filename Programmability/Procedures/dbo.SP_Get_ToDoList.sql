SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Get_ToDoList]
(
	@UserID int,
	@UserModuleID int = 0,
	@RecordID int = 0,
	@ShowCompleted bit = 0
)

AS

DECLARE @UserModuleName varchar(max)

IF (ISNULL(@UserModuleID,0) = 0)
BEGIN
Select
	S.StaffPicture,
	U.FirstName + ' ' + U.Surname as [Staff],
	UM.ModuleName,
	T.RecordID,
	T.CreatedDate,
	T.IsComplete
From ToDoList T
Left Join Users U
ON T.UserID = U.UserID
Left Join Staff S
ON U.StaffID = S.StaffID
Left Join UserModule UM
ON T.UserModuleID = UM.UserModuleId
Where ISNULL(T.IsComplete,0) = @ShowCompleted
END

IF (ISNULL(@UserModuleID,0) <> 0)
BEGIN
	SET @UserModuleName = (Select ModuleName From UserModule Where UserModuleID = @UserModuleID)

	IF (@UserModuleName IN ('TicketReport', 'Tickets'))
		BEGIN
			Select
				S.StaffPicture,
				U.FirstName + ' ' + U.Surname as [Staff],
				TL.RecordID as [TicketID],
				T.DateCaptured,
				T.tSubj as [Subject],
				L.Value as [Status]
			From Tickets T
			Left Join ToDoList TL
			ON T.TicketID = TL.RecordID
			Left Join Users U
				ON T.UserID = U.UserID
			Left Join Staff S
				ON U.StaffID = S.StaffID
			Left Join Lookup L
				ON T.CurrentStatus = L.LookupID
			Where T.ticketID = @RecordID
		END
END
GO