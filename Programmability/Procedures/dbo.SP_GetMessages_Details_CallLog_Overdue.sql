SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_GetMessages_Details_CallLog_Overdue]
(@UserID int
)
as


--Created by         :      Freddy Schlechter
--Created date             :      2019/05/14 20:55
--Last modified by   :      Bhavesh Dabhi
--Last modified            :      2019/07/23 17:00

SELECT 
	A.CallLogID,
	E.Company as CompanyName,
	EC.FirstName + ' ' + EC.Surname as ContactName,
	L.[Value] as CallTypeName,
	A.[CallSubject] as CallSubject,
	A.ReminderDate as ReminderDate,
	(select StatusColor from StatusViewColumn where ClassType = 'calllog call type' AND isListStatus = 1 AND StatusID = A.CallTypeID AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [StatusColor],
	CAST(A.ProjectID as int) as ProjectID
FROM CallLog A
Left Join EntityContact EC
ON A.EntityContactID = EC.EntityContactID
Left Join Entity E
ON EC.EntityID = E.EntityID
Left Join Lookup L
ON A.CallTypeID = L.LookupID AND L.Class = 'calllog call type'
left join Users u on A.UserID = u.UserID
WHERE A.UserID = @UserID 
AND isnull(A.IsComplete,0) = 0
AND CAST(A.[Date] as Date) < CAST(GETDATE() AS date)
GO