SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



Create PROCEDURE [dbo].[SP_GetMessages_ActionTask]
(@UserID int)
AS

------------------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2020/06/16
--Modified By	:	
--Modified Date	:	
--Comments		:	


Select
	T.ActivityID as [ActionID],
	E.Company as [CompanyName],
	T.DueDate as [DueDate],
	L.Value as [Status],
	tt.Value as [TaskType]
From ActionTask T
Left Join USers U
ON T.AssignedTo = U.UserID
Left Join Lookup tt
ON T.TaskTypeID = tt.LookupID
Left Join Entity E
ON T.EntityID = E.EntityID
Left Join (Select * From Lookup where Class = 'ActionTaskStatus') L
ON T.Status = L.LookupID 
Where T.AssignedTo = @UserID
AND L.Value NOT LIKE '%Complete%'
GO